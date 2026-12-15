// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scope_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScopeGovernancePolicy {

 ScopeGovernanceMode get mode;@JsonKey(name: 'allow_subordinate_direct_decline') bool get allowSubordinateDirectDecline;@JsonKey(name: 'allow_member_assign_others') bool get allowMemberAssignOthers;@JsonKey(name: 'allow_subordinate_cancel_superior_task') bool get allowSubordinateCancelSuperiorTask;
/// Create a copy of ScopeGovernancePolicy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScopeGovernancePolicyCopyWith<ScopeGovernancePolicy> get copyWith => _$ScopeGovernancePolicyCopyWithImpl<ScopeGovernancePolicy>(this as ScopeGovernancePolicy, _$identity);

  /// Serializes this ScopeGovernancePolicy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScopeGovernancePolicy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScopeGovernancePolicy&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.allowSubordinateDirectDecline, _this.allowSubordinateDirectDecline) || other.allowSubordinateDirectDecline == _this.allowSubordinateDirectDecline)&&(identical(other.allowMemberAssignOthers, _this.allowMemberAssignOthers) || other.allowMemberAssignOthers == _this.allowMemberAssignOthers)&&(identical(other.allowSubordinateCancelSuperiorTask, _this.allowSubordinateCancelSuperiorTask) || other.allowSubordinateCancelSuperiorTask == _this.allowSubordinateCancelSuperiorTask));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScopeGovernancePolicy;
  return Object.hash(runtimeType,_this.mode,_this.allowSubordinateDirectDecline,_this.allowMemberAssignOthers,_this.allowSubordinateCancelSuperiorTask);
}

@override
String toString() {
  final _this = this as ScopeGovernancePolicy;
  return 'ScopeGovernancePolicy(mode: ${_this.mode}, allowSubordinateDirectDecline: ${_this.allowSubordinateDirectDecline}, allowMemberAssignOthers: ${_this.allowMemberAssignOthers}, allowSubordinateCancelSuperiorTask: ${_this.allowSubordinateCancelSuperiorTask})';
}


}

