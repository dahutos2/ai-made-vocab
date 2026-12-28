import 'package:material_ui/material_ui.dart';

class SelectionModeHeader extends StatelessWidget {
  const SelectionModeHeader({
    required this.selectedCount,
    required this.onSelectAll,
    super.key,
  });

  final int selectedCount;
  final VoidCallback onSelectAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            '$selectedCount件選択中',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: onSelectAll,
            icon: const Icon(Icons.select_all),
            label: const Text('すべて選択'),
          ),
        ],
      ),
    );
  }
}
