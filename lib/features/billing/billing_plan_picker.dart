import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import 'billing_plan_card.dart';
import 'billing_providers.dart';

class BillingPlanPicker extends ConsumerStatefulWidget {
  const BillingPlanPicker({
    super.key,
    required this.catalog,
    required this.subscription,
    required this.subjectType,
    required this.subjectId,
    required this.checkoutEnabled,
    required this.currency,
    required this.currencies,
    required this.onCurrencyChanged,
    this.onLaunchExternalUrl,
  });
  final AsyncValue<BillingPlansResponse?> catalog;
  final BillingSubscriptionSummary subscription;
  final String subjectType;
  final String? subjectId;
  final bool checkoutEnabled;
  final String currency;
  final List<BillingCurrency> currencies;
  final ValueChanged<String> onCurrencyChanged;
  final Future<bool> Function(Uri uri)? onLaunchExternalUrl;

  @override
  ConsumerState<BillingPlanPicker> createState() => _BillingPlanPickerState();
}

class _BillingPlanPickerState extends ConsumerState<BillingPlanPicker>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  static const _uuid = Uuid();

  String _cycle = 'monthly';
  String? _selectedChannel;
  String? _submittingPlanId;
  int _checkoutSeq = 0;

  @override
  void didUpdateWidget(covariant BillingPlanPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subjectType != widget.subjectType ||
        oldWidget.subjectId != widget.subjectId) {
      _checkoutSeq++;
      _submittingPlanId = null;
    }
  }

  bool _isRequestContextValid({
    required int seq,
    required OnCueApiClient api,
    required String subjectType,
    required String? subjectId,
    required String? instanceId,
    required String? userId,
    bool requireBillingCapabilities = false,
  }) {
    if (!mounted || _checkoutSeq != seq) return false;
    if (requireBillingCapabilities &&
        (!ref.read(isBillingEnabledProvider) ||
            !ref.read(inAppExternalCheckoutEnabledProvider))) {
      return false;
    }
    if (!identical(ref.read(apiClientProvider), api)) return false;
    if (ref.read(instanceRegistryProvider).activeInstanceId != instanceId) {
      return false;
    }
    if (ref.read(authControllerProvider).user?.userId != userId) {
      return false;
    }
    if (widget.subjectType != subjectType || widget.subjectId != subjectId) {
      return false;
    }
    final curSubj = ref.read(selectedBillingSubjectProvider);
    return curSubj.type == subjectType && curSubj.orgId == subjectId;
  }

  String _orderKindLabel(String kind) {
    final l10n = context.l10n;
    return switch (kind) {
      'renewal' || 'renew' => l10n.billingKindRenew,
      'upgrade' => l10n.billingKindUpgrade,
      'monthly_to_yearly' => l10n.billingKindMonthlyToYearly,
      _ => l10n.billingKindNew,
    };
  }

  String _quotaFieldLabel(String field) {
    final l10n = context.l10n;
    return switch (field) {
      'daily_ai_limit' => l10n.billingQuotaDailyAiLimit,
      'max_team_members' => l10n.billingQuotaMaxTeamMembers,
      'max_org_seats' => l10n.billingQuotaMaxOrgSeats,
      'max_free_orgs' => l10n.billingQuotaMaxFreeOrgs,
      'max_attachment_bytes' => l10n.billingQuotaMaxAttachmentBytes,
      'max_storage_bytes' => l10n.billingQuotaMaxStorageBytes,
      _ => field,
    };
  }

  String _formatQuotaLimit(String field, int? value) {
    if (value == null) return context.l10n.commonUnlimited;
    if (field == 'max_attachment_bytes' || field == 'max_storage_bytes') {
      return formatBytes(value);
    }
    return '$value';
  }

  Future<({bool confirmed, bool ack})?> _showQuoteDialog(
    BillingCheckoutQuote quote,
    List<BillingCurrency> currencies,
  ) async {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final locale = context.appLocale;
    var ack = false;
    return showDialog<({bool confirmed, bool ack})>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.billingQuoteTitle),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    quote.planName,
                    style: OnCueTextStyles.sectionTitle(c),
                  ),
                  const SizedBox(height: 8),
                  _quoteRow(
                    c,
                    l10n.billingQuoteOrderKind,
                    _orderKindLabel(quote.orderKind),
                  ),
                  _quoteRow(
                    c,
                    l10n.billingQuoteStandard,
                    formatBillingPrice(
                      quote.standardPriceCents,
                      quote.currency,
                      currencies,
                    ),
                  ),
                  if (quote.creditAppliedCents > 0)
                    _quoteRow(
                      c,
                      l10n.billingQuoteCredit,
                      '-${formatBillingPrice(quote.creditAppliedCents, quote.currency, currencies)}',
                    ),
                  for (final item in quote.creditItems)
                    _quoteRow(
                      c,
                      switch (item['kind']) {
                        'active_prorated' =>
                          l10n.billingQuoteCreditActiveProrated,
                        'scheduled_full' =>
                          l10n.billingQuoteCreditScheduledFull,
                        _ => l10n.billingQuoteCredit,
                      },
                      '-${formatBillingPrice((item['credit_cents'] as num?)?.round() ?? 0, quote.currency, currencies)}',
                    ),
                  _quoteRow(
                    c,
                    l10n.billingQuotePayable,
                    formatBillingPrice(
                      quote.amountCents,
                      quote.currency,
                      currencies,
                    ),
                    bold: true,
                  ),
                  if (quote.nextRenewalPriceCents != null)
                    _quoteRow(
                      c,
                      l10n.billingQuoteNextRenewal,
                      formatBillingPrice(
                        quote.nextRenewalPriceCents!,
                        quote.currency,
                        currencies,
                      ),
                    ),
                  if (quote.currentPeriodEnd != null)
                    _quoteRow(
                      c,
                      l10n.billingQuoteCurrentEnd,
                      formatShortDateTime(
                        quote.currentPeriodEnd,
                        locale: locale,
                      ),
                    ),
                  if (quote.projectedPeriodEnd != null)
                    _quoteRow(
                      c,
                      l10n.billingQuoteProjectedEnd,
                      formatShortDateTime(
                        quote.projectedPeriodEnd,
                        locale: locale,
                      ),
                    ),
                  if (quote.quotaDecreases.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.billingQuoteQuotaDecrease,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: OnCueTextStyles.emphasisWeight,
                        color: c.warn,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final dec in quote.quotaDecreases)
                      Text(
                        '${_quotaFieldLabel(dec.field)}: ${_formatQuotaLimit(dec.field, dec.currentLimit)} → ${_formatQuotaLimit(dec.field, dec.newLimit)}',
                        style: TextStyle(fontSize: 12, color: c.inkSec),
                      ),
                  ],
                  if (quote.requiresQuotaDecreaseAck) ...[
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      key: const ValueKey('billing-quote-ack-checkbox'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: ack,
                      onChanged: (v) => setLocal(() => ack = v == true),
                      title: Text(
                        l10n.billingQuoteAckCheckbox,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey('billing-quote-confirm-btn'),
              onPressed: (quote.requiresQuotaDecreaseAck && !ack)
                  ? null
                  : () => Navigator.pop(ctx, (confirmed: true, ack: ack)),
              child: Text(l10n.billingQuoteConfirmBtn),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quoteRow(
    OnCueColors c,
    String label,
    String value, {
    bool bold = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 12, color: c.inkMuted)),
        ),
        Text(
          value,
          style: OnCueTextStyles.monoNum(
            TextStyle(
              fontSize: 12,
              fontWeight: bold
                  ? OnCueTextStyles.headingWeight
                  : OnCueTextStyles.labelWeight,
              color: bold ? c.ink : c.inkSec,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _handleCheckout({
    required BillingPlan plan,
    required String currency,
    required List<BillingCurrency> currencies,
    required String channelId,
  }) async {
    if (!widget.checkoutEnabled || _submittingPlanId != null) return;
    if (channelId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.billingNoChannelToast)),
      );
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;

    final reqSubjectType = widget.subjectType;
    final reqSubjectId = widget.subjectId;
    final reqCycle = _cycle;
    final reqInstanceId = ref.read(instanceRegistryProvider).activeInstanceId;
    final reqUserId = ref.read(authControllerProvider).user?.userId;
    final seq = ++_checkoutSeq;

    setState(() => _submittingPlanId = plan.planId);
    try {
      final quote = await api.billingQuote(
        subjectType: reqSubjectType,
        subjectId: reqSubjectId,
        planId: plan.planId,
        billingCycle: reqCycle,
        currency: currency,
      );
      if (!mounted ||
          !_isRequestContextValid(
            seq: seq,
            api: api,
            subjectType: reqSubjectType,
            subjectId: reqSubjectId,
            instanceId: reqInstanceId,
            userId: reqUserId,
          )) {
        return;
      }
      if (!quote.eligible) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              quote.reasonMessage?.isNotEmpty == true
                  ? quote.reasonMessage!
                  : context.l10n.billingQuoteUnavailable,
            ),
          ),
        );
        return;
      }

      final decision = await _showQuoteDialog(quote, currencies);
      if (decision == null ||
          !decision.confirmed ||
          !_isRequestContextValid(
            seq: seq,
            api: api,
            subjectType: reqSubjectType,
            subjectId: reqSubjectId,
            instanceId: reqInstanceId,
            userId: reqUserId,
          )) {
        return;
      }

      final amountLabel = formatBillingPrice(
        quote.amountCents,
        quote.currency,
        currencies,
      );
      final idemKey =
          'chk_${plan.planId}_${reqCycle}_${quote.currency}_${_uuid.v4().substring(0, 8)}';
      final res = await api.billingCheckout(
        subjectType: reqSubjectType,
        subjectId: reqSubjectId,
        planId: plan.planId,
        billingCycle: reqCycle,
        paymentChannel: channelId,
        currency: quote.currency,
        quoteSnapshotHash: quote.quoteSnapshotHash,
        ackQuotaDecrease: quote.requiresQuotaDecreaseAck ? decision.ack : null,
        idempotencyKey: idemKey,
      );

      if (!_isRequestContextValid(
        seq: seq,
        api: api,
        subjectType: reqSubjectType,
        subjectId: reqSubjectId,
        instanceId: reqInstanceId,
        userId: reqUserId,
        requireBillingCapabilities: true,
      )) {
        return;
      }
      final started = ref
          .read(activeCheckoutProvider.notifier)
          .startCheckout(
            subjectType: reqSubjectType,
            subjectId: reqSubjectId,
            expectedInstanceId: reqInstanceId,
            planName: quote.planName.isNotEmpty
                ? quote.planName
                : plan.displayName,
            amountLabel: amountLabel,
            response: res,
          );
      if (!started) return;

      if (res.checkoutMode != 'qrcode' && res.checkoutUrl.isNotEmpty) {
        final uri = Uri.tryParse(res.checkoutUrl);
        if (uri != null) {
          final launcher = widget.onLaunchExternalUrl;
          unawaited(
            launcher != null
                ? launcher(uri)
                : launchUrl(uri, mode: LaunchMode.externalApplication),
          );
        }
      }

      ref.invalidate(billingSummaryProvider);
    } on ApiProblemException catch (e) {
      if (_isRequestContextValid(
            seq: seq,
            api: api,
            subjectType: reqSubjectType,
            subjectId: reqSubjectId,
            instanceId: reqInstanceId,
            userId: reqUserId,
          ) &&
          mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted && _checkoutSeq == seq) {
        setState(() => _submittingPlanId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final catalog = widget.catalog.valueOrNull;
    final currencies = widget.currencies;
    final effectiveCurrency =
        currencies.any((cur) => cur.code == widget.currency)
        ? widget.currency
        : (currencies.firstOrNull?.code ?? widget.currency);
    final validChannels = (catalog?.channels ?? const <BillingChannelPublic>[])
        .where((ch) => ch.supportedCurrencies.contains(effectiveCurrency))
        .toList();
    final effectiveChannel =
        (_selectedChannel != null &&
            validChannels.any((c) => c.channelId == _selectedChannel))
        ? _selectedChannel!
        : (validChannels.isNotEmpty ? validChannels.first.channelId : '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<String>(
              key: const ValueKey('billing-cycle-switcher'),
              segments: [
                ButtonSegment(
                  value: 'monthly',
                  label: Text(l10n.billingCycleMonthly),
                ),
                ButtonSegment(
                  value: 'yearly',
                  label: Text(l10n.billingCycleYearly),
                ),
              ],
              selected: {_cycle},
              onSelectionChanged: (sel) => setState(() => _cycle = sel.first),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currencies.length > 1)
                  DropdownButton<String>(
                    key: const ValueKey('billing-currency-dropdown'),
                    value: effectiveCurrency,
                    underline: const SizedBox.shrink(),
                    items: currencies
                        .map(
                          (cur) => DropdownMenuItem(
                            value: cur.code,
                            child: Text(
                              '${cur.code} · ${cur.symbol}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (next) {
                      if (next == null) return;
                      setState(() => _selectedChannel = null);
                      widget.onCurrencyChanged(next);
                    },
                  ),
                if (validChannels.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    key: const ValueKey('billing-channel-dropdown'),
                    value: effectiveChannel,
                    underline: const SizedBox.shrink(),
                    items: validChannels
                        .map(
                          (ch) => DropdownMenuItem(
                            value: ch.channelId,
                            child: Text(
                              '${ch.displayName}${ch.environment == 'sandbox' ? l10n.billingSandboxTag : ''}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (next) {
                      if (next == null) return;
                      setState(() => _selectedChannel = next);
                    },
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.catalog.isLoading && catalog == null)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else if (catalog != null)
          LayoutBuilder(
            builder: (context, constraints) {
              final singleCol = constraints.maxWidth < 680;
              final cardWidth = singleCol
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 20) / 3;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: catalog.plans.map((plan) {
                  return SizedBox(
                    width: cardWidth,
                    child: BillingPlanCard(
                      plan: plan,
                      subscription: widget.subscription,
                      cycle: _cycle,
                      currency: effectiveCurrency,
                      currencies: currencies,
                      hasChannel: effectiveChannel.isNotEmpty,
                      checkoutEnabled: widget.checkoutEnabled,
                      isSubmitting: _submittingPlanId == plan.planId,
                      onCheckout: _submittingPlanId != null
                          ? null
                          : () => _handleCheckout(
                              plan: plan,
                              currency: effectiveCurrency,
                              currencies: currencies,
                              channelId: effectiveChannel,
                            ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }
}
