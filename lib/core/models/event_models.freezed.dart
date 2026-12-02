// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OnCueDomainEvent {

@JsonKey(name: 'event_id') int get eventId;@JsonKey(name: 'event_uid') String get eventUid;@JsonKey(name: 'event_type') String get eventType;@JsonKey(name: 'schema_version') int get schemaVersion;@JsonKey(name: 'occurred_at') DateTime get occurredAt;@JsonKey(name: 'scope_id') String? get scopeId;@JsonKey(name: 'actor_id') String? get actorId; Map<String, dynamic> get payload;
/// Create a copy of OnCueDomainEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnCueDomainEventCopyWith<OnCueDomainEvent> get copyWith => _$OnCueDomainEventCopyWithImpl<OnCueDomainEvent>(this as OnCueDomainEvent, _$identity);

  /// Serializes this OnCueDomainEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OnCueDomainEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnCueDomainEvent&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.eventUid, _this.eventUid) || other.eventUid == _this.eventUid)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.actorId, _this.actorId) || other.actorId == _this.actorId)&&const DeepCollectionEquality().equals(other.payload, _this.payload));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OnCueDomainEvent;
  return Object.hash(runtimeType,_this.eventId,_this.eventUid,_this.eventType,_this.schemaVersion,_this.occurredAt,_this.scopeId,_this.actorId,const DeepCollectionEquality().hash(_this.payload));
}

@override
String toString() {
  final _this = this as OnCueDomainEvent;
  return 'OnCueDomainEvent(eventId: ${_this.eventId}, eventUid: ${_this.eventUid}, eventType: ${_this.eventType}, schemaVersion: ${_this.schemaVersion}, occurredAt: ${_this.occurredAt}, scopeId: ${_this.scopeId}, actorId: ${_this.actorId}, payload: ${_this.payload})';
}


}