/// @nodoc
abstract mixin class $ScopeGovernancePolicyCopyWith<$Res>  {
  factory $ScopeGovernancePolicyCopyWith(ScopeGovernancePolicy value, $Res Function(ScopeGovernancePolicy) _then) = _$ScopeGovernancePolicyCopyWithImpl;
@useResult
$Res call({
 ScopeGovernanceMode mode,@JsonKey(name: 'allow_subordinate_direct_decline') bool allowSubordinateDirectDecline,@JsonKey(name: 'allow_member_assign_others') bool allowMemberAssignOthers,@JsonKey(name: 'allow_subordinate_cancel_superior_task') bool allowSubordinateCancelSuperiorTask
});




}
/// @nodoc
class _$ScopeGovernancePolicyCopyWithImpl<$Res>
    implements $ScopeGovernancePolicyCopyWith<$Res> {
  _$ScopeGovernancePolicyCopyWithImpl(this._self, this._then);

  final ScopeGovernancePolicy _self;
  final $Res Function(ScopeGovernancePolicy) _then;

/// Create a copy of ScopeGovernancePolicy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? allowSubordinateDirectDecline = null,Object? allowMemberAssignOthers = null,Object? allowSubordinateCancelSuperiorTask = null,}) {
  return _then(ScopeGovernancePolicy(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ScopeGovernanceMode,allowSubordinateDirectDecline: null == allowSubordinateDirectDecline ? _self.allowSubordinateDirectDecline : allowSubordinateDirectDecline // ignore: cast_nullable_to_non_nullable
as bool,allowMemberAssignOthers: null == allowMemberAssignOthers ? _self.allowMemberAssignOthers : allowMemberAssignOthers // ignore: cast_nullable_to_non_nullable
as bool,allowSubordinateCancelSuperiorTask: null == allowSubordinateCancelSuperiorTask ? _self.allowSubordinateCancelSuperiorTask : allowSubordinateCancelSuperiorTask // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ScopeGovernancePolicy].
extension ScopeGovernancePolicyPatterns on ScopeGovernancePolicy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScopeGovernancePolicy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScopeGovernancePolicy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScopeGovernancePolicy value)  $default,){
final _that = this;
switch (_that) {
case _ScopeGovernancePolicy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScopeGovernancePolicy value)?  $default,){
final _that = this;
switch (_that) {
case _ScopeGovernancePolicy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScopeGovernanceMode mode, @JsonKey(name: 'allow_subordinate_direct_decline')  bool allowSubordinateDirectDecline, @JsonKey(name: 'allow_member_assign_others')  bool allowMemberAssignOthers, @JsonKey(name: 'allow_subordinate_cancel_superior_task')  bool allowSubordinateCancelSuperiorTask)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScopeGovernancePolicy() when $default != null:
return $default(_that.mode,_that.allowSubordinateDirectDecline,_that.allowMemberAssignOthers,_that.allowSubordinateCancelSuperiorTask);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScopeGovernanceMode mode, @JsonKey(name: 'allow_subordinate_direct_decline')  bool allowSubordinateDirectDecline, @JsonKey(name: 'allow_member_assign_others')  bool allowMemberAssignOthers, @JsonKey(name: 'allow_subordinate_cancel_superior_task')  bool allowSubordinateCancelSuperiorTask)  $default,) {final _that = this;
switch (_that) {
case _ScopeGovernancePolicy():
return $default(_that.mode,_that.allowSubordinateDirectDecline,_that.allowMemberAssignOthers,_that.allowSubordinateCancelSuperiorTask);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScopeGovernanceMode mode, @JsonKey(name: 'allow_subordinate_direct_decline')  bool allowSubordinateDirectDecline, @JsonKey(name: 'allow_member_assign_others')  bool allowMemberAssignOthers, @JsonKey(name: 'allow_subordinate_cancel_superior_task')  bool allowSubordinateCancelSuperiorTask)?  $default,) {final _that = this;
switch (_that) {
case _ScopeGovernancePolicy() when $default != null:
return $default(_that.mode,_that.allowSubordinateDirectDecline,_that.allowMemberAssignOthers,_that.allowSubordinateCancelSuperiorTask);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScopeGovernancePolicy implements ScopeGovernancePolicy {
  const _ScopeGovernancePolicy({this.mode = ScopeGovernanceMode.flat, @JsonKey(name: 'allow_subordinate_direct_decline') this.allowSubordinateDirectDecline = true, @JsonKey(name: 'allow_member_assign_others') this.allowMemberAssignOthers = true, @JsonKey(name: 'allow_subordinate_cancel_superior_task') this.allowSubordinateCancelSuperiorTask = true});
  factory _ScopeGovernancePolicy.fromJson(Map<String, dynamic> json) => _$ScopeGovernancePolicyFromJson(json);

@override@JsonKey() final  ScopeGovernanceMode mode;
@override@JsonKey(name: 'allow_subordinate_direct_decline') final  bool allowSubordinateDirectDecline;
@override@JsonKey(name: 'allow_member_assign_others') final  bool allowMemberAssignOthers;
@override@JsonKey(name: 'allow_subordinate_cancel_superior_task') final  bool allowSubordinateCancelSuperiorTask;

/// Create a copy of ScopeGovernancePolicy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScopeGovernancePolicyCopyWith<_ScopeGovernancePolicy> get copyWith => __$ScopeGovernancePolicyCopyWithImpl<_ScopeGovernancePolicy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScopeGovernancePolicyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScopeGovernancePolicy&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.allowSubordinateDirectDecline, allowSubordinateDirectDecline) || other.allowSubordinateDirectDecline == allowSubordinateDirectDecline)&&(identical(other.allowMemberAssignOthers, allowMemberAssignOthers) || other.allowMemberAssignOthers == allowMemberAssignOthers)&&(identical(other.allowSubordinateCancelSuperiorTask, allowSubordinateCancelSuperiorTask) || other.allowSubordinateCancelSuperiorTask == allowSubordinateCancelSuperiorTask));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,allowSubordinateDirectDecline,allowMemberAssignOthers,allowSubordinateCancelSuperiorTask);
}

@override
String toString() {
    return 'ScopeGovernancePolicy(mode: $mode, allowSubordinateDirectDecline: $allowSubordinateDirectDecline, allowMemberAssignOthers: $allowMemberAssignOthers, allowSubordinateCancelSuperiorTask: $allowSubordinateCancelSuperiorTask)';
}


}

/// @nodoc
abstract mixin class _$ScopeGovernancePolicyCopyWith<$Res> implements $ScopeGovernancePolicyCopyWith<$Res> {
  factory _$ScopeGovernancePolicyCopyWith(_ScopeGovernancePolicy value, $Res Function(_ScopeGovernancePolicy) _then) = __$ScopeGovernancePolicyCopyWithImpl;
@override @useResult
$Res call({
 ScopeGovernanceMode mode,@JsonKey(name: 'allow_subordinate_direct_decline') bool allowSubordinateDirectDecline,@JsonKey(name: 'allow_member_assign_others') bool allowMemberAssignOthers,@JsonKey(name: 'allow_subordinate_cancel_superior_task') bool allowSubordinateCancelSuperiorTask
});




}
/// @nodoc
class __$ScopeGovernancePolicyCopyWithImpl<$Res>
    implements _$ScopeGovernancePolicyCopyWith<$Res> {
  __$ScopeGovernancePolicyCopyWithImpl(this._self, this._then);

  final _ScopeGovernancePolicy _self;
  final $Res Function(_ScopeGovernancePolicy) _then;

/// Create a copy of ScopeGovernancePolicy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? allowSubordinateDirectDecline = null,Object? allowMemberAssignOthers = null,Object? allowSubordinateCancelSuperiorTask = null,}) {
  return _then(_ScopeGovernancePolicy(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ScopeGovernanceMode,allowSubordinateDirectDecline: null == allowSubordinateDirectDecline ? _self.allowSubordinateDirectDecline : allowSubordinateDirectDecline // ignore: cast_nullable_to_non_nullable
as bool,allowMemberAssignOthers: null == allowMemberAssignOthers ? _self.allowMemberAssignOthers : allowMemberAssignOthers // ignore: cast_nullable_to_non_nullable
as bool,allowSubordinateCancelSuperiorTask: null == allowSubordinateCancelSuperiorTask ? _self.allowSubordinateCancelSuperiorTask : allowSubordinateCancelSuperiorTask // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Scope {

@JsonKey(name: 'scope_id') String get scopeId; String get name;@JsonKey(name: 'parent_scope_id') String? get parentScopeId;@JsonKey(name: 'liaison_user_id') String get liaisonUserId;@JsonKey(name: 'accent_color') String get accentColor;@JsonKey(name: 'default_work_preset') String get defaultWorkPreset;@JsonKey(name: 'default_work_start_min') int get defaultWorkStartMin;@JsonKey(name: 'default_work_end_min') int get defaultWorkEndMin;@JsonKey(name: 'effective_tier') String? get effectiveTier; ScopeGovernancePolicy? get governance; int get version; Map<String, Map<String, dynamic>> get extensions;
/// Create a copy of Scope
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScopeCopyWith<Scope> get copyWith => _$ScopeCopyWithImpl<Scope>(this as Scope, _$identity);

  /// Serializes this Scope to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Scope;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Scope&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.parentScopeId, _this.parentScopeId) || other.parentScopeId == _this.parentScopeId)&&(identical(other.liaisonUserId, _this.liaisonUserId) || other.liaisonUserId == _this.liaisonUserId)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.defaultWorkPreset, _this.defaultWorkPreset) || other.defaultWorkPreset == _this.defaultWorkPreset)&&(identical(other.defaultWorkStartMin, _this.defaultWorkStartMin) || other.defaultWorkStartMin == _this.defaultWorkStartMin)&&(identical(other.defaultWorkEndMin, _this.defaultWorkEndMin) || other.defaultWorkEndMin == _this.defaultWorkEndMin)&&(identical(other.effectiveTier, _this.effectiveTier) || other.effectiveTier == _this.effectiveTier)&&(identical(other.governance, _this.governance) || other.governance == _this.governance)&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.extensions, _this.extensions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Scope;
  return Object.hash(runtimeType,_this.scopeId,_this.name,_this.parentScopeId,_this.liaisonUserId,_this.accentColor,_this.defaultWorkPreset,_this.defaultWorkStartMin,_this.defaultWorkEndMin,_this.effectiveTier,_this.governance,_this.version,const DeepCollectionEquality().hash(_this.extensions));
}

@override
String toString() {
  final _this = this as Scope;
  return 'Scope(scopeId: ${_this.scopeId}, name: ${_this.name}, parentScopeId: ${_this.parentScopeId}, liaisonUserId: ${_this.liaisonUserId}, accentColor: ${_this.accentColor}, defaultWorkPreset: ${_this.defaultWorkPreset}, defaultWorkStartMin: ${_this.defaultWorkStartMin}, defaultWorkEndMin: ${_this.defaultWorkEndMin}, effectiveTier: ${_this.effectiveTier}, governance: ${_this.governance}, version: ${_this.version}, extensions: ${_this.extensions})';
}


}

/// @nodoc
abstract mixin class $ScopeCopyWith<$Res>  {
  factory $ScopeCopyWith(Scope value, $Res Function(Scope) _then) = _$ScopeCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId, String name,@JsonKey(name: 'parent_scope_id') String? parentScopeId,@JsonKey(name: 'liaison_user_id') String liaisonUserId,@JsonKey(name: 'accent_color') String accentColor,@JsonKey(name: 'default_work_preset') String defaultWorkPreset,@JsonKey(name: 'default_work_start_min') int defaultWorkStartMin,@JsonKey(name: 'default_work_end_min') int defaultWorkEndMin,@JsonKey(name: 'effective_tier') String? effectiveTier, ScopeGovernancePolicy? governance, int version, Map<String, Map<String, dynamic>> extensions
});


$ScopeGovernancePolicyCopyWith<$Res>? get governance;

}
/// @nodoc
class _$ScopeCopyWithImpl<$Res>
    implements $ScopeCopyWith<$Res> {
  _$ScopeCopyWithImpl(this._self, this._then);

  final Scope _self;
  final $Res Function(Scope) _then;

/// Create a copy of Scope
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scopeId = null,Object? name = null,Object? parentScopeId = freezed,Object? liaisonUserId = null,Object? accentColor = null,Object? defaultWorkPreset = null,Object? defaultWorkStartMin = null,Object? defaultWorkEndMin = null,Object? effectiveTier = freezed,Object? governance = freezed,Object? version = null,Object? extensions = null,}) {
  return _then(Scope(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,parentScopeId: freezed == parentScopeId ? _self.parentScopeId : parentScopeId // ignore: cast_nullable_to_non_nullable
as String?,liaisonUserId: null == liaisonUserId ? _self.liaisonUserId : liaisonUserId // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String,defaultWorkPreset: null == defaultWorkPreset ? _self.defaultWorkPreset : defaultWorkPreset // ignore: cast_nullable_to_non_nullable
as String,defaultWorkStartMin: null == defaultWorkStartMin ? _self.defaultWorkStartMin : defaultWorkStartMin // ignore: cast_nullable_to_non_nullable
as int,defaultWorkEndMin: null == defaultWorkEndMin ? _self.defaultWorkEndMin : defaultWorkEndMin // ignore: cast_nullable_to_non_nullable
as int,effectiveTier: freezed == effectiveTier ? _self.effectiveTier : effectiveTier // ignore: cast_nullable_to_non_nullable
as String?,governance: freezed == governance ? _self.governance : governance // ignore: cast_nullable_to_non_nullable
as ScopeGovernancePolicy?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,extensions: null == extensions ? _self.extensions : extensions // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,
  ));
}
/// Create a copy of Scope
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScopeGovernancePolicyCopyWith<$Res>? get governance {
    if (_self.governance == null) {
    return null;
  }

  return $ScopeGovernancePolicyCopyWith<$Res>(_self.governance!, (value) {
    return _then(_self.copyWith(governance: value));
  });
}
}


