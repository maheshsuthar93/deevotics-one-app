import 'dart:ui';

import '../../../sheet_viewer.dart';
import '../render_context.dart';
import '../render_scene.dart';
import '../renderer.dart';

final class RemainingAreaRenderer implements Renderer {
  const RemainingAreaRenderer();

  @override
  void paint(Canvas canvas, RenderContext context, RenderScene scene) {
    for (final piece in scene.pieces) {
      if (piece.piece.type != PieceType.unused) {
        continue;
      }

      _drawUnusedArea(canvas, piece.bounds.rect, context, piece.piece);
    }
  }

  void _drawUnusedArea(
    Canvas canvas,
    Rect rect,
    RenderContext context,
    Piece piece,
  ) {
    if (rect.isEmpty) return;

    canvas.save();
    canvas.clipRect(rect);

    canvas.drawColor(piece.unusedAreaStyle.fill, BlendMode.srcOver);
    _drawHatch(canvas, rect, piece.unusedAreaStyle.hatch);

    canvas.restore();
    canvas.drawRect(rect, context.cache.paint.pieceBorder);
  }

  void _drawHatch(Canvas canvas, Rect rect, Color color) {
    const double spacing = 18.0;

    final paint = Paint()
      ..color = color.withAlpha(64)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (double x = rect.left - rect.height; x < rect.right; x += spacing) {
      canvas.drawLine(
        Offset(x, rect.top),
        Offset(x + rect.height, rect.bottom),
        paint,
      );
    }
  }
}
