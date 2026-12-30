// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskPermissions {

@JsonKey(name: 'can_direct_decline') bool get canDirectDecline;@JsonKey(name: 'decline_block_reason') String? get declineBlockReason;@JsonKey(name: 'can_negotiate') bool get canNegotiate;@JsonKey(name: 'negotiate_block_reason') String? get negotiateBlockReason;@JsonKey(name: 'can_cancel') bool get canCancel;@JsonKey(name: 'cancel_block_reason') String? get cancelBlockReason;@JsonKey(name: 'can_assign_others') bool get canAssignOthers;@JsonKey(name: 'assign_block_reason') String? get assignBlockReason;
/// Create a copy of TaskPermissions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskPermissionsCopyWith<TaskPermissions> get copyWith => _$TaskPermissionsCopyWithImpl<TaskPermissions>(this as TaskPermissions, _$identity);

  /// Serializes this TaskPermissions to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskPermissions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskPermissions&&(identical(other.canDirectDecline, _this.canDirectDecline) || other.canDirectDecline == _this.canDirectDecline)&&(identical(other.declineBlockReason, _this.declineBlockReason) || other.declineBlockReason == _this.declineBlockReason)&&(identical(other.canNegotiate, _this.canNegotiate) || other.canNegotiate == _this.canNegotiate)&&(identical(other.negotiateBlockReason, _this.negotiateBlockReason) || other.negotiateBlockReason == _this.negotiateBlockReason)&&(identical(other.canCancel, _this.canCancel) || other.canCancel == _this.canCancel)&&(identical(other.cancelBlockReason, _this.cancelBlockReason) || other.cancelBlockReason == _this.cancelBlockReason)&&(identical(other.canAssignOthers, _this.canAssignOthers) || other.canAssignOthers == _this.canAssignOthers)&&(identical(other.assignBlockReason, _this.assignBlockReason) || other.assignBlockReason == _this.assignBlockReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskPermissions;
  return Object.hash(runtimeType,_this.canDirectDecline,_this.declineBlockReason,_this.canNegotiate,_this.negotiateBlockReason,_this.canCancel,_this.cancelBlockReason,_this.canAssignOthers,_this.assignBlockReason);
}

@override
String toString() {
  final _this = this as TaskPermissions;
  return 'TaskPermissions(canDirectDecline: ${_this.canDirectDecline}, declineBlockReason: ${_this.declineBlockReason}, canNegotiate: ${_this.canNegotiate}, negotiateBlockReason: ${_this.negotiateBlockReason}, canCancel: ${_this.canCancel}, cancelBlockReason: ${_this.cancelBlockReason}, canAssignOthers: ${_this.canAssignOthers}, assignBlockReason: ${_this.assignBlockReason})';
}


}

/// @nodoc
abstract mixin class $TaskPermissionsCopyWith<$Res>  {
  factory $TaskPermissionsCopyWith(TaskPermissions value, $Res Function(TaskPermissions) _then) = _$TaskPermissionsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'can_direct_decline') bool canDirectDecline,@JsonKey(name: 'decline_block_reason') String? declineBlockReason,@JsonKey(name: 'can_negotiate') bool canNegotiate,@JsonKey(name: 'negotiate_block_reason') String? negotiateBlockReason,@JsonKey(name: 'can_cancel') bool canCancel,@JsonKey(name: 'cancel_block_reason') String? cancelBlockReason,@JsonKey(name: 'can_assign_others') bool canAssignOthers,@JsonKey(name: 'assign_block_reason') String? assignBlockReason
});




}
/// @nodoc
class _$TaskPermissionsCopyWithImpl<$Res>
    implements $TaskPermissionsCopyWith<$Res> {
  _$TaskPermissionsCopyWithImpl(this._self, this._then);

  final TaskPermissions _self;
  final $Res Function(TaskPermissions) _then;

/// Create a copy of TaskPermissions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canDirectDecline = null,Object? declineBlockReason = freezed,Object? canNegotiate = null,Object? negotiateBlockReason = freezed,Object? canCancel = null,Object? cancelBlockReason = freezed,Object? canAssignOthers = null,Object? assignBlockReason = freezed,}) {
  return _then(TaskPermissions(
canDirectDecline: null == canDirectDecline ? _self.canDirectDecline : canDirectDecline // ignore: cast_nullable_to_non_nullable
as bool,declineBlockReason: freezed == declineBlockReason ? _self.declineBlockReason : declineBlockReason // ignore: cast_nullable_to_non_nullable
as String?,canNegotiate: null == canNegotiate ? _self.canNegotiate : canNegotiate // ignore: cast_nullable_to_non_nullable
as bool,negotiateBlockReason: freezed == negotiateBlockReason ? _self.negotiateBlockReason : negotiateBlockReason // ignore: cast_nullable_to_non_nullable
as String?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,cancelBlockReason: freezed == cancelBlockReason ? _self.cancelBlockReason : cancelBlockReason // ignore: cast_nullable_to_non_nullable
as String?,canAssignOthers: null == canAssignOthers ? _self.canAssignOthers : canAssignOthers // ignore: cast_nullable_to_non_nullable
as bool,assignBlockReason: freezed == assignBlockReason ? _self.assignBlockReason : assignBlockReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskPermissions].
extension TaskPermissionsPatterns on TaskPermissions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskPermissions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskPermissions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskPermissions value)  $default,){
final _that = this;
switch (_that) {
case _TaskPermissions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskPermissions value)?  $default,){
final _that = this;
switch (_that) {
case _TaskPermissions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'can_direct_decline')  bool canDirectDecline, @JsonKey(name: 'decline_block_reason')  String? declineBlockReason, @JsonKey(name: 'can_negotiate')  bool canNegotiate, @JsonKey(name: 'negotiate_block_reason')  String? negotiateBlockReason, @JsonKey(name: 'can_cancel')  bool canCancel, @JsonKey(name: 'cancel_block_reason')  String? cancelBlockReason, @JsonKey(name: 'can_assign_others')  bool canAssignOthers, @JsonKey(name: 'assign_block_reason')  String? assignBlockReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskPermissions() when $default != null:
return $default(_that.canDirectDecline,_that.declineBlockReason,_that.canNegotiate,_that.negotiateBlockReason,_that.canCancel,_that.cancelBlockReason,_that.canAssignOthers,_that.assignBlockReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'can_direct_decline')  bool canDirectDecline, @JsonKey(name: 'decline_block_reason')  String? declineBlockReason, @JsonKey(name: 'can_negotiate')  bool canNegotiate, @JsonKey(name: 'negotiate_block_reason')  String? negotiateBlockReason, @JsonKey(name: 'can_cancel')  bool canCancel, @JsonKey(name: 'cancel_block_reason')  String? cancelBlockReason, @JsonKey(name: 'can_assign_others')  bool canAssignOthers, @JsonKey(name: 'assign_block_reason')  String? assignBlockReason)  $default,) {final _that = this;
switch (_that) {
case _TaskPermissions():
return $default(_that.canDirectDecline,_that.declineBlockReason,_that.canNegotiate,_that.negotiateBlockReason,_that.canCancel,_that.cancelBlockReason,_that.canAssignOthers,_that.assignBlockReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'can_direct_decline')  bool canDirectDecline, @JsonKey(name: 'decline_block_reason')  String? declineBlockReason, @JsonKey(name: 'can_negotiate')  bool canNegotiate, @JsonKey(name: 'negotiate_block_reason')  String? negotiateBlockReason, @JsonKey(name: 'can_cancel')  bool canCancel, @JsonKey(name: 'cancel_block_reason')  String? cancelBlockReason, @JsonKey(name: 'can_assign_others')  bool canAssignOthers, @JsonKey(name: 'assign_block_reason')  String? assignBlockReason)?  $default,) {final _that = this;
switch (_that) {
case _TaskPermissions() when $default != null:
return $default(_that.canDirectDecline,_that.declineBlockReason,_that.canNegotiate,_that.negotiateBlockReason,_that.canCancel,_that.cancelBlockReason,_that.canAssignOthers,_that.assignBlockReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskPermissions implements TaskPermissions {
  const _TaskPermissions({@JsonKey(name: 'can_direct_decline') this.canDirectDecline = true, @JsonKey(name: 'decline_block_reason') this.declineBlockReason, @JsonKey(name: 'can_negotiate') this.canNegotiate = false, @JsonKey(name: 'negotiate_block_reason') this.negotiateBlockReason, @JsonKey(name: 'can_cancel') this.canCancel = true, @JsonKey(name: 'cancel_block_reason') this.cancelBlockReason, @JsonKey(name: 'can_assign_others') this.canAssignOthers = true, @JsonKey(name: 'assign_block_reason') this.assignBlockReason});
  factory _TaskPermissions.fromJson(Map<String, dynamic> json) => _$TaskPermissionsFromJson(json);

@override@JsonKey(name: 'can_direct_decline') final  bool canDirectDecline;
@override@JsonKey(name: 'decline_block_reason') final  String? declineBlockReason;
@override@JsonKey(name: 'can_negotiate') final  bool canNegotiate;
@override@JsonKey(name: 'negotiate_block_reason') final  String? negotiateBlockReason;
@override@JsonKey(name: 'can_cancel') final  bool canCancel;
@override@JsonKey(name: 'cancel_block_reason') final  String? cancelBlockReason;
@override@JsonKey(name: 'can_assign_others') final  bool canAssignOthers;
@override@JsonKey(name: 'assign_block_reason') final  String? assignBlockReason;

/// Create a copy of TaskPermissions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskPermissionsCopyWith<_TaskPermissions> get copyWith => __$TaskPermissionsCopyWithImpl<_TaskPermissions>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskPermissionsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskPermissions&&(identical(other.canDirectDecline, canDirectDecline) || other.canDirectDecline == canDirectDecline)&&(identical(other.declineBlockReason, declineBlockReason) || other.declineBlockReason == declineBlockReason)&&(identical(other.canNegotiate, canNegotiate) || other.canNegotiate == canNegotiate)&&(identical(other.negotiateBlockReason, negotiateBlockReason) || other.negotiateBlockReason == negotiateBlockReason)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.cancelBlockReason, cancelBlockReason) || other.cancelBlockReason == cancelBlockReason)&&(identical(other.canAssignOthers, canAssignOthers) || other.canAssignOthers == canAssignOthers)&&(identical(other.assignBlockReason, assignBlockReason) || other.assignBlockReason == assignBlockReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,canDirectDecline,declineBlockReason,canNegotiate,negotiateBlockReason,canCancel,cancelBlockReason,canAssignOthers,assignBlockReason);
}

@override
String toString() {
    return 'TaskPermissions(canDirectDecline: $canDirectDecline, declineBlockReason: $declineBlockReason, canNegotiate: $canNegotiate, negotiateBlockReason: $negotiateBlockReason, canCancel: $canCancel, cancelBlockReason: $cancelBlockReason, canAssignOthers: $canAssignOthers, assignBlockReason: $assignBlockReason)';
}


}

/// @nodoc
abstract mixin class _$TaskPermissionsCopyWith<$Res> implements $TaskPermissionsCopyWith<$Res> {
  factory _$TaskPermissionsCopyWith(_TaskPermissions value, $Res Function(_TaskPermissions) _then) = __$TaskPermissionsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'can_direct_decline') bool canDirectDecline,@JsonKey(name: 'decline_block_reason') String? declineBlockReason,@JsonKey(name: 'can_negotiate') bool canNegotiate,@JsonKey(name: 'negotiate_block_reason') String? negotiateBlockReason,@JsonKey(name: 'can_cancel') bool canCancel,@JsonKey(name: 'cancel_block_reason') String? cancelBlockReason,@JsonKey(name: 'can_assign_others') bool canAssignOthers,@JsonKey(name: 'assign_block_reason') String? assignBlockReason
});




}
/// @nodoc
class __$TaskPermissionsCopyWithImpl<$Res>
    implements _$TaskPermissionsCopyWith<$Res> {
  __$TaskPermissionsCopyWithImpl(this._self, this._then);

  final _TaskPermissions _self;
  final $Res Function(_TaskPermissions) _then;

/// Create a copy of TaskPermissions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canDirectDecline = null,Object? declineBlockReason = freezed,Object? canNegotiate = null,Object? negotiateBlockReason = freezed,Object? canCancel = null,Object? cancelBlockReason = freezed,Object? canAssignOthers = null,Object? assignBlockReason = freezed,}) {
  return _then(_TaskPermissions(
canDirectDecline: null == canDirectDecline ? _self.canDirectDecline : canDirectDecline // ignore: cast_nullable_to_non_nullable
as bool,declineBlockReason: freezed == declineBlockReason ? _self.declineBlockReason : declineBlockReason // ignore: cast_nullable_to_non_nullable
as String?,canNegotiate: null == canNegotiate ? _self.canNegotiate : canNegotiate // ignore: cast_nullable_to_non_nullable
as bool,negotiateBlockReason: freezed == negotiateBlockReason ? _self.negotiateBlockReason : negotiateBlockReason // ignore: cast_nullable_to_non_nullable
as String?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,cancelBlockReason: freezed == cancelBlockReason ? _self.cancelBlockReason : cancelBlockReason // ignore: cast_nullable_to_non_nullable
as String?,canAssignOthers: null == canAssignOthers ? _self.canAssignOthers : canAssignOthers // ignore: cast_nullable_to_non_nullable
as bool,assignBlockReason: freezed == assignBlockReason ? _self.assignBlockReason : assignBlockReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$LinkedFactSnapshot {

@JsonKey(name: 'fact_id') String get factId; String get label; String get definition; String get value; int get version;@JsonKey(name: 'semantic_version') int get semanticVersion;@JsonKey(name: 'recently_updated') bool get recentlyUpdated;@JsonKey(name: 'semantic_change_pending') bool get semanticChangePending;
/// Create a copy of LinkedFactSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkedFactSnapshotCopyWith<LinkedFactSnapshot> get copyWith => _$LinkedFactSnapshotCopyWithImpl<LinkedFactSnapshot>(this as LinkedFactSnapshot, _$identity);

  /// Serializes this LinkedFactSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LinkedFactSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkedFactSnapshot&&(identical(other.factId, _this.factId) || other.factId == _this.factId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.definition, _this.definition) || other.definition == _this.definition)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.semanticVersion, _this.semanticVersion) || other.semanticVersion == _this.semanticVersion)&&(identical(other.recentlyUpdated, _this.recentlyUpdated) || other.recentlyUpdated == _this.recentlyUpdated)&&(identical(other.semanticChangePending, _this.semanticChangePending) || other.semanticChangePending == _this.semanticChangePending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LinkedFactSnapshot;
  return Object.hash(runtimeType,_this.factId,_this.label,_this.definition,_this.value,_this.version,_this.semanticVersion,_this.recentlyUpdated,_this.semanticChangePending);
}

@override
String toString() {
  final _this = this as LinkedFactSnapshot;
  return 'LinkedFactSnapshot(factId: ${_this.factId}, label: ${_this.label}, definition: ${_this.definition}, value: ${_this.value}, version: ${_this.version}, semanticVersion: ${_this.semanticVersion}, recentlyUpdated: ${_this.recentlyUpdated}, semanticChangePending: ${_this.semanticChangePending})';
}


}

/// @nodoc
abstract mixin class $LinkedFactSnapshotCopyWith<$Res>  {
  factory $LinkedFactSnapshotCopyWith(LinkedFactSnapshot value, $Res Function(LinkedFactSnapshot) _then) = _$LinkedFactSnapshotCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'fact_id') String factId, String label, String definition, String value, int version,@JsonKey(name: 'semantic_version') int semanticVersion,@JsonKey(name: 'recently_updated') bool recentlyUpdated,@JsonKey(name: 'semantic_change_pending') bool semanticChangePending
});




}
/// @nodoc
class _$LinkedFactSnapshotCopyWithImpl<$Res>
    implements $LinkedFactSnapshotCopyWith<$Res> {
  _$LinkedFactSnapshotCopyWithImpl(this._self, this._then);

  final LinkedFactSnapshot _self;
  final $Res Function(LinkedFactSnapshot) _then;

/// Create a copy of LinkedFactSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? factId = null,Object? label = null,Object? definition = null,Object? value = null,Object? version = null,Object? semanticVersion = null,Object? recentlyUpdated = null,Object? semanticChangePending = null,}) {
  return _then(LinkedFactSnapshot(
factId: null == factId ? _self.factId : factId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,semanticVersion: null == semanticVersion ? _self.semanticVersion : semanticVersion // ignore: cast_nullable_to_non_nullable
as int,recentlyUpdated: null == recentlyUpdated ? _self.recentlyUpdated : recentlyUpdated // ignore: cast_nullable_to_non_nullable
as bool,semanticChangePending: null == semanticChangePending ? _self.semanticChangePending : semanticChangePending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkedFactSnapshot].
extension LinkedFactSnapshotPatterns on LinkedFactSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkedFactSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkedFactSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkedFactSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _LinkedFactSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkedFactSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _LinkedFactSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'fact_id')  String factId,  String label,  String definition,  String value,  int version, @JsonKey(name: 'semantic_version')  int semanticVersion, @JsonKey(name: 'recently_updated')  bool recentlyUpdated, @JsonKey(name: 'semantic_change_pending')  bool semanticChangePending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkedFactSnapshot() when $default != null:
return $default(_that.factId,_that.label,_that.definition,_that.value,_that.version,_that.semanticVersion,_that.recentlyUpdated,_that.semanticChangePending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'fact_id')  String factId,  String label,  String definition,  String value,  int version, @JsonKey(name: 'semantic_version')  int semanticVersion, @JsonKey(name: 'recently_updated')  bool recentlyUpdated, @JsonKey(name: 'semantic_change_pending')  bool semanticChangePending)  $default,) {final _that = this;
switch (_that) {
case _LinkedFactSnapshot():
return $default(_that.factId,_that.label,_that.definition,_that.value,_that.version,_that.semanticVersion,_that.recentlyUpdated,_that.semanticChangePending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'fact_id')  String factId,  String label,  String definition,  String value,  int version, @JsonKey(name: 'semantic_version')  int semanticVersion, @JsonKey(name: 'recently_updated')  bool recentlyUpdated, @JsonKey(name: 'semantic_change_pending')  bool semanticChangePending)?  $default,) {final _that = this;
switch (_that) {
case _LinkedFactSnapshot() when $default != null:
return $default(_that.factId,_that.label,_that.definition,_that.value,_that.version,_that.semanticVersion,_that.recentlyUpdated,_that.semanticChangePending);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LinkedFactSnapshot implements LinkedFactSnapshot {
  const _LinkedFactSnapshot({@JsonKey(name: 'fact_id') required this.factId, required this.label, required this.definition, required this.value, this.version = 1, @JsonKey(name: 'semantic_version') this.semanticVersion = 1, @JsonKey(name: 'recently_updated') this.recentlyUpdated = false, @JsonKey(name: 'semantic_change_pending') this.semanticChangePending = false});
  factory _LinkedFactSnapshot.fromJson(Map<String, dynamic> json) => _$LinkedFactSnapshotFromJson(json);

@override@JsonKey(name: 'fact_id') final  String factId;
@override final  String label;
@override final  String definition;
@override final  String value;
@override@JsonKey() final  int version;
@override@JsonKey(name: 'semantic_version') final  int semanticVersion;
@override@JsonKey(name: 'recently_updated') final  bool recentlyUpdated;
@override@JsonKey(name: 'semantic_change_pending') final  bool semanticChangePending;

/// Create a copy of LinkedFactSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkedFactSnapshotCopyWith<_LinkedFactSnapshot> get copyWith => __$LinkedFactSnapshotCopyWithImpl<_LinkedFactSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkedFactSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkedFactSnapshot&&(identical(other.factId, factId) || other.factId == factId)&&(identical(other.label, label) || other.label == label)&&(identical(other.definition, definition) || other.definition == definition)&&(identical(other.value, value) || other.value == value)&&(identical(other.version, version) || other.version == version)&&(identical(other.semanticVersion, semanticVersion) || other.semanticVersion == semanticVersion)&&(identical(other.recentlyUpdated, recentlyUpdated) || other.recentlyUpdated == recentlyUpdated)&&(identical(other.semanticChangePending, semanticChangePending) || other.semanticChangePending == semanticChangePending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,factId,label,definition,value,version,semanticVersion,recentlyUpdated,semanticChangePending);
}

@override
String toString() {
    return 'LinkedFactSnapshot(factId: $factId, label: $label, definition: $definition, value: $value, version: $version, semanticVersion: $semanticVersion, recentlyUpdated: $recentlyUpdated, semanticChangePending: $semanticChangePending)';
}


}

/// @nodoc
abstract mixin class _$LinkedFactSnapshotCopyWith<$Res> implements $LinkedFactSnapshotCopyWith<$Res> {
  factory _$LinkedFactSnapshotCopyWith(_LinkedFactSnapshot value, $Res Function(_LinkedFactSnapshot) _then) = __$LinkedFactSnapshotCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'fact_id') String factId, String label, String definition, String value, int version,@JsonKey(name: 'semantic_version') int semanticVersion,@JsonKey(name: 'recently_updated') bool recentlyUpdated,@JsonKey(name: 'semantic_change_pending') bool semanticChangePending
});




}
/// @nodoc
class __$LinkedFactSnapshotCopyWithImpl<$Res>
    implements _$LinkedFactSnapshotCopyWith<$Res> {
  __$LinkedFactSnapshotCopyWithImpl(this._self, this._then);

  final _LinkedFactSnapshot _self;
  final $Res Function(_LinkedFactSnapshot) _then;

/// Create a copy of LinkedFactSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? factId = null,Object? label = null,Object? definition = null,Object? value = null,Object? version = null,Object? semanticVersion = null,Object? recentlyUpdated = null,Object? semanticChangePending = null,}) {
  return _then(_LinkedFactSnapshot(
factId: null == factId ? _self.factId : factId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,semanticVersion: null == semanticVersion ? _self.semanticVersion : semanticVersion // ignore: cast_nullable_to_non_nullable
as int,recentlyUpdated: null == recentlyUpdated ? _self.recentlyUpdated : recentlyUpdated // ignore: cast_nullable_to_non_nullable
as bool,semanticChangePending: null == semanticChangePending ? _self.semanticChangePending : semanticChangePending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MissingSlot {

@JsonKey(name: 'slot_id') String get slotId; String get label; bool get requested;@JsonKey(name: 'requested_at') DateTime? get requestedAt;
/// Create a copy of MissingSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MissingSlotCopyWith<MissingSlot> get copyWith => _$MissingSlotCopyWithImpl<MissingSlot>(this as MissingSlot, _$identity);

  /// Serializes this MissingSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MissingSlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MissingSlot&&(identical(other.slotId, _this.slotId) || other.slotId == _this.slotId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.requested, _this.requested) || other.requested == _this.requested)&&(identical(other.requestedAt, _this.requestedAt) || other.requestedAt == _this.requestedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MissingSlot;
  return Object.hash(runtimeType,_this.slotId,_this.label,_this.requested,_this.requestedAt);
}

@override
String toString() {
  final _this = this as MissingSlot;
  return 'MissingSlot(slotId: ${_this.slotId}, label: ${_this.label}, requested: ${_this.requested}, requestedAt: ${_this.requestedAt})';
}


}

/// @nodoc
abstract mixin class $MissingSlotCopyWith<$Res>  {
  factory $MissingSlotCopyWith(MissingSlot value, $Res Function(MissingSlot) _then) = _$MissingSlotCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'slot_id') String slotId, String label, bool requested,@JsonKey(name: 'requested_at') DateTime? requestedAt
});




}
/// @nodoc
class _$MissingSlotCopyWithImpl<$Res>
    implements $MissingSlotCopyWith<$Res> {
  _$MissingSlotCopyWithImpl(this._self, this._then);

  final MissingSlot _self;
  final $Res Function(MissingSlot) _then;

/// Create a copy of MissingSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slotId = null,Object? label = null,Object? requested = null,Object? requestedAt = freezed,}) {
  return _then(MissingSlot(
slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,requested: null == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as bool,requestedAt: freezed == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MissingSlot].
extension MissingSlotPatterns on MissingSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MissingSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MissingSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MissingSlot value)  $default,){
final _that = this;
switch (_that) {
case _MissingSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MissingSlot value)?  $default,){
final _that = this;
switch (_that) {
case _MissingSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'slot_id')  String slotId,  String label,  bool requested, @JsonKey(name: 'requested_at')  DateTime? requestedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MissingSlot() when $default != null:
return $default(_that.slotId,_that.label,_that.requested,_that.requestedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'slot_id')  String slotId,  String label,  bool requested, @JsonKey(name: 'requested_at')  DateTime? requestedAt)  $default,) {final _that = this;
switch (_that) {
case _MissingSlot():
return $default(_that.slotId,_that.label,_that.requested,_that.requestedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'slot_id')  String slotId,  String label,  bool requested, @JsonKey(name: 'requested_at')  DateTime? requestedAt)?  $default,) {final _that = this;
switch (_that) {
case _MissingSlot() when $default != null:
return $default(_that.slotId,_that.label,_that.requested,_that.requestedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MissingSlot implements MissingSlot {
  const _MissingSlot({@JsonKey(name: 'slot_id') required this.slotId, required this.label, this.requested = false, @JsonKey(name: 'requested_at') this.requestedAt});
  factory _MissingSlot.fromJson(Map<String, dynamic> json) => _$MissingSlotFromJson(json);

@override@JsonKey(name: 'slot_id') final  String slotId;
@override final  String label;
@override@JsonKey() final  bool requested;
@override@JsonKey(name: 'requested_at') final  DateTime? requestedAt;

/// Create a copy of MissingSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MissingSlotCopyWith<_MissingSlot> get copyWith => __$MissingSlotCopyWithImpl<_MissingSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MissingSlotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MissingSlot&&(identical(other.slotId, slotId) || other.slotId == slotId)&&(identical(other.label, label) || other.label == label)&&(identical(other.requested, requested) || other.requested == requested)&&(identical(other.requestedAt, requestedAt) || other.requestedAt == requestedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,slotId,label,requested,requestedAt);
}

@override
String toString() {
    return 'MissingSlot(slotId: $slotId, label: $label, requested: $requested, requestedAt: $requestedAt)';
}


}

/// @nodoc
abstract mixin class _$MissingSlotCopyWith<$Res> implements $MissingSlotCopyWith<$Res> {
  factory _$MissingSlotCopyWith(_MissingSlot value, $Res Function(_MissingSlot) _then) = __$MissingSlotCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'slot_id') String slotId, String label, bool requested,@JsonKey(name: 'requested_at') DateTime? requestedAt
});




}
/// @nodoc
class __$MissingSlotCopyWithImpl<$Res>
    implements _$MissingSlotCopyWith<$Res> {
  __$MissingSlotCopyWithImpl(this._self, this._then);

  final _MissingSlot _self;
  final $Res Function(_MissingSlot) _then;

/// Create a copy of MissingSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slotId = null,Object? label = null,Object? requested = null,Object? requestedAt = freezed,}) {
  return _then(_MissingSlot(
slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,requested: null == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as bool,requestedAt: freezed == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$SubstantiveDiff {

@JsonKey(name: 'field_name') String get fieldName; Object? get before; Object? get after;
/// Create a copy of SubstantiveDiff
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubstantiveDiffCopyWith<SubstantiveDiff> get copyWith => _$SubstantiveDiffCopyWithImpl<SubstantiveDiff>(this as SubstantiveDiff, _$identity);

  /// Serializes this SubstantiveDiff to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubstantiveDiff;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubstantiveDiff&&(identical(other.fieldName, _this.fieldName) || other.fieldName == _this.fieldName)&&const DeepCollectionEquality().equals(other.before, _this.before)&&const DeepCollectionEquality().equals(other.after, _this.after));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubstantiveDiff;
  return Object.hash(runtimeType,_this.fieldName,const DeepCollectionEquality().hash(_this.before),const DeepCollectionEquality().hash(_this.after));
}

@override
String toString() {
  final _this = this as SubstantiveDiff;
  return 'SubstantiveDiff(fieldName: ${_this.fieldName}, before: ${_this.before}, after: ${_this.after})';
}


}

/// @nodoc
abstract mixin class $SubstantiveDiffCopyWith<$Res>  {
  factory $SubstantiveDiffCopyWith(SubstantiveDiff value, $Res Function(SubstantiveDiff) _then) = _$SubstantiveDiffCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'field_name') String fieldName, Object? before, Object? after
});




}
/// @nodoc
class _$SubstantiveDiffCopyWithImpl<$Res>
    implements $SubstantiveDiffCopyWith<$Res> {
  _$SubstantiveDiffCopyWithImpl(this._self, this._then);

  final SubstantiveDiff _self;
  final $Res Function(SubstantiveDiff) _then;

/// Create a copy of SubstantiveDiff
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fieldName = null,Object? before = freezed,Object? after = freezed,}) {
  return _then(SubstantiveDiff(
fieldName: null == fieldName ? _self.fieldName : fieldName // ignore: cast_nullable_to_non_nullable
as String,before: freezed == before ? _self.before : before ,after: freezed == after ? _self.after : after ,
  ));
}

}


/// Adds pattern-matching-related methods to [SubstantiveDiff].
extension SubstantiveDiffPatterns on SubstantiveDiff {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubstantiveDiff value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubstantiveDiff() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubstantiveDiff value)  $default,){
final _that = this;
switch (_that) {
case _SubstantiveDiff():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubstantiveDiff value)?  $default,){
final _that = this;
switch (_that) {
case _SubstantiveDiff() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'field_name')  String fieldName,  Object? before,  Object? after)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubstantiveDiff() when $default != null:
return $default(_that.fieldName,_that.before,_that.after);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'field_name')  String fieldName,  Object? before,  Object? after)  $default,) {final _that = this;
switch (_that) {
case _SubstantiveDiff():
return $default(_that.fieldName,_that.before,_that.after);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'field_name')  String fieldName,  Object? before,  Object? after)?  $default,) {final _that = this;
switch (_that) {
case _SubstantiveDiff() when $default != null:
return $default(_that.fieldName,_that.before,_that.after);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubstantiveDiff implements SubstantiveDiff {
  const _SubstantiveDiff({@JsonKey(name: 'field_name') required this.fieldName, this.before, this.after});
  factory _SubstantiveDiff.fromJson(Map<String, dynamic> json) => _$SubstantiveDiffFromJson(json);

@override@JsonKey(name: 'field_name') final  String fieldName;
@override final  Object? before;
@override final  Object? after;

/// Create a copy of SubstantiveDiff
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubstantiveDiffCopyWith<_SubstantiveDiff> get copyWith => __$SubstantiveDiffCopyWithImpl<_SubstantiveDiff>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubstantiveDiffToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubstantiveDiff&&(identical(other.fieldName, fieldName) || other.fieldName == fieldName)&&const DeepCollectionEquality().equals(other.before, before)&&const DeepCollectionEquality().equals(other.after, after));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fieldName,const DeepCollectionEquality().hash(before),const DeepCollectionEquality().hash(after));
}

@override
String toString() {
    return 'SubstantiveDiff(fieldName: $fieldName, before: $before, after: $after)';
}


}

/// @nodoc
abstract mixin class _$SubstantiveDiffCopyWith<$Res> implements $SubstantiveDiffCopyWith<$Res> {
  factory _$SubstantiveDiffCopyWith(_SubstantiveDiff value, $Res Function(_SubstantiveDiff) _then) = __$SubstantiveDiffCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'field_name') String fieldName, Object? before, Object? after
});




}
/// @nodoc
class __$SubstantiveDiffCopyWithImpl<$Res>
    implements _$SubstantiveDiffCopyWith<$Res> {
  __$SubstantiveDiffCopyWithImpl(this._self, this._then);

  final _SubstantiveDiff _self;
  final $Res Function(_SubstantiveDiff) _then;

/// Create a copy of SubstantiveDiff
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fieldName = null,Object? before = freezed,Object? after = freezed,}) {
  return _then(_SubstantiveDiff(
fieldName: null == fieldName ? _self.fieldName : fieldName // ignore: cast_nullable_to_non_nullable
as String,before: freezed == before ? _self.before : before ,after: freezed == after ? _self.after : after ,
  ));
}


}


