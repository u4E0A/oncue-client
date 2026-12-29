import 'package:freezed_annotation/freezed_annotation.dart';

part 'billing_models.freezed.dart';
part 'billing_models.g.dart';

@freezed
abstract class BillingCurrency with _$BillingCurrency {
  const factory BillingCurrency({
    required String code,
    required String symbol,
    required String name,
    @JsonKey(name: 'minor_unit') @Default(2) int minorUnit,
    @Default(true) bool enabled,
  }) = _BillingCurrency;

  factory BillingCurrency.fromJson(Map<String, dynamic> json) =>
      _$BillingCurrencyFromJson(json);
}

@freezed
abstract class BillingUserSettings with _$BillingUserSettings {
  const factory BillingUserSettings({
    @JsonKey(name: 'default_currency') String? defaultCurrency,
    @JsonKey(name: 'enabled_currencies')
    @Default(<BillingCurrency>[])
    List<BillingCurrency> enabledCurrencies,
    @JsonKey(name: 'enforcement_enabled')
    @Default(false)
    bool enforcementEnabled,
    @JsonKey(name: 'subscription_management_enabled')
    @Default(false)
    bool subscriptionManagementEnabled,
    @JsonKey(name: 'checkout_enabled') @Default(false) bool checkoutEnabled,
    @JsonKey(name: 'grace_period_days') @Default(0) int gracePeriodDays,
    @JsonKey(name: 'contact_email') @Default('') String contactEmail,
    @JsonKey(name: 'invoice_note') @Default('') String invoiceNote,
  }) = _BillingUserSettings;

  factory BillingUserSettings.fromJson(Map<String, dynamic> json) =>
      _$BillingUserSettingsFromJson(json);
}

@freezed
abstract class BillingChannelPublic with _$BillingChannelPublic {
  const factory BillingChannelPublic({
    @JsonKey(name: 'channel_id') required String channelId,
    @JsonKey(name: 'display_name') required String displayName,
    @Default('production') String environment,
    @JsonKey(name: 'supported_currencies')
    @Default(<String>[])
    List<String> supportedCurrencies,
    @JsonKey(name: 'checkout_mode') @Default('redirect') String checkoutMode,
  }) = _BillingChannelPublic;

  factory BillingChannelPublic.fromJson(Map<String, dynamic> json) =>
      _$BillingChannelPublicFromJson(json);
}

@freezed
abstract class BillingPlanPriceOverride with _$BillingPlanPriceOverride {
  const factory BillingPlanPriceOverride({
    @JsonKey(name: 'monthly_price_cents') required int monthlyPriceCents,
    @JsonKey(name: 'yearly_price_cents') int? yearlyPriceCents,
  }) = _BillingPlanPriceOverride;

  factory BillingPlanPriceOverride.fromJson(Map<String, dynamic> json) =>
      _$BillingPlanPriceOverrideFromJson(json);
}

