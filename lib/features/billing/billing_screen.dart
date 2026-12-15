import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../auth/auth_controller.dart';
import '../workspace/shared_widgets.dart';

import 'active_checkout_card.dart';
import 'billing_plan_picker.dart';
import 'billing_providers.dart';
import 'billing_summary_cards.dart';

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key, this.initialOrderId});

  final String? initialOrderId;

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  String? _selectedCurrency;
  @override
  void initState() {
    super.initState();
    final orderId = widget.initialOrderId;
    if (orderId != null && orderId.isNotEmpty) {
      Future.microtask(() async {
        if (!mounted || !ref.read(isBillingEnabledProvider)) return;
        await ref
            .read(activeCheckoutProvider.notifier)
            .checkOrderNow(manual: true, orderIdOverride: orderId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final billingEnabled = ref.watch(isBillingEnabledProvider);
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

    final externalCheckoutEnabled = ref.watch(
      inAppExternalCheckoutEnabledProvider,
    );
    final activeInstance = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final summaryAsync = ref.watch(billingSummaryProvider);
    final catalogAsync = ref.watch(billingPlansProvider(_selectedCurrency));
    final activeCheckout = ref.watch(activeCheckoutProvider);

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
                message: formatFriendlyError(err, fallback: '加载套餐与账单失败，请稍后重试'),
                onRetry: () => ref.invalidate(billingSummaryProvider),
              ),
            ),
          ),
          data: (summary) {
            if (summary == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final catalog = catalogAsync.valueOrNull;
            final currencies = catalog?.enabledCurrencies.isNotEmpty == true
                ? catalog!.enabledCurrencies
                : summary.settings.enabledCurrencies;
            final effectiveCurrency =
                _selectedCurrency ??
                catalog?.defaultCurrency ??
                summary.settings.defaultCurrency;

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
                OnCueContentContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BillingSummaryCard(summary: summary),
                      if (activeCheckout != null &&
                          externalCheckoutEnabled) ...[
                        const SizedBox(height: 14),
                        ActiveCheckoutCard(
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
                                  Icon(
                                    Icons.info_outline,
                                    size: 18,
                                    color: c.brand,
                                  ),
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
                            key: const ValueKey(
                              'billing-pending-orders-notice',
                            ),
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
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.warn,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        BillingPlanPicker(
                          key: const ValueKey('billing-plan-picker'),
                          catalog: catalogAsync,
                          subscription: summary.subscription,
                          currency: effectiveCurrency,
                          currencies: currencies,
                          onCurrencyChanged: (currency) =>
                              setState(() => _selectedCurrency = currency),
                        ),
                      ],

                      // 4. Order History
                      if (summary.orders.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        BillingOrderHistory(
                          orders: summary.orders,
                          currencies: currencies,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
