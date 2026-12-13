import 'package:deevotics_one/core/core.dart';
import 'package:flutter/material.dart';

/// A flat surface with the app's standard border and corner radius.
class BorderedPanel extends StatelessWidget {
  const BorderedPanel({
    super.key,
    required this.child,
    this.color = AppColors.surfaceColor,
    this.margin = const EdgeInsets.all(4),
    this.shape,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry margin;
  final ShapeBorder? shape;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final shapeSide = shape is RoundedRectangleBorder
        ? (shape! as RoundedRectangleBorder).side
        : BorderSide.none;
    final borderSide = shapeSide.style == BorderStyle.none
        ? const BorderSide(color: AppColors.borderColor)
        : shapeSide;

    return Container(
      margin: margin,
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSize.borderRadius),
        border: Border.fromBorderSide(borderSide),
      ),
      child: child,
    );
  }
}
