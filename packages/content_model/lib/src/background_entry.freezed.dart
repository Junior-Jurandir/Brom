// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'background_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackgroundEntry {

 String get id; String get source; bool get isCustom; LocalizedText get name; LocalizedText get description; List<Skill> get skillProficiencies; List<String> get toolProficiencies; int get languageChoices; List<EquipmentGrant> get startingEquipment; int get startingGoldGp; LocalizedText get featureName; LocalizedText get featureDescription; List<String> get personalityTraits; List<String> get ideals; List<String> get bonds; List<String> get flaws;
/// Create a copy of BackgroundEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackgroundEntryCopyWith<BackgroundEntry> get copyWith => _$BackgroundEntryCopyWithImpl<BackgroundEntry>(this as BackgroundEntry, _$identity);

  /// Serializes this BackgroundEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BackgroundEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackgroundEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.isCustom, _this.isCustom) || other.isCustom == _this.isCustom)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.skillProficiencies, _this.skillProficiencies)&&const DeepCollectionEquality().equals(other.toolProficiencies, _this.toolProficiencies)&&(identical(other.languageChoices, _this.languageChoices) || other.languageChoices == _this.languageChoices)&&const DeepCollectionEquality().equals(other.startingEquipment, _this.startingEquipment)&&(identical(other.startingGoldGp, _this.startingGoldGp) || other.startingGoldGp == _this.startingGoldGp)&&(identical(other.featureName, _this.featureName) || other.featureName == _this.featureName)&&(identical(other.featureDescription, _this.featureDescription) || other.featureDescription == _this.featureDescription)&&const DeepCollectionEquality().equals(other.personalityTraits, _this.personalityTraits)&&const DeepCollectionEquality().equals(other.ideals, _this.ideals)&&const DeepCollectionEquality().equals(other.bonds, _this.bonds)&&const DeepCollectionEquality().equals(other.flaws, _this.flaws));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BackgroundEntry;
  return Object.hash(runtimeType,_this.id,_this.source,_this.isCustom,_this.name,_this.description,const DeepCollectionEquality().hash(_this.skillProficiencies),const DeepCollectionEquality().hash(_this.toolProficiencies),_this.languageChoices,const DeepCollectionEquality().hash(_this.startingEquipment),_this.startingGoldGp,_this.featureName,_this.featureDescription,const DeepCollectionEquality().hash(_this.personalityTraits),const DeepCollectionEquality().hash(_this.ideals),const DeepCollectionEquality().hash(_this.bonds),const DeepCollectionEquality().hash(_this.flaws));
}

@override
String toString() {
  final _this = this as BackgroundEntry;
  return 'BackgroundEntry(id: ${_this.id}, source: ${_this.source}, isCustom: ${_this.isCustom}, name: ${_this.name}, description: ${_this.description}, skillProficiencies: ${_this.skillProficiencies}, toolProficiencies: ${_this.toolProficiencies}, languageChoices: ${_this.languageChoices}, startingEquipment: ${_this.startingEquipment}, startingGoldGp: ${_this.startingGoldGp}, featureName: ${_this.featureName}, featureDescription: ${_this.featureDescription}, personalityTraits: ${_this.personalityTraits}, ideals: ${_this.ideals}, bonds: ${_this.bonds}, flaws: ${_this.flaws})';
}


}

