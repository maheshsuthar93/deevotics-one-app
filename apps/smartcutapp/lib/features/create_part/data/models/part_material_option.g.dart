// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'part_material_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PartMaterialOption _$PartMaterialOptionFromJson(Map<String, dynamic> json) =>
    _PartMaterialOption(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String?,
      thickness: (json['thickness'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PartMaterialOptionToJson(_PartMaterialOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'thickness': instance.thickness,
    };
