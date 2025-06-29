import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/quiz_settings.dart';
import '../data/repositories/quiz_settings_repository.dart';

final quizSettingsProvider = FutureProvider.autoDispose
    .family<QuizSettings?, ({int? wordbookId, int? sectionId})>((ref, params) {
      final repository = QuizSettingsRepository();
      return repository.getQuizSettings(
        wordbookId: params.wordbookId,
        sectionId: params.sectionId,
      );
    });

final quizSettingsActionProvider = Provider((ref) => QuizSettingsAction(ref));

class QuizSettingsAction {
  QuizSettingsAction(this.ref);
  final Ref ref;

  final _repository = QuizSettingsRepository();

  Future<int> saveQuizSettings(QuizSettings settings) async {
    final result = await _repository.saveQuizSettings(settings);
    ref.invalidate(quizSettingsProvider);
    return result;
  }

  Future<int> deleteQuizSettings(int id) async {
    final result = await _repository.deleteQuizSettings(id);
    ref.invalidate(quizSettingsProvider);
    return result;
  }
}
