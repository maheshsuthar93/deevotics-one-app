import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:sheet_viewer/sheet_viewer.dart';

const _ink = PdfColor.fromInt(0xff142b46);
const _blue = PdfColor.fromInt(0xff2353b6);
const _pale = PdfColor.fromInt(0xffedf3fa);
const _muted = PdfColor.fromInt(0xff495e74);

String _mm(double n) =>
    n.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

pw.Widget _text(String value, {double size = 10, PdfColor color = _ink}) =>
    pw.Text(
      value,
      style: pw.TextStyle(fontSize: size, color: color),
    );

pw.Widget _line(String text, {double size = 10, PdfColor color = _ink}) =>
    pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: pw.Alignment.centerLeft,
      child: _text(text, size: size, color: color),
    );

pw.Widget _diagram(Sheet sheet) {
  final scale = math.min(516 / sheet.width, 254 / sheet.height);
  final w = sheet.width * scale, h = sheet.height * scale;
  return pw.Container(
    height: 270,
    alignment: pw.Alignment.center,
    child: pw.SizedBox(
      width: w,
      height: h,
      child: pw.Stack(
        children: [
          pw.Container(width: w, height: h, color: PdfColors.white),
          for (final (index, p) in sheet.pieces.indexed)
            pw.Positioned(
              left: p.bounds.x * scale,
              top: p.bounds.y * scale,
              child: pw.Container(
                width: p.bounds.width * scale,
                height: p.bounds.height * scale,
                decoration: pw.BoxDecoration(
                  color: p.type == PieceType.normal
                      ? const PdfColor.fromInt(0xffc4d9fa)
                      : PdfColor.fromInt(p.unusedAreaStyle.fill.toARGB32()),
                  border: pw.Border.all(color: _muted, width: 0.45),
                ),
                alignment: pw.Alignment.center,
                child:
                    p.bounds.width * scale >= 18 &&
                        p.bounds.height * scale >= 13
                    ? _line('${index + 1}', size: 11)
                    : null,
              ),
            ),
          pw.Container(
            width: w,
            height: h,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _ink, width: 1),
            ),
          ),
        ],
      ),
    ),
  );
}

pw.Widget _row(
  List<String> values, {
  bool heading = false,
  bool shaded = false,
}) {
  const widths = [34, 94, 151, 106, 96, 50];
  return pw.Container(
    height: 19,
    color: heading
        ? _ink
        : shaded
        ? _pale
        : PdfColors.white,
    child: pw.Row(
      children: [
        for (final (i, value) in values.indexed)
          pw.SizedBox(
            width: widths[i].toDouble(),
            child: pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 4),
              child: _line(
                value,
                size: heading ? 8 : 9,
                color: heading ? PdfColors.white : _ink,
              ),
            ),
          ),
      ],
    ),
  );
}

List<pw.Widget> _rows(Sheet sheet, List<SawCut>? cuts, int start, int end) {
  final rows = <pw.Widget>[];
  final count = sheet.pieces.length;
  for (var i = start; i < end; i++) {
    if (i < count) {
      if (i == start) {
        rows.add(
          _row([
            'REF',
            'CODE',
            'PART / AREA',
            'W × H',
            'X / Y',
            'GRAIN',
          ], heading: true),
        );
      }
      final p = sheet.pieces[i];
      final b = p.bounds;
      rows.add(
        _row([
          '${i + 1}',
          p.partNo ?? '–',
          p.label.isEmpty ? 'Panel' : p.label,
          '${_mm(b.width)} × ${_mm(b.height)}',
          '${_mm(b.x)} / ${_mm(b.y)}',
          switch (p.grainDirection) {
            GrainDirection.vertical => 'Vertical',
            GrainDirection.horizontal => 'Horiz.',
            GrainDirection.none => '–',
          },
        ], shaded: i.isOdd),
      );
    } else {
      final j = i - count;
      if (j == 0 || i == start) {
        rows.add(pw.SizedBox(height: 8));
        rows.add(
          _row([
            'CUT',
            'DIRECTION',
            'BLADE CENTER',
            'FROM X / Y',
            'TO X / Y',
            'LENGTH',
          ], heading: true),
        );
      }
      final cut = cuts![j];
      final a = cut.start, b = cut.end;
      final vertical = a.dx == b.dx;
      rows.add(
        _row([
          '${j + 1}',
          vertical ? 'Vertical' : 'Horizontal',
          vertical ? 'X = ${_mm(a.dx)}' : 'Y = ${_mm(a.dy)}',
          '${_mm(a.dx)} / ${_mm(a.dy)}',
          '${_mm(b.dx)} / ${_mm(b.dy)}',
          _mm((b - a).distance),
        ], shaded: j.isOdd),
      );
    }
  }
  return rows;
}

Future<Uint8List> buildCuttingPlanPdf({
  required SheetLayout layout,
  required String optimizationNo,
  required String material,
  required String layoutReference,
  required List<int> sheetNumbers,
}) async {
  if (layout.isEmpty || layout.sheetCount != sheetNumbers.length) {
    throw ArgumentError('A cutting plan requires numbered sheets.');
  }
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/Inter.ttf'));
  final doc = pw.Document(
    title: 'Cutting plan $optimizationNo',
    theme: pw.ThemeData.withFont(base: font),
  );
  for (final (index, sheet) in layout.sheets.indexed) {
    final cuts = planCuts(sheet);
    final panels = sheet.pieces.where((p) => p.type == PieceType.normal);
    final area = panels.fold<double>(0, (total, p) => total + p.bounds.area);
    final total = sheet.pieces.length + (cuts?.length ?? 0);
    const perPage = 15;
    final pages = math.max(1, (total / perPage).ceil());
    for (var page = 0; page < pages; page++) {
      final start = page * perPage;
      final end = math.min(start + perPage, total);
      final sheetNo = sheetNumbers[index];
      final pageNo = page + 1;
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _text('CUTTING PLAN', size: 21),
                  _text('SHEET $sheetNo', size: 16, color: _blue),
                ],
              ),
              pw.SizedBox(height: 5),
              _line(
                '$optimizationNo   /   $layoutReference   /   $material',
                size: 11,
                color: _muted,
              ),
              pw.SizedBox(height: 10),
              pw.Container(
                color: _blue,
                padding: const pw.EdgeInsets.all(8),
                child: _line(
                  '${_mm(sheet.width)} × ${_mm(sheet.height)} mm      |      ${panels.length} parts      |      ${(100 * area / sheet.area).toStringAsFixed(1)}% used      |      Kerf ${sheet.kerf == null ? "unknown" : "${_mm(sheet.kerf!)} mm"}',
                  color: PdfColors.white,
                ),
              ),
              _diagram(sheet),
              _text(
                'Diagram numbers match REF. Origin is top left. X increases right, Y down. All dimensions in mm.',
                size: 9,
                color: _muted,
              ),
              pw.SizedBox(height: 10),
              ..._rows(sheet, cuts, start, end),
              pw.Spacer(),
              pw.Divider(color: _muted, thickness: 0.5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _text(
                    cuts == null
                        ? 'Cut sequence unavailable for this layout'
                        : cuts.isEmpty
                        ? 'No cuts needed'
                        : 'Suggested cuts only. Verify blade width and stock before cutting.',
                    size: 9,
                    color: _muted,
                  ),
                  _text(
                    'Sheet $sheetNo   /   Page $pageNo of $pages',
                    size: 9,
                    color: _blue,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }
  return doc.save();
}
