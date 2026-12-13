import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:deevotics_one/shared/shared.dart' hide CompanyModel;
import 'package:flutter/material.dart';

import '../../domain/usecases/get_company.dart';

class PlatformCompanyDetailsPage extends BaseStatefulScreen {
  const PlatformCompanyDetailsPage({super.key, required this.companyId});
  final String companyId;

  @override
  BaseState<PlatformCompanyDetailsPage> createState() =>
      _PlatformCompanyDetailsPageState();
}

class _PlatformCompanyDetailsPageState
    extends BaseState<PlatformCompanyDetailsPage> {
  late var _company = sl<GetCompany>()(widget.companyId);

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) =>
      FutureBuilder(
        future: _company,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return snapshot.data?.match(
                (failure) => _retry(failure.message),
                (company) => _details(company, screenType),
              ) ??
              _retry('Unable to load company details.');
        },
      );

  Widget _retry(String message) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        TextButton(
          onPressed: () =>
              setState(() => _company = sl<GetCompany>()(widget.companyId)),
          child: const Text('Retry'),
        ),
      ],
    ),
  );

  Widget _panel(String title, List<Widget> children) => BorderedPanel(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.labelLarge
                .responsive(context)
                .bold
                .copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );

  Widget _detail(String label, String? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: ItemSectionWidget(
      label: label,
      value: value?.trim().isNotEmpty == true ? value!.trim() : '—',
      maxLines: 3,
    ),
  );

  Widget _details(CompanyModel company, ScreenType screenType) {
    final panels = [
      _panel('Company Information', [
        _detail('Name', company.name),
        _detail('Service type', company.serviceType),
        _detail('Company ID', company.id),
      ]),
      _panel('Owner Details', [
        _detail('Name', company.ownerName),
        _detail('Phone', company.ownerPhone),
        _detail('Email', company.ownerEmail),
      ]),
      _panel('Activity', [
        _detail('Status', company.isActive ? 'Active' : 'Inactive'),
        _detail('Created', company.createdAt.toDdMMMyyyy()),
        _detail('Last updated', company.updatedAt?.toDdMMMyyyy()),
      ]),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (screenType == ScreenType.desktop)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [for (final panel in panels) Expanded(child: panel)],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: panels,
            ),
          const SizedBox(height: 20),
          BorderedPanel(
            margin: EdgeInsets.zero,
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.people_outline),
                    title: const Text('Manage users'),
                    subtitle: const Text(
                      'Manage company admins, roles and account status.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        PlatformUsersRoute(companyId: company.id).go(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.factory_outlined),
                    title: const Text('View factories'),
                    subtitle: const Text(
                      'View factory locations and active status.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        PlatformFactoriesRoute(companyId: company.id)
                            .go(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
