class SessionAnswer {
  final int? id;
  final int sessionId;
  final int questionId;
  final String? userAnswer;
  final bool? isCorrect;
  final int? spentSeconds;
  final DateTime answeredAt;

  const SessionAnswer({
    this.id,
    required this.sessionId,
    required this.questionId,
    this.userAnswer,
    this.isCorrect,
    this.spentSeconds,
    required this.answeredAt,
  });

  SessionAnswer copyWith({
    int? id,
    int? sessionId,
    int? questionId,
    String? userAnswer,
    bool? isCorrect,
    int? spentSeconds,
    DateTime? answeredAt,
  }) {
    return SessionAnswer(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      questionId: questionId ?? this.questionId,
      userAnswer: userAnswer ?? this.userAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
      spentSeconds: spentSeconds ?? this.spentSeconds,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'question_id': questionId,
      'user_answer': userAnswer,
      'is_correct': isCorrect == null ? null : (isCorrect! ? 1 : 0),
      'spent_seconds': spentSeconds,
      'answered_at': answeredAt.millisecondsSinceEpoch,
    };
  }

  factory SessionAnswer.fromMap(Map<String, dynamic> map) {
    final correctRaw = map['is_correct'] as int?;
    return SessionAnswer(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int,
      questionId: map['question_id'] as int,
      userAnswer: map['user_answer'] as String?,
      isCorrect: correctRaw == null ? null : correctRaw == 1,
      spentSeconds: map['spent_seconds'] as int?,
      answeredAt: DateTime.fromMillisecondsSinceEpoch(map['answered_at'] as int),
    );
  }
}
