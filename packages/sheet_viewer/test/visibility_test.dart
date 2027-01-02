import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';
import 'package:sheet_viewer/src/rendering/layout/piece_info_layout.dart';
import 'package:sheet_viewer/src/theme/sheet_viewer_theme.dart';

void main() {
  const panel = Piece(
    id: 'p',
    materialId: 'wood',
    label: 'Panel',
    type: PieceType.normal,
    bounds: PieceBounds(x: 0, y: 0, width: 300, height: 1200),
  );

  test('labels and dimensions can be displayed independently', () {
    List<String> lines(bool labels, bool dimensions) => PieceInfoLayout.build(
      piece: panel,
      width: 87,
      height: 348,
      showLabels: labels,
      showDimensions: dimensions,
    ).lines;
    expect(lines(true, true), ['Panel', panel.sizeLabel]);
    expect(lines(true, false), ['Panel']);
    expect(lines(false, true), [panel.sizeLabel]);
    expect(lines(false, false), isEmpty);
  });

  for (final width in [360.0, 800.0, 1440.0]) {
    testWidgets('view options persist across sheets at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1100);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final controller = SheetViewerController(
        layout: SheetLayout(
          sheets: [
            for (final id in ['a', 'b'])
              Sheet(
                id: id,
                name: id,
                width: 2440,
                height: 1220,
                pieces: const [panel],
              ),
          ],
        ),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SheetViewer(
              controller: controller,
              theme: const SheetViewerThemeData(showDimensions: false),
            ),
          ),
        ),
      );
      SheetViewerThemeData theme() =>
          tester.widget<SheetViewerTheme>(find.byType(SheetViewerTheme)).data;
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      expect(theme().showDimensions, isFalse);
      await tap(find.byTooltip('View options'));
      await tap(find.text('Dimensions'));
      expect(theme().showDimensions, isTrue);
      await tap(find.text('Labels'));
      expect(theme().showLabels, isFalse);
      expect(theme().showGrain, isTrue);
      await tap(find.text('Grain'));
      expect(theme().showGrain, isFalse);
      expect(theme().showKerf, isTrue);
      await tap(find.text('Kerf gaps'));
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      await tap(find.byTooltip('Next Sheet'));
      expect(controller.currentSheet.id, 'b');
      expect(theme().showKerf, isFalse);
      expect(theme().showGrain, isFalse);
      expect(theme().showLabels, isFalse);
      expect(theme().showDimensions, isTrue);
    });
  }
}
