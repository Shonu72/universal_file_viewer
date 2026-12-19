// ignore_for_file: public_member_api_docs
import 'dart:io';

import 'package:path/path.dart' as p;

enum FileType { image, video, pdf, word, excel, csv, text, md, ppt }

/// Detect the file type of the given file path or URL from its extension.
///
/// This never touches the file system. To recognise text files that have an
/// unknown extension, use [isTextFile].
///
/// The function supports the following file types:
/// - image: .jpg, .jpeg, .png, .gif, .webp, .bmp, .wbmp, .ico, .tif, .tiff,
///   .heic, .heif, .avif (some formats depend on the platform's decoders)
/// - video: .mp4, .avi, .mov, .mkv
/// - pdf: .pdf
/// - word: .doc, .docx
/// - excel: .xls, .xlsx
/// - csv: .csv
/// - ppt: .ppt, .pptx
/// - text: .txt, .md
FileType? detectFileType(String path) {
  // For remote URLs like https://host/file.pdf?token=..., inspect uri.path.
  final Uri? uri = Uri.tryParse(path);
  final String normalizedPath =
      (uri != null && uri.hasScheme && uri.path.isNotEmpty) ? uri.path : path;
  final String extension = p.extension(normalizedPath).toLowerCase();

  if (<String>[
    '.png',
    '.jpg',
    '.jpeg',
    '.gif',
    '.webp',
    '.bmp',
    '.wbmp',
    '.ico',
    '.tif',
    '.tiff',
    '.heic',
    '.heif',
    '.avif',
  ].contains(extension)) {
    return FileType.image;
  } else if (<String>['.mp4', '.avi', '.mov', '.mkv'].contains(extension)) {
    return FileType.video;
  } else if (extension == '.pdf') {
    return FileType.pdf;
  } else if (<String>['.doc', '.docx'].contains(extension)) {
    return FileType.word;
  } else if (<String>['.xls', '.xlsx'].contains(extension)) {
    return FileType.excel;
  } else if (extension == '.csv') {
    return FileType.csv;
  } else if (<String>['.ppt', '.pptx'].contains(extension)) {
    return FileType.ppt;
  } else if (extension == '.txt') {
    return FileType.text;
  } else if (<String>['.md'].contains(extension)) {
    return FileType.md;
  } else {
    return null;
  }
}

bool supportedFile(String path) => detectFileType(path) != null;

/// Whether the file at [path] is a formatted document that is stored as text,
/// such as HTML or RTF.
///
/// These would show up as raw source code in a text viewer.
bool isMarkupFile(String path) => const <String>{
  '.rtf',
  '.html',
  '.htm',
  '.xhtml',
  '.svg',
}.contains(p.extension(path).toLowerCase());

/// Guesses whether the local file at [path] is a text file by reading its
/// first [sampleSize] bytes.
///
/// Returns false if the file is missing or cannot be read.
bool isTextFile(String path, {int sampleSize = 8192}) {
  final List<int> bytes;
  try {
    final RandomAccessFile raf = File(path).openSync();
    try {
      bytes = raf.readSync(sampleSize);
    } finally {
      raf.closeSync();
    }
  } on FileSystemException {
    return false;
  }

  if (bytes.isEmpty) return true;

  int suspicious = 0;
  for (final int b in bytes) {
    // A null byte means binary data (or UTF-16, which the viewer can't decode).
    if (b == 0) return false;
    // Control characters other than tab, line breaks, form feed and escape.
    if (b < 32 && !(b >= 9 && b <= 13) && b != 27) {
      suspicious++;
    }
  }

  return suspicious / bytes.length < 0.10;
}
