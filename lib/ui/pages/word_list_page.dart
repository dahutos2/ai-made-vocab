import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_routes.dart';
import '../../data/models/section.dart';
import '../../data/models/word.dart';
import '../../data/models/wordbook.dart';
import '../../providers/section_provider.dart';
import '../../providers/word_provider.dart';
import '../../providers/wordbook_provider.dart';
import '../../ui/components/custom_search_bar.dart';
import '../../ui/components/error_display.dart';
import '../../ui/components/feedback_manager.dart';
import '../../ui/components/loading_indicator.dart';
import '../../ui/components/move_items_dialog.dart';
import '../../ui/components/multi_select_list.dart';
import '../../ui/components/reorderable_item_list.dart';
import '../../ui/components/selection_mode_header.dart';
import '../../ui/components/word_list_item.dart';
import '../../utils/logger.dart';

class WordListPage extends ConsumerStatefulWidget {
  const WordListPage(this.wordBook, {super.key});
  final Wordbook wordBook;

  @override
  ConsumerState<WordListPage> createState() => _WordListPageState();
}

class _WordListPageState extends ConsumerState<WordListPage> {
  Wordbook get wordbook => widget.wordBook;
  Section? _selectedSection;
  String _searchKeyword = '';
  bool _onlyVisible = false;
  bool _isSelectionMode = false;
  bool _isReorderMode = false;