/// Adds pattern-matching-related methods to [Scope].
extension ScopePatterns on Scope {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Scope value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Scope() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Scope value)  $default,){
final _that = this;
switch (_that) {
case _Scope():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Scope value)?  $default,){
final _that = this;
switch (_that) {
case _Scope() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId,  String name, @JsonKey(name: 'parent_scope_id')  String? parentScopeId, @JsonKey(name: 'liaison_user_id')  String liaisonUserId, @JsonKey(name: 'accent_color')  String accentColor, @JsonKey(name: 'default_work_preset')  String defaultWorkPreset, @JsonKey(name: 'default_work_start_min')  int defaultWorkStartMin, @JsonKey(name: 'default_work_end_min')  int defaultWorkEndMin, @JsonKey(name: 'effective_tier')  String? effectiveTier,  ScopeGovernancePolicy? governance,  int version,  Map<String, Map<String, dynamic>> extensions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Scope() when $default != null:
return $default(_that.scopeId,_that.name,_that.parentScopeId,_that.liaisonUserId,_that.accentColor,_that.defaultWorkPreset,_that.defaultWorkStartMin,_that.defaultWorkEndMin,_that.effectiveTier,_that.governance,_that.version,_that.extensions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId,  String name, @JsonKey(name: 'parent_scope_id')  String? parentScopeId, @JsonKey(name: 'liaison_user_id')  String liaisonUserId, @JsonKey(name: 'accent_color')  String accentColor, @JsonKey(name: 'default_work_preset')  String defaultWorkPreset, @JsonKey(name: 'default_work_start_min')  int defaultWorkStartMin, @JsonKey(name: 'default_work_end_min')  int defaultWorkEndMin, @JsonKey(name: 'effective_tier')  String? effectiveTier,  ScopeGovernancePolicy? governance,  int version,  Map<String, Map<String, dynamic>> extensions)  $default,) {final _that = this;
switch (_that) {
case _Scope():
return $default(_that.scopeId,_that.name,_that.parentScopeId,_that.liaisonUserId,_that.accentColor,_that.defaultWorkPreset,_that.defaultWorkStartMin,_that.defaultWorkEndMin,_that.effectiveTier,_that.governance,_that.version,_that.extensions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scope_id')  String scopeId,  String name, @JsonKey(name: 'parent_scope_id')  String? parentScopeId, @JsonKey(name: 'liaison_user_id')  String liaisonUserId, @JsonKey(name: 'accent_color')  String accentColor, @JsonKey(name: 'default_work_preset')  String defaultWorkPreset, @JsonKey(name: 'default_work_start_min')  int defaultWorkStartMin, @JsonKey(name: 'default_work_end_min')  int defaultWorkEndMin, @JsonKey(name: 'effective_tier')  String? effectiveTier,  ScopeGovernancePolicy? governance,  int version,  Map<String, Map<String, dynamic>> extensions)?  $default,) {final _that = this;
switch (_that) {
case _Scope() when $default != null:
return $default(_that.scopeId,_that.name,_that.parentScopeId,_that.liaisonUserId,_that.accentColor,_that.defaultWorkPreset,_that.defaultWorkStartMin,_that.defaultWorkEndMin,_that.effectiveTier,_that.governance,_that.version,_that.extensions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Scope implements Scope {
  const _Scope({@JsonKey(name: 'scope_id') required this.scopeId, required this.name, @JsonKey(name: 'parent_scope_id') this.parentScopeId, @JsonKey(name: 'liaison_user_id') required this.liaisonUserId, @JsonKey(name: 'accent_color') this.accentColor = '#0E7490', @JsonKey(name: 'default_work_preset') this.defaultWorkPreset = 'STANDARD_9_18', @JsonKey(name: 'default_work_start_min') this.defaultWorkStartMin = 540, @JsonKey(name: 'default_work_end_min') this.defaultWorkEndMin = 1080, @JsonKey(name: 'effective_tier') this.effectiveTier, this.governance, this.version = 1,  Map<String, Map<String, dynamic>> extensions = const <String, Map<String, dynamic>>{}}): _extensions = extensions;
  factory _Scope.fromJson(Map<String, dynamic> json) => _$ScopeFromJson(json);

@override@JsonKey(name: 'scope_id') final  String scopeId;
@override final  String name;
@override@JsonKey(name: 'parent_scope_id') final  String? parentScopeId;
@override@JsonKey(name: 'liaison_user_id') final  String liaisonUserId;
@override@JsonKey(name: 'accent_color') final  String accentColor;
@override@JsonKey(name: 'default_work_preset') final  String defaultWorkPreset;
@override@JsonKey(name: 'default_work_start_min') final  int defaultWorkStartMin;
@override@JsonKey(name: 'default_work_end_min') final  int defaultWorkEndMin;
@override@JsonKey(name: 'effective_tier') final  String? effectiveTier;
@override final  ScopeGovernancePolicy? governance;
@override@JsonKey() final  int version;
 final  Map<String, Map<String, dynamic>> _extensions;
@override@JsonKey() Map<String, Map<String, dynamic>> get extensions {
  if (_extensions is EqualUnmodifiableMapView) return _extensions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_extensions);
}


/// Create a copy of Scope
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScopeCopyWith<_Scope> get copyWith => __$ScopeCopyWithImpl<_Scope>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScopeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Scope&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.parentScopeId, parentScopeId) || other.parentScopeId == parentScopeId)&&(identical(other.liaisonUserId, liaisonUserId) || other.liaisonUserId == liaisonUserId)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.defaultWorkPreset, defaultWorkPreset) || other.defaultWorkPreset == defaultWorkPreset)&&(identical(other.defaultWorkStartMin, defaultWorkStartMin) || other.defaultWorkStartMin == defaultWorkStartMin)&&(identical(other.defaultWorkEndMin, defaultWorkEndMin) || other.defaultWorkEndMin == defaultWorkEndMin)&&(identical(other.effectiveTier, effectiveTier) || other.effectiveTier == effectiveTier)&&(identical(other.governance, governance) || other.governance == governance)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.extensions, _extensions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scopeId,name,parentScopeId,liaisonUserId,accentColor,defaultWorkPreset,defaultWorkStartMin,defaultWorkEndMin,effectiveTier,governance,version,const DeepCollectionEquality().hash(_extensions));
}

