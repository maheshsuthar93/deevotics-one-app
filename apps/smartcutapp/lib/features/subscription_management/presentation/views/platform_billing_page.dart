import 'dart:async';

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/companies/data/data_sources/remote/platform_api.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../viewmodels/subscription_admin_view_model.dart';

typedef _Row = Map<String, dynamic>;

const _pageSize = 8;
const _navy = AppColors.primaryNavy;
const _muted = Color(0xff52647a);
const _line = Color(0xffdfe6ee);
const _strong = TextStyle(
  fontWeight: FontWeight.w600,
  color: _navy,
  fontSize: 13,
);
const _small = TextStyle(fontSize: 12, color: _muted);
final _dateFormat = DateFormat('dd MMM yyyy');
String _date(dynamic value) {
  final date = DateTime.tryParse('$value');
  return date == null ? '—' : _dateFormat.format(date.toLocal());
}

String _label(String? value) {
  if (value == null || value.isEmpty) return '—';
  if (value == 'UPI') return value;
  return value[0] + value.substring(1).toLowerCase().replaceAll('_', ' ');
}

String _money(_Row row, dynamic value) {
  final number = num.tryParse('$value');
  if (number == null) return '—';
  final currency = row['currency'];
  return NumberFormat.currency(
    locale: currency == 'INR' ? 'en_IN' : 'en_US',
    symbol: currency == 'INR' ? '₹' : '$currency ',
    decimalDigits: 2,
  ).format(number);
}

String _company(_Row row) =>
    row['customerName'] ?? row['subscription']['company']['name'];
String _total(_Row row) => _money(row, row['amount'] ?? row['totalAmount']);
String _reference(_Row row) =>
    row['invoiceNumber'] ??
    row['quoteNumber'] ??
    row['transactionReference'] ??
    row['id'];

class PlatformBillingPage extends StatefulWidget {
  const PlatformBillingPage.payments({super.key}) : payments = true;
  const PlatformBillingPage.invoices({super.key}) : payments = false;
  final bool payments;
  @override
  State<PlatformBillingPage> createState() => _PlatformBillingPageState();
}

