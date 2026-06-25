import 'package:sqflite/sqflite.dart';

import '../../domain/enums/question_type.dart';
import '../../domain/models/question.dart';
import '../db/database_helper.dart';

class QuestionRepository {
  Future<List<int>> insertQuestions(List<Question> questions) async {
    final db = await DatabaseHelper.database;
    final ids = <int>[];
    await db.transaction((txn) async {
      for (final q in questions) {
        final id = await txn.insert('questions', q.toMap());
        ids.add(id);
      }
    });
    return ids;
  }

  Future<int> countByBankId(int bankId) async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM questions WHERE bank_id = ?',
      [bankId],
    );
    return (result.first['count'] as int? ?? 0);
  }

  Future<Map<QuestionType, int>> countByType(int bankId) async {
    final db = await DatabaseHelper.database;
    final rows = await db.rawQuery(
      'SELECT type, COUNT(*) as count FROM questions WHERE bank_id = ? GROUP BY type',
      [bankId],
    );
    final map = <QuestionType, int>{};
    for (final row in rows) {
      final type = QuestionType.fromValue(row['type'] as String);
      map[type] = row['count'] as int;
    }
    return map;
  }

  Future<List<Question>> getByBankId(
    int bankId, {
    QuestionType? type,
    bool excludeReadingSub = false,
    String? orderBy,
  }) async {
    final db = await DatabaseHelper.database;
    final where = <String>['bank_id = ?'];
    final args = <Object?>[bankId];

    if (type != null) {
      where.add('type = ?');
      args.add(type.value);
    }
    if (excludeReadingSub) {
      where.add('type != ?');
      args.add(QuestionType.readingSub.value);
    }

    final rows = await db.query(
      'questions',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: orderBy ?? 'order_index ASC',
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<List<Question>> getByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final db = await DatabaseHelper.database;
    final placeholders = List.filled(ids.length, '?').join(',');
    final rows = await db.rawQuery(
      'SELECT * FROM questions WHERE id IN ($placeholders) ORDER BY order_index ASC',
      ids,
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<List<Question>> getReadingSubQuestions(int parentId) async {
    final db = await DatabaseHelper.database;
    final rows = await db.query(
      'questions',
      where: 'parent_question_id = ?',
      whereArgs: [parentId],
      orderBy: 'order_index ASC',
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<List<Question>> getRandomQuestions(
    int bankId, {
    QuestionType? type,
    int? limit,
  }) async {
    final db = await DatabaseHelper.database;
    final where = <String>['bank_id = ?'];
    final args = <Object?>[bankId];
    if (type != null) {
      where.add('type = ?');
      args.add(type.value);
    }

    final rows = await db.query(
      'questions',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'RANDOM()',
      limit: limit,
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<int> deleteByBankId(int bankId) async {
    final db = await DatabaseHelper.database;
    return db.delete('questions', where: 'bank_id = ?', whereArgs: [bankId]);
  }
}
