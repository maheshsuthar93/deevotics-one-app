import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../layout/piece_info_layout.dart';
import '../layout/grain_arrow.dart';
import '../render_context.dart';
import '../render_scene.dart';
import '../renderer.dart';

final class LabelRenderer implements Renderer {
  const LabelRenderer();

  @override
  void paint(Canvas canvas, RenderContext context, RenderScene scene) {
    if (!context.theme.showLabels && !context.theme.showDimensions) {
      return;
    }

    for (final renderPiece in scene.pieces) {
      final rect = renderPiece.bounds.rect;

      final info = PieceInfoLayout.build(
        piece: renderPiece.piece,
        showLabels: context.theme.showLabels,
        showDimensions: context.theme.showDimensions,
        width: rect.width,
        height: rect.height,
      );

      if (info.isEmpty) {
        continue;
      }

      final painter = context.cache.text.painter(
        text: info.text,
        style: context.theme.labelStyle,
        textAlign: TextAlign.center,
        maxLines: info.lines.length,
      );

      final arrow = context.theme.showGrain
          ? grainArrow(rect, renderPiece.piece.grainDirection)
          : null;
      final labelRect = arrow?.labelRect ?? rect;
      final fit = fitPieceLabel(labelRect.size, painter.size);
      canvas.save();
      canvas.clipRect(labelRect);
      canvas.translate(labelRect.center.dx, labelRect.center.dy);
      if (fit.vertical) canvas.rotate(-math.pi / 2);
      canvas.scale(fit.scale);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }
  }
}

// Keep labels upright whenever they fit at their normal font size.
({bool vertical, double scale}) fitPieceLabel(Size piece, Size text) {
  final width = math.max(0.0, piece.width - 8);
  final height = math.max(0.0, piece.height - 8);
  double scaleFor(double w, double h) =>
      math.min(1.0, math.min(w / text.width, h / text.height));

  final horizontal = scaleFor(width, height);
  final vertical = scaleFor(height, width);
  return (
    vertical: height > width && vertical > horizontal,
    scale: height > width ? math.max(horizontal, vertical) : horizontal,
  );
}
