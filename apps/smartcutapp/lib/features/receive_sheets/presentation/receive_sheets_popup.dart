import 'package:deevotics_one/core/util/stock_quantity.dart';

import 'dart:math' as math;

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/physical_sheets/physical_sheets_view_model.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';

Future<void> showReceiveSheetsPopup(
  BuildContext context,
  PhysicalSheetsViewModel viewModel,
) async {
  if (viewModel.materials.isEmpty || viewModel.warehouses.isEmpty) {
    await viewModel.load();
  }
  if (!context.mounted) return;
  final width = TextEditingController();
  final height = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final materials = viewModel.materials
      .where((m) => m.isActive && m.unit != 'KG' && (m.thickness ?? 0) > 0)
      .toList();
  final first = materials.firstOrNull;
  String? materialId = first?.id;
  var grain = first?.grainDirection ?? 'NONE';
  width.text = first?.defaultWidth?.toString() ?? '';
  height.text = first?.defaultHeight?.toString() ?? '';
  String? warehouseId = viewModel.warehouses.firstOrNull?.id;
  final form = GlobalKey<FormState>();
  final screenType = ResponsiveHelper.getScreenType(context);
  final isSmall = screenType != ScreenType.desktop;
  final saved = await PhysicalSheetFormPageRoute(
    (ctx) => StatefulBuilder(
      builder: (ctx, refresh) => Scaffold(
        backgroundColor: AppColors.transparent,
        body: Center(
          child: Container(
            width: isSmall ? double.maxFinite : AppSize.dialogWidth,
            height: _dialogHeight(ctx, screenType),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSize.borderRadius),
            ),
            child: Column(
              children: [
                DialogHeaderWidget(
                  title: 'Receive Full Sheets',
                  onClose: () => Navigator.of(ctx).pop(false),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Form(
                    key: form,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AutoCompleteWidget(
                                  labelText: 'Material',
                                  hintText: 'Select material',
                                  options: materials,
                                  displayStringForOption: (material) =>
                                      '${material.code} · ${material.name} (${material.thickness} mm)',
                                  initialValue: first == null
                                      ? null
                                      : '${first.code} · ${first.name} (${first.thickness} mm)',
                                  onSelected: (material) => refresh(() {
                                    materialId = material.id;
                                    width.text =
                                        material.defaultWidth?.toString() ?? '';
                                    height.text =
                                        material.defaultHeight?.toString() ??
                                        '';
                                    grain = material.grainDirection ?? 'NONE';
                                  }),
                                  onChanged: (_) =>
                                      refresh(() => materialId = null),
                                  isRequired: true,
                                  validator: (_) => materialId == null
                                      ? 'Select a material'
                                      : null,
                                  prefixIcon: const Icon(
                                    Icons.category_outlined,
                                    color: AppColors.textFieldIcon,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                AutoCompleteWidget(
                                  labelText: 'Warehouse',
                                  hintText: 'Select warehouse',
                                  options: viewModel.warehouses,
                                  displayStringForOption: (warehouse) =>
                                      warehouse.name,
                                  initialValue: viewModel.warehouses
                                      .where(
                                        (warehouse) =>
                                            warehouse.id == warehouseId,
                                      )
                                      .firstOrNull
                                      ?.name,
                                  onSelected: (warehouse) =>
                                      refresh(() => warehouseId = warehouse.id),
                                  onChanged: (_) =>
                                      refresh(() => warehouseId = null),
                                  isRequired: true,
                                  validator: (_) => warehouseId == null
                                      ? 'Select a warehouse'
                                      : null,
                                  prefixIcon: const Icon(
                                    Icons.warehouse_outlined,
                                    color: AppColors.textFieldIcon,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                AutoCompleteWidget<GrainDirection>(
                                  key: ValueKey(materialId),
                                  labelText: 'Grain direction',
                                  hintText: 'Select grain direction',
                                  isRequired: true,
                                  options: const [
                                    GrainDirection.none,
                                    GrainDirection.length,
                                    GrainDirection.width,
                                  ],
                                  displayStringForOption: (value) =>
                                      value.label,
                                  initialValue: GrainDirection.values
                                      .byName(grain.toLowerCase())
                                      .label,
                                  onSelected: (value) =>
                                      grain = value.name.toUpperCase(),
                                  validator: (text) =>
                                      text?.toUpperCase() == grain
                                      ? null
                                      : 'Select a grain direction',
                                ),
                                const SizedBox(height: 14),
                                if (isSmall) ...[
                                  _number(width, 'Width (mm)'),
                                  const SizedBox(height: 12),
                                  _number(height, 'Height (mm)'),
                                  const SizedBox(height: 12),
                                  _number(quantity, 'Quantity'),
                                ] else
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: _number(width, 'Width (mm)'),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _number(height, 'Height (mm)'),
                                      ),
                                    ],
                                  ),
                                if (!isSmall) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: _number(quantity, 'Quantity'),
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
                              onPressed: () => Navigator.pop(ctx, false),
                            ),
                            const SizedBox(width: 10),
                            ButtonWidget.primary(
                              label: 'Receive sheets',
                              onPressed: () {
                                if (form.currentState!.validate() &&
                                    materialId != null &&
                                    warehouseId != null) {
                                  Navigator.pop(ctx, true);
                                }
                              },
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
        ),
      ),
    ),
  ).push<bool>(context);
  if (saved == true && materialId != null && warehouseId != null) {
    final error = await viewModel.createFull({
      'materialId': materialId,
      'referenceId': stockReference(),
      'grainDirection': grain,
      'warehouseId': warehouseId,
      'width': double.parse(width.text),
      'height': double.parse(height.text),
      'quantity': int.parse(quantity.text),
    });
    if (context.mounted && error != null) {
      showApiErrorFeedback(error);
    }
  }
  width.dispose();
  height.dispose();
  quantity.dispose();
}

Widget _number(
  TextEditingController controller,
  String label,
) => TextFormFieldWidget(
  controller: controller,
  labelText: label,
  hintText: '0',
  keyboardType: TextInputType.numberWithOptions(decimal: label != 'Quantity'),
  isRequired: true,
  validator: (value) {
    if (label == 'Quantity' && ((int.tryParse(value ?? '') ?? 1001) > 1000)) {
      return 'Enter 1 to 1000 sheets';
    }
    final number = num.tryParse(value ?? '');
    return number == null || !number.isFinite || number <= 0
        ? 'Enter a value greater than zero.'
        : null;
  },
);

double _dialogHeight(BuildContext context, ScreenType screenType) {
  final size = MediaQuery.sizeOf(context);
  final available =
      (size.height - MediaQuery.viewInsetsOf(context).vertical - 32).clamp(
        320.0,
        size.height,
      );
  return math.min(
    ResponsiveHelper.determineDialogHeight(screenType),
    available,
  );
}
