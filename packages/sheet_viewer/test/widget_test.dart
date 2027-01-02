import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';

void main() {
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
