import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/dummy_option.dart';
import '../../data/models/section.dart';
import '../../data/models/wordbook.dart';
import '../../providers/dummy_option_provider.dart';
import '../../providers/section_provider.dart';
import '../../providers/wordbook_provider.dart';
import '../../ui/components/custom_search_bar.dart';
import '../../ui/components/error_display.dart';
import '../../ui/components/feedback_manager.dart';
import '../../ui/components/loading_indicator.dart';

class DummyOptionPage extends ConsumerStatefulWidget {
  const DummyOptionPage({super.key});

  @override
  ConsumerState<DummyOptionPage> createState() => _DummyOptionPageState();
}

class _DummyOptionPageState extends ConsumerState<DummyOptionPage> {
  Wordbook? _selectedWordbook;
  Section? _selectedSection;
  final TextEditingController _optionController = TextEditingController();
  final List<int> _selectedOptions = [];
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(wordbookListProvider.notifier).fetchWordbooks();
    });
  }

  @override
  void dispose() {
    _optionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wordbooksAsync = ref.watch(wordbookListProvider);
    final dummyOptionsAsync = ref.watch(
      dummyOptionsProvider((
        wordbookId: _selectedWordbook?.id,
        sectionId: _selectedSection?.id,
      )),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('ダミー選択肢管理'),
        actions: [
          if (_selectedOptions.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelectedOptions,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildWordbookSelector(wordbooksAsync),
                if (_selectedWordbook != null) _buildSectionSelector(),
                const SizedBox(height: 16),
                _buildAddOptionForm(),
                const SizedBox(height: 8),
                _buildSearchBar(),
              ],
            ),
          ),
          Expanded(
            child: dummyOptionsAsync.when(
              data: (options) {
                final filteredOptions = _filterOptions(options);
                return _buildOptionsList(filteredOptions);
              },
              loading: () => const AppLoadingIndicator(),
              error: (err, stack) => ErrorDisplay(errorMessage: err.toString()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordbookSelector(AsyncValue<List<Wordbook>> wordbooksAsync) {
    return wordbooksAsync.when(
      data: (wordbooks) {
        final visibleWordbooks = wordbooks.where((wb) => wb.isVisible).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('単語帳を選択', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<Wordbook>(
              initialValue: _selectedWordbook,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              hint: const Text('単語帳を選択してください'),
              isExpanded: true,
              items:
                  visibleWordbooks.map((wb) {
                    return DropdownMenuItem<Wordbook>(
                      value: wb,
                      child: Text(wb.title),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedWordbook = value;
                  _selectedSection = null;
                  _selectedOptions.clear();
                });
                if (value != null) {
                  ref
                      .read(sectionListProvider(value.id!).notifier)
                      .fetchSections();
                }
              },
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => ErrorDisplay(errorMessage: err.toString()),
    );
  }

  Widget _buildSectionSelector() {
    if (_selectedWordbook == null) return const SizedBox.shrink();

    final sectionsAsync = ref.watch(
      sectionListProvider(_selectedWordbook!.id!),
    );

    return sectionsAsync.when(
      data: (sections) {
        final visibleSections = sections.where((s) => s.isVisible).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              'セクションを選択 (任意)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<Section?>(
              initialValue: _selectedSection,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              hint: const Text('すべてのセクション'),
              isExpanded: true,
              items: [
                const DropdownMenuItem<Section?>(
                  value: null,
                  child: Text('すべてのセクション'),
                ),
                ...visibleSections.map((s) {
                  return DropdownMenuItem<Section?>(
                    value: s,
                    child: Text(s.title),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedSection = value;
                  _selectedOptions.clear();
                });
              },
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => ErrorDisplay(errorMessage: err.toString()),
    );
  }

  Widget _buildAddOptionForm() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _optionController,
            decoration: const InputDecoration(
              labelText: '新しいダミー選択肢',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _selectedWordbook != null ? _addOption : null,
          child: const Text('追加'),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return CustomSearchBar(
      hintText: 'ダミー選択肢検索',
      onChanged: (value) {
        setState(() {
          _searchKeyword = value;
        });
      },
    );
  }

  List<DummyOption> _filterOptions(List<DummyOption> options) {
    if (_searchKeyword.isEmpty) return options;

    return options.where((option) {
      return option.optionText.toLowerCase().contains(
        _searchKeyword.toLowerCase(),
      );
    }).toList();
  }

  Widget _buildOptionsList(List<DummyOption> options) {
    if (options.isEmpty) {
      return const Center(child: Text('ダミー選択肢がありません'));
    }

    return ListView.builder(
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        return ListTile(
          title: Text(option.optionText),
          leading: Checkbox(
            value: _selectedOptions.contains(option.id),
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  _selectedOptions.add(option.id!);
                } else {
                  _selectedOptions.remove(option.id);
                }
              });
            },
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteOption(option.id!),
          ),
        );
      },
    );
  }

  Future<void> _addOption() async {
    if (_optionController.text.isEmpty) return;
    if (_selectedWordbook == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('単語帳が選択されていません')));
      return;
    }

    final dummyOptionAction = ref.read(dummyOptionActionProvider);
    await dummyOptionAction.createDummyOption(
      DummyOption(
        optionText: _optionController.text,
        wordbookId: _selectedWordbook!.id,
        sectionId: _selectedSection?.id,
      ),
    );

    _optionController.clear();
    // ignore: use_build_context_synchronously
    FeedbackManager.showSuccess(context, 'ダミー選択肢を追加しました');
  }

  Future<void> _deleteOption(int id) async {
    final dummyOptionAction = ref.read(dummyOptionActionProvider);
    await dummyOptionAction.deleteDummyOption(id);
    // ignore: use_build_context_synchronously
    FeedbackManager.showSuccess(context, 'ダミー選択肢を削除しました');
  }

  Future<void> _deleteSelectedOptions() async {
    if (_selectedOptions.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('ダミー選択肢の削除'),
            content: Text('${_selectedOptions.length}件のダミー選択肢を削除しますか？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('キャンセル'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('削除'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final dummyOptionAction = ref.read(dummyOptionActionProvider);
      await dummyOptionAction.deleteDummyOptions(_selectedOptions);
      setState(() {
        _selectedOptions.clear();
      });
      FeedbackManager.showSuccess(
        // ignore: use_build_context_synchronously
        context,
        '${_selectedOptions.length}件のダミー選択肢を削除しました',
      );
    }
  }
}
