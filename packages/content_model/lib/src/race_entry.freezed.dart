// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'race_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubraceEntry {

 String get id; String get raceId; String get source; LocalizedText get name; LocalizedText get description; Map<Ability, int> get abilityBonuses; List<String> get proficiencies; List<String> get languages; int get languageChoices; int get cantripChoices; String? get cantripClassRef; List<FeatureEntry> get traits;
/// Create a copy of SubraceEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubraceEntryCopyWith<SubraceEntry> get copyWith => _$SubraceEntryCopyWithImpl<SubraceEntry>(this as SubraceEntry, _$identity);

  /// Serializes this SubraceEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubraceEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubraceEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.raceId, _this.raceId) || other.raceId == _this.raceId)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.abilityBonuses, _this.abilityBonuses)&&const DeepCollectionEquality().equals(other.proficiencies, _this.proficiencies)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&(identical(other.languageChoices, _this.languageChoices) || other.languageChoices == _this.languageChoices)&&(identical(other.cantripChoices, _this.cantripChoices) || other.cantripChoices == _this.cantripChoices)&&(identical(other.cantripClassRef, _this.cantripClassRef) || other.cantripClassRef == _this.cantripClassRef)&&const DeepCollectionEquality().equals(other.traits, _this.traits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubraceEntry;
  return Object.hash(runtimeType,_this.id,_this.raceId,_this.source,_this.name,_this.description,const DeepCollectionEquality().hash(_this.abilityBonuses),const DeepCollectionEquality().hash(_this.proficiencies),const DeepCollectionEquality().hash(_this.languages),_this.languageChoices,_this.cantripChoices,_this.cantripClassRef,const DeepCollectionEquality().hash(_this.traits));
}

@override
String toString() {
  final _this = this as SubraceEntry;
  return 'SubraceEntry(id: ${_this.id}, raceId: ${_this.raceId}, source: ${_this.source}, name: ${_this.name}, description: ${_this.description}, abilityBonuses: ${_this.abilityBonuses}, proficiencies: ${_this.proficiencies}, languages: ${_this.languages}, languageChoices: ${_this.languageChoices}, cantripChoices: ${_this.cantripChoices}, cantripClassRef: ${_this.cantripClassRef}, traits: ${_this.traits})';
}


}

