import 'package:freezed_annotation/freezed_annotation.dart';

part 'capabilities_models.freezed.dart';
part 'capabilities_models.g.dart';

@freezed
abstract class AIQuotaInfo with _$AIQuotaInfo {
  const factory AIQuotaInfo({
    @JsonKey(name: 'owner_type') @Default('user') String ownerType,
    @JsonKey(name: 'owner_id') @Default('') String ownerId,
    @JsonKey(name: 'plan_id') String? planId,
    @JsonKey(name: 'plan_name') String? planName,
    @JsonKey(name: 'daily_limit') int? dailyLimit,
    @JsonKey(name: 'used_today') @Default(0) int usedToday,
    @JsonKey(name: 'remaining_today') int? remainingToday,
    @JsonKey(name: 'unlimited_reason') String? unlimitedReason,
  }) = _AIQuotaInfo;

  factory AIQuotaInfo.fromJson(Map<String, dynamic> json) =>
      _$AIQuotaInfoFromJson(json);
}

@freezed
abstract class CommercialExtensionSummary with _$CommercialExtensionSummary {
  const factory CommercialExtensionSummary({
    @JsonKey(name: 'extension_id') required String extensionId,
    @JsonKey(name: 'display_name') required String displayName,
    required String version,
    @JsonKey(name: 'spi_version') int? spiVersion,
  }) = _CommercialExtensionSummary;

  factory CommercialExtensionSummary.fromJson(Map<String, dynamic> json) =>
      _$CommercialExtensionSummaryFromJson(json);
}

@freezed
abstract class CommercialInfo with _$CommercialInfo {
  const factory CommercialInfo({
    @Default('community') String edition,
    @JsonKey(name: 'billing_enabled') @Default(false) bool billingEnabled,
    @JsonKey(name: 'subscription_management')
    @Default(false)
    bool subscriptionManagement,
    @JsonKey(name: 'checkout_enabled') @Default(false) bool checkoutEnabled,
    @JsonKey(name: 'quota_enforcement_enabled')
    @Default(false)
    bool quotaEnforcementEnabled,
    @Default(<CommercialExtensionSummary>[])
    List<CommercialExtensionSummary> extensions,
  }) = _CommercialInfo;

  factory CommercialInfo.fromJson(Map<String, dynamic> json) =>
      _$CommercialInfoFromJson(json);
}

@freezed
abstract class SiteConfig with _$SiteConfig {
  const factory SiteConfig({
    @JsonKey(name: 'site_name') @Default('OnCue') String siteName,
    @JsonKey(name: 'site_subtitle') @Default('') String siteSubtitle,
    @JsonKey(name: 'public_base_url') @Default('') String publicBaseUrl,
    @JsonKey(name: 'announcement_banner')
    @Default('')
    String announcementBanner,
    @JsonKey(name: 'footer_text') @Default('') String footerText,
    @JsonKey(name: 'icp_number') @Default('') String icpNumber,
    @JsonKey(name: 'icp_url') @Default('') String icpUrl,
    @JsonKey(name: 'default_timezone')
    @Default('Asia/Shanghai')
    String defaultTimezone,
    @JsonKey(name: 'default_locale') @Default('en') String defaultLocale,
  }) = _SiteConfig;

  factory SiteConfig.fromJson(Map<String, dynamic> json) =>
      _$SiteConfigFromJson(json);
}

@freezed
abstract class I18nCapabilities with _$I18nCapabilities {
  const factory I18nCapabilities({
    @JsonKey(name: 'default_locale') @Default('en') String defaultLocale,
    @JsonKey(name: 'supported_locales')
    @Default(<String>['en', 'zh-CN'])
    List<String> supportedLocales,
  }) = _I18nCapabilities;

  factory I18nCapabilities.fromJson(Map<String, dynamic> json) =>
      _$I18nCapabilitiesFromJson(json);
}

