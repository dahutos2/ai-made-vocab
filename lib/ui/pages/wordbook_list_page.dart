import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_routes.dart';
import '../../data/models/wordbook.dart';
import '../../providers/wordbook_provider.dart';
import '../../ui/components/custom_search_bar.dart';
import '../../ui/components/error_display.dart';
import '../../ui/components/feedback_manager.dart';
import '../../ui/components/loading_indicator.dart';
import '../../ui/components/multi_select_list.dart';
import '../../ui/components/reorderable_item_list.dart';
import '../../ui/components/selection_mode_header.dart';
import '../../ui/components/wordbook_list_item.dart';
import '../../utils/logger.dart';

class WordbookListPage extends ConsumerStatefulWidget {
  const WordbookListPage({super.key});

  @override
  ConsumerState<WordbookListPage> createState() => _WordbookListPageState();
}

class _WordbookListPageState extends ConsumerState<WordbookListPage> {
  String _searchKeyword = '';
  bool _onlyVisible = false;
  bool _isSelectionMode = false;
  bool _isReorderMode = false;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(wordbookListProvider.notifier).fetchWordbooks(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wordbooksState = ref.watch(wordbookListProvider);
    final selectedWordbooks = ref.watch(selectedWordbooksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('単語帳一覧'),
        leading:
            _isSelectionMode || _isReorderMode
                ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _cancelSelectionMode,
                )
                : null,
        actions: _buildAppBarActions(selectedWordbooks.length),
      ),
      body: Column(
        children: [
          if (!_isReorderMode) _buildSearchBar(),
          if (!_isReorderMode) _buildVisibilitySwitch(),
          if (_isSelectionMode)
            SelectionModeHeader(
              selectedCount: selectedWordbooks.length,
              onSelectAll: _selectAll,
            ),
          Expanded(
            child: wordbooksState.when(
              data: (wordbooks) {
                final filteredWordbooks = _filterWordbooks(wordbooks);

                if (filteredWordbooks.isEmpty) {
                  return const Center(
                    child: Text('単語帳がありません。右下の+ボタンから作成してください。'),
                  );
                }

                return _isReorderMode
                    ? _buildReorderableList(filteredWordbooks)
                    : _buildWordbooksList(filteredWordbooks);
              },
              loading: () => const LoadingIndicator(),
              error: (err, stack) {
                Logger.error('単語帳一覧の取得に失敗しました', err, stack);
                return ErrorDisplay(errorMessage: err.toString());
              },
            ),
          ),
        ],
      ),
      floatingActionButton:
          !_isSelectionMode && !_isReorderMode
              ? FloatingActionButton(
                onPressed: _showCreateWordbookDialog,
                child: const Icon(Icons.add),
              )
              : null,
      bottomNavigationBar:
          !_isSelectionMode && !_isReorderMode
              ? BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: _onBottomNavTapped,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.book), label: '単語帳'),
                  BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'クイズ'),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.settings),
                    label: '設定',
                  ),
                ],
              )
              : null,
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        // 現在の画面なので何もしない
        break;
      case 1:
        // クイズ設定画面へ遷移
        context.push(AppRoutes.quizSettings);
      case 2:
        // 設定画面へ遷移
        context.push(AppRoutes.settings);
    }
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
      IconButton(
        icon: const Icon(Icons.import_export),
        onPressed: () => context.push(AppRoutes.importExport),
        tooltip: 'インポート/エクスポート',
      ),
    ];
  }

  Widget _buildSearchBar() {
    return CustomSearchBar(
      hintText: '単語帳検索',
      onChanged: (value) {
        setState(() {
          _searchKeyword = value;
        });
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
            onChanged: (val) {
              setState(() {
                _onlyVisible = val;
              });
            },
          ),
        ],
      ),
    );
  }

  List<Wordbook> _filterWordbooks(List<Wordbook> wordbooks) {
    return wordbooks.where((wb) {
      // 検索キーワードでフィルタリング
      if (_searchKeyword.isNotEmpty &&
          !wb.title.toLowerCase().contains(_searchKeyword.toLowerCase())) {
        return false;
      }

      // 表示設定でフィルタリング
      if (_onlyVisible && !wb.isVisible) {
        return false;
      }

      return true;
    }).toList();
  }

  Widget _buildWordbooksList(List<Wordbook> wordbooks) {
    final selectedIds = ref.watch(selectedWordbooksProvider);
    final wordbookStats = ref.watch(wordbookStatsProvider);

    return MultiSelectList<Wordbook>(
      items: wordbooks,
      selectedIds: selectedIds,
      getItemId: (wordbook) => wordbook.id!,
      onToggleSelection: _toggleSelection,
      itemBuilder: (context, wordbook, isSelected, _) {
        // 単語帳の統計情報を取得
        int wordCount = 0;
        if (wordbookStats.hasValue) {
          final stats = wordbookStats.value;
          if (stats != null && stats.containsKey(wordbook.id)) {
            wordCount = stats[wordbook.id] ?? 0;
          }
        }

        return WordbookListItem(
          wordbook: wordbook,
          isSelected: isSelected,
          isSelectionMode: _isSelectionMode,
          onTap: () => _navigateToWordbook(wordbook),
          onToggleSelection: () => _toggleSelection(wordbook.id!),
          onMenuSelected: (value) => _onWordbookMenuSelected(value, wordbook),
          wordCount: wordCount,
        );
      },
    );
  }

  Widget _buildReorderableList(List<Wordbook> wordbooks) {
    return ReorderableItemList<Wordbook>(
      items: wordbooks,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }
          final item = wordbooks.removeAt(oldIndex);
          wordbooks.insert(newIndex, item);
        });
      },
      itemBuilder: (context, wordbook, _) {
        return ListTile(
          key: ValueKey(wordbook.id),
          leading: const Icon(Icons.drag_handle),
          title: Text(wordbook.title),
          subtitle: Text('表示: ${wordbook.isVisible ? 'ON' : 'OFF'}'),
        );
      },
    );
  }

  void _startSelectionMode() {
    setState(() {
      _isSelectionMode = true;
      _isReorderMode = false;
      ref.read(selectedWordbooksProvider.notifier).state = [];
    });
  }

  void _cancelSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _isReorderMode = false;
      ref.read(selectedWordbooksProvider.notifier).state = [];
    });
  }

  void _startReorderMode() {
    setState(() {
      _isReorderMode = true;
      _isSelectionMode = false;
    });
  }

  void _toggleSelection(int id) {
    final selectedIds = [...ref.read(selectedWordbooksProvider)];
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
    ref.read(selectedWordbooksProvider.notifier).state = selectedIds;
  }

  Future<void> _selectAll() async {
    final wordbooks = await ref.read(wordbookListProvider.future);
    final filteredWordbooks = _filterWordbooks(wordbooks);
    final allIds = filteredWordbooks.map((wb) => wb.id!).toList();
    ref.read(selectedWordbooksProvider.notifier).state = allIds;
  }

  Future<void> _saveReorderedList() async {
    final wordbooks = await ref.read(wordbookListProvider.future);
    final filteredWordbooks = _filterWordbooks(wordbooks);
    await ref
        .read(wordbookListProvider.notifier)
        .reorderWordbooks(filteredWordbooks);

    if (mounted) {
      FeedbackManager.showSuccess(context, '単語帳の順番を保存しました');
      setState(() {
        _isReorderMode = false;
      });
    }
  }

  Future<void> _toggleVisibility(bool isVisible) async {
    final selectedIds = ref.read(selectedWordbooksProvider);
    await ref
        .read(wordbookListProvider.notifier)
        .updateWordbooksVisibility(selectedIds, isVisible);

    if (mounted) {
      FeedbackManager.showSuccess(
        context,
        '${selectedIds.length}件の単語帳を${isVisible ? '表示' : '非表示'}にしました',
      );
    }
  }

  Future<void> _duplicateSelected() async {
    final selectedIds = ref.read(selectedWordbooksProvider);
    await ref
        .read(wordbookListProvider.notifier)
        .duplicateWordbooks(selectedIds);

    if (mounted) {
      FeedbackManager.showSuccess(context, '${selectedIds.length}件の単語帳を複製しました');
    }
  }

  Future<void> _editSelected() async {
    final selectedIds = ref.read(selectedWordbooksProvider);
    if (selectedIds.length != 1) return;

    final wordbooks = await ref.read(wordbookListProvider.future);
    final selectedWordbook = wordbooks.firstWhere(
      (wb) => wb.id == selectedIds.first,
    );
    await _showEditWordbookDialog(selectedWordbook);
  }

  Future<void> _deleteSelected() async {
    final selectedIds = ref.read(selectedWordbooksProvider);
    await _confirmDelete(selectedIds);
  }

  Future<void> _confirmDelete(List<int> ids) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('単語帳の削除'),
            content: Text(
              '${ids.length}件の単語帳を削除しますか？\n'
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
      await ref.read(wordbookListProvider.notifier).deleteWordbooks(ids);

      if (mounted) {
        FeedbackManager.showSuccess(context, '${ids.length}件の単語帳を削除しました');
        if (_isSelectionMode) {
          _cancelSelectionMode();
        }
      }
    }
  }

  Future<void> _showCreateWordbookDialog() async {
    String title = '';
    bool isVisible = true;
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('単語帳を作成'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  onChanged: (value) => title = value,
                  decoration: const InputDecoration(labelText: '単語帳名'),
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
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('キャンセル'),
              ),
              TextButton(
                onPressed: () async {
                  if (title.isNotEmpty) {
                    await ref
                        .read(wordbookListProvider.notifier)
                        .createWordbook(
                          Wordbook(title: title, isVisible: isVisible),
                        );
                    if (mounted) {
                      FeedbackManager.showSuccess(context, '単語帳を作成しました');
                    }
                  }
                  // ignore: use_build_context_synchronously
                  Navigator.of(ctx).pop();
                },
                child: const Text('作成'),
              ),
            ],
          ),
    );
  }

  Future<void> _showEditWordbookDialog(Wordbook wordbook) async {
    String title = wordbook.title;
    bool isVisible = wordbook.isVisible;
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('単語帳を編集'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: TextEditingController(text: wordbook.title),
                  onChanged: (value) => title = value,
                  decoration: const InputDecoration(labelText: '単語帳名'),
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
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('キャンセル'),
              ),
              TextButton(
                onPressed: () async {
                  if (title.isNotEmpty) {
                    await ref
                        .read(wordbookListProvider.notifier)
                        .updateWordbook(
                          Wordbook(
                            id: wordbook.id,
                            title: title,
                            isVisible: isVisible,
                            orderIndex: wordbook.orderIndex,
                          ),
                        );
                    if (mounted) {
                      FeedbackManager.showSuccess(context, '単語帳を更新しました');
                    }
                  }
                  // ignore: use_build_context_synchronously
                  Navigator.of(ctx).pop();
                },
                child: const Text('更新'),
              ),
            ],
          ),
    );
  }

  void _navigateToWordbook(Wordbook wordbook) {
    context.push(AppRoutes.wordList, extra: wordbook);
  }

  Future<void> _onWordbookMenuSelected(String value, Wordbook wordbook) async {
    switch (value) {
      case 'edit':
        await _showEditWordbookDialog(wordbook);
      case 'delete':
        await _confirmDelete([wordbook.id!]);
      case 'duplicate':
        await ref
            .read(wordbookListProvider.notifier)
            .duplicateWordbook(wordbook.id!);
        if (mounted) {
          FeedbackManager.showSuccess(context, '単語帳を複製しました');
        }
      case 'visibility':
        await ref.read(wordbookListProvider.notifier).updateWordbooksVisibility(
          [wordbook.id!],
          !wordbook.isVisible,
        );
        if (mounted) {
          FeedbackManager.showSuccess(
            context,
            '単語帳を${!wordbook.isVisible ? '表示' : '非表示'}にしました',
          );
        }
      case 'sections':
        // セクション管理画面に遷移
        await context.push(AppRoutes.sectionManagement, extra: wordbook);
    }
  }
}