@override
String toString() {
    return 'Scope(scopeId: $scopeId, name: $name, parentScopeId: $parentScopeId, liaisonUserId: $liaisonUserId, accentColor: $accentColor, defaultWorkPreset: $defaultWorkPreset, defaultWorkStartMin: $defaultWorkStartMin, defaultWorkEndMin: $defaultWorkEndMin, effectiveTier: $effectiveTier, governance: $governance, version: $version, extensions: $extensions)';
}


}

/// @nodoc
abstract mixin class _$ScopeCopyWith<$Res> implements $ScopeCopyWith<$Res> {
  factory _$ScopeCopyWith(_Scope value, $Res Function(_Scope) _then) = __$ScopeCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId, String name,@JsonKey(name: 'parent_scope_id') String? parentScopeId,@JsonKey(name: 'liaison_user_id') String liaisonUserId,@JsonKey(name: 'accent_color') String accentColor,@JsonKey(name: 'default_work_preset') String defaultWorkPreset,@JsonKey(name: 'default_work_start_min') int defaultWorkStartMin,@JsonKey(name: 'default_work_end_min') int defaultWorkEndMin,@JsonKey(name: 'effective_tier') String? effectiveTier, ScopeGovernancePolicy? governance, int version, Map<String, Map<String, dynamic>> extensions
});