class _PlatformBillingPageState extends State<PlatformBillingPage> {
  final _search = TextEditingController();
  Timer? _timer;
  String? _status;
  PlatformRecords? _data;
  String? _error;
  bool _loading = true;
  int _request = 0;
  bool get _payments => widget.payments;
  String get _name => _payments ? 'payments' : 'invoices';
  bool get _filtered => _search.text.isNotEmpty || _status != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PlatformBillingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.payments != _payments) {
      _data = null;
      _clear();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    _status = null;
    _load();
  }

  void _changed(String _) {
    _timer?.cancel();
    _request++;
    setState(() => _loading = true);
    _timer = Timer(const Duration(milliseconds: 300), () => _load());
  }

  Future<void> _load([int page = 1]) async {
    _timer?.cancel();
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await sl<PlatformApi>().records(
      '/$_name',
      page,
      limit: _pageSize,
      search: _search.text.trim(),
      status: _status,
    );
    if (!mounted || request != _request) return;
    result.match(
      (failure) => _error = failure.message,
      (response) => _data = response,
    );
    if (_error == null && page > 1 && _data!.data!.isEmpty) {
      return _load(page - 1);
    }
    setState(() => _loading = false);
  }

  Future<void> _details(_Row row) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _Details(row: row, payment: _payments),
    );
    if (mounted && changed == true) await _load(_data?.pagination?.page ?? 1);
  }

  @override
  Widget build(BuildContext context) {
    final meta = _data?.pagination;
    final counts = meta?.analytics?['counts'] as Map? ?? {};
    final rows = _data?.data ?? [];
    final page = meta?.page ?? 1;
    final first = (page - 1) * _pageSize;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 900;
        return Padding(
          padding: EdgeInsets.all(wide ? 24 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: TextFormFieldWidget(
                        controller: _search,
                        hasLabel: false,
                        maxLength: 120,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        hintText: _payments
                            ? 'Search company, reference or invoice'
                            : 'Search customer, quote, invoice or plan',
                        onChanged: _changed,
                      ),
                    ),
                  ),
                  if (_filtered)
                    IconButton(
                      tooltip: 'Clear filters',
                      icon: const Icon(Icons.filter_alt_off_outlined),
                      onPressed: _clear,
                    ),
                  IconButton(
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh),
                    onPressed: _loading ? null : () => _load(page),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final key in <String?>[
                      null,
                      ...counts.keys.cast<String>(),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          selectedColor: _navy,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: key == _status ? _navy : _line,
                          ),
                          labelStyle: _small.copyWith(
                            fontWeight: FontWeight.w600,
                            color: key == _status ? Colors.white : _muted,
                          ),
                          label: Text(
                            [
                              key == null ? 'All' : _label(key),
                              if (meta != null)
                                (key == null
                                    ? (meta.analytics?['all'] ?? meta.total)
                                    : counts[key]),
                            ].join('  '),
                          ),
                          selected: key == _status,
                          onSelected: (_) {
                            _status = key;
                            _load();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? _empty(
                        _error!,
                        Icons.cloud_off_outlined,
                        'Retry',
                        () => _load(page),
                      )
                    : rows.isEmpty
                    ? SingleChildScrollView(
                        child: EmptyStateWidget(
                          title: _filtered
                              ? 'No matching $_name'
                              : 'No $_name yet',
                          description: _filtered
                              ? 'Try changing your search or status filter.'
                              : _payments
                              ? 'Payments will appear here once submitted.'
                              : 'Invoices will appear here once created.',
                          icon: _payments
                              ? Icons.payments_outlined
                              : Icons.receipt_long_outlined,
                          action: TextButton(
                            onPressed: _filtered ? _clear : () => _load(),
                            child: Text(
                              _filtered ? 'Clear filters' : 'Refresh',
                            ),
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        child: SizedBox(
                          width: double.infinity,
                          child: DataTableWidget(
                            key: ValueKey('$_name-$page'),
                            rowsPerPage: _pageSize,
                            initialFirstRowIndex: first,
                            onPageChanged: (index) =>
                                _load(index ~/ _pageSize + 1),
                            sortAscending: true,
                            showEmptyRows: false,
                            columns: [
                              const DataColumn(
                                label: TableHeader(label: 'COMPANY'),
                              ),
                              DataColumn(
                                label: TableHeader(
                                  label: _payments
                                      ? 'REFERENCE'
                                      : 'INVOICE / QUOTE',
                                ),
                              ),
                              DataColumn(
                                label: TableHeader(
                                  label: _payments ? 'METHOD' : 'PLAN',
                                ),
                              ),
                              DataColumn(
                                label: TableHeader(
                                  label: _payments ? 'SUBMITTED' : 'CREATED',
                                ),
                              ),
                              const DataColumn(
                                label: TableHeader(label: 'STATUS'),
                              ),
                              const DataColumn(
                                label: TableHeader(label: 'AMOUNT'),
                                numeric: true,
                              ),
                              const DataColumn(
                                label: TableHeader(label: 'ACTIONS'),
                              ),
                            ],
                            dataSource: _BillingSource(
                              rows: rows,
                              first: first,
                              rowCount: meta?.total ?? rows.length,
                              payments: _payments,
                              onView: _details,
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _empty(
    String title,
    IconData icon,
    String action,
    VoidCallback retry,
  ) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: _muted, size: 34),
          const SizedBox(height: 12),
          Text(title, style: _strong, textAlign: TextAlign.center),
          TextButton(onPressed: retry, child: Text(action)),
        ],
      ),
    ),
  );
}

class _BillingSource extends DataTableSource {
  _BillingSource({
    required this.rows,
    required this.first,
    required this.rowCount,
    required this.payments,
    required this.onView,
  });

  final List<_Row> rows;
  final int first;
  final bool payments;
  final ValueChanged<_Row> onView;
  @override
  final int rowCount;
  @override
  bool get isRowCountApproximate => false;
  @override
  int get selectedRowCount => 0;

  @override
  DataRow? getRow(int index) {
    // PaginatedDataTable requests absolute indices. The API returns one page.
    final offset = index - first;
    if (offset < 0 || offset >= rows.length) return null;
    final row = rows[offset];
    final status = row['status'] as String;
    final reference = _reference(row);
    final String? related = payments
        ? (row['invoice']?['invoiceNumber'] ?? row['invoice']?['quoteNumber'])
        : row['invoiceNumber'] != null
        ? row['quoteNumber']
        : _label(row['type']);
    return DataRow.byIndex(
      index: index,
      onSelectChanged: (_) => onView(row),
      cells: [
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 210),
            child: TableValue(label: _company(row)),
          ),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tooltip(
                  message: reference,
                  child: TableValue(label: reference),
                ),
                if (related != null)
                  Text(
                    related,
                    style: _small,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ),
        DataCell(
          TableValue(
            label: payments
                ? _label(row['paymentMethod'] ?? row['provider'])
                : row['planNameSnapshot'],
          ),
        ),
        DataCell(
          TableValue(label: _date(row['submittedAt'] ?? row['createdAt'])),
        ),
        DataCell(
          TableStatusValue(label: _label(status), color: _statusColor(status)),
        ),
        DataCell(TableValue(label: _total(row))),
        DataCell(
          IconButton(
            tooltip: payments ? 'View payment' : 'View invoice',
            icon: const Icon(
              Icons.open_in_new_outlined,
              color: AppColors.textSecondary,
            ),
            onPressed: () => onView(row),
          ),
        ),
      ],
    );
  }
}

