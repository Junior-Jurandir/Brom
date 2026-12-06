// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_pack.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PackDependency {

 String get packId; String? get minVersion;
/// Create a copy of PackDependency
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackDependencyCopyWith<PackDependency> get copyWith => _$PackDependencyCopyWithImpl<PackDependency>(this as PackDependency, _$identity);

  /// Serializes this PackDependency to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PackDependency;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackDependency&&(identical(other.packId, _this.packId) || other.packId == _this.packId)&&(identical(other.minVersion, _this.minVersion) || other.minVersion == _this.minVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PackDependency;
  return Object.hash(runtimeType,_this.packId,_this.minVersion);
}

@override
String toString() {
  final _this = this as PackDependency;
  return 'PackDependency(packId: ${_this.packId}, minVersion: ${_this.minVersion})';
}


}

/// @nodoc
abstract mixin class $PackDependencyCopyWith<$Res>  {
  factory $PackDependencyCopyWith(PackDependency value, $Res Function(PackDependency) _then) = _$PackDependencyCopyWithImpl;
@useResult
$Res call({
 String packId, String? minVersion
});




}
/// @nodoc
class _$PackDependencyCopyWithImpl<$Res>
    implements $PackDependencyCopyWith<$Res> {
  _$PackDependencyCopyWithImpl(this._self, this._then);

  final PackDependency _self;
  final $Res Function(PackDependency) _then;

/// Create a copy of PackDependency
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? packId = null,Object? minVersion = freezed,}) {
  return _then(PackDependency(
packId: null == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String,minVersion: freezed == minVersion ? _self.minVersion : minVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackDependency].
extension PackDependencyPatterns on PackDependency {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackDependency value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackDependency() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackDependency value)  $default,){
final _that = this;
switch (_that) {
case _PackDependency():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackDependency value)?  $default,){
final _that = this;
switch (_that) {
case _PackDependency() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String packId,  String? minVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackDependency() when $default != null:
return $default(_that.packId,_that.minVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String packId,  String? minVersion)  $default,) {final _that = this;
switch (_that) {
case _PackDependency():
return $default(_that.packId,_that.minVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String packId,  String? minVersion)?  $default,) {final _that = this;
switch (_that) {
case _PackDependency() when $default != null:
return $default(_that.packId,_that.minVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackDependency implements PackDependency {
  const _PackDependency({required this.packId, this.minVersion});
  factory _PackDependency.fromJson(Map<String, dynamic> json) => _$PackDependencyFromJson(json);

@override final  String packId;
@override final  String? minVersion;

/// Create a copy of PackDependency
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackDependencyCopyWith<_PackDependency> get copyWith => __$PackDependencyCopyWithImpl<_PackDependency>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackDependencyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackDependency&&(identical(other.packId, packId) || other.packId == packId)&&(identical(other.minVersion, minVersion) || other.minVersion == minVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,packId,minVersion);
}

@override
String toString() {
    return 'PackDependency(packId: $packId, minVersion: $minVersion)';
}


}

/// @nodoc
abstract mixin class _$PackDependencyCopyWith<$Res> implements $PackDependencyCopyWith<$Res> {
  factory _$PackDependencyCopyWith(_PackDependency value, $Res Function(_PackDependency) _then) = __$PackDependencyCopyWithImpl;
@override @useResult
$Res call({
 String packId, String? minVersion
});




}
/// @nodoc
class __$PackDependencyCopyWithImpl<$Res>
    implements _$PackDependencyCopyWith<$Res> {
  __$PackDependencyCopyWithImpl(this._self, this._then);

  final _PackDependency _self;
  final $Res Function(_PackDependency) _then;

/// Create a copy of PackDependency
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packId = null,Object? minVersion = freezed,}) {
  return _then(_PackDependency(
packId: null == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String,minVersion: freezed == minVersion ? _self.minVersion : minVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ContentPackManifest {

 String get format; int get schemaVersion; String get id; String get name; String get version; String get rulesVersion; String? get catalogId; List<String> get authors; String get license; String get description; List<String> get languages; List<PackDependency> get dependencies;
/// Create a copy of ContentPackManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentPackManifestCopyWith<ContentPackManifest> get copyWith => _$ContentPackManifestCopyWithImpl<ContentPackManifest>(this as ContentPackManifest, _$identity);

  /// Serializes this ContentPackManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentPackManifest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentPackManifest&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.rulesVersion, _this.rulesVersion) || other.rulesVersion == _this.rulesVersion)&&(identical(other.catalogId, _this.catalogId) || other.catalogId == _this.catalogId)&&const DeepCollectionEquality().equals(other.authors, _this.authors)&&(identical(other.license, _this.license) || other.license == _this.license)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&const DeepCollectionEquality().equals(other.dependencies, _this.dependencies));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentPackManifest;
  return Object.hash(runtimeType,_this.format,_this.schemaVersion,_this.id,_this.name,_this.version,_this.rulesVersion,_this.catalogId,const DeepCollectionEquality().hash(_this.authors),_this.license,_this.description,const DeepCollectionEquality().hash(_this.languages),const DeepCollectionEquality().hash(_this.dependencies));
}

@override
String toString() {
  final _this = this as ContentPackManifest;
  return 'ContentPackManifest(format: ${_this.format}, schemaVersion: ${_this.schemaVersion}, id: ${_this.id}, name: ${_this.name}, version: ${_this.version}, rulesVersion: ${_this.rulesVersion}, catalogId: ${_this.catalogId}, authors: ${_this.authors}, license: ${_this.license}, description: ${_this.description}, languages: ${_this.languages}, dependencies: ${_this.dependencies})';
}


}

/// @nodoc
abstract mixin class $ContentPackManifestCopyWith<$Res>  {
  factory $ContentPackManifestCopyWith(ContentPackManifest value, $Res Function(ContentPackManifest) _then) = _$ContentPackManifestCopyWithImpl;
@useResult
$Res call({
 String format, int schemaVersion, String id, String name, String version, String rulesVersion, String? catalogId, List<String> authors, String license, String description, List<String> languages, List<PackDependency> dependencies
});




}
/// @nodoc
class _$ContentPackManifestCopyWithImpl<$Res>
    implements $ContentPackManifestCopyWith<$Res> {
  _$ContentPackManifestCopyWithImpl(this._self, this._then);

  final ContentPackManifest _self;
  final $Res Function(ContentPackManifest) _then;

/// Create a copy of ContentPackManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? schemaVersion = null,Object? id = null,Object? name = null,Object? version = null,Object? rulesVersion = null,Object? catalogId = freezed,Object? authors = null,Object? license = null,Object? description = null,Object? languages = null,Object? dependencies = null,}) {
  return _then(ContentPackManifest(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,rulesVersion: null == rulesVersion ? _self.rulesVersion : rulesVersion // ignore: cast_nullable_to_non_nullable
as String,catalogId: freezed == catalogId ? _self.catalogId : catalogId // ignore: cast_nullable_to_non_nullable
as String?,authors: null == authors ? _self.authors : authors // ignore: cast_nullable_to_non_nullable
as List<String>,license: null == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,dependencies: null == dependencies ? _self.dependencies : dependencies // ignore: cast_nullable_to_non_nullable
as List<PackDependency>,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentPackManifest].
extension ContentPackManifestPatterns on ContentPackManifest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentPackManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentPackManifest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentPackManifest value)  $default,){
final _that = this;
switch (_that) {
case _ContentPackManifest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentPackManifest value)?  $default,){
final _that = this;
switch (_that) {
case _ContentPackManifest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String format,  int schemaVersion,  String id,  String name,  String version,  String rulesVersion,  String? catalogId,  List<String> authors,  String license,  String description,  List<String> languages,  List<PackDependency> dependencies)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentPackManifest() when $default != null:
return $default(_that.format,_that.schemaVersion,_that.id,_that.name,_that.version,_that.rulesVersion,_that.catalogId,_that.authors,_that.license,_that.description,_that.languages,_that.dependencies);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String format,  int schemaVersion,  String id,  String name,  String version,  String rulesVersion,  String? catalogId,  List<String> authors,  String license,  String description,  List<String> languages,  List<PackDependency> dependencies)  $default,) {final _that = this;
switch (_that) {
case _ContentPackManifest():
return $default(_that.format,_that.schemaVersion,_that.id,_that.name,_that.version,_that.rulesVersion,_that.catalogId,_that.authors,_that.license,_that.description,_that.languages,_that.dependencies);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String format,  int schemaVersion,  String id,  String name,  String version,  String rulesVersion,  String? catalogId,  List<String> authors,  String license,  String description,  List<String> languages,  List<PackDependency> dependencies)?  $default,) {final _that = this;
switch (_that) {
case _ContentPackManifest() when $default != null:
return $default(_that.format,_that.schemaVersion,_that.id,_that.name,_that.version,_that.rulesVersion,_that.catalogId,_that.authors,_that.license,_that.description,_that.languages,_that.dependencies);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentPackManifest implements ContentPackManifest {
  const _ContentPackManifest({this.format = 'brom.content_pack', this.schemaVersion = 1, required this.id, required this.name, required this.version, this.rulesVersion = 'srd-5.1', this.catalogId,  List<String> authors = const <String>[], this.license = '', this.description = '',  List<String> languages = const <String>['pt-BR'],  List<PackDependency> dependencies = const <PackDependency>[]}): _authors = authors,_languages = languages,_dependencies = dependencies;
  factory _ContentPackManifest.fromJson(Map<String, dynamic> json) => _$ContentPackManifestFromJson(json);

@override@JsonKey() final  String format;
@override@JsonKey() final  int schemaVersion;
@override final  String id;
@override final  String name;
@override final  String version;
@override@JsonKey() final  String rulesVersion;
@override final  String? catalogId;
 final  List<String> _authors;
@override@JsonKey() List<String> get authors {
  if (_authors is EqualUnmodifiableListView) return _authors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_authors);
}

@override@JsonKey() final  String license;
@override@JsonKey() final  String description;
 final  List<String> _languages;
@override@JsonKey() List<String> get languages {
  if (_languages is EqualUnmodifiableListView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_languages);
}

 final  List<PackDependency> _dependencies;
@override@JsonKey() List<PackDependency> get dependencies {
  if (_dependencies is EqualUnmodifiableListView) return _dependencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dependencies);
}


/// Create a copy of ContentPackManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentPackManifestCopyWith<_ContentPackManifest> get copyWith => __$ContentPackManifestCopyWithImpl<_ContentPackManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentPackManifestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentPackManifest&&(identical(other.format, format) || other.format == format)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.version, version) || other.version == version)&&(identical(other.rulesVersion, rulesVersion) || other.rulesVersion == rulesVersion)&&(identical(other.catalogId, catalogId) || other.catalogId == catalogId)&&const DeepCollectionEquality().equals(other.authors, _authors)&&(identical(other.license, license) || other.license == license)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.languages, _languages)&&const DeepCollectionEquality().equals(other.dependencies, _dependencies));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,format,schemaVersion,id,name,version,rulesVersion,catalogId,const DeepCollectionEquality().hash(_authors),license,description,const DeepCollectionEquality().hash(_languages),const DeepCollectionEquality().hash(_dependencies));
}

@override
String toString() {
    return 'ContentPackManifest(format: $format, schemaVersion: $schemaVersion, id: $id, name: $name, version: $version, rulesVersion: $rulesVersion, catalogId: $catalogId, authors: $authors, license: $license, description: $description, languages: $languages, dependencies: $dependencies)';
}


}

/// @nodoc
abstract mixin class _$ContentPackManifestCopyWith<$Res> implements $ContentPackManifestCopyWith<$Res> {
  factory _$ContentPackManifestCopyWith(_ContentPackManifest value, $Res Function(_ContentPackManifest) _then) = __$ContentPackManifestCopyWithImpl;
@override @useResult
$Res call({
 String format, int schemaVersion, String id, String name, String version, String rulesVersion, String? catalogId, List<String> authors, String license, String description, List<String> languages, List<PackDependency> dependencies
});




}
/// @nodoc
class __$ContentPackManifestCopyWithImpl<$Res>
    implements _$ContentPackManifestCopyWith<$Res> {
  __$ContentPackManifestCopyWithImpl(this._self, this._then);

  final _ContentPackManifest _self;
  final $Res Function(_ContentPackManifest) _then;

/// Create a copy of ContentPackManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? schemaVersion = null,Object? id = null,Object? name = null,Object? version = null,Object? rulesVersion = null,Object? catalogId = freezed,Object? authors = null,Object? license = null,Object? description = null,Object? languages = null,Object? dependencies = null,}) {
  return _then(_ContentPackManifest(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,rulesVersion: null == rulesVersion ? _self.rulesVersion : rulesVersion // ignore: cast_nullable_to_non_nullable
as String,catalogId: freezed == catalogId ? _self.catalogId : catalogId // ignore: cast_nullable_to_non_nullable
as String?,authors: null == authors ? _self._authors : authors // ignore: cast_nullable_to_non_nullable
as List<String>,license: null == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,dependencies: null == dependencies ? _self._dependencies : dependencies // ignore: cast_nullable_to_non_nullable
as List<PackDependency>,
  ));
}


}

// dart format on