/// @nodoc
mixin _$SourceSpan {

@JsonKey(name: 'span_id') String get spanId;@JsonKey(name: 'start_char') int get startChar;@JsonKey(name: 'end_char') int get endChar; String get excerpt; String? get speaker;
/// Create a copy of SourceSpan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceSpanCopyWith<SourceSpan> get copyWith => _$SourceSpanCopyWithImpl<SourceSpan>(this as SourceSpan, _$identity);

  /// Serializes this SourceSpan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SourceSpan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceSpan&&(identical(other.spanId, _this.spanId) || other.spanId == _this.spanId)&&(identical(other.startChar, _this.startChar) || other.startChar == _this.startChar)&&(identical(other.endChar, _this.endChar) || other.endChar == _this.endChar)&&(identical(other.excerpt, _this.excerpt) || other.excerpt == _this.excerpt)&&(identical(other.speaker, _this.speaker) || other.speaker == _this.speaker));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SourceSpan;
  return Object.hash(runtimeType,_this.spanId,_this.startChar,_this.endChar,_this.excerpt,_this.speaker);
}

@override
String toString() {
  final _this = this as SourceSpan;
  return 'SourceSpan(spanId: ${_this.spanId}, startChar: ${_this.startChar}, endChar: ${_this.endChar}, excerpt: ${_this.excerpt}, speaker: ${_this.speaker})';
}


}

/// @nodoc
abstract mixin class $SourceSpanCopyWith<$Res>  {
  factory $SourceSpanCopyWith(SourceSpan value, $Res Function(SourceSpan) _then) = _$SourceSpanCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'span_id') String spanId,@JsonKey(name: 'start_char') int startChar,@JsonKey(name: 'end_char') int endChar, String excerpt, String? speaker
});




}
/// @nodoc
class _$SourceSpanCopyWithImpl<$Res>
    implements $SourceSpanCopyWith<$Res> {
  _$SourceSpanCopyWithImpl(this._self, this._then);

  final SourceSpan _self;
  final $Res Function(SourceSpan) _then;

/// Create a copy of SourceSpan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spanId = null,Object? startChar = null,Object? endChar = null,Object? excerpt = null,Object? speaker = freezed,}) {
  return _then(SourceSpan(
spanId: null == spanId ? _self.spanId : spanId // ignore: cast_nullable_to_non_nullable
as String,startChar: null == startChar ? _self.startChar : startChar // ignore: cast_nullable_to_non_nullable
as int,endChar: null == endChar ? _self.endChar : endChar // ignore: cast_nullable_to_non_nullable
as int,excerpt: null == excerpt ? _self.excerpt : excerpt // ignore: cast_nullable_to_non_nullable
as String,speaker: freezed == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SourceSpan].
extension SourceSpanPatterns on SourceSpan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SourceSpan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SourceSpan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SourceSpan value)  $default,){
final _that = this;
switch (_that) {
case _SourceSpan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SourceSpan value)?  $default,){
final _that = this;
switch (_that) {
case _SourceSpan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'span_id')  String spanId, @JsonKey(name: 'start_char')  int startChar, @JsonKey(name: 'end_char')  int endChar,  String excerpt,  String? speaker)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SourceSpan() when $default != null:
return $default(_that.spanId,_that.startChar,_that.endChar,_that.excerpt,_that.speaker);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'span_id')  String spanId, @JsonKey(name: 'start_char')  int startChar, @JsonKey(name: 'end_char')  int endChar,  String excerpt,  String? speaker)  $default,) {final _that = this;
switch (_that) {
case _SourceSpan():
return $default(_that.spanId,_that.startChar,_that.endChar,_that.excerpt,_that.speaker);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'span_id')  String spanId, @JsonKey(name: 'start_char')  int startChar, @JsonKey(name: 'end_char')  int endChar,  String excerpt,  String? speaker)?  $default,) {final _that = this;
switch (_that) {
case _SourceSpan() when $default != null:
return $default(_that.spanId,_that.startChar,_that.endChar,_that.excerpt,_that.speaker);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SourceSpan implements SourceSpan {
  const _SourceSpan({@JsonKey(name: 'span_id') required this.spanId, @JsonKey(name: 'start_char') required this.startChar, @JsonKey(name: 'end_char') required this.endChar, required this.excerpt, this.speaker});
  factory _SourceSpan.fromJson(Map<String, dynamic> json) => _$SourceSpanFromJson(json);

@override@JsonKey(name: 'span_id') final  String spanId;
@override@JsonKey(name: 'start_char') final  int startChar;
@override@JsonKey(name: 'end_char') final  int endChar;
@override final  String excerpt;
@override final  String? speaker;

/// Create a copy of SourceSpan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SourceSpanCopyWith<_SourceSpan> get copyWith => __$SourceSpanCopyWithImpl<_SourceSpan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SourceSpanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SourceSpan&&(identical(other.spanId, spanId) || other.spanId == spanId)&&(identical(other.startChar, startChar) || other.startChar == startChar)&&(identical(other.endChar, endChar) || other.endChar == endChar)&&(identical(other.excerpt, excerpt) || other.excerpt == excerpt)&&(identical(other.speaker, speaker) || other.speaker == speaker));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,spanId,startChar,endChar,excerpt,speaker);
}

@override
String toString() {
    return 'SourceSpan(spanId: $spanId, startChar: $startChar, endChar: $endChar, excerpt: $excerpt, speaker: $speaker)';
}


}

/// @nodoc
abstract mixin class _$SourceSpanCopyWith<$Res> implements $SourceSpanCopyWith<$Res> {
  factory _$SourceSpanCopyWith(_SourceSpan value, $Res Function(_SourceSpan) _then) = __$SourceSpanCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'span_id') String spanId,@JsonKey(name: 'start_char') int startChar,@JsonKey(name: 'end_char') int endChar, String excerpt, String? speaker
});




}
/// @nodoc
class __$SourceSpanCopyWithImpl<$Res>
    implements _$SourceSpanCopyWith<$Res> {
  __$SourceSpanCopyWithImpl(this._self, this._then);

  final _SourceSpan _self;
  final $Res Function(_SourceSpan) _then;

/// Create a copy of SourceSpan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spanId = null,Object? startChar = null,Object? endChar = null,Object? excerpt = null,Object? speaker = freezed,}) {
  return _then(_SourceSpan(
spanId: null == spanId ? _self.spanId : spanId // ignore: cast_nullable_to_non_nullable
as String,startChar: null == startChar ? _self.startChar : startChar // ignore: cast_nullable_to_non_nullable
as int,endChar: null == endChar ? _self.endChar : endChar // ignore: cast_nullable_to_non_nullable
as int,excerpt: null == excerpt ? _self.excerpt : excerpt // ignore: cast_nullable_to_non_nullable
as String,speaker: freezed == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TaskCard {

@JsonKey(name: 'task_id') String get taskId;@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'creator_id') String get creatorId;@JsonKey(name: 'assignee_id') String get assigneeId;@JsonKey(name: 'pending_handoff_to') String? get pendingHandoffTo; TaskState get state; String get title; List<String> get checklist; String? get deliverable;@JsonKey(name: 'due_at') DateTime? get dueAt;@JsonKey(name: 'duration_minutes') int get durationMinutes;@JsonKey(name: 'time_mode') TimeMode get timeMode;@JsonKey(name: 'flex_window_end') DateTime? get flexWindowEnd; Rigidity get rigidity;@JsonKey(name: 'depends_on') List<String> get dependsOn;@JsonKey(name: 'fact_refs') List<String> get factRefs;@JsonKey(name: 'fact_ack_versions') Map<String, int> get factAckVersions;@JsonKey(name: 'linked_facts') List<LinkedFactSnapshot> get linkedFacts;@JsonKey(name: 'missing_slots') List<MissingSlot> get missingSlots;@JsonKey(name: 'locked_fields') List<String> get lockedFields;@JsonKey(name: 'pending_diff') List<SubstantiveDiff> get pendingDiff;@JsonKey(name: 'source_spans') List<SourceSpan> get sourceSpans;@JsonKey(name: 'source_text') String? get sourceText;@JsonKey(name: 'contract_bridge_id') String? get contractBridgeId;@JsonKey(name: 'upstream_cancelled') bool get upstreamCancelled;@JsonKey(name: 'external_refs') Map<String, String> get externalRefs; Map<String, Map<String, dynamic>> get extensions; TaskPermissions? get permissions; int get version;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of TaskCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCardCopyWith<TaskCard> get copyWith => _$TaskCardCopyWithImpl<TaskCard>(this as TaskCard, _$identity);

  /// Serializes this TaskCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskCard&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.creatorId, _this.creatorId) || other.creatorId == _this.creatorId)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&(identical(other.pendingHandoffTo, _this.pendingHandoffTo) || other.pendingHandoffTo == _this.pendingHandoffTo)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.checklist, _this.checklist)&&(identical(other.deliverable, _this.deliverable) || other.deliverable == _this.deliverable)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.timeMode, _this.timeMode) || other.timeMode == _this.timeMode)&&(identical(other.flexWindowEnd, _this.flexWindowEnd) || other.flexWindowEnd == _this.flexWindowEnd)&&(identical(other.rigidity, _this.rigidity) || other.rigidity == _this.rigidity)&&const DeepCollectionEquality().equals(other.dependsOn, _this.dependsOn)&&const DeepCollectionEquality().equals(other.factRefs, _this.factRefs)&&const DeepCollectionEquality().equals(other.factAckVersions, _this.factAckVersions)&&const DeepCollectionEquality().equals(other.linkedFacts, _this.linkedFacts)&&const DeepCollectionEquality().equals(other.missingSlots, _this.missingSlots)&&const DeepCollectionEquality().equals(other.lockedFields, _this.lockedFields)&&const DeepCollectionEquality().equals(other.pendingDiff, _this.pendingDiff)&&const DeepCollectionEquality().equals(other.sourceSpans, _this.sourceSpans)&&(identical(other.sourceText, _this.sourceText) || other.sourceText == _this.sourceText)&&(identical(other.contractBridgeId, _this.contractBridgeId) || other.contractBridgeId == _this.contractBridgeId)&&(identical(other.upstreamCancelled, _this.upstreamCancelled) || other.upstreamCancelled == _this.upstreamCancelled)&&const DeepCollectionEquality().equals(other.externalRefs, _this.externalRefs)&&const DeepCollectionEquality().equals(other.extensions, _this.extensions)&&(identical(other.permissions, _this.permissions) || other.permissions == _this.permissions)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskCard;
  return Object.hashAll([runtimeType,_this.taskId,_this.scopeId,_this.creatorId,_this.assigneeId,_this.pendingHandoffTo,_this.state,_this.title,const DeepCollectionEquality().hash(_this.checklist),_this.deliverable,_this.dueAt,_this.durationMinutes,_this.timeMode,_this.flexWindowEnd,_this.rigidity,const DeepCollectionEquality().hash(_this.dependsOn),const DeepCollectionEquality().hash(_this.factRefs),const DeepCollectionEquality().hash(_this.factAckVersions),const DeepCollectionEquality().hash(_this.linkedFacts),const DeepCollectionEquality().hash(_this.missingSlots),const DeepCollectionEquality().hash(_this.lockedFields),const DeepCollectionEquality().hash(_this.pendingDiff),const DeepCollectionEquality().hash(_this.sourceSpans),_this.sourceText,_this.contractBridgeId,_this.upstreamCancelled,const DeepCollectionEquality().hash(_this.externalRefs),const DeepCollectionEquality().hash(_this.extensions),_this.permissions,_this.version,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as TaskCard;
  return 'TaskCard(taskId: ${_this.taskId}, scopeId: ${_this.scopeId}, creatorId: ${_this.creatorId}, assigneeId: ${_this.assigneeId}, pendingHandoffTo: ${_this.pendingHandoffTo}, state: ${_this.state}, title: ${_this.title}, checklist: ${_this.checklist}, deliverable: ${_this.deliverable}, dueAt: ${_this.dueAt}, durationMinutes: ${_this.durationMinutes}, timeMode: ${_this.timeMode}, flexWindowEnd: ${_this.flexWindowEnd}, rigidity: ${_this.rigidity}, dependsOn: ${_this.dependsOn}, factRefs: ${_this.factRefs}, factAckVersions: ${_this.factAckVersions}, linkedFacts: ${_this.linkedFacts}, missingSlots: ${_this.missingSlots}, lockedFields: ${_this.lockedFields}, pendingDiff: ${_this.pendingDiff}, sourceSpans: ${_this.sourceSpans}, sourceText: ${_this.sourceText}, contractBridgeId: ${_this.contractBridgeId}, upstreamCancelled: ${_this.upstreamCancelled}, externalRefs: ${_this.externalRefs}, extensions: ${_this.extensions}, permissions: ${_this.permissions}, version: ${_this.version}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TaskCardCopyWith<$Res>  {
  factory $TaskCardCopyWith(TaskCard value, $Res Function(TaskCard) _then) = _$TaskCardCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'creator_id') String creatorId,@JsonKey(name: 'assignee_id') String assigneeId,@JsonKey(name: 'pending_handoff_to') String? pendingHandoffTo, TaskState state, String title, List<String> checklist, String? deliverable,@JsonKey(name: 'due_at') DateTime? dueAt,@JsonKey(name: 'duration_minutes') int durationMinutes,@JsonKey(name: 'time_mode') TimeMode timeMode,@JsonKey(name: 'flex_window_end') DateTime? flexWindowEnd, Rigidity rigidity,@JsonKey(name: 'depends_on') List<String> dependsOn,@JsonKey(name: 'fact_refs') List<String> factRefs,@JsonKey(name: 'fact_ack_versions') Map<String, int> factAckVersions,@JsonKey(name: 'linked_facts') List<LinkedFactSnapshot> linkedFacts,@JsonKey(name: 'missing_slots') List<MissingSlot> missingSlots,@JsonKey(name: 'locked_fields') List<String> lockedFields,@JsonKey(name: 'pending_diff') List<SubstantiveDiff> pendingDiff,@JsonKey(name: 'source_spans') List<SourceSpan> sourceSpans,@JsonKey(name: 'source_text') String? sourceText,@JsonKey(name: 'contract_bridge_id') String? contractBridgeId,@JsonKey(name: 'upstream_cancelled') bool upstreamCancelled,@JsonKey(name: 'external_refs') Map<String, String> externalRefs, Map<String, Map<String, dynamic>> extensions, TaskPermissions? permissions, int version,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});


$TaskPermissionsCopyWith<$Res>? get permissions;

}
/// @nodoc
class _$TaskCardCopyWithImpl<$Res>
    implements $TaskCardCopyWith<$Res> {
  _$TaskCardCopyWithImpl(this._self, this._then);

  final TaskCard _self;
  final $Res Function(TaskCard) _then;

/// Create a copy of TaskCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? scopeId = null,Object? creatorId = null,Object? assigneeId = null,Object? pendingHandoffTo = freezed,Object? state = null,Object? title = null,Object? checklist = null,Object? deliverable = freezed,Object? dueAt = freezed,Object? durationMinutes = null,Object? timeMode = null,Object? flexWindowEnd = freezed,Object? rigidity = null,Object? dependsOn = null,Object? factRefs = null,Object? factAckVersions = null,Object? linkedFacts = null,Object? missingSlots = null,Object? lockedFields = null,Object? pendingDiff = null,Object? sourceSpans = null,Object? sourceText = freezed,Object? contractBridgeId = freezed,Object? upstreamCancelled = null,Object? externalRefs = null,Object? extensions = null,Object? permissions = freezed,Object? version = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(TaskCard(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,pendingHandoffTo: freezed == pendingHandoffTo ? _self.pendingHandoffTo : pendingHandoffTo // ignore: cast_nullable_to_non_nullable
as String?,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as TaskState,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,checklist: null == checklist ? _self.checklist : checklist // ignore: cast_nullable_to_non_nullable
as List<String>,deliverable: freezed == deliverable ? _self.deliverable : deliverable // ignore: cast_nullable_to_non_nullable
as String?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,timeMode: null == timeMode ? _self.timeMode : timeMode // ignore: cast_nullable_to_non_nullable
as TimeMode,flexWindowEnd: freezed == flexWindowEnd ? _self.flexWindowEnd : flexWindowEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,rigidity: null == rigidity ? _self.rigidity : rigidity // ignore: cast_nullable_to_non_nullable
as Rigidity,dependsOn: null == dependsOn ? _self.dependsOn : dependsOn // ignore: cast_nullable_to_non_nullable
as List<String>,factRefs: null == factRefs ? _self.factRefs : factRefs // ignore: cast_nullable_to_non_nullable
as List<String>,factAckVersions: null == factAckVersions ? _self.factAckVersions : factAckVersions // ignore: cast_nullable_to_non_nullable
as Map<String, int>,linkedFacts: null == linkedFacts ? _self.linkedFacts : linkedFacts // ignore: cast_nullable_to_non_nullable
as List<LinkedFactSnapshot>,missingSlots: null == missingSlots ? _self.missingSlots : missingSlots // ignore: cast_nullable_to_non_nullable
as List<MissingSlot>,lockedFields: null == lockedFields ? _self.lockedFields : lockedFields // ignore: cast_nullable_to_non_nullable
as List<String>,pendingDiff: null == pendingDiff ? _self.pendingDiff : pendingDiff // ignore: cast_nullable_to_non_nullable
as List<SubstantiveDiff>,sourceSpans: null == sourceSpans ? _self.sourceSpans : sourceSpans // ignore: cast_nullable_to_non_nullable
as List<SourceSpan>,sourceText: freezed == sourceText ? _self.sourceText : sourceText // ignore: cast_nullable_to_non_nullable
as String?,contractBridgeId: freezed == contractBridgeId ? _self.contractBridgeId : contractBridgeId // ignore: cast_nullable_to_non_nullable
as String?,upstreamCancelled: null == upstreamCancelled ? _self.upstreamCancelled : upstreamCancelled // ignore: cast_nullable_to_non_nullable
as bool,externalRefs: null == externalRefs ? _self.externalRefs : externalRefs // ignore: cast_nullable_to_non_nullable
as Map<String, String>,extensions: null == extensions ? _self.extensions : extensions // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as TaskPermissions?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of TaskCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskPermissionsCopyWith<$Res>? get permissions {
    if (_self.permissions == null) {
    return null;
  }

  return $TaskPermissionsCopyWith<$Res>(_self.permissions!, (value) {
    return _then(_self.copyWith(permissions: value));
  });
}
}


/// Adds pattern-matching-related methods to [TaskCard].
extension TaskCardPatterns on TaskCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskCard value)  $default,){
final _that = this;
switch (_that) {
case _TaskCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskCard value)?  $default,){
final _that = this;
switch (_that) {
case _TaskCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'creator_id')  String creatorId, @JsonKey(name: 'assignee_id')  String assigneeId, @JsonKey(name: 'pending_handoff_to')  String? pendingHandoffTo,  TaskState state,  String title,  List<String> checklist,  String? deliverable, @JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'duration_minutes')  int durationMinutes, @JsonKey(name: 'time_mode')  TimeMode timeMode, @JsonKey(name: 'flex_window_end')  DateTime? flexWindowEnd,  Rigidity rigidity, @JsonKey(name: 'depends_on')  List<String> dependsOn, @JsonKey(name: 'fact_refs')  List<String> factRefs, @JsonKey(name: 'fact_ack_versions')  Map<String, int> factAckVersions, @JsonKey(name: 'linked_facts')  List<LinkedFactSnapshot> linkedFacts, @JsonKey(name: 'missing_slots')  List<MissingSlot> missingSlots, @JsonKey(name: 'locked_fields')  List<String> lockedFields, @JsonKey(name: 'pending_diff')  List<SubstantiveDiff> pendingDiff, @JsonKey(name: 'source_spans')  List<SourceSpan> sourceSpans, @JsonKey(name: 'source_text')  String? sourceText, @JsonKey(name: 'contract_bridge_id')  String? contractBridgeId, @JsonKey(name: 'upstream_cancelled')  bool upstreamCancelled, @JsonKey(name: 'external_refs')  Map<String, String> externalRefs,  Map<String, Map<String, dynamic>> extensions,  TaskPermissions? permissions,  int version, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskCard() when $default != null:
return $default(_that.taskId,_that.scopeId,_that.creatorId,_that.assigneeId,_that.pendingHandoffTo,_that.state,_that.title,_that.checklist,_that.deliverable,_that.dueAt,_that.durationMinutes,_that.timeMode,_that.flexWindowEnd,_that.rigidity,_that.dependsOn,_that.factRefs,_that.factAckVersions,_that.linkedFacts,_that.missingSlots,_that.lockedFields,_that.pendingDiff,_that.sourceSpans,_that.sourceText,_that.contractBridgeId,_that.upstreamCancelled,_that.externalRefs,_that.extensions,_that.permissions,_that.version,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'creator_id')  String creatorId, @JsonKey(name: 'assignee_id')  String assigneeId, @JsonKey(name: 'pending_handoff_to')  String? pendingHandoffTo,  TaskState state,  String title,  List<String> checklist,  String? deliverable, @JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'duration_minutes')  int durationMinutes, @JsonKey(name: 'time_mode')  TimeMode timeMode, @JsonKey(name: 'flex_window_end')  DateTime? flexWindowEnd,  Rigidity rigidity, @JsonKey(name: 'depends_on')  List<String> dependsOn, @JsonKey(name: 'fact_refs')  List<String> factRefs, @JsonKey(name: 'fact_ack_versions')  Map<String, int> factAckVersions, @JsonKey(name: 'linked_facts')  List<LinkedFactSnapshot> linkedFacts, @JsonKey(name: 'missing_slots')  List<MissingSlot> missingSlots, @JsonKey(name: 'locked_fields')  List<String> lockedFields, @JsonKey(name: 'pending_diff')  List<SubstantiveDiff> pendingDiff, @JsonKey(name: 'source_spans')  List<SourceSpan> sourceSpans, @JsonKey(name: 'source_text')  String? sourceText, @JsonKey(name: 'contract_bridge_id')  String? contractBridgeId, @JsonKey(name: 'upstream_cancelled')  bool upstreamCancelled, @JsonKey(name: 'external_refs')  Map<String, String> externalRefs,  Map<String, Map<String, dynamic>> extensions,  TaskPermissions? permissions,  int version, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TaskCard():
return $default(_that.taskId,_that.scopeId,_that.creatorId,_that.assigneeId,_that.pendingHandoffTo,_that.state,_that.title,_that.checklist,_that.deliverable,_that.dueAt,_that.durationMinutes,_that.timeMode,_that.flexWindowEnd,_that.rigidity,_that.dependsOn,_that.factRefs,_that.factAckVersions,_that.linkedFacts,_that.missingSlots,_that.lockedFields,_that.pendingDiff,_that.sourceSpans,_that.sourceText,_that.contractBridgeId,_that.upstreamCancelled,_that.externalRefs,_that.extensions,_that.permissions,_that.version,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'creator_id')  String creatorId, @JsonKey(name: 'assignee_id')  String assigneeId, @JsonKey(name: 'pending_handoff_to')  String? pendingHandoffTo,  TaskState state,  String title,  List<String> checklist,  String? deliverable, @JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'duration_minutes')  int durationMinutes, @JsonKey(name: 'time_mode')  TimeMode timeMode, @JsonKey(name: 'flex_window_end')  DateTime? flexWindowEnd,  Rigidity rigidity, @JsonKey(name: 'depends_on')  List<String> dependsOn, @JsonKey(name: 'fact_refs')  List<String> factRefs, @JsonKey(name: 'fact_ack_versions')  Map<String, int> factAckVersions, @JsonKey(name: 'linked_facts')  List<LinkedFactSnapshot> linkedFacts, @JsonKey(name: 'missing_slots')  List<MissingSlot> missingSlots, @JsonKey(name: 'locked_fields')  List<String> lockedFields, @JsonKey(name: 'pending_diff')  List<SubstantiveDiff> pendingDiff, @JsonKey(name: 'source_spans')  List<SourceSpan> sourceSpans, @JsonKey(name: 'source_text')  String? sourceText, @JsonKey(name: 'contract_bridge_id')  String? contractBridgeId, @JsonKey(name: 'upstream_cancelled')  bool upstreamCancelled, @JsonKey(name: 'external_refs')  Map<String, String> externalRefs,  Map<String, Map<String, dynamic>> extensions,  TaskPermissions? permissions,  int version, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskCard() when $default != null:
return $default(_that.taskId,_that.scopeId,_that.creatorId,_that.assigneeId,_that.pendingHandoffTo,_that.state,_that.title,_that.checklist,_that.deliverable,_that.dueAt,_that.durationMinutes,_that.timeMode,_that.flexWindowEnd,_that.rigidity,_that.dependsOn,_that.factRefs,_that.factAckVersions,_that.linkedFacts,_that.missingSlots,_that.lockedFields,_that.pendingDiff,_that.sourceSpans,_that.sourceText,_that.contractBridgeId,_that.upstreamCancelled,_that.externalRefs,_that.extensions,_that.permissions,_that.version,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskCard implements TaskCard {
  const _TaskCard({@JsonKey(name: 'task_id') required this.taskId, @JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'creator_id') required this.creatorId, @JsonKey(name: 'assignee_id') required this.assigneeId, @JsonKey(name: 'pending_handoff_to') this.pendingHandoffTo, required this.state, required this.title,  List<String> checklist = const <String>[], this.deliverable, @JsonKey(name: 'due_at') this.dueAt, @JsonKey(name: 'duration_minutes') this.durationMinutes = 60, @JsonKey(name: 'time_mode') this.timeMode = TimeMode.tbd, @JsonKey(name: 'flex_window_end') this.flexWindowEnd, this.rigidity = Rigidity.negotiable, @JsonKey(name: 'depends_on')  List<String> dependsOn = const <String>[], @JsonKey(name: 'fact_refs')  List<String> factRefs = const <String>[], @JsonKey(name: 'fact_ack_versions')  Map<String, int> factAckVersions = const <String, int>{}, @JsonKey(name: 'linked_facts')  List<LinkedFactSnapshot> linkedFacts = const <LinkedFactSnapshot>[], @JsonKey(name: 'missing_slots')  List<MissingSlot> missingSlots = const <MissingSlot>[], @JsonKey(name: 'locked_fields')  List<String> lockedFields = const <String>[], @JsonKey(name: 'pending_diff')  List<SubstantiveDiff> pendingDiff = const <SubstantiveDiff>[], @JsonKey(name: 'source_spans')  List<SourceSpan> sourceSpans = const <SourceSpan>[], @JsonKey(name: 'source_text') this.sourceText, @JsonKey(name: 'contract_bridge_id') this.contractBridgeId, @JsonKey(name: 'upstream_cancelled') this.upstreamCancelled = false, @JsonKey(name: 'external_refs')  Map<String, String> externalRefs = const <String, String>{},  Map<String, Map<String, dynamic>> extensions = const <String, Map<String, dynamic>>{}, this.permissions, this.version = 1, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _checklist = checklist,_dependsOn = dependsOn,_factRefs = factRefs,_factAckVersions = factAckVersions,_linkedFacts = linkedFacts,_missingSlots = missingSlots,_lockedFields = lockedFields,_pendingDiff = pendingDiff,_sourceSpans = sourceSpans,_externalRefs = externalRefs,_extensions = extensions;
  factory _TaskCard.fromJson(Map<String, dynamic> json) => _$TaskCardFromJson(json);

@override@JsonKey(name: 'task_id') final  String taskId;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'creator_id') final  String creatorId;
@override@JsonKey(name: 'assignee_id') final  String assigneeId;
@override@JsonKey(name: 'pending_handoff_to') final  String? pendingHandoffTo;
@override final  TaskState state;
@override final  String title;
 final  List<String> _checklist;
@override@JsonKey() List<String> get checklist {
  if (_checklist is EqualUnmodifiableListView) return _checklist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checklist);
}

@override final  String? deliverable;
@override@JsonKey(name: 'due_at') final  DateTime? dueAt;
@override@JsonKey(name: 'duration_minutes') final  int durationMinutes;
@override@JsonKey(name: 'time_mode') final  TimeMode timeMode;
@override@JsonKey(name: 'flex_window_end') final  DateTime? flexWindowEnd;
@override@JsonKey() final  Rigidity rigidity;
 final  List<String> _dependsOn;
@override@JsonKey(name: 'depends_on') List<String> get dependsOn {
  if (_dependsOn is EqualUnmodifiableListView) return _dependsOn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dependsOn);
}

 final  List<String> _factRefs;
@override@JsonKey(name: 'fact_refs') List<String> get factRefs {
  if (_factRefs is EqualUnmodifiableListView) return _factRefs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_factRefs);
}

 final  Map<String, int> _factAckVersions;
@override@JsonKey(name: 'fact_ack_versions') Map<String, int> get factAckVersions {
  if (_factAckVersions is EqualUnmodifiableMapView) return _factAckVersions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_factAckVersions);
}

 final  List<LinkedFactSnapshot> _linkedFacts;
@override@JsonKey(name: 'linked_facts') List<LinkedFactSnapshot> get linkedFacts {
  if (_linkedFacts is EqualUnmodifiableListView) return _linkedFacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_linkedFacts);
}

 final  List<MissingSlot> _missingSlots;
@override@JsonKey(name: 'missing_slots') List<MissingSlot> get missingSlots {
  if (_missingSlots is EqualUnmodifiableListView) return _missingSlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingSlots);
}

 final  List<String> _lockedFields;
@override@JsonKey(name: 'locked_fields') List<String> get lockedFields {
  if (_lockedFields is EqualUnmodifiableListView) return _lockedFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lockedFields);
}

 final  List<SubstantiveDiff> _pendingDiff;
@override@JsonKey(name: 'pending_diff') List<SubstantiveDiff> get pendingDiff {
  if (_pendingDiff is EqualUnmodifiableListView) return _pendingDiff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingDiff);
}

 final  List<SourceSpan> _sourceSpans;
@override@JsonKey(name: 'source_spans') List<SourceSpan> get sourceSpans {
  if (_sourceSpans is EqualUnmodifiableListView) return _sourceSpans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sourceSpans);
}

@override@JsonKey(name: 'source_text') final  String? sourceText;
@override@JsonKey(name: 'contract_bridge_id') final  String? contractBridgeId;
@override@JsonKey(name: 'upstream_cancelled') final  bool upstreamCancelled;
 final  Map<String, String> _externalRefs;
@override@JsonKey(name: 'external_refs') Map<String, String> get externalRefs {
  if (_externalRefs is EqualUnmodifiableMapView) return _externalRefs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_externalRefs);
}

 final  Map<String, Map<String, dynamic>> _extensions;
@override@JsonKey() Map<String, Map<String, dynamic>> get extensions {
  if (_extensions is EqualUnmodifiableMapView) return _extensions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_extensions);
}

@override final  TaskPermissions? permissions;
@override@JsonKey() final  int version;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of TaskCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCardCopyWith<_TaskCard> get copyWith => __$TaskCardCopyWithImpl<_TaskCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskCardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskCard&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.pendingHandoffTo, pendingHandoffTo) || other.pendingHandoffTo == pendingHandoffTo)&&(identical(other.state, state) || other.state == state)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.checklist, _checklist)&&(identical(other.deliverable, deliverable) || other.deliverable == deliverable)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.timeMode, timeMode) || other.timeMode == timeMode)&&(identical(other.flexWindowEnd, flexWindowEnd) || other.flexWindowEnd == flexWindowEnd)&&(identical(other.rigidity, rigidity) || other.rigidity == rigidity)&&const DeepCollectionEquality().equals(other.dependsOn, _dependsOn)&&const DeepCollectionEquality().equals(other.factRefs, _factRefs)&&const DeepCollectionEquality().equals(other.factAckVersions, _factAckVersions)&&const DeepCollectionEquality().equals(other.linkedFacts, _linkedFacts)&&const DeepCollectionEquality().equals(other.missingSlots, _missingSlots)&&const DeepCollectionEquality().equals(other.lockedFields, _lockedFields)&&const DeepCollectionEquality().equals(other.pendingDiff, _pendingDiff)&&const DeepCollectionEquality().equals(other.sourceSpans, _sourceSpans)&&(identical(other.sourceText, sourceText) || other.sourceText == sourceText)&&(identical(other.contractBridgeId, contractBridgeId) || other.contractBridgeId == contractBridgeId)&&(identical(other.upstreamCancelled, upstreamCancelled) || other.upstreamCancelled == upstreamCancelled)&&const DeepCollectionEquality().equals(other.externalRefs, _externalRefs)&&const DeepCollectionEquality().equals(other.extensions, _extensions)&&(identical(other.permissions, permissions) || other.permissions == permissions)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,taskId,scopeId,creatorId,assigneeId,pendingHandoffTo,state,title,const DeepCollectionEquality().hash(_checklist),deliverable,dueAt,durationMinutes,timeMode,flexWindowEnd,rigidity,const DeepCollectionEquality().hash(_dependsOn),const DeepCollectionEquality().hash(_factRefs),const DeepCollectionEquality().hash(_factAckVersions),const DeepCollectionEquality().hash(_linkedFacts),const DeepCollectionEquality().hash(_missingSlots),const DeepCollectionEquality().hash(_lockedFields),const DeepCollectionEquality().hash(_pendingDiff),const DeepCollectionEquality().hash(_sourceSpans),sourceText,contractBridgeId,upstreamCancelled,const DeepCollectionEquality().hash(_externalRefs),const DeepCollectionEquality().hash(_extensions),permissions,version,createdAt,updatedAt]);
}

