import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../config/scope_path.dart';
import '../models/models.dart';
import 'oncue_http_client.dart';

/// Typed REST client covering OnCue OpenAPI v1 endpoints (`oncue-core >= 0.1.0`).
class OnCueApiClient {
  const OnCueApiClient(this._http);

  final OnCueHttpClient _http;

  String get baseUrl => _http.baseUrl;

  Future<Capabilities> capabilities() async {
    final json = await _http.getJson('/api/v1/capabilities');
    return Capabilities.fromJson(json);
  }

  Future<AuthMeResponse> me() async {
    final json = await _http.getJson('/api/v1/auth/me');
    return AuthMeResponse.fromJson(json);
  }

  Future<LoginResponse> login({
    required String usernameOrEmail,
    required String password,
    String? inviteCode,
  }) async {
    final json = await _http.postJson(
      '/api/v1/auth/login',
      data: <String, dynamic>{
        'username_or_email': usernameOrEmail,
        'password': password,
        if (inviteCode != null && inviteCode.trim().isNotEmpty)
          'invite_code': inviteCode.trim(),
      },
    );
    return LoginResponse.fromJson(json);
  }

  Future<RegisterResponse> register({
    String? username,
    required String displayName,
    required String password,
    String? confirmPassword,
    String? email,
    String? timezone,
    String? inviteCode,
  }) async {
    final json = await _http.postJson(
      '/api/v1/auth/register',
      data: <String, dynamic>{
        if (username != null && username.trim().isNotEmpty)
          'username': username.trim(),
        'display_name': displayName.trim(),
        'password': password,
        'confirm_password': ?confirmPassword,
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (timezone != null && timezone.trim().isNotEmpty)
          'timezone': timezone.trim(),
        if (inviteCode != null && inviteCode.trim().isNotEmpty)
          'invite_code': inviteCode.trim(),
      },
    );
    return RegisterResponse.fromJson(json);
  }

  Future<VerifyEmailResponse> verifyEmail(String token) async {
    final json = await _http.postJson(
      '/api/v1/auth/verify-email',
      data: <String, dynamic>{'token': token},
    );
    return VerifyEmailResponse.fromJson(json);
  }

  Future<ResendVerificationResponse> resendVerification(
    String usernameOrEmail,
  ) async {
    final json = await _http.postJson(
      '/api/v1/auth/resend-verification',
      data: <String, dynamic>{'username_or_email': usernameOrEmail},
    );
    return ResendVerificationResponse.fromJson(json);
  }

  Future<ForgotPasswordResponse> forgotPassword(String usernameOrEmail) async {
    final json = await _http.postJson(
      '/api/v1/auth/forgot-password',
      data: <String, dynamic>{'username_or_email': usernameOrEmail},
    );
    return ForgotPasswordResponse.fromJson(json);
  }

