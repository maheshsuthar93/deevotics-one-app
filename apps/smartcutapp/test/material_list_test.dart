import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/materials/data/models/material_model.dart';
import 'package:deevotics_one/features/materials/domain/repositories/material_repository.dart';
import 'package:deevotics_one/features/materials/materials_injections.dart';
import 'package:deevotics_one/features/materials/presentation/views/material_details_dialog.dart';
import 'package:deevotics_one/features/materials/presentation/views/materials_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Either, right;

final _panel = MaterialModel(
  id: 'm',
  companyId: 'c',
  code: 'MDF-000001',
  name: 'Cloud panel',
  type: 'MDF',
  unit: 'SHEET',
  thickness: 18,
  isActive: true,
  color: 'OFF_WHITE',
  finish: 'HIGH_GLOSS',
  attributeLabels: const ['Off White', 'High Gloss'],
  designCode: 'D-14',
  defaultWidth: 2440,
  defaultHeight: 1220,
  grainDirection: 'LENGTH',
  specification: 'Exterior grade. ' * 30,
  createdAt: DateTime(2026, 12, 16),
);

class _Repository extends Fake implements MaterialRepository {
  @override
  Future<Either<Failure, PaginatedResult<MaterialModel>>> getMaterials({
    required int page,
    required int limit,
    String? search,
  }) async => right(
    PaginatedResult(items: [_panel], page: page, total: 1, totalPages: 1),
  );
}

void main() {
  tearDown(() => sl.reset());
  for (final desktop in [true, false]) {
    testWidgets('Material details on ${desktop ? 'desktop' : 'mobile'}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(
        desktop ? const Size(1350, 850) : const Size(360, 640),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));
      FlutterSecureStorage.setMockInitialValues({
        if (desktop) 'auth_user_role': 'ADMIN',
      });
      sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
      initMaterials();
      await sl.unregister<MaterialRepository>();
      sl.registerSingleton<MaterialRepository>(_Repository());
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: MaterialsPage())),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Off White'), findsOneWidget);
      expect(
        find.byTooltip('Delete material'),
        desktop ? findsOneWidget : findsNothing,
      );
      await tester.tap(
        desktop
            ? find.text('Cloud panel')
            : find.byTooltip('View material details'),
      );
      await tester.pumpAndSettle();
      final dialog = find.byType(MaterialDetailsDialog);
      Finder detail(String text) =>
          find.descendant(of: dialog, matching: find.text(text));
      for (final label in [
        'Material details',
        'Off White',
        'High Gloss',
        'D-14',
        '2440 × 1220 mm',
        'Length',
        '18 mm',
        _panel.specification!,
      ]) {
        expect(detail(label), findsOneWidget);
      }
      expect(detail('Edit material'), desktop ? findsOneWidget : findsNothing);
      await tester.ensureVisible(detail('Created'));
      await tester.pumpAndSettle();
      await tester.tap(detail('Close'));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(find.text('Cloud panel'), findsOneWidget);
    });
  }
}
