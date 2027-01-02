import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';
import 'package:sheet_viewer_example/main.dart';

void main() {
  testWidgets('Demo renders its sheet and supports zoom', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Sheet Viewer V1'), findsOneWidget);
    final controller = tester
        .widget<SheetViewer>(find.byType(SheetViewer))
        .controller;
    expect(controller.currentSheet.pieces, isNotEmpty);
    final initialScale = controller.scale;
    await tester.tap(find.byTooltip('Zoom In'));
    await tester.pumpAndSettle();
    expect(controller.scale, greaterThan(initialScale));
  });
}
