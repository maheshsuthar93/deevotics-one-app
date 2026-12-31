part of 'quotations_page.dart';

class QuotationDetailPage extends BaseStatefulScreen {
  const QuotationDetailPage({super.key, required this.id});
  final String id;

  @override
  BaseState<QuotationDetailPage> createState() => _QuotationDetailPageState();
}

class _QuotationDetailPageState extends BaseState<QuotationDetailPage>
    with _Fields {
  late final vm = sl<QuotationViewModel>();
  @override
  void initState() {
    super.initState();
    vm.open(widget.id);
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  Future<void> editDraft() async {
    final saved = await EditQuotationRoute(id: widget.id).push<Json>(context);
    if (!mounted || saved == null) return;
    vm.detail = saved;
    vm.refresh();
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) =>
      Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final q = vm.detail;
              if (q == null) {
                return Center(
                  child: vm.error == null
                      ? const CircularProgressIndicator()
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(vm.error!),
                            ButtonWidget.secondary(
                              compact: true,
                              label: 'Retry',
                              onPressed: () => vm.open(widget.id),
                            ),
                          ],
                        ),
                );
              }
              return Stack(
                children: [
                  Positioned.fill(child: details(q)),
                  if (vm.busy) ...[
                    const ModalBarrier(
                      dismissible: false,
                      color: Colors.transparent,
                    ),
                    const LinearProgressIndicator(),
                  ],
                ],
              );
            },
          ),
        ),
      );

  Widget details(Json q) {
    final s = q['status'];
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
    return _QuotationDetail(
      key: ValueKey(q['id']),
      quote: q,
      actions: actions,
      error: vm.error,
      busy: vm.busy,
      edit: editDraft,
      viewOrder: q['order'] != null && companyAccess.allows('orders')
          ? () => OrderDetailPageRoute(orderId: q['order']['id']).go(context)
          : null,
      onAction: (key) {
        if (vm.busy || !mounted || vm.detail != q) return;
        if (actions.containsKey(key)) {
          confirm(MapEntry(key, actions[key]!));
        } else if (const ['Print', 'Share', 'Download PDF'].contains(key)) {
          document(key);
        }
      },
    );
  }

  Future<void> confirm(MapEntry<String, String> action) async {
    final data = <String, dynamic>{};
    final quotationNo = vm.detail!['quotationNo'] as String;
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
              : Text(quotationNo),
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
    if (!mounted || ok != true || vm.busy) return;
    await vm.act(action.key, data['factoryId']);
    if (!mounted ||
        vm.error != null ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    if (action.key == 'delete') {
      if (context.canPop()) {
        context.pop();
      } else {
        const QuotationsRoute().go(context);
      }
    } else if (vm.detail?['id'] != widget.id && vm.detail != null) {
      QuotationDetailRoute(id: vm.detail!['id']).replace(context);
    }
  }
}

class _QuotationDetail extends StatefulWidget {
  const _QuotationDetail({
    super.key,
    required this.quote,
    required this.actions,
    required this.error,
    required this.busy,
    required this.edit,
    required this.viewOrder,
    required this.onAction,
  });
  final Json quote;
  final Map<String, String> actions;
  final String? error;
  final bool busy;
  final VoidCallback edit;
  final VoidCallback? viewOrder;
  final ValueChanged<String> onAction;
  @override
  State<_QuotationDetail> createState() => _QuotationDetailState();
}

class _QuotationDetailState extends State<_QuotationDetail> {
  Json get q => widget.quote;
  Json get customer => q['customer'] ?? <String, dynamic>{};
  List get items => q['items'] ?? const [];
  final expanded = <Object>{};
  bool showCustomer = false;
  String get count => '${items.length} ${items.length == 1 ? "item" : "items"}';
  String get issued => displayDay(q['quotationDate']);
  String get validity => displayDay(q['validUntil']);
  String get taxType => q['interstate'] == true ? 'Interstate' : 'Intrastate';
  String get project => q['project']?['name'] ?? 'Not assigned';
  String get quantities {
    final quantities = items.map((i) => num.tryParse(i['quantity'].toString()));
    if (quantities.any((v) => v == null)) return count;
    final units = quantities.fold<num>(0, (sum, v) => sum + v!);
    return '$count · ${NumberFormat("#,##0.###", "en_IN").format(units)} ${units == 1 ? "unit" : "units"}';
  }

