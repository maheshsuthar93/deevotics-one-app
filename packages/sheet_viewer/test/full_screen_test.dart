import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';
import 'package:sheet_viewer/src/theme/sheet_viewer_theme.dart';

void main() {
  for (final width in [360.0, 800.0, 1440.0]) {
    testWidgets(
      'full screen preserves sheet, overlays and relative zoom at $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 1100);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final controller = SheetViewerController(
          layout: SheetLayout(
            sheets: [
              for (final id in ['a', 'b'])
                Sheet(
                  id: id,
                  name: id,
                  width: 2440,
                  height: 1220,
                  pieces: const [],
                ),
            ],
          ),
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 700,
                child: SheetViewer(controller: controller),
              ),
            ),
          ),
        );
        Future<void> tap(String label) async {
          await tester.tap(find.byTooltip(label));
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('Fit'));
        await tester.pumpAndSettle();
        await tap('Zoom In');
        final original = controller.viewport;
        final height = controller.viewportSize.height;
        await tap('Full screen');
        expect(controller.viewportSize.height, greaterThan(height));
        expect(find.byTooltip('Exit full screen'), findsOneWidget);
        await tap('Next Sheet');
        await tap('View options');
        await tester.tap(find.text('Grain'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(2, 2));
        await tester.pumpAndSettle();
        await tap('Exit full screen');
        expect(controller.viewportSize.height, height);
        expect(controller.currentSheet.id, 'b');
        expect(controller.scale, closeTo(original.scale, 1e-8));
        expect((controller.offset - original.offset).distance, lessThan(1e-6));
        expect(
          tester
              .widget<SheetViewerTheme>(find.byType(SheetViewerTheme))
              .data
              .showGrain,
          isFalse,
        );
        await tap('Full screen');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byTooltip('Full screen'), findsOneWidget);
        await tap('Full screen');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byTooltip('Full screen'), findsOneWidget);
      },
    );
  }
}
