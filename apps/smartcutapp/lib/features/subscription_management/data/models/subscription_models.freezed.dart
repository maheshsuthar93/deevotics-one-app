// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubscriptionPlanModel {

 String get id; String get name; String get code; String? get description;@JsonKey(fromJson: _asString) String get monthlyPricePerFactory;@JsonKey(fromJson: _asString) String get yearlyPricePerFactory; String get currency; dynamic get features; bool get isActive; int get sortOrder;
/// Create a copy of SubscriptionPlanModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionPlanModelCopyWith<SubscriptionPlanModel> get copyWith => _$SubscriptionPlanModelCopyWithImpl<SubscriptionPlanModel>(this as SubscriptionPlanModel, _$identity);

  /// Serializes this SubscriptionPlanModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubscriptionPlanModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPlanModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.monthlyPricePerFactory, _this.monthlyPricePerFactory) || other.monthlyPricePerFactory == _this.monthlyPricePerFactory)&&(identical(other.yearlyPricePerFactory, _this.yearlyPricePerFactory) || other.yearlyPricePerFactory == _this.yearlyPricePerFactory)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.features, _this.features)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubscriptionPlanModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.code,_this.description,_this.monthlyPricePerFactory,_this.yearlyPricePerFactory,_this.currency,const DeepCollectionEquality().hash(_this.features),_this.isActive,_this.sortOrder);
}

@override
String toString() {
  final _this = this as SubscriptionPlanModel;
  return 'SubscriptionPlanModel(id: ${_this.id}, name: ${_this.name}, code: ${_this.code}, description: ${_this.description}, monthlyPricePerFactory: ${_this.monthlyPricePerFactory}, yearlyPricePerFactory: ${_this.yearlyPricePerFactory}, currency: ${_this.currency}, features: ${_this.features}, isActive: ${_this.isActive}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $SubscriptionPlanModelCopyWith<$Res>  {
  factory $SubscriptionPlanModelCopyWith(SubscriptionPlanModel value, $Res Function(SubscriptionPlanModel) _then) = _$SubscriptionPlanModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String code, String? description,@JsonKey(fromJson: _asString) String monthlyPricePerFactory,@JsonKey(fromJson: _asString) String yearlyPricePerFactory, String currency, dynamic features, bool isActive, int sortOrder
});




}
/// @nodoc
class _$SubscriptionPlanModelCopyWithImpl<$Res>
    implements $SubscriptionPlanModelCopyWith<$Res> {
  _$SubscriptionPlanModelCopyWithImpl(this._self, this._then);

  final SubscriptionPlanModel _self;
  final $Res Function(SubscriptionPlanModel) _then;

/// Create a copy of SubscriptionPlanModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = null,Object? description = freezed,Object? monthlyPricePerFactory = null,Object? yearlyPricePerFactory = null,Object? currency = null,Object? features = freezed,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(SubscriptionPlanModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,monthlyPricePerFactory: null == monthlyPricePerFactory ? _self.monthlyPricePerFactory : monthlyPricePerFactory // ignore: cast_nullable_to_non_nullable
as String,yearlyPricePerFactory: null == yearlyPricePerFactory ? _self.yearlyPricePerFactory : yearlyPricePerFactory // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,features: freezed == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as dynamic,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionPlanModel].
extension SubscriptionPlanModelPatterns on SubscriptionPlanModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionPlanModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionPlanModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionPlanModel value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionPlanModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionPlanModel value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionPlanModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String? description, @JsonKey(fromJson: _asString)  String monthlyPricePerFactory, @JsonKey(fromJson: _asString)  String yearlyPricePerFactory,  String currency,  dynamic features,  bool isActive,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionPlanModel() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.description,_that.monthlyPricePerFactory,_that.yearlyPricePerFactory,_that.currency,_that.features,_that.isActive,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String? description, @JsonKey(fromJson: _asString)  String monthlyPricePerFactory, @JsonKey(fromJson: _asString)  String yearlyPricePerFactory,  String currency,  dynamic features,  bool isActive,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionPlanModel():
return $default(_that.id,_that.name,_that.code,_that.description,_that.monthlyPricePerFactory,_that.yearlyPricePerFactory,_that.currency,_that.features,_that.isActive,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String code,  String? description, @JsonKey(fromJson: _asString)  String monthlyPricePerFactory, @JsonKey(fromJson: _asString)  String yearlyPricePerFactory,  String currency,  dynamic features,  bool isActive,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionPlanModel() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.description,_that.monthlyPricePerFactory,_that.yearlyPricePerFactory,_that.currency,_that.features,_that.isActive,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubscriptionPlanModel implements SubscriptionPlanModel {
  const _SubscriptionPlanModel({required this.id, required this.name, required this.code, this.description, @JsonKey(fromJson: _asString) required this.monthlyPricePerFactory, @JsonKey(fromJson: _asString) required this.yearlyPricePerFactory, this.currency = 'INR', this.features, this.isActive = true, this.sortOrder = 0});
  factory _SubscriptionPlanModel.fromJson(Map<String, dynamic> json) => _$SubscriptionPlanModelFromJson(json);

@override final  String id;
@override final  String name;
@override final  String code;
@override final  String? description;
@override@JsonKey(fromJson: _asString) final  String monthlyPricePerFactory;
@override@JsonKey(fromJson: _asString) final  String yearlyPricePerFactory;
@override@JsonKey() final  String currency;
@override final  dynamic features;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  int sortOrder;

/// Create a copy of SubscriptionPlanModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionPlanModelCopyWith<_SubscriptionPlanModel> get copyWith => __$SubscriptionPlanModelCopyWithImpl<_SubscriptionPlanModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionPlanModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionPlanModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.description, description) || other.description == description)&&(identical(other.monthlyPricePerFactory, monthlyPricePerFactory) || other.monthlyPricePerFactory == monthlyPricePerFactory)&&(identical(other.yearlyPricePerFactory, yearlyPricePerFactory) || other.yearlyPricePerFactory == yearlyPricePerFactory)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.features, features)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,code,description,monthlyPricePerFactory,yearlyPricePerFactory,currency,const DeepCollectionEquality().hash(features),isActive,sortOrder);
}

@override
String toString() {
    return 'SubscriptionPlanModel(id: $id, name: $name, code: $code, description: $description, monthlyPricePerFactory: $monthlyPricePerFactory, yearlyPricePerFactory: $yearlyPricePerFactory, currency: $currency, features: $features, isActive: $isActive, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionPlanModelCopyWith<$Res> implements $SubscriptionPlanModelCopyWith<$Res> {
  factory _$SubscriptionPlanModelCopyWith(_SubscriptionPlanModel value, $Res Function(_SubscriptionPlanModel) _then) = __$SubscriptionPlanModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String code, String? description,@JsonKey(fromJson: _asString) String monthlyPricePerFactory,@JsonKey(fromJson: _asString) String yearlyPricePerFactory, String currency, dynamic features, bool isActive, int sortOrder
});




}
/// @nodoc
class __$SubscriptionPlanModelCopyWithImpl<$Res>
    implements _$SubscriptionPlanModelCopyWith<$Res> {
  __$SubscriptionPlanModelCopyWithImpl(this._self, this._then);

  final _SubscriptionPlanModel _self;
  final $Res Function(_SubscriptionPlanModel) _then;

/// Create a copy of SubscriptionPlanModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = null,Object? description = freezed,Object? monthlyPricePerFactory = null,Object? yearlyPricePerFactory = null,Object? currency = null,Object? features = freezed,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(_SubscriptionPlanModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,monthlyPricePerFactory: null == monthlyPricePerFactory ? _self.monthlyPricePerFactory : monthlyPricePerFactory // ignore: cast_nullable_to_non_nullable
as String,yearlyPricePerFactory: null == yearlyPricePerFactory ? _self.yearlyPricePerFactory : yearlyPricePerFactory // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,features: freezed == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as dynamic,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SubscriptionPaymentModel {

 String get id; String get subscriptionId;@JsonKey(fromJson: _asString) String get amount; String get currency; PaymentMethod get paymentMethod; SubscriptionPaymentStatus get status; String? get transactionReference; DateTime? get paymentDate; DateTime? get submittedAt; DateTime? get verifiedAt; String? get invoiceNumber; String? get receiptUrl; String? get notes;
/// Create a copy of SubscriptionPaymentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionPaymentModelCopyWith<SubscriptionPaymentModel> get copyWith => _$SubscriptionPaymentModelCopyWithImpl<SubscriptionPaymentModel>(this as SubscriptionPaymentModel, _$identity);

  /// Serializes this SubscriptionPaymentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubscriptionPaymentModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPaymentModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.subscriptionId, _this.subscriptionId) || other.subscriptionId == _this.subscriptionId)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.transactionReference, _this.transactionReference) || other.transactionReference == _this.transactionReference)&&(identical(other.paymentDate, _this.paymentDate) || other.paymentDate == _this.paymentDate)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.verifiedAt, _this.verifiedAt) || other.verifiedAt == _this.verifiedAt)&&(identical(other.invoiceNumber, _this.invoiceNumber) || other.invoiceNumber == _this.invoiceNumber)&&(identical(other.receiptUrl, _this.receiptUrl) || other.receiptUrl == _this.receiptUrl)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubscriptionPaymentModel;
  return Object.hash(runtimeType,_this.id,_this.subscriptionId,_this.amount,_this.currency,_this.paymentMethod,_this.status,_this.transactionReference,_this.paymentDate,_this.submittedAt,_this.verifiedAt,_this.invoiceNumber,_this.receiptUrl,_this.notes);
}

