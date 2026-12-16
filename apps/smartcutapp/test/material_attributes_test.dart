import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/materials/data/models/material_model.dart';
import 'package:deevotics_one/features/materials/presentation/viewmodels/materials_view_model.dart';
import 'package:deevotics_one/features/materials/presentation/views/materials_page.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Materials extends Fake implements MaterialsViewModel {
  @override
  MaterialMetadata metadata = {
    'brand': {'ACTION_TESA': 'Action TESA', 'FUTURE_BRAND': 'Future Brand'},
    'color': {'OFF_WHITE': 'Off White'},
    'finish': {'HIGH_GLOSS': 'High Gloss'},
  };
  @override
  Future<String?> loadMetadata() async => null;

  Map<String, dynamic>? saved;
  @override
  Future<String?> saveMaterial({
    String? materialId,
    required Map<String, dynamic> data,
  }) async {
    saved = data;
    return 'An equivalent material already exists.';
  }

  @override
  void dispose() {}
}

void main() {
  late _Materials vm;
  setUp(() {
    vm = _Materials();
    sl.registerFactory<MaterialsViewModel>(() => vm);
  });
  tearDown(() => sl.reset());
  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is TextFormFieldWidget && widget.labelText == label,
    ),
    matching: find.byType(EditableText),
  );
  Future<void> enter(WidgetTester tester, String label, String value) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), value);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Backend options suggest an editable name and reject custom values',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MaterialApp(home: MaterialFormPage()));
      await tester.pumpAndSettle();
      await enter(tester, 'Thickness (mm)', '18');
      await enter(tester, 'Brand', 'fut');
      await tester.tap(find.text('Future Brand'));
      await tester.pumpAndSettle();
      await enter(tester, 'Color', 'Off White');
      await enter(tester, 'Finish', 'High Gloss');
      expect(
        find.text('Future Brand MDF 18 mm Off White High Gloss'),
        findsOneWidget,
      );
      await enter(tester, 'Name', 'Custom display name');
      await enter(tester, 'Thickness (mm)', '12');
      await enter(tester, 'Brand', 'unknown');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(vm.saved, isNull);
      expect(find.textContaining('Select a listed brand'), findsOneWidget);
      await enter(tester, 'Brand', 'Action TESA');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(vm.saved?['brand'], 'ACTION_TESA');
      expect(vm.saved?['color'], 'OFF_WHITE');
      expect(vm.saved?['finish'], 'HIGH_GLOSS');
      expect(vm.saved?['name'], 'Custom display name');
      expect(
        find.text('An equivalent material already exists.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Editing preserves a custom name and permits clearing attributes',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MaterialFormPage(
            material: MaterialModel(
              id: 'm',
              companyId: 'c',
              name: 'Existing panel',
              code: 'MDF-001',
              type: 'MDF',
              unit: 'SHEET',
              isActive: true,
              thickness: 18,
              brand: 'ACTION_TESA',
              finish: 'HIGH_GLOSS',
              color: 'OFF_WHITE',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Action TESA'), findsOneWidget);
      for (final key in ['Brand', 'Color', 'Finish']) {
        await enter(tester, key, '');
      }
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(vm.saved?['name'], 'Existing panel');
      for (final key in ['brand', 'color', 'finish']) {
        expect(vm.saved, containsPair(key, null));
      }
    },
  );
}