@freezed
abstract class BillingPlan with _$BillingPlan {
  const factory BillingPlan({
    @JsonKey(name: 'plan_id') required String planId,
    @JsonKey(name: 'subject_type') @Default('user') String subjectType,
    @JsonKey(name: 'display_name') required String displayName,
    @Default('') String description,
    @Default('CNY') String currency,
    @JsonKey(name: 'monthly_price_cents') @Default(0) int monthlyPriceCents,
    @JsonKey(name: 'yearly_price_cents') int? yearlyPriceCents,
    @JsonKey(name: 'pricing_overrides')
    @Default(<String, BillingPlanPriceOverride>{})
    Map<String, BillingPlanPriceOverride> pricingOverrides,
    @JsonKey(name: 'gateway_price_map')
    @Default(<String, String>{})
    Map<String, String> gatewayPriceMap,
    @JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,
    @JsonKey(name: 'max_team_members') int? maxTeamMembers,
    @JsonKey(name: 'max_org_seats') int? maxOrgSeats,
    @JsonKey(name: 'max_free_orgs') int? maxFreeOrgs,
    @JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,
    @JsonKey(name: 'max_storage_bytes') int? maxStorageBytes,
    @Default(<String>[]) List<String> features,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'is_default_free') @Default(false) bool isDefaultFree,
    @JsonKey(name: 'sort_order') @Default(50) int sortOrder,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _BillingPlan;

  factory BillingPlan.fromJson(Map<String, dynamic> json) =>
      _$BillingPlanFromJson(json);
}

@freezed
abstract class BillingEntitlementSummary with _$BillingEntitlementSummary {
  const factory BillingEntitlementSummary({
    @JsonKey(name: 'subject_type') @Default('user') String subjectType,
    @JsonKey(name: 'subject_id') @Default('') String subjectId,
    @JsonKey(name: 'plan_id') String? planId,
    @JsonKey(name: 'plan_name') String? planName,
    @JsonKey(name: 'subscription_status')
    @Default('free')
    String subscriptionStatus,
    @JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,
    @JsonKey(name: 'used_ai_today') @Default(0) int usedAiToday,
    @JsonKey(name: 'remaining_ai_today') int? remainingAiToday,
    @JsonKey(name: 'unlimited_reason') String? unlimitedReason,
    @JsonKey(name: 'max_team_members') int? maxTeamMembers,
    @JsonKey(name: 'max_owned_scope_members')
    @Default(0)
    int maxOwnedScopeMembers,
    @JsonKey(name: 'max_org_seats') int? maxOrgSeats,
    @JsonKey(name: 'max_free_orgs') int? maxFreeOrgs,
    @JsonKey(name: 'owned_orgs_count') int? ownedOrgsCount,
    @JsonKey(name: 'free_orgs_count') int? freeOrgsCount,
    @JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats)
    @Default(0)
    int seatCount,
    @JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,
    @JsonKey(name: 'max_storage_bytes') int? maxStorageBytes,
    @JsonKey(name: 'used_storage_bytes') @Default(0) int usedStorageBytes,
  }) = _BillingEntitlementSummary;

  factory BillingEntitlementSummary.fromJson(Map<String, dynamic> json) =>
      _$BillingEntitlementSummaryFromJson(json);
}

@freezed
abstract class BillingSubscriptionSummary with _$BillingSubscriptionSummary {
  const factory BillingSubscriptionSummary({
    @JsonKey(name: 'subscription_id') String? subscriptionId,
    @JsonKey(name: 'subject_type') @Default('user') String subjectType,
    @JsonKey(name: 'subject_id') @Default('') String subjectId,
    @JsonKey(name: 'plan_id') String? planId,
    @JsonKey(name: 'plan_name') String? planName,
    @JsonKey(name: 'billing_cycle') @Default('manual') String billingCycle,
    @Default('free') String status,
    @JsonKey(name: 'channel_id') @Default('') String channelId,
    @JsonKey(name: 'external_subscription_active')
    @Default(false)
    bool externalSubscriptionActive,
    @JsonKey(name: 'current_period_start') DateTime? currentPeriodStart,
    @JsonKey(name: 'current_period_end') DateTime? currentPeriodEnd,
    @JsonKey(name: 'cancel_at_period_end')
    @Default(false)
    bool cancelAtPeriodEnd,
  }) = _BillingSubscriptionSummary;

  factory BillingSubscriptionSummary.fromJson(Map<String, dynamic> json) =>
      _$BillingSubscriptionSummaryFromJson(json);
}

@freezed
abstract class BillingOrderItem with _$BillingOrderItem {
  const factory BillingOrderItem({
    @JsonKey(name: 'order_id') required String orderId,
    @JsonKey(name: 'subject_type') @Default('user') String subjectType,
    @JsonKey(name: 'subject_id') @Default('') String subjectId,
    @JsonKey(name: 'buyer_user_id') @Default('') String buyerUserId,
    @JsonKey(name: 'plan_id') required String planId,
    @JsonKey(name: 'plan_name_snapshot') @Default('') String planNameSnapshot,
    @JsonKey(name: 'billing_cycle') @Default('monthly') String billingCycle,
    @JsonKey(name: 'order_kind') @Default('new') String orderKind,
    @JsonKey(name: 'channel_id') @Default('') String channelId,
    @JsonKey(name: 'amount_cents') @Default(0) int amountCents,
    @JsonKey(name: 'standard_price_cents') @Default(0) int standardPriceCents,
    @JsonKey(name: 'credit_applied_cents') @Default(0) int creditAppliedCents,
    @Default('CNY') String currency,
    @JsonKey(name: 'refunded_amount_cents') @Default(0) int refundedAmountCents,
    @Default('pending') String status,
    @JsonKey(name: 'fulfillment_status')
    @Default('pending')
    String fulfillmentStatus,
    @JsonKey(name: 'deferred_conflict') @Default(false) bool deferredConflict,
    @JsonKey(name: 'conflict_reason') String? conflictReason,
    @JsonKey(name: 'conflict_message') String? conflictMessage,
    @JsonKey(name: 'checkout_mode') @Default('redirect') String checkoutMode,
    @JsonKey(name: 'checkout_url') @Default('') String checkoutUrl,
    @JsonKey(name: 'qr_code_url') String? qrCodeUrl,
    @JsonKey(name: 'external_session_id') String? externalSessionId,
    @JsonKey(name: 'external_trade_no') String? externalTradeNo,
    @JsonKey(name: 'paid_at') DateTime? paidAt,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'refunded_at') DateTime? refundedAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _BillingOrderItem;

  factory BillingOrderItem.fromJson(Map<String, dynamic> json) =>
      _$BillingOrderItemFromJson(json);
}

@freezed
abstract class BillingQuotaDecrease with _$BillingQuotaDecrease {
  const factory BillingQuotaDecrease({
    required String field,
    @JsonKey(name: 'current_limit') int? currentLimit,
    @JsonKey(name: 'new_limit') int? newLimit,
  }) = _BillingQuotaDecrease;