/// @nodoc
abstract mixin class $SubraceEntryCopyWith<$Res>  {
  factory $SubraceEntryCopyWith(SubraceEntry value, $Res Function(SubraceEntry) _then) = _$SubraceEntryCopyWithImpl;
@useResult
$Res call({
 String id, String raceId, String source, LocalizedText name, LocalizedText description, Map<Ability, int> abilityBonuses, List<String> proficiencies, List<String> languages, int languageChoices, int cantripChoices, String? cantripClassRef, List<FeatureEntry> traits
});




}
/// @nodoc
class _$SubraceEntryCopyWithImpl<$Res>
    implements $SubraceEntryCopyWith<$Res> {
  _$SubraceEntryCopyWithImpl(this._self, this._then);

  final SubraceEntry _self;
  final $Res Function(SubraceEntry) _then;

/// Create a copy of SubraceEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? raceId = null,Object? source = null,Object? name = null,Object? description = null,Object? abilityBonuses = null,Object? proficiencies = null,Object? languages = null,Object? languageChoices = null,Object? cantripChoices = null,Object? cantripClassRef = freezed,Object? traits = null,}) {
  return _then(SubraceEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,raceId: null == raceId ? _self.raceId : raceId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,abilityBonuses: null == abilityBonuses ? _self.abilityBonuses : abilityBonuses // ignore: cast_nullable_to_non_nullable
as Map<Ability, int>,proficiencies: null == proficiencies ? _self.proficiencies : proficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,languageChoices: null == languageChoices ? _self.languageChoices : languageChoices // ignore: cast_nullable_to_non_nullable
as int,cantripChoices: null == cantripChoices ? _self.cantripChoices : cantripChoices // ignore: cast_nullable_to_non_nullable
as int,cantripClassRef: freezed == cantripClassRef ? _self.cantripClassRef : cantripClassRef // ignore: cast_nullable_to_non_nullable
as String?,traits: null == traits ? _self.traits : traits // ignore: cast_nullable_to_non_nullable
as List<FeatureEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [SubraceEntry].
extension SubraceEntryPatterns on SubraceEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubraceEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubraceEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubraceEntry value)  $default,){
final _that = this;
switch (_that) {
case _SubraceEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubraceEntry value)?  $default,){
final _that = this;
switch (_that) {
case _SubraceEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String raceId,  String source,  LocalizedText name,  LocalizedText description,  Map<Ability, int> abilityBonuses,  List<String> proficiencies,  List<String> languages,  int languageChoices,  int cantripChoices,  String? cantripClassRef,  List<FeatureEntry> traits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubraceEntry() when $default != null:
return $default(_that.id,_that.raceId,_that.source,_that.name,_that.description,_that.abilityBonuses,_that.proficiencies,_that.languages,_that.languageChoices,_that.cantripChoices,_that.cantripClassRef,_that.traits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String raceId,  String source,  LocalizedText name,  LocalizedText description,  Map<Ability, int> abilityBonuses,  List<String> proficiencies,  List<String> languages,  int languageChoices,  int cantripChoices,  String? cantripClassRef,  List<FeatureEntry> traits)  $default,) {final _that = this;
switch (_that) {
case _SubraceEntry():
return $default(_that.id,_that.raceId,_that.source,_that.name,_that.description,_that.abilityBonuses,_that.proficiencies,_that.languages,_that.languageChoices,_that.cantripChoices,_that.cantripClassRef,_that.traits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String raceId,  String source,  LocalizedText name,  LocalizedText description,  Map<Ability, int> abilityBonuses,  List<String> proficiencies,  List<String> languages,  int languageChoices,  int cantripChoices,  String? cantripClassRef,  List<FeatureEntry> traits)?  $default,) {final _that = this;
switch (_that) {
case _SubraceEntry() when $default != null:
return $default(_that.id,_that.raceId,_that.source,_that.name,_that.description,_that.abilityBonuses,_that.proficiencies,_that.languages,_that.languageChoices,_that.cantripChoices,_that.cantripClassRef,_that.traits);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubraceEntry implements SubraceEntry {
  const _SubraceEntry({required this.id, required this.raceId, required this.source, required this.name, required this.description,  Map<Ability, int> abilityBonuses = const <Ability, int>{},  List<String> proficiencies = const <String>[],  List<String> languages = const <String>[], this.languageChoices = 0, this.cantripChoices = 0, this.cantripClassRef,  List<FeatureEntry> traits = const <FeatureEntry>[]}): _abilityBonuses = abilityBonuses,_proficiencies = proficiencies,_languages = languages,_traits = traits;
  factory _SubraceEntry.fromJson(Map<String, dynamic> json) => _$SubraceEntryFromJson(json);

@override final  String id;
@override final  String raceId;
@override final  String source;
@override final  LocalizedText name;
@override final  LocalizedText description;
 final  Map<Ability, int> _abilityBonuses;
@override@JsonKey() Map<Ability, int> get abilityBonuses {
  if (_abilityBonuses is EqualUnmodifiableMapView) return _abilityBonuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_abilityBonuses);
}

 final  List<String> _proficiencies;
@override@JsonKey() List<String> get proficiencies {
  if (_proficiencies is EqualUnmodifiableListView) return _proficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proficiencies);
}

 final  List<String> _languages;
@override@JsonKey() List<String> get languages {
  if (_languages is EqualUnmodifiableListView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_languages);
}

@override@JsonKey() final  int languageChoices;
@override@JsonKey() final  int cantripChoices;
@override final  String? cantripClassRef;
 final  List<FeatureEntry> _traits;
@override@JsonKey() List<FeatureEntry> get traits {
  if (_traits is EqualUnmodifiableListView) return _traits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_traits);
}


/// Create a copy of SubraceEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubraceEntryCopyWith<_SubraceEntry> get copyWith => __$SubraceEntryCopyWithImpl<_SubraceEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubraceEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubraceEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.raceId, raceId) || other.raceId == raceId)&&(identical(other.source, source) || other.source == source)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.abilityBonuses, _abilityBonuses)&&const DeepCollectionEquality().equals(other.proficiencies, _proficiencies)&&const DeepCollectionEquality().equals(other.languages, _languages)&&(identical(other.languageChoices, languageChoices) || other.languageChoices == languageChoices)&&(identical(other.cantripChoices, cantripChoices) || other.cantripChoices == cantripChoices)&&(identical(other.cantripClassRef, cantripClassRef) || other.cantripClassRef == cantripClassRef)&&const DeepCollectionEquality().equals(other.traits, _traits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,raceId,source,name,description,const DeepCollectionEquality().hash(_abilityBonuses),const DeepCollectionEquality().hash(_proficiencies),const DeepCollectionEquality().hash(_languages),languageChoices,cantripChoices,cantripClassRef,const DeepCollectionEquality().hash(_traits));
}

@override
String toString() {
    return 'SubraceEntry(id: $id, raceId: $raceId, source: $source, name: $name, description: $description, abilityBonuses: $abilityBonuses, proficiencies: $proficiencies, languages: $languages, languageChoices: $languageChoices, cantripChoices: $cantripChoices, cantripClassRef: $cantripClassRef, traits: $traits)';
}


}

