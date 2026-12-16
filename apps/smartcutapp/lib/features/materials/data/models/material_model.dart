/// Attribute → enum key → display label, supplied by the Material Master API.
typedef MaterialMetadata = Map<String, Map<String, String>>;

class MaterialModel {
  const MaterialModel({
    required this.id,
    required this.companyId,
    required this.name,
    this.attributeLabels = const [],
    this.brand,
    this.color,
    this.finish,
    this.designCode,
    this.specification,
    this.defaultWidth,
    this.defaultHeight,
    this.grainDirection,

    required this.code,
    required this.type,
    required this.unit,
    required this.isActive,
    this.thickness,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String companyId;
  final String name;
  final List<String> attributeLabels;
  final String? brand;
  final String? color;
  final String? finish;
  final String? designCode;
  final String? specification;
  final double? defaultWidth;
  final double? defaultHeight;
  final String? grainDirection;

  final String code;
  final String type;
  final String unit;
  final bool isActive;
  final double? thickness;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory MaterialModel.fromJson(Map<String, dynamic> json) => MaterialModel(
    id: json['id'] as String,
    companyId: json['companyId'] as String,
    name: json['name'] as String,
    attributeLabels:
        (json['attributeLabels'] as List?)?.cast<String>() ?? const [],
    brand: json['brand'] as String?,
    color: json['color'] as String?,
    finish: json['finish'] as String?,
    designCode: json['designCode'] as String?,
    specification: json['specification'] as String?,
    defaultWidth: (json['defaultWidth'] as num?)?.toDouble(),
    defaultHeight: (json['defaultHeight'] as num?)?.toDouble(),
    grainDirection: json['grainDirection'] as String?,

    code: json['code'] as String,
    type: json['type'] as String,
    unit: json['unit'] as String,
    isActive: json['isActive'] as bool? ?? true,
    thickness: (json['thickness'] as num?)?.toDouble(),
    createdAt: json['createdAt'] == null
        ? null
        : DateTime.tryParse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] == null
        ? null
        : DateTime.tryParse(json['updatedAt'] as String),
  );
}
