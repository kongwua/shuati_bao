import 'package:flutter/material.dart';

import '../../domain/enums/question_type.dart';
import '../../domain/models/question.dart';
import 'answer_inputs/fill_blank_input.dart';
import 'answer_inputs/multiple_choice_input.dart';
import 'answer_inputs/short_answer_input.dart';
import 'answer_inputs/single_choice_input.dart';
import 'answer_inputs/true_false_input.dart';

class QuestionCard extends StatelessWidget {
  final Question question;
  final String? userAnswer;
  final ValueChanged<String> onAnswerChanged;
  final bool showExplanation;

  const QuestionCard({
    super.key,
    required this.question,
    required this.userAnswer,
    required this.onAnswerChanged,
    this.showExplanation = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            Text(
              question.content,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            _buildInput(),
            if (showExplanation && _hasExplanation) ...[
              const SizedBox(height: 16),
              const Divider(),
              Text(
                '答案：${question.answer}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (question.explanation != null &&
                  question.explanation!.trim().isNotEmpty)
                Text('解析：${question.explanation}'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    if (question.type == QuestionType.readingPassage) {
      return Text(
        '阅读材料',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      );
    }
    return Row(
      children: [
        Chip(
          label: Text(_effectiveType.label),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildInput() {
    if (question.type == QuestionType.readingPassage) {
      return const SizedBox.shrink();
    }

    final effectiveType = _effectiveType;
    final answer = userAnswer ?? '';

    return switch (effectiveType) {
      QuestionType.singleChoice => SingleChoiceInput(
          options: question.options,
          value: answer.isEmpty ? null : answer,
          onChanged: onAnswerChanged,
        ),
      QuestionType.multipleChoice => MultipleChoiceInput(
          options: question.options,
          value: answer,
          onChanged: onAnswerChanged,
        ),
      QuestionType.trueFalse => TrueFalseInput(
          value: answer.isEmpty ? null : answer,
          onChanged: onAnswerChanged,
        ),
      QuestionType.fillBlank => FillBlankInput(
          value: answer,
          onChanged: onAnswerChanged,
        ),
      _ => ShortAnswerInput(
          value: answer,
          onChanged: onAnswerChanged,
        ),
    };
  }

  bool get _hasExplanation {
    return question.explanation != null &&
        question.explanation!.trim().isNotEmpty;
  }

  QuestionType get _effectiveType {
    if (question.type != QuestionType.readingSub) return question.type;

    if (question.options.length >= 2) {
      final normalized = _normalizeChoiceAnswer(question.answer);
      return normalized.length > 1
          ? QuestionType.multipleChoice
          : QuestionType.singleChoice;
    }

    final tf = _normalizeTrueFalseAnswer(question.answer);
    if (tf == '正确' || tf == '错误') return QuestionType.trueFalse;

    return QuestionType.shortAnswer;
  }

  static String _normalizeChoiceAnswer(String answer) {
    final letters = RegExp(r'[A-Za-z]')
        .allMatches(answer)
        .map((m) => m.group(0)!.toUpperCase())
        .toSet()
        .toList()
      ..sort();
    return letters.join();
  }

  static String _normalizeTrueFalseAnswer(String answer) {
    final trimmed = answer.trim();
    if (RegExp(r'^(正确|对|√|T|Y|是)$', caseSensitive: false).hasMatch(trimmed)) {
      return '正确';
    }
    if (RegExp(r'^(错误|错|×|X|F|否)$', caseSensitive: false).hasMatch(trimmed)) {
      return '错误';
    }
    return trimmed;
  }
}
