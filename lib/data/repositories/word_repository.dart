import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/word_provider.dart';
import '../../utils/logger.dart';
import '../db/database_helper.dart';
import '../models/word.dart';

final wordRepositoryProvider = Provider<WordRepository>((ref) {
  final dbHelper = DatabaseHelper.instance;
  return WordRepository(dbHelper);
});

class WordRepository {
  WordRepository(this._dbHelper);
  final DatabaseHelper _dbHelper;

  Future<int> createWord(Word word) async {
    final db = await _dbHelper.database;

    // 最大のorderIndexを取得して、新しい単語を最後に追加
    String whereClause = 'wordbookId = ?';
    final List<dynamic> whereArgs = [word.wordbookId];

    if (word.sectionId != null) {
      whereClause += ' AND sectionId = ?';
      whereArgs.add(word.sectionId);
    } else {
      whereClause += ' AND sectionId IS NULL';
    }

    final maxOrderResult = await db.rawQuery(
      'SELECT MAX(orderIndex) as maxOrder FROM words WHERE $whereClause',
      whereArgs,
    );
    final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;

    final newWord = word.copyWith(orderIndex: maxOrder + 1);
    return db.insert('words', newWord.toMap());
  }

  Future<List<Word>> getWords({
    required int wordbookId,
    int? sectionId,
    String? keyword,
    bool onlyVisible = false,
  }) async {
    try {
      final db = await _dbHelper.database;
      String query = '''
        SELECT * FROM words 
        WHERE wordbookId = ?
      ''';
      final List<dynamic> args = [wordbookId];

      if (sectionId != null) {
        query += ' AND sectionId = ?';
        args.add(sectionId);
      }

      if (keyword != null && keyword.isNotEmpty) {
        query +=
            ' AND (term LIKE ? OR meaning LIKE ? OR question LIKE ? OR memo LIKE ?)';
        final searchTerm = '%$keyword%';
        args.addAll([searchTerm, searchTerm, searchTerm, searchTerm]);
      }

      if (onlyVisible) {
        query += ' AND isVisible = 1';
      }

      query += ' ORDER BY orderIndex ASC, id ASC';

      final result = await db.rawQuery(query, args);
      return result.map((e) => Word.fromMap(e)).toList();
    } catch (e, stack) {
      Logger.error('単語の取得に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<Word> getWord(int id) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query('words', where: 'id = ?', whereArgs: [id]);

      if (result.isEmpty) {
        throw Exception('単語が見つかりません: $id');
      }

      return Word.fromMap(result.first);
    } catch (e, stack) {
      Logger.error('単語の取得に失敗しました: $id', e, stack);
      rethrow;
    }
  }

  Future<int> saveWord(Word word) async {
    try {
      final db = await _dbHelper.database;
      if (word.id == null) {
        // 新規作成の場合、最大のorderIndexを取得して+1する
        final maxOrderResult = await db.rawQuery(
          '''
          SELECT MAX(orderIndex) as maxOrder 
          FROM words 
          WHERE wordbookId = ? 
          ${word.sectionId != null ? 'AND sectionId = ?' : 'AND sectionId IS NULL'}
        ''',
          word.sectionId != null
              ? [word.wordbookId, word.sectionId]
              : [word.wordbookId],
        );

        final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;
        final newWord = word.copyWith(orderIndex: maxOrder + 1);
        final id = await db.insert('words', newWord.toMap());
        return id;
      } else {
        // 更新の場合
        await db.update(
          'words',
          word.toMap(),
          where: 'id = ?',
          whereArgs: [word.id],
        );
        return word.id!;
      }
    } catch (e, stack) {
      Logger.error('単語の保存に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<int> updateWord(Word word) async {
    final db = await _dbHelper.database;
    return db.update(
      'words',
      word.toMap(),
      where: 'id = ?',
      whereArgs: [word.id],
    );
  }

  Future<void> deleteWord(int id) async {
    try {
      final db = await _dbHelper.database;
      await db.delete('words', where: 'id = ?', whereArgs: [id]);
    } catch (e, stack) {
      Logger.error('単語の削除に失敗しました: $id', e, stack);
      rethrow;
    }
  }

  Future<void> deleteWords(List<int> ids) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (final id in ids) {
      batch.delete('words', where: 'id = ?', whereArgs: [id]);
    }

    await batch.commit(noResult: true);
  }

  Future<void> updateWordsVisibility(List<int> ids, bool isVisible) async {
    if (ids.isEmpty) return;

    try {
      final db = await _dbHelper.database;
      final batch = db.batch();

      for (final id in ids) {
        batch.update(
          'words',
          {'isVisible': isVisible ? 1 : 0},
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      await batch.commit(noResult: true);
    } catch (e, stack) {
      Logger.error('単語の表示設定の更新に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> reorderWords(List<Word> words) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      batch.update(
        'words',
        {'orderIndex': i},
        where: 'id = ?',
        whereArgs: [word.id],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> duplicateWord(int id, int wordbookId, int? sectionId) async {
    try {
      final word = await getWord(id);
      final newWord = word.copyWith(
        id: null,
        wordbookId: wordbookId,
        sectionId: sectionId,
        term: '${word.term} (コピー)',
      );
      await saveWord(newWord);
    } catch (e, stack) {
      Logger.error('単語の複製に失敗しました: $id', e, stack);
      rethrow;
    }
  }

  Future<void> duplicateWords(
    List<int> ids,
    int wordbookId,
    int? sectionId,
  ) async {
    for (final id in ids) {
      await duplicateWord(id, wordbookId, sectionId);
    }
  }

  Future<void> moveWords(List<int> ids, int wordbookId, int? sectionId) async {
    if (ids.isEmpty) return;

    try {
      final db = await _dbHelper.database;

      // 移動先の最大orderIndexを取得
      final maxOrderResult = await db.rawQuery('''
        SELECT MAX(orderIndex) as maxOrder 
        FROM words 
        WHERE wordbookId = ? 
        ${sectionId != null ? 'AND sectionId = ?' : 'AND sectionId IS NULL'}
      ''', sectionId != null ? [wordbookId, sectionId] : [wordbookId]);

      final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;
      int newOrderIndex = maxOrder + 1;

      final batch = db.batch();

      for (final id in ids) {
        batch.update(
          'words',
          {
            'wordbookId': wordbookId,
            'sectionId': sectionId,
            'orderIndex': newOrderIndex++,
          },
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      await batch.commit(noResult: true);
    } catch (e, stack) {
      Logger.error('単語の移動に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<List<Word>> getRandomWords(WordFilter filter, int limit) async {
    final db = await _dbHelper.database;

    String whereClause = 'wordbookId = ?';
    final List<dynamic> whereArgs = [filter.wordbookId];

    if (filter.sectionId != null) {
      whereClause += ' AND sectionId = ?';
      whereArgs.add(filter.sectionId);
    }

    if (filter.onlyVisible) {
      whereClause += ' AND isVisible = 1';
    }

    if (filter.keyword != null && filter.keyword!.isNotEmpty) {
      whereClause +=
          ' AND (term LIKE ? OR meaning LIKE ? OR question LIKE ? OR memo LIKE ?)';
      final searchTerm = '%${filter.keyword}%';
      whereArgs.addAll([searchTerm, searchTerm, searchTerm, searchTerm]);
    }

    final res = await db.query(
      'words',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'RANDOM()',
      limit: limit,
    );

    return res.map((e) => Word.fromMap(e)).toList();
  }
}
