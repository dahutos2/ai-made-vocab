import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_routes.dart';
import '../../utils/logger.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Logger.info('設定画面表示');

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'ここで問題/単語の表示形式や\nインポート/エクスポート、UI設定などを行います。\n',
              textAlign: TextAlign.left,
            ),
            ListTile(
              leading: const Icon(Icons.import_export),
              title: const Text('インポート/エクスポート'),
              subtitle: const Text('CSVファイルでデータのやり取りを行います'),
              onTap: () => context.push(AppRoutes.importExport),
            ),
            ListTile(
              leading: const Icon(Icons.quiz),
              title: const Text('クイズ設定'),
              subtitle: const Text('クイズの出題方法や難易度を設定します'),
              onTap: () => context.push(AppRoutes.quizSettings),
            ),
            ListTile(
              leading: const Icon(Icons.format_list_bulleted),
              title: const Text('ダミー選択肢管理'),
              subtitle: const Text('4択問題で使用するダミー選択肢を管理します'),
              onTap: () => context.push(AppRoutes.dummyOption),
            ),
            const SizedBox(height: 20),
            const Text('※アプリの詳細設定などをここに追加してください。', textAlign: TextAlign.left),
          ],
        ),
      ),
    );
  }
}
