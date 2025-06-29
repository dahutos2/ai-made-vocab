import '../db/database_helper.dart';
import '../models/section.dart';

class SectionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> createSection(Section section) async {
    final db = await _dbHelper.database;

    // 最大のorderIndexを取得して、新しいセクションを最後に追加
    final maxOrderResult = await db.rawQuery(
      'SELECT MAX(orderIndex) as maxOrder FROM sections WHERE wordbookId = ? AND (parentSectionId = ? OR (parentSectionId IS NULL AND ? IS NULL))',
      [section.wordbookId, section.parentSectionId, section.parentSectionId],
    );
    final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;

    final newSection = section.copyWith(orderIndex: maxOrder + 1);
    return db.insert('sections', newSection.toMap());
  }

  Future<List<Section>> getSections(
    int wordbookId, {
    int? parentSectionId,
  }) async {
    final db = await _dbHelper.database;
    String whereClause;
    List<dynamic> whereArgs;

    if (parentSectionId == null) {
      whereClause = 'wordbookId = ? AND parentSectionId IS NULL';
      whereArgs = [wordbookId];
    } else {
      whereClause = 'wordbookId = ? AND parentSectionId = ?';
      whereArgs = [wordbookId, parentSectionId];
    }

    final res = await db.query(
      'sections',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'orderIndex ASC',
    );
    return res.map((e) => Section.fromMap(e)).toList();
  }

  Future<List<Section>> getAllSections(int wordbookId) async {
    final db = await _dbHelper.database;
    final res = await db.query(
      'sections',
      where: 'wordbookId = ?',
      whereArgs: [wordbookId],
      orderBy: 'orderIndex ASC',
    );
    return res.map((e) => Section.fromMap(e)).toList();
  }

  Future<int> updateSection(Section section) async {
    final db = await _dbHelper.database;
    return db.update(
      'sections',
      section.toMap(),
      where: 'id = ?',
      whereArgs: [section.id],
    );
  }

  Future<int> deleteSection(int id) async {
    final db = await _dbHelper.database;
    return db.delete('sections', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteSections(List<int> ids) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (final id in ids) {
      batch.delete('sections', where: 'id = ?', whereArgs: [id]);
    }

    await batch.commit(noResult: true);
  }

  Future<void> updateSectionsVisibility(List<int> ids, bool isVisible) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (final id in ids) {
      batch.update(
        'sections',
        {'isVisible': isVisible ? 1 : 0},
        where: 'id = ?',
        whereArgs: [id],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> reorderSections(List<Section> sections) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (int i = 0; i < sections.length; i++) {
      final section = sections[i];
      batch.update(
        'sections',
        {'orderIndex': i},
        where: 'id = ?',
        whereArgs: [section.id],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> duplicateSection(
    int sectionId,
    int? newWordbookId,
    int? parentSectionId,
  ) async {
    final db = await _dbHelper.database;
    final oldSectionMap = await db.query(
      'sections',
      where: 'id = ?',
      whereArgs: [sectionId],
    );
    if (oldSectionMap.isNotEmpty) {
      final oldSection = Section.fromMap(oldSectionMap.first);

      // 最大のorderIndexを取得
      final maxOrderResult = await db.rawQuery(
        'SELECT MAX(orderIndex) as maxOrder FROM sections WHERE wordbookId = ? AND (parentSectionId = ? OR (parentSectionId IS NULL AND ? IS NULL))',
        [
          newWordbookId ?? oldSection.wordbookId,
          parentSectionId,
          parentSectionId,
        ],
      );
      final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;

      final newSectionId = await db.insert('sections', {
        'wordbookId': newWordbookId ?? oldSection.wordbookId,
        'parentSectionId': parentSectionId ?? oldSection.parentSectionId,
        'title': '${oldSection.title}_copy',
        'isVisible': oldSection.isVisible ? 1 : 0,
        'orderIndex': maxOrder + 1,
      });

      // Duplicate words
      final words = await db.query(
        'words',
        where: 'sectionId = ?',
        whereArgs: [sectionId],
      );
      for (final w in words) {
        await db.insert('words', {
          'wordbookId': newWordbookId ?? w['wordbookId'],
          'sectionId': newSectionId,
          'term': w['term'],
          'meaning': w['meaning'],
          'question': w['question'],
          'memo': w['memo'],
          'isVisible': w['isVisible'],
          'orderIndex': w['orderIndex'],
        });
      }

      // Duplicate dummy options
      final dummyOptions = await db.query(
        'dummy_options',
        where: 'sectionId = ?',
        whereArgs: [sectionId],
      );

      for (final option in dummyOptions) {
        await db.insert('dummy_options', {
          'wordbookId': newWordbookId ?? option['wordbookId'],
          'sectionId': newSectionId,
          'optionText': option['optionText'],
        });
      }

      // Duplicate child sections (recursive)
      final childSections = await db.query(
        'sections',
        where: 'parentSectionId = ?',
        whereArgs: [sectionId],
      );
      for (final cs in childSections) {
        await duplicateSection(
          cs['id']! as int,
          newWordbookId ?? oldSection.wordbookId,
          newSectionId,
        );
      }
    }
  }

  Future<void> duplicateSections(
    List<int> ids,
    int? newWordbookId,
    int? parentSectionId,
  ) async {
    for (final id in ids) {
      await duplicateSection(id, newWordbookId, parentSectionId);
    }
  }

  Future<void> moveSections(
    List<int> ids,
    int newWordbookId,
    int? newParentSectionId,
  ) async {
    final db = await _dbHelper.database;

    // 最大のorderIndexを取得
    final maxOrderResult = await db.rawQuery(
      'SELECT MAX(orderIndex) as maxOrder FROM sections WHERE wordbookId = ? AND (parentSectionId = ? OR (parentSectionId IS NULL AND ? IS NULL))',
      [newWordbookId, newParentSectionId, newParentSectionId],
    );
    final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;

    int orderIndex = maxOrder + 1;

    for (final id in ids) {
      await db.update(
        'sections',
        {
          'wordbookId': newWordbookId,
          'parentSectionId': newParentSectionId,
          'orderIndex': orderIndex++,
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      // 子セクションも移動
      await _moveChildSections(id, newWordbookId);

      // セクションに属する単語も移動
      await db.update(
        'words',
        {'wordbookId': newWordbookId},
        where: 'sectionId = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> _moveChildSections(int parentId, int newWordbookId) async {
    final db = await _dbHelper.database;

    // 親セクションに属するすべての子セクションを取得
    final childSections = await db.query(
      'sections',
      where: 'parentSectionId = ?',
      whereArgs: [parentId],
    );

    for (final cs in childSections) {
      final childId = cs['id']! as int;

      // 子セクションのwordbookIdを更新
      await db.update(
        'sections',
        {'wordbookId': newWordbookId},
        where: 'id = ?',
        whereArgs: [childId],
      );

      // 子セクションに属する単語も移動
      await db.update(
        'words',
        {'wordbookId': newWordbookId},
        where: 'sectionId = ?',
        whereArgs: [childId],
      );

      // 再帰的に子セクションの子も移動
      await _moveChildSections(childId, newWordbookId);
    }
  }

  Future<Map<int, int>> getSectionStats(int wordbookId) async {
    final db = await _dbHelper.database;
    final result = <int, int>{};

    final sections = await getAllSections(wordbookId);

    for (final section in sections) {
      if (section.id != null) {
        final wordCount = await db.rawQuery(
          'SELECT COUNT(*) as count FROM words WHERE sectionId = ?',
          [section.id],
        );

        result[section.id!] = wordCount.first['count'] as int? ?? 0;
      }
    }

    return result;
  }
}
