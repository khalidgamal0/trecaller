import 'package:flutter_test/flutter_test.dart';
import 'package:truecaller_android/main.dart';

void main() {
  testWidgets('App launches without error', (WidgetTester tester) async {
    await tester.pumpWidget(const TrueCallerApp());
    expect(find.byType(TrueCallerApp), findsOneWidget);
  });
}
