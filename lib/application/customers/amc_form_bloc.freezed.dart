// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'amc_form_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AmcFormEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AmcFormEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AmcFormEvent()';
}


}

/// @nodoc
class $AmcFormEventCopyWith<$Res>  {
$AmcFormEventCopyWith(AmcFormEvent _, $Res Function(AmcFormEvent) __);
}


/// Adds pattern-matching-related methods to [AmcFormEvent].
extension AmcFormEventPatterns on AmcFormEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Refresh value)?  refresh,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Refresh() when refresh != null:
return refresh(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Refresh value)  refresh,}){
final _that = this;
switch (_that) {
case _Refresh():
return refresh(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Refresh value)?  refresh,}){
final _that = this;
switch (_that) {
case _Refresh() when refresh != null:
return refresh(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  refresh,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Refresh() when refresh != null:
return refresh();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  refresh,}) {final _that = this;
switch (_that) {
case _Refresh():
return refresh();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  refresh,}) {final _that = this;
switch (_that) {
case _Refresh() when refresh != null:
return refresh();case _:
  return null;

}
}

}

/// @nodoc


class _Refresh implements AmcFormEvent {
  const _Refresh();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refresh);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AmcFormEvent.refresh()';
}


}




/// @nodoc
mixin _$AmcFormState {

 int get revision;
/// Create a copy of AmcFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AmcFormStateCopyWith<AmcFormState> get copyWith => _$AmcFormStateCopyWithImpl<AmcFormState>(this as AmcFormState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AmcFormState&&(identical(other.revision, revision) || other.revision == revision));
}


@override
int get hashCode => Object.hash(runtimeType,revision);

@override
String toString() {
  return 'AmcFormState(revision: $revision)';
}


}

/// @nodoc
abstract mixin class $AmcFormStateCopyWith<$Res>  {
  factory $AmcFormStateCopyWith(AmcFormState value, $Res Function(AmcFormState) _then) = _$AmcFormStateCopyWithImpl;
@useResult
$Res call({
 int revision
});




}
/// @nodoc
class _$AmcFormStateCopyWithImpl<$Res>
    implements $AmcFormStateCopyWith<$Res> {
  _$AmcFormStateCopyWithImpl(this._self, this._then);

  final AmcFormState _self;
  final $Res Function(AmcFormState) _then;

/// Create a copy of AmcFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revision = null,}) {
  return _then(_self.copyWith(
revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AmcFormState].
extension AmcFormStatePatterns on AmcFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AmcFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AmcFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AmcFormState value)  $default,){
final _that = this;
switch (_that) {
case _AmcFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AmcFormState value)?  $default,){
final _that = this;
switch (_that) {
case _AmcFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int revision)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AmcFormState() when $default != null:
return $default(_that.revision);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int revision)  $default,) {final _that = this;
switch (_that) {
case _AmcFormState():
return $default(_that.revision);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int revision)?  $default,) {final _that = this;
switch (_that) {
case _AmcFormState() when $default != null:
return $default(_that.revision);case _:
  return null;

}
}

}

/// @nodoc


class _AmcFormState implements AmcFormState {
  const _AmcFormState({this.revision = 0});
  

@override@JsonKey() final  int revision;

/// Create a copy of AmcFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AmcFormStateCopyWith<_AmcFormState> get copyWith => __$AmcFormStateCopyWithImpl<_AmcFormState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AmcFormState&&(identical(other.revision, revision) || other.revision == revision));
}


@override
int get hashCode => Object.hash(runtimeType,revision);

@override
String toString() {
  return 'AmcFormState(revision: $revision)';
}


}

/// @nodoc
abstract mixin class _$AmcFormStateCopyWith<$Res> implements $AmcFormStateCopyWith<$Res> {
  factory _$AmcFormStateCopyWith(_AmcFormState value, $Res Function(_AmcFormState) _then) = __$AmcFormStateCopyWithImpl;
@override @useResult
$Res call({
 int revision
});




}
/// @nodoc
class __$AmcFormStateCopyWithImpl<$Res>
    implements _$AmcFormStateCopyWith<$Res> {
  __$AmcFormStateCopyWithImpl(this._self, this._then);

  final _AmcFormState _self;
  final $Res Function(_AmcFormState) _then;

/// Create a copy of AmcFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revision = null,}) {
  return _then(_AmcFormState(
revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
