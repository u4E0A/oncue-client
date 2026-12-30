part of '../oncue_api_client.dart';

mixin _TasksApiMixin on _OnCueApiBase {
  Future<MyScheduleResponse> mySchedule({bool includeDone = true}) async {
    final json = await _http.getJson(
      '/api/v1/me/schedule',
      queryParameters: <String, dynamic>{'include_done': includeDone},
    );
    return MyScheduleResponse.fromJson(json);
  }

  Future<MyInboxResponse> myInbox() async {
    final json = await _http.getJson('/api/v1/me/inbox');
    return MyInboxResponse.fromJson(json);
  }

  Future<GlobalSearchResponse> globalSearch(
    String query, {
    bool includeArchive = false,
    int limit = 20,
  }) async {
    final json = await _http.getJson(
      '/api/v1/me/search',
      queryParameters: <String, dynamic>{
        'q': query,
        if (includeArchive) 'include_archive': true,
        'limit': limit,
      },
    );
    return GlobalSearchResponse.fromJson(json);
  }

  Future<TaskCard> getTask(String taskId) async {
    final json = await _http.getJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}',
    );
    return TaskCard.fromJson(json['task'] as Map<String, dynamic>);
  }

  Future<TaskCard> createTask(
    String scopeId,
    Map<String, dynamic> payload,
  ) async {
    final json = await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/tasks',
      data: payload,
      useIdempotency: true,
    );
    return TaskCard.fromJson(json['task'] as Map<String, dynamic>);
  }

  Future<TaskCard> patchTask(
    String taskId,
    Map<String, dynamic> payload, {
    int? expectedVersion,
  }) async {
    final json = await _http.patchJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}',
      data: payload,
      expectedVersion: expectedVersion,
      useIdempotency: true,
    );
    return TaskCard.fromJson(json['task'] as Map<String, dynamic>);
  }

  Future<TaskActionResponse> taskAction(
    String taskId,
    TaskAction action, {
    Map<String, dynamic> payload = const <String, dynamic>{},
    int? expectedVersion,
  }) async {
    final json = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/actions',
      data: <String, dynamic>{'action': action.apiValue, 'payload': payload},
      expectedVersion: expectedVersion,
      useIdempotency: true,
    );
    return TaskActionResponse.fromJson(json);
  }

  Future<RippleImpact> ripplePreview(
    String taskId, {
    required DateTime proposedDueAt,
    int? proposedDurationMinutes,
  }) async {
    final json = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/ripple-preview',
      data: <String, dynamic>{
        'proposed_due_at': proposedDueAt.toUtc().toIso8601String(),
        'proposed_duration_minutes': ?proposedDurationMinutes,
      },
    );
    return RippleImpact.fromJson(json);
  }

  Future<List<TaskAuditItem>> taskHistory(String taskId) async {
    final json = await _http.getJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/history',
    );
    return _decodeItems(json, TaskAuditItem.fromJson);
  }

  Future<
    ({
      List<NegotiationSuggestionItem> negotiationPresets,
      List<String> declineReasons,
    })
  >
  getTaskNegotiationSuggestions(String taskId) async {
    final json = await _http.getJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations/suggestions',
    );
    final rawReasons = json['decline_reasons'] as List<dynamic>? ?? const [];
    return (
      negotiationPresets: _decodeItems(
        json,
        NegotiationSuggestionItem.fromJson,
        key: 'negotiation_presets',
      ),
      declineReasons: rawReasons.map((e) => e.toString()).toList(),
    );
  }

  Future<TaskNegotiationItem> submitTaskNegotiation(
    String taskId, {
    required String rawMessage,
    TaskNegotiationStance? stance,
    String? summaryForRecipient,
    Map<String, dynamic> proposedChanges = const <String, dynamic>{},
    String parseSource = 'manual',
  }) async {
    final json = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations',
      data: <String, dynamic>{
        'raw_message': rawMessage,
        if (stance != null) 'stance': stance.apiValue,
        if (summaryForRecipient != null &&
            summaryForRecipient.trim().isNotEmpty)
          'summary_for_recipient': summaryForRecipient.trim(),
        'proposed_changes': proposedChanges,
        'parse_source': parseSource,
      },
      useIdempotency: true,
    );
    return TaskNegotiationItem.fromJson(
      json['negotiation'] as Map<String, dynamic>,
    );
  }

  Future<List<TaskNegotiationItem>> listTaskNegotiations(String taskId) async {
    final json = await _http.getJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations',
    );
    return _decodeItems(json, TaskNegotiationItem.fromJson);
  }

  Future<({TaskNegotiationItem negotiation, TaskCard task})>
  resolveTaskNegotiation(
    String taskId,
    String negotiationId, {
    required TaskNegotiationLeaderDecision decision,
    String? reply,
    String? assigneeId,
    DateTime? dueAt,
    bool clearDueAt = false,
    int? durationMinutes,
    TimeMode? timeMode,
    DateTime? flexWindowEnd,
    bool clearFlexWindowEnd = false,
    String? deliverable,
    List<String>? checklist,
  }) async {
    final json = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations/${Uri.encodeComponent(negotiationId)}/resolve',
      data: <String, dynamic>{
        'decision': decision.apiValue,
        if (reply != null && reply.trim().isNotEmpty) 'reply': reply.trim(),
        if (assigneeId != null && assigneeId.isNotEmpty)
          'assignee_id': assigneeId,
        if (dueAt != null) 'due_at': dueAt.toUtc().toIso8601String(),
        if (clearDueAt) 'clear_due_at': true,
        'duration_minutes': ?durationMinutes,
        if (timeMode != null) 'time_mode': timeMode.name.toUpperCase(),
        if (flexWindowEnd != null)
          'flex_window_end': flexWindowEnd.toUtc().toIso8601String(),
        if (clearFlexWindowEnd) 'clear_flex_window_end': true,
        if (deliverable != null) 'deliverable': deliverable.trim(),
        'checklist': ?checklist,
      },
      useIdempotency: true,
    );
    return (
      negotiation: TaskNegotiationItem.fromJson(
        json['negotiation'] as Map<String, dynamic>,
      ),
      task: TaskCard.fromJson(json['task'] as Map<String, dynamic>),
    );
  }

  Future<List<TaskAttachmentItem>> listTaskAttachments(String taskId) async {
    final json = await _http.getJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/attachments',
    );
    return _decodeItems(json, TaskAttachmentItem.fromJson);
  }

  Future<TaskAttachmentItem> uploadTaskAttachment(
    String taskId, {
    required String filename,
    required Uint8List bytes,
  }) async {
    final fd = FormData.fromMap(<String, dynamic>{
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final json = await _http.postMultipart(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/attachments',
      formData: fd,
      useIdempotency: true,
    );
    return TaskAttachmentItem.fromJson(
      json['attachment'] as Map<String, dynamic>,
    );
  }

  Future<TaskAttachmentItem> transferTaskAttachment(
    String attachmentId, {
    required String toOwnerType,
    required String toOwnerId,
    String? reason,
  }) async {
    final json = await _http.postJson(
      '/api/v1/attachments/${Uri.encodeComponent(attachmentId)}/transfer',
      data: <String, dynamic>{
        'to_owner_type': toOwnerType,
        'to_owner_id': toOwnerId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
      useIdempotency: true,
    );
    return TaskAttachmentItem.fromJson(
      json['attachment'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteTaskAttachment(String attachmentId) async {
    await _http.deleteJson(
      '/api/v1/attachments/${Uri.encodeComponent(attachmentId)}',
      useIdempotency: true,
    );
  }

  Future<DownloadedAttachment> downloadTaskAttachment(
    TaskAttachmentItem attachment, {
    bool inline = false,
  }) {
    final url = attachment.downloadUrl.isNotEmpty
        ? attachment.downloadUrl
        : '/api/v1/attachments/${Uri.encodeComponent(attachment.attachmentId)}/download';
    return _http.downloadAttachmentBytes(url, inline: inline);
  }

  Future<RebalanceItem> initiateRebalance({
    required String targetUserId,
    required String teamBScopeId,
    required String teamBTitle,
    List<String> teamBChecklist = const <String>[],
    required DateTime teamBStartAt,
    int teamBDurationMinutes = 60,
  }) async {
    final json = await _http.postJson(
      '/api/v1/me/rebalance',
      data: <String, dynamic>{
        'target_user_id': targetUserId,
        'team_b_scope_id': teamBScopeId,
        'team_b_title': teamBTitle,
        'team_b_checklist': teamBChecklist,
        'team_b_start_at': teamBStartAt.toUtc().toIso8601String(),
        'team_b_duration_minutes': teamBDurationMinutes,
      },
      useIdempotency: true,
    );
    return RebalanceItem.fromJson(json['rebalance'] as Map<String, dynamic>);
  }

  Future<RebalanceItem> rebalanceDecide(
    String rebalanceId, {
    required String decision,
    String? handoffToUserId,
    String? reason,
  }) async {
    final json = await _http.postJson(
      '/api/v1/rebalance/${Uri.encodeComponent(rebalanceId)}/decide',
      data: <String, dynamic>{
        'decision': decision,
        'handoff_to_user_id': ?handoffToUserId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
      useIdempotency: true,
    );
    return RebalanceItem.fromJson(json['rebalance'] as Map<String, dynamic>);
  }

  Future<RebalanceItem> rebalanceTeamARespond(
    String rebalanceId, {
    required String decision,
  }) async {
    final json = await _http.postJson(
      '/api/v1/rebalance/${Uri.encodeComponent(rebalanceId)}/team-a-respond',
      data: <String, dynamic>{'decision': decision},
      useIdempotency: true,
    );
    return RebalanceItem.fromJson(json['rebalance'] as Map<String, dynamic>);
  }

  Future<RebalanceItem> rebalanceWithdraw(String rebalanceId) async {
    final json = await _http.postJson(
      '/api/v1/rebalance/${Uri.encodeComponent(rebalanceId)}/withdraw',
      useIdempotency: true,
    );
    return RebalanceItem.fromJson(json['rebalance'] as Map<String, dynamic>);
  }
}