/// @nodoc
abstract mixin class _$SubraceEntryCopyWith<$Res> implements $SubraceEntryCopyWith<$Res> {
  factory _$SubraceEntryCopyWith(_SubraceEntry value, $Res Function(_SubraceEntry) _then) = __$SubraceEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String raceId, String source, LocalizedText name, LocalizedText description, Map<Ability, int> abilityBonuses, List<String> proficiencies, List<String> languages, int languageChoices, int cantripChoices, String? cantripClassRef, List<FeatureEntry> traits
});




}
/// @nodoc
class __$SubraceEntryCopyWithImpl<$Res>
    implements _$SubraceEntryCopyWith<$Res> {
  __$SubraceEntryCopyWithImpl(this._self, this._then);

  final _SubraceEntry _self;
  final $Res Function(_SubraceEntry) _then;

/// Create a copy of SubraceEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? raceId = null,Object? source = null,Object? name = null,Object? description = null,Object? abilityBonuses = null,Object? proficiencies = null,Object? languages = null,Object? languageChoices = null,Object? cantripChoices = null,Object? cantripClassRef = freezed,Object? traits = null,}) {
  return _then(_SubraceEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,raceId: null == raceId ? _self.raceId : raceId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,abilityBonuses: null == abilityBonuses ? _self._abilityBonuses : abilityBonuses // ignore: cast_nullable_to_non_nullable
as Map<Ability, int>,proficiencies: null == proficiencies ? _self._proficiencies : proficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,languageChoices: null == languageChoices ? _self.languageChoices : languageChoices // ignore: cast_nullable_to_non_nullable
as int,cantripChoices: null == cantripChoices ? _self.cantripChoices : cantripChoices // ignore: cast_nullable_to_non_nullable
as int,cantripClassRef: freezed == cantripClassRef ? _self.cantripClassRef : cantripClassRef // ignore: cast_nullable_to_non_nullable
as String?,traits: null == traits ? _self._traits : traits // ignore: cast_nullable_to_non_nullable
as List<FeatureEntry>,
  ));
}


}


