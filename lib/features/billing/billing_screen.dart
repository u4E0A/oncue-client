import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';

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
    final l10n = context.l10n;
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    if (!billingEnabled) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.settingsBillingTitle)),
        body: Center(
          child: EmptyStateCard(
            icon: Icons.layers_clear_outlined,
            title: l10n.billingDisabledTitle,
            subtitle: l10n.billingDisabledSubtitle,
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
        title: Text(l10n.settingsBillingTitle),
        actions: [
          IconButton(
            tooltip: l10n.billingRefreshTooltip,
            onPressed: () {
              unawaited(ref.read(authControllerProvider.notifier).refresh());
              ref.invalidate(billingSummaryProvider);
              ref.invalidate(billingPlansProvider(_selectedCurrency));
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
        },
        child: summaryAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorRetryCard(
                message: formatLocalizedError(
                  err,
                  l10n,
                  fallback: l10n.billingLoadFailed,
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
                                    l10n.billingReadOnlyTitle,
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
                                '${l10n.billingReadOnlyBody}'
                                '${activeInstance != null ? '\n${l10n.billingReadOnlyServer(activeInstance.baseUrl)}' : ''}',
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
                                    l10n.billingPendingNotice(pendingCount),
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
