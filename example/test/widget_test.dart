import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('shows the file and URL pickers', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Requests fail with a 400 in widget tests, so the viewer shows an error.
    await tester.pumpAndSettle();

    expect(find.text('Pick a File'), findsOneWidget);
    expect(find.text('Load URL'), findsOneWidget);
    expect(find.textContaining('Unable to load file'), findsOneWidget);
  });
}
