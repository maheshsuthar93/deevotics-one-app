import 'package:freezed_annotation/freezed_annotation.dart';
part 'quotation.freezed.dart';
part 'quotation.g.dart';

@freezed
abstract class Quotation with _$Quotation {
  const factory Quotation({
    required String id,
    required String quotationNo,
    required String status,
    required String quotationDate,
    String? validUntil,
    required String totalAmount,
    required Map<String, dynamic> customer,
    Map<String, dynamic>? project,
  }) = _Quotation;
  factory Quotation.fromJson(Map<String, dynamic> json) =>
      _$QuotationFromJson(json);
}
