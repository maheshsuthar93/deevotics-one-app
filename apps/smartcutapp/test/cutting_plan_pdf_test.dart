import 'dart:convert';
import 'dart:io';

import 'package:deevotics_one/features/layout_view/presentation/pdf/cutting_plan_pdf.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_viewer/sheet_viewer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('print plan covers all sheets and paginates dense layouts', () async {
    Piece panel(
      String code,
      String label,
      double x,
      double y,
      double w,
      double h, {
      bool spare = false,
    }) => Piece(
      id: code,
      partNo: spare ? null : code,
      label: label,
      materialId: 'oak',
      type: spare ? PieceType.unused : PieceType.normal,
      grainDirection: spare ? GrainDirection.none : GrainDirection.vertical,
      bounds: PieceBounds(x: x, y: y, width: w, height: h),
    );
    final bytes = await buildCuttingPlanPdf(
      layout: SheetLayout(
        sheets: [
          Sheet(
            id: 'one',
            name: 'A',
            width: 2440,
            height: 1220,
            kerf: 1,
            pieces: [
              panel('P-000001', 'Side panel', 0, 0, 300, 1200),
              panel('P-000002', 'Side panel', 301, 0, 300, 1200),
              panel('P-000003', 'Top', 602, 0, 764, 300),
              panel('P-000004', 'Bottom', 1367, 0, 764, 300),
              panel('r1', 'Unused', 602, 301, 1529, 899, spare: true),
              panel('r2', 'Unused', 2132, 0, 308, 1200, spare: true),
              panel('r3', 'Scrap', 0, 1201, 2440, 19, spare: true),
            ],
          ),
          Sheet(
            id: 'two',
            name: 'B',
            width: 2400,
            height: 1200,
            kerf: 0,
            pieces: [
              for (var i = 0; i < 20; i++)
                panel('P-${i + 5}', 'Shelf panel', i * 120.0, 0, 120, 1200),
            ],
          ),
        ],
      ),
      optimizationNo: 'OPT-00017',
      material: 'HDHMR · 18 mm',
      layoutReference: 'Layout 1 · generated',
      sheetNumbers: [1, 2],
    );
    final data = latin1.decode(bytes);
    expect(data, startsWith('%PDF-'));
    expect(RegExp(r'/Type\s*/Page\b').allMatches(data).length, 4);
    const path = String.fromEnvironment('CUT_PLAN_SAMPLE');
    if (path.isNotEmpty) await File(path).writeAsBytes(bytes);
  });
}
