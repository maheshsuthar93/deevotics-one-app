import 'dart:async';

import 'package:go_router/go_router.dart';

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:deevotics_one/core/auth/company_access.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../../../../core/core_injection.dart';
import '../../data/quotation_repository.dart';
import '../view_models/quotation_view_model.dart';

const statuses = [
  'All Status',
  'Draft',
  'Sent',
  'Approved',
  'Rejected',
  'Expired',
  'Cancelled',
  'Converted',
];
String statusLabel(String s) => s[0] + s.substring(1).toLowerCase();
String money(dynamic value) {
  if (value == null) return '—';
  final parts = value.toString().split('.');
  final whole = NumberFormat.decimalPattern('en_IN')
      .format(int.parse(parts.first));
  return '₹$whole.${parts.length == 1 ? '00' : parts.last.padRight(2, '0')}';
}

String displayDay(dynamic v) =>
    v == null ? '—' : DateTime.parse(v).toDdMMMyyyy();
Widget badge(String status) => TableStatusValue(
  label: statusLabel(status),
  color: AppColors.statusColor(status),
);

class QuotationsPage extends BaseStatefulScreen {
  const QuotationsPage({super.key}) : isEditor = false, draftId = null;
  const QuotationsPage.editor({super.key, this.draftId}) : isEditor = true;
  final bool isEditor;
  final String? draftId;
  @override
  BaseState<QuotationsPage> createState() => _QuotationState();
}

