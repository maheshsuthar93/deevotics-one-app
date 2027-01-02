import 'package:flutter/material.dart';

import '../../sheet_viewer.dart';

class PartsList extends StatefulWidget {
  const PartsList({super.key, required this.controller, required this.compact});

  final SheetViewerController controller;
  final bool compact;

  @override
  State<PartsList> createState() => _PartsListState();
}

class _PartsListState extends State<PartsList> {
  final _scroll = ScrollController();
  late Sheet _sheet;
  late List<Piece> _parts;
  double get _extent => widget.compact ? 244 : 72;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    _load();
    widget.controller.addListener(_sheetChanged);
    widget.controller.selection.addListener(_selectionChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _detach(SheetViewerController controller) {
    controller.removeListener(_sheetChanged);
    controller.selection.removeListener(_selectionChanged);
  }

  @override
  void didUpdateWidget(PartsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detach(oldWidget.controller);
      _attach();
    } else if (oldWidget.compact != widget.compact) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void dispose() {
    _detach(widget.controller);
    _scroll.dispose();
    super.dispose();
  }

  void _load() {
    _sheet = widget.controller.currentSheet;
    _parts = _sheet.pieces.where((p) => p.type == PieceType.normal).toList();
  }

  void _sheetChanged() {
    if (identical(_sheet, widget.controller.currentSheet)) return;
    setState(_load);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _selectionChanged() {
    setState(() {});
    _reveal();
  }

  void _reveal() {
    if (!mounted || !_scroll.hasClients) return;
    final index = _parts.indexWhere(widget.controller.selection.isSelected);
    if (index < 0) return;
    final position = _scroll.position;
    final start = index * _extent;
    if (start >= position.pixels &&
        start + _extent <= position.pixels + position.viewportDimension) {
      return;
    }
    final target = start - (position.viewportDimension - _extent) / 2;
    _scroll.jumpTo(target.clamp(0.0, position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    if (_parts.isEmpty) {
      return const Center(child: Text('No parts on this sheet'));
    }
    final colors = Theme.of(context).colorScheme;
    final list = ListView.builder(
      controller: _scroll,
      scrollDirection: widget.compact ? Axis.horizontal : Axis.vertical,
      itemExtent: _extent,
      itemCount: _parts.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        final part = _parts[index];
        final selected = widget.controller.selection.isSelected(part);
        final code = part.partNo ?? '#${index + 1}';
        return ListTile(
          key: ValueKey(part.id),
          selected: selected,
          selectedTileColor: colors.primaryContainer,
          selectedColor: colors.onPrimaryContainer,
          dense: true,
          title: Text(
            part.label.isEmpty ? 'Part ${index + 1}' : part.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '$code · ${part.sizeLabel} mm',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: selected
              ? const Icon(Icons.check_circle_outline, size: 18)
              : null,
          onTap: () {
            if (selected) {
              widget.controller.selection.clear();
            } else {
              widget.controller.revealPiece(part);
            }
          },
        );
      },
    );
    if (widget.compact) return list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Parts (${_parts.length})',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const Divider(height: 1),
        Expanded(child: list),
      ],
    );
  }
}
