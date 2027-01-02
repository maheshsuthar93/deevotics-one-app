import 'dart:ui';

import '../../../sheet_viewer.dart';

/// A double-ended arrow marks an axis, not a required cutting direction.
/// Reserve the same edge for the arrow in both rendering passes.
({Offset start, Offset end, Rect labelRect})? grainArrow(
  Rect rect,
  GrainDirection direction,
) {
  if (direction == GrainDirection.none || rect.shortestSide < 64) return null;
  final origin = rect.topLeft + const Offset(12, 12);
  final horizontal = direction == GrainDirection.horizontal;
  return (
    start: origin,
    end: origin + (horizontal ? const Offset(28, 0) : const Offset(0, 28)),
    labelRect: Rect.fromLTRB(
      rect.left + (horizontal ? 0 : 18),
      rect.top + (horizontal ? 18 : 0),
      rect.right,
      rect.bottom,
    ),
  );
}
