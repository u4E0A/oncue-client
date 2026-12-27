// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'organization_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Organization _$OrganizationFromJson(Map<String, dynamic> json) =>
    _Organization(
      orgId: json['org_id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String?,
      status: json['status'] as String? ?? 'active',
      createdBy: json['created_by'] as String? ?? '',
      archivedAt: json['archived_at'] == null
          ? null
          : DateTime.parse(json['archived_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      myRole: json['my_role'] as String?,
      myStatus: json['my_status'] as String?,
    );

Map<String, dynamic> _$OrganizationToJson(_Organization instance) =>
    <String, dynamic>{
      'org_id': instance.orgId,
      'name': instance.name,
      'slug': instance.slug,
      'status': instance.status,
      'created_by': instance.createdBy,
      'archived_at': instance.archivedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'my_role': instance.myRole,
      'my_status': instance.myStatus,
    };

_OrganizationMember _$OrganizationMemberFromJson(Map<String, dynamic> json) =>
    _OrganizationMember(
      orgId: json['org_id'] as String,
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      role: json['role'] as String? ?? 'MEMBER',
      status: json['status'] as String? ?? 'active',
      joinedAt: json['joined_at'] == null
          ? null
          : DateTime.parse(json['joined_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$OrganizationMemberToJson(_OrganizationMember instance) =>
    <String, dynamic>{
      'org_id': instance.orgId,
      'user_id': instance.userId,
      'username': instance.username,
      'display_name': instance.displayName,
      'role': instance.role,
      'status': instance.status,
      'joined_at': instance.joinedAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_OrganizationInvite _$OrganizationInviteFromJson(Map<String, dynamic> json) =>
    _OrganizationInvite(
      inviteId: json['invite_id'] as String,
      orgId: json['org_id'] as String,
      orgName: json['org_name'] as String?,
      targetUserId: json['target_user_id'] as String?,
      targetUsername: json['target_username'] as String?,
      targetDisplayName: json['target_display_name'] as String?,
      inviterName: json['inviter_name'] as String?,
      role: json['role'] as String? ?? 'MEMBER',
      invitedBy: json['invited_by'] as String?,
      status: json['status'] as String? ?? 'pending',
      expiresAt: DateTime.parse(json['expires_at'] as String),
      decidedAt: json['decided_at'] == null
          ? null
          : DateTime.parse(json['decided_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$OrganizationInviteToJson(_OrganizationInvite instance) =>
    <String, dynamic>{
      'invite_id': instance.inviteId,
      'org_id': instance.orgId,
      'org_name': instance.orgName,
      'target_user_id': instance.targetUserId,
      'target_username': instance.targetUsername,
      'target_display_name': instance.targetDisplayName,
      'inviter_name': instance.inviterName,
      'role': instance.role,
      'invited_by': instance.invitedBy,
      'status': instance.status,
      'expires_at': instance.expiresAt.toIso8601String(),
      'decided_at': instance.decidedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
    };

_MyInvitesResponse _$MyInvitesResponseFromJson(
  Map<String, dynamic> json,
) => _MyInvitesResponse(
  scopeInvites:
      (json['scope_invites'] as List<dynamic>?)
          ?.map((e) => ScopeTargetedInvite.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ScopeTargetedInvite>[],
  orgInvites:
      (json['org_invites'] as List<dynamic>?)
          ?.map((e) => OrganizationInvite.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OrganizationInvite>[],
);

Map<String, dynamic> _$MyInvitesResponseToJson(_MyInvitesResponse instance) =>
    <String, dynamic>{
      'scope_invites': instance.scopeInvites.map((e) => e.toJson()).toList(),
      'org_invites': instance.orgInvites.map((e) => e.toJson()).toList(),
    };

_OrganizationScopeRow _$OrganizationScopeRowFromJson(
  Map<String, dynamic> json,
) => _OrganizationScopeRow(
  scopeId: json['scope_id'] as String,
  name: json['name'] as String,
  organizationId: json['organization_id'] as String?,
  liaisonUserId: json['liaison_user_id'] as String? ?? '',
  accentColor: json['accent_color'] as String? ?? '#0E7490',
  joined: json['joined'] as bool? ?? false,
  memberCount: (json['member_count'] as num?)?.toInt() ?? 0,
  storageBytes: (json['storage_bytes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$OrganizationScopeRowToJson(
  _OrganizationScopeRow instance,
) => <String, dynamic>{
  'scope_id': instance.scopeId,
  'name': instance.name,
  'organization_id': instance.organizationId,
  'liaison_user_id': instance.liaisonUserId,
  'accent_color': instance.accentColor,
  'joined': instance.joined,
  'member_count': instance.memberCount,
  'storage_bytes': instance.storageBytes,
};

_OrganizationScopeTransfer _$OrganizationScopeTransferFromJson(
  Map<String, dynamic> json,
) => _OrganizationScopeTransfer(
  transferId: json['transfer_id'] as String,
  scopeId: json['scope_id'] as String,
  orgId: json['org_id'] as String,
  kind: json['kind'] as String,
  status: json['status'] as String? ?? 'pending',
  fromOrgId: json['from_org_id'] as String?,
  toOrgId: json['to_org_id'] as String?,
  transferExistingAttachments:
      json['transfer_existing_attachments'] as bool? ?? false,
  attachmentPolicy: json['attachment_policy'] as String? ?? '',
  requestedBy: json['requested_by'] as String? ?? '',
  approvedBy: json['approved_by'] as String?,
  reason: json['reason'] as String? ?? '',
  snapshot:
      json['snapshot'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
  effectiveAt: json['effective_at'] == null
      ? null
      : DateTime.parse(json['effective_at'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$OrganizationScopeTransferToJson(
  _OrganizationScopeTransfer instance,
) => <String, dynamic>{
  'transfer_id': instance.transferId,
  'scope_id': instance.scopeId,
  'org_id': instance.orgId,
  'kind': instance.kind,
  'status': instance.status,
  'from_org_id': instance.fromOrgId,
  'to_org_id': instance.toOrgId,
  'transfer_existing_attachments': instance.transferExistingAttachments,
  'attachment_policy': instance.attachmentPolicy,
  'requested_by': instance.requestedBy,
  'approved_by': instance.approvedBy,
  'reason': instance.reason,
  'snapshot': instance.snapshot,
  'expires_at': instance.expiresAt?.toIso8601String(),
  'effective_at': instance.effectiveAt?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

_OrganizationUsageSummary _$OrganizationUsageSummaryFromJson(
  Map<String, dynamic> json,
) => _OrganizationUsageSummary(
  ownerType: json['owner_type'] as String? ?? 'organization',
  ownerId: json['owner_id'] as String? ?? '',
  planId: json['plan_id'] as String?,
  planName: json['plan_name'] as String?,
  occupiedSeats: (json['occupied_seats'] as num?)?.toInt() ?? 0,
  maxOrgSeats: (json['max_org_seats'] as num?)?.toInt(),
  workspaceCount: (json['workspace_count'] as num?)?.toInt() ?? 0,
  maxWorkspaceMembers: (json['max_workspace_members'] as num?)?.toInt() ?? 0,
  maxTeamMembers: (json['max_team_members'] as num?)?.toInt(),
  usedStorageBytes: (json['used_storage_bytes'] as num?)?.toInt() ?? 0,
  maxStorageBytes: (json['max_storage_bytes'] as num?)?.toInt(),
  maxAttachmentBytes: (json['max_attachment_bytes'] as num?)?.toInt(),
  usedAiToday: (json['used_ai_today'] as num?)?.toInt() ?? 0,
  dailyAiLimit: (json['daily_ai_limit'] as num?)?.toInt(),
  remainingAiToday: (json['remaining_ai_today'] as num?)?.toInt(),
);

Map<String, dynamic> _$OrganizationUsageSummaryToJson(
  _OrganizationUsageSummary instance,
) => <String, dynamic>{
  'owner_type': instance.ownerType,
  'owner_id': instance.ownerId,
  'plan_id': instance.planId,
  'plan_name': instance.planName,
  'occupied_seats': instance.occupiedSeats,
  'max_org_seats': instance.maxOrgSeats,
  'workspace_count': instance.workspaceCount,
  'max_workspace_members': instance.maxWorkspaceMembers,
  'max_team_members': instance.maxTeamMembers,
  'used_storage_bytes': instance.usedStorageBytes,
  'max_storage_bytes': instance.maxStorageBytes,
  'max_attachment_bytes': instance.maxAttachmentBytes,
  'used_ai_today': instance.usedAiToday,
  'daily_ai_limit': instance.dailyAiLimit,
  'remaining_ai_today': instance.remainingAiToday,
};

_OrganizationAuditLog _$OrganizationAuditLogFromJson(
  Map<String, dynamic> json,
) => _OrganizationAuditLog(
  logId: json['log_id'] as String,
  orgId: json['org_id'] as String,
  actorUserId: json['actor_user_id'] as String? ?? '',
  actorLabel: json['actor_label'] as String? ?? '',
  action: json['action'] as String,
  targetType: json['target_type'] as String? ?? '',
  targetId: json['target_id'] as String?,
  summary: json['summary'] as String? ?? '',
  meta: json['meta'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$OrganizationAuditLogToJson(
  _OrganizationAuditLog instance,
) => <String, dynamic>{
  'log_id': instance.logId,
  'org_id': instance.orgId,
  'actor_user_id': instance.actorUserId,
  'actor_label': instance.actorLabel,
  'action': instance.action,
  'target_type': instance.targetType,
  'target_id': instance.targetId,
  'summary': instance.summary,
  'meta': instance.meta,
  'created_at': instance.createdAt?.toIso8601String(),
};

_BotScopeGrant _$BotScopeGrantFromJson(Map<String, dynamic> json) =>
    _BotScopeGrant(
      grantId: json['grant_id'] as String,
      tokenId: json['token_id'] as String,
      scopeId: json['scope_id'] as String,
      status: json['status'] as String? ?? 'active',
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      resourceOwnerType: json['resource_owner_type'] as String? ?? 'user',
      resourceOwnerId: json['resource_owner_id'] as String? ?? '',
      grantedBy: json['granted_by'] as String? ?? '',
      approvedBy: json['approved_by'] as String?,
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
      grantVersion: (json['grant_version'] as num?)?.toInt() ?? 1,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      revokedAt: json['revoked_at'] == null
          ? null
          : DateTime.parse(json['revoked_at'] as String),
      tokenName: json['token_name'] as String?,
      tokenPrefix: json['token_prefix'] as String?,
      botKind: json['bot_kind'] as String?,
      organizationId: json['organization_id'] as String?,
      tokenRevokedAt: json['token_revoked_at'] == null
          ? null
          : DateTime.parse(json['token_revoked_at'] as String),
      tokenPermissions:
          (json['token_permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$BotScopeGrantToJson(_BotScopeGrant instance) =>
    <String, dynamic>{
      'grant_id': instance.grantId,
      'token_id': instance.tokenId,
      'scope_id': instance.scopeId,
      'status': instance.status,
      'permissions': instance.permissions,
      'resource_owner_type': instance.resourceOwnerType,
      'resource_owner_id': instance.resourceOwnerId,
      'granted_by': instance.grantedBy,
      'approved_by': instance.approvedBy,
      'expires_at': instance.expiresAt?.toIso8601String(),
      'grant_version': instance.grantVersion,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'revoked_at': instance.revokedAt?.toIso8601String(),
      'token_name': instance.tokenName,
      'token_prefix': instance.tokenPrefix,
      'bot_kind': instance.botKind,
      'organization_id': instance.organizationId,
      'token_revoked_at': instance.tokenRevokedAt?.toIso8601String(),
      'token_permissions': instance.tokenPermissions,
    };

_BotAuditLog _$BotAuditLogFromJson(Map<String, dynamic> json) => _BotAuditLog(
  logId: json['log_id'] as String,
  tokenId: json['token_id'] as String,
  botKind: json['bot_kind'] as String? ?? 'workspace',
  orgId: json['org_id'] as String?,
  scopeId: json['scope_id'] as String?,
  actorUserId: json['actor_user_id'] as String?,
  action: json['action'] as String,
  targetId: json['target_id'] as String?,
  grantVersion: (json['grant_version'] as num?)?.toInt() ?? 1,
  decision: json['decision'] as String? ?? 'allowed',
  summary: json['summary'] as String? ?? '',
  meta: json['meta'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$BotAuditLogToJson(_BotAuditLog instance) =>
    <String, dynamic>{
      'log_id': instance.logId,
      'token_id': instance.tokenId,
      'bot_kind': instance.botKind,
      'org_id': instance.orgId,
      'scope_id': instance.scopeId,
      'actor_user_id': instance.actorUserId,
      'action': instance.action,
      'target_id': instance.targetId,
      'grant_version': instance.grantVersion,
      'decision': instance.decision,
      'summary': instance.summary,
      'meta': instance.meta,
      'created_at': instance.createdAt?.toIso8601String(),
    };
