// ignore_for_file: always_specify_types, public_member_api_docs, prefer_initializing_formals

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:universal_file_viewer/src/core/file_type_detector.dart';
import 'package:universal_file_viewer/src/core/readable_color.dart';
import 'package:universal_file_viewer/src/core/viewer_localizations.dart';
import 'package:universal_file_viewer/src/services/remote_file_service.dart';
import 'package:universal_file_viewer/src/viewers/excel_csv_file_preview.dart';
import 'package:universal_file_viewer/src/viewers/md_file_preview.dart';
import 'package:universal_file_viewer/src/viewers/txt_file_preview.dart';
import 'package:universal_file_viewer/src/viewers/video_player_preview.dart';
import 'package:universal_file_viewer/src/viewers/word_file_preview.dart';
import 'package:universal_file_viewer/src/widgets/fill_box.dart';

typedef _ResolvedFile = ({File file, FileType? type});

/// Text files with an unknown extension are only previewed up to this size,
/// since the whole file is loaded into memory.
const int _maxUnknownTextBytes = 50 * 1024 * 1024;

/// Previews a local or remote file.
///
/// Documents, text and spreadsheets scroll on their own and fill the available
/// space. Where the height is unbounded, such as directly inside a [Column] or
/// a scroll view, they take 60% of the screen height. Wrap the viewer in an
/// [Expanded] or a [SizedBox] to choose its height.
class UniversalFileViewer extends StatefulWidget {
  /// The file that gets opened in the [UniversalFileViewer].
  /// Should be an instance of the [File] class.
  final File? file;

  /// The url of the remote file to be opened in the [UniversalFileViewer].
  final String? fileUrl;

  /// The padding between the edge of the widget and its content.
  final EdgeInsets? padding;

  /// The background color of the widget.
  final Color backgroundColor;

  /// The background color of the unsupported file window.
  ///
  /// Defaults to [backgroundColor].
  final Color? unsupportedBackgroundColor;

  /// The color of the text shown when a file can't be previewed.
  ///
  /// Defaults to black or white, whichever is readable on the background.
  final Color? errorTextColor;

  /// The styling options for the "Open in external app button".
  final ButtonStyle? openExternalAppButtonStyle;

  const UniversalFileViewer({
    super.key,
    required File file,
    this.padding,
    this.backgroundColor = Colors.white,
    this.unsupportedBackgroundColor,
    this.errorTextColor,
    this.openExternalAppButtonStyle,
  }) : file = file,
       fileUrl = null;

  const UniversalFileViewer.remote({
    super.key,
    required String fileUrl,
    this.padding,
    this.backgroundColor = Colors.white,
    this.unsupportedBackgroundColor,
    this.errorTextColor,
    this.openExternalAppButtonStyle,
  }) : file = null,
       fileUrl = fileUrl;

  @override
  State<UniversalFileViewer> createState() => _UniversalFileViewerState();
}

class _UniversalFileViewerState extends State<UniversalFileViewer> {
  late Future<_ResolvedFile> _resolvedFile;
  bool _isOpeningExternal = false;
  String? _openError;

  String? get _sourcePath => widget.file?.path ?? widget.fileUrl;

  @override
  void initState() {
    super.initState();
    _resolvedFile = _resolveFile();
  }

  @override
  void didUpdateWidget(covariant UniversalFileViewer oldWidget) {
    super.didUpdateWidget(oldWidget);

    final String? oldSource = oldWidget.file?.path ?? oldWidget.fileUrl;
    final String? newSource = _sourcePath;
    if (oldSource != newSource) {
      _openError = null;
      _resolvedFile = _resolveFile();
    }
  }

  Future<_ResolvedFile> _resolveFile() async {
    final String? source = _sourcePath;
    if (source == null || source.isEmpty) {
      throw ArgumentError('No file or URL was provided.');
    }

    final File file =
        widget.file ?? await RemoteFileService.resolveToLocalFile(source);
    // Prefer the extension, and only look at the content when it's unknown.
    final FileType? type =
        detectFileType(source) ??
        detectFileType(file.path) ??
        (_canPreviewAsText(file) ? FileType.text : null);
    return (file: file, type: type);
  }

  bool _canPreviewAsText(File file) =>
      !isMarkupFile(file.path) &&
      isTextFile(file.path) &&
      file.lengthSync() <= _maxUnknownTextBytes;

