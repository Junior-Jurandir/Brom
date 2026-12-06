// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'currency.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Currency {

 int get cp; int get sp; int get ep; int get gp; int get pp;
/// Create a copy of Currency
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrencyCopyWith<Currency> get copyWith => _$CurrencyCopyWithImpl<Currency>(this as Currency, _$identity);

  /// Serializes this Currency to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Currency;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Currency&&(identical(other.cp, _this.cp) || other.cp == _this.cp)&&(identical(other.sp, _this.sp) || other.sp == _this.sp)&&(identical(other.ep, _this.ep) || other.ep == _this.ep)&&(identical(other.gp, _this.gp) || other.gp == _this.gp)&&(identical(other.pp, _this.pp) || other.pp == _this.pp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Currency;
  return Object.hash(runtimeType,_this.cp,_this.sp,_this.ep,_this.gp,_this.pp);
}

@override
String toString() {
  final _this = this as Currency;
  return 'Currency(cp: ${_this.cp}, sp: ${_this.sp}, ep: ${_this.ep}, gp: ${_this.gp}, pp: ${_this.pp})';
}


}

/// @nodoc
abstract mixin class $CurrencyCopyWith<$Res>  {
  factory $CurrencyCopyWith(Currency value, $Res Function(Currency) _then) = _$CurrencyCopyWithImpl;
@useResult
$Res call({
 int cp, int sp, int ep, int gp, int pp
});




}
/// @nodoc
class _$CurrencyCopyWithImpl<$Res>
    implements $CurrencyCopyWith<$Res> {
  _$CurrencyCopyWithImpl(this._self, this._then);

  final Currency _self;
  final $Res Function(Currency) _then;

/// Create a copy of Currency
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cp = null,Object? sp = null,Object? ep = null,Object? gp = null,Object? pp = null,}) {
  return _then(Currency(
cp: null == cp ? _self.cp : cp // ignore: cast_nullable_to_non_nullable
as int,sp: null == sp ? _self.sp : sp // ignore: cast_nullable_to_non_nullable
as int,ep: null == ep ? _self.ep : ep // ignore: cast_nullable_to_non_nullable
as int,gp: null == gp ? _self.gp : gp // ignore: cast_nullable_to_non_nullable
as int,pp: null == pp ? _self.pp : pp // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Currency].
extension CurrencyPatterns on Currency {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Currency value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Currency() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Currency value)  $default,){
final _that = this;
switch (_that) {
case _Currency():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Currency value)?  $default,){
final _that = this;
switch (_that) {
case _Currency() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int cp,  int sp,  int ep,  int gp,  int pp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Currency() when $default != null:
return $default(_that.cp,_that.sp,_that.ep,_that.gp,_that.pp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int cp,  int sp,  int ep,  int gp,  int pp)  $default,) {final _that = this;
switch (_that) {
case _Currency():
return $default(_that.cp,_that.sp,_that.ep,_that.gp,_that.pp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int cp,  int sp,  int ep,  int gp,  int pp)?  $default,) {final _that = this;
switch (_that) {
case _Currency() when $default != null:
return $default(_that.cp,_that.sp,_that.ep,_that.gp,_that.pp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Currency extends Currency {
  const _Currency({this.cp = 0, this.sp = 0, this.ep = 0, this.gp = 0, this.pp = 0}): super._();
  factory _Currency.fromJson(Map<String, dynamic> json) => _$CurrencyFromJson(json);

@override@JsonKey() final  int cp;
@override@JsonKey() final  int sp;
@override@JsonKey() final  int ep;
@override@JsonKey() final  int gp;
@override@JsonKey() final  int pp;

/// Create a copy of Currency
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrencyCopyWith<_Currency> get copyWith => __$CurrencyCopyWithImpl<_Currency>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CurrencyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Currency&&(identical(other.cp, cp) || other.cp == cp)&&(identical(other.sp, sp) || other.sp == sp)&&(identical(other.ep, ep) || other.ep == ep)&&(identical(other.gp, gp) || other.gp == gp)&&(identical(other.pp, pp) || other.pp == pp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cp,sp,ep,gp,pp);
}

@override
String toString() {
    return 'Currency(cp: $cp, sp: $sp, ep: $ep, gp: $gp, pp: $pp)';
}


}

/// @nodoc
abstract mixin class _$CurrencyCopyWith<$Res> implements $CurrencyCopyWith<$Res> {
  factory _$CurrencyCopyWith(_Currency value, $Res Function(_Currency) _then) = __$CurrencyCopyWithImpl;
@override @useResult
$Res call({
 int cp, int sp, int ep, int gp, int pp
});




}
/// @nodoc
class __$CurrencyCopyWithImpl<$Res>
    implements _$CurrencyCopyWith<$Res> {
  __$CurrencyCopyWithImpl(this._self, this._then);

  final _Currency _self;
  final $Res Function(_Currency) _then;

/// Create a copy of Currency
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cp = null,Object? sp = null,Object? ep = null,Object? gp = null,Object? pp = null,}) {
  return _then(_Currency(
cp: null == cp ? _self.cp : cp // ignore: cast_nullable_to_non_nullable
as int,sp: null == sp ? _self.sp : sp // ignore: cast_nullable_to_non_nullable
as int,ep: null == ep ? _self.ep : ep // ignore: cast_nullable_to_non_nullable
as int,gp: null == gp ? _self.gp : gp // ignore: cast_nullable_to_non_nullable
as int,pp: null == pp ? _self.pp : pp // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
