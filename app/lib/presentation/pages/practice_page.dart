import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/question_type.dart';
import '../../domain/enums/session_mode.dart';
import '../controllers/practice_controller.dart';
import '../widgets/question_card.dart';

class PracticePage extends ConsumerWidget {
  final int bankId;
  final SessionMode mode;
  final Map<String, dynamic> config;

  const PracticePage({
    super.key,
    required this.bankId,
    required this.mode,
    this.config = const {},
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = PracticeArgs(bankId: bankId, mode: mode, config: config);
    final state = ref.watch(practiceControllerProvider(args));
    final controller = ref.read(practiceControllerProvider(args).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(mode.label),
        bottom: state.questions.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                  value: (state.currentIndex + 1) / state.questions.length,
                ),
              ),
      ),
      body: _buildBody(context, state, controller),
      bottomNavigationBar: state.questions.isEmpty
          ? null
          : _BottomBar(state: state, controller: controller),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PracticeState state,
    PracticeController controller,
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
        showExplanation: state.showExplanation,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final PracticeState state;
  final PracticeController controller;

  const _BottomBar({required this.state, required this.controller});

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion!;
    final isPassage = question.type == QuestionType.readingPassage;
    final hasResult = state.results[question.id] != null;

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
              icon: Icon(
                state.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: state.isFavorite ? Colors.red : null,
              ),
              onPressed: controller.toggleFavorite,
            ),
            if (!isPassage)
              IconButton(
                icon: Icon(
                  state.showExplanation
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
                onPressed: hasResult ? controller.toggleExplanation : null,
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