@override
String toString() {
    return 'TaskCard(taskId: $taskId, scopeId: $scopeId, creatorId: $creatorId, assigneeId: $assigneeId, pendingHandoffTo: $pendingHandoffTo, state: $state, title: $title, checklist: $checklist, deliverable: $deliverable, dueAt: $dueAt, durationMinutes: $durationMinutes, timeMode: $timeMode, flexWindowEnd: $flexWindowEnd, rigidity: $rigidity, dependsOn: $dependsOn, factRefs: $factRefs, factAckVersions: $factAckVersions, linkedFacts: $linkedFacts, missingSlots: $missingSlots, lockedFields: $lockedFields, pendingDiff: $pendingDiff, sourceSpans: $sourceSpans, sourceText: $sourceText, contractBridgeId: $contractBridgeId, upstreamCancelled: $upstreamCancelled, externalRefs: $externalRefs, extensions: $extensions, permissions: $permissions, version: $version, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskCardCopyWith<$Res> implements $TaskCardCopyWith<$Res> {
  factory _$TaskCardCopyWith(_TaskCard value, $Res Function(_TaskCard) _then) = __$TaskCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'creator_id') String creatorId,@JsonKey(name: 'assignee_id') String assigneeId,@JsonKey(name: 'pending_handoff_to') String? pendingHandoffTo, TaskState state, String title, List<String> checklist, String? deliverable,@JsonKey(name: 'due_at') DateTime? dueAt,@JsonKey(name: 'duration_minutes') int durationMinutes,@JsonKey(name: 'time_mode') TimeMode timeMode,@JsonKey(name: 'flex_window_end') DateTime? flexWindowEnd, Rigidity rigidity,@JsonKey(name: 'depends_on') List<String> dependsOn,@JsonKey(name: 'fact_refs') List<String> factRefs,@JsonKey(name: 'fact_ack_versions') Map<String, int> factAckVersions,@JsonKey(name: 'linked_facts') List<LinkedFactSnapshot> linkedFacts,@JsonKey(name: 'missing_slots') List<MissingSlot> missingSlots,@JsonKey(name: 'locked_fields') List<String> lockedFields,@JsonKey(name: 'pending_diff') List<SubstantiveDiff> pendingDiff,@JsonKey(name: 'source_spans') List<SourceSpan> sourceSpans,@JsonKey(name: 'source_text') String? sourceText,@JsonKey(name: 'contract_bridge_id') String? contractBridgeId,@JsonKey(name: 'upstream_cancelled') bool upstreamCancelled,@JsonKey(name: 'external_refs') Map<String, String> externalRefs, Map<String, Map<String, dynamic>> extensions, TaskPermissions? permissions, int version,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});


@override $TaskPermissionsCopyWith<$Res>? get permissions;

}
/// @nodoc
class __$TaskCardCopyWithImpl<$Res>
    implements _$TaskCardCopyWith<$Res> {
  __$TaskCardCopyWithImpl(this._self, this._then);

  final _TaskCard _self;
  final $Res Function(_TaskCard) _then;

/// Create a copy of TaskCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? scopeId = null,Object? creatorId = null,Object? assigneeId = null,Object? pendingHandoffTo = freezed,Object? state = null,Object? title = null,Object? checklist = null,Object? deliverable = freezed,Object? dueAt = freezed,Object? durationMinutes = null,Object? timeMode = null,Object? flexWindowEnd = freezed,Object? rigidity = null,Object? dependsOn = null,Object? factRefs = null,Object? factAckVersions = null,Object? linkedFacts = null,Object? missingSlots = null,Object? lockedFields = null,Object? pendingDiff = null,Object? sourceSpans = null,Object? sourceText = freezed,Object? contractBridgeId = freezed,Object? upstreamCancelled = null,Object? externalRefs = null,Object? extensions = null,Object? permissions = freezed,Object? version = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_TaskCard(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,pendingHandoffTo: freezed == pendingHandoffTo ? _self.pendingHandoffTo : pendingHandoffTo // ignore: cast_nullable_to_non_nullable
as String?,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as TaskState,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,checklist: null == checklist ? _self._checklist : checklist // ignore: cast_nullable_to_non_nullable
as List<String>,deliverable: freezed == deliverable ? _self.deliverable : deliverable // ignore: cast_nullable_to_non_nullable
as String?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,timeMode: null == timeMode ? _self.timeMode : timeMode // ignore: cast_nullable_to_non_nullable
as TimeMode,flexWindowEnd: freezed == flexWindowEnd ? _self.flexWindowEnd : flexWindowEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,rigidity: null == rigidity ? _self.rigidity : rigidity // ignore: cast_nullable_to_non_nullable
as Rigidity,dependsOn: null == dependsOn ? _self._dependsOn : dependsOn // ignore: cast_nullable_to_non_nullable
as List<String>,factRefs: null == factRefs ? _self._factRefs : factRefs // ignore: cast_nullable_to_non_nullable
as List<String>,factAckVersions: null == factAckVersions ? _self._factAckVersions : factAckVersions // ignore: cast_nullable_to_non_nullable
as Map<String, int>,linkedFacts: null == linkedFacts ? _self._linkedFacts : linkedFacts // ignore: cast_nullable_to_non_nullable
as List<LinkedFactSnapshot>,missingSlots: null == missingSlots ? _self._missingSlots : missingSlots // ignore: cast_nullable_to_non_nullable
as List<MissingSlot>,lockedFields: null == lockedFields ? _self._lockedFields : lockedFields // ignore: cast_nullable_to_non_nullable
as List<String>,pendingDiff: null == pendingDiff ? _self._pendingDiff : pendingDiff // ignore: cast_nullable_to_non_nullable
as List<SubstantiveDiff>,sourceSpans: null == sourceSpans ? _self._sourceSpans : sourceSpans // ignore: cast_nullable_to_non_nullable
as List<SourceSpan>,sourceText: freezed == sourceText ? _self.sourceText : sourceText // ignore: cast_nullable_to_non_nullable
as String?,contractBridgeId: freezed == contractBridgeId ? _self.contractBridgeId : contractBridgeId // ignore: cast_nullable_to_non_nullable
as String?,upstreamCancelled: null == upstreamCancelled ? _self.upstreamCancelled : upstreamCancelled // ignore: cast_nullable_to_non_nullable
as bool,externalRefs: null == externalRefs ? _self._externalRefs : externalRefs // ignore: cast_nullable_to_non_nullable
as Map<String, String>,extensions: null == extensions ? _self._extensions : extensions // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as TaskPermissions?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of TaskCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskPermissionsCopyWith<$Res>? get permissions {
    if (_self.permissions == null) {
    return null;
  }

  return $TaskPermissionsCopyWith<$Res>(_self.permissions!, (value) {
    return _then(_self.copyWith(permissions: value));
  });
}
}


/// @nodoc
mixin _$TaskAttachmentItem {

@JsonKey(name: 'attachment_id') String get attachmentId;@JsonKey(name: 'task_id') String get taskId;@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'uploader_id') String get uploaderId;@JsonKey(name: 'resource_owner_type') String get resourceOwnerType;@JsonKey(name: 'resource_owner_id') String get resourceOwnerId; String get filename;@JsonKey(name: 'content_type') String get contentType;@JsonKey(name: 'size_bytes') int get sizeBytes; String get sha256;@JsonKey(name: 'storage_backend') String get storageBackend;@JsonKey(name: 'download_url') String get downloadUrl;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of TaskAttachmentItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskAttachmentItemCopyWith<TaskAttachmentItem> get copyWith => _$TaskAttachmentItemCopyWithImpl<TaskAttachmentItem>(this as TaskAttachmentItem, _$identity);

  /// Serializes this TaskAttachmentItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskAttachmentItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskAttachmentItem&&(identical(other.attachmentId, _this.attachmentId) || other.attachmentId == _this.attachmentId)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.uploaderId, _this.uploaderId) || other.uploaderId == _this.uploaderId)&&(identical(other.resourceOwnerType, _this.resourceOwnerType) || other.resourceOwnerType == _this.resourceOwnerType)&&(identical(other.resourceOwnerId, _this.resourceOwnerId) || other.resourceOwnerId == _this.resourceOwnerId)&&(identical(other.filename, _this.filename) || other.filename == _this.filename)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.sha256, _this.sha256) || other.sha256 == _this.sha256)&&(identical(other.storageBackend, _this.storageBackend) || other.storageBackend == _this.storageBackend)&&(identical(other.downloadUrl, _this.downloadUrl) || other.downloadUrl == _this.downloadUrl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskAttachmentItem;
  return Object.hash(runtimeType,_this.attachmentId,_this.taskId,_this.scopeId,_this.uploaderId,_this.resourceOwnerType,_this.resourceOwnerId,_this.filename,_this.contentType,_this.sizeBytes,_this.sha256,_this.storageBackend,_this.downloadUrl,_this.createdAt);
}

@override
String toString() {
  final _this = this as TaskAttachmentItem;
  return 'TaskAttachmentItem(attachmentId: ${_this.attachmentId}, taskId: ${_this.taskId}, scopeId: ${_this.scopeId}, uploaderId: ${_this.uploaderId}, resourceOwnerType: ${_this.resourceOwnerType}, resourceOwnerId: ${_this.resourceOwnerId}, filename: ${_this.filename}, contentType: ${_this.contentType}, sizeBytes: ${_this.sizeBytes}, sha256: ${_this.sha256}, storageBackend: ${_this.storageBackend}, downloadUrl: ${_this.downloadUrl}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $TaskAttachmentItemCopyWith<$Res>  {
  factory $TaskAttachmentItemCopyWith(TaskAttachmentItem value, $Res Function(TaskAttachmentItem) _then) = _$TaskAttachmentItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'attachment_id') String attachmentId,@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'uploader_id') String uploaderId,@JsonKey(name: 'resource_owner_type') String resourceOwnerType,@JsonKey(name: 'resource_owner_id') String resourceOwnerId, String filename,@JsonKey(name: 'content_type') String contentType,@JsonKey(name: 'size_bytes') int sizeBytes, String sha256,@JsonKey(name: 'storage_backend') String storageBackend,@JsonKey(name: 'download_url') String downloadUrl,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$TaskAttachmentItemCopyWithImpl<$Res>
    implements $TaskAttachmentItemCopyWith<$Res> {
  _$TaskAttachmentItemCopyWithImpl(this._self, this._then);

  final TaskAttachmentItem _self;
  final $Res Function(TaskAttachmentItem) _then;

/// Create a copy of TaskAttachmentItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attachmentId = null,Object? taskId = null,Object? scopeId = null,Object? uploaderId = null,Object? resourceOwnerType = null,Object? resourceOwnerId = null,Object? filename = null,Object? contentType = null,Object? sizeBytes = null,Object? sha256 = null,Object? storageBackend = null,Object? downloadUrl = null,Object? createdAt = freezed,}) {
  return _then(TaskAttachmentItem(
attachmentId: null == attachmentId ? _self.attachmentId : attachmentId // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,uploaderId: null == uploaderId ? _self.uploaderId : uploaderId // ignore: cast_nullable_to_non_nullable
as String,resourceOwnerType: null == resourceOwnerType ? _self.resourceOwnerType : resourceOwnerType // ignore: cast_nullable_to_non_nullable
as String,resourceOwnerId: null == resourceOwnerId ? _self.resourceOwnerId : resourceOwnerId // ignore: cast_nullable_to_non_nullable
as String,filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,storageBackend: null == storageBackend ? _self.storageBackend : storageBackend // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskAttachmentItem].
extension TaskAttachmentItemPatterns on TaskAttachmentItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskAttachmentItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskAttachmentItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskAttachmentItem value)  $default,){
final _that = this;
switch (_that) {
case _TaskAttachmentItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskAttachmentItem value)?  $default,){
final _that = this;
switch (_that) {
case _TaskAttachmentItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'attachment_id')  String attachmentId, @JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'uploader_id')  String uploaderId, @JsonKey(name: 'resource_owner_type')  String resourceOwnerType, @JsonKey(name: 'resource_owner_id')  String resourceOwnerId,  String filename, @JsonKey(name: 'content_type')  String contentType, @JsonKey(name: 'size_bytes')  int sizeBytes,  String sha256, @JsonKey(name: 'storage_backend')  String storageBackend, @JsonKey(name: 'download_url')  String downloadUrl, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskAttachmentItem() when $default != null:
return $default(_that.attachmentId,_that.taskId,_that.scopeId,_that.uploaderId,_that.resourceOwnerType,_that.resourceOwnerId,_that.filename,_that.contentType,_that.sizeBytes,_that.sha256,_that.storageBackend,_that.downloadUrl,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'attachment_id')  String attachmentId, @JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'uploader_id')  String uploaderId, @JsonKey(name: 'resource_owner_type')  String resourceOwnerType, @JsonKey(name: 'resource_owner_id')  String resourceOwnerId,  String filename, @JsonKey(name: 'content_type')  String contentType, @JsonKey(name: 'size_bytes')  int sizeBytes,  String sha256, @JsonKey(name: 'storage_backend')  String storageBackend, @JsonKey(name: 'download_url')  String downloadUrl, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _TaskAttachmentItem():
return $default(_that.attachmentId,_that.taskId,_that.scopeId,_that.uploaderId,_that.resourceOwnerType,_that.resourceOwnerId,_that.filename,_that.contentType,_that.sizeBytes,_that.sha256,_that.storageBackend,_that.downloadUrl,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'attachment_id')  String attachmentId, @JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'uploader_id')  String uploaderId, @JsonKey(name: 'resource_owner_type')  String resourceOwnerType, @JsonKey(name: 'resource_owner_id')  String resourceOwnerId,  String filename, @JsonKey(name: 'content_type')  String contentType, @JsonKey(name: 'size_bytes')  int sizeBytes,  String sha256, @JsonKey(name: 'storage_backend')  String storageBackend, @JsonKey(name: 'download_url')  String downloadUrl, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskAttachmentItem() when $default != null:
return $default(_that.attachmentId,_that.taskId,_that.scopeId,_that.uploaderId,_that.resourceOwnerType,_that.resourceOwnerId,_that.filename,_that.contentType,_that.sizeBytes,_that.sha256,_that.storageBackend,_that.downloadUrl,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskAttachmentItem implements TaskAttachmentItem {
  const _TaskAttachmentItem({@JsonKey(name: 'attachment_id') required this.attachmentId, @JsonKey(name: 'task_id') required this.taskId, @JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'uploader_id') required this.uploaderId, @JsonKey(name: 'resource_owner_type') this.resourceOwnerType = 'user', @JsonKey(name: 'resource_owner_id') this.resourceOwnerId = '', required this.filename, @JsonKey(name: 'content_type') required this.contentType, @JsonKey(name: 'size_bytes') required this.sizeBytes, required this.sha256, @JsonKey(name: 'storage_backend') this.storageBackend = 'local', @JsonKey(name: 'download_url') required this.downloadUrl, @JsonKey(name: 'created_at') this.createdAt});
  factory _TaskAttachmentItem.fromJson(Map<String, dynamic> json) => _$TaskAttachmentItemFromJson(json);

@override@JsonKey(name: 'attachment_id') final  String attachmentId;
@override@JsonKey(name: 'task_id') final  String taskId;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'uploader_id') final  String uploaderId;
@override@JsonKey(name: 'resource_owner_type') final  String resourceOwnerType;
@override@JsonKey(name: 'resource_owner_id') final  String resourceOwnerId;
@override final  String filename;
@override@JsonKey(name: 'content_type') final  String contentType;
@override@JsonKey(name: 'size_bytes') final  int sizeBytes;
@override final  String sha256;
@override@JsonKey(name: 'storage_backend') final  String storageBackend;
@override@JsonKey(name: 'download_url') final  String downloadUrl;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of TaskAttachmentItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskAttachmentItemCopyWith<_TaskAttachmentItem> get copyWith => __$TaskAttachmentItemCopyWithImpl<_TaskAttachmentItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskAttachmentItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskAttachmentItem&&(identical(other.attachmentId, attachmentId) || other.attachmentId == attachmentId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.uploaderId, uploaderId) || other.uploaderId == uploaderId)&&(identical(other.resourceOwnerType, resourceOwnerType) || other.resourceOwnerType == resourceOwnerType)&&(identical(other.resourceOwnerId, resourceOwnerId) || other.resourceOwnerId == resourceOwnerId)&&(identical(other.filename, filename) || other.filename == filename)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&(identical(other.storageBackend, storageBackend) || other.storageBackend == storageBackend)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,attachmentId,taskId,scopeId,uploaderId,resourceOwnerType,resourceOwnerId,filename,contentType,sizeBytes,sha256,storageBackend,downloadUrl,createdAt);
}

@override
String toString() {
    return 'TaskAttachmentItem(attachmentId: $attachmentId, taskId: $taskId, scopeId: $scopeId, uploaderId: $uploaderId, resourceOwnerType: $resourceOwnerType, resourceOwnerId: $resourceOwnerId, filename: $filename, contentType: $contentType, sizeBytes: $sizeBytes, sha256: $sha256, storageBackend: $storageBackend, downloadUrl: $downloadUrl, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TaskAttachmentItemCopyWith<$Res> implements $TaskAttachmentItemCopyWith<$Res> {
  factory _$TaskAttachmentItemCopyWith(_TaskAttachmentItem value, $Res Function(_TaskAttachmentItem) _then) = __$TaskAttachmentItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'attachment_id') String attachmentId,@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'uploader_id') String uploaderId,@JsonKey(name: 'resource_owner_type') String resourceOwnerType,@JsonKey(name: 'resource_owner_id') String resourceOwnerId, String filename,@JsonKey(name: 'content_type') String contentType,@JsonKey(name: 'size_bytes') int sizeBytes, String sha256,@JsonKey(name: 'storage_backend') String storageBackend,@JsonKey(name: 'download_url') String downloadUrl,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$TaskAttachmentItemCopyWithImpl<$Res>
    implements _$TaskAttachmentItemCopyWith<$Res> {
  __$TaskAttachmentItemCopyWithImpl(this._self, this._then);

  final _TaskAttachmentItem _self;
  final $Res Function(_TaskAttachmentItem) _then;

/// Create a copy of TaskAttachmentItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attachmentId = null,Object? taskId = null,Object? scopeId = null,Object? uploaderId = null,Object? resourceOwnerType = null,Object? resourceOwnerId = null,Object? filename = null,Object? contentType = null,Object? sizeBytes = null,Object? sha256 = null,Object? storageBackend = null,Object? downloadUrl = null,Object? createdAt = freezed,}) {
  return _then(_TaskAttachmentItem(
attachmentId: null == attachmentId ? _self.attachmentId : attachmentId // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,uploaderId: null == uploaderId ? _self.uploaderId : uploaderId // ignore: cast_nullable_to_non_nullable
as String,resourceOwnerType: null == resourceOwnerType ? _self.resourceOwnerType : resourceOwnerType // ignore: cast_nullable_to_non_nullable
as String,resourceOwnerId: null == resourceOwnerId ? _self.resourceOwnerId : resourceOwnerId // ignore: cast_nullable_to_non_nullable
as String,filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,storageBackend: null == storageBackend ? _self.storageBackend : storageBackend // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$TaskAuditItem {

@JsonKey(name: 'audit_id') String get auditId;@JsonKey(name: 'task_id') String? get taskId;@JsonKey(name: 'actor_id') String? get actorId; String get action; Map<String, dynamic> get diff;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of TaskAuditItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskAuditItemCopyWith<TaskAuditItem> get copyWith => _$TaskAuditItemCopyWithImpl<TaskAuditItem>(this as TaskAuditItem, _$identity);

  /// Serializes this TaskAuditItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskAuditItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskAuditItem&&(identical(other.auditId, _this.auditId) || other.auditId == _this.auditId)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.actorId, _this.actorId) || other.actorId == _this.actorId)&&(identical(other.action, _this.action) || other.action == _this.action)&&const DeepCollectionEquality().equals(other.diff, _this.diff)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskAuditItem;
  return Object.hash(runtimeType,_this.auditId,_this.taskId,_this.actorId,_this.action,const DeepCollectionEquality().hash(_this.diff),_this.createdAt);
}

@override
String toString() {
  final _this = this as TaskAuditItem;
  return 'TaskAuditItem(auditId: ${_this.auditId}, taskId: ${_this.taskId}, actorId: ${_this.actorId}, action: ${_this.action}, diff: ${_this.diff}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $TaskAuditItemCopyWith<$Res>  {
  factory $TaskAuditItemCopyWith(TaskAuditItem value, $Res Function(TaskAuditItem) _then) = _$TaskAuditItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'audit_id') String auditId,@JsonKey(name: 'task_id') String? taskId,@JsonKey(name: 'actor_id') String? actorId, String action, Map<String, dynamic> diff,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$TaskAuditItemCopyWithImpl<$Res>
    implements $TaskAuditItemCopyWith<$Res> {
  _$TaskAuditItemCopyWithImpl(this._self, this._then);

  final TaskAuditItem _self;
  final $Res Function(TaskAuditItem) _then;

/// Create a copy of TaskAuditItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? auditId = null,Object? taskId = freezed,Object? actorId = freezed,Object? action = null,Object? diff = null,Object? createdAt = null,}) {
  return _then(TaskAuditItem(
auditId: null == auditId ? _self.auditId : auditId // ignore: cast_nullable_to_non_nullable
as String,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,diff: null == diff ? _self.diff : diff // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskAuditItem].
extension TaskAuditItemPatterns on TaskAuditItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskAuditItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskAuditItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskAuditItem value)  $default,){
final _that = this;
switch (_that) {
case _TaskAuditItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskAuditItem value)?  $default,){
final _that = this;
switch (_that) {
case _TaskAuditItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'audit_id')  String auditId, @JsonKey(name: 'task_id')  String? taskId, @JsonKey(name: 'actor_id')  String? actorId,  String action,  Map<String, dynamic> diff, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskAuditItem() when $default != null:
return $default(_that.auditId,_that.taskId,_that.actorId,_that.action,_that.diff,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'audit_id')  String auditId, @JsonKey(name: 'task_id')  String? taskId, @JsonKey(name: 'actor_id')  String? actorId,  String action,  Map<String, dynamic> diff, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TaskAuditItem():
return $default(_that.auditId,_that.taskId,_that.actorId,_that.action,_that.diff,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'audit_id')  String auditId, @JsonKey(name: 'task_id')  String? taskId, @JsonKey(name: 'actor_id')  String? actorId,  String action,  Map<String, dynamic> diff, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskAuditItem() when $default != null:
return $default(_that.auditId,_that.taskId,_that.actorId,_that.action,_that.diff,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskAuditItem implements TaskAuditItem {
  const _TaskAuditItem({@JsonKey(name: 'audit_id') required this.auditId, @JsonKey(name: 'task_id') this.taskId, @JsonKey(name: 'actor_id') this.actorId, required this.action,  Map<String, dynamic> diff = const <String, dynamic>{}, @JsonKey(name: 'created_at') required this.createdAt}): _diff = diff;
  factory _TaskAuditItem.fromJson(Map<String, dynamic> json) => _$TaskAuditItemFromJson(json);

@override@JsonKey(name: 'audit_id') final  String auditId;
@override@JsonKey(name: 'task_id') final  String? taskId;
@override@JsonKey(name: 'actor_id') final  String? actorId;
@override final  String action;
 final  Map<String, dynamic> _diff;
@override@JsonKey() Map<String, dynamic> get diff {
  if (_diff is EqualUnmodifiableMapView) return _diff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_diff);
}

@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of TaskAuditItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskAuditItemCopyWith<_TaskAuditItem> get copyWith => __$TaskAuditItemCopyWithImpl<_TaskAuditItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskAuditItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskAuditItem&&(identical(other.auditId, auditId) || other.auditId == auditId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.action, action) || other.action == action)&&const DeepCollectionEquality().equals(other.diff, _diff)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,auditId,taskId,actorId,action,const DeepCollectionEquality().hash(_diff),createdAt);
}

@override
String toString() {
    return 'TaskAuditItem(auditId: $auditId, taskId: $taskId, actorId: $actorId, action: $action, diff: $diff, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TaskAuditItemCopyWith<$Res> implements $TaskAuditItemCopyWith<$Res> {
  factory _$TaskAuditItemCopyWith(_TaskAuditItem value, $Res Function(_TaskAuditItem) _then) = __$TaskAuditItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'audit_id') String auditId,@JsonKey(name: 'task_id') String? taskId,@JsonKey(name: 'actor_id') String? actorId, String action, Map<String, dynamic> diff,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$TaskAuditItemCopyWithImpl<$Res>
    implements _$TaskAuditItemCopyWith<$Res> {
  __$TaskAuditItemCopyWithImpl(this._self, this._then);

  final _TaskAuditItem _self;
  final $Res Function(_TaskAuditItem) _then;

/// Create a copy of TaskAuditItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? auditId = null,Object? taskId = freezed,Object? actorId = freezed,Object? action = null,Object? diff = null,Object? createdAt = null,}) {
  return _then(_TaskAuditItem(
auditId: null == auditId ? _self.auditId : auditId // ignore: cast_nullable_to_non_nullable
as String,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,diff: null == diff ? _self._diff : diff // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$RadarBlock {

@JsonKey(name: 'start_at') DateTime get startAt;@JsonKey(name: 'end_at') DateTime get endAt; Rigidity get rigidity;
/// Create a copy of RadarBlock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RadarBlockCopyWith<RadarBlock> get copyWith => _$RadarBlockCopyWithImpl<RadarBlock>(this as RadarBlock, _$identity);

  /// Serializes this RadarBlock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RadarBlock;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RadarBlock&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt)&&(identical(other.rigidity, _this.rigidity) || other.rigidity == _this.rigidity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RadarBlock;
  return Object.hash(runtimeType,_this.startAt,_this.endAt,_this.rigidity);
}

@override
String toString() {
  final _this = this as RadarBlock;
  return 'RadarBlock(startAt: ${_this.startAt}, endAt: ${_this.endAt}, rigidity: ${_this.rigidity})';
}


}

/// @nodoc
abstract mixin class $RadarBlockCopyWith<$Res>  {
  factory $RadarBlockCopyWith(RadarBlock value, $Res Function(RadarBlock) _then) = _$RadarBlockCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'start_at') DateTime startAt,@JsonKey(name: 'end_at') DateTime endAt, Rigidity rigidity
});




}
/// @nodoc
class _$RadarBlockCopyWithImpl<$Res>
    implements $RadarBlockCopyWith<$Res> {
  _$RadarBlockCopyWithImpl(this._self, this._then);

  final RadarBlock _self;
  final $Res Function(RadarBlock) _then;

/// Create a copy of RadarBlock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startAt = null,Object? endAt = null,Object? rigidity = null,}) {
  return _then(RadarBlock(
startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime,rigidity: null == rigidity ? _self.rigidity : rigidity // ignore: cast_nullable_to_non_nullable
as Rigidity,
  ));
}

}


/// Adds pattern-matching-related methods to [RadarBlock].
extension RadarBlockPatterns on RadarBlock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RadarBlock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RadarBlock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RadarBlock value)  $default,){
final _that = this;
switch (_that) {
case _RadarBlock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RadarBlock value)?  $default,){
final _that = this;
switch (_that) {
case _RadarBlock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'start_at')  DateTime startAt, @JsonKey(name: 'end_at')  DateTime endAt,  Rigidity rigidity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RadarBlock() when $default != null:
return $default(_that.startAt,_that.endAt,_that.rigidity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'start_at')  DateTime startAt, @JsonKey(name: 'end_at')  DateTime endAt,  Rigidity rigidity)  $default,) {final _that = this;
switch (_that) {
case _RadarBlock():
return $default(_that.startAt,_that.endAt,_that.rigidity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'start_at')  DateTime startAt, @JsonKey(name: 'end_at')  DateTime endAt,  Rigidity rigidity)?  $default,) {final _that = this;
switch (_that) {
case _RadarBlock() when $default != null:
return $default(_that.startAt,_that.endAt,_that.rigidity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RadarBlock implements RadarBlock {
  const _RadarBlock({@JsonKey(name: 'start_at') required this.startAt, @JsonKey(name: 'end_at') required this.endAt, required this.rigidity});
  factory _RadarBlock.fromJson(Map<String, dynamic> json) => _$RadarBlockFromJson(json);

@override@JsonKey(name: 'start_at') final  DateTime startAt;
@override@JsonKey(name: 'end_at') final  DateTime endAt;
@override final  Rigidity rigidity;

/// Create a copy of RadarBlock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RadarBlockCopyWith<_RadarBlock> get copyWith => __$RadarBlockCopyWithImpl<_RadarBlock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RadarBlockToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RadarBlock&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.rigidity, rigidity) || other.rigidity == rigidity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startAt,endAt,rigidity);
}

@override
String toString() {
    return 'RadarBlock(startAt: $startAt, endAt: $endAt, rigidity: $rigidity)';
}


}

/// @nodoc
abstract mixin class _$RadarBlockCopyWith<$Res> implements $RadarBlockCopyWith<$Res> {
  factory _$RadarBlockCopyWith(_RadarBlock value, $Res Function(_RadarBlock) _then) = __$RadarBlockCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'start_at') DateTime startAt,@JsonKey(name: 'end_at') DateTime endAt, Rigidity rigidity
});




}
/// @nodoc
class __$RadarBlockCopyWithImpl<$Res>
    implements _$RadarBlockCopyWith<$Res> {
  __$RadarBlockCopyWithImpl(this._self, this._then);

  final _RadarBlock _self;
  final $Res Function(_RadarBlock) _then;

/// Create a copy of RadarBlock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startAt = null,Object? endAt = null,Object? rigidity = null,}) {
  return _then(_RadarBlock(
startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime,rigidity: null == rigidity ? _self.rigidity : rigidity // ignore: cast_nullable_to_non_nullable
as Rigidity,
  ));
}


}


/// @nodoc
mixin _$RadarSlot {

@JsonKey(name: 'start_at') DateTime get startAt;@JsonKey(name: 'end_at') DateTime get endAt;
/// Create a copy of RadarSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RadarSlotCopyWith<RadarSlot> get copyWith => _$RadarSlotCopyWithImpl<RadarSlot>(this as RadarSlot, _$identity);

  /// Serializes this RadarSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RadarSlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RadarSlot&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RadarSlot;
  return Object.hash(runtimeType,_this.startAt,_this.endAt);
}

@override
String toString() {
  final _this = this as RadarSlot;
  return 'RadarSlot(startAt: ${_this.startAt}, endAt: ${_this.endAt})';
}


}