  factory BillingQuotaDecrease.fromJson(Map<String, dynamic> json) =>
      _$BillingQuotaDecreaseFromJson(json);
}

@freezed
abstract class BillingCheckoutQuote with _$BillingCheckoutQuote {
  const factory BillingCheckoutQuote({
    @Default(false) bool eligible,
    @JsonKey(name: 'subject_type') @Default('user') String subjectType,
    @JsonKey(name: 'subject_id') @Default('') String subjectId,
    @JsonKey(name: 'plan_id') required String planId,
    @JsonKey(name: 'plan_name') @Default('') String planName,
    @JsonKey(name: 'billing_cycle') @Default('monthly') String billingCycle,
    @JsonKey(name: 'order_kind') @Default('new') String orderKind,
    @Default('CNY') String currency,
    @JsonKey(name: 'standard_price_cents') @Default(0) int standardPriceCents,
    @JsonKey(name: 'credit_applied_cents') @Default(0) int creditAppliedCents,
    @JsonKey(name: 'amount_cents') @Default(0) int amountCents,
    @JsonKey(name: 'current_plan_id') String? currentPlanId,
    @JsonKey(name: 'current_plan_name') String? currentPlanName,
    @JsonKey(name: 'current_billing_cycle') String? currentBillingCycle,
    @JsonKey(name: 'current_period_end') DateTime? currentPeriodEnd,
    @JsonKey(name: 'projected_period_start') DateTime? projectedPeriodStart,
    @JsonKey(name: 'projected_period_end') DateTime? projectedPeriodEnd,
    @JsonKey(name: 'next_renewal_price_cents') int? nextRenewalPriceCents,
    @JsonKey(name: 'quota_decreases')
    @Default(<BillingQuotaDecrease>[])
    List<BillingQuotaDecrease> quotaDecreases,
    @JsonKey(name: 'requires_quota_decrease_ack')
    @Default(false)
    bool requiresQuotaDecreaseAck,
    @JsonKey(name: 'scheduled_segments_count')
    @Default(0)
    int scheduledSegmentsCount,
    @JsonKey(name: 'reason_code') String? reasonCode,
    @JsonKey(name: 'reason_message') String? reasonMessage,
    @JsonKey(name: 'quote_snapshot_hash') String? quoteSnapshotHash,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'credit_items')
    @Default(<Map<String, dynamic>>[])
    List<Map<String, dynamic>> creditItems,
  }) = _BillingCheckoutQuote;

  factory BillingCheckoutQuote.fromJson(Map<String, dynamic> json) =>
      _$BillingCheckoutQuoteFromJson(json);
}

@freezed
abstract class BillingUserSummary with _$BillingUserSummary {
  const factory BillingUserSummary({
    required BillingUserSettings settings,
    required BillingSubscriptionSummary subscription,
    required BillingEntitlementSummary entitlement,
    @Default(<BillingOrderItem>[]) List<BillingOrderItem> orders,
  }) = _BillingUserSummary;

  factory BillingUserSummary.fromJson(Map<String, dynamic> json) =>
      _$BillingUserSummaryFromJson(json);
}

