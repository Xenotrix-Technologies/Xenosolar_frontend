// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'process_flow_form_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProcessFlowFormEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcessFlowFormEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProcessFlowFormEvent()';
}


}

/// @nodoc
class $ProcessFlowFormEventCopyWith<$Res>  {
$ProcessFlowFormEventCopyWith(ProcessFlowFormEvent _, $Res Function(ProcessFlowFormEvent) __);
}


/// Adds pattern-matching-related methods to [ProcessFlowFormEvent].
extension ProcessFlowFormEventPatterns on ProcessFlowFormEvent {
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


class _Refresh implements ProcessFlowFormEvent {
  const _Refresh();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refresh);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProcessFlowFormEvent.refresh()';
}


}




/// @nodoc
mixin _$ProcessFlowFormState {

 int get revision;
/// Create a copy of ProcessFlowFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcessFlowFormStateCopyWith<ProcessFlowFormState> get copyWith => _$ProcessFlowFormStateCopyWithImpl<ProcessFlowFormState>(this as ProcessFlowFormState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcessFlowFormState&&(identical(other.revision, revision) || other.revision == revision));
}


@override
int get hashCode => Object.hash(runtimeType,revision);

@override
String toString() {
  return 'ProcessFlowFormState(revision: $revision)';
}


}

/// @nodoc
abstract mixin class $ProcessFlowFormStateCopyWith<$Res>  {
  factory $ProcessFlowFormStateCopyWith(ProcessFlowFormState value, $Res Function(ProcessFlowFormState) _then) = _$ProcessFlowFormStateCopyWithImpl;
@useResult
$Res call({
 int revision
});




}
/// @nodoc
class _$ProcessFlowFormStateCopyWithImpl<$Res>
    implements $ProcessFlowFormStateCopyWith<$Res> {
  _$ProcessFlowFormStateCopyWithImpl(this._self, this._then);

  final ProcessFlowFormState _self;
  final $Res Function(ProcessFlowFormState) _then;

/// Create a copy of ProcessFlowFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revision = null,}) {
  return _then(_self.copyWith(
revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcessFlowFormState].
extension ProcessFlowFormStatePatterns on ProcessFlowFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcessFlowFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcessFlowFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcessFlowFormState value)  $default,){
final _that = this;
switch (_that) {
case _ProcessFlowFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcessFlowFormState value)?  $default,){
final _that = this;
switch (_that) {
case _ProcessFlowFormState() when $default != null:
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
case _ProcessFlowFormState() when $default != null:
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
case _ProcessFlowFormState():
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
case _ProcessFlowFormState() when $default != null:
return $default(_that.revision);case _:
  return null;

}
}

}

/// @nodoc


class _ProcessFlowFormState implements ProcessFlowFormState {
  const _ProcessFlowFormState({this.revision = 0});
  

@override@JsonKey() final  int revision;

/// Create a copy of ProcessFlowFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcessFlowFormStateCopyWith<_ProcessFlowFormState> get copyWith => __$ProcessFlowFormStateCopyWithImpl<_ProcessFlowFormState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcessFlowFormState&&(identical(other.revision, revision) || other.revision == revision));
}


@override
int get hashCode => Object.hash(runtimeType,revision);

@override
String toString() {
  return 'ProcessFlowFormState(revision: $revision)';
}


}

/// @nodoc
abstract mixin class _$ProcessFlowFormStateCopyWith<$Res> implements $ProcessFlowFormStateCopyWith<$Res> {
  factory _$ProcessFlowFormStateCopyWith(_ProcessFlowFormState value, $Res Function(_ProcessFlowFormState) _then) = __$ProcessFlowFormStateCopyWithImpl;
@override @useResult
$Res call({
 int revision
});




}
/// @nodoc
class __$ProcessFlowFormStateCopyWithImpl<$Res>
    implements _$ProcessFlowFormStateCopyWith<$Res> {
  __$ProcessFlowFormStateCopyWithImpl(this._self, this._then);

  final _ProcessFlowFormState _self;
  final $Res Function(_ProcessFlowFormState) _then;

/// Create a copy of ProcessFlowFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revision = null,}) {
  return _then(_ProcessFlowFormState(
revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
