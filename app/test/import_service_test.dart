import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shuati_bao/data/db/database_helper.dart';
import 'package:shuati_bao/data/services/import_service.dart';

void main() {
  group('ImportService', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      final db = await DatabaseHelper.createInMemory();
      DatabaseHelper.setTestDatabase(db);
    });

    tearDown(() async {
      final db = await DatabaseHelper.database;
      await db.close();
    });

    test('imports marxism fixture', () async {
      final service = ImportService();
      final result = await service.importFromFile(
        'assets/fixtures/marxism_bank.txt',
      );
      expect(result.questionCount, greaterThan(50));
      expect(result.bankName, 'marxism_bank');
    });

    test('imports template fixture with reading passage', () async {
      final service = ImportService();
      final result = await service.importFromFile(
        'assets/fixtures/template.txt',
      );
      expect(result.questionCount, greaterThan(0));
    });
  });
}
