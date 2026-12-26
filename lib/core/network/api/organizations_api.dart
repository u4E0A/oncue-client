part of '../oncue_api_client.dart';

mixin _OrganizationsApiMixin on _OnCueApiBase {
  String _org(String orgId) =>
      '/api/v1/organizations/${Uri.encodeComponent(orgId)}';

  Future<List<Organization>> listOrganizations({
    bool includeArchived = false,
  }) async {
    final json = await _http.getJson(
      '/api/v1/organizations',
      queryParameters: <String, dynamic>{
        if (includeArchived) 'include_archived': true,
      },
    );
    return _decodeItems(json, Organization.fromJson);
  }

  Future<Organization> createOrganization({
    required String name,
    String? slug,
  }) async {
    final json = await _http.postJson(
      '/api/v1/organizations',
      data: <String, dynamic>{
        'name': name.trim(),
        if (slug != null && slug.trim().isNotEmpty) 'slug': slug.trim(),
      },
      useIdempotency: true,
    );
    return Organization.fromJson(json['organization'] as Map<String, dynamic>);
  }

  Future<Organization> getOrganization(String orgId) async {
    final json = await _http.getJson(_org(orgId));
    return Organization.fromJson(json['organization'] as Map<String, dynamic>);
  }

  Future<Organization> updateOrganization(
    String orgId, {
    required String name,
  }) async {
    final json = await _http.patchJson(
      _org(orgId),
      data: <String, dynamic>{'name': name.trim()},
      useIdempotency: true,
    );
    return Organization.fromJson(json['organization'] as Map<String, dynamic>);
  }

  Future<OrganizationMember> transferOrgOwnership(
    String orgId, {
    required String targetUserId,
    required String currentPassword,
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/transfer-ownership',
      data: <String, dynamic>{
        'target_user_id': targetUserId,
        'current_password': currentPassword,
      },
      useIdempotency: true,
    );
    return OrganizationMember.fromJson(json['member'] as Map<String, dynamic>);
  }

  Future<Organization> archiveOrganization(
    String orgId, {
    required String currentPassword,
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/archive',
      data: <String, dynamic>{'current_password': currentPassword},
      useIdempotency: true,
    );
    return Organization.fromJson(json['organization'] as Map<String, dynamic>);
  }

  Future<List<OrganizationMember>> listOrgMembers(String orgId) async {
    final json = await _http.getJson('${_org(orgId)}/members');
    return _decodeItems(json, OrganizationMember.fromJson);
  }

  Future<OrganizationMember> updateOrgMemberRole(
    String orgId,
    String userId,
    String role,
  ) async {
    final json = await _http.patchJson(
      '${_org(orgId)}/members/${Uri.encodeComponent(userId)}',
      data: <String, dynamic>{'role': role},
      useIdempotency: true,
    );
    return OrganizationMember.fromJson(json['member'] as Map<String, dynamic>);
  }

  Future<void> removeOrgMember(String orgId, String userId) async {
    await _http.deleteJson(
      '${_org(orgId)}/members/${Uri.encodeComponent(userId)}',
      useIdempotency: true,
    );
  }

  Future<List<OrganizationInvite>> listOrgInvites(String orgId) async {
    final json = await _http.getJson('${_org(orgId)}/invites');
    return _decodeItems(json, OrganizationInvite.fromJson);
  }

  Future<OrganizationInvite> createOrgInvite(
    String orgId, {
    String? targetUsername,
    String? targetUserId,
    String role = 'MEMBER',
    int? expiresDays,
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/invites',
      data: <String, dynamic>{
        if (targetUsername != null && targetUsername.trim().isNotEmpty)
          'target_username': targetUsername.trim(),
        if (targetUserId != null && targetUserId.trim().isNotEmpty)
          'target_user_id': targetUserId.trim(),
        'role': role,
        'expires_days': ?expiresDays,
      },
      useIdempotency: true,
    );
    return OrganizationInvite.fromJson(json['invite'] as Map<String, dynamic>);
  }

  Future<OrganizationInvite> revokeOrgInvite(
    String orgId,
    String inviteId,
  ) async {
    final json = await _http.deleteJson(
      '${_org(orgId)}/invites/${Uri.encodeComponent(inviteId)}',
      useIdempotency: true,
    );
    return OrganizationInvite.fromJson(json['invite'] as Map<String, dynamic>);
  }

  Future<List<OrganizationScopeRow>> listOrgScopes(String orgId) async {
    final json = await _http.getJson('${_org(orgId)}/scopes');
    return _decodeItems(json, OrganizationScopeRow.fromJson);
  }

  Future<Scope> createOrgScope(
    String orgId, {
    required String name,
    String? accentColor,
    String? defaultWorkPreset,
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scopes',
      data: <String, dynamic>{
        'name': name.trim(),
        'accent_color': ?accentColor,
        'default_work_preset': ?defaultWorkPreset,
      },
      useIdempotency: true,
    );
    return Scope.fromJson(json['scope'] as Map<String, dynamic>);
  }

  Future<ScopeMember> explicitJoinOrgScope(String orgId, String scopeId) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scopes/${encodeScopeIdPath(scopeId)}/join-explicit',
      useIdempotency: true,
    );
    return ScopeMember.fromJson(json['member'] as Map<String, dynamic>);
  }

  Future<AddMemberOutcome> assignOrgScopeMember(
    String orgId,
    String scopeId, {
    String? targetUsername,
    String? targetUserId,
    String role = 'MEMBER',
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scopes/${encodeScopeIdPath(scopeId)}/members',
      data: <String, dynamic>{
        if (targetUsername != null && targetUsername.trim().isNotEmpty)
          'target_username': targetUsername.trim(),
        if (targetUserId != null && targetUserId.trim().isNotEmpty)
          'target_user_id': targetUserId.trim(),
        'role': role,
      },
      useIdempotency: true,
    );
    return AddMemberOutcome.fromJson(json);
  }

  Future<List<OrganizationScopeTransfer>> listOrgTransfers(String orgId) async {
    final json = await _http.getJson('${_org(orgId)}/scope-transfers');
    return _decodeItems(json, OrganizationScopeTransfer.fromJson);
  }

  Future<OrganizationScopeTransfer> requestAdoptScope(
    String orgId, {
    required String scopeId,
    bool transferExistingAttachments = false,
    String? reason,
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scope-transfers/adopt',
      data: <String, dynamic>{
        'scope_id': scopeId,
        'transfer_existing_attachments': transferExistingAttachments,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
      useIdempotency: true,
    );
    return OrganizationScopeTransfer.fromJson(
      json['transfer'] as Map<String, dynamic>,
    );
  }

  Future<OrganizationScopeTransfer> requestDetachScope(
    String orgId, {
    required String scopeId,
    String? reason,
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scope-transfers/detach',
      data: <String, dynamic>{
        'scope_id': scopeId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
      useIdempotency: true,
    );
    return OrganizationScopeTransfer.fromJson(
      json['transfer'] as Map<String, dynamic>,
    );
  }

  Future<OrganizationScopeTransfer> approveOrgTransfer(
    String orgId,
    String transferId, {
    required String currentPassword,
  }) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scope-transfers/${Uri.encodeComponent(transferId)}/approve',
      data: <String, dynamic>{'current_password': currentPassword},
      useIdempotency: true,
    );
    return OrganizationScopeTransfer.fromJson(
      json['transfer'] as Map<String, dynamic>,
    );
  }

  Future<OrganizationScopeTransfer> rejectOrgTransfer(
    String orgId,
    String transferId,
  ) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scope-transfers/${Uri.encodeComponent(transferId)}/reject',
      useIdempotency: true,
    );
    return OrganizationScopeTransfer.fromJson(
      json['transfer'] as Map<String, dynamic>,
    );
  }

  Future<OrganizationScopeTransfer> cancelOrgTransfer(
    String orgId,
    String transferId,
  ) async {
    final json = await _http.postJson(
      '${_org(orgId)}/scope-transfers/${Uri.encodeComponent(transferId)}/cancel',
      useIdempotency: true,
    );
    return OrganizationScopeTransfer.fromJson(
      json['transfer'] as Map<String, dynamic>,
    );
  }

  Future<OrganizationUsageSummary> getOrgUsage(String orgId) async {
    final json = await _http.getJson('${_org(orgId)}/usage');
    return OrganizationUsageSummary.fromJson(json);
  }

  Future<({List<OrganizationAuditLog> items, int total})> listOrgAuditLogs(
    String orgId, {
    String? action,
    int limit = 50,
    int offset = 0,
  }) async {
    final json = await _http.getJson(
      '${_org(orgId)}/audit-logs',
      queryParameters: <String, dynamic>{
        if (action != null && action.isNotEmpty) 'action': action,
        'limit': limit,
        'offset': offset,
      },
    );
    final items = _decodeItems(json, OrganizationAuditLog.fromJson);
    final total = (json['total'] as num?)?.toInt() ?? items.length;
    return (items: items, total: total);
  }
}
