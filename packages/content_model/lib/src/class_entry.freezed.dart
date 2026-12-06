// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'class_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClassSpellcasting {

 Ability get ability; SpellcastingProgression get progression; SpellPreparationMode get preparation; List<int> get cantripsKnown; List<int> get spellsKnown; List<int> get pactSlots; List<int> get pactSlotLevel; String get spellListClassId;
/// Create a copy of ClassSpellcasting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassSpellcastingCopyWith<ClassSpellcasting> get copyWith => _$ClassSpellcastingCopyWithImpl<ClassSpellcasting>(this as ClassSpellcasting, _$identity);

  /// Serializes this ClassSpellcasting to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClassSpellcasting;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassSpellcasting&&(identical(other.ability, _this.ability) || other.ability == _this.ability)&&(identical(other.progression, _this.progression) || other.progression == _this.progression)&&(identical(other.preparation, _this.preparation) || other.preparation == _this.preparation)&&const DeepCollectionEquality().equals(other.cantripsKnown, _this.cantripsKnown)&&const DeepCollectionEquality().equals(other.spellsKnown, _this.spellsKnown)&&const DeepCollectionEquality().equals(other.pactSlots, _this.pactSlots)&&const DeepCollectionEquality().equals(other.pactSlotLevel, _this.pactSlotLevel)&&(identical(other.spellListClassId, _this.spellListClassId) || other.spellListClassId == _this.spellListClassId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClassSpellcasting;
  return Object.hash(runtimeType,_this.ability,_this.progression,_this.preparation,const DeepCollectionEquality().hash(_this.cantripsKnown),const DeepCollectionEquality().hash(_this.spellsKnown),const DeepCollectionEquality().hash(_this.pactSlots),const DeepCollectionEquality().hash(_this.pactSlotLevel),_this.spellListClassId);
}

@override
String toString() {
  final _this = this as ClassSpellcasting;
  return 'ClassSpellcasting(ability: ${_this.ability}, progression: ${_this.progression}, preparation: ${_this.preparation}, cantripsKnown: ${_this.cantripsKnown}, spellsKnown: ${_this.spellsKnown}, pactSlots: ${_this.pactSlots}, pactSlotLevel: ${_this.pactSlotLevel}, spellListClassId: ${_this.spellListClassId})';
}


}

