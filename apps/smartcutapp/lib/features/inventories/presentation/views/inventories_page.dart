import 'dart:math' as math;

import '../../../warehouses/domain/usecases/get_warehouses.dart';
import '../../../warehouses/data/models/warehouse_model.dart' as warehouses;
import '../../../physical_sheets/physical_sheets_view_model.dart';
import '../../../receive_sheets/presentation/receive_sheets_popup.dart';

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/inventories/data/models/inventory_model.dart';
import 'package:deevotics_one/features/inventories/presentation/viewmodels/inventories_view_model.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:deevotics_one/core/util/stock_quantity.dart';
import 'package:provider/provider.dart';

class InventoriesPage extends BaseStatefulScreen {
  const InventoriesPage({super.key});

  @override
  BaseState<InventoriesPage> createState() => _InventoriesPageState();
}

class _InventoriesPageState extends BaseState<InventoriesPage> {
  var _isSmallScreen = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'All Status';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) {
    return ChangeNotifierProvider(
      create: (_) => sl<InventoriesViewModel>()
        ..fetchInventories()
        ..fetchInventoryAnalytics(),

      child: Consumer<InventoriesViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          _isSmallScreen =
              screenType == ScreenType.mobile ||
              screenType == ScreenType.tablet;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: switch (screenType) {
                    ScreenType.mobile => _buildDesktopLayout(vm),
                    ScreenType.tablet => _buildDesktopLayout(vm),
                    ScreenType.desktop => _buildDesktopLayout(vm),
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDesktopLayout(InventoriesViewModel vm) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
        width: double.maxFinite,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecordListToolbar(
              title: 'Inventory',
              subtitle: 'Manage materials and hardware stock.',
              description:
                  'Review stock levels across factories and warehouses.',
              action: ButtonWidget.primary(
                onPressed: () async {
                  final choice = await showDialog<String>(
                    context: context,
                    builder: (ctx) => SimpleDialog(
                      title: const Text('Create inventory'),
                      children: [
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, 'sheet'),
                          child: const Text('Receive physical sheets'),
                        ),
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, 'hardware'),
                          child: const Text(
                            'Manage hardware and opening stock',
                          ),
                        ),
                      ],
                    ),
                  );
                  if (!mounted || choice == null) return;
                  if (choice == 'sheet') {
                    final sheets = sl<PhysicalSheetsViewModel>();
                    try {
                      await showReceiveSheetsPopup(context, sheets);
                    } finally {
                      sheets.dispose();
                    }
                  } else {
                    await const HardwaresPageRoute().push(context);
                  }
                  if (mounted) await vm.refreshInventory();
                },
                label: 'Create Inventory',
                icon: Icons.add,
                iconPosition: IconPosition.left,
              ),
              searchController: _searchController,
              searchHint: 'Search by factory, warehouse or material...',
              onSearchChanged: (value) =>
                  setState(() => _searchQuery = value.trim().toLowerCase()),
              statusOptions: const [
                'All Status',
                'Available',
                'Reserved',
                'Low stock',
                'Out of Stock',
              ],
              selectedStatus: _statusFilter,
              onStatusChanged: (value) => setState(() => _statusFilter = value),
              onClear: _clearFilters,
            ),
            if (vm.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MaterialBanner(
                  content: Text(vm.error!),
                  leading: const Icon(Icons.error_outline),
                  actions: [
                    TextButton(
                      onPressed: vm.refreshInventory,
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: vm.clearError,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            _boxSections(vm),
            const SizedBox(height: 16),
            SizedBox(
              width: double.maxFinite,
              child: _inventories(vm, isSmallScreen: _isSmallScreen),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boxSections(InventoriesViewModel vm) {
    return Row(
      spacing: 6,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: BoxSection(
            label: "Total Sheets",
            value: vm.totalSheets.toString(),
            label2: 'Full sheets on hand',
            borderColor: AppColors.primaryColor,
          ),
        ),
        Expanded(
          child: BoxSection(
            label: "Hardware Items",
            value: "${vm.totalHardwares}".toString(),
            label2: 'Warehouse balances',
            borderColor: AppColors.infoColor,
          ),
        ),
        Expanded(
          child: BoxSection(
            label: 'Reusable offcuts',
            value: vm.inventories
                .fold<int>(0, (n, i) => n + i.offcutCount)
                .toString(),
            label2:
                '${vm.inventories.fold<double>(0, (n, i) => n + i.offcutAreaSqm).toStringAsFixed(3)} m² available',
            borderColor: AppColors.warningColor,
          ),
        ),
      ],
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = 'All Status';
    });
  }

  bool _matchesInventory(InventoryModel inventory) {
    final materialName =
        inventory.material?.name ?? inventory.hardware?.name ?? '';
    final matchesText =
        _searchQuery.isEmpty ||
        [
          materialName,
          inventory.warehouse.name,
          inventory.warehouse.factory.name,
        ].any((value) => value.toLowerCase().contains(_searchQuery));
    final available = inventory.available > 0 || inventory.offcutCount > 0;
    final matchesStatus =
        _statusFilter == 'All Status' ||
        (_statusFilter == 'Available' && available) ||
        (_statusFilter == 'Reserved' &&
            (inventory.reserved > 0 || inventory.reservedOffcutCount > 0)) ||
        (_statusFilter == 'Low stock' && inventory.lowStock) ||
        (_statusFilter == 'Out of Stock' && !available);
    return matchesText && matchesStatus;
  }

  Widget _inventories(InventoriesViewModel vm, {bool isSmallScreen = false}) =>
      DataTableWidget(
        sortAscending: vm.isAscending,
        rowsPerPage: vm.rowsPerPage(isSmallScreen),
        columns: <DataColumn>[
          DataColumn(label: TableHeader(label: "FACTORY")),
          DataColumn(label: TableHeader(label: "WAREHOUSE")),
          DataColumn(
            label: TableHeader(label: "MATERIAL"),
            onSort: (columnIndex, ascending) {},
          ),
          DataColumn(
            label: TableHeader(label: "INVENTORY TYPE"),
            onSort: (columnIndex, ascending) {},
          ),
          if (!isSmallScreen) DataColumn(label: TableHeader(label: "ON HAND")),
          if (!isSmallScreen) DataColumn(label: TableHeader(label: "RESERVED")),
          DataColumn(label: TableHeader(label: "AVAILABLE")),
          DataColumn(label: TableHeader(label: "ACTIONS")),
        ],
        dataSource: FilteredDataTableSource<InventoryModel>(
          source: InventoryDataSource(
            vm: vm,
            onEdit: (inventory) => _onEdit(vm, inventory),
            onView: _onView,
            isSmallScreen: isSmallScreen,
            context: context,
          ),
          records: vm.inventories,
          predicate: _matchesInventory,
        ),
      );

  void _onView(InventoryModel inventory) {
    final itemName =
        inventory.material?.name ?? inventory.hardware?.name ?? 'Inventory';
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(itemName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailLine(
              'Type',
              inventory.material != null ? 'Material' : 'Hardware',
            ),
            _detailLine('Factory', inventory.warehouse.factory.name),
            _detailLine('Warehouse', inventory.warehouse.name),
            _detailLine('On hand', _stockLabel(inventory, inventory.onHand)),
            _detailLine('Reserved', _stockLabel(inventory, inventory.reserved)),
            _detailLine(
              'Available',
              _stockLabel(inventory, inventory.available),
            ),
            _detailLine('Minimum', _stockLabel(inventory, inventory.minStock)),
            if (inventory.material != null &&
                inventory.material?.unit != 'KG') ...[
              _detailLine(
                'Reserved offcuts',
                '${inventory.reservedOffcutCount}',
              ),
              _detailLine('Full sheets', '${inventory.fullSheetCount}'),
              _detailLine(
                'Reusable offcuts',
                '${inventory.offcutCount} • ${inventory.offcutAreaSqm.toStringAsFixed(3)} m²',
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailLine(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label), const SizedBox(width: 20), Text(value)],
    ),
  );

  Future<void> _onEdit(
    InventoriesViewModel vm,
    InventoryModel inventory,
  ) async {
    final result = await sl<GetWarehouses>()(page: 1, limit: 100);
    if (!mounted) return;
    final destinations = result.match(
      (_) => <warehouses.WarehouseModel>[],
      (data) => data.items
          .where(
            (w) =>
                w.id != inventory.warehouse.id &&
                w.status == WarehouseStatus.active,
          )
          .toList(),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _InventoryEditDialog(
        inventory: inventory,
        destinations: destinations,
        onSave: (target, notes, operation, destination) async {
          final success = await vm.setOnHand(
            inventory,
            target,
            notes: notes,
            operation: operation,
            destinationWarehouseId: destination,
          );
          return success ? null : vm.error ?? 'Unable to update inventory';
        },
      ),
    );
    if (saved != true || !mounted) return;

    showApiSuccessFeedback('Inventory updated successfully');
  }
}

class _InventoryEditDialog extends StatefulWidget {
  const _InventoryEditDialog({
    required this.inventory,
    required this.destinations,
    required this.onSave,
  });

  final InventoryModel inventory;
  final List<warehouses.WarehouseModel> destinations;
  final Future<String?> Function(
    double onHand,
    String? notes,
    String? operation,
    String? destination,
  )
  onSave;

  String get itemName =>
      inventory.material?.name ?? inventory.hardware?.name ?? 'Inventory';
  double get onHand => inventory.onHand;
  double get reserved => inventory.reserved;
  double get available => inventory.available;
  String get itemId => inventory.materialId ?? inventory.hardwareId ?? '—';
  String get itemType => inventory.material != null ? 'Material' : 'Hardware';

  @override
  State<_InventoryEditDialog> createState() => _InventoryEditDialogState();
}

class _InventoryEditDialogState extends State<_InventoryEditDialog> {
  final _formKey = GlobalKey<FormState>();
  static const _operations = {
    'SET': 'Adjust on hand',
    'PURCHASE_IN': 'Receive stock',
    'PRODUCTION_OUT': 'Consume in production',
    'TRANSFER_OUT': 'Transfer to warehouse',
  };
  String _operation = 'SET';
  String? _destination;
  late final TextEditingController _quantityController;
  final _notesController = TextEditingController();
  String? _error;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: '${widget.onHand}');
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final target = double.tryParse(_quantityController.text.trim());
    if (target == null) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final error = await widget.onSave(
      target,
      _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      _operation == 'SET' ? null : _operation,
      _operation == 'TRANSFER_OUT' ? _destination : null,
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _isSaving = false;
      _error = error;
    });
  }

  @override
  @override
  Widget build(BuildContext context) {
    final screenType = ResponsiveHelper.getScreenType(context);
    final isSmall = screenType != ScreenType.desktop;
    final screenSize = MediaQuery.sizeOf(context);
    final availableHeight =
        (screenSize.height - MediaQuery.viewInsetsOf(context).vertical - 32)
            .clamp(320.0, screenSize.height);
    final dialogHeight = math.min(
      ResponsiveHelper.determineDialogHeight(screenType),
      availableHeight,
    );
    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: ResponsiveHelper.dialogInsets(
        context,
        fallback: EdgeInsets.all(isSmall ? 12 : 40),
      ),
      child: Container(
        width: isSmall ? double.maxFinite : AppSize.dialogWidth,
        height: dialogHeight,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSize.borderRadius),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DialogHeaderWidget(title: 'Adjust ${widget.itemName}'),
            const SizedBox(height: 12),
            Expanded(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _inventoryInfoCard(),
                            const SizedBox(height: 14),
                            AutoCompleteWidget<String>(
                              labelText: 'Operation',
                              hintText: 'Select operation',
                              isRequired: true,
                              options: _operations.keys.toList(),
                              initialValue: _operations[_operation],
                              displayStringForOption: (key) =>
                                  _operations[key]!,
                              validator: (text) =>
                                  text == _operations[_operation]
                                  ? null
                                  : 'Select an operation',
                              onSelected: (value) => setState(() {
                                if (value == _operation) return;
                                _operation = value;
                                _destination = null;
                                _quantityController.text = value == 'SET'
                                    ? widget.onHand.toString()
                                    : '';
                              }),
                            ),
                            if (_operation == 'TRANSFER_OUT') ...[
                              const SizedBox(height: 14),
                              AutoCompleteWidget<warehouses.WarehouseModel>(
                                labelText: 'Destination warehouse',
                                hintText: 'Select a warehouse',
                                isRequired: true,
                                prefixIcon: const Icon(
                                  Icons.warehouse_outlined,
                                  color: AppColors.textFieldIcon,
                                  size: 20,
                                ),
                                options: widget.destinations,
                                displayStringForOption: (w) => w.name,
                                validator: (_) => _destination == null
                                    ? 'Choose a warehouse'
                                    : null,
                                onChanged: (_) => _destination = null,
                                onSelected: (w) => _destination = w.id,
                              ),
                            ],
                            const SizedBox(height: 14),
                            _twoFields(
                              isSmall,
                              _quantityField(),
                              _notesField(),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ButtonWidget.secondary(
                          label: 'Cancel',
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.of(context).pop(false),
                        ),
                        const SizedBox(width: 10),
                        ButtonWidget.primary(
                          label: _isSaving ? 'Saving...' : 'Save adjustment',
                          onPressed: _isSaving ? null : _save,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inventoryInfoCard() => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 4),
    decoration: BoxDecoration(
      color: AppColors.backgroundColor,
      borderRadius: BorderRadius.circular(AppSize.borderRadius),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 24,
        runSpacing: 8,
        children: [
          ItemSectionWidget(label: 'Inventory ID', value: widget.inventory.id),
          ItemSectionWidget(
            label: '${widget.itemType} ID',
            value: widget.itemId,
          ),
          ItemSectionWidget(label: 'Item', value: widget.itemName),
          ItemSectionWidget(
            label: 'Factory',
            value: widget.inventory.warehouse.factory.name,
          ),
          ItemSectionWidget(
            label: 'Factory ID',
            value: widget.inventory.warehouse.factory.id,
          ),
          ItemSectionWidget(
            label: 'Warehouse',
            value: widget.inventory.warehouse.name,
          ),
          ItemSectionWidget(
            label: 'Warehouse ID',
            value: widget.inventory.warehouse.id,
          ),
          ItemSectionWidget(label: 'On hand', value: '${widget.onHand}'),
          ItemSectionWidget(
            label: 'Currently reserved',
            value: '${widget.reserved}',
          ),
          ItemSectionWidget(label: 'Available', value: '${widget.available}'),
        ],
      ),
    ),
  );

  Widget _twoFields(bool isSmall, Widget first, Widget second) => isSmall
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 14), second],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 16),
            Expanded(child: second),
          ],
        );

  Widget _quantityField() => TextFormFieldWidget(
    controller: _quantityController,
    labelText:
        '${_operation == 'SET' ? 'New on-hand quantity' : 'Quantity'} (${widget.inventory.hardware?.unit ?? widget.inventory.material?.unit})',
    hintText: 'Enter quantity',
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    isRequired: true,
    validator: (value) {
      final target = double.tryParse(value?.trim() ?? '');
      if (target == null ||
          !validStockQuantity(
            value ?? '',
            widget.inventory.hardware?.unit ??
                widget.inventory.material?.unit ??
                '',
            allowZero: true,
          )) {
        return 'Enter a valid on-hand quantity.';
      }
      if (_operation != 'SET') {
        return target <= 0 ||
                (_operation != 'PURCHASE_IN' && target > widget.available)
            ? 'Check available stock and quantity'
            : null;
      }
      if (target < widget.reserved) {
        return 'Quantity cannot be below reserved stock.';
      }
      return null;
    },
  );

  Widget _notesField() => TextFormFieldWidget(
    controller: _notesController,
    labelText: 'Adjustment note',
    hintText: 'Optional note',
    maxLines: 2,
  );
}

