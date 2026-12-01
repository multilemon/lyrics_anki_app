// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'renshuu_sync_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RenshuuSyncProgress {

 int get completed; int get total; String get currentLabel;
/// Create a copy of RenshuuSyncProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenshuuSyncProgressCopyWith<RenshuuSyncProgress> get copyWith => _$RenshuuSyncProgressCopyWithImpl<RenshuuSyncProgress>(this as RenshuuSyncProgress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RenshuuSyncProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenshuuSyncProgress&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.currentLabel, _this.currentLabel) || other.currentLabel == _this.currentLabel));
}


@override
int get hashCode {
  final _this = this as RenshuuSyncProgress;
  return Object.hash(runtimeType,_this.completed,_this.total,_this.currentLabel);
}

@override
String toString() {
  final _this = this as RenshuuSyncProgress;
  return 'RenshuuSyncProgress(completed: ${_this.completed}, total: ${_this.total}, currentLabel: ${_this.currentLabel})';
}


}

/// @nodoc
abstract mixin class $RenshuuSyncProgressCopyWith<$Res>  {
  factory $RenshuuSyncProgressCopyWith(RenshuuSyncProgress value, $Res Function(RenshuuSyncProgress) _then) = _$RenshuuSyncProgressCopyWithImpl;
@useResult
$Res call({
 int completed, int total, String currentLabel
});




}
/// @nodoc
class _$RenshuuSyncProgressCopyWithImpl<$Res>
    implements $RenshuuSyncProgressCopyWith<$Res> {
  _$RenshuuSyncProgressCopyWithImpl(this._self, this._then);

  final RenshuuSyncProgress _self;
  final $Res Function(RenshuuSyncProgress) _then;

/// Create a copy of RenshuuSyncProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? completed = null,Object? total = null,Object? currentLabel = null,}) {
  return _then(RenshuuSyncProgress(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,currentLabel: null == currentLabel ? _self.currentLabel : currentLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RenshuuSyncProgress].
extension RenshuuSyncProgressPatterns on RenshuuSyncProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenshuuSyncProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenshuuSyncProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenshuuSyncProgress value)  $default,){
final _that = this;
switch (_that) {
case _RenshuuSyncProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenshuuSyncProgress value)?  $default,){
final _that = this;
switch (_that) {
case _RenshuuSyncProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int completed,  int total,  String currentLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenshuuSyncProgress() when $default != null:
return $default(_that.completed,_that.total,_that.currentLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int completed,  int total,  String currentLabel)  $default,) {final _that = this;
switch (_that) {
case _RenshuuSyncProgress():
return $default(_that.completed,_that.total,_that.currentLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int completed,  int total,  String currentLabel)?  $default,) {final _that = this;
switch (_that) {
case _RenshuuSyncProgress() when $default != null:
return $default(_that.completed,_that.total,_that.currentLabel);case _:
  return null;

}
}

}

/// @nodoc


class _RenshuuSyncProgress implements RenshuuSyncProgress {
  const _RenshuuSyncProgress({required this.completed, required this.total, required this.currentLabel});
  

@override final  int completed;
@override final  int total;
@override final  String currentLabel;

/// Create a copy of RenshuuSyncProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenshuuSyncProgressCopyWith<_RenshuuSyncProgress> get copyWith => __$RenshuuSyncProgressCopyWithImpl<_RenshuuSyncProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenshuuSyncProgress&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.total, total) || other.total == total)&&(identical(other.currentLabel, currentLabel) || other.currentLabel == currentLabel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,completed,total,currentLabel);
}

@override
String toString() {
    return 'RenshuuSyncProgress(completed: $completed, total: $total, currentLabel: $currentLabel)';
}


}

