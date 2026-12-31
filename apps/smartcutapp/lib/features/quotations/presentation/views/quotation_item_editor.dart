part of 'quotations_page.dart';

class _ItemEditor extends StatefulWidget {
  const _ItemEditor({
    required this.parent,
    required this.index,
    required this.width,
  });
  final QuotationViewModel parent;
  final int? index;
  final ValueNotifier<double> width;
  @override
  State<_ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<_ItemEditor> with _Fields {
  late final vm = QuotationViewModel(widget.parent.repo, widget.parent.storage);
  final nameFocus = FocusNode();
  final scroll = ScrollController();
  GlobalKey<FormState> form = GlobalKey<FormState>();
  bool get adding => widget.index == null;
  Json get item => vm.items.first;
  int baseline = 0;
  bool closing = false;
  bool? waiting;
  void previewReady() {
    final another = waiting;
    if (another == null || !mounted) return;
    waiting = null;
    if (vm.preview != null) {
      commit(another);
    } else if (vm.previewError != null && scroll.hasClients) {
      scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  bool get dirty => baseline != vm.revision;
  bool get hasCustomer => vm.draft['customerId'] != null;
  late bool expanded;
  @override
  void initState() {
    super.initState();
    vm.addListener(previewReady);
    reset();
  }

  void reset() {
    final parent = widget.parent;
    final copy = adding ? parent.line() : Json.of(parent.items[widget.index!]);
    vm.draft = {
      'customerId': parent.draft['customerId'],
      'quotationDate': parent.draft['quotationDate'],
      'interstate': parent.draft['interstate'],
      'discountType': 'NONE',
      'discountValue': '0',
      'items': [copy],
    };
    expanded =
        copy['discountType'] != 'NONE' ||
        [
          'description',
          'width',
          'height',
          'depth',
          'length',
        ].any((k) => copy[k] != null);
    form = GlobalKey<FormState>();
    vm.changed();
    baseline = vm.revision;
  }

  @override
  void dispose() {
    vm.dispose();
    scroll.dispose();
    nameFocus.dispose();
    super.dispose();
  }

  Future<void> cancel() async {
    if (closing) return;
    waiting = null;
    if (dirty && !await _confirm(context, 'Discard item changes?', 'Discard')) {
      return;
    }
    if (mounted) {
      closing = true;
      Navigator.pop(context);
    }
  }

  void commit(bool another) {
    if (closing || !_validate(form)) return;
    if (hasCustomer && vm.preview == null) {
      if (vm.previewError == null) {
        waiting = another;
      } else {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    final parent = widget.parent;
    if (adding) {
      if (parent.items.length >= 250) return;
      parent.items.add(Json.of(item));
    } else {
      parent.items[widget.index!] = Json.of(item);
    }
    parent.changed();
    if (another && parent.items.length < 250) {
      scroll.jumpTo(0);
      reset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) nameFocus.requestFocus();
      });
    } else {
      closing = true;
      Navigator.pop(context);
    }
  }

  Widget fields() {
    final i = item;
    final unit = i['unit'];
    final area = ['SQFT', 'SQM'].contains(unit);
    final running = ['RFT', 'METER'].contains(unit);
    final manual = i['measurement'] != null;
    Widget number(
      String key,
      String label, {
      bool required = true,
      int scale = 3,
      bool positive = true,
    }) => field(
      i,
      key,
      label,
      vm.changed,
      number: true,
      validator: (v) => !required && (v ?? '').isEmpty
          ? null
          : _numeric(
              v,
              scale: scale,
              positive: positive,
              percent: key == 'taxRate',
            ),
    );
    Widget dim(String k, {bool required = false}) =>
        number(k, '${statusLabel(k)} (mm)', required: required);
    final optional = [
      if (!area && !running) dim('width'),
      if (!area) dim('height'),
      dim('depth'),
    ];
    return _stack([
      field(
        i,
        'name',
        'Item name *',
        vm.changed,
        focusNode: nameFocus,
        validator: (v) => (v ?? '').trim().isEmpty
            ? 'Enter item name'
            : v!.trim().length > 200
            ? 'Maximum 200 characters'
            : null,
      ),
      _pair([
        select(
          i,
          'unit',
          'Pricing unit *',
          labels(['PCS', 'SET', 'SQFT', 'SQM', 'RFT', 'METER', 'LUMPSUM']),
          () {
            i.remove('measurement');
            i.remove('length');
            vm.changed();
          },
          showAll: true,
        ),
        number('quantity', 'Physical quantity *'),
      ]),
      _pair([
        number(
          'unitPrice',
          unit == 'LUMPSUM' ? 'Fixed price (₹) *' : 'Unit price (₹) *',
          scale: 2,
          positive: false,
        ),
        number('taxRate', 'GST (%)', scale: 2, positive: false),
      ]),
      if (area || running) ...[
        if (area)
          _pair([
            dim('width', required: !manual),
            dim('height', required: !manual),
          ])
        else
          _pair([
            dim('length', required: !manual && i['width'] == null),
            dim('width'),
          ]),
        number('measurement', 'Manual $unit / item', required: false, scale: 8),
        _hint(
          'Leave manual measurement empty to calculate from ${running ? "length or width" : "width × height"}.',
        ),
      ],
      _fold('Additional details', 'Optional', [
        if (unit != 'LUMPSUM') _pair(optional),
        discounts(i, vm.changed),
        field(
          i,
          'description',
          'Description',
          vm.changed,
          wide: true,
          validator: (v) =>
              (v ?? '').trim().length > 4000 ? 'Maximum 4000 characters' : null,
        ),
      ], open: expanded),
      preview(),
    ], gap: 12);
  }

  Widget preview() {
    final Json line = vm.preview?['items'][0] ?? {};
    return _panel(
      _stack([
        _title('Item amount'),
        if (vm.preview == null) _hint(vm.previewError ?? 'Calculating…'),
        if (line['billableQuantity'] != null &&
            line['billableQuantity'] != item['quantity'])
          _hint(
            "Billable quantity  ${line['billableQuantity']} ${item['unit']}",
          ),
        _amount('Gross amount', line['subtotal']),
        _amount('Discount', line['discountAmount']),
        _amount('Taxable amount', line['taxableAmount']),
        _amount("GST (${item['taxRate'] ?? 0}%)", line['taxAmount']),
        const Divider(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                'Total item amount',
                style: AppTextStyle.labelLarge.bold,
              ),
            ),
            Flexible(child: _total(line['totalAmount'])),
          ],
        ),
        if (hasCustomer &&
            vm.preview == null &&
            vm.previewError != null &&
            !vm.previewError!.startsWith("Item 1 needs"))
          TextButton(onPressed: vm.changed, child: const Text('Retry preview')),
      ], gap: 3),
      soft: true,
    );
  }

  Widget body(bool mobile) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        child: DialogHeaderWidget(
          title: adding ? 'Add quotation item' : 'Edit quotation item',
          onClose: cancel,
        ),
      ),
      const Divider(height: 1),
      Expanded(
        child: SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.all(mobile ? 14 : 16),
          child: Form(key: form, child: fields()),
        ),
      ),
      _footer(
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            if (!mobile)
              TextButton(onPressed: cancel, child: const Text('Cancel')),
            if (adding && widget.parent.items.length < 249)
              Flexible(
                fit: mobile ? FlexFit.tight : FlexFit.loose,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    side: BorderSide(
                      color: AppColors.primaryColor.withValues(alpha: 0.35),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSize.borderRadius),
                    ),
                  ),
                  onPressed: () => commit(true),
                  child: Text(
                    'Save & add another',
                    textAlign: TextAlign.center,
                    style: AppTextStyle.labelLarge.semiBold.copyWith(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ),
            Flexible(
              fit: mobile ? FlexFit.tight : FlexFit.loose,
              child: _ItemButton(
                width: mobile ? null : 106,
                label: adding ? 'Add item' : 'Update item',
                onPressed: () => commit(false),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) cancel();
    },
    child: ListenableBuilder(
      listenable: Listenable.merge([vm, widget.width]),
      builder: (context, _) {
        final mobile = widget.width.value < 600,
            desktop = widget.width.value >= 1200;
        final tablet = !mobile && !desktop;
        return Padding(
          padding: MediaQuery.viewInsetsOf(context),
          child: SafeArea(
            child: Align(
              alignment: desktop ? Alignment.centerRight : Alignment.center,
              child: Padding(
                padding: EdgeInsets.all(tablet ? 16 : 0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: desktop
                        ? 520
                        : tablet
                        ? 600
                        : double.infinity,
                    maxHeight: tablet ? 940 : double.infinity,
                  ),
                  child: Material(
                    color: AppColors.surfaceColor,
                    borderRadius: BorderRadius.circular(tablet ? 10 : 0),
                    child: body(mobile),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
