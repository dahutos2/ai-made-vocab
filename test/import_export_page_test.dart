import 'package:ai_made_vocab/data/models/section.dart';
import 'package:ai_made_vocab/data/models/wordbook.dart';
import 'package:ai_made_vocab/providers/section_provider.dart';
import 'package:ai_made_vocab/providers/wordbook_provider.dart';
import 'package:ai_made_vocab/ui/pages/import_export_page.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Wordbooks extends WordbookListNotifier {
  @override
  Future<List<Wordbook>> build() async => [
    Wordbook(id: 1, title: '英語', isVisible: true),
  ];

  @override
  Future<void> fetchWordbooks({String? keyword}) async {}
}

class _Sections extends SectionListNotifier {
  @override
  Future<List<Section>> build(int arg) async => [];

  @override
  Future<List<Section>> fetchSections() async => [];
}

class _CancelledPicker extends FilePickerPlatform {
  int requests = 0;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    expect(type, FileType.custom);
    expect(allowedExtensions, ['csv']);
    requests++;
    return null;
  }
}

void main() {
  testWidgets('CSVの単一選択をキャンセルしても同じ単語帳で再試行できる', (tester) async {
    final original = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = original);
    final picker = _CancelledPicker();
    FilePickerPlatform.instance = picker;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wordbookListProvider.overrideWith(_Wordbooks.new),
          sectionListProvider.overrideWith(_Sections.new),
        ],
        child: const MaterialApp(home: ImportExportPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<Wordbook>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('英語').last);
    await tester.pumpAndSettle();
    for (var attempt = 1; attempt <= 2; attempt++) {
      await tester.tap(find.text('CSVインポート'));
      await tester.pumpAndSettle();
      expect(picker.requests, attempt);
      expect(find.text('ファイルが選択されませんでした'), findsOneWidget);
    }
  });
}
