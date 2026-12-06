// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feature_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeatureEffect {

 FeatureEffectKind get kind; String? get formula; String? get when; bool get allowShield; int? get intValue; String? get target; String? get note;
/// Create a copy of FeatureEffect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeatureEffectCopyWith<FeatureEffect> get copyWith => _$FeatureEffectCopyWithImpl<FeatureEffect>(this as FeatureEffect, _$identity);

  /// Serializes this FeatureEffect to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FeatureEffect;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeatureEffect&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.formula, _this.formula) || other.formula == _this.formula)&&(identical(other.when, _this.when) || other.when == _this.when)&&(identical(other.allowShield, _this.allowShield) || other.allowShield == _this.allowShield)&&(identical(other.intValue, _this.intValue) || other.intValue == _this.intValue)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FeatureEffect;
  return Object.hash(runtimeType,_this.kind,_this.formula,_this.when,_this.allowShield,_this.intValue,_this.target,_this.note);
}

@override
String toString() {
  final _this = this as FeatureEffect;
  return 'FeatureEffect(kind: ${_this.kind}, formula: ${_this.formula}, when: ${_this.when}, allowShield: ${_this.allowShield}, intValue: ${_this.intValue}, target: ${_this.target}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $FeatureEffectCopyWith<$Res>  {
  factory $FeatureEffectCopyWith(FeatureEffect value, $Res Function(FeatureEffect) _then) = _$FeatureEffectCopyWithImpl;
@useResult
$Res call({
 FeatureEffectKind kind, String? formula, String? when, bool allowShield, int? intValue, String? target, String? note
});




}
/// @nodoc
class _$FeatureEffectCopyWithImpl<$Res>
    implements $FeatureEffectCopyWith<$Res> {
  _$FeatureEffectCopyWithImpl(this._self, this._then);

  final FeatureEffect _self;
  final $Res Function(FeatureEffect) _then;

/// Create a copy of FeatureEffect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? formula = freezed,Object? when = freezed,Object? allowShield = null,Object? intValue = freezed,Object? target = freezed,Object? note = freezed,}) {
  return _then(FeatureEffect(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeatureEffectKind,formula: freezed == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String?,when: freezed == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as String?,allowShield: null == allowShield ? _self.allowShield : allowShield // ignore: cast_nullable_to_non_nullable
as bool,intValue: freezed == intValue ? _self.intValue : intValue // ignore: cast_nullable_to_non_nullable
as int?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeatureEffect].
extension FeatureEffectPatterns on FeatureEffect {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeatureEffect value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeatureEffect() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeatureEffect value)  $default,){
final _that = this;
switch (_that) {
case _FeatureEffect():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeatureEffect value)?  $default,){
final _that = this;
switch (_that) {
case _FeatureEffect() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FeatureEffectKind kind,  String? formula,  String? when,  bool allowShield,  int? intValue,  String? target,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeatureEffect() when $default != null:
return $default(_that.kind,_that.formula,_that.when,_that.allowShield,_that.intValue,_that.target,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FeatureEffectKind kind,  String? formula,  String? when,  bool allowShield,  int? intValue,  String? target,  String? note)  $default,) {final _that = this;
switch (_that) {
case _FeatureEffect():
return $default(_that.kind,_that.formula,_that.when,_that.allowShield,_that.intValue,_that.target,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FeatureEffectKind kind,  String? formula,  String? when,  bool allowShield,  int? intValue,  String? target,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _FeatureEffect() when $default != null:
return $default(_that.kind,_that.formula,_that.when,_that.allowShield,_that.intValue,_that.target,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeatureEffect implements FeatureEffect {
  const _FeatureEffect({required this.kind, this.formula, this.when, this.allowShield = true, this.intValue, this.target, this.note});
  factory _FeatureEffect.fromJson(Map<String, dynamic> json) => _$FeatureEffectFromJson(json);

@override final  FeatureEffectKind kind;
@override final  String? formula;
@override final  String? when;
@override@JsonKey() final  bool allowShield;
@override final  int? intValue;
@override final  String? target;
@override final  String? note;

/// Create a copy of FeatureEffect
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeatureEffectCopyWith<_FeatureEffect> get copyWith => __$FeatureEffectCopyWithImpl<_FeatureEffect>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeatureEffectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeatureEffect&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.formula, formula) || other.formula == formula)&&(identical(other.when, when) || other.when == when)&&(identical(other.allowShield, allowShield) || other.allowShield == allowShield)&&(identical(other.intValue, intValue) || other.intValue == intValue)&&(identical(other.target, target) || other.target == target)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,formula,when,allowShield,intValue,target,note);
}

@override
String toString() {
    return 'FeatureEffect(kind: $kind, formula: $formula, when: $when, allowShield: $allowShield, intValue: $intValue, target: $target, note: $note)';
}


}

/// @nodoc
abstract mixin class _$FeatureEffectCopyWith<$Res> implements $FeatureEffectCopyWith<$Res> {
  factory _$FeatureEffectCopyWith(_FeatureEffect value, $Res Function(_FeatureEffect) _then) = __$FeatureEffectCopyWithImpl;
@override @useResult
$Res call({
 FeatureEffectKind kind, String? formula, String? when, bool allowShield, int? intValue, String? target, String? note
});




}
/// @nodoc
class __$FeatureEffectCopyWithImpl<$Res>
    implements _$FeatureEffectCopyWith<$Res> {
  __$FeatureEffectCopyWithImpl(this._self, this._then);

  final _FeatureEffect _self;
  final $Res Function(_FeatureEffect) _then;

/// Create a copy of FeatureEffect
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? formula = freezed,Object? when = freezed,Object? allowShield = null,Object? intValue = freezed,Object? target = freezed,Object? note = freezed,}) {
  return _then(_FeatureEffect(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeatureEffectKind,formula: freezed == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String?,when: freezed == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as String?,allowShield: null == allowShield ? _self.allowShield : allowShield // ignore: cast_nullable_to_non_nullable
as bool,intValue: freezed == intValue ? _self.intValue : intValue // ignore: cast_nullable_to_non_nullable
as int?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FeatureEntry {

 String get id; String get source; LocalizedText get name; LocalizedText get description; int? get level; List<FeatureEffect> get effects;
/// Create a copy of FeatureEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeatureEntryCopyWith<FeatureEntry> get copyWith => _$FeatureEntryCopyWithImpl<FeatureEntry>(this as FeatureEntry, _$identity);

  /// Serializes this FeatureEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FeatureEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeatureEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.level, _this.level) || other.level == _this.level)&&const DeepCollectionEquality().equals(other.effects, _this.effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FeatureEntry;
  return Object.hash(runtimeType,_this.id,_this.source,_this.name,_this.description,_this.level,const DeepCollectionEquality().hash(_this.effects));
}

@override
String toString() {
  final _this = this as FeatureEntry;
  return 'FeatureEntry(id: ${_this.id}, source: ${_this.source}, name: ${_this.name}, description: ${_this.description}, level: ${_this.level}, effects: ${_this.effects})';
}


}

/// @nodoc
abstract mixin class $FeatureEntryCopyWith<$Res>  {
  factory $FeatureEntryCopyWith(FeatureEntry value, $Res Function(FeatureEntry) _then) = _$FeatureEntryCopyWithImpl;
@useResult
$Res call({
 String id, String source, LocalizedText name, LocalizedText description, int? level, List<FeatureEffect> effects
});




}
/// @nodoc
class _$FeatureEntryCopyWithImpl<$Res>
    implements $FeatureEntryCopyWith<$Res> {
  _$FeatureEntryCopyWithImpl(this._self, this._then);

  final FeatureEntry _self;
  final $Res Function(FeatureEntry) _then;

/// Create a copy of FeatureEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? name = null,Object? description = null,Object? level = freezed,Object? effects = null,}) {
  return _then(FeatureEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,effects: null == effects ? _self.effects : effects // ignore: cast_nullable_to_non_nullable
as List<FeatureEffect>,
  ));
}

}


/// Adds pattern-matching-related methods to [FeatureEntry].
extension FeatureEntryPatterns on FeatureEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeatureEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeatureEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeatureEntry value)  $default,){
final _that = this;
switch (_that) {
case _FeatureEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeatureEntry value)?  $default,){
final _that = this;
switch (_that) {
case _FeatureEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String source,  LocalizedText name,  LocalizedText description,  int? level,  List<FeatureEffect> effects)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeatureEntry() when $default != null:
return $default(_that.id,_that.source,_that.name,_that.description,_that.level,_that.effects);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String source,  LocalizedText name,  LocalizedText description,  int? level,  List<FeatureEffect> effects)  $default,) {final _that = this;
switch (_that) {
case _FeatureEntry():
return $default(_that.id,_that.source,_that.name,_that.description,_that.level,_that.effects);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String source,  LocalizedText name,  LocalizedText description,  int? level,  List<FeatureEffect> effects)?  $default,) {final _that = this;
switch (_that) {
case _FeatureEntry() when $default != null:
return $default(_that.id,_that.source,_that.name,_that.description,_that.level,_that.effects);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeatureEntry implements FeatureEntry {
  const _FeatureEntry({required this.id, required this.source, required this.name, required this.description, this.level,  List<FeatureEffect> effects = const <FeatureEffect>[]}): _effects = effects;
  factory _FeatureEntry.fromJson(Map<String, dynamic> json) => _$FeatureEntryFromJson(json);

@override final  String id;
@override final  String source;
@override final  LocalizedText name;
@override final  LocalizedText description;
@override final  int? level;
 final  List<FeatureEffect> _effects;
@override@JsonKey() List<FeatureEffect> get effects {
  if (_effects is EqualUnmodifiableListView) return _effects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_effects);
}


/// Create a copy of FeatureEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeatureEntryCopyWith<_FeatureEntry> get copyWith => __$FeatureEntryCopyWithImpl<_FeatureEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeatureEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeatureEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.level, level) || other.level == level)&&const DeepCollectionEquality().equals(other.effects, _effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,source,name,description,level,const DeepCollectionEquality().hash(_effects));
}

@override
String toString() {
    return 'FeatureEntry(id: $id, source: $source, name: $name, description: $description, level: $level, effects: $effects)';
}


}

/// @nodoc
abstract mixin class _$FeatureEntryCopyWith<$Res> implements $FeatureEntryCopyWith<$Res> {
  factory _$FeatureEntryCopyWith(_FeatureEntry value, $Res Function(_FeatureEntry) _then) = __$FeatureEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String source, LocalizedText name, LocalizedText description, int? level, List<FeatureEffect> effects
});




}
/// @nodoc
class __$FeatureEntryCopyWithImpl<$Res>
    implements _$FeatureEntryCopyWith<$Res> {
  __$FeatureEntryCopyWithImpl(this._self, this._then);

  final _FeatureEntry _self;
  final $Res Function(_FeatureEntry) _then;

/// Create a copy of FeatureEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? name = null,Object? description = null,Object? level = freezed,Object? effects = null,}) {
  return _then(_FeatureEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,effects: null == effects ? _self._effects : effects // ignore: cast_nullable_to_non_nullable
as List<FeatureEffect>,
  ));
}


}

// dart format on
