import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shuati_bao/data/db/database_helper.dart';
import 'package:shuati_bao/data/repositories/question_bank_repository.dart';
import 'package:shuati_bao/data/repositories/question_repository.dart';
import 'package:shuati_bao/domain/enums/question_type.dart';
import 'package:shuati_bao/domain/models/question.dart';
import 'package:shuati_bao/domain/models/question_bank.dart';
import 'package:shuati_bao/presentation/controllers/mock_exam_controller.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final db = await DatabaseHelper.createInMemory();
    DatabaseHelper.setTestDatabase(db);
    addTearDown(() => DatabaseHelper.closeIfCurrent(db));
  });

  test('MockExamController loads questions and submits result', () async {
    final bankId = await _createBank();
    final controller = MockExamController(
      MockExamArgs(
        bankId: bankId,
        types: [QuestionType.singleChoice],
        count: 1,
        durationMinutes: 1,
      ),
    );
    await controller.load();

    expect(controller.state.questions.length, 1);
    controller.answer('A');
    final result = await controller.submit();

    expect(result.totalQuestions, 1);
    expect(result.correctCount, 1);
    expect(result.obtainedScore, 1.0);
    controller.dispose();
  });
}

Future<int> _createBank() async {
  final bankRepo = QuestionBankRepository();
  final questionRepo = QuestionRepository();
  final bankId = await bankRepo.insert(
    QuestionBank(name: '测试题库', createdAt: DateTime.now()),
  );
  await questionRepo.insertQuestions([
    Question(
      bankId: bankId,
      type: QuestionType.singleChoice,
      content: '题干',
      options: ['选项一', '选项二'],
      answer: 'A',
      explanation: '解析',
      orderIndex: 0,
    ),
  ]);
  return bankId;
}
