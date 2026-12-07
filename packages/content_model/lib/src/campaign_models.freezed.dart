// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'campaign_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SessionLootEntry {

 String? get itemRef; String get label; int get qty;
/// Create a copy of SessionLootEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionLootEntryCopyWith<SessionLootEntry> get copyWith => _$SessionLootEntryCopyWithImpl<SessionLootEntry>(this as SessionLootEntry, _$identity);

  /// Serializes this SessionLootEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SessionLootEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLootEntry&&(identical(other.itemRef, _this.itemRef) || other.itemRef == _this.itemRef)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.qty, _this.qty) || other.qty == _this.qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SessionLootEntry;
  return Object.hash(runtimeType,_this.itemRef,_this.label,_this.qty);
}

@override
String toString() {
  final _this = this as SessionLootEntry;
  return 'SessionLootEntry(itemRef: ${_this.itemRef}, label: ${_this.label}, qty: ${_this.qty})';
}


}

/// @nodoc
abstract mixin class $SessionLootEntryCopyWith<$Res>  {
  factory $SessionLootEntryCopyWith(SessionLootEntry value, $Res Function(SessionLootEntry) _then) = _$SessionLootEntryCopyWithImpl;
@useResult
$Res call({
 String? itemRef, String label, int qty
});




}
/// @nodoc
class _$SessionLootEntryCopyWithImpl<$Res>
    implements $SessionLootEntryCopyWith<$Res> {
  _$SessionLootEntryCopyWithImpl(this._self, this._then);

  final SessionLootEntry _self;
  final $Res Function(SessionLootEntry) _then;

/// Create a copy of SessionLootEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemRef = freezed,Object? label = null,Object? qty = null,}) {
  return _then(SessionLootEntry(
itemRef: freezed == itemRef ? _self.itemRef : itemRef // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionLootEntry].
extension SessionLootEntryPatterns on SessionLootEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionLootEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionLootEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionLootEntry value)  $default,){
final _that = this;
switch (_that) {
case _SessionLootEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionLootEntry value)?  $default,){
final _that = this;
switch (_that) {
case _SessionLootEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? itemRef,  String label,  int qty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionLootEntry() when $default != null:
return $default(_that.itemRef,_that.label,_that.qty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? itemRef,  String label,  int qty)  $default,) {final _that = this;
switch (_that) {
case _SessionLootEntry():
return $default(_that.itemRef,_that.label,_that.qty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? itemRef,  String label,  int qty)?  $default,) {final _that = this;
switch (_that) {
case _SessionLootEntry() when $default != null:
return $default(_that.itemRef,_that.label,_that.qty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SessionLootEntry implements SessionLootEntry {
  const _SessionLootEntry({this.itemRef, required this.label, this.qty = 1});
  factory _SessionLootEntry.fromJson(Map<String, dynamic> json) => _$SessionLootEntryFromJson(json);

@override final  String? itemRef;
@override final  String label;
@override@JsonKey() final  int qty;

/// Create a copy of SessionLootEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionLootEntryCopyWith<_SessionLootEntry> get copyWith => __$SessionLootEntryCopyWithImpl<_SessionLootEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionLootEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionLootEntry&&(identical(other.itemRef, itemRef) || other.itemRef == itemRef)&&(identical(other.label, label) || other.label == label)&&(identical(other.qty, qty) || other.qty == qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itemRef,label,qty);
}

@override
String toString() {
    return 'SessionLootEntry(itemRef: $itemRef, label: $label, qty: $qty)';
}


}

/// @nodoc
abstract mixin class _$SessionLootEntryCopyWith<$Res> implements $SessionLootEntryCopyWith<$Res> {
  factory _$SessionLootEntryCopyWith(_SessionLootEntry value, $Res Function(_SessionLootEntry) _then) = __$SessionLootEntryCopyWithImpl;
@override @useResult
$Res call({
 String? itemRef, String label, int qty
});




}
/// @nodoc
class __$SessionLootEntryCopyWithImpl<$Res>
    implements _$SessionLootEntryCopyWith<$Res> {
  __$SessionLootEntryCopyWithImpl(this._self, this._then);

  final _SessionLootEntry _self;
  final $Res Function(_SessionLootEntry) _then;

/// Create a copy of SessionLootEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemRef = freezed,Object? label = null,Object? qty = null,}) {
  return _then(_SessionLootEntry(
itemRef: freezed == itemRef ? _self.itemRef : itemRef // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CampaignDocument {

 String get id; int get schemaVersion; String get name; String get synopsis; String get gmName; bool get gmIsBrom; List<String> get sources; CampaignStatus get status; String? get coverImageBase64; List<String> get characterIds; List<CharacterDocument> get referenceCharacters; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of CampaignDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignDocumentCopyWith<CampaignDocument> get copyWith => _$CampaignDocumentCopyWithImpl<CampaignDocument>(this as CampaignDocument, _$identity);

  /// Serializes this CampaignDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CampaignDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.synopsis, _this.synopsis) || other.synopsis == _this.synopsis)&&(identical(other.gmName, _this.gmName) || other.gmName == _this.gmName)&&(identical(other.gmIsBrom, _this.gmIsBrom) || other.gmIsBrom == _this.gmIsBrom)&&const DeepCollectionEquality().equals(other.sources, _this.sources)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.coverImageBase64, _this.coverImageBase64) || other.coverImageBase64 == _this.coverImageBase64)&&const DeepCollectionEquality().equals(other.characterIds, _this.characterIds)&&const DeepCollectionEquality().equals(other.referenceCharacters, _this.referenceCharacters)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CampaignDocument;
  return Object.hash(runtimeType,_this.id,_this.schemaVersion,_this.name,_this.synopsis,_this.gmName,_this.gmIsBrom,const DeepCollectionEquality().hash(_this.sources),_this.status,_this.coverImageBase64,const DeepCollectionEquality().hash(_this.characterIds),const DeepCollectionEquality().hash(_this.referenceCharacters),_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as CampaignDocument;
  return 'CampaignDocument(id: ${_this.id}, schemaVersion: ${_this.schemaVersion}, name: ${_this.name}, synopsis: ${_this.synopsis}, gmName: ${_this.gmName}, gmIsBrom: ${_this.gmIsBrom}, sources: ${_this.sources}, status: ${_this.status}, coverImageBase64: ${_this.coverImageBase64}, characterIds: ${_this.characterIds}, referenceCharacters: ${_this.referenceCharacters}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CampaignDocumentCopyWith<$Res>  {
  factory $CampaignDocumentCopyWith(CampaignDocument value, $Res Function(CampaignDocument) _then) = _$CampaignDocumentCopyWithImpl;
@useResult
$Res call({
 String id, int schemaVersion, String name, String synopsis, String gmName, bool gmIsBrom, List<String> sources, CampaignStatus status, String? coverImageBase64, List<String> characterIds, List<CharacterDocument> referenceCharacters, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$CampaignDocumentCopyWithImpl<$Res>
    implements $CampaignDocumentCopyWith<$Res> {
  _$CampaignDocumentCopyWithImpl(this._self, this._then);

  final CampaignDocument _self;
  final $Res Function(CampaignDocument) _then;

/// Create a copy of CampaignDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? schemaVersion = null,Object? name = null,Object? synopsis = null,Object? gmName = null,Object? gmIsBrom = null,Object? sources = null,Object? status = null,Object? coverImageBase64 = freezed,Object? characterIds = null,Object? referenceCharacters = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(CampaignDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,synopsis: null == synopsis ? _self.synopsis : synopsis // ignore: cast_nullable_to_non_nullable
as String,gmName: null == gmName ? _self.gmName : gmName // ignore: cast_nullable_to_non_nullable
as String,gmIsBrom: null == gmIsBrom ? _self.gmIsBrom : gmIsBrom // ignore: cast_nullable_to_non_nullable
as bool,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CampaignStatus,coverImageBase64: freezed == coverImageBase64 ? _self.coverImageBase64 : coverImageBase64 // ignore: cast_nullable_to_non_nullable
as String?,characterIds: null == characterIds ? _self.characterIds : characterIds // ignore: cast_nullable_to_non_nullable
as List<String>,referenceCharacters: null == referenceCharacters ? _self.referenceCharacters : referenceCharacters // ignore: cast_nullable_to_non_nullable
as List<CharacterDocument>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CampaignDocument].
extension CampaignDocumentPatterns on CampaignDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CampaignDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CampaignDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CampaignDocument value)  $default,){
final _that = this;
switch (_that) {
case _CampaignDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CampaignDocument value)?  $default,){
final _that = this;
switch (_that) {
case _CampaignDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int schemaVersion,  String name,  String synopsis,  String gmName,  bool gmIsBrom,  List<String> sources,  CampaignStatus status,  String? coverImageBase64,  List<String> characterIds,  List<CharacterDocument> referenceCharacters,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignDocument() when $default != null:
return $default(_that.id,_that.schemaVersion,_that.name,_that.synopsis,_that.gmName,_that.gmIsBrom,_that.sources,_that.status,_that.coverImageBase64,_that.characterIds,_that.referenceCharacters,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int schemaVersion,  String name,  String synopsis,  String gmName,  bool gmIsBrom,  List<String> sources,  CampaignStatus status,  String? coverImageBase64,  List<String> characterIds,  List<CharacterDocument> referenceCharacters,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CampaignDocument():
return $default(_that.id,_that.schemaVersion,_that.name,_that.synopsis,_that.gmName,_that.gmIsBrom,_that.sources,_that.status,_that.coverImageBase64,_that.characterIds,_that.referenceCharacters,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int schemaVersion,  String name,  String synopsis,  String gmName,  bool gmIsBrom,  List<String> sources,  CampaignStatus status,  String? coverImageBase64,  List<String> characterIds,  List<CharacterDocument> referenceCharacters,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CampaignDocument() when $default != null:
return $default(_that.id,_that.schemaVersion,_that.name,_that.synopsis,_that.gmName,_that.gmIsBrom,_that.sources,_that.status,_that.coverImageBase64,_that.characterIds,_that.referenceCharacters,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignDocument implements CampaignDocument {
  const _CampaignDocument({required this.id, this.schemaVersion = 1, required this.name, this.synopsis = '', this.gmName = '', this.gmIsBrom = false,  List<String> sources = const <String>['srd-5.1'], this.status = CampaignStatus.active, this.coverImageBase64,  List<String> characterIds = const <String>[],  List<CharacterDocument> referenceCharacters = const <CharacterDocument>[], required this.createdAt, required this.updatedAt}): _sources = sources,_characterIds = characterIds,_referenceCharacters = referenceCharacters;
  factory _CampaignDocument.fromJson(Map<String, dynamic> json) => _$CampaignDocumentFromJson(json);

@override final  String id;
@override@JsonKey() final  int schemaVersion;
@override final  String name;
@override@JsonKey() final  String synopsis;
@override@JsonKey() final  String gmName;
@override@JsonKey() final  bool gmIsBrom;
 final  List<String> _sources;
@override@JsonKey() List<String> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

@override@JsonKey() final  CampaignStatus status;
@override final  String? coverImageBase64;
 final  List<String> _characterIds;
@override@JsonKey() List<String> get characterIds {
  if (_characterIds is EqualUnmodifiableListView) return _characterIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_characterIds);
}

 final  List<CharacterDocument> _referenceCharacters;
@override@JsonKey() List<CharacterDocument> get referenceCharacters {
  if (_referenceCharacters is EqualUnmodifiableListView) return _referenceCharacters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_referenceCharacters);
}

@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of CampaignDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignDocumentCopyWith<_CampaignDocument> get copyWith => __$CampaignDocumentCopyWithImpl<_CampaignDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CampaignDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.name, name) || other.name == name)&&(identical(other.synopsis, synopsis) || other.synopsis == synopsis)&&(identical(other.gmName, gmName) || other.gmName == gmName)&&(identical(other.gmIsBrom, gmIsBrom) || other.gmIsBrom == gmIsBrom)&&const DeepCollectionEquality().equals(other.sources, _sources)&&(identical(other.status, status) || other.status == status)&&(identical(other.coverImageBase64, coverImageBase64) || other.coverImageBase64 == coverImageBase64)&&const DeepCollectionEquality().equals(other.characterIds, _characterIds)&&const DeepCollectionEquality().equals(other.referenceCharacters, _referenceCharacters)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,schemaVersion,name,synopsis,gmName,gmIsBrom,const DeepCollectionEquality().hash(_sources),status,coverImageBase64,const DeepCollectionEquality().hash(_characterIds),const DeepCollectionEquality().hash(_referenceCharacters),createdAt,updatedAt);
}

@override
String toString() {
    return 'CampaignDocument(id: $id, schemaVersion: $schemaVersion, name: $name, synopsis: $synopsis, gmName: $gmName, gmIsBrom: $gmIsBrom, sources: $sources, status: $status, coverImageBase64: $coverImageBase64, characterIds: $characterIds, referenceCharacters: $referenceCharacters, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CampaignDocumentCopyWith<$Res> implements $CampaignDocumentCopyWith<$Res> {
  factory _$CampaignDocumentCopyWith(_CampaignDocument value, $Res Function(_CampaignDocument) _then) = __$CampaignDocumentCopyWithImpl;
@override @useResult
$Res call({
 String id, int schemaVersion, String name, String synopsis, String gmName, bool gmIsBrom, List<String> sources, CampaignStatus status, String? coverImageBase64, List<String> characterIds, List<CharacterDocument> referenceCharacters, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$CampaignDocumentCopyWithImpl<$Res>
    implements _$CampaignDocumentCopyWith<$Res> {
  __$CampaignDocumentCopyWithImpl(this._self, this._then);

  final _CampaignDocument _self;
  final $Res Function(_CampaignDocument) _then;

/// Create a copy of CampaignDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? schemaVersion = null,Object? name = null,Object? synopsis = null,Object? gmName = null,Object? gmIsBrom = null,Object? sources = null,Object? status = null,Object? coverImageBase64 = freezed,Object? characterIds = null,Object? referenceCharacters = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_CampaignDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,synopsis: null == synopsis ? _self.synopsis : synopsis // ignore: cast_nullable_to_non_nullable
as String,gmName: null == gmName ? _self.gmName : gmName // ignore: cast_nullable_to_non_nullable
as String,gmIsBrom: null == gmIsBrom ? _self.gmIsBrom : gmIsBrom // ignore: cast_nullable_to_non_nullable
as bool,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CampaignStatus,coverImageBase64: freezed == coverImageBase64 ? _self.coverImageBase64 : coverImageBase64 // ignore: cast_nullable_to_non_nullable
as String?,characterIds: null == characterIds ? _self._characterIds : characterIds // ignore: cast_nullable_to_non_nullable
as List<String>,referenceCharacters: null == referenceCharacters ? _self._referenceCharacters : referenceCharacters // ignore: cast_nullable_to_non_nullable
as List<CharacterDocument>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$SessionLogDocument {

 String get id; String get campaignId; int get number; DateTime get date; String get title; String get summary; int? get xpAwarded; Currency get currencyAwarded; List<SessionLootEntry> get loot; bool get rewardsApplied; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of SessionLogDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionLogDocumentCopyWith<SessionLogDocument> get copyWith => _$SessionLogDocumentCopyWithImpl<SessionLogDocument>(this as SessionLogDocument, _$identity);

  /// Serializes this SessionLogDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SessionLogDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLogDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.campaignId, _this.campaignId) || other.campaignId == _this.campaignId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.xpAwarded, _this.xpAwarded) || other.xpAwarded == _this.xpAwarded)&&(identical(other.currencyAwarded, _this.currencyAwarded) || other.currencyAwarded == _this.currencyAwarded)&&const DeepCollectionEquality().equals(other.loot, _this.loot)&&(identical(other.rewardsApplied, _this.rewardsApplied) || other.rewardsApplied == _this.rewardsApplied)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SessionLogDocument;
  return Object.hash(runtimeType,_this.id,_this.campaignId,_this.number,_this.date,_this.title,_this.summary,_this.xpAwarded,_this.currencyAwarded,const DeepCollectionEquality().hash(_this.loot),_this.rewardsApplied,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as SessionLogDocument;
  return 'SessionLogDocument(id: ${_this.id}, campaignId: ${_this.campaignId}, number: ${_this.number}, date: ${_this.date}, title: ${_this.title}, summary: ${_this.summary}, xpAwarded: ${_this.xpAwarded}, currencyAwarded: ${_this.currencyAwarded}, loot: ${_this.loot}, rewardsApplied: ${_this.rewardsApplied}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $SessionLogDocumentCopyWith<$Res>  {
  factory $SessionLogDocumentCopyWith(SessionLogDocument value, $Res Function(SessionLogDocument) _then) = _$SessionLogDocumentCopyWithImpl;
@useResult
$Res call({
 String id, String campaignId, int number, DateTime date, String title, String summary, int? xpAwarded, Currency currencyAwarded, List<SessionLootEntry> loot, bool rewardsApplied, DateTime createdAt, DateTime updatedAt
});


$CurrencyCopyWith<$Res> get currencyAwarded;

}
/// @nodoc
class _$SessionLogDocumentCopyWithImpl<$Res>
    implements $SessionLogDocumentCopyWith<$Res> {
  _$SessionLogDocumentCopyWithImpl(this._self, this._then);

  final SessionLogDocument _self;
  final $Res Function(SessionLogDocument) _then;

/// Create a copy of SessionLogDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? campaignId = null,Object? number = null,Object? date = null,Object? title = null,Object? summary = null,Object? xpAwarded = freezed,Object? currencyAwarded = null,Object? loot = null,Object? rewardsApplied = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(SessionLogDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignId: null == campaignId ? _self.campaignId : campaignId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,xpAwarded: freezed == xpAwarded ? _self.xpAwarded : xpAwarded // ignore: cast_nullable_to_non_nullable
as int?,currencyAwarded: null == currencyAwarded ? _self.currencyAwarded : currencyAwarded // ignore: cast_nullable_to_non_nullable
as Currency,loot: null == loot ? _self.loot : loot // ignore: cast_nullable_to_non_nullable
as List<SessionLootEntry>,rewardsApplied: null == rewardsApplied ? _self.rewardsApplied : rewardsApplied // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of SessionLogDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrencyCopyWith<$Res> get currencyAwarded {
  
  return $CurrencyCopyWith<$Res>(_self.currencyAwarded, (value) {
    return _then(_self.copyWith(currencyAwarded: value));
  });
}
}


/// Adds pattern-matching-related methods to [SessionLogDocument].
extension SessionLogDocumentPatterns on SessionLogDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionLogDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionLogDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionLogDocument value)  $default,){
final _that = this;
switch (_that) {
case _SessionLogDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionLogDocument value)?  $default,){
final _that = this;
switch (_that) {
case _SessionLogDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String campaignId,  int number,  DateTime date,  String title,  String summary,  int? xpAwarded,  Currency currencyAwarded,  List<SessionLootEntry> loot,  bool rewardsApplied,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionLogDocument() when $default != null:
return $default(_that.id,_that.campaignId,_that.number,_that.date,_that.title,_that.summary,_that.xpAwarded,_that.currencyAwarded,_that.loot,_that.rewardsApplied,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String campaignId,  int number,  DateTime date,  String title,  String summary,  int? xpAwarded,  Currency currencyAwarded,  List<SessionLootEntry> loot,  bool rewardsApplied,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _SessionLogDocument():
return $default(_that.id,_that.campaignId,_that.number,_that.date,_that.title,_that.summary,_that.xpAwarded,_that.currencyAwarded,_that.loot,_that.rewardsApplied,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String campaignId,  int number,  DateTime date,  String title,  String summary,  int? xpAwarded,  Currency currencyAwarded,  List<SessionLootEntry> loot,  bool rewardsApplied,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _SessionLogDocument() when $default != null:
return $default(_that.id,_that.campaignId,_that.number,_that.date,_that.title,_that.summary,_that.xpAwarded,_that.currencyAwarded,_that.loot,_that.rewardsApplied,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SessionLogDocument implements SessionLogDocument {
  const _SessionLogDocument({required this.id, required this.campaignId, required this.number, required this.date, required this.title, this.summary = '', this.xpAwarded, this.currencyAwarded = const Currency(),  List<SessionLootEntry> loot = const <SessionLootEntry>[], this.rewardsApplied = false, required this.createdAt, required this.updatedAt}): _loot = loot;
  factory _SessionLogDocument.fromJson(Map<String, dynamic> json) => _$SessionLogDocumentFromJson(json);

@override final  String id;
@override final  String campaignId;
@override final  int number;
@override final  DateTime date;
@override final  String title;
@override@JsonKey() final  String summary;
@override final  int? xpAwarded;
@override@JsonKey() final  Currency currencyAwarded;
 final  List<SessionLootEntry> _loot;
@override@JsonKey() List<SessionLootEntry> get loot {
  if (_loot is EqualUnmodifiableListView) return _loot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_loot);
}

@override@JsonKey() final  bool rewardsApplied;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of SessionLogDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionLogDocumentCopyWith<_SessionLogDocument> get copyWith => __$SessionLogDocumentCopyWithImpl<_SessionLogDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionLogDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionLogDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.campaignId, campaignId) || other.campaignId == campaignId)&&(identical(other.number, number) || other.number == number)&&(identical(other.date, date) || other.date == date)&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.xpAwarded, xpAwarded) || other.xpAwarded == xpAwarded)&&(identical(other.currencyAwarded, currencyAwarded) || other.currencyAwarded == currencyAwarded)&&const DeepCollectionEquality().equals(other.loot, _loot)&&(identical(other.rewardsApplied, rewardsApplied) || other.rewardsApplied == rewardsApplied)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,campaignId,number,date,title,summary,xpAwarded,currencyAwarded,const DeepCollectionEquality().hash(_loot),rewardsApplied,createdAt,updatedAt);
}

@override
String toString() {
    return 'SessionLogDocument(id: $id, campaignId: $campaignId, number: $number, date: $date, title: $title, summary: $summary, xpAwarded: $xpAwarded, currencyAwarded: $currencyAwarded, loot: $loot, rewardsApplied: $rewardsApplied, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$SessionLogDocumentCopyWith<$Res> implements $SessionLogDocumentCopyWith<$Res> {
  factory _$SessionLogDocumentCopyWith(_SessionLogDocument value, $Res Function(_SessionLogDocument) _then) = __$SessionLogDocumentCopyWithImpl;
@override @useResult
$Res call({
 String id, String campaignId, int number, DateTime date, String title, String summary, int? xpAwarded, Currency currencyAwarded, List<SessionLootEntry> loot, bool rewardsApplied, DateTime createdAt, DateTime updatedAt
});


@override $CurrencyCopyWith<$Res> get currencyAwarded;

}
/// @nodoc
class __$SessionLogDocumentCopyWithImpl<$Res>
    implements _$SessionLogDocumentCopyWith<$Res> {
  __$SessionLogDocumentCopyWithImpl(this._self, this._then);

  final _SessionLogDocument _self;
  final $Res Function(_SessionLogDocument) _then;

/// Create a copy of SessionLogDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? campaignId = null,Object? number = null,Object? date = null,Object? title = null,Object? summary = null,Object? xpAwarded = freezed,Object? currencyAwarded = null,Object? loot = null,Object? rewardsApplied = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_SessionLogDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignId: null == campaignId ? _self.campaignId : campaignId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,xpAwarded: freezed == xpAwarded ? _self.xpAwarded : xpAwarded // ignore: cast_nullable_to_non_nullable
as int?,currencyAwarded: null == currencyAwarded ? _self.currencyAwarded : currencyAwarded // ignore: cast_nullable_to_non_nullable
as Currency,loot: null == loot ? _self._loot : loot // ignore: cast_nullable_to_non_nullable
as List<SessionLootEntry>,rewardsApplied: null == rewardsApplied ? _self.rewardsApplied : rewardsApplied // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of SessionLogDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrencyCopyWith<$Res> get currencyAwarded {
  
  return $CurrencyCopyWith<$Res>(_self.currencyAwarded, (value) {
    return _then(_self.copyWith(currencyAwarded: value));
  });
}
}


/// @nodoc
mixin _$CampaignNoteDocument {

 String get id; String get campaignId; CampaignNoteKind get kind; String get title; String get body; QuestStatus? get questStatus; List<String> get tags; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of CampaignNoteDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignNoteDocumentCopyWith<CampaignNoteDocument> get copyWith => _$CampaignNoteDocumentCopyWithImpl<CampaignNoteDocument>(this as CampaignNoteDocument, _$identity);

  /// Serializes this CampaignNoteDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CampaignNoteDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignNoteDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.campaignId, _this.campaignId) || other.campaignId == _this.campaignId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.questStatus, _this.questStatus) || other.questStatus == _this.questStatus)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CampaignNoteDocument;
  return Object.hash(runtimeType,_this.id,_this.campaignId,_this.kind,_this.title,_this.body,_this.questStatus,const DeepCollectionEquality().hash(_this.tags),_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as CampaignNoteDocument;
  return 'CampaignNoteDocument(id: ${_this.id}, campaignId: ${_this.campaignId}, kind: ${_this.kind}, title: ${_this.title}, body: ${_this.body}, questStatus: ${_this.questStatus}, tags: ${_this.tags}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CampaignNoteDocumentCopyWith<$Res>  {
  factory $CampaignNoteDocumentCopyWith(CampaignNoteDocument value, $Res Function(CampaignNoteDocument) _then) = _$CampaignNoteDocumentCopyWithImpl;
@useResult
$Res call({
 String id, String campaignId, CampaignNoteKind kind, String title, String body, QuestStatus? questStatus, List<String> tags, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$CampaignNoteDocumentCopyWithImpl<$Res>
    implements $CampaignNoteDocumentCopyWith<$Res> {
  _$CampaignNoteDocumentCopyWithImpl(this._self, this._then);

  final CampaignNoteDocument _self;
  final $Res Function(CampaignNoteDocument) _then;

/// Create a copy of CampaignNoteDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? campaignId = null,Object? kind = null,Object? title = null,Object? body = null,Object? questStatus = freezed,Object? tags = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(CampaignNoteDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignId: null == campaignId ? _self.campaignId : campaignId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CampaignNoteKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,questStatus: freezed == questStatus ? _self.questStatus : questStatus // ignore: cast_nullable_to_non_nullable
as QuestStatus?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CampaignNoteDocument].
extension CampaignNoteDocumentPatterns on CampaignNoteDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CampaignNoteDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CampaignNoteDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CampaignNoteDocument value)  $default,){
final _that = this;
switch (_that) {
case _CampaignNoteDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CampaignNoteDocument value)?  $default,){
final _that = this;
switch (_that) {
case _CampaignNoteDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String campaignId,  CampaignNoteKind kind,  String title,  String body,  QuestStatus? questStatus,  List<String> tags,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignNoteDocument() when $default != null:
return $default(_that.id,_that.campaignId,_that.kind,_that.title,_that.body,_that.questStatus,_that.tags,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String campaignId,  CampaignNoteKind kind,  String title,  String body,  QuestStatus? questStatus,  List<String> tags,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CampaignNoteDocument():
return $default(_that.id,_that.campaignId,_that.kind,_that.title,_that.body,_that.questStatus,_that.tags,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String campaignId,  CampaignNoteKind kind,  String title,  String body,  QuestStatus? questStatus,  List<String> tags,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CampaignNoteDocument() when $default != null:
return $default(_that.id,_that.campaignId,_that.kind,_that.title,_that.body,_that.questStatus,_that.tags,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignNoteDocument implements CampaignNoteDocument {
  const _CampaignNoteDocument({required this.id, required this.campaignId, required this.kind, required this.title, this.body = '', this.questStatus,  List<String> tags = const <String>[], required this.createdAt, required this.updatedAt}): _tags = tags;
  factory _CampaignNoteDocument.fromJson(Map<String, dynamic> json) => _$CampaignNoteDocumentFromJson(json);

@override final  String id;
@override final  String campaignId;
@override final  CampaignNoteKind kind;
@override final  String title;
@override@JsonKey() final  String body;
@override final  QuestStatus? questStatus;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of CampaignNoteDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignNoteDocumentCopyWith<_CampaignNoteDocument> get copyWith => __$CampaignNoteDocumentCopyWithImpl<_CampaignNoteDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CampaignNoteDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignNoteDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.campaignId, campaignId) || other.campaignId == campaignId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.questStatus, questStatus) || other.questStatus == questStatus)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,campaignId,kind,title,body,questStatus,const DeepCollectionEquality().hash(_tags),createdAt,updatedAt);
}

@override
String toString() {
    return 'CampaignNoteDocument(id: $id, campaignId: $campaignId, kind: $kind, title: $title, body: $body, questStatus: $questStatus, tags: $tags, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CampaignNoteDocumentCopyWith<$Res> implements $CampaignNoteDocumentCopyWith<$Res> {
  factory _$CampaignNoteDocumentCopyWith(_CampaignNoteDocument value, $Res Function(_CampaignNoteDocument) _then) = __$CampaignNoteDocumentCopyWithImpl;
@override @useResult
$Res call({
 String id, String campaignId, CampaignNoteKind kind, String title, String body, QuestStatus? questStatus, List<String> tags, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$CampaignNoteDocumentCopyWithImpl<$Res>
    implements _$CampaignNoteDocumentCopyWith<$Res> {
  __$CampaignNoteDocumentCopyWithImpl(this._self, this._then);

  final _CampaignNoteDocument _self;
  final $Res Function(_CampaignNoteDocument) _then;

/// Create a copy of CampaignNoteDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? campaignId = null,Object? kind = null,Object? title = null,Object? body = null,Object? questStatus = freezed,Object? tags = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_CampaignNoteDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignId: null == campaignId ? _self.campaignId : campaignId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CampaignNoteKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,questStatus: freezed == questStatus ? _self.questStatus : questStatus // ignore: cast_nullable_to_non_nullable
as QuestStatus?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
