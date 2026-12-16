import 'dart:math';

/// Prisma decimals arrive as strings. Older servers return JSON numbers.
double stockQuantity(Object? value) => double.parse(value.toString());

bool validStockQuantity(String text, String unit, {bool allowZero = false}) {
  final value = double.tryParse(text);
  if (value == null ||
      !value.isFinite ||
      value < 0 ||
      (!allowZero && value == 0)) {
    return false;
  }
  return RegExp(r'^\d+(?:\.\d{1,3})?$').hasMatch(text) &&
      (['KG', 'METER', 'SQM', 'SQFT'].contains(unit) ||
          value == value.truncateToDouble());
}

/// A stable UUID for retries of one submitted inventory request.
String stockReference() {
  final random = Random.secure();
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replaceAllMapped(
    RegExp('[xy]'),
    (m) {
      final bits = m[0] == 'y' ? 8 + random.nextInt(4) : random.nextInt(16);
      return bits.toRadixString(16);
    },
  );
}
