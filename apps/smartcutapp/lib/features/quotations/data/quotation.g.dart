// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Quotation _$QuotationFromJson(Map<String, dynamic> json) => _Quotation(
  id: json['id'] as String,
  quotationNo: json['quotationNo'] as String,
  status: json['status'] as String,
  quotationDate: json['quotationDate'] as String,
  validUntil: json['validUntil'] as String?,
  totalAmount: json['totalAmount'] as String,
  customer: json['customer'] as Map<String, dynamic>,
  project: json['project'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$QuotationToJson(_Quotation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'quotationNo': instance.quotationNo,
      'status': instance.status,
      'quotationDate': instance.quotationDate,
      'validUntil': instance.validUntil,
      'totalAmount': instance.totalAmount,
      'customer': instance.customer,
      'project': instance.project,
    };