/// @nodoc
abstract mixin class $BackgroundEntryCopyWith<$Res>  {
  factory $BackgroundEntryCopyWith(BackgroundEntry value, $Res Function(BackgroundEntry) _then) = _$BackgroundEntryCopyWithImpl;
@useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, LocalizedText description, List<Skill> skillProficiencies, List<String> toolProficiencies, int languageChoices, List<EquipmentGrant> startingEquipment, int startingGoldGp, LocalizedText featureName, LocalizedText featureDescription, List<String> personalityTraits, List<String> ideals, List<String> bonds, List<String> flaws
});




}
/// @nodoc
class _$BackgroundEntryCopyWithImpl<$Res>
    implements $BackgroundEntryCopyWith<$Res> {
  _$BackgroundEntryCopyWithImpl(this._self, this._then);

  final BackgroundEntry _self;
  final $Res Function(BackgroundEntry) _then;

/// Create a copy of BackgroundEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? description = null,Object? skillProficiencies = null,Object? toolProficiencies = null,Object? languageChoices = null,Object? startingEquipment = null,Object? startingGoldGp = null,Object? featureName = null,Object? featureDescription = null,Object? personalityTraits = null,Object? ideals = null,Object? bonds = null,Object? flaws = null,}) {
  return _then(BackgroundEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,skillProficiencies: null == skillProficiencies ? _self.skillProficiencies : skillProficiencies // ignore: cast_nullable_to_non_nullable
as List<Skill>,toolProficiencies: null == toolProficiencies ? _self.toolProficiencies : toolProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,languageChoices: null == languageChoices ? _self.languageChoices : languageChoices // ignore: cast_nullable_to_non_nullable
as int,startingEquipment: null == startingEquipment ? _self.startingEquipment : startingEquipment // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,startingGoldGp: null == startingGoldGp ? _self.startingGoldGp : startingGoldGp // ignore: cast_nullable_to_non_nullable
as int,featureName: null == featureName ? _self.featureName : featureName // ignore: cast_nullable_to_non_nullable
as LocalizedText,featureDescription: null == featureDescription ? _self.featureDescription : featureDescription // ignore: cast_nullable_to_non_nullable
as LocalizedText,personalityTraits: null == personalityTraits ? _self.personalityTraits : personalityTraits // ignore: cast_nullable_to_non_nullable
as List<String>,ideals: null == ideals ? _self.ideals : ideals // ignore: cast_nullable_to_non_nullable
as List<String>,bonds: null == bonds ? _self.bonds : bonds // ignore: cast_nullable_to_non_nullable
as List<String>,flaws: null == flaws ? _self.flaws : flaws // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [BackgroundEntry].
extension BackgroundEntryPatterns on BackgroundEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackgroundEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackgroundEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackgroundEntry value)  $default,){
final _that = this;
switch (_that) {
case _BackgroundEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackgroundEntry value)?  $default,){
final _that = this;
switch (_that) {
case _BackgroundEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  List<Skill> skillProficiencies,  List<String> toolProficiencies,  int languageChoices,  List<EquipmentGrant> startingEquipment,  int startingGoldGp,  LocalizedText featureName,  LocalizedText featureDescription,  List<String> personalityTraits,  List<String> ideals,  List<String> bonds,  List<String> flaws)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackgroundEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.skillProficiencies,_that.toolProficiencies,_that.languageChoices,_that.startingEquipment,_that.startingGoldGp,_that.featureName,_that.featureDescription,_that.personalityTraits,_that.ideals,_that.bonds,_that.flaws);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  List<Skill> skillProficiencies,  List<String> toolProficiencies,  int languageChoices,  List<EquipmentGrant> startingEquipment,  int startingGoldGp,  LocalizedText featureName,  LocalizedText featureDescription,  List<String> personalityTraits,  List<String> ideals,  List<String> bonds,  List<String> flaws)  $default,) {final _that = this;
switch (_that) {
case _BackgroundEntry():
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.skillProficiencies,_that.toolProficiencies,_that.languageChoices,_that.startingEquipment,_that.startingGoldGp,_that.featureName,_that.featureDescription,_that.personalityTraits,_that.ideals,_that.bonds,_that.flaws);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  List<Skill> skillProficiencies,  List<String> toolProficiencies,  int languageChoices,  List<EquipmentGrant> startingEquipment,  int startingGoldGp,  LocalizedText featureName,  LocalizedText featureDescription,  List<String> personalityTraits,  List<String> ideals,  List<String> bonds,  List<String> flaws)?  $default,) {final _that = this;
switch (_that) {
case _BackgroundEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.skillProficiencies,_that.toolProficiencies,_that.languageChoices,_that.startingEquipment,_that.startingGoldGp,_that.featureName,_that.featureDescription,_that.personalityTraits,_that.ideals,_that.bonds,_that.flaws);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackgroundEntry implements BackgroundEntry {
  const _BackgroundEntry({required this.id, required this.source, this.isCustom = false, required this.name, required this.description,  List<Skill> skillProficiencies = const <Skill>[],  List<String> toolProficiencies = const <String>[], this.languageChoices = 0,  List<EquipmentGrant> startingEquipment = const <EquipmentGrant>[], this.startingGoldGp = 0, required this.featureName, required this.featureDescription,  List<String> personalityTraits = const <String>[],  List<String> ideals = const <String>[],  List<String> bonds = const <String>[],  List<String> flaws = const <String>[]}): _skillProficiencies = skillProficiencies,_toolProficiencies = toolProficiencies,_startingEquipment = startingEquipment,_personalityTraits = personalityTraits,_ideals = ideals,_bonds = bonds,_flaws = flaws;
  factory _BackgroundEntry.fromJson(Map<String, dynamic> json) => _$BackgroundEntryFromJson(json);

@override final  String id;
@override final  String source;
@override@JsonKey() final  bool isCustom;
@override final  LocalizedText name;
@override final  LocalizedText description;
 final  List<Skill> _skillProficiencies;
@override@JsonKey() List<Skill> get skillProficiencies {
  if (_skillProficiencies is EqualUnmodifiableListView) return _skillProficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skillProficiencies);
}

 final  List<String> _toolProficiencies;
@override@JsonKey() List<String> get toolProficiencies {
  if (_toolProficiencies is EqualUnmodifiableListView) return _toolProficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_toolProficiencies);
}

