enum QuestionType {
  singleChoice('single_choice', '单选题'),
  multipleChoice('multiple_choice', '多选题'),
  trueFalse('true_false', '判断题'),
  fillBlank('fill_blank', '填空题'),
  shortAnswer('short_answer', '简答题'),
  readingPassage('reading_passage', '阅读题'),
  readingSub('reading_sub', '阅读小题');

  final String value;
  final String label;

  const QuestionType(this.value, this.label);

  static QuestionType fromValue(String value) {
    return QuestionType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError('Unknown question type: $value'),
    );
  }

  static QuestionType fromLabelOrValue(String input) {
    final trimmed = input.trim();
    return QuestionType.values.firstWhere(
      (e) => e.value == trimmed || e.label == trimmed,
      orElse: () => throw ArgumentError('Unknown question type: $trimmed'),
    );
  }

  static List<QuestionType> get practiceTypes =>
      values.where((t) => t != QuestionType.readingSub).toList();
}