/// @nodoc
mixin _$RaceEntry {

 String get id; String get source; bool get isCustom; LocalizedText get name; LocalizedText get description; CreatureSize get size; int get speedFt; int? get darkvisionFt; Map<Ability, int> get abilityBonuses; int get abilityBonusChoices; List<Ability> get abilityBonusExcluded; List<String> get languages; int get languageChoices; int get skillChoicesCount; List<Skill> get skillChoicesFrom; List<String> get proficiencies; List<FeatureEntry> get traits; List<SubraceEntry> get subraces;
/// Create a copy of RaceEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RaceEntryCopyWith<RaceEntry> get copyWith => _$RaceEntryCopyWithImpl<RaceEntry>(this as RaceEntry, _$identity);

  /// Serializes this RaceEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RaceEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RaceEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.isCustom, _this.isCustom) || other.isCustom == _this.isCustom)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.speedFt, _this.speedFt) || other.speedFt == _this.speedFt)&&(identical(other.darkvisionFt, _this.darkvisionFt) || other.darkvisionFt == _this.darkvisionFt)&&const DeepCollectionEquality().equals(other.abilityBonuses, _this.abilityBonuses)&&(identical(other.abilityBonusChoices, _this.abilityBonusChoices) || other.abilityBonusChoices == _this.abilityBonusChoices)&&const DeepCollectionEquality().equals(other.abilityBonusExcluded, _this.abilityBonusExcluded)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&(identical(other.languageChoices, _this.languageChoices) || other.languageChoices == _this.languageChoices)&&(identical(other.skillChoicesCount, _this.skillChoicesCount) || other.skillChoicesCount == _this.skillChoicesCount)&&const DeepCollectionEquality().equals(other.skillChoicesFrom, _this.skillChoicesFrom)&&const DeepCollectionEquality().equals(other.proficiencies, _this.proficiencies)&&const DeepCollectionEquality().equals(other.traits, _this.traits)&&const DeepCollectionEquality().equals(other.subraces, _this.subraces));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RaceEntry;
  return Object.hash(runtimeType,_this.id,_this.source,_this.isCustom,_this.name,_this.description,_this.size,_this.speedFt,_this.darkvisionFt,const DeepCollectionEquality().hash(_this.abilityBonuses),_this.abilityBonusChoices,const DeepCollectionEquality().hash(_this.abilityBonusExcluded),const DeepCollectionEquality().hash(_this.languages),_this.languageChoices,_this.skillChoicesCount,const DeepCollectionEquality().hash(_this.skillChoicesFrom),const DeepCollectionEquality().hash(_this.proficiencies),const DeepCollectionEquality().hash(_this.traits),const DeepCollectionEquality().hash(_this.subraces));
}

@override
String toString() {
  final _this = this as RaceEntry;
  return 'RaceEntry(id: ${_this.id}, source: ${_this.source}, isCustom: ${_this.isCustom}, name: ${_this.name}, description: ${_this.description}, size: ${_this.size}, speedFt: ${_this.speedFt}, darkvisionFt: ${_this.darkvisionFt}, abilityBonuses: ${_this.abilityBonuses}, abilityBonusChoices: ${_this.abilityBonusChoices}, abilityBonusExcluded: ${_this.abilityBonusExcluded}, languages: ${_this.languages}, languageChoices: ${_this.languageChoices}, skillChoicesCount: ${_this.skillChoicesCount}, skillChoicesFrom: ${_this.skillChoicesFrom}, proficiencies: ${_this.proficiencies}, traits: ${_this.traits}, subraces: ${_this.subraces})';
}


}

