import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../../../core/core_injection.dart';
import '../../../../core/router/route_config.dart';
import '../../data/quotation_repository.dart';
import '../view_models/quotation_view_model.dart';

class QuotationsPage extends StatelessWidget {
  const QuotationsPage({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) {
      final vm = sl<QuotationViewModel>();
      vm.run(vm.load);
      return vm;
    },
    child: const _Workspace(),
  );
}

class _Workspace extends StatelessWidget {
  const _Workspace();
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuotationViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (vm.busy) const LinearProgressIndicator(),
            Expanded(
              child: AbsorbPointer(
                absorbing: vm.busy,
                child: ListView(
                  key: ValueKey(
                    vm.editing ? 'editor' : vm.detail?['id'] ?? 'list',
                  ),
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        if (vm.editing || vm.detail != null)
                          BackButton(onPressed: vm.back),
                        Expanded(
                          child: Text(
                            vm.editing
                                ? (vm.editingId == null
                                      ? 'Create quotation'
                                      : 'Edit draft')
                                : vm.detail?['quotationNo'] ?? 'Quotations',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    if (vm.error != null)
                      Text(
                        vm.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 16),
                    if (vm.editing)
                      ...editor(vm)
                    else if (vm.detail != null)
                      ...details(context, vm, vm.detail!)
                    else
                      ...listing(context, vm),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget wrap(List<Widget> children) => Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
  Widget card(List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      ),
    ),
  );
  Widget field(
    Json data,
    String key,
    String label,
    VoidCallback update, {
    bool wide = false,
    bool number = false,
  }) => SizedBox(
    width: wide ? double.infinity : 190,
    child: TextFormField(
      key: ValueKey(key),
      initialValue: data[key]?.toString(),
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      maxLines: wide ? null : 1,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (v) {
        if (v.trim().isEmpty) {
          data.remove(key);
        } else {
          data[key] = v;
        }
        update();
      },
    ),
  );
  Widget select(
    Json data,
    String key,
    String label,
    Map<String, String> choices,
    VoidCallback update, {
    bool optional = false,
  }) => SizedBox(
    width: 220,
    child: DropdownButtonFormField<String>(
      key: ValueKey('$key-${data[key]}'),
      initialValue: choices.containsKey(data[key]) ? data[key] : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        if (optional) const DropdownMenuItem(value: '', child: Text('None')),
        for (final e in choices.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (v == '') {
          data.remove(key);
        } else {
          data[key] = v;
        }
        update();
      },
    ),
  );
  Map<String, String> names(List<Json> choices) => {
    for (final e in choices) e['id']: e['name'],
  };
  Map<String, String> labels(List<String> choices) => {
    for (final e in choices) e: e,
  };
  Widget date(Json data, String key, String label, VoidCallback update) =>
      Builder(
        builder: (context) => OutlinedButton(
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: DateTime.tryParse(data[key] ?? '') ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2200),
            );
            if (d != null) {
              data[key] = day(d);
              update();
            }
          },
          child: Text('$label  ${day(data[key])}'),
        ),
      );
  List<Widget> listing(BuildContext context, QuotationViewModel vm) {
    final f = vm.filters;
    return [
      wrap([
        FilledButton.icon(
          onPressed: () => vm.edit(),
          icon: const Icon(Icons.add),
          label: const Text('Create quotation'),
        ),
        field(f, 'search', 'Number, customer, project', () {}),
        OutlinedButton(onPressed: vm.search, child: const Text('Search')),
      ]),
      ExpansionTile(
        title: const Text('Filter and sort'),
        children: [
          wrap([
            select(
              f,
              'status',
              'Status',
              labels([
                'DRAFT',
                'SENT',
                'APPROVED',
                'REJECTED',
                'EXPIRED',
                'CANCELLED',
                'CONVERTED',
              ]),
              vm.search,
              optional: true,
            ),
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
            TextButton(
              onPressed: () {
                f.remove('from');
                f.remove('to');
                vm.search();
              },
              child: const Text('Clear dates'),
            ),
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
      if (vm.rows.isEmpty && !vm.busy)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('No quotations found.'),
        ),
      for (final q in vm.rows)
        Card(
          child: InkWell(
            onTap: () => vm.open(q.id),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: wrap([
                SizedBox(
                  width: 210,
                  child: Text(
                    '${q.quotationNo}   ${q.customer['name']}\n${q.project?['name'] ?? 'No project'}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  'Issued  ${day(q.quotationDate)}\nValid through  ${day(q.validUntil)}',
                ),
                Text('₹${q.totalAmount}'),
                Chip(label: Text(q.status)),
                const Icon(Icons.chevron_right),
              ]),
            ),
          ),
        ),
      wrap([
        IconButton(
          onPressed: vm.page > 1
              ? () {
                  vm.page--;
                  vm.run(vm.load);
                }
              : null,
          icon: const Icon(Icons.navigate_before),
        ),
        Text('Page ${vm.page} of ${vm.pages == 0 ? 1 : vm.pages}'),
        IconButton(
          onPressed: vm.page < vm.pages
              ? () {
                  vm.page++;
                  vm.run(vm.load);
                }
              : null,
          icon: const Icon(Icons.navigate_next),
        ),
      ]),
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
        wrap([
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
        child: OutlinedButton.icon(
          onPressed: () {
            vm.items.add(vm.line());
            vm.changed();
          },
          icon: const Icon(Icons.add),
          label: const Text('Add item'),
        ),
      ),
      card([
        const Text('Additional quotation discount'),
        wrap(discount(d, vm)),
        SwitchListTile(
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
        if (vm.preview != null)
          summary(vm.preview!)
        else
          Text(
            vm.previewError ??
                'Select a customer and enter item prices to preview totals.',
          ),
        field(d, 'notes', 'Notes', vm.changed, wide: true),
        field(
          d,
          'termsAndConditions',
          'Terms and conditions',
          vm.changed,
          wide: true,
        ),
        FilledButton(
          onPressed: vm.preview == null ? null : vm.save,
          child: const Text('Save draft'),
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
        Text('Item ${n + 1}'),
        IconButton(
          tooltip: 'Move up',
          onPressed: n == 0 ? null : () => move(n - 1),
          icon: const Icon(Icons.arrow_upward),
        ),
        IconButton(
          tooltip: 'Move down',
          onPressed: n + 1 == vm.items.length ? null : () => move(n + 1),
          icon: const Icon(Icons.arrow_downward),
        ),
        IconButton(
          tooltip: 'Remove',
          onPressed: vm.items.length == 1
              ? null
              : () {
                  vm.items.removeAt(n);
                  vm.changed();
                },
          icon: const Icon(Icons.delete_outline),
        ),
      ]),
      wrap([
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
            field(i, k, '$k (mm)', vm.changed, number: true),
        if (measured)
          field(
            i,
            'measurement',
            'Manual ${i['unit']} per item',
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

  Widget amounts(Json i) => Text(
    'Measure ${i['measurement']}   •   Billable ${i['billableQuantity']} ${i['unit']} × ₹${i['unitPrice']}   •   Discount ₹${i['discountAmount']} + ₹${i['allocatedDiscount']}   •   GST ${i['taxRate']}% (₹${i['taxAmount']})   •   Total ₹${i['totalAmount']}',
  );
  Widget summary(Json q) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Subtotal ₹${q['subtotal']}   •   Item discounts ₹${q['itemDiscounts']}   •   Additional discount ₹${q['discountAmount']}\nTaxable ₹${q['taxableAmount']}   •   CGST ₹${q['cgstAmount']}   •   SGST ₹${q['sgstAmount']}   •   IGST ₹${q['igstAmount']}',
      ),
      Text(
        'Grand total ₹${q['totalAmount']}',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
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
      if (s == 'APPROVED') 'convert-to-order': 'Convert to order',
      if (['DRAFT', 'SENT', 'APPROVED'].contains(s))
        'cancel': 'Cancel quotation',
    };
    return [
      wrap([
        Chip(label: Text(s)),
        if (s == 'DRAFT')
          FilledButton(onPressed: () => vm.edit(q), child: const Text('Edit')),
        for (final a in actions.entries)
          OutlinedButton(
            onPressed: () => confirm(context, vm, a),
            child: Text(a.value),
          ),
        if (q['order'] != null)
          FilledButton(
            onPressed: () =>
                OrderDetailPageRoute(orderId: q['order']['id']).go(context),
            child: Text('View ${q['order']['orderCode']}'),
          ),
        for (final action in ['Download PDF', 'Print', 'Share'])
          TextButton(
            onPressed: () => vm.run(() async {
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
            }),
            child: Text(action),
          ),
      ]),
      card([
        Text(
          [
            c['name'],
            c['phone'],
            c['email'],
            c['address'],
            q['project']?['name'],
          ].whereType<String>().join(' • '),
        ),
        Text(
          "Issued ${day(q['quotationDate'])}   •   Valid through ${day(q['validUntil'])}",
        ),
      ]),
      for (final i in q['items'])
        card([
          Text("${i['quantity']} × ${i['name']}"),
          if (i['description'] != null) Text(i['description']),
          Text(
            [
              for (final k in ['width', 'height', 'depth', 'length'])
                if (i[k] != null) '$k ${i[k]} mm',
            ].join('   '),
          ),
          amounts(i),
        ]),
      card([
        summary(q),
        if (q['notes'] != null) Text(q['notes']),
        if (q['termsAndConditions'] != null) Text(q['termsAndConditions']),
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
            FilledButton(
              onPressed: convert && data.isEmpty
                  ? null
                  : () => Navigator.pop(ctx, true),
              child: Text(action.value),
            ),
          ],
        ),
      ),
    );
    if (ok == true) await vm.act(action.key, data['factoryId']);
  }
}