/// @nodoc
abstract mixin class $RadarSlotCopyWith<$Res>  {
  factory $RadarSlotCopyWith(RadarSlot value, $Res Function(RadarSlot) _then) = _$RadarSlotCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'start_at') DateTime startAt,@JsonKey(name: 'end_at') DateTime endAt
});




}
/// @nodoc
class _$RadarSlotCopyWithImpl<$Res>
    implements $RadarSlotCopyWith<$Res> {
  _$RadarSlotCopyWithImpl(this._self, this._then);

  final RadarSlot _self;
  final $Res Function(RadarSlot) _then;

/// Create a copy of RadarSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startAt = null,Object? endAt = null,}) {
  return _then(RadarSlot(
startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RadarSlot].
extension RadarSlotPatterns on RadarSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RadarSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RadarSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RadarSlot value)  $default,){
final _that = this;
switch (_that) {
case _RadarSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RadarSlot value)?  $default,){
final _that = this;
switch (_that) {
case _RadarSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'start_at')  DateTime startAt, @JsonKey(name: 'end_at')  DateTime endAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RadarSlot() when $default != null:
return $default(_that.startAt,_that.endAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'start_at')  DateTime startAt, @JsonKey(name: 'end_at')  DateTime endAt)  $default,) {final _that = this;
switch (_that) {
case _RadarSlot():
return $default(_that.startAt,_that.endAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'start_at')  DateTime startAt, @JsonKey(name: 'end_at')  DateTime endAt)?  $default,) {final _that = this;
switch (_that) {
case _RadarSlot() when $default != null:
return $default(_that.startAt,_that.endAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RadarSlot implements RadarSlot {
  const _RadarSlot({@JsonKey(name: 'start_at') required this.startAt, @JsonKey(name: 'end_at') required this.endAt});
  factory _RadarSlot.fromJson(Map<String, dynamic> json) => _$RadarSlotFromJson(json);

@override@JsonKey(name: 'start_at') final  DateTime startAt;
@override@JsonKey(name: 'end_at') final  DateTime endAt;

/// Create a copy of RadarSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RadarSlotCopyWith<_RadarSlot> get copyWith => __$RadarSlotCopyWithImpl<_RadarSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RadarSlotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RadarSlot&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startAt,endAt);
}

@override
String toString() {
    return 'RadarSlot(startAt: $startAt, endAt: $endAt)';
}


}

/// @nodoc
abstract mixin class _$RadarSlotCopyWith<$Res> implements $RadarSlotCopyWith<$Res> {
  factory _$RadarSlotCopyWith(_RadarSlot value, $Res Function(_RadarSlot) _then) = __$RadarSlotCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'start_at') DateTime startAt,@JsonKey(name: 'end_at') DateTime endAt
});




}
/// @nodoc
class __$RadarSlotCopyWithImpl<$Res>
    implements _$RadarSlotCopyWith<$Res> {
  __$RadarSlotCopyWithImpl(this._self, this._then);

  final _RadarSlot _self;
  final $Res Function(_RadarSlot) _then;

/// Create a copy of RadarSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startAt = null,Object? endAt = null,}) {
  return _then(_RadarSlot(
startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$RadarSnapshot {

@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'active_task_count') int get activeTaskCount; List<RadarBlock> get blocks;@JsonKey(name: 'suggested_slots') List<RadarSlot> get suggestedSlots;
/// Create a copy of RadarSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RadarSnapshotCopyWith<RadarSnapshot> get copyWith => _$RadarSnapshotCopyWithImpl<RadarSnapshot>(this as RadarSnapshot, _$identity);

  /// Serializes this RadarSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RadarSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RadarSnapshot&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.activeTaskCount, _this.activeTaskCount) || other.activeTaskCount == _this.activeTaskCount)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks)&&const DeepCollectionEquality().equals(other.suggestedSlots, _this.suggestedSlots));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RadarSnapshot;
  return Object.hash(runtimeType,_this.userId,_this.activeTaskCount,const DeepCollectionEquality().hash(_this.blocks),const DeepCollectionEquality().hash(_this.suggestedSlots));
}

@override
String toString() {
  final _this = this as RadarSnapshot;
  return 'RadarSnapshot(userId: ${_this.userId}, activeTaskCount: ${_this.activeTaskCount}, blocks: ${_this.blocks}, suggestedSlots: ${_this.suggestedSlots})';
}


}

/// @nodoc
abstract mixin class $RadarSnapshotCopyWith<$Res>  {
  factory $RadarSnapshotCopyWith(RadarSnapshot value, $Res Function(RadarSnapshot) _then) = _$RadarSnapshotCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'active_task_count') int activeTaskCount, List<RadarBlock> blocks,@JsonKey(name: 'suggested_slots') List<RadarSlot> suggestedSlots
});




}
/// @nodoc
class _$RadarSnapshotCopyWithImpl<$Res>
    implements $RadarSnapshotCopyWith<$Res> {
  _$RadarSnapshotCopyWithImpl(this._self, this._then);

  final RadarSnapshot _self;
  final $Res Function(RadarSnapshot) _then;

/// Create a copy of RadarSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? activeTaskCount = null,Object? blocks = null,Object? suggestedSlots = null,}) {
  return _then(RadarSnapshot(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,activeTaskCount: null == activeTaskCount ? _self.activeTaskCount : activeTaskCount // ignore: cast_nullable_to_non_nullable
as int,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<RadarBlock>,suggestedSlots: null == suggestedSlots ? _self.suggestedSlots : suggestedSlots // ignore: cast_nullable_to_non_nullable
as List<RadarSlot>,
  ));
}

}


/// Adds pattern-matching-related methods to [RadarSnapshot].
extension RadarSnapshotPatterns on RadarSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RadarSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RadarSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RadarSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _RadarSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RadarSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _RadarSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'active_task_count')  int activeTaskCount,  List<RadarBlock> blocks, @JsonKey(name: 'suggested_slots')  List<RadarSlot> suggestedSlots)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RadarSnapshot() when $default != null:
return $default(_that.userId,_that.activeTaskCount,_that.blocks,_that.suggestedSlots);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'active_task_count')  int activeTaskCount,  List<RadarBlock> blocks, @JsonKey(name: 'suggested_slots')  List<RadarSlot> suggestedSlots)  $default,) {final _that = this;
switch (_that) {
case _RadarSnapshot():
return $default(_that.userId,_that.activeTaskCount,_that.blocks,_that.suggestedSlots);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'active_task_count')  int activeTaskCount,  List<RadarBlock> blocks, @JsonKey(name: 'suggested_slots')  List<RadarSlot> suggestedSlots)?  $default,) {final _that = this;
switch (_that) {
case _RadarSnapshot() when $default != null:
return $default(_that.userId,_that.activeTaskCount,_that.blocks,_that.suggestedSlots);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RadarSnapshot implements RadarSnapshot {
  const _RadarSnapshot({@JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'active_task_count') this.activeTaskCount = 0,  List<RadarBlock> blocks = const <RadarBlock>[], @JsonKey(name: 'suggested_slots')  List<RadarSlot> suggestedSlots = const <RadarSlot>[]}): _blocks = blocks,_suggestedSlots = suggestedSlots;
  factory _RadarSnapshot.fromJson(Map<String, dynamic> json) => _$RadarSnapshotFromJson(json);

@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'active_task_count') final  int activeTaskCount;
 final  List<RadarBlock> _blocks;
@override@JsonKey() List<RadarBlock> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}

 final  List<RadarSlot> _suggestedSlots;
@override@JsonKey(name: 'suggested_slots') List<RadarSlot> get suggestedSlots {
  if (_suggestedSlots is EqualUnmodifiableListView) return _suggestedSlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedSlots);
}


/// Create a copy of RadarSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RadarSnapshotCopyWith<_RadarSnapshot> get copyWith => __$RadarSnapshotCopyWithImpl<_RadarSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RadarSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RadarSnapshot&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.activeTaskCount, activeTaskCount) || other.activeTaskCount == activeTaskCount)&&const DeepCollectionEquality().equals(other.blocks, _blocks)&&const DeepCollectionEquality().equals(other.suggestedSlots, _suggestedSlots));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,activeTaskCount,const DeepCollectionEquality().hash(_blocks),const DeepCollectionEquality().hash(_suggestedSlots));
}

@override
String toString() {
    return 'RadarSnapshot(userId: $userId, activeTaskCount: $activeTaskCount, blocks: $blocks, suggestedSlots: $suggestedSlots)';
}


}

/// @nodoc
abstract mixin class _$RadarSnapshotCopyWith<$Res> implements $RadarSnapshotCopyWith<$Res> {
  factory _$RadarSnapshotCopyWith(_RadarSnapshot value, $Res Function(_RadarSnapshot) _then) = __$RadarSnapshotCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'active_task_count') int activeTaskCount, List<RadarBlock> blocks,@JsonKey(name: 'suggested_slots') List<RadarSlot> suggestedSlots
});




}
/// @nodoc
class __$RadarSnapshotCopyWithImpl<$Res>
    implements _$RadarSnapshotCopyWith<$Res> {
  __$RadarSnapshotCopyWithImpl(this._self, this._then);

  final _RadarSnapshot _self;
  final $Res Function(_RadarSnapshot) _then;

/// Create a copy of RadarSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? activeTaskCount = null,Object? blocks = null,Object? suggestedSlots = null,}) {
  return _then(_RadarSnapshot(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,activeTaskCount: null == activeTaskCount ? _self.activeTaskCount : activeTaskCount // ignore: cast_nullable_to_non_nullable
as int,blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<RadarBlock>,suggestedSlots: null == suggestedSlots ? _self._suggestedSlots : suggestedSlots // ignore: cast_nullable_to_non_nullable
as List<RadarSlot>,
  ));
}


}


/// @nodoc
mixin _$DownstreamImpact {

@JsonKey(name: 'task_id') String get taskId; String get title;@JsonKey(name: 'assignee_id') String get assigneeId;@JsonKey(name: 'original_due_at') DateTime? get originalDueAt;@JsonKey(name: 'projected_due_at') DateTime? get projectedDueAt;@JsonKey(name: 'slack_minutes') int? get slackMinutes;@JsonKey(name: 'requires_shift') bool get requiresShift;
/// Create a copy of DownstreamImpact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DownstreamImpactCopyWith<DownstreamImpact> get copyWith => _$DownstreamImpactCopyWithImpl<DownstreamImpact>(this as DownstreamImpact, _$identity);

  /// Serializes this DownstreamImpact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DownstreamImpact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownstreamImpact&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&(identical(other.originalDueAt, _this.originalDueAt) || other.originalDueAt == _this.originalDueAt)&&(identical(other.projectedDueAt, _this.projectedDueAt) || other.projectedDueAt == _this.projectedDueAt)&&(identical(other.slackMinutes, _this.slackMinutes) || other.slackMinutes == _this.slackMinutes)&&(identical(other.requiresShift, _this.requiresShift) || other.requiresShift == _this.requiresShift));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DownstreamImpact;
  return Object.hash(runtimeType,_this.taskId,_this.title,_this.assigneeId,_this.originalDueAt,_this.projectedDueAt,_this.slackMinutes,_this.requiresShift);
}

@override
String toString() {
  final _this = this as DownstreamImpact;
  return 'DownstreamImpact(taskId: ${_this.taskId}, title: ${_this.title}, assigneeId: ${_this.assigneeId}, originalDueAt: ${_this.originalDueAt}, projectedDueAt: ${_this.projectedDueAt}, slackMinutes: ${_this.slackMinutes}, requiresShift: ${_this.requiresShift})';
}


}

/// @nodoc
abstract mixin class $DownstreamImpactCopyWith<$Res>  {
  factory $DownstreamImpactCopyWith(DownstreamImpact value, $Res Function(DownstreamImpact) _then) = _$DownstreamImpactCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'task_id') String taskId, String title,@JsonKey(name: 'assignee_id') String assigneeId,@JsonKey(name: 'original_due_at') DateTime? originalDueAt,@JsonKey(name: 'projected_due_at') DateTime? projectedDueAt,@JsonKey(name: 'slack_minutes') int? slackMinutes,@JsonKey(name: 'requires_shift') bool requiresShift
});




}
/// @nodoc
class _$DownstreamImpactCopyWithImpl<$Res>
    implements $DownstreamImpactCopyWith<$Res> {
  _$DownstreamImpactCopyWithImpl(this._self, this._then);

  final DownstreamImpact _self;
  final $Res Function(DownstreamImpact) _then;

/// Create a copy of DownstreamImpact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? title = null,Object? assigneeId = null,Object? originalDueAt = freezed,Object? projectedDueAt = freezed,Object? slackMinutes = freezed,Object? requiresShift = null,}) {
  return _then(DownstreamImpact(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,originalDueAt: freezed == originalDueAt ? _self.originalDueAt : originalDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,projectedDueAt: freezed == projectedDueAt ? _self.projectedDueAt : projectedDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,slackMinutes: freezed == slackMinutes ? _self.slackMinutes : slackMinutes // ignore: cast_nullable_to_non_nullable
as int?,requiresShift: null == requiresShift ? _self.requiresShift : requiresShift // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DownstreamImpact].
extension DownstreamImpactPatterns on DownstreamImpact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DownstreamImpact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DownstreamImpact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DownstreamImpact value)  $default,){
final _that = this;
switch (_that) {
case _DownstreamImpact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DownstreamImpact value)?  $default,){
final _that = this;
switch (_that) {
case _DownstreamImpact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'task_id')  String taskId,  String title, @JsonKey(name: 'assignee_id')  String assigneeId, @JsonKey(name: 'original_due_at')  DateTime? originalDueAt, @JsonKey(name: 'projected_due_at')  DateTime? projectedDueAt, @JsonKey(name: 'slack_minutes')  int? slackMinutes, @JsonKey(name: 'requires_shift')  bool requiresShift)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DownstreamImpact() when $default != null:
return $default(_that.taskId,_that.title,_that.assigneeId,_that.originalDueAt,_that.projectedDueAt,_that.slackMinutes,_that.requiresShift);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'task_id')  String taskId,  String title, @JsonKey(name: 'assignee_id')  String assigneeId, @JsonKey(name: 'original_due_at')  DateTime? originalDueAt, @JsonKey(name: 'projected_due_at')  DateTime? projectedDueAt, @JsonKey(name: 'slack_minutes')  int? slackMinutes, @JsonKey(name: 'requires_shift')  bool requiresShift)  $default,) {final _that = this;
switch (_that) {
case _DownstreamImpact():
return $default(_that.taskId,_that.title,_that.assigneeId,_that.originalDueAt,_that.projectedDueAt,_that.slackMinutes,_that.requiresShift);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'task_id')  String taskId,  String title, @JsonKey(name: 'assignee_id')  String assigneeId, @JsonKey(name: 'original_due_at')  DateTime? originalDueAt, @JsonKey(name: 'projected_due_at')  DateTime? projectedDueAt, @JsonKey(name: 'slack_minutes')  int? slackMinutes, @JsonKey(name: 'requires_shift')  bool requiresShift)?  $default,) {final _that = this;
switch (_that) {
case _DownstreamImpact() when $default != null:
return $default(_that.taskId,_that.title,_that.assigneeId,_that.originalDueAt,_that.projectedDueAt,_that.slackMinutes,_that.requiresShift);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DownstreamImpact implements DownstreamImpact {
  const _DownstreamImpact({@JsonKey(name: 'task_id') required this.taskId, required this.title, @JsonKey(name: 'assignee_id') required this.assigneeId, @JsonKey(name: 'original_due_at') this.originalDueAt, @JsonKey(name: 'projected_due_at') this.projectedDueAt, @JsonKey(name: 'slack_minutes') this.slackMinutes, @JsonKey(name: 'requires_shift') this.requiresShift = false});
  factory _DownstreamImpact.fromJson(Map<String, dynamic> json) => _$DownstreamImpactFromJson(json);

@override@JsonKey(name: 'task_id') final  String taskId;
@override final  String title;
@override@JsonKey(name: 'assignee_id') final  String assigneeId;
@override@JsonKey(name: 'original_due_at') final  DateTime? originalDueAt;
@override@JsonKey(name: 'projected_due_at') final  DateTime? projectedDueAt;
@override@JsonKey(name: 'slack_minutes') final  int? slackMinutes;
@override@JsonKey(name: 'requires_shift') final  bool requiresShift;

/// Create a copy of DownstreamImpact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DownstreamImpactCopyWith<_DownstreamImpact> get copyWith => __$DownstreamImpactCopyWithImpl<_DownstreamImpact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DownstreamImpactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DownstreamImpact&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.title, title) || other.title == title)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.originalDueAt, originalDueAt) || other.originalDueAt == originalDueAt)&&(identical(other.projectedDueAt, projectedDueAt) || other.projectedDueAt == projectedDueAt)&&(identical(other.slackMinutes, slackMinutes) || other.slackMinutes == slackMinutes)&&(identical(other.requiresShift, requiresShift) || other.requiresShift == requiresShift));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,taskId,title,assigneeId,originalDueAt,projectedDueAt,slackMinutes,requiresShift);
}

@override
String toString() {
    return 'DownstreamImpact(taskId: $taskId, title: $title, assigneeId: $assigneeId, originalDueAt: $originalDueAt, projectedDueAt: $projectedDueAt, slackMinutes: $slackMinutes, requiresShift: $requiresShift)';
}


}

/// @nodoc
abstract mixin class _$DownstreamImpactCopyWith<$Res> implements $DownstreamImpactCopyWith<$Res> {
  factory _$DownstreamImpactCopyWith(_DownstreamImpact value, $Res Function(_DownstreamImpact) _then) = __$DownstreamImpactCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'task_id') String taskId, String title,@JsonKey(name: 'assignee_id') String assigneeId,@JsonKey(name: 'original_due_at') DateTime? originalDueAt,@JsonKey(name: 'projected_due_at') DateTime? projectedDueAt,@JsonKey(name: 'slack_minutes') int? slackMinutes,@JsonKey(name: 'requires_shift') bool requiresShift
});




}
/// @nodoc
class __$DownstreamImpactCopyWithImpl<$Res>
    implements _$DownstreamImpactCopyWith<$Res> {
  __$DownstreamImpactCopyWithImpl(this._self, this._then);

  final _DownstreamImpact _self;
  final $Res Function(_DownstreamImpact) _then;

/// Create a copy of DownstreamImpact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? title = null,Object? assigneeId = null,Object? originalDueAt = freezed,Object? projectedDueAt = freezed,Object? slackMinutes = freezed,Object? requiresShift = null,}) {
  return _then(_DownstreamImpact(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,originalDueAt: freezed == originalDueAt ? _self.originalDueAt : originalDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,projectedDueAt: freezed == projectedDueAt ? _self.projectedDueAt : projectedDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,slackMinutes: freezed == slackMinutes ? _self.slackMinutes : slackMinutes // ignore: cast_nullable_to_non_nullable
as int?,requiresShift: null == requiresShift ? _self.requiresShift : requiresShift // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$RippleImpact {

@JsonKey(name: 'task_id') String get taskId;@JsonKey(name: 'proposed_due_at') DateTime get proposedDueAt;@JsonKey(name: 'proposed_duration_minutes') int get proposedDurationMinutes;@JsonKey(name: 'has_hard_conflict') bool get hasHardConflict;@JsonKey(name: 'has_negotiable_conflict') bool get hasNegotiableConflict;@JsonKey(name: 'causes_cascade') bool get causesCascade;@JsonKey(name: 'conflicting_blocks') List<RadarBlock> get conflictingBlocks;@JsonKey(name: 'downstream_impacts') List<DownstreamImpact> get downstreamImpacts;
/// Create a copy of RippleImpact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RippleImpactCopyWith<RippleImpact> get copyWith => _$RippleImpactCopyWithImpl<RippleImpact>(this as RippleImpact, _$identity);

  /// Serializes this RippleImpact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RippleImpact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RippleImpact&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.proposedDueAt, _this.proposedDueAt) || other.proposedDueAt == _this.proposedDueAt)&&(identical(other.proposedDurationMinutes, _this.proposedDurationMinutes) || other.proposedDurationMinutes == _this.proposedDurationMinutes)&&(identical(other.hasHardConflict, _this.hasHardConflict) || other.hasHardConflict == _this.hasHardConflict)&&(identical(other.hasNegotiableConflict, _this.hasNegotiableConflict) || other.hasNegotiableConflict == _this.hasNegotiableConflict)&&(identical(other.causesCascade, _this.causesCascade) || other.causesCascade == _this.causesCascade)&&const DeepCollectionEquality().equals(other.conflictingBlocks, _this.conflictingBlocks)&&const DeepCollectionEquality().equals(other.downstreamImpacts, _this.downstreamImpacts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RippleImpact;
  return Object.hash(runtimeType,_this.taskId,_this.proposedDueAt,_this.proposedDurationMinutes,_this.hasHardConflict,_this.hasNegotiableConflict,_this.causesCascade,const DeepCollectionEquality().hash(_this.conflictingBlocks),const DeepCollectionEquality().hash(_this.downstreamImpacts));
}

@override
String toString() {
  final _this = this as RippleImpact;
  return 'RippleImpact(taskId: ${_this.taskId}, proposedDueAt: ${_this.proposedDueAt}, proposedDurationMinutes: ${_this.proposedDurationMinutes}, hasHardConflict: ${_this.hasHardConflict}, hasNegotiableConflict: ${_this.hasNegotiableConflict}, causesCascade: ${_this.causesCascade}, conflictingBlocks: ${_this.conflictingBlocks}, downstreamImpacts: ${_this.downstreamImpacts})';
}


}

/// @nodoc
abstract mixin class $RippleImpactCopyWith<$Res>  {
  factory $RippleImpactCopyWith(RippleImpact value, $Res Function(RippleImpact) _then) = _$RippleImpactCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'proposed_due_at') DateTime proposedDueAt,@JsonKey(name: 'proposed_duration_minutes') int proposedDurationMinutes,@JsonKey(name: 'has_hard_conflict') bool hasHardConflict,@JsonKey(name: 'has_negotiable_conflict') bool hasNegotiableConflict,@JsonKey(name: 'causes_cascade') bool causesCascade,@JsonKey(name: 'conflicting_blocks') List<RadarBlock> conflictingBlocks,@JsonKey(name: 'downstream_impacts') List<DownstreamImpact> downstreamImpacts
});




}
/// @nodoc
class _$RippleImpactCopyWithImpl<$Res>
    implements $RippleImpactCopyWith<$Res> {
  _$RippleImpactCopyWithImpl(this._self, this._then);

  final RippleImpact _self;
  final $Res Function(RippleImpact) _then;

/// Create a copy of RippleImpact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? proposedDueAt = null,Object? proposedDurationMinutes = null,Object? hasHardConflict = null,Object? hasNegotiableConflict = null,Object? causesCascade = null,Object? conflictingBlocks = null,Object? downstreamImpacts = null,}) {
  return _then(RippleImpact(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,proposedDueAt: null == proposedDueAt ? _self.proposedDueAt : proposedDueAt // ignore: cast_nullable_to_non_nullable
as DateTime,proposedDurationMinutes: null == proposedDurationMinutes ? _self.proposedDurationMinutes : proposedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,hasHardConflict: null == hasHardConflict ? _self.hasHardConflict : hasHardConflict // ignore: cast_nullable_to_non_nullable
as bool,hasNegotiableConflict: null == hasNegotiableConflict ? _self.hasNegotiableConflict : hasNegotiableConflict // ignore: cast_nullable_to_non_nullable
as bool,causesCascade: null == causesCascade ? _self.causesCascade : causesCascade // ignore: cast_nullable_to_non_nullable
as bool,conflictingBlocks: null == conflictingBlocks ? _self.conflictingBlocks : conflictingBlocks // ignore: cast_nullable_to_non_nullable
as List<RadarBlock>,downstreamImpacts: null == downstreamImpacts ? _self.downstreamImpacts : downstreamImpacts // ignore: cast_nullable_to_non_nullable
as List<DownstreamImpact>,
  ));
}

}


/// Adds pattern-matching-related methods to [RippleImpact].
extension RippleImpactPatterns on RippleImpact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RippleImpact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RippleImpact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RippleImpact value)  $default,){
final _that = this;
switch (_that) {
case _RippleImpact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RippleImpact value)?  $default,){
final _that = this;
switch (_that) {
case _RippleImpact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'proposed_due_at')  DateTime proposedDueAt, @JsonKey(name: 'proposed_duration_minutes')  int proposedDurationMinutes, @JsonKey(name: 'has_hard_conflict')  bool hasHardConflict, @JsonKey(name: 'has_negotiable_conflict')  bool hasNegotiableConflict, @JsonKey(name: 'causes_cascade')  bool causesCascade, @JsonKey(name: 'conflicting_blocks')  List<RadarBlock> conflictingBlocks, @JsonKey(name: 'downstream_impacts')  List<DownstreamImpact> downstreamImpacts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RippleImpact() when $default != null:
return $default(_that.taskId,_that.proposedDueAt,_that.proposedDurationMinutes,_that.hasHardConflict,_that.hasNegotiableConflict,_that.causesCascade,_that.conflictingBlocks,_that.downstreamImpacts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'proposed_due_at')  DateTime proposedDueAt, @JsonKey(name: 'proposed_duration_minutes')  int proposedDurationMinutes, @JsonKey(name: 'has_hard_conflict')  bool hasHardConflict, @JsonKey(name: 'has_negotiable_conflict')  bool hasNegotiableConflict, @JsonKey(name: 'causes_cascade')  bool causesCascade, @JsonKey(name: 'conflicting_blocks')  List<RadarBlock> conflictingBlocks, @JsonKey(name: 'downstream_impacts')  List<DownstreamImpact> downstreamImpacts)  $default,) {final _that = this;
switch (_that) {
case _RippleImpact():
return $default(_that.taskId,_that.proposedDueAt,_that.proposedDurationMinutes,_that.hasHardConflict,_that.hasNegotiableConflict,_that.causesCascade,_that.conflictingBlocks,_that.downstreamImpacts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'proposed_due_at')  DateTime proposedDueAt, @JsonKey(name: 'proposed_duration_minutes')  int proposedDurationMinutes, @JsonKey(name: 'has_hard_conflict')  bool hasHardConflict, @JsonKey(name: 'has_negotiable_conflict')  bool hasNegotiableConflict, @JsonKey(name: 'causes_cascade')  bool causesCascade, @JsonKey(name: 'conflicting_blocks')  List<RadarBlock> conflictingBlocks, @JsonKey(name: 'downstream_impacts')  List<DownstreamImpact> downstreamImpacts)?  $default,) {final _that = this;
switch (_that) {
case _RippleImpact() when $default != null:
return $default(_that.taskId,_that.proposedDueAt,_that.proposedDurationMinutes,_that.hasHardConflict,_that.hasNegotiableConflict,_that.causesCascade,_that.conflictingBlocks,_that.downstreamImpacts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RippleImpact implements RippleImpact {
  const _RippleImpact({@JsonKey(name: 'task_id') required this.taskId, @JsonKey(name: 'proposed_due_at') required this.proposedDueAt, @JsonKey(name: 'proposed_duration_minutes') required this.proposedDurationMinutes, @JsonKey(name: 'has_hard_conflict') this.hasHardConflict = false, @JsonKey(name: 'has_negotiable_conflict') this.hasNegotiableConflict = false, @JsonKey(name: 'causes_cascade') this.causesCascade = false, @JsonKey(name: 'conflicting_blocks')  List<RadarBlock> conflictingBlocks = const <RadarBlock>[], @JsonKey(name: 'downstream_impacts')  List<DownstreamImpact> downstreamImpacts = const <DownstreamImpact>[]}): _conflictingBlocks = conflictingBlocks,_downstreamImpacts = downstreamImpacts;
  factory _RippleImpact.fromJson(Map<String, dynamic> json) => _$RippleImpactFromJson(json);

@override@JsonKey(name: 'task_id') final  String taskId;
@override@JsonKey(name: 'proposed_due_at') final  DateTime proposedDueAt;
@override@JsonKey(name: 'proposed_duration_minutes') final  int proposedDurationMinutes;
@override@JsonKey(name: 'has_hard_conflict') final  bool hasHardConflict;
@override@JsonKey(name: 'has_negotiable_conflict') final  bool hasNegotiableConflict;
@override@JsonKey(name: 'causes_cascade') final  bool causesCascade;
 final  List<RadarBlock> _conflictingBlocks;
@override@JsonKey(name: 'conflicting_blocks') List<RadarBlock> get conflictingBlocks {
  if (_conflictingBlocks is EqualUnmodifiableListView) return _conflictingBlocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflictingBlocks);
}

 final  List<DownstreamImpact> _downstreamImpacts;
@override@JsonKey(name: 'downstream_impacts') List<DownstreamImpact> get downstreamImpacts {
  if (_downstreamImpacts is EqualUnmodifiableListView) return _downstreamImpacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_downstreamImpacts);
}


/// Create a copy of RippleImpact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RippleImpactCopyWith<_RippleImpact> get copyWith => __$RippleImpactCopyWithImpl<_RippleImpact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RippleImpactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RippleImpact&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.proposedDueAt, proposedDueAt) || other.proposedDueAt == proposedDueAt)&&(identical(other.proposedDurationMinutes, proposedDurationMinutes) || other.proposedDurationMinutes == proposedDurationMinutes)&&(identical(other.hasHardConflict, hasHardConflict) || other.hasHardConflict == hasHardConflict)&&(identical(other.hasNegotiableConflict, hasNegotiableConflict) || other.hasNegotiableConflict == hasNegotiableConflict)&&(identical(other.causesCascade, causesCascade) || other.causesCascade == causesCascade)&&const DeepCollectionEquality().equals(other.conflictingBlocks, _conflictingBlocks)&&const DeepCollectionEquality().equals(other.downstreamImpacts, _downstreamImpacts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,taskId,proposedDueAt,proposedDurationMinutes,hasHardConflict,hasNegotiableConflict,causesCascade,const DeepCollectionEquality().hash(_conflictingBlocks),const DeepCollectionEquality().hash(_downstreamImpacts));
}

@override
String toString() {
    return 'RippleImpact(taskId: $taskId, proposedDueAt: $proposedDueAt, proposedDurationMinutes: $proposedDurationMinutes, hasHardConflict: $hasHardConflict, hasNegotiableConflict: $hasNegotiableConflict, causesCascade: $causesCascade, conflictingBlocks: $conflictingBlocks, downstreamImpacts: $downstreamImpacts)';
}


}

/// @nodoc
abstract mixin class _$RippleImpactCopyWith<$Res> implements $RippleImpactCopyWith<$Res> {
  factory _$RippleImpactCopyWith(_RippleImpact value, $Res Function(_RippleImpact) _then) = __$RippleImpactCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'proposed_due_at') DateTime proposedDueAt,@JsonKey(name: 'proposed_duration_minutes') int proposedDurationMinutes,@JsonKey(name: 'has_hard_conflict') bool hasHardConflict,@JsonKey(name: 'has_negotiable_conflict') bool hasNegotiableConflict,@JsonKey(name: 'causes_cascade') bool causesCascade,@JsonKey(name: 'conflicting_blocks') List<RadarBlock> conflictingBlocks,@JsonKey(name: 'downstream_impacts') List<DownstreamImpact> downstreamImpacts
});




}
/// @nodoc
class __$RippleImpactCopyWithImpl<$Res>
    implements _$RippleImpactCopyWith<$Res> {
  __$RippleImpactCopyWithImpl(this._self, this._then);

  final _RippleImpact _self;
  final $Res Function(_RippleImpact) _then;

/// Create a copy of RippleImpact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? proposedDueAt = null,Object? proposedDurationMinutes = null,Object? hasHardConflict = null,Object? hasNegotiableConflict = null,Object? causesCascade = null,Object? conflictingBlocks = null,Object? downstreamImpacts = null,}) {
  return _then(_RippleImpact(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,proposedDueAt: null == proposedDueAt ? _self.proposedDueAt : proposedDueAt // ignore: cast_nullable_to_non_nullable
as DateTime,proposedDurationMinutes: null == proposedDurationMinutes ? _self.proposedDurationMinutes : proposedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,hasHardConflict: null == hasHardConflict ? _self.hasHardConflict : hasHardConflict // ignore: cast_nullable_to_non_nullable
as bool,hasNegotiableConflict: null == hasNegotiableConflict ? _self.hasNegotiableConflict : hasNegotiableConflict // ignore: cast_nullable_to_non_nullable
as bool,causesCascade: null == causesCascade ? _self.causesCascade : causesCascade // ignore: cast_nullable_to_non_nullable
as bool,conflictingBlocks: null == conflictingBlocks ? _self._conflictingBlocks : conflictingBlocks // ignore: cast_nullable_to_non_nullable
as List<RadarBlock>,downstreamImpacts: null == downstreamImpacts ? _self._downstreamImpacts : downstreamImpacts // ignore: cast_nullable_to_non_nullable
as List<DownstreamImpact>,
  ));
}


}


/// @nodoc
mixin _$TaskNegotiationImpactSummary {

@JsonKey(name: 'has_hard_conflict') bool get hasHardConflict;@JsonKey(name: 'has_negotiable_conflict') bool get hasNegotiableConflict;@JsonKey(name: 'causes_cascade') bool get causesCascade;@JsonKey(name: 'downstream_shift_count') int get downstreamShiftCount;@JsonKey(name: 'downstream_titles') List<String> get downstreamTitles;
/// Create a copy of TaskNegotiationImpactSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskNegotiationImpactSummaryCopyWith<TaskNegotiationImpactSummary> get copyWith => _$TaskNegotiationImpactSummaryCopyWithImpl<TaskNegotiationImpactSummary>(this as TaskNegotiationImpactSummary, _$identity);

  /// Serializes this TaskNegotiationImpactSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskNegotiationImpactSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskNegotiationImpactSummary&&(identical(other.hasHardConflict, _this.hasHardConflict) || other.hasHardConflict == _this.hasHardConflict)&&(identical(other.hasNegotiableConflict, _this.hasNegotiableConflict) || other.hasNegotiableConflict == _this.hasNegotiableConflict)&&(identical(other.causesCascade, _this.causesCascade) || other.causesCascade == _this.causesCascade)&&(identical(other.downstreamShiftCount, _this.downstreamShiftCount) || other.downstreamShiftCount == _this.downstreamShiftCount)&&const DeepCollectionEquality().equals(other.downstreamTitles, _this.downstreamTitles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskNegotiationImpactSummary;
  return Object.hash(runtimeType,_this.hasHardConflict,_this.hasNegotiableConflict,_this.causesCascade,_this.downstreamShiftCount,const DeepCollectionEquality().hash(_this.downstreamTitles));
}