@override
String toString() {
  final _this = this as SubscriptionPaymentModel;
  return 'SubscriptionPaymentModel(id: ${_this.id}, subscriptionId: ${_this.subscriptionId}, amount: ${_this.amount}, currency: ${_this.currency}, paymentMethod: ${_this.paymentMethod}, status: ${_this.status}, transactionReference: ${_this.transactionReference}, paymentDate: ${_this.paymentDate}, submittedAt: ${_this.submittedAt}, verifiedAt: ${_this.verifiedAt}, invoiceNumber: ${_this.invoiceNumber}, receiptUrl: ${_this.receiptUrl}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $SubscriptionPaymentModelCopyWith<$Res>  {
  factory $SubscriptionPaymentModelCopyWith(SubscriptionPaymentModel value, $Res Function(SubscriptionPaymentModel) _then) = _$SubscriptionPaymentModelCopyWithImpl;
@useResult
$Res call({
 String id, String subscriptionId,@JsonKey(fromJson: _asString) String amount, String currency, PaymentMethod paymentMethod, SubscriptionPaymentStatus status, String? transactionReference, DateTime? paymentDate, DateTime? submittedAt, DateTime? verifiedAt, String? invoiceNumber, String? receiptUrl, String? notes
});




}
/// @nodoc
class _$SubscriptionPaymentModelCopyWithImpl<$Res>
    implements $SubscriptionPaymentModelCopyWith<$Res> {
  _$SubscriptionPaymentModelCopyWithImpl(this._self, this._then);

  final SubscriptionPaymentModel _self;
  final $Res Function(SubscriptionPaymentModel) _then;

/// Create a copy of SubscriptionPaymentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? subscriptionId = null,Object? amount = null,Object? currency = null,Object? paymentMethod = null,Object? status = null,Object? transactionReference = freezed,Object? paymentDate = freezed,Object? submittedAt = freezed,Object? verifiedAt = freezed,Object? invoiceNumber = freezed,Object? receiptUrl = freezed,Object? notes = freezed,}) {
  return _then(SubscriptionPaymentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,subscriptionId: null == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionPaymentStatus,transactionReference: freezed == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String?,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,invoiceNumber: freezed == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String?,receiptUrl: freezed == receiptUrl ? _self.receiptUrl : receiptUrl // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionPaymentModel].
extension SubscriptionPaymentModelPatterns on SubscriptionPaymentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionPaymentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionPaymentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionPaymentModel value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionPaymentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionPaymentModel value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionPaymentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String subscriptionId, @JsonKey(fromJson: _asString)  String amount,  String currency,  PaymentMethod paymentMethod,  SubscriptionPaymentStatus status,  String? transactionReference,  DateTime? paymentDate,  DateTime? submittedAt,  DateTime? verifiedAt,  String? invoiceNumber,  String? receiptUrl,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionPaymentModel() when $default != null:
return $default(_that.id,_that.subscriptionId,_that.amount,_that.currency,_that.paymentMethod,_that.status,_that.transactionReference,_that.paymentDate,_that.submittedAt,_that.verifiedAt,_that.invoiceNumber,_that.receiptUrl,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String subscriptionId, @JsonKey(fromJson: _asString)  String amount,  String currency,  PaymentMethod paymentMethod,  SubscriptionPaymentStatus status,  String? transactionReference,  DateTime? paymentDate,  DateTime? submittedAt,  DateTime? verifiedAt,  String? invoiceNumber,  String? receiptUrl,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionPaymentModel():
return $default(_that.id,_that.subscriptionId,_that.amount,_that.currency,_that.paymentMethod,_that.status,_that.transactionReference,_that.paymentDate,_that.submittedAt,_that.verifiedAt,_that.invoiceNumber,_that.receiptUrl,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String subscriptionId, @JsonKey(fromJson: _asString)  String amount,  String currency,  PaymentMethod paymentMethod,  SubscriptionPaymentStatus status,  String? transactionReference,  DateTime? paymentDate,  DateTime? submittedAt,  DateTime? verifiedAt,  String? invoiceNumber,  String? receiptUrl,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionPaymentModel() when $default != null:
return $default(_that.id,_that.subscriptionId,_that.amount,_that.currency,_that.paymentMethod,_that.status,_that.transactionReference,_that.paymentDate,_that.submittedAt,_that.verifiedAt,_that.invoiceNumber,_that.receiptUrl,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubscriptionPaymentModel implements SubscriptionPaymentModel {
  const _SubscriptionPaymentModel({required this.id, required this.subscriptionId, @JsonKey(fromJson: _asString) required this.amount, this.currency = 'INR', required this.paymentMethod, required this.status, this.transactionReference, this.paymentDate, this.submittedAt, this.verifiedAt, this.invoiceNumber, this.receiptUrl, this.notes});
  factory _SubscriptionPaymentModel.fromJson(Map<String, dynamic> json) => _$SubscriptionPaymentModelFromJson(json);

@override final  String id;
@override final  String subscriptionId;
@override@JsonKey(fromJson: _asString) final  String amount;
@override@JsonKey() final  String currency;
@override final  PaymentMethod paymentMethod;
@override final  SubscriptionPaymentStatus status;
@override final  String? transactionReference;
@override final  DateTime? paymentDate;
@override final  DateTime? submittedAt;
@override final  DateTime? verifiedAt;
@override final  String? invoiceNumber;
@override final  String? receiptUrl;
@override final  String? notes;

/// Create a copy of SubscriptionPaymentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionPaymentModelCopyWith<_SubscriptionPaymentModel> get copyWith => __$SubscriptionPaymentModelCopyWithImpl<_SubscriptionPaymentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionPaymentModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionPaymentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.subscriptionId, subscriptionId) || other.subscriptionId == subscriptionId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.status, status) || other.status == status)&&(identical(other.transactionReference, transactionReference) || other.transactionReference == transactionReference)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.verifiedAt, verifiedAt) || other.verifiedAt == verifiedAt)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.receiptUrl, receiptUrl) || other.receiptUrl == receiptUrl)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,subscriptionId,amount,currency,paymentMethod,status,transactionReference,paymentDate,submittedAt,verifiedAt,invoiceNumber,receiptUrl,notes);
}

@override
String toString() {
    return 'SubscriptionPaymentModel(id: $id, subscriptionId: $subscriptionId, amount: $amount, currency: $currency, paymentMethod: $paymentMethod, status: $status, transactionReference: $transactionReference, paymentDate: $paymentDate, submittedAt: $submittedAt, verifiedAt: $verifiedAt, invoiceNumber: $invoiceNumber, receiptUrl: $receiptUrl, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionPaymentModelCopyWith<$Res> implements $SubscriptionPaymentModelCopyWith<$Res> {
  factory _$SubscriptionPaymentModelCopyWith(_SubscriptionPaymentModel value, $Res Function(_SubscriptionPaymentModel) _then) = __$SubscriptionPaymentModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String subscriptionId,@JsonKey(fromJson: _asString) String amount, String currency, PaymentMethod paymentMethod, SubscriptionPaymentStatus status, String? transactionReference, DateTime? paymentDate, DateTime? submittedAt, DateTime? verifiedAt, String? invoiceNumber, String? receiptUrl, String? notes
});




}
/// @nodoc
class __$SubscriptionPaymentModelCopyWithImpl<$Res>
    implements _$SubscriptionPaymentModelCopyWith<$Res> {
  __$SubscriptionPaymentModelCopyWithImpl(this._self, this._then);

  final _SubscriptionPaymentModel _self;
  final $Res Function(_SubscriptionPaymentModel) _then;

/// Create a copy of SubscriptionPaymentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? subscriptionId = null,Object? amount = null,Object? currency = null,Object? paymentMethod = null,Object? status = null,Object? transactionReference = freezed,Object? paymentDate = freezed,Object? submittedAt = freezed,Object? verifiedAt = freezed,Object? invoiceNumber = freezed,Object? receiptUrl = freezed,Object? notes = freezed,}) {
  return _then(_SubscriptionPaymentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,subscriptionId: null == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionPaymentStatus,transactionReference: freezed == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String?,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,invoiceNumber: freezed == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String?,receiptUrl: freezed == receiptUrl ? _self.receiptUrl : receiptUrl // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CompanySubscriptionModel {

 String get id; String get companyId; String get planId; SubscriptionStatus get status; BillingCycle get billingCycle; String get pricingType; int get licensedFactoryCount; String get planNameSnapshot;@JsonKey(fromJson: _asString) String get unitPriceSnapshot;@JsonKey(fromJson: _asString) String get totalAmountSnapshot; String get currency; dynamic get company; dynamic get plan; DateTime? get trialStartAt; DateTime? get trialEndAt; DateTime? get startDate; DateTime? get endDate; DateTime? get gracePeriodEndAt; DateTime? get activatedAt; DateTime? get suspendedAt; List<SubscriptionPaymentModel> get payments; List<dynamic> get invoices;
/// Create a copy of CompanySubscriptionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanySubscriptionModelCopyWith<CompanySubscriptionModel> get copyWith => _$CompanySubscriptionModelCopyWithImpl<CompanySubscriptionModel>(this as CompanySubscriptionModel, _$identity);

  /// Serializes this CompanySubscriptionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompanySubscriptionModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompanySubscriptionModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.companyId, _this.companyId) || other.companyId == _this.companyId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.billingCycle, _this.billingCycle) || other.billingCycle == _this.billingCycle)&&(identical(other.pricingType, _this.pricingType) || other.pricingType == _this.pricingType)&&(identical(other.licensedFactoryCount, _this.licensedFactoryCount) || other.licensedFactoryCount == _this.licensedFactoryCount)&&(identical(other.planNameSnapshot, _this.planNameSnapshot) || other.planNameSnapshot == _this.planNameSnapshot)&&(identical(other.unitPriceSnapshot, _this.unitPriceSnapshot) || other.unitPriceSnapshot == _this.unitPriceSnapshot)&&(identical(other.totalAmountSnapshot, _this.totalAmountSnapshot) || other.totalAmountSnapshot == _this.totalAmountSnapshot)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.company, _this.company)&&const DeepCollectionEquality().equals(other.plan, _this.plan)&&(identical(other.trialStartAt, _this.trialStartAt) || other.trialStartAt == _this.trialStartAt)&&(identical(other.trialEndAt, _this.trialEndAt) || other.trialEndAt == _this.trialEndAt)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.gracePeriodEndAt, _this.gracePeriodEndAt) || other.gracePeriodEndAt == _this.gracePeriodEndAt)&&(identical(other.activatedAt, _this.activatedAt) || other.activatedAt == _this.activatedAt)&&(identical(other.suspendedAt, _this.suspendedAt) || other.suspendedAt == _this.suspendedAt)&&const DeepCollectionEquality().equals(other.payments, _this.payments)&&const DeepCollectionEquality().equals(other.invoices, _this.invoices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompanySubscriptionModel;
  return Object.hashAll([runtimeType,_this.id,_this.companyId,_this.planId,_this.status,_this.billingCycle,_this.pricingType,_this.licensedFactoryCount,_this.planNameSnapshot,_this.unitPriceSnapshot,_this.totalAmountSnapshot,_this.currency,const DeepCollectionEquality().hash(_this.company),const DeepCollectionEquality().hash(_this.plan),_this.trialStartAt,_this.trialEndAt,_this.startDate,_this.endDate,_this.gracePeriodEndAt,_this.activatedAt,_this.suspendedAt,const DeepCollectionEquality().hash(_this.payments),const DeepCollectionEquality().hash(_this.invoices)]);
}

@override
String toString() {
  final _this = this as CompanySubscriptionModel;
  return 'CompanySubscriptionModel(id: ${_this.id}, companyId: ${_this.companyId}, planId: ${_this.planId}, status: ${_this.status}, billingCycle: ${_this.billingCycle}, pricingType: ${_this.pricingType}, licensedFactoryCount: ${_this.licensedFactoryCount}, planNameSnapshot: ${_this.planNameSnapshot}, unitPriceSnapshot: ${_this.unitPriceSnapshot}, totalAmountSnapshot: ${_this.totalAmountSnapshot}, currency: ${_this.currency}, company: ${_this.company}, plan: ${_this.plan}, trialStartAt: ${_this.trialStartAt}, trialEndAt: ${_this.trialEndAt}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, gracePeriodEndAt: ${_this.gracePeriodEndAt}, activatedAt: ${_this.activatedAt}, suspendedAt: ${_this.suspendedAt}, payments: ${_this.payments}, invoices: ${_this.invoices})';
}


}

/// @nodoc
abstract mixin class $CompanySubscriptionModelCopyWith<$Res>  {
  factory $CompanySubscriptionModelCopyWith(CompanySubscriptionModel value, $Res Function(CompanySubscriptionModel) _then) = _$CompanySubscriptionModelCopyWithImpl;
@useResult
$Res call({
 String id, String companyId, String planId, SubscriptionStatus status, BillingCycle billingCycle, String pricingType, int licensedFactoryCount, String planNameSnapshot,@JsonKey(fromJson: _asString) String unitPriceSnapshot,@JsonKey(fromJson: _asString) String totalAmountSnapshot, String currency, dynamic company, dynamic plan, DateTime? trialStartAt, DateTime? trialEndAt, DateTime? startDate, DateTime? endDate, DateTime? gracePeriodEndAt, DateTime? activatedAt, DateTime? suspendedAt, List<SubscriptionPaymentModel> payments, List<dynamic> invoices
});




}
/// @nodoc
class _$CompanySubscriptionModelCopyWithImpl<$Res>
    implements $CompanySubscriptionModelCopyWith<$Res> {
  _$CompanySubscriptionModelCopyWithImpl(this._self, this._then);

  final CompanySubscriptionModel _self;
  final $Res Function(CompanySubscriptionModel) _then;

/// Create a copy of CompanySubscriptionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? companyId = null,Object? planId = null,Object? status = null,Object? billingCycle = null,Object? pricingType = null,Object? licensedFactoryCount = null,Object? planNameSnapshot = null,Object? unitPriceSnapshot = null,Object? totalAmountSnapshot = null,Object? currency = null,Object? company = freezed,Object? plan = freezed,Object? trialStartAt = freezed,Object? trialEndAt = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? gracePeriodEndAt = freezed,Object? activatedAt = freezed,Object? suspendedAt = freezed,Object? payments = null,Object? invoices = null,}) {
  return _then(CompanySubscriptionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionStatus,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as BillingCycle,pricingType: null == pricingType ? _self.pricingType : pricingType // ignore: cast_nullable_to_non_nullable
as String,licensedFactoryCount: null == licensedFactoryCount ? _self.licensedFactoryCount : licensedFactoryCount // ignore: cast_nullable_to_non_nullable
as int,planNameSnapshot: null == planNameSnapshot ? _self.planNameSnapshot : planNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,unitPriceSnapshot: null == unitPriceSnapshot ? _self.unitPriceSnapshot : unitPriceSnapshot // ignore: cast_nullable_to_non_nullable
as String,totalAmountSnapshot: null == totalAmountSnapshot ? _self.totalAmountSnapshot : totalAmountSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as dynamic,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as dynamic,trialStartAt: freezed == trialStartAt ? _self.trialStartAt : trialStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,trialEndAt: freezed == trialEndAt ? _self.trialEndAt : trialEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,gracePeriodEndAt: freezed == gracePeriodEndAt ? _self.gracePeriodEndAt : gracePeriodEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,suspendedAt: freezed == suspendedAt ? _self.suspendedAt : suspendedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<SubscriptionPaymentModel>,invoices: null == invoices ? _self.invoices : invoices // ignore: cast_nullable_to_non_nullable
as List<dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [CompanySubscriptionModel].
extension CompanySubscriptionModelPatterns on CompanySubscriptionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompanySubscriptionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompanySubscriptionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompanySubscriptionModel value)  $default,){
final _that = this;
switch (_that) {
case _CompanySubscriptionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompanySubscriptionModel value)?  $default,){
final _that = this;
switch (_that) {
case _CompanySubscriptionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String companyId,  String planId,  SubscriptionStatus status,  BillingCycle billingCycle,  String pricingType,  int licensedFactoryCount,  String planNameSnapshot, @JsonKey(fromJson: _asString)  String unitPriceSnapshot, @JsonKey(fromJson: _asString)  String totalAmountSnapshot,  String currency,  dynamic company,  dynamic plan,  DateTime? trialStartAt,  DateTime? trialEndAt,  DateTime? startDate,  DateTime? endDate,  DateTime? gracePeriodEndAt,  DateTime? activatedAt,  DateTime? suspendedAt,  List<SubscriptionPaymentModel> payments,  List<dynamic> invoices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompanySubscriptionModel() when $default != null:
return $default(_that.id,_that.companyId,_that.planId,_that.status,_that.billingCycle,_that.pricingType,_that.licensedFactoryCount,_that.planNameSnapshot,_that.unitPriceSnapshot,_that.totalAmountSnapshot,_that.currency,_that.company,_that.plan,_that.trialStartAt,_that.trialEndAt,_that.startDate,_that.endDate,_that.gracePeriodEndAt,_that.activatedAt,_that.suspendedAt,_that.payments,_that.invoices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String companyId,  String planId,  SubscriptionStatus status,  BillingCycle billingCycle,  String pricingType,  int licensedFactoryCount,  String planNameSnapshot, @JsonKey(fromJson: _asString)  String unitPriceSnapshot, @JsonKey(fromJson: _asString)  String totalAmountSnapshot,  String currency,  dynamic company,  dynamic plan,  DateTime? trialStartAt,  DateTime? trialEndAt,  DateTime? startDate,  DateTime? endDate,  DateTime? gracePeriodEndAt,  DateTime? activatedAt,  DateTime? suspendedAt,  List<SubscriptionPaymentModel> payments,  List<dynamic> invoices)  $default,) {final _that = this;
switch (_that) {
case _CompanySubscriptionModel():
return $default(_that.id,_that.companyId,_that.planId,_that.status,_that.billingCycle,_that.pricingType,_that.licensedFactoryCount,_that.planNameSnapshot,_that.unitPriceSnapshot,_that.totalAmountSnapshot,_that.currency,_that.company,_that.plan,_that.trialStartAt,_that.trialEndAt,_that.startDate,_that.endDate,_that.gracePeriodEndAt,_that.activatedAt,_that.suspendedAt,_that.payments,_that.invoices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String companyId,  String planId,  SubscriptionStatus status,  BillingCycle billingCycle,  String pricingType,  int licensedFactoryCount,  String planNameSnapshot, @JsonKey(fromJson: _asString)  String unitPriceSnapshot, @JsonKey(fromJson: _asString)  String totalAmountSnapshot,  String currency,  dynamic company,  dynamic plan,  DateTime? trialStartAt,  DateTime? trialEndAt,  DateTime? startDate,  DateTime? endDate,  DateTime? gracePeriodEndAt,  DateTime? activatedAt,  DateTime? suspendedAt,  List<SubscriptionPaymentModel> payments,  List<dynamic> invoices)?  $default,) {final _that = this;
switch (_that) {
case _CompanySubscriptionModel() when $default != null:
return $default(_that.id,_that.companyId,_that.planId,_that.status,_that.billingCycle,_that.pricingType,_that.licensedFactoryCount,_that.planNameSnapshot,_that.unitPriceSnapshot,_that.totalAmountSnapshot,_that.currency,_that.company,_that.plan,_that.trialStartAt,_that.trialEndAt,_that.startDate,_that.endDate,_that.gracePeriodEndAt,_that.activatedAt,_that.suspendedAt,_that.payments,_that.invoices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompanySubscriptionModel implements CompanySubscriptionModel {
  const _CompanySubscriptionModel({required this.id, required this.companyId, required this.planId, required this.status, required this.billingCycle, this.pricingType = 'STANDARD', required this.licensedFactoryCount, required this.planNameSnapshot, @JsonKey(fromJson: _asString) required this.unitPriceSnapshot, @JsonKey(fromJson: _asString) required this.totalAmountSnapshot, this.currency = 'INR', this.company, this.plan, this.trialStartAt, this.trialEndAt, this.startDate, this.endDate, this.gracePeriodEndAt, this.activatedAt, this.suspendedAt,  List<SubscriptionPaymentModel> payments = const <SubscriptionPaymentModel>[],  List<dynamic> invoices = const <dynamic>[]}): _payments = payments,_invoices = invoices;
  factory _CompanySubscriptionModel.fromJson(Map<String, dynamic> json) => _$CompanySubscriptionModelFromJson(json);

@override final  String id;
@override final  String companyId;
@override final  String planId;
@override final  SubscriptionStatus status;
@override final  BillingCycle billingCycle;
@override@JsonKey() final  String pricingType;
@override final  int licensedFactoryCount;
@override final  String planNameSnapshot;
@override@JsonKey(fromJson: _asString) final  String unitPriceSnapshot;
@override@JsonKey(fromJson: _asString) final  String totalAmountSnapshot;
@override@JsonKey() final  String currency;
@override final  dynamic company;
@override final  dynamic plan;
@override final  DateTime? trialStartAt;
@override final  DateTime? trialEndAt;
@override final  DateTime? startDate;
@override final  DateTime? endDate;
@override final  DateTime? gracePeriodEndAt;
@override final  DateTime? activatedAt;
@override final  DateTime? suspendedAt;
 final  List<SubscriptionPaymentModel> _payments;
@override@JsonKey() List<SubscriptionPaymentModel> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}

 final  List<dynamic> _invoices;
@override@JsonKey() List<dynamic> get invoices {
  if (_invoices is EqualUnmodifiableListView) return _invoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_invoices);
}


/// Create a copy of CompanySubscriptionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanySubscriptionModelCopyWith<_CompanySubscriptionModel> get copyWith => __$CompanySubscriptionModelCopyWithImpl<_CompanySubscriptionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanySubscriptionModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompanySubscriptionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.status, status) || other.status == status)&&(identical(other.billingCycle, billingCycle) || other.billingCycle == billingCycle)&&(identical(other.pricingType, pricingType) || other.pricingType == pricingType)&&(identical(other.licensedFactoryCount, licensedFactoryCount) || other.licensedFactoryCount == licensedFactoryCount)&&(identical(other.planNameSnapshot, planNameSnapshot) || other.planNameSnapshot == planNameSnapshot)&&(identical(other.unitPriceSnapshot, unitPriceSnapshot) || other.unitPriceSnapshot == unitPriceSnapshot)&&(identical(other.totalAmountSnapshot, totalAmountSnapshot) || other.totalAmountSnapshot == totalAmountSnapshot)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.company, company)&&const DeepCollectionEquality().equals(other.plan, plan)&&(identical(other.trialStartAt, trialStartAt) || other.trialStartAt == trialStartAt)&&(identical(other.trialEndAt, trialEndAt) || other.trialEndAt == trialEndAt)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.gracePeriodEndAt, gracePeriodEndAt) || other.gracePeriodEndAt == gracePeriodEndAt)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.suspendedAt, suspendedAt) || other.suspendedAt == suspendedAt)&&const DeepCollectionEquality().equals(other.payments, _payments)&&const DeepCollectionEquality().equals(other.invoices, _invoices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,companyId,planId,status,billingCycle,pricingType,licensedFactoryCount,planNameSnapshot,unitPriceSnapshot,totalAmountSnapshot,currency,const DeepCollectionEquality().hash(company),const DeepCollectionEquality().hash(plan),trialStartAt,trialEndAt,startDate,endDate,gracePeriodEndAt,activatedAt,suspendedAt,const DeepCollectionEquality().hash(_payments),const DeepCollectionEquality().hash(_invoices)]);
}

@override
String toString() {
    return 'CompanySubscriptionModel(id: $id, companyId: $companyId, planId: $planId, status: $status, billingCycle: $billingCycle, pricingType: $pricingType, licensedFactoryCount: $licensedFactoryCount, planNameSnapshot: $planNameSnapshot, unitPriceSnapshot: $unitPriceSnapshot, totalAmountSnapshot: $totalAmountSnapshot, currency: $currency, company: $company, plan: $plan, trialStartAt: $trialStartAt, trialEndAt: $trialEndAt, startDate: $startDate, endDate: $endDate, gracePeriodEndAt: $gracePeriodEndAt, activatedAt: $activatedAt, suspendedAt: $suspendedAt, payments: $payments, invoices: $invoices)';
}


}

/// @nodoc
abstract mixin class _$CompanySubscriptionModelCopyWith<$Res> implements $CompanySubscriptionModelCopyWith<$Res> {
  factory _$CompanySubscriptionModelCopyWith(_CompanySubscriptionModel value, $Res Function(_CompanySubscriptionModel) _then) = __$CompanySubscriptionModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String companyId, String planId, SubscriptionStatus status, BillingCycle billingCycle, String pricingType, int licensedFactoryCount, String planNameSnapshot,@JsonKey(fromJson: _asString) String unitPriceSnapshot,@JsonKey(fromJson: _asString) String totalAmountSnapshot, String currency, dynamic company, dynamic plan, DateTime? trialStartAt, DateTime? trialEndAt, DateTime? startDate, DateTime? endDate, DateTime? gracePeriodEndAt, DateTime? activatedAt, DateTime? suspendedAt, List<SubscriptionPaymentModel> payments, List<dynamic> invoices
});




}
/// @nodoc
class __$CompanySubscriptionModelCopyWithImpl<$Res>
    implements _$CompanySubscriptionModelCopyWith<$Res> {
  __$CompanySubscriptionModelCopyWithImpl(this._self, this._then);

  final _CompanySubscriptionModel _self;
  final $Res Function(_CompanySubscriptionModel) _then;

/// Create a copy of CompanySubscriptionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? companyId = null,Object? planId = null,Object? status = null,Object? billingCycle = null,Object? pricingType = null,Object? licensedFactoryCount = null,Object? planNameSnapshot = null,Object? unitPriceSnapshot = null,Object? totalAmountSnapshot = null,Object? currency = null,Object? company = freezed,Object? plan = freezed,Object? trialStartAt = freezed,Object? trialEndAt = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? gracePeriodEndAt = freezed,Object? activatedAt = freezed,Object? suspendedAt = freezed,Object? payments = null,Object? invoices = null,}) {
  return _then(_CompanySubscriptionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionStatus,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as BillingCycle,pricingType: null == pricingType ? _self.pricingType : pricingType // ignore: cast_nullable_to_non_nullable
as String,licensedFactoryCount: null == licensedFactoryCount ? _self.licensedFactoryCount : licensedFactoryCount // ignore: cast_nullable_to_non_nullable
as int,planNameSnapshot: null == planNameSnapshot ? _self.planNameSnapshot : planNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,unitPriceSnapshot: null == unitPriceSnapshot ? _self.unitPriceSnapshot : unitPriceSnapshot // ignore: cast_nullable_to_non_nullable
as String,totalAmountSnapshot: null == totalAmountSnapshot ? _self.totalAmountSnapshot : totalAmountSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as dynamic,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as dynamic,trialStartAt: freezed == trialStartAt ? _self.trialStartAt : trialStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,trialEndAt: freezed == trialEndAt ? _self.trialEndAt : trialEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,gracePeriodEndAt: freezed == gracePeriodEndAt ? _self.gracePeriodEndAt : gracePeriodEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,suspendedAt: freezed == suspendedAt ? _self.suspendedAt : suspendedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<SubscriptionPaymentModel>,invoices: null == invoices ? _self._invoices : invoices // ignore: cast_nullable_to_non_nullable
as List<dynamic>,
  ));
}


}


/// @nodoc
mixin _$SubscriptionSummaryModel {

 CompanySubscriptionModel? get subscription; int get activeFactoryCount; int? get remainingDays; SubscriptionPaymentModel? get latestPayment; List<SubscriptionPlanModel> get plans; List<SubscriptionPaymentModel> get paymentHistory;
/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionSummaryModelCopyWith<SubscriptionSummaryModel> get copyWith => _$SubscriptionSummaryModelCopyWithImpl<SubscriptionSummaryModel>(this as SubscriptionSummaryModel, _$identity);

  /// Serializes this SubscriptionSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubscriptionSummaryModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionSummaryModel&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.activeFactoryCount, _this.activeFactoryCount) || other.activeFactoryCount == _this.activeFactoryCount)&&(identical(other.remainingDays, _this.remainingDays) || other.remainingDays == _this.remainingDays)&&(identical(other.latestPayment, _this.latestPayment) || other.latestPayment == _this.latestPayment)&&const DeepCollectionEquality().equals(other.plans, _this.plans)&&const DeepCollectionEquality().equals(other.paymentHistory, _this.paymentHistory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubscriptionSummaryModel;
  return Object.hash(runtimeType,_this.subscription,_this.activeFactoryCount,_this.remainingDays,_this.latestPayment,const DeepCollectionEquality().hash(_this.plans),const DeepCollectionEquality().hash(_this.paymentHistory));
}

@override
String toString() {
  final _this = this as SubscriptionSummaryModel;
  return 'SubscriptionSummaryModel(subscription: ${_this.subscription}, activeFactoryCount: ${_this.activeFactoryCount}, remainingDays: ${_this.remainingDays}, latestPayment: ${_this.latestPayment}, plans: ${_this.plans}, paymentHistory: ${_this.paymentHistory})';
}


}

