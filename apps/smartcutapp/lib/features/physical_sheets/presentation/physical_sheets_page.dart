import 'dart:async';

import 'quick_add_offcuts_dialog.dart';

import 'package:qr/qr.dart';

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/physical_sheets/physical_sheets_view_model.dart';
import 'package:deevotics_one/features/physical_sheets/data/models/physical_sheet_model.dart';
import 'package:deevotics_one/features/receive_sheets/presentation/receive_sheets_popup.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PhysicalSheetsPage extends BaseStatefulScreen {
  const PhysicalSheetsPage({super.key});

  @override
  BaseState<PhysicalSheetsPage> createState() => _PhysicalSheetsPageState();
}

class _PhysicalSheetsPageState extends BaseState<PhysicalSheetsPage> {
  late final vm = sl<PhysicalSheetsViewModel>()..load();
  final search = TextEditingController();
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    search.dispose();
    vm.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) vm.load(page: 1, search: value.trim());
    });
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) {
    final desiredLimit = screenType == ScreenType.desktop ? 8 : 5;
    if (vm.limit != desiredLimit) {
      vm.limit = desiredLimit;
      vm.load(page: 1);
    }
    return ChangeNotifierProvider.value(
      value: vm,
      child: Consumer<PhysicalSheetsViewModel>(
        builder: (context, model, _) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RecordListToolbar(
                    title: 'Physical sheets',
                    subtitle: 'Track full sheets and offcuts through the production lifecycle.',
                    description: 'Availability and sheet status stay synchronized with inventory balances.',
                    searchController: search,
                    searchHint: 'Search sheets...',
                    onSearchChanged: _onSearchChanged,
                    statusOptions: const [
                      'All sheets',
                      'Full sheets',
                      'Offcuts',
                    ],
                    selectedStatus: model.type == 'FULL'
                        ? 'Full sheets'
                        : model.type == 'OFFCUT'
                        ? 'Offcuts'
                        : 'All sheets',
                    onStatusChanged: (v) {
                      model.type = v == 'Full sheets'
                          ? 'FULL'
                          : v == 'Offcuts'
                          ? 'OFFCUT'
                          : null;
                      model.load();
                    },
                    onClear: () {
                      model.type = null;
                      model.warehouseId = null;
                      search.clear();
                      _searchTimer?.cancel();
                      model.load(page: 1, search: '');
                    },
                    action: Flex(
                      direction: screenType == ScreenType.desktop
                          ? Axis.horizontal
                          : Axis.vertical,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 8,
                      children: [
                        ButtonWidget.secondary(
                          label: 'Quick Add Offcuts',
                          onPressed: model.isSaving || model.isLoading
                              ? null
                              : () => showQuickAddOffcuts(context, model),
                        ),
                        ButtonWidget.primary(
                          label: 'Receive sheets',
                          icon: Icons.add,
                          iconPosition: IconPosition.left,
                          onPressed: model.isSaving ? null : () => _create(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 280,
                      child: AutoCompleteWidget<(String?, String)>(
                        key: ValueKey(model.warehouseId),
                        labelText: 'Warehouse',
                        hintText: 'All warehouses',
                        options: [
                          (null, 'All warehouses'),
                          for (final w in model.warehouses) (w.id, w.name),
                        ],
                        initialValue: model.warehouses
                            .where((w) => w.id == model.warehouseId)
                            .firstOrNull
                            ?.name,
                        displayStringForOption: (option) => option.$2,
                        prefixIcon: const Icon(
                          Icons.warehouse_outlined,
                          color: AppColors.textFieldIcon,
                          size: 20,
                        ),
                        onSelected: (option) {
                          model.warehouseId = option.$1;
                          model.load();
                        },
                        onChanged: (text) {
                          if (text.isEmpty && model.warehouseId != null) {
                            model.warehouseId = null;
                            model.load();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (model.error != null)
                    BorderedPanel(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(model.error!),
                      ),
                    ),
                  if (model.isLoading && model.sheets.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(48),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (model.sheets.isEmpty)
                    EmptyStateWidget(
                      title: model.search.isEmpty
                          ? 'No physical sheets yet'
                          : 'No sheets match your search',
                      description: model.search.isEmpty
                          ? 'Received full sheets and recorded offcuts will appear here.'
                          : 'Try a different search term or clear your search.',
                      icon: model.search.isEmpty
                          ? Icons.inventory_2_outlined
                          : Icons.search_off_outlined,
                    )
                  else
                    DataTableWidget(
                      rowsPerPage: model.limit,
                      sortAscending: true,
                      columns: const [
                        DataColumn(label: TableHeader(label: 'SHEET')),
                        DataColumn(label: TableHeader(label: 'MATERIAL')),
                        DataColumn(label: TableHeader(label: 'SIZE')),
                        DataColumn(label: TableHeader(label: 'WAREHOUSE')),
                        DataColumn(label: TableHeader(label: 'STATUS')),
                        DataColumn(label: TableHeader(label: 'ACTION')),
                      ],
                      dataSource: _SheetTableSource(
                        rows: model.sheets,
                        total: model.total,
                        page: model.page,
                        limit: model.limit,
                        buildRow: (s) {
                          final status = s.status;
                          return DataRow(
                            cells: [
                              DataCell(
                                TableValue(label: '${s.sheetCode} (${s.type})'),
                              ),
                              DataCell(TableValue(label: s.material.name)),
                              DataCell(
                                TableValue(label: '${s.width} × ${s.height}'),
                              ),
                              DataCell(TableValue(label: s.warehouse.name)),
                              DataCell(TableStatusValue(label: status)),
                              DataCell(
                                PopupMenuButton<String>(
                                  onSelected: (action) => _runAction(s, action),
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'qr',
                                      child: Text('Show sheet QR code'),
                                    ),
                                    if (status == 'AVAILABLE')
                                      const PopupMenuItem(
                                        value: 'reserve',
                                        child: Text('Reserve'),
                                      ),
                                    if (!s.layoutManaged &&
                                        status == 'RESERVED')
                                      const PopupMenuItem(
                                        value: 'release',
                                        child: Text('Release reservation'),
                                      ),
                                    if (!s.layoutManaged &&
                                        status == 'RESERVED')
                                      const PopupMenuItem(
                                        value: 'start-production',
                                        child: Text('Start production'),
                                      ),
                                    if (!s.layoutManaged &&
                                        status == 'IN_PRODUCTION')
                                      const PopupMenuItem(
                                        value: 'consume',
                                        child: Text('Complete production'),
                                      ),
                                    if (s.remainingAreas.isNotEmpty)
                                      const PopupMenuItem(
                                        value: 'offcut',
                                        child: Text('Record offcut'),
                                      ),
                                    if (status == 'AVAILABLE')
                                      const PopupMenuItem(
                                        value: 'transfer',
                                        child: Text('Transfer warehouse'),
                                      ),
                                    if (status == 'AVAILABLE')
                                      const PopupMenuItem(
                                        value: 'scrap',
                                        child: Text('Scrap'),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      onPageChanged: (start) {
                        final next = start ~/ model.limit + 1;
                        if (next != model.page && next <= model.totalPages) {
                          model.load(page: next);
                        }
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _create() async {
    await showReceiveSheetsPopup(context, vm);
  }

  Future<void> _runAction(PhysicalSheetModel sheet, String action) async {
    String? error;
    if (action == 'qr') {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(sheet.sheetCode),
          content: Center(
            heightFactor: 1,
            child: CustomPaint(
              size: const Size.square(224),
              painter: _SheetQr(sheet.sheetCode),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    } else if (action == 'offcut') {
      final area = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Select remaining area'),
          children: [
            for (final a in sheet.remainingAreas)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, a),
                child: Text(
                  '${a['width']} × ${a['height']} mm at (${a['x']}, ${a['y']})',
                ),
              ),
          ],
        ),
      );
      if (area == null || !mounted) return;
      error = await vm.createOffcut({
        'parentId': sheet.id,
        'remainingAreaId': area['id'],
        'width': area['width'],
        'height': area['height'],
      });
    } else if (action == 'transfer') {
      final destinations = vm.warehouses.where(
        (w) => w.id != sheet.warehouseId && w.status == WarehouseStatus.active,
      );
      if (destinations.isEmpty) {
        showApiErrorFeedback('No destination warehouse available.');
        return;
      }
      final id = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text('Transfer ${sheet.sheetCode} to'),
          children: [
            for (final w in destinations)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, w.id),
                child: Text(w.name),
              ),
          ],
        ),
      );
      if (id == null || !mounted) return;
      error = await vm.transfer(sheet.id, id, sheet.warehouseId);
    } else {
      error = await vm.action(sheet.id, action);
    }
    if (mounted && error != null) showApiErrorFeedback(error);
  }
}

class _SheetQr extends CustomPainter {
  _SheetQr(this.code);
  final String code;
  @override
  void paint(Canvas canvas, Size size) {
    final image = QrImage(
      QrCode.fromData(data: code, errorCorrectLevel: QrErrorCorrectLevel.M),
    );
    final step = size.shortestSide / (image.moduleCount + 8);
    final paint = Paint()
      ..isAntiAlias = false
      ..color = Colors.white;
    canvas.drawRect(Offset.zero & size, paint);
    paint.color = Colors.black;
    for (var y = 0; y < image.moduleCount; y++) {
      for (var x = 0; x < image.moduleCount; x++) {
        if (image.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH((x + 4) * step, (y + 4) * step, step, step),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SheetQr old) => old.code != code;
}

class _SheetTableSource extends DataTableSource {
  _SheetTableSource({
    required this.rows,
    required this.total,
    required this.page,
    required this.limit,
    required this.buildRow,
  });

  final List<PhysicalSheetModel> rows;
  final int total, page, limit;
  final DataRow Function(PhysicalSheetModel) buildRow;

  @override
  DataRow? getRow(int index) {
    final local = index - (page - 1) * limit;
    return local >= 0 && local < rows.length
        ? DataRow.byIndex(index: index, cells: buildRow(rows[local]).cells)
        : null;
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => total;

  @override
  int get selectedRowCount => 0;
}
