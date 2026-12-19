import 'package:material_ui/material_ui.dart';

/// Returns black or white, whichever is readable on [background].
///
/// Returns null when [background] is mostly transparent, since what's behind it
/// is unknown. The text should then inherit its color.
Color? readableColorOn(Color background) {
  if (background.a < 0.5) return null;
  return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? Colors.white
      : Colors.black;
}