@override
String toString() {
  final _this = this as TaskNegotiationImpactSummary;
  return 'TaskNegotiationImpactSummary(hasHardConflict: ${_this.hasHardConflict}, hasNegotiableConflict: ${_this.hasNegotiableConflict}, causesCascade: ${_this.causesCascade}, downstreamShiftCount: ${_this.downstreamShiftCount}, downstreamTitles: ${_this.downstreamTitles})';
}


}

/// @nodoc
abstract mixin class $TaskNegotiationImpactSummaryCopyWith<$Res>  {
  factory $TaskNegotiationImpactSummaryCopyWith(TaskNegotiationImpactSummary value, $Res Function(TaskNegotiationImpactSummary) _then) = _$TaskNegotiationImpactSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'has_hard_conflict') bool hasHardConflict,@JsonKey(name: 'has_negotiable_conflict') bool hasNegotiableConflict,@JsonKey(name: 'causes_cascade') bool causesCascade,@JsonKey(name: 'downstream_shift_count') int downstreamShiftCount,@JsonKey(name: 'downstream_titles') List<String> downstreamTitles
});




}
/// @nodoc
class _$TaskNegotiationImpactSummaryCopyWithImpl<$Res>
    implements $TaskNegotiationImpactSummaryCopyWith<$Res> {
  _$TaskNegotiationImpactSummaryCopyWithImpl(this._self, this._then);

  final TaskNegotiationImpactSummary _self;
  final $Res Function(TaskNegotiationImpactSummary) _then;

/// Create a copy of TaskNegotiationImpactSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hasHardConflict = null,Object? hasNegotiableConflict = null,Object? causesCascade = null,Object? downstreamShiftCount = null,Object? downstreamTitles = null,}) {
  return _then(TaskNegotiationImpactSummary(
hasHardConflict: null == hasHardConflict ? _self.hasHardConflict : hasHardConflict // ignore: cast_nullable_to_non_nullable
as bool,hasNegotiableConflict: null == hasNegotiableConflict ? _self.hasNegotiableConflict : hasNegotiableConflict // ignore: cast_nullable_to_non_nullable
as bool,causesCascade: null == causesCascade ? _self.causesCascade : causesCascade // ignore: cast_nullable_to_non_nullable
as bool,downstreamShiftCount: null == downstreamShiftCount ? _self.downstreamShiftCount : downstreamShiftCount // ignore: cast_nullable_to_non_nullable
as int,downstreamTitles: null == downstreamTitles ? _self.downstreamTitles : downstreamTitles // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskNegotiationImpactSummary].
extension TaskNegotiationImpactSummaryPatterns on TaskNegotiationImpactSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskNegotiationImpactSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskNegotiationImpactSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskNegotiationImpactSummary value)  $default,){
final _that = this;
switch (_that) {
case _TaskNegotiationImpactSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskNegotiationImpactSummary value)?  $default,){
final _that = this;
switch (_that) {
case _TaskNegotiationImpactSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'has_hard_conflict')  bool hasHardConflict, @JsonKey(name: 'has_negotiable_conflict')  bool hasNegotiableConflict, @JsonKey(name: 'causes_cascade')  bool causesCascade, @JsonKey(name: 'downstream_shift_count')  int downstreamShiftCount, @JsonKey(name: 'downstream_titles')  List<String> downstreamTitles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskNegotiationImpactSummary() when $default != null:
return $default(_that.hasHardConflict,_that.hasNegotiableConflict,_that.causesCascade,_that.downstreamShiftCount,_that.downstreamTitles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'has_hard_conflict')  bool hasHardConflict, @JsonKey(name: 'has_negotiable_conflict')  bool hasNegotiableConflict, @JsonKey(name: 'causes_cascade')  bool causesCascade, @JsonKey(name: 'downstream_shift_count')  int downstreamShiftCount, @JsonKey(name: 'downstream_titles')  List<String> downstreamTitles)  $default,) {final _that = this;
switch (_that) {
case _TaskNegotiationImpactSummary():
return $default(_that.hasHardConflict,_that.hasNegotiableConflict,_that.causesCascade,_that.downstreamShiftCount,_that.downstreamTitles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'has_hard_conflict')  bool hasHardConflict, @JsonKey(name: 'has_negotiable_conflict')  bool hasNegotiableConflict, @JsonKey(name: 'causes_cascade')  bool causesCascade, @JsonKey(name: 'downstream_shift_count')  int downstreamShiftCount, @JsonKey(name: 'downstream_titles')  List<String> downstreamTitles)?  $default,) {final _that = this;
switch (_that) {
case _TaskNegotiationImpactSummary() when $default != null:
return $default(_that.hasHardConflict,_that.hasNegotiableConflict,_that.causesCascade,_that.downstreamShiftCount,_that.downstreamTitles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskNegotiationImpactSummary implements TaskNegotiationImpactSummary {
  const _TaskNegotiationImpactSummary({@JsonKey(name: 'has_hard_conflict') this.hasHardConflict = false, @JsonKey(name: 'has_negotiable_conflict') this.hasNegotiableConflict = false, @JsonKey(name: 'causes_cascade') this.causesCascade = false, @JsonKey(name: 'downstream_shift_count') this.downstreamShiftCount = 0, @JsonKey(name: 'downstream_titles')  List<String> downstreamTitles = const <String>[]}): _downstreamTitles = downstreamTitles;
  factory _TaskNegotiationImpactSummary.fromJson(Map<String, dynamic> json) => _$TaskNegotiationImpactSummaryFromJson(json);

@override@JsonKey(name: 'has_hard_conflict') final  bool hasHardConflict;
@override@JsonKey(name: 'has_negotiable_conflict') final  bool hasNegotiableConflict;
@override@JsonKey(name: 'causes_cascade') final  bool causesCascade;
@override@JsonKey(name: 'downstream_shift_count') final  int downstreamShiftCount;
 final  List<String> _downstreamTitles;
@override@JsonKey(name: 'downstream_titles') List<String> get downstreamTitles {
  if (_downstreamTitles is EqualUnmodifiableListView) return _downstreamTitles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_downstreamTitles);
}


/// Create a copy of TaskNegotiationImpactSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskNegotiationImpactSummaryCopyWith<_TaskNegotiationImpactSummary> get copyWith => __$TaskNegotiationImpactSummaryCopyWithImpl<_TaskNegotiationImpactSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskNegotiationImpactSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskNegotiationImpactSummary&&(identical(other.hasHardConflict, hasHardConflict) || other.hasHardConflict == hasHardConflict)&&(identical(other.hasNegotiableConflict, hasNegotiableConflict) || other.hasNegotiableConflict == hasNegotiableConflict)&&(identical(other.causesCascade, causesCascade) || other.causesCascade == causesCascade)&&(identical(other.downstreamShiftCount, downstreamShiftCount) || other.downstreamShiftCount == downstreamShiftCount)&&const DeepCollectionEquality().equals(other.downstreamTitles, _downstreamTitles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hasHardConflict,hasNegotiableConflict,causesCascade,downstreamShiftCount,const DeepCollectionEquality().hash(_downstreamTitles));
}

@override
String toString() {
    return 'TaskNegotiationImpactSummary(hasHardConflict: $hasHardConflict, hasNegotiableConflict: $hasNegotiableConflict, causesCascade: $causesCascade, downstreamShiftCount: $downstreamShiftCount, downstreamTitles: $downstreamTitles)';
}


}

/// @nodoc
abstract mixin class _$TaskNegotiationImpactSummaryCopyWith<$Res> implements $TaskNegotiationImpactSummaryCopyWith<$Res> {
  factory _$TaskNegotiationImpactSummaryCopyWith(_TaskNegotiationImpactSummary value, $Res Function(_TaskNegotiationImpactSummary) _then) = __$TaskNegotiationImpactSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'has_hard_conflict') bool hasHardConflict,@JsonKey(name: 'has_negotiable_conflict') bool hasNegotiableConflict,@JsonKey(name: 'causes_cascade') bool causesCascade,@JsonKey(name: 'downstream_shift_count') int downstreamShiftCount,@JsonKey(name: 'downstream_titles') List<String> downstreamTitles
});




}
/// @nodoc
class __$TaskNegotiationImpactSummaryCopyWithImpl<$Res>
    implements _$TaskNegotiationImpactSummaryCopyWith<$Res> {
  __$TaskNegotiationImpactSummaryCopyWithImpl(this._self, this._then);

  final _TaskNegotiationImpactSummary _self;
  final $Res Function(_TaskNegotiationImpactSummary) _then;

/// Create a copy of TaskNegotiationImpactSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hasHardConflict = null,Object? hasNegotiableConflict = null,Object? causesCascade = null,Object? downstreamShiftCount = null,Object? downstreamTitles = null,}) {
  return _then(_TaskNegotiationImpactSummary(
hasHardConflict: null == hasHardConflict ? _self.hasHardConflict : hasHardConflict // ignore: cast_nullable_to_non_nullable
as bool,hasNegotiableConflict: null == hasNegotiableConflict ? _self.hasNegotiableConflict : hasNegotiableConflict // ignore: cast_nullable_to_non_nullable
as bool,causesCascade: null == causesCascade ? _self.causesCascade : causesCascade // ignore: cast_nullable_to_non_nullable
as bool,downstreamShiftCount: null == downstreamShiftCount ? _self.downstreamShiftCount : downstreamShiftCount // ignore: cast_nullable_to_non_nullable
as int,downstreamTitles: null == downstreamTitles ? _self._downstreamTitles : downstreamTitles // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$TaskNegotiationProposedChanges {

@JsonKey(name: 'due_at') DateTime? get dueAt;@JsonKey(name: 'duration_minutes') int? get durationMinutes;@JsonKey(name: 'time_mode') TimeMode? get timeMode; String? get deliverable; List<String>? get checklist;@JsonKey(name: 'suggested_assignee_id') String? get suggestedAssigneeId;
/// Create a copy of TaskNegotiationProposedChanges
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskNegotiationProposedChangesCopyWith<TaskNegotiationProposedChanges> get copyWith => _$TaskNegotiationProposedChangesCopyWithImpl<TaskNegotiationProposedChanges>(this as TaskNegotiationProposedChanges, _$identity);

  /// Serializes this TaskNegotiationProposedChanges to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskNegotiationProposedChanges;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskNegotiationProposedChanges&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.timeMode, _this.timeMode) || other.timeMode == _this.timeMode)&&(identical(other.deliverable, _this.deliverable) || other.deliverable == _this.deliverable)&&const DeepCollectionEquality().equals(other.checklist, _this.checklist)&&(identical(other.suggestedAssigneeId, _this.suggestedAssigneeId) || other.suggestedAssigneeId == _this.suggestedAssigneeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskNegotiationProposedChanges;
  return Object.hash(runtimeType,_this.dueAt,_this.durationMinutes,_this.timeMode,_this.deliverable,const DeepCollectionEquality().hash(_this.checklist),_this.suggestedAssigneeId);
}

@override
String toString() {
  final _this = this as TaskNegotiationProposedChanges;
  return 'TaskNegotiationProposedChanges(dueAt: ${_this.dueAt}, durationMinutes: ${_this.durationMinutes}, timeMode: ${_this.timeMode}, deliverable: ${_this.deliverable}, checklist: ${_this.checklist}, suggestedAssigneeId: ${_this.suggestedAssigneeId})';
}


}

/// @nodoc
abstract mixin class $TaskNegotiationProposedChangesCopyWith<$Res>  {
  factory $TaskNegotiationProposedChangesCopyWith(TaskNegotiationProposedChanges value, $Res Function(TaskNegotiationProposedChanges) _then) = _$TaskNegotiationProposedChangesCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'due_at') DateTime? dueAt,@JsonKey(name: 'duration_minutes') int? durationMinutes,@JsonKey(name: 'time_mode') TimeMode? timeMode, String? deliverable, List<String>? checklist,@JsonKey(name: 'suggested_assignee_id') String? suggestedAssigneeId
});




}
/// @nodoc
class _$TaskNegotiationProposedChangesCopyWithImpl<$Res>
    implements $TaskNegotiationProposedChangesCopyWith<$Res> {
  _$TaskNegotiationProposedChangesCopyWithImpl(this._self, this._then);

  final TaskNegotiationProposedChanges _self;
  final $Res Function(TaskNegotiationProposedChanges) _then;

/// Create a copy of TaskNegotiationProposedChanges
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dueAt = freezed,Object? durationMinutes = freezed,Object? timeMode = freezed,Object? deliverable = freezed,Object? checklist = freezed,Object? suggestedAssigneeId = freezed,}) {
  return _then(TaskNegotiationProposedChanges(
dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,timeMode: freezed == timeMode ? _self.timeMode : timeMode // ignore: cast_nullable_to_non_nullable
as TimeMode?,deliverable: freezed == deliverable ? _self.deliverable : deliverable // ignore: cast_nullable_to_non_nullable
as String?,checklist: freezed == checklist ? _self.checklist : checklist // ignore: cast_nullable_to_non_nullable
as List<String>?,suggestedAssigneeId: freezed == suggestedAssigneeId ? _self.suggestedAssigneeId : suggestedAssigneeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskNegotiationProposedChanges].
extension TaskNegotiationProposedChangesPatterns on TaskNegotiationProposedChanges {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskNegotiationProposedChanges value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskNegotiationProposedChanges() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskNegotiationProposedChanges value)  $default,){
final _that = this;
switch (_that) {
case _TaskNegotiationProposedChanges():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskNegotiationProposedChanges value)?  $default,){
final _that = this;
switch (_that) {
case _TaskNegotiationProposedChanges() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'duration_minutes')  int? durationMinutes, @JsonKey(name: 'time_mode')  TimeMode? timeMode,  String? deliverable,  List<String>? checklist, @JsonKey(name: 'suggested_assignee_id')  String? suggestedAssigneeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskNegotiationProposedChanges() when $default != null:
return $default(_that.dueAt,_that.durationMinutes,_that.timeMode,_that.deliverable,_that.checklist,_that.suggestedAssigneeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'duration_minutes')  int? durationMinutes, @JsonKey(name: 'time_mode')  TimeMode? timeMode,  String? deliverable,  List<String>? checklist, @JsonKey(name: 'suggested_assignee_id')  String? suggestedAssigneeId)  $default,) {final _that = this;
switch (_that) {
case _TaskNegotiationProposedChanges():
return $default(_that.dueAt,_that.durationMinutes,_that.timeMode,_that.deliverable,_that.checklist,_that.suggestedAssigneeId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'duration_minutes')  int? durationMinutes, @JsonKey(name: 'time_mode')  TimeMode? timeMode,  String? deliverable,  List<String>? checklist, @JsonKey(name: 'suggested_assignee_id')  String? suggestedAssigneeId)?  $default,) {final _that = this;
switch (_that) {
case _TaskNegotiationProposedChanges() when $default != null:
return $default(_that.dueAt,_that.durationMinutes,_that.timeMode,_that.deliverable,_that.checklist,_that.suggestedAssigneeId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskNegotiationProposedChanges implements TaskNegotiationProposedChanges {
  const _TaskNegotiationProposedChanges({@JsonKey(name: 'due_at') this.dueAt, @JsonKey(name: 'duration_minutes') this.durationMinutes, @JsonKey(name: 'time_mode') this.timeMode, this.deliverable,  List<String>? checklist, @JsonKey(name: 'suggested_assignee_id') this.suggestedAssigneeId}): _checklist = checklist;
  factory _TaskNegotiationProposedChanges.fromJson(Map<String, dynamic> json) => _$TaskNegotiationProposedChangesFromJson(json);

@override@JsonKey(name: 'due_at') final  DateTime? dueAt;
@override@JsonKey(name: 'duration_minutes') final  int? durationMinutes;
@override@JsonKey(name: 'time_mode') final  TimeMode? timeMode;
@override final  String? deliverable;
 final  List<String>? _checklist;
@override List<String>? get checklist {
  final value = _checklist;
  if (value == null) return null;
  if (_checklist is EqualUnmodifiableListView) return _checklist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'suggested_assignee_id') final  String? suggestedAssigneeId;

/// Create a copy of TaskNegotiationProposedChanges
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskNegotiationProposedChangesCopyWith<_TaskNegotiationProposedChanges> get copyWith => __$TaskNegotiationProposedChangesCopyWithImpl<_TaskNegotiationProposedChanges>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskNegotiationProposedChangesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskNegotiationProposedChanges&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.timeMode, timeMode) || other.timeMode == timeMode)&&(identical(other.deliverable, deliverable) || other.deliverable == deliverable)&&const DeepCollectionEquality().equals(other.checklist, _checklist)&&(identical(other.suggestedAssigneeId, suggestedAssigneeId) || other.suggestedAssigneeId == suggestedAssigneeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dueAt,durationMinutes,timeMode,deliverable,const DeepCollectionEquality().hash(_checklist),suggestedAssigneeId);
}

@override
String toString() {
    return 'TaskNegotiationProposedChanges(dueAt: $dueAt, durationMinutes: $durationMinutes, timeMode: $timeMode, deliverable: $deliverable, checklist: $checklist, suggestedAssigneeId: $suggestedAssigneeId)';
}


}

/// @nodoc
abstract mixin class _$TaskNegotiationProposedChangesCopyWith<$Res> implements $TaskNegotiationProposedChangesCopyWith<$Res> {
  factory _$TaskNegotiationProposedChangesCopyWith(_TaskNegotiationProposedChanges value, $Res Function(_TaskNegotiationProposedChanges) _then) = __$TaskNegotiationProposedChangesCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'due_at') DateTime? dueAt,@JsonKey(name: 'duration_minutes') int? durationMinutes,@JsonKey(name: 'time_mode') TimeMode? timeMode, String? deliverable, List<String>? checklist,@JsonKey(name: 'suggested_assignee_id') String? suggestedAssigneeId
});




}
/// @nodoc
class __$TaskNegotiationProposedChangesCopyWithImpl<$Res>
    implements _$TaskNegotiationProposedChangesCopyWith<$Res> {
  __$TaskNegotiationProposedChangesCopyWithImpl(this._self, this._then);

  final _TaskNegotiationProposedChanges _self;
  final $Res Function(_TaskNegotiationProposedChanges) _then;

/// Create a copy of TaskNegotiationProposedChanges
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dueAt = freezed,Object? durationMinutes = freezed,Object? timeMode = freezed,Object? deliverable = freezed,Object? checklist = freezed,Object? suggestedAssigneeId = freezed,}) {
  return _then(_TaskNegotiationProposedChanges(
dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,timeMode: freezed == timeMode ? _self.timeMode : timeMode // ignore: cast_nullable_to_non_nullable
as TimeMode?,deliverable: freezed == deliverable ? _self.deliverable : deliverable // ignore: cast_nullable_to_non_nullable
as String?,checklist: freezed == checklist ? _self._checklist : checklist // ignore: cast_nullable_to_non_nullable
as List<String>?,suggestedAssigneeId: freezed == suggestedAssigneeId ? _self.suggestedAssigneeId : suggestedAssigneeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TaskNegotiationItem {

@JsonKey(name: 'negotiation_id') String get negotiationId;@JsonKey(name: 'task_id') String get taskId;@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'initiator_id') String get initiatorId;@JsonKey(name: 'initiator_name') String? get initiatorName;@JsonKey(name: 'recipient_id') String get recipientId;@JsonKey(name: 'recipient_name') String? get recipientName; TaskNegotiationKind get kind; TaskNegotiationStatus get status; TaskNegotiationStance get stance;@JsonKey(name: 'raw_message') String get rawMessage;@JsonKey(name: 'summary_for_recipient') String get summaryForRecipient;@JsonKey(name: 'proposed_changes') TaskNegotiationProposedChanges get proposedChanges;@JsonKey(name: 'impact_summary') TaskNegotiationImpactSummary get impactSummary;@JsonKey(name: 'parse_source') String get parseSource;@JsonKey(name: 'leader_decision') String? get leaderDecision;@JsonKey(name: 'leader_reply') String? get leaderReply;@JsonKey(name: 'decided_by') String? get decidedBy;@JsonKey(name: 'decided_at') DateTime? get decidedAt;@JsonKey(name: 'task_title') String? get taskTitle;@JsonKey(name: 'task_state') TaskState? get taskState;@JsonKey(name: 'task_due_at') DateTime? get taskDueAt;@JsonKey(name: 'task_duration_minutes') int? get taskDurationMinutes;@JsonKey(name: 'task_time_mode') TimeMode? get taskTimeMode;@JsonKey(name: 'task_deliverable') String? get taskDeliverable;@JsonKey(name: 'task_checklist') List<String> get taskChecklist;@JsonKey(name: 'task_flex_window_end') DateTime? get taskFlexWindowEnd;@JsonKey(name: 'suggested_assignee_name') String? get suggestedAssigneeName;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskNegotiationItemCopyWith<TaskNegotiationItem> get copyWith => _$TaskNegotiationItemCopyWithImpl<TaskNegotiationItem>(this as TaskNegotiationItem, _$identity);

  /// Serializes this TaskNegotiationItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskNegotiationItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskNegotiationItem&&(identical(other.negotiationId, _this.negotiationId) || other.negotiationId == _this.negotiationId)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.initiatorId, _this.initiatorId) || other.initiatorId == _this.initiatorId)&&(identical(other.initiatorName, _this.initiatorName) || other.initiatorName == _this.initiatorName)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&(identical(other.recipientName, _this.recipientName) || other.recipientName == _this.recipientName)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.stance, _this.stance) || other.stance == _this.stance)&&(identical(other.rawMessage, _this.rawMessage) || other.rawMessage == _this.rawMessage)&&(identical(other.summaryForRecipient, _this.summaryForRecipient) || other.summaryForRecipient == _this.summaryForRecipient)&&(identical(other.proposedChanges, _this.proposedChanges) || other.proposedChanges == _this.proposedChanges)&&(identical(other.impactSummary, _this.impactSummary) || other.impactSummary == _this.impactSummary)&&(identical(other.parseSource, _this.parseSource) || other.parseSource == _this.parseSource)&&(identical(other.leaderDecision, _this.leaderDecision) || other.leaderDecision == _this.leaderDecision)&&(identical(other.leaderReply, _this.leaderReply) || other.leaderReply == _this.leaderReply)&&(identical(other.decidedBy, _this.decidedBy) || other.decidedBy == _this.decidedBy)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&(identical(other.taskTitle, _this.taskTitle) || other.taskTitle == _this.taskTitle)&&(identical(other.taskState, _this.taskState) || other.taskState == _this.taskState)&&(identical(other.taskDueAt, _this.taskDueAt) || other.taskDueAt == _this.taskDueAt)&&(identical(other.taskDurationMinutes, _this.taskDurationMinutes) || other.taskDurationMinutes == _this.taskDurationMinutes)&&(identical(other.taskTimeMode, _this.taskTimeMode) || other.taskTimeMode == _this.taskTimeMode)&&(identical(other.taskDeliverable, _this.taskDeliverable) || other.taskDeliverable == _this.taskDeliverable)&&const DeepCollectionEquality().equals(other.taskChecklist, _this.taskChecklist)&&(identical(other.taskFlexWindowEnd, _this.taskFlexWindowEnd) || other.taskFlexWindowEnd == _this.taskFlexWindowEnd)&&(identical(other.suggestedAssigneeName, _this.suggestedAssigneeName) || other.suggestedAssigneeName == _this.suggestedAssigneeName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskNegotiationItem;
  return Object.hashAll([runtimeType,_this.negotiationId,_this.taskId,_this.scopeId,_this.initiatorId,_this.initiatorName,_this.recipientId,_this.recipientName,_this.kind,_this.status,_this.stance,_this.rawMessage,_this.summaryForRecipient,_this.proposedChanges,_this.impactSummary,_this.parseSource,_this.leaderDecision,_this.leaderReply,_this.decidedBy,_this.decidedAt,_this.taskTitle,_this.taskState,_this.taskDueAt,_this.taskDurationMinutes,_this.taskTimeMode,_this.taskDeliverable,const DeepCollectionEquality().hash(_this.taskChecklist),_this.taskFlexWindowEnd,_this.suggestedAssigneeName,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as TaskNegotiationItem;
  return 'TaskNegotiationItem(negotiationId: ${_this.negotiationId}, taskId: ${_this.taskId}, scopeId: ${_this.scopeId}, initiatorId: ${_this.initiatorId}, initiatorName: ${_this.initiatorName}, recipientId: ${_this.recipientId}, recipientName: ${_this.recipientName}, kind: ${_this.kind}, status: ${_this.status}, stance: ${_this.stance}, rawMessage: ${_this.rawMessage}, summaryForRecipient: ${_this.summaryForRecipient}, proposedChanges: ${_this.proposedChanges}, impactSummary: ${_this.impactSummary}, parseSource: ${_this.parseSource}, leaderDecision: ${_this.leaderDecision}, leaderReply: ${_this.leaderReply}, decidedBy: ${_this.decidedBy}, decidedAt: ${_this.decidedAt}, taskTitle: ${_this.taskTitle}, taskState: ${_this.taskState}, taskDueAt: ${_this.taskDueAt}, taskDurationMinutes: ${_this.taskDurationMinutes}, taskTimeMode: ${_this.taskTimeMode}, taskDeliverable: ${_this.taskDeliverable}, taskChecklist: ${_this.taskChecklist}, taskFlexWindowEnd: ${_this.taskFlexWindowEnd}, suggestedAssigneeName: ${_this.suggestedAssigneeName}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TaskNegotiationItemCopyWith<$Res>  {
  factory $TaskNegotiationItemCopyWith(TaskNegotiationItem value, $Res Function(TaskNegotiationItem) _then) = _$TaskNegotiationItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'negotiation_id') String negotiationId,@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'initiator_id') String initiatorId,@JsonKey(name: 'initiator_name') String? initiatorName,@JsonKey(name: 'recipient_id') String recipientId,@JsonKey(name: 'recipient_name') String? recipientName, TaskNegotiationKind kind, TaskNegotiationStatus status, TaskNegotiationStance stance,@JsonKey(name: 'raw_message') String rawMessage,@JsonKey(name: 'summary_for_recipient') String summaryForRecipient,@JsonKey(name: 'proposed_changes') TaskNegotiationProposedChanges proposedChanges,@JsonKey(name: 'impact_summary') TaskNegotiationImpactSummary impactSummary,@JsonKey(name: 'parse_source') String parseSource,@JsonKey(name: 'leader_decision') String? leaderDecision,@JsonKey(name: 'leader_reply') String? leaderReply,@JsonKey(name: 'decided_by') String? decidedBy,@JsonKey(name: 'decided_at') DateTime? decidedAt,@JsonKey(name: 'task_title') String? taskTitle,@JsonKey(name: 'task_state') TaskState? taskState,@JsonKey(name: 'task_due_at') DateTime? taskDueAt,@JsonKey(name: 'task_duration_minutes') int? taskDurationMinutes,@JsonKey(name: 'task_time_mode') TimeMode? taskTimeMode,@JsonKey(name: 'task_deliverable') String? taskDeliverable,@JsonKey(name: 'task_checklist') List<String> taskChecklist,@JsonKey(name: 'task_flex_window_end') DateTime? taskFlexWindowEnd,@JsonKey(name: 'suggested_assignee_name') String? suggestedAssigneeName,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});


$TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges;$TaskNegotiationImpactSummaryCopyWith<$Res> get impactSummary;

}
/// @nodoc
class _$TaskNegotiationItemCopyWithImpl<$Res>
    implements $TaskNegotiationItemCopyWith<$Res> {
  _$TaskNegotiationItemCopyWithImpl(this._self, this._then);

  final TaskNegotiationItem _self;
  final $Res Function(TaskNegotiationItem) _then;

/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? negotiationId = null,Object? taskId = null,Object? scopeId = null,Object? initiatorId = null,Object? initiatorName = freezed,Object? recipientId = null,Object? recipientName = freezed,Object? kind = null,Object? status = null,Object? stance = null,Object? rawMessage = null,Object? summaryForRecipient = null,Object? proposedChanges = null,Object? impactSummary = null,Object? parseSource = null,Object? leaderDecision = freezed,Object? leaderReply = freezed,Object? decidedBy = freezed,Object? decidedAt = freezed,Object? taskTitle = freezed,Object? taskState = freezed,Object? taskDueAt = freezed,Object? taskDurationMinutes = freezed,Object? taskTimeMode = freezed,Object? taskDeliverable = freezed,Object? taskChecklist = null,Object? taskFlexWindowEnd = freezed,Object? suggestedAssigneeName = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(TaskNegotiationItem(
negotiationId: null == negotiationId ? _self.negotiationId : negotiationId // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,initiatorId: null == initiatorId ? _self.initiatorId : initiatorId // ignore: cast_nullable_to_non_nullable
as String,initiatorName: freezed == initiatorName ? _self.initiatorName : initiatorName // ignore: cast_nullable_to_non_nullable
as String?,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TaskNegotiationKind,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskNegotiationStatus,stance: null == stance ? _self.stance : stance // ignore: cast_nullable_to_non_nullable
as TaskNegotiationStance,rawMessage: null == rawMessage ? _self.rawMessage : rawMessage // ignore: cast_nullable_to_non_nullable
as String,summaryForRecipient: null == summaryForRecipient ? _self.summaryForRecipient : summaryForRecipient // ignore: cast_nullable_to_non_nullable
as String,proposedChanges: null == proposedChanges ? _self.proposedChanges : proposedChanges // ignore: cast_nullable_to_non_nullable
as TaskNegotiationProposedChanges,impactSummary: null == impactSummary ? _self.impactSummary : impactSummary // ignore: cast_nullable_to_non_nullable
as TaskNegotiationImpactSummary,parseSource: null == parseSource ? _self.parseSource : parseSource // ignore: cast_nullable_to_non_nullable
as String,leaderDecision: freezed == leaderDecision ? _self.leaderDecision : leaderDecision // ignore: cast_nullable_to_non_nullable
as String?,leaderReply: freezed == leaderReply ? _self.leaderReply : leaderReply // ignore: cast_nullable_to_non_nullable
as String?,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,taskTitle: freezed == taskTitle ? _self.taskTitle : taskTitle // ignore: cast_nullable_to_non_nullable
as String?,taskState: freezed == taskState ? _self.taskState : taskState // ignore: cast_nullable_to_non_nullable
as TaskState?,taskDueAt: freezed == taskDueAt ? _self.taskDueAt : taskDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,taskDurationMinutes: freezed == taskDurationMinutes ? _self.taskDurationMinutes : taskDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,taskTimeMode: freezed == taskTimeMode ? _self.taskTimeMode : taskTimeMode // ignore: cast_nullable_to_non_nullable
as TimeMode?,taskDeliverable: freezed == taskDeliverable ? _self.taskDeliverable : taskDeliverable // ignore: cast_nullable_to_non_nullable
as String?,taskChecklist: null == taskChecklist ? _self.taskChecklist : taskChecklist // ignore: cast_nullable_to_non_nullable
as List<String>,taskFlexWindowEnd: freezed == taskFlexWindowEnd ? _self.taskFlexWindowEnd : taskFlexWindowEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,suggestedAssigneeName: freezed == suggestedAssigneeName ? _self.suggestedAssigneeName : suggestedAssigneeName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges {
  
  return $TaskNegotiationProposedChangesCopyWith<$Res>(_self.proposedChanges, (value) {
    return _then(_self.copyWith(proposedChanges: value));
  });
}/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationImpactSummaryCopyWith<$Res> get impactSummary {
  
  return $TaskNegotiationImpactSummaryCopyWith<$Res>(_self.impactSummary, (value) {
    return _then(_self.copyWith(impactSummary: value));
  });
}
}


/// Adds pattern-matching-related methods to [TaskNegotiationItem].
extension TaskNegotiationItemPatterns on TaskNegotiationItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskNegotiationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskNegotiationItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskNegotiationItem value)  $default,){
final _that = this;
switch (_that) {
case _TaskNegotiationItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskNegotiationItem value)?  $default,){
final _that = this;
switch (_that) {
case _TaskNegotiationItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'negotiation_id')  String negotiationId, @JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'initiator_id')  String initiatorId, @JsonKey(name: 'initiator_name')  String? initiatorName, @JsonKey(name: 'recipient_id')  String recipientId, @JsonKey(name: 'recipient_name')  String? recipientName,  TaskNegotiationKind kind,  TaskNegotiationStatus status,  TaskNegotiationStance stance, @JsonKey(name: 'raw_message')  String rawMessage, @JsonKey(name: 'summary_for_recipient')  String summaryForRecipient, @JsonKey(name: 'proposed_changes')  TaskNegotiationProposedChanges proposedChanges, @JsonKey(name: 'impact_summary')  TaskNegotiationImpactSummary impactSummary, @JsonKey(name: 'parse_source')  String parseSource, @JsonKey(name: 'leader_decision')  String? leaderDecision, @JsonKey(name: 'leader_reply')  String? leaderReply, @JsonKey(name: 'decided_by')  String? decidedBy, @JsonKey(name: 'decided_at')  DateTime? decidedAt, @JsonKey(name: 'task_title')  String? taskTitle, @JsonKey(name: 'task_state')  TaskState? taskState, @JsonKey(name: 'task_due_at')  DateTime? taskDueAt, @JsonKey(name: 'task_duration_minutes')  int? taskDurationMinutes, @JsonKey(name: 'task_time_mode')  TimeMode? taskTimeMode, @JsonKey(name: 'task_deliverable')  String? taskDeliverable, @JsonKey(name: 'task_checklist')  List<String> taskChecklist, @JsonKey(name: 'task_flex_window_end')  DateTime? taskFlexWindowEnd, @JsonKey(name: 'suggested_assignee_name')  String? suggestedAssigneeName, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskNegotiationItem() when $default != null:
return $default(_that.negotiationId,_that.taskId,_that.scopeId,_that.initiatorId,_that.initiatorName,_that.recipientId,_that.recipientName,_that.kind,_that.status,_that.stance,_that.rawMessage,_that.summaryForRecipient,_that.proposedChanges,_that.impactSummary,_that.parseSource,_that.leaderDecision,_that.leaderReply,_that.decidedBy,_that.decidedAt,_that.taskTitle,_that.taskState,_that.taskDueAt,_that.taskDurationMinutes,_that.taskTimeMode,_that.taskDeliverable,_that.taskChecklist,_that.taskFlexWindowEnd,_that.suggestedAssigneeName,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'negotiation_id')  String negotiationId, @JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'initiator_id')  String initiatorId, @JsonKey(name: 'initiator_name')  String? initiatorName, @JsonKey(name: 'recipient_id')  String recipientId, @JsonKey(name: 'recipient_name')  String? recipientName,  TaskNegotiationKind kind,  TaskNegotiationStatus status,  TaskNegotiationStance stance, @JsonKey(name: 'raw_message')  String rawMessage, @JsonKey(name: 'summary_for_recipient')  String summaryForRecipient, @JsonKey(name: 'proposed_changes')  TaskNegotiationProposedChanges proposedChanges, @JsonKey(name: 'impact_summary')  TaskNegotiationImpactSummary impactSummary, @JsonKey(name: 'parse_source')  String parseSource, @JsonKey(name: 'leader_decision')  String? leaderDecision, @JsonKey(name: 'leader_reply')  String? leaderReply, @JsonKey(name: 'decided_by')  String? decidedBy, @JsonKey(name: 'decided_at')  DateTime? decidedAt, @JsonKey(name: 'task_title')  String? taskTitle, @JsonKey(name: 'task_state')  TaskState? taskState, @JsonKey(name: 'task_due_at')  DateTime? taskDueAt, @JsonKey(name: 'task_duration_minutes')  int? taskDurationMinutes, @JsonKey(name: 'task_time_mode')  TimeMode? taskTimeMode, @JsonKey(name: 'task_deliverable')  String? taskDeliverable, @JsonKey(name: 'task_checklist')  List<String> taskChecklist, @JsonKey(name: 'task_flex_window_end')  DateTime? taskFlexWindowEnd, @JsonKey(name: 'suggested_assignee_name')  String? suggestedAssigneeName, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TaskNegotiationItem():
return $default(_that.negotiationId,_that.taskId,_that.scopeId,_that.initiatorId,_that.initiatorName,_that.recipientId,_that.recipientName,_that.kind,_that.status,_that.stance,_that.rawMessage,_that.summaryForRecipient,_that.proposedChanges,_that.impactSummary,_that.parseSource,_that.leaderDecision,_that.leaderReply,_that.decidedBy,_that.decidedAt,_that.taskTitle,_that.taskState,_that.taskDueAt,_that.taskDurationMinutes,_that.taskTimeMode,_that.taskDeliverable,_that.taskChecklist,_that.taskFlexWindowEnd,_that.suggestedAssigneeName,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'negotiation_id')  String negotiationId, @JsonKey(name: 'task_id')  String taskId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'initiator_id')  String initiatorId, @JsonKey(name: 'initiator_name')  String? initiatorName, @JsonKey(name: 'recipient_id')  String recipientId, @JsonKey(name: 'recipient_name')  String? recipientName,  TaskNegotiationKind kind,  TaskNegotiationStatus status,  TaskNegotiationStance stance, @JsonKey(name: 'raw_message')  String rawMessage, @JsonKey(name: 'summary_for_recipient')  String summaryForRecipient, @JsonKey(name: 'proposed_changes')  TaskNegotiationProposedChanges proposedChanges, @JsonKey(name: 'impact_summary')  TaskNegotiationImpactSummary impactSummary, @JsonKey(name: 'parse_source')  String parseSource, @JsonKey(name: 'leader_decision')  String? leaderDecision, @JsonKey(name: 'leader_reply')  String? leaderReply, @JsonKey(name: 'decided_by')  String? decidedBy, @JsonKey(name: 'decided_at')  DateTime? decidedAt, @JsonKey(name: 'task_title')  String? taskTitle, @JsonKey(name: 'task_state')  TaskState? taskState, @JsonKey(name: 'task_due_at')  DateTime? taskDueAt, @JsonKey(name: 'task_duration_minutes')  int? taskDurationMinutes, @JsonKey(name: 'task_time_mode')  TimeMode? taskTimeMode, @JsonKey(name: 'task_deliverable')  String? taskDeliverable, @JsonKey(name: 'task_checklist')  List<String> taskChecklist, @JsonKey(name: 'task_flex_window_end')  DateTime? taskFlexWindowEnd, @JsonKey(name: 'suggested_assignee_name')  String? suggestedAssigneeName, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskNegotiationItem() when $default != null:
return $default(_that.negotiationId,_that.taskId,_that.scopeId,_that.initiatorId,_that.initiatorName,_that.recipientId,_that.recipientName,_that.kind,_that.status,_that.stance,_that.rawMessage,_that.summaryForRecipient,_that.proposedChanges,_that.impactSummary,_that.parseSource,_that.leaderDecision,_that.leaderReply,_that.decidedBy,_that.decidedAt,_that.taskTitle,_that.taskState,_that.taskDueAt,_that.taskDurationMinutes,_that.taskTimeMode,_that.taskDeliverable,_that.taskChecklist,_that.taskFlexWindowEnd,_that.suggestedAssigneeName,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskNegotiationItem implements TaskNegotiationItem {
  const _TaskNegotiationItem({@JsonKey(name: 'negotiation_id') required this.negotiationId, @JsonKey(name: 'task_id') required this.taskId, @JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'initiator_id') required this.initiatorId, @JsonKey(name: 'initiator_name') this.initiatorName, @JsonKey(name: 'recipient_id') required this.recipientId, @JsonKey(name: 'recipient_name') this.recipientName, required this.kind, required this.status, required this.stance, @JsonKey(name: 'raw_message') this.rawMessage = '', @JsonKey(name: 'summary_for_recipient') this.summaryForRecipient = '', @JsonKey(name: 'proposed_changes') this.proposedChanges = const TaskNegotiationProposedChanges(), @JsonKey(name: 'impact_summary') this.impactSummary = const TaskNegotiationImpactSummary(), @JsonKey(name: 'parse_source') this.parseSource = 'manual', @JsonKey(name: 'leader_decision') this.leaderDecision, @JsonKey(name: 'leader_reply') this.leaderReply, @JsonKey(name: 'decided_by') this.decidedBy, @JsonKey(name: 'decided_at') this.decidedAt, @JsonKey(name: 'task_title') this.taskTitle, @JsonKey(name: 'task_state') this.taskState, @JsonKey(name: 'task_due_at') this.taskDueAt, @JsonKey(name: 'task_duration_minutes') this.taskDurationMinutes, @JsonKey(name: 'task_time_mode') this.taskTimeMode, @JsonKey(name: 'task_deliverable') this.taskDeliverable, @JsonKey(name: 'task_checklist')  List<String> taskChecklist = const <String>[], @JsonKey(name: 'task_flex_window_end') this.taskFlexWindowEnd, @JsonKey(name: 'suggested_assignee_name') this.suggestedAssigneeName, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _taskChecklist = taskChecklist;
  factory _TaskNegotiationItem.fromJson(Map<String, dynamic> json) => _$TaskNegotiationItemFromJson(json);

@override@JsonKey(name: 'negotiation_id') final  String negotiationId;
@override@JsonKey(name: 'task_id') final  String taskId;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'initiator_id') final  String initiatorId;
@override@JsonKey(name: 'initiator_name') final  String? initiatorName;
@override@JsonKey(name: 'recipient_id') final  String recipientId;
@override@JsonKey(name: 'recipient_name') final  String? recipientName;
@override final  TaskNegotiationKind kind;
@override final  TaskNegotiationStatus status;
@override final  TaskNegotiationStance stance;
@override@JsonKey(name: 'raw_message') final  String rawMessage;
@override@JsonKey(name: 'summary_for_recipient') final  String summaryForRecipient;
@override@JsonKey(name: 'proposed_changes') final  TaskNegotiationProposedChanges proposedChanges;
@override@JsonKey(name: 'impact_summary') final  TaskNegotiationImpactSummary impactSummary;
@override@JsonKey(name: 'parse_source') final  String parseSource;
@override@JsonKey(name: 'leader_decision') final  String? leaderDecision;
@override@JsonKey(name: 'leader_reply') final  String? leaderReply;
@override@JsonKey(name: 'decided_by') final  String? decidedBy;
@override@JsonKey(name: 'decided_at') final  DateTime? decidedAt;
@override@JsonKey(name: 'task_title') final  String? taskTitle;
@override@JsonKey(name: 'task_state') final  TaskState? taskState;
@override@JsonKey(name: 'task_due_at') final  DateTime? taskDueAt;
@override@JsonKey(name: 'task_duration_minutes') final  int? taskDurationMinutes;
@override@JsonKey(name: 'task_time_mode') final  TimeMode? taskTimeMode;
@override@JsonKey(name: 'task_deliverable') final  String? taskDeliverable;
 final  List<String> _taskChecklist;
@override@JsonKey(name: 'task_checklist') List<String> get taskChecklist {
  if (_taskChecklist is EqualUnmodifiableListView) return _taskChecklist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_taskChecklist);
}

@override@JsonKey(name: 'task_flex_window_end') final  DateTime? taskFlexWindowEnd;
@override@JsonKey(name: 'suggested_assignee_name') final  String? suggestedAssigneeName;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskNegotiationItemCopyWith<_TaskNegotiationItem> get copyWith => __$TaskNegotiationItemCopyWithImpl<_TaskNegotiationItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskNegotiationItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskNegotiationItem&&(identical(other.negotiationId, negotiationId) || other.negotiationId == negotiationId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.initiatorId, initiatorId) || other.initiatorId == initiatorId)&&(identical(other.initiatorName, initiatorName) || other.initiatorName == initiatorName)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&(identical(other.recipientName, recipientName) || other.recipientName == recipientName)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.status, status) || other.status == status)&&(identical(other.stance, stance) || other.stance == stance)&&(identical(other.rawMessage, rawMessage) || other.rawMessage == rawMessage)&&(identical(other.summaryForRecipient, summaryForRecipient) || other.summaryForRecipient == summaryForRecipient)&&(identical(other.proposedChanges, proposedChanges) || other.proposedChanges == proposedChanges)&&(identical(other.impactSummary, impactSummary) || other.impactSummary == impactSummary)&&(identical(other.parseSource, parseSource) || other.parseSource == parseSource)&&(identical(other.leaderDecision, leaderDecision) || other.leaderDecision == leaderDecision)&&(identical(other.leaderReply, leaderReply) || other.leaderReply == leaderReply)&&(identical(other.decidedBy, decidedBy) || other.decidedBy == decidedBy)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&(identical(other.taskTitle, taskTitle) || other.taskTitle == taskTitle)&&(identical(other.taskState, taskState) || other.taskState == taskState)&&(identical(other.taskDueAt, taskDueAt) || other.taskDueAt == taskDueAt)&&(identical(other.taskDurationMinutes, taskDurationMinutes) || other.taskDurationMinutes == taskDurationMinutes)&&(identical(other.taskTimeMode, taskTimeMode) || other.taskTimeMode == taskTimeMode)&&(identical(other.taskDeliverable, taskDeliverable) || other.taskDeliverable == taskDeliverable)&&const DeepCollectionEquality().equals(other.taskChecklist, _taskChecklist)&&(identical(other.taskFlexWindowEnd, taskFlexWindowEnd) || other.taskFlexWindowEnd == taskFlexWindowEnd)&&(identical(other.suggestedAssigneeName, suggestedAssigneeName) || other.suggestedAssigneeName == suggestedAssigneeName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,negotiationId,taskId,scopeId,initiatorId,initiatorName,recipientId,recipientName,kind,status,stance,rawMessage,summaryForRecipient,proposedChanges,impactSummary,parseSource,leaderDecision,leaderReply,decidedBy,decidedAt,taskTitle,taskState,taskDueAt,taskDurationMinutes,taskTimeMode,taskDeliverable,const DeepCollectionEquality().hash(_taskChecklist),taskFlexWindowEnd,suggestedAssigneeName,createdAt,updatedAt]);
}

