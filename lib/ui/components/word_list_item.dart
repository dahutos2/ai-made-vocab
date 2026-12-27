import 'package:material_ui/material_ui.dart';
import '../../data/models/word.dart';

class WordListItem extends StatelessWidget {
  const WordListItem({
    required this.word,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onTap,
    required this.onToggleSelection,
    required this.onMenuSelected,
    super.key,
  });

  final Word word;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onToggleSelection;
  final void Function(String) onMenuSelected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading:
          isSelectionMode
              ? Checkbox(
                value: isSelected,
                onChanged: (_) => onToggleSelection(),
              )
              : Icon(
                word.isVisible ? Icons.visibility : Icons.visibility_off,
                color: word.isVisible ? null : Colors.grey,
              ),
      title: Text(
        word.term ?? '(no term)',
        style: TextStyle(
          color: word.isVisible ? null : Colors.grey,
          decoration: word.isVisible ? null : TextDecoration.lineThrough,
        ),
      ),
      subtitle: Text(
        word.meaning ?? word.question ?? '',
        style: TextStyle(color: word.isVisible ? null : Colors.grey),
      ),
      trailing:
          isSelectionMode
              ? null
              : PopupMenuButton<String>(
                onSelected: onMenuSelected,
                itemBuilder:
                    (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('編集'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'visibility',
                        child: Row(
                          children: [
                            Icon(
                              word.isVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            const SizedBox(width: 8),
                            Text(word.isVisible ? '非表示にする' : '表示する'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'duplicate',
                        child: Row(
                          children: [
                            Icon(Icons.copy),
                            SizedBox(width: 8),
                            Text('複製'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'move',
                        child: Row(
                          children: [
                            Icon(Icons.drive_file_move),
                            SizedBox(width: 8),
                            Text('移動'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('削除', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
              ),
      onTap: isSelectionMode ? onToggleSelection : onTap,
    );
  }
}
