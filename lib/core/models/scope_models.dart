import 'package:freezed_annotation/freezed_annotation.dart';

part 'scope_models.freezed.dart';
part 'scope_models.g.dart';

enum ScopeGovernanceMode {
  @JsonValue('FLAT')
  flat,
  @JsonValue('HIERARCHICAL')
  hierarchical,
}

enum ScopeRole {
  @JsonValue('OWNER')
  owner('OWNER'),
  @JsonValue('ADMIN')
  admin('ADMIN'),
  @JsonValue('MEMBER')
  member('MEMBER');

  const ScopeRole(this.apiValue);
  final String apiValue;
}

enum MemberStatus {
  @JsonValue('ACTIVE')
  active,
  @JsonValue('SHADOW')
  shadow,
}

@freezed
abstract class ScopeGovernancePolicy with _$ScopeGovernancePolicy {
  const factory ScopeGovernancePolicy({
    @Default(ScopeGovernanceMode.flat) ScopeGovernanceMode mode,
    @JsonKey(name: 'allow_subordinate_direct_decline')
    @Default(true)
    bool allowSubordinateDirectDecline,
    @JsonKey(name: 'allow_member_assign_others')
    @Default(true)
    bool allowMemberAssignOthers,
    @JsonKey(name: 'allow_subordinate_cancel_superior_task')
    @Default(true)
    bool allowSubordinateCancelSuperiorTask,
  }) = _ScopeGovernancePolicy;

  factory ScopeGovernancePolicy.fromJson(Map<String, dynamic> json) =>
      _$ScopeGovernancePolicyFromJson(json);
}

@freezed
abstract class Scope with _$Scope {
  const factory Scope({
    @JsonKey(name: 'scope_id') required String scopeId,
    required String name,
    @JsonKey(name: 'parent_scope_id') String? parentScopeId,
    @JsonKey(name: 'organization_id') String? organizationId,
    @JsonKey(name: 'liaison_user_id') required String liaisonUserId,
    @JsonKey(name: 'accent_color') @Default('#0E7490') String accentColor,
    @JsonKey(name: 'default_work_preset')
    @Default('STANDARD_9_18')
    String defaultWorkPreset,
    @JsonKey(name: 'default_work_start_min')
    @Default(540)
    int defaultWorkStartMin,
    @JsonKey(name: 'default_work_end_min') @Default(1080) int defaultWorkEndMin,
    @JsonKey(name: 'effective_tier') String? effectiveTier,
    ScopeGovernancePolicy? governance,
    @Default(1) int version,
    @Default(<String, Map<String, dynamic>>{})
    Map<String, Map<String, dynamic>> extensions,
  }) = _Scope;

  factory Scope.fromJson(Map<String, dynamic> json) => _$ScopeFromJson(json);
}

@freezed
abstract class ScopeMember with _$ScopeMember {
  const factory ScopeMember({
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'user_id') required String userId,
    String? username,
    @JsonKey(name: 'display_name') required String displayName,
    @JsonKey(name: 'unique_aliases')
    @Default(<String>[])
    List<String> uniqueAliases,
    @Default(MemberStatus.active) MemberStatus status,
    @Default(ScopeRole.member) ScopeRole role,
  }) = _ScopeMember;

  factory ScopeMember.fromJson(Map<String, dynamic> json) =>
      _$ScopeMemberFromJson(json);
}

@freezed
abstract class DirectoryUser with _$DirectoryUser {
  const factory DirectoryUser({
    @JsonKey(name: 'user_id') String? userId,
    required String username,
    @JsonKey(name: 'display_name') required String displayName,
    @JsonKey(name: 'email_masked') String? emailMasked,
    @JsonKey(name: 'already_in_scope') @Default(false) bool alreadyInScope,
  }) = _DirectoryUser;

  factory DirectoryUser.fromJson(Map<String, dynamic> json) =>
      _$DirectoryUserFromJson(json);
}

@freezed
abstract class ScopeInviteResponse with _$ScopeInviteResponse {
  const factory ScopeInviteResponse({
    @JsonKey(name: 'invite_id') String? inviteId,
    @JsonKey(name: 'invite_code') required String inviteCode,
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'shadow_user_id') String? shadowUserId,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _ScopeInviteResponse;

  factory ScopeInviteResponse.fromJson(Map<String, dynamic> json) =>
      _$ScopeInviteResponseFromJson(json);
}

@freezed
abstract class ScopeTargetedInvite with _$ScopeTargetedInvite {
  const factory ScopeTargetedInvite({
    @JsonKey(name: 'invite_id') required String inviteId,
    @JsonKey(name: 'scope_id') @Default('') String scopeId,
    @JsonKey(name: 'scope_name') @Default('') String scopeName,
    @JsonKey(name: 'invite_kind') @Default('targeted') String inviteKind,
    @JsonKey(name: 'inviter_name') @Default('') String inviterName,
    @JsonKey(name: 'target_user_id') String? targetUserId,
    @JsonKey(name: 'target_username') String? targetUsername,
    @JsonKey(name: 'target_display_name') String? targetDisplayName,
    @JsonKey(name: 'shadow_user_id') String? shadowUserId,
    @JsonKey(name: 'shadow_display_name') String? shadowDisplayName,
    @JsonKey(name: 'shadow_task_count') @Default(0) int shadowTaskCount,
    @Default('pending') String status,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _ScopeTargetedInvite;

  factory ScopeTargetedInvite.fromJson(Map<String, dynamic> json) =>
      _$ScopeTargetedInviteFromJson(json);
}

@freezed
abstract class AddMemberOutcome with _$AddMemberOutcome {
  const factory AddMemberOutcome({
    @Default('joined') String outcome,
    ScopeMember? member,
    ScopeTargetedInvite? invite,
    @JsonKey(name: 'invite_id') String? inviteId,
    @JsonKey(name: 'reclaimed_tasks') @Default(0) int reclaimedTasks,
  }) = _AddMemberOutcome;

  factory AddMemberOutcome.fromJson(Map<String, dynamic> json) =>
      _$AddMemberOutcomeFromJson(json);
}

@freezed
abstract class RemoveMemberResponse with _$RemoveMemberResponse {
  const factory RemoveMemberResponse({
    @Default(true) bool removed,
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'unassigned_tasks') @Default(0) int unassignedTasks,
  }) = _RemoveMemberResponse;

  factory RemoveMemberResponse.fromJson(Map<String, dynamic> json) =>
      _$RemoveMemberResponseFromJson(json);
}
