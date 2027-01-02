import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';

import '../../data/models/material_model.dart';
import 'material_display.dart';

class MaterialDetailsDialog extends StatelessWidget {
  const MaterialDetailsDialog({
    super.key,
    required this.material,
    required this.canEdit,
  });

  final MaterialModel material;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final m = material;
    final appearance = m.appearance;
    String date(DateTime value) =>
        MaterialLocalizations.of(context).formatMediumDate(value.toLocal());
    void close() => Navigator.pop(context, false);
    return Dialog(
      insetPadding: ResponsiveHelper.dialogInsets(
        context,
        fallback: const EdgeInsets.all(16),
      ),
      backgroundColor: AppColors.surfaceColor,
      child: SizedBox(
        width: 560,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DialogHeaderWidget(title: 'Material details', onClose: close),
              Flexible(
                child: SingleChildScrollView(
                  child: SelectionArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BorderedPanel(
                          margin: const EdgeInsets.only(top: 4, bottom: 16),
                          color: AppColors.surfaceLight,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.name,
                                  style: AppTextStyle.bodyMedium.bold,
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 6,
                                  children: [
                                    Text(
                                      m.code,
                                      style: AppTextStyle.bodyXSmall.medium,
                                    ),
                                    Text(
                                      m.statusLabel,
                                      style: AppTextStyle.bodyXSmall.bold
                                          .copyWith(
                                            color: AppColors.statusColor(
                                              m.statusLabel.toLowerCase(),
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        _fields({
                          'Material type': m.typeLabel,
                          'Thickness': m.thicknessLabel,
                          'Brand': appearance.brand,
                          'Design code': m.designCode,
                          'Color': appearance.color,
                          'Finish': appearance.finish,
                        }),
                        const Divider(height: 28),
                        _fields({
                          'Default sheet size (W × H)': m.sizeLabel,
                          'Grain direction': m.grainLabel,
                          'Unit': m.unitLabel,
                        }),
                        const SizedBox(height: 14),
                        _field('Specification', m.specification),
                        if (m.createdAt != null || m.updatedAt != null) ...[
                          const Divider(height: 28),
                          _fields({
                            if (m.createdAt != null)
                              'Created': date(m.createdAt!),
                            if (m.updatedAt != null)
                              'Last updated': date(m.updatedAt!),
                          }),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(onPressed: close, child: const Text('Close')),
                  if (canEdit)
                    IntrinsicWidth(
                      child: ButtonWidget.primary(
                        label: 'Edit material',
                        icon: Icons.edit_outlined,
                        iconPosition: IconPosition.left,
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fields(Map<String, String?> values) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final single =
          width < 340 || MediaQuery.textScalerOf(context).scale(14) > 20;
      return Wrap(
        spacing: 16,
        runSpacing: 14,
        children: [
          for (final entry in values.entries)
            SizedBox(
              width: single ? width : (width - 16) / 2,
              child: _field(entry.key, entry.value),
            ),
        ],
      );
    },
  );

  Widget _field(String label, String? value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTextStyle.bodyXSmall.regular.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        value == null || value.trim().isEmpty ? '—' : value,
        style: AppTextStyle.bodySmall.medium,
      ),
    ],
  );
}
