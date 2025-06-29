import 'word.dart';

class QuizAnswer {
  QuizAnswer({
    required this.word,
    required this.userAnswer,
    required this.isCorrect,
    required this.isSkipped,
  });

  final Word word;
  final String? userAnswer;
  final bool isCorrect;
  final bool isSkipped;
}

class QuizResult {
  QuizResult({
    required this.answers,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.skippedAnswers,
    required this.timeSpent,
    required this.isReversed,
  });

  final List<QuizAnswer> answers;
  final int totalQuestions;
  final int correctAnswers;
  final int skippedAnswers;
  final int timeSpent; // 秒単位
  final bool isReversed;

  double get correctRate =>
      totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;
}
