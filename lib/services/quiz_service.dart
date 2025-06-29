import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../data/models/dummy_option.dart';
import '../data/models/quiz_result.dart';
import '../data/models/quiz_settings.dart';
import '../data/models/word.dart';
import '../utils/logger.dart';

/// クイズ関連のビジネスロジックを扱うサービスクラス
class QuizService {
  final Random _random = Random();

  /// 単語リストからクイズ問題を生成する
  List<Word> generateQuizQuestions(List<Word> words, QuizSettings settings) {
    final questionCount =
        settings.questionCount ?? AppConstants.defaultQuestionCount;
    Logger.info('クイズ問題を生成: $questionCount問');

    if (words.isEmpty) {
      Logger.warning('単語リストが空です');
      return [];
    }

    // 単語リストをシャッフル
    final shuffledWords = List<Word>.from(words);
    shuffledWords.shuffle(_random);

    // 設定された問題数を取得（単語数を超える場合は単語数に制限）
    final finalQuestionCount = min<int>(questionCount, shuffledWords.length);

    // 問題として使用する単語を選択
    return shuffledWords.take(finalQuestionCount).toList();
  }

  /// ダミー選択肢を含む選択肢リストを生成する
  List<String> generateOptions(
    String correctAnswer,
    List<DummyOption> dummyOptions,
    int optionCount,
  ) {
    Logger.info('選択肢を生成: 正解「$correctAnswer」');

    // 利用可能なダミー選択肢をシャッフル
    final shuffledDummies = List<DummyOption>.from(dummyOptions);
    shuffledDummies.shuffle(_random);

    // 必要な数のダミー選択肢を選択
    final selectedDummies =
        shuffledDummies
            .take(optionCount - 1)
            .map((dummy) => dummy.optionText)
            .toList();

    // 正解を追加
    final options = [...selectedDummies, correctAnswer];

    // 選択肢をシャッフル
    options.shuffle(_random);

    return options;
  }

  /// クイズ結果を評価する
  QuizResult evaluateQuizResult(
    List<Word> questions,
    List<String?> userAnswers,
    int timeSpent,
    bool isReversed,
  ) {
    Logger.info('クイズ結果を評価: ${questions.length}問');

    if (questions.isEmpty || userAnswers.length != questions.length) {
      Logger.warning('問題と回答の数が一致しません');
      return QuizResult(
        answers: [],
        totalQuestions: questions.length,
        correctAnswers: 0,
        skippedAnswers: 0,
        timeSpent: timeSpent,
        isReversed: isReversed,
      );
    }

    int correctCount = 0;
    int skippedCount = 0;
    final List<QuizAnswer> quizAnswers = [];

    // 各問題に対する回答を評価
    for (int i = 0; i < questions.length; i++) {
      final word = questions[i];
      final userAnswer = i < userAnswers.length ? userAnswers[i] : null;
      final correctAnswer = isReversed ? word.term : word.meaning;
      final isSkipped = userAnswer == null;
      final isCorrect = !isSkipped && userAnswer == correctAnswer;

      if (isCorrect) {
        correctCount++;
      }

      if (isSkipped) {
        skippedCount++;
      }

      quizAnswers.add(
        QuizAnswer(
          word: word,
          userAnswer: userAnswer,
          isCorrect: isCorrect,
          isSkipped: isSkipped,
        ),
      );
    }

    return QuizResult(
      answers: quizAnswers,
      totalQuestions: questions.length,
      correctAnswers: correctCount,
      skippedAnswers: skippedCount,
      timeSpent: timeSpent,
      isReversed: isReversed,
    );
  }
}

/// QuizServiceのプロバイダー
final quizServiceProvider = Provider<QuizService>((ref) {
  return QuizService();
});