/// @nodoc
abstract mixin class $ClassSpellcastingCopyWith<$Res>  {
  factory $ClassSpellcastingCopyWith(ClassSpellcasting value, $Res Function(ClassSpellcasting) _then) = _$ClassSpellcastingCopyWithImpl;
@useResult
$Res call({
 Ability ability, SpellcastingProgression progression, SpellPreparationMode preparation, List<int> cantripsKnown, List<int> spellsKnown, List<int> pactSlots, List<int> pactSlotLevel, String spellListClassId
});




}
/// @nodoc
class _$ClassSpellcastingCopyWithImpl<$Res>
    implements $ClassSpellcastingCopyWith<$Res> {
  _$ClassSpellcastingCopyWithImpl(this._self, this._then);

  final ClassSpellcasting _self;
  final $Res Function(ClassSpellcasting) _then;

/// Create a copy of ClassSpellcasting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ability = null,Object? progression = null,Object? preparation = null,Object? cantripsKnown = null,Object? spellsKnown = null,Object? pactSlots = null,Object? pactSlotLevel = null,Object? spellListClassId = null,}) {
  return _then(ClassSpellcasting(
ability: null == ability ? _self.ability : ability // ignore: cast_nullable_to_non_nullable
as Ability,progression: null == progression ? _self.progression : progression // ignore: cast_nullable_to_non_nullable
as SpellcastingProgression,preparation: null == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as SpellPreparationMode,cantripsKnown: null == cantripsKnown ? _self.cantripsKnown : cantripsKnown // ignore: cast_nullable_to_non_nullable
as List<int>,spellsKnown: null == spellsKnown ? _self.spellsKnown : spellsKnown // ignore: cast_nullable_to_non_nullable
as List<int>,pactSlots: null == pactSlots ? _self.pactSlots : pactSlots // ignore: cast_nullable_to_non_nullable
as List<int>,pactSlotLevel: null == pactSlotLevel ? _self.pactSlotLevel : pactSlotLevel // ignore: cast_nullable_to_non_nullable
as List<int>,spellListClassId: null == spellListClassId ? _self.spellListClassId : spellListClassId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ClassSpellcasting].
extension ClassSpellcastingPatterns on ClassSpellcasting {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassSpellcasting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassSpellcasting() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassSpellcasting value)  $default,){
final _that = this;
switch (_that) {
case _ClassSpellcasting():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassSpellcasting value)?  $default,){
final _that = this;
switch (_that) {
case _ClassSpellcasting() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Ability ability,  SpellcastingProgression progression,  SpellPreparationMode preparation,  List<int> cantripsKnown,  List<int> spellsKnown,  List<int> pactSlots,  List<int> pactSlotLevel,  String spellListClassId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassSpellcasting() when $default != null:
return $default(_that.ability,_that.progression,_that.preparation,_that.cantripsKnown,_that.spellsKnown,_that.pactSlots,_that.pactSlotLevel,_that.spellListClassId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Ability ability,  SpellcastingProgression progression,  SpellPreparationMode preparation,  List<int> cantripsKnown,  List<int> spellsKnown,  List<int> pactSlots,  List<int> pactSlotLevel,  String spellListClassId)  $default,) {final _that = this;
switch (_that) {
case _ClassSpellcasting():
return $default(_that.ability,_that.progression,_that.preparation,_that.cantripsKnown,_that.spellsKnown,_that.pactSlots,_that.pactSlotLevel,_that.spellListClassId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Ability ability,  SpellcastingProgression progression,  SpellPreparationMode preparation,  List<int> cantripsKnown,  List<int> spellsKnown,  List<int> pactSlots,  List<int> pactSlotLevel,  String spellListClassId)?  $default,) {final _that = this;
switch (_that) {
case _ClassSpellcasting() when $default != null:
return $default(_that.ability,_that.progression,_that.preparation,_that.cantripsKnown,_that.spellsKnown,_that.pactSlots,_that.pactSlotLevel,_that.spellListClassId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClassSpellcasting implements ClassSpellcasting {
  const _ClassSpellcasting({required this.ability, required this.progression, required this.preparation,  List<int> cantripsKnown = const <int>[],  List<int> spellsKnown = const <int>[],  List<int> pactSlots = const <int>[],  List<int> pactSlotLevel = const <int>[], required this.spellListClassId}): _cantripsKnown = cantripsKnown,_spellsKnown = spellsKnown,_pactSlots = pactSlots,_pactSlotLevel = pactSlotLevel;
  factory _ClassSpellcasting.fromJson(Map<String, dynamic> json) => _$ClassSpellcastingFromJson(json);

@override final  Ability ability;
@override final  SpellcastingProgression progression;
@override final  SpellPreparationMode preparation;
 final  List<int> _cantripsKnown;
@override@JsonKey() List<int> get cantripsKnown {
  if (_cantripsKnown is EqualUnmodifiableListView) return _cantripsKnown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cantripsKnown);
}

 final  List<int> _spellsKnown;
@override@JsonKey() List<int> get spellsKnown {
  if (_spellsKnown is EqualUnmodifiableListView) return _spellsKnown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_spellsKnown);
}

 final  List<int> _pactSlots;
@override@JsonKey() List<int> get pactSlots {
  if (_pactSlots is EqualUnmodifiableListView) return _pactSlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pactSlots);
}

 final  List<int> _pactSlotLevel;
@override@JsonKey() List<int> get pactSlotLevel {
  if (_pactSlotLevel is EqualUnmodifiableListView) return _pactSlotLevel;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pactSlotLevel);
}

@override final  String spellListClassId;

/// Create a copy of ClassSpellcasting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassSpellcastingCopyWith<_ClassSpellcasting> get copyWith => __$ClassSpellcastingCopyWithImpl<_ClassSpellcasting>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClassSpellcastingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassSpellcasting&&(identical(other.ability, ability) || other.ability == ability)&&(identical(other.progression, progression) || other.progression == progression)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&const DeepCollectionEquality().equals(other.cantripsKnown, _cantripsKnown)&&const DeepCollectionEquality().equals(other.spellsKnown, _spellsKnown)&&const DeepCollectionEquality().equals(other.pactSlots, _pactSlots)&&const DeepCollectionEquality().equals(other.pactSlotLevel, _pactSlotLevel)&&(identical(other.spellListClassId, spellListClassId) || other.spellListClassId == spellListClassId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ability,progression,preparation,const DeepCollectionEquality().hash(_cantripsKnown),const DeepCollectionEquality().hash(_spellsKnown),const DeepCollectionEquality().hash(_pactSlots),const DeepCollectionEquality().hash(_pactSlotLevel),spellListClassId);
}

@override
String toString() {
    return 'ClassSpellcasting(ability: $ability, progression: $progression, preparation: $preparation, cantripsKnown: $cantripsKnown, spellsKnown: $spellsKnown, pactSlots: $pactSlots, pactSlotLevel: $pactSlotLevel, spellListClassId: $spellListClassId)';
}


}

/// @nodoc
abstract mixin class _$ClassSpellcastingCopyWith<$Res> implements $ClassSpellcastingCopyWith<$Res> {
  factory _$ClassSpellcastingCopyWith(_ClassSpellcasting value, $Res Function(_ClassSpellcasting) _then) = __$ClassSpellcastingCopyWithImpl;
@override @useResult
$Res call({
 Ability ability, SpellcastingProgression progression, SpellPreparationMode preparation, List<int> cantripsKnown, List<int> spellsKnown, List<int> pactSlots, List<int> pactSlotLevel, String spellListClassId
});




}
/// @nodoc
class __$ClassSpellcastingCopyWithImpl<$Res>
    implements _$ClassSpellcastingCopyWith<$Res> {
  __$ClassSpellcastingCopyWithImpl(this._self, this._then);

  final _ClassSpellcasting _self;
  final $Res Function(_ClassSpellcasting) _then;

/// Create a copy of ClassSpellcasting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ability = null,Object? progression = null,Object? preparation = null,Object? cantripsKnown = null,Object? spellsKnown = null,Object? pactSlots = null,Object? pactSlotLevel = null,Object? spellListClassId = null,}) {
  return _then(_ClassSpellcasting(
ability: null == ability ? _self.ability : ability // ignore: cast_nullable_to_non_nullable
as Ability,progression: null == progression ? _self.progression : progression // ignore: cast_nullable_to_non_nullable
as SpellcastingProgression,preparation: null == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as SpellPreparationMode,cantripsKnown: null == cantripsKnown ? _self._cantripsKnown : cantripsKnown // ignore: cast_nullable_to_non_nullable
as List<int>,spellsKnown: null == spellsKnown ? _self._spellsKnown : spellsKnown // ignore: cast_nullable_to_non_nullable
as List<int>,pactSlots: null == pactSlots ? _self._pactSlots : pactSlots // ignore: cast_nullable_to_non_nullable
as List<int>,pactSlotLevel: null == pactSlotLevel ? _self._pactSlotLevel : pactSlotLevel // ignore: cast_nullable_to_non_nullable
as List<int>,spellListClassId: null == spellListClassId ? _self.spellListClassId : spellListClassId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MulticlassRequirements {

 List<Map<Ability, int>> get anyOf; List<String> get proficienciesGained; int get skillChoicesGained; List<Skill> get skillChoicesFrom;
/// Create a copy of MulticlassRequirements
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MulticlassRequirementsCopyWith<MulticlassRequirements> get copyWith => _$MulticlassRequirementsCopyWithImpl<MulticlassRequirements>(this as MulticlassRequirements, _$identity);

  /// Serializes this MulticlassRequirements to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MulticlassRequirements;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MulticlassRequirements&&const DeepCollectionEquality().equals(other.anyOf, _this.anyOf)&&const DeepCollectionEquality().equals(other.proficienciesGained, _this.proficienciesGained)&&(identical(other.skillChoicesGained, _this.skillChoicesGained) || other.skillChoicesGained == _this.skillChoicesGained)&&const DeepCollectionEquality().equals(other.skillChoicesFrom, _this.skillChoicesFrom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MulticlassRequirements;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.anyOf),const DeepCollectionEquality().hash(_this.proficienciesGained),_this.skillChoicesGained,const DeepCollectionEquality().hash(_this.skillChoicesFrom));
}

@override
String toString() {
  final _this = this as MulticlassRequirements;
  return 'MulticlassRequirements(anyOf: ${_this.anyOf}, proficienciesGained: ${_this.proficienciesGained}, skillChoicesGained: ${_this.skillChoicesGained}, skillChoicesFrom: ${_this.skillChoicesFrom})';
}


}

/// @nodoc
abstract mixin class $MulticlassRequirementsCopyWith<$Res>  {
  factory $MulticlassRequirementsCopyWith(MulticlassRequirements value, $Res Function(MulticlassRequirements) _then) = _$MulticlassRequirementsCopyWithImpl;
@useResult
$Res call({
 List<Map<Ability, int>> anyOf, List<String> proficienciesGained, int skillChoicesGained, List<Skill> skillChoicesFrom
});




}
/// @nodoc
class _$MulticlassRequirementsCopyWithImpl<$Res>
    implements $MulticlassRequirementsCopyWith<$Res> {
  _$MulticlassRequirementsCopyWithImpl(this._self, this._then);

  final MulticlassRequirements _self;
  final $Res Function(MulticlassRequirements) _then;

/// Create a copy of MulticlassRequirements
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? anyOf = null,Object? proficienciesGained = null,Object? skillChoicesGained = null,Object? skillChoicesFrom = null,}) {
  return _then(MulticlassRequirements(
anyOf: null == anyOf ? _self.anyOf : anyOf // ignore: cast_nullable_to_non_nullable
as List<Map<Ability, int>>,proficienciesGained: null == proficienciesGained ? _self.proficienciesGained : proficienciesGained // ignore: cast_nullable_to_non_nullable
as List<String>,skillChoicesGained: null == skillChoicesGained ? _self.skillChoicesGained : skillChoicesGained // ignore: cast_nullable_to_non_nullable
as int,skillChoicesFrom: null == skillChoicesFrom ? _self.skillChoicesFrom : skillChoicesFrom // ignore: cast_nullable_to_non_nullable
as List<Skill>,
  ));
}

}


/// Adds pattern-matching-related methods to [MulticlassRequirements].
extension MulticlassRequirementsPatterns on MulticlassRequirements {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MulticlassRequirements value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MulticlassRequirements() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MulticlassRequirements value)  $default,){
final _that = this;
switch (_that) {
case _MulticlassRequirements():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MulticlassRequirements value)?  $default,){
final _that = this;
switch (_that) {
case _MulticlassRequirements() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Map<Ability, int>> anyOf,  List<String> proficienciesGained,  int skillChoicesGained,  List<Skill> skillChoicesFrom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MulticlassRequirements() when $default != null:
return $default(_that.anyOf,_that.proficienciesGained,_that.skillChoicesGained,_that.skillChoicesFrom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Map<Ability, int>> anyOf,  List<String> proficienciesGained,  int skillChoicesGained,  List<Skill> skillChoicesFrom)  $default,) {final _that = this;
switch (_that) {
case _MulticlassRequirements():
return $default(_that.anyOf,_that.proficienciesGained,_that.skillChoicesGained,_that.skillChoicesFrom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Map<Ability, int>> anyOf,  List<String> proficienciesGained,  int skillChoicesGained,  List<Skill> skillChoicesFrom)?  $default,) {final _that = this;
switch (_that) {
case _MulticlassRequirements() when $default != null:
return $default(_that.anyOf,_that.proficienciesGained,_that.skillChoicesGained,_that.skillChoicesFrom);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MulticlassRequirements implements MulticlassRequirements {
  const _MulticlassRequirements({ List<Map<Ability, int>> anyOf = const <Map<Ability, int>>[],  List<String> proficienciesGained = const <String>[], this.skillChoicesGained = 0,  List<Skill> skillChoicesFrom = const <Skill>[]}): _anyOf = anyOf,_proficienciesGained = proficienciesGained,_skillChoicesFrom = skillChoicesFrom;
  factory _MulticlassRequirements.fromJson(Map<String, dynamic> json) => _$MulticlassRequirementsFromJson(json);

 final  List<Map<Ability, int>> _anyOf;
@override@JsonKey() List<Map<Ability, int>> get anyOf {
  if (_anyOf is EqualUnmodifiableListView) return _anyOf;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_anyOf);
}

 final  List<String> _proficienciesGained;
@override@JsonKey() List<String> get proficienciesGained {
  if (_proficienciesGained is EqualUnmodifiableListView) return _proficienciesGained;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proficienciesGained);
}

@override@JsonKey() final  int skillChoicesGained;
 final  List<Skill> _skillChoicesFrom;
@override@JsonKey() List<Skill> get skillChoicesFrom {
  if (_skillChoicesFrom is EqualUnmodifiableListView) return _skillChoicesFrom;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skillChoicesFrom);
}


/// Create a copy of MulticlassRequirements
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MulticlassRequirementsCopyWith<_MulticlassRequirements> get copyWith => __$MulticlassRequirementsCopyWithImpl<_MulticlassRequirements>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MulticlassRequirementsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MulticlassRequirements&&const DeepCollectionEquality().equals(other.anyOf, _anyOf)&&const DeepCollectionEquality().equals(other.proficienciesGained, _proficienciesGained)&&(identical(other.skillChoicesGained, skillChoicesGained) || other.skillChoicesGained == skillChoicesGained)&&const DeepCollectionEquality().equals(other.skillChoicesFrom, _skillChoicesFrom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_anyOf),const DeepCollectionEquality().hash(_proficienciesGained),skillChoicesGained,const DeepCollectionEquality().hash(_skillChoicesFrom));
}

@override
String toString() {
    return 'MulticlassRequirements(anyOf: $anyOf, proficienciesGained: $proficienciesGained, skillChoicesGained: $skillChoicesGained, skillChoicesFrom: $skillChoicesFrom)';
}


}

