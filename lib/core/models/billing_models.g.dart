// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'billing_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BillingCurrency _$BillingCurrencyFromJson(Map<String, dynamic> json) =>
    _BillingCurrency(
      code: json['code'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      minorUnit: (json['minor_unit'] as num?)?.toInt() ?? 2,
      enabled: json['enabled'] as bool? ?? true,
    );

Map<String, dynamic> _$BillingCurrencyToJson(_BillingCurrency instance) =>
    <String, dynamic>{
      'code': instance.code,
      'symbol': instance.symbol,
      'name': instance.name,
      'minor_unit': instance.minorUnit,
      'enabled': instance.enabled,
    };

_BillingUserSettings _$BillingUserSettingsFromJson(Map<String, dynamic> json) =>
    _BillingUserSettings(
      defaultCurrency: json['default_currency'] as String?,
      enabledCurrencies:
          (json['enabled_currencies'] as List<dynamic>?)
              ?.map((e) => BillingCurrency.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BillingCurrency>[],
      enforcementEnabled: json['enforcement_enabled'] as bool? ?? false,
      subscriptionManagementEnabled:
          json['subscription_management_enabled'] as bool? ?? false,
      checkoutEnabled: json['checkout_enabled'] as bool? ?? false,
      gracePeriodDays: (json['grace_period_days'] as num?)?.toInt() ?? 0,
      contactEmail: json['contact_email'] as String? ?? '',
      invoiceNote: json['invoice_note'] as String? ?? '',
    );

Map<String, dynamic> _$BillingUserSettingsToJson(
  _BillingUserSettings instance,
) => <String, dynamic>{
  'default_currency': instance.defaultCurrency,
  'enabled_currencies': instance.enabledCurrencies
      .map((e) => e.toJson())
      .toList(),
  'enforcement_enabled': instance.enforcementEnabled,
  'subscription_management_enabled': instance.subscriptionManagementEnabled,
  'checkout_enabled': instance.checkoutEnabled,
  'grace_period_days': instance.gracePeriodDays,
  'contact_email': instance.contactEmail,
  'invoice_note': instance.invoiceNote,
};

_BillingChannelPublic _$BillingChannelPublicFromJson(
  Map<String, dynamic> json,
) => _BillingChannelPublic(
  channelId: json['channel_id'] as String,
  displayName: json['display_name'] as String,
  environment: json['environment'] as String? ?? 'production',
  supportedCurrencies:
      (json['supported_currencies'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  checkoutMode: json['checkout_mode'] as String? ?? 'redirect',
);

Map<String, dynamic> _$BillingChannelPublicToJson(
  _BillingChannelPublic instance,
) => <String, dynamic>{
  'channel_id': instance.channelId,
  'display_name': instance.displayName,
  'environment': instance.environment,
  'supported_currencies': instance.supportedCurrencies,
  'checkout_mode': instance.checkoutMode,
};

_BillingPlanPriceOverride _$BillingPlanPriceOverrideFromJson(
  Map<String, dynamic> json,
) => _BillingPlanPriceOverride(
  monthlyPriceCents: (json['monthly_price_cents'] as num).toInt(),
  yearlyPriceCents: (json['yearly_price_cents'] as num?)?.toInt(),
);

Map<String, dynamic> _$BillingPlanPriceOverrideToJson(
  _BillingPlanPriceOverride instance,
) => <String, dynamic>{
  'monthly_price_cents': instance.monthlyPriceCents,
  'yearly_price_cents': instance.yearlyPriceCents,
};

_BillingPlan _$BillingPlanFromJson(Map<String, dynamic> json) => _BillingPlan(
  planId: json['plan_id'] as String,
  subjectType: json['subject_type'] as String? ?? 'user',
  displayName: json['display_name'] as String,
  description: json['description'] as String? ?? '',
  currency: json['currency'] as String? ?? 'CNY',
  monthlyPriceCents: (json['monthly_price_cents'] as num?)?.toInt() ?? 0,
  yearlyPriceCents: (json['yearly_price_cents'] as num?)?.toInt(),
  pricingOverrides:
      (json['pricing_overrides'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          k,
          BillingPlanPriceOverride.fromJson(e as Map<String, dynamic>),
        ),
      ) ??
      const <String, BillingPlanPriceOverride>{},
  gatewayPriceMap:
      (json['gateway_price_map'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  dailyAiLimit: (json['daily_ai_limit'] as num?)?.toInt(),
  maxTeamMembers: (json['max_team_members'] as num?)?.toInt(),
  maxOrgSeats: (json['max_org_seats'] as num?)?.toInt(),
  maxFreeOrgs: (json['max_free_orgs'] as num?)?.toInt(),
  maxAttachmentBytes: (json['max_attachment_bytes'] as num?)?.toInt(),
  maxStorageBytes: (json['max_storage_bytes'] as num?)?.toInt(),
  features:
      (json['features'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  isActive: json['is_active'] as bool? ?? true,
  isDefaultFree: json['is_default_free'] as bool? ?? false,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 50,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$BillingPlanToJson(_BillingPlan instance) =>
    <String, dynamic>{
      'plan_id': instance.planId,
      'subject_type': instance.subjectType,
      'display_name': instance.displayName,
      'description': instance.description,
      'currency': instance.currency,
      'monthly_price_cents': instance.monthlyPriceCents,
      'yearly_price_cents': instance.yearlyPriceCents,
      'pricing_overrides': instance.pricingOverrides.map(
        (k, e) => MapEntry(k, e.toJson()),
      ),
      'gateway_price_map': instance.gatewayPriceMap,
      'daily_ai_limit': instance.dailyAiLimit,
      'max_team_members': instance.maxTeamMembers,
      'max_org_seats': instance.maxOrgSeats,
      'max_free_orgs': instance.maxFreeOrgs,
      'max_attachment_bytes': instance.maxAttachmentBytes,
      'max_storage_bytes': instance.maxStorageBytes,
      'features': instance.features,
      'is_active': instance.isActive,
      'is_default_free': instance.isDefaultFree,
      'sort_order': instance.sortOrder,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_BillingEntitlementSummary _$BillingEntitlementSummaryFromJson(
  Map<String, dynamic> json,
) => _BillingEntitlementSummary(
  subjectType: json['subject_type'] as String? ?? 'user',
  subjectId: json['subject_id'] as String? ?? '',
  planId: json['plan_id'] as String?,
  planName: json['plan_name'] as String?,
  subscriptionStatus: json['subscription_status'] as String? ?? 'free',
  dailyAiLimit: (json['daily_ai_limit'] as num?)?.toInt(),
  usedAiToday: (json['used_ai_today'] as num?)?.toInt() ?? 0,
  remainingAiToday: (json['remaining_ai_today'] as num?)?.toInt(),
  unlimitedReason: json['unlimited_reason'] as String?,
  maxTeamMembers: (json['max_team_members'] as num?)?.toInt(),
  maxOwnedScopeMembers: (json['max_owned_scope_members'] as num?)?.toInt() ?? 0,
  maxOrgSeats: (json['max_org_seats'] as num?)?.toInt(),
  maxFreeOrgs: (json['max_free_orgs'] as num?)?.toInt(),
  ownedOrgsCount: (json['owned_orgs_count'] as num?)?.toInt(),
  freeOrgsCount: (json['free_orgs_count'] as num?)?.toInt(),
  seatCount:
      (_readOccupiedOrgSeats(json, 'occupied_org_seats') as num?)?.toInt() ?? 0,
  maxAttachmentBytes: (json['max_attachment_bytes'] as num?)?.toInt(),
  maxStorageBytes: (json['max_storage_bytes'] as num?)?.toInt(),
  usedStorageBytes: (json['used_storage_bytes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$BillingEntitlementSummaryToJson(
  _BillingEntitlementSummary instance,
) => <String, dynamic>{
  'subject_type': instance.subjectType,
  'subject_id': instance.subjectId,
  'plan_id': instance.planId,
  'plan_name': instance.planName,
  'subscription_status': instance.subscriptionStatus,
  'daily_ai_limit': instance.dailyAiLimit,
  'used_ai_today': instance.usedAiToday,
  'remaining_ai_today': instance.remainingAiToday,
  'unlimited_reason': instance.unlimitedReason,
  'max_team_members': instance.maxTeamMembers,
  'max_owned_scope_members': instance.maxOwnedScopeMembers,
  'max_org_seats': instance.maxOrgSeats,
  'max_free_orgs': instance.maxFreeOrgs,
  'owned_orgs_count': instance.ownedOrgsCount,
  'free_orgs_count': instance.freeOrgsCount,
  'occupied_org_seats': instance.seatCount,
  'max_attachment_bytes': instance.maxAttachmentBytes,
  'max_storage_bytes': instance.maxStorageBytes,
  'used_storage_bytes': instance.usedStorageBytes,
};

_BillingSubscriptionSummary _$BillingSubscriptionSummaryFromJson(
  Map<String, dynamic> json,
) => _BillingSubscriptionSummary(
  subscriptionId: json['subscription_id'] as String?,
  subjectType: json['subject_type'] as String? ?? 'user',
  subjectId: json['subject_id'] as String? ?? '',
  planId: json['plan_id'] as String?,
  planName: json['plan_name'] as String?,
  billingCycle: json['billing_cycle'] as String? ?? 'manual',
  status: json['status'] as String? ?? 'free',
  channelId: json['channel_id'] as String? ?? '',
  externalSubscriptionActive:
      json['external_subscription_active'] as bool? ?? false,
  currentPeriodStart: json['current_period_start'] == null
      ? null
      : DateTime.parse(json['current_period_start'] as String),
  currentPeriodEnd: json['current_period_end'] == null
      ? null
      : DateTime.parse(json['current_period_end'] as String),
  cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
);

Map<String, dynamic> _$BillingSubscriptionSummaryToJson(
  _BillingSubscriptionSummary instance,
) => <String, dynamic>{
  'subscription_id': instance.subscriptionId,
  'subject_type': instance.subjectType,
  'subject_id': instance.subjectId,
  'plan_id': instance.planId,
  'plan_name': instance.planName,
  'billing_cycle': instance.billingCycle,
  'status': instance.status,
  'channel_id': instance.channelId,
  'external_subscription_active': instance.externalSubscriptionActive,
  'current_period_start': instance.currentPeriodStart?.toIso8601String(),
  'current_period_end': instance.currentPeriodEnd?.toIso8601String(),
  'cancel_at_period_end': instance.cancelAtPeriodEnd,
};

_BillingOrderItem _$BillingOrderItemFromJson(Map<String, dynamic> json) =>
    _BillingOrderItem(
      orderId: json['order_id'] as String,
      subjectType: json['subject_type'] as String? ?? 'user',
      subjectId: json['subject_id'] as String? ?? '',
      buyerUserId: json['buyer_user_id'] as String? ?? '',
      planId: json['plan_id'] as String,
      planNameSnapshot: json['plan_name_snapshot'] as String? ?? '',
      billingCycle: json['billing_cycle'] as String? ?? 'monthly',
      orderKind: json['order_kind'] as String? ?? 'new',
      channelId: json['channel_id'] as String? ?? '',
      amountCents: (json['amount_cents'] as num?)?.toInt() ?? 0,
      standardPriceCents: (json['standard_price_cents'] as num?)?.toInt() ?? 0,
      creditAppliedCents: (json['credit_applied_cents'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'CNY',
      refundedAmountCents:
          (json['refunded_amount_cents'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'pending',
      fulfillmentStatus: json['fulfillment_status'] as String? ?? 'pending',
      deferredConflict: json['deferred_conflict'] as bool? ?? false,
      conflictReason: json['conflict_reason'] as String?,
      conflictMessage: json['conflict_message'] as String?,
      checkoutMode: json['checkout_mode'] as String? ?? 'redirect',
      checkoutUrl: json['checkout_url'] as String? ?? '',
      qrCodeUrl: json['qr_code_url'] as String?,
      externalSessionId: json['external_session_id'] as String?,
      externalTradeNo: json['external_trade_no'] as String?,
      paidAt: json['paid_at'] == null
          ? null
          : DateTime.parse(json['paid_at'] as String),
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
      refundedAt: json['refunded_at'] == null
          ? null
          : DateTime.parse(json['refunded_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$BillingOrderItemToJson(_BillingOrderItem instance) =>
    <String, dynamic>{
      'order_id': instance.orderId,
      'subject_type': instance.subjectType,
      'subject_id': instance.subjectId,
      'buyer_user_id': instance.buyerUserId,
      'plan_id': instance.planId,
      'plan_name_snapshot': instance.planNameSnapshot,
      'billing_cycle': instance.billingCycle,
      'order_kind': instance.orderKind,
      'channel_id': instance.channelId,
      'amount_cents': instance.amountCents,
      'standard_price_cents': instance.standardPriceCents,
      'credit_applied_cents': instance.creditAppliedCents,
      'currency': instance.currency,
      'refunded_amount_cents': instance.refundedAmountCents,
      'status': instance.status,
      'fulfillment_status': instance.fulfillmentStatus,
      'deferred_conflict': instance.deferredConflict,
      'conflict_reason': instance.conflictReason,
      'conflict_message': instance.conflictMessage,
      'checkout_mode': instance.checkoutMode,
      'checkout_url': instance.checkoutUrl,
      'qr_code_url': instance.qrCodeUrl,
      'external_session_id': instance.externalSessionId,
      'external_trade_no': instance.externalTradeNo,
      'paid_at': instance.paidAt?.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
      'refunded_at': instance.refundedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_BillingQuotaDecrease _$BillingQuotaDecreaseFromJson(
  Map<String, dynamic> json,
) => _BillingQuotaDecrease(
  field: json['field'] as String,
  currentLimit: (json['current_limit'] as num?)?.toInt(),
  newLimit: (json['new_limit'] as num?)?.toInt(),
);

Map<String, dynamic> _$BillingQuotaDecreaseToJson(
  _BillingQuotaDecrease instance,
) => <String, dynamic>{
  'field': instance.field,
  'current_limit': instance.currentLimit,
  'new_limit': instance.newLimit,
};

_BillingCheckoutQuote _$BillingCheckoutQuoteFromJson(
  Map<String, dynamic> json,
) => _BillingCheckoutQuote(
  eligible: json['eligible'] as bool? ?? false,
  subjectType: json['subject_type'] as String? ?? 'user',
  subjectId: json['subject_id'] as String? ?? '',
  planId: json['plan_id'] as String,
  planName: json['plan_name'] as String? ?? '',
  billingCycle: json['billing_cycle'] as String? ?? 'monthly',
  orderKind: json['order_kind'] as String? ?? 'new',
  currency: json['currency'] as String? ?? 'CNY',
  standardPriceCents: (json['standard_price_cents'] as num?)?.toInt() ?? 0,
  creditAppliedCents: (json['credit_applied_cents'] as num?)?.toInt() ?? 0,
  amountCents: (json['amount_cents'] as num?)?.toInt() ?? 0,
  currentPlanId: json['current_plan_id'] as String?,
  currentPlanName: json['current_plan_name'] as String?,
  currentBillingCycle: json['current_billing_cycle'] as String?,
  currentPeriodEnd: json['current_period_end'] == null
      ? null
      : DateTime.parse(json['current_period_end'] as String),
  projectedPeriodStart: json['projected_period_start'] == null
      ? null
      : DateTime.parse(json['projected_period_start'] as String),
  projectedPeriodEnd: json['projected_period_end'] == null
      ? null
      : DateTime.parse(json['projected_period_end'] as String),
  nextRenewalPriceCents: (json['next_renewal_price_cents'] as num?)?.toInt(),
  quotaDecreases:
      (json['quota_decreases'] as List<dynamic>?)
          ?.map((e) => BillingQuotaDecrease.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BillingQuotaDecrease>[],
  requiresQuotaDecreaseAck:
      json['requires_quota_decrease_ack'] as bool? ?? false,
  scheduledSegmentsCount:
      (json['scheduled_segments_count'] as num?)?.toInt() ?? 0,
  reasonCode: json['reason_code'] as String?,
  reasonMessage: json['reason_message'] as String?,
  quoteSnapshotHash: json['quote_snapshot_hash'] as String?,
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
  creditItems:
      (json['credit_items'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList() ??
      const <Map<String, dynamic>>[],
);

Map<String, dynamic> _$BillingCheckoutQuoteToJson(
  _BillingCheckoutQuote instance,
) => <String, dynamic>{
  'eligible': instance.eligible,
  'subject_type': instance.subjectType,
  'subject_id': instance.subjectId,
  'plan_id': instance.planId,
  'plan_name': instance.planName,
  'billing_cycle': instance.billingCycle,
  'order_kind': instance.orderKind,
  'currency': instance.currency,
  'standard_price_cents': instance.standardPriceCents,
  'credit_applied_cents': instance.creditAppliedCents,
  'amount_cents': instance.amountCents,
  'current_plan_id': instance.currentPlanId,
  'current_plan_name': instance.currentPlanName,
  'current_billing_cycle': instance.currentBillingCycle,
  'current_period_end': instance.currentPeriodEnd?.toIso8601String(),
  'projected_period_start': instance.projectedPeriodStart?.toIso8601String(),
  'projected_period_end': instance.projectedPeriodEnd?.toIso8601String(),
  'next_renewal_price_cents': instance.nextRenewalPriceCents,
  'quota_decreases': instance.quotaDecreases.map((e) => e.toJson()).toList(),
  'requires_quota_decrease_ack': instance.requiresQuotaDecreaseAck,
  'scheduled_segments_count': instance.scheduledSegmentsCount,
  'reason_code': instance.reasonCode,
  'reason_message': instance.reasonMessage,
  'quote_snapshot_hash': instance.quoteSnapshotHash,
  'expires_at': instance.expiresAt?.toIso8601String(),
  'credit_items': instance.creditItems,
};

_BillingUserSummary _$BillingUserSummaryFromJson(Map<String, dynamic> json) =>
    _BillingUserSummary(
      settings: BillingUserSettings.fromJson(
        json['settings'] as Map<String, dynamic>,
      ),
      subscription: BillingSubscriptionSummary.fromJson(
        json['subscription'] as Map<String, dynamic>,
      ),
      entitlement: BillingEntitlementSummary.fromJson(
        json['entitlement'] as Map<String, dynamic>,
      ),
      orders:
          (json['orders'] as List<dynamic>?)
              ?.map((e) => BillingOrderItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BillingOrderItem>[],
    );

Map<String, dynamic> _$BillingUserSummaryToJson(_BillingUserSummary instance) =>
    <String, dynamic>{
      'settings': instance.settings.toJson(),
      'subscription': instance.subscription.toJson(),
      'entitlement': instance.entitlement.toJson(),
      'orders': instance.orders.map((e) => e.toJson()).toList(),
    };

_BillingPlansResponse _$BillingPlansResponseFromJson(
  Map<String, dynamic> json,
) => _BillingPlansResponse(
  defaultCurrency: json['default_currency'] as String?,
  enabledCurrencies:
      (json['enabled_currencies'] as List<dynamic>?)
          ?.map((e) => BillingCurrency.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BillingCurrency>[],
  enforcementEnabled: json['enforcement_enabled'] as bool? ?? false,
  subscriptionManagementEnabled:
      json['subscription_management_enabled'] as bool? ?? false,
  checkoutEnabled: json['checkout_enabled'] as bool? ?? false,
  plans:
      (json['plans'] as List<dynamic>?)
          ?.map((e) => BillingPlan.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BillingPlan>[],
  channels:
      (json['channels'] as List<dynamic>?)
          ?.map((e) => BillingChannelPublic.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BillingChannelPublic>[],
);

Map<String, dynamic> _$BillingPlansResponseToJson(
  _BillingPlansResponse instance,
) => <String, dynamic>{
  'default_currency': instance.defaultCurrency,
  'enabled_currencies': instance.enabledCurrencies
      .map((e) => e.toJson())
      .toList(),
  'enforcement_enabled': instance.enforcementEnabled,
  'subscription_management_enabled': instance.subscriptionManagementEnabled,
  'checkout_enabled': instance.checkoutEnabled,
  'plans': instance.plans.map((e) => e.toJson()).toList(),
  'channels': instance.channels.map((e) => e.toJson()).toList(),
};

_BillingCheckoutResponse _$BillingCheckoutResponseFromJson(
  Map<String, dynamic> json,
) => _BillingCheckoutResponse(
  orderId: json['order_id'] as String,
  sessionId: json['session_id'] as String? ?? '',
  channel: json['channel'] as String? ?? '',
  checkoutMode: json['checkout_mode'] as String? ?? 'redirect',
  checkoutUrl: json['checkout_url'] as String? ?? '',
  qrCodeUrl: json['qr_code_url'] as String?,
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$BillingCheckoutResponseToJson(
  _BillingCheckoutResponse instance,
) => <String, dynamic>{
  'order_id': instance.orderId,
  'session_id': instance.sessionId,
  'channel': instance.channel,
  'checkout_mode': instance.checkoutMode,
  'checkout_url': instance.checkoutUrl,
  'qr_code_url': instance.qrCodeUrl,
  'expires_at': instance.expiresAt?.toIso8601String(),
};