/// @nodoc
abstract mixin class $OnCueDomainEventCopyWith<$Res>  {
  factory $OnCueDomainEventCopyWith(OnCueDomainEvent value, $Res Function(OnCueDomainEvent) _then) = _$OnCueDomainEventCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'event_id') int eventId,@JsonKey(name: 'event_uid') String eventUid,@JsonKey(name: 'event_type') String eventType,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(name: 'occurred_at') DateTime occurredAt,@JsonKey(name: 'scope_id') String? scopeId,@JsonKey(name: 'actor_id') String? actorId, Map<String, dynamic> payload
});




}
/// @nodoc
class _$OnCueDomainEventCopyWithImpl<$Res>
    implements $OnCueDomainEventCopyWith<$Res> {
  _$OnCueDomainEventCopyWithImpl(this._self, this._then);

  final OnCueDomainEvent _self;
  final $Res Function(OnCueDomainEvent) _then;

/// Create a copy of OnCueDomainEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? eventUid = null,Object? eventType = null,Object? schemaVersion = null,Object? occurredAt = null,Object? scopeId = freezed,Object? actorId = freezed,Object? payload = null,}) {
  return _then(OnCueDomainEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as int,eventUid: null == eventUid ? _self.eventUid : eventUid // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,scopeId: freezed == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String?,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [OnCueDomainEvent].
extension OnCueDomainEventPatterns on OnCueDomainEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnCueDomainEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnCueDomainEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnCueDomainEvent value)  $default,){
final _that = this;
switch (_that) {
case _OnCueDomainEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnCueDomainEvent value)?  $default,){
final _that = this;
switch (_that) {
case _OnCueDomainEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'event_id')  int eventId, @JsonKey(name: 'event_uid')  String eventUid, @JsonKey(name: 'event_type')  String eventType, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'occurred_at')  DateTime occurredAt, @JsonKey(name: 'scope_id')  String? scopeId, @JsonKey(name: 'actor_id')  String? actorId,  Map<String, dynamic> payload)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnCueDomainEvent() when $default != null:
return $default(_that.eventId,_that.eventUid,_that.eventType,_that.schemaVersion,_that.occurredAt,_that.scopeId,_that.actorId,_that.payload);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'event_id')  int eventId, @JsonKey(name: 'event_uid')  String eventUid, @JsonKey(name: 'event_type')  String eventType, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'occurred_at')  DateTime occurredAt, @JsonKey(name: 'scope_id')  String? scopeId, @JsonKey(name: 'actor_id')  String? actorId,  Map<String, dynamic> payload)  $default,) {final _that = this;
switch (_that) {
case _OnCueDomainEvent():
return $default(_that.eventId,_that.eventUid,_that.eventType,_that.schemaVersion,_that.occurredAt,_that.scopeId,_that.actorId,_that.payload);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'event_id')  int eventId, @JsonKey(name: 'event_uid')  String eventUid, @JsonKey(name: 'event_type')  String eventType, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'occurred_at')  DateTime occurredAt, @JsonKey(name: 'scope_id')  String? scopeId, @JsonKey(name: 'actor_id')  String? actorId,  Map<String, dynamic> payload)?  $default,) {final _that = this;
switch (_that) {
case _OnCueDomainEvent() when $default != null:
return $default(_that.eventId,_that.eventUid,_that.eventType,_that.schemaVersion,_that.occurredAt,_that.scopeId,_that.actorId,_that.payload);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OnCueDomainEvent implements OnCueDomainEvent {
  const _OnCueDomainEvent({@JsonKey(name: 'event_id') required this.eventId, @JsonKey(name: 'event_uid') required this.eventUid, @JsonKey(name: 'event_type') required this.eventType, @JsonKey(name: 'schema_version') this.schemaVersion = 1, @JsonKey(name: 'occurred_at') required this.occurredAt, @JsonKey(name: 'scope_id') this.scopeId, @JsonKey(name: 'actor_id') this.actorId,  Map<String, dynamic> payload = const <String, dynamic>{}}): _payload = payload;
  factory _OnCueDomainEvent.fromJson(Map<String, dynamic> json) => _$OnCueDomainEventFromJson(json);

@override@JsonKey(name: 'event_id') final  int eventId;
@override@JsonKey(name: 'event_uid') final  String eventUid;
@override@JsonKey(name: 'event_type') final  String eventType;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;
@override@JsonKey(name: 'occurred_at') final  DateTime occurredAt;
@override@JsonKey(name: 'scope_id') final  String? scopeId;
@override@JsonKey(name: 'actor_id') final  String? actorId;
 final  Map<String, dynamic> _payload;
@override@JsonKey() Map<String, dynamic> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}


/// Create a copy of OnCueDomainEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnCueDomainEventCopyWith<_OnCueDomainEvent> get copyWith => __$OnCueDomainEventCopyWithImpl<_OnCueDomainEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OnCueDomainEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnCueDomainEvent&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.eventUid, eventUid) || other.eventUid == eventUid)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&const DeepCollectionEquality().equals(other.payload, _payload));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eventId,eventUid,eventType,schemaVersion,occurredAt,scopeId,actorId,const DeepCollectionEquality().hash(_payload));
}

@override
String toString() {
    return 'OnCueDomainEvent(eventId: $eventId, eventUid: $eventUid, eventType: $eventType, schemaVersion: $schemaVersion, occurredAt: $occurredAt, scopeId: $scopeId, actorId: $actorId, payload: $payload)';
}


}

/// @nodoc
abstract mixin class _$OnCueDomainEventCopyWith<$Res> implements $OnCueDomainEventCopyWith<$Res> {
  factory _$OnCueDomainEventCopyWith(_OnCueDomainEvent value, $Res Function(_OnCueDomainEvent) _then) = __$OnCueDomainEventCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'event_id') int eventId,@JsonKey(name: 'event_uid') String eventUid,@JsonKey(name: 'event_type') String eventType,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(name: 'occurred_at') DateTime occurredAt,@JsonKey(name: 'scope_id') String? scopeId,@JsonKey(name: 'actor_id') String? actorId, Map<String, dynamic> payload
});




}
/// @nodoc
class __$OnCueDomainEventCopyWithImpl<$Res>
    implements _$OnCueDomainEventCopyWith<$Res> {
  __$OnCueDomainEventCopyWithImpl(this._self, this._then);

  final _OnCueDomainEvent _self;
  final $Res Function(_OnCueDomainEvent) _then;

/// Create a copy of OnCueDomainEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? eventUid = null,Object? eventType = null,Object? schemaVersion = null,Object? occurredAt = null,Object? scopeId = freezed,Object? actorId = freezed,Object? payload = null,}) {
  return _then(_OnCueDomainEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as int,eventUid: null == eventUid ? _self.eventUid : eventUid // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,scopeId: freezed == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String?,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