/// @nodoc
abstract mixin class _$RenshuuSyncProgressCopyWith<$Res> implements $RenshuuSyncProgressCopyWith<$Res> {
  factory _$RenshuuSyncProgressCopyWith(_RenshuuSyncProgress value, $Res Function(_RenshuuSyncProgress) _then) = __$RenshuuSyncProgressCopyWithImpl;
@override @useResult
$Res call({
 int completed, int total, String currentLabel
});




}
/// @nodoc
class __$RenshuuSyncProgressCopyWithImpl<$Res>
    implements _$RenshuuSyncProgressCopyWith<$Res> {
  __$RenshuuSyncProgressCopyWithImpl(this._self, this._then);

  final _RenshuuSyncProgress _self;
  final $Res Function(_RenshuuSyncProgress) _then;

/// Create a copy of RenshuuSyncProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? completed = null,Object? total = null,Object? currentLabel = null,}) {
  return _then(_RenshuuSyncProgress(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,currentLabel: null == currentLabel ? _self.currentLabel : currentLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RenshuuSyncResult {

 int get addedCount; int get skippedCount; List<String> get unmatchedItems; List<String> get failedItems; RenshuuApiUsage? get apiUsage;
/// Create a copy of RenshuuSyncResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenshuuSyncResultCopyWith<RenshuuSyncResult> get copyWith => _$RenshuuSyncResultCopyWithImpl<RenshuuSyncResult>(this as RenshuuSyncResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RenshuuSyncResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenshuuSyncResult&&(identical(other.addedCount, _this.addedCount) || other.addedCount == _this.addedCount)&&(identical(other.skippedCount, _this.skippedCount) || other.skippedCount == _this.skippedCount)&&const DeepCollectionEquality().equals(other.unmatchedItems, _this.unmatchedItems)&&const DeepCollectionEquality().equals(other.failedItems, _this.failedItems)&&(identical(other.apiUsage, _this.apiUsage) || other.apiUsage == _this.apiUsage));
}


@override
int get hashCode {
  final _this = this as RenshuuSyncResult;
  return Object.hash(runtimeType,_this.addedCount,_this.skippedCount,const DeepCollectionEquality().hash(_this.unmatchedItems),const DeepCollectionEquality().hash(_this.failedItems),_this.apiUsage);
}

@override
String toString() {
  final _this = this as RenshuuSyncResult;
  return 'RenshuuSyncResult(addedCount: ${_this.addedCount}, skippedCount: ${_this.skippedCount}, unmatchedItems: ${_this.unmatchedItems}, failedItems: ${_this.failedItems}, apiUsage: ${_this.apiUsage})';
}


}

/// @nodoc
abstract mixin class $RenshuuSyncResultCopyWith<$Res>  {
  factory $RenshuuSyncResultCopyWith(RenshuuSyncResult value, $Res Function(RenshuuSyncResult) _then) = _$RenshuuSyncResultCopyWithImpl;
@useResult
$Res call({
 int addedCount, int skippedCount, List<String> unmatchedItems, List<String> failedItems, RenshuuApiUsage? apiUsage
});


$RenshuuApiUsageCopyWith<$Res>? get apiUsage;

}
/// @nodoc
class _$RenshuuSyncResultCopyWithImpl<$Res>
    implements $RenshuuSyncResultCopyWith<$Res> {
  _$RenshuuSyncResultCopyWithImpl(this._self, this._then);

  final RenshuuSyncResult _self;
  final $Res Function(RenshuuSyncResult) _then;

/// Create a copy of RenshuuSyncResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? addedCount = null,Object? skippedCount = null,Object? unmatchedItems = null,Object? failedItems = null,Object? apiUsage = freezed,}) {
  return _then(RenshuuSyncResult(
addedCount: null == addedCount ? _self.addedCount : addedCount // ignore: cast_nullable_to_non_nullable
as int,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,unmatchedItems: null == unmatchedItems ? _self.unmatchedItems : unmatchedItems // ignore: cast_nullable_to_non_nullable
as List<String>,failedItems: null == failedItems ? _self.failedItems : failedItems // ignore: cast_nullable_to_non_nullable
as List<String>,apiUsage: freezed == apiUsage ? _self.apiUsage : apiUsage // ignore: cast_nullable_to_non_nullable
as RenshuuApiUsage?,
  ));
}
/// Create a copy of RenshuuSyncResult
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


/// Adds pattern-matching-related methods to [RenshuuSyncResult].
extension RenshuuSyncResultPatterns on RenshuuSyncResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenshuuSyncResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenshuuSyncResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenshuuSyncResult value)  $default,){
final _that = this;
switch (_that) {
case _RenshuuSyncResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenshuuSyncResult value)?  $default,){
final _that = this;
switch (_that) {
case _RenshuuSyncResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int addedCount,  int skippedCount,  List<String> unmatchedItems,  List<String> failedItems,  RenshuuApiUsage? apiUsage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenshuuSyncResult() when $default != null:
return $default(_that.addedCount,_that.skippedCount,_that.unmatchedItems,_that.failedItems,_that.apiUsage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int addedCount,  int skippedCount,  List<String> unmatchedItems,  List<String> failedItems,  RenshuuApiUsage? apiUsage)  $default,) {final _that = this;
switch (_that) {
case _RenshuuSyncResult():
return $default(_that.addedCount,_that.skippedCount,_that.unmatchedItems,_that.failedItems,_that.apiUsage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int addedCount,  int skippedCount,  List<String> unmatchedItems,  List<String> failedItems,  RenshuuApiUsage? apiUsage)?  $default,) {final _that = this;
switch (_that) {
case _RenshuuSyncResult() when $default != null:
return $default(_that.addedCount,_that.skippedCount,_that.unmatchedItems,_that.failedItems,_that.apiUsage);case _:
  return null;

}
}

}

/// @nodoc


class _RenshuuSyncResult implements RenshuuSyncResult {
  const _RenshuuSyncResult({this.addedCount = 0, this.skippedCount = 0,  List<String> unmatchedItems = const <String>[],  List<String> failedItems = const <String>[], this.apiUsage}): _unmatchedItems = unmatchedItems,_failedItems = failedItems;
  

@override@JsonKey() final  int addedCount;
@override@JsonKey() final  int skippedCount;
 final  List<String> _unmatchedItems;
@override@JsonKey() List<String> get unmatchedItems {
  if (_unmatchedItems is EqualUnmodifiableListView) return _unmatchedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unmatchedItems);
}

 final  List<String> _failedItems;
@override@JsonKey() List<String> get failedItems {
  if (_failedItems is EqualUnmodifiableListView) return _failedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_failedItems);
}

