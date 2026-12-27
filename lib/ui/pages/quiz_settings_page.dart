import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_routes.dart';
import '../../data/models/quiz_settings.dart';
import '../../data/models/section.dart';
import '../../data/models/wordbook.dart';
import '../../providers/quiz_settings_provider.dart';
import '../../providers/section_provider.dart';
import '../../providers/wordbook_provider.dart';
import '../../ui/components/error_display.dart';
import '../../ui/components/loading_indicator.dart';
import '../../utils/logger.dart';

class QuizSettingsPage extends ConsumerStatefulWidget {
  const QuizSettingsPage({super.key});

  @override
  ConsumerState<QuizSettingsPage> createState() => _QuizSettingsPageState();
}

class _QuizSettingsPageState extends ConsumerState<QuizSettingsPage> {
  Wordbook? _selectedWordbook;
  Section? _selectedSection;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(wordbookListProvider.notifier).fetchWordbooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final quizSettingsAsync = ref.watch(
      quizSettingsProvider((
        wordbookId: _selectedWordbook?.id,
        sectionId: _selectedSection?.id,
      )),
    );
    final quizSettingsAction = ref.read(quizSettingsActionProvider);
    final wordbooksAsync = ref.watch(wordbookListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('問題出題設定')),
      body: quizSettingsAsync.when(
        data: (quizSettings) {
          final settings = quizSettings ?? QuizSettings();
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                _buildWordbookSelector(wordbooksAsync),
                if (_selectedWordbook != null) _buildSectionSelector(),
                const Divider(height: 32),
                SwitchListTile(
                  title: const Text('表示対象のみ'),
                  value: settings.onlyVisible,
                  onChanged: (val) {
                    quizSettingsAction.saveQuizSettings(
                      settings.copyWith(
                        onlyVisible: val,
                        wordbookId: _selectedWordbook?.id,
                        sectionId: _selectedSection?.id,
                      ),
                    );
                  },
                ),
                SwitchListTile(
                  title: const Text('問題と答えを入れ替え'),
                  value: settings.isReversed,
                  onChanged: (val) {
                    quizSettingsAction.saveQuizSettings(
                      settings.copyWith(
                        isReversed: val,
                        wordbookId: _selectedWordbook?.id,
                        sectionId: _selectedSection?.id,
                      ),
                    );
                  },
                ),
                SwitchListTile(
                  title: const Text('ランダム出題'),
                  value: settings.isRandom,
                  onChanged: (val) {
                    quizSettingsAction.saveQuizSettings(
                      settings.copyWith(
                        isRandom: val,
                        wordbookId: _selectedWordbook?.id,
                        sectionId: _selectedSection?.id,
                      ),
                    );
                  },
                ),
                SwitchListTile(
                  title: const Text('4択方式'),
                  value: settings.answerType == AnswerType.multipleChoice,
                  onChanged: (val) {
                    quizSettingsAction.saveQuizSettings(
                      settings.copyWith(
                        answerType:
                            val
                                ? AnswerType.multipleChoice
                                : AnswerType.textInput,
                        wordbookId: _selectedWordbook?.id,
                        sectionId: _selectedSection?.id,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text('問題数: ${settings.questionCount ?? 10}'),
                Slider(
                  min: 1,
                  max: 100,
                  divisions: 99,
                  value: (settings.questionCount ?? 10).toDouble(),
                  onChanged: (val) {
                    quizSettingsAction.saveQuizSettings(
                      settings.copyWith(
                        questionCount: val.toInt(),
                        wordbookId: _selectedWordbook?.id,
                        sectionId: _selectedSection?.id,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text('制限時間(秒): ${settings.timeLimit ?? 0}'),
                Slider(
                  min: 0,
                  max: 300,
                  divisions: 30,
                  value: (settings.timeLimit ?? 0).toDouble(),
                  onChanged: (val) {
                    quizSettingsAction.saveQuizSettings(
                      settings.copyWith(
                        timeLimit: val.toInt(),
                        wordbookId: _selectedWordbook?.id,
                        sectionId: _selectedSection?.id,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed:
                      _selectedWordbook != null
                          ? () => _startQuiz(context)
                          : null,
                  child: const Text('問題開始'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed:
                      _selectedWordbook != null
                          ? () => _navigateToDummyOptions(context)
                          : null,
                  child: const Text('ダミー選択肢管理'),
                ),
              ],
            ),
          );
        },
        loading: () => const AppLoadingIndicator(),
        error: (error, stack) => ErrorDisplay(errorMessage: error.toString()),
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

  void _startQuiz(BuildContext context) {
    if (_selectedWordbook == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('単語帳を選択してください')));
      return;
    }

    Logger.info('クイズ開始: ${_selectedWordbook!.title}');
    context.push(AppRoutes.quiz);
  }

  void _navigateToDummyOptions(BuildContext context) {
    if (_selectedWordbook == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('単語帳を選択してください')));
      return;
    }

    Logger.info('ダミー選択肢管理画面へ遷移: ${_selectedWordbook!.title}');
    context.push(AppRoutes.dummyOption);
  }
}