/// @nodoc
abstract mixin class $SubscriptionSummaryModelCopyWith<$Res>  {
  factory $SubscriptionSummaryModelCopyWith(SubscriptionSummaryModel value, $Res Function(SubscriptionSummaryModel) _then) = _$SubscriptionSummaryModelCopyWithImpl;
@useResult
$Res call({
 CompanySubscriptionModel? subscription, int activeFactoryCount, int? remainingDays, SubscriptionPaymentModel? latestPayment, List<SubscriptionPlanModel> plans, List<SubscriptionPaymentModel> paymentHistory
});


$CompanySubscriptionModelCopyWith<$Res>? get subscription;$SubscriptionPaymentModelCopyWith<$Res>? get latestPayment;

}
/// @nodoc
class _$SubscriptionSummaryModelCopyWithImpl<$Res>
    implements $SubscriptionSummaryModelCopyWith<$Res> {
  _$SubscriptionSummaryModelCopyWithImpl(this._self, this._then);

  final SubscriptionSummaryModel _self;
  final $Res Function(SubscriptionSummaryModel) _then;

/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subscription = freezed,Object? activeFactoryCount = null,Object? remainingDays = freezed,Object? latestPayment = freezed,Object? plans = null,Object? paymentHistory = null,}) {
  return _then(SubscriptionSummaryModel(
subscription: freezed == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as CompanySubscriptionModel?,activeFactoryCount: null == activeFactoryCount ? _self.activeFactoryCount : activeFactoryCount // ignore: cast_nullable_to_non_nullable
as int,remainingDays: freezed == remainingDays ? _self.remainingDays : remainingDays // ignore: cast_nullable_to_non_nullable
as int?,latestPayment: freezed == latestPayment ? _self.latestPayment : latestPayment // ignore: cast_nullable_to_non_nullable
as SubscriptionPaymentModel?,plans: null == plans ? _self.plans : plans // ignore: cast_nullable_to_non_nullable
as List<SubscriptionPlanModel>,paymentHistory: null == paymentHistory ? _self.paymentHistory : paymentHistory // ignore: cast_nullable_to_non_nullable
as List<SubscriptionPaymentModel>,
  ));
}
/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompanySubscriptionModelCopyWith<$Res>? get subscription {
    if (_self.subscription == null) {
    return null;
  }

  return $CompanySubscriptionModelCopyWith<$Res>(_self.subscription!, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionPaymentModelCopyWith<$Res>? get latestPayment {
    if (_self.latestPayment == null) {
    return null;
  }

  return $SubscriptionPaymentModelCopyWith<$Res>(_self.latestPayment!, (value) {
    return _then(_self.copyWith(latestPayment: value));
  });
}
}


/// Adds pattern-matching-related methods to [SubscriptionSummaryModel].
extension SubscriptionSummaryModelPatterns on SubscriptionSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CompanySubscriptionModel? subscription,  int activeFactoryCount,  int? remainingDays,  SubscriptionPaymentModel? latestPayment,  List<SubscriptionPlanModel> plans,  List<SubscriptionPaymentModel> paymentHistory)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionSummaryModel() when $default != null:
return $default(_that.subscription,_that.activeFactoryCount,_that.remainingDays,_that.latestPayment,_that.plans,_that.paymentHistory);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CompanySubscriptionModel? subscription,  int activeFactoryCount,  int? remainingDays,  SubscriptionPaymentModel? latestPayment,  List<SubscriptionPlanModel> plans,  List<SubscriptionPaymentModel> paymentHistory)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionSummaryModel():
return $default(_that.subscription,_that.activeFactoryCount,_that.remainingDays,_that.latestPayment,_that.plans,_that.paymentHistory);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CompanySubscriptionModel? subscription,  int activeFactoryCount,  int? remainingDays,  SubscriptionPaymentModel? latestPayment,  List<SubscriptionPlanModel> plans,  List<SubscriptionPaymentModel> paymentHistory)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionSummaryModel() when $default != null:
return $default(_that.subscription,_that.activeFactoryCount,_that.remainingDays,_that.latestPayment,_that.plans,_that.paymentHistory);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubscriptionSummaryModel implements SubscriptionSummaryModel {
  const _SubscriptionSummaryModel({this.subscription, this.activeFactoryCount = 0, this.remainingDays, this.latestPayment,  List<SubscriptionPlanModel> plans = const <SubscriptionPlanModel>[],  List<SubscriptionPaymentModel> paymentHistory = const <SubscriptionPaymentModel>[]}): _plans = plans,_paymentHistory = paymentHistory;
  factory _SubscriptionSummaryModel.fromJson(Map<String, dynamic> json) => _$SubscriptionSummaryModelFromJson(json);

@override final  CompanySubscriptionModel? subscription;
@override@JsonKey() final  int activeFactoryCount;
@override final  int? remainingDays;
@override final  SubscriptionPaymentModel? latestPayment;
 final  List<SubscriptionPlanModel> _plans;
@override@JsonKey() List<SubscriptionPlanModel> get plans {
  if (_plans is EqualUnmodifiableListView) return _plans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plans);
}

 final  List<SubscriptionPaymentModel> _paymentHistory;