  WordFilter get _currentFilter => WordFilter(
    wordbookId: wordbook.id!,
    sectionId: _selectedSection?.id,
    keyword: _searchKeyword,
    onlyVisible: _onlyVisible,
  );

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(sectionListProvider(wordbook.id!));
    final wordsState = ref.watch(wordListProvider(_currentFilter));
    final selectedWords = ref.watch(selectedWordsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('単語一覧 (${wordbook.title})'),
        leading:
            _isSelectionMode || _isReorderMode
                ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _cancelSelectionMode,
                )
                : null,
        actions: _buildAppBarActions(selectedWords.length),
      ),
      body: Column(
        children: [
          if (!_isReorderMode) _buildSearchBar(),
          if (!_isReorderMode) _buildSectionFilter(sectionsAsync),
          if (!_isReorderMode) _buildVisibilitySwitch(),
          if (_isSelectionMode)
            SelectionModeHeader(
              selectedCount: selectedWords.length,
              onSelectAll: _selectAll,
            ),
          Expanded(
            child: wordsState.when(
              data: (words) {
                if (words.isEmpty) {
                  return const Center(
                    child: Text('単語がありません。右下の+ボタンから作成してください。'),
                  );
                }
                return _isReorderMode
                    ? _buildReorderableList(words)
                    : _buildWordsList(words);
              },
              loading: () => const LoadingIndicator(),
              error: (err, stack) {
                Logger.error('単語一覧の取得に失敗しました', err, stack);
                return ErrorDisplay(errorMessage: err.toString());
              },
            ),
          ),
        ],
      ),
      floatingActionButton:
          !_isSelectionMode && !_isReorderMode
              ? Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FloatingActionButton(
                    heroTag: 'quiz',
                    onPressed: _startQuiz,
                    backgroundColor: Colors.orange,
                    child: const Icon(Icons.quiz),
                  ),
                  const SizedBox(width: 16),
                  FloatingActionButton(
                    heroTag: 'add',
                    onPressed: _showCreateWordDialog,
                    child: const Icon(Icons.add),
                  ),
                ],
              )
              : null,
    );
  }

  void _startQuiz() {
    Logger.info('この単語帳でクイズを開始: ${wordbook.title}');
    // クイズ設定画面に遷移
    context.push(AppRoutes.quizSettings);
  }

  List<Widget> _buildAppBarActions(int selectedCount) {
    if (_isReorderMode) {
      return [
        IconButton(
          icon: const Icon(Icons.save),
          onPressed: _saveReorderedList,
          tooltip: '並び順を保存',
        ),
      ];
    }

    if (_isSelectionMode) {
      return [
        IconButton(
          icon: const Icon(Icons.visibility),
          onPressed: selectedCount > 0 ? () => _toggleVisibility(true) : null,
          tooltip: '表示する',
        ),
        IconButton(
          icon: const Icon(Icons.visibility_off),
          onPressed: selectedCount > 0 ? () => _toggleVisibility(false) : null,
          tooltip: '非表示にする',
        ),
        IconButton(
          icon: const Icon(Icons.copy),
          onPressed: selectedCount > 0 ? _duplicateSelected : null,
          tooltip: '複製',
        ),
        IconButton(
          icon: const Icon(Icons.drive_file_move),
          onPressed: selectedCount > 0 ? _moveSelected : null,
          tooltip: '移動',
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: selectedCount == 1 ? _editSelected : null,
          tooltip: '編集',
        ),
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: selectedCount > 0 ? _deleteSelected : null,
          tooltip: '削除',
        ),
      ];
    }

    return [
      IconButton(
        icon: const Icon(Icons.sort),
        onPressed: _startReorderMode,
        tooltip: '並び替え',
      ),
      IconButton(
        icon: const Icon(Icons.select_all),
        onPressed: _startSelectionMode,
        tooltip: '複数選択',
      ),
    ];
  }

  Widget _buildSearchBar() {
    return CustomSearchBar(
      hintText: '単語検索',
      onChanged: (value) async {
        setState(() {
          _searchKeyword = value;
        });
        await ref.read(wordListProvider(_currentFilter).notifier).fetchWords();
      },
    );
  }

  Widget _buildSectionFilter(AsyncValue<List<Section>> sections) {
    return sections.when(
      data: (data) {
        return SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: const Text('すべて'),
                  selected: _selectedSection == null,
                  onSelected: (_) => _onSectionSelected(null),
                ),
              ),
              for (final s in data)
                if (s.parentSectionId == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(s.title),
                      selected: _selectedSection?.id == s.id,
                      onSelected: (_) => _onSectionSelected(s),
                    ),
                  ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(height: 50),
      error: (err, stack) {
        Logger.error('セクション一覧の取得に失敗しました', err, stack);
        return const SizedBox(height: 50);
      },
    );
  }

  Widget _buildVisibilitySwitch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Text('表示設定のみ'),
          Switch(
            value: _onlyVisible,
            onChanged: (val) async {
              setState(() {
                _onlyVisible = val;
              });
              await ref
                  .read(wordListProvider(_currentFilter).notifier)
                  .fetchWords();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWordsList(List<Word> words) {
    final selectedIds = ref.watch(selectedWordsProvider);

    return MultiSelectList<Word>(
      items: words,
      selectedIds: selectedIds,
      getItemId: (word) => word.id!,
      onToggleSelection: _toggleSelection,
      itemBuilder: (context, word, isSelected, _) {
        return WordListItem(
          word: word,
          isSelected: isSelected,
          isSelectionMode: _isSelectionMode,
          onTap: () => _showWordDetails(word),
          onToggleSelection: () => _toggleSelection(word.id!),
          onMenuSelected: (value) => _onWordMenuSelected(value, word),
        );
      },
    );
  }

  Widget _buildReorderableList(List<Word> words) {
    return ReorderableItemList<Word>(
      items: words,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }
          final item = words.removeAt(oldIndex);
          words.insert(newIndex, item);
        });
      },
      itemBuilder: (context, word, _) {
        return ListTile(
          key: ValueKey(word.id),
          leading: const Icon(Icons.drag_handle),
          title: Text(word.term ?? '(no term)'),
          subtitle: Text(word.meaning ?? word.question ?? ''),
        );
      },
    );
  }

  void _startSelectionMode() {
    setState(() {
      _isSelectionMode = true;
      _isReorderMode = false;
      ref.read(selectedWordsProvider.notifier).state = [];
    });
  }

  void _cancelSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _isReorderMode = false;
      ref.read(selectedWordsProvider.notifier).state = [];
    });
  }

  void _startReorderMode() {
    setState(() {
      _isReorderMode = true;
      _isSelectionMode = false;
    });
  }

  void _toggleSelection(int id) {
    final selectedIds = [...ref.read(selectedWordsProvider)];
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
    ref.read(selectedWordsProvider.notifier).state = selectedIds;
  }

  Future<void> _selectAll() async {
    final words = await ref.read(wordListProvider(_currentFilter).future);
    final allIds = words.map((w) => w.id!).toList();
    ref.read(selectedWordsProvider.notifier).state = allIds;
  }

  Future<void> _saveReorderedList() async {
    final words = await ref.read(wordListProvider(_currentFilter).future);
    await ref
        .read(wordListProvider(_currentFilter).notifier)
        .reorderWords(words);

    if (mounted) {
      FeedbackManager.showSuccess(context, '単語の順番を保存しました');
      setState(() {
        _isReorderMode = false;
      });
    }
  }

  Future<void> _toggleVisibility(bool isVisible) async {
    final selectedIds = ref.read(selectedWordsProvider);
    await ref
        .read(wordListProvider(_currentFilter).notifier)
        .updateWordsVisibility(selectedIds, isVisible);

    if (mounted) {
      FeedbackManager.showSuccess(
        context,
        '${selectedIds.length}件の単語を${isVisible ? '表示' : '非表示'}にしました',
      );
    }
  }

  Future<void> _duplicateSelected() async {
    final selectedIds = ref.read(selectedWordsProvider);
    await ref
        .read(wordListProvider(_currentFilter).notifier)
        .duplicateWords(selectedIds, wordbook.id!, _selectedSection?.id);

    if (mounted) {
      FeedbackManager.showSuccess(context, '${selectedIds.length}件の単語を複製しました');
    }
  }

  Future<void> _moveSelected() async {
    final selectedIds = ref.read(selectedWordsProvider);
    final wordbooks = await ref.read(wordbookListProvider.future);
    final sections =
        wordbook.id != null
            ? await ref.read(sectionListProvider(wordbook.id!).future)
            : <Section>[];

    final result = await showDialog<Map<String, dynamic>>(
      // ignore: use_build_context_synchronously
      context: context,
      builder:
          (context) => MoveItemsDialog(
            title: '単語の移動',
            wordbooks: wordbooks,
            selectedCount: selectedIds.length,
            initialWordbookId: wordbook.id,
            sections: sections,
            initialSectionId: _selectedSection?.id,
          ),
    );

    if (result != null) {
      final newWordbookId = result['wordbookId'] as int;
      final newSectionId = result['sectionId'] as int?;
      await ref
          .read(wordListProvider(_currentFilter).notifier)
          .moveWords(selectedIds, newWordbookId, newSectionId);

      if (mounted) {
        FeedbackManager.showSuccess(
          context,
          '${selectedIds.length}件の単語を移動しました',
        );
        _cancelSelectionMode();
      }
    }
  }

  Future<void> _editSelected() async {
    final selectedIds = ref.read(selectedWordsProvider);
    if (selectedIds.length != 1) return;

    final words = await ref.read(wordListProvider(_currentFilter).future);
    final selectedWord = words.firstWhere((w) => w.id == selectedIds.first);
    await _showEditWordDialog(selectedWord);
  }

  Future<void> _deleteSelected() async {
    final selectedIds = ref.read(selectedWordsProvider);
    await _confirmDelete(selectedIds);
  }

  Future<void> _confirmDelete(List<int> ids) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('単語の削除'),
            content: Text(
              '${ids.length}件の単語を削除しますか？\n'
              'この操作は元に戻せません。',
            ),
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
      await ref
          .read(wordListProvider(_currentFilter).notifier)
          .deleteWords(ids);

      if (mounted) {
        FeedbackManager.showSuccess(context, '${ids.length}件の単語を削除しました');
        if (_isSelectionMode) {
          _cancelSelectionMode();
        }
      }
    }
  }

  Future<void> _onSectionSelected(Section? s) async {
    setState(() {
      _selectedSection = s;
    });
    await ref.read(wordListProvider(_currentFilter).notifier).fetchWords();
  }

  Future<void> _showCreateWordDialog() async {
    String? term;
    String? meaning;
    String? question;
    String? memo;
    bool isVisible = true;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('単語を作成'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: '単語'),
                  onChanged: (val) => term = val,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: '意味'),
                  onChanged: (val) => meaning = val,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: '問題文'),
                  onChanged: (val) => question = val,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'メモ'),
                  onChanged: (val) => memo = val,
                ),
                Row(
                  children: [
                    const Text('表示: '),
                    Switch(
                      value: isVisible,
                      onChanged: (val) => isVisible = val,
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () async {
                await ref
                    .read(wordListProvider(_currentFilter).notifier)
                    .createWord(
                      Word(
                        wordbookId: wordbook.id,
                        sectionId: _selectedSection?.id,
                        term: term,
                        meaning: meaning,
                        question: question,
                        memo: memo,
                        isVisible: isVisible,
                      ),
                    );
                // ignore: use_build_context_synchronously
                Navigator.pop(ctx);
              },
              child: const Text('作成'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditWordDialog(Word word) async {
    String? term = word.term;
    String? meaning = word.meaning;
    String? question = word.question;
    String? memo = word.memo;
    bool isVisible = word.isVisible;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('単語を編集'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: TextEditingController(text: term),
                  decoration: const InputDecoration(labelText: '単語'),
                  onChanged: (val) => term = val,
                ),
                TextField(
                  controller: TextEditingController(text: meaning),
                  decoration: const InputDecoration(labelText: '意味'),
                  onChanged: (val) => meaning = val,
                ),
                TextField(
                  controller: TextEditingController(text: question),
                  decoration: const InputDecoration(labelText: '問題文'),
                  onChanged: (val) => question = val,
                ),
                TextField(
                  controller: TextEditingController(text: memo),
                  decoration: const InputDecoration(labelText: 'メモ'),
                  onChanged: (val) => memo = val,
                ),
                Row(
                  children: [
                    const Text('表示: '),
                    Switch(
                      value: isVisible,
                      onChanged: (val) => isVisible = val,
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () async {
                await ref
                    .read(wordListProvider(_currentFilter).notifier)
                    .updateWord(
                      Word(
                        id: word.id,
                        wordbookId: word.wordbookId,
                        sectionId: word.sectionId,
                        term: term,
                        meaning: meaning,
                        question: question,
                        memo: memo,
                        isVisible: isVisible,
                      ),
                    );
                // ignore: use_build_context_synchronously
                Navigator.pop(ctx);
              },
              child: const Text('更新'),
            ),
          ],
        );
      },
    );
  }

  void _showWordDetails(Word word) {
    showModalBottomSheet<void>(
      context: context,
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  word.term ?? '(no term)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(),
                if (word.meaning != null) ...[
                  const Text(
                    '意味:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(word.meaning!),
                  const SizedBox(height: 8),
                ],
                if (word.question != null) ...[
                  const Text(
                    '問題文:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(word.question!),
                  const SizedBox(height: 8),
                ],
                if (word.memo != null) ...[
                  const Text(
                    'メモ:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(word.memo!),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('閉じる'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showEditWordDialog(word);
                      },
                      child: const Text('編集'),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _onWordMenuSelected(String value, Word word) async {
    switch (value) {
      case 'edit':
        await _showEditWordDialog(word);
      case 'delete':
        await _confirmDelete([word.id!]);
      case 'duplicate':
        await ref
            .read(wordListProvider(_currentFilter).notifier)
            .duplicateWord(word.id!, wordbook.id!, _selectedSection?.id);
        if (mounted) {
          FeedbackManager.showSuccess(context, '単語を複製しました');
        }
      case 'move':
        final wordbooks = await ref.read(wordbookListProvider.future);
        final sections =
            wordbook.id != null
                ? await ref.read(sectionListProvider(wordbook.id!).future)
                : <Section>[];

        final result = await showDialog<Map<String, dynamic>>(
          // ignore: use_build_context_synchronously
          context: context,
          builder:
              (context) => MoveItemsDialog(
                title: '単語の移動',
                wordbooks: wordbooks,
                selectedCount: 1,
                initialWordbookId: wordbook.id,
                sections: sections,
                initialSectionId: _selectedSection?.id,
              ),
        );

        if (result != null) {
          final newWordbookId = result['wordbookId'] as int;
          final newSectionId = result['sectionId'] as int?;
          await ref
              .read(wordListProvider(_currentFilter).notifier)
              .moveWords([word.id!], newWordbookId, newSectionId);

          if (mounted) {
            FeedbackManager.showSuccess(context, '単語を移動しました');
          }
        }
      case 'visibility':
        await ref
            .read(wordListProvider(_currentFilter).notifier)
            .updateWordsVisibility([word.id!], !word.isVisible);
        if (mounted) {
          FeedbackManager.showSuccess(
            context,
            '単語を${!word.isVisible ? '表示' : '非表示'}にしました',
          );
        }
    }
  }
}
