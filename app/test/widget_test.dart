import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shuati_bao/app.dart';
import 'package:shuati_bao/data/db/database_helper.dart';
import 'package:shuati_bao/presentation/controllers/home_controller.dart';

void main() {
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

  testWidgets('App renders home page', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeControllerProvider.overrideWith((ref) => HomeController()..load()),
        ],
        child: const ShuatiBaoApp(),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('暂无题库，点击右下角导入 txt 题库'), findsOneWidget);
  });
}
