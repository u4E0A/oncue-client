import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
import '../workspace/shared_widgets.dart';
import 'billing_providers.dart';
import 'qr_code_widget.dart';
import 'quota_limit_dialog.dart';

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key, this.initialOrderId});

  final String? initialOrderId;

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  static const _uuid = Uuid();

  String _cycle = 'monthly';
  String? _selectedCurrency;
  String? _selectedChannel;
  String? _submittingPlanId;

  @override
  void initState() {
    super.initState();
    final orderId = widget.initialOrderId;
    if (orderId != null && orderId.isNotEmpty) {
      Future.microtask(() async {
        await ref
            .read(activeCheckoutProvider.notifier)
            .checkOrderNow(manual: true, orderIdOverride: orderId);
      });
    }
  }

  String _subscriptionStatusLabel(String status) {
    return switch (status) {
      'active' => '生效中',
      'past_due' => '宽限期',
      'expired' => '已过期（当前为免费版）',
      'trialing' => '试用中',
      'canceled' => '已取消',
      _ => '免费版',
    };
  }

  Future<void> _handleCheckout({
    required BillingPlan plan,
    required String currency,
    required List<BillingCurrency> currencies,
    required String channelId,
  }) async {
    final price = resolvePlanPriceCents(plan, _cycle, currency);
    final cents = price.cents;
    if (!price.supported || cents == null || cents <= 0) return;
    if (channelId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('当前币种暂不支持在线支付，请联系管理员'),
        ),
      );
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;

    final planName = plan.displayName;
    final amountLabel = formatBillingPrice(cents, currency, currencies);
    final idemKey =
        'chk_${plan.planId}_${_cycle}_${currency}_${_uuid.v4().substring(0, 8)}';

    setState(() => _submittingPlanId = plan.planId);
    try {
      final res = await api.billingCheckout(
        planId: plan.planId,
        billingCycle: _cycle,
        paymentChannel: channelId,
        currency: currency,
        idempotencyKey: idemKey,
      );
      ref
          .read(activeCheckoutProvider.notifier)
          .startCheckout(
            planName: planName,
            amountLabel: amountLabel,
            response: res,
          );

      if (res.checkoutMode != 'qrcode' && res.checkoutUrl.isNotEmpty) {
        final uri = Uri.tryParse(res.checkoutUrl);
        if (uri != null) {
          unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
        }
      }

      ref.invalidate(billingSummaryProvider);
      ref.invalidate(billingOrdersProvider);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _submittingPlanId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final externalCheckoutEnabled = ref.watch(
      inAppExternalCheckoutEnabledProvider,
    );
    final activeInstance = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final summaryAsync = ref.watch(billingSummaryProvider);
    final catalogAsync = ref.watch(billingPlansProvider(_selectedCurrency));
    final activeCheckout = ref.watch(activeCheckoutProvider);

    if (!billingEnabled) {
      return Scaffold(
        appBar: AppBar(title: const Text('套餐与账单')),
        body: const Center(
          child: EmptyStateCard(
            icon: Icons.layers_clear_outlined,
            title: '当前未启用计费功能',
            subtitle: '该 OnCue 服务器未开启套餐计费，所有标准协作功能均可直接使用',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('套餐与账单'),
        actions: [
          IconButton(
            tooltip: '刷新状态',
            onPressed: () {
              unawaited(ref.read(authControllerProvider.notifier).refresh());
              ref.invalidate(billingSummaryProvider);
              ref.invalidate(billingPlansProvider(_selectedCurrency));
              ref.invalidate(billingOrdersProvider);
            },
            icon: const Icon(Icons.refresh, size: 20),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(authControllerProvider.notifier).refresh();
          ref.invalidate(billingSummaryProvider);
          ref.invalidate(billingPlansProvider(_selectedCurrency));
          ref.invalidate(billingOrdersProvider);
        },
        child: summaryAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorRetryCard(
                message: formatFriendlyError(
                  err,
                  fallback: '加载套餐与账单失败，请稍后重试',
                ),
                onRetry: () => ref.invalidate(billingSummaryProvider),
              ),
            ),
          ),
          data: (summary) {
            if (summary == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final catalog = catalogAsync.valueOrNull;
            final currencies =
                catalog?.enabledCurrencies.isNotEmpty == true
                ? catalog!.enabledCurrencies
                : summary.settings.enabledCurrencies;
            final effectiveCurrency =
                _selectedCurrency ??
                catalog?.defaultCurrency ??
                summary.settings.defaultCurrency;

            final validChannels = (catalog?.channels ?? const <BillingChannelPublic>[])
                .where(
                  (ch) => ch.supportedCurrencies.contains(effectiveCurrency),
                )
                .toList();
            final effectiveChannel =
                (_selectedChannel != null &&
                    validChannels.any((c) => c.channelId == _selectedChannel))
                ? _selectedChannel!
                : (validChannels.isNotEmpty
                      ? validChannels.first.channelId
                      : '');

            final ent = summary.entitlement;
            final sub = summary.subscription;
            final nowUtc = DateTime.now().toUtc();
            final pendingCount = summary.orders
                .where(
                  (o) =>
                      o.status == 'pending' &&
                      (o.expiresAt == null ||
                          o.expiresAt!.toUtc().isAfter(nowUtc)),
                )
                .length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
              children: [
                // 1. Current Subscription & Quota KPIs
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.hairStrong),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            ent.planName ?? '当前套餐',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: c.ink,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.brandSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _subscriptionStatusLabel(sub.status),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: c.brand,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (sub.currentPeriodEnd != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '有效期至 ${formatShortDateTime(sub.currentPeriodEnd)}',
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 12, color: c.inkMuted),
                          ),
                        ),
                      ],
                      if (summary.settings.contactEmail.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          '账单咨询：${summary.settings.contactEmail}',
                          style: TextStyle(fontSize: 11, color: c.inkMuted),
                        ),
                      ],
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 560 ? 4 : 2;
                          final tileWidth =
                              (constraints.maxWidth - (cols - 1) * 8) / cols;
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _QuotaStatCard(
                                width: tileWidth,
                                label: '今日 AI 额度',
                                value: ent.dailyAiLimit != null
                                    ? '${ent.usedAiToday} / ${ent.dailyAiLimit}'
                                    : '${ent.usedAiToday} / 不限',
                              ),
                              _QuotaStatCard(
                                width: tileWidth,
                                label: '单工作区成员上限',
                                value: ent.maxTeamMembers != null
                                    ? '${ent.maxTeamMembers} 人'
                                    : '不限',
                              ),
                              _QuotaStatCard(
                                width: tileWidth,
                                label: '单附件上限',
                                value: ent.maxAttachmentBytes != null
                                    ? formatBytes(ent.maxAttachmentBytes!)
                                    : '不限',
                              ),
                              _QuotaStatCard(
                                width: tileWidth,
                                label: '已用附件空间',
                                value: ent.maxStorageBytes != null
                                    ? '${formatBytes(ent.usedStorageBytes)} / ${formatBytes(ent.maxStorageBytes!)}'
                                    : '${formatBytes(ent.usedStorageBytes)} / 不限',
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // 2. Active Checkout Banner (QR Code / Redirect)
                if (activeCheckout != null && externalCheckoutEnabled) ...[
                  const SizedBox(height: 14),
                  _ActiveCheckoutCard(
                    checkout: activeCheckout,
                    onRefresh: () => ref
                        .read(activeCheckoutProvider.notifier)
                        .checkOrderNow(manual: true),
                    onClose: () =>
                        ref.read(activeCheckoutProvider.notifier).clear(),
                    onOpenUrl: (url) async {
                      final uri = Uri.tryParse(url);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                  ),
                ],

                // 3. iOS App Store Compliance Read-Only Notice OR Full Checkout Flow
                const SizedBox(height: 16),
                if (!externalCheckoutEnabled)
                  Container(
                    key: const ValueKey('billing-ios-readonly-notice'),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.hair),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, size: 18, color: c.brand),
                            const SizedBox(width: 8),
                            Text(
                              '套餐与配额说明',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '当前客户端仅展示账号现有套餐与实时配额。如需变更套餐、调整周期或获取账单，请用网页浏览器访问所连服务器的「设置 → 套餐与账单」'
                          '${activeInstance != null ? '\n当前服务器：${activeInstance.baseUrl}' : ''}',
                          style: TextStyle(fontSize: 12, color: c.inkSec),
                        ),
                      ],
                    ),
                  )
                else ...[
                  if (pendingCount >= 3) ...[
                    Container(
                      key: const ValueKey('billing-pending-orders-notice'),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.warnSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: c.warn.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 16,
                            color: c.warn,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '当前有 $pendingCount 笔待支付订单，请先完成现有支付或等待超时后再新建（上限 5 笔）',
                              style: TextStyle(fontSize: 12, color: c.warn),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // Cycle + Currency + Channel Controls
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<String>(
                        key: const ValueKey('billing-cycle-switcher'),
                        segments: const [
                          ButtonSegment(value: 'monthly', label: Text('按月')),
                          ButtonSegment(value: 'yearly', label: Text('按年')),
                        ],
                        selected: {_cycle},
                        onSelectionChanged: (sel) =>
                            setState(() => _cycle = sel.first),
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
                                setState(() {
                                  _selectedCurrency = next;
                                  _selectedChannel = null;
                                });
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
                                        '${ch.displayName}${ch.environment == 'sandbox' ? ' (测试)' : ''}',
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
                  if (catalogAsync.isLoading && catalog == null)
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
                            final price = resolvePlanPriceCents(
                              plan,
                              _cycle,
                              effectiveCurrency,
                            );
                            final isCurrent =
                                sub.planId == plan.planId &&
                                (sub.status == 'active' ||
                                    sub.status == 'trialing');
                            final isDowngradeBlocked =
                                isDowngradeBlockedByActiveSubscription(
                                  subscription: sub,
                                  targetPlan: plan,
                                );
                            final isFree =
                                price.cents != null && price.cents! <= 0;
                            final isSubmitting =
                                _submittingPlanId == plan.planId;
                            return SizedBox(
                              width: cardWidth,
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isCurrent ? c.brandSoft : c.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isCurrent ? c.brand : c.hair,
                                    width: isCurrent ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            plan.displayName,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: c.ink,
                                            ),
                                          ),
                                        ),
                                        if (isCurrent)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: c.brand,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              '当前套餐',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (plan.description.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        plan.description,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: c.inkMuted,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Text(
                                      !price.supported || price.cents == null
                                          ? '该币种未开放'
                                          : price.cents == 0
                                          ? formatBillingPrice(
                                              0,
                                              effectiveCurrency,
                                              currencies,
                                            )
                                          : '${formatBillingPrice(price.cents!, effectiveCurrency, currencies)} / ${_cycle == 'yearly' ? '年' : '月'}',
                                      style: OnCueTextStyles.monoNum(
                                        TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: c.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    ...plan.features.map(
                                      (feat) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.check,
                                              size: 14,
                                              color: c.brand,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                feat,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: c.inkSec,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    if (isFree)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: c.surfaceSubtle,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          isCurrent ? '当前生效中' : '默认套餐',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      )
                                    else ...[
                                      FilledButton(
                                        key: ValueKey(
                                          'billing-checkout-${plan.planId}',
                                        ),
                                        onPressed:
                                            (!price.supported ||
                                                price.cents == null ||
                                                effectiveChannel.isEmpty ||
                                                isDowngradeBlocked ||
                                                isSubmitting)
                                            ? null
                                            : () => _handleCheckout(
                                                plan: plan,
                                                currency: effectiveCurrency,
                                                currencies: currencies,
                                                channelId: effectiveChannel,
                                              ),
                                        child: Text(
                                          isSubmitting
                                              ? '下单中…'
                                              : effectiveChannel.isEmpty
                                              ? '暂未开通在线支付'
                                              : isDowngradeBlocked
                                              ? '高阶套餐未到期'
                                              : isCurrent
                                              ? '续费套餐'
                                              : '立即开通',
                                        ),
                                      ),
                                      if (isDowngradeBlocked) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          '当前高阶套餐未到期，暂不支持直接降级',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                ],

                // 4. Order History
                if (summary.orders.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '历史订单（${summary.orders.length}）',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...summary.orders.map(
                            (o) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${o.planNameSnapshot} · ${o.billingCycle == 'yearly' ? '按年' : '按月'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: c.ink,
                                ),
                              ),
                              subtitle: Text(
                                '${o.orderId} · ${formatShortDateTime(o.createdAt)}',
                                style: OnCueTextStyles.monoNum(
                                  TextStyle(fontSize: 11, color: c.inkMuted),
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatBillingPrice(
                                      o.amountCents,
                                      o.currency,
                                      currencies,
                                    ),
                                    style: OnCueTextStyles.monoNum(
                                      TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: c.ink,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    orderStatusLabel(o.status),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: o.status == 'paid'
                                          ? c.ready
                                          : c.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QuotaStatCard extends StatelessWidget {
  const _QuotaStatCard({
    required this.width,
    required this.label,
    required this.value,
  });

  final double width;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: c.surfaceSubtle,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.hair),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: c.inkMuted)),
            const SizedBox(height: 3),
            Text(
              value,
              style: OnCueTextStyles.monoNum(
                TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveCheckoutCard extends StatelessWidget {
  const _ActiveCheckoutCard({
    required this.checkout,
    required this.onRefresh,
    required this.onClose,
    required this.onOpenUrl,
  });

  final ActiveCheckoutState checkout;
  final Future<void> Function() onRefresh;
  final VoidCallback onClose;
  final Future<void> Function(String url) onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final res = checkout.response;

    return Container(
      key: const ValueKey('billing-active-checkout-card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: checkout.paid ? c.readySoft : c.brandSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: checkout.paid ? c.ready : c.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                checkout.paid
                    ? Icons.check_circle_outline
                    : (res.checkoutMode == 'qrcode'
                          ? Icons.qr_code_2
                          : Icons.credit_card),
                size: 18,
                color: checkout.paid ? c.ready : c.brand,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      checkout.paid
                          ? '支付成功 · ${checkout.planName}'
                          : '待支付 · ${checkout.planName}（${checkout.amountLabel}）',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.ink,
                      ),
                    ),
                    Text(
                      '订单号：${checkout.orderId} · ${orderStatusLabel(checkout.orderStatus)}',
                      style: OnCueTextStyles.monoNum(
                        TextStyle(fontSize: 11, color: c.inkMuted),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: onClose, child: const Text('关闭')),
            ],
          ),
          if (checkout.statusMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              checkout.statusMessage!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: checkout.paid ? c.ready : c.brandHover,
              ),
            ),
          ],
          if (!checkout.paid) ...[
            const SizedBox(height: 12),
            if (res.checkoutMode == 'qrcode')
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  QrCodeDisplay(
                    qrCodeUrl: res.qrCodeUrl,
                    rawPayloadUrl: res.checkoutUrl,
                    expiresAt: res.expiresAt,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '请使用对应应用扫码支付，页面将自动更新状态',
                        style: TextStyle(fontSize: 12, color: c.inkSec),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('billing-refresh-order-btn'),
                            onPressed: checkout.checking ? null : onRefresh,
                            icon: const Icon(Icons.refresh, size: 15),
                            label: Text(checkout.checking ? '查询中…' : '刷新支付状态'),
                          ),
                          if (res.checkoutUrl.isNotEmpty)
                            TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: res.checkoutUrl),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('已复制支付链接')),
                                );
                              },
                              icon: const Icon(Icons.copy, size: 14),
                              label: const Text('复制支付码'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('billing-open-url-btn'),
                    onPressed: res.checkoutUrl.isEmpty
                        ? null
                        : () => onOpenUrl(res.checkoutUrl),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('前往支付收银台'),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('billing-refresh-order-btn'),
                    onPressed: checkout.checking ? null : onRefresh,
                    icon: const Icon(Icons.refresh, size: 15),
                    label: Text(checkout.checking ? '查询中…' : '已完成支付？刷新状态'),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
