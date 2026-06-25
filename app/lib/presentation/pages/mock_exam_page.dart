import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/question_type.dart';
import '../controllers/mock_exam_controller.dart';
import '../widgets/question_card.dart';
import 'mock_exam_result_page.dart';

class MockExamPage extends ConsumerWidget {
  final int bankId;
  final List<QuestionType> types;
  final int count;
  final int durationMinutes;

  const MockExamPage({
    super.key,
    required this.bankId,
    required this.types,
    required this.count,
    required this.durationMinutes,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = MockExamArgs(
      bankId: bankId,
      types: types,
      count: count,
      durationMinutes: durationMinutes,
    );
    final state = ref.watch(mockExamControllerProvider(args));
    final controller = ref.read(mockExamControllerProvider(args).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('模拟考试'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                _formatTime(state.remainingSeconds),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(context, state, controller),
      bottomNavigationBar: state.questions.isEmpty || state.isFinished
          ? null
          : _BottomBar(state: state, controller: controller),
      floatingActionButton: state.questions.isEmpty || state.isFinished
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _confirmSubmit(context, controller),
              label: const Text('交卷'),
              icon: const Icon(Icons.check),
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MockExamState state,
    MockExamController controller,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(child: Text(state.error!));
    }
    final question = state.currentQuestion;
    if (question == null) {
      return const Center(child: Text('没有题目'));
    }

    return SingleChildScrollView(
      child: QuestionCard(
        question: question,
        userAnswer: state.answers[question.id],
        onAnswerChanged: controller.answer,
        showExplanation: false,
      ),
    );
  }

  Future<void> _confirmSubmit(
    BuildContext context,
    MockExamController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认交卷'),
        content: const Text('交卷后将无法修改答案，是否继续？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('交卷'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final result = await controller.submit();
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => MockExamResultPage(result: result),
          ),
        );
      }
    }
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _BottomBar extends StatelessWidget {
  final MockExamState state;
  final MockExamController controller;

  const _BottomBar({required this.state, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: state.currentIndex > 0 ? controller.previous : null,
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${state.currentIndex + 1} / ${state.questions.length}',
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: state.currentIndex < state.questions.length - 1
                  ? controller.next
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
