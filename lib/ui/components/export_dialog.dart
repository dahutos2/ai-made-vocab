import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class ExportDialog extends StatelessWidget {
  const ExportDialog({required this.title, required this.filePath, super.key});

  final String title;
  final String filePath;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('エクスポートが完了しました。'),
          const SizedBox(height: 8),
          Text('ファイル: $filePath', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 16),
          const Text('以下の方法でファイルを共有できます:'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('パスをコピー'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: filePath));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('パスをクリップボードにコピーしました')),
                  );
                  Navigator.of(context).pop();
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('共有'),
                onPressed: () {
                  SharePlus.instance.share(
                    ShareParams(
                      files: [XFile(filePath)],
                      subject: 'Vocabulary Note App - エクスポートファイル',
                    ),
                  );
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('閉じる'),
        ),
      ],
    );
  }
}
