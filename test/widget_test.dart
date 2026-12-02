import 'package:flutter_test/flutter_test.dart';
import 'package:main/main.dart';

void main() {
  testWidgets('MyApp loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app widget builds.
    expect(find.byType(MyApp), findsOneWidget);
  });
}