/// @nodoc
abstract mixin class $RaceEntryCopyWith<$Res>  {
  factory $RaceEntryCopyWith(RaceEntry value, $Res Function(RaceEntry) _then) = _$RaceEntryCopyWithImpl;
@useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, LocalizedText description, CreatureSize size, int speedFt, int? darkvisionFt, Map<Ability, int> abilityBonuses, int abilityBonusChoices, List<Ability> abilityBonusExcluded, List<String> languages, int languageChoices, int skillChoicesCount, List<Skill> skillChoicesFrom, List<String> proficiencies, List<FeatureEntry> traits, List<SubraceEntry> subraces
});




}
/// @nodoc
class _$RaceEntryCopyWithImpl<$Res>
    implements $RaceEntryCopyWith<$Res> {
  _$RaceEntryCopyWithImpl(this._self, this._then);

  final RaceEntry _self;
  final $Res Function(RaceEntry) _then;

/// Create a copy of RaceEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? description = null,Object? size = null,Object? speedFt = null,Object? darkvisionFt = freezed,Object? abilityBonuses = null,Object? abilityBonusChoices = null,Object? abilityBonusExcluded = null,Object? languages = null,Object? languageChoices = null,Object? skillChoicesCount = null,Object? skillChoicesFrom = null,Object? proficiencies = null,Object? traits = null,Object? subraces = null,}) {
  return _then(RaceEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as CreatureSize,speedFt: null == speedFt ? _self.speedFt : speedFt // ignore: cast_nullable_to_non_nullable
as int,darkvisionFt: freezed == darkvisionFt ? _self.darkvisionFt : darkvisionFt // ignore: cast_nullable_to_non_nullable
as int?,abilityBonuses: null == abilityBonuses ? _self.abilityBonuses : abilityBonuses // ignore: cast_nullable_to_non_nullable
as Map<Ability, int>,abilityBonusChoices: null == abilityBonusChoices ? _self.abilityBonusChoices : abilityBonusChoices // ignore: cast_nullable_to_non_nullable
as int,abilityBonusExcluded: null == abilityBonusExcluded ? _self.abilityBonusExcluded : abilityBonusExcluded // ignore: cast_nullable_to_non_nullable
as List<Ability>,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,languageChoices: null == languageChoices ? _self.languageChoices : languageChoices // ignore: cast_nullable_to_non_nullable
as int,skillChoicesCount: null == skillChoicesCount ? _self.skillChoicesCount : skillChoicesCount // ignore: cast_nullable_to_non_nullable
as int,skillChoicesFrom: null == skillChoicesFrom ? _self.skillChoicesFrom : skillChoicesFrom // ignore: cast_nullable_to_non_nullable
as List<Skill>,proficiencies: null == proficiencies ? _self.proficiencies : proficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,traits: null == traits ? _self.traits : traits // ignore: cast_nullable_to_non_nullable
as List<FeatureEntry>,subraces: null == subraces ? _self.subraces : subraces // ignore: cast_nullable_to_non_nullable
as List<SubraceEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [RaceEntry].
extension RaceEntryPatterns on RaceEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RaceEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RaceEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RaceEntry value)  $default,){
final _that = this;
switch (_that) {
case _RaceEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RaceEntry value)?  $default,){
final _that = this;
switch (_that) {
case _RaceEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  CreatureSize size,  int speedFt,  int? darkvisionFt,  Map<Ability, int> abilityBonuses,  int abilityBonusChoices,  List<Ability> abilityBonusExcluded,  List<String> languages,  int languageChoices,  int skillChoicesCount,  List<Skill> skillChoicesFrom,  List<String> proficiencies,  List<FeatureEntry> traits,  List<SubraceEntry> subraces)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RaceEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.size,_that.speedFt,_that.darkvisionFt,_that.abilityBonuses,_that.abilityBonusChoices,_that.abilityBonusExcluded,_that.languages,_that.languageChoices,_that.skillChoicesCount,_that.skillChoicesFrom,_that.proficiencies,_that.traits,_that.subraces);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  CreatureSize size,  int speedFt,  int? darkvisionFt,  Map<Ability, int> abilityBonuses,  int abilityBonusChoices,  List<Ability> abilityBonusExcluded,  List<String> languages,  int languageChoices,  int skillChoicesCount,  List<Skill> skillChoicesFrom,  List<String> proficiencies,  List<FeatureEntry> traits,  List<SubraceEntry> subraces)  $default,) {final _that = this;
switch (_that) {
case _RaceEntry():
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.size,_that.speedFt,_that.darkvisionFt,_that.abilityBonuses,_that.abilityBonusChoices,_that.abilityBonusExcluded,_that.languages,_that.languageChoices,_that.skillChoicesCount,_that.skillChoicesFrom,_that.proficiencies,_that.traits,_that.subraces);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  CreatureSize size,  int speedFt,  int? darkvisionFt,  Map<Ability, int> abilityBonuses,  int abilityBonusChoices,  List<Ability> abilityBonusExcluded,  List<String> languages,  int languageChoices,  int skillChoicesCount,  List<Skill> skillChoicesFrom,  List<String> proficiencies,  List<FeatureEntry> traits,  List<SubraceEntry> subraces)?  $default,) {final _that = this;
switch (_that) {
case _RaceEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.size,_that.speedFt,_that.darkvisionFt,_that.abilityBonuses,_that.abilityBonusChoices,_that.abilityBonusExcluded,_that.languages,_that.languageChoices,_that.skillChoicesCount,_that.skillChoicesFrom,_that.proficiencies,_that.traits,_that.subraces);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RaceEntry implements RaceEntry {
  const _RaceEntry({required this.id, required this.source, this.isCustom = false, required this.name, required this.description, required this.size, required this.speedFt, this.darkvisionFt,  Map<Ability, int> abilityBonuses = const <Ability, int>{}, this.abilityBonusChoices = 0,  List<Ability> abilityBonusExcluded = const <Ability>[],  List<String> languages = const <String>[], this.languageChoices = 0, this.skillChoicesCount = 0,  List<Skill> skillChoicesFrom = const <Skill>[],  List<String> proficiencies = const <String>[],  List<FeatureEntry> traits = const <FeatureEntry>[],  List<SubraceEntry> subraces = const <SubraceEntry>[]}): _abilityBonuses = abilityBonuses,_abilityBonusExcluded = abilityBonusExcluded,_languages = languages,_skillChoicesFrom = skillChoicesFrom,_proficiencies = proficiencies,_traits = traits,_subraces = subraces;
  factory _RaceEntry.fromJson(Map<String, dynamic> json) => _$RaceEntryFromJson(json);

@override final  String id;
@override final  String source;
@override@JsonKey() final  bool isCustom;
@override final  LocalizedText name;
@override final  LocalizedText description;
@override final  CreatureSize size;
@override final  int speedFt;
@override final  int? darkvisionFt;
 final  Map<Ability, int> _abilityBonuses;
@override@JsonKey() Map<Ability, int> get abilityBonuses {
  if (_abilityBonuses is EqualUnmodifiableMapView) return _abilityBonuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_abilityBonuses);
}

@override@JsonKey() final  int abilityBonusChoices;
 final  List<Ability> _abilityBonusExcluded;
@override@JsonKey() List<Ability> get abilityBonusExcluded {
  if (_abilityBonusExcluded is EqualUnmodifiableListView) return _abilityBonusExcluded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_abilityBonusExcluded);
}

 final  List<String> _languages;
