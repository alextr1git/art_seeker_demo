import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../data/models/preview/art_preview.dart';
import '../../../../common/constants/app_constants.dart';
import '../../../../common/constants/dimens.dart';
import '../../../../common/ui/error_screen.dart';
import '../../../../common/ui/loading_screen.dart';
import '../../../store/search_store.dart';
import '../search_pagination_states_widgets/search_pagination_success_widget.dart';

class SearchSuccessWidget extends StatefulWidget {
  final List<ArtPreview> artPreviews;
  final SearchPaginationStatus paginationStatus;
  final bool hasReachedEnd;
  final bool isEmpty;

  const SearchSuccessWidget({
    required this.artPreviews,
    required this.paginationStatus,
    required this.hasReachedEnd,
    required this.isEmpty,
    super.key,
  });

  @override
  State<SearchSuccessWidget> createState() => _SearchSuccessWidgetState();
}

class _SearchSuccessWidgetState extends State<SearchSuccessWidget> {
  late final SearchStore _store = context.read<SearchStore>();
  final ScrollController _scrollController = ScrollController();

  void _handleScroll() {
    final double offset = _scrollController.offset;
    final double maxOffset = _scrollController.position.maxScrollExtent;

    if (offset < (maxOffset * AppConstants.SCROLL_THRESHOLD)) return;

    _store.maybeTriggerPagination(offset, maxOffset);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.padding30),
          sliver: SliverList.separated(
            separatorBuilder: (BuildContext context, int index) {
              return const SizedBox(height: AppDimens.padding10);
            },
            itemBuilder: (_, int index) {
              final ArtPreview artPreview = widget.artPreviews[index];

              return ListTile(
                leading: SizedBox.square(
                  dimension: AppDimens.size70,
                  child: Image.network(
                    artPreview.previewImageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.image_not_supported_outlined,
                        size: AppDimens.size40,
                      );
                    },
                  ),
                ),
                title: Text(
                  artPreview.title,
                  maxLines: AppConstants.TEXT_MAX_LINES,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  <String?>[
                    artPreview.artist,
                    artPreview.date,
                  ].whereType<String>().join(', '),
                  maxLines: AppConstants.TEXT_MAX_LINES,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => _store.onResultSelected(artPreview),
              );
            },
            itemCount: widget.artPreviews.length,
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: () {
              switch (widget.paginationStatus) {
                case SearchPaginationStatus.loading:
                  return const LoadingScreen();
                case SearchPaginationStatus.failure:
                  return const ErrorScreen(
                    errorText: 'Failed to load',
                    errorIconData: Icons.warning_amber_rounded,
                  );
                case SearchPaginationStatus.success:
                case SearchPaginationStatus.idle:
                  return SearchPaginationSuccessWidget(
                    hasReachedEnd: widget.hasReachedEnd,
                    isEmpty: widget.isEmpty,
                  );
              }
            }(),
          ),
        ),
      ],
    );
  }
}
