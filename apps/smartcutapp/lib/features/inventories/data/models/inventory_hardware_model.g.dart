// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_hardware_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InventoryHardwareModel _$InventoryHardwareModelFromJson(
  Map<String, dynamic> json,
) => _InventoryHardwareModel(
  id: json['id'] as String,
  name: json['name'] as String,
  unit: json['unit'] as String?,
);

Map<String, dynamic> _$InventoryHardwareModelToJson(
  _InventoryHardwareModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'unit': instance.unit,
};
