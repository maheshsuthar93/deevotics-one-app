import '../../../sheet_viewer.dart';

import 'package:characters/characters.dart';

final class PieceInfoLayout {
  const PieceInfoLayout({required this.lines});

  final List<String> lines;

  bool get isEmpty => lines.isEmpty;

  String get text => lines.join('\n');

  factory PieceInfoLayout.build({
    required Piece piece,
    required double width,
    required double height,
    bool showLabels = true,
    bool showDimensions = true,
  }) {
    final shortest = width < height ? width : height;

    // Too small
    if (shortest < 20) {
      return const PieceInfoLayout(lines: []);
    }

    return PieceInfoLayout(
      lines: [
        if (showLabels && piece.label.isNotEmpty)
          shortest < 40 ? piece.label.characters.first : piece.label,
        if (showDimensions && (shortest >= 80 || !showLabels)) piece.sizeLabel,
        if (showLabels && shortest >= 160) 'Qty ${piece.quantity}',
      ],
    );
  }
}