/// @nodoc
abstract mixin class _$MulticlassRequirementsCopyWith<$Res> implements $MulticlassRequirementsCopyWith<$Res> {
  factory _$MulticlassRequirementsCopyWith(_MulticlassRequirements value, $Res Function(_MulticlassRequirements) _then) = __$MulticlassRequirementsCopyWithImpl;
@override @useResult
$Res call({
 List<Map<Ability, int>> anyOf, List<String> proficienciesGained, int skillChoicesGained, List<Skill> skillChoicesFrom
});




}
/// @nodoc
class __$MulticlassRequirementsCopyWithImpl<$Res>
    implements _$MulticlassRequirementsCopyWith<$Res> {
  __$MulticlassRequirementsCopyWithImpl(this._self, this._then);

  final _MulticlassRequirements _self;
  final $Res Function(_MulticlassRequirements) _then;

/// Create a copy of MulticlassRequirements
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? anyOf = null,Object? proficienciesGained = null,Object? skillChoicesGained = null,Object? skillChoicesFrom = null,}) {
  return _then(_MulticlassRequirements(
anyOf: null == anyOf ? _self._anyOf : anyOf // ignore: cast_nullable_to_non_nullable
as List<Map<Ability, int>>,proficienciesGained: null == proficienciesGained ? _self._proficienciesGained : proficienciesGained // ignore: cast_nullable_to_non_nullable
as List<String>,skillChoicesGained: null == skillChoicesGained ? _self.skillChoicesGained : skillChoicesGained // ignore: cast_nullable_to_non_nullable
as int,skillChoicesFrom: null == skillChoicesFrom ? _self._skillChoicesFrom : skillChoicesFrom // ignore: cast_nullable_to_non_nullable
as List<Skill>,
  ));
}


}


/// @nodoc
mixin _$EquipmentGrant {

 String get itemRef; int get qty;
/// Create a copy of EquipmentGrant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquipmentGrantCopyWith<EquipmentGrant> get copyWith => _$EquipmentGrantCopyWithImpl<EquipmentGrant>(this as EquipmentGrant, _$identity);

  /// Serializes this EquipmentGrant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EquipmentGrant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquipmentGrant&&(identical(other.itemRef, _this.itemRef) || other.itemRef == _this.itemRef)&&(identical(other.qty, _this.qty) || other.qty == _this.qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EquipmentGrant;
  return Object.hash(runtimeType,_this.itemRef,_this.qty);
}

@override
String toString() {
  final _this = this as EquipmentGrant;
  return 'EquipmentGrant(itemRef: ${_this.itemRef}, qty: ${_this.qty})';
}


}