@freezed
abstract class BillingPlansResponse with _$BillingPlansResponse {
  const factory BillingPlansResponse({
    @JsonKey(name: 'default_currency') String? defaultCurrency,
    @JsonKey(name: 'enabled_currencies')
    @Default(<BillingCurrency>[])
    List<BillingCurrency> enabledCurrencies,
    @JsonKey(name: 'enforcement_enabled')
    @Default(false)
    bool enforcementEnabled,
    @JsonKey(name: 'subscription_management_enabled')
    @Default(false)
    bool subscriptionManagementEnabled,
    @JsonKey(name: 'checkout_enabled') @Default(false) bool checkoutEnabled,
    @Default(<BillingPlan>[]) List<BillingPlan> plans,
    @Default(<BillingChannelPublic>[]) List<BillingChannelPublic> channels,
  }) = _BillingPlansResponse;

  factory BillingPlansResponse.fromJson(Map<String, dynamic> json) =>
      _$BillingPlansResponseFromJson(json);
}

@freezed
abstract class BillingCheckoutResponse with _$BillingCheckoutResponse {
  const factory BillingCheckoutResponse({
    @JsonKey(name: 'order_id') required String orderId,
    @JsonKey(name: 'session_id') @Default('') String sessionId,
    @Default('') String channel,
    @JsonKey(name: 'checkout_mode') @Default('redirect') String checkoutMode,
    @JsonKey(name: 'checkout_url') @Default('') String checkoutUrl,
    @JsonKey(name: 'qr_code_url') String? qrCodeUrl,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
  }) = _BillingCheckoutResponse;

  factory BillingCheckoutResponse.fromJson(Map<String, dynamic> json) =>
      _$BillingCheckoutResponseFromJson(json);
}

String formatBillingPrice(
  int amountCents,
  String currencyCode, [
  List<BillingCurrency>? currencies,
]) {
  final code = currencyCode.trim().toUpperCase();
  BillingCurrency? meta;
  if (currencies != null) {
    for (final c in currencies) {
      if (c.code.toUpperCase() == code) {
        meta = c;
        break;
      }
    }
  }
  final symbol =
      meta?.symbol ??
      switch (code) {
        'CNY' => '¥',
        'USD' => '\$',
        _ => '$code ',
      };
  final minor = meta?.minorUnit ?? 2;
  if (minor < 0 || minor > 4) return '—';
  return '$symbol${billingAmountText(amountCents, minor)}';
}

/// Insert the decimal point without ever passing through floating-point money.
String billingAmountText(int amountCents, int minor) {
  if (minor < 0 || minor > 4) return '—';
  if (minor == 0) return amountCents.toString();
  final sign = amountCents < 0 ? '-' : '';
  final digits = amountCents
      .toString()
      .substring(sign.length)
      .padLeft(minor + 1, '0');
  final split = digits.length - minor;
  return '$sign${digits.substring(0, split)}.${digits.substring(split)}';
}

/// Mirrors the web price editor, including the interoperable integer limit.
int? parseBillingAmount(String input, int minor) {
  final raw = input.trim();
  if (minor < 0 ||
      minor > 4 ||
      !RegExp(r'^(?:\d+(?:\.\d*)?|\.\d+)$').hasMatch(raw)) {
    return null;
  }
  final parts = raw.split('.');
  final fraction = parts.length == 2 ? parts.last : '';
  if (fraction.length > minor) return null;
  final value = int.tryParse(parts.first + fraction.padRight(minor, '0'));
  return value != null && value <= 9007199254740991 ? value : null;
}

({int? cents, bool supported}) resolvePlanPriceCents(
  BillingPlan plan,
  String cycle,
  String currency,
) {
  final cur = currency.trim().toUpperCase();
  final ov = plan.pricingOverrides[cur];
  if (ov != null) {
    return (
      cents: cycle == 'yearly' ? ov.yearlyPriceCents : ov.monthlyPriceCents,
      supported: true,
    );
  }
  if (plan.currency.toUpperCase() == cur) {
    return (
      cents: cycle == 'yearly' ? plan.yearlyPriceCents : plan.monthlyPriceCents,
      supported: true,
    );
  }
  return (cents: null, supported: false);
}

Object? _readOccupiedOrgSeats(Map json, String _) =>
    json['occupied_org_seats'] ?? json['seat_count'];
