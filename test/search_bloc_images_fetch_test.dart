import 'dart:async';

import 'package:art_seeker/src/data/models/preview/art_preview.dart';
import 'package:art_seeker/src/navigation/router.dart';
import 'package:art_seeker/src/presentation/common/constants/app_constants.dart';
import 'package:art_seeker/src/presentation/search/bloc/search_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mocks/mocked_repository.dart';
import 'mocks/mocked_router.dart';

void main() {
  group('SearchBloc images fetching', () {
    test('emits loading then success with correct preview image URL', () async {
      final FakeArtRepository repo = FakeArtRepository();
      final AppRouter router = AppRouter();
      final SearchBloc bloc = SearchBloc(artRepository: repo, router: router);

      final List<SearchState> states = <SearchState>[];
      final StreamSubscription<SearchState> sub =
          bloc.stream.listen(states.add);

      // Trigger a query (debounced in bloc)
      bloc.add(const SearchQueryEvent(query: 'sun'));

      // Wait for debounce + async repo call
      await Future<void>.delayed(
          AppConstants.DEBOUNCE_DURATION + const Duration(milliseconds: 150));

      // Ensure at least 2 states after initial: Loading then Success
      expect(states.length >= 2, isTrue);
      expect(states[0], isA<SearchLoading>());
      expect(states.last, isA<SearchSuccess>());

      final SearchSuccess success = states.last as SearchSuccess;
      expect(success.artPreviews.length, 1);
      expect(
        success.artPreviews.first.previewImageUrl,
        equals('https://www.artic.edu/iiif/2/abc123/full/200,/0/default.jpg'),
      );

      await sub.cancel();
      await bloc.close();
    });
  });

  group('SearchBloc navigation', () {
    test('pushes DetailsRoute with correct artId when selecting result',
        () async {
      final FakeArtRepository repo = FakeArtRepository();
      final TestRouter router = TestRouter();
      final SearchBloc bloc = SearchBloc(artRepository: repo, router: router);

      const ArtPreview preview = ArtPreview(
        id: 42,
        title: 'Piece',
        imageId: 'img',
        date: '2024',
        artist: 'Someone',
        origin: 'Somewhere',
      );

      // Act
      bloc.add(const SearchResultSelectedEvent(artPreview: preview));

      // Give event loop a tick to process sync handler
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Assert
      expect(router.lastRoute, isNotNull);
      // Verify type is DetailsRoute
      expect(router.lastRoute, isA<DetailsRoute>());
      // Verify artId propagated (access via dynamic to avoid generics coupling)
      final dynamic route = router.lastRoute;
      expect(route.args.artId, 42);

      await bloc.close();
    });
  });
}