  /// Gives the viewers that scroll on their own a finite size.
  Widget _fill(Widget viewer) {
    final Size screen = MediaQuery.sizeOf(context);
    return FillBox(
      fallbackSize: Size(screen.width, screen.height * 0.6),
      child: viewer,
    );
  }

  void _showMessage(String message) {
    // Null when the host app uses the legacy `package:flutter/material.dart`,
    // whose ScaffoldMessenger is a different class.
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
      context,
    );
    if (messenger != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } else {
      setState(() => _openError = message);
    }
  }

  Future<void> _openInExternalApp(File file) async {
    setState(() {
      _isOpeningExternal = true;
      _openError = null;
    });
    try {
      final OpenResult result = await OpenFile.open(file.path);

      if (!mounted) return;
      if (result.type != ResultType.done) {
        final String message = result.message.isNotEmpty
            ? result.message
            : 'Unable to open file in external app.';
        _showMessage(message);
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Failed to open file: $e');
    } finally {
      if (mounted) {
        setState(() => _isOpeningExternal = false);
      }
    }
  }

  Widget _unsupportedView(String message, {VoidCallback? onOpenExternal}) {
    final Color background =
        widget.unsupportedBackgroundColor ?? widget.backgroundColor;
    final TextStyle textStyle = TextStyle(
      color: widget.errorTextColor ?? readableColorOn(background),
    );
    return Container(
      padding: widget.padding,
      color: background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(message, textAlign: TextAlign.center, style: textStyle),
            if (_openError != null)
              Text(_openError!, textAlign: TextAlign.center, style: textStyle),
            if (onOpenExternal != null) ...<Widget>[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: widget.openExternalAppButtonStyle,
                onPressed: _isOpeningExternal ? null : onOpenExternal,
                icon: _isOpeningExternal
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.open_in_new),
                label: Text(
                  _isOpeningExternal ? 'Opening...' : 'Open in external app',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildForType(File file, FileType type) {
    switch (type) {
      case FileType.image:
        return Container(
          padding: widget.padding,
          color: widget.backgroundColor,
          child: Center(
            child: Image.file(
              file,
              errorBuilder: (_, _, _) => _unsupportedView(
                'This image format is not supported on this device.',
                onOpenExternal: () => _openInExternalApp(file),
              ),
            ),
          ),
        );
      case FileType.video:
        return Container(
          padding: widget.padding,
          color: widget.backgroundColor,
          child: VideoPlayerWidget(file: file),
        );
      case FileType.pdf:
        return _fill(
          PdfViewer.file(file.path, params: const PdfViewerParams()),
        );
      case FileType.word:
        if (p.extension(file.path).toLowerCase() == '.doc') {
          return _unsupportedView(
            'Legacy .doc preview is not supported yet.',
            onOpenExternal: () => _openInExternalApp(file),
          );
        }
        return _fill(
          DocxToFlutter(
            file: file,
            padding: widget.padding,
            backgroundColor: widget.backgroundColor,
            errorTextColor: widget.errorTextColor,
          ),
        );
      case FileType.excel:
      case FileType.csv:
        return _fill(
          ExcelCSVPreviewScreen(
            file: file,
            padding: widget.padding,
            backgroundColor: widget.backgroundColor,
          ),
        );
      case FileType.text:
        return _fill(TxtPreviewScreen(file: file, padding: widget.padding));
      case FileType.md:
        return _fill(MdPreviewScreen(file: file, padding: widget.padding));
      case FileType.ppt:
        return _unsupportedView(
          'PowerPoint inline preview is not supported yet.',
          onOpenExternal: () => _openInExternalApp(file),
        );
    }
  }

  Widget _buildContent() {
    return FutureBuilder<_ResolvedFile>(
      future: _resolvedFile,
      builder: (BuildContext context, AsyncSnapshot<_ResolvedFile> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        if (snapshot.hasError) {
          return _unsupportedView('Unable to load file:\n${snapshot.error}');
        }

        final (:File file, :FileType? type) = snapshot.requireData;
        if (type == null) {
          return _unsupportedView(
            'File type not supported.',
            onOpenExternal: () => _openInExternalApp(file),
          );
        }
        return _buildForType(file, type);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ViewerLocalizations(
      child: ColoredBox(color: widget.backgroundColor, child: _buildContent()),
    );
  }
}
