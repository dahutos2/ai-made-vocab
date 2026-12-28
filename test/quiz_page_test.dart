import 'package:ai_made_vocab/data/models/word.dart';
import 'package:ai_made_vocab/data/repositories/word_repository.dart'
    show WordRepository;
import 'package:ai_made_vocab/providers/dummy_option_provider.dart';
import 'package:ai_made_vocab/providers/quiz_settings_provider.dart';
import 'package:ai_made_vocab/providers/word_provider.dart';
import 'package:ai_made_vocab/ui/pages/quiz_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Words extends Fake implements WordRepository {
  @override
  Future<List<Word>> getWords({
    required int wordbookId,
    int? sectionId,
    String? keyword,
    bool onlyVisible = false,
  }) async => [
    Word(id: 1, term: 'one', meaning: '一', isVisible: true),
    Word(id: 2, term: 'two', meaning: '二', isVisible: true),
  ];
}

class _Options extends Fake implements DummyOptionAction {
  @override
  Future<List<String>> getRandomDummyOptions({
    required int wordbookId,
    required int count,
    int? sectionId,
    List<String> excludeOptions = const [],
  }) async => ['三', '三', '四'];
}

void main() {
  testWidgets('選択肢を変更しても次の問題には引き継がない', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quizSettingsProvider.overrideWith((ref, filter) async => null),
          wordRepositoryProvider.overrideWithValue(_Words()),
          dummyOptionActionProvider.overrideWithValue(_Options()),
        ],
        child: const MaterialApp(home: QuizPage()),
      ),
    );
    await tester.pumpAndSettle();
    String? selected() =>
        tester
            .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
            .groupValue;
    expect(find.text('三'), findsOneWidget);
    for (final option in ['三', '四']) {
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
      expect(selected(), option);
    }
    await tester.tap(find.text('次へ'));
    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);
    expect(selected(), isNull);
  });
}
