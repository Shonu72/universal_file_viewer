import 'dart:io';

// The legacy library is used on purpose, to check apps that haven't migrated.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_file_viewer/universal_file_viewer.dart';

void main() {
  final Widget viewer = UniversalFileViewer(file: File('slides.pptx'));

  testWidgets('lays out inside a scroll view', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: viewer)),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Open in external app'), findsOneWidget);
  });

  testWidgets('works in an app using flutter/material.dart', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      legacy.MaterialApp(home: legacy.Scaffold(body: viewer)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Open in external app'), findsOneWidget);
  });

  testWidgets('renders text inside a scroll view', (WidgetTester tester) async {
    final Directory dir = Directory.systemTemp.createTempSync('ufv_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final File file = File('${dir.path}/notes.txt')
      ..writeAsStringSync('hello');

    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: UniversalFileViewer(file: file)),
          ),
        ),
      );
      // Let the file type resolve, then let the text viewer read the file.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    });

    expect(tester.takeException(), isNull);
    expect(find.text('hello'), findsOneWidget);
  });
}
