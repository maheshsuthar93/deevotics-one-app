import 'package:deevotics_one/core/util/sheet_stock_changes.dart';
import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/util/stock_quantity.dart';
import 'package:deevotics_one/features/materials/data/models/material_model.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';

import '../physical_sheets_view_model.dart';

Future<void> showQuickAddOffcuts(
  BuildContext context,
  PhysicalSheetsViewModel vm,
) async {
  var added = false;
  await showDialog<void>(
    context: context,
    builder: (_) => _QuickAddOffcutsDialog(vm, () => added = true),
  );
  if (!added) return;
  sheetStockRevision.value++;
  if (context.mounted) await vm.load(page: 1);
}

class _QuickAddOffcutsDialog extends StatefulWidget {
  const _QuickAddOffcutsDialog(this.vm, this.onAdded);
  final PhysicalSheetsViewModel vm;
  final VoidCallback onAdded;

  @override
  State<_QuickAddOffcutsDialog> createState() => _QuickAddOffcutsDialogState();
}

class _QuickAddOffcutsDialogState extends State<_QuickAddOffcutsDialog> {
  final form = GlobalKey<FormState>();
  final width = TextEditingController();
  final height = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final widthFocus = FocusNode();
  MaterialModel? material;
  String? warehouseId;
  String? error;
  int added = 0;
  bool saving = false;
  String reference = stockReference();

  @override
  void dispose() {
    width.dispose();
    height.dispose();
    quantity.dispose();
    widthFocus.dispose();
    super.dispose();
  }

  Future<void> save({required bool next}) async {
    if (saving || !form.currentState!.validate()) return;
    final count = int.parse(quantity.text.trim());
    FocusScope.of(context).unfocus();
    setState(() {
      saving = true;
      error = null;
    });
    final failure = await widget.vm.registerOffcuts({
      'materialId': material!.id,
      'warehouseId': warehouseId,
      'width': double.parse(width.text),
      'height': double.parse(height.text),
      'quantity': count,
      'referenceId': reference,
    });
    if (!mounted) return;
    setState(() {
      saving = false;
      error = failure;
    });
    if (failure != null) return;
    widget.onAdded();
    if (!next) {
      Navigator.pop(context);
      return;
    }
    added += count;
    reference = stockReference();
    width.clear();
    height.clear();
    quantity.text = '1';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widthFocus.requestFocus();
    });
  }

  Widget number(
    String label,
    TextEditingController controller, {
    FocusNode? focus,
    bool integer = false,
  }) => TextFormFieldWidget(
    labelText: label,
    isRequired: true,
    controller: controller,
    focusNode: focus,
    keyboardType: TextInputType.numberWithOptions(decimal: !integer),
    validator: (text) {
      final value = text?.trim() ?? '';
      if (integer) {
        final n = int.tryParse(value, radix: 10);
        return n == null || n < 1 || n > 1000 ? 'Enter 1–1000' : null;
      }
      final n = double.tryParse(value);
      return n == null || !n.isFinite || n <= 0 ? 'Must be positive' : null;
    },
  );

  @override
  Widget build(BuildContext context) {
    final selected = material;
    final materials = widget.vm.materials
        .where((m) => m.isActive && m.unit != 'KG' && (m.thickness ?? 0) > 0)
        .toList();
    final warehouses = widget.vm.warehouses
        .where((w) => w.status == WarehouseStatus.active)
        .toList();
    void close() {
      if (!saving) Navigator.pop(context);
    }

    return PopScope(
      canPop: !saving,
      child: Dialog(
        insetPadding: const EdgeInsets.all(12),
        backgroundColor: AppColors.surface,
        child: SizedBox(
          width: 550,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: AbsorbPointer(
              absorbing: saving,
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    DialogHeaderWidget(
                      title: 'Quick Add Offcuts',
                      onClose: close,
                    ),
                    AutoCompleteWidget(
                      labelText: 'Material',
                      hintText: 'Search by code or name',
                      options: materials,
                      displayStringForOption: (m) => '${m.code} · ${m.name}',
                      onChanged: (_) => setState(() => material = null),
                      onSelected: (m) => setState(() => material = m),
                      isRequired: true,
                      validator: (_) =>
                          material == null ? 'Select a material' : null,
                    ),
                    if (selected != null)
                      Text(
                        [
                              '${selected.thickness} mm thick',
                              selected.type,
                              selected.brand,
                              selected.color,
                              selected.finish,
                            ]
                            .whereType<String>()
                            .where((v) => v.isNotEmpty)
                            .join(' · '),
                      ),
                    AutoCompleteWidget(
                      labelText: 'Warehouse',
                      hintText: 'Select warehouse',
                      options: warehouses,
                      displayStringForOption: (w) => [
                        w.name,
                        if (w.factoryName.isNotEmpty) w.factoryName,
                      ].join(' · '),
                      onChanged: (_) => warehouseId = null,
                      onSelected: (w) => warehouseId = w.id,
                      isRequired: true,
                      validator: (_) =>
                          warehouseId == null ? 'Select a warehouse' : null,
                    ),
                    LayoutBuilder(
                      builder: (_, constraints) {
                        final fields = [
                          number('Width (mm)', width, focus: widthFocus),
                          number('Height (mm)', height),
                          number('Quantity', quantity, integer: true),
                        ];
                        if (constraints.maxWidth < 500 ||
                            MediaQuery.textScalerOf(context).scale(14) > 14) {
                          return Column(spacing: 12, children: fields);
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            for (final field in fields) Expanded(child: field),
                          ],
                        );
                      },
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text('Offcuts added this session · $added'),
                    ),
                    if (error != null)
                      Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          onPressed: saving ? null : close,
                          child: const Text('Cancel'),
                        ),
                        IntrinsicWidth(
                          child: ButtonWidget.secondary(
                            label: 'Save',
                            onPressed: saving ? null : () => save(next: false),
                          ),
                        ),
                        IntrinsicWidth(
                          child: ButtonWidget.primary(
                            label: saving ? 'Saving…' : 'Save & Add Next',
                            onPressed: saving ? null : () => save(next: true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
