// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stock_return_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StockReturnEvent implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StockReturnEvent'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockReturnEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StockReturnEvent()';
}


}

/// @nodoc
class $StockReturnEventCopyWith<$Res>  {
$StockReturnEventCopyWith(StockReturnEvent _, $Res Function(StockReturnEvent) __);
}


/// Adds pattern-matching-related methods to [StockReturnEvent].
extension StockReturnEventPatterns on StockReturnEvent {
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


class _Refresh with DiagnosticableTreeMixin implements StockReturnEvent {
  const _Refresh();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StockReturnEvent.refresh'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refresh);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StockReturnEvent.refresh()';
}


}




/// @nodoc
mixin _$StockReturnState implements DiagnosticableTreeMixin {

 int get revision;
/// Create a copy of StockReturnState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockReturnStateCopyWith<StockReturnState> get copyWith => _$StockReturnStateCopyWithImpl<StockReturnState>(this as StockReturnState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StockReturnState'))
    ..add(DiagnosticsProperty('revision', revision));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockReturnState&&(identical(other.revision, revision) || other.revision == revision));
}


@override
int get hashCode => Object.hash(runtimeType,revision);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StockReturnState(revision: $revision)';
}


}

/// @nodoc
abstract mixin class $StockReturnStateCopyWith<$Res>  {
  factory $StockReturnStateCopyWith(StockReturnState value, $Res Function(StockReturnState) _then) = _$StockReturnStateCopyWithImpl;
@useResult
$Res call({
 int revision
});




}
/// @nodoc
class _$StockReturnStateCopyWithImpl<$Res>
    implements $StockReturnStateCopyWith<$Res> {
  _$StockReturnStateCopyWithImpl(this._self, this._then);

  final StockReturnState _self;
  final $Res Function(StockReturnState) _then;

/// Create a copy of StockReturnState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revision = null,}) {
  return _then(_self.copyWith(
revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StockReturnState].
extension StockReturnStatePatterns on StockReturnState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockReturnState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockReturnState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockReturnState value)  $default,){
final _that = this;
switch (_that) {
case _StockReturnState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockReturnState value)?  $default,){
final _that = this;
switch (_that) {
case _StockReturnState() when $default != null:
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
case _StockReturnState() when $default != null:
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
case _StockReturnState():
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
case _StockReturnState() when $default != null:
return $default(_that.revision);case _:
  return null;

}
}

}

/// @nodoc


class _StockReturnState with DiagnosticableTreeMixin implements StockReturnState {
  const _StockReturnState({this.revision = 0});
  

@override@JsonKey() final  int revision;

/// Create a copy of StockReturnState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockReturnStateCopyWith<_StockReturnState> get copyWith => __$StockReturnStateCopyWithImpl<_StockReturnState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StockReturnState'))
    ..add(DiagnosticsProperty('revision', revision));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockReturnState&&(identical(other.revision, revision) || other.revision == revision));
}


@override
int get hashCode => Object.hash(runtimeType,revision);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StockReturnState(revision: $revision)';
}


}

/// @nodoc
abstract mixin class _$StockReturnStateCopyWith<$Res> implements $StockReturnStateCopyWith<$Res> {
  factory _$StockReturnStateCopyWith(_StockReturnState value, $Res Function(_StockReturnState) _then) = __$StockReturnStateCopyWithImpl;
@override @useResult
$Res call({
 int revision
});




}
/// @nodoc
class __$StockReturnStateCopyWithImpl<$Res>
    implements _$StockReturnStateCopyWith<$Res> {
  __$StockReturnStateCopyWithImpl(this._self, this._then);

  final _StockReturnState _self;
  final $Res Function(_StockReturnState) _then;

/// Create a copy of StockReturnState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revision = null,}) {
  return _then(_StockReturnState(
revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
