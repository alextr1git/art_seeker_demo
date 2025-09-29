import 'package:mobx/mobx.dart';

import '../../../data/models/details/art_details.dart';
import '../../../data/repositories/art_repository.dart';

part 'details_store.g.dart';

enum DetailsStatus { loading, loaded, failure }

class DetailsStore = _DetailsStore with _$DetailsStore;

abstract class _DetailsStore with Store {
  _DetailsStore({required ArtRepository artRepository})
      : _artRepository = artRepository;

  final ArtRepository _artRepository;

  @observable
  DetailsStatus status = DetailsStatus.loading;

  @observable
  ArtDetails? details;

  @action
  Future<void> fetch(int artId) async {
    try {
      status = DetailsStatus.loading;
      final ArtDetails response = await _artRepository.fetchArtDetails(artId);
      runInAction(() {
        details = response;
        status = DetailsStatus.loaded;
      });
    } catch (e) {
      runInAction(() {
        status = DetailsStatus.failure;
      });
    }
  }
}
