import 'package:ai_made_vocab/ui/components/reorderable_item_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('先頭から末尾、末尾から先頭へ移動できる', (tester) async {
    final items = ['A', 'B', 'C'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder:
                (context, setState) => ReorderableItemList<String>(
                  items: items,
                  itemBuilder:
                      (_, item, _) => SizedBox(
                        key: ValueKey(item),
                        height: 60,
                        child: Text(item),
                      ),
                  onReorder: (from, to) {
                    setState(() => items.insert(to, items.removeAt(from)));
                  },
                ),
          ),
        ),
      ),
    );

    Future<void> move(double distance) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      for (var step = 0; step < 6; step++) {
        await gesture.moveBy(Offset(0, distance / 6));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await move(145);
    expect(items, ['B', 'C', 'A']);
    await move(-145);
    expect(items, ['A', 'B', 'C']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
