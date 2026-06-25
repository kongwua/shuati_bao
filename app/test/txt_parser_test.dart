import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shuati_bao/data/parser/txt_parser.dart';
import 'package:shuati_bao/domain/enums/question_type.dart';

void main() {
  group('TxtParser', () {
    test('parses single choice question', () {
      final raw = '''一.选择题
1. 医学科学证明，如果人的大脑皮层受损，就会丧失思维能力，没有意识。这说明( )。
A、 人脑是意识的源泉
B、 人脑是意识的物质器官
C、 人脑健康自然会有正确的意识
D、 意识是对外界事物的正确反映
答案：B
解析：意识是人脑的机能和属性。

2. 空间是指物质运动的( )。
A、 持续性
B、 顺序性
C、 广延性
D、 规律性
答案：C
''';
      final result = TxtParser.parse(raw);
      expect(result.errors, isEmpty);
      expect(result.questions.length, 2);
      final q = result.questions.first;
      expect(q.type, QuestionType.singleChoice);
      expect(q.answer, 'B');
      expect(q.options.length, 4);
      expect(q.explanation, isNotNull);
    });

    test('parses multiple choice answer', () {
      final raw = '''一.选择题
1. 资本集中的直接后果是( )。
A、 社会总资本急剧增加
B、 社会就业率明显提高
C、 个别资本规模迅速扩大
D、 绝对剩余价值总量快速增长
答案：ABCD
''';
      final result = TxtParser.parse(raw);
      expect(result.questions.first.type, QuestionType.multipleChoice);
      expect(result.questions.first.answer, 'ABCD');
    });

    test('parses true/false question', () {
      final raw = '''二.判断题
1. 把经过实践检验的理论看成绝对真理，并当作检验其他一切认识真理性的标准，这是一种形而上学的观点。
答案：正确
''';
      final result = TxtParser.parse(raw);
      expect(result.questions.first.type, QuestionType.trueFalse);
      expect(result.questions.first.answer, '正确');
    });

    test('parses marxism fixture', () {
      final file = File('assets/fixtures/marxism_bank.txt');
      final text = file.readAsStringSync();
      final result = TxtParser.parse(text);
      expect(result.questions.length, greaterThan(50));
      expect(result.questions.every((q) => q.content.isNotEmpty), isTrue);
    });

    test('parses template fixture', () {
      final file = File('assets/fixtures/template.txt');
      final text = file.readAsStringSync();
      final result = TxtParser.parse(text);
      final typeSet = result.questions.map((q) => q.type).toSet();
      expect(typeSet, contains(QuestionType.singleChoice));
      expect(typeSet, contains(QuestionType.trueFalse));
      expect(typeSet, contains(QuestionType.fillBlank));
      expect(typeSet, contains(QuestionType.shortAnswer));
      expect(typeSet, contains(QuestionType.readingPassage));
      expect(typeSet, contains(QuestionType.readingSub));
    });
  });
}
