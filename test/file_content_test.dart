import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_viewer/universal_file_viewer.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('ufv_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  File write(String name, List<int> bytes) =>
      File('${dir.path}/$name')..writeAsBytesSync(bytes);

  test('recognises text regardless of extension', () {
    expect(isTextFile(write('app.log', 'line 1\nline 2'.codeUnits).path), true);
  });

  test('rejects binary content', () {
    expect(isTextFile(write('a.bin', <int>[80, 75, 3, 4, 0, 0]).path), false);
  });

  test('returns false for a missing file instead of throwing', () {
    expect(isTextFile('${dir.path}/missing'), false);
  });
}
