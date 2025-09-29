import 'dart:async';

import 'package:mobx/mobx.dart';

import '../../../data/inputs/search_art_previews_input.dart';
import '../../../data/models/pagination/pagination.dart';
import '../../../data/models/preview/art_preview.dart';
import '../../../data/repositories/art_repository.dart';
import '../../../navigation/router.dart';
import '../../common/constants/app_constants.dart';

part 'search_store.g.dart';

enum SearchStatus { idle, loading, success, failure }

enum SearchPaginationStatus { idle, loading, success, failure }

class SearchStore = _SearchStore with _$SearchStore;

abstract class _SearchStore with Store {
  _SearchStore({
    required ArtRepository artRepository,
    required AppRouter router,
  })  : _artRepository = artRepository,
        _router = router {
    _disposers = [
      // Debounce query changes and trigger search
      reaction<String?>((_) => query, _onQueryChanged,
          delay: AppConstants.DEBOUNCE_DURATION.inMilliseconds),
    ];
  }

  final ArtRepository _artRepository;
  final AppRouter _router;

  late List<ReactionDisposer> _disposers;

  // ----- Observables -----
  @observable
  String? query;

  @observable
  ObservableSet<String> suggestions = ObservableSet<String>();

  @observable
  ObservableList<ArtPreview> artPreviews = ObservableList<ArtPreview>();

  @observable
  SearchStatus status = SearchStatus.idle;

  @observable
  SearchPaginationStatus paginationStatus = SearchPaginationStatus.idle;

  @observable
  Pagination? pagination;

  // ----- Computeds -----
  @computed
  bool get hasResults => artPreviews.isNotEmpty;

  @computed
  bool get hasReachedEnd => pagination?.hasReachedEnd ?? false;

  // ----- Actions -----
  @action
  void setQuery(String value) {
    query = value;
  }

  @action
  void addSuggestion(String value) {
    if (value.isEmpty) return;
    suggestions.add(value);
  }

  Future<void> _onQueryChanged(String? q) async {
    final String queryStr = (q ?? '').trim();
    if (queryStr.isEmpty) {
      runInAction(() {
        status = SearchStatus.idle;
        artPreviews.clear();
        pagination = null;
      });
      return;
    }

    await _performSearch(queryStr);
  }

  @action
  Future<void> _performSearch(String q) async {
    try {
      status = SearchStatus.loading;

      final PaginatedResponse<ArtPreview> response =
          await _artRepository.searchArtPreviews(
        SearchArtPreviewsInput(
          query: q,
          limit: AppConstants.SEARCH_PAGE_LIMIT,
          page: AppConstants.DEFAULT_PAGE,
        ),
      );

      runInAction(() {
        artPreviews
          ..clear()
          ..addAll(response.data);
        pagination = response.pagination;
        status = SearchStatus.success;
        paginationStatus = SearchPaginationStatus.success;
      });
    } catch (e) {
      runInAction(() {
        status = SearchStatus.failure;
      });
    }
  }

  @action
  Future<void> paginate() async {
    if (status != SearchStatus.success) return;
    if (paginationStatus == SearchPaginationStatus.loading) return;
    final Pagination? p = pagination;
    final String? q = query;
    if (p == null || q == null || p.hasReachedEnd) return;

    try {
      paginationStatus = SearchPaginationStatus.loading;

      final PaginatedResponse<ArtPreview> response =
          await _artRepository.searchArtPreviews(
        SearchArtPreviewsInput(
          query: q,
          limit: p.limit,
          page: p.currentPage + 1,
        ),
      );

      runInAction(() {
        artPreviews.addAll(response.data);
        pagination = response.pagination;
        paginationStatus = SearchPaginationStatus.success;
      });
    } catch (e) {
      runInAction(() {
        paginationStatus = SearchPaginationStatus.failure;
      });
    }
  }

  @action
  void maybeTriggerPagination(double offset, double maxOffset) {
    if (maxOffset <= 0) return;
    if (offset < (maxOffset * AppConstants.SCROLL_THRESHOLD)) return;
    paginate();
  }

  @action
  void onResultSelected(ArtPreview artPreview) {
    _router.push(
      DetailsRoute(
        artId: artPreview.id,
        router: _router,
        artRepository: _artRepository,
      ),
    );
  }

  void dispose() {
    for (final d in _disposers) {
      d();
    }
  }
}