  Future<ResetPasswordResponse> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final json = await _http.postJson(
      '/api/v1/auth/reset-password',
      data: <String, dynamic>{
        'token': token,
        'new_password': newPassword,
      },
    );
    return ResetPasswordResponse.fromJson(json);
  }

  Future<int> changePassword({
    required String currentPassword,
    required String newPassword,
    bool revokeOtherSessions = true,
  }) async {
    final json = await _http.postJson(
      '/api/v1/auth/change-password',
      data: <String, dynamic>{
        'current_password': currentPassword,
        'new_password': newPassword,
        'revoke_other_sessions': revokeOtherSessions,
      },
    );
    return (json['revoked_other_sessions'] as num?)?.toInt() ?? 0;
  }

  Future<List<DirectoryUser>> searchUsers(
    String query, {
    String? scopeId,
    int limit = 10,
  }) async {
    final json = await _http.getJson(
      '/api/v1/users/search',
      queryParameters: <String, dynamic>{
        'q': query,
        if (scopeId != null && scopeId.isNotEmpty) 'scope_id': scopeId,
        'limit': limit,
      },
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(DirectoryUser.fromJson)
        .toList();
  }

  Future<void> logout() async {
    await _http.postJson('/api/v1/auth/logout');
  }

  Future<int> logoutAll({bool keepCurrent = true}) async {
    final json = await _http.postJson(
      '/api/v1/auth/logout-all',
      data: <String, dynamic>{'keep_current': keepCurrent},
    );
    return (json['revoked_sessions'] as num?)?.toInt() ?? 0;
  }

  Future<User> updateProfile({
    String? username,
    String? displayName,
    String? email,
    bool clearEmail = false,
  }) async {
    final json = await _http.patchJson(
      '/api/v1/auth/profile',
      data: <String, dynamic>{
        'username': ?username,
        'display_name': ?displayName,
        'email': ?email,
        if (clearEmail) 'clear_email': true,
      },
    );
    return User.fromJson(json['user'] as Map<String, dynamic>);
  }

  Future<User> patchPreferences(Map<String, dynamic> payload) async {
    final json = await _http.patchJson('/api/v1/me/preferences', data: payload);
    return User.fromJson(json['user'] as Map<String, dynamic>);
  }

  Future<List<AuthSessionInfo>> listSessions() async {
    final json = await _http.getJson('/api/v1/auth/sessions');
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(AuthSessionInfo.fromJson)
        .toList();
  }

  Future<void> revokeSession(String sessionId) async {
    await _http.deleteJson(
      '/api/v1/auth/sessions/${Uri.encodeComponent(sessionId)}',
    );
  }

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

  // ---- Scopes & Members ----

  Future<List<Scope>> listScopes() async {
    final json = await _http.getJson('/api/v1/scopes');
    final items = json['items'] as List<dynamic>? ?? const [];
    return items.whereType<Map<String, dynamic>>().map(Scope.fromJson).toList();
  }

  Future<Scope> createScope({
    required String name,
    String? accentColor,
  }) async {
    final json = await _http.postJson(
      '/api/v1/scopes',
      data: <String, dynamic>{
        'name': name,
        'accent_color': ?accentColor,
      },
      useIdempotency: true,
    );
    return Scope.fromJson(json['scope'] as Map<String, dynamic>);
  }

  Future<Scope> updateScope(
    String scopeId, {
    String? name,
    String? accentColor,
    String? defaultWorkPreset,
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

  Future<({ScopeMember member, int reclaimedTasks})> addRegisteredMember(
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
    return (
      member: ScopeMember.fromJson(json['member'] as Map<String, dynamic>),
      reclaimedTasks: (json['reclaimed_tasks'] as num?)?.toInt() ?? 0,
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
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(ScopeMember.fromJson)
        .toList();
  }

  Future<List<TaskCard>> scopeSchedule(
    String scopeId, {
    bool includeDone = true,
  }) async {
    final json = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/schedule',
      queryParameters: <String, dynamic>{'include_done': includeDone},
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(TaskCard.fromJson)
        .toList();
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

  // ---- Schedule, Inbox & Search ----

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

  // ---- Tasks, Actions, Ripple, Negotiations & Attachments ----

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
      data: <String, dynamic>{
        'action': action.apiValue,
        'payload': payload,
      },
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
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(TaskAuditItem.fromJson)
        .toList();
  }

  Future<({
    List<NegotiationSuggestionItem> negotiationPresets,
    List<String> declineReasons,
  })>
  getTaskNegotiationSuggestions(String taskId) async {
    final json = await _http.getJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations/suggestions',
    );
    final rawPresets = json['negotiation_presets'] as List<dynamic>? ?? const [];
    final rawReasons = json['decline_reasons'] as List<dynamic>? ?? const [];
    return (
      negotiationPresets: rawPresets
          .whereType<Map<String, dynamic>>()
          .map(NegotiationSuggestionItem.fromJson)
          .toList(),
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
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(TaskNegotiationItem.fromJson)
        .toList();
  }

  Future<({TaskNegotiationItem negotiation, TaskCard task})>
  resolveTaskNegotiation(
    String taskId,
    String negotiationId, {
    required TaskNegotiationLeaderDecision decision,
    String? reply,
    String? assigneeId,
  }) async {
    final json = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations/${Uri.encodeComponent(negotiationId)}/resolve',
      data: <String, dynamic>{
        'decision': decision.apiValue,
        if (reply != null && reply.trim().isNotEmpty) 'reply': reply.trim(),
        if (assigneeId != null && assigneeId.isNotEmpty)
          'assignee_id': assigneeId,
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
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(TaskAttachmentItem.fromJson)
        .toList();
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

  // ---- Rebalance ----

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

  // ---- Canonical Facts ----

  Future<List<CanonicalFact>> myFacts() async {
    final json = await _http.getJson('/api/v1/me/facts');
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(CanonicalFact.fromJson)
        .toList();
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
    String? value,
    String? definition,
    int? expectedVersion,
  }) async {
    final json = await _http.patchJson(
      '/api/v1/facts/${Uri.encodeComponent(factId)}',
      data: <String, dynamic>{
        'update_mode': updateMode,
        'value': ?value,
        'definition': ?definition,
      },
      expectedVersion: expectedVersion,
      useIdempotency: true,
    );
    return UpdateFactResponse.fromJson(json);
  }

  Future<TaskCard> ackFactSemantic(String taskId, String factId) async {
    final json = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/facts/${Uri.encodeComponent(factId)}/ack-semantic-change',
      useIdempotency: true,
    );
    return TaskCard.fromJson(json['task'] as Map<String, dynamic>);
  }

  // ---- Notification Center ----

  Future<NotificationsResponse> listNotifications({
    NotificationCategory? category,
    bool unreadOnly = false,
    int limit = 50,
    int offset = 0,
  }) async {
    final json = await _http.getJson(
      '/api/v1/me/notifications',
      queryParameters: <String, dynamic>{
        if (category != null) 'category': category.apiValue,
        if (unreadOnly) 'unread_only': true,
        'limit': limit,
        'offset': offset,
      },
    );
    return NotificationsResponse.fromJson(json);
  }

  Future<int> markNotificationRead(String notifId) async {
    final json = await _http.postJson(
      '/api/v1/me/notifications/${Uri.encodeComponent(notifId)}/read',
    );
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<int> markAllNotificationsRead({
    NotificationCategory? category,
  }) async {
    final json = await _http.postJson(
      '/api/v1/me/notifications/read-all',
      data: <String, dynamic>{'category': category?.apiValue},
    );
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  // ---- Commercial Billing Extension API (`/api/v1/billing/*`) ----

  Future<BillingPlansResponse> billingPlans({String? currency}) async {
    final cleanCurrency = currency?.trim();
    final json = await _http.getJson(
      '/api/v1/billing/plans',
      queryParameters: <String, dynamic>{
        if (cleanCurrency != null && cleanCurrency.isNotEmpty)
          'currency': cleanCurrency,
      },
    );
    return BillingPlansResponse.fromJson(json);
  }

  Future<BillingUserSummary> billingMe() async {
    final json = await _http.getJson('/api/v1/billing/me');
    return BillingUserSummary.fromJson(json);
  }

  Future<BillingCheckoutResponse> billingCheckout({
    required String planId,
    required String billingCycle,
    String? paymentChannel,
    String? currency,
    String? successUrl,
    String? cancelUrl,
    String? idempotencyKey,
  }) async {
    final json = await _http.postJson(
      '/api/v1/billing/checkout',
      data: <String, dynamic>{
        'plan_id': planId,
        'billing_cycle': billingCycle,
        if (paymentChannel != null && paymentChannel.trim().isNotEmpty)
          'payment_channel': paymentChannel.trim(),
        if (currency != null && currency.trim().isNotEmpty)
          'currency': currency.trim(),
        if (successUrl != null && successUrl.trim().isNotEmpty)
          'success_url': successUrl.trim(),
        if (cancelUrl != null && cancelUrl.trim().isNotEmpty)
          'cancel_url': cancelUrl.trim(),
      },
      useIdempotency: true,
      idempotencyKey: idempotencyKey,
    );
    return BillingCheckoutResponse.fromJson(json);
  }

  Future<({List<BillingOrderItem> items, int total})> billingOrders({
    int limit = 30,
    int offset = 0,
  }) async {
    final json = await _http.getJson(
      '/api/v1/billing/orders',
      queryParameters: <String, dynamic>{'limit': limit, 'offset': offset},
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(BillingOrderItem.fromJson)
        .toList();
    final total = (json['total'] as num?)?.toInt() ?? items.length;
    return (items: items, total: total);
  }

  Future<BillingOrderItem> billingOrder(String orderId) async {
    final json = await _http.getJson(
      '/api/v1/billing/orders/${Uri.encodeComponent(orderId)}',
    );
    return BillingOrderItem.fromJson(json['order'] as Map<String, dynamic>);
  }
}