/// @nodoc
abstract mixin class $EquipmentGrantCopyWith<$Res>  {
  factory $EquipmentGrantCopyWith(EquipmentGrant value, $Res Function(EquipmentGrant) _then) = _$EquipmentGrantCopyWithImpl;
@useResult
$Res call({
 String itemRef, int qty
});




}
/// @nodoc
class _$EquipmentGrantCopyWithImpl<$Res>
    implements $EquipmentGrantCopyWith<$Res> {
  _$EquipmentGrantCopyWithImpl(this._self, this._then);

  final EquipmentGrant _self;
  final $Res Function(EquipmentGrant) _then;

/// Create a copy of EquipmentGrant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemRef = null,Object? qty = null,}) {
  return _then(EquipmentGrant(
itemRef: null == itemRef ? _self.itemRef : itemRef // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [EquipmentGrant].
extension EquipmentGrantPatterns on EquipmentGrant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquipmentGrant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquipmentGrant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquipmentGrant value)  $default,){
final _that = this;
switch (_that) {
case _EquipmentGrant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquipmentGrant value)?  $default,){
final _that = this;
switch (_that) {
case _EquipmentGrant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemRef,  int qty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquipmentGrant() when $default != null:
return $default(_that.itemRef,_that.qty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemRef,  int qty)  $default,) {final _that = this;
switch (_that) {
case _EquipmentGrant():
return $default(_that.itemRef,_that.qty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemRef,  int qty)?  $default,) {final _that = this;
switch (_that) {
case _EquipmentGrant() when $default != null:
return $default(_that.itemRef,_that.qty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EquipmentGrant implements EquipmentGrant {
  const _EquipmentGrant({required this.itemRef, this.qty = 1});
  factory _EquipmentGrant.fromJson(Map<String, dynamic> json) => _$EquipmentGrantFromJson(json);

@override final  String itemRef;
@override@JsonKey() final  int qty;

/// Create a copy of EquipmentGrant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquipmentGrantCopyWith<_EquipmentGrant> get copyWith => __$EquipmentGrantCopyWithImpl<_EquipmentGrant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EquipmentGrantToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquipmentGrant&&(identical(other.itemRef, itemRef) || other.itemRef == itemRef)&&(identical(other.qty, qty) || other.qty == qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itemRef,qty);
}

@override
String toString() {
    return 'EquipmentGrant(itemRef: $itemRef, qty: $qty)';
}


}

/// @nodoc
abstract mixin class _$EquipmentGrantCopyWith<$Res> implements $EquipmentGrantCopyWith<$Res> {
  factory _$EquipmentGrantCopyWith(_EquipmentGrant value, $Res Function(_EquipmentGrant) _then) = __$EquipmentGrantCopyWithImpl;
@override @useResult
$Res call({
 String itemRef, int qty
});




}
/// @nodoc
class __$EquipmentGrantCopyWithImpl<$Res>
    implements _$EquipmentGrantCopyWith<$Res> {
  __$EquipmentGrantCopyWithImpl(this._self, this._then);

  final _EquipmentGrant _self;
  final $Res Function(_EquipmentGrant) _then;

/// Create a copy of EquipmentGrant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemRef = null,Object? qty = null,}) {
  return _then(_EquipmentGrant(
itemRef: null == itemRef ? _self.itemRef : itemRef // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$EquipmentChoiceOption {

 String get labelPtBr; List<EquipmentGrant> get items;
/// Create a copy of EquipmentChoiceOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquipmentChoiceOptionCopyWith<EquipmentChoiceOption> get copyWith => _$EquipmentChoiceOptionCopyWithImpl<EquipmentChoiceOption>(this as EquipmentChoiceOption, _$identity);

  /// Serializes this EquipmentChoiceOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EquipmentChoiceOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquipmentChoiceOption&&(identical(other.labelPtBr, _this.labelPtBr) || other.labelPtBr == _this.labelPtBr)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EquipmentChoiceOption;
  return Object.hash(runtimeType,_this.labelPtBr,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as EquipmentChoiceOption;
  return 'EquipmentChoiceOption(labelPtBr: ${_this.labelPtBr}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $EquipmentChoiceOptionCopyWith<$Res>  {
  factory $EquipmentChoiceOptionCopyWith(EquipmentChoiceOption value, $Res Function(EquipmentChoiceOption) _then) = _$EquipmentChoiceOptionCopyWithImpl;
@useResult
$Res call({
 String labelPtBr, List<EquipmentGrant> items
});




}
/// @nodoc
class _$EquipmentChoiceOptionCopyWithImpl<$Res>
    implements $EquipmentChoiceOptionCopyWith<$Res> {
  _$EquipmentChoiceOptionCopyWithImpl(this._self, this._then);

  final EquipmentChoiceOption _self;
  final $Res Function(EquipmentChoiceOption) _then;

/// Create a copy of EquipmentChoiceOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? labelPtBr = null,Object? items = null,}) {
  return _then(EquipmentChoiceOption(
labelPtBr: null == labelPtBr ? _self.labelPtBr : labelPtBr // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,
  ));
}

}


/// Adds pattern-matching-related methods to [EquipmentChoiceOption].
extension EquipmentChoiceOptionPatterns on EquipmentChoiceOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquipmentChoiceOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquipmentChoiceOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquipmentChoiceOption value)  $default,){
final _that = this;
switch (_that) {
case _EquipmentChoiceOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquipmentChoiceOption value)?  $default,){
final _that = this;
switch (_that) {
case _EquipmentChoiceOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String labelPtBr,  List<EquipmentGrant> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquipmentChoiceOption() when $default != null:
return $default(_that.labelPtBr,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String labelPtBr,  List<EquipmentGrant> items)  $default,) {final _that = this;
switch (_that) {
case _EquipmentChoiceOption():
return $default(_that.labelPtBr,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String labelPtBr,  List<EquipmentGrant> items)?  $default,) {final _that = this;
switch (_that) {
case _EquipmentChoiceOption() when $default != null:
return $default(_that.labelPtBr,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EquipmentChoiceOption implements EquipmentChoiceOption {
  const _EquipmentChoiceOption({required this.labelPtBr,  List<EquipmentGrant> items = const <EquipmentGrant>[]}): _items = items;
  factory _EquipmentChoiceOption.fromJson(Map<String, dynamic> json) => _$EquipmentChoiceOptionFromJson(json);

@override final  String labelPtBr;
 final  List<EquipmentGrant> _items;
@override@JsonKey() List<EquipmentGrant> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of EquipmentChoiceOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquipmentChoiceOptionCopyWith<_EquipmentChoiceOption> get copyWith => __$EquipmentChoiceOptionCopyWithImpl<_EquipmentChoiceOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EquipmentChoiceOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquipmentChoiceOption&&(identical(other.labelPtBr, labelPtBr) || other.labelPtBr == labelPtBr)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,labelPtBr,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'EquipmentChoiceOption(labelPtBr: $labelPtBr, items: $items)';
}


}

/// @nodoc
abstract mixin class _$EquipmentChoiceOptionCopyWith<$Res> implements $EquipmentChoiceOptionCopyWith<$Res> {
  factory _$EquipmentChoiceOptionCopyWith(_EquipmentChoiceOption value, $Res Function(_EquipmentChoiceOption) _then) = __$EquipmentChoiceOptionCopyWithImpl;
@override @useResult
$Res call({
 String labelPtBr, List<EquipmentGrant> items
});




}
/// @nodoc
class __$EquipmentChoiceOptionCopyWithImpl<$Res>
    implements _$EquipmentChoiceOptionCopyWith<$Res> {
  __$EquipmentChoiceOptionCopyWithImpl(this._self, this._then);

  final _EquipmentChoiceOption _self;
  final $Res Function(_EquipmentChoiceOption) _then;

/// Create a copy of EquipmentChoiceOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? labelPtBr = null,Object? items = null,}) {
  return _then(_EquipmentChoiceOption(
labelPtBr: null == labelPtBr ? _self.labelPtBr : labelPtBr // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,
  ));
}


}


/// @nodoc
mixin _$EquipmentChoiceGroup {

 String get key; String get promptPtBr; List<EquipmentChoiceOption> get options;
/// Create a copy of EquipmentChoiceGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquipmentChoiceGroupCopyWith<EquipmentChoiceGroup> get copyWith => _$EquipmentChoiceGroupCopyWithImpl<EquipmentChoiceGroup>(this as EquipmentChoiceGroup, _$identity);

  /// Serializes this EquipmentChoiceGroup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EquipmentChoiceGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquipmentChoiceGroup&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.promptPtBr, _this.promptPtBr) || other.promptPtBr == _this.promptPtBr)&&const DeepCollectionEquality().equals(other.options, _this.options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EquipmentChoiceGroup;
  return Object.hash(runtimeType,_this.key,_this.promptPtBr,const DeepCollectionEquality().hash(_this.options));
}

@override
String toString() {
  final _this = this as EquipmentChoiceGroup;
  return 'EquipmentChoiceGroup(key: ${_this.key}, promptPtBr: ${_this.promptPtBr}, options: ${_this.options})';
}


}

/// @nodoc
abstract mixin class $EquipmentChoiceGroupCopyWith<$Res>  {
  factory $EquipmentChoiceGroupCopyWith(EquipmentChoiceGroup value, $Res Function(EquipmentChoiceGroup) _then) = _$EquipmentChoiceGroupCopyWithImpl;
@useResult
$Res call({
 String key, String promptPtBr, List<EquipmentChoiceOption> options
});




}
/// @nodoc
class _$EquipmentChoiceGroupCopyWithImpl<$Res>
    implements $EquipmentChoiceGroupCopyWith<$Res> {
  _$EquipmentChoiceGroupCopyWithImpl(this._self, this._then);

  final EquipmentChoiceGroup _self;
  final $Res Function(EquipmentChoiceGroup) _then;

/// Create a copy of EquipmentChoiceGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? promptPtBr = null,Object? options = null,}) {
  return _then(EquipmentChoiceGroup(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,promptPtBr: null == promptPtBr ? _self.promptPtBr : promptPtBr // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<EquipmentChoiceOption>,
  ));
}

}


/// Adds pattern-matching-related methods to [EquipmentChoiceGroup].
extension EquipmentChoiceGroupPatterns on EquipmentChoiceGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquipmentChoiceGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquipmentChoiceGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquipmentChoiceGroup value)  $default,){
final _that = this;
switch (_that) {
case _EquipmentChoiceGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquipmentChoiceGroup value)?  $default,){
final _that = this;
switch (_that) {
case _EquipmentChoiceGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String promptPtBr,  List<EquipmentChoiceOption> options)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquipmentChoiceGroup() when $default != null:
return $default(_that.key,_that.promptPtBr,_that.options);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String promptPtBr,  List<EquipmentChoiceOption> options)  $default,) {final _that = this;
switch (_that) {
case _EquipmentChoiceGroup():
return $default(_that.key,_that.promptPtBr,_that.options);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String promptPtBr,  List<EquipmentChoiceOption> options)?  $default,) {final _that = this;
switch (_that) {
case _EquipmentChoiceGroup() when $default != null:
return $default(_that.key,_that.promptPtBr,_that.options);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EquipmentChoiceGroup implements EquipmentChoiceGroup {
  const _EquipmentChoiceGroup({required this.key, required this.promptPtBr,  List<EquipmentChoiceOption> options = const <EquipmentChoiceOption>[]}): _options = options;
  factory _EquipmentChoiceGroup.fromJson(Map<String, dynamic> json) => _$EquipmentChoiceGroupFromJson(json);

@override final  String key;
@override final  String promptPtBr;
 final  List<EquipmentChoiceOption> _options;
@override@JsonKey() List<EquipmentChoiceOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}


/// Create a copy of EquipmentChoiceGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquipmentChoiceGroupCopyWith<_EquipmentChoiceGroup> get copyWith => __$EquipmentChoiceGroupCopyWithImpl<_EquipmentChoiceGroup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EquipmentChoiceGroupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquipmentChoiceGroup&&(identical(other.key, key) || other.key == key)&&(identical(other.promptPtBr, promptPtBr) || other.promptPtBr == promptPtBr)&&const DeepCollectionEquality().equals(other.options, _options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,promptPtBr,const DeepCollectionEquality().hash(_options));
}

@override
String toString() {
    return 'EquipmentChoiceGroup(key: $key, promptPtBr: $promptPtBr, options: $options)';
}


}

/// @nodoc
abstract mixin class _$EquipmentChoiceGroupCopyWith<$Res> implements $EquipmentChoiceGroupCopyWith<$Res> {
  factory _$EquipmentChoiceGroupCopyWith(_EquipmentChoiceGroup value, $Res Function(_EquipmentChoiceGroup) _then) = __$EquipmentChoiceGroupCopyWithImpl;
@override @useResult
$Res call({
 String key, String promptPtBr, List<EquipmentChoiceOption> options
});




}
/// @nodoc
class __$EquipmentChoiceGroupCopyWithImpl<$Res>
    implements _$EquipmentChoiceGroupCopyWith<$Res> {
  __$EquipmentChoiceGroupCopyWithImpl(this._self, this._then);

  final _EquipmentChoiceGroup _self;
  final $Res Function(_EquipmentChoiceGroup) _then;

/// Create a copy of EquipmentChoiceGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? promptPtBr = null,Object? options = null,}) {
  return _then(_EquipmentChoiceGroup(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,promptPtBr: null == promptPtBr ? _self.promptPtBr : promptPtBr // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<EquipmentChoiceOption>,
  ));
}


}


/// @nodoc
mixin _$SubclassEntry {

 String get id; String get classId; String get source; LocalizedText get name; LocalizedText get description; Map<int, List<FeatureEntry>> get featuresByLevel; List<String> get bonusProficiencies; Map<int, List<String>> get alwaysPreparedSpellsByLevel;
/// Create a copy of SubclassEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubclassEntryCopyWith<SubclassEntry> get copyWith => _$SubclassEntryCopyWithImpl<SubclassEntry>(this as SubclassEntry, _$identity);

  /// Serializes this SubclassEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubclassEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubclassEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.classId, _this.classId) || other.classId == _this.classId)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.featuresByLevel, _this.featuresByLevel)&&const DeepCollectionEquality().equals(other.bonusProficiencies, _this.bonusProficiencies)&&const DeepCollectionEquality().equals(other.alwaysPreparedSpellsByLevel, _this.alwaysPreparedSpellsByLevel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubclassEntry;
  return Object.hash(runtimeType,_this.id,_this.classId,_this.source,_this.name,_this.description,const DeepCollectionEquality().hash(_this.featuresByLevel),const DeepCollectionEquality().hash(_this.bonusProficiencies),const DeepCollectionEquality().hash(_this.alwaysPreparedSpellsByLevel));
}

@override
String toString() {
  final _this = this as SubclassEntry;
  return 'SubclassEntry(id: ${_this.id}, classId: ${_this.classId}, source: ${_this.source}, name: ${_this.name}, description: ${_this.description}, featuresByLevel: ${_this.featuresByLevel}, bonusProficiencies: ${_this.bonusProficiencies}, alwaysPreparedSpellsByLevel: ${_this.alwaysPreparedSpellsByLevel})';
}


}

/// @nodoc
abstract mixin class $SubclassEntryCopyWith<$Res>  {
  factory $SubclassEntryCopyWith(SubclassEntry value, $Res Function(SubclassEntry) _then) = _$SubclassEntryCopyWithImpl;
@useResult
$Res call({
 String id, String classId, String source, LocalizedText name, LocalizedText description, Map<int, List<FeatureEntry>> featuresByLevel, List<String> bonusProficiencies, Map<int, List<String>> alwaysPreparedSpellsByLevel
});




}
/// @nodoc
class _$SubclassEntryCopyWithImpl<$Res>
    implements $SubclassEntryCopyWith<$Res> {
  _$SubclassEntryCopyWithImpl(this._self, this._then);

  final SubclassEntry _self;
  final $Res Function(SubclassEntry) _then;

/// Create a copy of SubclassEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? classId = null,Object? source = null,Object? name = null,Object? description = null,Object? featuresByLevel = null,Object? bonusProficiencies = null,Object? alwaysPreparedSpellsByLevel = null,}) {
  return _then(SubclassEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,classId: null == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,featuresByLevel: null == featuresByLevel ? _self.featuresByLevel : featuresByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<FeatureEntry>>,bonusProficiencies: null == bonusProficiencies ? _self.bonusProficiencies : bonusProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,alwaysPreparedSpellsByLevel: null == alwaysPreparedSpellsByLevel ? _self.alwaysPreparedSpellsByLevel : alwaysPreparedSpellsByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [SubclassEntry].
extension SubclassEntryPatterns on SubclassEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubclassEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubclassEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubclassEntry value)  $default,){
final _that = this;
switch (_that) {
case _SubclassEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubclassEntry value)?  $default,){
final _that = this;
switch (_that) {
case _SubclassEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String classId,  String source,  LocalizedText name,  LocalizedText description,  Map<int, List<FeatureEntry>> featuresByLevel,  List<String> bonusProficiencies,  Map<int, List<String>> alwaysPreparedSpellsByLevel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubclassEntry() when $default != null:
return $default(_that.id,_that.classId,_that.source,_that.name,_that.description,_that.featuresByLevel,_that.bonusProficiencies,_that.alwaysPreparedSpellsByLevel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String classId,  String source,  LocalizedText name,  LocalizedText description,  Map<int, List<FeatureEntry>> featuresByLevel,  List<String> bonusProficiencies,  Map<int, List<String>> alwaysPreparedSpellsByLevel)  $default,) {final _that = this;
switch (_that) {
case _SubclassEntry():
return $default(_that.id,_that.classId,_that.source,_that.name,_that.description,_that.featuresByLevel,_that.bonusProficiencies,_that.alwaysPreparedSpellsByLevel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String classId,  String source,  LocalizedText name,  LocalizedText description,  Map<int, List<FeatureEntry>> featuresByLevel,  List<String> bonusProficiencies,  Map<int, List<String>> alwaysPreparedSpellsByLevel)?  $default,) {final _that = this;
switch (_that) {
case _SubclassEntry() when $default != null:
return $default(_that.id,_that.classId,_that.source,_that.name,_that.description,_that.featuresByLevel,_that.bonusProficiencies,_that.alwaysPreparedSpellsByLevel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubclassEntry implements SubclassEntry {
  const _SubclassEntry({required this.id, required this.classId, required this.source, required this.name, required this.description,  Map<int, List<FeatureEntry>> featuresByLevel = const <int, List<FeatureEntry>>{},  List<String> bonusProficiencies = const <String>[],  Map<int, List<String>> alwaysPreparedSpellsByLevel = const <int, List<String>>{}}): _featuresByLevel = featuresByLevel,_bonusProficiencies = bonusProficiencies,_alwaysPreparedSpellsByLevel = alwaysPreparedSpellsByLevel;
  factory _SubclassEntry.fromJson(Map<String, dynamic> json) => _$SubclassEntryFromJson(json);

@override final  String id;
@override final  String classId;
@override final  String source;
@override final  LocalizedText name;
@override final  LocalizedText description;
 final  Map<int, List<FeatureEntry>> _featuresByLevel;
@override@JsonKey() Map<int, List<FeatureEntry>> get featuresByLevel {
  if (_featuresByLevel is EqualUnmodifiableMapView) return _featuresByLevel;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_featuresByLevel);
}

 final  List<String> _bonusProficiencies;
@override@JsonKey() List<String> get bonusProficiencies {
  if (_bonusProficiencies is EqualUnmodifiableListView) return _bonusProficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bonusProficiencies);
}

 final  Map<int, List<String>> _alwaysPreparedSpellsByLevel;
@override@JsonKey() Map<int, List<String>> get alwaysPreparedSpellsByLevel {
  if (_alwaysPreparedSpellsByLevel is EqualUnmodifiableMapView) return _alwaysPreparedSpellsByLevel;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_alwaysPreparedSpellsByLevel);
}


/// Create a copy of SubclassEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubclassEntryCopyWith<_SubclassEntry> get copyWith => __$SubclassEntryCopyWithImpl<_SubclassEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubclassEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubclassEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.classId, classId) || other.classId == classId)&&(identical(other.source, source) || other.source == source)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.featuresByLevel, _featuresByLevel)&&const DeepCollectionEquality().equals(other.bonusProficiencies, _bonusProficiencies)&&const DeepCollectionEquality().equals(other.alwaysPreparedSpellsByLevel, _alwaysPreparedSpellsByLevel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,classId,source,name,description,const DeepCollectionEquality().hash(_featuresByLevel),const DeepCollectionEquality().hash(_bonusProficiencies),const DeepCollectionEquality().hash(_alwaysPreparedSpellsByLevel));
}

@override
String toString() {
    return 'SubclassEntry(id: $id, classId: $classId, source: $source, name: $name, description: $description, featuresByLevel: $featuresByLevel, bonusProficiencies: $bonusProficiencies, alwaysPreparedSpellsByLevel: $alwaysPreparedSpellsByLevel)';
}


}

/// @nodoc
abstract mixin class _$SubclassEntryCopyWith<$Res> implements $SubclassEntryCopyWith<$Res> {
  factory _$SubclassEntryCopyWith(_SubclassEntry value, $Res Function(_SubclassEntry) _then) = __$SubclassEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String classId, String source, LocalizedText name, LocalizedText description, Map<int, List<FeatureEntry>> featuresByLevel, List<String> bonusProficiencies, Map<int, List<String>> alwaysPreparedSpellsByLevel
});




}
/// @nodoc
class __$SubclassEntryCopyWithImpl<$Res>
    implements _$SubclassEntryCopyWith<$Res> {
  __$SubclassEntryCopyWithImpl(this._self, this._then);

  final _SubclassEntry _self;
  final $Res Function(_SubclassEntry) _then;

/// Create a copy of SubclassEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? classId = null,Object? source = null,Object? name = null,Object? description = null,Object? featuresByLevel = null,Object? bonusProficiencies = null,Object? alwaysPreparedSpellsByLevel = null,}) {
  return _then(_SubclassEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,classId: null == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,featuresByLevel: null == featuresByLevel ? _self._featuresByLevel : featuresByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<FeatureEntry>>,bonusProficiencies: null == bonusProficiencies ? _self._bonusProficiencies : bonusProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,alwaysPreparedSpellsByLevel: null == alwaysPreparedSpellsByLevel ? _self._alwaysPreparedSpellsByLevel : alwaysPreparedSpellsByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,
  ));
}


}


