import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/workspace_providers.dart';
import 'active_checkout_card.dart';
import 'billing_plan_picker.dart';
import 'billing_providers.dart';
import 'billing_summary_cards.dart';

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key, this.initialOrderId, this.embedded = false});
  final bool embedded;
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

    final subMgmtEnabled = ref.watch(isSubscriptionManagementEnabledProvider);
    final checkoutEnabled = ref.watch(isCheckoutEnabledProvider);
    final externalCheckoutEnabled = ref.watch(
      inAppExternalCheckoutEnabledProvider,
    );
    final activeInstance = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final subject = ref.watch(selectedBillingSubjectProvider);
    final orgsAsync = ref.watch(organizationsProvider);
    final ownerOrgs = (orgsAsync.valueOrNull ?? const <Organization>[])
        .where((o) => o.status == 'active' && o.myRole == 'OWNER')
        .toList();

    ref.listen<AsyncValue<List<Organization>>>(organizationsProvider, (_, next) {
      if (next is! AsyncData<List<Organization>>) return;
      final cur = ref.read(selectedBillingSubjectProvider);
      if (cur.type != 'organization' || cur.orgId == null) return;
      final eligible = next.value.any(
        (o) => o.orgId == cur.orgId && o.status == 'active' && o.myRole == 'OWNER',
      );
      if (!eligible) {
        ref.read(selectedBillingSubjectProvider.notifier).selectPersonal();
      }
    });
    if (orgsAsync is AsyncData<List<Organization>> &&
        subject.type == 'organization' &&
        subject.orgId != null &&
        !ownerOrgs.any((o) => o.orgId == subject.orgId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final cur = ref.read(selectedBillingSubjectProvider);
        if (cur.type == 'organization' && cur.orgId == subject.orgId) {
          ref.read(selectedBillingSubjectProvider.notifier).selectPersonal();
        }
      });
    }

    final summaryAsync = ref.watch(billingSummaryProvider);
    final plansQuery = (
      currency: _selectedCurrency,
      subjectType: subject.type,
    );
    final catalogAsync = subMgmtEnabled
        ? ref.watch(billingPlansProvider(plansQuery))
        : const AsyncValue<BillingPlansResponse?>.data(null);
    final activeCheckout = ref.watch(activeCheckoutProvider);
    final showSubjectSwitcher =
        ownerOrgs.isNotEmpty || subject.type == 'organization';

    Widget buildSubjectSwitcher() => Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.billingSubjectLabel,
          style: OnCueTextStyles.bodyMuted(c),
        ),
        ChoiceChip(
          key: const ValueKey('billing-subject-user'),
          label: Text(l10n.billingSubjectPersonal),
          selected: subject.type == 'user',
          onSelected: (_) => ref
              .read(selectedBillingSubjectProvider.notifier)
              .selectPersonal(),
        ),
        for (final org in ownerOrgs)
          ChoiceChip(
            key: ValueKey('billing-subject-${org.orgId}'),
            label: Text(org.name),
            selected:
                subject.type == 'organization' && subject.orgId == org.orgId,
            onSelected: (_) => ref
                .read(selectedBillingSubjectProvider.notifier)
                .selectOrganization(org.orgId),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        toolbarHeight: widget.embedded ? 40 : null,
        title: Text(l10n.settingsBillingTitle),
        actions: [
          IconButton(
            tooltip: l10n.billingRefreshTooltip,
            onPressed: () {
              unawaited(ref.read(authControllerProvider.notifier).refresh());
              ref.invalidate(organizationsProvider);
              ref.invalidate(billingSummaryProvider);
              if (subMgmtEnabled) {
                ref.invalidate(billingPlansProvider(plansQuery));
              }
            },
            icon: const Icon(Icons.refresh, size: 20),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(authControllerProvider.notifier).refresh();
          if (!mounted) return;
          ref.invalidate(organizationsProvider);
          ref.invalidate(billingSummaryProvider);
          if (subMgmtEnabled) {
            ref.invalidate(billingPlansProvider(plansQuery));
          }
        },
        child: summaryAsync.when(
          loading: () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showSubjectSwitcher)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: OnCueContentContainer(child: buildSubjectSwitcher()),
                ),
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
          error: (err, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
            children: [
              OnCueContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showSubjectSwitcher) ...[
                      buildSubjectSwitcher(),
                      const SizedBox(height: 16),
                    ],
                    ErrorRetryCard(
                      message: formatLocalizedError(
                        err,
                        l10n,
                        fallback: l10n.billingLoadFailed,
                      ),
                      onRetry: () {
                        ref.invalidate(organizationsProvider);
                        ref.invalidate(billingSummaryProvider);
                      },
                    ),
                    if (subject.type == 'organization') ...[
                      const SizedBox(height: 12),
                      Center(
                        child: OutlinedButton.icon(
                          key: const ValueKey('billing-fallback-personal-btn'),
                          onPressed: () => ref
                              .read(selectedBillingSubjectProvider.notifier)
                              .selectPersonal(),
                          icon: const Icon(Icons.person_outline, size: 16),
                          label: Text(l10n.billingSwitchToPersonal),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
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
                summary.settings.defaultCurrency ??
                (currencies.isNotEmpty ? currencies.first.code : 'CNY');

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
                      if (showSubjectSwitcher) ...[
                        buildSubjectSwitcher(),
                        const SizedBox(height: 12),
                      ],
                      BillingSummaryCard(summary: summary),
                      if (!subMgmtEnabled) ...[
                        const SizedBox(height: 14),
                        OnCueBanner(
                          key: const ValueKey('billing-free-hosted-notice'),
                          icon: Icons.info_outline,
                          tone: OnCueBannerTone.brand,
                          message:
                              '${l10n.billingFreeHostedTitle} · ${l10n.billingFreeHostedBody}',
                        ),
                      ] else ...[
                        if (activeCheckout != null &&
                            activeCheckout.subjectType == subject.type &&
                            activeCheckout.subjectId == subject.orgId &&
                            externalCheckoutEnabled) ...[
                          const SizedBox(height: 14),
                          ActiveCheckoutCard(
                            checkout: activeCheckout,
                            onRefresh: () => ref
                                .read(activeCheckoutProvider.notifier)
                                .checkOrderNow(manual: true),
                            onClose: () => ref
                                .read(activeCheckoutProvider.notifier)
                                .clear(),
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
                                      style: OnCueTextStyles.sectionTitle(c),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${l10n.billingReadOnlyBody}'
                                  '${activeInstance != null ? '\n${l10n.billingReadOnlyServer(activeInstance.baseUrl)}' : ''}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.inkSec,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          if (!checkoutEnabled) ...[
                            OnCueBanner(
                              key: const ValueKey(
                                'billing-checkout-paused-notice',
                              ),
                              icon: Icons.pause_circle_outline,
                              tone: OnCueBannerTone.warn,
                              message:
                                  '${l10n.billingCheckoutPausedTitle} · ${l10n.billingCheckoutPausedBody}',
                            ),
                            const SizedBox(height: 12),
                          ],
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
                            subjectType: subject.type,
                            subjectId: subject.orgId,
                            checkoutEnabled: checkoutEnabled,
                            currency: effectiveCurrency,
                            currencies: currencies,
                            onCurrencyChanged: (currency) =>
                                setState(() => _selectedCurrency = currency),
                          ),
                        ],
                        if (summary.orders.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          BillingOrderHistory(
                            orders: summary.orders,
                            currencies: currencies,
                          ),
                        ],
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
