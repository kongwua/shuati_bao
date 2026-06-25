import '../../domain/enums/question_type.dart';
import 'txt_parser_models.dart';

class TxtParser {
  static ParseResult parse(String text, {QuestionType defaultType = QuestionType.singleChoice}) {
    return _Parser(text, defaultType: defaultType).parse();
  }
}

class _Parser {
  final List<String> lines;
  final QuestionType defaultType;

  _Parser(String text, {required this.defaultType})
      : lines = text.split('\n');

  int _index = 0;
  int _orderIndex = 0;
  QuestionType _currentType = QuestionType.singleChoice;
  String _currentTag = '';
  int? _readingParentOrderIndex;
  final List<String> _readingPassageLines = [];
  final List<ParsedQuestion> _questions = [];
  final List<String> _errors = [];

  static final _sectionHeaderRegExp = RegExp(
    r'^(?:[一二三四五六七八九十]+|\d+)[\.．、,，\s]*'
    r'(选择题|判断题|填空题|简答题|名词解释|阅读题|阅读理解)',
  );

  static final _passageHeaderRegExp = RegExp(
    r'^(?:阅读题|阅读材料|材料)[一二三四五六七八九十\d]+[、,，.．\s]*|'
    r'^阅读[（(].*?[）)]\s*',
  );

  static final _questionNumberRegExp = RegExp(r'^(\d+)[\.．、]\s*(.*)$');
  static final _optionRegExp = RegExp(r'^([A-Ha-h])[\.．、,，]\s*(.*)$');
  static final _answerRegExp = RegExp(r'^答案[\:：]\s*(.*)$');
  static final _explanationRegExp = RegExp(r'^解析[\:：]\s*(.*)$');

  ParseResult parse() {
    while (_index < lines.length) {
      final rawLine = lines[_index];
      final line = rawLine.replaceAll('\r', '');
      final trimmed = line.trim();

      if (trimmed.isEmpty || _isNoiseLine(trimmed)) {
        _index++;
        continue;
      }

      final sectionType = _matchSectionHeader(trimmed);
      if (sectionType != null) {
        _finalizeReadingPassage();
        _currentType = sectionType.type;
        _currentTag = sectionType.label;
        _readingParentOrderIndex = null;
        _readingPassageLines.clear();
        _index++;
        continue;
      }

      if (_currentType == QuestionType.readingPassage ||
          _currentTag.contains('阅读')) {
        if (_passageHeaderRegExp.hasMatch(trimmed)) {
          _finalizeReadingPassage();
          _orderIndex++;
          _readingParentOrderIndex = _orderIndex;
          _readingPassageLines.add(_extractPassageHeaderContent(trimmed));
          _index++;
          continue;
        }

        final numberMatch = _questionNumberRegExp.firstMatch(trimmed);
        if (numberMatch != null && _readingParentOrderIndex != null) {
          _parseQuestionBlock(
            startMatch: numberMatch,
            type: QuestionType.readingSub,
            tag: _currentTag,
            parentOrderIndex: _readingParentOrderIndex,
          );
          continue;
        }

        // Continuation of the current reading passage.
        _readingPassageLines.add(line.trimRight());
        _index++;
        continue;
      }

      final numberMatch = _questionNumberRegExp.firstMatch(trimmed);
      if (numberMatch != null) {
        _parseQuestionBlock(
          startMatch: numberMatch,
          type: _currentType,
          tag: _currentTag,
        );
        continue;
      }

      _errors.add('第 ${_index + 1} 行无法识别：$trimmed');
      _index++;
    }

    _finalizeReadingPassage();
    return ParseResult(questions: _questions, errors: _errors);
  }

  ({QuestionType type, String label})? _matchSectionHeader(String line) {
    final match = _sectionHeaderRegExp.firstMatch(line);
    if (match == null) return null;
    final label = match.group(1)!;
    final type = _typeFromLabel(label);
    return (type: type, label: label);
  }

  static QuestionType _typeFromLabel(String label) {
    return switch (label) {
      '选择题' => QuestionType.singleChoice,
      '判断题' => QuestionType.trueFalse,
      '填空题' => QuestionType.fillBlank,
      '简答题' || '名词解释' => QuestionType.shortAnswer,
      '阅读题' || '阅读理解' => QuestionType.readingPassage,
      _ => QuestionType.singleChoice,
    };
  }

  static bool _isNoiseLine(String line) {
    final lower = line.toLowerCase();
    if (lower.startsWith('ps') || lower.startsWith('p.s')) return true;
    // Skip lines that are only punctuation or separators.
    if (RegExp(r'^[\s\-\—\=\*]+$').hasMatch(line)) return true;
    return false;
  }

  static String _extractPassageHeaderContent(String line) {
    // Remove the prefix like "阅读题一、" and keep the rest.
    return line.replaceFirst(_passageHeaderRegExp, '').trim();
  }