/// @nodoc
mixin _$ClassEntry {

 String get id; String get source; bool get isCustom; LocalizedText get name; LocalizedText get description; int get hitDie; List<Ability> get primaryAbilities; List<Ability> get savingThrows; List<String> get armorProficiencies; List<String> get weaponProficiencies; List<String> get toolProficiencies; int get toolChoicesCount; String? get toolChoicesNote; int get skillChoicesCount; List<Skill> get skillChoicesFrom; int get subclassLevel; String get startingGoldDice; int get startingGoldAverageGp; List<EquipmentGrant> get startingEquipmentFixed; List<EquipmentChoiceGroup> get startingEquipmentChoices; MulticlassRequirements get multiclass; ClassSpellcasting? get spellcasting; List<int> get asiLevels; Map<int, List<FeatureEntry>> get featuresByLevel; List<SubclassEntry> get subclasses;
/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassEntryCopyWith<ClassEntry> get copyWith => _$ClassEntryCopyWithImpl<ClassEntry>(this as ClassEntry, _$identity);

  /// Serializes this ClassEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClassEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.isCustom, _this.isCustom) || other.isCustom == _this.isCustom)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.hitDie, _this.hitDie) || other.hitDie == _this.hitDie)&&const DeepCollectionEquality().equals(other.primaryAbilities, _this.primaryAbilities)&&const DeepCollectionEquality().equals(other.savingThrows, _this.savingThrows)&&const DeepCollectionEquality().equals(other.armorProficiencies, _this.armorProficiencies)&&const DeepCollectionEquality().equals(other.weaponProficiencies, _this.weaponProficiencies)&&const DeepCollectionEquality().equals(other.toolProficiencies, _this.toolProficiencies)&&(identical(other.toolChoicesCount, _this.toolChoicesCount) || other.toolChoicesCount == _this.toolChoicesCount)&&(identical(other.toolChoicesNote, _this.toolChoicesNote) || other.toolChoicesNote == _this.toolChoicesNote)&&(identical(other.skillChoicesCount, _this.skillChoicesCount) || other.skillChoicesCount == _this.skillChoicesCount)&&const DeepCollectionEquality().equals(other.skillChoicesFrom, _this.skillChoicesFrom)&&(identical(other.subclassLevel, _this.subclassLevel) || other.subclassLevel == _this.subclassLevel)&&(identical(other.startingGoldDice, _this.startingGoldDice) || other.startingGoldDice == _this.startingGoldDice)&&(identical(other.startingGoldAverageGp, _this.startingGoldAverageGp) || other.startingGoldAverageGp == _this.startingGoldAverageGp)&&const DeepCollectionEquality().equals(other.startingEquipmentFixed, _this.startingEquipmentFixed)&&const DeepCollectionEquality().equals(other.startingEquipmentChoices, _this.startingEquipmentChoices)&&(identical(other.multiclass, _this.multiclass) || other.multiclass == _this.multiclass)&&(identical(other.spellcasting, _this.spellcasting) || other.spellcasting == _this.spellcasting)&&const DeepCollectionEquality().equals(other.asiLevels, _this.asiLevels)&&const DeepCollectionEquality().equals(other.featuresByLevel, _this.featuresByLevel)&&const DeepCollectionEquality().equals(other.subclasses, _this.subclasses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClassEntry;
  return Object.hashAll([runtimeType,_this.id,_this.source,_this.isCustom,_this.name,_this.description,_this.hitDie,const DeepCollectionEquality().hash(_this.primaryAbilities),const DeepCollectionEquality().hash(_this.savingThrows),const DeepCollectionEquality().hash(_this.armorProficiencies),const DeepCollectionEquality().hash(_this.weaponProficiencies),const DeepCollectionEquality().hash(_this.toolProficiencies),_this.toolChoicesCount,_this.toolChoicesNote,_this.skillChoicesCount,const DeepCollectionEquality().hash(_this.skillChoicesFrom),_this.subclassLevel,_this.startingGoldDice,_this.startingGoldAverageGp,const DeepCollectionEquality().hash(_this.startingEquipmentFixed),const DeepCollectionEquality().hash(_this.startingEquipmentChoices),_this.multiclass,_this.spellcasting,const DeepCollectionEquality().hash(_this.asiLevels),const DeepCollectionEquality().hash(_this.featuresByLevel),const DeepCollectionEquality().hash(_this.subclasses)]);
}