@override@JsonKey() List<SubscriptionPaymentModel> get paymentHistory {
  if (_paymentHistory is EqualUnmodifiableListView) return _paymentHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paymentHistory);
}


/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionSummaryModelCopyWith<_SubscriptionSummaryModel> get copyWith => __$SubscriptionSummaryModelCopyWithImpl<_SubscriptionSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionSummaryModel&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.activeFactoryCount, activeFactoryCount) || other.activeFactoryCount == activeFactoryCount)&&(identical(other.remainingDays, remainingDays) || other.remainingDays == remainingDays)&&(identical(other.latestPayment, latestPayment) || other.latestPayment == latestPayment)&&const DeepCollectionEquality().equals(other.plans, _plans)&&const DeepCollectionEquality().equals(other.paymentHistory, _paymentHistory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,subscription,activeFactoryCount,remainingDays,latestPayment,const DeepCollectionEquality().hash(_plans),const DeepCollectionEquality().hash(_paymentHistory));
}

@override
String toString() {
    return 'SubscriptionSummaryModel(subscription: $subscription, activeFactoryCount: $activeFactoryCount, remainingDays: $remainingDays, latestPayment: $latestPayment, plans: $plans, paymentHistory: $paymentHistory)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionSummaryModelCopyWith<$Res> implements $SubscriptionSummaryModelCopyWith<$Res> {
  factory _$SubscriptionSummaryModelCopyWith(_SubscriptionSummaryModel value, $Res Function(_SubscriptionSummaryModel) _then) = __$SubscriptionSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 CompanySubscriptionModel? subscription, int activeFactoryCount, int? remainingDays, SubscriptionPaymentModel? latestPayment, List<SubscriptionPlanModel> plans, List<SubscriptionPaymentModel> paymentHistory
});