Color _statusColor(String status) => switch (status) {
  'VERIFIED' || 'PAID' => const Color(0xff126849),
  'PENDING' => const Color(0xff945305),
  'FAILED' || 'REJECTED' => const Color(0xffb42318),
  'PROCESSING' || 'REFUNDED' => const Color(0xff3158a8),
  _ => _muted,
};

Widget _badge(String status) {
  final color = _statusColor(status);
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      _label(status),
      style: _small.copyWith(color: color, fontWeight: FontWeight.w600),
    ),
  );
}

enum _Action {
  verify(
    'Verify payment',
    'Verify this manual payment and apply the associated billing rules?',
  ),
  reject(
    'Reject payment',
    'Reject this payment attempt? The company can submit another payment.',
  ),
  refund(
    'Mark refunded',
    'Confirm that the refund was already issued. This records the refund without transferring money.',
  ),
  cancel(
    'Cancel quote',
    'Cancel this quote and all pending or processing payments against it?',
  );

  const _Action(this.label, this.prompt);
  final String label;
  final String prompt;
}

class _Details extends StatefulWidget {
  const _Details({required this.row, required this.payment});
  final _Row row;
  final bool payment;
  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  final _reason = TextEditingController();
  _Action? _action;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final action = _action!;
    final id = widget.row['id'] as String;
    final reason = _reason.text.trim();
    if ((action == _Action.reject || action == _Action.refund) &&
        reason.isEmpty) {
      setState(() => _error = 'Enter a reason to continue.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (action == _Action.cancel) {
        final result = await sl<PlatformApi>().cancelInvoice(id);
        result.match((failure) => throw Exception(failure.message), (_) {});
      } else {
        final vm = sl<SubscriptionAdminViewModel>();
        try {
          switch (action) {
            case _Action.verify:
              await vm.verifyPayment(id);
            case _Action.reject:
              await vm.rejectPayment(id, reason);
            case _Action.refund:
              await vm.refundPayment(id, reason: reason);
            case _Action.cancel:
              break;
          }
        } finally {
          vm.dispose();
        }
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  void _select(_Action? action) {
    _reason.clear();
    setState(() {
      _error = null;
      _action = action;
    });
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final payment = widget.payment;
    final status = row['status'];
    final action = _action;
    final actions = [
      if (payment && status == 'PENDING' && row['provider'] == 'MANUAL') ...[
        _Action.reject,
        _Action.verify,
      ],
      if (payment && status == 'VERIFIED') _Action.refund,
      if (!payment && status == 'PENDING') _Action.cancel,
    ];
    final fields = <String, dynamic>{
      if (payment) ...{
        'Payment ID': row['id'],
        'Reference': row['transactionReference'],
        'Method': _label(row['paymentMethod'] ?? row['provider']),
        'Invoice': row['invoice']?['invoiceNumber'],
        'Quote': row['invoice']?['quoteNumber'],
        'Plan': row['invoice']?['planNameSnapshot'],
        'Submitted': _date(row['submittedAt']),
        if (row['paymentDate'] != null)
          'Payment date': _date(row['paymentDate']),
        for (final field in ['verified', 'rejected', 'refunded'])
          if (row['${field}At'] != null)
            _label(field): _date(row['${field}At']),
        'Reason': row['rejectionReason'] ?? row['failureReason'],
      } else ...{
        'Invoice': row['invoiceNumber'],
        'Quote': row['quoteNumber'],
        'Created': _date(row['createdAt']),
        if (row['issuedAt'] != null) 'Issued': _date(row['issuedAt']),
        if (row['dueDate'] != null) 'Due': _date(row['dueDate']),
        if (row['paidAt'] != null) 'Paid': _date(row['paidAt']),
        'GSTIN': row['customerGstin'],
        'Address': row['billingAddress'],
        'Plan': row['planNameSnapshot'],
        'Type': _label(row['type']),
        'Billing cycle': _label(row['billingCycle']),
        if (row['newFactoryCount'] == 0)
          'Billing': 'Per company'
        else
          'Factories': row['newFactoryCount'],
        'Period':
            "${_date(row['billingPeriodStart'])} – ${_date(row['billingPeriodEnd'])}",
        'Subtotal': _money(row, row['subtotal']),
        'Discount': _money(row, row['discountAmount']),
        'Taxable': _money(row, row['taxableAmount']),
        for (final tax in ['cgst', 'sgst', 'igst'])
          if ((num.tryParse("${row['${tax}Amount']}") ?? 0) > 0)
            tax.toUpperCase(): _money(row, row['${tax}Amount']),
        'Total tax': _money(row, row['totalTaxAmount']),
        'Total': _total(row),
      },
      if (row['notes'] != row['rejectionReason']) 'Notes': row['notes'],
    };
    return PopScope(
      canPop: !_busy,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: ResponsiveHelper.dialogInsets(
          context,
          fallback: const EdgeInsets.all(16),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                DialogHeaderWidget(
                  title: payment
                      ? 'Payment details'
                      : row['invoiceNumber'] == null
                      ? 'Quote details'
                      : 'Invoice details',
                  onClose: () {
                    if (!_busy) Navigator.pop(context);
                  },
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightNeutral,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(_company(row), style: _strong)),
                          _badge(status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(_total(row), style: _strong.copyWith(fontSize: 22)),
                      if (action != null)
                        SelectableText(_reference(row), style: _small),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (action == null) ...[
                  for (final entry in fields.entries)
                    if (entry.value != null && entry.value != '')
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(entry.key, style: _small),
                            ),
                            Expanded(
                              flex: 3,
                              child: SelectableText(
                                '${entry.value}',
                                style: _strong,
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      ),
                  if (!payment && (row['payments'] as List).isNotEmpty) ...[
                    const Divider(),
                    const Text('Payment history', style: _strong),
                    for (final item in row['payments'])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "${_date(item['submittedAt'])} · ${_total(item)}\n${item['transactionReference'] ?? item['id']}",
                                style: _small,
                              ),
                            ),
                            _badge(item['status']),
                          ],
                        ),
                      ),
                  ],
                ] else ...[
                  Text(action.prompt),
                  if (action == _Action.reject || action == _Action.refund)
                    TextFormFieldWidget(
                      controller: _reason,
                      labelText: 'Reason',
                      isRequired: true,
                    ),
                  if (_error != null)
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (action != null)
                        TextButton(
                          onPressed: _busy ? null : () => _select(null),
                          child: const Text('Back'),
                        ),
                      for (final option in action == null ? actions : [action])
                        (option == _Action.verify
                            ? ButtonWidget.primary
                            : ButtonWidget.danger)(
                          label: _busy ? 'Saving…' : option.label,
                          onPressed: _busy
                              ? null
                              : action == null
                              ? () => _select(option)
                              : _submit,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
