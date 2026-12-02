import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_models.freezed.dart';
part 'event_models.g.dart';

@freezed
abstract class OnCueDomainEvent with _$OnCueDomainEvent {
  const factory OnCueDomainEvent({
    @JsonKey(name: 'event_id') required int eventId,
    @JsonKey(name: 'event_uid') required String eventUid,
    @JsonKey(name: 'event_type') required String eventType,
    @JsonKey(name: 'schema_version') @Default(1) int schemaVersion,
    @JsonKey(name: 'occurred_at') required DateTime occurredAt,
    @JsonKey(name: 'scope_id') String? scopeId,
    @JsonKey(name: 'actor_id') String? actorId,
    @Default(<String, dynamic>{}) Map<String, dynamic> payload,
  }) = _OnCueDomainEvent;

  factory OnCueDomainEvent.fromJson(Map<String, dynamic> json) =>
      _$OnCueDomainEventFromJson(json);
}
