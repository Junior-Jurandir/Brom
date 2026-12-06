// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'character_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClassLevelEntry {

 String get classRef; HpRollMethod get hpMethod; int? get rolledHp;
/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassLevelEntryCopyWith<ClassLevelEntry> get copyWith => _$ClassLevelEntryCopyWithImpl<ClassLevelEntry>(this as ClassLevelEntry, _$identity);

  /// Serializes this ClassLevelEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClassLevelEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassLevelEntry&&(identical(other.classRef, _this.classRef) || other.classRef == _this.classRef)&&(identical(other.hpMethod, _this.hpMethod) || other.hpMethod == _this.hpMethod)&&(identical(other.rolledHp, _this.rolledHp) || other.rolledHp == _this.rolledHp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClassLevelEntry;
  return Object.hash(runtimeType,_this.classRef,_this.hpMethod,_this.rolledHp);
}

@override
String toString() {
  final _this = this as ClassLevelEntry;
  return 'ClassLevelEntry(classRef: ${_this.classRef}, hpMethod: ${_this.hpMethod}, rolledHp: ${_this.rolledHp})';
}


}

/// @nodoc
abstract mixin class $ClassLevelEntryCopyWith<$Res>  {
  factory $ClassLevelEntryCopyWith(ClassLevelEntry value, $Res Function(ClassLevelEntry) _then) = _$ClassLevelEntryCopyWithImpl;
@useResult
$Res call({
 String classRef, HpRollMethod hpMethod, int? rolledHp
});




}
/// @nodoc
class _$ClassLevelEntryCopyWithImpl<$Res>
    implements $ClassLevelEntryCopyWith<$Res> {
  _$ClassLevelEntryCopyWithImpl(this._self, this._then);

  final ClassLevelEntry _self;
  final $Res Function(ClassLevelEntry) _then;

/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? classRef = null,Object? hpMethod = null,Object? rolledHp = freezed,}) {
  return _then(ClassLevelEntry(
classRef: null == classRef ? _self.classRef : classRef // ignore: cast_nullable_to_non_nullable
as String,hpMethod: null == hpMethod ? _self.hpMethod : hpMethod // ignore: cast_nullable_to_non_nullable
as HpRollMethod,rolledHp: freezed == rolledHp ? _self.rolledHp : rolledHp // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClassLevelEntry].
extension ClassLevelEntryPatterns on ClassLevelEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassLevelEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassLevelEntry value)  $default,){
final _that = this;
switch (_that) {
case _ClassLevelEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassLevelEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String classRef,  HpRollMethod hpMethod,  int? rolledHp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
return $default(_that.classRef,_that.hpMethod,_that.rolledHp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String classRef,  HpRollMethod hpMethod,  int? rolledHp)  $default,) {final _that = this;
switch (_that) {
case _ClassLevelEntry():
return $default(_that.classRef,_that.hpMethod,_that.rolledHp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String classRef,  HpRollMethod hpMethod,  int? rolledHp)?  $default,) {final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
return $default(_that.classRef,_that.hpMethod,_that.rolledHp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClassLevelEntry implements ClassLevelEntry {
  const _ClassLevelEntry({required this.classRef, this.hpMethod = HpRollMethod.average, this.rolledHp});
  factory _ClassLevelEntry.fromJson(Map<String, dynamic> json) => _$ClassLevelEntryFromJson(json);

@override final  String classRef;
@override@JsonKey() final  HpRollMethod hpMethod;
@override final  int? rolledHp;

/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassLevelEntryCopyWith<_ClassLevelEntry> get copyWith => __$ClassLevelEntryCopyWithImpl<_ClassLevelEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClassLevelEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassLevelEntry&&(identical(other.classRef, classRef) || other.classRef == classRef)&&(identical(other.hpMethod, hpMethod) || other.hpMethod == hpMethod)&&(identical(other.rolledHp, rolledHp) || other.rolledHp == rolledHp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,classRef,hpMethod,rolledHp);
}

@override
String toString() {
    return 'ClassLevelEntry(classRef: $classRef, hpMethod: $hpMethod, rolledHp: $rolledHp)';
}


}

/// @nodoc
abstract mixin class _$ClassLevelEntryCopyWith<$Res> implements $ClassLevelEntryCopyWith<$Res> {
  factory _$ClassLevelEntryCopyWith(_ClassLevelEntry value, $Res Function(_ClassLevelEntry) _then) = __$ClassLevelEntryCopyWithImpl;
@override @useResult
$Res call({
 String classRef, HpRollMethod hpMethod, int? rolledHp
});




}
/// @nodoc
class __$ClassLevelEntryCopyWithImpl<$Res>
    implements _$ClassLevelEntryCopyWith<$Res> {
  __$ClassLevelEntryCopyWithImpl(this._self, this._then);

  final _ClassLevelEntry _self;
  final $Res Function(_ClassLevelEntry) _then;

/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? classRef = null,Object? hpMethod = null,Object? rolledHp = freezed,}) {
  return _then(_ClassLevelEntry(
classRef: null == classRef ? _self.classRef : classRef // ignore: cast_nullable_to_non_nullable
as String,hpMethod: null == hpMethod ? _self.hpMethod : hpMethod // ignore: cast_nullable_to_non_nullable
as HpRollMethod,rolledHp: freezed == rolledHp ? _self.rolledHp : rolledHp // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$CharacterChoice {

 String get origin; String get key; List<String> get values;
/// Create a copy of CharacterChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharacterChoiceCopyWith<CharacterChoice> get copyWith => _$CharacterChoiceCopyWithImpl<CharacterChoice>(this as CharacterChoice, _$identity);

  /// Serializes this CharacterChoice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CharacterChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CharacterChoice&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.key, _this.key) || other.key == _this.key)&&const DeepCollectionEquality().equals(other.values, _this.values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CharacterChoice;
  return Object.hash(runtimeType,_this.origin,_this.key,const DeepCollectionEquality().hash(_this.values));
}

@override
String toString() {
  final _this = this as CharacterChoice;
  return 'CharacterChoice(origin: ${_this.origin}, key: ${_this.key}, values: ${_this.values})';
}


}

/// @nodoc
abstract mixin class $CharacterChoiceCopyWith<$Res>  {
  factory $CharacterChoiceCopyWith(CharacterChoice value, $Res Function(CharacterChoice) _then) = _$CharacterChoiceCopyWithImpl;
@useResult
$Res call({
 String origin, String key, List<String> values
});




}
/// @nodoc
class _$CharacterChoiceCopyWithImpl<$Res>
    implements $CharacterChoiceCopyWith<$Res> {
  _$CharacterChoiceCopyWithImpl(this._self, this._then);

  final CharacterChoice _self;
  final $Res Function(CharacterChoice) _then;

/// Create a copy of CharacterChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? origin = null,Object? key = null,Object? values = null,}) {
  return _then(CharacterChoice(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [CharacterChoice].
extension CharacterChoicePatterns on CharacterChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CharacterChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CharacterChoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CharacterChoice value)  $default,){
final _that = this;
switch (_that) {
case _CharacterChoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CharacterChoice value)?  $default,){
final _that = this;
switch (_that) {
case _CharacterChoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String origin,  String key,  List<String> values)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CharacterChoice() when $default != null:
return $default(_that.origin,_that.key,_that.values);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String origin,  String key,  List<String> values)  $default,) {final _that = this;
switch (_that) {
case _CharacterChoice():
return $default(_that.origin,_that.key,_that.values);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String origin,  String key,  List<String> values)?  $default,) {final _that = this;
switch (_that) {
case _CharacterChoice() when $default != null:
return $default(_that.origin,_that.key,_that.values);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CharacterChoice implements CharacterChoice {
  const _CharacterChoice({required this.origin, required this.key,  List<String> values = const <String>[]}): _values = values;
  factory _CharacterChoice.fromJson(Map<String, dynamic> json) => _$CharacterChoiceFromJson(json);

@override final  String origin;
@override final  String key;
 final  List<String> _values;
@override@JsonKey() List<String> get values {
  if (_values is EqualUnmodifiableListView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_values);
}


/// Create a copy of CharacterChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterChoiceCopyWith<_CharacterChoice> get copyWith => __$CharacterChoiceCopyWithImpl<_CharacterChoice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CharacterChoiceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterChoice&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.key, key) || other.key == key)&&const DeepCollectionEquality().equals(other.values, _values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,origin,key,const DeepCollectionEquality().hash(_values));
}

@override
String toString() {
    return 'CharacterChoice(origin: $origin, key: $key, values: $values)';
}


}

/// @nodoc
abstract mixin class _$CharacterChoiceCopyWith<$Res> implements $CharacterChoiceCopyWith<$Res> {
  factory _$CharacterChoiceCopyWith(_CharacterChoice value, $Res Function(_CharacterChoice) _then) = __$CharacterChoiceCopyWithImpl;
@override @useResult
$Res call({
 String origin, String key, List<String> values
});




}
/// @nodoc
class __$CharacterChoiceCopyWithImpl<$Res>
    implements _$CharacterChoiceCopyWith<$Res> {
  __$CharacterChoiceCopyWithImpl(this._self, this._then);

  final _CharacterChoice _self;
  final $Res Function(_CharacterChoice) _then;

/// Create a copy of CharacterChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,Object? key = null,Object? values = null,}) {
  return _then(_CharacterChoice(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$CharacterSpellEntry {

 String get spellRef; String get classRef; bool get prepared; bool get alwaysPrepared; bool get inSpellbook;
/// Create a copy of CharacterSpellEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharacterSpellEntryCopyWith<CharacterSpellEntry> get copyWith => _$CharacterSpellEntryCopyWithImpl<CharacterSpellEntry>(this as CharacterSpellEntry, _$identity);

  /// Serializes this CharacterSpellEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CharacterSpellEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CharacterSpellEntry&&(identical(other.spellRef, _this.spellRef) || other.spellRef == _this.spellRef)&&(identical(other.classRef, _this.classRef) || other.classRef == _this.classRef)&&(identical(other.prepared, _this.prepared) || other.prepared == _this.prepared)&&(identical(other.alwaysPrepared, _this.alwaysPrepared) || other.alwaysPrepared == _this.alwaysPrepared)&&(identical(other.inSpellbook, _this.inSpellbook) || other.inSpellbook == _this.inSpellbook));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CharacterSpellEntry;
  return Object.hash(runtimeType,_this.spellRef,_this.classRef,_this.prepared,_this.alwaysPrepared,_this.inSpellbook);
}

@override
String toString() {
  final _this = this as CharacterSpellEntry;
  return 'CharacterSpellEntry(spellRef: ${_this.spellRef}, classRef: ${_this.classRef}, prepared: ${_this.prepared}, alwaysPrepared: ${_this.alwaysPrepared}, inSpellbook: ${_this.inSpellbook})';
}


}

/// @nodoc
abstract mixin class $CharacterSpellEntryCopyWith<$Res>  {
  factory $CharacterSpellEntryCopyWith(CharacterSpellEntry value, $Res Function(CharacterSpellEntry) _then) = _$CharacterSpellEntryCopyWithImpl;
@useResult
$Res call({
 String spellRef, String classRef, bool prepared, bool alwaysPrepared, bool inSpellbook
});




}
/// @nodoc
class _$CharacterSpellEntryCopyWithImpl<$Res>
    implements $CharacterSpellEntryCopyWith<$Res> {
  _$CharacterSpellEntryCopyWithImpl(this._self, this._then);

  final CharacterSpellEntry _self;
  final $Res Function(CharacterSpellEntry) _then;

/// Create a copy of CharacterSpellEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spellRef = null,Object? classRef = null,Object? prepared = null,Object? alwaysPrepared = null,Object? inSpellbook = null,}) {
  return _then(CharacterSpellEntry(
spellRef: null == spellRef ? _self.spellRef : spellRef // ignore: cast_nullable_to_non_nullable
as String,classRef: null == classRef ? _self.classRef : classRef // ignore: cast_nullable_to_non_nullable
as String,prepared: null == prepared ? _self.prepared : prepared // ignore: cast_nullable_to_non_nullable
as bool,alwaysPrepared: null == alwaysPrepared ? _self.alwaysPrepared : alwaysPrepared // ignore: cast_nullable_to_non_nullable
as bool,inSpellbook: null == inSpellbook ? _self.inSpellbook : inSpellbook // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CharacterSpellEntry].
extension CharacterSpellEntryPatterns on CharacterSpellEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CharacterSpellEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CharacterSpellEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CharacterSpellEntry value)  $default,){
final _that = this;
switch (_that) {
case _CharacterSpellEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CharacterSpellEntry value)?  $default,){
final _that = this;
switch (_that) {
case _CharacterSpellEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String spellRef,  String classRef,  bool prepared,  bool alwaysPrepared,  bool inSpellbook)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CharacterSpellEntry() when $default != null:
return $default(_that.spellRef,_that.classRef,_that.prepared,_that.alwaysPrepared,_that.inSpellbook);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String spellRef,  String classRef,  bool prepared,  bool alwaysPrepared,  bool inSpellbook)  $default,) {final _that = this;
switch (_that) {
case _CharacterSpellEntry():
return $default(_that.spellRef,_that.classRef,_that.prepared,_that.alwaysPrepared,_that.inSpellbook);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String spellRef,  String classRef,  bool prepared,  bool alwaysPrepared,  bool inSpellbook)?  $default,) {final _that = this;
switch (_that) {
case _CharacterSpellEntry() when $default != null:
return $default(_that.spellRef,_that.classRef,_that.prepared,_that.alwaysPrepared,_that.inSpellbook);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CharacterSpellEntry implements CharacterSpellEntry {
  const _CharacterSpellEntry({required this.spellRef, required this.classRef, this.prepared = false, this.alwaysPrepared = false, this.inSpellbook = false});
  factory _CharacterSpellEntry.fromJson(Map<String, dynamic> json) => _$CharacterSpellEntryFromJson(json);

@override final  String spellRef;
@override final  String classRef;
@override@JsonKey() final  bool prepared;
@override@JsonKey() final  bool alwaysPrepared;
@override@JsonKey() final  bool inSpellbook;

/// Create a copy of CharacterSpellEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterSpellEntryCopyWith<_CharacterSpellEntry> get copyWith => __$CharacterSpellEntryCopyWithImpl<_CharacterSpellEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CharacterSpellEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterSpellEntry&&(identical(other.spellRef, spellRef) || other.spellRef == spellRef)&&(identical(other.classRef, classRef) || other.classRef == classRef)&&(identical(other.prepared, prepared) || other.prepared == prepared)&&(identical(other.alwaysPrepared, alwaysPrepared) || other.alwaysPrepared == alwaysPrepared)&&(identical(other.inSpellbook, inSpellbook) || other.inSpellbook == inSpellbook));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,spellRef,classRef,prepared,alwaysPrepared,inSpellbook);
}

@override
String toString() {
    return 'CharacterSpellEntry(spellRef: $spellRef, classRef: $classRef, prepared: $prepared, alwaysPrepared: $alwaysPrepared, inSpellbook: $inSpellbook)';
}


}

/// @nodoc
abstract mixin class _$CharacterSpellEntryCopyWith<$Res> implements $CharacterSpellEntryCopyWith<$Res> {
  factory _$CharacterSpellEntryCopyWith(_CharacterSpellEntry value, $Res Function(_CharacterSpellEntry) _then) = __$CharacterSpellEntryCopyWithImpl;
@override @useResult
$Res call({
 String spellRef, String classRef, bool prepared, bool alwaysPrepared, bool inSpellbook
});




}
/// @nodoc
class __$CharacterSpellEntryCopyWithImpl<$Res>
    implements _$CharacterSpellEntryCopyWith<$Res> {
  __$CharacterSpellEntryCopyWithImpl(this._self, this._then);

  final _CharacterSpellEntry _self;
  final $Res Function(_CharacterSpellEntry) _then;

/// Create a copy of CharacterSpellEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spellRef = null,Object? classRef = null,Object? prepared = null,Object? alwaysPrepared = null,Object? inSpellbook = null,}) {
  return _then(_CharacterSpellEntry(
spellRef: null == spellRef ? _self.spellRef : spellRef // ignore: cast_nullable_to_non_nullable
as String,classRef: null == classRef ? _self.classRef : classRef // ignore: cast_nullable_to_non_nullable
as String,prepared: null == prepared ? _self.prepared : prepared // ignore: cast_nullable_to_non_nullable
as bool,alwaysPrepared: null == alwaysPrepared ? _self.alwaysPrepared : alwaysPrepared // ignore: cast_nullable_to_non_nullable
as bool,inSpellbook: null == inSpellbook ? _self.inSpellbook : inSpellbook // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$InventoryItemEntry {

 String get id; String get itemRef; int get qty; bool get equipped; bool get attuned; String get notes;
/// Create a copy of InventoryItemEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InventoryItemEntryCopyWith<InventoryItemEntry> get copyWith => _$InventoryItemEntryCopyWithImpl<InventoryItemEntry>(this as InventoryItemEntry, _$identity);

  /// Serializes this InventoryItemEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InventoryItemEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InventoryItemEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.itemRef, _this.itemRef) || other.itemRef == _this.itemRef)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.equipped, _this.equipped) || other.equipped == _this.equipped)&&(identical(other.attuned, _this.attuned) || other.attuned == _this.attuned)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InventoryItemEntry;
  return Object.hash(runtimeType,_this.id,_this.itemRef,_this.qty,_this.equipped,_this.attuned,_this.notes);
}

@override
String toString() {
  final _this = this as InventoryItemEntry;
  return 'InventoryItemEntry(id: ${_this.id}, itemRef: ${_this.itemRef}, qty: ${_this.qty}, equipped: ${_this.equipped}, attuned: ${_this.attuned}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $InventoryItemEntryCopyWith<$Res>  {
  factory $InventoryItemEntryCopyWith(InventoryItemEntry value, $Res Function(InventoryItemEntry) _then) = _$InventoryItemEntryCopyWithImpl;
@useResult
$Res call({
 String id, String itemRef, int qty, bool equipped, bool attuned, String notes
});




}
/// @nodoc
class _$InventoryItemEntryCopyWithImpl<$Res>
    implements $InventoryItemEntryCopyWith<$Res> {
  _$InventoryItemEntryCopyWithImpl(this._self, this._then);

  final InventoryItemEntry _self;
  final $Res Function(InventoryItemEntry) _then;

/// Create a copy of InventoryItemEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? itemRef = null,Object? qty = null,Object? equipped = null,Object? attuned = null,Object? notes = null,}) {
  return _then(InventoryItemEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemRef: null == itemRef ? _self.itemRef : itemRef // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,equipped: null == equipped ? _self.equipped : equipped // ignore: cast_nullable_to_non_nullable
as bool,attuned: null == attuned ? _self.attuned : attuned // ignore: cast_nullable_to_non_nullable
as bool,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [InventoryItemEntry].
extension InventoryItemEntryPatterns on InventoryItemEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InventoryItemEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InventoryItemEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InventoryItemEntry value)  $default,){
final _that = this;
switch (_that) {
case _InventoryItemEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InventoryItemEntry value)?  $default,){
final _that = this;
switch (_that) {
case _InventoryItemEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String itemRef,  int qty,  bool equipped,  bool attuned,  String notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InventoryItemEntry() when $default != null:
return $default(_that.id,_that.itemRef,_that.qty,_that.equipped,_that.attuned,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String itemRef,  int qty,  bool equipped,  bool attuned,  String notes)  $default,) {final _that = this;
switch (_that) {
case _InventoryItemEntry():
return $default(_that.id,_that.itemRef,_that.qty,_that.equipped,_that.attuned,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String itemRef,  int qty,  bool equipped,  bool attuned,  String notes)?  $default,) {final _that = this;
switch (_that) {
case _InventoryItemEntry() when $default != null:
return $default(_that.id,_that.itemRef,_that.qty,_that.equipped,_that.attuned,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InventoryItemEntry implements InventoryItemEntry {
  const _InventoryItemEntry({required this.id, required this.itemRef, this.qty = 1, this.equipped = false, this.attuned = false, this.notes = ''});
  factory _InventoryItemEntry.fromJson(Map<String, dynamic> json) => _$InventoryItemEntryFromJson(json);

@override final  String id;
@override final  String itemRef;
@override@JsonKey() final  int qty;
@override@JsonKey() final  bool equipped;
@override@JsonKey() final  bool attuned;
@override@JsonKey() final  String notes;

/// Create a copy of InventoryItemEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InventoryItemEntryCopyWith<_InventoryItemEntry> get copyWith => __$InventoryItemEntryCopyWithImpl<_InventoryItemEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InventoryItemEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InventoryItemEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.itemRef, itemRef) || other.itemRef == itemRef)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.equipped, equipped) || other.equipped == equipped)&&(identical(other.attuned, attuned) || other.attuned == attuned)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,itemRef,qty,equipped,attuned,notes);
}

@override
String toString() {
    return 'InventoryItemEntry(id: $id, itemRef: $itemRef, qty: $qty, equipped: $equipped, attuned: $attuned, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$InventoryItemEntryCopyWith<$Res> implements $InventoryItemEntryCopyWith<$Res> {
  factory _$InventoryItemEntryCopyWith(_InventoryItemEntry value, $Res Function(_InventoryItemEntry) _then) = __$InventoryItemEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String itemRef, int qty, bool equipped, bool attuned, String notes
});




}
/// @nodoc
class __$InventoryItemEntryCopyWithImpl<$Res>
    implements _$InventoryItemEntryCopyWith<$Res> {
  __$InventoryItemEntryCopyWithImpl(this._self, this._then);

  final _InventoryItemEntry _self;
  final $Res Function(_InventoryItemEntry) _then;

/// Create a copy of InventoryItemEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? itemRef = null,Object? qty = null,Object? equipped = null,Object? attuned = null,Object? notes = null,}) {
  return _then(_InventoryItemEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemRef: null == itemRef ? _self.itemRef : itemRef // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,equipped: null == equipped ? _self.equipped : equipped // ignore: cast_nullable_to_non_nullable
as bool,attuned: null == attuned ? _self.attuned : attuned // ignore: cast_nullable_to_non_nullable
as bool,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CharacterState {

 int get hpCurrent; int get hpTemp; Map<String, int> get hitDiceSpent; Map<int, int> get slotsSpent; int get pactSlotsSpent; Map<String, int> get resourcesSpent; int get deathSaveSuccesses; int get deathSaveFailures; List<Condition> get conditions; int get exhaustion; bool get inspiration;
/// Create a copy of CharacterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharacterStateCopyWith<CharacterState> get copyWith => _$CharacterStateCopyWithImpl<CharacterState>(this as CharacterState, _$identity);

  /// Serializes this CharacterState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CharacterState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CharacterState&&(identical(other.hpCurrent, _this.hpCurrent) || other.hpCurrent == _this.hpCurrent)&&(identical(other.hpTemp, _this.hpTemp) || other.hpTemp == _this.hpTemp)&&const DeepCollectionEquality().equals(other.hitDiceSpent, _this.hitDiceSpent)&&const DeepCollectionEquality().equals(other.slotsSpent, _this.slotsSpent)&&(identical(other.pactSlotsSpent, _this.pactSlotsSpent) || other.pactSlotsSpent == _this.pactSlotsSpent)&&const DeepCollectionEquality().equals(other.resourcesSpent, _this.resourcesSpent)&&(identical(other.deathSaveSuccesses, _this.deathSaveSuccesses) || other.deathSaveSuccesses == _this.deathSaveSuccesses)&&(identical(other.deathSaveFailures, _this.deathSaveFailures) || other.deathSaveFailures == _this.deathSaveFailures)&&const DeepCollectionEquality().equals(other.conditions, _this.conditions)&&(identical(other.exhaustion, _this.exhaustion) || other.exhaustion == _this.exhaustion)&&(identical(other.inspiration, _this.inspiration) || other.inspiration == _this.inspiration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CharacterState;
  return Object.hash(runtimeType,_this.hpCurrent,_this.hpTemp,const DeepCollectionEquality().hash(_this.hitDiceSpent),const DeepCollectionEquality().hash(_this.slotsSpent),_this.pactSlotsSpent,const DeepCollectionEquality().hash(_this.resourcesSpent),_this.deathSaveSuccesses,_this.deathSaveFailures,const DeepCollectionEquality().hash(_this.conditions),_this.exhaustion,_this.inspiration);
}

@override
String toString() {
  final _this = this as CharacterState;
  return 'CharacterState(hpCurrent: ${_this.hpCurrent}, hpTemp: ${_this.hpTemp}, hitDiceSpent: ${_this.hitDiceSpent}, slotsSpent: ${_this.slotsSpent}, pactSlotsSpent: ${_this.pactSlotsSpent}, resourcesSpent: ${_this.resourcesSpent}, deathSaveSuccesses: ${_this.deathSaveSuccesses}, deathSaveFailures: ${_this.deathSaveFailures}, conditions: ${_this.conditions}, exhaustion: ${_this.exhaustion}, inspiration: ${_this.inspiration})';
}


}

/// @nodoc
abstract mixin class $CharacterStateCopyWith<$Res>  {
  factory $CharacterStateCopyWith(CharacterState value, $Res Function(CharacterState) _then) = _$CharacterStateCopyWithImpl;
@useResult
$Res call({
 int hpCurrent, int hpTemp, Map<String, int> hitDiceSpent, Map<int, int> slotsSpent, int pactSlotsSpent, Map<String, int> resourcesSpent, int deathSaveSuccesses, int deathSaveFailures, List<Condition> conditions, int exhaustion, bool inspiration
});




}
/// @nodoc
class _$CharacterStateCopyWithImpl<$Res>
    implements $CharacterStateCopyWith<$Res> {
  _$CharacterStateCopyWithImpl(this._self, this._then);

  final CharacterState _self;
  final $Res Function(CharacterState) _then;

/// Create a copy of CharacterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hpCurrent = null,Object? hpTemp = null,Object? hitDiceSpent = null,Object? slotsSpent = null,Object? pactSlotsSpent = null,Object? resourcesSpent = null,Object? deathSaveSuccesses = null,Object? deathSaveFailures = null,Object? conditions = null,Object? exhaustion = null,Object? inspiration = null,}) {
  return _then(CharacterState(
hpCurrent: null == hpCurrent ? _self.hpCurrent : hpCurrent // ignore: cast_nullable_to_non_nullable
as int,hpTemp: null == hpTemp ? _self.hpTemp : hpTemp // ignore: cast_nullable_to_non_nullable
as int,hitDiceSpent: null == hitDiceSpent ? _self.hitDiceSpent : hitDiceSpent // ignore: cast_nullable_to_non_nullable
as Map<String, int>,slotsSpent: null == slotsSpent ? _self.slotsSpent : slotsSpent // ignore: cast_nullable_to_non_nullable
as Map<int, int>,pactSlotsSpent: null == pactSlotsSpent ? _self.pactSlotsSpent : pactSlotsSpent // ignore: cast_nullable_to_non_nullable
as int,resourcesSpent: null == resourcesSpent ? _self.resourcesSpent : resourcesSpent // ignore: cast_nullable_to_non_nullable
as Map<String, int>,deathSaveSuccesses: null == deathSaveSuccesses ? _self.deathSaveSuccesses : deathSaveSuccesses // ignore: cast_nullable_to_non_nullable
as int,deathSaveFailures: null == deathSaveFailures ? _self.deathSaveFailures : deathSaveFailures // ignore: cast_nullable_to_non_nullable
as int,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<Condition>,exhaustion: null == exhaustion ? _self.exhaustion : exhaustion // ignore: cast_nullable_to_non_nullable
as int,inspiration: null == inspiration ? _self.inspiration : inspiration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CharacterState].
extension CharacterStatePatterns on CharacterState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CharacterState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CharacterState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CharacterState value)  $default,){
final _that = this;
switch (_that) {
case _CharacterState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CharacterState value)?  $default,){
final _that = this;
switch (_that) {
case _CharacterState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int hpCurrent,  int hpTemp,  Map<String, int> hitDiceSpent,  Map<int, int> slotsSpent,  int pactSlotsSpent,  Map<String, int> resourcesSpent,  int deathSaveSuccesses,  int deathSaveFailures,  List<Condition> conditions,  int exhaustion,  bool inspiration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CharacterState() when $default != null:
return $default(_that.hpCurrent,_that.hpTemp,_that.hitDiceSpent,_that.slotsSpent,_that.pactSlotsSpent,_that.resourcesSpent,_that.deathSaveSuccesses,_that.deathSaveFailures,_that.conditions,_that.exhaustion,_that.inspiration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int hpCurrent,  int hpTemp,  Map<String, int> hitDiceSpent,  Map<int, int> slotsSpent,  int pactSlotsSpent,  Map<String, int> resourcesSpent,  int deathSaveSuccesses,  int deathSaveFailures,  List<Condition> conditions,  int exhaustion,  bool inspiration)  $default,) {final _that = this;
switch (_that) {
case _CharacterState():
return $default(_that.hpCurrent,_that.hpTemp,_that.hitDiceSpent,_that.slotsSpent,_that.pactSlotsSpent,_that.resourcesSpent,_that.deathSaveSuccesses,_that.deathSaveFailures,_that.conditions,_that.exhaustion,_that.inspiration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int hpCurrent,  int hpTemp,  Map<String, int> hitDiceSpent,  Map<int, int> slotsSpent,  int pactSlotsSpent,  Map<String, int> resourcesSpent,  int deathSaveSuccesses,  int deathSaveFailures,  List<Condition> conditions,  int exhaustion,  bool inspiration)?  $default,) {final _that = this;
switch (_that) {
case _CharacterState() when $default != null:
return $default(_that.hpCurrent,_that.hpTemp,_that.hitDiceSpent,_that.slotsSpent,_that.pactSlotsSpent,_that.resourcesSpent,_that.deathSaveSuccesses,_that.deathSaveFailures,_that.conditions,_that.exhaustion,_that.inspiration);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CharacterState implements CharacterState {
  const _CharacterState({required this.hpCurrent, this.hpTemp = 0,  Map<String, int> hitDiceSpent = const <String, int>{},  Map<int, int> slotsSpent = const <int, int>{}, this.pactSlotsSpent = 0,  Map<String, int> resourcesSpent = const <String, int>{}, this.deathSaveSuccesses = 0, this.deathSaveFailures = 0,  List<Condition> conditions = const <Condition>[], this.exhaustion = 0, this.inspiration = false}): _hitDiceSpent = hitDiceSpent,_slotsSpent = slotsSpent,_resourcesSpent = resourcesSpent,_conditions = conditions;
  factory _CharacterState.fromJson(Map<String, dynamic> json) => _$CharacterStateFromJson(json);

@override final  int hpCurrent;
@override@JsonKey() final  int hpTemp;
 final  Map<String, int> _hitDiceSpent;
@override@JsonKey() Map<String, int> get hitDiceSpent {
  if (_hitDiceSpent is EqualUnmodifiableMapView) return _hitDiceSpent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_hitDiceSpent);
}

 final  Map<int, int> _slotsSpent;
@override@JsonKey() Map<int, int> get slotsSpent {
  if (_slotsSpent is EqualUnmodifiableMapView) return _slotsSpent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_slotsSpent);
}

@override@JsonKey() final  int pactSlotsSpent;
 final  Map<String, int> _resourcesSpent;
@override@JsonKey() Map<String, int> get resourcesSpent {
  if (_resourcesSpent is EqualUnmodifiableMapView) return _resourcesSpent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_resourcesSpent);
}

@override@JsonKey() final  int deathSaveSuccesses;
@override@JsonKey() final  int deathSaveFailures;
 final  List<Condition> _conditions;
@override@JsonKey() List<Condition> get conditions {
  if (_conditions is EqualUnmodifiableListView) return _conditions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conditions);
}

@override@JsonKey() final  int exhaustion;
@override@JsonKey() final  bool inspiration;

/// Create a copy of CharacterState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterStateCopyWith<_CharacterState> get copyWith => __$CharacterStateCopyWithImpl<_CharacterState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CharacterStateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterState&&(identical(other.hpCurrent, hpCurrent) || other.hpCurrent == hpCurrent)&&(identical(other.hpTemp, hpTemp) || other.hpTemp == hpTemp)&&const DeepCollectionEquality().equals(other.hitDiceSpent, _hitDiceSpent)&&const DeepCollectionEquality().equals(other.slotsSpent, _slotsSpent)&&(identical(other.pactSlotsSpent, pactSlotsSpent) || other.pactSlotsSpent == pactSlotsSpent)&&const DeepCollectionEquality().equals(other.resourcesSpent, _resourcesSpent)&&(identical(other.deathSaveSuccesses, deathSaveSuccesses) || other.deathSaveSuccesses == deathSaveSuccesses)&&(identical(other.deathSaveFailures, deathSaveFailures) || other.deathSaveFailures == deathSaveFailures)&&const DeepCollectionEquality().equals(other.conditions, _conditions)&&(identical(other.exhaustion, exhaustion) || other.exhaustion == exhaustion)&&(identical(other.inspiration, inspiration) || other.inspiration == inspiration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hpCurrent,hpTemp,const DeepCollectionEquality().hash(_hitDiceSpent),const DeepCollectionEquality().hash(_slotsSpent),pactSlotsSpent,const DeepCollectionEquality().hash(_resourcesSpent),deathSaveSuccesses,deathSaveFailures,const DeepCollectionEquality().hash(_conditions),exhaustion,inspiration);
}

@override
String toString() {
    return 'CharacterState(hpCurrent: $hpCurrent, hpTemp: $hpTemp, hitDiceSpent: $hitDiceSpent, slotsSpent: $slotsSpent, pactSlotsSpent: $pactSlotsSpent, resourcesSpent: $resourcesSpent, deathSaveSuccesses: $deathSaveSuccesses, deathSaveFailures: $deathSaveFailures, conditions: $conditions, exhaustion: $exhaustion, inspiration: $inspiration)';
}


}

/// @nodoc
abstract mixin class _$CharacterStateCopyWith<$Res> implements $CharacterStateCopyWith<$Res> {
  factory _$CharacterStateCopyWith(_CharacterState value, $Res Function(_CharacterState) _then) = __$CharacterStateCopyWithImpl;
@override @useResult
$Res call({
 int hpCurrent, int hpTemp, Map<String, int> hitDiceSpent, Map<int, int> slotsSpent, int pactSlotsSpent, Map<String, int> resourcesSpent, int deathSaveSuccesses, int deathSaveFailures, List<Condition> conditions, int exhaustion, bool inspiration
});




}
/// @nodoc
class __$CharacterStateCopyWithImpl<$Res>
    implements _$CharacterStateCopyWith<$Res> {
  __$CharacterStateCopyWithImpl(this._self, this._then);

  final _CharacterState _self;
  final $Res Function(_CharacterState) _then;

/// Create a copy of CharacterState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hpCurrent = null,Object? hpTemp = null,Object? hitDiceSpent = null,Object? slotsSpent = null,Object? pactSlotsSpent = null,Object? resourcesSpent = null,Object? deathSaveSuccesses = null,Object? deathSaveFailures = null,Object? conditions = null,Object? exhaustion = null,Object? inspiration = null,}) {
  return _then(_CharacterState(
hpCurrent: null == hpCurrent ? _self.hpCurrent : hpCurrent // ignore: cast_nullable_to_non_nullable
as int,hpTemp: null == hpTemp ? _self.hpTemp : hpTemp // ignore: cast_nullable_to_non_nullable
as int,hitDiceSpent: null == hitDiceSpent ? _self._hitDiceSpent : hitDiceSpent // ignore: cast_nullable_to_non_nullable
as Map<String, int>,slotsSpent: null == slotsSpent ? _self._slotsSpent : slotsSpent // ignore: cast_nullable_to_non_nullable
as Map<int, int>,pactSlotsSpent: null == pactSlotsSpent ? _self.pactSlotsSpent : pactSlotsSpent // ignore: cast_nullable_to_non_nullable
as int,resourcesSpent: null == resourcesSpent ? _self._resourcesSpent : resourcesSpent // ignore: cast_nullable_to_non_nullable
as Map<String, int>,deathSaveSuccesses: null == deathSaveSuccesses ? _self.deathSaveSuccesses : deathSaveSuccesses // ignore: cast_nullable_to_non_nullable
as int,deathSaveFailures: null == deathSaveFailures ? _self.deathSaveFailures : deathSaveFailures // ignore: cast_nullable_to_non_nullable
as int,conditions: null == conditions ? _self._conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<Condition>,exhaustion: null == exhaustion ? _self.exhaustion : exhaustion // ignore: cast_nullable_to_non_nullable
as int,inspiration: null == inspiration ? _self.inspiration : inspiration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CharacterDetails {

 Alignment? get alignment; String get age; String get height; String get weight; String get eyes; String get skin; String get hair; String get personalityTraits; String get ideals; String get bonds; String get flaws; String get backstory; String? get portraitBase64;
/// Create a copy of CharacterDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharacterDetailsCopyWith<CharacterDetails> get copyWith => _$CharacterDetailsCopyWithImpl<CharacterDetails>(this as CharacterDetails, _$identity);

  /// Serializes this CharacterDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CharacterDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CharacterDetails&&(identical(other.alignment, _this.alignment) || other.alignment == _this.alignment)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.eyes, _this.eyes) || other.eyes == _this.eyes)&&(identical(other.skin, _this.skin) || other.skin == _this.skin)&&(identical(other.hair, _this.hair) || other.hair == _this.hair)&&(identical(other.personalityTraits, _this.personalityTraits) || other.personalityTraits == _this.personalityTraits)&&(identical(other.ideals, _this.ideals) || other.ideals == _this.ideals)&&(identical(other.bonds, _this.bonds) || other.bonds == _this.bonds)&&(identical(other.flaws, _this.flaws) || other.flaws == _this.flaws)&&(identical(other.backstory, _this.backstory) || other.backstory == _this.backstory)&&(identical(other.portraitBase64, _this.portraitBase64) || other.portraitBase64 == _this.portraitBase64));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CharacterDetails;
  return Object.hash(runtimeType,_this.alignment,_this.age,_this.height,_this.weight,_this.eyes,_this.skin,_this.hair,_this.personalityTraits,_this.ideals,_this.bonds,_this.flaws,_this.backstory,_this.portraitBase64);
}

@override
String toString() {
  final _this = this as CharacterDetails;
  return 'CharacterDetails(alignment: ${_this.alignment}, age: ${_this.age}, height: ${_this.height}, weight: ${_this.weight}, eyes: ${_this.eyes}, skin: ${_this.skin}, hair: ${_this.hair}, personalityTraits: ${_this.personalityTraits}, ideals: ${_this.ideals}, bonds: ${_this.bonds}, flaws: ${_this.flaws}, backstory: ${_this.backstory}, portraitBase64: ${_this.portraitBase64})';
}


}

/// @nodoc
abstract mixin class $CharacterDetailsCopyWith<$Res>  {
  factory $CharacterDetailsCopyWith(CharacterDetails value, $Res Function(CharacterDetails) _then) = _$CharacterDetailsCopyWithImpl;
@useResult
$Res call({
 Alignment? alignment, String age, String height, String weight, String eyes, String skin, String hair, String personalityTraits, String ideals, String bonds, String flaws, String backstory, String? portraitBase64
});




}
/// @nodoc
class _$CharacterDetailsCopyWithImpl<$Res>
    implements $CharacterDetailsCopyWith<$Res> {
  _$CharacterDetailsCopyWithImpl(this._self, this._then);

  final CharacterDetails _self;
  final $Res Function(CharacterDetails) _then;

/// Create a copy of CharacterDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alignment = freezed,Object? age = null,Object? height = null,Object? weight = null,Object? eyes = null,Object? skin = null,Object? hair = null,Object? personalityTraits = null,Object? ideals = null,Object? bonds = null,Object? flaws = null,Object? backstory = null,Object? portraitBase64 = freezed,}) {
  return _then(CharacterDetails(
alignment: freezed == alignment ? _self.alignment : alignment // ignore: cast_nullable_to_non_nullable
as Alignment?,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String,eyes: null == eyes ? _self.eyes : eyes // ignore: cast_nullable_to_non_nullable
as String,skin: null == skin ? _self.skin : skin // ignore: cast_nullable_to_non_nullable
as String,hair: null == hair ? _self.hair : hair // ignore: cast_nullable_to_non_nullable
as String,personalityTraits: null == personalityTraits ? _self.personalityTraits : personalityTraits // ignore: cast_nullable_to_non_nullable
as String,ideals: null == ideals ? _self.ideals : ideals // ignore: cast_nullable_to_non_nullable
as String,bonds: null == bonds ? _self.bonds : bonds // ignore: cast_nullable_to_non_nullable
as String,flaws: null == flaws ? _self.flaws : flaws // ignore: cast_nullable_to_non_nullable
as String,backstory: null == backstory ? _self.backstory : backstory // ignore: cast_nullable_to_non_nullable
as String,portraitBase64: freezed == portraitBase64 ? _self.portraitBase64 : portraitBase64 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CharacterDetails].
extension CharacterDetailsPatterns on CharacterDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CharacterDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CharacterDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CharacterDetails value)  $default,){
final _that = this;
switch (_that) {
case _CharacterDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CharacterDetails value)?  $default,){
final _that = this;
switch (_that) {
case _CharacterDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Alignment? alignment,  String age,  String height,  String weight,  String eyes,  String skin,  String hair,  String personalityTraits,  String ideals,  String bonds,  String flaws,  String backstory,  String? portraitBase64)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CharacterDetails() when $default != null:
return $default(_that.alignment,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.personalityTraits,_that.ideals,_that.bonds,_that.flaws,_that.backstory,_that.portraitBase64);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Alignment? alignment,  String age,  String height,  String weight,  String eyes,  String skin,  String hair,  String personalityTraits,  String ideals,  String bonds,  String flaws,  String backstory,  String? portraitBase64)  $default,) {final _that = this;
switch (_that) {
case _CharacterDetails():
return $default(_that.alignment,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.personalityTraits,_that.ideals,_that.bonds,_that.flaws,_that.backstory,_that.portraitBase64);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Alignment? alignment,  String age,  String height,  String weight,  String eyes,  String skin,  String hair,  String personalityTraits,  String ideals,  String bonds,  String flaws,  String backstory,  String? portraitBase64)?  $default,) {final _that = this;
switch (_that) {
case _CharacterDetails() when $default != null:
return $default(_that.alignment,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.personalityTraits,_that.ideals,_that.bonds,_that.flaws,_that.backstory,_that.portraitBase64);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CharacterDetails implements CharacterDetails {
  const _CharacterDetails({this.alignment, this.age = '', this.height = '', this.weight = '', this.eyes = '', this.skin = '', this.hair = '', this.personalityTraits = '', this.ideals = '', this.bonds = '', this.flaws = '', this.backstory = '', this.portraitBase64});
  factory _CharacterDetails.fromJson(Map<String, dynamic> json) => _$CharacterDetailsFromJson(json);

@override final  Alignment? alignment;
@override@JsonKey() final  String age;
@override@JsonKey() final  String height;
@override@JsonKey() final  String weight;
@override@JsonKey() final  String eyes;
@override@JsonKey() final  String skin;
@override@JsonKey() final  String hair;
@override@JsonKey() final  String personalityTraits;
@override@JsonKey() final  String ideals;
@override@JsonKey() final  String bonds;
@override@JsonKey() final  String flaws;
@override@JsonKey() final  String backstory;
@override final  String? portraitBase64;

/// Create a copy of CharacterDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterDetailsCopyWith<_CharacterDetails> get copyWith => __$CharacterDetailsCopyWithImpl<_CharacterDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CharacterDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterDetails&&(identical(other.alignment, alignment) || other.alignment == alignment)&&(identical(other.age, age) || other.age == age)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.eyes, eyes) || other.eyes == eyes)&&(identical(other.skin, skin) || other.skin == skin)&&(identical(other.hair, hair) || other.hair == hair)&&(identical(other.personalityTraits, personalityTraits) || other.personalityTraits == personalityTraits)&&(identical(other.ideals, ideals) || other.ideals == ideals)&&(identical(other.bonds, bonds) || other.bonds == bonds)&&(identical(other.flaws, flaws) || other.flaws == flaws)&&(identical(other.backstory, backstory) || other.backstory == backstory)&&(identical(other.portraitBase64, portraitBase64) || other.portraitBase64 == portraitBase64));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,alignment,age,height,weight,eyes,skin,hair,personalityTraits,ideals,bonds,flaws,backstory,portraitBase64);
}

@override
String toString() {
    return 'CharacterDetails(alignment: $alignment, age: $age, height: $height, weight: $weight, eyes: $eyes, skin: $skin, hair: $hair, personalityTraits: $personalityTraits, ideals: $ideals, bonds: $bonds, flaws: $flaws, backstory: $backstory, portraitBase64: $portraitBase64)';
}


}

/// @nodoc
abstract mixin class _$CharacterDetailsCopyWith<$Res> implements $CharacterDetailsCopyWith<$Res> {
  factory _$CharacterDetailsCopyWith(_CharacterDetails value, $Res Function(_CharacterDetails) _then) = __$CharacterDetailsCopyWithImpl;
@override @useResult
$Res call({
 Alignment? alignment, String age, String height, String weight, String eyes, String skin, String hair, String personalityTraits, String ideals, String bonds, String flaws, String backstory, String? portraitBase64
});




}
/// @nodoc
class __$CharacterDetailsCopyWithImpl<$Res>
    implements _$CharacterDetailsCopyWith<$Res> {
  __$CharacterDetailsCopyWithImpl(this._self, this._then);

  final _CharacterDetails _self;
  final $Res Function(_CharacterDetails) _then;

/// Create a copy of CharacterDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alignment = freezed,Object? age = null,Object? height = null,Object? weight = null,Object? eyes = null,Object? skin = null,Object? hair = null,Object? personalityTraits = null,Object? ideals = null,Object? bonds = null,Object? flaws = null,Object? backstory = null,Object? portraitBase64 = freezed,}) {
  return _then(_CharacterDetails(
alignment: freezed == alignment ? _self.alignment : alignment // ignore: cast_nullable_to_non_nullable
as Alignment?,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String,eyes: null == eyes ? _self.eyes : eyes // ignore: cast_nullable_to_non_nullable
as String,skin: null == skin ? _self.skin : skin // ignore: cast_nullable_to_non_nullable
as String,hair: null == hair ? _self.hair : hair // ignore: cast_nullable_to_non_nullable
as String,personalityTraits: null == personalityTraits ? _self.personalityTraits : personalityTraits // ignore: cast_nullable_to_non_nullable
as String,ideals: null == ideals ? _self.ideals : ideals // ignore: cast_nullable_to_non_nullable
as String,bonds: null == bonds ? _self.bonds : bonds // ignore: cast_nullable_to_non_nullable
as String,flaws: null == flaws ? _self.flaws : flaws // ignore: cast_nullable_to_non_nullable
as String,backstory: null == backstory ? _self.backstory : backstory // ignore: cast_nullable_to_non_nullable
as String,portraitBase64: freezed == portraitBase64 ? _self.portraitBase64 : portraitBase64 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CharacterDocument {

 String get id; int get schemaVersion; String get name; String get rules; bool get freeMode; String get raceRef; String? get subraceRef; String? get backgroundRef; AbilityGenerationMethod get abilityMethod; Map<Ability, int> get baseAbilities; List<ClassLevelEntry> get levels; Map<String, String> get subclasses; List<CharacterChoice> get choices; List<CharacterSpellEntry> get spells; List<InventoryItemEntry> get inventory; Currency get currency; CharacterState get state; ProgressionMode get progressionMode; int get xp; CharacterDetails get details; String get notes; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharacterDocumentCopyWith<CharacterDocument> get copyWith => _$CharacterDocumentCopyWithImpl<CharacterDocument>(this as CharacterDocument, _$identity);

  /// Serializes this CharacterDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CharacterDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CharacterDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.freeMode, _this.freeMode) || other.freeMode == _this.freeMode)&&(identical(other.raceRef, _this.raceRef) || other.raceRef == _this.raceRef)&&(identical(other.subraceRef, _this.subraceRef) || other.subraceRef == _this.subraceRef)&&(identical(other.backgroundRef, _this.backgroundRef) || other.backgroundRef == _this.backgroundRef)&&(identical(other.abilityMethod, _this.abilityMethod) || other.abilityMethod == _this.abilityMethod)&&const DeepCollectionEquality().equals(other.baseAbilities, _this.baseAbilities)&&const DeepCollectionEquality().equals(other.levels, _this.levels)&&const DeepCollectionEquality().equals(other.subclasses, _this.subclasses)&&const DeepCollectionEquality().equals(other.choices, _this.choices)&&const DeepCollectionEquality().equals(other.spells, _this.spells)&&const DeepCollectionEquality().equals(other.inventory, _this.inventory)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.progressionMode, _this.progressionMode) || other.progressionMode == _this.progressionMode)&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CharacterDocument;
  return Object.hashAll([runtimeType,_this.id,_this.schemaVersion,_this.name,_this.rules,_this.freeMode,_this.raceRef,_this.subraceRef,_this.backgroundRef,_this.abilityMethod,const DeepCollectionEquality().hash(_this.baseAbilities),const DeepCollectionEquality().hash(_this.levels),const DeepCollectionEquality().hash(_this.subclasses),const DeepCollectionEquality().hash(_this.choices),const DeepCollectionEquality().hash(_this.spells),const DeepCollectionEquality().hash(_this.inventory),_this.currency,_this.state,_this.progressionMode,_this.xp,_this.details,_this.notes,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as CharacterDocument;
  return 'CharacterDocument(id: ${_this.id}, schemaVersion: ${_this.schemaVersion}, name: ${_this.name}, rules: ${_this.rules}, freeMode: ${_this.freeMode}, raceRef: ${_this.raceRef}, subraceRef: ${_this.subraceRef}, backgroundRef: ${_this.backgroundRef}, abilityMethod: ${_this.abilityMethod}, baseAbilities: ${_this.baseAbilities}, levels: ${_this.levels}, subclasses: ${_this.subclasses}, choices: ${_this.choices}, spells: ${_this.spells}, inventory: ${_this.inventory}, currency: ${_this.currency}, state: ${_this.state}, progressionMode: ${_this.progressionMode}, xp: ${_this.xp}, details: ${_this.details}, notes: ${_this.notes}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CharacterDocumentCopyWith<$Res>  {
  factory $CharacterDocumentCopyWith(CharacterDocument value, $Res Function(CharacterDocument) _then) = _$CharacterDocumentCopyWithImpl;
@useResult
$Res call({
 String id, int schemaVersion, String name, String rules, bool freeMode, String raceRef, String? subraceRef, String? backgroundRef, AbilityGenerationMethod abilityMethod, Map<Ability, int> baseAbilities, List<ClassLevelEntry> levels, Map<String, String> subclasses, List<CharacterChoice> choices, List<CharacterSpellEntry> spells, List<InventoryItemEntry> inventory, Currency currency, CharacterState state, ProgressionMode progressionMode, int xp, CharacterDetails details, String notes, DateTime createdAt, DateTime updatedAt
});


$CurrencyCopyWith<$Res> get currency;$CharacterStateCopyWith<$Res> get state;$CharacterDetailsCopyWith<$Res> get details;

}
/// @nodoc
class _$CharacterDocumentCopyWithImpl<$Res>
    implements $CharacterDocumentCopyWith<$Res> {
  _$CharacterDocumentCopyWithImpl(this._self, this._then);

  final CharacterDocument _self;
  final $Res Function(CharacterDocument) _then;

/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? schemaVersion = null,Object? name = null,Object? rules = null,Object? freeMode = null,Object? raceRef = null,Object? subraceRef = freezed,Object? backgroundRef = freezed,Object? abilityMethod = null,Object? baseAbilities = null,Object? levels = null,Object? subclasses = null,Object? choices = null,Object? spells = null,Object? inventory = null,Object? currency = null,Object? state = null,Object? progressionMode = null,Object? xp = null,Object? details = null,Object? notes = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(CharacterDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,freeMode: null == freeMode ? _self.freeMode : freeMode // ignore: cast_nullable_to_non_nullable
as bool,raceRef: null == raceRef ? _self.raceRef : raceRef // ignore: cast_nullable_to_non_nullable
as String,subraceRef: freezed == subraceRef ? _self.subraceRef : subraceRef // ignore: cast_nullable_to_non_nullable
as String?,backgroundRef: freezed == backgroundRef ? _self.backgroundRef : backgroundRef // ignore: cast_nullable_to_non_nullable
as String?,abilityMethod: null == abilityMethod ? _self.abilityMethod : abilityMethod // ignore: cast_nullable_to_non_nullable
as AbilityGenerationMethod,baseAbilities: null == baseAbilities ? _self.baseAbilities : baseAbilities // ignore: cast_nullable_to_non_nullable
as Map<Ability, int>,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<ClassLevelEntry>,subclasses: null == subclasses ? _self.subclasses : subclasses // ignore: cast_nullable_to_non_nullable
as Map<String, String>,choices: null == choices ? _self.choices : choices // ignore: cast_nullable_to_non_nullable
as List<CharacterChoice>,spells: null == spells ? _self.spells : spells // ignore: cast_nullable_to_non_nullable
as List<CharacterSpellEntry>,inventory: null == inventory ? _self.inventory : inventory // ignore: cast_nullable_to_non_nullable
as List<InventoryItemEntry>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as CharacterState,progressionMode: null == progressionMode ? _self.progressionMode : progressionMode // ignore: cast_nullable_to_non_nullable
as ProgressionMode,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as CharacterDetails,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrencyCopyWith<$Res> get currency {
  
  return $CurrencyCopyWith<$Res>(_self.currency, (value) {
    return _then(_self.copyWith(currency: value));
  });
}/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CharacterStateCopyWith<$Res> get state {
  
  return $CharacterStateCopyWith<$Res>(_self.state, (value) {
    return _then(_self.copyWith(state: value));
  });
}/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CharacterDetailsCopyWith<$Res> get details {
  
  return $CharacterDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}


/// Adds pattern-matching-related methods to [CharacterDocument].
extension CharacterDocumentPatterns on CharacterDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CharacterDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CharacterDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CharacterDocument value)  $default,){
final _that = this;
switch (_that) {
case _CharacterDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CharacterDocument value)?  $default,){
final _that = this;
switch (_that) {
case _CharacterDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int schemaVersion,  String name,  String rules,  bool freeMode,  String raceRef,  String? subraceRef,  String? backgroundRef,  AbilityGenerationMethod abilityMethod,  Map<Ability, int> baseAbilities,  List<ClassLevelEntry> levels,  Map<String, String> subclasses,  List<CharacterChoice> choices,  List<CharacterSpellEntry> spells,  List<InventoryItemEntry> inventory,  Currency currency,  CharacterState state,  ProgressionMode progressionMode,  int xp,  CharacterDetails details,  String notes,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CharacterDocument() when $default != null:
return $default(_that.id,_that.schemaVersion,_that.name,_that.rules,_that.freeMode,_that.raceRef,_that.subraceRef,_that.backgroundRef,_that.abilityMethod,_that.baseAbilities,_that.levels,_that.subclasses,_that.choices,_that.spells,_that.inventory,_that.currency,_that.state,_that.progressionMode,_that.xp,_that.details,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int schemaVersion,  String name,  String rules,  bool freeMode,  String raceRef,  String? subraceRef,  String? backgroundRef,  AbilityGenerationMethod abilityMethod,  Map<Ability, int> baseAbilities,  List<ClassLevelEntry> levels,  Map<String, String> subclasses,  List<CharacterChoice> choices,  List<CharacterSpellEntry> spells,  List<InventoryItemEntry> inventory,  Currency currency,  CharacterState state,  ProgressionMode progressionMode,  int xp,  CharacterDetails details,  String notes,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CharacterDocument():
return $default(_that.id,_that.schemaVersion,_that.name,_that.rules,_that.freeMode,_that.raceRef,_that.subraceRef,_that.backgroundRef,_that.abilityMethod,_that.baseAbilities,_that.levels,_that.subclasses,_that.choices,_that.spells,_that.inventory,_that.currency,_that.state,_that.progressionMode,_that.xp,_that.details,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int schemaVersion,  String name,  String rules,  bool freeMode,  String raceRef,  String? subraceRef,  String? backgroundRef,  AbilityGenerationMethod abilityMethod,  Map<Ability, int> baseAbilities,  List<ClassLevelEntry> levels,  Map<String, String> subclasses,  List<CharacterChoice> choices,  List<CharacterSpellEntry> spells,  List<InventoryItemEntry> inventory,  Currency currency,  CharacterState state,  ProgressionMode progressionMode,  int xp,  CharacterDetails details,  String notes,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CharacterDocument() when $default != null:
return $default(_that.id,_that.schemaVersion,_that.name,_that.rules,_that.freeMode,_that.raceRef,_that.subraceRef,_that.backgroundRef,_that.abilityMethod,_that.baseAbilities,_that.levels,_that.subclasses,_that.choices,_that.spells,_that.inventory,_that.currency,_that.state,_that.progressionMode,_that.xp,_that.details,_that.notes,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CharacterDocument implements CharacterDocument {
  const _CharacterDocument({required this.id, this.schemaVersion = 1, required this.name, this.rules = 'srd-5.1', this.freeMode = false, required this.raceRef, this.subraceRef, this.backgroundRef, this.abilityMethod = AbilityGenerationMethod.standardArray, required  Map<Ability, int> baseAbilities,  List<ClassLevelEntry> levels = const <ClassLevelEntry>[],  Map<String, String> subclasses = const <String, String>{},  List<CharacterChoice> choices = const <CharacterChoice>[],  List<CharacterSpellEntry> spells = const <CharacterSpellEntry>[],  List<InventoryItemEntry> inventory = const <InventoryItemEntry>[], this.currency = const Currency(), required this.state, this.progressionMode = ProgressionMode.xp, this.xp = 0, this.details = const CharacterDetails(), this.notes = '', required this.createdAt, required this.updatedAt}): _baseAbilities = baseAbilities,_levels = levels,_subclasses = subclasses,_choices = choices,_spells = spells,_inventory = inventory;
  factory _CharacterDocument.fromJson(Map<String, dynamic> json) => _$CharacterDocumentFromJson(json);

@override final  String id;
@override@JsonKey() final  int schemaVersion;
@override final  String name;
@override@JsonKey() final  String rules;
@override@JsonKey() final  bool freeMode;
@override final  String raceRef;
@override final  String? subraceRef;
@override final  String? backgroundRef;
@override@JsonKey() final  AbilityGenerationMethod abilityMethod;
 final  Map<Ability, int> _baseAbilities;
@override Map<Ability, int> get baseAbilities {
  if (_baseAbilities is EqualUnmodifiableMapView) return _baseAbilities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_baseAbilities);
}

 final  List<ClassLevelEntry> _levels;
@override@JsonKey() List<ClassLevelEntry> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}

 final  Map<String, String> _subclasses;
@override@JsonKey() Map<String, String> get subclasses {
  if (_subclasses is EqualUnmodifiableMapView) return _subclasses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_subclasses);
}

 final  List<CharacterChoice> _choices;
@override@JsonKey() List<CharacterChoice> get choices {
  if (_choices is EqualUnmodifiableListView) return _choices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_choices);
}

 final  List<CharacterSpellEntry> _spells;
@override@JsonKey() List<CharacterSpellEntry> get spells {
  if (_spells is EqualUnmodifiableListView) return _spells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_spells);
}

 final  List<InventoryItemEntry> _inventory;
@override@JsonKey() List<InventoryItemEntry> get inventory {
  if (_inventory is EqualUnmodifiableListView) return _inventory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_inventory);
}

@override@JsonKey() final  Currency currency;
@override final  CharacterState state;
@override@JsonKey() final  ProgressionMode progressionMode;
@override@JsonKey() final  int xp;
@override@JsonKey() final  CharacterDetails details;
@override@JsonKey() final  String notes;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterDocumentCopyWith<_CharacterDocument> get copyWith => __$CharacterDocumentCopyWithImpl<_CharacterDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CharacterDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.name, name) || other.name == name)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.freeMode, freeMode) || other.freeMode == freeMode)&&(identical(other.raceRef, raceRef) || other.raceRef == raceRef)&&(identical(other.subraceRef, subraceRef) || other.subraceRef == subraceRef)&&(identical(other.backgroundRef, backgroundRef) || other.backgroundRef == backgroundRef)&&(identical(other.abilityMethod, abilityMethod) || other.abilityMethod == abilityMethod)&&const DeepCollectionEquality().equals(other.baseAbilities, _baseAbilities)&&const DeepCollectionEquality().equals(other.levels, _levels)&&const DeepCollectionEquality().equals(other.subclasses, _subclasses)&&const DeepCollectionEquality().equals(other.choices, _choices)&&const DeepCollectionEquality().equals(other.spells, _spells)&&const DeepCollectionEquality().equals(other.inventory, _inventory)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.state, state) || other.state == state)&&(identical(other.progressionMode, progressionMode) || other.progressionMode == progressionMode)&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.details, details) || other.details == details)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,schemaVersion,name,rules,freeMode,raceRef,subraceRef,backgroundRef,abilityMethod,const DeepCollectionEquality().hash(_baseAbilities),const DeepCollectionEquality().hash(_levels),const DeepCollectionEquality().hash(_subclasses),const DeepCollectionEquality().hash(_choices),const DeepCollectionEquality().hash(_spells),const DeepCollectionEquality().hash(_inventory),currency,state,progressionMode,xp,details,notes,createdAt,updatedAt]);
}

@override
String toString() {
    return 'CharacterDocument(id: $id, schemaVersion: $schemaVersion, name: $name, rules: $rules, freeMode: $freeMode, raceRef: $raceRef, subraceRef: $subraceRef, backgroundRef: $backgroundRef, abilityMethod: $abilityMethod, baseAbilities: $baseAbilities, levels: $levels, subclasses: $subclasses, choices: $choices, spells: $spells, inventory: $inventory, currency: $currency, state: $state, progressionMode: $progressionMode, xp: $xp, details: $details, notes: $notes, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CharacterDocumentCopyWith<$Res> implements $CharacterDocumentCopyWith<$Res> {
  factory _$CharacterDocumentCopyWith(_CharacterDocument value, $Res Function(_CharacterDocument) _then) = __$CharacterDocumentCopyWithImpl;
@override @useResult
$Res call({
 String id, int schemaVersion, String name, String rules, bool freeMode, String raceRef, String? subraceRef, String? backgroundRef, AbilityGenerationMethod abilityMethod, Map<Ability, int> baseAbilities, List<ClassLevelEntry> levels, Map<String, String> subclasses, List<CharacterChoice> choices, List<CharacterSpellEntry> spells, List<InventoryItemEntry> inventory, Currency currency, CharacterState state, ProgressionMode progressionMode, int xp, CharacterDetails details, String notes, DateTime createdAt, DateTime updatedAt
});


@override $CurrencyCopyWith<$Res> get currency;@override $CharacterStateCopyWith<$Res> get state;@override $CharacterDetailsCopyWith<$Res> get details;

}
/// @nodoc
class __$CharacterDocumentCopyWithImpl<$Res>
    implements _$CharacterDocumentCopyWith<$Res> {
  __$CharacterDocumentCopyWithImpl(this._self, this._then);

  final _CharacterDocument _self;
  final $Res Function(_CharacterDocument) _then;

/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? schemaVersion = null,Object? name = null,Object? rules = null,Object? freeMode = null,Object? raceRef = null,Object? subraceRef = freezed,Object? backgroundRef = freezed,Object? abilityMethod = null,Object? baseAbilities = null,Object? levels = null,Object? subclasses = null,Object? choices = null,Object? spells = null,Object? inventory = null,Object? currency = null,Object? state = null,Object? progressionMode = null,Object? xp = null,Object? details = null,Object? notes = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_CharacterDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,freeMode: null == freeMode ? _self.freeMode : freeMode // ignore: cast_nullable_to_non_nullable
as bool,raceRef: null == raceRef ? _self.raceRef : raceRef // ignore: cast_nullable_to_non_nullable
as String,subraceRef: freezed == subraceRef ? _self.subraceRef : subraceRef // ignore: cast_nullable_to_non_nullable
as String?,backgroundRef: freezed == backgroundRef ? _self.backgroundRef : backgroundRef // ignore: cast_nullable_to_non_nullable
as String?,abilityMethod: null == abilityMethod ? _self.abilityMethod : abilityMethod // ignore: cast_nullable_to_non_nullable
as AbilityGenerationMethod,baseAbilities: null == baseAbilities ? _self._baseAbilities : baseAbilities // ignore: cast_nullable_to_non_nullable
as Map<Ability, int>,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<ClassLevelEntry>,subclasses: null == subclasses ? _self._subclasses : subclasses // ignore: cast_nullable_to_non_nullable
as Map<String, String>,choices: null == choices ? _self._choices : choices // ignore: cast_nullable_to_non_nullable
as List<CharacterChoice>,spells: null == spells ? _self._spells : spells // ignore: cast_nullable_to_non_nullable
as List<CharacterSpellEntry>,inventory: null == inventory ? _self._inventory : inventory // ignore: cast_nullable_to_non_nullable
as List<InventoryItemEntry>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as CharacterState,progressionMode: null == progressionMode ? _self.progressionMode : progressionMode // ignore: cast_nullable_to_non_nullable
as ProgressionMode,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as CharacterDetails,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrencyCopyWith<$Res> get currency {
  
  return $CurrencyCopyWith<$Res>(_self.currency, (value) {
    return _then(_self.copyWith(currency: value));
  });
}/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CharacterStateCopyWith<$Res> get state {
  
  return $CharacterStateCopyWith<$Res>(_self.state, (value) {
    return _then(_self.copyWith(state: value));
  });
}/// Create a copy of CharacterDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CharacterDetailsCopyWith<$Res> get details {
  
  return $CharacterDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}

// dart format on
