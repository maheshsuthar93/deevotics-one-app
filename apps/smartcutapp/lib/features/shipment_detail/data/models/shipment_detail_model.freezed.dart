// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shipment_detail_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShipmentDetailModel {

 String get id; String get shipmentNo; String? get dispatchBlocker; String? get factoryId; String get orderId; String? get driverId; String? get deliveryAddress; String? get deliveryAddress2; String? get deliveryCity; String? get deliveryState; String? get deliveryPostalCode; String? get deliveryCountry; String? get deliveryInstructions; ShipmentStatus get status; DateTime? get dispatchDate; DateTime? get deliveryDate; DateTime? get actualDeliveryDate; DateTime get createdAt; DateTime get updatedAt; DriverModel? get driver; OrderModel get order;
/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShipmentDetailModelCopyWith<ShipmentDetailModel> get copyWith => _$ShipmentDetailModelCopyWithImpl<ShipmentDetailModel>(this as ShipmentDetailModel, _$identity);

  /// Serializes this ShipmentDetailModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShipmentDetailModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShipmentDetailModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.shipmentNo, _this.shipmentNo) || other.shipmentNo == _this.shipmentNo)&&(identical(other.dispatchBlocker, _this.dispatchBlocker) || other.dispatchBlocker == _this.dispatchBlocker)&&(identical(other.factoryId, _this.factoryId) || other.factoryId == _this.factoryId)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.driverId, _this.driverId) || other.driverId == _this.driverId)&&(identical(other.deliveryAddress, _this.deliveryAddress) || other.deliveryAddress == _this.deliveryAddress)&&(identical(other.deliveryAddress2, _this.deliveryAddress2) || other.deliveryAddress2 == _this.deliveryAddress2)&&(identical(other.deliveryCity, _this.deliveryCity) || other.deliveryCity == _this.deliveryCity)&&(identical(other.deliveryState, _this.deliveryState) || other.deliveryState == _this.deliveryState)&&(identical(other.deliveryPostalCode, _this.deliveryPostalCode) || other.deliveryPostalCode == _this.deliveryPostalCode)&&(identical(other.deliveryCountry, _this.deliveryCountry) || other.deliveryCountry == _this.deliveryCountry)&&(identical(other.deliveryInstructions, _this.deliveryInstructions) || other.deliveryInstructions == _this.deliveryInstructions)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.dispatchDate, _this.dispatchDate) || other.dispatchDate == _this.dispatchDate)&&(identical(other.deliveryDate, _this.deliveryDate) || other.deliveryDate == _this.deliveryDate)&&(identical(other.actualDeliveryDate, _this.actualDeliveryDate) || other.actualDeliveryDate == _this.actualDeliveryDate)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.driver, _this.driver) || other.driver == _this.driver)&&(identical(other.order, _this.order) || other.order == _this.order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShipmentDetailModel;
  return Object.hashAll([runtimeType,_this.id,_this.shipmentNo,_this.dispatchBlocker,_this.factoryId,_this.orderId,_this.driverId,_this.deliveryAddress,_this.deliveryAddress2,_this.deliveryCity,_this.deliveryState,_this.deliveryPostalCode,_this.deliveryCountry,_this.deliveryInstructions,_this.status,_this.dispatchDate,_this.deliveryDate,_this.actualDeliveryDate,_this.createdAt,_this.updatedAt,_this.driver,_this.order]);
}

@override
String toString() {
  final _this = this as ShipmentDetailModel;
  return 'ShipmentDetailModel(id: ${_this.id}, shipmentNo: ${_this.shipmentNo}, dispatchBlocker: ${_this.dispatchBlocker}, factoryId: ${_this.factoryId}, orderId: ${_this.orderId}, driverId: ${_this.driverId}, deliveryAddress: ${_this.deliveryAddress}, deliveryAddress2: ${_this.deliveryAddress2}, deliveryCity: ${_this.deliveryCity}, deliveryState: ${_this.deliveryState}, deliveryPostalCode: ${_this.deliveryPostalCode}, deliveryCountry: ${_this.deliveryCountry}, deliveryInstructions: ${_this.deliveryInstructions}, status: ${_this.status}, dispatchDate: ${_this.dispatchDate}, deliveryDate: ${_this.deliveryDate}, actualDeliveryDate: ${_this.actualDeliveryDate}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, driver: ${_this.driver}, order: ${_this.order})';
}


}