@override@JsonKey() List<String> get languages {
  if (_languages is EqualUnmodifiableListView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_languages);
}

@override@JsonKey() final  int languageChoices;
@override@JsonKey() final  int skillChoicesCount;
 final  List<Skill> _skillChoicesFrom;
@override@JsonKey() List<Skill> get skillChoicesFrom {
  if (_skillChoicesFrom is EqualUnmodifiableListView) return _skillChoicesFrom;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skillChoicesFrom);
}

 final  List<String> _proficiencies;
@override@JsonKey() List<String> get proficiencies {
  if (_proficiencies is EqualUnmodifiableListView) return _proficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proficiencies);
}

 final  List<FeatureEntry> _traits;
@override@JsonKey() List<FeatureEntry> get traits {
  if (_traits is EqualUnmodifiableListView) return _traits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_traits);
}

 final  List<SubraceEntry> _subraces;
@override@JsonKey() List<SubraceEntry> get subraces {
  if (_subraces is EqualUnmodifiableListView) return _subraces;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subraces);
}


/// Create a copy of RaceEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RaceEntryCopyWith<_RaceEntry> get copyWith => __$RaceEntryCopyWithImpl<_RaceEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RaceEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RaceEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&(identical(other.isCustom, isCustom) || other.isCustom == isCustom)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.size, size) || other.size == size)&&(identical(other.speedFt, speedFt) || other.speedFt == speedFt)&&(identical(other.darkvisionFt, darkvisionFt) || other.darkvisionFt == darkvisionFt)&&const DeepCollectionEquality().equals(other.abilityBonuses, _abilityBonuses)&&(identical(other.abilityBonusChoices, abilityBonusChoices) || other.abilityBonusChoices == abilityBonusChoices)&&const DeepCollectionEquality().equals(other.abilityBonusExcluded, _abilityBonusExcluded)&&const DeepCollectionEquality().equals(other.languages, _languages)&&(identical(other.languageChoices, languageChoices) || other.languageChoices == languageChoices)&&(identical(other.skillChoicesCount, skillChoicesCount) || other.skillChoicesCount == skillChoicesCount)&&const DeepCollectionEquality().equals(other.skillChoicesFrom, _skillChoicesFrom)&&const DeepCollectionEquality().equals(other.proficiencies, _proficiencies)&&const DeepCollectionEquality().equals(other.traits, _traits)&&const DeepCollectionEquality().equals(other.subraces, _subraces));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,source,isCustom,name,description,size,speedFt,darkvisionFt,const DeepCollectionEquality().hash(_abilityBonuses),abilityBonusChoices,const DeepCollectionEquality().hash(_abilityBonusExcluded),const DeepCollectionEquality().hash(_languages),languageChoices,skillChoicesCount,const DeepCollectionEquality().hash(_skillChoicesFrom),const DeepCollectionEquality().hash(_proficiencies),const DeepCollectionEquality().hash(_traits),const DeepCollectionEquality().hash(_subraces));
}

