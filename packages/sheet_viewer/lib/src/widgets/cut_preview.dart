import 'package:flutter/material.dart';

import '../../sheet_viewer.dart';
import '../controllers/viewport_transform.dart';
import '../models/cut_sequence.dart';

class CutPreview extends StatefulWidget {
  const CutPreview({super.key, required this.controller, required this.child});
  final SheetViewerController controller;
  final Widget child;

  @override
  State<CutPreview> createState() => _CutPreviewState();
}

class _CutPreviewState extends State<CutPreview> {
  late Sheet sheet;
  late List<SawCut>? cuts;
  int step = 0;

  void _load() {
    sheet = widget.controller.currentSheet;
    cuts = planCuts(sheet);
    step = 0;
  }

  void _move(int delta) {
    setState(() => step += delta);
    final controller = widget.controller;
    final cut = cuts![step];
    final transform = ViewportTransform(controller.viewport);
    final midpoint = transform.toScreen((cut.start + cut.end) / 2);
    if (!(Offset.zero & controller.viewportSize)
        .deflate(18)
        .contains(midpoint)) {
      controller.fitToScreen();
    }
  }

  void _changed() {
    if (!identical(sheet, widget.controller.currentSheet)) setState(_load);
  }

  @override
  void initState() {
    super.initState();
    _load();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(CutPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      _load();
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plan = cuts;
    final available = plan != null && plan.isNotEmpty;
    return Column(
      children: [
        Expanded(
          child: CustomPaint(
            foregroundPainter: available
                ? _CutPainter(widget.controller, plan, step)
                : null,
            child: widget.child,
          ),
        ),
        if (!available)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              plan == null
                  ? 'Cut sequence unavailable for this layout'
                  : 'No cuts needed',
            ),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous cut',
                onPressed: step > 0 ? () => _move(-1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: Text(
                  'Suggested cut ${step + 1} of ${plan.length}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              IconButton(
                tooltip: 'Next cut',
                onPressed: step + 1 < plan.length ? () => _move(1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}

class _CutPainter extends CustomPainter {
  _CutPainter(this.controller, this.cuts, this.step)
    : super(repaint: controller);
  final SheetViewerController controller;
  final List<SawCut> cuts;
  final int step;

  @override
  void paint(Canvas canvas, Size size) {
    final transform = ViewportTransform(controller.viewport);
    final viewport = Offset.zero & size;
    final paint = Paint();
    const active = Color(0xFF4338CA);
    canvas.save();
    canvas.clipRect(viewport);
    // Draw the chosen pass last so short, closely spaced cuts remain selectable.
    for (final i in [
      for (var j = 0; j < cuts.length; j++)
        if (j != step) j,
      step,
    ]) {
      final cut = cuts[i];
      final a = transform.toScreen(cut.start);
      final b = transform.toScreen(cut.end);
      final segment = Rect.fromPoints(a, b).inflate(1);
      if (!viewport.overlaps(segment)) continue;
      paint.color = i == step ? active : const Color(0x554338CA);
      paint.strokeWidth = i == step ? 3 : 1;
      canvas.drawLine(a, b, paint);
    }
    final cut = cuts[step];
    final a = transform.toScreen(cut.start);
    final b = transform.toScreen(cut.end);
    final segment = Rect.fromPoints(a, b).inflate(1);
    if (viewport.overlaps(segment)) {
      final text = TextPainter(
        text: TextSpan(
          text: '${step + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final center = segment.intersect(viewport).center;
      final radius = (text.width / 2 + 5).clamp(12.0, 32.0);
      canvas.drawCircle(center, radius + 1.5, paint..color = Colors.white);
      canvas.drawCircle(center, radius, paint..color = active);
      text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CutPainter old) =>
      step != old.step || cuts != old.cuts || controller != old.controller;
}
