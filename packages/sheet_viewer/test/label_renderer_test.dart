import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/src/rendering/renderers/label_renderer.dart';

void main() {
  test('side panel labels fit vertically at 29% zoom', () {
    final painter = TextPainter(
      text: const TextSpan(
        text: 'SAMPLE - Side panel\n300 × 1200',
        style: TextStyle(fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    addTearDown(painter.dispose);
    final panel = const Size(300, 1200) * 0.29;
    final fit = fitPieceLabel(panel, painter.size);
    expect(fit.vertical, isTrue);
    expect(fit.scale, 1);
    expect(painter.height, lessThan(panel.width - 8));
    expect(painter.width, lessThan(panel.height - 8));
  });

  test('short labels stay horizontal and long labels scale down', () {
    expect(
      fitPieceLabel(const Size(87, 348), const Size(60, 30)).vertical,
      isFalse,
    );
    expect(fitPieceLabel(const Size(108, 60), const Size(200, 30)), (
      vertical: false,
      scale: 0.5,
    ));
    expect(fitPieceLabel(const Size(60, 108), const Size(200, 30)), (
      vertical: true,
      scale: 0.5,
    ));
  });
}
