import 'package:flutter/material.dart';

import '../../../sheet_viewer.dart';
import '../layout/grain_arrow.dart';
import '../render_context.dart';
import '../render_scene.dart';
import '../renderer.dart';

final class GrainRenderer implements Renderer {
  const GrainRenderer();

  @override
  void paint(Canvas canvas, RenderContext context, RenderScene scene) {
    if (!context.theme.showGrain) {
      return;
    }

    final paint = context.cache.paint.grain;
    final arrowPaint = Paint()
      ..color = context.theme.labelStyle.color?.withAlpha(165) ?? Colors.black54
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (final renderPiece in scene.pieces) {
      final piece = renderPiece.piece;

      if (piece.grainDirection == GrainDirection.none) {
        continue;
      }

      final rect = renderPiece.bounds.rect;

      canvas.save();
      canvas.clipRect(rect);

      switch (piece.grainDirection) {
        case GrainDirection.horizontal:
          _drawHorizontal(canvas, rect, context.theme.grainSpacing, paint);
          break;

        case GrainDirection.vertical:
          _drawVertical(canvas, rect, context.theme.grainSpacing, paint);
          break;

        case GrainDirection.none:
          break;
      }

      final arrow = grainArrow(rect, piece.grainDirection);
      if (arrow != null) {
        final delta = arrow.end - arrow.start;
        final axis = delta / delta.distance;
        final wing = Offset(-axis.dy, axis.dx) * 3.5;
        canvas.drawLine(arrow.start, arrow.end, arrowPaint);
        for (final side in [wing, -wing]) {
          canvas.drawLine(
            arrow.start,
            arrow.start + axis * 5 + side,
            arrowPaint,
          );
          canvas.drawLine(arrow.end, arrow.end - axis * 5 + side, arrowPaint);
        }
      }
      canvas.restore();
    }
  }

  void _drawHorizontal(Canvas canvas, Rect rect, double spacing, Paint paint) {
    for (double y = rect.top; y < rect.bottom; y += spacing) {
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), paint);
    }
  }

  void _drawVertical(Canvas canvas, Rect rect, double spacing, Paint paint) {
    for (double x = rect.left; x < rect.right; x += spacing) {
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), paint);
    }
  }
}
