import 'plan_terms.dart';

import 'dart:convert';

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/subscription_management/data/models/subscription_models.dart';
import 'package:deevotics_one/features/subscription_management/presentation/viewmodels/subscription_admin_view_model.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'subscription_dialog.dart';

const _defaultSubscriptionFeatures = <String, bool>{
  'quotations': true,
  'orders': true,
  'customers': true,
  'projects': true,
  'shipments': true,
  'inventory': true,
  'warehouses': true,
  'factories': true,
  'production': true,
};

enum AdminSubscriptionPanelSection { plans, companySubscriptions }

bool _canCreateRenewal(SubscriptionStatus status) => const {
  SubscriptionStatus.trial,
  SubscriptionStatus.active,
  SubscriptionStatus.pastDue,
  SubscriptionStatus.expired,
  SubscriptionStatus.cancelled,
}.contains(status);

String _formatSubscriptionAmount(String value) {
  final amount = num.tryParse(value);
  if (amount == null) return value;
  return NumberFormat('#,##,##0.00', 'en_IN').format(amount);
}

class AdminSubscriptionPanel extends StatefulWidget {
  const AdminSubscriptionPanel({super.key, required this.section});

  final AdminSubscriptionPanelSection section;

  @override
  State<AdminSubscriptionPanel> createState() => _AdminSubscriptionPanelState();
}

class _AdminSubscriptionPanelState extends State<AdminSubscriptionPanel> {
  late final SubscriptionAdminViewModel _viewModel;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'All Status';

  List<SubscriptionPlanModel> get _plans => _viewModel.plans;
  List<CompanySubscriptionModel> get _subscriptions => _viewModel.subscriptions;
  bool get _loading => _viewModel.isLoading;
  String? get _error => _viewModel.error;

  List<SubscriptionPlanModel> get _filteredPlans => _plans.where((plan) {
    final matchesText =
        _searchQuery.isEmpty ||
        [
          plan.name,
          plan.code,
          plan.description ?? '',
        ].any((value) => value.toLowerCase().contains(_searchQuery));
    final matchesStatus =
        _statusFilter == 'All Status' ||
        (_statusFilter == 'Active' && plan.isActive) ||
        (_statusFilter == 'Inactive' && !plan.isActive);
    return matchesText && matchesStatus;
  }).toList();

  List<CompanySubscriptionModel> get _filteredSubscriptions =>
      _subscriptions.where((subscription) {
        final company = subscription.company is Map
            ? (subscription.company as Map)['name']?.toString() ?? ''
            : '';
        final matchesText =
            _searchQuery.isEmpty ||
            [
              company,
              subscription.planNameSnapshot,
              subscription.status.label,
              subscription.totalAmountSnapshot,
            ].any((value) => value.toLowerCase().contains(_searchQuery));
        final matchesStatus =
            _statusFilter == 'All Status' ||
            subscription.status.label.toLowerCase() ==
                _statusFilter.toLowerCase();
        return matchesText && matchesStatus;
      }).toList();

