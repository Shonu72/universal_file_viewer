import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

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
  /// The data read from the TXT file.
  late Future<String> txtData;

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
  Future<String> readTxtFile(File file) async {
    try {
      // Tolerate other encodings such as Latin-1 instead of failing.
      return utf8.decode(await file.readAsBytes(), allowMalformed: true);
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
      body: FutureBuilder<String>(
        future: txtData,
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to read file:\n${snapshot.error}'),
            );
          }

          return SingleChildScrollView(
            padding: widget.padding ?? const EdgeInsets.only(bottom: 68),
            child: SizedBox(
              width: double.infinity,
              child: SelectableText(snapshot.requireData),
            ),
          );
        },
      ),
    );
  }
}
