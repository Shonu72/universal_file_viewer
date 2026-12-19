import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Provides the localizations that material_ui's widgets need when the host
/// app doesn't, which is the case for apps that still use the legacy
/// `package:flutter/material.dart`.
///
/// The fallback strings are in English, whatever the app's locale is.
class ViewerLocalizations extends StatelessWidget {
  /// The widget that needs the localizations.
  final Widget child;

  /// Creates a [ViewerLocalizations].
  const ViewerLocalizations({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final bool needsMaterial =
        Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) ==
        null;
    final bool needsCupertino =
        Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ) ==
        null;
    if (Localizations.maybeLocaleOf(context) == null ||
        (!needsMaterial && !needsCupertino)) {
      return child;
    }

    return Localizations.override(
      context: context,
      delegates: <LocalizationsDelegate<dynamic>>[
        if (needsMaterial)
          const _AnyLocaleDelegate<MaterialLocalizations>(
            DefaultMaterialLocalizations.load,
          ),
        if (needsCupertino)
          const _AnyLocaleDelegate<CupertinoLocalizations>(
            DefaultCupertinoLocalizations.load,
          ),
      ],
      child: child,
    );
  }
}

/// The default delegates only support English, and are skipped for any other
/// locale. This one accepts every locale.
class _AnyLocaleDelegate<T> extends LocalizationsDelegate<T> {
  final Future<T> Function(Locale locale) _load;

  const _AnyLocaleDelegate(this._load);

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => _load(locale);

  @override
  bool shouldReload(_AnyLocaleDelegate<T> old) => false;
}

/// Builds the copy / select all menu for selectable text.
///
/// The menu is shown in the app's root overlay, outside of the viewer, so it
/// needs its own [ViewerLocalizations].
Widget buildViewerContextMenu(
  BuildContext context,
  EditableTextState editableTextState,
) {
  return ViewerLocalizations(
    child: AdaptiveTextSelectionToolbar.editableText(
      editableTextState: editableTextState,
    ),
  );
}
