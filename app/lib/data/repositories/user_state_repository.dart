import 'package:sqflite/sqflite.dart';

import '../../domain/models/user_question_state.dart';
import '../db/database_helper.dart';

class UserStateRepository {
  Future<UserQuestionState?> get(int questionId) async {
    final db = await DatabaseHelper.database;
    final rows = await db.query(
      'user_question_states',
      where: 'question_id = ?',
      whereArgs: [questionId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserQuestionState.fromMap(rows.first);
  }

  Future<void> setFavorite(int questionId, bool isFavorite) async {
    final db = await DatabaseHelper.database;
    final existing = await get(questionId);
    final map = {
      'question_id': questionId,
      'is_favorite': isFavorite ? 1 : 0,
      'wrong_count': existing?.wrongCount ?? 0,
      'last_answer': existing?.lastAnswer,
      'last_result': existing?.lastResult == null ? null : (existing!.lastResult! ? 1 : 0),
      'last_practiced_at': existing?.lastPracticedAt?.millisecondsSinceEpoch,
    };
    await db.insert(
      'user_question_states',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> recordAnswer({
    required int questionId,
    String? answer,
    bool? isCorrect,
    bool incrementWrongCount = false,
  }) async {
    final db = await DatabaseHelper.database;
    final existing = await get(questionId);
    final wrongCount = (existing?.wrongCount ?? 0) + (incrementWrongCount ? 1 : 0);
    final map = {
      'question_id': questionId,
      'is_favorite': existing?.isFavorite == true ? 1 : 0,
      'wrong_count': wrongCount,
      'last_answer': answer,
      'last_result': isCorrect == null ? null : (isCorrect ? 1 : 0),
      'last_practiced_at': DateTime.now().millisecondsSinceEpoch,
    };
    await db.insert(
      'user_question_states',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<int>> getFavoriteQuestionIds(int bankId) async {
    final db = await DatabaseHelper.database;
    final rows = await db.rawQuery('''
      SELECT u.question_id
      FROM user_question_states u
      JOIN questions q ON u.question_id = q.id
      WHERE q.bank_id = ? AND u.is_favorite = 1
      ORDER BY q.order_index ASC
    ''', [bankId]);
    return rows.map((r) => r['question_id'] as int).toList();
  }

  Future<List<int>> getWrongQuestionIds(int bankId) async {
    final db = await DatabaseHelper.database;
    final rows = await db.rawQuery('''
      SELECT u.question_id
      FROM user_question_states u
      JOIN questions q ON u.question_id = q.id
      WHERE q.bank_id = ? AND u.wrong_count > 0
      ORDER BY u.wrong_count DESC, q.order_index ASC
    ''', [bankId]);
    return rows.map((r) => r['question_id'] as int).toList();
  }

  Future<void> resetWrongCount(int questionId) async {
    final db = await DatabaseHelper.database;
    final existing = await get(questionId);
    if (existing == null) return;
    await db.insert(
      'user_question_states',
      existing.copyWith(wrongCount: 0).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