@override
String toString() {
    return 'RaceEntry(id: $id, source: $source, isCustom: $isCustom, name: $name, description: $description, size: $size, speedFt: $speedFt, darkvisionFt: $darkvisionFt, abilityBonuses: $abilityBonuses, abilityBonusChoices: $abilityBonusChoices, abilityBonusExcluded: $abilityBonusExcluded, languages: $languages, languageChoices: $languageChoices, skillChoicesCount: $skillChoicesCount, skillChoicesFrom: $skillChoicesFrom, proficiencies: $proficiencies, traits: $traits, subraces: $subraces)';
}


}

/// @nodoc
abstract mixin class _$RaceEntryCopyWith<$Res> implements $RaceEntryCopyWith<$Res> {
  factory _$RaceEntryCopyWith(_RaceEntry value, $Res Function(_RaceEntry) _then) = __$RaceEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, LocalizedText description, CreatureSize size, int speedFt, int? darkvisionFt, Map<Ability, int> abilityBonuses, int abilityBonusChoices, List<Ability> abilityBonusExcluded, List<String> languages, int languageChoices, int skillChoicesCount, List<Skill> skillChoicesFrom, List<String> proficiencies, List<FeatureEntry> traits, List<SubraceEntry> subraces
});




}
/// @nodoc
class __$RaceEntryCopyWithImpl<$Res>
    implements _$RaceEntryCopyWith<$Res> {
  __$RaceEntryCopyWithImpl(this._self, this._then);

  final _RaceEntry _self;
  final $Res Function(_RaceEntry) _then;

/// Create a copy of RaceEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? description = null,Object? size = null,Object? speedFt = null,Object? darkvisionFt = freezed,Object? abilityBonuses = null,Object? abilityBonusChoices = null,Object? abilityBonusExcluded = null,Object? languages = null,Object? languageChoices = null,Object? skillChoicesCount = null,Object? skillChoicesFrom = null,Object? proficiencies = null,Object? traits = null,Object? subraces = null,}) {
  return _then(_RaceEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as CreatureSize,speedFt: null == speedFt ? _self.speedFt : speedFt // ignore: cast_nullable_to_non_nullable
as int,darkvisionFt: freezed == darkvisionFt ? _self.darkvisionFt : darkvisionFt // ignore: cast_nullable_to_non_nullable
as int?,abilityBonuses: null == abilityBonuses ? _self._abilityBonuses : abilityBonuses // ignore: cast_nullable_to_non_nullable
as Map<Ability, int>,abilityBonusChoices: null == abilityBonusChoices ? _self.abilityBonusChoices : abilityBonusChoices // ignore: cast_nullable_to_non_nullable
as int,abilityBonusExcluded: null == abilityBonusExcluded ? _self._abilityBonusExcluded : abilityBonusExcluded // ignore: cast_nullable_to_non_nullable
as List<Ability>,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,languageChoices: null == languageChoices ? _self.languageChoices : languageChoices // ignore: cast_nullable_to_non_nullable
as int,skillChoicesCount: null == skillChoicesCount ? _self.skillChoicesCount : skillChoicesCount // ignore: cast_nullable_to_non_nullable
as int,skillChoicesFrom: null == skillChoicesFrom ? _self._skillChoicesFrom : skillChoicesFrom // ignore: cast_nullable_to_non_nullable
as List<Skill>,proficiencies: null == proficiencies ? _self._proficiencies : proficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,traits: null == traits ? _self._traits : traits // ignore: cast_nullable_to_non_nullable
as List<FeatureEntry>,subraces: null == subraces ? _self._subraces : subraces // ignore: cast_nullable_to_non_nullable
as List<SubraceEntry>,
  ));
}


}

// dart format on
