import 'package:sqflite/sqflite.dart';

import '../../domain/models/question_bank.dart';
import '../db/database_helper.dart';

class QuestionBankRepository {
  Future<int> insert(QuestionBank bank) async {
    final db = await DatabaseHelper.database;
    return db.insert('question_banks', bank.toMap());
  }

  Future<List<QuestionBank>> getAll() async {
    final db = await DatabaseHelper.database;
    final rows = await db.query('question_banks', orderBy: 'created_at DESC');
    return rows.map(QuestionBank.fromMap).toList();
  }

  Future<QuestionBank?> getById(int id) async {
    final db = await DatabaseHelper.database;
    final rows = await db.query(
      'question_banks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return QuestionBank.fromMap(rows.first);
  }

  Future<int> delete(int id) async {
    final db = await DatabaseHelper.database;
    return db.delete('question_banks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> rename(int id, String newName) async {
    final db = await DatabaseHelper.database;
    return db.update(
      'question_banks',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateQuestionCount(int id, int count) async {
    final db = await DatabaseHelper.database;
    return db.update(
      'question_banks',
      {'question_count': count},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
