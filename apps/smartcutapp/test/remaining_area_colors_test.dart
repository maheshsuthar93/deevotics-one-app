import 'dart:ui' as ui;

import 'package:deevotics_one/core/enums/enums.dart' show RemainingAreaStatus;
import 'package:deevotics_one/features/layout_view/presentation/extensions/optimization_material_group_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';

void main() {
  testWidgets('the same unused rectangle repaints after classification', (
    tester,
  ) async {
    SheetLayout layout(RemainingAreaStatus status) => SheetLayout(
      sheets: [
        Sheet(
          id: 'sheet',
          name: 'Sheet',
          width: 200,
          height: 200,
          pieces: [
            Piece(
              id: 'area',
              label: status.viewerLabel,
              materialId: 'material',
              type: PieceType.unused,
              unusedAreaStyle: status.viewerStyle,
              bounds: const PieceBounds(x: 0, y: 0, width: 160, height: 160),
            ),
          ],
        ),
      ],
    );
    final controller = SheetViewerController(
      layout: layout(RemainingAreaStatus.pending),
    );
    addTearDown(controller.dispose);
    const key = ValueKey('canvas');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: SheetView(
              controller: controller,
              callbacks: SheetViewerCallbacks.empty,
            ),
          ),
        ),
      ),
    );
    for (final status in RemainingAreaStatus.values) {
      controller.setLayout(layout(status));
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      final color = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final pixels = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final offset = (30 * image.width + 40) * 4;
        image.dispose();
        return Color.fromARGB(
          255,
          pixels!.getUint8(offset),
          pixels.getUint8(offset + 1),
          pixels.getUint8(offset + 2),
        );
      });
      expect(color, status.viewerStyle.fill);
    }
    expect(
      RemainingAreaStatus.values.map((s) => s.viewerStyle.fill).toSet(),
      hasLength(3),
    );
  });
}