/// @nodoc
abstract mixin class $ShipmentDetailModelCopyWith<$Res>  {
  factory $ShipmentDetailModelCopyWith(ShipmentDetailModel value, $Res Function(ShipmentDetailModel) _then) = _$ShipmentDetailModelCopyWithImpl;
@useResult
$Res call({
 String id, String shipmentNo, String? dispatchBlocker, String? factoryId, String orderId, String? driverId, String? deliveryAddress, String? deliveryAddress2, String? deliveryCity, String? deliveryState, String? deliveryPostalCode, String? deliveryCountry, String? deliveryInstructions, ShipmentStatus status, DateTime? dispatchDate, DateTime? deliveryDate, DateTime? actualDeliveryDate, DateTime createdAt, DateTime updatedAt, DriverModel? driver, OrderModel order
});


$DriverModelCopyWith<$Res>? get driver;$OrderModelCopyWith<$Res> get order;

}
/// @nodoc
class _$ShipmentDetailModelCopyWithImpl<$Res>
    implements $ShipmentDetailModelCopyWith<$Res> {
  _$ShipmentDetailModelCopyWithImpl(this._self, this._then);

  final ShipmentDetailModel _self;
  final $Res Function(ShipmentDetailModel) _then;

/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shipmentNo = null,Object? dispatchBlocker = freezed,Object? factoryId = freezed,Object? orderId = null,Object? driverId = freezed,Object? deliveryAddress = freezed,Object? deliveryAddress2 = freezed,Object? deliveryCity = freezed,Object? deliveryState = freezed,Object? deliveryPostalCode = freezed,Object? deliveryCountry = freezed,Object? deliveryInstructions = freezed,Object? status = null,Object? dispatchDate = freezed,Object? deliveryDate = freezed,Object? actualDeliveryDate = freezed,Object? createdAt = null,Object? updatedAt = null,Object? driver = freezed,Object? order = null,}) {
  return _then(ShipmentDetailModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shipmentNo: null == shipmentNo ? _self.shipmentNo : shipmentNo // ignore: cast_nullable_to_non_nullable
as String,dispatchBlocker: freezed == dispatchBlocker ? _self.dispatchBlocker : dispatchBlocker // ignore: cast_nullable_to_non_nullable
as String?,factoryId: freezed == factoryId ? _self.factoryId : factoryId // ignore: cast_nullable_to_non_nullable
as String?,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,driverId: freezed == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String?,deliveryAddress: freezed == deliveryAddress ? _self.deliveryAddress : deliveryAddress // ignore: cast_nullable_to_non_nullable
as String?,deliveryAddress2: freezed == deliveryAddress2 ? _self.deliveryAddress2 : deliveryAddress2 // ignore: cast_nullable_to_non_nullable
as String?,deliveryCity: freezed == deliveryCity ? _self.deliveryCity : deliveryCity // ignore: cast_nullable_to_non_nullable
as String?,deliveryState: freezed == deliveryState ? _self.deliveryState : deliveryState // ignore: cast_nullable_to_non_nullable
as String?,deliveryPostalCode: freezed == deliveryPostalCode ? _self.deliveryPostalCode : deliveryPostalCode // ignore: cast_nullable_to_non_nullable
as String?,deliveryCountry: freezed == deliveryCountry ? _self.deliveryCountry : deliveryCountry // ignore: cast_nullable_to_non_nullable
as String?,deliveryInstructions: freezed == deliveryInstructions ? _self.deliveryInstructions : deliveryInstructions // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShipmentStatus,dispatchDate: freezed == dispatchDate ? _self.dispatchDate : dispatchDate // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveryDate: freezed == deliveryDate ? _self.deliveryDate : deliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,actualDeliveryDate: freezed == actualDeliveryDate ? _self.actualDeliveryDate : actualDeliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,driver: freezed == driver ? _self.driver : driver // ignore: cast_nullable_to_non_nullable
as DriverModel?,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as OrderModel,
  ));
}
/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DriverModelCopyWith<$Res>? get driver {
    if (_self.driver == null) {
    return null;
  }

  return $DriverModelCopyWith<$Res>(_self.driver!, (value) {
    return _then(_self.copyWith(driver: value));
  });
}/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderModelCopyWith<$Res> get order {
  
  return $OrderModelCopyWith<$Res>(_self.order, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShipmentDetailModel].
extension ShipmentDetailModelPatterns on ShipmentDetailModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShipmentDetailModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShipmentDetailModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShipmentDetailModel value)  $default,){
final _that = this;
switch (_that) {
case _ShipmentDetailModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShipmentDetailModel value)?  $default,){
final _that = this;
switch (_that) {
case _ShipmentDetailModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String shipmentNo,  String? dispatchBlocker,  String? factoryId,  String orderId,  String? driverId,  String? deliveryAddress,  String? deliveryAddress2,  String? deliveryCity,  String? deliveryState,  String? deliveryPostalCode,  String? deliveryCountry,  String? deliveryInstructions,  ShipmentStatus status,  DateTime? dispatchDate,  DateTime? deliveryDate,  DateTime? actualDeliveryDate,  DateTime createdAt,  DateTime updatedAt,  DriverModel? driver,  OrderModel order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShipmentDetailModel() when $default != null:
return $default(_that.id,_that.shipmentNo,_that.dispatchBlocker,_that.factoryId,_that.orderId,_that.driverId,_that.deliveryAddress,_that.deliveryAddress2,_that.deliveryCity,_that.deliveryState,_that.deliveryPostalCode,_that.deliveryCountry,_that.deliveryInstructions,_that.status,_that.dispatchDate,_that.deliveryDate,_that.actualDeliveryDate,_that.createdAt,_that.updatedAt,_that.driver,_that.order);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String shipmentNo,  String? dispatchBlocker,  String? factoryId,  String orderId,  String? driverId,  String? deliveryAddress,  String? deliveryAddress2,  String? deliveryCity,  String? deliveryState,  String? deliveryPostalCode,  String? deliveryCountry,  String? deliveryInstructions,  ShipmentStatus status,  DateTime? dispatchDate,  DateTime? deliveryDate,  DateTime? actualDeliveryDate,  DateTime createdAt,  DateTime updatedAt,  DriverModel? driver,  OrderModel order)  $default,) {final _that = this;
switch (_that) {
case _ShipmentDetailModel():
return $default(_that.id,_that.shipmentNo,_that.dispatchBlocker,_that.factoryId,_that.orderId,_that.driverId,_that.deliveryAddress,_that.deliveryAddress2,_that.deliveryCity,_that.deliveryState,_that.deliveryPostalCode,_that.deliveryCountry,_that.deliveryInstructions,_that.status,_that.dispatchDate,_that.deliveryDate,_that.actualDeliveryDate,_that.createdAt,_that.updatedAt,_that.driver,_that.order);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String shipmentNo,  String? dispatchBlocker,  String? factoryId,  String orderId,  String? driverId,  String? deliveryAddress,  String? deliveryAddress2,  String? deliveryCity,  String? deliveryState,  String? deliveryPostalCode,  String? deliveryCountry,  String? deliveryInstructions,  ShipmentStatus status,  DateTime? dispatchDate,  DateTime? deliveryDate,  DateTime? actualDeliveryDate,  DateTime createdAt,  DateTime updatedAt,  DriverModel? driver,  OrderModel order)?  $default,) {final _that = this;
switch (_that) {
case _ShipmentDetailModel() when $default != null:
return $default(_that.id,_that.shipmentNo,_that.dispatchBlocker,_that.factoryId,_that.orderId,_that.driverId,_that.deliveryAddress,_that.deliveryAddress2,_that.deliveryCity,_that.deliveryState,_that.deliveryPostalCode,_that.deliveryCountry,_that.deliveryInstructions,_that.status,_that.dispatchDate,_that.deliveryDate,_that.actualDeliveryDate,_that.createdAt,_that.updatedAt,_that.driver,_that.order);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShipmentDetailModel implements ShipmentDetailModel {
  const _ShipmentDetailModel({required this.id, required this.shipmentNo, this.dispatchBlocker, this.factoryId, required this.orderId, this.driverId, this.deliveryAddress, this.deliveryAddress2, this.deliveryCity, this.deliveryState, this.deliveryPostalCode, this.deliveryCountry, this.deliveryInstructions, required this.status, this.dispatchDate, this.deliveryDate, this.actualDeliveryDate, required this.createdAt, required this.updatedAt, this.driver, required this.order});
  factory _ShipmentDetailModel.fromJson(Map<String, dynamic> json) => _$ShipmentDetailModelFromJson(json);

@override final  String id;
@override final  String shipmentNo;
@override final  String? dispatchBlocker;
@override final  String? factoryId;
@override final  String orderId;
@override final  String? driverId;
@override final  String? deliveryAddress;
@override final  String? deliveryAddress2;
@override final  String? deliveryCity;
@override final  String? deliveryState;
@override final  String? deliveryPostalCode;
@override final  String? deliveryCountry;
@override final  String? deliveryInstructions;
@override final  ShipmentStatus status;
@override final  DateTime? dispatchDate;
@override final  DateTime? deliveryDate;
@override final  DateTime? actualDeliveryDate;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DriverModel? driver;
@override final  OrderModel order;

/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShipmentDetailModelCopyWith<_ShipmentDetailModel> get copyWith => __$ShipmentDetailModelCopyWithImpl<_ShipmentDetailModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShipmentDetailModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShipmentDetailModel&&(identical(other.id, id) || other.id == id)&&(identical(other.shipmentNo, shipmentNo) || other.shipmentNo == shipmentNo)&&(identical(other.dispatchBlocker, dispatchBlocker) || other.dispatchBlocker == dispatchBlocker)&&(identical(other.factoryId, factoryId) || other.factoryId == factoryId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.driverId, driverId) || other.driverId == driverId)&&(identical(other.deliveryAddress, deliveryAddress) || other.deliveryAddress == deliveryAddress)&&(identical(other.deliveryAddress2, deliveryAddress2) || other.deliveryAddress2 == deliveryAddress2)&&(identical(other.deliveryCity, deliveryCity) || other.deliveryCity == deliveryCity)&&(identical(other.deliveryState, deliveryState) || other.deliveryState == deliveryState)&&(identical(other.deliveryPostalCode, deliveryPostalCode) || other.deliveryPostalCode == deliveryPostalCode)&&(identical(other.deliveryCountry, deliveryCountry) || other.deliveryCountry == deliveryCountry)&&(identical(other.deliveryInstructions, deliveryInstructions) || other.deliveryInstructions == deliveryInstructions)&&(identical(other.status, status) || other.status == status)&&(identical(other.dispatchDate, dispatchDate) || other.dispatchDate == dispatchDate)&&(identical(other.deliveryDate, deliveryDate) || other.deliveryDate == deliveryDate)&&(identical(other.actualDeliveryDate, actualDeliveryDate) || other.actualDeliveryDate == actualDeliveryDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.driver, driver) || other.driver == driver)&&(identical(other.order, order) || other.order == order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,shipmentNo,dispatchBlocker,factoryId,orderId,driverId,deliveryAddress,deliveryAddress2,deliveryCity,deliveryState,deliveryPostalCode,deliveryCountry,deliveryInstructions,status,dispatchDate,deliveryDate,actualDeliveryDate,createdAt,updatedAt,driver,order]);
}

