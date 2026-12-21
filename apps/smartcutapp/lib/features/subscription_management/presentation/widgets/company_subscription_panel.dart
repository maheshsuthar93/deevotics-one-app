import 'plan_terms.dart';

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/subscription_management/data/models/subscription_models.dart';
import 'package:deevotics_one/features/subscription_management/presentation/viewmodels/subscription_view_model.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'subscription_dialog.dart';

class CompanySubscriptionPanel extends StatefulWidget {
  const CompanySubscriptionPanel({super.key});

  @override
  State<CompanySubscriptionPanel> createState() =>
      _CompanySubscriptionPanelState();
}

class _CompanySubscriptionPanelState extends State<CompanySubscriptionPanel> {
  late final SubscriptionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = sl<SubscriptionViewModel>()..addListener(_onChanged);
    _viewModel.load();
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
    if (_viewModel.isLoading && _viewModel.summary == null) {
      return const BorderedPanel(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final summary = _viewModel.summary;
    if (summary == null) {
      return BorderedPanel(
        color: AppColors.surfaceColor,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: AppColors.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _viewModel.error ??
                      'Subscription information is unavailable.',
                  style: AppTextStyle.bodyMedium,
                ),
              ),
              IconButton(
                tooltip: 'Retry',
                onPressed: _viewModel.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
      );
    }

    final subscription = summary.subscription;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (subscription == null)
          const EmptyStateWidget(
            title: 'No subscription yet',
            description:
                'Contact your Super Admin to start a trial or assign a plan.',
            icon: Icons.receipt_long_outlined,
          )
        else ...[
          _subscriptionCard(summary, subscription),
          _subscriptionInvoices(subscription),
          _availablePlans(summary.plans),
          _paymentHistory(summary.paymentHistory),
        ],
      ],
    );
  }

  Widget _subscriptionCard(
    SubscriptionSummaryModel summary,
    CompanySubscriptionModel subscription,
  ) {
    final statusColor = switch (subscription.status) {
      SubscriptionStatus.active ||
      SubscriptionStatus.trial => AppColors.completedColor,
      SubscriptionStatus.pending ||
      SubscriptionStatus.pastDue => AppColors.warningColor,
      SubscriptionStatus.suspended ||
      SubscriptionStatus.expired ||
      SubscriptionStatus.cancelled => AppColors.rejectedColor,
    };
    final expiry = subscription.status == SubscriptionStatus.trial
        ? subscription.trialEndAt
        : subscription.status == SubscriptionStatus.pastDue
        ? subscription.gracePeriodEndAt
        : subscription.endDate;

    return BorderedPanel(
      color: AppColors.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppSize.borderRadius),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_outlined,
                    color: AppColors.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscription.planNameSnapshot,
                        style: AppTextStyle.titleMedium.semiBold,
                      ),
                      Text(
                        'Current subscription plan',
                        style: AppTextStyle.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSize.borderRadius),
                  ),
                  child: Text(
                    subscription.status.label,
                    style: AppTextStyle.labelSmall.semiBold.copyWith(
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 28,
              runSpacing: 14,
              children: [
                _detail(
                  'Billing cycle',
                  subscription.billingCycle.name.toUpperCase(),
                ),
                if (subscription.licensedFactoryCount > 0)
                  _detail(
                    'Licensed factories',
                    '${subscription.licensedFactoryCount} (${summary.activeFactoryCount} active)',
                  ),
                _detail(
                  subscription.licensedFactoryCount == 0
                      ? 'Company price'
                      : 'Price per factory',
                  '${subscription.currency} ${_formatAmount(subscription.unitPriceSnapshot)} / ${subscription.billingCycle.name.toLowerCase()}',
                ),
                _detail(
                  'Recurring pre-tax amount',
                  '${subscription.currency} ${_formatAmount(subscription.totalAmountSnapshot)}',
                ),
                if (expiry != null)
                  _detail(
                    subscription.status == SubscriptionStatus.pastDue
                        ? 'Grace ends'
                        : 'Expires',
                    _formatDate(expiry),
                  ),
                if (summary.remainingDays != null)
                  _detail('Days remaining', '${summary.remainingDays}'),
                if (summary.latestPayment != null)
                  _detail(
                    'Latest payment',
                    summary.latestPayment!.status.label,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _subscriptionInvoices(CompanySubscriptionModel subscription) {
    final invoices = subscription.invoices
        .whereType<Map>()
        .map((invoice) => Map<String, dynamic>.from(invoice))
        .toList();
    if (invoices.isEmpty) {
      return const InfoCardWidget(
        title: 'No payment quotation available',
        subtitle: 'A Super Admin must prepare a subscription or renewal quotation before payment can be submitted.',
        icon: Icons.request_quote_outlined,
      );
    }

    return BorderedPanel(
      color: AppColors.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              'Subscription quotations',
              style: AppTextStyle.titleSmall.semiBold,
            ),
            Text(
              'Review a quote and submit payment details for verification.',
              style: AppTextStyle.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            ...invoices.map((invoice) => _invoiceTile(subscription, invoice)),
          ],
        ),
      ),
    );
  }

  Widget _invoiceTile(
    CompanySubscriptionModel subscription,
    Map<String, dynamic> invoice,
  ) {
    final payments = (invoice['payments'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    final hasPendingPayment = payments.any(
      (payment) =>
          ['PENDING', 'PROCESSING'].contains(payment['status']?.toString()),
    );
    final quoteExpiry = DateTime.tryParse(
      invoice['quoteExpiresAt']?.toString() ?? '',
    );
    final expired = quoteExpiry != null && !quoteExpiry.isAfter(DateTime.now());
    final isPending = invoice['status']?.toString() == 'PENDING';
    final amount = invoice['totalAmount']?.toString() ?? '0.00';
    final currency = invoice['currency']?.toString() ?? subscription.currency;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.dividerColor)),
      ),
      child: Wrap(
        spacing: 20,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 190,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice['quoteNumber']?.toString() ?? 'Subscription quote',
                  style: AppTextStyle.bodySmall.semiBold,
                ),
                Text(
                  '${invoice['type'] ?? 'ACTIVATION'} • ${invoice['pricingType'] ?? 'STANDARD'}',
                  style: AppTextStyle.labelSmall,
                ),
              ],
            ),
          ),
          Text(
            '$currency ${_formatAmount(amount)}',
            style: AppTextStyle.bodySmall.semiBold,
          ),
          if (quoteExpiry != null)
            Text(
              'Expires ${_formatDate(quoteExpiry)}',
              style: AppTextStyle.labelSmall,
            ),
          if (hasPendingPayment)
            const Text('Payment submitted • awaiting verification')
          else if (isPending && !expired)
            OutlinedButton.icon(
              onPressed: _viewModel.isSubmitting
                  ? null
                  : () => _showInvoicePaymentDialog(subscription, invoice),
              icon: const Icon(Icons.payments_outlined, size: 18),
              label: const Text('Submit payment'),
            )
          else
            Text(
              expired
                  ? 'Quote expired'
                  : (invoice['status']?.toString() ?? '—'),
            ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) => SizedBox(
    width: 220,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(AppSize.borderRadius),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyle.bodySmall.semiBold,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ),
  );

  Widget _availablePlans(List<SubscriptionPlanModel> plans) {
    return BorderedPanel(
      color: AppColors.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text('Available plans', style: AppTextStyle.titleSmall.semiBold),
            Text(
              'Compare company and factory rates.',
              style: AppTextStyle.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (plans.isEmpty)
              Text(
                'No plans are currently available.',
                style: AppTextStyle.bodySmall,
              )
            else
              ...plans.map(
                (plan) => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.circular(AppSize.borderRadius),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      SizedBox(
                        width: 180,
                        child: Text(
                          plan.name,
                          style: AppTextStyle.bodySmall.semiBold,
                        ),
                      ),
                      Text(
                        '${plan.rate(true)} / month',
                        style: AppTextStyle.bodySmall,
                      ),
                      Text(
                        '${plan.rate(false)} / year',
                        style: AppTextStyle.bodySmall,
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

  Widget _paymentHistory(List<SubscriptionPaymentModel> payments) {
    if (payments.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text('Payment history', style: AppTextStyle.titleSmall.semiBold),
          EmptyStateWidget(
            title: 'No payment records yet',
            description: 'Submitted subscription payments will appear here.',
            icon: Icons.receipt_long_outlined,
          ),
        ],
      );
    }

    return BorderedPanel(
      color: AppColors.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text('Payment history', style: AppTextStyle.titleSmall.semiBold),
            ...payments.map(
              (payment) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(
                  '${payment.currency} ${_formatAmount(payment.amount)} • ${payment.status.label}',
                  style: AppTextStyle.bodySmall.semiBold,
                ),
                subtitle: Text(
                  '${payment.paymentMethod.label} • ${_formatDate(payment.paymentDate ?? payment.submittedAt)}',
                  style: AppTextStyle.labelSmall,
                ),
                trailing: payment.transactionReference == null
                    ? null
                    : Text(
                        payment.transactionReference!,
                        style: AppTextStyle.labelSmall,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showInvoicePaymentDialog(
    CompanySubscriptionModel subscription,
    Map<String, dynamic> invoice,
  ) async {
    final formKey = GlobalKey<FormState>();
    final referenceController = TextEditingController();
    final receiptController = TextEditingController();
    final notesController = TextEditingController();
    var paymentMethod = PaymentMethod.upi;
    var submittedSuccessfully = false;
    final idempotencyKey = 'manual-${DateTime.now().microsecondsSinceEpoch}';

    await _pushSubscriptionDialog<bool>(
      context,
      (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => SubscriptionDialog(
          title: 'Submit payment for quotation',
          onClose: () => router.pop(false),
          content: SizedBox(
            width: double.infinity,
            child: Form(
              key: formKey,
              child: SubscriptionFieldGrid(
                fullWidthIndexes: const {0},
                children: [
                  Text(
                    'Quote ${invoice['quoteNumber'] ?? ''}: ${invoice['currency'] ?? subscription.currency} ${_formatAmount(invoice['totalAmount']?.toString() ?? '0.00')}. The amount and currency are fixed by this quotation. A Super Admin will verify your payment.',
                    style: AppTextStyle.bodySmall,
                  ),
                  _paymentMethodPicker(
                    paymentMethod,
                    (value) => setDialogState(() => paymentMethod = value),
                  ),
                  TextFormFieldWidget(
                    labelText: 'Transaction reference (optional)',
                    controller: referenceController,
                  ),
                  TextFormFieldWidget(
                    labelText: 'Receipt URL (optional)',
                    controller: receiptController,
                  ),
                  TextFormFieldWidget(
                    labelText: 'Notes (optional)',
                    controller: notesController,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ButtonWidget.secondary(
              onPressed: () => router.pop(false),
              label: 'Cancel',
            ),
            ButtonWidget.primary(
              onPressed: _viewModel.isSubmitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      final ok = await _viewModel.submitPayment(
                        invoiceId: invoice['id'].toString(),
                        data: {
                          'paymentMethod': paymentMethod.apiValue,
                          if (referenceController.text.trim().isNotEmpty)
                            'transactionReference': referenceController.text
                                .trim(),
                          if (receiptController.text.trim().isNotEmpty)
                            'receiptUrl': receiptController.text.trim(),
                          if (notesController.text.trim().isNotEmpty)
                            'notes': notesController.text.trim(),
                          'idempotencyKey': idempotencyKey,
                        },
                      );
                      if (!dialogContext.mounted) return;
                      if (ok) {
                        submittedSuccessfully = true;
                        router.pop(true);
                      } else {
                        showApiErrorFeedback(
                          _viewModel.error ??
                              'Payment request could not be submitted.',
                        );
                      }
                    },
              label: _viewModel.isSubmitting
                  ? 'Submitting...'
                  : 'Submit payment',
            ),
          ],
        ),
      ),
      controllers: [referenceController, receiptController, notesController],
    );
    if (submittedSuccessfully && mounted) {
      showApiSuccessFeedback('Payment submitted for verification.');
    }
  }

  Widget _paymentMethodPicker(
    PaymentMethod value,
    ValueChanged<PaymentMethod> onChanged,
  ) {
    return AutoCompleteWidget<PaymentMethod>(
      labelText: 'Payment method',
      hintText: 'Select payment method',
      options: PaymentMethod.values,
      displayStringForOption: (method) => method.label,
      initialValue: value.label,
      prefixIcon: const Icon(Icons.payment_outlined),
      onSelected: onChanged,
    );
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '—';
    final date = value.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatAmount(String value) {
    final amount = num.tryParse(value);
    if (amount == null) return value;
    return NumberFormat('#,##,##0.00', 'en_IN').format(amount);
  }
}

Future<T?> _pushSubscriptionDialog<T>(
  BuildContext context,
  WidgetBuilder builder, {
  List<TextEditingController> controllers = const [],
}) async {
  final requestId = SubscriptionModalRequest.register(builder, controllers);
  try {
    return await SubscriptionModalRoute(requestId: requestId).push<T>(context);
  } catch (_) {
    SubscriptionModalRequest.release(requestId);
    rethrow;
  }
}
