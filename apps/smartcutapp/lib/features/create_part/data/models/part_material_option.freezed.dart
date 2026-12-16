// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'part_material_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PartMaterialOption {

 String get id; String get name; String? get code; double? get thickness;
/// Create a copy of PartMaterialOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartMaterialOptionCopyWith<PartMaterialOption> get copyWith => _$PartMaterialOptionCopyWithImpl<PartMaterialOption>(this as PartMaterialOption, _$identity);

  /// Serializes this PartMaterialOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartMaterialOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartMaterialOption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.thickness, _this.thickness) || other.thickness == _this.thickness));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartMaterialOption;
  return Object.hash(runtimeType,_this.id,_this.name,_this.code,_this.thickness);
}

@override
String toString() {
  final _this = this as PartMaterialOption;
  return 'PartMaterialOption(id: ${_this.id}, name: ${_this.name}, code: ${_this.code}, thickness: ${_this.thickness})';
}


}

/// @nodoc
abstract mixin class $PartMaterialOptionCopyWith<$Res>  {
  factory $PartMaterialOptionCopyWith(PartMaterialOption value, $Res Function(PartMaterialOption) _then) = _$PartMaterialOptionCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? code, double? thickness
});




}
/// @nodoc
class _$PartMaterialOptionCopyWithImpl<$Res>
    implements $PartMaterialOptionCopyWith<$Res> {
  _$PartMaterialOptionCopyWithImpl(this._self, this._then);

  final PartMaterialOption _self;
  final $Res Function(PartMaterialOption) _then;

/// Create a copy of PartMaterialOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = freezed,Object? thickness = freezed,}) {
  return _then(PartMaterialOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,thickness: freezed == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PartMaterialOption].
extension PartMaterialOptionPatterns on PartMaterialOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartMaterialOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartMaterialOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartMaterialOption value)  $default,){
final _that = this;
switch (_that) {
case _PartMaterialOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartMaterialOption value)?  $default,){
final _that = this;
switch (_that) {
case _PartMaterialOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? code,  double? thickness)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartMaterialOption() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.thickness);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? code,  double? thickness)  $default,) {final _that = this;
switch (_that) {
case _PartMaterialOption():
return $default(_that.id,_that.name,_that.code,_that.thickness);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? code,  double? thickness)?  $default,) {final _that = this;
switch (_that) {
case _PartMaterialOption() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.thickness);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartMaterialOption implements PartMaterialOption {
  const _PartMaterialOption({required this.id, required this.name, this.code, this.thickness});
  factory _PartMaterialOption.fromJson(Map<String, dynamic> json) => _$PartMaterialOptionFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? code;
@override final  double? thickness;

/// Create a copy of PartMaterialOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartMaterialOptionCopyWith<_PartMaterialOption> get copyWith => __$PartMaterialOptionCopyWithImpl<_PartMaterialOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartMaterialOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartMaterialOption&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.thickness, thickness) || other.thickness == thickness));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,code,thickness);
}

@override
String toString() {
    return 'PartMaterialOption(id: $id, name: $name, code: $code, thickness: $thickness)';
}


}

/// @nodoc
abstract mixin class _$PartMaterialOptionCopyWith<$Res> implements $PartMaterialOptionCopyWith<$Res> {
  factory _$PartMaterialOptionCopyWith(_PartMaterialOption value, $Res Function(_PartMaterialOption) _then) = __$PartMaterialOptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? code, double? thickness
});




}
/// @nodoc
class __$PartMaterialOptionCopyWithImpl<$Res>
    implements _$PartMaterialOptionCopyWith<$Res> {
  __$PartMaterialOptionCopyWithImpl(this._self, this._then);

  final _PartMaterialOption _self;
  final $Res Function(_PartMaterialOption) _then;

/// Create a copy of PartMaterialOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = freezed,Object? thickness = freezed,}) {
  return _then(_PartMaterialOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,thickness: freezed == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
