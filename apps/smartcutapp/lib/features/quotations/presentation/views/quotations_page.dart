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

part 'quotation_form.dart';
part 'quotation_detail.dart';
part 'quotation_item_editor.dart';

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
  if (parts.length > 2 || int.tryParse(parts.first) == null) return '—';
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

class _QuotationState extends BaseState<QuotationsPage> with _Fields {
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
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      key: const PageStorageKey('quotation-list'),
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
                          ...listing(context, vm),
                        ],
                      ),
                    ),
                  ),
                  if (vm.busy) const LinearProgressIndicator(),
                ],
              ),
            ),
          );
        },
      );

  Future<void> openDetail(String id) async {
    await QuotationDetailRoute(id: id).push<void>(context);
    if (mounted) await vm.run(vm.overview);
  }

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
      await openDetail(saved['id']);
    }
  }

  Widget editorPage() {
    if (vm.editing) return _QuotationForm(vm: vm);
    return Scaffold(
      body: Center(
        child: vm.busy
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.error ?? 'Could not load quotation form'),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Cancel'),
                  ),
                  ButtonWidget.secondary(
                    compact: true,
                    label: 'Retry',
                    onPressed: loadEditor,
                  ),
                ],
              ),
      ),
    );
  }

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
                dataSource: _Rows(vm, compact, openEditor, openDetail),
              ),
            );
          },
        ),
    ];
  }
}

class _Rows extends DataTableSource {
  _Rows(this.vm, this.compact, this.edit, this.openDetail);
  final ValueChanged<String> edit, openDetail;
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
    void view() => openDetail(q.id);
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
    this.onClear,
    this.validator,
    this.focusNode,
  });
  final String label, text;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final bool wide, number;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap, onClear;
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
  Widget build(BuildContext context) => _labeled(
    widget.label,
    TextFormFieldWidget(
      hasLabel: false,
      controller: controller,
      focusNode: widget.focusNode,
      validator: widget.validator,
      labelText: widget.label,
      maxLines: widget.wide ? 3 : 1,
      onTap: widget.onTap,
      readOnly: widget.onTap != null,
      prefixIcon: widget.onClear != null
          ? IconButton(
              tooltip: "Remove validity",
              onPressed: widget.onClear,
              icon: const Icon(Icons.close, size: 16),
            )
          : widget.onTap != null
          ? const Icon(Icons.calendar_month_outlined, size: 18)
          : null,
      keyboardType: widget.number
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      onChanged: widget.onChanged,
    ),
  );
}