@override
String toString() {
    return 'ShipmentDetailModel(id: $id, shipmentNo: $shipmentNo, dispatchBlocker: $dispatchBlocker, factoryId: $factoryId, orderId: $orderId, driverId: $driverId, deliveryAddress: $deliveryAddress, deliveryAddress2: $deliveryAddress2, deliveryCity: $deliveryCity, deliveryState: $deliveryState, deliveryPostalCode: $deliveryPostalCode, deliveryCountry: $deliveryCountry, deliveryInstructions: $deliveryInstructions, status: $status, dispatchDate: $dispatchDate, deliveryDate: $deliveryDate, actualDeliveryDate: $actualDeliveryDate, createdAt: $createdAt, updatedAt: $updatedAt, driver: $driver, order: $order)';
}


}

/// @nodoc
abstract mixin class _$ShipmentDetailModelCopyWith<$Res> implements $ShipmentDetailModelCopyWith<$Res> {
  factory _$ShipmentDetailModelCopyWith(_ShipmentDetailModel value, $Res Function(_ShipmentDetailModel) _then) = __$ShipmentDetailModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String shipmentNo, String? dispatchBlocker, String? factoryId, String orderId, String? driverId, String? deliveryAddress, String? deliveryAddress2, String? deliveryCity, String? deliveryState, String? deliveryPostalCode, String? deliveryCountry, String? deliveryInstructions, ShipmentStatus status, DateTime? dispatchDate, DateTime? deliveryDate, DateTime? actualDeliveryDate, DateTime createdAt, DateTime updatedAt, DriverModel? driver, OrderModel order
});


