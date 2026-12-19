## 0.2.0

Thanks to [@heckmon](https://github.com/heckmon) for contributing to this release.

- **Requires Flutter 3.50 / Dart 3.14 or later**, because of the `pdfrx` 3 upgrade.
- Migrated from `package:flutter/material.dart` to the official `material_ui` package. Apps that still use `flutter/material.dart` keep working, but the viewer won't pick up their theme.
- Fixed layout errors in the DOCX and text viewers, including when the viewer is placed inside a `Column` or a scroll view. Viewers that scroll take 60% of the screen height there; wrap the viewer in an `Expanded` or a `SizedBox` to choose its height.
- Fixed the DOCX scrollbar, and made long text files scroll and their text selectable.
- Added preview of text files with unknown extensions (such as `.log` or `.json`) by checking their content. Formatted documents such as `.html` and `.rtf`, and files over 50 MB, still offer "Open in external app".
- Long text files are laid out in blocks, so opening them no longer freezes the app.
- Added more image types (`.webp`, `.wbmp`, `.ico`, `.tif`, `.heic`, `.heif`, `.avif`), with an "Open in external app" fallback when the device can't decode them.
- Added `unsupportedBackgroundColor`, `errorTextColor` and `openExternalAppButtonStyle` options. By default, messages use `backgroundColor` with black or white text, whichever is readable.

## 0.1.7

- Security update: Removed unauthorized Xcode build rules and script phases from example iOS and macOS project configurations.

## 0.1.6

- Fixed known bugs

## 0.1.5

- Dependency Modernization & Cleanup:
  - Removed dead `docx_file_viewer`, `webview_flutter_web`, `webview_flutter`, and `shimmer` dependencies.
  - Replaced `shimmer` dependency with an internal pure-Dart `ShimmerWidget`.
  - Upgraded `pdfrx` to `^2.6.1` and `archive` to `^4.0.9`.
  - Migrated from legacy `excel` package to maintained `excel_community: ^2.3.0`.
  - Migrated Markdown rendering from WebView/HTML to `flutter_markdown_plus: ^1.0.12` for cross-platform native Flutter rendering.
- Codebase Architecture Restructuring:
  - Restructured internal `lib/src/` directory into `core/`, `services/`, `viewers/`, and `widgets/` modules while preserving 100% public API compatibility.

## 0.1.4

- Fixed an issue where remote files without extensions in their URL failed to load. The package now correctly infers the file extension using the `Content-Type` header from the remote server.

## 0.1.3

- Added remote URL support via `UniversalFileViewer.remote(...)`
- Added PowerPoint (`.ppt`, `.pptx`) file-type detection
- Added external-app fallback button for unsupported/non-inline formats
- Improved URL-based file type detection for links with query parameters
- Added safer handling for legacy `.doc` files (external app fallback)

## 0.1.2

- Added padding and background color customisation
- Updated to latest dependency
