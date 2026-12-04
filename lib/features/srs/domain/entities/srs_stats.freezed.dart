// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'srs_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SrsStats {

 int get total; int get due; int get newCards; int get suspended; int get songs; Map<String, int> get jlpt;
/// Create a copy of SrsStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SrsStatsCopyWith<SrsStats> get copyWith => _$SrsStatsCopyWithImpl<SrsStats>(this as SrsStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SrsStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SrsStats&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.due, _this.due) || other.due == _this.due)&&(identical(other.newCards, _this.newCards) || other.newCards == _this.newCards)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.songs, _this.songs) || other.songs == _this.songs)&&const DeepCollectionEquality().equals(other.jlpt, _this.jlpt));
}


@override
int get hashCode {
  final _this = this as SrsStats;
  return Object.hash(runtimeType,_this.total,_this.due,_this.newCards,_this.suspended,_this.songs,const DeepCollectionEquality().hash(_this.jlpt));
}

@override
String toString() {
  final _this = this as SrsStats;
  return 'SrsStats(total: ${_this.total}, due: ${_this.due}, newCards: ${_this.newCards}, suspended: ${_this.suspended}, songs: ${_this.songs}, jlpt: ${_this.jlpt})';
}


}

/// @nodoc
abstract mixin class $SrsStatsCopyWith<$Res>  {
  factory $SrsStatsCopyWith(SrsStats value, $Res Function(SrsStats) _then) = _$SrsStatsCopyWithImpl;
@useResult
$Res call({
 int total, int due, int newCards, int suspended, int songs, Map<String, int> jlpt
});




}
/// @nodoc
class _$SrsStatsCopyWithImpl<$Res>
    implements $SrsStatsCopyWith<$Res> {
  _$SrsStatsCopyWithImpl(this._self, this._then);

  final SrsStats _self;
  final $Res Function(SrsStats) _then;

/// Create a copy of SrsStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? due = null,Object? newCards = null,Object? suspended = null,Object? songs = null,Object? jlpt = null,}) {
  return _then(SrsStats(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as int,newCards: null == newCards ? _self.newCards : newCards // ignore: cast_nullable_to_non_nullable
as int,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as int,songs: null == songs ? _self.songs : songs // ignore: cast_nullable_to_non_nullable
as int,jlpt: null == jlpt ? _self.jlpt : jlpt // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [SrsStats].
extension SrsStatsPatterns on SrsStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SrsStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SrsStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SrsStats value)  $default,){
final _that = this;
switch (_that) {
case _SrsStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SrsStats value)?  $default,){
final _that = this;
switch (_that) {
case _SrsStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  int due,  int newCards,  int suspended,  int songs,  Map<String, int> jlpt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SrsStats() when $default != null:
return $default(_that.total,_that.due,_that.newCards,_that.suspended,_that.songs,_that.jlpt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  int due,  int newCards,  int suspended,  int songs,  Map<String, int> jlpt)  $default,) {final _that = this;
switch (_that) {
case _SrsStats():
return $default(_that.total,_that.due,_that.newCards,_that.suspended,_that.songs,_that.jlpt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  int due,  int newCards,  int suspended,  int songs,  Map<String, int> jlpt)?  $default,) {final _that = this;
switch (_that) {
case _SrsStats() when $default != null:
return $default(_that.total,_that.due,_that.newCards,_that.suspended,_that.songs,_that.jlpt);case _:
  return null;

}
}

}

/// @nodoc


class _SrsStats implements SrsStats {
  const _SrsStats({this.total = 0, this.due = 0, this.newCards = 0, this.suspended = 0, this.songs = 0,  Map<String, int> jlpt = const <String, int>{}}): _jlpt = jlpt;
  

@override@JsonKey() final  int total;
@override@JsonKey() final  int due;
@override@JsonKey() final  int newCards;
@override@JsonKey() final  int suspended;
@override@JsonKey() final  int songs;
 final  Map<String, int> _jlpt;
@override@JsonKey() Map<String, int> get jlpt {
  if (_jlpt is EqualUnmodifiableMapView) return _jlpt;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_jlpt);
}


/// Create a copy of SrsStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SrsStatsCopyWith<_SrsStats> get copyWith => __$SrsStatsCopyWithImpl<_SrsStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SrsStats&&(identical(other.total, total) || other.total == total)&&(identical(other.due, due) || other.due == due)&&(identical(other.newCards, newCards) || other.newCards == newCards)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.songs, songs) || other.songs == songs)&&const DeepCollectionEquality().equals(other.jlpt, _jlpt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,total,due,newCards,suspended,songs,const DeepCollectionEquality().hash(_jlpt));
}

@override
String toString() {
    return 'SrsStats(total: $total, due: $due, newCards: $newCards, suspended: $suspended, songs: $songs, jlpt: $jlpt)';
}


}

/// @nodoc
abstract mixin class _$SrsStatsCopyWith<$Res> implements $SrsStatsCopyWith<$Res> {
  factory _$SrsStatsCopyWith(_SrsStats value, $Res Function(_SrsStats) _then) = __$SrsStatsCopyWithImpl;
@override @useResult
$Res call({
 int total, int due, int newCards, int suspended, int songs, Map<String, int> jlpt
});




}
/// @nodoc
class __$SrsStatsCopyWithImpl<$Res>
    implements _$SrsStatsCopyWith<$Res> {
  __$SrsStatsCopyWithImpl(this._self, this._then);

  final _SrsStats _self;
  final $Res Function(_SrsStats) _then;

/// Create a copy of SrsStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? due = null,Object? newCards = null,Object? suspended = null,Object? songs = null,Object? jlpt = null,}) {
  return _then(_SrsStats(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as int,newCards: null == newCards ? _self.newCards : newCards // ignore: cast_nullable_to_non_nullable
as int,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as int,songs: null == songs ? _self.songs : songs // ignore: cast_nullable_to_non_nullable
as int,jlpt: null == jlpt ? _self._jlpt : jlpt // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

// dart format on
