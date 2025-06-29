import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/dummy_option.dart';
import '../data/repositories/dummy_option_repository.dart';

final dummyOptionsProvider = FutureProvider.autoDispose
    .family<List<DummyOption>, ({int? wordbookId, int? sectionId})>((
      ref,
      params,
    ) {
      final repository = DummyOptionRepository();
      return repository.getDummyOptions(
        wordbookId: params.wordbookId,
        sectionId: params.sectionId,
      );
    });

final selectedDummyOptionsProvider = StateProvider.autoDispose<List<int>>(
  (ref) => [],
);

final dummyOptionActionProvider = Provider((ref) => DummyOptionAction(ref));

class DummyOptionAction {
  DummyOptionAction(this.ref);
  final Ref ref;

  final _repository = DummyOptionRepository();

  Future<void> createDummyOption(DummyOption option) async {
    await _repository.createDummyOption(option);
    ref.invalidate(dummyOptionsProvider);
  }

  Future<void> updateDummyOption(DummyOption option) async {
    await _repository.updateDummyOption(option);
    ref.invalidate(dummyOptionsProvider);
  }

  Future<void> deleteDummyOption(int id) async {
    await _repository.deleteDummyOption(id);
    ref.invalidate(dummyOptionsProvider);
  }

  Future<void> deleteDummyOptions(List<int> ids) async {
    await _repository.deleteDummyOptions(ids);
    ref.invalidate(dummyOptionsProvider);
  }

  Future<List<String>> getRandomDummyOptions({
    required int wordbookId,
    required int count,
    int? sectionId,
    List<String> excludeOptions = const [],
  }) async {
    return _repository.getRandomDummyOptions(
      wordbookId: wordbookId,
      sectionId: sectionId,
      count: count,
      excludeOptions: excludeOptions,
    );
  }
}
