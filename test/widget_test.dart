import 'package:flutter_test/flutter_test.dart';
import 'package:foody/main.dart';

void main() {
  testWidgets('Video Intro onboarding smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our Video Intro screen is shown on start.
    expect(find.text('Skip'), findsOneWidget);
  });
}
