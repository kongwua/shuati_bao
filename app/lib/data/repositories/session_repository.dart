import 'package:sqflite/sqflite.dart';

import '../../domain/models/practice_session.dart';
import '../../domain/models/session_answer.dart';
import '../db/database_helper.dart';

class SessionRepository {
  Future<int> startSession(PracticeSession session) async {
    final db = await DatabaseHelper.database;
    return db.insert('practice_sessions', session.toMap());
  }

  Future<int> saveAnswer(SessionAnswer answer) async {
    final db = await DatabaseHelper.database;
    return db.insert('session_answers', answer.toMap());
  }

  Future<int> finishSession(
    int sessionId, {
    DateTime? endedAt,
    double? totalScore,
    double? obtainedScore,
  }) async {
    final db = await DatabaseHelper.database;
    return db.update(
      'practice_sessions',
      {
        'ended_at': (endedAt ?? DateTime.now()).millisecondsSinceEpoch,
        'total_score': totalScore,
        'obtained_score': obtainedScore,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  Future<PracticeSession?> getSession(int id) async {
    final db = await DatabaseHelper.database;
    final rows = await db.query(
      'practice_sessions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PracticeSession.fromMap(rows.first);
  }

  Future<List<SessionAnswer>> getSessionAnswers(int sessionId) async {
    final db = await DatabaseHelper.database;
    final rows = await db.query(
      'session_answers',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'answered_at ASC',
    );
    return rows.map(SessionAnswer.fromMap).toList();
  }
}
