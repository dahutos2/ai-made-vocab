import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/section.dart';
import '../../data/models/wordbook.dart';
import '../../providers/section_provider.dart';
import '../../providers/wordbook_provider.dart';
import '../../ui/components/error_display.dart';
import '../../ui/components/feedback_manager.dart';
import '../../ui/components/loading_indicator.dart';
import '../../ui/components/move_items_dialog.dart';
import '../../ui/components/multi_select_list.dart';
import '../../ui/components/reorderable_item_list.dart';
import '../../ui/components/section_list_item.dart';
import '../../ui/components/selection_mode_header.dart';
import '../../utils/logger.dart';

class SectionListPage extends ConsumerStatefulWidget {
  const SectionListPage(this.wordbook, {super.key});
  final Wordbook wordbook;

  @override
  ConsumerState<SectionListPage> createState() => _SectionListPageState();
}

class _SectionListPageState extends ConsumerState<SectionListPage> {
  Wordbook get wordbook => widget.wordbook;
  bool _isSelectionMode = false;
  bool _isReorderMode = false;
  Section? _parentSection;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(sectionListProvider(wordbook.id!).notifier).fetchSections();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sectionsState = ref.watch(sectionListProvider(wordbook.id!));
    final selectedSections = ref.watch(selectedSectionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('セクション一覧 (${wordbook.title})'),
        leading:
            _isSelectionMode || _isReorderMode
                ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _cancelSelectionMode,
                )
                : null,
        actions: _buildAppBarActions(selectedSections.length),
      ),
      body: Column(
        children: [
          if (_parentSection != null) _buildBreadcrumb(),
          if (_isSelectionMode)
            SelectionModeHeader(
              selectedCount: selectedSections.length,
              onSelectAll: _selectAll,
            ),
          Expanded(
            child: sectionsState.when(
              data: (sections) {
                // 親セクションに基づいてフィルタリング
                final filteredSections =
                    sections
                        .where((s) => s.parentSectionId == _parentSection?.id)
                        .toList();

                if (filteredSections.isEmpty) {
                  return const Center(
                    child: Text('セクションがありません。右下の+ボタンから作成してください。'),
                  );
                }

                return _isReorderMode
                    ? _buildReorderableList(filteredSections)
                    : _buildSectionList(filteredSections);
              },
              loading: () => const LoadingIndicator(),
              error: (error, stackTrace) {
                Logger.error('セクション一覧の取得に失敗しました', error, stackTrace);
                return ErrorDisplay(errorMessage: error.toString());
              },
            ),
          ),
        ],
      ),
      floatingActionButton:
          !_isSelectionMode && !_isReorderMode
              ? FloatingActionButton(
                onPressed: () => _showCreateSectionDialog(context),
                child: const Icon(Icons.add),
              )
              : null,
    );
  }

  Widget _buildBreadcrumb() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          TextButton.icon(
            icon: const Icon(Icons.arrow_back),
            label: const Text('戻る'),
            onPressed: () {
              setState(() {
                _parentSection = null;
              });
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '現在のセクション: ${_parentSection?.title ?? 'ルート'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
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

  Widget _buildSectionList(List<Section> sections) {
    final selectedIds = ref.watch(selectedSectionsProvider);

    return MultiSelectList<Section>(
      items: sections,
      selectedIds: selectedIds,
      getItemId: (section) => section.id!,
      onToggleSelection: _toggleSelection,
      itemBuilder: (context, section, isSelected, _) {
        return SectionListItem(
          section: section,
          isSelected: isSelected,
          isSelectionMode: _isSelectionMode,
          onTap: () => _navigateToSection(section),
          onToggleSelection: () => _toggleSelection(section.id!),
          onMenuSelected: (value) => _onSectionMenuSelected(value, section),
        );
      },
    );
  }

  Widget _buildReorderableList(List<Section> sections) {
    return ReorderableItemList<Section>(
      items: sections,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }
          final item = sections.removeAt(oldIndex);
          sections.insert(newIndex, item);
        });
      },
      itemBuilder: (context, section, _) {
        return ListTile(
          key: ValueKey(section.id),
          leading: const Icon(Icons.drag_handle),
          title: Text(section.title),
          subtitle: Text('表示: ${section.isVisible ? 'ON' : 'OFF'}'),
        );
      },
    );
  }

  void _startSelectionMode() {
    setState(() {
      _isSelectionMode = true;
      _isReorderMode = false;
      ref.read(selectedSectionsProvider.notifier).state = [];
    });
  }

  void _cancelSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _isReorderMode = false;
      ref.read(selectedSectionsProvider.notifier).state = [];
    });
  }

  void _startReorderMode() {
    setState(() {
      _isReorderMode = true;
      _isSelectionMode = false;
    });
  }

  void _toggleSelection(int id) {
    final selectedIds = [...ref.read(selectedSectionsProvider)];
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
    ref.read(selectedSectionsProvider.notifier).state = selectedIds;
  }

  Future<void> _selectAll() async {
    final sections = await ref.read(sectionListProvider(wordbook.id!).future);
    final filteredSections =
        sections.where((s) => s.parentSectionId == _parentSection?.id).toList();
    final allIds = filteredSections.map((s) => s.id!).toList();
    ref.read(selectedSectionsProvider.notifier).state = allIds;
  }

  Future<void> _saveReorderedList() async {
    final sections = await ref.read(sectionListProvider(wordbook.id!).future);
    final filteredSections =
        sections.where((s) => s.parentSectionId == _parentSection?.id).toList();
    await ref
        .read(sectionListProvider(wordbook.id!).notifier)
        .reorderSections(filteredSections);

    if (mounted) {
      FeedbackManager.showSuccess(context, 'セクションの順番を保存しました');
      setState(() {
        _isReorderMode = false;
      });
    }
  }

  Future<void> _toggleVisibility(bool isVisible) async {
    final selectedIds = ref.read(selectedSectionsProvider);
    await ref
        .read(sectionListProvider(wordbook.id!).notifier)
        .updateSectionsVisibility(selectedIds, isVisible);

    if (mounted) {
      FeedbackManager.showSuccess(
        context,
        '${selectedIds.length}件のセクションを${isVisible ? '表示' : '非表示'}にしました',
      );
    }
  }

  Future<void> _duplicateSelected() async {
    final selectedIds = ref.read(selectedSectionsProvider);
    await ref
        .read(sectionListProvider(wordbook.id!).notifier)
        .duplicateSections(selectedIds, wordbook.id!, _parentSection?.id);

    if (mounted) {
      FeedbackManager.showSuccess(
        context,
        '${selectedIds.length}件のセクションを複製しました',
      );
    }
  }

  Future<void> _moveSelected() async {
    final selectedIds = ref.read(selectedSectionsProvider);
    final wordbooks = await ref.read(wordbookListProvider.future);

    final result = await showDialog<Map<String, dynamic>>(
      // ignore: use_build_context_synchronously
      context: context,
      builder:
          (context) => MoveItemsDialog(
            title: 'セクションの移動',
            wordbooks: wordbooks,
            selectedCount: selectedIds.length,
            initialWordbookId: wordbook.id,
          ),
    );

    if (result != null) {
      final newWordbookId = result['wordbookId'] as int;
      await ref
          .read(sectionListProvider(wordbook.id!).notifier)
          .moveSections(selectedIds, newWordbookId, null);

      if (mounted) {
        FeedbackManager.showSuccess(
          context,
          '${selectedIds.length}件のセクションを移動しました',
        );
        _cancelSelectionMode();
      }
    }
  }

  Future<void> _editSelected() async {
    final selectedIds = ref.read(selectedSectionsProvider);
    if (selectedIds.length != 1) return;

    final sections = await ref.read(sectionListProvider(wordbook.id!).future);
    final selectedSection = sections.firstWhere(
      (s) => s.id == selectedIds.first,
    );
    await _showEditSectionDialog(selectedSection);
  }

  Future<void> _deleteSelected() async {
    final selectedIds = ref.read(selectedSectionsProvider);
    await _confirmDelete(selectedIds);
  }

  Future<void> _confirmDelete(List<int> ids) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('セクションの削除'),
            content: Text(
              '${ids.length}件のセクションを削除しますか？\n'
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
          .read(sectionListProvider(wordbook.id!).notifier)
          .deleteSections(ids);

      if (mounted) {
        FeedbackManager.showSuccess(context, '${ids.length}件のセクションを削除しました');
        if (_isSelectionMode) {
          _cancelSelectionMode();
        }
      }
    }
  }

  Future<void> _showCreateSectionDialog(BuildContext context) async {
    String title = '';
    bool isVisible = true;
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('セクションを作成'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  onChanged: (value) => title = value,
                  decoration: const InputDecoration(labelText: 'セクション名'),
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
                        .read(sectionListProvider(wordbook.id!).notifier)
                        .createSection(
                          Section(
                            wordbookId: wordbook.id,
                            parentSectionId: _parentSection?.id,
                            title: title,
                            isVisible: isVisible,
                          ),
                        );
                    if (mounted) {
                      // ignore: use_build_context_synchronously
                      FeedbackManager.showSuccess(context, 'セクションを作成しました');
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

  Future<void> _showEditSectionDialog(Section section) async {
    String title = section.title;
    bool isVisible = section.isVisible;
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('セクションを編集'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: TextEditingController(text: section.title),
                  onChanged: (value) => title = value,
                  decoration: const InputDecoration(labelText: 'セクション名'),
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
                        .read(sectionListProvider(wordbook.id!).notifier)
                        .updateSection(
                          Section(
                            id: section.id,
                            wordbookId: section.wordbookId,
                            parentSectionId: section.parentSectionId,
                            title: title,
                            isVisible: isVisible,
                          ),
                        );
                    if (mounted) {
                      FeedbackManager.showSuccess(context, 'セクションを更新しました');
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

  void _navigateToSection(Section section) {
    setState(() {
      _parentSection = section;
    });
  }

  Future<void> _onSectionMenuSelected(String value, Section section) async {
    switch (value) {
      case 'edit':
        await _showEditSectionDialog(section);
      case 'delete':
        await _confirmDelete([section.id!]);
      case 'duplicate':
        await ref
            .read(sectionListProvider(wordbook.id!).notifier)
            .duplicateSection(section.id!, wordbook.id!, _parentSection?.id);
        if (mounted) {
          FeedbackManager.showSuccess(context, 'セクションを複製しました');
        }
      case 'move':
        final wordbooks = await ref.read(wordbookListProvider.future);
        final result = await showDialog<Map<String, dynamic>>(
          // ignore: use_build_context_synchronously
          context: context,
          builder:
              (context) => MoveItemsDialog(
                title: 'セクションの移動',
                wordbooks: wordbooks,
                selectedCount: 1,
                initialWordbookId: wordbook.id,
              ),
        );

        if (result != null) {
          final newWordbookId = result['wordbookId'] as int;
          await ref
              .read(sectionListProvider(wordbook.id!).notifier)
              .moveSections([section.id!], newWordbookId, null);

          if (mounted) {
            FeedbackManager.showSuccess(context, 'セクションを移動しました');
          }
        }
      case 'visibility':
        await ref
            .read(sectionListProvider(wordbook.id!).notifier)
            .updateSectionsVisibility([section.id!], !section.isVisible);
        if (mounted) {
          FeedbackManager.showSuccess(
            context,
            'セクションを${!section.isVisible ? '表示' : '非表示'}にしました',
          );
        }
    }
  }
}