@override $DriverModelCopyWith<$Res>? get driver;@override $OrderModelCopyWith<$Res> get order;

}
/// @nodoc
class __$ShipmentDetailModelCopyWithImpl<$Res>
    implements _$ShipmentDetailModelCopyWith<$Res> {
  __$ShipmentDetailModelCopyWithImpl(this._self, this._then);

  final _ShipmentDetailModel _self;
  final $Res Function(_ShipmentDetailModel) _then;

/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shipmentNo = null,Object? dispatchBlocker = freezed,Object? factoryId = freezed,Object? orderId = null,Object? driverId = freezed,Object? deliveryAddress = freezed,Object? deliveryAddress2 = freezed,Object? deliveryCity = freezed,Object? deliveryState = freezed,Object? deliveryPostalCode = freezed,Object? deliveryCountry = freezed,Object? deliveryInstructions = freezed,Object? status = null,Object? dispatchDate = freezed,Object? deliveryDate = freezed,Object? actualDeliveryDate = freezed,Object? createdAt = null,Object? updatedAt = null,Object? driver = freezed,Object? order = null,}) {
  return _then(_ShipmentDetailModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shipmentNo: null == shipmentNo ? _self.shipmentNo : shipmentNo // ignore: cast_nullable_to_non_nullable
as String,dispatchBlocker: freezed == dispatchBlocker ? _self.dispatchBlocker : dispatchBlocker // ignore: cast_nullable_to_non_nullable
as String?,factoryId: freezed == factoryId ? _self.factoryId : factoryId // ignore: cast_nullable_to_non_nullable
as String?,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,driverId: freezed == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String?,deliveryAddress: freezed == deliveryAddress ? _self.deliveryAddress : deliveryAddress // ignore: cast_nullable_to_non_nullable
as String?,deliveryAddress2: freezed == deliveryAddress2 ? _self.deliveryAddress2 : deliveryAddress2 // ignore: cast_nullable_to_non_nullable
as String?,deliveryCity: freezed == deliveryCity ? _self.deliveryCity : deliveryCity // ignore: cast_nullable_to_non_nullable
as String?,deliveryState: freezed == deliveryState ? _self.deliveryState : deliveryState // ignore: cast_nullable_to_non_nullable
as String?,deliveryPostalCode: freezed == deliveryPostalCode ? _self.deliveryPostalCode : deliveryPostalCode // ignore: cast_nullable_to_non_nullable
as String?,deliveryCountry: freezed == deliveryCountry ? _self.deliveryCountry : deliveryCountry // ignore: cast_nullable_to_non_nullable
as String?,deliveryInstructions: freezed == deliveryInstructions ? _self.deliveryInstructions : deliveryInstructions // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShipmentStatus,dispatchDate: freezed == dispatchDate ? _self.dispatchDate : dispatchDate // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveryDate: freezed == deliveryDate ? _self.deliveryDate : deliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,actualDeliveryDate: freezed == actualDeliveryDate ? _self.actualDeliveryDate : actualDeliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,driver: freezed == driver ? _self.driver : driver // ignore: cast_nullable_to_non_nullable
as DriverModel?,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as OrderModel,
  ));
}

