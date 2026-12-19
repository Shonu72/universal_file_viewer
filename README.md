UniversalFileViewer is a Flutter package to preview common file types from local files and remote URLs.

## Features
- Inline image preview: `.jpg`, `.jpeg`, `.png`, `.gif`, `.bmp`, `.tiff`
- Inline video playback: `.mp4`, `.avi`, `.mov`, `.mkv`
- Inline PDF preview: `.pdf`
- Inline Word preview: `.docx`
- Inline spreadsheet preview: `.xls`, `.xlsx`, `.csv`
- Inline text preview: `.txt`, `.md`
- PowerPoint detection: `.ppt`, `.pptx` (opens externally)
- Remote URL support: `http://` / `https://` files are downloaded to temp storage
- External app fallback for unsupported types

## Installation
Run this in your project folder to add the latest version to your `pubspec.yaml`:

```sh
flutter pub add universal_file_viewer
```

## Usage

Local file:
```dart
UniversalFileViewer(
  file: File('/path/to/sample.pdf'),
)
```

Remote file:
```dart
UniversalFileViewer.remote(
  fileUrl: 'https://example.com/sample.pdf',
)
```

## Notes
- `.doc` (legacy binary Word format) is detected but opened via external app fallback.
- `.ppt/.pptx` currently use external app fallback (inline preview not yet implemented).

## Need custom Flutter work?
I'm [Shourya Sonu](https://github.com/Shonu72), the author of this package. I'm available for freelance work on file previews, native iOS/Android plugins, and Flutter app fixes.

[Email me about your project](mailto:sonu.shour77@gmail.com?subject=Flutter%20project%20enquiry). For bugs in this package, please [open an issue](https://github.com/Shonu72/universal_file_viewer/issues) instead.

## License
This project is licensed under the MIT License. See `LICENSE` for details.