  @override
  void initState() {
    super.initState();
    _viewModel = sl<SubscriptionAdminViewModel>();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) setState(() {});
    await _viewModel.load(
      includePlans: widget.section == AdminSubscriptionPanelSection.plans,
      includeSubscriptions:
          widget.section == AdminSubscriptionPanelSection.companySubscriptions,
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null)
            BorderedPanel(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: Text(_error!)),
                    IconButton(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ),
            ),
          if (widget.section == AdminSubscriptionPanelSection.plans)
            _plansList()
          else
            _subscriptionsList(),
        ],
      ),
    );
  }

  Widget _plansList() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RecordListToolbar(
        title: 'Subscription Plans',
        subtitle: 'Manage plan pricing and included features.',
        description: 'Quotation is billed per company. Manufacturing plans are billed per factory.',
        action: ButtonWidget.primary(
          onPressed: _loading ? null : () => _editPlan(),
          label: 'Create Plan',
          icon: Icons.add,
          iconPosition: IconPosition.left,
        ),
        searchController: _searchController,
        searchHint: 'Search by plan name, code or description...',
        onSearchChanged: (value) =>
            setState(() => _searchQuery = value.trim().toLowerCase()),
        statusOptions: const ['All Status', 'Active', 'Inactive'],
        selectedStatus: _statusFilter,
        onStatusChanged: (value) => setState(() => _statusFilter = value),
        onClear: _clearFilters,
      ),
      const SizedBox(height: 16),
      _plansTable(),
    ],
  );

  Widget _plansTable() {
    if (_loading && _plans.isEmpty) return const LinearProgressIndicator();
    final source = SubscriptionPlansDataSource(
      plans: _filteredPlans,
      onEdit: (plan) => _editPlan(plan),
      onChangeStatus: _changePlanStatus,
    );
    final table = DataTableWidget(
      rowsPerPage: 8,
      showEmptyRows: false,
      sortAscending: true,
      emptyState: EmptyStateWidget(
        title: _plans.isEmpty
            ? 'No subscription plans yet'
            : 'No matching plans',
        description: _plans.isEmpty
            ? 'Create a plan to define its price and included features.'
            : 'Try changing your search or filters.',
      ),
      columns: const [
        DataColumn(label: TableHeader(label: 'PLAN')),
        DataColumn(label: TableHeader(label: 'MONTHLY RATE')),
        DataColumn(label: TableHeader(label: 'YEARLY RATE')),
        DataColumn(label: TableHeader(label: 'FEATURES')),
        DataColumn(label: TableHeader(label: 'STATUS')),
        DataColumn(label: TableHeader(label: 'ACTIONS')),
      ],
      dataSource: source,
    );
    return SizedBox(width: double.maxFinite, child: table);
  }

  Widget _subscriptionsList() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RecordListToolbar(
        title: 'Company Subscriptions',
        subtitle: 'Review subscription status and payments by company.',
        description: 'Manage plan renewals and licensed factory counts.',
        action: ButtonWidget.primary(
          onPressed: _loading ? null : _newSubscription,
          label: 'Create Subscription',
          icon: Icons.add,
          iconPosition: IconPosition.left,
        ),
        searchController: _searchController,
        searchHint: 'Search by company, plan, status or amount...',
        onSearchChanged: (value) =>
            setState(() => _searchQuery = value.trim().toLowerCase()),
        statusOptions: [
          'All Status',
          ...SubscriptionStatus.values.map((status) => status.label),
        ],
        selectedStatus: _statusFilter,
        onStatusChanged: (value) => setState(() => _statusFilter = value),
        onClear: _clearFilters,
      ),
      const SizedBox(height: 16),
      _subscriptionsTable(),
    ],
  );

  Widget _subscriptionsTable() {
    if (_loading && _subscriptions.isEmpty) {
      return const LinearProgressIndicator();
    }
    final source = CompanySubscriptionsDataSource(
      subscriptions: _filteredSubscriptions,
      onPayments: (subscription) => _showPayments(subscription),
      onRenew: (subscription) => _renew(subscription),
      onChangePlan: (subscription) => _changePlan(subscription),
      onChangeFactories: (subscription) => _changeFactoryQuantity(subscription),
      onSuspend: (subscription) => _runAction(
        () => _viewModel.suspend(subscription.id),
        'Subscription suspended.',
      ),
      onReactivate: (subscription) => _runAction(
        () => _viewModel.reactivate(subscription.id),
        'Subscription reactivated.',
      ),
    );
    final table = DataTableWidget(
      rowsPerPage: 8,
      showEmptyRows: false,
      sortAscending: true,
      emptyState: EmptyStateWidget(
        title: _subscriptions.isEmpty
            ? 'No company subscriptions yet'
            : 'No matching subscriptions',
        description: _subscriptions.isEmpty
            ? 'Create a trial or paid subscription for a company.'
            : 'Try changing your search or status filter.',
      ),
      columns: const [
        DataColumn(label: TableHeader(label: 'COMPANY')),
        DataColumn(label: TableHeader(label: 'PLAN')),
        DataColumn(label: TableHeader(label: 'STATUS')),
        DataColumn(label: TableHeader(label: 'BILLING')),
        DataColumn(label: TableHeader(label: 'FACTORIES')),
        DataColumn(label: TableHeader(label: 'AMOUNT')),
        DataColumn(label: TableHeader(label: 'PERIOD END')),
        DataColumn(label: TableHeader(label: 'ACTIONS')),
      ],
      dataSource: source,
    );
    return SizedBox(width: double.maxFinite, child: table);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = 'All Status';
    });
  }

  Future<void> _editPlan([SubscriptionPlanModel? plan]) async {
    final key = GlobalKey<FormState>();
    final name = TextEditingController(text: plan?.name ?? '');
    final code = TextEditingController(text: plan?.code ?? '');
    final description = TextEditingController(text: plan?.description ?? '');
    final monthly = TextEditingController(
      text: plan?.monthlyPricePerFactory ?? '',
    );
    final yearly = TextEditingController(
      text: plan?.yearlyPricePerFactory ?? '',
    );
    final currency = TextEditingController(text: plan?.currency ?? 'INR');
    final features = TextEditingController(
      text: plan?.features == null
          ? jsonEncode(_defaultSubscriptionFeatures)
          : jsonEncode(plan!.features),
    );
    final sortOrder = TextEditingController(
      text: (plan?.sortOrder ?? 0).toString(),
    );

    var savedSuccessfully = false;
    await _pushSubscriptionDialog<bool>(
      context,
      (dialogContext) => SubscriptionDialog(
        title: plan == null
            ? 'Create subscription plan'
            : 'Edit subscription plan',
        onClose: () => router.pop(false),
        content: SizedBox(
          width: double.infinity,
          child: Form(
            key: key,
            child: SubscriptionFieldGrid(
              fullWidthIndexes: const {6, 7},
              children: [
                TextFormFieldWidget(
                  labelText: 'Plan name',
                  controller: name,
                  isRequired: true,
                  validator: _required,
                ),
                TextFormFieldWidget(
                  labelText: 'Plan code',
                  controller: code,
                  readOnly: plan != null,
                  isRequired: true,
                  validator: _required,
                ),
                if (plan?.negotiatedOnly != true)
                  TextFormFieldWidget(
                    labelText: 'Monthly price per ${plan?.basis ?? "factory"}',
                    controller: monthly,
                    isRequired: true,
                    validator: _money,
                  ),
                if (plan?.negotiatedOnly != true)
                  TextFormFieldWidget(
                    labelText: 'Yearly price per ${plan?.basis ?? "factory"}',
                    controller: yearly,
                    isRequired: true,
                    validator: _money,
                  ),
                TextFormFieldWidget(
                  labelText: 'Currency (3 letters)',
                  controller: currency,
                  isRequired: true,
                  validator: (value) => (value?.trim().length ?? 0) == 3
                      ? null
                      : 'Use a 3-letter currency code',
                ),
                TextFormFieldWidget(
                  labelText: 'Display order',
                  controller: sortOrder,
                  keyboardType: TextInputType.number,
                  validator: (value) => int.tryParse(value ?? '') == null
                      ? 'Enter an integer'
                      : null,
                ),
                TextFormFieldWidget(
                  labelText: 'Description',
                  controller: description,
                ),
                TextFormFieldWidget(
                  labelText: 'Plan features (JSON)',
                  hintText: '{"orders": true, "customers": true, "projects": true, "shipments": true, "inventory": true, "warehouses": true, "factories": true, "production": true}',
                  controller: features,
                  readOnly: plan != null,
                  maxLines: 3,
                  validator: (value) {
                    try {
                      final parsed = jsonDecode(value ?? '{}');
                      if (parsed is! Map) {
                        return 'Features must be a JSON object';
                      }
                      if (parsed.keys.any(
                        (key) =>
                            key is! String ||
                            !RegExp(r'^[a-z][a-zA-Z0-9_.-]{0,63}$')
                                .hasMatch(key),
                      )) {
                        return 'Feature names must start with a lowercase letter';
                      }
                      if (parsed.values.any((value) => value is! bool)) {
                        return 'Each feature value must be true or false';
                      }
                      return null;
                    } catch (_) {
                      return 'Enter valid JSON';
                    }
                  },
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
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              final data = <String, dynamic>{
                'name': name.text.trim(),
                'code': code.text.trim().toUpperCase(),
                'description': description.text.trim(),
                if (plan?.negotiatedOnly != true)
                  'monthlyPricePerFactory': monthly.text.trim(),
                if (plan?.negotiatedOnly != true)
                  'yearlyPricePerFactory': yearly.text.trim(),
                'currency': currency.text.trim().toUpperCase(),
                'features': jsonDecode(features.text.trim()),
                'sortOrder': int.parse(sortOrder.text.trim()),
              };
              try {
                if (plan == null) {
                  await _viewModel.createPlan(data);
                } else {
                  await _viewModel.updatePlan(plan.id, data);
                }
                savedSuccessfully = true;
                if (!dialogContext.mounted) return;
                router.pop(true);
              } catch (error) {
                showApiErrorFeedback(error.toString());
              }
            },
            label: 'Save plan',
          ),
        ],
      ),
      controllers: [
        name,
        code,
        description,
        monthly,
        yearly,
        currency,
        features,
        sortOrder,
      ],
    );
    if (savedSuccessfully) {
      showApiSuccessFeedback('Subscription plan saved.');
      // A plan created while a search or status filter is active can be
      // successfully saved but remain hidden from the current table.
      if (plan == null) _clearFilters();
      await _load();
    }
  }

  Future<void> _changePlanStatus(SubscriptionPlanModel plan) async {
    await _runAction(
      () => _viewModel.setPlanStatus(plan.id, !plan.isActive),
      plan.isActive ? 'Plan deactivated.' : 'Plan activated.',
    );
  }

  Future<void> _renew(
    CompanySubscriptionModel subscription, {
    int? initialFactoryCount,
  }) async {
    try {
      final activePlans = (await _viewModel.getPlans())
          .where((plan) => plan.isActive)
          .toList();
      if (!mounted) return;
      if (activePlans.isEmpty) {
        showApiErrorFeedback('An active plan is required for a renewal quote.');
        return;
      }
      var selectedPlan = activePlans.firstWhere(
        (plan) => plan.id == subscription.planId,
        orElse: () => activePlans.first,
      );
      var cycle = subscription.billingCycle;
      var pricingType =
          subscription.pricingType == 'CUSTOM' || selectedPlan.negotiatedOnly
          ? SubscriptionPricingType.custom
          : SubscriptionPricingType.standard;
      var supplyType = SubscriptionSupplyType.intraState;
      var taxRegistrationStatus = TaxRegistrationStatus.registered;
      final quantity = TextEditingController(
        text: (initialFactoryCount ?? subscription.licensedFactoryCount)
            .toString(),
      );
      final customPrice = TextEditingController(
        text: subscription.pricingType == 'CUSTOM'
            ? subscription.unitPriceSnapshot
            : '',
      );
      final discount = TextEditingController(text: '0.00');
      final gstRate = TextEditingController(text: '18.00');
      final customerGstin = TextEditingController();
      final placeOfSupply = TextEditingController();
      final sacCode = TextEditingController();
      final sellerLegalName = TextEditingController();
      final sellerGstin = TextEditingController();
      final sellerCountry = TextEditingController(text: 'India');
      final expiry = TextEditingController(
        text: _dateInputText(DateTime.now().add(const Duration(days: 7))),
      );
      final formKey = GlobalKey<FormState>();
      final companyName = subscription.company is Map
          ? (subscription.company as Map)['name']?.toString() ?? 'Company'
          : 'Company';
      var savedSuccessfully = false;

      await _pushSubscriptionDialog<bool>(
        context,
        (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => SubscriptionDialog(
            title: 'Create renewal quotation',
            onClose: () => router.pop(false),
            content: Form(
              key: formKey,
              child: SubscriptionFieldGrid(
                children: [
                  AutoCompleteWidget<SubscriptionPlanModel>(
                    labelText: 'Plan for next term',
                    hintText: 'Search plans',
                    options: activePlans,
                    displayStringForOption: (plan) =>
                        '${plan.name} (${plan.code})',
                    initialValue: '${selectedPlan.name} (${selectedPlan.code})',
                    prefixIcon: const Icon(Icons.sell_outlined),
                    onSelected: (plan) => setDialogState(() {
                      selectedPlan = plan;
                      quantity.text = plan.startingCount;
                      customPrice.clear();
                      pricingType = plan.negotiatedOnly
                          ? SubscriptionPricingType.custom
                          : SubscriptionPricingType.standard;
                    }),
                  ),
                  AutoCompleteWidget<BillingCycle>(
                    labelText: 'Billing cycle',
                    hintText: 'Select billing cycle',
                    options: BillingCycle.values,
                    displayStringForOption: (value) => value.label,
                    initialValue: cycle.label,
                    prefixIcon: const Icon(Icons.calendar_month_outlined),
                    onSelected: (value) => setDialogState(() {
                      cycle = value;
                      customPrice.clear();
                    }),
                  ),
                  if (selectedPlan.negotiatedOnly != true)
                    AutoCompleteWidget<SubscriptionPricingType>(
                      labelText: 'Pricing type',
                      hintText: 'Select pricing type',
                      options: SubscriptionPricingType.values,
                      displayStringForOption: (value) => value.label,
                      initialValue: pricingType.label,
                      prefixIcon: const Icon(Icons.price_change_outlined),
                      onSelected: (value) =>
                          setDialogState(() => pricingType = value),
                    ),
                  if (selectedPlan.companyBilling != true)
                    TextFormFieldWidget(
                      labelText: 'Licensed factories',
                      controller: quantity,
                      keyboardType: TextInputType.number,
                      isRequired: true,
                      validator: (v) => selectedPlan.validateCount(v),
                    ),
                  billingPreview(
                    selectedPlan,
                    cycle,
                    pricingType,
                    customPrice,
                    quantity,
                    discount,
                    gstRate,
                    supplyType,
                  ),
                  if (pricingType == SubscriptionPricingType.custom)
                    TextFormFieldWidget(
                      labelText: cycle == BillingCycle.monthly
                          ? 'Negotiated monthly price per ${selectedPlan.basis}'
                          : 'Negotiated yearly price per ${selectedPlan.basis}',
                      controller: customPrice,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      isRequired: true,
                      validator: _money,
                    ),
                  TextFormFieldWidget(
                    labelText: 'Discount amount',
                    controller: discount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: _money,
                  ),
                  TextFormFieldWidget(
                    labelText: 'GST rate (%)',
                    controller: gstRate,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    isRequired: true,
                    validator: (value) {
                      final error = _money(value);
                      final rate = double.tryParse(value ?? '') ?? 0;
                      if (error != null) return error;
                      if (rate > 100) return 'GST rate cannot exceed 100%';
                      if ((taxRegistrationStatus ==
                                  TaxRegistrationStatus.unregistered ||
                              supplyType == SubscriptionSupplyType.zeroRated) &&
                          rate != 0) {
                        return 'GST must be 0% for this selection';
                      }
                      return null;
                    },
                  ),
                  AutoCompleteWidget<SubscriptionSupplyType>(
                    labelText: 'Supply type',
                    hintText: 'Select supply type',
                    options: SubscriptionSupplyType.values,
                    displayStringForOption: (value) => value.label,
                    initialValue: supplyType.label,
                    prefixIcon: const Icon(Icons.local_shipping_outlined),
                    onSelected: (value) => setDialogState(() {
                      supplyType = value;
                      if (value == SubscriptionSupplyType.zeroRated) {
                        gstRate.text = '0.00';
                      }
                    }),
                  ),
                  AutoCompleteWidget<TaxRegistrationStatus>(
                    labelText: 'Seller tax registration',
                    hintText: 'Select registration status',
                    options: TaxRegistrationStatus.values,
                    displayStringForOption: (value) => value.label,
                    initialValue: taxRegistrationStatus.label,
                    prefixIcon: const Icon(Icons.business_outlined),
                    onSelected: (value) => setDialogState(() {
                      taxRegistrationStatus = value;
                      if (value == TaxRegistrationStatus.unregistered) {
                        sellerGstin.clear();
                        gstRate.text = '0.00';
                      }
                    }),
                  ),
                  TextFormFieldWidget(
                    labelText: 'Customer GSTIN (optional)',
                    controller: customerGstin,
                  ),
                  TextFormFieldWidget(
                    labelText: 'Place of supply',
                    hintText: 'For example, IN-MH',
                    controller: placeOfSupply,
                    isRequired: true,
                    validator: _required,
                  ),
                  TextFormFieldWidget(
                    labelText: 'SAC code',
                    controller: sacCode,
                    isRequired: true,
                    validator: _required,
                  ),
                  TextFormFieldWidget(
                    labelText: 'Seller legal name',
                    controller: sellerLegalName,
                    isRequired: true,
                    validator: _required,
                  ),
                  if (taxRegistrationStatus == TaxRegistrationStatus.registered)
                    TextFormFieldWidget(
                      labelText: 'Seller GSTIN',
                      controller: sellerGstin,
                      isRequired: true,
                      validator: (value) {
                        final gstin = value?.trim() ?? '';
                        if (gstin.isEmpty) return 'Seller GSTIN is required';
                        return RegExp(
                              r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
                            ).hasMatch(gstin)
                            ? null
                            : 'Enter a valid GSTIN';
                      },
                    ),
                  TextFormFieldWidget(
                    labelText: 'Seller country',
                    controller: sellerCountry,
                    isRequired: true,
                    validator: _required,
                  ),
                  TextFormFieldWidget(
                    labelText: 'Quotation expiry date',
                    controller: expiry,
                    readOnly: true,
                    isRequired: true,
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse(expiry.text) ??
                            now.add(const Duration(days: 7)),
                        firstDate: DateTime(now.year, now.month, now.day),
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (picked != null) expiry.text = _dateInputText(picked);
                    },
                    validator: (value) {
                      final date = DateTime.tryParse(value ?? '');
                      return date == null || !date.isAfter(DateTime.now())
                          ? 'Choose a future expiry date'
                          : null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              ButtonWidget.secondary(
                onPressed: () => router.pop(false),
                label: 'Cancel',
              ),
              ButtonWidget.primary(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final payload = <String, dynamic>{
                    'planId': selectedPlan.id,
                    'billingCycle': cycle.apiValue,
                    'pricingType': pricingType.apiValue,
                    'licensedFactoryCount': selectedPlan.companyBilling
                        ? 0
                        : int.parse(quantity.text),
                    if (pricingType == SubscriptionPricingType.custom &&
                        cycle == BillingCycle.monthly)
                      'customMonthlyPrice': customPrice.text.trim(),
                    if (pricingType == SubscriptionPricingType.custom &&
                        cycle == BillingCycle.yearly)
                      'customYearlyPrice': customPrice.text.trim(),
                    'discountAmount': discount.text.trim(),
                    'gstRate': gstRate.text.trim(),
                    'supplyType': supplyType.apiValue,
                    'customerName': companyName,
                    if (customerGstin.text.trim().isNotEmpty)
                      'customerGstin': customerGstin.text.trim(),
                    'placeOfSupply': placeOfSupply.text.trim(),
                    'sacCode': sacCode.text.trim(),
                    'sellerDetailsSnapshot': {
                      'legalName': sellerLegalName.text.trim(),
                      if (taxRegistrationStatus ==
                          TaxRegistrationStatus.registered)
                        'gstin': sellerGstin.text.trim(),
                      'country': sellerCountry.text.trim(),
                    },
                    'taxRegistrationStatus': taxRegistrationStatus.apiValue,
                    'quoteExpiresAt': DateTime.parse(expiry.text)
                        .toIso8601String(),
                  };
                  try {
                    await _viewModel.createRenewalInvoice(
                      subscription.id,
                      payload,
                    );
                    savedSuccessfully = true;
                    if (dialogContext.mounted) router.pop(true);
                  } catch (error) {
                    showApiErrorFeedback(error.toString());
                  }
                },
                label: 'Create renewal quotation',
              ),
            ],
          ),
        ),
        controllers: [
          quantity,
          customPrice,
          discount,
          gstRate,
          customerGstin,
          placeOfSupply,
          sacCode,
          sellerLegalName,
          sellerGstin,
          sellerCountry,
          expiry,
        ],
      );
      if (savedSuccessfully) {
        showApiSuccessFeedback('Renewal quotation created.');
        await _load();
      }
    } catch (error) {
      showApiErrorFeedback(error.toString());
    }
  }

  Future<void> _changePlan(CompanySubscriptionModel subscription) async {
    await _renew(subscription);
  }

  Future<void> _changeFactoryQuantity(
    CompanySubscriptionModel subscription,
  ) async {
    final controller = TextEditingController(
      text: subscription.licensedFactoryCount.toString(),
    );
    final formKey = GlobalKey<FormState>();
    int? requestedCount;
    await _pushSubscriptionDialog<bool>(
      context,
      (dialogContext) => SubscriptionDialog(
        title: 'Change licensed factories',
        onClose: () => router.pop(false),
        content: SizedBox(
          width: double.infinity,
          child: Form(
            key: formKey,
            child: SubscriptionFieldGrid(
              children: [
                TextFormFieldWidget(
                  labelText: 'Licensed factory count',
                  controller: controller,
                  keyboardType: TextInputType.number,
                  isRequired: true,
                  validator: (value) {
                    if (subscription.plan is Map<String, dynamic>) {
                      return SubscriptionPlanModel.fromJson(subscription.plan)
                          .validateCount(value);
                    }
                    final count = int.tryParse(value ?? '');
                    return count == null || count < 1
                        ? 'Enter at least one factory'
                        : null;
                  },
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
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                requestedCount = int.parse(controller.text);
                if (dialogContext.mounted) router.pop(true);
              } catch (error) {
                showApiErrorFeedback(error.toString());
              }
            },
            label: 'Continue',
          ),
        ],
      ),
      controllers: [controller],
    );
    if (requestedCount == null) return;
    if (requestedCount! <= subscription.licensedFactoryCount) {
      await _renew(subscription, initialFactoryCount: requestedCount);
    } else {
      await _createFactoryUpgradeQuote(subscription, requestedCount!);
    }
  }

  Future<void> _createFactoryUpgradeQuote(
    CompanySubscriptionModel subscription,
    int newFactoryCount,
  ) async {
    final formKey = GlobalKey<FormState>();
    final quantityController = TextEditingController(
      text: newFactoryCount.toString(),
    );
    final gstRate = TextEditingController(text: '18.00');
    final customerGstin = TextEditingController();
    final billingAddress = TextEditingController();
    final placeOfSupply = TextEditingController();
    final sacCode = TextEditingController();
    final sellerLegalName = TextEditingController();
    final sellerGstin = TextEditingController();
    final sellerCountry = TextEditingController(text: 'India');
    final expiry = TextEditingController(
      text: _dateInputText(DateTime.now().add(const Duration(days: 7))),
    );
    var supplyType = SubscriptionSupplyType.intraState;
    var taxRegistrationStatus = TaxRegistrationStatus.registered;
    var savedSuccessfully = false;
    final companyName = subscription.company is Map
        ? (subscription.company as Map)['name']?.toString() ?? 'Company'
        : 'Company';

    await _pushSubscriptionDialog<bool>(
      context,
      (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => SubscriptionDialog(
          title: 'Create factory upgrade quotation',
          onClose: () => router.pop(false),
          content: Form(
            key: formKey,
            child: SubscriptionFieldGrid(
              children: [
                Text(
                  'The backend will calculate a prorated amount for the additional factories for the remaining paid period.',
                  style: AppTextStyle.bodySmall,
                ),
                TextFormFieldWidget(
                  labelText: 'New licensed factory count',
                  controller: quantityController,
                  readOnly: true,
                ),
                TextFormFieldWidget(
                  labelText: 'GST rate (%)',
                  controller: gstRate,
                  isRequired: true,
                  validator: (value) {
                    final error = _money(value);
                    final rate = double.tryParse(value ?? '') ?? 0;
                    if (error != null) return error;
                    if (rate > 100) return 'GST rate cannot exceed 100%';
                    if ((taxRegistrationStatus ==
                                TaxRegistrationStatus.unregistered ||
                            supplyType == SubscriptionSupplyType.zeroRated) &&
                        rate != 0) {
                      return 'GST must be 0% for this selection';
                    }
                    return null;
                  },
                ),
                AutoCompleteWidget<SubscriptionSupplyType>(
                  labelText: 'Supply type',
                  hintText: 'Select supply type',
                  options: SubscriptionSupplyType.values,
                  displayStringForOption: (value) => value.label,
                  initialValue: supplyType.label,
                  prefixIcon: const Icon(Icons.local_shipping_outlined),
                  onSelected: (value) => setDialogState(() {
                    supplyType = value;
                    if (value == SubscriptionSupplyType.zeroRated) {
                      gstRate.text = '0.00';
                    }
                  }),
                ),
                AutoCompleteWidget<TaxRegistrationStatus>(
                  labelText: 'Seller tax registration',
                  hintText: 'Select registration status',
                  options: TaxRegistrationStatus.values,
                  displayStringForOption: (value) => value.label,
                  initialValue: taxRegistrationStatus.label,
                  prefixIcon: const Icon(Icons.business_outlined),
                  onSelected: (value) => setDialogState(() {
                    taxRegistrationStatus = value;
                    if (value == TaxRegistrationStatus.unregistered) {
                      sellerGstin.clear();
                      gstRate.text = '0.00';
                    }
                  }),
                ),
                TextFormFieldWidget(
                  labelText: 'Customer GSTIN (optional)',
                  controller: customerGstin,
                ),
                TextFormFieldWidget(
                  labelText: 'Place of supply',
                  hintText: 'For example, IN-MH',
                  controller: placeOfSupply,
                  isRequired: true,
                  validator: _required,
                ),
                TextFormFieldWidget(
                  labelText: 'SAC code',
                  controller: sacCode,
                  isRequired: true,
                  validator: _required,
                ),
                TextFormFieldWidget(
                  labelText: 'Seller legal name',
                  controller: sellerLegalName,
                  isRequired: true,
                  validator: _required,
                ),
                if (taxRegistrationStatus == TaxRegistrationStatus.registered)
                  TextFormFieldWidget(
                    labelText: 'Seller GSTIN',
                    controller: sellerGstin,
                    isRequired: true,
                    validator: (value) {
                      final gstin = value?.trim() ?? '';
                      if (gstin.isEmpty) return 'Seller GSTIN is required';
                      return RegExp(
                            r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
                          ).hasMatch(gstin)
                          ? null
                          : 'Enter a valid GSTIN';
                    },
                  ),
                TextFormFieldWidget(
                  labelText: 'Seller country',
                  controller: sellerCountry,
                  isRequired: true,
                  validator: _required,
                ),
                TextFormFieldWidget(
                  labelText: 'Customer billing address (optional)',
                  controller: billingAddress,
                ),
                TextFormFieldWidget(
                  labelText: 'Quotation expiry date',
                  controller: expiry,
                  readOnly: true,
                  isRequired: true,
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate:
                          DateTime.tryParse(expiry.text) ??
                          now.add(const Duration(days: 7)),
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: now.add(const Duration(days: 365)),
                    );
                    if (picked != null) expiry.text = _dateInputText(picked);
                  },
                  validator: (value) {
                    final date = DateTime.tryParse(value ?? '');
                    return date == null || !date.isAfter(DateTime.now())
                        ? 'Choose a future expiry date'
                        : null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            ButtonWidget.secondary(
              onPressed: () => router.pop(false),
              label: 'Cancel',
            ),
            ButtonWidget.primary(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                try {
                  await _viewModel.createFactoryUpgradeInvoice(
                    subscription.id,
                    {
                      'newFactoryCount': newFactoryCount,
                      'gstRate': gstRate.text.trim(),
                      'supplyType': supplyType.apiValue,
                      'customerName': companyName,
                      if (customerGstin.text.trim().isNotEmpty)
                        'customerGstin': customerGstin.text.trim(),
                      if (billingAddress.text.trim().isNotEmpty)
                        'billingAddress': billingAddress.text.trim(),
                      'placeOfSupply': placeOfSupply.text.trim(),
                      'sacCode': sacCode.text.trim(),
                      'sellerDetailsSnapshot': {
                        'legalName': sellerLegalName.text.trim(),
                        if (taxRegistrationStatus ==
                            TaxRegistrationStatus.registered)
                          'gstin': sellerGstin.text.trim(),
                        'country': sellerCountry.text.trim(),
                      },
                      'taxRegistrationStatus': taxRegistrationStatus.apiValue,
                      'quoteExpiresAt': DateTime.parse(expiry.text)
                          .toIso8601String(),
                    },
                  );
                  savedSuccessfully = true;
                  if (dialogContext.mounted) router.pop(true);
                } catch (error) {
                  showApiErrorFeedback(error.toString());
                }
              },
              label: 'Create prorated quotation',
            ),
          ],
        ),
      ),
      controllers: [
        quantityController,
        gstRate,
        customerGstin,
        billingAddress,
        placeOfSupply,
        sacCode,
        sellerLegalName,
        sellerGstin,
        sellerCountry,
        expiry,
      ],
    );
    if (savedSuccessfully) {
      showApiSuccessFeedback('Prorated factory upgrade quotation created.');
      await _load();
    }
  }

  Future<void> _newSubscription() async {
    try {
      final companiesFuture = _viewModel.getCompanies();
      final plansFuture = _viewModel.getPlans();
      final allCompanies = await companiesFuture;
      final companies = allCompanies
          .where((company) => company.isActive)
          .toList();
      final allPlans = await plansFuture;
      final activePlans = allPlans.where((plan) => plan.isActive).toList();
      if (!mounted) return;
      if (companies.isEmpty && activePlans.isEmpty) {
        showApiErrorFeedback(
          'No active companies (${allCompanies.length} found) or plans '
          '(${allPlans.length} found). Activate or create both first.',
        );
        return;
      }
      if (companies.isEmpty) {
        showApiErrorFeedback(
          'No active companies found (${allCompanies.length} total). '
          'Activate a company in Companies first.',
        );
        return;
      }
      if (activePlans.isEmpty) {
        showApiErrorFeedback(
          'No active subscription plans found (${allPlans.length} total). '
          'Activate a plan in Subscription Plans first.',
        );
        return;
      }

      final formKey = GlobalKey<FormState>();
      final factoryCount = TextEditingController(text: '1');
      final customPrice = TextEditingController();
      final discountAmount = TextEditingController(text: '0.00');
      final gstRate = TextEditingController(text: '18.00');
      final customerGstin = TextEditingController();
      final billingAddress = TextEditingController();
      final placeOfSupply = TextEditingController();
      final sacCode = TextEditingController();
      final sellerLegalName = TextEditingController();
      final sellerGstin = TextEditingController();
      final sellerCountry = TextEditingController(text: 'India');
      final quoteExpiresAt = TextEditingController(
        text: _dateInputText(DateTime.now().add(const Duration(days: 7))),
      );
      final notes = TextEditingController();
      CompanyModel? company;
      SubscriptionPlanModel? plan;
      var paid = false;
      var cycle = BillingCycle.monthly;
      var pricingType = SubscriptionPricingType.standard;
      var supplyType = SubscriptionSupplyType.intraState;
      var taxRegistrationStatus = TaxRegistrationStatus.registered;

      var savedSuccessfully = false;
      await _pushSubscriptionDialog<bool>(
        context,
        (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => SubscriptionDialog(
            title: 'Start company subscription',
            onClose: () => router.pop(false),
            content: SizedBox(
              width: double.infinity,
              child: Form(
                key: formKey,
                child: SubscriptionFieldGrid(
                  fullWidthIndexes: const {2},
                  children: [
                    AutoCompleteWidget<CompanyModel>(
                      labelText: 'Company',
                      hintText: 'Search active company',
                      options: companies,
                      displayStringForOption: (item) => item.name,
                      onSelected: (value) =>
                          setDialogState(() => company = value),
                      isRequired: true,
                      validator: (_) => company == null
                          ? 'Select a company from the list'
                          : null,
                    ),
                    AutoCompleteWidget<SubscriptionPlanModel>(
                      labelText: 'Plan',
                      hintText: 'Search active plan',
                      options: activePlans,
                      displayStringForOption: (item) => item.name,
                      onSelected: (value) => setDialogState(() {
                        plan = value;
                        factoryCount.text = value.startingCount;
                        customPrice.clear();
                        pricingType = value.negotiatedOnly
                            ? SubscriptionPricingType.custom
                            : SubscriptionPricingType.standard;
                      }),
                      isRequired: true,
                      validator: (_) =>
                          plan == null ? 'Select a plan from the list' : null,
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Paid subscription'),
                      subtitle: Text(
                        paid
                            ? 'Create a quotation. The company submits payment separately for Super Admin verification.'
                            : 'Start a seven-day trial with the selected plan’s capacity.',
                        style: AppTextStyle.labelSmall,
                      ),
                      value: paid,
                      onChanged: (value) => setDialogState(() => paid = value),
                    ),
                    if (paid) ...[
                      AutoCompleteWidget<BillingCycle>(
                        labelText: 'Billing cycle',
                        hintText: 'Select billing cycle',
                        options: BillingCycle.values,
                        displayStringForOption: (item) => item.label,
                        initialValue: cycle.label,
                        prefixIcon: const Icon(Icons.calendar_month_outlined),
                        onSelected: (value) => setDialogState(() {
                          cycle = value;
                          customPrice.clear();
                        }),
                      ),
                      if (plan?.negotiatedOnly != true)
                        AutoCompleteWidget<SubscriptionPricingType>(
                          labelText: 'Pricing type',
                          hintText: 'Select pricing type',
                          options: SubscriptionPricingType.values,
                          displayStringForOption: (item) => item.label,
                          initialValue: pricingType.label,
                          prefixIcon: const Icon(Icons.price_change_outlined),
                          onSelected: (value) =>
                              setDialogState(() => pricingType = value),
                        ),
                      if (plan?.companyBilling != true)
                        TextFormFieldWidget(
                          labelText: 'Licensed factories',
                          controller: factoryCount,
                          keyboardType: TextInputType.number,
                          isRequired: true,
                          validator: (v) => plan?.validateCount(v),
                        ),
                      if (plan != null)
                        billingPreview(
                          plan!,
                          cycle,
                          pricingType,
                          customPrice,
                          factoryCount,
                          discountAmount,
                          gstRate,
                          supplyType,
                        ),
                      if (pricingType == SubscriptionPricingType.custom)
                        TextFormFieldWidget(
                          labelText: cycle == BillingCycle.monthly
                              ? 'Negotiated monthly price per ${plan?.basis}'
                              : 'Negotiated yearly price per ${plan?.basis}',
                          hintText: 'Enter the agreed price',
                          controller: customPrice,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          isRequired: true,
                          validator: _money,
                        ),
                      TextFormFieldWidget(
                        labelText: 'Discount amount',
                        controller: discountAmount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _money,
                      ),
                      TextFormFieldWidget(
                        labelText: 'GST rate (%)',
                        controller: gstRate,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        isRequired: true,
                        validator: (value) {
                          final error = _money(value);
                          if (error != null) return error;
                          final rate = double.tryParse(value!.trim()) ?? 0;
                          if (rate > 100) return 'GST rate cannot exceed 100%';
                          if ((taxRegistrationStatus ==
                                      TaxRegistrationStatus.unregistered ||
                                  supplyType ==
                                      SubscriptionSupplyType.zeroRated) &&
                              rate != 0) {
                            return 'GST must be 0% for this selection';
                          }
                          return null;
                        },
                      ),
                      AutoCompleteWidget<SubscriptionSupplyType>(
                        labelText: 'Supply type',
                        hintText: 'Select supply type',
                        options: SubscriptionSupplyType.values,
                        displayStringForOption: (value) => value.label,
                        initialValue: supplyType.label,
                        prefixIcon: const Icon(Icons.local_shipping_outlined),
                        onSelected: (value) => setDialogState(() {
                          supplyType = value;
                          if (value == SubscriptionSupplyType.zeroRated) {
                            gstRate.text = '0.00';
                          }
                        }),
                      ),
                      AutoCompleteWidget<TaxRegistrationStatus>(
                        labelText: 'Seller tax registration',
                        hintText: 'Select registration status',
                        options: TaxRegistrationStatus.values,
                        displayStringForOption: (value) => value.label,
                        initialValue: taxRegistrationStatus.label,
                        prefixIcon: const Icon(Icons.business_outlined),
                        onSelected: (value) => setDialogState(() {
                          taxRegistrationStatus = value;
                          if (value == TaxRegistrationStatus.unregistered) {
                            sellerGstin.clear();
                            gstRate.text = '0.00';
                          }
                        }),
                      ),
                      TextFormFieldWidget(
                        labelText: 'Customer GSTIN (optional)',
                        controller: customerGstin,
                        validator: (value) {
                          final gstin = value?.trim() ?? '';
                          if (gstin.isEmpty) return null;
                          return RegExp(
                                r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
                              ).hasMatch(gstin)
                              ? null
                              : 'Enter a valid GSTIN';
                        },
                      ),
                      TextFormFieldWidget(
                        labelText: 'Place of supply',
                        hintText: 'For example, IN-MH',
                        controller: placeOfSupply,
                        isRequired: true,
                        validator: _required,
                      ),
                      TextFormFieldWidget(
                        labelText: 'SAC code',
                        controller: sacCode,
                        isRequired: true,
                        validator: _required,
                      ),
                      TextFormFieldWidget(
                        labelText: 'Seller legal name',
                        controller: sellerLegalName,
                        isRequired: true,
                        validator: _required,
                      ),
                      if (taxRegistrationStatus ==
                          TaxRegistrationStatus.registered)
                        TextFormFieldWidget(
                          labelText: 'Seller GSTIN',
                          controller: sellerGstin,
                          isRequired: true,
                          validator: (value) {
                            final gstin = value?.trim() ?? '';
                            if (gstin.isEmpty) {
                              return 'Seller GSTIN is required';
                            }
                            return RegExp(
                                  r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
                                ).hasMatch(gstin)
                                ? null
                                : 'Enter a valid GSTIN';
                          },
                        ),
                      TextFormFieldWidget(
                        labelText: 'Seller country',
                        controller: sellerCountry,
                        isRequired: true,
                        validator: _required,
                      ),
                      TextFormFieldWidget(
                        labelText: 'Customer billing address (optional)',
                        controller: billingAddress,
                      ),
                      TextFormFieldWidget(
                        labelText: 'Quotation expiry date',
                        controller: quoteExpiresAt,
                        readOnly: true,
                        isRequired: true,
                        onTap: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate:
                                DateTime.tryParse(quoteExpiresAt.text) ??
                                now.add(const Duration(days: 7)),
                            firstDate: DateTime(now.year, now.month, now.day),
                            lastDate: now.add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            quoteExpiresAt.text = _dateInputText(picked);
                          }
                        },
                        validator: (value) {
                          final date = DateTime.tryParse(value ?? '');
                          return date == null || !date.isAfter(DateTime.now())
                              ? 'Choose a future expiry date'
                              : null;
                        },
                      ),
                      TextFormFieldWidget(
                        labelText: 'Notes (optional)',
                        controller: notes,
                        maxLines: 2,
                      ),
                    ],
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
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  try {
                    if (paid) {
                      await _viewModel.createActivationInvoice(company!.id, {
                        'planId': plan!.id,
                        'billingCycle': cycle.apiValue,
                        'pricingType': pricingType.apiValue,
                        'licensedFactoryCount': plan!.companyBilling
                            ? 0
                            : int.parse(factoryCount.text),
                        if (pricingType == SubscriptionPricingType.custom &&
                            cycle == BillingCycle.monthly)
                          'customMonthlyPrice': customPrice.text.trim(),
                        if (pricingType == SubscriptionPricingType.custom &&
                            cycle == BillingCycle.yearly)
                          'customYearlyPrice': customPrice.text.trim(),
                        'discountAmount': discountAmount.text.trim(),
                        'gstRate': gstRate.text.trim(),
                        'supplyType': supplyType.apiValue,
                        'customerName': company!.name,
                        if (customerGstin.text.trim().isNotEmpty)
                          'customerGstin': customerGstin.text.trim(),
                        if (billingAddress.text.trim().isNotEmpty)
                          'billingAddress': billingAddress.text.trim(),
                        'placeOfSupply': placeOfSupply.text.trim(),
                        'sacCode': sacCode.text.trim(),
                        'sellerDetailsSnapshot': {
                          'legalName': sellerLegalName.text.trim(),
                          if (taxRegistrationStatus ==
                              TaxRegistrationStatus.registered)
                            'gstin': sellerGstin.text.trim(),
                          'country': sellerCountry.text.trim(),
                        },
                        'taxRegistrationStatus': taxRegistrationStatus.apiValue,
                        'quoteExpiresAt': DateTime.parse(quoteExpiresAt.text)
                            .toIso8601String(),
                        if (notes.text.trim().isNotEmpty)
                          'notes': notes.text.trim(),
                      });
                    } else {
                      await _viewModel.createTrial(company!.id, plan!.id);
                    }
                    savedSuccessfully = true;
                    if (dialogContext.mounted) {
                      router.pop(true);
                    }
                  } catch (error) {
                    showApiErrorFeedback(error.toString());
                  }
                },
                label: paid ? 'Create quotation' : 'Start trial',
              ),
            ],
          ),
        ),
        controllers: [
          factoryCount,
          customPrice,
          discountAmount,
          gstRate,
          customerGstin,
          billingAddress,
          placeOfSupply,
          sacCode,
          sellerLegalName,
          sellerGstin,
          sellerCountry,
          quoteExpiresAt,
          notes,
        ],
      );
      if (savedSuccessfully) {
        showApiSuccessFeedback(
          paid
              ? 'Subscription quotation created. The company can submit payment for verification.'
              : 'Trial subscription created.',
        );
        await _load();
      }
    } catch (error) {
      showApiErrorFeedback(error.toString());
    }
  }

  Future<void> _showPayments(CompanySubscriptionModel subscription) async {
    try {
      final payments = await _viewModel.getPayments(subscription.id);
      if (!mounted) return;
      await _pushSubscriptionDialog<void>(
        context,
        (dialogContext) => SubscriptionDialog(
          title: '${subscription.planNameSnapshot} payment history',
          onClose: () => router.pop(),
          content: SizedBox(
            width: double.infinity,
            child: payments.isEmpty
                ? const Text('No payments recorded.')
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: payments.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final payment = payments[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${payment.currency} ${_formatSubscriptionAmount(payment.amount)} • ${payment.status.label}',
                        ),
                        subtitle: Text(
                          '${payment.paymentMethod.label} • ${payment.transactionReference ?? 'No reference'}',
                        ),
                        trailing: _paymentActions(payment, dialogContext),
                      );
                    },
                  ),
          ),
          actions: [
            ButtonWidget.secondary(
              onPressed: () => router.pop(),
              label: 'Close',
            ),
          ],
        ),
      );
    } catch (error) {
      showApiErrorFeedback(error.toString());
    }
  }

  Widget? _paymentActions(
    SubscriptionPaymentModel payment,
    BuildContext dialogContext,
  ) {
    if (payment.status == SubscriptionPaymentStatus.pending) {
      return Wrap(
        children: [
          IconButton(
            tooltip: 'Verify payment',
            onPressed: () => _processPayment(
              dialogContext,
              () => _viewModel.verifyPayment(payment.id),
              'Payment verified and subscription activated.',
            ),
            icon: const Icon(
              Icons.check_circle_outline,
              color: AppColors.completedColor,
            ),
          ),
          IconButton(
            tooltip: 'Reject payment',
            onPressed: () => _reject(payment, dialogContext),
            icon: const Icon(
              Icons.cancel_outlined,
              color: AppColors.rejectedColor,
            ),
          ),
        ],
      );
    }
    if (payment.status == SubscriptionPaymentStatus.verified) {
      return IconButton(
        tooltip: 'Mark refunded',
        onPressed: () => _processPayment(
          dialogContext,
          () => _viewModel.refundPayment(payment.id),
          'Payment marked refunded.',
        ),
        icon: const Icon(Icons.undo),
      );
    }
    return null;
  }

  Future<void> _reject(
    SubscriptionPaymentModel payment,
    BuildContext paymentDialogContext,
  ) async {
    final reason = TextEditingController();
    final rejected = await _pushSubscriptionDialog<bool>(
      context,
      (dialogContext) => SubscriptionDialog(
        title: 'Reject payment',
        onClose: () => router.pop(false),
        content: TextFormFieldWidget(
          labelText: 'Reason',
          controller: reason,
          isRequired: true,
        ),
        actions: [
          ButtonWidget.secondary(
            onPressed: () => router.pop(false),
            label: 'Cancel',
          ),
          ButtonWidget.primary(
            onPressed: () async {
              if (reason.text.trim().isEmpty) return;
              try {
                await _viewModel.rejectPayment(payment.id, reason.text.trim());
                if (dialogContext.mounted) router.pop(true);
              } catch (error) {
                showApiErrorFeedback(error.toString());
              }
            },
            label: 'Reject',
          ),
        ],
      ),
      controllers: [reason],
    );
    if (rejected == true) {
      if (paymentDialogContext.mounted) {
        router.pop();
      }
      showApiSuccessFeedback('Payment rejected.');
      await _load();
    }
  }

  Future<void> _processPayment(
    BuildContext dialogContext,
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();
      if (dialogContext.mounted) router.pop();
      showApiSuccessFeedback(successMessage);
      await _load();
    } catch (error) {
      showApiErrorFeedback(error.toString());
    }
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String success,
  ) async {
    try {
      await action();
      if (!mounted) return;
      showApiSuccessFeedback(success);
      await _load();
    } catch (error) {
      showApiErrorFeedback(error.toString());
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  String _dateInputText(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String? _money(String? value) =>
      RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Enter a non-negative amount with up to two decimal places';
}

class SubscriptionPlansDataSource extends DataTableSource {
  SubscriptionPlansDataSource({
    required this.plans,
    required this.onEdit,
    required this.onChangeStatus,
  });

  final List<SubscriptionPlanModel> plans;
  final Future<void> Function(SubscriptionPlanModel?) onEdit;
  final Future<void> Function(SubscriptionPlanModel) onChangeStatus;

  @override
  DataRow? getRow(int index) {
    if (index >= plans.length) return null;
    final plan = plans[index];
    final featureMap = plan.features is Map ? plan.features as Map : null;
    final enabledFeatures = featureMap?.entries
        .where((entry) => entry.value == true)
        .map((entry) => entry.key.toString())
        .join(', ');
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(
          SizedBox(
            width: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TableValue(label: plan.name),
                TableValue(label: plan.code),
              ],
            ),
          ),
        ),
        DataCell(TableValue(label: plan.rate(true))),
        DataCell(TableValue(label: plan.rate(false))),
        DataCell(
          SizedBox(
            width: 240,
            child: TableValue(
              label: featureMap == null
                  ? 'All features'
                  : enabledFeatures == null || enabledFeatures.isEmpty
                  ? 'None'
                  : enabledFeatures,
              maxLines: 2,
            ),
          ),
        ),
        DataCell(
          TableStatusValue(
            label: plan.isActive ? 'Active' : 'Inactive',
            color: AppColors.statusColor(plan.isActive ? 'Active' : 'Inactive'),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Edit plan',
                onPressed: () => onEdit(plan),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: plan.isActive ? 'Deactivate plan' : 'Activate plan',
                onPressed: () => onChangeStatus(plan),
                icon: Icon(plan.isActive ? Icons.toggle_on : Icons.toggle_off),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  int get rowCount => plans.length;
  @override
  bool get isRowCountApproximate => false;
  @override
  int get selectedRowCount => 0;
}

class CompanySubscriptionsDataSource extends DataTableSource {
  CompanySubscriptionsDataSource({
    required this.subscriptions,
    required this.onPayments,
    required this.onRenew,
    required this.onChangePlan,
    required this.onChangeFactories,
    required this.onSuspend,
    required this.onReactivate,
  });

  final List<CompanySubscriptionModel> subscriptions;
  final Future<void> Function(CompanySubscriptionModel) onPayments;
  final Future<void> Function(CompanySubscriptionModel) onRenew;
  final Future<void> Function(CompanySubscriptionModel) onChangePlan;
  final Future<void> Function(CompanySubscriptionModel) onChangeFactories;
  final Future<void> Function(CompanySubscriptionModel) onSuspend;
  final Future<void> Function(CompanySubscriptionModel) onReactivate;

  @override
  DataRow? getRow(int index) {
    if (index >= subscriptions.length) return null;
    final subscription = subscriptions[index];
    final company = subscription.company is Map
        ? (subscription.company as Map)['name']?.toString() ?? 'Company'
        : 'Company';
    final statusColor = switch (subscription.status) {
      SubscriptionStatus.active ||
      SubscriptionStatus.trial => AppColors.completedColor,
      SubscriptionStatus.pastDue => AppColors.warningColor,
      SubscriptionStatus.expired ||
      SubscriptionStatus.suspended => AppColors.rejectedColor,
      _ => AppColors.textSecondary,
    };
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(SizedBox(width: 150, child: TableValue(label: company))),
        DataCell(
          SizedBox(
            width: 150,
            child: TableValue(label: subscription.planNameSnapshot),
          ),
        ),
        DataCell(
          TableStatusValue(
            label: subscription.status.label,
            color: statusColor,
          ),
        ),
        DataCell(
          TableValue(label: subscription.billingCycle.name.toUpperCase()),
        ),
        DataCell(
          TableValue(
            label: subscription.licensedFactoryCount == 0
                ? 'Per company'
                : '${subscription.licensedFactoryCount}',
          ),
        ),
        DataCell(
          TableValue(
            label:
                '${subscription.currency} ${_formatSubscriptionAmount(subscription.totalAmountSnapshot)}',
          ),
        ),
        DataCell(TableValue(label: subscription.endDate?.toDdMMMyyyy() ?? '—')),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Payments',
                onPressed: () => onPayments(subscription),
                icon: const Icon(Icons.receipt_long_outlined),
              ),
              if (_canCreateRenewal(subscription.status))
                IconButton(
                  tooltip: 'Renew subscription',
                  onPressed: () => onRenew(subscription),
                  icon: const Icon(Icons.autorenew),
                ),
              PopupMenuButton<String>(
                tooltip: 'Manage subscription',
                onSelected: (action) {
                  if (action == 'plan') onChangePlan(subscription);
                  if (action == 'factories') onChangeFactories(subscription);
                  if (action == 'suspend') onSuspend(subscription);
                  if (action == 'reactivate') onReactivate(subscription);
                },
                itemBuilder: (context) => [
                  if (_canCreateRenewal(subscription.status))
                    const PopupMenuItem(
                      value: 'plan',
                      child: Text('Change plan at renewal'),
                    ),
                  if (subscription.licensedFactoryCount > 0 &&
                      _canCreateRenewal(subscription.status))
                    const PopupMenuItem(
                      value: 'factories',
                      child: Text('Change licensed factories'),
                    ),
                  if (subscription.status == SubscriptionStatus.suspended)
                    const PopupMenuItem(
                      value: 'reactivate',
                      child: Text('Reactivate'),
                    )
                  else if ([
                    SubscriptionStatus.trial,
                    SubscriptionStatus.active,
                    SubscriptionStatus.pastDue,
                  ].contains(subscription.status))
                    const PopupMenuItem(
                      value: 'suspend',
                      child: Text('Suspend'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  int get rowCount => subscriptions.length;
  @override
  bool get isRowCountApproximate => false;
  @override
  int get selectedRowCount => 0;
}

Future<T?> _pushSubscriptionDialog<T>(
  BuildContext context,
  WidgetBuilder builder, {
  List<TextEditingController> controllers = const [],
}) async {
  final requestId = SubscriptionModalRequest.register(builder, controllers);
  try {
    return await PlatformModalRoute(requestId: requestId).push<T>(context);
  } catch (_) {
    SubscriptionModalRequest.release(requestId);
    rethrow;
  }
}
