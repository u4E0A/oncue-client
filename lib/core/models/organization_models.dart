import 'package:freezed_annotation/freezed_annotation.dart';

import 'scope_models.dart';

part 'organization_models.freezed.dart';
part 'organization_models.g.dart';

@freezed
abstract class Organization with _$Organization {
  const factory Organization({
    @JsonKey(name: 'org_id') required String orgId,
    required String name,
    String? slug,
    @Default('active') String status,
    @JsonKey(name: 'created_by') @Default('') String createdBy,
    @JsonKey(name: 'archived_at') DateTime? archivedAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'my_role') String? myRole,
    @JsonKey(name: 'my_status') String? myStatus,
  }) = _Organization;

  factory Organization.fromJson(Map<String, dynamic> json) =>
      _$OrganizationFromJson(json);
}

@freezed
abstract class OrganizationMember with _$OrganizationMember {
  const factory OrganizationMember({
    @JsonKey(name: 'org_id') required String orgId,
    @JsonKey(name: 'user_id') required String userId,
    String? username,
    @JsonKey(name: 'display_name') String? displayName,
    @Default('MEMBER') String role,
    @Default('active') String status,
    @JsonKey(name: 'joined_at') DateTime? joinedAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _OrganizationMember;

  factory OrganizationMember.fromJson(Map<String, dynamic> json) =>
      _$OrganizationMemberFromJson(json);
}

@freezed
abstract class OrganizationInvite with _$OrganizationInvite {
  const factory OrganizationInvite({
    @JsonKey(name: 'invite_id') required String inviteId,
    @JsonKey(name: 'org_id') required String orgId,
    @JsonKey(name: 'org_name') String? orgName,
    @JsonKey(name: 'target_user_id') String? targetUserId,
    @JsonKey(name: 'target_username') String? targetUsername,
    @JsonKey(name: 'target_display_name') String? targetDisplayName,
    @JsonKey(name: 'inviter_name') String? inviterName,
    @Default('MEMBER') String role,
    @JsonKey(name: 'invited_by') String? invitedBy,
    @Default('pending') String status,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
    @JsonKey(name: 'decided_at') DateTime? decidedAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _OrganizationInvite;

  factory OrganizationInvite.fromJson(Map<String, dynamic> json) =>
      _$OrganizationInviteFromJson(json);
}

@freezed
abstract class MyInvitesResponse with _$MyInvitesResponse {
  const factory MyInvitesResponse({
    @JsonKey(name: 'scope_invites')
    @Default(<ScopeTargetedInvite>[])
    List<ScopeTargetedInvite> scopeInvites,
    @JsonKey(name: 'org_invites')
    @Default(<OrganizationInvite>[])
    List<OrganizationInvite> orgInvites,
  }) = _MyInvitesResponse;

  factory MyInvitesResponse.fromJson(Map<String, dynamic> json) =>
      _$MyInvitesResponseFromJson(json);
}

@freezed
abstract class OrganizationScopeRow with _$OrganizationScopeRow {
  const factory OrganizationScopeRow({
    @JsonKey(name: 'scope_id') required String scopeId,
    required String name,
    @JsonKey(name: 'organization_id') String? organizationId,
    @JsonKey(name: 'liaison_user_id') @Default('') String liaisonUserId,
    @JsonKey(name: 'accent_color') @Default('#0E7490') String accentColor,
    @Default(false) bool joined,
    @JsonKey(name: 'member_count') @Default(0) int memberCount,
    @JsonKey(name: 'storage_bytes') @Default(0) int storageBytes,
  }) = _OrganizationScopeRow;

  factory OrganizationScopeRow.fromJson(Map<String, dynamic> json) =>
      _$OrganizationScopeRowFromJson(json);
}

@freezed
abstract class OrganizationScopeTransfer with _$OrganizationScopeTransfer {
  const factory OrganizationScopeTransfer({
    @JsonKey(name: 'transfer_id') required String transferId,
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'org_id') required String orgId,
    required String kind,
    @Default('pending') String status,
    @JsonKey(name: 'from_org_id') String? fromOrgId,
    @JsonKey(name: 'to_org_id') String? toOrgId,
    @JsonKey(name: 'transfer_existing_attachments')
    @Default(false)
    bool transferExistingAttachments,
    @JsonKey(name: 'attachment_policy') @Default('') String attachmentPolicy,
    @JsonKey(name: 'requested_by') @Default('') String requestedBy,
    @JsonKey(name: 'approved_by') String? approvedBy,
    @Default('') String reason,
    @Default(<String, dynamic>{}) Map<String, dynamic> snapshot,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'effective_at') DateTime? effectiveAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _OrganizationScopeTransfer;

  factory OrganizationScopeTransfer.fromJson(Map<String, dynamic> json) =>
      _$OrganizationScopeTransferFromJson(json);
}

@freezed
abstract class OrganizationUsageSummary with _$OrganizationUsageSummary {
  const factory OrganizationUsageSummary({
    @JsonKey(name: 'owner_type') @Default('organization') String ownerType,
    @JsonKey(name: 'owner_id') @Default('') String ownerId,
    @JsonKey(name: 'plan_id') String? planId,
    @JsonKey(name: 'plan_name') String? planName,
    @JsonKey(name: 'occupied_seats') @Default(0) int occupiedSeats,
    @JsonKey(name: 'max_org_seats') int? maxOrgSeats,
    @JsonKey(name: 'workspace_count') @Default(0) int workspaceCount,
    @JsonKey(name: 'max_workspace_members') @Default(0) int maxWorkspaceMembers,
    @JsonKey(name: 'max_team_members') int? maxTeamMembers,
    @JsonKey(name: 'used_storage_bytes') @Default(0) int usedStorageBytes,
    @JsonKey(name: 'max_storage_bytes') int? maxStorageBytes,
    @JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,
    @JsonKey(name: 'used_ai_today') @Default(0) int usedAiToday,
    @JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,
    @JsonKey(name: 'remaining_ai_today') int? remainingAiToday,
  }) = _OrganizationUsageSummary;

  factory OrganizationUsageSummary.fromJson(Map<String, dynamic> json) =>
      _$OrganizationUsageSummaryFromJson(json);
}

@freezed
abstract class OrganizationAuditLog with _$OrganizationAuditLog {
  const factory OrganizationAuditLog({
    @JsonKey(name: 'log_id') required String logId,
    @JsonKey(name: 'org_id') required String orgId,
    @JsonKey(name: 'actor_user_id') @Default('') String actorUserId,
    @JsonKey(name: 'actor_label') @Default('') String actorLabel,
    required String action,
    @JsonKey(name: 'target_type') @Default('') String targetType,
    @JsonKey(name: 'target_id') String? targetId,
    @Default('') String summary,
    @Default(<String, dynamic>{}) Map<String, dynamic> meta,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _OrganizationAuditLog;

  factory OrganizationAuditLog.fromJson(Map<String, dynamic> json) =>
      _$OrganizationAuditLogFromJson(json);
}

@freezed
abstract class BotScopeGrant with _$BotScopeGrant {
  const factory BotScopeGrant({
    @JsonKey(name: 'grant_id') required String grantId,
    @JsonKey(name: 'token_id') required String tokenId,
    @JsonKey(name: 'scope_id') required String scopeId,
    @Default('active') String status,
    @Default(<String>[]) List<String> permissions,
    @JsonKey(name: 'resource_owner_type')
    @Default('user')
    String resourceOwnerType,
    @JsonKey(name: 'resource_owner_id') @Default('') String resourceOwnerId,
    @JsonKey(name: 'granted_by') @Default('') String grantedBy,
    @JsonKey(name: 'approved_by') String? approvedBy,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'grant_version') @Default(1) int grantVersion,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'revoked_at') DateTime? revokedAt,
    @JsonKey(name: 'token_name') String? tokenName,
    @JsonKey(name: 'token_prefix') String? tokenPrefix,
    @JsonKey(name: 'bot_kind') String? botKind,
    @JsonKey(name: 'organization_id') String? organizationId,
    @JsonKey(name: 'token_revoked_at') DateTime? tokenRevokedAt,
    @JsonKey(name: 'token_permissions')
    @Default(<String>[])
    List<String> tokenPermissions,
  }) = _BotScopeGrant;

  factory BotScopeGrant.fromJson(Map<String, dynamic> json) =>
      _$BotScopeGrantFromJson(json);
}

@freezed
abstract class BotAuditLog with _$BotAuditLog {
  const factory BotAuditLog({
    @JsonKey(name: 'log_id') required String logId,
    @JsonKey(name: 'token_id') required String tokenId,
    @JsonKey(name: 'bot_kind') @Default('workspace') String botKind,
    @JsonKey(name: 'org_id') String? orgId,
    @JsonKey(name: 'scope_id') String? scopeId,
    @JsonKey(name: 'actor_user_id') String? actorUserId,
    required String action,
    @JsonKey(name: 'target_id') String? targetId,
    @JsonKey(name: 'grant_version') @Default(1) int grantVersion,
    @Default('allowed') String decision,
    @Default('') String summary,
    @Default(<String, dynamic>{}) Map<String, dynamic> meta,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _BotAuditLog;

  factory BotAuditLog.fromJson(Map<String, dynamic> json) =>
      _$BotAuditLogFromJson(json);
}
