import 'package:material_ui/material_ui.dart';

class ReorderableItemList<T> extends StatelessWidget {
  const ReorderableItemList({
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    super.key,
  });

  final List<T> items;
  final void Function(int oldIndex, int newIndex) onReorder;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return itemBuilder(context, item, index);
      },
      onReorderItem: onReorder,
    );
  }
}
