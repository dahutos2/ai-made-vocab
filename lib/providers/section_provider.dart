import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/section.dart';
import '../data/repositories/section_repository.dart';
import '../utils/logger.dart';

final sectionListProvider = AutoDisposeAsyncNotifierProviderFamily<
  SectionListNotifier,
  List<Section>,
  int
>(() => SectionListNotifier());

final sectionStatsProvider = FutureProvider.autoDispose
    .family<Map<int, int>, int>((ref, wordbookId) {
      final repository = SectionRepository();
      return repository.getSectionStats(wordbookId);
    });

final selectedSectionsProvider = StateProvider<List<int>>((ref) => []);

class SectionListNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<Section>, int> {
  late SectionRepository _repository;

  @override
  Future<List<Section>> build(int arg) async {
    _repository = SectionRepository();
    return fetchSections();
  }

  Future<List<Section>> fetchSections() async {
    try {
      final wordbookId = arg;
      final sections = await _repository.getAllSections(wordbookId);
      return sections;
    } catch (e, stack) {
      Logger.error('セクション一覧の取得に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> createSection(Section section) async {
    try {
      await _repository.createSection(section);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの作成に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> updateSection(Section section) async {
    try {
      await _repository.updateSection(section);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの更新に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> deleteSection(int id) async {
    try {
      await _repository.deleteSection(id);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの削除に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> duplicateSection(
    int id,
    int wordbookId,
    int? parentSectionId,
  ) async {
    try {
      await _repository.duplicateSection(id, wordbookId, parentSectionId);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの複製に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> deleteSections(List<int> ids) async {
    try {
      await _repository.deleteSections(ids);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの一括削除に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> updateSectionsVisibility(List<int> ids, bool isVisible) async {
    try {
      await _repository.updateSectionsVisibility(ids, isVisible);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの表示設定の更新に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> moveSections(
    List<int> ids,
    int wordbookId,
    int? parentSectionId,
  ) async {
    try {
      await _repository.moveSections(ids, wordbookId, parentSectionId);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの移動に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> duplicateSections(
    List<int> ids,
    int wordbookId,
    int? parentSectionId,
  ) async {
    try {
      await _repository.duplicateSections(ids, wordbookId, parentSectionId);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの一括複製に失敗しました', e, stack);
      rethrow;
    }
  }

  Future<void> reorderSections(List<Section> reorderedSections) async {
    try {
      await _repository.reorderSections(reorderedSections);
      await fetchSections();
    } catch (e, stack) {
      Logger.error('セクションの並び替えに失敗しました', e, stack);
      rethrow;
    }
  }
}