@override final  RenshuuApiUsage? apiUsage;

/// Create a copy of RenshuuSyncResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenshuuSyncResultCopyWith<_RenshuuSyncResult> get copyWith => __$RenshuuSyncResultCopyWithImpl<_RenshuuSyncResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenshuuSyncResult&&(identical(other.addedCount, addedCount) || other.addedCount == addedCount)&&(identical(other.skippedCount, skippedCount) || other.skippedCount == skippedCount)&&const DeepCollectionEquality().equals(other.unmatchedItems, _unmatchedItems)&&const DeepCollectionEquality().equals(other.failedItems, _failedItems)&&(identical(other.apiUsage, apiUsage) || other.apiUsage == apiUsage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,addedCount,skippedCount,const DeepCollectionEquality().hash(_unmatchedItems),const DeepCollectionEquality().hash(_failedItems),apiUsage);
}

@override
String toString() {
    return 'RenshuuSyncResult(addedCount: $addedCount, skippedCount: $skippedCount, unmatchedItems: $unmatchedItems, failedItems: $failedItems, apiUsage: $apiUsage)';
}


}

/// @nodoc
abstract mixin class _$RenshuuSyncResultCopyWith<$Res> implements $RenshuuSyncResultCopyWith<$Res> {
  factory _$RenshuuSyncResultCopyWith(_RenshuuSyncResult value, $Res Function(_RenshuuSyncResult) _then) = __$RenshuuSyncResultCopyWithImpl;
@override @useResult
$Res call({
 int addedCount, int skippedCount, List<String> unmatchedItems, List<String> failedItems, RenshuuApiUsage? apiUsage
});


@override $RenshuuApiUsageCopyWith<$Res>? get apiUsage;

}
/// @nodoc
class __$RenshuuSyncResultCopyWithImpl<$Res>
    implements _$RenshuuSyncResultCopyWith<$Res> {
  __$RenshuuSyncResultCopyWithImpl(this._self, this._then);

  final _RenshuuSyncResult _self;
  final $Res Function(_RenshuuSyncResult) _then;

/// Create a copy of RenshuuSyncResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? addedCount = null,Object? skippedCount = null,Object? unmatchedItems = null,Object? failedItems = null,Object? apiUsage = freezed,}) {
  return _then(_RenshuuSyncResult(
addedCount: null == addedCount ? _self.addedCount : addedCount // ignore: cast_nullable_to_non_nullable
as int,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,unmatchedItems: null == unmatchedItems ? _self._unmatchedItems : unmatchedItems // ignore: cast_nullable_to_non_nullable
as List<String>,failedItems: null == failedItems ? _self._failedItems : failedItems // ignore: cast_nullable_to_non_nullable
as List<String>,apiUsage: freezed == apiUsage ? _self.apiUsage : apiUsage // ignore: cast_nullable_to_non_nullable
as RenshuuApiUsage?,
  ));
}

/// Create a copy of RenshuuSyncResult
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
