import '../../domain/enums/question_type.dart';

class ParsedQuestion {
  final QuestionType type;
  final String rawNumber;
  final String content;
  final List<String> options;
  final String answer;
  final String? explanation;
  final int orderIndex;
  final int? parentOrderIndex;
  final String? tag;

  const ParsedQuestion({
    required this.type,
    this.rawNumber = '',
    required this.content,
    this.options = const [],
    this.answer = '',
    this.explanation,
    required this.orderIndex,
    this.parentOrderIndex,
    this.tag,
  });

  bool get isObjective =>
      type == QuestionType.singleChoice ||
      type == QuestionType.multipleChoice ||
      type == QuestionType.trueFalse ||
      type == QuestionType.fillBlank;

  ParsedQuestion copyWith({
    QuestionType? type,
    String? rawNumber,
    String? content,
    List<String>? options,
    String? answer,
    String? explanation,
    int? orderIndex,
    int? parentOrderIndex,
    String? tag,
  }) {
    return ParsedQuestion(
      type: type ?? this.type,
      rawNumber: rawNumber ?? this.rawNumber,
      content: content ?? this.content,
      options: options ?? this.options,
      answer: answer ?? this.answer,
      explanation: explanation ?? this.explanation,
      orderIndex: orderIndex ?? this.orderIndex,
      parentOrderIndex: parentOrderIndex ?? this.parentOrderIndex,
      tag: tag ?? this.tag,
    );
  }
}

class ParseResult {
  final List<ParsedQuestion> questions;
  final List<String> errors;

  const ParseResult({required this.questions, required this.errors});
}
