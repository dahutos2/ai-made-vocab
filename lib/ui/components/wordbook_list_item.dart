import 'package:material_ui/material_ui.dart';
import '../../data/models/wordbook.dart';

class WordbookListItem extends StatelessWidget {
  const WordbookListItem({
    required this.wordbook,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onTap,
    required this.onToggleSelection,
    required this.onMenuSelected,
    super.key,
    this.wordCount = 0,
  });

  final Wordbook wordbook;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onToggleSelection;
  final void Function(String) onMenuSelected;
  final int wordCount;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        wordbook.title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: wordbook.isVisible ? null : Colors.grey,
        ),
      ),
      subtitle: Text('単語数: $wordCount'),
      leading:
          isSelectionMode
              ? Checkbox(
                value: isSelected,
                onChanged: (_) => onToggleSelection(),
              )
              : Icon(
                Icons.book,
                color:
                    wordbook.isVisible
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
              ),
      trailing:
          isSelectionMode
              ? null
              : PopupMenuButton<String>(
                onSelected: onMenuSelected,
                itemBuilder:
                    (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('編集')),
                      PopupMenuItem(
                        value: 'visibility',
                        child: Text(wordbook.isVisible ? '非表示にする' : '表示する'),
                      ),
                      const PopupMenuItem(
                        value: 'duplicate',
                        child: Text('複製'),
                      ),
                      const PopupMenuItem(
                        value: 'sections',
                        child: Text('セクション管理'),
                      ),
                      const PopupMenuItem(value: 'delete', child: Text('削除')),
                    ],
              ),
      selected: isSelected,
      onTap: isSelectionMode ? onToggleSelection : onTap,
    );
  }
}