  void _finalizeReadingPassage() {
    if (_readingParentOrderIndex == null) return;
    final content = _readingPassageLines
        .where((s) => s.trim().isNotEmpty)
        .join('\n')
        .trim();
    if (content.isEmpty) return;

    _questions.add(ParsedQuestion(
      type: QuestionType.readingPassage,
      rawNumber: _readingParentOrderIndex.toString(),
      content: content,
      orderIndex: _readingParentOrderIndex!,
      tag: _currentTag,
    ));
    _readingPassageLines.clear();
  }

  void _parseQuestionBlock({
    required RegExpMatch startMatch,
    required QuestionType type,
    required String tag,
    int? parentOrderIndex,
  }) {
    _orderIndex++;
    final orderIndex = _orderIndex;
    final rawNumber = startMatch.group(1)!;
    final contentLines = <String>[startMatch.group(2)!.trim()];
    final options = <String>[];
    String answer = '';
    String explanation = '';

    _index++;

    bool answerSeen = false;
    bool explanationSeen = false;

    while (_index < lines.length) {
      final rawLine = lines[_index];
      final line = rawLine.replaceAll('\r', '');
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        _index++;
        continue;
      }

      if (_isNoiseLine(trimmed)) {
        _index++;
        continue;
      }

      if (_matchSectionHeader(trimmed) != null) break;
      if (_passageHeaderRegExp.hasMatch(trimmed)) break;
      if (_questionNumberRegExp.hasMatch(trimmed)) break;

      final optionMatch = _optionRegExp.firstMatch(trimmed);
      if (optionMatch != null) {
        options.add(optionMatch.group(2)!.trim());
        _index++;
        continue;
      }

      final answerMatch = _answerRegExp.firstMatch(trimmed);
      if (answerMatch != null) {
        answer = answerMatch.group(1)!.trim();
        answerSeen = true;
        _index++;
        continue;
      }

      final explanationMatch = _explanationRegExp.firstMatch(trimmed);
      if (explanationMatch != null) {
        explanation = explanationMatch.group(1)!.trim();
        explanationSeen = true;
        _index++;
        continue;
      }

      // Continuation line.
      if (explanationSeen) {
        explanation += '\n${line.trim()}';
        _index++;
      } else if (answerSeen) {
        // If there's text after the answer line without an explicit "解析",
        // treat it as the explanation.
        explanation = line.trim();
        explanationSeen = true;
        _index++;
      } else if (options.isEmpty) {
        // Still part of the question stem.
        contentLines.add(line.trim());
        _index++;
      } else {
        // Part of the last option (multiline option).
        options[options.length - 1] += '\n${line.trim()}';
        _index++;
      }
    }

    QuestionType finalType = type;
    if (type == QuestionType.singleChoice) {
      final normalizedAnswer = _normalizeChoiceAnswer(answer);
      if (normalizedAnswer.length > 1) {
        finalType = QuestionType.multipleChoice;
      }
      answer = normalizedAnswer;
    } else if (type == QuestionType.multipleChoice) {
      answer = _normalizeChoiceAnswer(answer);
    } else if (type == QuestionType.trueFalse) {
      answer = _normalizeTrueFalseAnswer(answer);
    } else if (type == QuestionType.readingSub) {
      // Reading sub-questions may be choice/judgment/etc. Infer from answer/options
      // for normalization, but keep the type as readingSub.
      final inferred = _inferSubQuestionType(answer, options);
      if (inferred == QuestionType.singleChoice ||
          inferred == QuestionType.multipleChoice) {
        final normalizedAnswer = _normalizeChoiceAnswer(answer);
        if (normalizedAnswer.length > 1) {
          // Keep readingSub but normalize multi-select answers.
        }
        answer = normalizedAnswer;
      } else if (inferred == QuestionType.trueFalse) {
        answer = _normalizeTrueFalseAnswer(answer);
      }
    }

    if (contentLines.isEmpty || contentLines.every((s) => s.isEmpty)) {
      _errors.add('第 $orderIndex 题缺少题干');
    }

    final content = contentLines.where((s) => s.isNotEmpty).join('\n').trim();

    _questions.add(ParsedQuestion(
      type: finalType,
      rawNumber: rawNumber,
      content: content,
      options: options,
      answer: answer,
      explanation: explanation.isEmpty ? null : explanation,
      orderIndex: orderIndex,
      parentOrderIndex: parentOrderIndex,
      tag: tag.isEmpty ? null : tag,
    ));
  }

  static QuestionType _inferSubQuestionType(String answer, List<String> options) {
    if (options.isNotEmpty) {
      final normalized = _normalizeChoiceAnswer(answer);
      return normalized.length > 1
          ? QuestionType.multipleChoice
          : QuestionType.singleChoice;
    }
    final normalized = _normalizeTrueFalseAnswer(answer);
    if (normalized == '正确' || normalized == '错误') {
      return QuestionType.trueFalse;
    }
    return QuestionType.shortAnswer;
  }

  static String _normalizeChoiceAnswer(String answer) {
    // Extract English letters, uppercase, remove duplicates while preserving order.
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
