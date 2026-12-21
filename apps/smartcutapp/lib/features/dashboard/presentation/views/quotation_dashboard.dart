import 'package:flutter/material.dart';

import '../../../../core/core_injection.dart';
import '../../../../core/router/route_config.dart';
import '../../../quotations/data/quotation_repository.dart';

class QuotationDashboard extends StatefulWidget {
  const QuotationDashboard({super.key});
  @override
  State<QuotationDashboard> createState() => _QuotationDashboardState();
}

class _QuotationDashboardState extends State<QuotationDashboard> {
  Future<Json> load() => sl<QuotationRepository>().read('summary');
  late Future<Json> result = load();
  @override
  Widget build(BuildContext context) => FutureBuilder<Json>(
    future: result,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: OutlinedButton(
            onPressed: () => setState(() => result = load()),
            child: const Text('Retry dashboard'),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final d = snapshot.data!;
      final style = Theme.of(context).textTheme;
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text('Quotation overview', style: style.headlineSmall),
              FilledButton(
                onPressed: () => const QuotationsRoute().go(context),
                child: const Text('View quotations'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final entry in <String, dynamic>{
                'Total quotations': d['total'],
                'Total value': '₹${d['value']}',
                for (final status in [
                  'Draft',
                  'Sent',
                  'Approved',
                  'Rejected',
                  'Expired',
                  'Cancelled',
                  'Converted',
                ])
                  status: d['counts'][status.toUpperCase()] ?? 0,
              }.entries)
                SizedBox(
                  width: 208,
                  child: Card(
                    child: ListTile(
                      title: Text(entry.key),
                      subtitle: Text('${entry.value}', style: style.titleLarge),
                    ),
                  ),
                ),
            ],
          ),
          for (final key in ['recent', 'customers', 'projects']) ...[
            const SizedBox(height: 18),
            Text(
              'Recent ${key == 'recent' ? 'quotations' : key}',
              style: style.titleMedium,
            ),
            if (d[key].isEmpty) const Text('No records yet'),
            for (final item in d[key])
              Card(
                child: key == 'recent'
                    ? ListTile(
                        title: Text(
                          "${item['quotationNo']} · ${item['customer']['name']}",
                        ),
                        subtitle: Text(
                          "${item['status']}   ₹${item['totalAmount']}",
                        ),
                      )
                    : ListTile(title: Text(item['name'])),
              ),
          ],
        ],
      );
    },
  );
}
