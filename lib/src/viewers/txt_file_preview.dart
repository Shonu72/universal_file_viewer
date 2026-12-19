import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:universal_file_viewer/src/core/viewer_localizations.dart';

/// Texts up to this length are shown as a single block, so that they can be
/// selected as a whole.
const int _maxSingleChunk = 100000;

/// The approximate length of the blocks that longer texts are split into.
const int _chunkLength = 10000;

/// Splits a long [text] into blocks that can be laid out one at a time, because
/// laying out megabytes of text at once freezes the app.
///
/// Splits at line breaks, which are dropped. A line that is longer than a whole
/// block is split as well.
@visibleForTesting
List<String> splitIntoChunks(String text) {
  if (text.length <= _maxSingleChunk) return <String>[text];

  final List<String> chunks = <String>[];
  int start = 0;
  while (text.length - start > _chunkLength) {
    int end = start + _chunkLength;
    final int lineBreak = text.lastIndexOf('\n', end);
    if (lineBreak >= start) {
      chunks.add(text.substring(start, lineBreak));
      start = lineBreak + 1;
      continue;
    }
    // Don't cut a surrogate pair, such as an emoji, in half.
    if (text.codeUnitAt(end) & 0xFC00 == 0xDC00) end--;
    chunks.add(text.substring(start, end));
    start = end;
  }
  chunks.add(text.substring(start));
  return chunks;
}

/// A widget that displays the contents of a TXT file specified by the file path.
class TxtPreviewScreen extends StatefulWidget {
  /// The TXT file to display.
  final File file;

  /// The padding inside the scroll for the document
  final EdgeInsets? padding;

  /// Creates a [TxtPreviewScreen] widget.
  const TxtPreviewScreen({
    super.key,
    required this.file,
    this.padding = const EdgeInsets.only(bottom: 68),
  });

  @override
  TxtPreviewScreenState createState() => TxtPreviewScreenState();
}

// ignore: public_member_api_docs
class TxtPreviewScreenState extends State<TxtPreviewScreen> {
  /// The data read from the TXT file, in blocks of one or more lines.
  late Future<List<String>> txtData;

  @override
  void initState() {
    super.initState();
    txtData = readTxtFile(widget.file);
  }

  @override
  /// Called when the [TxtPreviewScreen] widget is updated. If the [File] being
  /// displayed has changed, this method reads the new file and updates the
  /// [txtData] future with the new data.
  void didUpdateWidget(covariant TxtPreviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file != widget.file) {
      setState(() {
        txtData = readTxtFile(widget.file);
      });
    }
  }

  /// Reads the TXT file at [file] and updates [txtData] with the data.
  Future<List<String>> readTxtFile(File file) async {
    try {
      // Tolerate other encodings such as Latin-1 instead of failing.
      return splitIntoChunks(
        utf8.decode(await file.readAsBytes(), allowMalformed: true),
      );
    } catch (e) {
      debugPrint("Error reading TXT file: $e");
      rethrow;
    }
  }

  /// Builds a scrollable, selectable view of the TXT file at [widget.file].
  ///
  /// If the file fails to load, the error message is displayed instead.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<String>>(
        future: txtData,
        builder: (BuildContext context, AsyncSnapshot<List<String>> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to read file:\n${snapshot.error}'),
            );
          }

          final List<String> chunks = snapshot.requireData;
          return ListView.builder(
            padding: widget.padding ?? const EdgeInsets.only(bottom: 68),
            itemCount: chunks.length,
            itemBuilder: (_, int index) => SelectableText(
              chunks[index],
              contextMenuBuilder: buildViewerContextMenu,
            ),
          );
        },
      ),
    );
  }
}
