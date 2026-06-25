import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shuati_bao/data/db/database_helper.dart';
import 'package:shuati_bao/data/repositories/question_bank_repository.dart';
import 'package:shuati_bao/data/repositories/question_repository.dart';
import 'package:shuati_bao/domain/enums/question_type.dart';
import 'package:shuati_bao/domain/enums/session_mode.dart';
import 'package:shuati_bao/domain/models/question.dart';
import 'package:shuati_bao/domain/models/question_bank.dart';
import 'package:shuati_bao/presentation/controllers/practice_controller.dart';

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

  test('PracticeController loads sequential questions', () async {
    final bankId = await _createBankWithQuestions();
    final controller = PracticeController(
      PracticeArgs(bankId: bankId, mode: SessionMode.sequential),
    );

    await controller.load();

    expect(controller.state.questions.length, 1);
    expect(controller.state.isLoading, false);
    controller.dispose();
  });

  test('PracticeController answers a question', () async {
    final bankId = await _createBankWithQuestions();
    final controller = PracticeController(
      PracticeArgs(bankId: bankId, mode: SessionMode.sequential),
    );
    await controller.load();

    await controller.answer('A');

    expect(controller.state.answers.length, 1);
    expect(controller.state.results.values.first, true);
    expect(controller.state.showExplanation, true);
    controller.dispose();
  });
}

Future<int> _createBankWithQuestions() async {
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