String _stockLabel(InventoryModel i, double q) =>
    '${q == q.truncateToDouble() ? q.toInt() : q} ${i.hardware?.unit ?? i.material?.unit ?? ''}';

String _stockWithOffcuts(InventoryModel line, double quantity, int pieces) {
  final stock = _stockLabel(line, quantity);
  if (pieces == 0) return stock;
  final label = pieces == 1 ? 'offcut' : 'offcuts';
  return '$stock • $pieces $label';
}

class InventoryDataSource extends DataTableSource {
  final InventoriesViewModel vm;
  final Function(InventoryModel inventory)? onView;
  final Function(InventoryModel inventory)? onEdit;
  final Function(InventoryModel inventory)? onPrint;

  final bool isSmallScreen;
  final BuildContext context;

  InventoryDataSource({
    required this.vm,
    this.onEdit,
    this.onView,
    this.onPrint,
    this.isSmallScreen = false,
    required this.context,
  });

  String _materialName(InventoryModel inventory) {
    if (inventory.material?.name != null) {
      return inventory.material!.name;
    }
    return inventory.hardware!.name;
  }

  String _materialType(InventoryModel inventory) {
    if (inventory.material?.name != null) {
      return 'Sheet';
    }
    return 'Hardware';
  }

  @override
  DataRow? getRow(int index) {
    if (index >= vm.inventories.length) return null;

    final inventory = vm.inventories[index];
    final warehouse = inventory.warehouse;

    return DataRow.byIndex(
      index: index,
      // color: WidgetStateProperty.all(AppColors.gray1),
      cells: [
        DataCell(TableValue(label: warehouse.factory.name)),
        DataCell(TableValue(label: warehouse.name)),
        DataCell(TableValue(label: _materialName(inventory))),
        DataCell(TableValue(label: _materialType(inventory))),
        if (!isSmallScreen)
          DataCell(TableValue(label: _stockLabel(inventory, inventory.onHand))),
        if (!isSmallScreen)
          DataCell(
            TableValue(
              label: _stockWithOffcuts(
                inventory,
                inventory.reserved,
                inventory.reservedOffcutCount,
              ),
            ),
          ),
        DataCell(
          TableValue(
            label:
                '${_stockWithOffcuts(inventory, inventory.available, inventory.offcutCount)}${inventory.lowStock ? ' • Low stock' : ''}',
          ),
        ),

        DataCell(
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.open_in_new_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: onView == null ? null : () => onView!(inventory),
              ),
              IconButton(
                icon: Icon(
                  Icons.edit,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed:
                    onEdit == null ||
                        (inventory.material != null &&
                            inventory.material?.unit != 'KG')
                    ? null
                    : () => onEdit!(inventory),
              ),
              IconButton(
                icon: Icon(
                  Icons.print,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: onPrint == null ? null : () => onPrint!(inventory),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void updateData(List<Map<String, dynamic>> newOrders) {
    //inventory.clear();
    //inventory.addAll(newOrders);
    notifyListeners(); // 🔥 refresh table
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => vm.inventories.length;

  @override
  int get selectedRowCount => 0;
}
