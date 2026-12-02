// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fact_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CanonicalFact _$CanonicalFactFromJson(Map<String, dynamic> json) =>
    _CanonicalFact(
      factId: json['fact_id'] as String,
      scopeId: json['scope_id'] as String,
      label: json['label'] as String,
      definition: json['definition'] as String,
      value: json['value'] as String,
      version: (json['version'] as num?)?.toInt() ?? 1,
      semanticVersion: (json['semantic_version'] as num?)?.toInt() ?? 1,
      extensions:
          (json['extensions'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as Map<String, dynamic>),
          ) ??
          const <String, Map<String, dynamic>>{},
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      referenceCount: (json['reference_count'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CanonicalFactToJson(_CanonicalFact instance) =>
    <String, dynamic>{
      'fact_id': instance.factId,
      'scope_id': instance.scopeId,
      'label': instance.label,
      'definition': instance.definition,
      'value': instance.value,
      'version': instance.version,
      'semantic_version': instance.semanticVersion,
      'extensions': instance.extensions,
      'updated_at': instance.updatedAt?.toIso8601String(),
      'reference_count': instance.referenceCount,
    };

_UpdateFactResponse _$UpdateFactResponseFromJson(Map<String, dynamic> json) =>
    _UpdateFactResponse(
      fact: CanonicalFact.fromJson(json['fact'] as Map<String, dynamic>),
      affectedTaskIds:
          (json['affected_task_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$UpdateFactResponseToJson(_UpdateFactResponse instance) =>
    <String, dynamic>{
      'fact': instance.fact.toJson(),
      'affected_task_ids': instance.affectedTaskIds,
    };
