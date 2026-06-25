import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'migrations.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'shuati_bao.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute(createQuestionBanksTable);
        await db.execute(createQuestionsTable);
        await db.execute(createUserStatesTable);
        await db.execute(createSessionsTable);
        await db.execute(createSessionAnswersTable);
      },
    );
  }

  /// Visible for testing only.
  static Future<Database> createInMemory() async {
    return openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute(createQuestionBanksTable);
        await db.execute(createQuestionsTable);
        await db.execute(createUserStatesTable);
        await db.execute(createSessionsTable);
        await db.execute(createSessionAnswersTable);
      },
    );
  }

  /// Visible for testing only.
  static void setTestDatabase(Database db) {
    _db = db;
  }

  /// Closes [db] only if it is still the current database.
  /// Visible for testing only.
  static Future<void> closeIfCurrent(Database db) async {
    if (_db == db) {
      await _db?.close();
      _db = null;
    }
  }
}
