// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InventoryModel _$InventoryModelFromJson(Map<String, dynamic> json) =>
    _InventoryModel(
      id: json['id'] as String,
      materialId: json['materialId'] as String?,
      hardwareId: json['hardwareId'] as String?,
      available: stockQuantity(json['available']),
      onHand: stockQuantity(json['onHand']),
      reserved: stockQuantity(json['reserved']),
      minStock: json['minStock'] == null ? 0 : stockQuantity(json['minStock']),
      offcutAreaSqm: json['offcutAreaSqm'] == null
          ? 0
          : stockQuantity(json['offcutAreaSqm']),
      fullSheetCount: (json['fullSheetCount'] as num?)?.toInt() ?? 0,
      offcutCount: (json['offcutCount'] as num?)?.toInt() ?? 0,
      reservedOffcutCount: (json['reservedOffcutCount'] as num?)?.toInt() ?? 0,
      lowStock: json['lowStock'] as bool? ?? false,
      warehouse: WarehouseModel.fromJson(
        json['warehouse'] as Map<String, dynamic>,
      ),
      material: json['material'] == null
          ? null
          : InventoryMaterialModel.fromJson(
              json['material'] as Map<String, dynamic>,
            ),
      hardware: json['hardware'] == null
          ? null
          : InventoryHardwareModel.fromJson(
              json['hardware'] as Map<String, dynamic>,
            ),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$InventoryModelToJson(_InventoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'materialId': instance.materialId,
      'hardwareId': instance.hardwareId,
      'available': instance.available,
      'onHand': instance.onHand,
      'reserved': instance.reserved,
      'minStock': instance.minStock,
      'offcutAreaSqm': instance.offcutAreaSqm,
      'fullSheetCount': instance.fullSheetCount,
      'offcutCount': instance.offcutCount,
      'reservedOffcutCount': instance.reservedOffcutCount,
      'lowStock': instance.lowStock,
      'warehouse': instance.warehouse,
      'material': instance.material,
      'hardware': instance.hardware,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

_WarehouseModel _$WarehouseModelFromJson(Map<String, dynamic> json) =>
    _WarehouseModel(
      id: json['id'] as String,
      name: json['name'] as String,
      factory: FactoryModel.fromJson(json['factory'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$WarehouseModelToJson(_WarehouseModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'factory': instance.factory,
    };

_FactoryModel _$FactoryModelFromJson(Map<String, dynamic> json) =>
    _FactoryModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$FactoryModelToJson(_FactoryModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