@override $ScopeGovernancePolicyCopyWith<$Res>? get governance;

}
/// @nodoc
class __$ScopeCopyWithImpl<$Res>
    implements _$ScopeCopyWith<$Res> {
  __$ScopeCopyWithImpl(this._self, this._then);

  final _Scope _self;
  final $Res Function(_Scope) _then;

/// Create a copy of Scope
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scopeId = null,Object? name = null,Object? parentScopeId = freezed,Object? liaisonUserId = null,Object? accentColor = null,Object? defaultWorkPreset = null,Object? defaultWorkStartMin = null,Object? defaultWorkEndMin = null,Object? effectiveTier = freezed,Object? governance = freezed,Object? version = null,Object? extensions = null,}) {
  return _then(_Scope(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,parentScopeId: freezed == parentScopeId ? _self.parentScopeId : parentScopeId // ignore: cast_nullable_to_non_nullable
as String?,liaisonUserId: null == liaisonUserId ? _self.liaisonUserId : liaisonUserId // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String,defaultWorkPreset: null == defaultWorkPreset ? _self.defaultWorkPreset : defaultWorkPreset // ignore: cast_nullable_to_non_nullable
as String,defaultWorkStartMin: null == defaultWorkStartMin ? _self.defaultWorkStartMin : defaultWorkStartMin // ignore: cast_nullable_to_non_nullable
as int,defaultWorkEndMin: null == defaultWorkEndMin ? _self.defaultWorkEndMin : defaultWorkEndMin // ignore: cast_nullable_to_non_nullable
as int,effectiveTier: freezed == effectiveTier ? _self.effectiveTier : effectiveTier // ignore: cast_nullable_to_non_nullable
as String?,governance: freezed == governance ? _self.governance : governance // ignore: cast_nullable_to_non_nullable
as ScopeGovernancePolicy?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,extensions: null == extensions ? _self._extensions : extensions // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,
  ));
}

/// Create a copy of Scope
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScopeGovernancePolicyCopyWith<$Res>? get governance {
    if (_self.governance == null) {
    return null;
  }

  return $ScopeGovernancePolicyCopyWith<$Res>(_self.governance!, (value) {
    return _then(_self.copyWith(governance: value));
  });
}
}


/// @nodoc
mixin _$ScopeMember {

@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'user_id') String get userId; String? get username;@JsonKey(name: 'display_name') String get displayName;@JsonKey(name: 'unique_aliases') List<String> get uniqueAliases; MemberStatus get status; ScopeRole get role;
/// Create a copy of ScopeMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScopeMemberCopyWith<ScopeMember> get copyWith => _$ScopeMemberCopyWithImpl<ScopeMember>(this as ScopeMember, _$identity);

  /// Serializes this ScopeMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScopeMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScopeMember&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&const DeepCollectionEquality().equals(other.uniqueAliases, _this.uniqueAliases)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.role, _this.role) || other.role == _this.role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScopeMember;
  return Object.hash(runtimeType,_this.scopeId,_this.userId,_this.username,_this.displayName,const DeepCollectionEquality().hash(_this.uniqueAliases),_this.status,_this.role);
}

@override
String toString() {
  final _this = this as ScopeMember;
  return 'ScopeMember(scopeId: ${_this.scopeId}, userId: ${_this.userId}, username: ${_this.username}, displayName: ${_this.displayName}, uniqueAliases: ${_this.uniqueAliases}, status: ${_this.status}, role: ${_this.role})';
}


}

/// @nodoc
abstract mixin class $ScopeMemberCopyWith<$Res>  {
  factory $ScopeMemberCopyWith(ScopeMember value, $Res Function(ScopeMember) _then) = _$ScopeMemberCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'user_id') String userId, String? username,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'unique_aliases') List<String> uniqueAliases, MemberStatus status, ScopeRole role
});




}
/// @nodoc
class _$ScopeMemberCopyWithImpl<$Res>
    implements $ScopeMemberCopyWith<$Res> {
  _$ScopeMemberCopyWithImpl(this._self, this._then);

  final ScopeMember _self;
  final $Res Function(ScopeMember) _then;

/// Create a copy of ScopeMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scopeId = null,Object? userId = null,Object? username = freezed,Object? displayName = null,Object? uniqueAliases = null,Object? status = null,Object? role = null,}) {
  return _then(ScopeMember(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,uniqueAliases: null == uniqueAliases ? _self.uniqueAliases : uniqueAliases // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MemberStatus,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ScopeRole,
  ));
}

}


/// Adds pattern-matching-related methods to [ScopeMember].
extension ScopeMemberPatterns on ScopeMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScopeMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScopeMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScopeMember value)  $default,){
final _that = this;
switch (_that) {
case _ScopeMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScopeMember value)?  $default,){
final _that = this;
switch (_that) {
case _ScopeMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'unique_aliases')  List<String> uniqueAliases,  MemberStatus status,  ScopeRole role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScopeMember() when $default != null:
return $default(_that.scopeId,_that.userId,_that.username,_that.displayName,_that.uniqueAliases,_that.status,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'unique_aliases')  List<String> uniqueAliases,  MemberStatus status,  ScopeRole role)  $default,) {final _that = this;
switch (_that) {
case _ScopeMember():
return $default(_that.scopeId,_that.userId,_that.username,_that.displayName,_that.uniqueAliases,_that.status,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'unique_aliases')  List<String> uniqueAliases,  MemberStatus status,  ScopeRole role)?  $default,) {final _that = this;
switch (_that) {
case _ScopeMember() when $default != null:
return $default(_that.scopeId,_that.userId,_that.username,_that.displayName,_that.uniqueAliases,_that.status,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScopeMember implements ScopeMember {
  const _ScopeMember({@JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'user_id') required this.userId, this.username, @JsonKey(name: 'display_name') required this.displayName, @JsonKey(name: 'unique_aliases')  List<String> uniqueAliases = const <String>[], this.status = MemberStatus.active, this.role = ScopeRole.member}): _uniqueAliases = uniqueAliases;
  factory _ScopeMember.fromJson(Map<String, dynamic> json) => _$ScopeMemberFromJson(json);

@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'user_id') final  String userId;
@override final  String? username;
@override@JsonKey(name: 'display_name') final  String displayName;
 final  List<String> _uniqueAliases;
@override@JsonKey(name: 'unique_aliases') List<String> get uniqueAliases {
  if (_uniqueAliases is EqualUnmodifiableListView) return _uniqueAliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_uniqueAliases);
}

@override@JsonKey() final  MemberStatus status;
@override@JsonKey() final  ScopeRole role;

/// Create a copy of ScopeMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScopeMemberCopyWith<_ScopeMember> get copyWith => __$ScopeMemberCopyWithImpl<_ScopeMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScopeMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScopeMember&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&const DeepCollectionEquality().equals(other.uniqueAliases, _uniqueAliases)&&(identical(other.status, status) || other.status == status)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scopeId,userId,username,displayName,const DeepCollectionEquality().hash(_uniqueAliases),status,role);
}

