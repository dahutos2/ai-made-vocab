import 'package:material_ui/material_ui.dart';
import '../../data/models/section.dart';
import '../../data/models/wordbook.dart';

class MoveItemsDialog extends StatefulWidget {
  const MoveItemsDialog({
    required this.title,
    required this.wordbooks,
    required this.selectedCount,
    super.key,
    this.initialWordbookId,
    this.sections = const [],
    this.initialSectionId,
  });

  final String title;
  final List<Wordbook> wordbooks;
  final int selectedCount;
  final int? initialWordbookId;
  final List<Section> sections;
  final int? initialSectionId;

  @override
  State<MoveItemsDialog> createState() => _MoveItemsDialogState();
}

class _MoveItemsDialogState extends State<MoveItemsDialog> {
  late int? _selectedWordbookId;
  late int? _selectedSectionId;

  @override
  void initState() {
    super.initState();
    _selectedWordbookId = widget.initialWordbookId;
    _selectedSectionId = widget.initialSectionId;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.selectedCount}件の項目を移動します'),
            const SizedBox(height: 16),
            const Text('移動先の単語帳:'),
            DropdownButton<int>(
              isExpanded: true,
              value: _selectedWordbookId,
              items:
                  widget.wordbooks.map((wordbook) {
                    return DropdownMenuItem<int>(
                      value: wordbook.id,
                      child: Text(wordbook.title),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedWordbookId = value;
                  // 単語帳が変更されたらセクションの選択をリセット
                  _selectedSectionId = null;
                });
              },
            ),
            if (widget.sections.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('移動先のセクション:'),
              DropdownButton<int?>(
                isExpanded: true,
                value: _selectedSectionId,
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('(セクションなし)'),
                  ),
                  ...widget.sections.map((section) {
                    return DropdownMenuItem<int?>(
                      value: section.id,
                      child: Text(section.title),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedSectionId = value;
                  });
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('キャンセル'),
        ),
        ElevatedButton(
          onPressed:
              _selectedWordbookId == null
                  ? null
                  : () {
                    Navigator.of(context).pop({
                      'wordbookId': _selectedWordbookId,
                      'sectionId': _selectedSectionId,
                    });
                  },
          child: const Text('移動'),
        ),
      ],
    );
  }
}
