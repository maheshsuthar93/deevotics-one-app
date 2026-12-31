part of 'quotations_page.dart';

mixin _Fields<T extends StatefulWidget> on State<T> {
  Widget field(
    Json data,
    String key,
    String label,
    VoidCallback update, {
    bool wide = false,
    bool number = false,
    FormFieldValidator<String>? validator,
    FocusNode? focusNode,
  }) => _Input(
    key: ValueKey('$key-$label'),
    text: data[key]?.toString() ?? '',
    label: label,
    wide: wide,
    validator:
        validator ??
        (wide
            ? (v) => (v ?? '').trim().length > 4000
                  ? 'Maximum 4000 characters'
                  : null
            : null),
    focusNode: focusNode,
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
    bool showAll = false,
  }) {
    final values = {if (optional) '': 'None', ...choices};
    return _labeled(
      label,
      AutoCompleteWidget<String>(
        hasLabel: false,
        key: ValueKey('$key-${data[key]}'),
        labelText: label,
        hintText: 'Select ${label.toLowerCase()}',
        options: values.keys.toList(),
        filterFn: showAll ? (_, _) => true : null,
        validator: (text) {
          if (optional && (text ?? '').isEmpty && data[key] == null) {
            return null;
          }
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
          if (data[key] == v) return;
          if (v.isEmpty) {
            data.remove(key);
          } else {
            data[key] = v;
          }
          update();
        },
      ),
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
        onClear: key == 'validUntil' && data[key] != null
            ? () {
                data.remove(key);
                update();
              }
            : null,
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

  Widget discounts(Json d, VoidCallback update) => _pair([
    select(
      d,
      'discountType',
      'Discount',
      const {'NONE': 'None', 'FIXED': 'Fixed', 'PERCENTAGE': 'Percentage'},
      () {
        d['discountValue'] = '0';
        update();
      },
      showAll: true,
    ),
    if (d['discountType'] != 'NONE')
      field(
        d,
        'discountValue',
        d['discountType'] == 'FIXED' ? 'Discount (₹)' : 'Discount (%)',
        update,
        number: true,
        validator: (v) =>
            _numeric(v, percent: d['discountType'] == 'PERCENTAGE'),
      ),
  ]);
}

String? _numeric(
  String? value, {
  bool positive = false,
  bool percent = false,
  int scale = 2,
}) {
  final text = value ?? '';
  if (text.isEmpty) return 'Required';
  if (!RegExp(r'^\d{1,9}(?:\.\d{1,' + scale.toString() + r'})?$')
      .hasMatch(text)) {
    return 'Up to $scale decimals';
  }
  if (positive && double.parse(text) <= 0) return 'Must be positive';
  if (percent && double.parse(text) > 100) return 'Maximum 100%';
  return null;
}

Widget _pair(List<Widget> children) => LayoutBuilder(
  builder: (context, c) {
    final minWidth = MediaQuery.textScalerOf(context).scale(11) * 11.5;
    if (c.maxWidth < minWidth * children.length + 12 * (children.length - 1)) {
      return _stack(children);
    }
    return Row(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final w in children) Expanded(child: w)],
    );
  },
);
Widget _stack(List<Widget> children, {double gap = 12}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: children,
);
Widget _title(String s) =>
    Text(s, style: AppTextStyle.titleSmall.bold.copyWith(fontSize: 16));
