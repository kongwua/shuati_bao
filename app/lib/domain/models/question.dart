import 'dart:convert';

import '../enums/question_type.dart';

class Question {
  final int? id;
  final int bankId;
  final QuestionType type;
  final String content;
  final List<String> options;
  final String answer;
  final String? explanation;
  final int orderIndex;
  final int? parentQuestionId;
  final String? tag;

  const Question({
    this.id,
    required this.bankId,
    required this.type,
    required this.content,
    this.options = const [],
    required this.answer,
    this.explanation,
    required this.orderIndex,
    this.parentQuestionId,
    this.tag,
  });

  Question copyWith({
    int? id,
    int? bankId,
    QuestionType? type,
    String? content,
    List<String>? options,
    String? answer,
    String? explanation,
    int? orderIndex,
    int? parentQuestionId,
    String? tag,
  }) {
    return Question(
      id: id ?? this.id,
      bankId: bankId ?? this.bankId,
      type: type ?? this.type,
      content: content ?? this.content,
      options: options ?? this.options,
      answer: answer ?? this.answer,
      explanation: explanation ?? this.explanation,
      orderIndex: orderIndex ?? this.orderIndex,
      parentQuestionId: parentQuestionId ?? this.parentQuestionId,
      tag: tag ?? this.tag,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bank_id': bankId,
      'type': type.value,
      'content': content,
      'options': jsonEncode(options),
      'answer': answer,
      'explanation': explanation,
      'order_index': orderIndex,
      'parent_question_id': parentQuestionId,
      'tag': tag,
    };
  }

  factory Question.fromMap(Map<String, dynamic> map) {
    final optionsRaw = map['options'] as String?;
    return Question(
      id: map['id'] as int?,
      bankId: map['bank_id'] as int,
      type: QuestionType.fromValue(map['type'] as String),
      content: map['content'] as String,
      options: optionsRaw == null
          ? const []
          : List<String>.from(jsonDecode(optionsRaw) as List<dynamic>),
      answer: map['answer'] as String,
      explanation: map['explanation'] as String?,
      orderIndex: map['order_index'] as int,
      parentQuestionId: map['parent_question_id'] as int?,
      tag: map['tag'] as String?,
    );
  }
}