  static const destructive = {
    'reject': Icons.block,
    'cancel': Icons.cancel_outlined,
    'delete': Icons.delete_outline,
  };
  Map<String, IconData> get menu => {
    'Print': Icons.print_outlined,
    'Share': Icons.share_outlined,
    'duplicate': Icons.copy_outlined,
    for (final e in destructive.entries)
      if (widget.actions.containsKey(e.key)) e.key: e.value,
  };
  String label(String key) => widget.actions[key] ?? key;
  Widget menuLabel(String key) => Text(
    label(key),
    style: AppTextStyle.labelLarge.copyWith(
      color: destructive.containsKey(key)
          ? AppColors.errorColor
          : AppColors.textPrimary,
    ),
  );

  Future<void> sheet(String title, Widget body, {bool close = false}) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceColor,
      barrierColor: AppColors.textPrimary.withValues(alpha: 0.48),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: _stack([
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            DialogHeaderWidget(title: title, onClose: () => Navigator.pop(ctx)),
            body,
            if (close)
              ButtonWidget.secondary(
                compact: true,
                label: 'Close',
                onPressed: () => Navigator.pop(ctx),
              ),
          ], gap: 8),
        ),
      ),
    );
  }

  List<Widget> menuEntries(bool mobile) {
    bool separated = false;
    final entries = <Widget>[];
    for (final e in menu.entries) {
      if (!separated && destructive.containsKey(e.key)) {
        separated = true;
        entries.add(mobile ? const Divider() : const PopupMenuDivider());
      }
      entries.add(
        mobile
            ? Builder(
                builder: (ctx) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: menuLabel(e.key),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onAction(e.key);
                  },
                ),
              )
            : PopupMenuItem<String>(
                value: e.key,
                child: Row(
                  spacing: 12,
                  children: [
                    Icon(
                      e.value,
                      size: 18,
                      color: destructive.containsKey(e.key)
                          ? AppColors.errorColor
                          : AppColors.textSecondary,
                    ),
                    Flexible(child: menuLabel(e.key)),
                  ],
                ),
              ),
      );
    }
    return entries;
  }

  Widget overflow(bool mobile) => mobile
      ? IconButton(
          tooltip: 'More actions',
          onPressed: widget.busy
              ? null
              : () => sheet(
                  'Quotation actions',
                  _stack(menuEntries(true), gap: 0),
                ),
          icon: const Icon(Icons.more_vert),
        )
      : PopupMenuButton<String>(
          tooltip: 'More actions',
          position: PopupMenuPosition.under,
          enabled: !widget.busy,
          icon: const Icon(Icons.more_vert),
          onSelected: widget.onAction,
          itemBuilder: (_) => menuEntries(false).cast<PopupMenuEntry<String>>(),
        );

  List<Widget> get primary => [
    if (q['status'] == 'DRAFT')
      ButtonWidget.secondary(
        compact: true,
        label: 'Edit',
        onPressed: widget.busy ? null : widget.edit,
      ),
    if (widget.viewOrder != null)
      ButtonWidget.primary(
        compact: true,
        label: "View ${q['order']['orderCode']}",
        onPressed: widget.busy ? null : widget.viewOrder,
      ),
    for (final key in ['send', 'approve', 'convert-to-order'])
      if (widget.actions.containsKey(key))
        ButtonWidget.primary(
          compact: true,
          label: label(key),
          onPressed: widget.busy ? null : () => widget.onAction(key),
        ),
  ];

  Widget toolbar(bool mobile, double width) {
    final status = q['status'] as String;
    final color = AppColors.statusColor(status);
    final id = _stack([
      Wrap(
        spacing: 10,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Tooltip(
            message: q['quotationNo'],
            child: Text(
              q['quotationNo'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (mobile ? AppTextStyle.titleSmall : AppTextStyle.titleLarge)
                      .bold,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              statusLabel(status),
              style: AppTextStyle.labelSmall.bold.copyWith(color: color),
            ),
          ),
        ],
      ),
      if (!mobile) _hint('Issued $issued  ·  Valid through $validity'),
    ], gap: 4);
    final pdf = widget.busy ? null : () => widget.onAction('Download PDF');
    final tools = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        ...primary,
        Tooltip(
          message: 'Download PDF',
          child: ButtonWidget.secondary(
            compact: true,
            label: 'PDF',
            onPressed: pdf,
          ),
        ),
        overflow(false),
      ],
    );
    final wrap =
        width < 680 ||
        MediaQuery.textScalerOf(context).scale(14) > 17 ||
        widget.viewOrder != null;
    return Material(
      color: mobile ? AppColors.surfaceColor : AppColors.backgroundColor,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: mobile
              ? 12
              : width >= 1200
              ? 24
              : 16,
          vertical: mobile ? 4 : 12,
        ),
        child: _stack([
          Row(
            children: [
              Expanded(child: id),
              if (mobile) ...[
                IconButton(
                  tooltip: 'Download PDF',
                  onPressed: pdf,
                  icon: const Icon(
                    Icons.file_download_outlined,
                    color: AppColors.primaryColor,
                  ),
                ),
                overflow(true),
              ] else if (!wrap)
                Flexible(
                  flex: 2,
                  child: Align(alignment: Alignment.centerRight, child: tools),
                ),
            ],
          ),
          if (!mobile && wrap)
            Align(alignment: Alignment.centerRight, child: tools),
        ], gap: 6),
      ),
    );
  }

  Widget datum(String key, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: _hint(key)),
      const SizedBox(width: 6),
      Flexible(
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyle.labelSmall.bold,
          ),
        ),
      ),
    ],
  );
  Widget get dates => _pair([
    for (final e in {'Issued': issued, 'Valid through': validity}.entries)
      _stack([
        _hint(e.key),
        Text(e.value, style: AppTextStyle.labelLarge.bold),
      ], gap: 4),
  ]);
  Widget overview(bool mobile) {
    final name = Text(
      customer['name'] ?? '—',
      style: AppTextStyle.labelLarge.bold,
    );
    final contact = [
      _hint(customer['phone'] ?? '—'),
      _hint(customer['email'] ?? '—'),
    ];
    final address = _hint(customer['address'] ?? '—');
    if (mobile) {
      return _panel(
        InkWell(
          onTap: () => setState(() => showCustomer = !showCustomer),
          child: _stack([
            _title('Customer & quotation'),
            Row(
              children: [
                Expanded(child: name),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      showCustomer ? 'Hide details' : 'View details',
                      style: AppTextStyle.labelSmall.bold.copyWith(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
                Icon(
                  showCustomer ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                ),
              ],
            ),
            if (showCustomer) ...contact,
            address,
            if (showCustomer) ...[
              _title('Quotation information'),
              datum('Project', project),
              datum('Tax type', taxType),
              datum('Status', statusLabel(q['status'])),
            ],
            const Divider(height: 1),
            dates,
          ], gap: 6),
        ),
        padding: 12,
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: _panel(
              _stack([
                _title('Customer information'),
                name,
                ...contact,
                address,
              ], gap: 6),
            ),
          ),
          Expanded(
            child: _panel(
              _stack([
                _title('Quotation information'),
                datum('Project', project),
                datum('Issued', issued),
                datum('Valid through', validity),
                datum('Tax type', taxType),
              ], gap: 7),
            ),
          ),
        ],
      ),
    );
  }

  Widget summary({bool split = false, bool mobile = false}) {
    final discount = q['discountType'] == 'PERCENTAGE'
        ? ' (${q['discountValue']}%)'
        : '';
    final content = _stack([
      if (!mobile) _title('Pricing summary'),
      _pricingRows(
        q,
        items,
        interstate: q['interstate'] == true,
        discountTitle: 'Quotation discount$discount',
        split: split,
        gap: mobile ? 10 : 0,
      ),
      const Divider(),
      _hint('Grand total'),
      _total(q['totalAmount'], large: true),
      if (!mobile)
        Align(
          alignment: Alignment.centerRight,
          child: _hint('$quantities · INR'),
        ),
    ], gap: mobile ? 16 : 8);
    return mobile ? content : _panel(content);
  }

  Widget mobileTotal() => _panel(
    InkWell(
      onTap: () => sheet('Pricing summary', summary(mobile: true), close: true),
      child: _stack([
        _hint('Grand total'),
        _total(q['totalAmount'], large: true),
        Row(
          children: [
            Expanded(child: _hint(quantities)),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Breakdown',
                  style: AppTextStyle.labelLarge.bold.copyWith(
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
            ),
            const Icon(Icons.expand_more, size: 18),
          ],
        ),
      ], gap: 4),
    ),
    padding: 12,
  );

  String dimensions(Json i) => [
    for (final k in ['width', 'height', 'depth', 'length'])
      if (i[k] != null) i[k],
  ].join(' × ');
  Widget breakdown(Json i, bool mobile) {
    final unit = i['unit'] ?? '';
    final physical = _stack([
      datum('Physical quantity', "${i['quantity']} $unit"),
      datum('Billable quantity', "${i['billableQuantity'] ?? '—'} $unit"),
      datum('Unit price', money(i['unitPrice'])),
      if (i['measurement'] != null)
        datum('Measurement', "${i['measurement']} $unit"),
      datum('Gross amount', money(i['subtotal'])),
      datum('Item discount', money(i['discountAmount'])),
    ], gap: mobile ? 14 : 8);
    final tax = _stack([
      datum('Allocated quote discount', money(i['allocatedDiscount'])),
      datum('Taxable amount', money(i['taxableAmount'])),
      datum("GST (${i['taxRate']}%)", money(i['taxAmount'])),
      if (!mobile) datum('Final item total', money(i['totalAmount'])),
    ], gap: mobile ? 14 : 8);
    final dims = [
      for (final k in ['width', 'height', 'depth', 'length'])
        if (i[k] != null) '${statusLabel(k)} ${i[k]} mm',
    ];
    final body = _stack([
      if (!mobile) Text('Item breakdown', style: AppTextStyle.labelLarge.bold),
      if (dims.isNotEmpty) _hint(dims.join(' · ')),
      if ((i['description'] ?? '').isNotEmpty)
        Text(i['description'], style: AppTextStyle.bodySmall),
      if (mobile) ...[
        physical,
        tax,
        const Divider(),
        _hint('Final item total'),
        _total(i['totalAmount'], large: true),
      ] else
        _pair([physical, tax]),
    ], gap: mobile ? 14 : 10);
    return mobile
        ? body
        : ColoredBox(
            color: AppColors.backgroundColor,
            child: Padding(padding: const EdgeInsets.all(16), child: body),
          );
  }

  Widget line(int? n, bool mobile, bool gst) {
    final header = n == null;
    final Json i = header ? {} : items[n];
    final key = i['id'] ?? n ?? 'header';
    final open = expanded.contains(key);
    final dims = dimensions(i);
    final name = _stack([
      Text(i['name'] ?? '', style: AppTextStyle.labelLarge.bold),
      if (dims.isNotEmpty) _hint('$dims mm'),
    ], gap: 3);
    final quantity = "${i['quantity']} ${i['unit']}";
    final billed = i['billableQuantity'];
    final billing =
        billed != null && billed.toString() != i['quantity'].toString()
        ? "$billed ${i['unit']}"
        : quantity;
    final price = money(i['unitPrice']);
    final amount = _beforeTax(i);
    final arrow = Icon(
      open && !mobile ? Icons.expand_less : Icons.expand_more,
      color: AppColors.textSecondary,
      size: 18,
    );
    Widget cell(int flex, String text, {bool end = false, bool bold = false}) =>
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
    final content = mobile
        ? _stack([
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: name),
                arrow,
              ],
            ),
            Row(
              children: [
                Expanded(child: _hint('$billing × $price')),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      amount,
                      textAlign: TextAlign.end,
                      style: AppTextStyle.labelLarge.bold,
                    ),
                  ),
                ),
              ],
            ),
          ], gap: 6)
        : Row(
            children: [
              if (header) cell(33, 'ITEM') else Expanded(flex: 33, child: name),
              cell(16, header ? 'QTY / UNIT' : billing),
              cell(19, header ? 'UNIT PRICE' : price, end: true),
              if (gst) cell(12, header ? 'GST' : "${i['taxRate']}%", end: true),
              cell(24, header ? 'AMOUNT' : amount, end: true, bold: true),
              SizedBox(width: 24, child: header ? null : arrow),
            ],
          );
    return Padding(
      padding: mobile
          ? const EdgeInsets.fromLTRB(12, 0, 12, 8)
          : EdgeInsets.zero,
      child: Material(
        color: header ? AppColors.backgroundColor : AppColors.surfaceColor,
        shape: mobile
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: AppColors.borderColor),
              )
            : const Border(bottom: BorderSide(color: AppColors.borderColor)),
        child: _stack([
          Semantics(
            button: !header,
            expanded: mobile || header ? null : open,
            child: InkWell(
              onTap: header
                  ? null
                  : () {
                      if (mobile) {
                        sheet(i['name'], breakdown(i, true), close: true);
                      } else {
                        setState(() {
                          if (!expanded.add(key)) expanded.remove(key);
                        });
                      }
                    },
              child: Container(
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.symmetric(
                  horizontal: mobile ? 10 : 16,
                  vertical: 8,
                ),
                constraints: BoxConstraints(
                  minHeight: header
                      ? 38
                      : mobile
                      ? 74
                      : 66,
                ),
                child: content,
              ),
            ),
          ),
          if (open && !mobile) breakdown(i, false),
        ], gap: 0),
      ),
    );
  }

  Widget itemList(bool mobile, bool gst) => DecoratedSliver(
    decoration: BoxDecoration(
      color: AppColors.surfaceColor,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor),
    ),
    sliver: SliverPadding(
      padding: const EdgeInsets.all(1),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(mobile ? 12 : 16),
              child: _stack([
                Row(
                  children: [
                    Expanded(child: _title('Quotation items')),
                    _hint(count),
                  ],
                ),
                _hint('Amounts exclude GST and quotation-level discount'),
              ], gap: 4),
            ),
          ),
          if (!mobile) SliverToBoxAdapter(child: line(null, false, gst)),
          SliverList.builder(
            itemCount: items.length,
            itemBuilder: (_, index) => line(index, mobile, gst),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ],
      ),
    ),
  );

  Widget notes() {
    final fields = {
      'Notes': q['notes'],
      'Terms and conditions': q['termsAndConditions'],
    }..removeWhere((_, v) => v == null || v.toString().trim().isEmpty);
    if (fields.isEmpty) {
      return _panel(
        _stack([
          _title('Notes & terms'),
          _hint('No notes or terms added'),
        ], gap: 4),
        padding: 12,
      );
    }
    return _fold('Notes & terms', 'Added', [
      for (final entry in fields.entries) ...[
        _title(entry.key),
        Text(entry.value, style: AppTextStyle.bodySmall),
      ],
    ], open: true);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final mobile = c.maxWidth < 600, desktop = c.maxWidth >= 1200;
      final pad = desktop
          ? 24.0
          : mobile
          ? 12.0
          : 16.0;
      final gap = mobile ? 12.0 : 16.0;
      final actions = primary;
      final scroll = CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: _stack([
                if (widget.error != null)
                  Text(
                    widget.error!,
                    style: AppTextStyle.bodySmall.copyWith(
                      color: AppColors.errorColor,
                    ),
                  ),
                if (mobile) mobileTotal(),
                overview(mobile),
              ], gap: gap),
            ),
          ),
          itemList(
            mobile,
            desktop ||
                c.maxWidth >= 680 &&
                    MediaQuery.textScalerOf(context).scale(14) < 18,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: gap),
              child: _stack([
                if (!desktop && !mobile) summary(split: true),
                notes(),
              ], gap: gap),
            ),
          ),
        ],
      );
      return Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: c.maxHeight * .45),
            child: SingleChildScrollView(
              primary: false,
              child: toolbar(mobile, c.maxWidth),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad, mobile ? 12 : 0, pad, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Expanded(child: scroll),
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
          ),
          if (mobile && actions.isNotEmpty)
            _footer(
              Row(
                spacing: 10,
                children: [
                  for (final action in actions)
                    Expanded(
                      flex: actions.length > 1 && action == actions.first
                          ? 2
                          : 3,
                      child: action,
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