@freezed
abstract class InstanceLimits with _$InstanceLimits {
  const factory InstanceLimits({
    @JsonKey(name: 'max_ingest_chars') @Default(30000) int maxIngestChars,
    @JsonKey(name: 'max_plan_chars') @Default(4000) int maxPlanChars,
    @JsonKey(name: 'ingest_chunk_size') @Default(1600) int ingestChunkSize,
    @JsonKey(name: 'max_ingest_chunks') @Default(10) int maxIngestChunks,
    @JsonKey(name: 'max_parser_upload_bytes')
    @Default(2097152)
    int maxParserUploadBytes,
    @JsonKey(name: 'max_json_body_bytes')
    @Default(1048576)
    int maxJsonBodyBytes,
    @JsonKey(name: 'batch_threshold_chars')
    @Default(2000)
    int batchThresholdChars,
    @JsonKey(name: 'max_task_title_chars') @Default(15) int maxTaskTitleChars,
    @JsonKey(name: 'max_task_title_visual_units')
    @Default(30)
    int maxTaskTitleVisualUnits,
    @JsonKey(name: 'max_checklist_items') @Default(3) int maxChecklistItems,
    @JsonKey(name: 'max_checklist_item_chars')
    @Default(25)
    int maxChecklistItemChars,
    @JsonKey(name: 'max_checklist_item_visual_units')
    @Default(50)
    int maxChecklistItemVisualUnits,
    @JsonKey(name: 'max_missing_slots') @Default(2) int maxMissingSlots,
    @JsonKey(name: 'max_extensions_bytes')
    @Default(16384)
    int maxExtensionsBytes,
  }) = _InstanceLimits;

  factory InstanceLimits.fromJson(Map<String, dynamic> json) =>
      _$InstanceLimitsFromJson(json);
}

/// Decodes `/api/v1/capabilities` `plugins` safely from either the backend's
/// category->names map or legacy flat list format.
Map<String, List<String>> _pluginsFromJson(Object? raw) {
  if (raw is Map) {
    final result = <String, List<String>>{};
    raw.forEach((key, value) {
      if (value is List) {
        result[key.toString()] = value.map((e) => e.toString()).toList();
      }
    });
    return result;
  }
  if (raw is List) {
    return <String, List<String>>{
      'default': raw.map((e) => e.toString()).toList(),
    };
  }
  return const <String, List<String>>{};
}

@freezed
abstract class Capabilities with _$Capabilities {
  const factory Capabilities({
    @JsonKey(name: 'api_version') @Default('v1') String apiVersion,
    @JsonKey(name: 'server_version') @Default('') String serverVersion,
    @Default(true) bool initialized,
    @JsonKey(name: 'registration_open') @Default(true) bool registrationOpen,
    @JsonKey(name: 'registration_mode')
    @Default('open')
    String registrationMode,
    @JsonKey(name: 'email_verification_required')
    @Default(false)
    bool emailVerificationRequired,
    @JsonKey(name: 'smtp_configured') @Default(false) bool smtpConfigured,
    @JsonKey(name: 'admin_enabled') @Default(false) bool adminEnabled,
    @JsonKey(name: 'allow_user_byok') @Default(false) bool allowUserByok,
    @JsonKey(name: 'quota_enforcement_enabled')
    @Default(false)
    bool quotaEnforcementEnabled,
    @JsonKey(name: 'coordination_mode') @Default('memory') String coordinationMode,
    SiteConfig? site,
    I18nCapabilities? i18n,
    @JsonKey(name: 'storage_backend') @Default('sqlite') String storageBackend,
    @JsonKey(name: 'blob_backend') @Default('local') String blobBackend,
    @JsonKey(name: 'max_attachment_bytes')
    @Default(20971520)
    int maxAttachmentBytes,
    @JsonKey(name: 'max_attachments_per_task')
    @Default(20)
    int maxAttachmentsPerTask,
    @JsonKey(name: 'llm_configured') @Default(false) bool llmConfigured,
    @JsonKey(name: 'llm_source') @Default('none') String llmSource,
    @JsonKey(name: 'ai_quota') AIQuotaInfo? aiQuota,
    @JsonKey(name: 'llm_roles')
    @Default(<String, bool>{})
    Map<String, bool> llmRoles,
    @Default(<String, bool>{}) Map<String, bool> features,
    @JsonKey(fromJson: _pluginsFromJson)
    @Default(<String, List<String>>{})
    Map<String, List<String>> plugins,
    CommercialInfo? commercial,
    InstanceLimits? limits,
  }) = _Capabilities;

  factory Capabilities.fromJson(Map<String, dynamic> json) =>
      _$CapabilitiesFromJson(json);
}
