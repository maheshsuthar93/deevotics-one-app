import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';
import 'package:sheet_viewer/src/rendering/layout/grain_arrow.dart';

void main() {
  test('grain arrows follow the displayed axis and stay clear of labels', () {
    const panel = Rect.fromLTWH(52, 100, 87, 348);
    final vertical = grainArrow(panel, GrainDirection.vertical)!;
    final horizontal = grainArrow(panel, GrainDirection.horizontal)!;
    expect(vertical.start.dx, vertical.end.dx);
    expect(horizontal.start.dy, horizontal.end.dy);
    for (final arrow in [vertical, horizontal]) {
      final bounds = Rect.fromPoints(arrow.start, arrow.end).inflate(5);
      expect(panel.contains(bounds.topLeft), isTrue);
      expect(panel.contains(bounds.bottomRight), isTrue);
      expect(bounds.overlaps(arrow.labelRect), isFalse);
    }
  });

  test('plain panels and tiny previews omit arrows', () {
    expect(
      grainArrow(const Rect.fromLTWH(0, 0, 200, 100), GrainDirection.none),
      isNull,
    );
    expect(
      grainArrow(const Rect.fromLTWH(0, 0, 30, 100), GrainDirection.vertical),
      isNull,
    );
  });
}
