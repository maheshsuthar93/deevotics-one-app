// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_material_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InventoryMaterialModel _$InventoryMaterialModelFromJson(
  Map<String, dynamic> json,
) => _InventoryMaterialModel(
  id: json['id'] as String,
  name: json['name'] as String,
  unit: json['unit'] as String?,
);

Map<String, dynamic> _$InventoryMaterialModelToJson(
  _InventoryMaterialModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'unit': instance.unit,
};
