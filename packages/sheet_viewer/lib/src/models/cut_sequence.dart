import 'dart:ui';

import 'sheet.dart';

typedef SawCut = ({Offset start, Offset end});

const _epsilon = 1e-7;

/// Find a guillotine order from displayed geometry, including saved offcuts.
/// A parent must be separated before either of its children can be cut.
List<SawCut>? planCuts(Sheet sheet) {
  final kerf = sheet.kerf;
  if (kerf == null ||
      !kerf.isFinite ||
      kerf < 0 ||
      sheet.isEmpty ||
      !sheet.width.isFinite ||
      !sheet.height.isFinite) {
    return null;
  }
  final items = sheet.pieces.map((p) => p.bounds.rect).toList();
  final root = Rect.fromLTWH(0, 0, sheet.width, sheet.height);
  if (items.any(
    (r) =>
        !r.isFinite ||
        r.isEmpty ||
        r.left < -_epsilon ||
        r.top < -_epsilon ||
        r.right > root.right + _epsilon ||
        r.bottom > root.bottom + _epsilon,
  )) {
    return null;
  }

  final cuts = <SawCut>[];
  final pending = [(root, items)];
  while (pending.isNotEmpty) {
    final (stock, parts) = pending.removeLast();
    if (parts.length == 1) {
      // A final blade pass can consume a narrow strip at the outer edge.
      // Larger unexplained voids indicate incomplete saved geometry.
      final r = parts.single;
      final left = r.left - stock.left;
      final right = stock.right - r.right;
      final top = r.top - stock.top;
      final bottom = stock.bottom - r.bottom;
      if ([left, right, top, bottom].any((gap) => gap > kerf + _epsilon)) {
        return null;
      }
      for (final x in [
        if (left > _epsilon) r.left - kerf / 2,
        if (right > _epsilon) r.right + kerf / 2,
      ]) {
        cuts.add((start: Offset(x, stock.top), end: Offset(x, stock.bottom)));
      }
      for (final y in [
        if (top > _epsilon) r.top - kerf / 2,
        if (bottom > _epsilon) r.bottom + kerf / 2,
      ]) {
        cuts.add((start: Offset(r.left, y), end: Offset(r.right, y)));
      }
      continue;
    }
    var separated = false;
    for (final vertical in [
      stock.width >= stock.height,
      stock.width < stock.height,
    ]) {
      double start(Rect r) => vertical ? r.left : r.top;
      double end(Rect r) => vertical ? r.right : r.bottom;
      parts.sort((a, b) => start(a).compareTo(start(b)));
      var edge = end(parts.first);
      int? split;
      double boundary = 0;
      // Prefer balanced partitions when several full-length cuts are possible.
      for (var i = 1; i < parts.length; i++) {
        final next = parts[i];
        if ((start(next) - edge - kerf).abs() <= _epsilon &&
            (split == null ||
                (2 * i - parts.length).abs() <
                    (2 * split - parts.length).abs())) {
          split = i;
          boundary = edge;
        }
        if (end(next) > edge) edge = end(next);
      }
      if (split == null) continue;
      final center = boundary + kerf / 2;
      final Rect first, second;
      if (vertical) {
        cuts.add((
          start: Offset(center, stock.top),
          end: Offset(center, stock.bottom),
        ));
        first = Rect.fromLTRB(stock.left, stock.top, boundary, stock.bottom);
        second = Rect.fromLTRB(
          boundary + kerf,
          stock.top,
          stock.right,
          stock.bottom,
        );
      } else {
        cuts.add((
          start: Offset(stock.left, center),
          end: Offset(stock.right, center),
        ));
        first = Rect.fromLTRB(stock.left, stock.top, stock.right, boundary);
        second = Rect.fromLTRB(
          stock.left,
          boundary + kerf,
          stock.right,
          stock.bottom,
        );
      }
      pending.add((second, parts.sublist(split)));
      pending.add((first, parts.sublist(0, split)));
      separated = true;
      break;
    }
    if (!separated) return null;
  }
  return cuts;
}
