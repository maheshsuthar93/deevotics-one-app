import '../../data/models/material_model.dart';

const materialTypes = <(String, String)>[
  ('MDF', 'MDF'),
  ('HDHMR', 'HDHMR'),
  ('PLYWOOD', 'Plywood'),
  ('PARTICLE_BOARD', 'Particle board'),
  ('LAMINATE', 'Laminate'),
  ('ACRYLIC', 'Acrylic'),
  ('ALUMINIUM', 'Aluminium'),
  ('GLASS', 'Glass'),
  ('MIRROR', 'Mirror'),
  ('OTHER', 'Other'),
];

const materialUnits = <(String, String)>[
  ('SHEET', 'Sheet'),
  ('SQM', 'Square metre'),
  ('SQFT', 'Square foot'),
  ('KG', 'Kilogram'),
];

String _number(double n) => n.toString().replaceFirst(RegExp(r'\.0$'), '');

String _words(String value) => value
    .split('_')
    .where((word) => word.isNotEmpty)
    .map((word) => word[0] + word.substring(1).toLowerCase())
    .join(' ');

extension MaterialDisplay on MaterialModel {
  String get typeLabel =>
      materialTypes.where((pair) => pair.$1 == type).firstOrNull?.$2 ??
      _words(type);
  String get unitLabel =>
      materialUnits.where((pair) => pair.$1 == unit).firstOrNull?.$2 ?? unit;
  String get statusLabel => isActive ? 'Active' : 'Inactive';
  String get thicknessLabel =>
      thickness == null ? '—' : '${_number(thickness!)} mm';
  String get grainLabel =>
      grainDirection == null ? '—' : _words(grainDirection!);
  String get sizeLabel {
    final width = defaultWidth, height = defaultHeight;
    if (width == null && height == null) return '—';
    if (width == null) return 'H ${_number(height!)} mm';
    if (height == null) return 'W ${_number(width)} mm';
    return '${_number(width)} × ${_number(height)} mm';
  }

  // The API omits missing attributes from its ordered list of display labels.
  ({String? brand, String? color, String? finish}) get appearance {
    final labels = attributeLabels.iterator;
    String? next(String? key) {
      if (key == null || key.isEmpty) return null;
      return labels.moveNext() ? labels.current : _words(key);
    }

    return (brand: next(brand), color: next(color), finish: next(finish));
  }
}
