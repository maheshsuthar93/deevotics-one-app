import 'package:deevotics_one/core/util/sheet_stock_changes.dart';
import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/features/materials/data/models/material_model.dart';
import 'package:deevotics_one/features/physical_sheets/physical_sheets_view_model.dart';
import 'package:deevotics_one/features/physical_sheets/presentation/quick_add_offcuts_dialog.dart';
import 'package:deevotics_one/features/warehouses/data/models/warehouse_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Sheets extends Fake implements PhysicalSheetsViewModel {
  @override
  final materials = [
    const MaterialModel(
      id: 'm',
      companyId: 'c',
      name: 'Oak',
      code: 'A',
      type: 'MDF',
      unit: 'SQM',
      isActive: true,
      thickness: 18,
    ),
  ];
  @override
  final warehouses = [
    const WarehouseModel(
      id: 'w',
      companyId: 'c',
      factoryId: 'f',
      name: 'Main',
      status: WarehouseStatus.active,
    ),
  ];
  final requests = <Map<String, dynamic>>[];
  int loads = 0;
  @override
  Future<void> load({int page = 1, String? search}) async {
    loads++;
  }

  @override
  Future<String?> registerOffcuts(Map<String, dynamic> data) async {
    requests.add(data);
    return requests.length == 1 ? 'Try again' : null;
  }
}

void main() {
  for (final finish in ['Save', 'Close dialog']) {
    testWidgets('Retry, add next, then $finish refreshes once', (tester) async {
      if (finish == 'Close dialog') {
        await tester.binding.setSurfaceSize(const Size(360, 850));
        addTearDown(() => tester.binding.setSurfaceSize(null));
      }
      final vm = _Sheets();
      final revision = sheetStockRevision.value;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showQuickAddOffcuts(context, vm),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tap('Open');
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'Oak');
      await tester.pumpAndSettle();
      await tap('A · Oak');
      await tester.enterText(fields.at(1), 'Ma');
      await tester.pumpAndSettle();
      await tap('Main');
      await tester.enterText(fields.at(2), '100');
      await tester.enterText(fields.at(3), '200');
      await tester.enterText(fields.at(4), '3');
      await tap('Save & Add Next');
      expect(find.text('Try again'), findsOneWidget);
      await tap('Save & Add Next');
      expect(vm.requests.last, vm.requests.first);
      expect(find.text('Offcuts added this session · 3'), findsOneWidget);
      EditableText field(int i) => tester.widget<EditableText>(fields.at(i));
      expect(field(2).focusNode.hasFocus, isTrue);
      expect(field(2).controller.text, isEmpty);
      expect(field(3).controller.text, isEmpty);
      expect(field(4).controller.text, '1');
      expect(vm.loads, 0);
      expect(sheetStockRevision.value, revision);
      await tester.enterText(fields.at(2), '300');
      await tester.enterText(fields.at(3), '400');
      expect(find.text('Cancel'), findsNothing);
      if (finish == 'Save') {
        await tap(finish);
      } else {
        await tester.tap(find.byTooltip(finish));
        await tester.pumpAndSettle();
      }
      expect(vm.loads, 1);
      expect(sheetStockRevision.value, revision + 1);
      expect(find.byType(Dialog), findsNothing);
      expect(vm.requests.length, finish == 'Save' ? 3 : 2);
      if (finish == 'Save') {
        expect(
          vm.requests.last['referenceId'],
          isNot(vm.requests.first['referenceId']),
        );
        expect(vm.requests.last['materialId'], 'm');
        expect(vm.requests.last['warehouseId'], 'w');
      }
    });
  }
}