@override
String toString() {
    return 'ScopeMember(scopeId: $scopeId, userId: $userId, username: $username, displayName: $displayName, uniqueAliases: $uniqueAliases, status: $status, role: $role)';
}


}

/// @nodoc
abstract mixin class _$ScopeMemberCopyWith<$Res> implements $ScopeMemberCopyWith<$Res> {
  factory _$ScopeMemberCopyWith(_ScopeMember value, $Res Function(_ScopeMember) _then) = __$ScopeMemberCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'user_id') String userId, String? username,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'unique_aliases') List<String> uniqueAliases, MemberStatus status, ScopeRole role
});




}
/// @nodoc
class __$ScopeMemberCopyWithImpl<$Res>
    implements _$ScopeMemberCopyWith<$Res> {
  __$ScopeMemberCopyWithImpl(this._self, this._then);

  final _ScopeMember _self;
  final $Res Function(_ScopeMember) _then;

/// Create a copy of ScopeMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scopeId = null,Object? userId = null,Object? username = freezed,Object? displayName = null,Object? uniqueAliases = null,Object? status = null,Object? role = null,}) {
  return _then(_ScopeMember(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,uniqueAliases: null == uniqueAliases ? _self._uniqueAliases : uniqueAliases // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MemberStatus,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ScopeRole,
  ));
}


}


/// @nodoc
mixin _$DirectoryUser {

 String get username;@JsonKey(name: 'display_name') String get displayName;@JsonKey(name: 'email_masked') String? get emailMasked;@JsonKey(name: 'already_in_scope') bool get alreadyInScope;
/// Create a copy of DirectoryUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DirectoryUserCopyWith<DirectoryUser> get copyWith => _$DirectoryUserCopyWithImpl<DirectoryUser>(this as DirectoryUser, _$identity);

  /// Serializes this DirectoryUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DirectoryUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DirectoryUser&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.emailMasked, _this.emailMasked) || other.emailMasked == _this.emailMasked)&&(identical(other.alreadyInScope, _this.alreadyInScope) || other.alreadyInScope == _this.alreadyInScope));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DirectoryUser;
  return Object.hash(runtimeType,_this.username,_this.displayName,_this.emailMasked,_this.alreadyInScope);
}

@override
String toString() {
  final _this = this as DirectoryUser;
  return 'DirectoryUser(username: ${_this.username}, displayName: ${_this.displayName}, emailMasked: ${_this.emailMasked}, alreadyInScope: ${_this.alreadyInScope})';
}


}