@override
String toString() {
    return 'TaskNegotiationItem(negotiationId: $negotiationId, taskId: $taskId, scopeId: $scopeId, initiatorId: $initiatorId, initiatorName: $initiatorName, recipientId: $recipientId, recipientName: $recipientName, kind: $kind, status: $status, stance: $stance, rawMessage: $rawMessage, summaryForRecipient: $summaryForRecipient, proposedChanges: $proposedChanges, impactSummary: $impactSummary, parseSource: $parseSource, leaderDecision: $leaderDecision, leaderReply: $leaderReply, decidedBy: $decidedBy, decidedAt: $decidedAt, taskTitle: $taskTitle, taskState: $taskState, taskDueAt: $taskDueAt, taskDurationMinutes: $taskDurationMinutes, taskTimeMode: $taskTimeMode, taskDeliverable: $taskDeliverable, taskChecklist: $taskChecklist, taskFlexWindowEnd: $taskFlexWindowEnd, suggestedAssigneeName: $suggestedAssigneeName, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskNegotiationItemCopyWith<$Res> implements $TaskNegotiationItemCopyWith<$Res> {
  factory _$TaskNegotiationItemCopyWith(_TaskNegotiationItem value, $Res Function(_TaskNegotiationItem) _then) = __$TaskNegotiationItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'negotiation_id') String negotiationId,@JsonKey(name: 'task_id') String taskId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'initiator_id') String initiatorId,@JsonKey(name: 'initiator_name') String? initiatorName,@JsonKey(name: 'recipient_id') String recipientId,@JsonKey(name: 'recipient_name') String? recipientName, TaskNegotiationKind kind, TaskNegotiationStatus status, TaskNegotiationStance stance,@JsonKey(name: 'raw_message') String rawMessage,@JsonKey(name: 'summary_for_recipient') String summaryForRecipient,@JsonKey(name: 'proposed_changes') TaskNegotiationProposedChanges proposedChanges,@JsonKey(name: 'impact_summary') TaskNegotiationImpactSummary impactSummary,@JsonKey(name: 'parse_source') String parseSource,@JsonKey(name: 'leader_decision') String? leaderDecision,@JsonKey(name: 'leader_reply') String? leaderReply,@JsonKey(name: 'decided_by') String? decidedBy,@JsonKey(name: 'decided_at') DateTime? decidedAt,@JsonKey(name: 'task_title') String? taskTitle,@JsonKey(name: 'task_state') TaskState? taskState,@JsonKey(name: 'task_due_at') DateTime? taskDueAt,@JsonKey(name: 'task_duration_minutes') int? taskDurationMinutes,@JsonKey(name: 'task_time_mode') TimeMode? taskTimeMode,@JsonKey(name: 'task_deliverable') String? taskDeliverable,@JsonKey(name: 'task_checklist') List<String> taskChecklist,@JsonKey(name: 'task_flex_window_end') DateTime? taskFlexWindowEnd,@JsonKey(name: 'suggested_assignee_name') String? suggestedAssigneeName,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});


@override $TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges;@override $TaskNegotiationImpactSummaryCopyWith<$Res> get impactSummary;

}
/// @nodoc
class __$TaskNegotiationItemCopyWithImpl<$Res>
    implements _$TaskNegotiationItemCopyWith<$Res> {
  __$TaskNegotiationItemCopyWithImpl(this._self, this._then);

  final _TaskNegotiationItem _self;
  final $Res Function(_TaskNegotiationItem) _then;

/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? negotiationId = null,Object? taskId = null,Object? scopeId = null,Object? initiatorId = null,Object? initiatorName = freezed,Object? recipientId = null,Object? recipientName = freezed,Object? kind = null,Object? status = null,Object? stance = null,Object? rawMessage = null,Object? summaryForRecipient = null,Object? proposedChanges = null,Object? impactSummary = null,Object? parseSource = null,Object? leaderDecision = freezed,Object? leaderReply = freezed,Object? decidedBy = freezed,Object? decidedAt = freezed,Object? taskTitle = freezed,Object? taskState = freezed,Object? taskDueAt = freezed,Object? taskDurationMinutes = freezed,Object? taskTimeMode = freezed,Object? taskDeliverable = freezed,Object? taskChecklist = null,Object? taskFlexWindowEnd = freezed,Object? suggestedAssigneeName = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_TaskNegotiationItem(
negotiationId: null == negotiationId ? _self.negotiationId : negotiationId // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,initiatorId: null == initiatorId ? _self.initiatorId : initiatorId // ignore: cast_nullable_to_non_nullable
as String,initiatorName: freezed == initiatorName ? _self.initiatorName : initiatorName // ignore: cast_nullable_to_non_nullable
as String?,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TaskNegotiationKind,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskNegotiationStatus,stance: null == stance ? _self.stance : stance // ignore: cast_nullable_to_non_nullable
as TaskNegotiationStance,rawMessage: null == rawMessage ? _self.rawMessage : rawMessage // ignore: cast_nullable_to_non_nullable
as String,summaryForRecipient: null == summaryForRecipient ? _self.summaryForRecipient : summaryForRecipient // ignore: cast_nullable_to_non_nullable
as String,proposedChanges: null == proposedChanges ? _self.proposedChanges : proposedChanges // ignore: cast_nullable_to_non_nullable
as TaskNegotiationProposedChanges,impactSummary: null == impactSummary ? _self.impactSummary : impactSummary // ignore: cast_nullable_to_non_nullable
as TaskNegotiationImpactSummary,parseSource: null == parseSource ? _self.parseSource : parseSource // ignore: cast_nullable_to_non_nullable
as String,leaderDecision: freezed == leaderDecision ? _self.leaderDecision : leaderDecision // ignore: cast_nullable_to_non_nullable
as String?,leaderReply: freezed == leaderReply ? _self.leaderReply : leaderReply // ignore: cast_nullable_to_non_nullable
as String?,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,taskTitle: freezed == taskTitle ? _self.taskTitle : taskTitle // ignore: cast_nullable_to_non_nullable
as String?,taskState: freezed == taskState ? _self.taskState : taskState // ignore: cast_nullable_to_non_nullable
as TaskState?,taskDueAt: freezed == taskDueAt ? _self.taskDueAt : taskDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,taskDurationMinutes: freezed == taskDurationMinutes ? _self.taskDurationMinutes : taskDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,taskTimeMode: freezed == taskTimeMode ? _self.taskTimeMode : taskTimeMode // ignore: cast_nullable_to_non_nullable
as TimeMode?,taskDeliverable: freezed == taskDeliverable ? _self.taskDeliverable : taskDeliverable // ignore: cast_nullable_to_non_nullable
as String?,taskChecklist: null == taskChecklist ? _self._taskChecklist : taskChecklist // ignore: cast_nullable_to_non_nullable
as List<String>,taskFlexWindowEnd: freezed == taskFlexWindowEnd ? _self.taskFlexWindowEnd : taskFlexWindowEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,suggestedAssigneeName: freezed == suggestedAssigneeName ? _self.suggestedAssigneeName : suggestedAssigneeName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges {
  
  return $TaskNegotiationProposedChangesCopyWith<$Res>(_self.proposedChanges, (value) {
    return _then(_self.copyWith(proposedChanges: value));
  });
}/// Create a copy of TaskNegotiationItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationImpactSummaryCopyWith<$Res> get impactSummary {
  
  return $TaskNegotiationImpactSummaryCopyWith<$Res>(_self.impactSummary, (value) {
    return _then(_self.copyWith(impactSummary: value));
  });
}
}


/// @nodoc
mixin _$RebalanceItem {

@JsonKey(name: 'rebalance_id') String get rebalanceId;@JsonKey(name: 'viewer_role') String get viewerRole;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'team_a_task_id') String? get teamATaskId;@JsonKey(name: 'team_a_task_title') String? get teamATaskTitle;@JsonKey(name: 'team_a_scope_id') String? get teamAScopeId;@JsonKey(name: 'team_a_due_at') DateTime? get teamADueAt;@JsonKey(name: 'team_b_scope_id') String? get teamBScopeId;@JsonKey(name: 'team_b_title') String? get teamBTitle;@JsonKey(name: 'team_b_checklist') List<String>? get teamBChecklist;@JsonKey(name: 'team_b_start_at') DateTime? get teamBStartAt;@JsonKey(name: 'team_b_duration_minutes') int? get teamBDurationMinutes;@JsonKey(name: 'proposed_new_start_at') DateTime? get proposedNewStartAt;@JsonKey(name: 'proposed_new_end_at') DateTime? get proposedNewEndAt;@JsonKey(name: 'slack_summary') String get slackSummary;@JsonKey(name: 'sanitized_reason') String? get sanitizedReason; String get status;@JsonKey(name: 'attempt_count') int get attemptCount;@JsonKey(name: 'last_rejection_reason') String? get lastRejectionReason; int get version;
/// Create a copy of RebalanceItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RebalanceItemCopyWith<RebalanceItem> get copyWith => _$RebalanceItemCopyWithImpl<RebalanceItem>(this as RebalanceItem, _$identity);

  /// Serializes this RebalanceItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RebalanceItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RebalanceItem&&(identical(other.rebalanceId, _this.rebalanceId) || other.rebalanceId == _this.rebalanceId)&&(identical(other.viewerRole, _this.viewerRole) || other.viewerRole == _this.viewerRole)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.teamATaskId, _this.teamATaskId) || other.teamATaskId == _this.teamATaskId)&&(identical(other.teamATaskTitle, _this.teamATaskTitle) || other.teamATaskTitle == _this.teamATaskTitle)&&(identical(other.teamAScopeId, _this.teamAScopeId) || other.teamAScopeId == _this.teamAScopeId)&&(identical(other.teamADueAt, _this.teamADueAt) || other.teamADueAt == _this.teamADueAt)&&(identical(other.teamBScopeId, _this.teamBScopeId) || other.teamBScopeId == _this.teamBScopeId)&&(identical(other.teamBTitle, _this.teamBTitle) || other.teamBTitle == _this.teamBTitle)&&const DeepCollectionEquality().equals(other.teamBChecklist, _this.teamBChecklist)&&(identical(other.teamBStartAt, _this.teamBStartAt) || other.teamBStartAt == _this.teamBStartAt)&&(identical(other.teamBDurationMinutes, _this.teamBDurationMinutes) || other.teamBDurationMinutes == _this.teamBDurationMinutes)&&(identical(other.proposedNewStartAt, _this.proposedNewStartAt) || other.proposedNewStartAt == _this.proposedNewStartAt)&&(identical(other.proposedNewEndAt, _this.proposedNewEndAt) || other.proposedNewEndAt == _this.proposedNewEndAt)&&(identical(other.slackSummary, _this.slackSummary) || other.slackSummary == _this.slackSummary)&&(identical(other.sanitizedReason, _this.sanitizedReason) || other.sanitizedReason == _this.sanitizedReason)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.attemptCount, _this.attemptCount) || other.attemptCount == _this.attemptCount)&&(identical(other.lastRejectionReason, _this.lastRejectionReason) || other.lastRejectionReason == _this.lastRejectionReason)&&(identical(other.version, _this.version) || other.version == _this.version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RebalanceItem;
  return Object.hashAll([runtimeType,_this.rebalanceId,_this.viewerRole,_this.userId,_this.teamATaskId,_this.teamATaskTitle,_this.teamAScopeId,_this.teamADueAt,_this.teamBScopeId,_this.teamBTitle,const DeepCollectionEquality().hash(_this.teamBChecklist),_this.teamBStartAt,_this.teamBDurationMinutes,_this.proposedNewStartAt,_this.proposedNewEndAt,_this.slackSummary,_this.sanitizedReason,_this.status,_this.attemptCount,_this.lastRejectionReason,_this.version]);
}

