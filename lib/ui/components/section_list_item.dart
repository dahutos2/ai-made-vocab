import 'package:material_ui/material_ui.dart';
import '../../data/models/section.dart';

class SectionListItem extends StatelessWidget {
  const SectionListItem({
    required this.section,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onTap,
    required this.onToggleSelection,
    required this.onMenuSelected,
    super.key,
    this.wordCount = 0,
  });

  final Section section;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onToggleSelection;
  final void Function(String) onMenuSelected;
  final int wordCount;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(section.title),
      subtitle: Text('単語数: $wordCount'),
      leading:
          isSelectionMode
              ? Checkbox(
                value: isSelected,
                onChanged: (_) => onToggleSelection(),
              )
              : const Icon(Icons.folder),
      trailing:
          isSelectionMode
              ? null
              : PopupMenuButton<String>(
                onSelected: onMenuSelected,
                itemBuilder:
                    (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('編集')),
                      const PopupMenuItem(value: 'delete', child: Text('削除')),
                      const PopupMenuItem(
                        value: 'duplicate',
                        child: Text('複製'),
                      ),
                      PopupMenuItem(
                        value: 'visibility',
                        child: Text(section.isVisible ? '非表示にする' : '表示する'),
                      ),
                    ],
              ),
      selected: isSelected,
      onTap: isSelectionMode ? onToggleSelection : onTap,
    );
  }
}