@override
String toString() {
  final _this = this as ClassEntry;
  return 'ClassEntry(id: ${_this.id}, source: ${_this.source}, isCustom: ${_this.isCustom}, name: ${_this.name}, description: ${_this.description}, hitDie: ${_this.hitDie}, primaryAbilities: ${_this.primaryAbilities}, savingThrows: ${_this.savingThrows}, armorProficiencies: ${_this.armorProficiencies}, weaponProficiencies: ${_this.weaponProficiencies}, toolProficiencies: ${_this.toolProficiencies}, toolChoicesCount: ${_this.toolChoicesCount}, toolChoicesNote: ${_this.toolChoicesNote}, skillChoicesCount: ${_this.skillChoicesCount}, skillChoicesFrom: ${_this.skillChoicesFrom}, subclassLevel: ${_this.subclassLevel}, startingGoldDice: ${_this.startingGoldDice}, startingGoldAverageGp: ${_this.startingGoldAverageGp}, startingEquipmentFixed: ${_this.startingEquipmentFixed}, startingEquipmentChoices: ${_this.startingEquipmentChoices}, multiclass: ${_this.multiclass}, spellcasting: ${_this.spellcasting}, asiLevels: ${_this.asiLevels}, featuresByLevel: ${_this.featuresByLevel}, subclasses: ${_this.subclasses})';
}


}

/// @nodoc
abstract mixin class $ClassEntryCopyWith<$Res>  {
  factory $ClassEntryCopyWith(ClassEntry value, $Res Function(ClassEntry) _then) = _$ClassEntryCopyWithImpl;
@useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, LocalizedText description, int hitDie, List<Ability> primaryAbilities, List<Ability> savingThrows, List<String> armorProficiencies, List<String> weaponProficiencies, List<String> toolProficiencies, int toolChoicesCount, String? toolChoicesNote, int skillChoicesCount, List<Skill> skillChoicesFrom, int subclassLevel, String startingGoldDice, int startingGoldAverageGp, List<EquipmentGrant> startingEquipmentFixed, List<EquipmentChoiceGroup> startingEquipmentChoices, MulticlassRequirements multiclass, ClassSpellcasting? spellcasting, List<int> asiLevels, Map<int, List<FeatureEntry>> featuresByLevel, List<SubclassEntry> subclasses
});


