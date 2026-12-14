import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pinwron/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('PINWRON app starts', (tester) async {
    await tester.pumpWidget(const PinwronApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PinwronApp), findsOneWidget);
  });
}
