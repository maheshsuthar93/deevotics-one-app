// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quotation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Quotation {

 String get id; String get quotationNo; String get status; String get quotationDate; String? get validUntil; String get totalAmount; Map<String, dynamic> get customer; Map<String, dynamic>? get project;
/// Create a copy of Quotation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuotationCopyWith<Quotation> get copyWith => _$QuotationCopyWithImpl<Quotation>(this as Quotation, _$identity);

  /// Serializes this Quotation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Quotation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Quotation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.quotationNo, _this.quotationNo) || other.quotationNo == _this.quotationNo)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quotationDate, _this.quotationDate) || other.quotationDate == _this.quotationDate)&&(identical(other.validUntil, _this.validUntil) || other.validUntil == _this.validUntil)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&const DeepCollectionEquality().equals(other.customer, _this.customer)&&const DeepCollectionEquality().equals(other.project, _this.project));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Quotation;
  return Object.hash(runtimeType,_this.id,_this.quotationNo,_this.status,_this.quotationDate,_this.validUntil,_this.totalAmount,const DeepCollectionEquality().hash(_this.customer),const DeepCollectionEquality().hash(_this.project));
}

@override
String toString() {
  final _this = this as Quotation;
  return 'Quotation(id: ${_this.id}, quotationNo: ${_this.quotationNo}, status: ${_this.status}, quotationDate: ${_this.quotationDate}, validUntil: ${_this.validUntil}, totalAmount: ${_this.totalAmount}, customer: ${_this.customer}, project: ${_this.project})';
}


}

/// @nodoc
abstract mixin class $QuotationCopyWith<$Res>  {
  factory $QuotationCopyWith(Quotation value, $Res Function(Quotation) _then) = _$QuotationCopyWithImpl;
@useResult
$Res call({
 String id, String quotationNo, String status, String quotationDate, String? validUntil, String totalAmount, Map<String, dynamic> customer, Map<String, dynamic>? project
});




}
/// @nodoc
class _$QuotationCopyWithImpl<$Res>
    implements $QuotationCopyWith<$Res> {
  _$QuotationCopyWithImpl(this._self, this._then);

  final Quotation _self;
  final $Res Function(Quotation) _then;

/// Create a copy of Quotation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? quotationNo = null,Object? status = null,Object? quotationDate = null,Object? validUntil = freezed,Object? totalAmount = null,Object? customer = null,Object? project = freezed,}) {
  return _then(Quotation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,quotationNo: null == quotationNo ? _self.quotationNo : quotationNo // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,quotationDate: null == quotationDate ? _self.quotationDate : quotationDate // ignore: cast_nullable_to_non_nullable
as String,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as String,customer: null == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,project: freezed == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [Quotation].
extension QuotationPatterns on Quotation {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Quotation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Quotation() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Quotation value)  $default,){
final _that = this;
switch (_that) {
case _Quotation():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Quotation value)?  $default,){
final _that = this;
switch (_that) {
case _Quotation() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String quotationNo,  String status,  String quotationDate,  String? validUntil,  String totalAmount,  Map<String, dynamic> customer,  Map<String, dynamic>? project)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Quotation() when $default != null:
return $default(_that.id,_that.quotationNo,_that.status,_that.quotationDate,_that.validUntil,_that.totalAmount,_that.customer,_that.project);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String quotationNo,  String status,  String quotationDate,  String? validUntil,  String totalAmount,  Map<String, dynamic> customer,  Map<String, dynamic>? project)  $default,) {final _that = this;
switch (_that) {
case _Quotation():
return $default(_that.id,_that.quotationNo,_that.status,_that.quotationDate,_that.validUntil,_that.totalAmount,_that.customer,_that.project);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String quotationNo,  String status,  String quotationDate,  String? validUntil,  String totalAmount,  Map<String, dynamic> customer,  Map<String, dynamic>? project)?  $default,) {final _that = this;
switch (_that) {
case _Quotation() when $default != null:
return $default(_that.id,_that.quotationNo,_that.status,_that.quotationDate,_that.validUntil,_that.totalAmount,_that.customer,_that.project);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Quotation implements Quotation {
  const _Quotation({required this.id, required this.quotationNo, required this.status, required this.quotationDate, this.validUntil, required this.totalAmount, required  Map<String, dynamic> customer,  Map<String, dynamic>? project}): _customer = customer,_project = project;
  factory _Quotation.fromJson(Map<String, dynamic> json) => _$QuotationFromJson(json);

@override final  String id;
@override final  String quotationNo;
@override final  String status;
@override final  String quotationDate;
@override final  String? validUntil;
@override final  String totalAmount;
 final  Map<String, dynamic> _customer;
@override Map<String, dynamic> get customer {
  if (_customer is EqualUnmodifiableMapView) return _customer;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_customer);
}

 final  Map<String, dynamic>? _project;
@override Map<String, dynamic>? get project {
  final value = _project;
  if (value == null) return null;
  if (_project is EqualUnmodifiableMapView) return _project;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Quotation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuotationCopyWith<_Quotation> get copyWith => __$QuotationCopyWithImpl<_Quotation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuotationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Quotation&&(identical(other.id, id) || other.id == id)&&(identical(other.quotationNo, quotationNo) || other.quotationNo == quotationNo)&&(identical(other.status, status) || other.status == status)&&(identical(other.quotationDate, quotationDate) || other.quotationDate == quotationDate)&&(identical(other.validUntil, validUntil) || other.validUntil == validUntil)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&const DeepCollectionEquality().equals(other.customer, _customer)&&const DeepCollectionEquality().equals(other.project, _project));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,quotationNo,status,quotationDate,validUntil,totalAmount,const DeepCollectionEquality().hash(_customer),const DeepCollectionEquality().hash(_project));
}

@override
String toString() {
    return 'Quotation(id: $id, quotationNo: $quotationNo, status: $status, quotationDate: $quotationDate, validUntil: $validUntil, totalAmount: $totalAmount, customer: $customer, project: $project)';
}


}

/// @nodoc
abstract mixin class _$QuotationCopyWith<$Res> implements $QuotationCopyWith<$Res> {
  factory _$QuotationCopyWith(_Quotation value, $Res Function(_Quotation) _then) = __$QuotationCopyWithImpl;
@override @useResult
$Res call({
 String id, String quotationNo, String status, String quotationDate, String? validUntil, String totalAmount, Map<String, dynamic> customer, Map<String, dynamic>? project
});




}
/// @nodoc
class __$QuotationCopyWithImpl<$Res>
    implements _$QuotationCopyWith<$Res> {
  __$QuotationCopyWithImpl(this._self, this._then);

  final _Quotation _self;
  final $Res Function(_Quotation) _then;

/// Create a copy of Quotation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? quotationNo = null,Object? status = null,Object? quotationDate = null,Object? validUntil = freezed,Object? totalAmount = null,Object? customer = null,Object? project = freezed,}) {
  return _then(_Quotation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,quotationNo: null == quotationNo ? _self.quotationNo : quotationNo // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,quotationDate: null == quotationDate ? _self.quotationDate : quotationDate // ignore: cast_nullable_to_non_nullable
as String,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as String,customer: null == customer ? _self._customer : customer // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,project: freezed == project ? _self._project : project // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
