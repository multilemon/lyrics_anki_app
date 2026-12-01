// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'renshuu_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RenshuuApiUsage {

@JsonKey(name: 'calls_today') int get callsToday;@JsonKey(name: 'daily_allowance') int get dailyAllowance;
/// Create a copy of RenshuuApiUsage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenshuuApiUsageCopyWith<RenshuuApiUsage> get copyWith => _$RenshuuApiUsageCopyWithImpl<RenshuuApiUsage>(this as RenshuuApiUsage, _$identity);

  /// Serializes this RenshuuApiUsage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RenshuuApiUsage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenshuuApiUsage&&(identical(other.callsToday, _this.callsToday) || other.callsToday == _this.callsToday)&&(identical(other.dailyAllowance, _this.dailyAllowance) || other.dailyAllowance == _this.dailyAllowance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RenshuuApiUsage;
  return Object.hash(runtimeType,_this.callsToday,_this.dailyAllowance);
}

@override
String toString() {
  final _this = this as RenshuuApiUsage;
  return 'RenshuuApiUsage(callsToday: ${_this.callsToday}, dailyAllowance: ${_this.dailyAllowance})';
}


}

/// @nodoc
abstract mixin class $RenshuuApiUsageCopyWith<$Res>  {
  factory $RenshuuApiUsageCopyWith(RenshuuApiUsage value, $Res Function(RenshuuApiUsage) _then) = _$RenshuuApiUsageCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'calls_today') int callsToday,@JsonKey(name: 'daily_allowance') int dailyAllowance
});




}
/// @nodoc
class _$RenshuuApiUsageCopyWithImpl<$Res>
    implements $RenshuuApiUsageCopyWith<$Res> {
  _$RenshuuApiUsageCopyWithImpl(this._self, this._then);

  final RenshuuApiUsage _self;
  final $Res Function(RenshuuApiUsage) _then;

/// Create a copy of RenshuuApiUsage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? callsToday = null,Object? dailyAllowance = null,}) {
  return _then(RenshuuApiUsage(
callsToday: null == callsToday ? _self.callsToday : callsToday // ignore: cast_nullable_to_non_nullable
as int,dailyAllowance: null == dailyAllowance ? _self.dailyAllowance : dailyAllowance // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RenshuuApiUsage].
extension RenshuuApiUsagePatterns on RenshuuApiUsage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenshuuApiUsage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenshuuApiUsage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenshuuApiUsage value)  $default,){
final _that = this;
switch (_that) {
case _RenshuuApiUsage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenshuuApiUsage value)?  $default,){
final _that = this;
switch (_that) {
case _RenshuuApiUsage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'calls_today')  int callsToday, @JsonKey(name: 'daily_allowance')  int dailyAllowance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenshuuApiUsage() when $default != null:
return $default(_that.callsToday,_that.dailyAllowance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'calls_today')  int callsToday, @JsonKey(name: 'daily_allowance')  int dailyAllowance)  $default,) {final _that = this;
switch (_that) {
case _RenshuuApiUsage():
return $default(_that.callsToday,_that.dailyAllowance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'calls_today')  int callsToday, @JsonKey(name: 'daily_allowance')  int dailyAllowance)?  $default,) {final _that = this;
switch (_that) {
case _RenshuuApiUsage() when $default != null:
return $default(_that.callsToday,_that.dailyAllowance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RenshuuApiUsage implements RenshuuApiUsage {
  const _RenshuuApiUsage({@JsonKey(name: 'calls_today') required this.callsToday, @JsonKey(name: 'daily_allowance') required this.dailyAllowance});
  factory _RenshuuApiUsage.fromJson(Map<String, dynamic> json) => _$RenshuuApiUsageFromJson(json);

@override@JsonKey(name: 'calls_today') final  int callsToday;
@override@JsonKey(name: 'daily_allowance') final  int dailyAllowance;

/// Create a copy of RenshuuApiUsage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenshuuApiUsageCopyWith<_RenshuuApiUsage> get copyWith => __$RenshuuApiUsageCopyWithImpl<_RenshuuApiUsage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RenshuuApiUsageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenshuuApiUsage&&(identical(other.callsToday, callsToday) || other.callsToday == callsToday)&&(identical(other.dailyAllowance, dailyAllowance) || other.dailyAllowance == dailyAllowance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,callsToday,dailyAllowance);
}

@override
String toString() {
    return 'RenshuuApiUsage(callsToday: $callsToday, dailyAllowance: $dailyAllowance)';
}


}

/// @nodoc
abstract mixin class _$RenshuuApiUsageCopyWith<$Res> implements $RenshuuApiUsageCopyWith<$Res> {
  factory _$RenshuuApiUsageCopyWith(_RenshuuApiUsage value, $Res Function(_RenshuuApiUsage) _then) = __$RenshuuApiUsageCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'calls_today') int callsToday,@JsonKey(name: 'daily_allowance') int dailyAllowance
});




}
/// @nodoc
class __$RenshuuApiUsageCopyWithImpl<$Res>
    implements _$RenshuuApiUsageCopyWith<$Res> {
  __$RenshuuApiUsageCopyWithImpl(this._self, this._then);

  final _RenshuuApiUsage _self;
  final $Res Function(_RenshuuApiUsage) _then;

/// Create a copy of RenshuuApiUsage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? callsToday = null,Object? dailyAllowance = null,}) {
  return _then(_RenshuuApiUsage(
callsToday: null == callsToday ? _self.callsToday : callsToday // ignore: cast_nullable_to_non_nullable
as int,dailyAllowance: null == dailyAllowance ? _self.dailyAllowance : dailyAllowance // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RenshuuProfile {

 int get id;@JsonKey(name: 'real_name') String get realName;@JsonKey(name: 'adventure_level') int get adventureLevel; String? get kao;@JsonKey(name: 'api_usage') RenshuuApiUsage? get apiUsage;
/// Create a copy of RenshuuProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenshuuProfileCopyWith<RenshuuProfile> get copyWith => _$RenshuuProfileCopyWithImpl<RenshuuProfile>(this as RenshuuProfile, _$identity);

  /// Serializes this RenshuuProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RenshuuProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenshuuProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.realName, _this.realName) || other.realName == _this.realName)&&(identical(other.adventureLevel, _this.adventureLevel) || other.adventureLevel == _this.adventureLevel)&&(identical(other.kao, _this.kao) || other.kao == _this.kao)&&(identical(other.apiUsage, _this.apiUsage) || other.apiUsage == _this.apiUsage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RenshuuProfile;
  return Object.hash(runtimeType,_this.id,_this.realName,_this.adventureLevel,_this.kao,_this.apiUsage);
}

@override
String toString() {
  final _this = this as RenshuuProfile;
  return 'RenshuuProfile(id: ${_this.id}, realName: ${_this.realName}, adventureLevel: ${_this.adventureLevel}, kao: ${_this.kao}, apiUsage: ${_this.apiUsage})';
}


}

/// @nodoc
abstract mixin class $RenshuuProfileCopyWith<$Res>  {
  factory $RenshuuProfileCopyWith(RenshuuProfile value, $Res Function(RenshuuProfile) _then) = _$RenshuuProfileCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'real_name') String realName,@JsonKey(name: 'adventure_level') int adventureLevel, String? kao,@JsonKey(name: 'api_usage') RenshuuApiUsage? apiUsage
});


