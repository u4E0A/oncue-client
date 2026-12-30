part of '../oncue_api_client.dart';

mixin _ScopesApiMixin on _OnCueApiBase {
  Future<InvitePreview> previewInvite(String code) async {
    final json = await _http.getJson(
      '/api/v1/invites/${Uri.encodeComponent(code)}',
    );
    return InvitePreview.fromJson(json);
  }

  Future<InviteClaimInfo> acceptInvite(String code) async {
    final json = await _http.postJson(
      '/api/v1/invites/${Uri.encodeComponent(code)}/accept',
      useIdempotency: true,
    );
    return InviteClaimInfo.fromJson(json);
  }

  Future<List<Scope>> listScopes() async {
    final json = await _http.getJson('/api/v1/scopes');
    return _decodeItems(json, Scope.fromJson);
  }

  Future<List<TaskCard>> scopeSchedule(String scopeId) async {
    final json = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/schedule',
      queryParameters: const {'include_done': true},
    );
    return _decodeItems(json, TaskCard.fromJson);
  }

  Future<Scope> createScope({required String name, String? accentColor}) async {
    final json = await _http.postJson(
      '/api/v1/scopes',
      data: <String, dynamic>{'name': name, 'accent_color': ?accentColor},
      useIdempotency: true,
    );
    return Scope.fromJson(json['scope'] as Map<String, dynamic>);
  }

  Future<Scope> updateScope(
    String scopeId, {
    String? name,
    String? accentColor,
    String? defaultWorkPreset,
    String? liaisonUserId,
    String? governanceMode,
    bool? allowSubordinateDirectDecline,
    bool? allowMemberAssignOthers,
    bool? allowSubordinateCancelSuperiorTask,
  }) async {
    final json = await _http.patchJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}',
      data: <String, dynamic>{
        'name': ?name,
        'accent_color': ?accentColor,
        'default_work_preset': ?defaultWorkPreset,
        'liaison_user_id': ?liaisonUserId,
        'governance_mode': ?governanceMode,
        'allow_subordinate_direct_decline': ?allowSubordinateDirectDecline,
        'allow_member_assign_others': ?allowMemberAssignOthers,
        'allow_subordinate_cancel_superior_task':
            ?allowSubordinateCancelSuperiorTask,
      },
      useIdempotency: true,
    );
    return Scope.fromJson(json['scope'] as Map<String, dynamic>);
  }

  Future<AddMemberOutcome> addRegisteredMember(
    String scopeId, {
    String? targetUsername,
    String? targetUserId,
    List<String> uniqueAliases = const [],
    String? claimShadowUserId,
  }) async {
    final json = await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/members/add-user',
      data: <String, dynamic>{
        if (targetUsername != null && targetUsername.trim().isNotEmpty)
          'target_username': targetUsername.trim(),
        if (targetUserId != null && targetUserId.trim().isNotEmpty)
          'target_user_id': targetUserId.trim(),
        if (uniqueAliases.isNotEmpty) 'unique_aliases': uniqueAliases,
        if (claimShadowUserId != null && claimShadowUserId.trim().isNotEmpty)
          'claim_shadow_user_id': claimShadowUserId.trim(),
      },
      useIdempotency: true,
    );
    return AddMemberOutcome.fromJson(json);
  }

  Future<List<ScopeTargetedInvite>> listScopeInvites(String scopeId) async {
    final json = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/invites',
    );
    return _decodeItems(json, ScopeTargetedInvite.fromJson);
  }

  Future<void> revokeScopeInvite(String scopeId, String inviteId) async {
    await _http.deleteJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/invites/${Uri.encodeComponent(inviteId)}',
      useIdempotency: true,
    );
  }

  Future<ScopeMember> addShadowMember(
    String scopeId,
    String displayName,
    List<String> aliases,
  ) async {
    final json = await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/members',
      data: {'display_name': displayName, 'unique_aliases': aliases},
      useIdempotency: true,
    );
    return ScopeMember.fromJson(json['member'] as Map<String, dynamic>);
  }

  Future<List<({String source, String target, String tier})>> listScopeLinks(
    String scopeId,
  ) async {
    final json = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/links',
    );
    return _decodeItems(
      json,
      (item) => (
        source: item['source_scope_id'] as String,
        target: item['target_scope_id'] as String,
        tier: item['tier'] as String,
      ),
    );
  }

  Future<void> setScopeLink(String scopeId, String target, String tier) async {
    await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/links',
      data: {'target_scope_id': target, 'tier': tier},
      useIdempotency: true,
    );
  }

  Future<void> deleteScopeLink(String scopeId, String targetScopeId) async {
    await _http.deleteJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/links?target_scope_id=${Uri.encodeQueryComponent(targetScopeId)}',
      useIdempotency: true,
    );
  }

  Future<
    List<
      ({
        String id,
        String scopeId,
        String contractTaskId,
        String? peerEndpointUrl,
        String status,
        DateTime? createdAt,
      })
    >
  >
  listBridges(String scopeId) async {
    final json = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/bridges',
    );
    return _decodeItems(
      json,
      (item) => (
        id: item['bridge_id'] as String,
        scopeId: item['scope_id'] as String? ?? scopeId,
        contractTaskId: item['contract_task_id'] as String? ?? '',
        peerEndpointUrl: item['peer_endpoint_url'] as String?,
        status: item['status'] as String? ?? 'active',
        createdAt: item['created_at'] is String
            ? DateTime.tryParse(item['created_at'] as String)
            : null,
      ),
    );
  }

  Future<({String id, String token})> createBridge(
    String scopeId,
    String title, {
    DateTime? dueAt,
    String? deliverable,
    String? peerEndpointUrl,
  }) async {
    final json = await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/bridges',
      data: <String, dynamic>{
        'contract_title': title,
        if (dueAt != null) 'due_at': dueAt.toUtc().toIso8601String(),
        if (deliverable != null && deliverable.trim().isNotEmpty)
          'deliverable': deliverable.trim(),
        if (peerEndpointUrl != null && peerEndpointUrl.trim().isNotEmpty)
          'peer_endpoint_url': peerEndpointUrl.trim(),
      },
      useIdempotency: true,
    );
    return (
      id: json['bridge']['bridge_id'] as String,
      token: json['bridge_token'] as String,
    );
  }

  Future<void> revokeBridge(String scopeId, String bridgeId) async {
    await _http.deleteJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/bridges/${Uri.encodeComponent(bridgeId)}',
      useIdempotency: true,
    );
  }

  Future<ScopeInviteResponse> createInvite(
    String scopeId, {
    String? shadowUserId,
    int expiresDays = 7,
  }) async {
    final json = await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/invites',
      data: <String, dynamic>{
        if (shadowUserId != null && shadowUserId.trim().isNotEmpty)
          'shadow_user_id': shadowUserId.trim(),
        'expires_days': expiresDays,
      },
      useIdempotency: true,
    );
    return ScopeInviteResponse.fromJson(json);
  }

  Future<ScopeMember> updateMemberRole(
    String scopeId,
    String memberUserId,
    ScopeRole role,
  ) async {
    final json = await _http.patchJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/members/${Uri.encodeComponent(memberUserId)}/role',
      data: <String, dynamic>{'role': role.apiValue},
      useIdempotency: true,
    );
    return ScopeMember.fromJson(json['member'] as Map<String, dynamic>);
  }

  Future<RemoveMemberResponse> removeMember(
    String scopeId,
    String memberUserId,
  ) async {
    final json = await _http.deleteJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/members/${Uri.encodeComponent(memberUserId)}',
      useIdempotency: true,
    );
    return RemoveMemberResponse.fromJson(json);
  }

  Future<List<ScopeMember>> listMembers(String scopeId) async {
    final json = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/members',
    );
    return _decodeItems(json, ScopeMember.fromJson);
  }

  Future<RadarSnapshot> radar(
    String scopeId,
    String userId, {
    DateTime? from,
    int durationMinutes = 60,
  }) async {
    final json = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/members/${Uri.encodeComponent(userId)}/radar',
      queryParameters: <String, dynamic>{
        'duration_minutes': durationMinutes,
        if (from != null) 'from': from.toUtc().toIso8601String(),
      },
    );
    return RadarSnapshot.fromJson(json);
  }

  Future<List<CanonicalFact>> myFacts() async {
    final json = await _http.getJson('/api/v1/me/facts');
    return _decodeItems(json, CanonicalFact.fromJson);
  }

  Future<CanonicalFact> createFact(
    String scopeId, {
    required String label,
    required String definition,
    required String value,
  }) async {
    final json = await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/facts',
      data: <String, dynamic>{
        'label': label,
        'definition': definition,
        'value': value,
      },
      useIdempotency: true,
    );
    return CanonicalFact.fromJson(json['fact'] as Map<String, dynamic>);
  }

  Future<UpdateFactResponse> updateFact(
    String factId, {
    required String updateMode,
    String? label,
    String? value,
    String? definition,
    int? expectedVersion,
  }) async {
    final json = await _http.patchJson(
      '/api/v1/facts/${Uri.encodeComponent(factId)}',
      data: <String, dynamic>{
        'update_mode': updateMode,
        'label': ?label,
        'value': ?value,
        'definition': ?definition,
      },
      expectedVersion: expectedVersion,
      useIdempotency: true,
    );
    return UpdateFactResponse.fromJson(json);
  }

  Future<List<TaskCard>> listFactReferences(String factId) async {
    final json = await _http.getJson(
      '/api/v1/facts/${Uri.encodeComponent(factId)}/references',
    );
    return _decodeItems(json, TaskCard.fromJson);
  }

  Future<TaskCard> ackFactSemantic(String taskId, String factId) async {
    final json = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/facts/${Uri.encodeComponent(factId)}/ack-semantic-change',
      useIdempotency: true,
    );
    return TaskCard.fromJson(json['task'] as Map<String, dynamic>);
  }
}
