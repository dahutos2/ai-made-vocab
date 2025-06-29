/// アプリケーションのルート定数を定義するクラス
class AppRoutes {
  // プライベートコンストラクタでインスタンス化を防止
  AppRoutes._();

  // メインページ
  static const String home = '/';
  static const String wordList = '/words';
  static const String sectionList = '/sections';

  // クイズ関連
  static const String quizSettings = '/quizSettings';
  static const String quiz = '/quiz';
  static const String quizResult = '/quizResult';

  // 設定関連
  static const String settings = '/settings';
  static const String importExport = '/importExport';
  static const String dummyOption = '/dummyOption';

  // セクション管理
  static const String sectionManagement = '/sectionManagement';
}