/// @nodoc
abstract mixin class $DirectoryUserCopyWith<$Res>  {
  factory $DirectoryUserCopyWith(DirectoryUser value, $Res Function(DirectoryUser) _then) = _$DirectoryUserCopyWithImpl;
@useResult
$Res call({
 String username,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'email_masked') String? emailMasked,@JsonKey(name: 'already_in_scope') bool alreadyInScope
});




}
/// @nodoc
class _$DirectoryUserCopyWithImpl<$Res>
    implements $DirectoryUserCopyWith<$Res> {
  _$DirectoryUserCopyWithImpl(this._self, this._then);

  final DirectoryUser _self;
  final $Res Function(DirectoryUser) _then;

/// Create a copy of DirectoryUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? username = null,Object? displayName = null,Object? emailMasked = freezed,Object? alreadyInScope = null,}) {
  return _then(DirectoryUser(
username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,emailMasked: freezed == emailMasked ? _self.emailMasked : emailMasked // ignore: cast_nullable_to_non_nullable
as String?,alreadyInScope: null == alreadyInScope ? _self.alreadyInScope : alreadyInScope // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DirectoryUser].
extension DirectoryUserPatterns on DirectoryUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DirectoryUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DirectoryUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DirectoryUser value)  $default,){
final _that = this;
switch (_that) {
case _DirectoryUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DirectoryUser value)?  $default,){
final _that = this;
switch (_that) {
case _DirectoryUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'email_masked')  String? emailMasked, @JsonKey(name: 'already_in_scope')  bool alreadyInScope)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DirectoryUser() when $default != null:
return $default(_that.username,_that.displayName,_that.emailMasked,_that.alreadyInScope);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'email_masked')  String? emailMasked, @JsonKey(name: 'already_in_scope')  bool alreadyInScope)  $default,) {final _that = this;
switch (_that) {
case _DirectoryUser():
return $default(_that.username,_that.displayName,_that.emailMasked,_that.alreadyInScope);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'email_masked')  String? emailMasked, @JsonKey(name: 'already_in_scope')  bool alreadyInScope)?  $default,) {final _that = this;
switch (_that) {
case _DirectoryUser() when $default != null:
return $default(_that.username,_that.displayName,_that.emailMasked,_that.alreadyInScope);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DirectoryUser implements DirectoryUser {
  const _DirectoryUser({required this.username, @JsonKey(name: 'display_name') required this.displayName, @JsonKey(name: 'email_masked') this.emailMasked, @JsonKey(name: 'already_in_scope') this.alreadyInScope = false});
  factory _DirectoryUser.fromJson(Map<String, dynamic> json) => _$DirectoryUserFromJson(json);

@override final  String username;
@override@JsonKey(name: 'display_name') final  String displayName;
@override@JsonKey(name: 'email_masked') final  String? emailMasked;
@override@JsonKey(name: 'already_in_scope') final  bool alreadyInScope;

/// Create a copy of DirectoryUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DirectoryUserCopyWith<_DirectoryUser> get copyWith => __$DirectoryUserCopyWithImpl<_DirectoryUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DirectoryUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DirectoryUser&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.emailMasked, emailMasked) || other.emailMasked == emailMasked)&&(identical(other.alreadyInScope, alreadyInScope) || other.alreadyInScope == alreadyInScope));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,username,displayName,emailMasked,alreadyInScope);
}

@override
String toString() {
    return 'DirectoryUser(username: $username, displayName: $displayName, emailMasked: $emailMasked, alreadyInScope: $alreadyInScope)';
}


}

/// @nodoc
abstract mixin class _$DirectoryUserCopyWith<$Res> implements $DirectoryUserCopyWith<$Res> {
  factory _$DirectoryUserCopyWith(_DirectoryUser value, $Res Function(_DirectoryUser) _then) = __$DirectoryUserCopyWithImpl;
@override @useResult
$Res call({
 String username,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'email_masked') String? emailMasked,@JsonKey(name: 'already_in_scope') bool alreadyInScope
});




}
/// @nodoc
class __$DirectoryUserCopyWithImpl<$Res>
    implements _$DirectoryUserCopyWith<$Res> {
  __$DirectoryUserCopyWithImpl(this._self, this._then);

  final _DirectoryUser _self;
  final $Res Function(_DirectoryUser) _then;

/// Create a copy of DirectoryUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? username = null,Object? displayName = null,Object? emailMasked = freezed,Object? alreadyInScope = null,}) {
  return _then(_DirectoryUser(
username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,emailMasked: freezed == emailMasked ? _self.emailMasked : emailMasked // ignore: cast_nullable_to_non_nullable
as String?,alreadyInScope: null == alreadyInScope ? _self.alreadyInScope : alreadyInScope // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ScopeInviteResponse {

@JsonKey(name: 'invite_code') String get inviteCode;@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'shadow_user_id') String? get shadowUserId;@JsonKey(name: 'expires_at') DateTime get expiresAt;
/// Create a copy of ScopeInviteResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScopeInviteResponseCopyWith<ScopeInviteResponse> get copyWith => _$ScopeInviteResponseCopyWithImpl<ScopeInviteResponse>(this as ScopeInviteResponse, _$identity);

  /// Serializes this ScopeInviteResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScopeInviteResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScopeInviteResponse&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.shadowUserId, _this.shadowUserId) || other.shadowUserId == _this.shadowUserId)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScopeInviteResponse;
  return Object.hash(runtimeType,_this.inviteCode,_this.scopeId,_this.shadowUserId,_this.expiresAt);
}

@override
String toString() {
  final _this = this as ScopeInviteResponse;
  return 'ScopeInviteResponse(inviteCode: ${_this.inviteCode}, scopeId: ${_this.scopeId}, shadowUserId: ${_this.shadowUserId}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $ScopeInviteResponseCopyWith<$Res>  {
  factory $ScopeInviteResponseCopyWith(ScopeInviteResponse value, $Res Function(ScopeInviteResponse) _then) = _$ScopeInviteResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'invite_code') String inviteCode,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'shadow_user_id') String? shadowUserId,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class _$ScopeInviteResponseCopyWithImpl<$Res>
    implements $ScopeInviteResponseCopyWith<$Res> {
  _$ScopeInviteResponseCopyWithImpl(this._self, this._then);

  final ScopeInviteResponse _self;
  final $Res Function(ScopeInviteResponse) _then;

/// Create a copy of ScopeInviteResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inviteCode = null,Object? scopeId = null,Object? shadowUserId = freezed,Object? expiresAt = null,}) {
  return _then(ScopeInviteResponse(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,shadowUserId: freezed == shadowUserId ? _self.shadowUserId : shadowUserId // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ScopeInviteResponse].
extension ScopeInviteResponsePatterns on ScopeInviteResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScopeInviteResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScopeInviteResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScopeInviteResponse value)  $default,){
final _that = this;
switch (_that) {
case _ScopeInviteResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScopeInviteResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ScopeInviteResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'invite_code')  String inviteCode, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'shadow_user_id')  String? shadowUserId, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScopeInviteResponse() when $default != null:
return $default(_that.inviteCode,_that.scopeId,_that.shadowUserId,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'invite_code')  String inviteCode, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'shadow_user_id')  String? shadowUserId, @JsonKey(name: 'expires_at')  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _ScopeInviteResponse():
return $default(_that.inviteCode,_that.scopeId,_that.shadowUserId,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'invite_code')  String inviteCode, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'shadow_user_id')  String? shadowUserId, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _ScopeInviteResponse() when $default != null:
return $default(_that.inviteCode,_that.scopeId,_that.shadowUserId,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScopeInviteResponse implements ScopeInviteResponse {
  const _ScopeInviteResponse({@JsonKey(name: 'invite_code') required this.inviteCode, @JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'shadow_user_id') this.shadowUserId, @JsonKey(name: 'expires_at') required this.expiresAt});
  factory _ScopeInviteResponse.fromJson(Map<String, dynamic> json) => _$ScopeInviteResponseFromJson(json);

@override@JsonKey(name: 'invite_code') final  String inviteCode;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'shadow_user_id') final  String? shadowUserId;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;

/// Create a copy of ScopeInviteResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScopeInviteResponseCopyWith<_ScopeInviteResponse> get copyWith => __$ScopeInviteResponseCopyWithImpl<_ScopeInviteResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScopeInviteResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScopeInviteResponse&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.shadowUserId, shadowUserId) || other.shadowUserId == shadowUserId)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,inviteCode,scopeId,shadowUserId,expiresAt);
}

