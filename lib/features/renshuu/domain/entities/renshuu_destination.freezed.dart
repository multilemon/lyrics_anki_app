// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'renshuu_destination.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RenshuuDestination {

 String get id; String get name; RenshuuTermType get termType; RenshuuDestinationKind get kind; bool get isFrozen; int get termCount; String? get groupTitle;
/// Create a copy of RenshuuDestination
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenshuuDestinationCopyWith<RenshuuDestination> get copyWith => _$RenshuuDestinationCopyWithImpl<RenshuuDestination>(this as RenshuuDestination, _$identity);

  /// Serializes this RenshuuDestination to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RenshuuDestination;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenshuuDestination&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.termType, _this.termType) || other.termType == _this.termType)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.isFrozen, _this.isFrozen) || other.isFrozen == _this.isFrozen)&&(identical(other.termCount, _this.termCount) || other.termCount == _this.termCount)&&(identical(other.groupTitle, _this.groupTitle) || other.groupTitle == _this.groupTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RenshuuDestination;
  return Object.hash(runtimeType,_this.id,_this.name,_this.termType,_this.kind,_this.isFrozen,_this.termCount,_this.groupTitle);
}

@override
String toString() {
  final _this = this as RenshuuDestination;
  return 'RenshuuDestination(id: ${_this.id}, name: ${_this.name}, termType: ${_this.termType}, kind: ${_this.kind}, isFrozen: ${_this.isFrozen}, termCount: ${_this.termCount}, groupTitle: ${_this.groupTitle})';
}


}

/// @nodoc
abstract mixin class $RenshuuDestinationCopyWith<$Res>  {
  factory $RenshuuDestinationCopyWith(RenshuuDestination value, $Res Function(RenshuuDestination) _then) = _$RenshuuDestinationCopyWithImpl;
@useResult
$Res call({
 String id, String name, RenshuuTermType termType, RenshuuDestinationKind kind, bool isFrozen, int termCount, String? groupTitle
});




}
/// @nodoc
class _$RenshuuDestinationCopyWithImpl<$Res>
    implements $RenshuuDestinationCopyWith<$Res> {
  _$RenshuuDestinationCopyWithImpl(this._self, this._then);

  final RenshuuDestination _self;
  final $Res Function(RenshuuDestination) _then;

/// Create a copy of RenshuuDestination
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? termType = null,Object? kind = null,Object? isFrozen = null,Object? termCount = null,Object? groupTitle = freezed,}) {
  return _then(RenshuuDestination(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,termType: null == termType ? _self.termType : termType // ignore: cast_nullable_to_non_nullable
as RenshuuTermType,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RenshuuDestinationKind,isFrozen: null == isFrozen ? _self.isFrozen : isFrozen // ignore: cast_nullable_to_non_nullable
as bool,termCount: null == termCount ? _self.termCount : termCount // ignore: cast_nullable_to_non_nullable
as int,groupTitle: freezed == groupTitle ? _self.groupTitle : groupTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RenshuuDestination].
extension RenshuuDestinationPatterns on RenshuuDestination {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenshuuDestination value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenshuuDestination() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenshuuDestination value)  $default,){
final _that = this;
switch (_that) {
case _RenshuuDestination():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenshuuDestination value)?  $default,){
final _that = this;
switch (_that) {
case _RenshuuDestination() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  RenshuuTermType termType,  RenshuuDestinationKind kind,  bool isFrozen,  int termCount,  String? groupTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenshuuDestination() when $default != null:
return $default(_that.id,_that.name,_that.termType,_that.kind,_that.isFrozen,_that.termCount,_that.groupTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  RenshuuTermType termType,  RenshuuDestinationKind kind,  bool isFrozen,  int termCount,  String? groupTitle)  $default,) {final _that = this;
switch (_that) {
case _RenshuuDestination():
return $default(_that.id,_that.name,_that.termType,_that.kind,_that.isFrozen,_that.termCount,_that.groupTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  RenshuuTermType termType,  RenshuuDestinationKind kind,  bool isFrozen,  int termCount,  String? groupTitle)?  $default,) {final _that = this;
switch (_that) {
case _RenshuuDestination() when $default != null:
return $default(_that.id,_that.name,_that.termType,_that.kind,_that.isFrozen,_that.termCount,_that.groupTitle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RenshuuDestination implements RenshuuDestination {
  const _RenshuuDestination({required this.id, required this.name, required this.termType, required this.kind, this.isFrozen = false, this.termCount = 0, this.groupTitle});
  factory _RenshuuDestination.fromJson(Map<String, dynamic> json) => _$RenshuuDestinationFromJson(json);

@override final  String id;
@override final  String name;
@override final  RenshuuTermType termType;
@override final  RenshuuDestinationKind kind;
@override@JsonKey() final  bool isFrozen;
@override@JsonKey() final  int termCount;
@override final  String? groupTitle;

/// Create a copy of RenshuuDestination
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenshuuDestinationCopyWith<_RenshuuDestination> get copyWith => __$RenshuuDestinationCopyWithImpl<_RenshuuDestination>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RenshuuDestinationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenshuuDestination&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.termType, termType) || other.termType == termType)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.isFrozen, isFrozen) || other.isFrozen == isFrozen)&&(identical(other.termCount, termCount) || other.termCount == termCount)&&(identical(other.groupTitle, groupTitle) || other.groupTitle == groupTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,termType,kind,isFrozen,termCount,groupTitle);
}

@override
String toString() {
    return 'RenshuuDestination(id: $id, name: $name, termType: $termType, kind: $kind, isFrozen: $isFrozen, termCount: $termCount, groupTitle: $groupTitle)';
}


}

/// @nodoc
abstract mixin class _$RenshuuDestinationCopyWith<$Res> implements $RenshuuDestinationCopyWith<$Res> {
  factory _$RenshuuDestinationCopyWith(_RenshuuDestination value, $Res Function(_RenshuuDestination) _then) = __$RenshuuDestinationCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, RenshuuTermType termType, RenshuuDestinationKind kind, bool isFrozen, int termCount, String? groupTitle
});




}
/// @nodoc
class __$RenshuuDestinationCopyWithImpl<$Res>
    implements _$RenshuuDestinationCopyWith<$Res> {
  __$RenshuuDestinationCopyWithImpl(this._self, this._then);

  final _RenshuuDestination _self;
  final $Res Function(_RenshuuDestination) _then;

/// Create a copy of RenshuuDestination
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? termType = null,Object? kind = null,Object? isFrozen = null,Object? termCount = null,Object? groupTitle = freezed,}) {
  return _then(_RenshuuDestination(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,termType: null == termType ? _self.termType : termType // ignore: cast_nullable_to_non_nullable
as RenshuuTermType,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RenshuuDestinationKind,isFrozen: null == isFrozen ? _self.isFrozen : isFrozen // ignore: cast_nullable_to_non_nullable
as bool,termCount: null == termCount ? _self.termCount : termCount // ignore: cast_nullable_to_non_nullable
as int,groupTitle: freezed == groupTitle ? _self.groupTitle : groupTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
