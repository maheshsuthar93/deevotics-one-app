import 'package:deevotics_one/features/subscription_management/presentation/widgets/subscription_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('subscription dialog scrollbar has an attached controller', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SubscriptionDialog(
          title: 'Test form',
          content: const SizedBox(height: 1400),
          actions: const [],
          onClose: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('modal host owns controllers until the route is removed', (
    tester,
  ) async {
    final controller = _TrackingTextEditingController();
    final requestId = SubscriptionModalRequest.register(
      (_) => TextField(controller: controller),
      [controller],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SubscriptionModalHost(requestId: requestId)),
      ),
    );
    expect(find.byType(TextField), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(SubscriptionModalRequest.lookup(requestId), isNull);
    expect(controller.wasDisposed, isTrue);
  });
}

class _TrackingTextEditingController extends TextEditingController {
  bool wasDisposed = false;

  @override
  void dispose() {
    wasDisposed = true;
    super.dispose();
  }
}
