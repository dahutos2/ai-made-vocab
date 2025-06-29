import '../db/database_helper.dart';
import '../models/wordbook.dart';

class WordbookRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> createWordbook(Wordbook wordbook) async {
    final db = await _dbHelper.database;

    // 最大のorderIndexを取得して、新しい単語帳を最後に追加
    final maxOrderResult = await db.rawQuery(
      'SELECT MAX(orderIndex) as maxOrder FROM wordbooks',
    );
    final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;

    final newWordbook = wordbook.copyWith(orderIndex: maxOrder + 1);
    return db.insert('wordbooks', newWordbook.toMap());
  }

  Future<List<Wordbook>> getAllWordbooks({String? keyword}) async {
    final db = await _dbHelper.database;
    String whereClause = '';
    List<dynamic> whereArgs = [];
    if (keyword != null && keyword.isNotEmpty) {
      whereClause = 'WHERE title LIKE ?';
      whereArgs = ['%$keyword%'];
    }
    final res = await db.rawQuery(
      'SELECT * FROM wordbooks $whereClause ORDER BY orderIndex ASC',
      whereArgs,
    );
    return res.map((e) => Wordbook.fromMap(e)).toList();
  }

  Future<int> updateWordbook(Wordbook wordbook) async {
    final db = await _dbHelper.database;
    return db.update(
      'wordbooks',
      wordbook.toMap(),
      where: 'id = ?',
      whereArgs: [wordbook.id],
    );
  }

  Future<int> deleteWordbook(int id) async {
    final db = await _dbHelper.database;
    return db.delete('wordbooks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteWordbooks(List<int> ids) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (final id in ids) {
      batch.delete('wordbooks', where: 'id = ?', whereArgs: [id]);
    }

    await batch.commit(noResult: true);
  }

  Future<void> updateWordbooksVisibility(List<int> ids, bool isVisible) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (final id in ids) {
      batch.update(
        'wordbooks',
        {'isVisible': isVisible ? 1 : 0},
        where: 'id = ?',
        whereArgs: [id],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> reorderWordbooks(List<Wordbook> wordbooks) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (int i = 0; i < wordbooks.length; i++) {
      final wordbook = wordbooks[i];
      batch.update(
        'wordbooks',
        {'orderIndex': i},
        where: 'id = ?',
        whereArgs: [wordbook.id],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> duplicateWordbook(int id) async {
    final db = await _dbHelper.database;

    // 最大のorderIndexを取得
    final maxOrderResult = await db.rawQuery(
      'SELECT MAX(orderIndex) as maxOrder FROM wordbooks',
    );
    final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;

    // Duplicate Wordbook
    final oldWordbookMap = await db.query(
      'wordbooks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (oldWordbookMap.isNotEmpty) {
      final oldWordbook = Wordbook.fromMap(oldWordbookMap.first);
      final newWordbookId = await db.insert('wordbooks', {
        'title': '${oldWordbook.title}_copy',
        'isVisible': oldWordbook.isVisible ? 1 : 0,
        'orderIndex': maxOrder + 1,
      });

      // Duplicate sections belonging to the wordbook
      final sections = await db.query(
        'sections',
        where: 'wordbookId = ?',
        whereArgs: [id],
      );

      // セクションIDのマッピング（古いID -> 新しいID）
      final Map<int, int> sectionIdMap = {};

      // 最初に親セクションがないセクションを複製
      for (final s in sections) {
        final oldSectionId = s['id']! as int;
        final parentSectionId = s['parentSectionId'] as int?;

        if (parentSectionId == null) {
          final newSectionId = await db.insert('sections', {
            'wordbookId': newWordbookId,
            'parentSectionId': null,
            'title': s['title'],
            'isVisible': s['isVisible'],
            'orderIndex': s['orderIndex'],
          });

          sectionIdMap[oldSectionId] = newSectionId;
        }
      }

      // 次に親セクションがあるセクションを複製
      for (final s in sections) {
        final oldSectionId = s['id']! as int;
        final parentSectionId = s['parentSectionId'] as int?;

        if (parentSectionId != null) {
          final newParentId = sectionIdMap[parentSectionId];
          final newSectionId = await db.insert('sections', {
            'wordbookId': newWordbookId,
            'parentSectionId': newParentId,
            'title': s['title'],
            'isVisible': s['isVisible'],
            'orderIndex': s['orderIndex'],
          });

          sectionIdMap[oldSectionId] = newSectionId;
        }
      }

      // 単語を複製
      for (final oldSectionId in sectionIdMap.keys) {
        final newSectionId = sectionIdMap[oldSectionId];
        final words = await db.query(
          'words',
          where: 'sectionId = ?',
          whereArgs: [oldSectionId],
        );

        for (final w in words) {
          await db.insert('words', {
            'wordbookId': newWordbookId,
            'sectionId': newSectionId,
            'term': w['term'],
            'meaning': w['meaning'],
            'question': w['question'],
            'memo': w['memo'],
            'isVisible': w['isVisible'],
            'orderIndex': w['orderIndex'],
          });
        }
      }

      // セクションに属さない単語も複製
      final wordsWithoutSection = await db.query(
        'words',
        where: 'wordbookId = ? AND sectionId IS NULL',
        whereArgs: [id],
      );

      for (final w in wordsWithoutSection) {
        await db.insert('words', {
          'wordbookId': newWordbookId,
          'sectionId': null,
          'term': w['term'],
          'meaning': w['meaning'],
          'question': w['question'],
          'memo': w['memo'],
          'isVisible': w['isVisible'],
          'orderIndex': w['orderIndex'],
        });
      }

      // ダミーオプションも複製
      for (final oldSectionId in sectionIdMap.keys) {
        final newSectionId = sectionIdMap[oldSectionId];
        final dummyOptions = await db.query(
          'dummy_options',
          where: 'sectionId = ?',
          whereArgs: [oldSectionId],
        );

        for (final option in dummyOptions) {
          await db.insert('dummy_options', {
            'wordbookId': newWordbookId,
            'sectionId': newSectionId,
            'optionText': option['optionText'],
          });
        }
      }

      // 単語帳全体のダミーオプションも複製
      final wordbookDummyOptions = await db.query(
        'dummy_options',
        where: 'wordbookId = ? AND sectionId IS NULL',
        whereArgs: [id],
      );

      for (final option in wordbookDummyOptions) {
        await db.insert('dummy_options', {
          'wordbookId': newWordbookId,
          'sectionId': null,
          'optionText': option['optionText'],
        });
      }
    }
  }

  Future<void> duplicateWordbooks(List<int> ids) async {
    for (final id in ids) {
      await duplicateWordbook(id);
    }
  }

  Future<Wordbook?> getWordbook(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'wordbooks',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return Wordbook.fromMap(result.first);
    }
    return null;
  }

  Future<Map<int, int>> getWordbookStats() async {
    final db = await _dbHelper.database;
    final result = <int, int>{};

    final wordbooks = await getAllWordbooks();

    for (final wordbook in wordbooks) {
      if (wordbook.id != null) {
        final wordCount = await db.rawQuery(
          'SELECT COUNT(*) as count FROM words WHERE wordbookId = ?',
          [wordbook.id],
        );

        result[wordbook.id!] = wordCount.first['count'] as int? ?? 0;
      }
    }

    return result;
  }
}
