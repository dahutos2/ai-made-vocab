import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/db/database_helper.dart';
import '../../data/models/section.dart';
import '../../data/models/wordbook.dart';
import '../../data/repositories/word_repository.dart';
import '../../providers/section_provider.dart';
import '../../providers/word_provider.dart';
import '../../providers/wordbook_provider.dart';
import '../../ui/components/error_display.dart';
import '../../ui/components/loading_indicator.dart';
import '../../utils/csv_import_export.dart';
import '../../utils/logger.dart';

/// CSVインポート/エクスポートのUIページ
/// 複数ワードブックやセクションに対してまとめて行いたい場合は、
/// 選択UIなどを拡張し、リストで対応するなど必要に応じて調整して下さい。
class ImportExportPage extends ConsumerStatefulWidget {
  const ImportExportPage({super.key});

  @override
  ConsumerState<ImportExportPage> createState() => _ImportExportPageState();
}

class _ImportExportPageState extends ConsumerState<ImportExportPage> {
  Wordbook? _selectedWordbook;
  Section? _selectedSection;
  final _csvHandler = CSVImporterExporter();
  final _wordRepo = WordRepository(DatabaseHelper.instance);

  String _statusMessage = '';
  bool _exportInProgress = false;
  bool _importInProgress = false;
  File? _lastExportedFile;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(wordbookListProvider.notifier).fetchWordbooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final wordbooksAsync = ref.watch(wordbookListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CSVインポート/エクスポート')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWordbookSelector(wordbooksAsync),
            if (_selectedWordbook != null) _buildSectionSelector(),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.file_upload),
                    label: const Text('CSVインポート'),
                    onPressed:
                        _importInProgress || _selectedWordbook == null
                            ? null
                            : _onImportPressed,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.file_download),
                    label: const Text('CSVエクスポート'),
                    onPressed:
                        _exportInProgress || _selectedWordbook == null
                            ? null
                            : _onExportPressed,
                  ),
                ),
              ],
            ),
            if (_lastExportedFile != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('エクスポートしたCSVを共有'),
                onPressed: _onSharePressed,
              ),
            ],
            const SizedBox(height: 16),
            if (_importInProgress || _exportInProgress)
              const Center(child: CircularProgressIndicator())
            else
              Text(
                _statusMessage,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              '※ インポート：CSVを読み込み、選択した単語帳/セクションに一括追加します。\n'
              '※ エクスポート：選択した単語帳/セクション内の単語をCSVで出力します。\n'
              '※ 共有：エクスポートしたCSVファイルをメールやメッセージアプリで共有できます。',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordbookSelector(AsyncValue<List<Wordbook>> wordbooksAsync) {
    return wordbooksAsync.when(
      data: (wordbooks) {
        final visibleWordbooks = wordbooks.where((wb) => wb.isVisible).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('単語帳を選択', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<Wordbook>(
              initialValue: _selectedWordbook,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              hint: const Text('単語帳を選択してください'),
              isExpanded: true,
              items:
                  visibleWordbooks.map((wb) {
                    return DropdownMenuItem<Wordbook>(
                      value: wb,
                      child: Text(wb.title),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedWordbook = value;
                  _selectedSection = null;
                  _lastExportedFile = null;
                  _statusMessage = '';
                });
                if (value != null) {
                  ref
                      .read(sectionListProvider(value.id!).notifier)
                      .fetchSections();
                }
              },
            ),
          ],
        );
      },
      loading: () => const AppLoadingIndicator(),
      error: (err, stack) => ErrorDisplay(errorMessage: err.toString()),
    );
  }

  Widget _buildSectionSelector() {
    if (_selectedWordbook == null) return const SizedBox.shrink();

    final sectionsAsync = ref.watch(
      sectionListProvider(_selectedWordbook!.id!),
    );

    return sectionsAsync.when(
      data: (sections) {
        final visibleSections = sections.where((s) => s.isVisible).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              'セクションを選択 (任意)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<Section?>(
              initialValue: _selectedSection,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              hint: const Text('すべてのセクション'),
              isExpanded: true,
              items: [
                const DropdownMenuItem<Section?>(
                  value: null,
                  child: Text('すべてのセクション'),
                ),
                ...visibleSections.map((s) {
                  return DropdownMenuItem<Section?>(
                    value: s,
                    child: Text(s.title),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedSection = value;
                  _lastExportedFile = null;
                  _statusMessage = '';
                });
              },
            ),
          ],
        );
      },
      loading: () => const AppLoadingIndicator(),
      error: (err, stack) => ErrorDisplay(errorMessage: err.toString()),
    );
  }

  Future<void> _onImportPressed() async {
    if (_selectedWordbook == null) {
      _showStatus('単語帳が選択されていません');
      return;
    }

    setState(() {
      _importInProgress = true;
      _statusMessage = 'インポート中...';
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      if (result == null || result.files.isEmpty) {
        _showStatus('ファイルが選択されませんでした');
        return;
      }
      final filePath = result.files.single.path;
      if (filePath == null) {
        _showStatus('ファイルパスを取得できませんでした');
        return;
      }
      final file = File(filePath);
      final importedWords = await _csvHandler.importWordsFromCSV(
        file,
        _selectedWordbook!.id!,
        sectionId: _selectedSection?.id,
      );

      // DBに登録
      for (final w in importedWords) {
        await _wordRepo.createWord(w);
      }

      // Providerで再読み込み
      await ref
          .read(
            wordListProvider(
              WordFilter(
                wordbookId: _selectedWordbook!.id!,
                sectionId: _selectedSection?.id,
              ),
            ).notifier,
          )
          .fetchWords();

      _showStatus(
        'インポートが完了しました。(${importedWords.length} 件)\n'
        '単語帳: ${_selectedWordbook!.title}'
        '${_selectedSection != null ? '\nセクション: ${_selectedSection!.title}' : ''}',
      );
    } catch (e) {
      _showStatus('インポート失敗: $e');
      Logger.error('CSVインポート失敗', e);
    } finally {
      setState(() {
        _importInProgress = false;
      });
    }
  }

  Future<void> _onExportPressed() async {
    if (_selectedWordbook == null) {
      _showStatus('単語帳が選択されていません');
      return;
    }

    setState(() {
      _exportInProgress = true;
      _statusMessage = 'エクスポート中...';
    });

    try {
      // 選択された単語帳/セクション内の単語を取得
      final words = await _wordRepo.getWords(
        wordbookId: _selectedWordbook!.id!,
        sectionId: _selectedSection?.id,
      );

      if (words.isEmpty) {
        _showStatus('エクスポートする単語がありません');
        return;
      }

      // ファイル名の生成
      String fileName =
          'Export_${_selectedWordbook!.title.replaceAll(' ', '_')}';
      if (_selectedSection != null) {
        fileName += '_${_selectedSection!.title.replaceAll(' ', '_')}';
      }

      // CSVを書き出し
      final file = await _csvHandler.exportWordsToCSV(words, fileName);
      setState(() {
        _lastExportedFile = file;
      });

      _showStatus(
        'エクスポート完了: ${file.path}\n'
        '(${words.length} 件の単語を出力)\n'
        '「エクスポートしたCSVを共有」ボタンから他のユーザーと共有できます',
      );
    } catch (e) {
      _showStatus('エクスポート失敗: $e');
      Logger.error('CSVエクスポート失敗', e);
    } finally {
      setState(() {
        _exportInProgress = false;
      });
    }
  }

  Future<void> _onSharePressed() async {
    if (_lastExportedFile == null) {
      _showStatus('共有するファイルがありません');
      return;
    }

    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(_lastExportedFile!.path)],
          text: '単語帳アプリからエクスポートした単語データです',
        ),
      );

      if (result.status == ShareResultStatus.success) {
        _showStatus('ファイルを共有しました');
      } else {
        _showStatus('共有がキャンセルされました');
      }
    } catch (e) {
      _showStatus('共有に失敗しました: $e');
      Logger.error('ファイル共有失敗', e);
    }
  }

  void _showStatus(String msg) {
    setState(() {
      _statusMessage = msg;
    });
  }
}