$MulticlassRequirementsCopyWith<$Res> get multiclass;$ClassSpellcastingCopyWith<$Res>? get spellcasting;

}
/// @nodoc
class _$ClassEntryCopyWithImpl<$Res>
    implements $ClassEntryCopyWith<$Res> {
  _$ClassEntryCopyWithImpl(this._self, this._then);

  final ClassEntry _self;
  final $Res Function(ClassEntry) _then;

/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? description = null,Object? hitDie = null,Object? primaryAbilities = null,Object? savingThrows = null,Object? armorProficiencies = null,Object? weaponProficiencies = null,Object? toolProficiencies = null,Object? toolChoicesCount = null,Object? toolChoicesNote = freezed,Object? skillChoicesCount = null,Object? skillChoicesFrom = null,Object? subclassLevel = null,Object? startingGoldDice = null,Object? startingGoldAverageGp = null,Object? startingEquipmentFixed = null,Object? startingEquipmentChoices = null,Object? multiclass = null,Object? spellcasting = freezed,Object? asiLevels = null,Object? featuresByLevel = null,Object? subclasses = null,}) {
  return _then(ClassEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,hitDie: null == hitDie ? _self.hitDie : hitDie // ignore: cast_nullable_to_non_nullable
as int,primaryAbilities: null == primaryAbilities ? _self.primaryAbilities : primaryAbilities // ignore: cast_nullable_to_non_nullable
as List<Ability>,savingThrows: null == savingThrows ? _self.savingThrows : savingThrows // ignore: cast_nullable_to_non_nullable
as List<Ability>,armorProficiencies: null == armorProficiencies ? _self.armorProficiencies : armorProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,weaponProficiencies: null == weaponProficiencies ? _self.weaponProficiencies : weaponProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,toolProficiencies: null == toolProficiencies ? _self.toolProficiencies : toolProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,toolChoicesCount: null == toolChoicesCount ? _self.toolChoicesCount : toolChoicesCount // ignore: cast_nullable_to_non_nullable
as int,toolChoicesNote: freezed == toolChoicesNote ? _self.toolChoicesNote : toolChoicesNote // ignore: cast_nullable_to_non_nullable
as String?,skillChoicesCount: null == skillChoicesCount ? _self.skillChoicesCount : skillChoicesCount // ignore: cast_nullable_to_non_nullable
as int,skillChoicesFrom: null == skillChoicesFrom ? _self.skillChoicesFrom : skillChoicesFrom // ignore: cast_nullable_to_non_nullable
as List<Skill>,subclassLevel: null == subclassLevel ? _self.subclassLevel : subclassLevel // ignore: cast_nullable_to_non_nullable
as int,startingGoldDice: null == startingGoldDice ? _self.startingGoldDice : startingGoldDice // ignore: cast_nullable_to_non_nullable
as String,startingGoldAverageGp: null == startingGoldAverageGp ? _self.startingGoldAverageGp : startingGoldAverageGp // ignore: cast_nullable_to_non_nullable
as int,startingEquipmentFixed: null == startingEquipmentFixed ? _self.startingEquipmentFixed : startingEquipmentFixed // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,startingEquipmentChoices: null == startingEquipmentChoices ? _self.startingEquipmentChoices : startingEquipmentChoices // ignore: cast_nullable_to_non_nullable
as List<EquipmentChoiceGroup>,multiclass: null == multiclass ? _self.multiclass : multiclass // ignore: cast_nullable_to_non_nullable
as MulticlassRequirements,spellcasting: freezed == spellcasting ? _self.spellcasting : spellcasting // ignore: cast_nullable_to_non_nullable
as ClassSpellcasting?,asiLevels: null == asiLevels ? _self.asiLevels : asiLevels // ignore: cast_nullable_to_non_nullable
as List<int>,featuresByLevel: null == featuresByLevel ? _self.featuresByLevel : featuresByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<FeatureEntry>>,subclasses: null == subclasses ? _self.subclasses : subclasses // ignore: cast_nullable_to_non_nullable
as List<SubclassEntry>,
  ));
}
/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MulticlassRequirementsCopyWith<$Res> get multiclass {
  
  return $MulticlassRequirementsCopyWith<$Res>(_self.multiclass, (value) {
    return _then(_self.copyWith(multiclass: value));
  });
}/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClassSpellcastingCopyWith<$Res>? get spellcasting {
    if (_self.spellcasting == null) {
    return null;
  }

  return $ClassSpellcastingCopyWith<$Res>(_self.spellcasting!, (value) {
    return _then(_self.copyWith(spellcasting: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClassEntry].
extension ClassEntryPatterns on ClassEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassEntry value)  $default,){
final _that = this;
switch (_that) {
case _ClassEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ClassEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  int hitDie,  List<Ability> primaryAbilities,  List<Ability> savingThrows,  List<String> armorProficiencies,  List<String> weaponProficiencies,  List<String> toolProficiencies,  int toolChoicesCount,  String? toolChoicesNote,  int skillChoicesCount,  List<Skill> skillChoicesFrom,  int subclassLevel,  String startingGoldDice,  int startingGoldAverageGp,  List<EquipmentGrant> startingEquipmentFixed,  List<EquipmentChoiceGroup> startingEquipmentChoices,  MulticlassRequirements multiclass,  ClassSpellcasting? spellcasting,  List<int> asiLevels,  Map<int, List<FeatureEntry>> featuresByLevel,  List<SubclassEntry> subclasses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.hitDie,_that.primaryAbilities,_that.savingThrows,_that.armorProficiencies,_that.weaponProficiencies,_that.toolProficiencies,_that.toolChoicesCount,_that.toolChoicesNote,_that.skillChoicesCount,_that.skillChoicesFrom,_that.subclassLevel,_that.startingGoldDice,_that.startingGoldAverageGp,_that.startingEquipmentFixed,_that.startingEquipmentChoices,_that.multiclass,_that.spellcasting,_that.asiLevels,_that.featuresByLevel,_that.subclasses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  int hitDie,  List<Ability> primaryAbilities,  List<Ability> savingThrows,  List<String> armorProficiencies,  List<String> weaponProficiencies,  List<String> toolProficiencies,  int toolChoicesCount,  String? toolChoicesNote,  int skillChoicesCount,  List<Skill> skillChoicesFrom,  int subclassLevel,  String startingGoldDice,  int startingGoldAverageGp,  List<EquipmentGrant> startingEquipmentFixed,  List<EquipmentChoiceGroup> startingEquipmentChoices,  MulticlassRequirements multiclass,  ClassSpellcasting? spellcasting,  List<int> asiLevels,  Map<int, List<FeatureEntry>> featuresByLevel,  List<SubclassEntry> subclasses)  $default,) {final _that = this;
switch (_that) {
case _ClassEntry():
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.hitDie,_that.primaryAbilities,_that.savingThrows,_that.armorProficiencies,_that.weaponProficiencies,_that.toolProficiencies,_that.toolChoicesCount,_that.toolChoicesNote,_that.skillChoicesCount,_that.skillChoicesFrom,_that.subclassLevel,_that.startingGoldDice,_that.startingGoldAverageGp,_that.startingEquipmentFixed,_that.startingEquipmentChoices,_that.multiclass,_that.spellcasting,_that.asiLevels,_that.featuresByLevel,_that.subclasses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String source,  bool isCustom,  LocalizedText name,  LocalizedText description,  int hitDie,  List<Ability> primaryAbilities,  List<Ability> savingThrows,  List<String> armorProficiencies,  List<String> weaponProficiencies,  List<String> toolProficiencies,  int toolChoicesCount,  String? toolChoicesNote,  int skillChoicesCount,  List<Skill> skillChoicesFrom,  int subclassLevel,  String startingGoldDice,  int startingGoldAverageGp,  List<EquipmentGrant> startingEquipmentFixed,  List<EquipmentChoiceGroup> startingEquipmentChoices,  MulticlassRequirements multiclass,  ClassSpellcasting? spellcasting,  List<int> asiLevels,  Map<int, List<FeatureEntry>> featuresByLevel,  List<SubclassEntry> subclasses)?  $default,) {final _that = this;
switch (_that) {
case _ClassEntry() when $default != null:
return $default(_that.id,_that.source,_that.isCustom,_that.name,_that.description,_that.hitDie,_that.primaryAbilities,_that.savingThrows,_that.armorProficiencies,_that.weaponProficiencies,_that.toolProficiencies,_that.toolChoicesCount,_that.toolChoicesNote,_that.skillChoicesCount,_that.skillChoicesFrom,_that.subclassLevel,_that.startingGoldDice,_that.startingGoldAverageGp,_that.startingEquipmentFixed,_that.startingEquipmentChoices,_that.multiclass,_that.spellcasting,_that.asiLevels,_that.featuresByLevel,_that.subclasses);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClassEntry implements ClassEntry {
  const _ClassEntry({required this.id, required this.source, this.isCustom = false, required this.name, required this.description, required this.hitDie,  List<Ability> primaryAbilities = const <Ability>[],  List<Ability> savingThrows = const <Ability>[],  List<String> armorProficiencies = const <String>[],  List<String> weaponProficiencies = const <String>[],  List<String> toolProficiencies = const <String>[], this.toolChoicesCount = 0, this.toolChoicesNote, this.skillChoicesCount = 0,  List<Skill> skillChoicesFrom = const <Skill>[], this.subclassLevel = 3, this.startingGoldDice = '4d4x10', this.startingGoldAverageGp = 100,  List<EquipmentGrant> startingEquipmentFixed = const <EquipmentGrant>[],  List<EquipmentChoiceGroup> startingEquipmentChoices = const <EquipmentChoiceGroup>[], required this.multiclass, this.spellcasting,  List<int> asiLevels = const <int>[4, 8, 12, 16, 19],  Map<int, List<FeatureEntry>> featuresByLevel = const <int, List<FeatureEntry>>{},  List<SubclassEntry> subclasses = const <SubclassEntry>[]}): _primaryAbilities = primaryAbilities,_savingThrows = savingThrows,_armorProficiencies = armorProficiencies,_weaponProficiencies = weaponProficiencies,_toolProficiencies = toolProficiencies,_skillChoicesFrom = skillChoicesFrom,_startingEquipmentFixed = startingEquipmentFixed,_startingEquipmentChoices = startingEquipmentChoices,_asiLevels = asiLevels,_featuresByLevel = featuresByLevel,_subclasses = subclasses;
  factory _ClassEntry.fromJson(Map<String, dynamic> json) => _$ClassEntryFromJson(json);

@override final  String id;
@override final  String source;
@override@JsonKey() final  bool isCustom;
@override final  LocalizedText name;
@override final  LocalizedText description;
@override final  int hitDie;
 final  List<Ability> _primaryAbilities;
@override@JsonKey() List<Ability> get primaryAbilities {
  if (_primaryAbilities is EqualUnmodifiableListView) return _primaryAbilities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_primaryAbilities);
}

 final  List<Ability> _savingThrows;
@override@JsonKey() List<Ability> get savingThrows {
  if (_savingThrows is EqualUnmodifiableListView) return _savingThrows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_savingThrows);
}

 final  List<String> _armorProficiencies;
@override@JsonKey() List<String> get armorProficiencies {
  if (_armorProficiencies is EqualUnmodifiableListView) return _armorProficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_armorProficiencies);
}

 final  List<String> _weaponProficiencies;
@override@JsonKey() List<String> get weaponProficiencies {
  if (_weaponProficiencies is EqualUnmodifiableListView) return _weaponProficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weaponProficiencies);
}

 final  List<String> _toolProficiencies;
@override@JsonKey() List<String> get toolProficiencies {
  if (_toolProficiencies is EqualUnmodifiableListView) return _toolProficiencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_toolProficiencies);
}

@override@JsonKey() final  int toolChoicesCount;
@override final  String? toolChoicesNote;
@override@JsonKey() final  int skillChoicesCount;
 final  List<Skill> _skillChoicesFrom;
@override@JsonKey() List<Skill> get skillChoicesFrom {
  if (_skillChoicesFrom is EqualUnmodifiableListView) return _skillChoicesFrom;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skillChoicesFrom);
}

@override@JsonKey() final  int subclassLevel;
@override@JsonKey() final  String startingGoldDice;
@override@JsonKey() final  int startingGoldAverageGp;
 final  List<EquipmentGrant> _startingEquipmentFixed;
@override@JsonKey() List<EquipmentGrant> get startingEquipmentFixed {
  if (_startingEquipmentFixed is EqualUnmodifiableListView) return _startingEquipmentFixed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_startingEquipmentFixed);
}

 final  List<EquipmentChoiceGroup> _startingEquipmentChoices;
@override@JsonKey() List<EquipmentChoiceGroup> get startingEquipmentChoices {
  if (_startingEquipmentChoices is EqualUnmodifiableListView) return _startingEquipmentChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_startingEquipmentChoices);
}

@override final  MulticlassRequirements multiclass;
@override final  ClassSpellcasting? spellcasting;
 final  List<int> _asiLevels;
@override@JsonKey() List<int> get asiLevels {
  if (_asiLevels is EqualUnmodifiableListView) return _asiLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_asiLevels);
}

 final  Map<int, List<FeatureEntry>> _featuresByLevel;
@override@JsonKey() Map<int, List<FeatureEntry>> get featuresByLevel {
  if (_featuresByLevel is EqualUnmodifiableMapView) return _featuresByLevel;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_featuresByLevel);
}

 final  List<SubclassEntry> _subclasses;
@override@JsonKey() List<SubclassEntry> get subclasses {
  if (_subclasses is EqualUnmodifiableListView) return _subclasses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subclasses);
}


