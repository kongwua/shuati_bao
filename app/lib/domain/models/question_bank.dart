class QuestionBank {
  final int? id;
  final String name;
  final String? sourcePath;
  final DateTime createdAt;
  final int questionCount;

  const QuestionBank({
    this.id,
    required this.name,
    this.sourcePath,
    required this.createdAt,
    this.questionCount = 0,
  });

  QuestionBank copyWith({
    int? id,
    String? name,
    String? sourcePath,
    DateTime? createdAt,
    int? questionCount,
  }) {
    return QuestionBank(
      id: id ?? this.id,
      name: name ?? this.name,
      sourcePath: sourcePath ?? this.sourcePath,
      createdAt: createdAt ?? this.createdAt,
      questionCount: questionCount ?? this.questionCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'source_path': sourcePath,
      'created_at': createdAt.millisecondsSinceEpoch,
      'question_count': questionCount,
    };
  }

  factory QuestionBank.fromMap(Map<String, dynamic> map) {
    return QuestionBank(
      id: map['id'] as int?,
      name: map['name'] as String,
      sourcePath: map['source_path'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      questionCount: map['question_count'] as int? ?? 0,
    );
  }
}
