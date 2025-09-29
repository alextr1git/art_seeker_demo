import 'package:art_seeker/src/data/inputs/search_art_previews_input.dart';
import 'package:art_seeker/src/data/models/details/art_details.dart';
import 'package:art_seeker/src/data/models/pagination/pagination.dart';
import 'package:art_seeker/src/data/models/preview/art_preview.dart';
import 'package:art_seeker/src/data/repositories/art_repository.dart';

class FakeArtRepository implements ArtRepository {
  @override
  Future<PaginatedResponse<ArtPreview>> searchArtPreviews(
    SearchArtPreviewsInput input,
  ) async {
    // Return a single preview with a known imageId so we can validate the URL
    const ArtPreview preview = ArtPreview(
      id: 1,
      title: 'Test Art',
      imageId: 'abc123',
      date: '1900',
      artist: 'Tester',
      origin: 'Nowhere',
    );

    final Pagination pagination = Pagination(
      total: 1,
      limit: input.limit,
      offset: 0,
      totalPages: 1,
      currentPage: input.page,
    );

    return PaginatedResponse<ArtPreview>(
      pagination: pagination,
      data: <ArtPreview>[preview],
    );
  }

  @override
  Future<ArtDetails> fetchArtDetails(int artId) {
    // Not needed for this test
    throw UnimplementedError();
  }
}
