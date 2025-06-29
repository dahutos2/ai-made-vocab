import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_routes.dart';
import '../../data/models/quiz_result.dart';
import '../../data/models/quiz_settings.dart';
import '../../data/models/word.dart';
import '../../providers/dummy_option_provider.dart';
import '../../providers/quiz_settings_provider.dart';
import '../../providers/word_provider.dart';
import '../../utils/logger.dart';

class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key});

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  late QuizSettings _settings;
  List<Word> _words = [];
  int _currentIndex = 0;
  final Map<int, String> _userAnswers = {};
  Timer? _timer;
  int _remainingTime = 0;
  bool _isLoading = true;
  final int _correctCount = 0;
  final int _skippedCount = 0;
  final int _timeSpent = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () async {
      final settingsAsync = await ref.read(
        quizSettingsProvider((wordbookId: null, sectionId: null)).future,
      );
      _settings = settingsAsync ?? QuizSettings();
      await _initQuiz();
      setState(() {
        _isLoading = false;
      });
    });
  }

  Future<void> _initQuiz() async {
    final filter = WordFilter(
      wordbookId: _settings.wordbookId ?? 0,
      sectionId: _settings.sectionId,
      onlyVisible: _settings.onlyVisible,
    );
    await ref.read(wordListProvider(filter).notifier).fetchWords();
    final allWords = await ref.read(wordListProvider(filter).future);
    final selectedCount = min(_settings.questionCount ?? 10, allWords.length);
    final shuffled = [...allWords];
    if (_settings.isRandom) {
      shuffled.shuffle();
    }
    _words = shuffled.take(selectedCount).toList();
    _remainingTime = _settings.timeLimit ?? 0;
    if (_remainingTime > 0) {
      _startTimer();
    }
    setState(() {});
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingTime--;
        if (_remainingTime <= 0) {
          _timer?.cancel();
          _showResult();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('問題画面')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currentWord = _words[_currentIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('問題画面')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_remainingTime > 0) Text('残り時間: $_remainingTime 秒'),
            Text('問題 ${_currentIndex + 1} / ${_words.length}'),
            const SizedBox(height: 10),
            _buildQuestion(currentWord),
            const SizedBox(height: 20),
            if (_settings.answerType == AnswerType.multipleChoice)
              _buildMultipleChoice(currentWord)
            else
              _buildInputArea(currentWord),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _onUnknown,
                  child: const Text('わからない'),
                ),
                ElevatedButton(onPressed: _onNext, child: const Text('次へ')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(Word w) {
    // If swap is ON, then question is originally the "answer" piece
    if (_settings.isReversed) {
      if (w.term != null && w.term!.isNotEmpty) {
        return Text('問題: ${w.term}');
      } else if (w.meaning != null && w.meaning!.isNotEmpty) {
        return Text('問題: ${w.meaning}');
      } else {
        return Text('問題: ${w.question ?? ''}');
      }
    } else {
      if (w.question != null && w.question!.isNotEmpty) {
        return Text('問題: ${w.question}');
      } else if (w.meaning != null && w.meaning!.isNotEmpty) {
        return Text('問題: ${w.meaning}');
      } else {
        return Text('問題: ${w.term ?? ''}');
      }
    }
  }

  Widget _buildMultipleChoice(Word w) {
    final answer =
        _settings.isReversed
            ? (w.meaning?.isNotEmpty == true ? w.meaning! : w.question ?? '')
            : (w.term?.isNotEmpty == true ? w.term! : w.meaning ?? '');

    return FutureBuilder<List<String>>(
      future: _getDummyOptions(w, answer),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Text('エラー: ${snapshot.error}');
        }

        final options = snapshot.data ?? [];
        if (options.isEmpty) {
          return const Text('選択肢がありません');
        }

        return Column(
          children:
              options.map((opt) {
                return RadioListTile<String>(
                  title: Text(opt),
                  value: opt,
                  groupValue: _userAnswers[_currentIndex],
                  onChanged: (val) {
                    setState(() {
                      _userAnswers[_currentIndex] = val ?? '';
                    });
                  },
                );
              }).toList(),
        );
      },
    );
  }

  Future<List<String>> _getDummyOptions(Word word, String correctAnswer) async {
    final dummyOptionAction = ref.read(dummyOptionActionProvider);
    final wordbookId = _settings.wordbookId ?? 0;
    final sectionId = _settings.sectionId;

    // 正解を含めて4つの選択肢を用意
    const optionCount = 3; // 正解以外の選択肢の数
    final dummyOptions = await dummyOptionAction.getRandomDummyOptions(
      wordbookId: wordbookId,
      sectionId: sectionId,
      count: optionCount,
      excludeOptions: [correctAnswer],
    );

    // 正解と選択肢をマージしてシャッフル
    final allOptions = [correctAnswer, ...dummyOptions];
    allOptions.shuffle();
    return allOptions;
  }

  Widget _buildInputArea(Word w) {
    final controller = TextEditingController(
      text: _userAnswers[_currentIndex] ?? '',
    );
    return TextField(
      controller: controller,
      onChanged: (val) {
        _userAnswers[_currentIndex] = val;
      },
      decoration: const InputDecoration(
        labelText: '回答を入力',
        border: OutlineInputBorder(),
      ),
    );
  }

  void _onNext() {
    if (_currentIndex < _words.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _showResult();
    }
  }

  void _onUnknown() {
    _userAnswers[_currentIndex] = '';
    _onNext();
  }

  void _showResult() {
    _timer?.cancel();
    Logger.info('クイズ終了: 正解数 $_correctCount/${_words.length}');

    // クイズ結果を作成
    final quizResult = QuizResult(
      answers: _createQuizAnswers(),
      totalQuestions: _words.length,
      correctAnswers: _correctCount,
      skippedAnswers: _skippedCount,
      timeSpent: _timeSpent,
      isReversed: _settings.isReversed,
    );

    context.push(AppRoutes.quizResult, extra: quizResult);
  }

  List<QuizAnswer> _createQuizAnswers() {
    final List<QuizAnswer> answers = [];
    for (int i = 0; i < _words.length; i++) {
      final word = _words[i];
      final userAnswer = i < _userAnswers.length ? _userAnswers[i] : null;
      final correctAnswer = _settings.isReversed ? word.term : word.meaning;
      final isSkipped = userAnswer == null;
      final isCorrect = !isSkipped && userAnswer == correctAnswer;

      answers.add(
        QuizAnswer(
          word: word,
          userAnswer: userAnswer,
          isCorrect: isCorrect,
          isSkipped: isSkipped,
        ),
      );
    }
    return answers;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
