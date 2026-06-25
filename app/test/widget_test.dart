import 'package:flutter_test/flutter_test.dart';

import 'package:shuati_bao/app.dart';

void main() {
  testWidgets('App renders home page', (WidgetTester tester) async {
    await tester.pumpWidget(const ShuatiBaoApp());
    expect(find.text('首页'), findsOneWidget);
  });
}
