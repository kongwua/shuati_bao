import '../enums/question_type.dart';
import '../models/question.dart';

class ScoringResult {
  final bool isCorrect;
  final double score;

  const ScoringResult(this.isCorrect, this.score);
}

class ScoringEngine {
  static ScoringResult evaluate(
    Question question,
    String? userAnswer,
    double points,
  ) {
    if (userAnswer == null || userAnswer.trim().isEmpty) {
      return const ScoringResult(false, 0);
    }

    final effectiveType = _effectiveType(question);

    switch (effectiveType) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
        final correct = _normalize(userAnswer) == _normalize(question.answer);
        return ScoringResult(correct, correct ? points : 0);
      case QuestionType.multipleChoice:
        final correctSet = _normalize(question.answer).split('')..sort();
        final userSet = _normalize(userAnswer).split('')..sort();
        final correct = userSet.isNotEmpty &&
            userSet.length == correctSet.length &&
            userSet.every((c) => correctSet.contains(c));
        return ScoringResult(correct, correct ? points : 0);
      case QuestionType.fillBlank:
        final blanks = _splitBlanks(question.answer);
        final userBlanks = _splitBlanks(userAnswer);
        if (userBlanks.length != blanks.length) {
          return const ScoringResult(false, 0);
        }
        final allCorrect = List.generate(
          blanks.length,
          (i) => _normalize(userBlanks[i]) == _normalize(blanks[i]),
        ).every((v) => v);
        return ScoringResult(allCorrect, allCorrect ? points : 0);
      default:
        return const ScoringResult(false, 0);
    }
  }

  /// Determines the effective type for scoring. For reading sub-questions,
  /// infer whether it behaves like a choice, true/false, or subjective question.
  static QuestionType _effectiveType(Question question) {
    if (question.type != QuestionType.readingSub) return question.type;

    if (question.options.length >= 2) {
      final answer = _normalizeChoiceAnswer(question.answer);
      return answer.length > 1
          ? QuestionType.multipleChoice
          : QuestionType.singleChoice;
    }

    final tfAnswer = _normalizeTrueFalseAnswer(question.answer);
    if (tfAnswer == '正确' || tfAnswer == '错误') {
      return QuestionType.trueFalse;
    }

    return QuestionType.shortAnswer;
  }

  static List<String> _splitBlanks(String input) {
    final separators = RegExp(r'[\|\；\;\,\，]');
    return input.split(separators).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  }

  static String _normalize(String input) {
    return input.trim().replaceAll(RegExp(r'\s+'), '').toUpperCase();
  }

  static String _normalizeChoiceAnswer(String answer) {
    final letters = RegExp(r'[A-Za-z]')
        .allMatches(answer)
        .map((m) => m.group(0)!.toUpperCase())
        .toList();
    final seen = <String>{};
    final result = <String>[];
    for (final letter in letters) {
      if (seen.add(letter)) {
        result.add(letter);
      }
    }
    return result.join();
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
