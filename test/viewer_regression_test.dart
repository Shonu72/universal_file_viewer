import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
// The legacy library is used on purpose, to check apps that haven't migrated.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as legacy_l10n;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_file_viewer/src/viewers/txt_file_preview.dart';
import 'package:universal_file_viewer/universal_file_viewer.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('ufv_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  File write(String name, String content) =>
      File('${dir.path}/$name')..writeAsStringSync(content);

  /// Pumps [app] until [finder] matches, letting real file reads complete.
  Future<void> pumpUntil(WidgetTester tester, Widget app, Finder finder) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(app);
      for (int i = 0; i < 500 && finder.evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
      }
    });
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(finder, findsWidgets);
  }

  Future<void> expectCopyMenu(WidgetTester tester, Finder text) async {
    final Offset position = tester.getTopLeft(text) + const Offset(10, 8);
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      await tester.tapAt(
        position,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
    } else {
      await tester.longPressAt(position);
    }
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('Copy'), findsOneWidget);
  }

  const TargetPlatformVariant platforms = TargetPlatformVariant(
    <TargetPlatform>{TargetPlatform.android, TargetPlatform.macOS},
  );

  testWidgets('shows the copy menu for text in a legacy app', (
    WidgetTester tester,
  ) async {
    final Finder text = find.text('hello world');
    await pumpUntil(
      tester,
      legacy.MaterialApp(
        home: legacy.Scaffold(
          body: UniversalFileViewer(file: write('a.txt', 'hello world')),
        ),
      ),
      text,
    );
    await expectCopyMenu(tester, text);
  }, variant: platforms);

  testWidgets('shows readable markdown and its copy menu in a dark app', (
    WidgetTester tester,
  ) async {
    final Finder text = find.text('hello world', findRichText: true);
    final ThemeData theme = ThemeData.dark();
    await pumpUntil(
      tester,
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: UniversalFileViewer(file: write('a.md', 'hello world')),
        ),
      ),
      text,
    );

    final Color? color = tester
        .state<EditableTextState>(find.byType(EditableText))
        .widget
        .style
        .color;
    final Color? spanColor = tester
        .widget<EditableText>(find.byType(EditableText))
        .controller
        .buildTextSpan(
          context: tester.element(find.byType(EditableText)),
          withComposing: false,
        )
        .children
        ?.first
        .style
        ?.color;
    expect(spanColor ?? color, theme.textTheme.bodyMedium!.color);
    await expectCopyMenu(tester, text);
  }, variant: platforms);

  testWidgets('shows a CSV in a legacy app that is not in English', (
    WidgetTester tester,
  ) async {
    await pumpUntil(
      tester,
      legacy.MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: const <Locale>[Locale('fr')],
        localizationsDelegates:
            // ignore: deprecated_member_use
            legacy_l10n.GlobalMaterialLocalizations.delegates,
        home: legacy.Scaffold(
          body: UniversalFileViewer(file: write('a.csv', 'name,qty\npen,2')),
        ),
      ),
      find.text('pen'),
    );
  });

  for (final (String name, String content, String shown)
      in <(String, String, String)>[
        ('a.pptx', '', 'Open in external app'),
        ('a.txt', 'hello', 'hello'),
      ]) {
    testWidgets('fits $name in a Column and in a dialog', (
      WidgetTester tester,
    ) async {
      final Widget viewer = UniversalFileViewer(file: write(name, content));
      await pumpUntil(
        tester,
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(),
            body: Column(children: <Widget>[const Text('title'), viewer]),
          ),
        ),
        find.text(shown),
      );
      await pumpUntil(
        tester,
        MaterialApp(
          key: UniqueKey(),
          home: AlertDialog(content: viewer),
        ),
        find.text(shown),
      );
    });
  }

  testWidgets('offers an external app for markup files', (
    WidgetTester tester,
  ) async {
    await pumpUntil(
      tester,
      MaterialApp(
        home: UniversalFileViewer(file: write('a.rtf', r'{\rtf1 Hello}')),
      ),
      find.text('Open in external app'),
    );
    expect(find.textContaining('rtf1'), findsNothing);
  });

  testWidgets('uses backgroundColor with readable text when unsupported', (
    WidgetTester tester,
  ) async {
    await pumpUntil(
      tester,
      MaterialApp(
        home: UniversalFileViewer(
          file: write('a.pptx', ''),
          backgroundColor: Colors.black,
        ),
      ),
      find.text('Open in external app'),
    );
    expect(
      find.byWidgetPredicate((Widget w) => w is Container && w.color != null),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Container>(
            find.byWidgetPredicate(
              (Widget w) => w is Container && w.color != null,
            ),
          )
          .color,
      Colors.black,
    );
    expect(
      tester
          .widget<Text>(find.textContaining('PowerPoint inline'))
          .style!
          .color,
      Colors.white,
    );
  });

  testWidgets('keeps the app font in DOCX and ignores errorTextColor', (
    WidgetTester tester,
  ) async {
    const String xml =
        '<w:document xmlns:w="w"><w:body><w:p><w:r><w:t>hello</w:t></w:r>'
        '</w:p></w:body></w:document>';
    final File file = File('${dir.path}/a.docx')
      ..writeAsBytesSync(
        ZipEncoder().encodeBytes(
          Archive()
            ..addFile(ArchiveFile.bytes('word/document.xml', utf8.encode(xml))),
        ),
      );
    final Finder text = find.text('hello', findRichText: true);
    await pumpUntil(
      tester,
      MaterialApp(
        theme: ThemeData(fontFamily: 'Courier'),
        home: Scaffold(
          body: UniversalFileViewer(file: file, errorTextColor: Colors.red),
        ),
      ),
      text,
    );

    final BuildContext context = tester.element(text.first);
    expect(DefaultTextStyle.of(context).style.fontFamily, 'Courier');
    expect(DefaultTextStyle.of(context).style.color, Colors.black);
  });

  group('splitIntoChunks', () {
    test('keeps short text whole', () {
      expect(splitIntoChunks('a\nb'), <String>['a\nb']);
    });

    test('splits long text at line breaks without losing any', () {
      final String text = List<String>.generate(
        50000,
        (int i) => i % 7 == 0 ? '' : 'line $i',
      ).join('\n');
      final List<String> chunks = splitIntoChunks(text);
      expect(chunks.length, greaterThan(10));
      expect(chunks.join('\n'), text);
    });

    test('splits a very long line without cutting a character', () {
      final String text = 'a${'😀' * 60000}';
      final List<String> chunks = splitIntoChunks(text);
      expect(chunks.length, greaterThan(10));
      expect(chunks.join(), text);
      for (final String chunk in chunks) {
        expect(utf8.decode(utf8.encode(chunk)), chunk);
      }
    });
  });
}
