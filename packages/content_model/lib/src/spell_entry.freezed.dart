// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'spell_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CastingTime {

 int get amount; CastingTimeUnit get unit; String? get reactionTrigger;
/// Create a copy of CastingTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CastingTimeCopyWith<CastingTime> get copyWith => _$CastingTimeCopyWithImpl<CastingTime>(this as CastingTime, _$identity);

  /// Serializes this CastingTime to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CastingTime;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CastingTime&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.reactionTrigger, _this.reactionTrigger) || other.reactionTrigger == _this.reactionTrigger));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CastingTime;
  return Object.hash(runtimeType,_this.amount,_this.unit,_this.reactionTrigger);
}

@override
String toString() {
  final _this = this as CastingTime;
  return 'CastingTime(amount: ${_this.amount}, unit: ${_this.unit}, reactionTrigger: ${_this.reactionTrigger})';
}


}

/// @nodoc
abstract mixin class $CastingTimeCopyWith<$Res>  {
  factory $CastingTimeCopyWith(CastingTime value, $Res Function(CastingTime) _then) = _$CastingTimeCopyWithImpl;
@useResult
$Res call({
 int amount, CastingTimeUnit unit, String? reactionTrigger
});




}
/// @nodoc
class _$CastingTimeCopyWithImpl<$Res>
    implements $CastingTimeCopyWith<$Res> {
  _$CastingTimeCopyWithImpl(this._self, this._then);

  final CastingTime _self;
  final $Res Function(CastingTime) _then;

/// Create a copy of CastingTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amount = null,Object? unit = null,Object? reactionTrigger = freezed,}) {
  return _then(CastingTime(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as CastingTimeUnit,reactionTrigger: freezed == reactionTrigger ? _self.reactionTrigger : reactionTrigger // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CastingTime].
extension CastingTimePatterns on CastingTime {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CastingTime value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CastingTime() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CastingTime value)  $default,){
final _that = this;
switch (_that) {
case _CastingTime():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CastingTime value)?  $default,){
final _that = this;
switch (_that) {
case _CastingTime() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int amount,  CastingTimeUnit unit,  String? reactionTrigger)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CastingTime() when $default != null:
return $default(_that.amount,_that.unit,_that.reactionTrigger);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int amount,  CastingTimeUnit unit,  String? reactionTrigger)  $default,) {final _that = this;
switch (_that) {
case _CastingTime():
return $default(_that.amount,_that.unit,_that.reactionTrigger);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int amount,  CastingTimeUnit unit,  String? reactionTrigger)?  $default,) {final _that = this;
switch (_that) {
case _CastingTime() when $default != null:
return $default(_that.amount,_that.unit,_that.reactionTrigger);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CastingTime extends CastingTime {
  const _CastingTime({this.amount = 1, required this.unit, this.reactionTrigger}): super._();
  factory _CastingTime.fromJson(Map<String, dynamic> json) => _$CastingTimeFromJson(json);

@override@JsonKey() final  int amount;
@override final  CastingTimeUnit unit;
@override final  String? reactionTrigger;

/// Create a copy of CastingTime
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CastingTimeCopyWith<_CastingTime> get copyWith => __$CastingTimeCopyWithImpl<_CastingTime>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CastingTimeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CastingTime&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.reactionTrigger, reactionTrigger) || other.reactionTrigger == reactionTrigger));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amount,unit,reactionTrigger);
}

@override
String toString() {
    return 'CastingTime(amount: $amount, unit: $unit, reactionTrigger: $reactionTrigger)';
}


}

