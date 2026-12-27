import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

@freezed
abstract class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    @JsonKey(name: 'work_preset') @Default('STANDARD_9_18') String workPreset,
    @JsonKey(name: 'work_start_min') @Default(540) int workStartMin,
    @JsonKey(name: 'work_end_min') @Default(1080) int workEndMin,
    @Default('Asia/Shanghai') String timezone,
    @JsonKey(name: 'quiet_start_min') int? quietStartMin,
    @JsonKey(name: 'quiet_end_min') int? quietEndMin,
    @JsonKey(name: 'cooldown_minutes') @Default(240) int cooldownMinutes,
    @JsonKey(name: 'due_soon_minutes') @Default(120) int dueSoonMinutes,
    String? locale,
    @JsonKey(name: 'search_visibility')
    @Default('exact_username')
    String searchVisibility,
    @JsonKey(name: 'direct_add_policy')
    @Default('confirm_always')
    String directAddPolicy,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}

@freezed
abstract class User with _$User {
  const factory User({
    @JsonKey(name: 'user_id') required String userId,
    required String username,
    String? email,
    @JsonKey(name: 'display_name') required String displayName,
    @JsonKey(name: 'is_instance_admin') @Default(false) bool isInstanceAdmin,
    @JsonKey(name: 'email_verified') @Default(false) bool emailVerified,
    @JsonKey(name: 'email_verified_at') DateTime? emailVerifiedAt,
    @JsonKey(name: 'personal_scope_id') required String personalScopeId,
    required UserPreferences preferences,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@freezed
abstract class AuthMeResponse with _$AuthMeResponse {
  const factory AuthMeResponse({
    @JsonKey(name: 'principal_type') required String principalType,
    required User user,
  }) = _AuthMeResponse;

  factory AuthMeResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthMeResponseFromJson(json);
}

@freezed
abstract class InviteClaimInfo with _$InviteClaimInfo {
  const factory InviteClaimInfo({
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'reclaimed_tasks') @Default(0) int reclaimedTasks,
  }) = _InviteClaimInfo;

  factory InviteClaimInfo.fromJson(Map<String, dynamic> json) =>
      _$InviteClaimInfoFromJson(json);
}

@freezed
abstract class InvitePreview with _$InvitePreview {
  const factory InvitePreview({
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'scope_name') required String scopeName,
    @JsonKey(name: 'inviter_name') required String inviterName,
    @JsonKey(name: 'shadow_user_id') String? shadowUserId,
    @JsonKey(name: 'shadow_display_name') String? shadowDisplayName,
    @JsonKey(name: 'shadow_task_count') @Default(0) int shadowTaskCount,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _InvitePreview;

  factory InvitePreview.fromJson(Map<String, dynamic> json) =>
      _$InvitePreviewFromJson(json);
}

@freezed
abstract class LoginResponse with _$LoginResponse {
  const factory LoginResponse({
    required User user,
    @JsonKey(name: 'session_token') required String sessionToken,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}

@freezed
abstract class RegisterResponse with _$RegisterResponse {
  const factory RegisterResponse({
    required User user,
    @JsonKey(name: 'session_token') String? sessionToken,
    @JsonKey(name: 'invite_bound') @Default(false) bool inviteBound,
    @JsonKey(name: 'verification_required')
    @Default(false)
    bool verificationRequired,
    @JsonKey(name: 'verification_delivery')
    @Default('none')
    String verificationDelivery,
    String? message,
  }) = _RegisterResponse;

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterResponseFromJson(json);
}

@freezed
abstract class VerifyEmailResponse with _$VerifyEmailResponse {
  const factory VerifyEmailResponse({
    required bool verified,
    required String username,
    String? email,
    @JsonKey(name: 'email_verified_at') DateTime? emailVerifiedAt,
  }) = _VerifyEmailResponse;

  factory VerifyEmailResponse.fromJson(Map<String, dynamic> json) =>
      _$VerifyEmailResponseFromJson(json);
}

@freezed
abstract class ResendVerificationResponse with _$ResendVerificationResponse {
  const factory ResendVerificationResponse({
    required String delivery,
    required bool sent,
    required String message,
  }) = _ResendVerificationResponse;

  factory ResendVerificationResponse.fromJson(Map<String, dynamic> json) =>
      _$ResendVerificationResponseFromJson(json);
}

@freezed
abstract class AuthSessionInfo with _$AuthSessionInfo {
  const factory AuthSessionInfo({
    @JsonKey(name: 'session_id') required String sessionId,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
    @JsonKey(name: 'is_current') @Default(false) bool isCurrent,
  }) = _AuthSessionInfo;

  factory AuthSessionInfo.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionInfoFromJson(json);
}

@freezed
abstract class ForgotPasswordResponse with _$ForgotPasswordResponse {
  const factory ForgotPasswordResponse({
    required bool sent,
    required String message,
  }) = _ForgotPasswordResponse;

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) =>
      _$ForgotPasswordResponseFromJson(json);
}

@freezed
abstract class ResetPasswordResponse with _$ResetPasswordResponse {
  const factory ResetPasswordResponse({
    required bool reset,
    required String username,
  }) = _ResetPasswordResponse;

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) =>
      _$ResetPasswordResponseFromJson(json);
}
