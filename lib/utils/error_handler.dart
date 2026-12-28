import 'package:material_ui/material_ui.dart';

import '../ui/components/feedback_manager.dart';
import 'logger.dart';

/// アプリケーション全体でのエラーハンドリングを担当するユーティリティクラス
class ErrorHandler {
  /// データベース関連のエラーを処理
  static void handleDatabaseError(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    Logger.error('データベースエラーが発生しました', error, stackTrace);
    FeedbackManager.showError(context, 'データベース操作中にエラーが発生しました。後でもう一度お試しください。');
  }

  /// ネットワーク関連のエラーを処理
  static void handleNetworkError(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    Logger.error('ネットワークエラーが発生しました', error, stackTrace);
    FeedbackManager.showError(context, 'ネットワーク接続に問題があります。接続を確認して再試行してください。');
  }

  /// 一般的なエラーを処理
  static void handleGeneralError(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    Logger.error('一般エラーが発生しました', error, stackTrace);
    FeedbackManager.showError(context, '予期しないエラーが発生しました。後でもう一度お試しください。');
  }

  /// 入力検証エラーを処理
  static void handleValidationError(BuildContext context, String message) {
    Logger.warning('入力検証エラー: $message');
    FeedbackManager.showError(context, message);
  }

  /// エラーの種類に基づいて適切なハンドラーを選択
  static void handleError(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (error.toString().contains('database') ||
        error.toString().contains('sql')) {
      handleDatabaseError(context, error, stackTrace);
    } else if (error.toString().contains('network') ||
        error.toString().contains('socket') ||
        error.toString().contains('connection')) {
      handleNetworkError(context, error, stackTrace);
    } else {
      handleGeneralError(context, error, stackTrace);
    }
  }
}
