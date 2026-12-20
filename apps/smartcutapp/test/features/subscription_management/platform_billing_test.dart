import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/companies/data/data_sources/remote/platform_api.dart';
import 'package:deevotics_one/features/subscription_management/presentation/views/platform_billing_page.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final payment in [true, false]) {
    testWidgets(
      payment ? 'Payment review and search' : 'Invoice details and filters',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(payment ? 1200 : 370, 800);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final requests = <RequestOptions>[];
        var empty = true;
        final dio = Dio();
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              final page = options.queryParameters['page'] as int;
              final multiple =
                  payment && options.queryParameters['status'] == null;
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'success': true,
                    'message': 'ok',
                    'statusCode': 200,
                    'pagination': {
                      'page': page,
                      'limit': 8,
                      'total': empty
                          ? 0
                          : multiple
                          ? 9
                          : 1,
                      'totalPages': empty
                          ? 1
                          : multiple
                          ? 2
                          : 1,
                      'analytics': {
                        'all': 1,
                        'counts': {'PENDING': 1},
                      },
                    },
                    'data': [
                      for (
                        int i = 0;
                        !empty && i < (multiple && page == 1 ? 8 : 1);
                        i++
                      )
                        {
                          'id': '12345',
                          'currency': 'INR',
                          'status': 'PENDING',
                          'createdAt': '2026-11-02T12:00:00Z',
                          if (payment) ...{
                            'subscription': {
                              'company': {
                                'name': page == 2
                                    ? 'Next company'
                                    : i == 0
                                    ? 'Acme'
                                    : 'Company $i',
                              },
                            },
                            'transactionReference': 'UPI-123',
                            'amount': '2000',
                            'paymentMethod': 'UPI',
                            'provider': 'MANUAL',
                            'submittedAt': '2026-11-02T12:00:00Z',
                          } else ...{
                            'customerName': 'Acme',
                            'quoteNumber': 'Q-123',
                            'planNameSnapshot': 'Pro',
                            'totalAmount': '2000',
                            'payments': [],
                            'subtotal': '1800',
                            'totalTaxAmount': '200',
                          },
                        },
                    ],
                  },
                ),
              );
            },
          ),
        );
        sl.registerSingleton(PlatformApi(ApiClient(dio)));
        addTearDown(() => sl.reset());
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: payment
                  ? const PlatformBillingPage.payments()
                  : const PlatformBillingPage.invoices(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(EmptyStateWidget), findsOneWidget);
        expect(
          find.text(payment ? 'No payments yet' : 'No invoices yet'),
          findsOneWidget,
        );
        empty = false;
        await tester.tap(find.text('Refresh'));
        await tester.pumpAndSettle();
        expect(find.byType(DataTableWidget), findsOneWidget);
        expect(find.byType(TableStatusValue), findsWidgets);
        expect(requests.last.queryParameters['limit'], 8);
        expect(find.text('Acme'), findsOneWidget);
        expect(find.text('₹2,000.00'), findsWidgets);
        if (payment) {
          await tester.tap(find.byTooltip('Next page'));
          await tester.pumpAndSettle();
          expect(requests.last.queryParameters['page'], 2);
          expect(find.text('Next company'), findsOneWidget);
          expect(find.text('Acme'), findsNothing);
        }
        await tester.tap(find.text('Pending  1'));
        await tester.pumpAndSettle();
        expect(requests.last.queryParameters['status'], 'PENDING');
        expect(requests.last.queryParameters['page'], 1);
        await tester.enterText(find.byType(EditableText), 'Acme');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(requests.last.queryParameters['search'], 'Acme');
        await tester.tap(find.widgetWithText(TableValue, 'Acme'));
        await tester.pumpAndSettle();
        expect(
          find.text(payment ? 'Payment details' : 'Quote details'),
          findsOneWidget,
        );
        if (!payment) expect(find.text('Total tax'), findsOneWidget);
        final action = find.text(payment ? 'Verify payment' : 'Cancel quote');
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(find.text('Back'), findsOneWidget);
        expect(requests.every((r) => r.method == 'GET'), isTrue);
      },
    );
  }
}
