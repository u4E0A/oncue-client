import 'package:freezed_annotation/freezed_annotation.dart';

part 'fact_models.freezed.dart';
part 'fact_models.g.dart';

@freezed
abstract class CanonicalFact with _$CanonicalFact {
  const factory CanonicalFact({
    @JsonKey(name: 'fact_id') required String factId,
    @JsonKey(name: 'scope_id') required String scopeId,
    required String label,
    required String definition,
    required String value,
    @Default(1) int version,
    @JsonKey(name: 'semantic_version') @Default(1) int semanticVersion,
    @Default(<String, Map<String, dynamic>>{})
    Map<String, Map<String, dynamic>> extensions,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'reference_count') int? referenceCount,
  }) = _CanonicalFact;

  factory CanonicalFact.fromJson(Map<String, dynamic> json) =>
      _$CanonicalFactFromJson(json);
}

@freezed
abstract class UpdateFactResponse with _$UpdateFactResponse {
  const factory UpdateFactResponse({
    required CanonicalFact fact,
    @JsonKey(name: 'affected_task_ids')
    @Default(<String>[])
    List<String> affectedTaskIds,
  }) = _UpdateFactResponse;

  factory UpdateFactResponse.fromJson(Map<String, dynamic> json) =>
      _$UpdateFactResponseFromJson(json);
}
