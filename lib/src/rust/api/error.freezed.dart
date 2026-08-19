// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'error.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LlmError {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LlmError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LlmError()';
}


}

/// @nodoc
class $LlmErrorCopyWith<$Res>  {
$LlmErrorCopyWith(LlmError _, $Res Function(LlmError) __);
}


/// Adds pattern-matching-related methods to [LlmError].
extension LlmErrorPatterns on LlmError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LlmError_ModelNotLoaded value)?  modelNotLoaded,TResult Function( LlmError_ModelLoadFailed value)?  modelLoadFailed,TResult Function( LlmError_TokenizationFailed value)?  tokenizationFailed,TResult Function( LlmError_GenerationCancelled value)?  generationCancelled,TResult Function( LlmError_RuntimeError value)?  runtimeError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LlmError_ModelNotLoaded() when modelNotLoaded != null:
return modelNotLoaded(_that);case LlmError_ModelLoadFailed() when modelLoadFailed != null:
return modelLoadFailed(_that);case LlmError_TokenizationFailed() when tokenizationFailed != null:
return tokenizationFailed(_that);case LlmError_GenerationCancelled() when generationCancelled != null:
return generationCancelled(_that);case LlmError_RuntimeError() when runtimeError != null:
return runtimeError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LlmError_ModelNotLoaded value)  modelNotLoaded,required TResult Function( LlmError_ModelLoadFailed value)  modelLoadFailed,required TResult Function( LlmError_TokenizationFailed value)  tokenizationFailed,required TResult Function( LlmError_GenerationCancelled value)  generationCancelled,required TResult Function( LlmError_RuntimeError value)  runtimeError,}){
final _that = this;
switch (_that) {
case LlmError_ModelNotLoaded():
return modelNotLoaded(_that);case LlmError_ModelLoadFailed():
return modelLoadFailed(_that);case LlmError_TokenizationFailed():
return tokenizationFailed(_that);case LlmError_GenerationCancelled():
return generationCancelled(_that);case LlmError_RuntimeError():
return runtimeError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LlmError_ModelNotLoaded value)?  modelNotLoaded,TResult? Function( LlmError_ModelLoadFailed value)?  modelLoadFailed,TResult? Function( LlmError_TokenizationFailed value)?  tokenizationFailed,TResult? Function( LlmError_GenerationCancelled value)?  generationCancelled,TResult? Function( LlmError_RuntimeError value)?  runtimeError,}){
final _that = this;
switch (_that) {
case LlmError_ModelNotLoaded() when modelNotLoaded != null:
return modelNotLoaded(_that);case LlmError_ModelLoadFailed() when modelLoadFailed != null:
return modelLoadFailed(_that);case LlmError_TokenizationFailed() when tokenizationFailed != null:
return tokenizationFailed(_that);case LlmError_GenerationCancelled() when generationCancelled != null:
return generationCancelled(_that);case LlmError_RuntimeError() when runtimeError != null:
return runtimeError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  modelNotLoaded,TResult Function( String field0)?  modelLoadFailed,TResult Function()?  tokenizationFailed,TResult Function()?  generationCancelled,TResult Function( String field0)?  runtimeError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LlmError_ModelNotLoaded() when modelNotLoaded != null:
return modelNotLoaded();case LlmError_ModelLoadFailed() when modelLoadFailed != null:
return modelLoadFailed(_that.field0);case LlmError_TokenizationFailed() when tokenizationFailed != null:
return tokenizationFailed();case LlmError_GenerationCancelled() when generationCancelled != null:
return generationCancelled();case LlmError_RuntimeError() when runtimeError != null:
return runtimeError(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  modelNotLoaded,required TResult Function( String field0)  modelLoadFailed,required TResult Function()  tokenizationFailed,required TResult Function()  generationCancelled,required TResult Function( String field0)  runtimeError,}) {final _that = this;
switch (_that) {
case LlmError_ModelNotLoaded():
return modelNotLoaded();case LlmError_ModelLoadFailed():
return modelLoadFailed(_that.field0);case LlmError_TokenizationFailed():
return tokenizationFailed();case LlmError_GenerationCancelled():
return generationCancelled();case LlmError_RuntimeError():
return runtimeError(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  modelNotLoaded,TResult? Function( String field0)?  modelLoadFailed,TResult? Function()?  tokenizationFailed,TResult? Function()?  generationCancelled,TResult? Function( String field0)?  runtimeError,}) {final _that = this;
switch (_that) {
case LlmError_ModelNotLoaded() when modelNotLoaded != null:
return modelNotLoaded();case LlmError_ModelLoadFailed() when modelLoadFailed != null:
return modelLoadFailed(_that.field0);case LlmError_TokenizationFailed() when tokenizationFailed != null:
return tokenizationFailed();case LlmError_GenerationCancelled() when generationCancelled != null:
return generationCancelled();case LlmError_RuntimeError() when runtimeError != null:
return runtimeError(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class LlmError_ModelNotLoaded extends LlmError {
  const LlmError_ModelNotLoaded(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LlmError_ModelNotLoaded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LlmError.modelNotLoaded()';
}


}




/// @nodoc


class LlmError_ModelLoadFailed extends LlmError {
  const LlmError_ModelLoadFailed(this.field0): super._();
  

 final  String field0;

/// Create a copy of LlmError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LlmError_ModelLoadFailedCopyWith<LlmError_ModelLoadFailed> get copyWith => _$LlmError_ModelLoadFailedCopyWithImpl<LlmError_ModelLoadFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LlmError_ModelLoadFailed&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode => Object.hash(runtimeType,field0);

@override
String toString() {
  return 'LlmError.modelLoadFailed(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $LlmError_ModelLoadFailedCopyWith<$Res> implements $LlmErrorCopyWith<$Res> {
  factory $LlmError_ModelLoadFailedCopyWith(LlmError_ModelLoadFailed value, $Res Function(LlmError_ModelLoadFailed) _then) = _$LlmError_ModelLoadFailedCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$LlmError_ModelLoadFailedCopyWithImpl<$Res>
    implements $LlmError_ModelLoadFailedCopyWith<$Res> {
  _$LlmError_ModelLoadFailedCopyWithImpl(this._self, this._then);

  final LlmError_ModelLoadFailed _self;
  final $Res Function(LlmError_ModelLoadFailed) _then;

/// Create a copy of LlmError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(LlmError_ModelLoadFailed(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LlmError_TokenizationFailed extends LlmError {
  const LlmError_TokenizationFailed(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LlmError_TokenizationFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LlmError.tokenizationFailed()';
}


}




/// @nodoc


class LlmError_GenerationCancelled extends LlmError {
  const LlmError_GenerationCancelled(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LlmError_GenerationCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LlmError.generationCancelled()';
}


}




/// @nodoc


class LlmError_RuntimeError extends LlmError {
  const LlmError_RuntimeError(this.field0): super._();
  

 final  String field0;

/// Create a copy of LlmError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LlmError_RuntimeErrorCopyWith<LlmError_RuntimeError> get copyWith => _$LlmError_RuntimeErrorCopyWithImpl<LlmError_RuntimeError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LlmError_RuntimeError&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode => Object.hash(runtimeType,field0);

@override
String toString() {
  return 'LlmError.runtimeError(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $LlmError_RuntimeErrorCopyWith<$Res> implements $LlmErrorCopyWith<$Res> {
  factory $LlmError_RuntimeErrorCopyWith(LlmError_RuntimeError value, $Res Function(LlmError_RuntimeError) _then) = _$LlmError_RuntimeErrorCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$LlmError_RuntimeErrorCopyWithImpl<$Res>
    implements $LlmError_RuntimeErrorCopyWith<$Res> {
  _$LlmError_RuntimeErrorCopyWithImpl(this._self, this._then);

  final LlmError_RuntimeError _self;
  final $Res Function(LlmError_RuntimeError) _then;

/// Create a copy of LlmError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(LlmError_RuntimeError(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
