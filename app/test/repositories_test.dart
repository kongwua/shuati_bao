import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shuati_bao/data/db/database_helper.dart';
import 'package:shuati_bao/data/repositories/question_bank_repository.dart';
import 'package:shuati_bao/data/repositories/question_repository.dart';
import 'package:shuati_bao/data/repositories/user_state_repository.dart';
import 'package:shuati_bao/domain/enums/question_type.dart';
import 'package:shuati_bao/domain/models/question.dart';
import 'package:shuati_bao/domain/models/question_bank.dart';

void main() {
  group('Repositories', () {
    late QuestionBankRepository bankRepo;
    late QuestionRepository questionRepo;
    late UserStateRepository userRepo;

    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      final db = await DatabaseHelper.createInMemory();
      DatabaseHelper.setTestDatabase(db);
      bankRepo = QuestionBankRepository();
      questionRepo = QuestionRepository();
      userRepo = UserStateRepository();
    });

    tearDown(() async {
      final db = await DatabaseHelper.database;
      await db.close();
    });

    test('inserts bank and questions', () async {
      final bankId = await bankRepo.insert(QuestionBank(
        name: 'Test Bank',
        createdAt: DateTime.now(),
      ));
      expect(bankId, greaterThan(0));

      final ids = await questionRepo.insertQuestions([
        Question(
          bankId: bankId,
          type: QuestionType.singleChoice,
          content: 'Q1',
          options: ['A', 'B'],
          answer: 'A',
          orderIndex: 1,
        ),
        Question(
          bankId: bankId,
          type: QuestionType.multipleChoice,
          content: 'Q2',
          options: ['A', 'B', 'C'],
          answer: 'AB',
          orderIndex: 2,
        ),
      ]);
      expect(ids.length, 2);

      final questions = await questionRepo.getByBankId(bankId);
      expect(questions.length, 2);

      final counts = await questionRepo.countByType(bankId);
      expect(counts[QuestionType.singleChoice], 1);
      expect(counts[QuestionType.multipleChoice], 1);
    });

    test('deleting bank cascades to questions', () async {
      final bankId = await bankRepo.insert(QuestionBank(
        name: 'Temp Bank',
        createdAt: DateTime.now(),
      ));
      await questionRepo.insertQuestions([
        Question(
          bankId: bankId,
          type: QuestionType.singleChoice,
          content: 'Q',
          answer: 'A',
          orderIndex: 1,
        ),
      ]);
      await bankRepo.delete(bankId);
      final questions = await questionRepo.getByBankId(bankId);
      expect(questions, isEmpty);
    });

    test('records favorite and wrong states', () async {
      final bankId = await bankRepo.insert(QuestionBank(
        name: 'State Bank',
        createdAt: DateTime.now(),
      ));
      final ids = await questionRepo.insertQuestions([
        Question(
          bankId: bankId,
          type: QuestionType.singleChoice,
          content: 'Q',
          answer: 'A',
          orderIndex: 1,
        ),
      ]);
      final qid = ids.first;

      await userRepo.setFavorite(qid, true);
      await userRepo.recordAnswer(
        questionId: qid,
        answer: 'B',
        isCorrect: false,
        incrementWrongCount: true,
      );

      final favorites = await userRepo.getFavoriteQuestionIds(bankId);
      expect(favorites, [qid]);

      final wrongs = await userRepo.getWrongQuestionIds(bankId);
      expect(wrongs, [qid]);

      final state = await userRepo.get(qid);
      expect(state!.isFavorite, isTrue);
      expect(state.wrongCount, 1);
    });
  });
}