/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassEntryCopyWith<_ClassEntry> get copyWith => __$ClassEntryCopyWithImpl<_ClassEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClassEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&(identical(other.isCustom, isCustom) || other.isCustom == isCustom)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.hitDie, hitDie) || other.hitDie == hitDie)&&const DeepCollectionEquality().equals(other.primaryAbilities, _primaryAbilities)&&const DeepCollectionEquality().equals(other.savingThrows, _savingThrows)&&const DeepCollectionEquality().equals(other.armorProficiencies, _armorProficiencies)&&const DeepCollectionEquality().equals(other.weaponProficiencies, _weaponProficiencies)&&const DeepCollectionEquality().equals(other.toolProficiencies, _toolProficiencies)&&(identical(other.toolChoicesCount, toolChoicesCount) || other.toolChoicesCount == toolChoicesCount)&&(identical(other.toolChoicesNote, toolChoicesNote) || other.toolChoicesNote == toolChoicesNote)&&(identical(other.skillChoicesCount, skillChoicesCount) || other.skillChoicesCount == skillChoicesCount)&&const DeepCollectionEquality().equals(other.skillChoicesFrom, _skillChoicesFrom)&&(identical(other.subclassLevel, subclassLevel) || other.subclassLevel == subclassLevel)&&(identical(other.startingGoldDice, startingGoldDice) || other.startingGoldDice == startingGoldDice)&&(identical(other.startingGoldAverageGp, startingGoldAverageGp) || other.startingGoldAverageGp == startingGoldAverageGp)&&const DeepCollectionEquality().equals(other.startingEquipmentFixed, _startingEquipmentFixed)&&const DeepCollectionEquality().equals(other.startingEquipmentChoices, _startingEquipmentChoices)&&(identical(other.multiclass, multiclass) || other.multiclass == multiclass)&&(identical(other.spellcasting, spellcasting) || other.spellcasting == spellcasting)&&const DeepCollectionEquality().equals(other.asiLevels, _asiLevels)&&const DeepCollectionEquality().equals(other.featuresByLevel, _featuresByLevel)&&const DeepCollectionEquality().equals(other.subclasses, _subclasses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,source,isCustom,name,description,hitDie,const DeepCollectionEquality().hash(_primaryAbilities),const DeepCollectionEquality().hash(_savingThrows),const DeepCollectionEquality().hash(_armorProficiencies),const DeepCollectionEquality().hash(_weaponProficiencies),const DeepCollectionEquality().hash(_toolProficiencies),toolChoicesCount,toolChoicesNote,skillChoicesCount,const DeepCollectionEquality().hash(_skillChoicesFrom),subclassLevel,startingGoldDice,startingGoldAverageGp,const DeepCollectionEquality().hash(_startingEquipmentFixed),const DeepCollectionEquality().hash(_startingEquipmentChoices),multiclass,spellcasting,const DeepCollectionEquality().hash(_asiLevels),const DeepCollectionEquality().hash(_featuresByLevel),const DeepCollectionEquality().hash(_subclasses)]);
}

@override
String toString() {
    return 'ClassEntry(id: $id, source: $source, isCustom: $isCustom, name: $name, description: $description, hitDie: $hitDie, primaryAbilities: $primaryAbilities, savingThrows: $savingThrows, armorProficiencies: $armorProficiencies, weaponProficiencies: $weaponProficiencies, toolProficiencies: $toolProficiencies, toolChoicesCount: $toolChoicesCount, toolChoicesNote: $toolChoicesNote, skillChoicesCount: $skillChoicesCount, skillChoicesFrom: $skillChoicesFrom, subclassLevel: $subclassLevel, startingGoldDice: $startingGoldDice, startingGoldAverageGp: $startingGoldAverageGp, startingEquipmentFixed: $startingEquipmentFixed, startingEquipmentChoices: $startingEquipmentChoices, multiclass: $multiclass, spellcasting: $spellcasting, asiLevels: $asiLevels, featuresByLevel: $featuresByLevel, subclasses: $subclasses)';
}


}

/// @nodoc
abstract mixin class _$ClassEntryCopyWith<$Res> implements $ClassEntryCopyWith<$Res> {
  factory _$ClassEntryCopyWith(_ClassEntry value, $Res Function(_ClassEntry) _then) = __$ClassEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String source, bool isCustom, LocalizedText name, LocalizedText description, int hitDie, List<Ability> primaryAbilities, List<Ability> savingThrows, List<String> armorProficiencies, List<String> weaponProficiencies, List<String> toolProficiencies, int toolChoicesCount, String? toolChoicesNote, int skillChoicesCount, List<Skill> skillChoicesFrom, int subclassLevel, String startingGoldDice, int startingGoldAverageGp, List<EquipmentGrant> startingEquipmentFixed, List<EquipmentChoiceGroup> startingEquipmentChoices, MulticlassRequirements multiclass, ClassSpellcasting? spellcasting, List<int> asiLevels, Map<int, List<FeatureEntry>> featuresByLevel, List<SubclassEntry> subclasses
});


@override $MulticlassRequirementsCopyWith<$Res> get multiclass;@override $ClassSpellcastingCopyWith<$Res>? get spellcasting;

}
/// @nodoc
class __$ClassEntryCopyWithImpl<$Res>
    implements _$ClassEntryCopyWith<$Res> {
  __$ClassEntryCopyWithImpl(this._self, this._then);

  final _ClassEntry _self;
  final $Res Function(_ClassEntry) _then;

/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? isCustom = null,Object? name = null,Object? description = null,Object? hitDie = null,Object? primaryAbilities = null,Object? savingThrows = null,Object? armorProficiencies = null,Object? weaponProficiencies = null,Object? toolProficiencies = null,Object? toolChoicesCount = null,Object? toolChoicesNote = freezed,Object? skillChoicesCount = null,Object? skillChoicesFrom = null,Object? subclassLevel = null,Object? startingGoldDice = null,Object? startingGoldAverageGp = null,Object? startingEquipmentFixed = null,Object? startingEquipmentChoices = null,Object? multiclass = null,Object? spellcasting = freezed,Object? asiLevels = null,Object? featuresByLevel = null,Object? subclasses = null,}) {
  return _then(_ClassEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,hitDie: null == hitDie ? _self.hitDie : hitDie // ignore: cast_nullable_to_non_nullable
as int,primaryAbilities: null == primaryAbilities ? _self._primaryAbilities : primaryAbilities // ignore: cast_nullable_to_non_nullable
as List<Ability>,savingThrows: null == savingThrows ? _self._savingThrows : savingThrows // ignore: cast_nullable_to_non_nullable
as List<Ability>,armorProficiencies: null == armorProficiencies ? _self._armorProficiencies : armorProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,weaponProficiencies: null == weaponProficiencies ? _self._weaponProficiencies : weaponProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,toolProficiencies: null == toolProficiencies ? _self._toolProficiencies : toolProficiencies // ignore: cast_nullable_to_non_nullable
as List<String>,toolChoicesCount: null == toolChoicesCount ? _self.toolChoicesCount : toolChoicesCount // ignore: cast_nullable_to_non_nullable
as int,toolChoicesNote: freezed == toolChoicesNote ? _self.toolChoicesNote : toolChoicesNote // ignore: cast_nullable_to_non_nullable
as String?,skillChoicesCount: null == skillChoicesCount ? _self.skillChoicesCount : skillChoicesCount // ignore: cast_nullable_to_non_nullable
as int,skillChoicesFrom: null == skillChoicesFrom ? _self._skillChoicesFrom : skillChoicesFrom // ignore: cast_nullable_to_non_nullable
as List<Skill>,subclassLevel: null == subclassLevel ? _self.subclassLevel : subclassLevel // ignore: cast_nullable_to_non_nullable
as int,startingGoldDice: null == startingGoldDice ? _self.startingGoldDice : startingGoldDice // ignore: cast_nullable_to_non_nullable
as String,startingGoldAverageGp: null == startingGoldAverageGp ? _self.startingGoldAverageGp : startingGoldAverageGp // ignore: cast_nullable_to_non_nullable
as int,startingEquipmentFixed: null == startingEquipmentFixed ? _self._startingEquipmentFixed : startingEquipmentFixed // ignore: cast_nullable_to_non_nullable
as List<EquipmentGrant>,startingEquipmentChoices: null == startingEquipmentChoices ? _self._startingEquipmentChoices : startingEquipmentChoices // ignore: cast_nullable_to_non_nullable
as List<EquipmentChoiceGroup>,multiclass: null == multiclass ? _self.multiclass : multiclass // ignore: cast_nullable_to_non_nullable
as MulticlassRequirements,spellcasting: freezed == spellcasting ? _self.spellcasting : spellcasting // ignore: cast_nullable_to_non_nullable
as ClassSpellcasting?,asiLevels: null == asiLevels ? _self._asiLevels : asiLevels // ignore: cast_nullable_to_non_nullable
as List<int>,featuresByLevel: null == featuresByLevel ? _self._featuresByLevel : featuresByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<FeatureEntry>>,subclasses: null == subclasses ? _self._subclasses : subclasses // ignore: cast_nullable_to_non_nullable
as List<SubclassEntry>,
  ));
}

/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MulticlassRequirementsCopyWith<$Res> get multiclass {
  
  return $MulticlassRequirementsCopyWith<$Res>(_self.multiclass, (value) {
    return _then(_self.copyWith(multiclass: value));
  });
}/// Create a copy of ClassEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClassSpellcastingCopyWith<$Res>? get spellcasting {
    if (_self.spellcasting == null) {
    return null;
  }

  return $ClassSpellcastingCopyWith<$Res>(_self.spellcasting!, (value) {
    return _then(_self.copyWith(spellcasting: value));
  });
}
}

// dart format on
