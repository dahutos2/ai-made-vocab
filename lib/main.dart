import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'config/router.dart';
import 'config/theme.dart';
import 'utils/logger.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // アプリケーション起動時のエラーをキャッチ
  FlutterError.onError = (FlutterErrorDetails details) {
    Logger.error('アプリケーションエラー', details.exception, details.stack);
    FlutterError.presentError(details);
  };

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Logger.info('アプリケーション起動');

    return MaterialApp.router(
      title: '単語帳アプリ',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // システム設定に従う
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
