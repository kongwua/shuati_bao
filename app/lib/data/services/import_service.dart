import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/encoding_detector.dart';
import '../../domain/enums/question_type.dart';
import '../../domain/models/question.dart';
import '../../domain/models/question_bank.dart';
import '../parser/txt_parser.dart';
import '../parser/txt_parser_models.dart';
import '../repositories/question_bank_repository.dart';
import '../repositories/question_repository.dart';

class ImportResult {
  final int bankId;
  final String bankName;
  final int questionCount;
  final List<String> errors;

  const ImportResult({
    required this.bankId,
    required this.bankName,
    required this.questionCount,
    required this.errors,
  });
}

class ImportService {
  final QuestionBankRepository _bankRepo;
  final QuestionRepository _questionRepo;

  ImportService({
    QuestionBankRepository? bankRepo,
    QuestionRepository? questionRepo,
  })  : _bankRepo = bankRepo ?? QuestionBankRepository(),
        _questionRepo = questionRepo ?? QuestionRepository();

  Future<ImportResult> importFromFile(
    String filePath, {
    String? desiredName,
  }) async {
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    final decoded = EncodingDetector.decode(bytes);

    final parseResult = TxtParser.parse(decoded.text);

    if (parseResult.questions.isEmpty) {
      throw Exception('未识别到题目，请检查文件格式。');
    }

    final bankName = desiredName ?? _bankNameFromPath(filePath);
    final uniqueName = await _ensureUniqueBankName(bankName);

    final bankId = await _bankRepo.insert(QuestionBank(
      name: uniqueName,
      sourcePath: filePath,
      createdAt: DateTime.now(),
    ));

    final passages = _buildPassages(bankId, parseResult.questions);
    final passageIds = passages.isEmpty
        ? <int>[]
        : await _questionRepo.insertQuestions(passages);

    final parentIdMap = <int, int>{};
    var index = 0;
    for (final parsed in parseResult.questions) {
      if (parsed.type == QuestionType.readingPassage) {
        parentIdMap[parsed.orderIndex] = passageIds[index++];
      }
    }

    final others = _buildOthers(bankId, parseResult.questions, parentIdMap);
    await _questionRepo.insertQuestions(others);

    final totalCount = passages.length + others.length;
    await _bankRepo.updateQuestionCount(bankId, totalCount);

    return ImportResult(
      bankId: bankId,
      bankName: uniqueName,
      questionCount: totalCount,
      errors: parseResult.errors,
    );
  }

  static String _bankNameFromPath(String filePath) {
    final base = p.basenameWithoutExtension(filePath);
    return base.replaceAll(RegExp(r'\.(txt|TXT)$'), '');
  }

  Future<String> _ensureUniqueBankName(String baseName) async {
    final existing = await _bankRepo.getAll();
    final names = existing.map((b) => b.name).toSet();
    if (!names.contains(baseName)) return baseName;

    int suffix = 1;
    while (names.contains('$baseName($suffix)')) {
      suffix++;
    }
    return '$baseName($suffix)';
  }

  List<Question> _buildPassages(
    int bankId,
    List<ParsedQuestion> parsedQuestions,
  ) {
    return parsedQuestions
        .where((p) => p.type == QuestionType.readingPassage)
        .map((parsed) => Question(
              bankId: bankId,
              type: QuestionType.readingPassage,
              content: parsed.content,
              answer: '',
              orderIndex: parsed.orderIndex,
              tag: parsed.tag,
            ))
        .toList();
  }

  List<Question> _buildOthers(
    int bankId,
    List<ParsedQuestion> parsedQuestions,
    Map<int, int> parentIdMap,
  ) {
    return parsedQuestions
        .where((p) => p.type != QuestionType.readingPassage)
        .map((parsed) => Question(
              bankId: bankId,
              type: parsed.type,
              content: parsed.content,
              options: parsed.options,
              answer: parsed.answer,
              explanation: parsed.explanation,
              orderIndex: parsed.orderIndex,
              parentQuestionId: parsed.parentOrderIndex != null
                  ? parentIdMap[parsed.parentOrderIndex]
                  : null,
              tag: parsed.tag,
            ))
        .toList();
  }
}
