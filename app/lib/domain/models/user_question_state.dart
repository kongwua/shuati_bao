class UserQuestionState {
  final int questionId;
  final bool isFavorite;
  final int wrongCount;
  final String? lastAnswer;
  final bool? lastResult;
  final DateTime? lastPracticedAt;

  const UserQuestionState({
    required this.questionId,
    this.isFavorite = false,
    this.wrongCount = 0,
    this.lastAnswer,
    this.lastResult,
    this.lastPracticedAt,
  });

  UserQuestionState copyWith({
    int? questionId,
    bool? isFavorite,
    int? wrongCount,
    String? lastAnswer,
    bool? lastResult,
    DateTime? lastPracticedAt,
  }) {
    return UserQuestionState(
      questionId: questionId ?? this.questionId,
      isFavorite: isFavorite ?? this.isFavorite,
      wrongCount: wrongCount ?? this.wrongCount,
      lastAnswer: lastAnswer ?? this.lastAnswer,
      lastResult: lastResult ?? this.lastResult,
      lastPracticedAt: lastPracticedAt ?? this.lastPracticedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question_id': questionId,
      'is_favorite': isFavorite ? 1 : 0,
      'wrong_count': wrongCount,
      'last_answer': lastAnswer,
      'last_result': lastResult == null ? null : (lastResult! ? 1 : 0),
      'last_practiced_at': lastPracticedAt?.millisecondsSinceEpoch,
    };
  }

  factory UserQuestionState.fromMap(Map<String, dynamic> map) {
    final lastResultRaw = map['last_result'] as int?;
    return UserQuestionState(
      questionId: map['question_id'] as int,
      isFavorite: (map['is_favorite'] as int) == 1,
      wrongCount: map['wrong_count'] as int? ?? 0,
      lastAnswer: map['last_answer'] as String?,
      lastResult: lastResultRaw == null ? null : lastResultRaw == 1,
      lastPracticedAt: map['last_practiced_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['last_practiced_at'] as int),
    );
  }
}
