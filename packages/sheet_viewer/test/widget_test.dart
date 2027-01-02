import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';

void main() {
  test('sheet border width survives viewer theme overrides', () {
    const theme = SheetViewerThemeData(sheetBorderWidth: 2);
    final updated = theme.copyWith(showLabels: false);
    expect(updated.sheetBorderWidth, 2);
    expect(updated.copyWith(sheetBorderWidth: 1), isNot(updated));
  });

  testWidgets('Footer excludes unused areas from the piece count', (
    tester,
  ) async {
    final controller = SheetViewerController(
      layout: SheetLayout(
        sheets: [
          Sheet(
            id: 'A',
            name: 'A',
            width: 1200,
            height: 600,
            pieces: [
              for (var i = 0; i < 6; i++)
                Piece(
                  id: '$i',
                  label: 'Panel',
                  materialId: 'oak',
                  type: i < 4 ? PieceType.normal : PieceType.unused,
                  bounds: PieceBounds(
                    x: i * 200.0,
                    y: 0,
                    width: 200,
                    height: 600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SheetViewer(controller: controller)),
      ),
    );
    expect(find.text('4 Pieces'), findsOneWidget);
    expect(find.text('6 Pieces'), findsNothing);
  });

  testWidgets('Toolbar navigation changes the active sheet', (tester) async {
    final controller = SheetViewerController(
      layout: SheetLayout(
        sheets: [
          for (final id in ['A', 'B'])
            Sheet(id: id, name: id, width: 1200, height: 600, pieces: const []),
        ],
      ),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SheetViewer(controller: controller)),
      ),
    );
    expect(controller.currentSheet.id, 'A');
    await tester.tap(find.byTooltip('Next Sheet'));
    await tester.pumpAndSettle();
    expect(controller.currentSheet.id, 'B');
    await tester.tap(find.byTooltip('Previous Sheet'));
    await tester.pumpAndSettle();
    expect(controller.currentSheet.id, 'A');
  });
}
