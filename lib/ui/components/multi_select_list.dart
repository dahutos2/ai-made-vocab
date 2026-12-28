import 'package:material_ui/material_ui.dart';

class MultiSelectList<T> extends StatelessWidget {
  const MultiSelectList({
    required this.items,
    required this.selectedIds,
    required this.getItemId,
    required this.onToggleSelection,
    required this.itemBuilder,
    super.key,
  });

  final List<T> items;
  final List<int> selectedIds;
  final int Function(T item) getItemId;
  final void Function(int id) onToggleSelection;
  final Widget Function(
    BuildContext context,
    T item,
    bool isSelected,
    int index,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final id = getItemId(item);
        final isSelected = selectedIds.contains(id);
        return itemBuilder(context, item, isSelected, index);
      },
    );
  }
}
