import 'dart:convert';

import '../enums/session_mode.dart';

class PracticeSession {
  final int? id;
  final SessionMode mode;
  final int bankId;
  final Map<String, dynamic> config;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double? totalScore;
  final double? obtainedScore;

  const PracticeSession({
    this.id,
    required this.mode,
    required this.bankId,
    this.config = const {},
    required this.startedAt,
    this.endedAt,
    this.totalScore,
    this.obtainedScore,
  });

  PracticeSession copyWith({
    int? id,
    SessionMode? mode,
    int? bankId,
    Map<String, dynamic>? config,
    DateTime? startedAt,
    DateTime? endedAt,
    double? totalScore,
    double? obtainedScore,
  }) {
    return PracticeSession(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      bankId: bankId ?? this.bankId,
      config: config ?? this.config,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      totalScore: totalScore ?? this.totalScore,
      obtainedScore: obtainedScore ?? this.obtainedScore,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mode': mode.value,
      'bank_id': bankId,
      'config': jsonEncode(config),
      'started_at': startedAt.millisecondsSinceEpoch,
      'ended_at': endedAt?.millisecondsSinceEpoch,
      'total_score': totalScore,
      'obtained_score': obtainedScore,
    };
  }

  factory PracticeSession.fromMap(Map<String, dynamic> map) {
    final configRaw = map['config'] as String?;
    return PracticeSession(
      id: map['id'] as int?,
      mode: SessionMode.fromValue(map['mode'] as String),
      bankId: map['bank_id'] as int,
      config: configRaw == null
          ? const {}
          : jsonDecode(configRaw) as Map<String, dynamic>,
      startedAt: DateTime.fromMillisecondsSinceEpoch(map['started_at'] as int),
      endedAt: map['ended_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['ended_at'] as int),
      totalScore: map['total_score'] as double?,
      obtainedScore: map['obtained_score'] as double?,
    );
  }
}