$RenshuuApiUsageCopyWith<$Res>? get apiUsage;

}
/// @nodoc
class _$RenshuuProfileCopyWithImpl<$Res>
    implements $RenshuuProfileCopyWith<$Res> {
  _$RenshuuProfileCopyWithImpl(this._self, this._then);

  final RenshuuProfile _self;
  final $Res Function(RenshuuProfile) _then;

/// Create a copy of RenshuuProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? realName = null,Object? adventureLevel = null,Object? kao = freezed,Object? apiUsage = freezed,}) {
  return _then(RenshuuProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,realName: null == realName ? _self.realName : realName // ignore: cast_nullable_to_non_nullable
as String,adventureLevel: null == adventureLevel ? _self.adventureLevel : adventureLevel // ignore: cast_nullable_to_non_nullable
as int,kao: freezed == kao ? _self.kao : kao // ignore: cast_nullable_to_non_nullable
as String?,apiUsage: freezed == apiUsage ? _self.apiUsage : apiUsage // ignore: cast_nullable_to_non_nullable
as RenshuuApiUsage?,
  ));
}
/// Create a copy of RenshuuProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RenshuuApiUsageCopyWith<$Res>? get apiUsage {
    if (_self.apiUsage == null) {
    return null;
  }

  return $RenshuuApiUsageCopyWith<$Res>(_self.apiUsage!, (value) {
    return _then(_self.copyWith(apiUsage: value));
  });
}
}


