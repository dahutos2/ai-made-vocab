import '../db/database_helper.dart';
import '../models/quiz_settings.dart';

class QuizSettingsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> saveQuizSettings(QuizSettings settings) async {
    final db = await _dbHelper.database;

    // 既存の設定を確認
    String whereClause = '';
    final List<dynamic> whereArgs = [];

    if (settings.wordbookId != null) {
      whereClause += 'wordbookId = ?';
      whereArgs.add(settings.wordbookId);

      if (settings.sectionId != null) {
        whereClause += ' AND sectionId = ?';
        whereArgs.add(settings.sectionId);
      } else {
        whereClause += ' AND sectionId IS NULL';
      }
    }

    final existingSettings = await db.query(
      'quiz_settings',
      where: whereClause,
      whereArgs: whereArgs,
    );

    if (existingSettings.isNotEmpty) {
      // 既存の設定を更新
      final existingId = existingSettings.first['id']! as int;
      return db.update(
        'quiz_settings',
        settings.copyWith(id: existingId).toMap(),
        where: 'id = ?',
        whereArgs: [existingId],
      );
    } else {
      // 新しい設定を作成
      return db.insert('quiz_settings', settings.toMap());
    }
  }

  Future<QuizSettings?> getQuizSettings({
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
      'quiz_settings',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
    );

    if (res.isNotEmpty) {
      return QuizSettings.fromMap(res.first);
    }

    // デフォルト設定を返す
    return QuizSettings(wordbookId: wordbookId, sectionId: sectionId);
  }

  Future<int> deleteQuizSettings(int id) async {
    final db = await _dbHelper.database;
    return db.delete('quiz_settings', where: 'id = ?', whereArgs: [id]);
  }
}