@override
String toString() {
  final _this = this as RebalanceItem;
  return 'RebalanceItem(rebalanceId: ${_this.rebalanceId}, viewerRole: ${_this.viewerRole}, userId: ${_this.userId}, teamATaskId: ${_this.teamATaskId}, teamATaskTitle: ${_this.teamATaskTitle}, teamAScopeId: ${_this.teamAScopeId}, teamADueAt: ${_this.teamADueAt}, teamBScopeId: ${_this.teamBScopeId}, teamBTitle: ${_this.teamBTitle}, teamBChecklist: ${_this.teamBChecklist}, teamBStartAt: ${_this.teamBStartAt}, teamBDurationMinutes: ${_this.teamBDurationMinutes}, proposedNewStartAt: ${_this.proposedNewStartAt}, proposedNewEndAt: ${_this.proposedNewEndAt}, slackSummary: ${_this.slackSummary}, sanitizedReason: ${_this.sanitizedReason}, status: ${_this.status}, attemptCount: ${_this.attemptCount}, lastRejectionReason: ${_this.lastRejectionReason}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $RebalanceItemCopyWith<$Res>  {
  factory $RebalanceItemCopyWith(RebalanceItem value, $Res Function(RebalanceItem) _then) = _$RebalanceItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'rebalance_id') String rebalanceId,@JsonKey(name: 'viewer_role') String viewerRole,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'team_a_task_id') String? teamATaskId,@JsonKey(name: 'team_a_task_title') String? teamATaskTitle,@JsonKey(name: 'team_a_scope_id') String? teamAScopeId,@JsonKey(name: 'team_a_due_at') DateTime? teamADueAt,@JsonKey(name: 'team_b_scope_id') String? teamBScopeId,@JsonKey(name: 'team_b_title') String? teamBTitle,@JsonKey(name: 'team_b_checklist') List<String>? teamBChecklist,@JsonKey(name: 'team_b_start_at') DateTime? teamBStartAt,@JsonKey(name: 'team_b_duration_minutes') int? teamBDurationMinutes,@JsonKey(name: 'proposed_new_start_at') DateTime? proposedNewStartAt,@JsonKey(name: 'proposed_new_end_at') DateTime? proposedNewEndAt,@JsonKey(name: 'slack_summary') String slackSummary,@JsonKey(name: 'sanitized_reason') String? sanitizedReason, String status,@JsonKey(name: 'attempt_count') int attemptCount,@JsonKey(name: 'last_rejection_reason') String? lastRejectionReason, int version
});




}
/// @nodoc
class _$RebalanceItemCopyWithImpl<$Res>
    implements $RebalanceItemCopyWith<$Res> {
  _$RebalanceItemCopyWithImpl(this._self, this._then);

  final RebalanceItem _self;
  final $Res Function(RebalanceItem) _then;

/// Create a copy of RebalanceItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rebalanceId = null,Object? viewerRole = null,Object? userId = null,Object? teamATaskId = freezed,Object? teamATaskTitle = freezed,Object? teamAScopeId = freezed,Object? teamADueAt = freezed,Object? teamBScopeId = freezed,Object? teamBTitle = freezed,Object? teamBChecklist = freezed,Object? teamBStartAt = freezed,Object? teamBDurationMinutes = freezed,Object? proposedNewStartAt = freezed,Object? proposedNewEndAt = freezed,Object? slackSummary = null,Object? sanitizedReason = freezed,Object? status = null,Object? attemptCount = null,Object? lastRejectionReason = freezed,Object? version = null,}) {
  return _then(RebalanceItem(
rebalanceId: null == rebalanceId ? _self.rebalanceId : rebalanceId // ignore: cast_nullable_to_non_nullable
as String,viewerRole: null == viewerRole ? _self.viewerRole : viewerRole // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,teamATaskId: freezed == teamATaskId ? _self.teamATaskId : teamATaskId // ignore: cast_nullable_to_non_nullable
as String?,teamATaskTitle: freezed == teamATaskTitle ? _self.teamATaskTitle : teamATaskTitle // ignore: cast_nullable_to_non_nullable
as String?,teamAScopeId: freezed == teamAScopeId ? _self.teamAScopeId : teamAScopeId // ignore: cast_nullable_to_non_nullable
as String?,teamADueAt: freezed == teamADueAt ? _self.teamADueAt : teamADueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,teamBScopeId: freezed == teamBScopeId ? _self.teamBScopeId : teamBScopeId // ignore: cast_nullable_to_non_nullable
as String?,teamBTitle: freezed == teamBTitle ? _self.teamBTitle : teamBTitle // ignore: cast_nullable_to_non_nullable
as String?,teamBChecklist: freezed == teamBChecklist ? _self.teamBChecklist : teamBChecklist // ignore: cast_nullable_to_non_nullable
as List<String>?,teamBStartAt: freezed == teamBStartAt ? _self.teamBStartAt : teamBStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,teamBDurationMinutes: freezed == teamBDurationMinutes ? _self.teamBDurationMinutes : teamBDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,proposedNewStartAt: freezed == proposedNewStartAt ? _self.proposedNewStartAt : proposedNewStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,proposedNewEndAt: freezed == proposedNewEndAt ? _self.proposedNewEndAt : proposedNewEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,slackSummary: null == slackSummary ? _self.slackSummary : slackSummary // ignore: cast_nullable_to_non_nullable
as String,sanitizedReason: freezed == sanitizedReason ? _self.sanitizedReason : sanitizedReason // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,attemptCount: null == attemptCount ? _self.attemptCount : attemptCount // ignore: cast_nullable_to_non_nullable
as int,lastRejectionReason: freezed == lastRejectionReason ? _self.lastRejectionReason : lastRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RebalanceItem].
extension RebalanceItemPatterns on RebalanceItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RebalanceItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RebalanceItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RebalanceItem value)  $default,){
final _that = this;
switch (_that) {
case _RebalanceItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RebalanceItem value)?  $default,){
final _that = this;
switch (_that) {
case _RebalanceItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'rebalance_id')  String rebalanceId, @JsonKey(name: 'viewer_role')  String viewerRole, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'team_a_task_id')  String? teamATaskId, @JsonKey(name: 'team_a_task_title')  String? teamATaskTitle, @JsonKey(name: 'team_a_scope_id')  String? teamAScopeId, @JsonKey(name: 'team_a_due_at')  DateTime? teamADueAt, @JsonKey(name: 'team_b_scope_id')  String? teamBScopeId, @JsonKey(name: 'team_b_title')  String? teamBTitle, @JsonKey(name: 'team_b_checklist')  List<String>? teamBChecklist, @JsonKey(name: 'team_b_start_at')  DateTime? teamBStartAt, @JsonKey(name: 'team_b_duration_minutes')  int? teamBDurationMinutes, @JsonKey(name: 'proposed_new_start_at')  DateTime? proposedNewStartAt, @JsonKey(name: 'proposed_new_end_at')  DateTime? proposedNewEndAt, @JsonKey(name: 'slack_summary')  String slackSummary, @JsonKey(name: 'sanitized_reason')  String? sanitizedReason,  String status, @JsonKey(name: 'attempt_count')  int attemptCount, @JsonKey(name: 'last_rejection_reason')  String? lastRejectionReason,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RebalanceItem() when $default != null:
return $default(_that.rebalanceId,_that.viewerRole,_that.userId,_that.teamATaskId,_that.teamATaskTitle,_that.teamAScopeId,_that.teamADueAt,_that.teamBScopeId,_that.teamBTitle,_that.teamBChecklist,_that.teamBStartAt,_that.teamBDurationMinutes,_that.proposedNewStartAt,_that.proposedNewEndAt,_that.slackSummary,_that.sanitizedReason,_that.status,_that.attemptCount,_that.lastRejectionReason,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'rebalance_id')  String rebalanceId, @JsonKey(name: 'viewer_role')  String viewerRole, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'team_a_task_id')  String? teamATaskId, @JsonKey(name: 'team_a_task_title')  String? teamATaskTitle, @JsonKey(name: 'team_a_scope_id')  String? teamAScopeId, @JsonKey(name: 'team_a_due_at')  DateTime? teamADueAt, @JsonKey(name: 'team_b_scope_id')  String? teamBScopeId, @JsonKey(name: 'team_b_title')  String? teamBTitle, @JsonKey(name: 'team_b_checklist')  List<String>? teamBChecklist, @JsonKey(name: 'team_b_start_at')  DateTime? teamBStartAt, @JsonKey(name: 'team_b_duration_minutes')  int? teamBDurationMinutes, @JsonKey(name: 'proposed_new_start_at')  DateTime? proposedNewStartAt, @JsonKey(name: 'proposed_new_end_at')  DateTime? proposedNewEndAt, @JsonKey(name: 'slack_summary')  String slackSummary, @JsonKey(name: 'sanitized_reason')  String? sanitizedReason,  String status, @JsonKey(name: 'attempt_count')  int attemptCount, @JsonKey(name: 'last_rejection_reason')  String? lastRejectionReason,  int version)  $default,) {final _that = this;
switch (_that) {
case _RebalanceItem():
return $default(_that.rebalanceId,_that.viewerRole,_that.userId,_that.teamATaskId,_that.teamATaskTitle,_that.teamAScopeId,_that.teamADueAt,_that.teamBScopeId,_that.teamBTitle,_that.teamBChecklist,_that.teamBStartAt,_that.teamBDurationMinutes,_that.proposedNewStartAt,_that.proposedNewEndAt,_that.slackSummary,_that.sanitizedReason,_that.status,_that.attemptCount,_that.lastRejectionReason,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'rebalance_id')  String rebalanceId, @JsonKey(name: 'viewer_role')  String viewerRole, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'team_a_task_id')  String? teamATaskId, @JsonKey(name: 'team_a_task_title')  String? teamATaskTitle, @JsonKey(name: 'team_a_scope_id')  String? teamAScopeId, @JsonKey(name: 'team_a_due_at')  DateTime? teamADueAt, @JsonKey(name: 'team_b_scope_id')  String? teamBScopeId, @JsonKey(name: 'team_b_title')  String? teamBTitle, @JsonKey(name: 'team_b_checklist')  List<String>? teamBChecklist, @JsonKey(name: 'team_b_start_at')  DateTime? teamBStartAt, @JsonKey(name: 'team_b_duration_minutes')  int? teamBDurationMinutes, @JsonKey(name: 'proposed_new_start_at')  DateTime? proposedNewStartAt, @JsonKey(name: 'proposed_new_end_at')  DateTime? proposedNewEndAt, @JsonKey(name: 'slack_summary')  String slackSummary, @JsonKey(name: 'sanitized_reason')  String? sanitizedReason,  String status, @JsonKey(name: 'attempt_count')  int attemptCount, @JsonKey(name: 'last_rejection_reason')  String? lastRejectionReason,  int version)?  $default,) {final _that = this;
switch (_that) {
case _RebalanceItem() when $default != null:
return $default(_that.rebalanceId,_that.viewerRole,_that.userId,_that.teamATaskId,_that.teamATaskTitle,_that.teamAScopeId,_that.teamADueAt,_that.teamBScopeId,_that.teamBTitle,_that.teamBChecklist,_that.teamBStartAt,_that.teamBDurationMinutes,_that.proposedNewStartAt,_that.proposedNewEndAt,_that.slackSummary,_that.sanitizedReason,_that.status,_that.attemptCount,_that.lastRejectionReason,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RebalanceItem implements RebalanceItem {
  const _RebalanceItem({@JsonKey(name: 'rebalance_id') required this.rebalanceId, @JsonKey(name: 'viewer_role') required this.viewerRole, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'team_a_task_id') this.teamATaskId, @JsonKey(name: 'team_a_task_title') this.teamATaskTitle, @JsonKey(name: 'team_a_scope_id') this.teamAScopeId, @JsonKey(name: 'team_a_due_at') this.teamADueAt, @JsonKey(name: 'team_b_scope_id') this.teamBScopeId, @JsonKey(name: 'team_b_title') this.teamBTitle, @JsonKey(name: 'team_b_checklist')  List<String>? teamBChecklist, @JsonKey(name: 'team_b_start_at') this.teamBStartAt, @JsonKey(name: 'team_b_duration_minutes') this.teamBDurationMinutes, @JsonKey(name: 'proposed_new_start_at') this.proposedNewStartAt, @JsonKey(name: 'proposed_new_end_at') this.proposedNewEndAt, @JsonKey(name: 'slack_summary') this.slackSummary = '', @JsonKey(name: 'sanitized_reason') this.sanitizedReason, required this.status, @JsonKey(name: 'attempt_count') this.attemptCount = 1, @JsonKey(name: 'last_rejection_reason') this.lastRejectionReason, this.version = 1}): _teamBChecklist = teamBChecklist;
  factory _RebalanceItem.fromJson(Map<String, dynamic> json) => _$RebalanceItemFromJson(json);

@override@JsonKey(name: 'rebalance_id') final  String rebalanceId;
@override@JsonKey(name: 'viewer_role') final  String viewerRole;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'team_a_task_id') final  String? teamATaskId;
@override@JsonKey(name: 'team_a_task_title') final  String? teamATaskTitle;
@override@JsonKey(name: 'team_a_scope_id') final  String? teamAScopeId;
@override@JsonKey(name: 'team_a_due_at') final  DateTime? teamADueAt;
@override@JsonKey(name: 'team_b_scope_id') final  String? teamBScopeId;
@override@JsonKey(name: 'team_b_title') final  String? teamBTitle;
 final  List<String>? _teamBChecklist;
@override@JsonKey(name: 'team_b_checklist') List<String>? get teamBChecklist {
  final value = _teamBChecklist;
  if (value == null) return null;
  if (_teamBChecklist is EqualUnmodifiableListView) return _teamBChecklist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'team_b_start_at') final  DateTime? teamBStartAt;
@override@JsonKey(name: 'team_b_duration_minutes') final  int? teamBDurationMinutes;
@override@JsonKey(name: 'proposed_new_start_at') final  DateTime? proposedNewStartAt;
@override@JsonKey(name: 'proposed_new_end_at') final  DateTime? proposedNewEndAt;
@override@JsonKey(name: 'slack_summary') final  String slackSummary;
@override@JsonKey(name: 'sanitized_reason') final  String? sanitizedReason;
@override final  String status;
@override@JsonKey(name: 'attempt_count') final  int attemptCount;
@override@JsonKey(name: 'last_rejection_reason') final  String? lastRejectionReason;
@override@JsonKey() final  int version;

/// Create a copy of RebalanceItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RebalanceItemCopyWith<_RebalanceItem> get copyWith => __$RebalanceItemCopyWithImpl<_RebalanceItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RebalanceItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RebalanceItem&&(identical(other.rebalanceId, rebalanceId) || other.rebalanceId == rebalanceId)&&(identical(other.viewerRole, viewerRole) || other.viewerRole == viewerRole)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.teamATaskId, teamATaskId) || other.teamATaskId == teamATaskId)&&(identical(other.teamATaskTitle, teamATaskTitle) || other.teamATaskTitle == teamATaskTitle)&&(identical(other.teamAScopeId, teamAScopeId) || other.teamAScopeId == teamAScopeId)&&(identical(other.teamADueAt, teamADueAt) || other.teamADueAt == teamADueAt)&&(identical(other.teamBScopeId, teamBScopeId) || other.teamBScopeId == teamBScopeId)&&(identical(other.teamBTitle, teamBTitle) || other.teamBTitle == teamBTitle)&&const DeepCollectionEquality().equals(other.teamBChecklist, _teamBChecklist)&&(identical(other.teamBStartAt, teamBStartAt) || other.teamBStartAt == teamBStartAt)&&(identical(other.teamBDurationMinutes, teamBDurationMinutes) || other.teamBDurationMinutes == teamBDurationMinutes)&&(identical(other.proposedNewStartAt, proposedNewStartAt) || other.proposedNewStartAt == proposedNewStartAt)&&(identical(other.proposedNewEndAt, proposedNewEndAt) || other.proposedNewEndAt == proposedNewEndAt)&&(identical(other.slackSummary, slackSummary) || other.slackSummary == slackSummary)&&(identical(other.sanitizedReason, sanitizedReason) || other.sanitizedReason == sanitizedReason)&&(identical(other.status, status) || other.status == status)&&(identical(other.attemptCount, attemptCount) || other.attemptCount == attemptCount)&&(identical(other.lastRejectionReason, lastRejectionReason) || other.lastRejectionReason == lastRejectionReason)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,rebalanceId,viewerRole,userId,teamATaskId,teamATaskTitle,teamAScopeId,teamADueAt,teamBScopeId,teamBTitle,const DeepCollectionEquality().hash(_teamBChecklist),teamBStartAt,teamBDurationMinutes,proposedNewStartAt,proposedNewEndAt,slackSummary,sanitizedReason,status,attemptCount,lastRejectionReason,version]);
}

@override
String toString() {
    return 'RebalanceItem(rebalanceId: $rebalanceId, viewerRole: $viewerRole, userId: $userId, teamATaskId: $teamATaskId, teamATaskTitle: $teamATaskTitle, teamAScopeId: $teamAScopeId, teamADueAt: $teamADueAt, teamBScopeId: $teamBScopeId, teamBTitle: $teamBTitle, teamBChecklist: $teamBChecklist, teamBStartAt: $teamBStartAt, teamBDurationMinutes: $teamBDurationMinutes, proposedNewStartAt: $proposedNewStartAt, proposedNewEndAt: $proposedNewEndAt, slackSummary: $slackSummary, sanitizedReason: $sanitizedReason, status: $status, attemptCount: $attemptCount, lastRejectionReason: $lastRejectionReason, version: $version)';
}


}

/// @nodoc
abstract mixin class _$RebalanceItemCopyWith<$Res> implements $RebalanceItemCopyWith<$Res> {
  factory _$RebalanceItemCopyWith(_RebalanceItem value, $Res Function(_RebalanceItem) _then) = __$RebalanceItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'rebalance_id') String rebalanceId,@JsonKey(name: 'viewer_role') String viewerRole,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'team_a_task_id') String? teamATaskId,@JsonKey(name: 'team_a_task_title') String? teamATaskTitle,@JsonKey(name: 'team_a_scope_id') String? teamAScopeId,@JsonKey(name: 'team_a_due_at') DateTime? teamADueAt,@JsonKey(name: 'team_b_scope_id') String? teamBScopeId,@JsonKey(name: 'team_b_title') String? teamBTitle,@JsonKey(name: 'team_b_checklist') List<String>? teamBChecklist,@JsonKey(name: 'team_b_start_at') DateTime? teamBStartAt,@JsonKey(name: 'team_b_duration_minutes') int? teamBDurationMinutes,@JsonKey(name: 'proposed_new_start_at') DateTime? proposedNewStartAt,@JsonKey(name: 'proposed_new_end_at') DateTime? proposedNewEndAt,@JsonKey(name: 'slack_summary') String slackSummary,@JsonKey(name: 'sanitized_reason') String? sanitizedReason, String status,@JsonKey(name: 'attempt_count') int attemptCount,@JsonKey(name: 'last_rejection_reason') String? lastRejectionReason, int version
});




}
/// @nodoc
class __$RebalanceItemCopyWithImpl<$Res>
    implements _$RebalanceItemCopyWith<$Res> {
  __$RebalanceItemCopyWithImpl(this._self, this._then);

  final _RebalanceItem _self;
  final $Res Function(_RebalanceItem) _then;

/// Create a copy of RebalanceItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rebalanceId = null,Object? viewerRole = null,Object? userId = null,Object? teamATaskId = freezed,Object? teamATaskTitle = freezed,Object? teamAScopeId = freezed,Object? teamADueAt = freezed,Object? teamBScopeId = freezed,Object? teamBTitle = freezed,Object? teamBChecklist = freezed,Object? teamBStartAt = freezed,Object? teamBDurationMinutes = freezed,Object? proposedNewStartAt = freezed,Object? proposedNewEndAt = freezed,Object? slackSummary = null,Object? sanitizedReason = freezed,Object? status = null,Object? attemptCount = null,Object? lastRejectionReason = freezed,Object? version = null,}) {
  return _then(_RebalanceItem(
rebalanceId: null == rebalanceId ? _self.rebalanceId : rebalanceId // ignore: cast_nullable_to_non_nullable
as String,viewerRole: null == viewerRole ? _self.viewerRole : viewerRole // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,teamATaskId: freezed == teamATaskId ? _self.teamATaskId : teamATaskId // ignore: cast_nullable_to_non_nullable
as String?,teamATaskTitle: freezed == teamATaskTitle ? _self.teamATaskTitle : teamATaskTitle // ignore: cast_nullable_to_non_nullable
as String?,teamAScopeId: freezed == teamAScopeId ? _self.teamAScopeId : teamAScopeId // ignore: cast_nullable_to_non_nullable
as String?,teamADueAt: freezed == teamADueAt ? _self.teamADueAt : teamADueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,teamBScopeId: freezed == teamBScopeId ? _self.teamBScopeId : teamBScopeId // ignore: cast_nullable_to_non_nullable
as String?,teamBTitle: freezed == teamBTitle ? _self.teamBTitle : teamBTitle // ignore: cast_nullable_to_non_nullable
as String?,teamBChecklist: freezed == teamBChecklist ? _self._teamBChecklist : teamBChecklist // ignore: cast_nullable_to_non_nullable
as List<String>?,teamBStartAt: freezed == teamBStartAt ? _self.teamBStartAt : teamBStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,teamBDurationMinutes: freezed == teamBDurationMinutes ? _self.teamBDurationMinutes : teamBDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,proposedNewStartAt: freezed == proposedNewStartAt ? _self.proposedNewStartAt : proposedNewStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,proposedNewEndAt: freezed == proposedNewEndAt ? _self.proposedNewEndAt : proposedNewEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,slackSummary: null == slackSummary ? _self.slackSummary : slackSummary // ignore: cast_nullable_to_non_nullable
as String,sanitizedReason: freezed == sanitizedReason ? _self.sanitizedReason : sanitizedReason // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,attemptCount: null == attemptCount ? _self.attemptCount : attemptCount // ignore: cast_nullable_to_non_nullable
as int,lastRejectionReason: freezed == lastRejectionReason ? _self.lastRejectionReason : lastRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MyScheduleResponse {

@JsonKey(name: 'scheduled_tasks') List<TaskCard> get scheduledTasks;@JsonKey(name: 'flex_tasks') List<TaskCard> get flexTasks;@JsonKey(name: 'rebalance_requests') List<RebalanceItem> get rebalanceRequests;
/// Create a copy of MyScheduleResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyScheduleResponseCopyWith<MyScheduleResponse> get copyWith => _$MyScheduleResponseCopyWithImpl<MyScheduleResponse>(this as MyScheduleResponse, _$identity);

  /// Serializes this MyScheduleResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyScheduleResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyScheduleResponse&&const DeepCollectionEquality().equals(other.scheduledTasks, _this.scheduledTasks)&&const DeepCollectionEquality().equals(other.flexTasks, _this.flexTasks)&&const DeepCollectionEquality().equals(other.rebalanceRequests, _this.rebalanceRequests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyScheduleResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.scheduledTasks),const DeepCollectionEquality().hash(_this.flexTasks),const DeepCollectionEquality().hash(_this.rebalanceRequests));
}

@override
String toString() {
  final _this = this as MyScheduleResponse;
  return 'MyScheduleResponse(scheduledTasks: ${_this.scheduledTasks}, flexTasks: ${_this.flexTasks}, rebalanceRequests: ${_this.rebalanceRequests})';
}


}

/// @nodoc
abstract mixin class $MyScheduleResponseCopyWith<$Res>  {
  factory $MyScheduleResponseCopyWith(MyScheduleResponse value, $Res Function(MyScheduleResponse) _then) = _$MyScheduleResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scheduled_tasks') List<TaskCard> scheduledTasks,@JsonKey(name: 'flex_tasks') List<TaskCard> flexTasks,@JsonKey(name: 'rebalance_requests') List<RebalanceItem> rebalanceRequests
});




}
/// @nodoc
class _$MyScheduleResponseCopyWithImpl<$Res>
    implements $MyScheduleResponseCopyWith<$Res> {
  _$MyScheduleResponseCopyWithImpl(this._self, this._then);

  final MyScheduleResponse _self;
  final $Res Function(MyScheduleResponse) _then;

/// Create a copy of MyScheduleResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scheduledTasks = null,Object? flexTasks = null,Object? rebalanceRequests = null,}) {
  return _then(MyScheduleResponse(
scheduledTasks: null == scheduledTasks ? _self.scheduledTasks : scheduledTasks // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,flexTasks: null == flexTasks ? _self.flexTasks : flexTasks // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,rebalanceRequests: null == rebalanceRequests ? _self.rebalanceRequests : rebalanceRequests // ignore: cast_nullable_to_non_nullable
as List<RebalanceItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyScheduleResponse].
extension MyScheduleResponsePatterns on MyScheduleResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyScheduleResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyScheduleResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyScheduleResponse value)  $default,){
final _that = this;
switch (_that) {
case _MyScheduleResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyScheduleResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MyScheduleResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scheduled_tasks')  List<TaskCard> scheduledTasks, @JsonKey(name: 'flex_tasks')  List<TaskCard> flexTasks, @JsonKey(name: 'rebalance_requests')  List<RebalanceItem> rebalanceRequests)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyScheduleResponse() when $default != null:
return $default(_that.scheduledTasks,_that.flexTasks,_that.rebalanceRequests);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scheduled_tasks')  List<TaskCard> scheduledTasks, @JsonKey(name: 'flex_tasks')  List<TaskCard> flexTasks, @JsonKey(name: 'rebalance_requests')  List<RebalanceItem> rebalanceRequests)  $default,) {final _that = this;
switch (_that) {
case _MyScheduleResponse():
return $default(_that.scheduledTasks,_that.flexTasks,_that.rebalanceRequests);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scheduled_tasks')  List<TaskCard> scheduledTasks, @JsonKey(name: 'flex_tasks')  List<TaskCard> flexTasks, @JsonKey(name: 'rebalance_requests')  List<RebalanceItem> rebalanceRequests)?  $default,) {final _that = this;
switch (_that) {
case _MyScheduleResponse() when $default != null:
return $default(_that.scheduledTasks,_that.flexTasks,_that.rebalanceRequests);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MyScheduleResponse implements MyScheduleResponse {
  const _MyScheduleResponse({@JsonKey(name: 'scheduled_tasks')  List<TaskCard> scheduledTasks = const <TaskCard>[], @JsonKey(name: 'flex_tasks')  List<TaskCard> flexTasks = const <TaskCard>[], @JsonKey(name: 'rebalance_requests')  List<RebalanceItem> rebalanceRequests = const <RebalanceItem>[]}): _scheduledTasks = scheduledTasks,_flexTasks = flexTasks,_rebalanceRequests = rebalanceRequests;
  factory _MyScheduleResponse.fromJson(Map<String, dynamic> json) => _$MyScheduleResponseFromJson(json);

 final  List<TaskCard> _scheduledTasks;
@override@JsonKey(name: 'scheduled_tasks') List<TaskCard> get scheduledTasks {
  if (_scheduledTasks is EqualUnmodifiableListView) return _scheduledTasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scheduledTasks);
}

 final  List<TaskCard> _flexTasks;
@override@JsonKey(name: 'flex_tasks') List<TaskCard> get flexTasks {
  if (_flexTasks is EqualUnmodifiableListView) return _flexTasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_flexTasks);
}

 final  List<RebalanceItem> _rebalanceRequests;
@override@JsonKey(name: 'rebalance_requests') List<RebalanceItem> get rebalanceRequests {
  if (_rebalanceRequests is EqualUnmodifiableListView) return _rebalanceRequests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rebalanceRequests);
}


/// Create a copy of MyScheduleResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyScheduleResponseCopyWith<_MyScheduleResponse> get copyWith => __$MyScheduleResponseCopyWithImpl<_MyScheduleResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyScheduleResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyScheduleResponse&&const DeepCollectionEquality().equals(other.scheduledTasks, _scheduledTasks)&&const DeepCollectionEquality().equals(other.flexTasks, _flexTasks)&&const DeepCollectionEquality().equals(other.rebalanceRequests, _rebalanceRequests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_scheduledTasks),const DeepCollectionEquality().hash(_flexTasks),const DeepCollectionEquality().hash(_rebalanceRequests));
}

@override
String toString() {
    return 'MyScheduleResponse(scheduledTasks: $scheduledTasks, flexTasks: $flexTasks, rebalanceRequests: $rebalanceRequests)';
}


}

/// @nodoc
abstract mixin class _$MyScheduleResponseCopyWith<$Res> implements $MyScheduleResponseCopyWith<$Res> {
  factory _$MyScheduleResponseCopyWith(_MyScheduleResponse value, $Res Function(_MyScheduleResponse) _then) = __$MyScheduleResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scheduled_tasks') List<TaskCard> scheduledTasks,@JsonKey(name: 'flex_tasks') List<TaskCard> flexTasks,@JsonKey(name: 'rebalance_requests') List<RebalanceItem> rebalanceRequests
});




}
/// @nodoc
class __$MyScheduleResponseCopyWithImpl<$Res>
    implements _$MyScheduleResponseCopyWith<$Res> {
  __$MyScheduleResponseCopyWithImpl(this._self, this._then);

  final _MyScheduleResponse _self;
  final $Res Function(_MyScheduleResponse) _then;

/// Create a copy of MyScheduleResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scheduledTasks = null,Object? flexTasks = null,Object? rebalanceRequests = null,}) {
  return _then(_MyScheduleResponse(
scheduledTasks: null == scheduledTasks ? _self._scheduledTasks : scheduledTasks // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,flexTasks: null == flexTasks ? _self._flexTasks : flexTasks // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,rebalanceRequests: null == rebalanceRequests ? _self._rebalanceRequests : rebalanceRequests // ignore: cast_nullable_to_non_nullable
as List<RebalanceItem>,
  ));
}


}


/// @nodoc
mixin _$MyInboxResponse {

@JsonKey(name: 'cancelled_notices') List<TaskCard> get cancelledNotices; List<TaskCard> get conflicts;@JsonKey(name: 'pending_confirm') List<TaskCard> get pendingConfirm;@JsonKey(name: 'slot_requests') List<TaskCard> get slotRequests;@JsonKey(name: 'my_rebalances') List<RebalanceItem> get myRebalances;@JsonKey(name: 'team_a_approvals') List<RebalanceItem> get teamAApprovals;@JsonKey(name: 'task_negotiations') List<TaskNegotiationItem> get taskNegotiations;
/// Create a copy of MyInboxResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyInboxResponseCopyWith<MyInboxResponse> get copyWith => _$MyInboxResponseCopyWithImpl<MyInboxResponse>(this as MyInboxResponse, _$identity);

  /// Serializes this MyInboxResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyInboxResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyInboxResponse&&const DeepCollectionEquality().equals(other.cancelledNotices, _this.cancelledNotices)&&const DeepCollectionEquality().equals(other.conflicts, _this.conflicts)&&const DeepCollectionEquality().equals(other.pendingConfirm, _this.pendingConfirm)&&const DeepCollectionEquality().equals(other.slotRequests, _this.slotRequests)&&const DeepCollectionEquality().equals(other.myRebalances, _this.myRebalances)&&const DeepCollectionEquality().equals(other.teamAApprovals, _this.teamAApprovals)&&const DeepCollectionEquality().equals(other.taskNegotiations, _this.taskNegotiations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyInboxResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.cancelledNotices),const DeepCollectionEquality().hash(_this.conflicts),const DeepCollectionEquality().hash(_this.pendingConfirm),const DeepCollectionEquality().hash(_this.slotRequests),const DeepCollectionEquality().hash(_this.myRebalances),const DeepCollectionEquality().hash(_this.teamAApprovals),const DeepCollectionEquality().hash(_this.taskNegotiations));
}

@override
String toString() {
  final _this = this as MyInboxResponse;
  return 'MyInboxResponse(cancelledNotices: ${_this.cancelledNotices}, conflicts: ${_this.conflicts}, pendingConfirm: ${_this.pendingConfirm}, slotRequests: ${_this.slotRequests}, myRebalances: ${_this.myRebalances}, teamAApprovals: ${_this.teamAApprovals}, taskNegotiations: ${_this.taskNegotiations})';
}


}

/// @nodoc
abstract mixin class $MyInboxResponseCopyWith<$Res>  {
  factory $MyInboxResponseCopyWith(MyInboxResponse value, $Res Function(MyInboxResponse) _then) = _$MyInboxResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'cancelled_notices') List<TaskCard> cancelledNotices, List<TaskCard> conflicts,@JsonKey(name: 'pending_confirm') List<TaskCard> pendingConfirm,@JsonKey(name: 'slot_requests') List<TaskCard> slotRequests,@JsonKey(name: 'my_rebalances') List<RebalanceItem> myRebalances,@JsonKey(name: 'team_a_approvals') List<RebalanceItem> teamAApprovals,@JsonKey(name: 'task_negotiations') List<TaskNegotiationItem> taskNegotiations
});




}
/// @nodoc
class _$MyInboxResponseCopyWithImpl<$Res>
    implements $MyInboxResponseCopyWith<$Res> {
  _$MyInboxResponseCopyWithImpl(this._self, this._then);

  final MyInboxResponse _self;
  final $Res Function(MyInboxResponse) _then;

/// Create a copy of MyInboxResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cancelledNotices = null,Object? conflicts = null,Object? pendingConfirm = null,Object? slotRequests = null,Object? myRebalances = null,Object? teamAApprovals = null,Object? taskNegotiations = null,}) {
  return _then(MyInboxResponse(
cancelledNotices: null == cancelledNotices ? _self.cancelledNotices : cancelledNotices // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,pendingConfirm: null == pendingConfirm ? _self.pendingConfirm : pendingConfirm // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,slotRequests: null == slotRequests ? _self.slotRequests : slotRequests // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,myRebalances: null == myRebalances ? _self.myRebalances : myRebalances // ignore: cast_nullable_to_non_nullable
as List<RebalanceItem>,teamAApprovals: null == teamAApprovals ? _self.teamAApprovals : teamAApprovals // ignore: cast_nullable_to_non_nullable
as List<RebalanceItem>,taskNegotiations: null == taskNegotiations ? _self.taskNegotiations : taskNegotiations // ignore: cast_nullable_to_non_nullable
as List<TaskNegotiationItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyInboxResponse].
extension MyInboxResponsePatterns on MyInboxResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyInboxResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyInboxResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyInboxResponse value)  $default,){
final _that = this;
switch (_that) {
case _MyInboxResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyInboxResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MyInboxResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'cancelled_notices')  List<TaskCard> cancelledNotices,  List<TaskCard> conflicts, @JsonKey(name: 'pending_confirm')  List<TaskCard> pendingConfirm, @JsonKey(name: 'slot_requests')  List<TaskCard> slotRequests, @JsonKey(name: 'my_rebalances')  List<RebalanceItem> myRebalances, @JsonKey(name: 'team_a_approvals')  List<RebalanceItem> teamAApprovals, @JsonKey(name: 'task_negotiations')  List<TaskNegotiationItem> taskNegotiations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyInboxResponse() when $default != null:
return $default(_that.cancelledNotices,_that.conflicts,_that.pendingConfirm,_that.slotRequests,_that.myRebalances,_that.teamAApprovals,_that.taskNegotiations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'cancelled_notices')  List<TaskCard> cancelledNotices,  List<TaskCard> conflicts, @JsonKey(name: 'pending_confirm')  List<TaskCard> pendingConfirm, @JsonKey(name: 'slot_requests')  List<TaskCard> slotRequests, @JsonKey(name: 'my_rebalances')  List<RebalanceItem> myRebalances, @JsonKey(name: 'team_a_approvals')  List<RebalanceItem> teamAApprovals, @JsonKey(name: 'task_negotiations')  List<TaskNegotiationItem> taskNegotiations)  $default,) {final _that = this;
switch (_that) {
case _MyInboxResponse():
return $default(_that.cancelledNotices,_that.conflicts,_that.pendingConfirm,_that.slotRequests,_that.myRebalances,_that.teamAApprovals,_that.taskNegotiations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'cancelled_notices')  List<TaskCard> cancelledNotices,  List<TaskCard> conflicts, @JsonKey(name: 'pending_confirm')  List<TaskCard> pendingConfirm, @JsonKey(name: 'slot_requests')  List<TaskCard> slotRequests, @JsonKey(name: 'my_rebalances')  List<RebalanceItem> myRebalances, @JsonKey(name: 'team_a_approvals')  List<RebalanceItem> teamAApprovals, @JsonKey(name: 'task_negotiations')  List<TaskNegotiationItem> taskNegotiations)?  $default,) {final _that = this;
switch (_that) {
case _MyInboxResponse() when $default != null:
return $default(_that.cancelledNotices,_that.conflicts,_that.pendingConfirm,_that.slotRequests,_that.myRebalances,_that.teamAApprovals,_that.taskNegotiations);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MyInboxResponse implements MyInboxResponse {
  const _MyInboxResponse({@JsonKey(name: 'cancelled_notices')  List<TaskCard> cancelledNotices = const <TaskCard>[],  List<TaskCard> conflicts = const <TaskCard>[], @JsonKey(name: 'pending_confirm')  List<TaskCard> pendingConfirm = const <TaskCard>[], @JsonKey(name: 'slot_requests')  List<TaskCard> slotRequests = const <TaskCard>[], @JsonKey(name: 'my_rebalances')  List<RebalanceItem> myRebalances = const <RebalanceItem>[], @JsonKey(name: 'team_a_approvals')  List<RebalanceItem> teamAApprovals = const <RebalanceItem>[], @JsonKey(name: 'task_negotiations')  List<TaskNegotiationItem> taskNegotiations = const <TaskNegotiationItem>[]}): _cancelledNotices = cancelledNotices,_conflicts = conflicts,_pendingConfirm = pendingConfirm,_slotRequests = slotRequests,_myRebalances = myRebalances,_teamAApprovals = teamAApprovals,_taskNegotiations = taskNegotiations;
  factory _MyInboxResponse.fromJson(Map<String, dynamic> json) => _$MyInboxResponseFromJson(json);

 final  List<TaskCard> _cancelledNotices;
@override@JsonKey(name: 'cancelled_notices') List<TaskCard> get cancelledNotices {
  if (_cancelledNotices is EqualUnmodifiableListView) return _cancelledNotices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cancelledNotices);
}

 final  List<TaskCard> _conflicts;
@override@JsonKey() List<TaskCard> get conflicts {
  if (_conflicts is EqualUnmodifiableListView) return _conflicts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflicts);
}

 final  List<TaskCard> _pendingConfirm;
@override@JsonKey(name: 'pending_confirm') List<TaskCard> get pendingConfirm {
  if (_pendingConfirm is EqualUnmodifiableListView) return _pendingConfirm;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingConfirm);
}

 final  List<TaskCard> _slotRequests;
@override@JsonKey(name: 'slot_requests') List<TaskCard> get slotRequests {
  if (_slotRequests is EqualUnmodifiableListView) return _slotRequests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_slotRequests);
}

 final  List<RebalanceItem> _myRebalances;
@override@JsonKey(name: 'my_rebalances') List<RebalanceItem> get myRebalances {
  if (_myRebalances is EqualUnmodifiableListView) return _myRebalances;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_myRebalances);
}

 final  List<RebalanceItem> _teamAApprovals;
@override@JsonKey(name: 'team_a_approvals') List<RebalanceItem> get teamAApprovals {
  if (_teamAApprovals is EqualUnmodifiableListView) return _teamAApprovals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_teamAApprovals);
}

 final  List<TaskNegotiationItem> _taskNegotiations;
@override@JsonKey(name: 'task_negotiations') List<TaskNegotiationItem> get taskNegotiations {
  if (_taskNegotiations is EqualUnmodifiableListView) return _taskNegotiations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_taskNegotiations);
}


