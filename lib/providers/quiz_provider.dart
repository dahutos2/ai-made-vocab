import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuizQuestion {
  QuizQuestion({
    required this.questionText,
    required this.correctAnswer,
    required this.options,
  });
  final String questionText;
  final String correctAnswer;
  final List<String> options;
}

class QuizAnswer {
  QuizAnswer({required this.userAnswer, required this.isCorrect});
  final String userAnswer;
  final bool isCorrect;
}

class QuizState {
  QuizState({
    required this.questions,
    required this.answers,
    required this.currentIndex,
    required this.isCompleted,
  });
  final List<QuizQuestion> questions;
  final List<QuizAnswer> answers;
  final int currentIndex;
  final bool isCompleted;

  QuizState copyWith({
    List<QuizQuestion>? questions,
    List<QuizAnswer>? answers,
    int? currentIndex,
    bool? isCompleted,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      currentIndex: currentIndex ?? this.currentIndex,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier()
    : super(
        QuizState(
          questions: [],
          answers: [],
          currentIndex: 0,
          isCompleted: false,
        ),
      );

  void setQuestions(List<QuizQuestion> questions) {
    state = state.copyWith(
      questions: questions,
      currentIndex: 0,
      answers: [],
      isCompleted: false,
    );
  }

  void answerQuestion(String answer) {
    if (state.currentIndex >= state.questions.length) return;

    final currentQuestion = state.questions[state.currentIndex];
    final isCorrect = answer == currentQuestion.correctAnswer;

    final newAnswers = List<QuizAnswer>.from(state.answers)
      ..add(QuizAnswer(userAnswer: answer, isCorrect: isCorrect));

    final newIndex = state.currentIndex + 1;
    final isCompleted = newIndex >= state.questions.length;

    state = state.copyWith(
      answers: newAnswers,
      currentIndex: newIndex,
      isCompleted: isCompleted,
    );
  }

  void reset() {
    state = QuizState(
      questions: [],
      answers: [],
      currentIndex: 0,
      isCompleted: false,
    );
  }
}

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState>((ref) {
  return QuizNotifier();
});
