import 'dart:developer' as developer;

/// アプリケーション全体で使用するロギングユーティリティ
class Logger {
  /// 情報メッセージをログに記録
  static void info(String message) {
    developer.log(message, name: 'INFO');
  }

  /// デバッグメッセージをログに記録
  static void debug(String message) {
    developer.log(message, name: 'DEBUG');
  }

  /// 警告メッセージをログに記録
  static void warning(String message) {
    developer.log(message, name: 'WARNING');
  }

  /// エラーメッセージをログに記録
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log(message, name: 'ERROR', error: error, stackTrace: stackTrace);
  }
}