/// Adds pattern-matching-related methods to [RenshuuProfile].
extension RenshuuProfilePatterns on RenshuuProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenshuuProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenshuuProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenshuuProfile value)  $default,){
final _that = this;
switch (_that) {
case _RenshuuProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenshuuProfile value)?  $default,){
final _that = this;
switch (_that) {
case _RenshuuProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'real_name')  String realName, @JsonKey(name: 'adventure_level')  int adventureLevel,  String? kao, @JsonKey(name: 'api_usage')  RenshuuApiUsage? apiUsage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenshuuProfile() when $default != null:
return $default(_that.id,_that.realName,_that.adventureLevel,_that.kao,_that.apiUsage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'real_name')  String realName, @JsonKey(name: 'adventure_level')  int adventureLevel,  String? kao, @JsonKey(name: 'api_usage')  RenshuuApiUsage? apiUsage)  $default,) {final _that = this;
switch (_that) {
case _RenshuuProfile():
return $default(_that.id,_that.realName,_that.adventureLevel,_that.kao,_that.apiUsage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'real_name')  String realName, @JsonKey(name: 'adventure_level')  int adventureLevel,  String? kao, @JsonKey(name: 'api_usage')  RenshuuApiUsage? apiUsage)?  $default,) {final _that = this;
switch (_that) {
case _RenshuuProfile() when $default != null:
return $default(_that.id,_that.realName,_that.adventureLevel,_that.kao,_that.apiUsage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RenshuuProfile implements RenshuuProfile {
  const _RenshuuProfile({required this.id, @JsonKey(name: 'real_name') required this.realName, @JsonKey(name: 'adventure_level') this.adventureLevel = 0, this.kao, @JsonKey(name: 'api_usage') this.apiUsage});
  factory _RenshuuProfile.fromJson(Map<String, dynamic> json) => _$RenshuuProfileFromJson(json);

@override final  int id;
@override@JsonKey(name: 'real_name') final  String realName;
@override@JsonKey(name: 'adventure_level') final  int adventureLevel;
@override final  String? kao;
@override@JsonKey(name: 'api_usage') final  RenshuuApiUsage? apiUsage;

/// Create a copy of RenshuuProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenshuuProfileCopyWith<_RenshuuProfile> get copyWith => __$RenshuuProfileCopyWithImpl<_RenshuuProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RenshuuProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenshuuProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.realName, realName) || other.realName == realName)&&(identical(other.adventureLevel, adventureLevel) || other.adventureLevel == adventureLevel)&&(identical(other.kao, kao) || other.kao == kao)&&(identical(other.apiUsage, apiUsage) || other.apiUsage == apiUsage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,realName,adventureLevel,kao,apiUsage);
}

@override
String toString() {
    return 'RenshuuProfile(id: $id, realName: $realName, adventureLevel: $adventureLevel, kao: $kao, apiUsage: $apiUsage)';
}


}

/// @nodoc
abstract mixin class _$RenshuuProfileCopyWith<$Res> implements $RenshuuProfileCopyWith<$Res> {
  factory _$RenshuuProfileCopyWith(_RenshuuProfile value, $Res Function(_RenshuuProfile) _then) = __$RenshuuProfileCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'real_name') String realName,@JsonKey(name: 'adventure_level') int adventureLevel, String? kao,@JsonKey(name: 'api_usage') RenshuuApiUsage? apiUsage
});


@override $RenshuuApiUsageCopyWith<$Res>? get apiUsage;

}
/// @nodoc
class __$RenshuuProfileCopyWithImpl<$Res>
    implements _$RenshuuProfileCopyWith<$Res> {
  __$RenshuuProfileCopyWithImpl(this._self, this._then);

  final _RenshuuProfile _self;
  final $Res Function(_RenshuuProfile) _then;

/// Create a copy of RenshuuProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? realName = null,Object? adventureLevel = null,Object? kao = freezed,Object? apiUsage = freezed,}) {
  return _then(_RenshuuProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,realName: null == realName ? _self.realName : realName // ignore: cast_nullable_to_non_nullable
as String,adventureLevel: null == adventureLevel ? _self.adventureLevel : adventureLevel // ignore: cast_nullable_to_non_nullable
as int,kao: freezed == kao ? _self.kao : kao // ignore: cast_nullable_to_non_nullable
as String?,apiUsage: freezed == apiUsage ? _self.apiUsage : apiUsage // ignore: cast_nullable_to_non_nullable
as RenshuuApiUsage?,
  ));
}

/// Create a copy of RenshuuProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RenshuuApiUsageCopyWith<$Res>? get apiUsage {
    if (_self.apiUsage == null) {
    return null;
  }

  return $RenshuuApiUsageCopyWith<$Res>(_self.apiUsage!, (value) {
    return _then(_self.copyWith(apiUsage: value));
  });
}
}

// dart format on
