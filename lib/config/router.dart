import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models/wordbook.dart';
import '../ui/pages/dummy_option_page.dart';
import '../ui/pages/import_export_page.dart';
import '../ui/pages/quiz_page.dart';
import '../ui/pages/quiz_result_page.dart';
import '../ui/pages/quiz_settings_page.dart';
import '../ui/pages/section_management_page.dart';
import '../ui/pages/settings_page.dart';
import '../ui/pages/word_list_page.dart';
import '../ui/pages/wordbook_list_page.dart';
import '../utils/logger.dart';
import 'app_routes.dart';

final router = GoRouter(
  initialLocation: AppRoutes.home,
  debugLogDiagnostics: true,
  observers: [GoRouterObserver()],
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const WordbookListPage(),
    ),
    GoRoute(
      path: AppRoutes.wordList,
      builder: (context, state) {
        final wordbook = state.extra as Wordbook?;
        if (wordbook == null) {
          Logger.error('単語帳データがありません');
          return const WordbookListPage();
        }
        return WordListPage(wordbook);
      },
    ),
    GoRoute(
      path: AppRoutes.sectionManagement,
      builder: (context, state) {
        final wordbook = state.extra as Wordbook?;
        if (wordbook == null) {
          Logger.error('単語帳データがありません');
          return const WordbookListPage();
        }
        return SectionManagementPage(wordbook);
      },
    ),
    GoRoute(
      path: AppRoutes.quizSettings,
      builder: (context, state) => const QuizSettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.quiz,
      builder: (context, state) => const QuizPage(),
    ),
    GoRoute(
      path: AppRoutes.quizResult,
      builder: (context, state) => const QuizResultPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.importExport,
      builder: (context, state) => const ImportExportPage(),
    ),
    GoRoute(
      path: AppRoutes.dummyOption,
      builder: (context, state) => const DummyOptionPage(),
    ),
  ],
);

/// ルーティングの監視とログ記録を行うオブザーバー
class GoRouterObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    Logger.info(
      '画面遷移: ${previousRoute?.settings.name ?? 'null'} -> ${route.settings.name}',
    );
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    Logger.info(
      '画面戻る: ${route.settings.name} -> ${previousRoute?.settings.name ?? 'null'}',
    );
  }
}
