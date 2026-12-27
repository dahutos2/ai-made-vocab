import 'package:material_ui/material_ui.dart';

class CustomSearchBar extends StatefulWidget {
  const CustomSearchBar({
    required this.onChanged,
    super.key,
    this.hintText = '検索',
    this.debounceTime = const Duration(milliseconds: 300),
  });

  final void Function(String) onChanged;
  final String hintText;
  final Duration debounceTime;

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();
  String _searchText = '';
  bool _showClearButton = false;
  Future<void>? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = _controller.text.isNotEmpty;
    if (_showClearButton != hasText) {
      setState(() {
        _showClearButton = hasText;
      });
    }

    if (_searchText != _controller.text) {
      _searchText = _controller.text;

      // デバウンス処理
      if (_debounce != null) {
        _debounce = null;
      }

      _debounce = Future.delayed(widget.debounceTime, () {
        if (_searchText == _controller.text) {
          widget.onChanged(_searchText);
        }
      });
    }
  }

  void _clearSearch() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: const Icon(Icons.search),
          suffixIcon:
              _showClearButton
                  ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: _clearSearch,
                  )
                  : null,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8.0)),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
        ),
        textInputAction: TextInputAction.search,
        onSubmitted: widget.onChanged,
      ),
    );
  }
}
