import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';
import 'package:sheet_viewer/src/models/cut_sequence.dart';

Piece panel(
  double x,
  double y,
  double width,
  double height, {
  bool unused = false,
}) => Piece(
  id: '$x-$y',
  label: 'panel',
  materialId: 'oak',
  type: unused ? PieceType.unused : PieceType.normal,
  bounds: PieceBounds(x: x, y: y, width: width, height: height),
);

Sheet layout(List<Piece> pieces, {double? kerf = 4}) => Sheet(
  id: 'a',
  name: 'a',
  width: 2440,
  height: 1220,
  kerf: kerf,
  pieces: pieces,
);

void main() {
  final nested = layout([
    panel(0, 0, 600, 1220),
    panel(604, 0, 1836, 300),
    panel(604, 304, 1836, 916, unused: true),
  ]);
  test('separates the full stock before cutting a smaller rectangle', () {
    expect(planCuts(nested), [
      (start: const Offset(602, 0), end: const Offset(602, 1220)),
      (start: const Offset(604, 302), end: const Offset(2440, 302)),
    ]);
    expect(
      planCuts(nested.copyWith(pieces: nested.pieces.reversed.toList())),
      planCuts(nested),
    );
  });
  test('shelf layout preserves a shared offcut under adjacent panels', () {
    final sheet = layout([
      panel(0, 0, 300, 1200),
      panel(301, 0, 300, 1200),
      panel(602, 0, 764, 300),
      panel(1367, 0, 764, 300),
      panel(602, 301, 1529, 899, unused: true),
      panel(2132, 0, 308, 1200, unused: true),
      panel(0, 1201, 2440, 19, unused: true),
    ], kerf: 1);
    final cuts = planCuts(sheet)!;
    expect(cuts, hasLength(6));
    expect(cuts.first, (
      start: const Offset(0, 1200.5),
      end: const Offset(2440, 1200.5),
    ));
    expect(
      cuts,
      contains((
        start: const Offset(1366.5, 0),
        end: const Offset(1366.5, 300),
      )),
    );
  });
  test(
    'supports exact and fractional kerfs and rejects unverifiable layouts',
    () {
      expect(planCuts(layout([panel(0, 0, 2440, 1220)])), isEmpty);
      expect(
        planCuts(
          layout([
            panel(0, 0, 1000, 1220),
            panel(1003.2, 0, 1436.8, 1220),
          ], kerf: 3.2),
        )!.single.start.dx,
        1001.6,
      );
      expect(planCuts(layout(nested.pieces, kerf: null)), isNull);
      expect(planCuts(layout(nested.pieces, kerf: 5)), isNull);
      expect(
        planCuts(layout([panel(0, 0, 2000, 1220), panel(1500, 0, 940, 1220)])),
        isNull,
      );
      expect(planCuts(layout([panel(0, 0, 300, 300)])), isNull);
    },
  );
  testWidgets('preview steps through cuts and updates on navigation', (
    tester,
  ) async {
    final controller = SheetViewerController(
      layout: SheetLayout(
        sheets: [
          nested,
          layout([panel(0, 0, 2440, 1220)]).copyWith(id: 'b'),
        ],
      ),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SheetViewer(controller: controller)),
      ),
    );
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Fit'));
    await tap(find.byTooltip('View options'));
    await tap(find.text('Cut sequence'));
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.text('Suggested cut 1 of 2'), findsOneWidget);
    await tap(find.byTooltip('Next cut'));
    expect(find.text('Suggested cut 2 of 2'), findsOneWidget);
    await tap(find.byTooltip('Next Sheet'));
    expect(find.text('No cuts needed'), findsOneWidget);
  });
}
