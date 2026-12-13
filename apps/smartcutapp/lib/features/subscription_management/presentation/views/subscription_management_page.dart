import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';

import '../widgets/admin_subscription_panel.dart';
import '../widgets/company_subscription_panel.dart';

enum SubscriptionManagementSection { plans, companySubscriptions }

class SubscriptionManagementPage extends BaseStatefulScreen {
  const SubscriptionManagementPage({
    super.key,
    this.section = SubscriptionManagementSection.plans,
    this.companyPortal = false,
  });

  final SubscriptionManagementSection section;
  final bool companyPortal;

  @override
  BaseState<SubscriptionManagementPage> createState() =>
      _SubscriptionManagementPageState();
}

class _SubscriptionManagementPageState
    extends BaseState<SubscriptionManagementPage> {
  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) {
    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: widget.companyPortal
          ? const SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CompanySubscriptionPanel(),
              ),
            )
          : SingleChildScrollView(
              child: AdminSubscriptionPanel(
                section: widget.section == SubscriptionManagementSection.plans
                    ? AdminSubscriptionPanelSection.plans
                    : AdminSubscriptionPanelSection.companySubscriptions,
              ),
            ),
    );
  }
}