@override@JsonKey() final  int languageChoices;
 final  List<EquipmentGrant> _startingEquipment;
@override@JsonKey() List<EquipmentGrant> get startingEquipment {
  if (_startingEquipment is EqualUnmodifiableListView) return _startingEquipment;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_startingEquipment);
}

@override@JsonKey() final  int startingGoldGp;
@override final  LocalizedText featureName;
@override final  LocalizedText featureDescription;
 final  List<String> _personalityTraits;
@override@JsonKey() List<String> get personalityTraits {
  if (_personalityTraits is EqualUnmodifiableListView) return _personalityTraits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_personalityTraits);
}

 final  List<String> _ideals;
@override@JsonKey() List<String> get ideals {
  if (_ideals is EqualUnmodifiableListView) return _ideals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ideals);
}

 final  List<String> _bonds;
@override@JsonKey() List<String> get bonds {
  if (_bonds is EqualUnmodifiableListView) return _bonds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bonds);
}

 final  List<String> _flaws;
@override@JsonKey() List<String> get flaws {
  if (_flaws is EqualUnmodifiableListView) return _flaws;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_flaws);
}


/// Create a copy of BackgroundEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackgroundEntryCopyWith<_BackgroundEntry> get copyWith => __$BackgroundEntryCopyWithImpl<_BackgroundEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackgroundEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackgroundEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&(identical(other.isCustom, isCustom) || other.isCustom == isCustom)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.skillProficiencies, _skillProficiencies)&&const DeepCollectionEquality().equals(other.toolProficiencies, _toolProficiencies)&&(identical(other.languageChoices, languageChoices) || other.languageChoices == languageChoices)&&const DeepCollectionEquality().equals(other.startingEquipment, _startingEquipment)&&(identical(other.startingGoldGp, startingGoldGp) || other.startingGoldGp == startingGoldGp)&&(identical(other.featureName, featureName) || other.featureName == featureName)&&(identical(other.featureDescription, featureDescription) || other.featureDescription == featureDescription)&&const DeepCollectionEquality().equals(other.personalityTraits, _personalityTraits)&&const DeepCollectionEquality().equals(other.ideals, _ideals)&&const DeepCollectionEquality().equals(other.bonds, _bonds)&&const DeepCollectionEquality().equals(other.flaws, _flaws));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,source,isCustom,name,description,const DeepCollectionEquality().hash(_skillProficiencies),const DeepCollectionEquality().hash(_toolProficiencies),languageChoices,const DeepCollectionEquality().hash(_startingEquipment),startingGoldGp,featureName,featureDescription,const DeepCollectionEquality().hash(_personalityTraits),const DeepCollectionEquality().hash(_ideals),const DeepCollectionEquality().hash(_bonds),const DeepCollectionEquality().hash(_flaws));
}

