// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capabilities_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AIQuotaInfo _$AIQuotaInfoFromJson(Map<String, dynamic> json) => _AIQuotaInfo(
  ownerType: json['owner_type'] as String? ?? 'user',
  ownerId: json['owner_id'] as String? ?? '',
  planId: json['plan_id'] as String?,
  planName: json['plan_name'] as String?,
  dailyLimit: (json['daily_limit'] as num?)?.toInt(),
  usedToday: (json['used_today'] as num?)?.toInt() ?? 0,
  remainingToday: (json['remaining_today'] as num?)?.toInt(),
  unlimitedReason: json['unlimited_reason'] as String?,
);

Map<String, dynamic> _$AIQuotaInfoToJson(_AIQuotaInfo instance) =>
    <String, dynamic>{
      'owner_type': instance.ownerType,
      'owner_id': instance.ownerId,
      'plan_id': instance.planId,
      'plan_name': instance.planName,
      'daily_limit': instance.dailyLimit,
      'used_today': instance.usedToday,
      'remaining_today': instance.remainingToday,
      'unlimited_reason': instance.unlimitedReason,
    };

_CommercialExtensionSummary _$CommercialExtensionSummaryFromJson(
  Map<String, dynamic> json,
) => _CommercialExtensionSummary(
  extensionId: json['extension_id'] as String,
  displayName: json['display_name'] as String,
  version: json['version'] as String,
  spiVersion: (json['spi_version'] as num?)?.toInt(),
);

Map<String, dynamic> _$CommercialExtensionSummaryToJson(
  _CommercialExtensionSummary instance,
) => <String, dynamic>{
  'extension_id': instance.extensionId,
  'display_name': instance.displayName,
  'version': instance.version,
  'spi_version': instance.spiVersion,
};

