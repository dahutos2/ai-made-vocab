import '../db/database_helper.dart';
import '../models/app_settings.dart';

class AppSettingsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // 設定キーの定数
  static const String keyWordDisplayMode = 'word_display_mode';
  static const String keyThemeMode = 'theme_mode';
  static const String keyFontSize = 'font_size';
  static const String keyShowHint = 'show_hint';

  Future<int> saveSettings(AppSettings settings) async {
    final db = await _dbHelper.database;

    // 既存の設定を確認
    final existingSettings = await db.query(
      'app_settings',
      where: 'settingKey = ?',
      whereArgs: [settings.settingKey],
    );

    if (existingSettings.isNotEmpty) {
      // 既存の設定を更新
      final existingId = existingSettings.first['id']! as int;
      return db.update(
        'app_settings',
        settings.copyWith(id: existingId).toMap(),
        where: 'id = ?',
        whereArgs: [existingId],
      );
    } else {
      // 新しい設定を作成
      return db.insert('app_settings', settings.toMap());
    }
  }

  Future<AppSettings?> getSettings(String key) async {
    final db = await _dbHelper.database;

    final res = await db.query(
      'app_settings',
      where: 'settingKey = ?',
      whereArgs: [key],
    );

    if (res.isNotEmpty) {
      return AppSettings.fromMap(res.first);
    }

    return null;
  }

  Future<String?> getSettingValue(String key) async {
    final settings = await getSettings(key);
    return settings?.settingValue;
  }

  Future<int> saveSettingValue(String key, String value) async {
    return saveSettings(AppSettings(settingKey: key, settingValue: value));
  }

  Future<Map<String, String>> getAllSettings() async {
    final db = await _dbHelper.database;
    final res = await db.query('app_settings');

    final Map<String, String> settings = {};
    for (final row in res) {
      final key = row['settingKey']! as String;
      final value = row['settingValue']! as String;
      settings[key] = value;
    }

    return settings;
  }

  Future<int> deleteSettings(String key) async {
    final db = await _dbHelper.database;
    return db.delete('app_settings', where: 'settingKey = ?', whereArgs: [key]);
  }

  // 単語表示モードの取得（デフォルト: 'card'）
  Future<String> getWordDisplayMode() async {
    final value = await getSettingValue(keyWordDisplayMode);
    return value ?? 'card';
  }

  // テーマモードの取得（デフォルト: 'system'）
  Future<String> getThemeMode() async {
    final value = await getSettingValue(keyThemeMode);
    return value ?? 'system';
  }

  // フォントサイズの取得（デフォルト: 'medium'）
  Future<String> getFontSize() async {
    final value = await getSettingValue(keyFontSize);
    return value ?? 'medium';
  }

  // ヒント表示の取得（デフォルト: 'true'）
  Future<bool> getShowHint() async {
    final value = await getSettingValue(keyShowHint);
    return value == null || value == 'true';
  }
}
