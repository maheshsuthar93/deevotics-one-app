import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';
import 'package:sheet_viewer/src/widgets/gesture_layer.dart';

void main() {
  for (final width in [360.0, 800.0, 1440.0]) {
    testWidgets('parts list and canvas selection at $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1100);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = SheetViewerController(
        layout: SheetLayout(
          sheets: [
            Sheet(
              id: 'a',
              name: 'A',
              width: 2440,
              height: 1220,
              pieces: [
                for (var i = 0; i < 3; i++)
                  Piece(
                    id: 'p$i',
                    partNo: 'P-00$i',
                    label: i == 2 ? 'Unused' : 'Side',
                    materialId: 'oak',
                    bounds: PieceBounds(
                      x: i * 1000.0,
                      y: 0,
                      width: 300,
                      height: 900,
                    ),
                    type: i == 2 ? PieceType.unused : PieceType.normal,
                  ),
              ],
            ),
            Sheet(
              id: 'b',
              name: 'B',
              width: 2440,
              height: 1220,
              pieces: const [],
            ),
          ],
        ),
      );
      addTearDown(controller.dispose);
      final taps = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SheetViewer(
              controller: controller,
              callbacks: SheetViewerCallbacks(
                onPieceTap: (event) => taps.add(event.piece.id),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.byTooltip('Show parts list'));
      expect(find.text('Unused'), findsNothing);
      expect(find.textContaining('P-001'), findsOneWidget);
      final row = find.byKey(const ValueKey('p1'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tap(row);
      expect(controller.selectedPiece, 'p1');
      expect(
        controller.renderScene.pieces.any((p) => p.piece.id == 'p1'),
        isTrue,
      );
      expect(tester.widget<ListTile>(row).selected, isTrue);
      expect(taps, isEmpty);
      await tap(row);
      expect(controller.selectedPiece, isNull);
      await tap(find.text('Fit'));
      for (final id in ['p0', 'p2']) {
        final panel = controller.renderScene.pieces.firstWhere(
          (p) => p.piece.id == id,
        );
        await tester.tapAt(
          tester.getTopLeft(find.byType(GestureLayer)) + panel.bounds.center,
        );
        await tester.pumpAndSettle();
        expect(taps.last, id);
        expect(
          tester.widget<ListTile>(find.byKey(const ValueKey('p0'))).selected,
          id == 'p0',
        );
      }
      await tap(find.byTooltip('Full screen'));
      await tap(find.byTooltip('Next Sheet'));
      expect(controller.selectedPiece, isNull);
      expect(find.text('No parts on this sheet'), findsOneWidget);
      await tap(find.byTooltip('Hide parts list'));
      await tap(find.byTooltip('Exit full screen'));
    });
  }
}
