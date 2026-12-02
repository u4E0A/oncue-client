// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OnCueDomainEvent _$OnCueDomainEventFromJson(Map<String, dynamic> json) =>
    _OnCueDomainEvent(
      eventId: (json['event_id'] as num).toInt(),
      eventUid: json['event_uid'] as String,
      eventType: json['event_type'] as String,
      schemaVersion: (json['schema_version'] as num?)?.toInt() ?? 1,
      occurredAt: DateTime.parse(json['occurred_at'] as String),
      scopeId: json['scope_id'] as String?,
      actorId: json['actor_id'] as String?,
      payload:
          json['payload'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );

Map<String, dynamic> _$OnCueDomainEventToJson(_OnCueDomainEvent instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'event_uid': instance.eventUid,
      'event_type': instance.eventType,
      'schema_version': instance.schemaVersion,
      'occurred_at': instance.occurredAt.toIso8601String(),
      'scope_id': instance.scopeId,
      'actor_id': instance.actorId,
      'payload': instance.payload,
    };