class _QuotationState extends BaseState<QuotationsPage> {
  final editorFormKey = GlobalKey<FormState>();
  final search = TextEditingController();
  late final vm = sl<QuotationViewModel>();
  Timer? debounce;
  @override
  void initState() {
    super.initState();
    if (widget.isEditor) {
      loadEditor();
    } else {
      vm.run(vm.overview);
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) =>
      ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          if (widget.isEditor) return editorPage();
          final q = vm.detail;
          return PopScope(
            canPop: q == null,
            onPopInvokedWithResult: (popped, _) {
              if (!popped && !vm.busy) vm.back();
            },
            child: Scaffold(
              backgroundColor: AppColors.backgroundColor,
              body: SafeArea(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: SingleChildScrollView(
                        key: ValueKey(q?['id'] ?? 'list'),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (vm.error != null)
                              Text(
                                vm.error!,
                                style: AppTextStyle.bodySmall.copyWith(
                                  color: AppColors.errorColor,
                                ),
                              ),
                            if (q == null)
                              ...listing(context, vm)
                            else
                              ...details(context, vm, q),
                          ],
                        ),
                      ),
                    ),
                    if (vm.busy) ...[
                      if (q != null)
                        const ModalBarrier(
                          dismissible: false,
                          color: Colors.transparent,
                        ),
                      const LinearProgressIndicator(),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      );

  void loadEditor() => vm.run(() async {
    final id = widget.draftId;
    final source = id == null ? null : await vm.repo.read(id);
    if (source != null && source['status'] != 'DRAFT') {
      vm.error = 'Only draft quotations can be edited.';
      return;
    }
    final options = await vm.repo.read('options');
    if (!mounted) return;
    vm.options = options;
    vm.edit(source);
  });

  Future<void> openEditor([String? id]) async {
    final saved = id == null
        ? await const CreateQuotationRoute().push<Json>(context)
        : await EditQuotationRoute(id: id).push<Json>(context);
    if (mounted && saved != null) {
      vm.detail = saved;
      vm.refresh();
    }
  }

  Widget editorPage() {
    void close() => context.pop(vm.detail);
    return PopScope(
      canPop: !vm.busy,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: vm.options.isEmpty
                ? Center(
                    child: vm.busy
                        ? const CircularProgressIndicator()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(vm.error ?? 'Could not load quotation form'),
                              TextButton(
                                onPressed: close,
                                child: const Text('Cancel'),
                              ),
                              ButtonWidget.secondary(
                                compact: true,
                                label: 'Retry',
                                onPressed: loadEditor,
                              ),
                            ],
                          ),
                  )
                : editorBody(editorFormKey, close),
          ),
        ),
      ),
    );
  }

  Widget editorBody(GlobalKey<FormState> key, VoidCallback close) {
    if (!vm.editing) return const SizedBox.shrink();
    return Column(
      children: [
        if (vm.busy) const LinearProgressIndicator(),
        Expanded(
          child: AbsorbPointer(
            absorbing: vm.busy,
            child: SingleChildScrollView(
              child: Form(
                key: key,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: editor(vm),
                ),
              ),
            ),
          ),
        ),
        if (vm.error != null)
          Text(
            vm.error!,
            style: AppTextStyle.bodySmall.copyWith(color: AppColors.errorColor),
          ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: wrap([
            ButtonWidget.secondary(
              compact: true,
              label: 'Cancel',
              onPressed: vm.busy ? null : close,
            ),
            ButtonWidget.primary(
              compact: true,
              label: 'Save draft',
              icon: Icons.save_outlined,
              iconPosition: IconPosition.left,
              onPressed: vm.busy || vm.preview == null
                  ? null
                  : () async {
                      if (key.currentState?.validate() != true) return;
                      await vm.save();
                      if (mounted && !vm.editing) close();
                    },
            ),
          ]),
        ),
      ],
    );
  }

  Widget wrap(List<Widget> children) => Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
  Widget grid(List<Widget> children) => LayoutBuilder(
    builder: (context, box) {
      final available = (box.maxWidth / 270).floor().clamp(1, 4);
      final columns = children.length == 4 && available == 3 ? 2 : available;
      return Wrap(
        spacing: 12,
        runSpacing: 16,
        children: [
          for (final child in children)
            SizedBox(
              key: child.key,
              width: (box.maxWidth - 12 * (columns - 1)) / columns,
              child: child,
            ),
        ],
      );
    },
  );
  Widget heading(String text) => Text(
    text,
    style: AppTextStyle.labelLarge.bold.copyWith(color: AppColors.textPrimary),
  );
  Widget card(List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surfaceColor,
      borderRadius: BorderRadius.circular(AppSize.borderRadius),
      border: Border.all(color: AppColors.borderColor),
    ),
    child: Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  Widget field(
    Json data,
    String key,
    String label,
    VoidCallback update, {
    bool wide = false,
    bool number = false,
  }) => _Input(
    key: ValueKey('$key-$label'),
    text: data[key]?.toString() ?? '',
    label: label,
    wide: wide,
    number: number,
    onChanged: (v) {
      if (v.isEmpty) {
        data.remove(key);
      } else {
        data[key] = v;
      }
      update();
    },
  );
  Widget select(
    Json data,
    String key,
    String label,
    Map<String, String> choices,
    VoidCallback update, {
    bool optional = false,
  }) {
    final values = {if (optional) '': 'None', ...choices};
    return AutoCompleteWidget<String>(
      key: ValueKey('$key-${data[key]}'),
      labelText: label,
      hintText: 'Select ${label.toLowerCase()}',
      options: values.keys.toList(),
      validator: (text) {
        if (optional && (text ?? '').isEmpty && data[key] == null) return null;
        if (text != values[data[key]] &&
            !(optional && data[key] == null && text == 'None')) {
          return 'Choose an option from the list';
        }
        return null;
      },
      initialValue: values[data[key]],
      displayStringForOption: (v) => values[v] ?? '',
      onChanged: (text) {
        if (optional && text.isEmpty) {
          data.remove(key);
          update();
        }
      },
      onSelected: (v) {
        if (v.isEmpty) {
          data.remove(key);
        } else {
          data[key] = v;
        }
        update();
      },
    );
  }

  Map<String, String> names(List<Json> choices) => {
    for (final e in choices) e['id']: e['name'],
  };
  Map<String, String> labels(List<String> choices) => {
    for (final e in choices) e: e,
  };
  Widget date(Json data, String key, String label, VoidCallback update) =>
      _Input(
        key: ValueKey(key),
        label: label,
        text: data[key] == null ? '' : displayDay(data[key]),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: DateTime.tryParse(data[key] ?? '') ?? DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime(2200),
          );
          if (mounted && picked != null) {
            data[key] = day(picked);
            update();
          }
        },
      );
  List<Widget> listing(BuildContext context, QuotationViewModel vm) {
    final f = vm.filters;
    final stats = vm.stats;
    final counts = stats['counts'] ?? {};
    return [
      RecordListToolbar(
        title: 'Quotations',
        subtitle:
            'Manage quotations across your ${AppBrand.product} workspace.',
        description: 'Track pricing, customer approvals, and validity dates.',
        action: ButtonWidget.primary(
          compact: true,
          label: 'Create quotation',
          icon: Icons.add,
          iconPosition: IconPosition.left,
          onPressed: vm.busy ? null : () => openEditor(),
        ),
        searchController: search,
        searchHint: 'Search by quotation, customer or project...',
        onSearchChanged: (value) {
          debounce?.cancel();
          debounce = Timer(const Duration(milliseconds: 300), () {
            f['search'] = value.trim();
            vm.search();
          });
        },
        statusOptions: statuses,
        selectedStatus: f['status'] == null
            ? statuses.first
            : statusLabel(f['status']),
        onStatusChanged: (v) {
          if (v == statuses.first) {
            f.remove('status');
          } else {
            f['status'] = v.toUpperCase();
          }
          vm.search();
        },
        onClear: () {
          debounce?.cancel();
          search.clear();
          f.clear();
          vm.search();
        },
      ),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(
          'More filters and sorting',
          style: AppTextStyle.labelSmall.medium,
        ),
        childrenPadding: const EdgeInsets.only(bottom: 16),
        children: [
          grid([
            select(
              f,
              'customerId',
              'Customer',
              names(vm.choices('customers')),
              () {
                f.remove('projectId');
                vm.search();
              },
              optional: true,
            ),
            select(
              f,
              'projectId',
              'Project',
              names(vm.choices('projects', f['customerId'])),
              vm.search,
              optional: true,
            ),
            date(f, 'from', 'From', vm.search),
            date(f, 'to', 'To', vm.search),
            select(f, 'sort', 'Sort by', {
              'quotationNo': 'Number',
              'totalAmount': 'Amount',
              'quotationDate': 'Quotation date',
              'createdAt': 'Created',
            }, vm.search),
            select(f, 'direction', 'Direction', {
              'asc': 'Ascending',
              'desc': 'Descending',
            }, vm.search),
          ]),
        ],
      ),
      grid([
        for (final metric in [
          ('Total quotations', stats['total'], AppColors.primaryColor),
          ('Draft', counts['DRAFT'], AppColors.textSecondary),
          ('Sent', counts['SENT'], AppColors.infoColor),
          ('Approved', counts['APPROVED'], AppColors.successColor),
        ])
          BoxSection(
            label: metric.$1,
            value: '${metric.$2 ?? 0}',
            borderColor: metric.$3,
          ),
      ]),
      const SizedBox(height: 16),
      if (vm.busy && vm.rows.isEmpty)
        const Center(child: CircularProgressIndicator())
      else
        LayoutBuilder(
          builder: (context, box) {
            final compact = box.maxWidth < 850;
            return AbsorbPointer(
              absorbing: vm.busy,
              child: DataTableWidget(
                key: ValueKey(vm.page),
                sortAscending: f['direction'] != 'desc',
                showEmptyRows: false,
                initialFirstRowIndex: (vm.page - 1) * QuotationViewModel.limit,
                rowsPerPage: QuotationViewModel.limit,
                onPageChanged: (index) {
                  vm.page = index ~/ QuotationViewModel.limit + 1;
                  vm.run(vm.load);
                },
                columns: [
                  for (final label in [
                    'QUOTATION',
                    'CUSTOMER / PROJECT',
                    'STATUS',
                    if (!compact) ...['ISSUED', 'VALID THROUGH'],
                    'AMOUNT',
                    'ACTION',
                  ])
                    DataColumn(label: TableHeader(label: label)),
                ],
                dataSource: _Rows(vm, compact, openEditor),
              ),
            );
          },
        ),
    ];
  }

  List<Widget> discount(Json d, QuotationViewModel vm) => [
    select(
      d,
      'discountType',
      'Discount',
      labels(['NONE', 'PERCENTAGE', 'FIXED']),
      () {
        d['discountValue'] = '0';
        vm.changed();
      },
    ),
    if (d['discountType'] != 'NONE')
      field(
        d,
        'discountValue',
        d['discountType'] == 'FIXED' ? 'Discount (₹)' : 'Discount (%)',
        vm.changed,
        number: true,
      ),
  ];
  List<Widget> editor(QuotationViewModel vm) {
    final d = vm.draft;
    return [
      card([
        heading('Quotation details'),
        grid([
          select(
            d,
            'customerId',
            'Customer',
            names(vm.choices('customers')),
            () {
              d.remove('projectId');
              vm.changed();
            },
          ),
          if (d['customerId'] != null)
            select(
              d,
              'projectId',
              'Project (optional)',
              names(vm.choices('projects', d['customerId'])),
              vm.changed,
              optional: true,
            ),
          date(d, 'quotationDate', 'Quotation date', vm.changed),
          date(d, 'validUntil', 'Valid through', vm.changed),
          if (d['validUntil'] != null)
            TextButton(
              onPressed: () {
                d.remove('validUntil');
                vm.changed();
              },
              child: const Text('Remove validity'),
            ),
        ]),
      ]),
      for (final (index, item) in vm.items.indexed)
        KeyedSubtree(key: ObjectKey(item), child: line(vm, item, index)),
      Align(
        alignment: Alignment.centerLeft,
        child: ButtonWidget.secondary(
          compact: true,
          onPressed: () {
            vm.items.add(vm.line());
            vm.changed();
          },
          icon: Icons.add,
          iconPosition: IconPosition.left,
          label: 'Add item',
        ),
      ),
      card([
        heading('Additional quotation discount'),
        grid(discount(d, vm)),
        Material(
          color: AppColors.surfaceColor,
          child: SwitchListTile(
            title: Text(
              d['interstate']
                  ? 'Interstate • IGST'
                  : 'Intrastate • CGST and SGST',
            ),
            value: d['interstate'],
            onChanged: (v) {
              d['interstate'] = v;
              vm.changed();
            },
          ),
        ),
        if (vm.preview != null)
          summary(vm.preview!)
        else
          Text(vm.previewError ?? 'Calculating totals…'),
        field(d, 'notes', 'Notes', vm.changed, wide: true),
        field(
          d,
          'termsAndConditions',
          'Terms and conditions',
          vm.changed,
          wide: true,
        ),
      ]),
    ];
  }

  Widget line(QuotationViewModel vm, Json i, int n) {
    final running = ['RFT', 'METER'].contains(i['unit']);
    final measured = running || ['SQFT', 'SQM'].contains(i['unit']);
    void move(int to) {
      vm.items.insert(to, vm.items.removeAt(n));
      vm.changed();
    }

    return card([
      wrap([
        heading('Item ${n + 1}'),
        IconButton(
          tooltip: 'Move up',
          onPressed: n == 0 ? null : () => move(n - 1),
          icon: const Icon(Icons.arrow_upward, size: 18),
        ),
        IconButton(
          tooltip: 'Move down',
          onPressed: n + 1 == vm.items.length ? null : () => move(n + 1),
          icon: const Icon(Icons.arrow_downward, size: 18),
        ),
        IconButton(
          tooltip: 'Remove',
          color: AppColors.errorColor,
          onPressed: vm.items.length == 1
              ? null
              : () {
                  vm.items.removeAt(n);
                  vm.changed();
                },
          icon: const Icon(Icons.delete_outline, size: 18),
        ),
      ]),
      grid([
        field(i, 'name', 'Item name', vm.changed),
        select(
          i,
          'unit',
          'Pricing unit',
          labels(['PCS', 'SET', 'SQFT', 'SQM', 'RFT', 'METER', 'LUMPSUM']),
          () {
            i.remove('measurement');
            i.remove('length');
            vm.changed();
          },
        ),
        field(i, 'quantity', 'Physical quantity', vm.changed, number: true),
        if (i['unit'] != 'LUMPSUM')
          for (final k in ['width', 'height', 'depth', if (running) 'length'])
            field(i, k, '${statusLabel(k)} (mm)', vm.changed, number: true),
        if (measured)
          field(
            i,
            'measurement',
            'Manual ${i['unit']} / item',
            vm.changed,
            number: true,
          ),
        field(
          i,
          'unitPrice',
          i['unit'] == 'LUMPSUM' ? 'Fixed price (₹)' : 'Unit price (₹)',
          vm.changed,
          number: true,
        ),
        ...discount(i, vm),
        field(i, 'taxRate', 'GST (%)', vm.changed, number: true),
      ]),
      if (measured)
        Text(
          'Leave manual measurement empty to calculate from ${running ? 'length or width' : 'width × height'}.',
        ),
      field(i, 'description', 'Description', vm.changed, wide: true),
      if (vm.preview != null) amounts(vm.preview!['items'][n]),
    ]);
  }

  Widget info(String label, dynamic value) => ItemSectionWidget(
    label: label,
    value: value?.toString() ?? '—',
    maxLines: 3,
  );
  Widget amounts(Json i) => Column(
    spacing: 8,
    children: [
      info('Measurement', "${i['measurement']} ${i['unit']}"),
      info(
        'Billable',
        "${i['billableQuantity']} ${i['unit']} × ${money(i['unitPrice'])}",
      ),
      info(
        'Discounts',
        "${money(i['discountAmount'])} + ${money(i['allocatedDiscount'])}",
      ),
      info('GST', "${i['taxRate']}%   ${money(i['taxAmount'])}"),
      info('Item total', money(i['totalAmount'])),
    ],
  );
  Widget summary(Json q) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      heading('Pricing summary'),
      for (final e in {
        'subtotal': 'Subtotal',
        'itemDiscounts': 'Item discounts',
        'discountAmount': 'Quotation discount',
        'taxableAmount': 'Taxable amount',
        if (q['interstate'] == true)
          'igstAmount': 'IGST'
        else ...{
          'cgstAmount': 'CGST',
          'sgstAmount': 'SGST',
        },
      }.entries)
        info(e.value, money(q[e.key])),
      const Divider(),
      ItemSectionWidget(
        label: 'Grand total',
        value: money(q['totalAmount']),
        valueStyle: AppTextStyle.titleSmall.bold,
      ),
    ],
  );
  List<Widget> details(BuildContext context, QuotationViewModel vm, Json q) {
    final s = q['status'], c = q['customer'];
    final actions = {
      'duplicate': 'Duplicate',
      if (s == 'DRAFT') ...{
        'send': 'Mark as sent',
        if (vm.admin) 'delete': 'Delete draft',
      },
      if (s == 'SENT') ...{'approve': 'Approve', 'reject': 'Reject'},
      if (s == 'APPROVED' && companyAccess.allows('orders'))
        'convert-to-order': 'Convert to order',
      if (['DRAFT', 'SENT', 'APPROVED'].contains(s))
        'cancel': 'Cancel quotation',
    };
    void document(String action) => vm.run(() async {
      final bytes = await vm.repo.pdf(q['id']);
      final name = "${q['quotationNo']}.pdf";
      if (action == 'Print') {
        await Printing.layoutPdf(name: name, onLayout: (_) => bytes);
      } else if (action == 'Share') {
        await Printing.sharePdf(bytes: bytes, filename: name);
      } else {
        await FilePicker.saveFile(
          fileName: name,
          bytes: bytes,
          mimeType: 'application/pdf',
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
      }
    });
    const destructive = {
      'reject': Icons.block,
      'cancel': Icons.cancel_outlined,
      'delete': Icons.delete_outline,
    };
    PopupMenuItem<String> menuItem(String key, IconData icon) {
      final color = destructive.containsKey(key)
          ? AppColors.errorColor
          : AppColors.textPrimary;
      return PopupMenuItem(
        value: key,
        child: Row(
          spacing: 12,
          children: [
            Icon(icon, size: 18, color: color),
            Flexible(
              child: Text(
                actions[key] ?? key,
                style: AppTextStyle.labelLarge.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    }

    return [
      wrap([
        IconButton(
          tooltip: 'Back to quotations',
          onPressed: vm.back,
          icon: const Icon(Icons.arrow_back),
        ),
        heading(q['quotationNo']),
        badge(s),
      ]),
      const SizedBox(height: 16),
      wrap([
        if (s == 'DRAFT')
          ButtonWidget.primary(
            compact: true,
            onPressed: () => openEditor(q['id']),
            label: 'Edit',
            icon: Icons.edit_outlined,
            iconPosition: IconPosition.left,
          ),
        if (q['order'] != null && companyAccess.allows('orders'))
          ButtonWidget.primary(
            compact: true,
            onPressed: () =>
                OrderDetailPageRoute(orderId: q['order']['id']).go(context),
            label: 'View ${q['order']['orderCode']}',
          ),
        for (final a in actions.entries)
          if (a.key == 'send')
            ButtonWidget.secondary(
              compact: true,
              label: a.value,
              onPressed: () => confirm(context, vm, a),
            )
          else if (a.key == 'approve' || a.key == 'convert-to-order')
            ButtonWidget.primary(
              compact: true,
              label: a.value,
              onPressed: () => confirm(context, vm, a),
            ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            IconButton.outlined(
              tooltip: 'Download PDF',
              icon: const Icon(Icons.file_download_outlined, size: 20),
              onPressed: vm.busy ? null : () => document('Download PDF'),
            ),
            PopupMenuButton<String>(
              tooltip: 'More actions',
              position: PopupMenuPosition.under,
              enabled: !vm.busy,
              icon: const Icon(Icons.more_horiz),
              onSelected: (key) {
                if (actions.containsKey(key)) {
                  confirm(context, vm, MapEntry(key, actions[key]!));
                } else {
                  document(key);
                }
              },
              itemBuilder: (_) => [
                menuItem('Print', Icons.print_outlined),
                menuItem('Share', Icons.share_outlined),
                menuItem('duplicate', Icons.copy_outlined),
                if (actions.keys.any(destructive.containsKey))
                  const PopupMenuDivider(),
                for (final key in destructive.keys)
                  if (actions.containsKey(key))
                    menuItem(key, destructive[key]!),
              ],
            ),
          ],
        ),
      ]),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, box) {
          final customer = card([
            heading('Customer information'),
            info('Name', c['name']),
            info('Phone', c['phone']),
            info('Email', c['email']),
            info('Address', c['address']),
          ]);
          final quotation = card([
            heading('Quotation information'),
            info('Project', q['project']?['name']),
            info('Issued', displayDay(q['quotationDate'])),
            info('Valid through', displayDay(q['validUntil'])),
            info('Total', money(q['totalAmount'])),
          ]);
          return box.maxWidth < 720
              ? Column(spacing: 16, children: [customer, quotation])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    Expanded(child: customer),
                    Expanded(child: quotation),
                  ],
                );
        },
      ),
      for (final i in q['items']) ...[
        const SizedBox(height: 16),
        card([
          heading("${i['quantity']} × ${i['name']}"),
          if (i['description'] != null)
            Text(i['description'], style: AppTextStyle.bodySmall),
          for (final k in ['width', 'height', 'depth', 'length'])
            if (i[k] != null) info(statusLabel(k), "${i[k]} mm"),
          amounts(i),
        ]),
      ],
      const SizedBox(height: 16),
      card([
        summary(q),
        for (final k in ['notes', 'termsAndConditions'])
          if (q[k] != null) ...[
            heading(k == 'notes' ? 'Notes' : 'Terms and conditions'),
            Text(q[k], style: AppTextStyle.bodySmall),
          ],
      ]),
    ];
  }

  Future<void> confirm(
    BuildContext context,
    QuotationViewModel vm,
    MapEntry<String, String> action,
  ) async {
    final data = <String, dynamic>{};
    final convert = action.key == 'convert-to-order';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text('${action.value}?'),
          content: convert
              ? select(
                  data,
                  'factoryId',
                  'Factory',
                  names(vm.choices('factories')),
                  () => set(() {}),
                )
              : Text(vm.detail!['quotationNo']),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Back'),
            ),
            if (['delete', 'cancel', 'reject'].contains(action.key))
              ButtonWidget.danger(
                compact: true,
                label: action.value,
                onPressed: () => Navigator.pop(ctx, true),
              )
            else
              ButtonWidget.primary(
                compact: true,
                onPressed: convert && data.isEmpty
                    ? null
                    : () => Navigator.pop(ctx, true),
                label: action.value,
              ),
          ],
        ),
      ),
    );
    if (ok == true) await vm.act(action.key, data['factoryId']);
  }
}

