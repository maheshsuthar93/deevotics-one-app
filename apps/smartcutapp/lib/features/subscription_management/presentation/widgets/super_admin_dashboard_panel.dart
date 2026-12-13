import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/subscription_management/data/models/subscription_dashboard_model.dart';
import 'package:deevotics_one/features/subscription_management/data/models/subscription_models.dart';
import 'package:deevotics_one/features/subscription_management/presentation/viewmodels/subscription_admin_view_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SuperAdminDashboardPanel extends StatefulWidget {
  const SuperAdminDashboardPanel({super.key});

  @override
  State<SuperAdminDashboardPanel> createState() =>
      _SuperAdminDashboardPanelState();
}

class _SuperAdminDashboardPanelState extends State<SuperAdminDashboardPanel> {
  late final SubscriptionAdminViewModel _viewModel =
      sl<SubscriptionAdminViewModel>()..addListener(_onChanged);

  @override
  void initState() {
    super.initState();
    _viewModel.loadDashboard();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = _viewModel.dashboard;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppBrand.product} • Super Admin Overview',
                      style: AppTextStyle.titleSmall.bold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Subscription health and revenue across all companies.',
                      style: AppTextStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Refresh dashboard',
                onPressed: _viewModel.isDashboardLoading
                    ? null
                    : _viewModel.loadDashboard,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (_viewModel.dashboardError != null) ...[
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceColor,
                borderRadius: BorderRadius.circular(AppSize.borderRadius),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _viewModel.dashboardError!,
                        style: const TextStyle(color: AppColors.errorColor),
                      ),
                    ),
                    TextButton(
                      onPressed: _viewModel.loadDashboard,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_viewModel.isDashboardLoading && dashboard == null) ...[
            const SizedBox(height: 48),
            const Center(child: CircularProgressIndicator()),
          ] else if (dashboard != null) ...[
            const SizedBox(height: 20),
            _metrics(dashboard),
            const SizedBox(height: 18),
            _financialOverview(dashboard),
            const SizedBox(height: 18),
            _recentSubscriptions(dashboard.subscriptions),
          ],
        ],
      ),
    );
  }

  Widget _metrics(SubscriptionDashboardModel dashboard) {
    final factoryCount = dashboard.licensedFactories.fold<int>(
      0,
      (sum, item) => sum + item.count,
    );
    final metrics = [
      _DashboardMetric(
        label: 'Subscribed Companies',
        value: dashboard.totalSubscribedCompanies,
        detail: 'Companies with a subscription record',
        icon: Icons.business_outlined,
        color: AppColors.primaryColor,
      ),
      _DashboardMetric(
        label: 'Active Subscriptions',
        value: dashboard.activeSubscriptions,
        detail: 'Currently active paid subscriptions',
        icon: Icons.verified_outlined,
        color: AppColors.successColor,
      ),
      _DashboardMetric(
        label: 'Trial Subscriptions',
        value: dashboard.counts['TRIAL'] ?? 0,
        detail: 'Companies currently on trial',
        icon: Icons.hourglass_bottom_outlined,
        color: AppColors.infoColor,
      ),
      _DashboardMetric(
        label: 'Past Due',
        value: dashboard.counts['PAST_DUE'] ?? 0,
        detail: 'Subscriptions needing follow-up',
        icon: Icons.warning_amber_outlined,
        color: AppColors.warningColor,
      ),
      _DashboardMetric(
        label: 'Expiring Soon',
        value: dashboard.expiringSubscriptions,
        detail: 'Ending within the next 30 days',
        icon: Icons.event_busy_outlined,
        color: AppColors.warningColor,
      ),
      _DashboardMetric(
        label: 'Licensed Factories',
        value: factoryCount,
        detail: 'Across current paid subscriptions',
        icon: Icons.factory_outlined,
        color: AppColors.infoColor,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1400
            ? 6
            : constraints.maxWidth >= 1150
            ? 5
            : constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 760
            ? 3
            : constraints.maxWidth >= 420
            ? 2
            : 1;
        const spacing = 8.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: cardWidth,
                child: _metricCard(metric, compact: columns >= 4),
              ),
          ],
        );
      },
    );
  }

  Widget _metricCard(_DashboardMetric metric, {required bool compact}) =>
      Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(AppSize.borderRadius),
          border: Border.all(color: metric.color.withValues(alpha: .14)),
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? 11 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 32 : 36,
                    height: compact ? 32 : 36,
                    decoration: BoxDecoration(
                      color: metric.color.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      metric.icon,
                      color: metric.color,
                      size: compact ? 18 : 20,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    NumberFormat('#,##0').format(metric.value),
                    style: AppTextStyle.titleSmall.bold.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 8 : 12),
              Text(
                metric.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.labelMedium.semiBold.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                metric.detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.labelSmall.regular.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _financialOverview(SubscriptionDashboardModel dashboard) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final twoColumns = constraints.maxWidth >= 760;
          final cardWidth = twoColumns
              ? (constraints.maxWidth - 12) / 2
              : constraints.maxWidth;
          final cards = [
            _moneyCard('Monthly recurring revenue', dashboard.mrr),
            _moneyCard('Annual recurring revenue', dashboard.arr),
            _moneyCard('Outstanding invoices', dashboard.outstandingInvoices),
            _moneyCard('Verified payments', dashboard.verifiedPayments),
          ];
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: cards
                .map((card) => SizedBox(width: cardWidth, child: card))
                .toList(),
          );
        },
      );

  Widget _moneyCard(String title, List<SubscriptionCurrencyAmount> amounts) =>
      Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(AppSize.borderRadius),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyle.labelSmall.regular),
              const SizedBox(height: 8),
              if (amounts.isEmpty)
                Text('—', style: AppTextStyle.titleMedium.semiBold)
              else
                ...amounts.map(
                  (amount) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${amount.currency} ${_formatAmount(amount.amount)}',
                      style: AppTextStyle.titleSmall.semiBold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _recentSubscriptions(List<CompanySubscriptionModel> subscriptions) =>
      Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(AppSize.borderRadius),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Recent subscriptions',
                      style: AppTextStyle.titleSmall.semiBold,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        const CompanySubscriptionsPageRoute().go(context),
                    child: const Text('View all'),
                  ),
                ],
              ),
              if (subscriptions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('No subscriptions have been created yet.'),
                  ),
                )
              else
                ...subscriptions.map(_subscriptionRow),
            ],
          ),
        ),
      );

  Widget _subscriptionRow(CompanySubscriptionModel subscription) {
    final companyName = subscription.company is Map
        ? (subscription.company as Map)['name']?.toString() ?? 'Company'
        : 'Company';
    final color = switch (subscription.status) {
      SubscriptionStatus.active ||
      SubscriptionStatus.trial => AppColors.successColor,
      SubscriptionStatus.pending ||
      SubscriptionStatus.pastDue => AppColors.warningColor,
      SubscriptionStatus.cancelled ||
      SubscriptionStatus.expired ||
      SubscriptionStatus.suspended => AppColors.errorColor,
    };

    final companyDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(companyName, style: AppTextStyle.bodySmall.semiBold),
        Text(
          subscription.planNameSnapshot,
          style: AppTextStyle.labelSmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    final statusBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSize.borderRadius),
      ),
      child: Text(
        subscription.status.label,
        style: AppTextStyle.labelSmall.semiBold.copyWith(color: color),
      ),
    );
    final amount = Text(
      '${subscription.currency} ${_formatAmount(subscription.totalAmountSnapshot)}',
      style: AppTextStyle.bodySmall.semiBold,
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.dividerColor)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 620
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: companyDetails),
                      statusBadge,
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: amount),
                ],
              )
            : Row(
                children: [
                  Expanded(flex: 3, child: companyDetails),
                  statusBadge,
                  const SizedBox(width: 16),
                  amount,
                ],
              ),
      ),
    );
  }

  String _formatAmount(String value) {
    final amount = num.tryParse(value);
    if (amount == null) return value;
    return NumberFormat('#,##,##0.00', 'en_IN').format(amount);
  }
}

class _DashboardMetric {
  const _DashboardMetric({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final String detail;
  final IconData icon;
  final Color color;
}
