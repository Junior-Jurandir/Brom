// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeaponData {

 WeaponCategory get category; WeaponKind get kind; String get damageDice; DamageType get damageType; String? get versatileDice; List<String> get properties; int? get normalRangeFt; int? get longRangeFt;
/// Create a copy of WeaponData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeaponDataCopyWith<WeaponData> get copyWith => _$WeaponDataCopyWithImpl<WeaponData>(this as WeaponData, _$identity);

  /// Serializes this WeaponData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeaponData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeaponData&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.damageDice, _this.damageDice) || other.damageDice == _this.damageDice)&&(identical(other.damageType, _this.damageType) || other.damageType == _this.damageType)&&(identical(other.versatileDice, _this.versatileDice) || other.versatileDice == _this.versatileDice)&&const DeepCollectionEquality().equals(other.properties, _this.properties)&&(identical(other.normalRangeFt, _this.normalRangeFt) || other.normalRangeFt == _this.normalRangeFt)&&(identical(other.longRangeFt, _this.longRangeFt) || other.longRangeFt == _this.longRangeFt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeaponData;
  return Object.hash(runtimeType,_this.category,_this.kind,_this.damageDice,_this.damageType,_this.versatileDice,const DeepCollectionEquality().hash(_this.properties),_this.normalRangeFt,_this.longRangeFt);
}

@override
String toString() {
  final _this = this as WeaponData;
  return 'WeaponData(category: ${_this.category}, kind: ${_this.kind}, damageDice: ${_this.damageDice}, damageType: ${_this.damageType}, versatileDice: ${_this.versatileDice}, properties: ${_this.properties}, normalRangeFt: ${_this.normalRangeFt}, longRangeFt: ${_this.longRangeFt})';
}


}