@override
String toString() {
    return 'ScopeInviteResponse(inviteCode: $inviteCode, scopeId: $scopeId, shadowUserId: $shadowUserId, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$ScopeInviteResponseCopyWith<$Res> implements $ScopeInviteResponseCopyWith<$Res> {
  factory _$ScopeInviteResponseCopyWith(_ScopeInviteResponse value, $Res Function(_ScopeInviteResponse) _then) = __$ScopeInviteResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'invite_code') String inviteCode,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'shadow_user_id') String? shadowUserId,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class __$ScopeInviteResponseCopyWithImpl<$Res>
    implements _$ScopeInviteResponseCopyWith<$Res> {
  __$ScopeInviteResponseCopyWithImpl(this._self, this._then);

  final _ScopeInviteResponse _self;
  final $Res Function(_ScopeInviteResponse) _then;

/// Create a copy of ScopeInviteResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inviteCode = null,Object? scopeId = null,Object? shadowUserId = freezed,Object? expiresAt = null,}) {
  return _then(_ScopeInviteResponse(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,shadowUserId: freezed == shadowUserId ? _self.shadowUserId : shadowUserId // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$RemoveMemberResponse {

 bool get removed;@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'unassigned_tasks') int get unassignedTasks;
/// Create a copy of RemoveMemberResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoveMemberResponseCopyWith<RemoveMemberResponse> get copyWith => _$RemoveMemberResponseCopyWithImpl<RemoveMemberResponse>(this as RemoveMemberResponse, _$identity);

  /// Serializes this RemoveMemberResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RemoveMemberResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoveMemberResponse&&(identical(other.removed, _this.removed) || other.removed == _this.removed)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.unassignedTasks, _this.unassignedTasks) || other.unassignedTasks == _this.unassignedTasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RemoveMemberResponse;
  return Object.hash(runtimeType,_this.removed,_this.scopeId,_this.userId,_this.unassignedTasks);
}

@override
String toString() {
  final _this = this as RemoveMemberResponse;
  return 'RemoveMemberResponse(removed: ${_this.removed}, scopeId: ${_this.scopeId}, userId: ${_this.userId}, unassignedTasks: ${_this.unassignedTasks})';
}


}

/// @nodoc
abstract mixin class $RemoveMemberResponseCopyWith<$Res>  {
  factory $RemoveMemberResponseCopyWith(RemoveMemberResponse value, $Res Function(RemoveMemberResponse) _then) = _$RemoveMemberResponseCopyWithImpl;
@useResult
$Res call({
 bool removed,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'unassigned_tasks') int unassignedTasks
});




}
/// @nodoc
class _$RemoveMemberResponseCopyWithImpl<$Res>
    implements $RemoveMemberResponseCopyWith<$Res> {
  _$RemoveMemberResponseCopyWithImpl(this._self, this._then);

  final RemoveMemberResponse _self;
  final $Res Function(RemoveMemberResponse) _then;

/// Create a copy of RemoveMemberResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? removed = null,Object? scopeId = null,Object? userId = null,Object? unassignedTasks = null,}) {
  return _then(RemoveMemberResponse(
removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,unassignedTasks: null == unassignedTasks ? _self.unassignedTasks : unassignedTasks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RemoveMemberResponse].
extension RemoveMemberResponsePatterns on RemoveMemberResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RemoveMemberResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RemoveMemberResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RemoveMemberResponse value)  $default,){
final _that = this;
switch (_that) {
case _RemoveMemberResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RemoveMemberResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RemoveMemberResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool removed, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'unassigned_tasks')  int unassignedTasks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RemoveMemberResponse() when $default != null:
return $default(_that.removed,_that.scopeId,_that.userId,_that.unassignedTasks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool removed, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'unassigned_tasks')  int unassignedTasks)  $default,) {final _that = this;
switch (_that) {
case _RemoveMemberResponse():
return $default(_that.removed,_that.scopeId,_that.userId,_that.unassignedTasks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool removed, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'unassigned_tasks')  int unassignedTasks)?  $default,) {final _that = this;
switch (_that) {
case _RemoveMemberResponse() when $default != null:
return $default(_that.removed,_that.scopeId,_that.userId,_that.unassignedTasks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RemoveMemberResponse implements RemoveMemberResponse {
  const _RemoveMemberResponse({this.removed = true, @JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'unassigned_tasks') this.unassignedTasks = 0});
  factory _RemoveMemberResponse.fromJson(Map<String, dynamic> json) => _$RemoveMemberResponseFromJson(json);

@override@JsonKey() final  bool removed;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'unassigned_tasks') final  int unassignedTasks;

/// Create a copy of RemoveMemberResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemoveMemberResponseCopyWith<_RemoveMemberResponse> get copyWith => __$RemoveMemberResponseCopyWithImpl<_RemoveMemberResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RemoveMemberResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemoveMemberResponse&&(identical(other.removed, removed) || other.removed == removed)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.unassignedTasks, unassignedTasks) || other.unassignedTasks == unassignedTasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,removed,scopeId,userId,unassignedTasks);
}

@override
String toString() {
    return 'RemoveMemberResponse(removed: $removed, scopeId: $scopeId, userId: $userId, unassignedTasks: $unassignedTasks)';
}


}

/// @nodoc
abstract mixin class _$RemoveMemberResponseCopyWith<$Res> implements $RemoveMemberResponseCopyWith<$Res> {
  factory _$RemoveMemberResponseCopyWith(_RemoveMemberResponse value, $Res Function(_RemoveMemberResponse) _then) = __$RemoveMemberResponseCopyWithImpl;
@override @useResult
$Res call({
 bool removed,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'unassigned_tasks') int unassignedTasks
});




}
/// @nodoc
class __$RemoveMemberResponseCopyWithImpl<$Res>
    implements _$RemoveMemberResponseCopyWith<$Res> {
  __$RemoveMemberResponseCopyWithImpl(this._self, this._then);

  final _RemoveMemberResponse _self;
  final $Res Function(_RemoveMemberResponse) _then;

/// Create a copy of RemoveMemberResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? removed = null,Object? scopeId = null,Object? userId = null,Object? unassignedTasks = null,}) {
  return _then(_RemoveMemberResponse(
removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,unassignedTasks: null == unassignedTasks ? _self.unassignedTasks : unassignedTasks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
