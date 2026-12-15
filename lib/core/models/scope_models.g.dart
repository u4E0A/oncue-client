// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scope_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScopeGovernancePolicy _$ScopeGovernancePolicyFromJson(
  Map<String, dynamic> json,
) => _ScopeGovernancePolicy(
  mode:
      $enumDecodeNullable(_$ScopeGovernanceModeEnumMap, json['mode']) ??
      ScopeGovernanceMode.flat,
  allowSubordinateDirectDecline:
      json['allow_subordinate_direct_decline'] as bool? ?? true,
  allowMemberAssignOthers: json['allow_member_assign_others'] as bool? ?? true,
  allowSubordinateCancelSuperiorTask:
      json['allow_subordinate_cancel_superior_task'] as bool? ?? true,
);

Map<String, dynamic> _$ScopeGovernancePolicyToJson(
  _ScopeGovernancePolicy instance,
) => <String, dynamic>{
  'mode': _$ScopeGovernanceModeEnumMap[instance.mode]!,
  'allow_subordinate_direct_decline': instance.allowSubordinateDirectDecline,
  'allow_member_assign_others': instance.allowMemberAssignOthers,
  'allow_subordinate_cancel_superior_task':
      instance.allowSubordinateCancelSuperiorTask,
};

const _$ScopeGovernanceModeEnumMap = {
  ScopeGovernanceMode.flat: 'FLAT',
  ScopeGovernanceMode.hierarchical: 'HIERARCHICAL',
};

_Scope _$ScopeFromJson(Map<String, dynamic> json) => _Scope(
  scopeId: json['scope_id'] as String,
  name: json['name'] as String,
  parentScopeId: json['parent_scope_id'] as String?,
  liaisonUserId: json['liaison_user_id'] as String,
  accentColor: json['accent_color'] as String? ?? '#0E7490',
  defaultWorkPreset: json['default_work_preset'] as String? ?? 'STANDARD_9_18',
  defaultWorkStartMin: (json['default_work_start_min'] as num?)?.toInt() ?? 540,
  defaultWorkEndMin: (json['default_work_end_min'] as num?)?.toInt() ?? 1080,
  effectiveTier: json['effective_tier'] as String?,
  governance: json['governance'] == null
      ? null
      : ScopeGovernancePolicy.fromJson(
          json['governance'] as Map<String, dynamic>,
        ),
  version: (json['version'] as num?)?.toInt() ?? 1,
  extensions:
      (json['extensions'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as Map<String, dynamic>),
      ) ??
      const <String, Map<String, dynamic>>{},
);

Map<String, dynamic> _$ScopeToJson(_Scope instance) => <String, dynamic>{
  'scope_id': instance.scopeId,
  'name': instance.name,
  'parent_scope_id': instance.parentScopeId,
  'liaison_user_id': instance.liaisonUserId,
  'accent_color': instance.accentColor,
  'default_work_preset': instance.defaultWorkPreset,
  'default_work_start_min': instance.defaultWorkStartMin,
  'default_work_end_min': instance.defaultWorkEndMin,
  'effective_tier': instance.effectiveTier,
  'governance': instance.governance?.toJson(),
  'version': instance.version,
  'extensions': instance.extensions,
};

_ScopeMember _$ScopeMemberFromJson(Map<String, dynamic> json) => _ScopeMember(
  scopeId: json['scope_id'] as String,
  userId: json['user_id'] as String,
  username: json['username'] as String?,
  displayName: json['display_name'] as String,
  uniqueAliases:
      (json['unique_aliases'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  status:
      $enumDecodeNullable(_$MemberStatusEnumMap, json['status']) ??
      MemberStatus.active,
  role:
      $enumDecodeNullable(_$ScopeRoleEnumMap, json['role']) ?? ScopeRole.member,
);

Map<String, dynamic> _$ScopeMemberToJson(_ScopeMember instance) =>
    <String, dynamic>{
      'scope_id': instance.scopeId,
      'user_id': instance.userId,
      'username': instance.username,
      'display_name': instance.displayName,
      'unique_aliases': instance.uniqueAliases,
      'status': _$MemberStatusEnumMap[instance.status]!,
      'role': _$ScopeRoleEnumMap[instance.role]!,
    };

const _$MemberStatusEnumMap = {
  MemberStatus.active: 'ACTIVE',
  MemberStatus.shadow: 'SHADOW',
};

const _$ScopeRoleEnumMap = {
  ScopeRole.owner: 'OWNER',
  ScopeRole.admin: 'ADMIN',
  ScopeRole.member: 'MEMBER',
};

_DirectoryUser _$DirectoryUserFromJson(Map<String, dynamic> json) =>
    _DirectoryUser(
      username: json['username'] as String,
      displayName: json['display_name'] as String,
      emailMasked: json['email_masked'] as String?,
      alreadyInScope: json['already_in_scope'] as bool? ?? false,
    );

Map<String, dynamic> _$DirectoryUserToJson(_DirectoryUser instance) =>
    <String, dynamic>{
      'username': instance.username,
      'display_name': instance.displayName,
      'email_masked': instance.emailMasked,
      'already_in_scope': instance.alreadyInScope,
    };

_ScopeInviteResponse _$ScopeInviteResponseFromJson(Map<String, dynamic> json) =>
    _ScopeInviteResponse(
      inviteCode: json['invite_code'] as String,
      scopeId: json['scope_id'] as String,
      shadowUserId: json['shadow_user_id'] as String?,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$ScopeInviteResponseToJson(
  _ScopeInviteResponse instance,
) => <String, dynamic>{
  'invite_code': instance.inviteCode,
  'scope_id': instance.scopeId,
  'shadow_user_id': instance.shadowUserId,
  'expires_at': instance.expiresAt.toIso8601String(),
};

_RemoveMemberResponse _$RemoveMemberResponseFromJson(
  Map<String, dynamic> json,
) => _RemoveMemberResponse(
  removed: json['removed'] as bool? ?? true,
  scopeId: json['scope_id'] as String,
  userId: json['user_id'] as String,
  unassignedTasks: (json['unassigned_tasks'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$RemoveMemberResponseToJson(
  _RemoveMemberResponse instance,
) => <String, dynamic>{
  'removed': instance.removed,
  'scope_id': instance.scopeId,
  'user_id': instance.userId,
  'unassigned_tasks': instance.unassignedTasks,
};
