import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/wordbook.dart';
import '../data/repositories/wordbook_repository.dart';

final wordbookListProvider =
    AutoDisposeAsyncNotifierProvider<WordbookListNotifier, List<Wordbook>>(
      WordbookListNotifier.new,
    );

final wordbookStatsProvider = FutureProvider.autoDispose<Map<int, int>>((ref) {
  final repository = WordbookRepository();
  return repository.getWordbookStats();
});

final selectedWordbooksProvider = StateProvider.autoDispose<List<int>>(
  (ref) => [],
);

class WordbookListNotifier extends AutoDisposeAsyncNotifier<List<Wordbook>> {
  final _repository = WordbookRepository();

  @override
  Future<List<Wordbook>> build() async {
    return _repository.getAllWordbooks();
  }

  Future<void> fetchWordbooks({String? keyword}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return _repository.getAllWordbooks(keyword: keyword);
    });
  }

  Future<void> createWordbook(Wordbook wordbook) async {
    await _repository.createWordbook(wordbook);
    await fetchWordbooks();
  }

  Future<void> updateWordbook(Wordbook wordbook) async {
    await _repository.updateWordbook(wordbook);
    await fetchWordbooks();
  }

  Future<void> deleteWordbook(int id) async {
    await _repository.deleteWordbook(id);
    await fetchWordbooks();
  }

  Future<void> deleteWordbooks(List<int> ids) async {
    await _repository.deleteWordbooks(ids);
    await fetchWordbooks();
  }

  Future<void> duplicateWordbook(int id) async {
    await _repository.duplicateWordbook(id);
    await fetchWordbooks();
  }

  Future<void> duplicateWordbooks(List<int> ids) async {
    await _repository.duplicateWordbooks(ids);
    await fetchWordbooks();
  }

  Future<void> updateWordbooksVisibility(List<int> ids, bool isVisible) async {
    await _repository.updateWordbooksVisibility(ids, isVisible);
    await fetchWordbooks();
  }

  Future<void> reorderWordbooks(List<Wordbook> wordbooks) async {
    await _repository.reorderWordbooks(wordbooks);
    await fetchWordbooks();
  }

  Future<Wordbook?> getWordbook(int id) async {
    return _repository.getWordbook(id);
  }
}