Widget _hint(String s) => Text(
  s,
  style: AppTextStyle.bodyXSmall.copyWith(color: AppColors.textSecondary),
);
Widget _panel(Widget child, {double padding = 16, bool soft = false}) =>
    Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: soft ? AppColors.backgroundColor : AppColors.surfaceColor,
        border: Border.all(color: AppColors.borderColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
Widget _fold(
  String title,
  String note,
  List<Widget> children, {
  bool open = false,
}) => _panel(
  ExpansionTile(
    key: PageStorageKey(title),
    initiallyExpanded: open,
    maintainState: true,
    shape: const Border(),
    collapsedShape: const Border(),
    tilePadding: const EdgeInsets.symmetric(horizontal: 12),
    childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    title: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(title, style: AppTextStyle.labelLarge.bold),
        _hint(note),
      ],
    ),
    children: [_stack(children)],
  ),
  padding: 0,
);
Widget _footer(Widget child) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  decoration: const BoxDecoration(
    color: AppColors.surfaceColor,
    border: Border(top: BorderSide(color: AppColors.borderColor)),
  ),
  child: child,
);
Widget _amount(String label, dynamic value, {bool discount = false}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      Expanded(child: _hint(label)),
      const SizedBox(width: 6),
      Flexible(
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            money(value),
            textAlign: TextAlign.end,
            style: AppTextStyle.labelSmall.bold.copyWith(
              color: discount && (num.tryParse(value.toString()) ?? 0) > 0
                  ? AppColors.successColor
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    ],
  ),
);
Widget _total(dynamic value, {bool large = false}) => Text(
  money(value),
  style: (large ? AppTextStyle.titleLarge : AppTextStyle.titleSmall).bold
      .copyWith(color: AppColors.primaryColor),
);
Future<bool> _confirm(
  BuildContext context,
  String title,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ButtonWidget.danger(
            compact: true,
            label: action,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    ) ??
    false;

bool _validate(GlobalKey<FormState> key) {
  final errors = key.currentState!.validateGranularly();
  if (errors.isEmpty) return true;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final first = errors.first;
    if (!first.mounted) return;
    Scrollable.ensureVisible(first.context, alignment: 0.2);
  });
  return false;
}

class _QuotationForm extends StatefulWidget {
  const _QuotationForm({required this.vm});
  final QuotationViewModel vm;
  @override
  State<_QuotationForm> createState() => _QuotationFormState();
}

class _QuotationFormState extends State<_QuotationForm> with _Fields {
  QuotationViewModel get vm => widget.vm;
  Json get d => vm.draft;
  final form = GlobalKey<FormState>();
  final width = ValueNotifier<double>(0);
  late final int initialRevision;
  bool get dirty => vm.revision != initialRevision;
  @override
  void initState() {
    super.initState();
    initialRevision = vm.revision;
  }

  @override
  void dispose() {
    width.dispose();
    super.dispose();
  }

  Future<void> cancel() async {
    if (vm.busy) return;
    if (!dirty ||
        await _confirm(context, 'Discard quotation changes?', 'Discard')) {
      if (mounted) context.pop();
    }
  }

  Future<void> save() async {
    if (vm.busy || vm.preview == null || !_validate(form)) return;
    await vm.save();
    if (mounted && vm.detail != null && !vm.editing) context.pop(vm.detail);
  }

