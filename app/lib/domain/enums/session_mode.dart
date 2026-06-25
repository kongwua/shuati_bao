enum SessionMode {
  sequential('sequential', '顺序练习'),
  byType('by_type', '题型练习'),
  random('random', '随机练习'),
  favorite('favorite', '收藏练习'),
  wrongBook('wrong_book', '错题本'),
  mockExam('mock_exam', '模拟考试');

  final String value;
  final String label;

  const SessionMode(this.value, this.label);

  static SessionMode fromValue(String value) {
    return SessionMode.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError('Unknown session mode: $value'),
    );
  }
}
