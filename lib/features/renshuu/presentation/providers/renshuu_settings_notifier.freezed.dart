// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'renshuu_settings_notifier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RenshuuSettingsState {

 String? get apiKey; String? get profileName;
/// Create a copy of RenshuuSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenshuuSettingsStateCopyWith<RenshuuSettingsState> get copyWith => _$RenshuuSettingsStateCopyWithImpl<RenshuuSettingsState>(this as RenshuuSettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RenshuuSettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenshuuSettingsState&&(identical(other.apiKey, _this.apiKey) || other.apiKey == _this.apiKey)&&(identical(other.profileName, _this.profileName) || other.profileName == _this.profileName));
}


@override
int get hashCode {
  final _this = this as RenshuuSettingsState;
  return Object.hash(runtimeType,_this.apiKey,_this.profileName);
}

@override
String toString() {
  final _this = this as RenshuuSettingsState;
  return 'RenshuuSettingsState(apiKey: ${_this.apiKey}, profileName: ${_this.profileName})';
}


}

/// @nodoc
abstract mixin class $RenshuuSettingsStateCopyWith<$Res>  {
  factory $RenshuuSettingsStateCopyWith(RenshuuSettingsState value, $Res Function(RenshuuSettingsState) _then) = _$RenshuuSettingsStateCopyWithImpl;
@useResult
$Res call({
 String? apiKey, String? profileName
});




}
/// @nodoc
class _$RenshuuSettingsStateCopyWithImpl<$Res>
    implements $RenshuuSettingsStateCopyWith<$Res> {
  _$RenshuuSettingsStateCopyWithImpl(this._self, this._then);

  final RenshuuSettingsState _self;
  final $Res Function(RenshuuSettingsState) _then;

/// Create a copy of RenshuuSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? apiKey = freezed,Object? profileName = freezed,}) {
  return _then(RenshuuSettingsState(
apiKey: freezed == apiKey ? _self.apiKey : apiKey // ignore: cast_nullable_to_non_nullable
as String?,profileName: freezed == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RenshuuSettingsState].
extension RenshuuSettingsStatePatterns on RenshuuSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenshuuSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenshuuSettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenshuuSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _RenshuuSettingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenshuuSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _RenshuuSettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? apiKey,  String? profileName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenshuuSettingsState() when $default != null:
return $default(_that.apiKey,_that.profileName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? apiKey,  String? profileName)  $default,) {final _that = this;
switch (_that) {
case _RenshuuSettingsState():
return $default(_that.apiKey,_that.profileName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? apiKey,  String? profileName)?  $default,) {final _that = this;
switch (_that) {
case _RenshuuSettingsState() when $default != null:
return $default(_that.apiKey,_that.profileName);case _:
  return null;

}
}

}

/// @nodoc


class _RenshuuSettingsState extends RenshuuSettingsState {
  const _RenshuuSettingsState({this.apiKey, this.profileName}): super._();
  

@override final  String? apiKey;
@override final  String? profileName;

/// Create a copy of RenshuuSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenshuuSettingsStateCopyWith<_RenshuuSettingsState> get copyWith => __$RenshuuSettingsStateCopyWithImpl<_RenshuuSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenshuuSettingsState&&(identical(other.apiKey, apiKey) || other.apiKey == apiKey)&&(identical(other.profileName, profileName) || other.profileName == profileName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,apiKey,profileName);
}

@override
String toString() {
    return 'RenshuuSettingsState(apiKey: $apiKey, profileName: $profileName)';
}


}

/// @nodoc
abstract mixin class _$RenshuuSettingsStateCopyWith<$Res> implements $RenshuuSettingsStateCopyWith<$Res> {
  factory _$RenshuuSettingsStateCopyWith(_RenshuuSettingsState value, $Res Function(_RenshuuSettingsState) _then) = __$RenshuuSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 String? apiKey, String? profileName
});




}
/// @nodoc
class __$RenshuuSettingsStateCopyWithImpl<$Res>
    implements _$RenshuuSettingsStateCopyWith<$Res> {
  __$RenshuuSettingsStateCopyWithImpl(this._self, this._then);

  final _RenshuuSettingsState _self;
  final $Res Function(_RenshuuSettingsState) _then;

/// Create a copy of RenshuuSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? apiKey = freezed,Object? profileName = freezed,}) {
  return _then(_RenshuuSettingsState(
apiKey: freezed == apiKey ? _self.apiKey : apiKey // ignore: cast_nullable_to_non_nullable
as String?,profileName: freezed == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
