import 'package:flutter_test/flutter_test.dart';
import 'package:shuati_bao/domain/enums/question_type.dart';
import 'package:shuati_bao/domain/models/question.dart';
import 'package:shuati_bao/domain/scoring/scoring_engine.dart';

Question _q(
  QuestionType type, {
  required String answer,
  List<String> options = const [],
}) {
  return Question(
    bankId: 1,
    type: type,
    content: 'content',
    options: options,
    answer: answer,
    orderIndex: 1,
  );
}

void main() {
  group('ScoringEngine', () {
    test('single choice correct', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.singleChoice, answer: 'B', options: ['A', 'B']),
        'B',
        10,
      );
      expect(result.isCorrect, isTrue);
      expect(result.score, 10);
    });

    test('single choice wrong', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.singleChoice, answer: 'B'),
        'A',
        10,
      );
      expect(result.isCorrect, isFalse);
      expect(result.score, 0);
    });

    test('multiple choice all correct', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.multipleChoice, answer: 'ABCD'),
        'ABCD',
        10,
      );
      expect(result.isCorrect, isTrue);
    });

    test('multiple choice partial is wrong', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.multipleChoice, answer: 'ABCD'),
        'ABC',
        10,
      );
      expect(result.isCorrect, isFalse);
    });

    test('true/false correct', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.trueFalse, answer: '正确'),
        '正确',
        10,
      );
      expect(result.isCorrect, isTrue);
    });

    test('fill blank correct', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.fillBlank, answer: 'foo|bar'),
        'foo|bar',
        10,
      );
      expect(result.isCorrect, isTrue);
    });

    test('short answer not scored', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.shortAnswer, answer: 'anything'),
        'anything',
        10,
      );
      expect(result.isCorrect, isFalse);
      expect(result.score, 0);
    });

    test('reading sub choice inferred', () {
      final result = ScoringEngine.evaluate(
        _q(QuestionType.readingSub, answer: 'A', options: ['A', 'B', 'C']),
        'A',
        10,
      );
      expect(result.isCorrect, isTrue);
    });
  });
}
