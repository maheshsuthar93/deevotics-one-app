import 'package:deevotics_one/core/util/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('phone dialogs use 12 logical pixels on each side', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in [
      const Size(360, 740),
      const Size(430, 900),
      const Size(800, 1000),
      const Size(1280, 900),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              final theme = Theme.of(context);
              expect(MediaQuery.sizeOf(context), size);
              final dialogs = ResponsiveHelper.dialogTheme(
                context,
                theme.dialogTheme,
              );
              if (size.width >= 600) expect(dialogs, same(theme.dialogTheme));
              return Theme(
                data: theme.copyWith(dialogTheme: dialogs),
                child: const AlertDialog(content: Text('Confirm')),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      if (size.width < 600) {
        expect(rect.left, 12);
        expect(size.width - rect.right, 12);
      }
    }
  });
}
