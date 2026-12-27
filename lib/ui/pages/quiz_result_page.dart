import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_routes.dart';
import '../../providers/quiz_provider.dart';
import '../../utils/logger.dart';

class QuizResultPage extends ConsumerWidget {
  const QuizResultPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizProvider);
    final correctCount = quizState.answers.where((a) => a.isCorrect).length;
    final totalCount = quizState.answers.length;
    final correctRate = totalCount > 0 ? correctCount / totalCount * 100 : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('クイズ結果'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text(
              '結果: $correctCount / $totalCount 問正解',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Text(
              '正答率: ${correctRate.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 40),
            _buildResultList(context, quizState),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Logger.info('クイズ設定画面に戻る');
                    context.push(AppRoutes.quizSettings);
                  },
                  child: const Text('設定に戻る'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Logger.info('同じ設定でクイズを再開');
                    context.push(AppRoutes.quiz);
                  },
                  child: const Text('再挑戦'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Logger.info('単語帳一覧に戻る');
                    context.go(AppRoutes.home);
                  },
                  child: const Text('終了'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultList(BuildContext context, QuizState state) {
    return Expanded(
      child: ListView.builder(
        itemCount: state.answers.length,
        itemBuilder: (context, index) {
          final answer = state.answers[index];
          final question = state.questions[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            color: answer.isCorrect ? Colors.green.shade50 : Colors.red.shade50,
            child: ListTile(
              title: Text(
                question.questionText,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('あなたの回答: ${answer.userAnswer}'),
                  Text('正解: ${question.correctAnswer}'),
                ],
              ),
              leading: Icon(
                answer.isCorrect ? Icons.check_circle : Icons.cancel,
                color: answer.isCorrect ? Colors.green : Colors.red,
              ),
            ),
          );
        },
      ),
    );
  }
}