_CommercialInfo _$CommercialInfoFromJson(
  Map<String, dynamic> json,
) => _CommercialInfo(
  edition: json['edition'] as String? ?? 'community',
  billingEnabled: json['billing_enabled'] as bool? ?? false,
  subscriptionManagement: json['subscription_management'] as bool? ?? false,
  checkoutEnabled: json['checkout_enabled'] as bool? ?? false,
  quotaEnforcementEnabled: json['quota_enforcement_enabled'] as bool? ?? false,
  extensions:
      (json['extensions'] as List<dynamic>?)
          ?.map(
            (e) =>
                CommercialExtensionSummary.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <CommercialExtensionSummary>[],
);

Map<String, dynamic> _$CommercialInfoToJson(_CommercialInfo instance) =>
    <String, dynamic>{
      'edition': instance.edition,
      'billing_enabled': instance.billingEnabled,
      'subscription_management': instance.subscriptionManagement,
      'checkout_enabled': instance.checkoutEnabled,
      'quota_enforcement_enabled': instance.quotaEnforcementEnabled,
      'extensions': instance.extensions.map((e) => e.toJson()).toList(),
    };

_SiteConfig _$SiteConfigFromJson(Map<String, dynamic> json) => _SiteConfig(
  siteName: json['site_name'] as String? ?? 'OnCue',
  siteSubtitle: json['site_subtitle'] as String? ?? '',
  publicBaseUrl: json['public_base_url'] as String? ?? '',
  announcementBanner: json['announcement_banner'] as String? ?? '',
  footerText: json['footer_text'] as String? ?? '',
  icpNumber: json['icp_number'] as String? ?? '',
  icpUrl: json['icp_url'] as String? ?? '',
  defaultTimezone: json['default_timezone'] as String? ?? 'Asia/Shanghai',
  defaultLocale: json['default_locale'] as String? ?? 'en',
);

Map<String, dynamic> _$SiteConfigToJson(_SiteConfig instance) =>
    <String, dynamic>{
      'site_name': instance.siteName,
      'site_subtitle': instance.siteSubtitle,
      'public_base_url': instance.publicBaseUrl,
      'announcement_banner': instance.announcementBanner,
      'footer_text': instance.footerText,
      'icp_number': instance.icpNumber,
      'icp_url': instance.icpUrl,
      'default_timezone': instance.defaultTimezone,
      'default_locale': instance.defaultLocale,
    };

_I18nCapabilities _$I18nCapabilitiesFromJson(Map<String, dynamic> json) =>
    _I18nCapabilities(
      defaultLocale: json['default_locale'] as String? ?? 'en',
      supportedLocales:
          (json['supported_locales'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>['en', 'zh-CN'],
    );

Map<String, dynamic> _$I18nCapabilitiesToJson(_I18nCapabilities instance) =>
    <String, dynamic>{
      'default_locale': instance.defaultLocale,
      'supported_locales': instance.supportedLocales,
    };

_InstanceLimits _$InstanceLimitsFromJson(
  Map<String, dynamic> json,
) => _InstanceLimits(
  maxIngestChars: (json['max_ingest_chars'] as num?)?.toInt() ?? 30000,
  maxPlanChars: (json['max_plan_chars'] as num?)?.toInt() ?? 4000,
  ingestChunkSize: (json['ingest_chunk_size'] as num?)?.toInt() ?? 1600,
  maxIngestChunks: (json['max_ingest_chunks'] as num?)?.toInt() ?? 10,
  maxParserUploadBytes:
      (json['max_parser_upload_bytes'] as num?)?.toInt() ?? 2097152,
  maxJsonBodyBytes: (json['max_json_body_bytes'] as num?)?.toInt() ?? 1048576,
  batchThresholdChars: (json['batch_threshold_chars'] as num?)?.toInt() ?? 2000,
  maxTaskTitleChars: (json['max_task_title_chars'] as num?)?.toInt() ?? 15,
  maxTaskTitleVisualUnits:
      (json['max_task_title_visual_units'] as num?)?.toInt() ?? 30,
  maxChecklistItems: (json['max_checklist_items'] as num?)?.toInt() ?? 3,
  maxChecklistItemChars:
      (json['max_checklist_item_chars'] as num?)?.toInt() ?? 25,
  maxChecklistItemVisualUnits:
      (json['max_checklist_item_visual_units'] as num?)?.toInt() ?? 50,
  maxMissingSlots: (json['max_missing_slots'] as num?)?.toInt() ?? 2,
  maxExtensionsBytes: (json['max_extensions_bytes'] as num?)?.toInt() ?? 16384,
);

Map<String, dynamic> _$InstanceLimitsToJson(_InstanceLimits instance) =>
    <String, dynamic>{
      'max_ingest_chars': instance.maxIngestChars,
      'max_plan_chars': instance.maxPlanChars,
      'ingest_chunk_size': instance.ingestChunkSize,
      'max_ingest_chunks': instance.maxIngestChunks,
      'max_parser_upload_bytes': instance.maxParserUploadBytes,
      'max_json_body_bytes': instance.maxJsonBodyBytes,
      'batch_threshold_chars': instance.batchThresholdChars,
      'max_task_title_chars': instance.maxTaskTitleChars,
      'max_task_title_visual_units': instance.maxTaskTitleVisualUnits,
      'max_checklist_items': instance.maxChecklistItems,
      'max_checklist_item_chars': instance.maxChecklistItemChars,
      'max_checklist_item_visual_units': instance.maxChecklistItemVisualUnits,
      'max_missing_slots': instance.maxMissingSlots,
      'max_extensions_bytes': instance.maxExtensionsBytes,
    };

_Capabilities _$CapabilitiesFromJson(Map<String, dynamic> json) =>
    _Capabilities(
      apiVersion: json['api_version'] as String? ?? 'v1',
      serverVersion: json['server_version'] as String? ?? '',
      initialized: json['initialized'] as bool? ?? true,
      registrationOpen: json['registration_open'] as bool? ?? true,
      registrationMode: json['registration_mode'] as String? ?? 'open',
      emailVerificationRequired:
          json['email_verification_required'] as bool? ?? false,
      smtpConfigured: json['smtp_configured'] as bool? ?? false,
      adminEnabled: json['admin_enabled'] as bool? ?? false,
      allowUserByok: json['allow_user_byok'] as bool? ?? false,
      quotaEnforcementEnabled:
          json['quota_enforcement_enabled'] as bool? ?? false,
      coordinationMode: json['coordination_mode'] as String? ?? 'memory',
      site: json['site'] == null
          ? null
          : SiteConfig.fromJson(json['site'] as Map<String, dynamic>),
      i18n: json['i18n'] == null
          ? null
          : I18nCapabilities.fromJson(json['i18n'] as Map<String, dynamic>),
      storageBackend: json['storage_backend'] as String? ?? 'sqlite',
      blobBackend: json['blob_backend'] as String? ?? 'local',
      maxAttachmentBytes:
          (json['max_attachment_bytes'] as num?)?.toInt() ?? 20971520,
      maxAttachmentsPerTask:
          (json['max_attachments_per_task'] as num?)?.toInt() ?? 20,
      llmConfigured: json['llm_configured'] as bool? ?? false,
      llmSource: json['llm_source'] as String? ?? 'none',
      aiQuota: json['ai_quota'] == null
          ? null
          : AIQuotaInfo.fromJson(json['ai_quota'] as Map<String, dynamic>),
      llmRoles:
          (json['llm_roles'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const <String, bool>{},
      features:
          (json['features'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const <String, bool>{},
      plugins: json['plugins'] == null
          ? const <String, List<String>>{}
          : _pluginsFromJson(json['plugins']),
      commercial: json['commercial'] == null
          ? null
          : CommercialInfo.fromJson(json['commercial'] as Map<String, dynamic>),
      limits: json['limits'] == null
          ? null
          : InstanceLimits.fromJson(json['limits'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CapabilitiesToJson(_Capabilities instance) =>
    <String, dynamic>{
      'api_version': instance.apiVersion,
      'server_version': instance.serverVersion,
      'initialized': instance.initialized,
      'registration_open': instance.registrationOpen,
      'registration_mode': instance.registrationMode,
      'email_verification_required': instance.emailVerificationRequired,
      'smtp_configured': instance.smtpConfigured,
      'admin_enabled': instance.adminEnabled,
      'allow_user_byok': instance.allowUserByok,
      'quota_enforcement_enabled': instance.quotaEnforcementEnabled,
      'coordination_mode': instance.coordinationMode,
      'site': instance.site?.toJson(),
      'i18n': instance.i18n?.toJson(),
      'storage_backend': instance.storageBackend,
      'blob_backend': instance.blobBackend,
      'max_attachment_bytes': instance.maxAttachmentBytes,
      'max_attachments_per_task': instance.maxAttachmentsPerTask,
      'llm_configured': instance.llmConfigured,
      'llm_source': instance.llmSource,
      'ai_quota': instance.aiQuota?.toJson(),
      'llm_roles': instance.llmRoles,
      'features': instance.features,
      'plugins': instance.plugins,
      'commercial': instance.commercial?.toJson(),
      'limits': instance.limits?.toJson(),
    };
