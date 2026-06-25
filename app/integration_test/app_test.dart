import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shuati_bao/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches and shows home page', (WidgetTester tester) async {
    await tester.pumpWidget(const ShuatiBaoApp());
    await tester.pumpAndSettle();
    expect(find.text('刷题宝'), findsOneWidget);
    expect(find.text('暂无题库，点击右下角导入 txt 题库'), findsOneWidget);
  });
}
