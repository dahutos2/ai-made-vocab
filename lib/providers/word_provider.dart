import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_helper.dart';
import '../data/models/word.dart';
import '../data/repositories/word_repository.dart';

class WordFilter {
  WordFilter({
    required this.wordbookId,
    this.sectionId,
    this.keyword,
    this.onlyVisible = false,
  });
  final int wordbookId;
  final int? sectionId;
  final String? keyword;
  final bool onlyVisible;

  List<Object?> get props => [wordbookId, sectionId, keyword, onlyVisible];

  @override
  bool operator ==(Object other) =>
      identical(other, this) ||
      (other is WordFilter &&
          other.runtimeType == runtimeType &&
          const DeepCollectionEquality().equals(props, other.props));

  @override
  int get hashCode => const DeepCollectionEquality().hash(props);
}

final wordRepositoryProvider = Provider<WordRepository>((ref) {
  return WordRepository(DatabaseHelper.instance);
});

final wordListProvider = AsyncNotifierProvider.autoDispose
    .family<WordListNotifier, List<Word>, WordFilter>(WordListNotifier.new);

final selectedWordsProvider = StateProvider.autoDispose<List<int>>((ref) => []);

class WordListNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<Word>, WordFilter> {
  late WordRepository _repository;

  @override
  Future<List<Word>> build(WordFilter arg) async {
    _repository = ref.watch(wordRepositoryProvider);
    return _repository.getWords(
      wordbookId: arg.wordbookId,
      sectionId: arg.sectionId,
      keyword: arg.keyword,
      onlyVisible: arg.onlyVisible,
    );
  }

  Future<void> fetchWords() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return _repository.getWords(
        wordbookId: arg.wordbookId,
        sectionId: arg.sectionId,
        keyword: arg.keyword,
        onlyVisible: arg.onlyVisible,
      );
    });
  }

  Future<void> createWord(Word word) async {
    await _repository.createWord(word);
    await fetchWords();
  }

  Future<void> updateWord(Word word) async {
    await _repository.updateWord(word);
    await fetchWords();
  }

  Future<void> deleteWord(int id) async {
    await _repository.deleteWord(id);
    await fetchWords();
  }

  Future<void> deleteWords(List<int> ids) async {
    await _repository.deleteWords(ids);
    await fetchWords();
  }

  Future<void> duplicateWord(int id, int wordbookId, int? sectionId) async {
    await _repository.duplicateWord(id, wordbookId, sectionId);
    await fetchWords();
  }

  Future<void> duplicateWords(
    List<int> ids,
    int wordbookId,
    int? sectionId,
  ) async {
    await _repository.duplicateWords(ids, wordbookId, sectionId);
    await fetchWords();
  }

  Future<void> updateWordsVisibility(List<int> ids, bool isVisible) async {
    await _repository.updateWordsVisibility(ids, isVisible);
    await fetchWords();
  }

  Future<void> reorderWords(List<Word> words) async {
    await _repository.reorderWords(words);
    await fetchWords();
  }

  Future<void> moveWords(List<int> ids, int wordbookId, int? sectionId) async {
    await _repository.moveWords(ids, wordbookId, sectionId);
    await fetchWords();
  }

  Future<List<Word>> getRandomWords(int limit) async {
    return _repository.getRandomWords(arg, limit);
  }

  Future<Word?> getWord(int id) async {
    return _repository.getWord(id);
  }
}
