import 'package:ai_made_vocab/config/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('カードにライト・ダーク両方のテーマを適用できる', (tester) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        MaterialApp(theme: theme, home: const Card(child: Text('単語'))),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Card));
      expect(Theme.of(context).brightness, theme.brightness);
      expect(CardTheme.of(context).shape, isA<RoundedRectangleBorder>());
    }
  });
}
