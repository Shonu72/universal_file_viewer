import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Makes [child] fill the available space, using [fallbackSize] in the
/// directions that are unbounded, such as the height inside a [Column] or a
/// scroll view.
///
/// Unlike a [LayoutBuilder], this also works in widgets that ask for intrinsic
/// sizes, such as dialogs. The child is never asked for its own intrinsic size,
/// because scrollable widgets don't support it.
class FillBox extends SingleChildRenderObjectWidget {
  /// The size used in the unbounded directions.
  final Size fallbackSize;

  /// Creates a [FillBox].
  const FillBox({super.key, required this.fallbackSize, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFillBox(fallbackSize);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderFillBox).fallbackSize = fallbackSize;
  }
}

class _RenderFillBox extends RenderProxyBox {
  Size _fallbackSize;

  _RenderFillBox(this._fallbackSize);

  set fallbackSize(Size value) {
    if (_fallbackSize == value) return;
    _fallbackSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _fallbackSize.width;

  @override
  double computeMinIntrinsicHeight(double width) => 0;

  @override
  double computeMaxIntrinsicHeight(double width) => _fallbackSize.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.hasBoundedWidth ? constraints.maxWidth : _fallbackSize.width,
      constraints.hasBoundedHeight
          ? constraints.maxHeight
          : _fallbackSize.height,
    ),
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
    child?.layout(BoxConstraints.tight(size));
  }
}
