import 'package:deevotics_one/core/util/stock_quantity.dart';
import 'package:deevotics_one/features/inventories/data/models/inventory_model.dart';
import 'package:deevotics_one/features/create_package/data/models/available_package_hardware_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Decimal stock accepts JSON strings and legacy numbers', () {
    final balance = InventoryModel.fromJson({
      'id': 'b',
      'onHand': '2.125',
      'reserved': 1,
      'available': '1.125',
      'minStock': '1.5',
      'lowStock': true,
      'warehouse': {
        'id': 'w',
        'name': 'Warehouse',
        'factory': {'id': 'f', 'name': 'Factory'},
      },
      'hardware': {'id': 'h', 'name': 'Band', 'unit': 'METER'},
    });
    expect(balance.available, 1.125);
    expect(balance.lowStock, isTrue);
    expect(balance.hardware?.unit, 'METER');
    final line = AvailablePackageHardwareModel.fromJson({
      'id': 'h',
      'name': 'Band',
      'code': 'B',
      'unit': 'METER',
      'type': 'EDGE_BAND',
      'availableStock': '0.125',
    });
    expect(line.availableStock, 0.125);
  });
  test('Quantities respect configured units and scale', () {
    expect(validStockQuantity('0.125', 'KG'), isTrue);
    expect(validStockQuantity('1.125', 'PCS'), isFalse);
    expect(validStockQuantity('0.0001', 'METER'), isFalse);
    expect(validStockQuantity('1.0', 'PAIR'), isTrue);
    expect(validStockQuantity('0', 'BOX'), isFalse);
    expect(validStockQuantity('0', 'BOX', allowZero: true), isTrue);
  });
}