/// @nodoc
abstract mixin class _$CastingTimeCopyWith<$Res> implements $CastingTimeCopyWith<$Res> {
  factory _$CastingTimeCopyWith(_CastingTime value, $Res Function(_CastingTime) _then) = __$CastingTimeCopyWithImpl;
@override @useResult
$Res call({
 int amount, CastingTimeUnit unit, String? reactionTrigger
});




}
/// @nodoc
class __$CastingTimeCopyWithImpl<$Res>
    implements _$CastingTimeCopyWith<$Res> {
  __$CastingTimeCopyWithImpl(this._self, this._then);

  final _CastingTime _self;
  final $Res Function(_CastingTime) _then;

/// Create a copy of CastingTime
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amount = null,Object? unit = null,Object? reactionTrigger = freezed,}) {
  return _then(_CastingTime(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as CastingTimeUnit,reactionTrigger: freezed == reactionTrigger ? _self.reactionTrigger : reactionTrigger // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SpellRange {

 SpellRangeType get type; int? get distanceFt; String? get raw;
/// Create a copy of SpellRange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpellRangeCopyWith<SpellRange> get copyWith => _$SpellRangeCopyWithImpl<SpellRange>(this as SpellRange, _$identity);

  /// Serializes this SpellRange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpellRange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpellRange&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.distanceFt, _this.distanceFt) || other.distanceFt == _this.distanceFt)&&(identical(other.raw, _this.raw) || other.raw == _this.raw));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpellRange;
  return Object.hash(runtimeType,_this.type,_this.distanceFt,_this.raw);
}

@override
String toString() {
  final _this = this as SpellRange;
  return 'SpellRange(type: ${_this.type}, distanceFt: ${_this.distanceFt}, raw: ${_this.raw})';
}


}

/// @nodoc
abstract mixin class $SpellRangeCopyWith<$Res>  {
  factory $SpellRangeCopyWith(SpellRange value, $Res Function(SpellRange) _then) = _$SpellRangeCopyWithImpl;
@useResult
$Res call({
 SpellRangeType type, int? distanceFt, String? raw
});




}
/// @nodoc
class _$SpellRangeCopyWithImpl<$Res>
    implements $SpellRangeCopyWith<$Res> {
  _$SpellRangeCopyWithImpl(this._self, this._then);

  final SpellRange _self;
  final $Res Function(SpellRange) _then;

/// Create a copy of SpellRange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? distanceFt = freezed,Object? raw = freezed,}) {
  return _then(SpellRange(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SpellRangeType,distanceFt: freezed == distanceFt ? _self.distanceFt : distanceFt // ignore: cast_nullable_to_non_nullable
as int?,raw: freezed == raw ? _self.raw : raw // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SpellRange].
extension SpellRangePatterns on SpellRange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpellRange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpellRange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpellRange value)  $default,){
final _that = this;
switch (_that) {
case _SpellRange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpellRange value)?  $default,){
final _that = this;
switch (_that) {
case _SpellRange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SpellRangeType type,  int? distanceFt,  String? raw)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpellRange() when $default != null:
return $default(_that.type,_that.distanceFt,_that.raw);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SpellRangeType type,  int? distanceFt,  String? raw)  $default,) {final _that = this;
switch (_that) {
case _SpellRange():
return $default(_that.type,_that.distanceFt,_that.raw);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SpellRangeType type,  int? distanceFt,  String? raw)?  $default,) {final _that = this;
switch (_that) {
case _SpellRange() when $default != null:
return $default(_that.type,_that.distanceFt,_that.raw);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpellRange implements SpellRange {
  const _SpellRange({required this.type, this.distanceFt, this.raw});
  factory _SpellRange.fromJson(Map<String, dynamic> json) => _$SpellRangeFromJson(json);

@override final  SpellRangeType type;
@override final  int? distanceFt;
@override final  String? raw;

/// Create a copy of SpellRange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpellRangeCopyWith<_SpellRange> get copyWith => __$SpellRangeCopyWithImpl<_SpellRange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpellRangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpellRange&&(identical(other.type, type) || other.type == type)&&(identical(other.distanceFt, distanceFt) || other.distanceFt == distanceFt)&&(identical(other.raw, raw) || other.raw == raw));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,distanceFt,raw);
}

@override
String toString() {
    return 'SpellRange(type: $type, distanceFt: $distanceFt, raw: $raw)';
}


}

/// @nodoc
abstract mixin class _$SpellRangeCopyWith<$Res> implements $SpellRangeCopyWith<$Res> {
  factory _$SpellRangeCopyWith(_SpellRange value, $Res Function(_SpellRange) _then) = __$SpellRangeCopyWithImpl;
@override @useResult
$Res call({
 SpellRangeType type, int? distanceFt, String? raw
});




}
/// @nodoc
class __$SpellRangeCopyWithImpl<$Res>
    implements _$SpellRangeCopyWith<$Res> {
  __$SpellRangeCopyWithImpl(this._self, this._then);

  final _SpellRange _self;
  final $Res Function(_SpellRange) _then;

/// Create a copy of SpellRange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? distanceFt = freezed,Object? raw = freezed,}) {
  return _then(_SpellRange(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SpellRangeType,distanceFt: freezed == distanceFt ? _self.distanceFt : distanceFt // ignore: cast_nullable_to_non_nullable
as int?,raw: freezed == raw ? _self.raw : raw // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SpellComponents {

 bool get v; bool get s; bool get m; String? get material;
/// Create a copy of SpellComponents
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpellComponentsCopyWith<SpellComponents> get copyWith => _$SpellComponentsCopyWithImpl<SpellComponents>(this as SpellComponents, _$identity);

  /// Serializes this SpellComponents to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpellComponents;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpellComponents&&(identical(other.v, _this.v) || other.v == _this.v)&&(identical(other.s, _this.s) || other.s == _this.s)&&(identical(other.m, _this.m) || other.m == _this.m)&&(identical(other.material, _this.material) || other.material == _this.material));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpellComponents;
  return Object.hash(runtimeType,_this.v,_this.s,_this.m,_this.material);
}

@override
String toString() {
  final _this = this as SpellComponents;
  return 'SpellComponents(v: ${_this.v}, s: ${_this.s}, m: ${_this.m}, material: ${_this.material})';
}


}

/// @nodoc
abstract mixin class $SpellComponentsCopyWith<$Res>  {
  factory $SpellComponentsCopyWith(SpellComponents value, $Res Function(SpellComponents) _then) = _$SpellComponentsCopyWithImpl;
@useResult
$Res call({
 bool v, bool s, bool m, String? material
});




}
/// @nodoc
class _$SpellComponentsCopyWithImpl<$Res>
    implements $SpellComponentsCopyWith<$Res> {
  _$SpellComponentsCopyWithImpl(this._self, this._then);

  final SpellComponents _self;
  final $Res Function(SpellComponents) _then;

/// Create a copy of SpellComponents
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? v = null,Object? s = null,Object? m = null,Object? material = freezed,}) {
  return _then(SpellComponents(
v: null == v ? _self.v : v // ignore: cast_nullable_to_non_nullable
as bool,s: null == s ? _self.s : s // ignore: cast_nullable_to_non_nullable
as bool,m: null == m ? _self.m : m // ignore: cast_nullable_to_non_nullable
as bool,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SpellComponents].
extension SpellComponentsPatterns on SpellComponents {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpellComponents value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpellComponents() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpellComponents value)  $default,){
final _that = this;
switch (_that) {
case _SpellComponents():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpellComponents value)?  $default,){
final _that = this;
switch (_that) {
case _SpellComponents() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool v,  bool s,  bool m,  String? material)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpellComponents() when $default != null:
return $default(_that.v,_that.s,_that.m,_that.material);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool v,  bool s,  bool m,  String? material)  $default,) {final _that = this;
switch (_that) {
case _SpellComponents():
return $default(_that.v,_that.s,_that.m,_that.material);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool v,  bool s,  bool m,  String? material)?  $default,) {final _that = this;
switch (_that) {
case _SpellComponents() when $default != null:
return $default(_that.v,_that.s,_that.m,_that.material);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpellComponents extends SpellComponents {
  const _SpellComponents({this.v = false, this.s = false, this.m = false, this.material}): super._();
  factory _SpellComponents.fromJson(Map<String, dynamic> json) => _$SpellComponentsFromJson(json);

@override@JsonKey() final  bool v;
@override@JsonKey() final  bool s;
@override@JsonKey() final  bool m;
@override final  String? material;

/// Create a copy of SpellComponents
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpellComponentsCopyWith<_SpellComponents> get copyWith => __$SpellComponentsCopyWithImpl<_SpellComponents>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpellComponentsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpellComponents&&(identical(other.v, v) || other.v == v)&&(identical(other.s, s) || other.s == s)&&(identical(other.m, m) || other.m == m)&&(identical(other.material, material) || other.material == material));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,v,s,m,material);
}

@override
String toString() {
    return 'SpellComponents(v: $v, s: $s, m: $m, material: $material)';
}


}

/// @nodoc
abstract mixin class _$SpellComponentsCopyWith<$Res> implements $SpellComponentsCopyWith<$Res> {
  factory _$SpellComponentsCopyWith(_SpellComponents value, $Res Function(_SpellComponents) _then) = __$SpellComponentsCopyWithImpl;
@override @useResult
$Res call({
 bool v, bool s, bool m, String? material
});




}
/// @nodoc
class __$SpellComponentsCopyWithImpl<$Res>
    implements _$SpellComponentsCopyWith<$Res> {
  __$SpellComponentsCopyWithImpl(this._self, this._then);

  final _SpellComponents _self;
  final $Res Function(_SpellComponents) _then;

/// Create a copy of SpellComponents
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? v = null,Object? s = null,Object? m = null,Object? material = freezed,}) {
  return _then(_SpellComponents(
v: null == v ? _self.v : v // ignore: cast_nullable_to_non_nullable
as bool,s: null == s ? _self.s : s // ignore: cast_nullable_to_non_nullable
as bool,m: null == m ? _self.m : m // ignore: cast_nullable_to_non_nullable
as bool,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SpellDuration {

 SpellDurationType get type; int? get amount; DurationUnit? get unit; bool get concentration; String? get raw;
/// Create a copy of SpellDuration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpellDurationCopyWith<SpellDuration> get copyWith => _$SpellDurationCopyWithImpl<SpellDuration>(this as SpellDuration, _$identity);

  /// Serializes this SpellDuration to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpellDuration;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpellDuration&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.concentration, _this.concentration) || other.concentration == _this.concentration)&&(identical(other.raw, _this.raw) || other.raw == _this.raw));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpellDuration;
  return Object.hash(runtimeType,_this.type,_this.amount,_this.unit,_this.concentration,_this.raw);
}

@override
String toString() {
  final _this = this as SpellDuration;
  return 'SpellDuration(type: ${_this.type}, amount: ${_this.amount}, unit: ${_this.unit}, concentration: ${_this.concentration}, raw: ${_this.raw})';
}


}

/// @nodoc
abstract mixin class $SpellDurationCopyWith<$Res>  {
  factory $SpellDurationCopyWith(SpellDuration value, $Res Function(SpellDuration) _then) = _$SpellDurationCopyWithImpl;
@useResult
$Res call({
 SpellDurationType type, int? amount, DurationUnit? unit, bool concentration, String? raw
});




}
/// @nodoc
class _$SpellDurationCopyWithImpl<$Res>
    implements $SpellDurationCopyWith<$Res> {
  _$SpellDurationCopyWithImpl(this._self, this._then);

  final SpellDuration _self;
  final $Res Function(SpellDuration) _then;

/// Create a copy of SpellDuration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? amount = freezed,Object? unit = freezed,Object? concentration = null,Object? raw = freezed,}) {
  return _then(SpellDuration(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SpellDurationType,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as DurationUnit?,concentration: null == concentration ? _self.concentration : concentration // ignore: cast_nullable_to_non_nullable
as bool,raw: freezed == raw ? _self.raw : raw // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SpellDuration].
extension SpellDurationPatterns on SpellDuration {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpellDuration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpellDuration() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpellDuration value)  $default,){
final _that = this;
switch (_that) {
case _SpellDuration():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpellDuration value)?  $default,){
final _that = this;
switch (_that) {
case _SpellDuration() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SpellDurationType type,  int? amount,  DurationUnit? unit,  bool concentration,  String? raw)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpellDuration() when $default != null:
return $default(_that.type,_that.amount,_that.unit,_that.concentration,_that.raw);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SpellDurationType type,  int? amount,  DurationUnit? unit,  bool concentration,  String? raw)  $default,) {final _that = this;
switch (_that) {
case _SpellDuration():
return $default(_that.type,_that.amount,_that.unit,_that.concentration,_that.raw);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SpellDurationType type,  int? amount,  DurationUnit? unit,  bool concentration,  String? raw)?  $default,) {final _that = this;
switch (_that) {
case _SpellDuration() when $default != null:
return $default(_that.type,_that.amount,_that.unit,_that.concentration,_that.raw);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpellDuration extends SpellDuration {
  const _SpellDuration({required this.type, this.amount, this.unit, this.concentration = false, this.raw}): super._();
  factory _SpellDuration.fromJson(Map<String, dynamic> json) => _$SpellDurationFromJson(json);

@override final  SpellDurationType type;
@override final  int? amount;
@override final  DurationUnit? unit;
@override@JsonKey() final  bool concentration;
@override final  String? raw;

/// Create a copy of SpellDuration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpellDurationCopyWith<_SpellDuration> get copyWith => __$SpellDurationCopyWithImpl<_SpellDuration>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpellDurationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpellDuration&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.concentration, concentration) || other.concentration == concentration)&&(identical(other.raw, raw) || other.raw == raw));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,amount,unit,concentration,raw);
}

@override
String toString() {
    return 'SpellDuration(type: $type, amount: $amount, unit: $unit, concentration: $concentration, raw: $raw)';
}


}

/// @nodoc
abstract mixin class _$SpellDurationCopyWith<$Res> implements $SpellDurationCopyWith<$Res> {
  factory _$SpellDurationCopyWith(_SpellDuration value, $Res Function(_SpellDuration) _then) = __$SpellDurationCopyWithImpl;
@override @useResult
$Res call({
 SpellDurationType type, int? amount, DurationUnit? unit, bool concentration, String? raw
});




}
/// @nodoc
class __$SpellDurationCopyWithImpl<$Res>
    implements _$SpellDurationCopyWith<$Res> {
  __$SpellDurationCopyWithImpl(this._self, this._then);

  final _SpellDuration _self;
  final $Res Function(_SpellDuration) _then;

/// Create a copy of SpellDuration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? amount = freezed,Object? unit = freezed,Object? concentration = null,Object? raw = freezed,}) {
  return _then(_SpellDuration(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SpellDurationType,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as DurationUnit?,concentration: null == concentration ? _self.concentration : concentration // ignore: cast_nullable_to_non_nullable
as bool,raw: freezed == raw ? _self.raw : raw // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SpellEntry {

 String get id; String get source; bool get isCustom; LocalizedText get name; int get level; SpellSchool get school; CastingTime get castingTime; SpellRange get range; SpellComponents get components; SpellDuration get duration; bool get ritual; List<String> get classes; LocalizedText get description; LocalizedText? get higherLevels; List<String> get tags;
/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpellEntryCopyWith<SpellEntry> get copyWith => _$SpellEntryCopyWithImpl<SpellEntry>(this as SpellEntry, _$identity);

  /// Serializes this SpellEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpellEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpellEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.isCustom, _this.isCustom) || other.isCustom == _this.isCustom)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.school, _this.school) || other.school == _this.school)&&(identical(other.castingTime, _this.castingTime) || other.castingTime == _this.castingTime)&&(identical(other.range, _this.range) || other.range == _this.range)&&(identical(other.components, _this.components) || other.components == _this.components)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.ritual, _this.ritual) || other.ritual == _this.ritual)&&const DeepCollectionEquality().equals(other.classes, _this.classes)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.higherLevels, _this.higherLevels) || other.higherLevels == _this.higherLevels)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpellEntry;
  return Object.hash(runtimeType,_this.id,_this.source,_this.isCustom,_this.name,_this.level,_this.school,_this.castingTime,_this.range,_this.components,_this.duration,_this.ritual,const DeepCollectionEquality().hash(_this.classes),_this.description,_this.higherLevels,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as SpellEntry;
  return 'SpellEntry(id: ${_this.id}, source: ${_this.source}, isCustom: ${_this.isCustom}, name: ${_this.name}, level: ${_this.level}, school: ${_this.school}, castingTime: ${_this.castingTime}, range: ${_this.range}, components: ${_this.components}, duration: ${_this.duration}, ritual: ${_this.ritual}, classes: ${_this.classes}, description: ${_this.description}, higherLevels: ${_this.higherLevels}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $SpellEntryCopyWith<$Res>  {
  factory $SpellEntryCopyWith(SpellEntry value, $Res Function(SpellEntry) _then) = _$SpellEntryCopyWithImpl;
@useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, int level, SpellSchool school, CastingTime castingTime, SpellRange range, SpellComponents components, SpellDuration duration, bool ritual, List<String> classes, LocalizedText description, LocalizedText? higherLevels, List<String> tags
});


$CastingTimeCopyWith<$Res> get castingTime;$SpellRangeCopyWith<$Res> get range;$SpellComponentsCopyWith<$Res> get components;$SpellDurationCopyWith<$Res> get duration;

}
/// @nodoc
class _$SpellEntryCopyWithImpl<$Res>
    implements $SpellEntryCopyWith<$Res> {
  _$SpellEntryCopyWithImpl(this._self, this._then);

  final SpellEntry _self;
  final $Res Function(SpellEntry) _then;

/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? level = null,Object? school = null,Object? castingTime = null,Object? range = null,Object? components = null,Object? duration = null,Object? ritual = null,Object? classes = null,Object? description = null,Object? higherLevels = freezed,Object? tags = null,}) {
  return _then(SpellEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,school: null == school ? _self.school : school // ignore: cast_nullable_to_non_nullable
as SpellSchool,castingTime: null == castingTime ? _self.castingTime : castingTime // ignore: cast_nullable_to_non_nullable
as CastingTime,range: null == range ? _self.range : range // ignore: cast_nullable_to_non_nullable
as SpellRange,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as SpellComponents,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as SpellDuration,ritual: null == ritual ? _self.ritual : ritual // ignore: cast_nullable_to_non_nullable
as bool,classes: null == classes ? _self.classes : classes // ignore: cast_nullable_to_non_nullable
as List<String>,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,higherLevels: freezed == higherLevels ? _self.higherLevels : higherLevels // ignore: cast_nullable_to_non_nullable
as LocalizedText?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CastingTimeCopyWith<$Res> get castingTime {
  
  return $CastingTimeCopyWith<$Res>(_self.castingTime, (value) {
    return _then(_self.copyWith(castingTime: value));
  });
}/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpellRangeCopyWith<$Res> get range {
  
  return $SpellRangeCopyWith<$Res>(_self.range, (value) {
    return _then(_self.copyWith(range: value));
  });
}/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpellComponentsCopyWith<$Res> get components {
  
  return $SpellComponentsCopyWith<$Res>(_self.components, (value) {
    return _then(_self.copyWith(components: value));
  });
}/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpellDurationCopyWith<$Res> get duration {
  
  return $SpellDurationCopyWith<$Res>(_self.duration, (value) {
    return _then(_self.copyWith(duration: value));
  });
}
}


/// Adds pattern-matching-related methods to [SpellEntry].
extension SpellEntryPatterns on SpellEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpellEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpellEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpellEntry value)  $default,){
final _that = this;
switch (_that) {
case _SpellEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpellEntry value)?  $default,){
final _that = this;
switch (_that) {
case _SpellEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  int level,  SpellSchool school,  CastingTime castingTime,  SpellRange range,  SpellComponents components,  SpellDuration duration,  bool ritual,  List<String> classes,  LocalizedText description,  LocalizedText? higherLevels,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpellEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.level,_that.school,_that.castingTime,_that.range,_that.components,_that.duration,_that.ritual,_that.classes,_that.description,_that.higherLevels,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  int level,  SpellSchool school,  CastingTime castingTime,  SpellRange range,  SpellComponents components,  SpellDuration duration,  bool ritual,  List<String> classes,  LocalizedText description,  LocalizedText? higherLevels,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _SpellEntry():
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.level,_that.school,_that.castingTime,_that.range,_that.components,_that.duration,_that.ritual,_that.classes,_that.description,_that.higherLevels,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String source,  bool isCustom,  LocalizedText name,  int level,  SpellSchool school,  CastingTime castingTime,  SpellRange range,  SpellComponents components,  SpellDuration duration,  bool ritual,  List<String> classes,  LocalizedText description,  LocalizedText? higherLevels,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _SpellEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.level,_that.school,_that.castingTime,_that.range,_that.components,_that.duration,_that.ritual,_that.classes,_that.description,_that.higherLevels,_that.tags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpellEntry implements SpellEntry {
  const _SpellEntry({required this.id, required this.source, this.isCustom = false, required this.name, required this.level, required this.school, required this.castingTime, required this.range, required this.components, required this.duration, this.ritual = false,  List<String> classes = const <String>[], required this.description, this.higherLevels,  List<String> tags = const <String>[]}): _classes = classes,_tags = tags;
  factory _SpellEntry.fromJson(Map<String, dynamic> json) => _$SpellEntryFromJson(json);

@override final  String id;
@override final  String source;
@override@JsonKey() final  bool isCustom;
@override final  LocalizedText name;
@override final  int level;
@override final  SpellSchool school;
@override final  CastingTime castingTime;
@override final  SpellRange range;
@override final  SpellComponents components;
@override final  SpellDuration duration;
@override@JsonKey() final  bool ritual;
 final  List<String> _classes;
@override@JsonKey() List<String> get classes {
  if (_classes is EqualUnmodifiableListView) return _classes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classes);
}

@override final  LocalizedText description;
@override final  LocalizedText? higherLevels;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpellEntryCopyWith<_SpellEntry> get copyWith => __$SpellEntryCopyWithImpl<_SpellEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpellEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpellEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&(identical(other.isCustom, isCustom) || other.isCustom == isCustom)&&(identical(other.name, name) || other.name == name)&&(identical(other.level, level) || other.level == level)&&(identical(other.school, school) || other.school == school)&&(identical(other.castingTime, castingTime) || other.castingTime == castingTime)&&(identical(other.range, range) || other.range == range)&&(identical(other.components, components) || other.components == components)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.ritual, ritual) || other.ritual == ritual)&&const DeepCollectionEquality().equals(other.classes, _classes)&&(identical(other.description, description) || other.description == description)&&(identical(other.higherLevels, higherLevels) || other.higherLevels == higherLevels)&&const DeepCollectionEquality().equals(other.tags, _tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,source,isCustom,name,level,school,castingTime,range,components,duration,ritual,const DeepCollectionEquality().hash(_classes),description,higherLevels,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'SpellEntry(id: $id, source: $source, isCustom: $isCustom, name: $name, level: $level, school: $school, castingTime: $castingTime, range: $range, components: $components, duration: $duration, ritual: $ritual, classes: $classes, description: $description, higherLevels: $higherLevels, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$SpellEntryCopyWith<$Res> implements $SpellEntryCopyWith<$Res> {
  factory _$SpellEntryCopyWith(_SpellEntry value, $Res Function(_SpellEntry) _then) = __$SpellEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, int level, SpellSchool school, CastingTime castingTime, SpellRange range, SpellComponents components, SpellDuration duration, bool ritual, List<String> classes, LocalizedText description, LocalizedText? higherLevels, List<String> tags
});


@override $CastingTimeCopyWith<$Res> get castingTime;@override $SpellRangeCopyWith<$Res> get range;@override $SpellComponentsCopyWith<$Res> get components;@override $SpellDurationCopyWith<$Res> get duration;

}
/// @nodoc
class __$SpellEntryCopyWithImpl<$Res>
    implements _$SpellEntryCopyWith<$Res> {
  __$SpellEntryCopyWithImpl(this._self, this._then);

  final _SpellEntry _self;
  final $Res Function(_SpellEntry) _then;

/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? level = null,Object? school = null,Object? castingTime = null,Object? range = null,Object? components = null,Object? duration = null,Object? ritual = null,Object? classes = null,Object? description = null,Object? higherLevels = freezed,Object? tags = null,}) {
  return _then(_SpellEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,school: null == school ? _self.school : school // ignore: cast_nullable_to_non_nullable
as SpellSchool,castingTime: null == castingTime ? _self.castingTime : castingTime // ignore: cast_nullable_to_non_nullable
as CastingTime,range: null == range ? _self.range : range // ignore: cast_nullable_to_non_nullable
as SpellRange,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as SpellComponents,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as SpellDuration,ritual: null == ritual ? _self.ritual : ritual // ignore: cast_nullable_to_non_nullable
as bool,classes: null == classes ? _self._classes : classes // ignore: cast_nullable_to_non_nullable
as List<String>,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,higherLevels: freezed == higherLevels ? _self.higherLevels : higherLevels // ignore: cast_nullable_to_non_nullable
as LocalizedText?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CastingTimeCopyWith<$Res> get castingTime {
  
  return $CastingTimeCopyWith<$Res>(_self.castingTime, (value) {
    return _then(_self.copyWith(castingTime: value));
  });
}/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpellRangeCopyWith<$Res> get range {
  
  return $SpellRangeCopyWith<$Res>(_self.range, (value) {
    return _then(_self.copyWith(range: value));
  });
}/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpellComponentsCopyWith<$Res> get components {
  
  return $SpellComponentsCopyWith<$Res>(_self.components, (value) {
    return _then(_self.copyWith(components: value));
  });
}/// Create a copy of SpellEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpellDurationCopyWith<$Res> get duration {
  
  return $SpellDurationCopyWith<$Res>(_self.duration, (value) {
    return _then(_self.copyWith(duration: value));
  });
}
}

// dart format on
