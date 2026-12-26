part of '../oncue_api_client.dart';

mixin _AuthApiMixin on _OnCueApiBase {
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
  }) async {
    final json = await _http.postJson(
      '/api/v1/auth/login',
      data: <String, dynamic>{
        'username_or_email': usernameOrEmail,
        'password': password,
      },
    );
    return LoginResponse.fromJson(json);
  }

  Future<MyInvitesResponse> getMyInvites() async {
    final json = await _http.getJson('/api/v1/me/invites');
    return MyInvitesResponse.fromJson(json);
  }

  Future<InviteClaimInfo> acceptTargetedInvite(String inviteId) async {
    final json = await _http.postJson(
      '/api/v1/me/invites/${Uri.encodeComponent(inviteId)}/accept',
      useIdempotency: true,
    );
    return InviteClaimInfo.fromJson(json);
  }

  Future<void> declineTargetedInvite(String inviteId) async {
    await _http.postJson(
      '/api/v1/me/invites/${Uri.encodeComponent(inviteId)}/decline',
      useIdempotency: true,
    );
  }

  Future<OrganizationMember> acceptOrgInvite(String inviteId) async {
    final json = await _http.postJson(
      '/api/v1/me/org-invites/${Uri.encodeComponent(inviteId)}/accept',
      useIdempotency: true,
    );
    return OrganizationMember.fromJson(json['member'] as Map<String, dynamic>);
  }

  Future<void> declineOrgInvite(String inviteId) async {
    await _http.postJson(
      '/api/v1/me/org-invites/${Uri.encodeComponent(inviteId)}/decline',
      useIdempotency: true,
    );
  }

  Future<Map<String, dynamic>> getMyUsage() async {
    return _http.getJson('/api/v1/me/usage');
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
      data: <String, dynamic>{'token': token, 'new_password': newPassword},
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
    return _decodeItems(json, DirectoryUser.fromJson);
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
    return _decodeItems(json, AuthSessionInfo.fromJson);
  }

  Future<void> revokeSession(String sessionId) async {
    await _http.deleteJson(
      '/api/v1/auth/sessions/${Uri.encodeComponent(sessionId)}',
    );
  }
}
