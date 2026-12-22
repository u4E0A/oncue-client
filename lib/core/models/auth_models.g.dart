// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    _UserPreferences(
      workPreset: json['work_preset'] as String? ?? 'STANDARD_9_18',
      workStartMin: (json['work_start_min'] as num?)?.toInt() ?? 540,
      workEndMin: (json['work_end_min'] as num?)?.toInt() ?? 1080,
      timezone: json['timezone'] as String? ?? 'Asia/Shanghai',
      quietStartMin: (json['quiet_start_min'] as num?)?.toInt(),
      quietEndMin: (json['quiet_end_min'] as num?)?.toInt(),
      cooldownMinutes: (json['cooldown_minutes'] as num?)?.toInt() ?? 240,
      dueSoonMinutes: (json['due_soon_minutes'] as num?)?.toInt() ?? 120,
      locale: json['locale'] as String?,
    );

Map<String, dynamic> _$UserPreferencesToJson(_UserPreferences instance) =>
    <String, dynamic>{
      'work_preset': instance.workPreset,
      'work_start_min': instance.workStartMin,
      'work_end_min': instance.workEndMin,
      'timezone': instance.timezone,
      'quiet_start_min': instance.quietStartMin,
      'quiet_end_min': instance.quietEndMin,
      'cooldown_minutes': instance.cooldownMinutes,
      'due_soon_minutes': instance.dueSoonMinutes,
      'locale': instance.locale,
    };

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  userId: json['user_id'] as String,
  username: json['username'] as String,
  email: json['email'] as String?,
  displayName: json['display_name'] as String,
  isInstanceAdmin: json['is_instance_admin'] as bool? ?? false,
  planTier: json['plan_tier'] as String? ?? 'free',
  emailVerified: json['email_verified'] as bool? ?? false,
  emailVerifiedAt: json['email_verified_at'] == null
      ? null
      : DateTime.parse(json['email_verified_at'] as String),
  personalScopeId: json['personal_scope_id'] as String,
  preferences: UserPreferences.fromJson(
    json['preferences'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'user_id': instance.userId,
  'username': instance.username,
  'email': instance.email,
  'display_name': instance.displayName,
  'is_instance_admin': instance.isInstanceAdmin,
  'plan_tier': instance.planTier,
  'email_verified': instance.emailVerified,
  'email_verified_at': instance.emailVerifiedAt?.toIso8601String(),
  'personal_scope_id': instance.personalScopeId,
  'preferences': instance.preferences.toJson(),
};

_AuthMeResponse _$AuthMeResponseFromJson(Map<String, dynamic> json) =>
    _AuthMeResponse(
      principalType: json['principal_type'] as String,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AuthMeResponseToJson(_AuthMeResponse instance) =>
    <String, dynamic>{
      'principal_type': instance.principalType,
      'user': instance.user.toJson(),
    };

_InviteClaimInfo _$InviteClaimInfoFromJson(Map<String, dynamic> json) =>
    _InviteClaimInfo(
      scopeId: json['scope_id'] as String,
      reclaimedTasks: (json['reclaimed_tasks'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$InviteClaimInfoToJson(_InviteClaimInfo instance) =>
    <String, dynamic>{
      'scope_id': instance.scopeId,
      'reclaimed_tasks': instance.reclaimedTasks,
    };

_InvitePreview _$InvitePreviewFromJson(Map<String, dynamic> json) =>
    _InvitePreview(
      scopeId: json['scope_id'] as String,
      scopeName: json['scope_name'] as String,
      inviterName: json['inviter_name'] as String,
      shadowUserId: json['shadow_user_id'] as String?,
      shadowDisplayName: json['shadow_display_name'] as String?,
      shadowTaskCount: (json['shadow_task_count'] as num?)?.toInt() ?? 0,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$InvitePreviewToJson(_InvitePreview instance) =>
    <String, dynamic>{
      'scope_id': instance.scopeId,
      'scope_name': instance.scopeName,
      'inviter_name': instance.inviterName,
      'shadow_user_id': instance.shadowUserId,
      'shadow_display_name': instance.shadowDisplayName,
      'shadow_task_count': instance.shadowTaskCount,
      'expires_at': instance.expiresAt.toIso8601String(),
    };

_LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    _LoginResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      sessionToken: json['session_token'] as String,
      inviteClaimed: json['invite_claimed'] == null
          ? null
          : InviteClaimInfo.fromJson(
              json['invite_claimed'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$LoginResponseToJson(_LoginResponse instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'session_token': instance.sessionToken,
      'invite_claimed': instance.inviteClaimed?.toJson(),
    };

_RegisterResponse _$RegisterResponseFromJson(Map<String, dynamic> json) =>
    _RegisterResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      sessionToken: json['session_token'] as String?,
      inviteClaimed: json['invite_claimed'] == null
          ? null
          : InviteClaimInfo.fromJson(
              json['invite_claimed'] as Map<String, dynamic>,
            ),
      verificationRequired: json['verification_required'] as bool? ?? false,
      verificationDelivery: json['verification_delivery'] as String? ?? 'none',
      message: json['message'] as String?,
    );

Map<String, dynamic> _$RegisterResponseToJson(_RegisterResponse instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'session_token': instance.sessionToken,
      'invite_claimed': instance.inviteClaimed?.toJson(),
      'verification_required': instance.verificationRequired,
      'verification_delivery': instance.verificationDelivery,
      'message': instance.message,
    };

_VerifyEmailResponse _$VerifyEmailResponseFromJson(Map<String, dynamic> json) =>
    _VerifyEmailResponse(
      verified: json['verified'] as bool,
      username: json['username'] as String,
      email: json['email'] as String?,
      emailVerifiedAt: json['email_verified_at'] == null
          ? null
          : DateTime.parse(json['email_verified_at'] as String),
    );

Map<String, dynamic> _$VerifyEmailResponseToJson(
  _VerifyEmailResponse instance,
) => <String, dynamic>{
  'verified': instance.verified,
  'username': instance.username,
  'email': instance.email,
  'email_verified_at': instance.emailVerifiedAt?.toIso8601String(),
};

_ResendVerificationResponse _$ResendVerificationResponseFromJson(
  Map<String, dynamic> json,
) => _ResendVerificationResponse(
  delivery: json['delivery'] as String,
  sent: json['sent'] as bool,
  message: json['message'] as String,
);

Map<String, dynamic> _$ResendVerificationResponseToJson(
  _ResendVerificationResponse instance,
) => <String, dynamic>{
  'delivery': instance.delivery,
  'sent': instance.sent,
  'message': instance.message,
};

_AuthSessionInfo _$AuthSessionInfoFromJson(Map<String, dynamic> json) =>
    _AuthSessionInfo(
      sessionId: json['session_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      isCurrent: json['is_current'] as bool? ?? false,
    );

Map<String, dynamic> _$AuthSessionInfoToJson(_AuthSessionInfo instance) =>
    <String, dynamic>{
      'session_id': instance.sessionId,
      'created_at': instance.createdAt.toIso8601String(),
      'expires_at': instance.expiresAt.toIso8601String(),
      'is_current': instance.isCurrent,
    };

_ForgotPasswordResponse _$ForgotPasswordResponseFromJson(
  Map<String, dynamic> json,
) => _ForgotPasswordResponse(
  sent: json['sent'] as bool,
  message: json['message'] as String,
);

Map<String, dynamic> _$ForgotPasswordResponseToJson(
  _ForgotPasswordResponse instance,
) => <String, dynamic>{'sent': instance.sent, 'message': instance.message};

_ResetPasswordResponse _$ResetPasswordResponseFromJson(
  Map<String, dynamic> json,
) => _ResetPasswordResponse(
  reset: json['reset'] as bool,
  username: json['username'] as String,
);

Map<String, dynamic> _$ResetPasswordResponseToJson(
  _ResetPasswordResponse instance,
) => <String, dynamic>{'reset': instance.reset, 'username': instance.username};
