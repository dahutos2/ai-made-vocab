class AppConstants {
  // DB関連
  static const String dbName = 'vocabulary_note.db';
  static const int dbVersion = 2;

  // 設定キー
  static const String keyWordDisplayMode = 'word_display_mode';
  static const String keyThemeMode = 'theme_mode';
  static const String keyFontSize = 'font_size';
  static const String keyShowHint = 'show_hint';

  // デフォルト値
  static const int defaultQuestionCount = 10;
  static const int maxQuestionCount = 100;
  static const int maxTimeLimit = 300;

  // アニメーション
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);

  // UI関連
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 12.0;
  static const double defaultElevation = 2.0;
}