@override $CompanySubscriptionModelCopyWith<$Res>? get subscription;@override $SubscriptionPaymentModelCopyWith<$Res>? get latestPayment;

}
/// @nodoc
class __$SubscriptionSummaryModelCopyWithImpl<$Res>
    implements _$SubscriptionSummaryModelCopyWith<$Res> {
  __$SubscriptionSummaryModelCopyWithImpl(this._self, this._then);

  final _SubscriptionSummaryModel _self;
  final $Res Function(_SubscriptionSummaryModel) _then;

/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subscription = freezed,Object? activeFactoryCount = null,Object? remainingDays = freezed,Object? latestPayment = freezed,Object? plans = null,Object? paymentHistory = null,}) {
  return _then(_SubscriptionSummaryModel(
subscription: freezed == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as CompanySubscriptionModel?,activeFactoryCount: null == activeFactoryCount ? _self.activeFactoryCount : activeFactoryCount // ignore: cast_nullable_to_non_nullable
as int,remainingDays: freezed == remainingDays ? _self.remainingDays : remainingDays // ignore: cast_nullable_to_non_nullable
as int?,latestPayment: freezed == latestPayment ? _self.latestPayment : latestPayment // ignore: cast_nullable_to_non_nullable
as SubscriptionPaymentModel?,plans: null == plans ? _self._plans : plans // ignore: cast_nullable_to_non_nullable
as List<SubscriptionPlanModel>,paymentHistory: null == paymentHistory ? _self._paymentHistory : paymentHistory // ignore: cast_nullable_to_non_nullable
as List<SubscriptionPaymentModel>,
  ));
}

/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompanySubscriptionModelCopyWith<$Res>? get subscription {
    if (_self.subscription == null) {
    return null;
  }

  return $CompanySubscriptionModelCopyWith<$Res>(_self.subscription!, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of SubscriptionSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionPaymentModelCopyWith<$Res>? get latestPayment {
    if (_self.latestPayment == null) {
    return null;
  }

  return $SubscriptionPaymentModelCopyWith<$Res>(_self.latestPayment!, (value) {
    return _then(_self.copyWith(latestPayment: value));
  });
}
}

// dart format on