/// Create a copy of MyInboxResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyInboxResponseCopyWith<_MyInboxResponse> get copyWith => __$MyInboxResponseCopyWithImpl<_MyInboxResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyInboxResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyInboxResponse&&const DeepCollectionEquality().equals(other.cancelledNotices, _cancelledNotices)&&const DeepCollectionEquality().equals(other.conflicts, _conflicts)&&const DeepCollectionEquality().equals(other.pendingConfirm, _pendingConfirm)&&const DeepCollectionEquality().equals(other.slotRequests, _slotRequests)&&const DeepCollectionEquality().equals(other.myRebalances, _myRebalances)&&const DeepCollectionEquality().equals(other.teamAApprovals, _teamAApprovals)&&const DeepCollectionEquality().equals(other.taskNegotiations, _taskNegotiations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_cancelledNotices),const DeepCollectionEquality().hash(_conflicts),const DeepCollectionEquality().hash(_pendingConfirm),const DeepCollectionEquality().hash(_slotRequests),const DeepCollectionEquality().hash(_myRebalances),const DeepCollectionEquality().hash(_teamAApprovals),const DeepCollectionEquality().hash(_taskNegotiations));
}

@override
String toString() {
    return 'MyInboxResponse(cancelledNotices: $cancelledNotices, conflicts: $conflicts, pendingConfirm: $pendingConfirm, slotRequests: $slotRequests, myRebalances: $myRebalances, teamAApprovals: $teamAApprovals, taskNegotiations: $taskNegotiations)';
}


}

/// @nodoc
abstract mixin class _$MyInboxResponseCopyWith<$Res> implements $MyInboxResponseCopyWith<$Res> {
  factory _$MyInboxResponseCopyWith(_MyInboxResponse value, $Res Function(_MyInboxResponse) _then) = __$MyInboxResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'cancelled_notices') List<TaskCard> cancelledNotices, List<TaskCard> conflicts,@JsonKey(name: 'pending_confirm') List<TaskCard> pendingConfirm,@JsonKey(name: 'slot_requests') List<TaskCard> slotRequests,@JsonKey(name: 'my_rebalances') List<RebalanceItem> myRebalances,@JsonKey(name: 'team_a_approvals') List<RebalanceItem> teamAApprovals,@JsonKey(name: 'task_negotiations') List<TaskNegotiationItem> taskNegotiations
});




}
/// @nodoc
class __$MyInboxResponseCopyWithImpl<$Res>
    implements _$MyInboxResponseCopyWith<$Res> {
  __$MyInboxResponseCopyWithImpl(this._self, this._then);

  final _MyInboxResponse _self;
  final $Res Function(_MyInboxResponse) _then;

/// Create a copy of MyInboxResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cancelledNotices = null,Object? conflicts = null,Object? pendingConfirm = null,Object? slotRequests = null,Object? myRebalances = null,Object? teamAApprovals = null,Object? taskNegotiations = null,}) {
  return _then(_MyInboxResponse(
cancelledNotices: null == cancelledNotices ? _self._cancelledNotices : cancelledNotices // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,conflicts: null == conflicts ? _self._conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,pendingConfirm: null == pendingConfirm ? _self._pendingConfirm : pendingConfirm // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,slotRequests: null == slotRequests ? _self._slotRequests : slotRequests // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,myRebalances: null == myRebalances ? _self._myRebalances : myRebalances // ignore: cast_nullable_to_non_nullable
as List<RebalanceItem>,teamAApprovals: null == teamAApprovals ? _self._teamAApprovals : teamAApprovals // ignore: cast_nullable_to_non_nullable
as List<RebalanceItem>,taskNegotiations: null == taskNegotiations ? _self._taskNegotiations : taskNegotiations // ignore: cast_nullable_to_non_nullable
as List<TaskNegotiationItem>,
  ));
}


}


/// @nodoc
mixin _$TaskActionResponse {

 TaskCard get task; Map<String, dynamic> get meta;
/// Create a copy of TaskActionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskActionResponseCopyWith<TaskActionResponse> get copyWith => _$TaskActionResponseCopyWithImpl<TaskActionResponse>(this as TaskActionResponse, _$identity);

  /// Serializes this TaskActionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskActionResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskActionResponse&&(identical(other.task, _this.task) || other.task == _this.task)&&const DeepCollectionEquality().equals(other.meta, _this.meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskActionResponse;
  return Object.hash(runtimeType,_this.task,const DeepCollectionEquality().hash(_this.meta));
}

@override
String toString() {
  final _this = this as TaskActionResponse;
  return 'TaskActionResponse(task: ${_this.task}, meta: ${_this.meta})';
}


}

/// @nodoc
abstract mixin class $TaskActionResponseCopyWith<$Res>  {
  factory $TaskActionResponseCopyWith(TaskActionResponse value, $Res Function(TaskActionResponse) _then) = _$TaskActionResponseCopyWithImpl;
@useResult
$Res call({
 TaskCard task, Map<String, dynamic> meta
});


$TaskCardCopyWith<$Res> get task;

}
/// @nodoc
class _$TaskActionResponseCopyWithImpl<$Res>
    implements $TaskActionResponseCopyWith<$Res> {
  _$TaskActionResponseCopyWithImpl(this._self, this._then);

  final TaskActionResponse _self;
  final $Res Function(TaskActionResponse) _then;

/// Create a copy of TaskActionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? task = null,Object? meta = null,}) {
  return _then(TaskActionResponse(
task: null == task ? _self.task : task // ignore: cast_nullable_to_non_nullable
as TaskCard,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of TaskActionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskCardCopyWith<$Res> get task {
  
  return $TaskCardCopyWith<$Res>(_self.task, (value) {
    return _then(_self.copyWith(task: value));
  });
}
}


/// Adds pattern-matching-related methods to [TaskActionResponse].
extension TaskActionResponsePatterns on TaskActionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskActionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskActionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskActionResponse value)  $default,){
final _that = this;
switch (_that) {
case _TaskActionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskActionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TaskActionResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TaskCard task,  Map<String, dynamic> meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskActionResponse() when $default != null:
return $default(_that.task,_that.meta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TaskCard task,  Map<String, dynamic> meta)  $default,) {final _that = this;
switch (_that) {
case _TaskActionResponse():
return $default(_that.task,_that.meta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TaskCard task,  Map<String, dynamic> meta)?  $default,) {final _that = this;
switch (_that) {
case _TaskActionResponse() when $default != null:
return $default(_that.task,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskActionResponse implements TaskActionResponse {
  const _TaskActionResponse({required this.task,  Map<String, dynamic> meta = const <String, dynamic>{}}): _meta = meta;
  factory _TaskActionResponse.fromJson(Map<String, dynamic> json) => _$TaskActionResponseFromJson(json);

@override final  TaskCard task;
 final  Map<String, dynamic> _meta;
@override@JsonKey() Map<String, dynamic> get meta {
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_meta);
}


/// Create a copy of TaskActionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskActionResponseCopyWith<_TaskActionResponse> get copyWith => __$TaskActionResponseCopyWithImpl<_TaskActionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskActionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskActionResponse&&(identical(other.task, task) || other.task == task)&&const DeepCollectionEquality().equals(other.meta, _meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,task,const DeepCollectionEquality().hash(_meta));
}

@override
String toString() {
    return 'TaskActionResponse(task: $task, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$TaskActionResponseCopyWith<$Res> implements $TaskActionResponseCopyWith<$Res> {
  factory _$TaskActionResponseCopyWith(_TaskActionResponse value, $Res Function(_TaskActionResponse) _then) = __$TaskActionResponseCopyWithImpl;
@override @useResult
$Res call({
 TaskCard task, Map<String, dynamic> meta
});


@override $TaskCardCopyWith<$Res> get task;

}
/// @nodoc
class __$TaskActionResponseCopyWithImpl<$Res>
    implements _$TaskActionResponseCopyWith<$Res> {
  __$TaskActionResponseCopyWithImpl(this._self, this._then);

  final _TaskActionResponse _self;
  final $Res Function(_TaskActionResponse) _then;

/// Create a copy of TaskActionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? task = null,Object? meta = null,}) {
  return _then(_TaskActionResponse(
task: null == task ? _self.task : task // ignore: cast_nullable_to_non_nullable
as TaskCard,meta: null == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of TaskActionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskCardCopyWith<$Res> get task {
  
  return $TaskCardCopyWith<$Res>(_self.task, (value) {
    return _then(_self.copyWith(task: value));
  });
}
}


/// @nodoc
mixin _$NegotiationSuggestionItem {

@JsonKey(name: 'suggestion_id') String get suggestionId; String get source; String get label; String get description; TaskNegotiationStance get stance;@JsonKey(name: 'raw_message') String get rawMessage;@JsonKey(name: 'summary_for_recipient') String get summaryForRecipient;@JsonKey(name: 'proposed_changes') TaskNegotiationProposedChanges get proposedChanges;@JsonKey(name: 'impact_summary') TaskNegotiationImpactSummary? get impactSummary;@JsonKey(name: 'suggested_assignee_name') String? get suggestedAssigneeName;
/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NegotiationSuggestionItemCopyWith<NegotiationSuggestionItem> get copyWith => _$NegotiationSuggestionItemCopyWithImpl<NegotiationSuggestionItem>(this as NegotiationSuggestionItem, _$identity);

  /// Serializes this NegotiationSuggestionItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NegotiationSuggestionItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NegotiationSuggestionItem&&(identical(other.suggestionId, _this.suggestionId) || other.suggestionId == _this.suggestionId)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.stance, _this.stance) || other.stance == _this.stance)&&(identical(other.rawMessage, _this.rawMessage) || other.rawMessage == _this.rawMessage)&&(identical(other.summaryForRecipient, _this.summaryForRecipient) || other.summaryForRecipient == _this.summaryForRecipient)&&(identical(other.proposedChanges, _this.proposedChanges) || other.proposedChanges == _this.proposedChanges)&&(identical(other.impactSummary, _this.impactSummary) || other.impactSummary == _this.impactSummary)&&(identical(other.suggestedAssigneeName, _this.suggestedAssigneeName) || other.suggestedAssigneeName == _this.suggestedAssigneeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NegotiationSuggestionItem;
  return Object.hash(runtimeType,_this.suggestionId,_this.source,_this.label,_this.description,_this.stance,_this.rawMessage,_this.summaryForRecipient,_this.proposedChanges,_this.impactSummary,_this.suggestedAssigneeName);
}

@override
String toString() {
  final _this = this as NegotiationSuggestionItem;
  return 'NegotiationSuggestionItem(suggestionId: ${_this.suggestionId}, source: ${_this.source}, label: ${_this.label}, description: ${_this.description}, stance: ${_this.stance}, rawMessage: ${_this.rawMessage}, summaryForRecipient: ${_this.summaryForRecipient}, proposedChanges: ${_this.proposedChanges}, impactSummary: ${_this.impactSummary}, suggestedAssigneeName: ${_this.suggestedAssigneeName})';
}


}

/// @nodoc
abstract mixin class $NegotiationSuggestionItemCopyWith<$Res>  {
  factory $NegotiationSuggestionItemCopyWith(NegotiationSuggestionItem value, $Res Function(NegotiationSuggestionItem) _then) = _$NegotiationSuggestionItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'suggestion_id') String suggestionId, String source, String label, String description, TaskNegotiationStance stance,@JsonKey(name: 'raw_message') String rawMessage,@JsonKey(name: 'summary_for_recipient') String summaryForRecipient,@JsonKey(name: 'proposed_changes') TaskNegotiationProposedChanges proposedChanges,@JsonKey(name: 'impact_summary') TaskNegotiationImpactSummary? impactSummary,@JsonKey(name: 'suggested_assignee_name') String? suggestedAssigneeName
});


$TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges;$TaskNegotiationImpactSummaryCopyWith<$Res>? get impactSummary;

}
/// @nodoc
class _$NegotiationSuggestionItemCopyWithImpl<$Res>
    implements $NegotiationSuggestionItemCopyWith<$Res> {
  _$NegotiationSuggestionItemCopyWithImpl(this._self, this._then);

  final NegotiationSuggestionItem _self;
  final $Res Function(NegotiationSuggestionItem) _then;

/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? suggestionId = null,Object? source = null,Object? label = null,Object? description = null,Object? stance = null,Object? rawMessage = null,Object? summaryForRecipient = null,Object? proposedChanges = null,Object? impactSummary = freezed,Object? suggestedAssigneeName = freezed,}) {
  return _then(NegotiationSuggestionItem(
suggestionId: null == suggestionId ? _self.suggestionId : suggestionId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,stance: null == stance ? _self.stance : stance // ignore: cast_nullable_to_non_nullable
as TaskNegotiationStance,rawMessage: null == rawMessage ? _self.rawMessage : rawMessage // ignore: cast_nullable_to_non_nullable
as String,summaryForRecipient: null == summaryForRecipient ? _self.summaryForRecipient : summaryForRecipient // ignore: cast_nullable_to_non_nullable
as String,proposedChanges: null == proposedChanges ? _self.proposedChanges : proposedChanges // ignore: cast_nullable_to_non_nullable
as TaskNegotiationProposedChanges,impactSummary: freezed == impactSummary ? _self.impactSummary : impactSummary // ignore: cast_nullable_to_non_nullable
as TaskNegotiationImpactSummary?,suggestedAssigneeName: freezed == suggestedAssigneeName ? _self.suggestedAssigneeName : suggestedAssigneeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges {
  
  return $TaskNegotiationProposedChangesCopyWith<$Res>(_self.proposedChanges, (value) {
    return _then(_self.copyWith(proposedChanges: value));
  });
}/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationImpactSummaryCopyWith<$Res>? get impactSummary {
    if (_self.impactSummary == null) {
    return null;
  }

  return $TaskNegotiationImpactSummaryCopyWith<$Res>(_self.impactSummary!, (value) {
    return _then(_self.copyWith(impactSummary: value));
  });
}
}


/// Adds pattern-matching-related methods to [NegotiationSuggestionItem].
extension NegotiationSuggestionItemPatterns on NegotiationSuggestionItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NegotiationSuggestionItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NegotiationSuggestionItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NegotiationSuggestionItem value)  $default,){
final _that = this;
switch (_that) {
case _NegotiationSuggestionItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NegotiationSuggestionItem value)?  $default,){
final _that = this;
switch (_that) {
case _NegotiationSuggestionItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'suggestion_id')  String suggestionId,  String source,  String label,  String description,  TaskNegotiationStance stance, @JsonKey(name: 'raw_message')  String rawMessage, @JsonKey(name: 'summary_for_recipient')  String summaryForRecipient, @JsonKey(name: 'proposed_changes')  TaskNegotiationProposedChanges proposedChanges, @JsonKey(name: 'impact_summary')  TaskNegotiationImpactSummary? impactSummary, @JsonKey(name: 'suggested_assignee_name')  String? suggestedAssigneeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NegotiationSuggestionItem() when $default != null:
return $default(_that.suggestionId,_that.source,_that.label,_that.description,_that.stance,_that.rawMessage,_that.summaryForRecipient,_that.proposedChanges,_that.impactSummary,_that.suggestedAssigneeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'suggestion_id')  String suggestionId,  String source,  String label,  String description,  TaskNegotiationStance stance, @JsonKey(name: 'raw_message')  String rawMessage, @JsonKey(name: 'summary_for_recipient')  String summaryForRecipient, @JsonKey(name: 'proposed_changes')  TaskNegotiationProposedChanges proposedChanges, @JsonKey(name: 'impact_summary')  TaskNegotiationImpactSummary? impactSummary, @JsonKey(name: 'suggested_assignee_name')  String? suggestedAssigneeName)  $default,) {final _that = this;
switch (_that) {
case _NegotiationSuggestionItem():
return $default(_that.suggestionId,_that.source,_that.label,_that.description,_that.stance,_that.rawMessage,_that.summaryForRecipient,_that.proposedChanges,_that.impactSummary,_that.suggestedAssigneeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'suggestion_id')  String suggestionId,  String source,  String label,  String description,  TaskNegotiationStance stance, @JsonKey(name: 'raw_message')  String rawMessage, @JsonKey(name: 'summary_for_recipient')  String summaryForRecipient, @JsonKey(name: 'proposed_changes')  TaskNegotiationProposedChanges proposedChanges, @JsonKey(name: 'impact_summary')  TaskNegotiationImpactSummary? impactSummary, @JsonKey(name: 'suggested_assignee_name')  String? suggestedAssigneeName)?  $default,) {final _that = this;
switch (_that) {
case _NegotiationSuggestionItem() when $default != null:
return $default(_that.suggestionId,_that.source,_that.label,_that.description,_that.stance,_that.rawMessage,_that.summaryForRecipient,_that.proposedChanges,_that.impactSummary,_that.suggestedAssigneeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NegotiationSuggestionItem implements NegotiationSuggestionItem {
  const _NegotiationSuggestionItem({@JsonKey(name: 'suggestion_id') required this.suggestionId, this.source = 'deterministic', required this.label, this.description = '', required this.stance, @JsonKey(name: 'raw_message') this.rawMessage = '', @JsonKey(name: 'summary_for_recipient') this.summaryForRecipient = '', @JsonKey(name: 'proposed_changes') this.proposedChanges = const TaskNegotiationProposedChanges(), @JsonKey(name: 'impact_summary') this.impactSummary, @JsonKey(name: 'suggested_assignee_name') this.suggestedAssigneeName});
  factory _NegotiationSuggestionItem.fromJson(Map<String, dynamic> json) => _$NegotiationSuggestionItemFromJson(json);

@override@JsonKey(name: 'suggestion_id') final  String suggestionId;
@override@JsonKey() final  String source;
@override final  String label;
@override@JsonKey() final  String description;
@override final  TaskNegotiationStance stance;
@override@JsonKey(name: 'raw_message') final  String rawMessage;
@override@JsonKey(name: 'summary_for_recipient') final  String summaryForRecipient;
@override@JsonKey(name: 'proposed_changes') final  TaskNegotiationProposedChanges proposedChanges;
@override@JsonKey(name: 'impact_summary') final  TaskNegotiationImpactSummary? impactSummary;
@override@JsonKey(name: 'suggested_assignee_name') final  String? suggestedAssigneeName;

/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NegotiationSuggestionItemCopyWith<_NegotiationSuggestionItem> get copyWith => __$NegotiationSuggestionItemCopyWithImpl<_NegotiationSuggestionItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NegotiationSuggestionItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NegotiationSuggestionItem&&(identical(other.suggestionId, suggestionId) || other.suggestionId == suggestionId)&&(identical(other.source, source) || other.source == source)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.stance, stance) || other.stance == stance)&&(identical(other.rawMessage, rawMessage) || other.rawMessage == rawMessage)&&(identical(other.summaryForRecipient, summaryForRecipient) || other.summaryForRecipient == summaryForRecipient)&&(identical(other.proposedChanges, proposedChanges) || other.proposedChanges == proposedChanges)&&(identical(other.impactSummary, impactSummary) || other.impactSummary == impactSummary)&&(identical(other.suggestedAssigneeName, suggestedAssigneeName) || other.suggestedAssigneeName == suggestedAssigneeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,suggestionId,source,label,description,stance,rawMessage,summaryForRecipient,proposedChanges,impactSummary,suggestedAssigneeName);
}

@override
String toString() {
    return 'NegotiationSuggestionItem(suggestionId: $suggestionId, source: $source, label: $label, description: $description, stance: $stance, rawMessage: $rawMessage, summaryForRecipient: $summaryForRecipient, proposedChanges: $proposedChanges, impactSummary: $impactSummary, suggestedAssigneeName: $suggestedAssigneeName)';
}


}

/// @nodoc
abstract mixin class _$NegotiationSuggestionItemCopyWith<$Res> implements $NegotiationSuggestionItemCopyWith<$Res> {
  factory _$NegotiationSuggestionItemCopyWith(_NegotiationSuggestionItem value, $Res Function(_NegotiationSuggestionItem) _then) = __$NegotiationSuggestionItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'suggestion_id') String suggestionId, String source, String label, String description, TaskNegotiationStance stance,@JsonKey(name: 'raw_message') String rawMessage,@JsonKey(name: 'summary_for_recipient') String summaryForRecipient,@JsonKey(name: 'proposed_changes') TaskNegotiationProposedChanges proposedChanges,@JsonKey(name: 'impact_summary') TaskNegotiationImpactSummary? impactSummary,@JsonKey(name: 'suggested_assignee_name') String? suggestedAssigneeName
});


@override $TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges;@override $TaskNegotiationImpactSummaryCopyWith<$Res>? get impactSummary;

}
/// @nodoc
class __$NegotiationSuggestionItemCopyWithImpl<$Res>
    implements _$NegotiationSuggestionItemCopyWith<$Res> {
  __$NegotiationSuggestionItemCopyWithImpl(this._self, this._then);

  final _NegotiationSuggestionItem _self;
  final $Res Function(_NegotiationSuggestionItem) _then;

/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? suggestionId = null,Object? source = null,Object? label = null,Object? description = null,Object? stance = null,Object? rawMessage = null,Object? summaryForRecipient = null,Object? proposedChanges = null,Object? impactSummary = freezed,Object? suggestedAssigneeName = freezed,}) {
  return _then(_NegotiationSuggestionItem(
suggestionId: null == suggestionId ? _self.suggestionId : suggestionId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,stance: null == stance ? _self.stance : stance // ignore: cast_nullable_to_non_nullable
as TaskNegotiationStance,rawMessage: null == rawMessage ? _self.rawMessage : rawMessage // ignore: cast_nullable_to_non_nullable
as String,summaryForRecipient: null == summaryForRecipient ? _self.summaryForRecipient : summaryForRecipient // ignore: cast_nullable_to_non_nullable
as String,proposedChanges: null == proposedChanges ? _self.proposedChanges : proposedChanges // ignore: cast_nullable_to_non_nullable
as TaskNegotiationProposedChanges,impactSummary: freezed == impactSummary ? _self.impactSummary : impactSummary // ignore: cast_nullable_to_non_nullable
as TaskNegotiationImpactSummary?,suggestedAssigneeName: freezed == suggestedAssigneeName ? _self.suggestedAssigneeName : suggestedAssigneeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationProposedChangesCopyWith<$Res> get proposedChanges {
  
  return $TaskNegotiationProposedChangesCopyWith<$Res>(_self.proposedChanges, (value) {
    return _then(_self.copyWith(proposedChanges: value));
  });
}/// Create a copy of NegotiationSuggestionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskNegotiationImpactSummaryCopyWith<$Res>? get impactSummary {
    if (_self.impactSummary == null) {
    return null;
  }

  return $TaskNegotiationImpactSummaryCopyWith<$Res>(_self.impactSummary!, (value) {
    return _then(_self.copyWith(impactSummary: value));
  });
}
}


/// @nodoc
mixin _$GlobalSearchMember {

@JsonKey(name: 'user_id') String get userId; String? get username;@JsonKey(name: 'display_name') String get displayName;@JsonKey(name: 'scope_id') String get scopeId;
/// Create a copy of GlobalSearchMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlobalSearchMemberCopyWith<GlobalSearchMember> get copyWith => _$GlobalSearchMemberCopyWithImpl<GlobalSearchMember>(this as GlobalSearchMember, _$identity);

  /// Serializes this GlobalSearchMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GlobalSearchMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlobalSearchMember&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GlobalSearchMember;
  return Object.hash(runtimeType,_this.userId,_this.username,_this.displayName,_this.scopeId);
}

@override
String toString() {
  final _this = this as GlobalSearchMember;
  return 'GlobalSearchMember(userId: ${_this.userId}, username: ${_this.username}, displayName: ${_this.displayName}, scopeId: ${_this.scopeId})';
}


}

/// @nodoc
abstract mixin class $GlobalSearchMemberCopyWith<$Res>  {
  factory $GlobalSearchMemberCopyWith(GlobalSearchMember value, $Res Function(GlobalSearchMember) _then) = _$GlobalSearchMemberCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId, String? username,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'scope_id') String scopeId
});




}
/// @nodoc
class _$GlobalSearchMemberCopyWithImpl<$Res>
    implements $GlobalSearchMemberCopyWith<$Res> {
  _$GlobalSearchMemberCopyWithImpl(this._self, this._then);

  final GlobalSearchMember _self;
  final $Res Function(GlobalSearchMember) _then;

/// Create a copy of GlobalSearchMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? username = freezed,Object? displayName = null,Object? scopeId = null,}) {
  return _then(GlobalSearchMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GlobalSearchMember].
extension GlobalSearchMemberPatterns on GlobalSearchMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlobalSearchMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlobalSearchMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlobalSearchMember value)  $default,){
final _that = this;
switch (_that) {
case _GlobalSearchMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlobalSearchMember value)?  $default,){
final _that = this;
switch (_that) {
case _GlobalSearchMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'scope_id')  String scopeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GlobalSearchMember() when $default != null:
return $default(_that.userId,_that.username,_that.displayName,_that.scopeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'scope_id')  String scopeId)  $default,) {final _that = this;
switch (_that) {
case _GlobalSearchMember():
return $default(_that.userId,_that.username,_that.displayName,_that.scopeId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'scope_id')  String scopeId)?  $default,) {final _that = this;
switch (_that) {
case _GlobalSearchMember() when $default != null:
return $default(_that.userId,_that.username,_that.displayName,_that.scopeId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GlobalSearchMember implements GlobalSearchMember {
  const _GlobalSearchMember({@JsonKey(name: 'user_id') required this.userId, this.username, @JsonKey(name: 'display_name') required this.displayName, @JsonKey(name: 'scope_id') required this.scopeId});
  factory _GlobalSearchMember.fromJson(Map<String, dynamic> json) => _$GlobalSearchMemberFromJson(json);

@override@JsonKey(name: 'user_id') final  String userId;
@override final  String? username;
@override@JsonKey(name: 'display_name') final  String displayName;
@override@JsonKey(name: 'scope_id') final  String scopeId;

/// Create a copy of GlobalSearchMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlobalSearchMemberCopyWith<_GlobalSearchMember> get copyWith => __$GlobalSearchMemberCopyWithImpl<_GlobalSearchMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GlobalSearchMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlobalSearchMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,username,displayName,scopeId);
}

@override
String toString() {
    return 'GlobalSearchMember(userId: $userId, username: $username, displayName: $displayName, scopeId: $scopeId)';
}


}

/// @nodoc
abstract mixin class _$GlobalSearchMemberCopyWith<$Res> implements $GlobalSearchMemberCopyWith<$Res> {
  factory _$GlobalSearchMemberCopyWith(_GlobalSearchMember value, $Res Function(_GlobalSearchMember) _then) = __$GlobalSearchMemberCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId, String? username,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'scope_id') String scopeId
});




}
/// @nodoc
class __$GlobalSearchMemberCopyWithImpl<$Res>
    implements _$GlobalSearchMemberCopyWith<$Res> {
  __$GlobalSearchMemberCopyWithImpl(this._self, this._then);

  final _GlobalSearchMember _self;
  final $Res Function(_GlobalSearchMember) _then;

/// Create a copy of GlobalSearchMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? username = freezed,Object? displayName = null,Object? scopeId = null,}) {
  return _then(_GlobalSearchMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GlobalSearchResponse {

 List<TaskCard> get tasks; List<CanonicalFact> get facts; List<GlobalSearchMember> get members;
/// Create a copy of GlobalSearchResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlobalSearchResponseCopyWith<GlobalSearchResponse> get copyWith => _$GlobalSearchResponseCopyWithImpl<GlobalSearchResponse>(this as GlobalSearchResponse, _$identity);

  /// Serializes this GlobalSearchResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GlobalSearchResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlobalSearchResponse&&const DeepCollectionEquality().equals(other.tasks, _this.tasks)&&const DeepCollectionEquality().equals(other.facts, _this.facts)&&const DeepCollectionEquality().equals(other.members, _this.members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GlobalSearchResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.tasks),const DeepCollectionEquality().hash(_this.facts),const DeepCollectionEquality().hash(_this.members));
}

@override
String toString() {
  final _this = this as GlobalSearchResponse;
  return 'GlobalSearchResponse(tasks: ${_this.tasks}, facts: ${_this.facts}, members: ${_this.members})';
}


}

/// @nodoc
abstract mixin class $GlobalSearchResponseCopyWith<$Res>  {
  factory $GlobalSearchResponseCopyWith(GlobalSearchResponse value, $Res Function(GlobalSearchResponse) _then) = _$GlobalSearchResponseCopyWithImpl;
@useResult
$Res call({
 List<TaskCard> tasks, List<CanonicalFact> facts, List<GlobalSearchMember> members
});




}
/// @nodoc
class _$GlobalSearchResponseCopyWithImpl<$Res>
    implements $GlobalSearchResponseCopyWith<$Res> {
  _$GlobalSearchResponseCopyWithImpl(this._self, this._then);

  final GlobalSearchResponse _self;
  final $Res Function(GlobalSearchResponse) _then;

/// Create a copy of GlobalSearchResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tasks = null,Object? facts = null,Object? members = null,}) {
  return _then(GlobalSearchResponse(
tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,facts: null == facts ? _self.facts : facts // ignore: cast_nullable_to_non_nullable
as List<CanonicalFact>,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<GlobalSearchMember>,
  ));
}

}


/// Adds pattern-matching-related methods to [GlobalSearchResponse].
extension GlobalSearchResponsePatterns on GlobalSearchResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlobalSearchResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlobalSearchResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlobalSearchResponse value)  $default,){
final _that = this;
switch (_that) {
case _GlobalSearchResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlobalSearchResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GlobalSearchResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TaskCard> tasks,  List<CanonicalFact> facts,  List<GlobalSearchMember> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GlobalSearchResponse() when $default != null:
return $default(_that.tasks,_that.facts,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TaskCard> tasks,  List<CanonicalFact> facts,  List<GlobalSearchMember> members)  $default,) {final _that = this;
switch (_that) {
case _GlobalSearchResponse():
return $default(_that.tasks,_that.facts,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TaskCard> tasks,  List<CanonicalFact> facts,  List<GlobalSearchMember> members)?  $default,) {final _that = this;
switch (_that) {
case _GlobalSearchResponse() when $default != null:
return $default(_that.tasks,_that.facts,_that.members);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GlobalSearchResponse implements GlobalSearchResponse {
  const _GlobalSearchResponse({ List<TaskCard> tasks = const <TaskCard>[],  List<CanonicalFact> facts = const <CanonicalFact>[],  List<GlobalSearchMember> members = const <GlobalSearchMember>[]}): _tasks = tasks,_facts = facts,_members = members;
  factory _GlobalSearchResponse.fromJson(Map<String, dynamic> json) => _$GlobalSearchResponseFromJson(json);

 final  List<TaskCard> _tasks;
@override@JsonKey() List<TaskCard> get tasks {
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tasks);
}

 final  List<CanonicalFact> _facts;
@override@JsonKey() List<CanonicalFact> get facts {
  if (_facts is EqualUnmodifiableListView) return _facts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_facts);
}

 final  List<GlobalSearchMember> _members;
@override@JsonKey() List<GlobalSearchMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of GlobalSearchResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlobalSearchResponseCopyWith<_GlobalSearchResponse> get copyWith => __$GlobalSearchResponseCopyWithImpl<_GlobalSearchResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GlobalSearchResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlobalSearchResponse&&const DeepCollectionEquality().equals(other.tasks, _tasks)&&const DeepCollectionEquality().equals(other.facts, _facts)&&const DeepCollectionEquality().equals(other.members, _members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_tasks),const DeepCollectionEquality().hash(_facts),const DeepCollectionEquality().hash(_members));
}

@override
String toString() {
    return 'GlobalSearchResponse(tasks: $tasks, facts: $facts, members: $members)';
}


}

/// @nodoc
abstract mixin class _$GlobalSearchResponseCopyWith<$Res> implements $GlobalSearchResponseCopyWith<$Res> {
  factory _$GlobalSearchResponseCopyWith(_GlobalSearchResponse value, $Res Function(_GlobalSearchResponse) _then) = __$GlobalSearchResponseCopyWithImpl;
@override @useResult
$Res call({
 List<TaskCard> tasks, List<CanonicalFact> facts, List<GlobalSearchMember> members
});




}
/// @nodoc
class __$GlobalSearchResponseCopyWithImpl<$Res>
    implements _$GlobalSearchResponseCopyWith<$Res> {
  __$GlobalSearchResponseCopyWithImpl(this._self, this._then);

  final _GlobalSearchResponse _self;
  final $Res Function(_GlobalSearchResponse) _then;

/// Create a copy of GlobalSearchResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tasks = null,Object? facts = null,Object? members = null,}) {
  return _then(_GlobalSearchResponse(
tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskCard>,facts: null == facts ? _self._facts : facts // ignore: cast_nullable_to_non_nullable
as List<CanonicalFact>,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<GlobalSearchMember>,
  ));
}


}

// dart format on