  void edit([int? index]) {
    FocusManager.instance.primaryFocus?.unfocus();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      pageBuilder: (ctx, _, _) =>
          _ItemEditor(parent: vm, index: index, width: width),
    );
  }

  Future<void> action(int n, String choice) async {
    final list = vm.items;
    switch (choice) {
      case 'Edit':
        edit(n);
        return;
      case 'Duplicate':
        final copy = Json.of(list[n])..remove('id');
        list.insert(n + 1, copy);
      case 'Move up':
        list.insert(n - 1, list.removeAt(n));
      case 'Move down':
        list.insert(n + 1, list.removeAt(n));
      case 'Delete':
        if (!await _confirm(context, 'Delete item ${n + 1}?', 'Delete') ||
            !mounted) {
          return;
        }
        list.removeAt(n);
    }
    vm.changed();
  }

  Widget details(bool desktop) {
    final customer = select(
      d,
      'customerId',
      'Customer *',
      names(vm.choices('customers')),
      () {
        d.remove('projectId');
        vm.changed();
      },
    );
    final dates = [
      date(d, 'quotationDate', 'Quotation date', vm.changed),
      date(d, 'validUntil', 'Valid through', vm.changed),
    ];
    final projects = vm.choices('projects', d['customerId']);
    return _panel(
      _stack([
        Row(
          children: [
            Expanded(child: _title('Quotation details')),
            if (vm.editingId != null && d['status'] != null) badge(d['status']),
          ],
        ),
        if (desktop)
          _pair([customer, ...dates])
        else ...[
          customer,
          _pair(dates),
        ],
        if (d['customerId'] != null &&
            (projects.isNotEmpty || d['projectId'] != null))
          select(
            d,
            'projectId',
            'Project (optional)',
            names(projects),
            vm.changed,
            optional: true,
          ),
      ]),
      padding: desktop ? 16 : 12,
    );
  }

  String get count =>
      '${vm.items.length} ${vm.items.length == 1 ? "item" : "items"}';
  String get discountLabel => switch (d['discountType']) {
    'FIXED' => money(d['discountValue']),
    'PERCENTAGE' => '${d['discountValue'] ?? 0}%',
    _ => '',
  };
  Widget summary({bool split = false}) {
    final q = vm.preview ?? {};
    return _panel(
      _stack([
        _title('Quotation summary'),
        _pricingRows(
          q,
          vm.items,
          interstate: d['interstate'] == true,
          discountTitle: 'Additional discount $discountLabel',
          split: split,
        ),
        const Divider(height: 1),
        _hint('Grand total'),
        _total(q['totalAmount'], large: true),
        Align(alignment: Alignment.centerRight, child: _hint('$count · INR')),
        if (vm.preview == null) _hint(vm.previewError ?? 'Calculating totals…'),
      ], gap: 8),
    );
  }

  void showSummary() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        child: ListenableBuilder(listenable: vm, builder: (_, _) => summary()),
      ),
    ),
  );

  Widget bar(bool desktop, bool mobile) => _footer(
    Row(
      spacing: 8,
      children: [
        Expanded(
          child: desktop
              ? _hint('Amounts in INR')
              : InkWell(
                  onTap: showSummary,
                  child: _stack([
                    Row(
                      children: [
                        Flexible(child: _hint('Grand total')),
                        const Icon(Icons.expand_less, size: 18),
                      ],
                    ),
                    _total(vm.preview?['totalAmount']),
                  ], gap: 2),
                ),
        ),
        if (!mobile)
          ButtonWidget.secondary(
            compact: true,
            label: 'Cancel',
            onPressed: vm.busy ? null : cancel,
          ),
        SizedBox(
          width: 132,
          child: ButtonWidget.primary(
            compact: true,
            label: 'Save draft',
            onPressed: vm.preview == null || vm.busy ? null : save,
          ),
        ),
      ],
    ),
  );

  Widget itemsHeader(bool mobile) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: mobile ? 12 : 16,
      vertical: mobile ? 4 : 6,
    ),
    child: _stack([
      Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _title('Quotation items'),
                _hint(mobile ? '${vm.items.length}' : count),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: vm.items.length < 250 ? () => edit() : null,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSize.borderRadius),
              ),
              textStyle: AppTextStyle.labelLarge.semiBold,
            ),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add item'),
          ),
        ],
      ),
      if (vm.items.isEmpty) _hint('Add your first item to get started.'),
    ]),
  );

  Widget row(int? n, bool mobile, bool desktop) {
    final header = n == null;
    final Json i = header ? {} : vm.items[n];
    final Json? priced = header ? null : vm.preview?['items'][n];
    final dims = [
      for (final k in ['width', 'height', 'depth', 'length'])
        if (i[k] != null) i[k],
    ].join(' × ');
    final qty = "${i['quantity']} ${i['unit']}";
    final price = money(i['unitPrice']);
    final amount = _beforeTax(priced);
    final menu = header
        ? const SizedBox(width: 48)
        : PopupMenuButton<String>(
            tooltip: 'Item ${n + 1} actions',
            icon: const Icon(
              Icons.more_vert,
              size: 20,
              color: AppColors.textSecondary,
            ),
            constraints: const BoxConstraints(minWidth: 150),
            onSelected: (a) => action(n, a),
            itemBuilder: (_) => [
              for (final a in [
                'Edit',
                if (vm.items.length < 250) 'Duplicate',
                if (n > 0) 'Move up',
                if (n + 1 < vm.items.length) 'Move down',
                'Delete',
              ])
                PopupMenuItem(value: a, child: Text(a)),
            ],
          );
    Widget cell(String text, int flex, {bool end = false, bool bold = false}) =>
        Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(
              text,
              textAlign: end ? TextAlign.end : TextAlign.start,
              style: header
                  ? AppTextStyle.bodyXSmall.bold.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    )
                  : bold
                  ? AppTextStyle.labelLarge.bold
                  : AppTextStyle.bodySmall,
            ),
          ),
        );
    final name = _stack([
      Text(
        i['name'] ?? '',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyle.labelLarge.bold,
      ),
      if (dims.isNotEmpty) _hint('$dims mm'),
      if (i['measurement'] != null)
        _hint("${i['measurement']} ${i['unit']} / item"),
      if ((i['description'] ?? '').isNotEmpty)
        Text(
          i['description'],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.bodyXSmall,
        ),
      if (i['discountType'] != 'NONE' && !header)
        _hint(
          "Discount ${i['discountType'] == 'FIXED' ? money(i['discountValue']) : '${i['discountValue']}%'}",
        ),
      if (priced != null && priced['billableQuantity'] != i['quantity'])
        _hint("Billable ${priced['billableQuantity']} ${i['unit']}"),
    ], gap: 3);
    if (mobile) {
      return Padding(
        padding: EdgeInsets.fromLTRB(12, n == 0 ? 0 : 8, 12, 0),
        child: Material(
          color: AppColors.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: AppColors.borderColor),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => edit(n!),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: _stack([
                    Padding(
                      padding: const EdgeInsets.only(right: 38),
                      child: name,
                    ),
                    Row(
                      children: [
                        Expanded(child: _hint('$qty × $price')),
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              amount,
                              semanticsLabel: '$amount excluding GST',
                              textAlign: TextAlign.end,
                              style: AppTextStyle.labelLarge.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ], gap: 6),
                ),
                Positioned(top: 0, right: 0, child: menu),
              ],
            ),
          ),
        ),
      );
    }
    return Material(
      color: header ? AppColors.backgroundColor : AppColors.surfaceColor,
      child: InkWell(
        onTap: header ? null : () => edit(n),
        child: Container(
          constraints: BoxConstraints(minHeight: header ? 40 : 68),
          padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
          decoration: BoxDecoration(
            border: Border(
              top: header
                  ? const BorderSide(color: AppColors.borderColor)
                  : BorderSide.none,
              bottom: const BorderSide(color: AppColors.borderColor),
            ),
          ),
          child: Row(
            children: [
              if (header)
                cell('ITEM', 38)
              else
                Expanded(
                  flex: 38,
                  child: Semantics(label: 'Item ${n + 1}', child: name),
                ),
              cell(header ? 'QTY / UNIT' : qty, 14),
              cell(header ? 'UNIT PRICE' : price, 17, end: true),
              if (desktop)
                cell(header ? 'GST' : '${i['taxRate']}%', 10, end: true),
              cell(
                header ? 'AMOUNT · EXCL. GST' : amount,
                23,
                end: true,
                bold: true,
              ),
              SizedBox(
                width: desktop ? 72 : 56,
                child: Align(alignment: Alignment.centerRight, child: menu),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget content(bool desktop, bool mobile, bool fixedDetails) {
    final hasNotes = [
      d['notes'],
      d['termsAndConditions'],
    ].any((v) => v != null && v != '');
    final tax = <String, dynamic>{'interstate': d['interstate'].toString()};
    final mode = d['interstate'] == true ? 'Interstate' : 'Intrastate';
    return CustomScrollView(
      key: const PageStorageKey('quotation-scroll'),
      slivers: [
        if (!fixedDetails)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: mobile ? 12 : 16),
              child: details(desktop),
            ),
          ),
        DecoratedSliver(
          decoration: BoxDecoration(
            color: AppColors.surfaceColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor),
          ),
          sliver: SliverPadding(
            padding: const EdgeInsets.all(1),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: itemsHeader(mobile)),
                if (vm.items.isNotEmpty) ...[
                  if (!mobile)
                    SliverToBoxAdapter(child: row(null, false, desktop)),
                  SliverList.builder(
                    itemCount: vm.items.length,
                    itemBuilder: (_, n) => KeyedSubtree(
                      key: ObjectKey(vm.items[n]),
                      child: row(n, mobile, desktop),
                    ),
                  ),
                  if (vm.items.length < 250)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile ? 12 : 16,
                          vertical: 8,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => edit(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              backgroundColor: AppColors.primaryColor
                                  .withValues(alpha: 0.035),
                              foregroundColor: AppColors.primaryColor,
                              side: BorderSide(
                                color: AppColors.primaryColor.withValues(
                                  alpha: 0.30,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSize.borderRadius,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 14),
                            label: Text(
                              'Add another item',
                              style: AppTextStyle.labelLarge.semiBold.copyWith(
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ] else
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: _stack([
              if (!desktop && !mobile) summary(split: true),
              _fold(
                'Discount & tax',
                [if (discountLabel.isNotEmpty) discountLabel, mode].join(' · '),
                [
                  discounts(d, vm.changed),
                  select(
                    tax,
                    'interstate',
                    'Tax configuration',
                    const {
                      'false': 'Intrastate — CGST + SGST',
                      'true': 'Interstate — IGST',
                    },
                    () {
                      d['interstate'] = tax['interstate'] == 'true';
                      vm.changed();
                    },
                    showAll: true,
                  ),
                ],
              ),
              _fold('Notes & terms', hasNotes ? 'Added' : 'Optional', [
                field(d, 'notes', 'Notes', vm.changed, wide: true),
                field(
                  d,
                  'termsAndConditions',
                  'Terms and conditions',
                  vm.changed,
                  wide: true,
                ),
              ], open: hasNotes),
              if (mobile)
                TextButton(onPressed: cancel, child: const Text('Cancel')),
            ]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !vm.busy && !dirty,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) cancel();
    },
    child: Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            if (width.value != c.maxWidth) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) width.value = c.maxWidth;
              });
            }
            final desktop = c.maxWidth >= 1200, mobile = c.maxWidth < 600;
            final fixed =
                desktop &&
                c.maxHeight >= 660 &&
                MediaQuery.textScalerOf(context).scale(14) < 19;
            final pad = desktop
                ? 24.0
                : mobile
                ? 12.0
                : 16.0;
            return Column(
              children: [
                if (vm.busy) const LinearProgressIndicator(),
                Expanded(
                  child: AbsorbPointer(
                    absorbing: vm.busy,
                    child: Form(
                      key: form,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (fixed) ...[
                              details(true),
                              const SizedBox(height: 16),
                            ],
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 16,
                                children: [
                                  Expanded(
                                    child: content(desktop, mobile, fixed),
                                  ),
                                  if (desktop)
                                    SizedBox(
                                      width: 328,
                                      child: SingleChildScrollView(
                                        primary: false,
                                        child: summary(),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (vm.error != null || mobile && vm.previewError != null)
                  Text(
                    vm.error ?? vm.previewError!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodyXSmall,
                  ),
                bar(desktop, mobile),
              ],
            );
          },
        ),
      ),
    ),
  );
}

// Server subtotal and discount are already rounded to paise. Never subtract
// allocated quotation discounts from the displayed line amount.
String _beforeTax(Json? line) {
  if (line == null || line['subtotal'] == null) return '—';
  BigInt paise(dynamic v) {
    final parts = v.toString().split('.');
    return BigInt.parse(parts.first) * BigInt.from(100) +
        BigInt.parse(parts.length == 1 ? '0' : parts.last.padRight(2, '0'));
  }

  final net = (paise(line['subtotal']) - paise(line['discountAmount'] ?? 0))
      .toString()
      .padLeft(3, '0');
  return money(
    '${net.substring(0, net.length - 2)}.${net.substring(net.length - 2)}',
  );
}

Widget _labeled(String label, Widget child) => Semantics(
  label: label,
  child: _stack([
    ExcludeSemantics(child: Text(label, style: AppTextStyle.labelSmall.bold)),
    child,
  ], gap: 4),
);

class _ItemButton extends StatelessWidget {
  const _ItemButton({required this.label, required this.onPressed, this.width});
  final String label;
  final VoidCallback? onPressed;
  final double? width;
  @override
  Widget build(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(14) > 14;
    return SizedBox(
      width: scaled ? null : width,
      child: FilledButtonTheme(
        data: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            fixedSize: scaled ? null : const Size.fromHeight(48),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
        child: ButtonWidget.primary(
          compact: true,
          label: label,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

Widget _pricingRows(
  Json q,
  List items, {
  required bool interstate,
  required String discountTitle,
  required bool split,
  double gap = 0,
}) {
  final amounts = _stack([
    _amount('Subtotal', q['subtotal']),
    _amount('Item discounts', q['itemDiscounts'], discount: true),
    _amount(discountTitle, q['discountAmount'], discount: true),
    _amount('Taxable amount', q['taxableAmount']),
  ], gap: gap);
  final rates = items.map((i) => i['taxRate']).toSet();
  String rateLabel(int divisor) {
    if (rates.length != 1) return '';
    final rate = num.tryParse(rates.first.toString());
    if (rate == null || rate == 0) return '';
    return ' (${NumberFormat('0.###', 'en_IN').format(rate / divisor)}%)';
  }

  final tax = _stack([
    if (interstate)
      _amount('IGST${rateLabel(1)}', q['igstAmount'])
    else ...[
      _amount('CGST${rateLabel(2)}', q['cgstAmount']),
      _amount('SGST${rateLabel(2)}', q['sgstAmount']),
    ],
    _amount('Total tax', q['taxAmount']),
  ], gap: gap);

  return split ? _pair([amounts, tax]) : _stack([amounts, tax], gap: gap);
}