@override
String toString() {
    return 'BackgroundEntry(id: $id, source: $source, isCustom: $isCustom, name: $name, description: $description, skillProficiencies: $skillProficiencies, toolProficiencies: $toolProficiencies, languageChoices: $languageChoices, startingEquipment: $startingEquipment, startingGoldGp: $startingGoldGp, featureName: $featureName, featureDescription: $featureDescription, personalityTraits: $personalityTraits, ideals: $ideals, bonds: $bonds, flaws: $flaws)';
}


}

/// @nodoc
abstract mixin class _$BackgroundEntryCopyWith<$Res> implements $BackgroundEntryCopyWith<$Res> {
  factory _$BackgroundEntryCopyWith(_BackgroundEntry value, $Res Function(_BackgroundEntry) _then) = __$BackgroundEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, LocalizedText description, List<Skill> skillProficiencies, List<String> toolProficiencies, int languageChoices, List<EquipmentGrant> startingEquipment, int startingGoldGp, LocalizedText featureName, LocalizedText featureDescription, List<String> personalityTraits, List<String> ideals, List<String> bonds, List<String> flaws
});




}
/// @nodoc
class __$BackgroundEntryCopyWithImpl<$Res>
    implements _$BackgroundEntryCopyWith<$Res> {
  __$BackgroundEntryCopyWithImpl(this._self, this._then);

  final _BackgroundEntry _self;
  final $Res Function(_BackgroundEntry) _then;

/// Create a copy of BackgroundEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? description = null,Object? skillProficiencies = null,Object? toolProficiencies = null,Object? languageChoices = null,Object? startingEquipment = null,Object? startingGoldGp = null,Object? featureName = null,Object? featureDescription = null,Object? personalityTraits = null,Object? ideals = null,Object? bonds = null,Object? flaws = null,}) {
  return _then(_BackgroundEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,skillProficiencies: null == skillProficiencies ? _self._skillProficiencies : skillProficiencies // ignore: cast_nullable_to_non_nullable
as List<Skill>,toolProficiencies: null == toolProficiencies ? _self._toolProficiencies : toolProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,languageChoices: null == languageChoices ? _self.languageChoices : languageChoices // ignore: cast_nullable_to_non_nullable
as int,startingEquipment: null == startingEquipment ? _self._startingEquipment : startingEquipment // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,startingGoldGp: null == startingGoldGp ? _self.startingGoldGp : startingGoldGp // ignore: cast_nullable_to_non_nullable
as int,featureName: null == featureName ? _self.featureName : featureName // ignore: cast_nullable_to_non_nullable
as LocalizedText,featureDescription: null == featureDescription ? _self.featureDescription : featureDescription // ignore: cast_nullable_to_non_nullable
as LocalizedText,personalityTraits: null == personalityTraits ? _self._personalityTraits : personalityTraits // ignore: cast_nullable_to_non_nullable
as List<String>,ideals: null == ideals ? _self._ideals : ideals // ignore: cast_nullable_to_non_nullable
as List<String>,bonds: null == bonds ? _self._bonds : bonds // ignore: cast_nullable_to_non_nullable
as List<String>,flaws: null == flaws ? _self._flaws : flaws // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
