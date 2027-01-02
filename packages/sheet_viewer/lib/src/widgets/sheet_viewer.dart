import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sheet_viewer/src/widgets/sheet_viewer_status_bar.dart';

import '../../sheet_viewer.dart';
import '../theme/sheet_viewer_theme.dart';
import 'viewer_card.dart';
import 'parts_list.dart';
import 'cut_preview.dart';

class SheetViewer extends StatefulWidget {
  const SheetViewer({
    super.key,
    required this.controller,
    this.theme = const SheetViewerThemeData(),
    this.callbacks = SheetViewerCallbacks.empty,
    this.showToolbar = true,
    this.padding = const EdgeInsets.all(16),
    this.processTypes,
  });

  final SheetViewerController controller;
  final SheetViewerThemeData theme;
  final SheetViewerCallbacks callbacks;

  /// Shows the top toolbar.
  final bool showToolbar;
  final EdgeInsetsGeometry padding;
  final List<ProcessTypeLegendItem>? processTypes;

  @override
  State<SheetViewer> createState() => _SheetViewerState();
}

class _SheetViewerState extends State<SheetViewer> {
  final _portal = OverlayPortalController();
  LocalHistoryEntry? _entry;

  void _enterFullScreen() {
    final entry = LocalHistoryEntry(
      onRemove: () {
        if (_entry == null || !mounted) return;
        setState(() => _entry = null);
        _portal.hide();
      },
    );
    ModalRoute.of(context)?.addLocalHistoryEntry(entry);
    setState(() => _entry = entry);
    _portal.show();
  }

  void _exitFullScreen() {
    final entry = _entry;
    if (entry == null) return;
    entry.remove();
    if (_entry != null) {
      setState(() => _entry = null);
      _portal.hide();
    }
  }

  @override
  void dispose() {
    final entry = _entry;
    _entry = null;
    entry?.remove();
    super.dispose();
  }

  bool _showParts = false;
  bool _showCuts = false;
  bool? _labels;
  bool? _dimensions;
  bool? _grain;
  bool? _kerf;

  Widget _visibilityMenu(SheetViewerThemeData theme) {
    Widget option(String title, bool value, ValueChanged<bool?> update) =>
        CheckboxMenuButton(
          value: value,
          closeOnActivate: false,
          onChanged: (enabled) => setState(() => update(enabled)),
          child: Text(title),
        );

    return MenuAnchor(
      menuChildren: [
        option('Labels', theme.showLabels, (v) => _labels = v),
        option('Dimensions', theme.showDimensions, (v) => _dimensions = v),
        option('Grain', theme.showGrain, (v) => _grain = v),
        option('Cut sequence', _showCuts, (v) => _showCuts = v ?? false),
        option('Kerf gaps', theme.showKerf, (v) => _kerf = v),
      ],
      builder: (context, menu, child) => IconButton(
        tooltip: 'View options',
        icon: const Icon(Icons.layers_outlined),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = Theme.of(context).textTheme.bodyMedium?.fontFamily;

    final theme = widget.theme;
    final effectiveTheme = theme.copyWith(
      showLabels: _labels,
      showDimensions: _dimensions,
      showGrain: _grain,
      showKerf: _kerf,
      labelStyle: _inheritFontFamily(theme.labelStyle, fontFamily),
      titleStyle: _inheritFontFamily(theme.titleStyle, fontFamily),
      subtitleStyle: _inheritFontFamily(theme.subtitleStyle, fontFamily),
      dimensionStyle: _inheritFontFamily(theme.dimensionStyle, fontFamily),
    );
    final fullScreen = _entry != null;
    final viewer = SheetViewerTheme(
      data: effectiveTheme,
      child: Padding(
        padding: fullScreen ? const EdgeInsets.all(8) : widget.padding,
        child: Column(
          children: [
            if (widget.showToolbar)
              ViewerCard(
                child: SheetViewerToolbar(
                  partsButton: IconButton(
                    tooltip: _showParts ? 'Hide parts list' : 'Show parts list',
                    isSelected: _showParts,
                    icon: const Icon(Icons.format_list_bulleted),
                    selectedIcon: const Icon(Icons.list_alt),
                    onPressed: () => setState(() => _showParts = !_showParts),
                  ),
                  fullScreenButton: IconButton(
                    tooltip: fullScreen ? 'Exit full screen' : 'Full screen',
                    icon: Icon(
                      fullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                    ),
                    onPressed: fullScreen ? _exitFullScreen : _enterFullScreen,
                  ),
                  visibilityMenu: _visibilityMenu(effectiveTheme),
                  controller: widget.controller,
                  callbacks: widget.callbacks,
                ),
              ),

            if (widget.showToolbar) const SizedBox(height: 12),

            Expanded(
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final compact = constraints.maxWidth < 740;
                  final canvas = SheetView(
                    controller: widget.controller,
                    callbacks: widget.callbacks,
                  );
                  return Flex(
                    direction: compact ? Axis.vertical : Axis.horizontal,
                    children: [
                      Expanded(
                        child: ViewerCard(
                          child: _showCuts
                              ? CutPreview(
                                  controller: widget.controller,
                                  child: canvas,
                                )
                              : canvas,
                        ),
                      ),
                      if (_showParts) ...[
                        const SizedBox(width: 8, height: 8),
                        SizedBox(
                          width: compact ? null : 274,
                          height: compact ? 76 : null,
                          child: ViewerCard(
                            child: PartsList(
                              controller: widget.controller,
                              compact: compact,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            if (!fullScreen) ...[
              const SizedBox(height: 12),
              ViewerCard(
                child: SheetViewerStatusBar(
                  controller: widget.controller,
                  processTypes: widget.processTypes,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (_) => Positioned.fill(
        child: Material(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SafeArea(
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape):
                    _exitFullScreen,
              },
              child: FocusScope(autofocus: true, child: viewer),
            ),
          ),
        ),
      ),
      child: fullScreen ? const SizedBox.expand() : viewer,
    );
  }

  TextStyle _inheritFontFamily(TextStyle style, String? fontFamily) =>
      style.fontFamily == null && fontFamily != null
      ? style.copyWith(fontFamily: fontFamily)
      : style;
}