class _Rows extends DataTableSource {
  _Rows(this.vm, this.compact, this.edit);
  final ValueChanged<String> edit;
  final QuotationViewModel vm;
  final bool compact;
  @override
  int get rowCount => vm.total;
  @override
  bool get isRowCountApproximate => false;
  @override
  int get selectedRowCount => 0;
  @override
  DataRow? getRow(int index) {
    final offset = index - (vm.page - 1) * QuotationViewModel.limit;
    if (offset < 0 || offset >= vm.rows.length) return null;
    final q = vm.rows[offset];
    void view() => vm.open(q.id);
    return DataRow.byIndex(
      index: index,
      onSelectChanged: (_) => view(),
      cells: [
        DataCell(TableValue(label: q.quotationNo)),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(q.customer['name'], style: AppTextStyle.labelSmall.semiBold),
              Text(
                q.project?['name'] ?? '—',
                style: AppTextStyle.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        DataCell(badge(q.status)),
        if (!compact) ...[
          DataCell(TableValue(label: displayDay(q.quotationDate))),
          DataCell(TableValue(label: displayDay(q.validUntil))),
        ],
        DataCell(TableValue(label: money(q.totalAmount))),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'View quotation',
                onPressed: view,
                icon: const Icon(
                  Icons.open_in_new_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ),
              if (q.status == 'DRAFT')
                IconButton(
                  tooltip: 'Edit draft',
                  onPressed: () => edit(q.id),
                  icon: const Icon(
                    Icons.edit,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Input extends StatefulWidget {
  const _Input({
    super.key,
    required this.label,
    required this.text,
    this.wide = false,
    this.number = false,
    this.onChanged,
    this.onTap,
  });
  final String label, text;
  final bool wide, number;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  late final controller = TextEditingController(text: widget.text);
  @override
  void didUpdateWidget(_Input oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (controller.text != widget.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && controller.text != widget.text) {
          controller.text = widget.text;
        }
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextFormFieldWidget(
    controller: controller,
    labelText: widget.label,
    maxLines: widget.wide ? 3 : 1,
    onTap: widget.onTap,
    readOnly: widget.onTap != null,
    prefixIcon: widget.onTap != null
        ? const Icon(Icons.calendar_month_outlined, size: 18)
        : null,
    keyboardType: widget.number
        ? const TextInputType.numberWithOptions(decimal: true)
        : null,
    onChanged: widget.onChanged,
  );
}
