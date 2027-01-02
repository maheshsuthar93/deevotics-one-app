import 'package:deevotics_one/features/layout_view/data/model/optimization_material_group_model.dart';
import 'package:deevotics_one/features/layout_view/presentation/extensions/optimization_material_group_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

class _Panel extends Fake implements LayoutItem {
  _Panel(this.width, this.height);

  @override
  final double width;
  @override
  final double height;
}

void main() {
  final sheet = OptimizationSheetModel(
    id: 'first',
    layoutId: 'layout',
    sheetNo: 1,
    width: 2440,
    height: 1220,
    createdAt: DateTime(2027),
    updatedAt: DateTime(2027),
    layoutItems: [
      _Panel(300, 1200),
      _Panel(300, 1200),
      _Panel(764, 300),
      _Panel(764, 300),
    ],
  );

  test('missing percentages use only the active sheet’s placed panels', () {
    final used = sheet.displayUtilizationPercent!;
    expect(used.toStringAsFixed(1), '39.6');
    expect((100 - used).toStringAsFixed(1), '60.4');
    final second = sheet.copyWith(id: 'second', sheetNo: 2, layoutItems: []);
    expect(second.displayUtilizationPercent, 0);
  });

  test('preserves reported usage and avoids division by zero', () {
    expect(
      sheet.copyWith(utilizationPercent: 42).displayUtilizationPercent,
      42,
    );
    expect(sheet.copyWith(width: 0).displayUtilizationPercent, isNull);
  });
}
