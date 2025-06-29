import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_helper.dart';
import '../data/models/word.dart';
import '../data/repositories/word_repository.dart';
import '../providers/word_provider.dart';
import '../utils/logger.dart';

/// 単語関連のビジネスロジックを扱うサービスクラス
class WordService {
  WordService(this._repository);
  final WordRepository _repository;

  /// 単語リストを取得する
  Future<List<Word>> getWords({
    required int wordbookId,
    int? sectionId,
    bool onlyVisible = true,
    String? keyword,
  }) async {
    Logger.info(
      '単語リストを取得: wordbookId=$wordbookId, sectionId=$sectionId, onlyVisible=$onlyVisible',
    );
    try {
      return await _repository.getWords(
        wordbookId: wordbookId,
        sectionId: sectionId,
        onlyVisible: onlyVisible,
        keyword: keyword,
      );
    } catch (e, stackTrace) {
      Logger.error('単語リスト取得中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// 単語を保存する
  Future<int> saveWord(Word word) async {
    Logger.info('単語を保存: ${word.term}');
    try {
      if (word.id == null) {
        return await _repository.createWord(word);
      } else {
        return await _repository.updateWord(word);
      }
    } catch (e, stackTrace) {
      Logger.error('単語保存中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// 単語を削除する
  Future<int> deleteWord(int id) async {
    Logger.info('単語を削除: id=$id');
    try {
      await _repository.deleteWord(id);
      return id;
    } catch (e, stackTrace) {
      Logger.error('単語削除中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// 複数の単語を削除する
  Future<void> deleteWords(List<int> ids) async {
    Logger.info('複数の単語を削除: ${ids.length}件');
    try {
      await _repository.deleteWords(ids);
    } catch (e, stackTrace) {
      Logger.error('複数単語削除中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// 単語の表示/非表示を切り替える
  Future<void> toggleWordVisibility(List<int> ids, bool isVisible) async {
    Logger.info('単語の表示/非表示を切り替え: ${ids.length}件, 新しい状態=$isVisible');
    try {
      await _repository.updateWordsVisibility(ids, isVisible);
    } catch (e, stackTrace) {
      Logger.error('単語の表示/非表示切り替え中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// 単語の順序を更新する
  Future<void> reorderWords(List<Word> words) async {
    Logger.info('単語の順序を更新: ${words.length}件');
    try {
      await _repository.reorderWords(words);
    } catch (e, stackTrace) {
      Logger.error('単語の順序更新中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// 単語を複製する
  Future<void> duplicateWords(
    List<int> ids,
    int wordbookId,
    int? sectionId,
  ) async {
    Logger.info('単語を複製: ${ids.length}件');
    try {
      await _repository.duplicateWords(ids, wordbookId, sectionId);
    } catch (e, stackTrace) {
      Logger.error('単語複製中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// 単語を移動する
  Future<void> moveWords(List<int> ids, int wordbookId, int? sectionId) async {
    Logger.info('単語を移動: ${ids.length}件');
    try {
      await _repository.moveWords(ids, wordbookId, sectionId);
    } catch (e, stackTrace) {
      Logger.error('単語移動中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }

  /// ランダムな単語を取得する
  Future<List<Word>> getRandomWords({
    int? wordbookId,
    int? sectionId,
    bool onlyVisible = true,
    int limit = 10,
  }) async {
    Logger.info(
      'ランダムな単語を取得: wordbookId=$wordbookId, sectionId=$sectionId, limit=$limit',
    );
    try {
      final filter = WordFilter(
        wordbookId: wordbookId ?? 0,
        sectionId: sectionId,
        onlyVisible: onlyVisible,
      );
      return await _repository.getRandomWords(filter, limit);
    } catch (e, stackTrace) {
      Logger.error('ランダム単語取得中にエラーが発生しました', e, stackTrace);
      rethrow;
    }
  }
}

/// WordServiceのプロバイダー
final wordServiceProvider = Provider<WordService>((ref) {
  final repository = ref.watch(wordRepositoryProvider);
  return WordService(repository);
});

/// WordRepositoryのプロバイダー
final wordRepositoryProvider = Provider<WordRepository>((ref) {
  return WordRepository(DatabaseHelper.instance);
});
