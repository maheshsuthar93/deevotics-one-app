import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/branding_settings_view_model.dart';
import 'quotation_branding_fields.dart';

class BrandingSettings extends StatefulWidget {
  const BrandingSettings({super.key});
  @override
  State<BrandingSettings> createState() => _BrandingSettingsState();
}

class _BrandingSettingsState extends State<BrandingSettings> {
  final form = GlobalKey<FormState>();
  QuotationBrandingDraft? draft;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => sl<BrandingSettingsViewModel>()..load(),
    child: Consumer<BrandingSettingsViewModel>(
      builder: (context, vm, _) {
        if (vm.company != null) draft ??= QuotationBrandingDraft(vm.company);
        return BorderedPanel(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (vm.busy) const LinearProgressIndicator(),
                if (vm.error != null)
                  Text(
                    vm.error!,
                    style: AppTextStyle.bodySmall.copyWith(
                      color: AppColors.errorColor,
                    ),
                  ),
                if (draft != null) ...[
                  Form(
                    key: form,
                    child: AbsorbPointer(
                      absorbing: vm.busy,
                      child: QuotationBrandingFields(draft: draft!),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ButtonWidget.primary(
                      compact: true,
                      label: 'Save branding',
                      onPressed: vm.busy
                          ? null
                          : () async {
                              if (draft!.picking ||
                                  !form.currentState!.validate()) {
                                return;
                              }
                              final saved = await vm.save(draft!.toJson());
                              if (saved && mounted) {
                                showApiSuccessFeedback(
                                  'Quotation branding saved.',
                                );
                              }
                            },
                    ),
                  ),
                ] else if (!vm.busy)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: vm.load,
                      child: const Text('Retry branding'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