/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DriverModelCopyWith<$Res>? get driver {
    if (_self.driver == null) {
    return null;
  }

  return $DriverModelCopyWith<$Res>(_self.driver!, (value) {
    return _then(_self.copyWith(driver: value));
  });
}/// Create a copy of ShipmentDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderModelCopyWith<$Res> get order {
  
  return $OrderModelCopyWith<$Res>(_self.order, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}


/// @nodoc
mixin _$DriverModel {

 String get name; String get phone; String get vehicleNumber;
/// Create a copy of DriverModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverModelCopyWith<DriverModel> get copyWith => _$DriverModelCopyWithImpl<DriverModel>(this as DriverModel, _$identity);

  /// Serializes this DriverModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DriverModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverModel&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.vehicleNumber, _this.vehicleNumber) || other.vehicleNumber == _this.vehicleNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DriverModel;
  return Object.hash(runtimeType,_this.name,_this.phone,_this.vehicleNumber);
}

@override
String toString() {
  final _this = this as DriverModel;
  return 'DriverModel(name: ${_this.name}, phone: ${_this.phone}, vehicleNumber: ${_this.vehicleNumber})';
}


}

/// @nodoc
abstract mixin class $DriverModelCopyWith<$Res>  {
  factory $DriverModelCopyWith(DriverModel value, $Res Function(DriverModel) _then) = _$DriverModelCopyWithImpl;
@useResult
$Res call({
 String name, String phone, String vehicleNumber
});




}
/// @nodoc
class _$DriverModelCopyWithImpl<$Res>
    implements $DriverModelCopyWith<$Res> {
  _$DriverModelCopyWithImpl(this._self, this._then);

  final DriverModel _self;
  final $Res Function(DriverModel) _then;

/// Create a copy of DriverModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,Object? vehicleNumber = null,}) {
  return _then(DriverModel(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,vehicleNumber: null == vehicleNumber ? _self.vehicleNumber : vehicleNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DriverModel].
extension DriverModelPatterns on DriverModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverModel value)  $default,){
final _that = this;
switch (_that) {
case _DriverModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverModel value)?  $default,){
final _that = this;
switch (_that) {
case _DriverModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String phone,  String vehicleNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverModel() when $default != null:
return $default(_that.name,_that.phone,_that.vehicleNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String phone,  String vehicleNumber)  $default,) {final _that = this;
switch (_that) {
case _DriverModel():
return $default(_that.name,_that.phone,_that.vehicleNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String phone,  String vehicleNumber)?  $default,) {final _that = this;
switch (_that) {
case _DriverModel() when $default != null:
return $default(_that.name,_that.phone,_that.vehicleNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DriverModel implements DriverModel {
  const _DriverModel({required this.name, required this.phone, required this.vehicleNumber});
  factory _DriverModel.fromJson(Map<String, dynamic> json) => _$DriverModelFromJson(json);

@override final  String name;
@override final  String phone;
@override final  String vehicleNumber;

/// Create a copy of DriverModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverModelCopyWith<_DriverModel> get copyWith => __$DriverModelCopyWithImpl<_DriverModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverModel&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.vehicleNumber, vehicleNumber) || other.vehicleNumber == vehicleNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,phone,vehicleNumber);
}

@override
String toString() {
    return 'DriverModel(name: $name, phone: $phone, vehicleNumber: $vehicleNumber)';
}


}

/// @nodoc
abstract mixin class _$DriverModelCopyWith<$Res> implements $DriverModelCopyWith<$Res> {
  factory _$DriverModelCopyWith(_DriverModel value, $Res Function(_DriverModel) _then) = __$DriverModelCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone, String vehicleNumber
});




}
/// @nodoc
class __$DriverModelCopyWithImpl<$Res>
    implements _$DriverModelCopyWith<$Res> {
  __$DriverModelCopyWithImpl(this._self, this._then);

  final _DriverModel _self;
  final $Res Function(_DriverModel) _then;

/// Create a copy of DriverModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,Object? vehicleNumber = null,}) {
  return _then(_DriverModel(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,vehicleNumber: null == vehicleNumber ? _self.vehicleNumber : vehicleNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OrderModel {

 String get id; int? get orderNumber; String? get orderCode; CustomerModel get customer; ProjectModel? get project;
/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderModelCopyWith<OrderModel> get copyWith => _$OrderModelCopyWithImpl<OrderModel>(this as OrderModel, _$identity);

  /// Serializes this OrderModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderNumber, _this.orderNumber) || other.orderNumber == _this.orderNumber)&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.customer, _this.customer) || other.customer == _this.customer)&&(identical(other.project, _this.project) || other.project == _this.project));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderModel;
  return Object.hash(runtimeType,_this.id,_this.orderNumber,_this.orderCode,_this.customer,_this.project);
}

@override
String toString() {
  final _this = this as OrderModel;
  return 'OrderModel(id: ${_this.id}, orderNumber: ${_this.orderNumber}, orderCode: ${_this.orderCode}, customer: ${_this.customer}, project: ${_this.project})';
}


}

/// @nodoc
abstract mixin class $OrderModelCopyWith<$Res>  {
  factory $OrderModelCopyWith(OrderModel value, $Res Function(OrderModel) _then) = _$OrderModelCopyWithImpl;
@useResult
$Res call({
 String id, int? orderNumber, String? orderCode, CustomerModel customer, ProjectModel? project
});


$CustomerModelCopyWith<$Res> get customer;$ProjectModelCopyWith<$Res>? get project;

}
/// @nodoc
class _$OrderModelCopyWithImpl<$Res>
    implements $OrderModelCopyWith<$Res> {
  _$OrderModelCopyWithImpl(this._self, this._then);

  final OrderModel _self;
  final $Res Function(OrderModel) _then;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderNumber = freezed,Object? orderCode = freezed,Object? customer = null,Object? project = freezed,}) {
  return _then(OrderModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as int?,orderCode: freezed == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String?,customer: null == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as CustomerModel,project: freezed == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as ProjectModel?,
  ));
}
/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerModelCopyWith<$Res> get customer {
  
  return $CustomerModelCopyWith<$Res>(_self.customer, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectModelCopyWith<$Res>? get project {
    if (_self.project == null) {
    return null;
  }

  return $ProjectModelCopyWith<$Res>(_self.project!, (value) {
    return _then(_self.copyWith(project: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderModel].
extension OrderModelPatterns on OrderModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int? orderNumber,  String? orderCode,  CustomerModel customer,  ProjectModel? project)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
return $default(_that.id,_that.orderNumber,_that.orderCode,_that.customer,_that.project);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int? orderNumber,  String? orderCode,  CustomerModel customer,  ProjectModel? project)  $default,) {final _that = this;
switch (_that) {
case _OrderModel():
return $default(_that.id,_that.orderNumber,_that.orderCode,_that.customer,_that.project);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int? orderNumber,  String? orderCode,  CustomerModel customer,  ProjectModel? project)?  $default,) {final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
return $default(_that.id,_that.orderNumber,_that.orderCode,_that.customer,_that.project);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderModel implements OrderModel {
  const _OrderModel({required this.id, this.orderNumber, this.orderCode, required this.customer, this.project});
  factory _OrderModel.fromJson(Map<String, dynamic> json) => _$OrderModelFromJson(json);

@override final  String id;
@override final  int? orderNumber;
@override final  String? orderCode;
@override final  CustomerModel customer;
@override final  ProjectModel? project;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderModelCopyWith<_OrderModel> get copyWith => __$OrderModelCopyWithImpl<_OrderModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderModel&&(identical(other.id, id) || other.id == id)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.project, project) || other.project == project));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,orderNumber,orderCode,customer,project);
}

@override
String toString() {
    return 'OrderModel(id: $id, orderNumber: $orderNumber, orderCode: $orderCode, customer: $customer, project: $project)';
}


}

/// @nodoc
abstract mixin class _$OrderModelCopyWith<$Res> implements $OrderModelCopyWith<$Res> {
  factory _$OrderModelCopyWith(_OrderModel value, $Res Function(_OrderModel) _then) = __$OrderModelCopyWithImpl;
@override @useResult
$Res call({
 String id, int? orderNumber, String? orderCode, CustomerModel customer, ProjectModel? project
});


@override $CustomerModelCopyWith<$Res> get customer;@override $ProjectModelCopyWith<$Res>? get project;

}
/// @nodoc
class __$OrderModelCopyWithImpl<$Res>
    implements _$OrderModelCopyWith<$Res> {
  __$OrderModelCopyWithImpl(this._self, this._then);

  final _OrderModel _self;
  final $Res Function(_OrderModel) _then;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderNumber = freezed,Object? orderCode = freezed,Object? customer = null,Object? project = freezed,}) {
  return _then(_OrderModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as int?,orderCode: freezed == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String?,customer: null == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as CustomerModel,project: freezed == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as ProjectModel?,
  ));
}

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerModelCopyWith<$Res> get customer {
  
  return $CustomerModelCopyWith<$Res>(_self.customer, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectModelCopyWith<$Res>? get project {
    if (_self.project == null) {
    return null;
  }

  return $ProjectModelCopyWith<$Res>(_self.project!, (value) {
    return _then(_self.copyWith(project: value));
  });
}
}


/// @nodoc
mixin _$CustomerModel {

 String get id; String get name;
/// Create a copy of CustomerModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerModelCopyWith<CustomerModel> get copyWith => _$CustomerModelCopyWithImpl<CustomerModel>(this as CustomerModel, _$identity);

  /// Serializes this CustomerModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerModel;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as CustomerModel;
  return 'CustomerModel(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $CustomerModelCopyWith<$Res>  {
  factory $CustomerModelCopyWith(CustomerModel value, $Res Function(CustomerModel) _then) = _$CustomerModelCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$CustomerModelCopyWithImpl<$Res>
    implements $CustomerModelCopyWith<$Res> {
  _$CustomerModelCopyWithImpl(this._self, this._then);

  final CustomerModel _self;
  final $Res Function(CustomerModel) _then;

/// Create a copy of CustomerModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(CustomerModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerModel].
extension CustomerModelPatterns on CustomerModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerModel value)  $default,){
final _that = this;
switch (_that) {
case _CustomerModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerModel value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerModel() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _CustomerModel():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _CustomerModel() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerModel implements CustomerModel {
  const _CustomerModel({required this.id, required this.name});
  factory _CustomerModel.fromJson(Map<String, dynamic> json) => _$CustomerModelFromJson(json);

@override final  String id;
@override final  String name;

/// Create a copy of CustomerModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerModelCopyWith<_CustomerModel> get copyWith => __$CustomerModelCopyWithImpl<_CustomerModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'CustomerModel(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$CustomerModelCopyWith<$Res> implements $CustomerModelCopyWith<$Res> {
  factory _$CustomerModelCopyWith(_CustomerModel value, $Res Function(_CustomerModel) _then) = __$CustomerModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$CustomerModelCopyWithImpl<$Res>
    implements _$CustomerModelCopyWith<$Res> {
  __$CustomerModelCopyWithImpl(this._self, this._then);

  final _CustomerModel _self;
  final $Res Function(_CustomerModel) _then;

/// Create a copy of CustomerModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_CustomerModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PackageModel {

 String get id; String get packageNumber; double? get weight; double? get length; double? get width; double? get height;
/// Create a copy of PackageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackageModelCopyWith<PackageModel> get copyWith => _$PackageModelCopyWithImpl<PackageModel>(this as PackageModel, _$identity);

  /// Serializes this PackageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PackageModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackageModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.packageNumber, _this.packageNumber) || other.packageNumber == _this.packageNumber)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.length, _this.length) || other.length == _this.length)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PackageModel;
  return Object.hash(runtimeType,_this.id,_this.packageNumber,_this.weight,_this.length,_this.width,_this.height);
}

@override
String toString() {
  final _this = this as PackageModel;
  return 'PackageModel(id: ${_this.id}, packageNumber: ${_this.packageNumber}, weight: ${_this.weight}, length: ${_this.length}, width: ${_this.width}, height: ${_this.height})';
}


}

/// @nodoc
abstract mixin class $PackageModelCopyWith<$Res>  {
  factory $PackageModelCopyWith(PackageModel value, $Res Function(PackageModel) _then) = _$PackageModelCopyWithImpl;
@useResult
$Res call({
 String id, String packageNumber, double? weight, double? length, double? width, double? height
});




}
/// @nodoc
class _$PackageModelCopyWithImpl<$Res>
    implements $PackageModelCopyWith<$Res> {
  _$PackageModelCopyWithImpl(this._self, this._then);

  final PackageModel _self;
  final $Res Function(PackageModel) _then;

/// Create a copy of PackageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? packageNumber = null,Object? weight = freezed,Object? length = freezed,Object? width = freezed,Object? height = freezed,}) {
  return _then(PackageModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,packageNumber: null == packageNumber ? _self.packageNumber : packageNumber // ignore: cast_nullable_to_non_nullable
as String,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,length: freezed == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as double?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackageModel].
extension PackageModelPatterns on PackageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackageModel value)  $default,){
final _that = this;
switch (_that) {
case _PackageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackageModel value)?  $default,){
final _that = this;
switch (_that) {
case _PackageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String packageNumber,  double? weight,  double? length,  double? width,  double? height)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackageModel() when $default != null:
return $default(_that.id,_that.packageNumber,_that.weight,_that.length,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String packageNumber,  double? weight,  double? length,  double? width,  double? height)  $default,) {final _that = this;
switch (_that) {
case _PackageModel():
return $default(_that.id,_that.packageNumber,_that.weight,_that.length,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String packageNumber,  double? weight,  double? length,  double? width,  double? height)?  $default,) {final _that = this;
switch (_that) {
case _PackageModel() when $default != null:
return $default(_that.id,_that.packageNumber,_that.weight,_that.length,_that.width,_that.height);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackageModel implements PackageModel {
  const _PackageModel({required this.id, required this.packageNumber, this.weight, this.length, this.width, this.height});
  factory _PackageModel.fromJson(Map<String, dynamic> json) => _$PackageModelFromJson(json);

@override final  String id;
@override final  String packageNumber;
@override final  double? weight;
@override final  double? length;
@override final  double? width;
@override final  double? height;

/// Create a copy of PackageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackageModelCopyWith<_PackageModel> get copyWith => __$PackageModelCopyWithImpl<_PackageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackageModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackageModel&&(identical(other.id, id) || other.id == id)&&(identical(other.packageNumber, packageNumber) || other.packageNumber == packageNumber)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.length, length) || other.length == length)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,packageNumber,weight,length,width,height);
}

@override
String toString() {
    return 'PackageModel(id: $id, packageNumber: $packageNumber, weight: $weight, length: $length, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class _$PackageModelCopyWith<$Res> implements $PackageModelCopyWith<$Res> {
  factory _$PackageModelCopyWith(_PackageModel value, $Res Function(_PackageModel) _then) = __$PackageModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String packageNumber, double? weight, double? length, double? width, double? height
});




}
/// @nodoc
class __$PackageModelCopyWithImpl<$Res>
    implements _$PackageModelCopyWith<$Res> {
  __$PackageModelCopyWithImpl(this._self, this._then);

  final _PackageModel _self;
  final $Res Function(_PackageModel) _then;

/// Create a copy of PackageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? packageNumber = null,Object? weight = freezed,Object? length = freezed,Object? width = freezed,Object? height = freezed,}) {
  return _then(_PackageModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,packageNumber: null == packageNumber ? _self.packageNumber : packageNumber // ignore: cast_nullable_to_non_nullable
as String,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,length: freezed == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as double?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$ProjectModel {

 String get id; String get name;
/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectModelCopyWith<ProjectModel> get copyWith => _$ProjectModelCopyWithImpl<ProjectModel>(this as ProjectModel, _$identity);

  /// Serializes this ProjectModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProjectModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProjectModel;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as ProjectModel;
  return 'ProjectModel(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ProjectModelCopyWith<$Res>  {
  factory $ProjectModelCopyWith(ProjectModel value, $Res Function(ProjectModel) _then) = _$ProjectModelCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$ProjectModelCopyWithImpl<$Res>
    implements $ProjectModelCopyWith<$Res> {
  _$ProjectModelCopyWithImpl(this._self, this._then);

  final ProjectModel _self;
  final $Res Function(ProjectModel) _then;

/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(ProjectModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectModel].
extension ProjectModelPatterns on ProjectModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectModel value)  $default,){
final _that = this;
switch (_that) {
case _ProjectModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _ProjectModel():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProjectModel implements ProjectModel {
  const _ProjectModel({required this.id, required this.name});
  factory _ProjectModel.fromJson(Map<String, dynamic> json) => _$ProjectModelFromJson(json);

@override final  String id;
@override final  String name;

/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectModelCopyWith<_ProjectModel> get copyWith => __$ProjectModelCopyWithImpl<_ProjectModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'ProjectModel(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ProjectModelCopyWith<$Res> implements $ProjectModelCopyWith<$Res> {
  factory _$ProjectModelCopyWith(_ProjectModel value, $Res Function(_ProjectModel) _then) = __$ProjectModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$ProjectModelCopyWithImpl<$Res>
    implements _$ProjectModelCopyWith<$Res> {
  __$ProjectModelCopyWithImpl(this._self, this._then);

  final _ProjectModel _self;
  final $Res Function(_ProjectModel) _then;

/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_ProjectModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