/// @nodoc
abstract mixin class $WeaponDataCopyWith<$Res>  {
  factory $WeaponDataCopyWith(WeaponData value, $Res Function(WeaponData) _then) = _$WeaponDataCopyWithImpl;
@useResult
$Res call({
 WeaponCategory category, WeaponKind kind, String damageDice, DamageType damageType, String? versatileDice, List<String> properties, int? normalRangeFt, int? longRangeFt
});




}
/// @nodoc
class _$WeaponDataCopyWithImpl<$Res>
    implements $WeaponDataCopyWith<$Res> {
  _$WeaponDataCopyWithImpl(this._self, this._then);

  final WeaponData _self;
  final $Res Function(WeaponData) _then;

/// Create a copy of WeaponData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? kind = null,Object? damageDice = null,Object? damageType = null,Object? versatileDice = freezed,Object? properties = null,Object? normalRangeFt = freezed,Object? longRangeFt = freezed,}) {
  return _then(WeaponData(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WeaponCategory,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WeaponKind,damageDice: null == damageDice ? _self.damageDice : damageDice // ignore: cast_nullable_to_non_nullable
as String,damageType: null == damageType ? _self.damageType : damageType // ignore: cast_nullable_to_non_nullable
as DamageType,versatileDice: freezed == versatileDice ? _self.versatileDice : versatileDice // ignore: cast_nullable_to_non_nullable
as String?,properties: null == properties ? _self.properties : properties // ignore: cast_nullable_to_non_nullable
as List<String>,normalRangeFt: freezed == normalRangeFt ? _self.normalRangeFt : normalRangeFt // ignore: cast_nullable_to_non_nullable
as int?,longRangeFt: freezed == longRangeFt ? _self.longRangeFt : longRangeFt // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WeaponData].
extension WeaponDataPatterns on WeaponData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeaponData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeaponData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeaponData value)  $default,){
final _that = this;
switch (_that) {
case _WeaponData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeaponData value)?  $default,){
final _that = this;
switch (_that) {
case _WeaponData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WeaponCategory category,  WeaponKind kind,  String damageDice,  DamageType damageType,  String? versatileDice,  List<String> properties,  int? normalRangeFt,  int? longRangeFt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeaponData() when $default != null:
return $default(_that.category,_that.kind,_that.damageDice,_that.damageType,_that.versatileDice,_that.properties,_that.normalRangeFt,_that.longRangeFt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WeaponCategory category,  WeaponKind kind,  String damageDice,  DamageType damageType,  String? versatileDice,  List<String> properties,  int? normalRangeFt,  int? longRangeFt)  $default,) {final _that = this;
switch (_that) {
case _WeaponData():
return $default(_that.category,_that.kind,_that.damageDice,_that.damageType,_that.versatileDice,_that.properties,_that.normalRangeFt,_that.longRangeFt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WeaponCategory category,  WeaponKind kind,  String damageDice,  DamageType damageType,  String? versatileDice,  List<String> properties,  int? normalRangeFt,  int? longRangeFt)?  $default,) {final _that = this;
switch (_that) {
case _WeaponData() when $default != null:
return $default(_that.category,_that.kind,_that.damageDice,_that.damageType,_that.versatileDice,_that.properties,_that.normalRangeFt,_that.longRangeFt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WeaponData implements WeaponData {
  const _WeaponData({required this.category, required this.kind, required this.damageDice, required this.damageType, this.versatileDice,  List<String> properties = const <String>[], this.normalRangeFt, this.longRangeFt}): _properties = properties;
  factory _WeaponData.fromJson(Map<String, dynamic> json) => _$WeaponDataFromJson(json);

@override final  WeaponCategory category;
@override final  WeaponKind kind;
@override final  String damageDice;
@override final  DamageType damageType;
@override final  String? versatileDice;
 final  List<String> _properties;
@override@JsonKey() List<String> get properties {
  if (_properties is EqualUnmodifiableListView) return _properties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_properties);
}

@override final  int? normalRangeFt;
@override final  int? longRangeFt;

/// Create a copy of WeaponData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeaponDataCopyWith<_WeaponData> get copyWith => __$WeaponDataCopyWithImpl<_WeaponData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeaponDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeaponData&&(identical(other.category, category) || other.category == category)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.damageDice, damageDice) || other.damageDice == damageDice)&&(identical(other.damageType, damageType) || other.damageType == damageType)&&(identical(other.versatileDice, versatileDice) || other.versatileDice == versatileDice)&&const DeepCollectionEquality().equals(other.properties, _properties)&&(identical(other.normalRangeFt, normalRangeFt) || other.normalRangeFt == normalRangeFt)&&(identical(other.longRangeFt, longRangeFt) || other.longRangeFt == longRangeFt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,category,kind,damageDice,damageType,versatileDice,const DeepCollectionEquality().hash(_properties),normalRangeFt,longRangeFt);
}

@override
String toString() {
    return 'WeaponData(category: $category, kind: $kind, damageDice: $damageDice, damageType: $damageType, versatileDice: $versatileDice, properties: $properties, normalRangeFt: $normalRangeFt, longRangeFt: $longRangeFt)';
}


}

/// @nodoc
abstract mixin class _$WeaponDataCopyWith<$Res> implements $WeaponDataCopyWith<$Res> {
  factory _$WeaponDataCopyWith(_WeaponData value, $Res Function(_WeaponData) _then) = __$WeaponDataCopyWithImpl;
@override @useResult
$Res call({
 WeaponCategory category, WeaponKind kind, String damageDice, DamageType damageType, String? versatileDice, List<String> properties, int? normalRangeFt, int? longRangeFt
});




}
/// @nodoc
class __$WeaponDataCopyWithImpl<$Res>
    implements _$WeaponDataCopyWith<$Res> {
  __$WeaponDataCopyWithImpl(this._self, this._then);

  final _WeaponData _self;
  final $Res Function(_WeaponData) _then;

/// Create a copy of WeaponData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? kind = null,Object? damageDice = null,Object? damageType = null,Object? versatileDice = freezed,Object? properties = null,Object? normalRangeFt = freezed,Object? longRangeFt = freezed,}) {
  return _then(_WeaponData(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WeaponCategory,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WeaponKind,damageDice: null == damageDice ? _self.damageDice : damageDice // ignore: cast_nullable_to_non_nullable
as String,damageType: null == damageType ? _self.damageType : damageType // ignore: cast_nullable_to_non_nullable
as DamageType,versatileDice: freezed == versatileDice ? _self.versatileDice : versatileDice // ignore: cast_nullable_to_non_nullable
as String?,properties: null == properties ? _self._properties : properties // ignore: cast_nullable_to_non_nullable
as List<String>,normalRangeFt: freezed == normalRangeFt ? _self.normalRangeFt : normalRangeFt // ignore: cast_nullable_to_non_nullable
as int?,longRangeFt: freezed == longRangeFt ? _self.longRangeFt : longRangeFt // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ArmorData {

 ArmorType get armorType; int get baseAc; int? get dexCap; int? get strengthReq; bool get stealthDisadvantage;
/// Create a copy of ArmorData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArmorDataCopyWith<ArmorData> get copyWith => _$ArmorDataCopyWithImpl<ArmorData>(this as ArmorData, _$identity);

  /// Serializes this ArmorData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ArmorData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArmorData&&(identical(other.armorType, _this.armorType) || other.armorType == _this.armorType)&&(identical(other.baseAc, _this.baseAc) || other.baseAc == _this.baseAc)&&(identical(other.dexCap, _this.dexCap) || other.dexCap == _this.dexCap)&&(identical(other.strengthReq, _this.strengthReq) || other.strengthReq == _this.strengthReq)&&(identical(other.stealthDisadvantage, _this.stealthDisadvantage) || other.stealthDisadvantage == _this.stealthDisadvantage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ArmorData;
  return Object.hash(runtimeType,_this.armorType,_this.baseAc,_this.dexCap,_this.strengthReq,_this.stealthDisadvantage);
}

@override
String toString() {
  final _this = this as ArmorData;
  return 'ArmorData(armorType: ${_this.armorType}, baseAc: ${_this.baseAc}, dexCap: ${_this.dexCap}, strengthReq: ${_this.strengthReq}, stealthDisadvantage: ${_this.stealthDisadvantage})';
}


}

/// @nodoc
abstract mixin class $ArmorDataCopyWith<$Res>  {
  factory $ArmorDataCopyWith(ArmorData value, $Res Function(ArmorData) _then) = _$ArmorDataCopyWithImpl;
@useResult
$Res call({
 ArmorType armorType, int baseAc, int? dexCap, int? strengthReq, bool stealthDisadvantage
});




}
/// @nodoc
class _$ArmorDataCopyWithImpl<$Res>
    implements $ArmorDataCopyWith<$Res> {
  _$ArmorDataCopyWithImpl(this._self, this._then);

  final ArmorData _self;
  final $Res Function(ArmorData) _then;

/// Create a copy of ArmorData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? armorType = null,Object? baseAc = null,Object? dexCap = freezed,Object? strengthReq = freezed,Object? stealthDisadvantage = null,}) {
  return _then(ArmorData(
armorType: null == armorType ? _self.armorType : armorType // ignore: cast_nullable_to_non_nullable
as ArmorType,baseAc: null == baseAc ? _self.baseAc : baseAc // ignore: cast_nullable_to_non_nullable
as int,dexCap: freezed == dexCap ? _self.dexCap : dexCap // ignore: cast_nullable_to_non_nullable
as int?,strengthReq: freezed == strengthReq ? _self.strengthReq : strengthReq // ignore: cast_nullable_to_non_nullable
as int?,stealthDisadvantage: null == stealthDisadvantage ? _self.stealthDisadvantage : stealthDisadvantage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ArmorData].
extension ArmorDataPatterns on ArmorData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArmorData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArmorData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArmorData value)  $default,){
final _that = this;
switch (_that) {
case _ArmorData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArmorData value)?  $default,){
final _that = this;
switch (_that) {
case _ArmorData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ArmorType armorType,  int baseAc,  int? dexCap,  int? strengthReq,  bool stealthDisadvantage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArmorData() when $default != null:
return $default(_that.armorType,_that.baseAc,_that.dexCap,_that.strengthReq,_that.stealthDisadvantage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ArmorType armorType,  int baseAc,  int? dexCap,  int? strengthReq,  bool stealthDisadvantage)  $default,) {final _that = this;
switch (_that) {
case _ArmorData():
return $default(_that.armorType,_that.baseAc,_that.dexCap,_that.strengthReq,_that.stealthDisadvantage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ArmorType armorType,  int baseAc,  int? dexCap,  int? strengthReq,  bool stealthDisadvantage)?  $default,) {final _that = this;
switch (_that) {
case _ArmorData() when $default != null:
return $default(_that.armorType,_that.baseAc,_that.dexCap,_that.strengthReq,_that.stealthDisadvantage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ArmorData implements ArmorData {
  const _ArmorData({required this.armorType, required this.baseAc, this.dexCap, this.strengthReq, this.stealthDisadvantage = false});
  factory _ArmorData.fromJson(Map<String, dynamic> json) => _$ArmorDataFromJson(json);

@override final  ArmorType armorType;
@override final  int baseAc;
@override final  int? dexCap;
@override final  int? strengthReq;
@override@JsonKey() final  bool stealthDisadvantage;

/// Create a copy of ArmorData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArmorDataCopyWith<_ArmorData> get copyWith => __$ArmorDataCopyWithImpl<_ArmorData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ArmorDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArmorData&&(identical(other.armorType, armorType) || other.armorType == armorType)&&(identical(other.baseAc, baseAc) || other.baseAc == baseAc)&&(identical(other.dexCap, dexCap) || other.dexCap == dexCap)&&(identical(other.strengthReq, strengthReq) || other.strengthReq == strengthReq)&&(identical(other.stealthDisadvantage, stealthDisadvantage) || other.stealthDisadvantage == stealthDisadvantage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,armorType,baseAc,dexCap,strengthReq,stealthDisadvantage);
}

@override
String toString() {
    return 'ArmorData(armorType: $armorType, baseAc: $baseAc, dexCap: $dexCap, strengthReq: $strengthReq, stealthDisadvantage: $stealthDisadvantage)';
}


}

/// @nodoc
abstract mixin class _$ArmorDataCopyWith<$Res> implements $ArmorDataCopyWith<$Res> {
  factory _$ArmorDataCopyWith(_ArmorData value, $Res Function(_ArmorData) _then) = __$ArmorDataCopyWithImpl;
@override @useResult
$Res call({
 ArmorType armorType, int baseAc, int? dexCap, int? strengthReq, bool stealthDisadvantage
});




}
/// @nodoc
class __$ArmorDataCopyWithImpl<$Res>
    implements _$ArmorDataCopyWith<$Res> {
  __$ArmorDataCopyWithImpl(this._self, this._then);

  final _ArmorData _self;
  final $Res Function(_ArmorData) _then;

/// Create a copy of ArmorData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? armorType = null,Object? baseAc = null,Object? dexCap = freezed,Object? strengthReq = freezed,Object? stealthDisadvantage = null,}) {
  return _then(_ArmorData(
armorType: null == armorType ? _self.armorType : armorType // ignore: cast_nullable_to_non_nullable
as ArmorType,baseAc: null == baseAc ? _self.baseAc : baseAc // ignore: cast_nullable_to_non_nullable
as int,dexCap: freezed == dexCap ? _self.dexCap : dexCap // ignore: cast_nullable_to_non_nullable
as int?,strengthReq: freezed == strengthReq ? _self.strengthReq : strengthReq // ignore: cast_nullable_to_non_nullable
as int?,stealthDisadvantage: null == stealthDisadvantage ? _self.stealthDisadvantage : stealthDisadvantage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MagicBonus {

 int? get attack; int? get damage; int? get ac; int? get saves;
/// Create a copy of MagicBonus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MagicBonusCopyWith<MagicBonus> get copyWith => _$MagicBonusCopyWithImpl<MagicBonus>(this as MagicBonus, _$identity);

  /// Serializes this MagicBonus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MagicBonus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MagicBonus&&(identical(other.attack, _this.attack) || other.attack == _this.attack)&&(identical(other.damage, _this.damage) || other.damage == _this.damage)&&(identical(other.ac, _this.ac) || other.ac == _this.ac)&&(identical(other.saves, _this.saves) || other.saves == _this.saves));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MagicBonus;
  return Object.hash(runtimeType,_this.attack,_this.damage,_this.ac,_this.saves);
}

@override
String toString() {
  final _this = this as MagicBonus;
  return 'MagicBonus(attack: ${_this.attack}, damage: ${_this.damage}, ac: ${_this.ac}, saves: ${_this.saves})';
}


}

/// @nodoc
abstract mixin class $MagicBonusCopyWith<$Res>  {
  factory $MagicBonusCopyWith(MagicBonus value, $Res Function(MagicBonus) _then) = _$MagicBonusCopyWithImpl;
@useResult
$Res call({
 int? attack, int? damage, int? ac, int? saves
});




}
/// @nodoc
class _$MagicBonusCopyWithImpl<$Res>
    implements $MagicBonusCopyWith<$Res> {
  _$MagicBonusCopyWithImpl(this._self, this._then);

  final MagicBonus _self;
  final $Res Function(MagicBonus) _then;

/// Create a copy of MagicBonus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attack = freezed,Object? damage = freezed,Object? ac = freezed,Object? saves = freezed,}) {
  return _then(MagicBonus(
attack: freezed == attack ? _self.attack : attack // ignore: cast_nullable_to_non_nullable
as int?,damage: freezed == damage ? _self.damage : damage // ignore: cast_nullable_to_non_nullable
as int?,ac: freezed == ac ? _self.ac : ac // ignore: cast_nullable_to_non_nullable
as int?,saves: freezed == saves ? _self.saves : saves // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [MagicBonus].
extension MagicBonusPatterns on MagicBonus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MagicBonus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MagicBonus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MagicBonus value)  $default,){
final _that = this;
switch (_that) {
case _MagicBonus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MagicBonus value)?  $default,){
final _that = this;
switch (_that) {
case _MagicBonus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? attack,  int? damage,  int? ac,  int? saves)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MagicBonus() when $default != null:
return $default(_that.attack,_that.damage,_that.ac,_that.saves);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? attack,  int? damage,  int? ac,  int? saves)  $default,) {final _that = this;
switch (_that) {
case _MagicBonus():
return $default(_that.attack,_that.damage,_that.ac,_that.saves);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? attack,  int? damage,  int? ac,  int? saves)?  $default,) {final _that = this;
switch (_that) {
case _MagicBonus() when $default != null:
return $default(_that.attack,_that.damage,_that.ac,_that.saves);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MagicBonus implements MagicBonus {
  const _MagicBonus({this.attack, this.damage, this.ac, this.saves});
  factory _MagicBonus.fromJson(Map<String, dynamic> json) => _$MagicBonusFromJson(json);

@override final  int? attack;
@override final  int? damage;
@override final  int? ac;
@override final  int? saves;

/// Create a copy of MagicBonus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MagicBonusCopyWith<_MagicBonus> get copyWith => __$MagicBonusCopyWithImpl<_MagicBonus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MagicBonusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MagicBonus&&(identical(other.attack, attack) || other.attack == attack)&&(identical(other.damage, damage) || other.damage == damage)&&(identical(other.ac, ac) || other.ac == ac)&&(identical(other.saves, saves) || other.saves == saves));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,attack,damage,ac,saves);
}

@override
String toString() {
    return 'MagicBonus(attack: $attack, damage: $damage, ac: $ac, saves: $saves)';
}


}

/// @nodoc
abstract mixin class _$MagicBonusCopyWith<$Res> implements $MagicBonusCopyWith<$Res> {
  factory _$MagicBonusCopyWith(_MagicBonus value, $Res Function(_MagicBonus) _then) = __$MagicBonusCopyWithImpl;
@override @useResult
$Res call({
 int? attack, int? damage, int? ac, int? saves
});




}
/// @nodoc
class __$MagicBonusCopyWithImpl<$Res>
    implements _$MagicBonusCopyWith<$Res> {
  __$MagicBonusCopyWithImpl(this._self, this._then);

  final _MagicBonus _self;
  final $Res Function(_MagicBonus) _then;

/// Create a copy of MagicBonus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attack = freezed,Object? damage = freezed,Object? ac = freezed,Object? saves = freezed,}) {
  return _then(_MagicBonus(
attack: freezed == attack ? _self.attack : attack // ignore: cast_nullable_to_non_nullable
as int?,damage: freezed == damage ? _self.damage : damage // ignore: cast_nullable_to_non_nullable
as int?,ac: freezed == ac ? _self.ac : ac // ignore: cast_nullable_to_non_nullable
as int?,saves: freezed == saves ? _self.saves : saves // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ItemEntry {

 String get id; String get source; bool get isCustom; LocalizedText get name; ItemCategory get category; int? get costCp; double? get weightLb; ItemRarity? get rarity; bool get requiresAttunement; String? get attunementRequirement; WeaponData? get weapon; ArmorData? get armor; MagicBonus? get magicBonus; List<EquipmentGrant> get packContents; LocalizedText get description; List<String> get tags;
/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemEntryCopyWith<ItemEntry> get copyWith => _$ItemEntryCopyWithImpl<ItemEntry>(this as ItemEntry, _$identity);

  /// Serializes this ItemEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItemEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.isCustom, _this.isCustom) || other.isCustom == _this.isCustom)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.costCp, _this.costCp) || other.costCp == _this.costCp)&&(identical(other.weightLb, _this.weightLb) || other.weightLb == _this.weightLb)&&(identical(other.rarity, _this.rarity) || other.rarity == _this.rarity)&&(identical(other.requiresAttunement, _this.requiresAttunement) || other.requiresAttunement == _this.requiresAttunement)&&(identical(other.attunementRequirement, _this.attunementRequirement) || other.attunementRequirement == _this.attunementRequirement)&&(identical(other.weapon, _this.weapon) || other.weapon == _this.weapon)&&(identical(other.armor, _this.armor) || other.armor == _this.armor)&&(identical(other.magicBonus, _this.magicBonus) || other.magicBonus == _this.magicBonus)&&const DeepCollectionEquality().equals(other.packContents, _this.packContents)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItemEntry;
  return Object.hash(runtimeType,_this.id,_this.source,_this.isCustom,_this.name,_this.category,_this.costCp,_this.weightLb,_this.rarity,_this.requiresAttunement,_this.attunementRequirement,_this.weapon,_this.armor,_this.magicBonus,const DeepCollectionEquality().hash(_this.packContents),_this.description,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as ItemEntry;
  return 'ItemEntry(id: ${_this.id}, source: ${_this.source}, isCustom: ${_this.isCustom}, name: ${_this.name}, category: ${_this.category}, costCp: ${_this.costCp}, weightLb: ${_this.weightLb}, rarity: ${_this.rarity}, requiresAttunement: ${_this.requiresAttunement}, attunementRequirement: ${_this.attunementRequirement}, weapon: ${_this.weapon}, armor: ${_this.armor}, magicBonus: ${_this.magicBonus}, packContents: ${_this.packContents}, description: ${_this.description}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $ItemEntryCopyWith<$Res>  {
  factory $ItemEntryCopyWith(ItemEntry value, $Res Function(ItemEntry) _then) = _$ItemEntryCopyWithImpl;
@useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, ItemCategory category, int? costCp, double? weightLb, ItemRarity? rarity, bool requiresAttunement, String? attunementRequirement, WeaponData? weapon, ArmorData? armor, MagicBonus? magicBonus, List<EquipmentGrant> packContents, LocalizedText description, List<String> tags
});


$WeaponDataCopyWith<$Res>? get weapon;$ArmorDataCopyWith<$Res>? get armor;$MagicBonusCopyWith<$Res>? get magicBonus;

}
/// @nodoc
class _$ItemEntryCopyWithImpl<$Res>
    implements $ItemEntryCopyWith<$Res> {
  _$ItemEntryCopyWithImpl(this._self, this._then);

  final ItemEntry _self;
  final $Res Function(ItemEntry) _then;

/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? category = null,Object? costCp = freezed,Object? weightLb = freezed,Object? rarity = freezed,Object? requiresAttunement = null,Object? attunementRequirement = freezed,Object? weapon = freezed,Object? armor = freezed,Object? magicBonus = freezed,Object? packContents = null,Object? description = null,Object? tags = null,}) {
  return _then(ItemEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,costCp: freezed == costCp ? _self.costCp : costCp // ignore: cast_nullable_to_non_nullable
as int?,weightLb: freezed == weightLb ? _self.weightLb : weightLb // ignore: cast_nullable_to_non_nullable
as double?,rarity: freezed == rarity ? _self.rarity : rarity // ignore: cast_nullable_to_non_nullable
as ItemRarity?,requiresAttunement: null == requiresAttunement ? _self.requiresAttunement : requiresAttunement // ignore: cast_nullable_to_non_nullable
as bool,attunementRequirement: freezed == attunementRequirement ? _self.attunementRequirement : attunementRequirement // ignore: cast_nullable_to_non_nullable
as String?,weapon: freezed == weapon ? _self.weapon : weapon // ignore: cast_nullable_to_non_nullable
as WeaponData?,armor: freezed == armor ? _self.armor : armor // ignore: cast_nullable_to_non_nullable
as ArmorData?,magicBonus: freezed == magicBonus ? _self.magicBonus : magicBonus // ignore: cast_nullable_to_non_nullable
as MagicBonus?,packContents: null == packContents ? _self.packContents : packContents // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeaponDataCopyWith<$Res>? get weapon {
    if (_self.weapon == null) {
    return null;
  }

  return $WeaponDataCopyWith<$Res>(_self.weapon!, (value) {
    return _then(_self.copyWith(weapon: value));
  });
}/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArmorDataCopyWith<$Res>? get armor {
    if (_self.armor == null) {
    return null;
  }

  return $ArmorDataCopyWith<$Res>(_self.armor!, (value) {
    return _then(_self.copyWith(armor: value));
  });
}/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MagicBonusCopyWith<$Res>? get magicBonus {
    if (_self.magicBonus == null) {
    return null;
  }

  return $MagicBonusCopyWith<$Res>(_self.magicBonus!, (value) {
    return _then(_self.copyWith(magicBonus: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItemEntry].
extension ItemEntryPatterns on ItemEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemEntry value)  $default,){
final _that = this;
switch (_that) {
case _ItemEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ItemEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  ItemCategory category,  int? costCp,  double? weightLb,  ItemRarity? rarity,  bool requiresAttunement,  String? attunementRequirement,  WeaponData? weapon,  ArmorData? armor,  MagicBonus? magicBonus,  List<EquipmentGrant> packContents,  LocalizedText description,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.category,_that.costCp,_that.weightLb,_that.rarity,_that.requiresAttunement,_that.attunementRequirement,_that.weapon,_that.armor,_that.magicBonus,_that.packContents,_that.description,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  ItemCategory category,  int? costCp,  double? weightLb,  ItemRarity? rarity,  bool requiresAttunement,  String? attunementRequirement,  WeaponData? weapon,  ArmorData? armor,  MagicBonus? magicBonus,  List<EquipmentGrant> packContents,  LocalizedText description,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _ItemEntry():
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.category,_that.costCp,_that.weightLb,_that.rarity,_that.requiresAttunement,_that.attunementRequirement,_that.weapon,_that.armor,_that.magicBonus,_that.packContents,_that.description,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String source,  bool isCustom,  LocalizedText name,  ItemCategory category,  int? costCp,  double? weightLb,  ItemRarity? rarity,  bool requiresAttunement,  String? attunementRequirement,  WeaponData? weapon,  ArmorData? armor,  MagicBonus? magicBonus,  List<EquipmentGrant> packContents,  LocalizedText description,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _ItemEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.category,_that.costCp,_that.weightLb,_that.rarity,_that.requiresAttunement,_that.attunementRequirement,_that.weapon,_that.armor,_that.magicBonus,_that.packContents,_that.description,_that.tags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItemEntry implements ItemEntry {
  const _ItemEntry({required this.id, required this.source, this.isCustom = false, required this.name, required this.category, this.costCp, this.weightLb, this.rarity, this.requiresAttunement = false, this.attunementRequirement, this.weapon, this.armor, this.magicBonus,  List<EquipmentGrant> packContents = const <EquipmentGrant>[], required this.description,  List<String> tags = const <String>[]}): _packContents = packContents,_tags = tags;
  factory _ItemEntry.fromJson(Map<String, dynamic> json) => _$ItemEntryFromJson(json);

@override final  String id;
@override final  String source;
@override@JsonKey() final  bool isCustom;
@override final  LocalizedText name;
@override final  ItemCategory category;
@override final  int? costCp;
@override final  double? weightLb;
@override final  ItemRarity? rarity;
@override@JsonKey() final  bool requiresAttunement;
@override final  String? attunementRequirement;
@override final  WeaponData? weapon;
@override final  ArmorData? armor;
@override final  MagicBonus? magicBonus;
 final  List<EquipmentGrant> _packContents;
@override@JsonKey() List<EquipmentGrant> get packContents {
  if (_packContents is EqualUnmodifiableListView) return _packContents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_packContents);
}

@override final  LocalizedText description;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemEntryCopyWith<_ItemEntry> get copyWith => __$ItemEntryCopyWithImpl<_ItemEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&(identical(other.isCustom, isCustom) || other.isCustom == isCustom)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.costCp, costCp) || other.costCp == costCp)&&(identical(other.weightLb, weightLb) || other.weightLb == weightLb)&&(identical(other.rarity, rarity) || other.rarity == rarity)&&(identical(other.requiresAttunement, requiresAttunement) || other.requiresAttunement == requiresAttunement)&&(identical(other.attunementRequirement, attunementRequirement) || other.attunementRequirement == attunementRequirement)&&(identical(other.weapon, weapon) || other.weapon == weapon)&&(identical(other.armor, armor) || other.armor == armor)&&(identical(other.magicBonus, magicBonus) || other.magicBonus == magicBonus)&&const DeepCollectionEquality().equals(other.packContents, _packContents)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.tags, _tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,source,isCustom,name,category,costCp,weightLb,rarity,requiresAttunement,attunementRequirement,weapon,armor,magicBonus,const DeepCollectionEquality().hash(_packContents),description,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'ItemEntry(id: $id, source: $source, isCustom: $isCustom, name: $name, category: $category, costCp: $costCp, weightLb: $weightLb, rarity: $rarity, requiresAttunement: $requiresAttunement, attunementRequirement: $attunementRequirement, weapon: $weapon, armor: $armor, magicBonus: $magicBonus, packContents: $packContents, description: $description, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$ItemEntryCopyWith<$Res> implements $ItemEntryCopyWith<$Res> {
  factory _$ItemEntryCopyWith(_ItemEntry value, $Res Function(_ItemEntry) _then) = __$ItemEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, ItemCategory category, int? costCp, double? weightLb, ItemRarity? rarity, bool requiresAttunement, String? attunementRequirement, WeaponData? weapon, ArmorData? armor, MagicBonus? magicBonus, List<EquipmentGrant> packContents, LocalizedText description, List<String> tags
});


@override $WeaponDataCopyWith<$Res>? get weapon;@override $ArmorDataCopyWith<$Res>? get armor;@override $MagicBonusCopyWith<$Res>? get magicBonus;

}
/// @nodoc
class __$ItemEntryCopyWithImpl<$Res>
    implements _$ItemEntryCopyWith<$Res> {
  __$ItemEntryCopyWithImpl(this._self, this._then);

  final _ItemEntry _self;
  final $Res Function(_ItemEntry) _then;

/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? category = null,Object? costCp = freezed,Object? weightLb = freezed,Object? rarity = freezed,Object? requiresAttunement = null,Object? attunementRequirement = freezed,Object? weapon = freezed,Object? armor = freezed,Object? magicBonus = freezed,Object? packContents = null,Object? description = null,Object? tags = null,}) {
  return _then(_ItemEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,costCp: freezed == costCp ? _self.costCp : costCp // ignore: cast_nullable_to_non_nullable
as int?,weightLb: freezed == weightLb ? _self.weightLb : weightLb // ignore: cast_nullable_to_non_nullable
as double?,rarity: freezed == rarity ? _self.rarity : rarity // ignore: cast_nullable_to_non_nullable
as ItemRarity?,requiresAttunement: null == requiresAttunement ? _self.requiresAttunement : requiresAttunement // ignore: cast_nullable_to_non_nullable
as bool,attunementRequirement: freezed == attunementRequirement ? _self.attunementRequirement : attunementRequirement // ignore: cast_nullable_to_non_nullable
as String?,weapon: freezed == weapon ? _self.weapon : weapon // ignore: cast_nullable_to_non_nullable
as WeaponData?,armor: freezed == armor ? _self.armor : armor // ignore: cast_nullable_to_non_nullable
as ArmorData?,magicBonus: freezed == magicBonus ? _self.magicBonus : magicBonus // ignore: cast_nullable_to_non_nullable
as MagicBonus?,packContents: null == packContents ? _self._packContents : packContents // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeaponDataCopyWith<$Res>? get weapon {
    if (_self.weapon == null) {
    return null;
  }

  return $WeaponDataCopyWith<$Res>(_self.weapon!, (value) {
    return _then(_self.copyWith(weapon: value));
  });
}/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArmorDataCopyWith<$Res>? get armor {
    if (_self.armor == null) {
    return null;
  }

  return $ArmorDataCopyWith<$Res>(_self.armor!, (value) {
    return _then(_self.copyWith(armor: value));
  });
}/// Create a copy of ItemEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MagicBonusCopyWith<$Res>? get magicBonus {
    if (_self.magicBonus == null) {
    return null;
  }

  return $MagicBonusCopyWith<$Res>(_self.magicBonus!, (value) {
    return _then(_self.copyWith(magicBonus: value));
  });
}
}

// dart format on
