import '../db/database_helper.dart';
import '../models/dummy_option.dart';

class DummyOptionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> createDummyOption(DummyOption option) async {
    final db = await _dbHelper.database;
    return db.insert('dummy_options', option.toMap());
  }

  Future<List<DummyOption>> getDummyOptions({
    int? wordbookId,
    int? sectionId,
  }) async {
    final db = await _dbHelper.database;

    String whereClause = '';
    final List<dynamic> whereArgs = [];

    if (wordbookId != null) {
      whereClause += 'wordbookId = ?';
      whereArgs.add(wordbookId);

      if (sectionId != null) {
        whereClause += ' AND sectionId = ?';
        whereArgs.add(sectionId);
      } else {
        whereClause += ' AND sectionId IS NULL';
      }
    } else if (sectionId != null) {
      whereClause += 'sectionId = ?';
      whereArgs.add(sectionId);
    }

    final res = await db.query(
      'dummy_options',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
    );

    return res.map((e) => DummyOption.fromMap(e)).toList();
  }

  Future<int> updateDummyOption(DummyOption option) async {
    final db = await _dbHelper.database;
    return db.update(
      'dummy_options',
      option.toMap(),
      where: 'id = ?',
      whereArgs: [option.id],
    );
  }

  Future<int> deleteDummyOption(int id) async {
    final db = await _dbHelper.database;
    return db.delete('dummy_options', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteDummyOptions(List<int> ids) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (final id in ids) {
      batch.delete('dummy_options', where: 'id = ?', whereArgs: [id]);
    }

    await batch.commit(noResult: true);
  }

  Future<List<String>> getRandomDummyOptions({
    required int wordbookId,
    required int count,
    int? sectionId,
    List<String> excludeOptions = const [],
  }) async {
    final db = await _dbHelper.database;

    // まず、セクション固有のダミーオプションを取得
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (sectionId != null) {
      whereClause = 'sectionId = ?';
      whereArgs = [sectionId];
    } else {
      whereClause = 'wordbookId = ? AND sectionId IS NULL';
      whereArgs = [wordbookId];
    }

    if (excludeOptions.isNotEmpty) {
      final placeholders = List.filled(excludeOptions.length, '?').join(', ');
      whereClause += ' AND optionText NOT IN ($placeholders)';
      whereArgs.addAll(excludeOptions);
    }

    var res = await db.query(
      'dummy_options',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'RANDOM()',
      limit: count,
    );

    final options = res.map((e) => e['optionText']! as String).toList();

    // セクション固有のダミーオプションが足りない場合は、単語帳全体のダミーオプションも取得
    if (options.length < count && sectionId != null) {
      final remainingCount = count - options.length;
      final allExcludeOptions = [...excludeOptions, ...options];

      whereClause = 'wordbookId = ? AND sectionId IS NULL';
      whereArgs = [wordbookId];

      if (allExcludeOptions.isNotEmpty) {
        final placeholders = List.filled(
          allExcludeOptions.length,
          '?',
        ).join(', ');
        whereClause += ' AND optionText NOT IN ($placeholders)';
        whereArgs.addAll(allExcludeOptions);
      }

      res = await db.query(
        'dummy_options',
        where: whereClause,
        whereArgs: whereArgs,
        orderBy: 'RANDOM()',
        limit: remainingCount,
      );

      options.addAll(res.map((e) => e['optionText']! as String));
    }

    return options;
  }
}
