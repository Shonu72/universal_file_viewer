import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:universal_file_viewer/src/core/viewer_localizations.dart';

/// A widget that displays the contents of a MD file specified by the file path.
class MdPreviewScreen extends StatefulWidget {
  /// The MD file to display.
  final File file;

  /// The padding inside the scroll for the document
  final EdgeInsets? padding;

  /// Creates a [MdPreviewScreen] widget.
  const MdPreviewScreen({
    super.key,
    required this.file,
    this.padding = const EdgeInsets.only(bottom: 68),
  });

  @override
  MdPreviewScreenState createState() => MdPreviewScreenState();
}

// ignore: public_member_api_docs
class MdPreviewScreenState extends State<MdPreviewScreen> {
  /// The data read from the MD file.
  String mdData = '';

  @override
  void didUpdateWidget(covariant MdPreviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file != widget.file) {
      readMdFile(widget.file);
    }
  }

  @override
  void initState() {
    super.initState();
    readMdFile(widget.file);
  }

  /// Reads the MD file at [file] and updates [mdData] with the data.
  ///
  /// If the file is successfully read, [mdData] is set to the contents of the file.
  /// If there is an error reading the file, a debug message is printed.
  Future<void> readMdFile(File file) async {
    try {
      String mdContent = await file.readAsString();
      setState(() {
        mdData = mdContent;
      });
    } catch (e) {
      debugPrint("Error reading MD file: $e");
    }
  }

  /// Same as [MarkdownStyleSheet.fromTheme], which only accepts the theme of the
  /// legacy `package:flutter/material.dart`.
  MarkdownStyleSheet _styleSheet(ThemeData theme) {
    final TextTheme text = theme.textTheme;
    final TextStyle body = text.bodyMedium!;
    final ColorScheme colors = theme.colorScheme;
    return MarkdownStyleSheet(
      a: TextStyle(color: colors.primary),
      p: body,
      code: body.copyWith(
        backgroundColor: colors.surfaceContainerHighest,
        fontFamily: 'monospace',
        fontSize: body.fontSize! * 0.85,
      ),
      h1: text.headlineSmall,
      h2: text.titleLarge,
      h3: text.titleMedium,
      h4: text.bodyLarge,
      h5: text.bodyLarge,
      h6: text.bodyLarge,
      blockquote: body,
      img: body,
      checkbox: body.copyWith(color: colors.primary),
      listBullet: body,
      tableHead: body.copyWith(fontWeight: FontWeight.w600),
      tableBody: body,
      tableBorder: TableBorder.all(color: theme.dividerColor),
      blockquoteDecoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(3),
        border: Border(left: BorderSide(color: colors.primary, width: 3)),
      ),
      codeblockDecoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(2),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(width: 5, color: theme.dividerColor)),
      ),
    );
  }

  @override
  /// Builds a widget that displays the MD file at [widget.file].
  Widget build(BuildContext context) {
    final EdgeInsets padding =
        widget.padding ?? const EdgeInsets.only(bottom: 68);
    return Scaffold(
      body: mdData.isNotEmpty
          ? Markdown(
              data: mdData,
              selectable: true,
              padding: padding,
              styleSheet: _styleSheet(Theme.of(context)),
              contextMenuBuilder: buildViewerContextMenu,
            )
          : const Center(child: Text("No MD Data Loaded")),
    );
  }
}
