import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';

import 'billing_providers.dart';
import 'qr_code_widget.dart';

class ActiveCheckoutCard extends StatelessWidget {
  const ActiveCheckoutCard({
    super.key,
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
    final l10n = context.l10n;
    final res = checkout.response;
    final statusLabel = checkout.deferredConflict
        ? l10n.orderStatusDeferredConflict
        : localizedOrderStatusLabel(checkout.orderStatus, l10n);
    final isWarn = checkout.deferredConflict;
    final cardBg = isWarn
        ? c.warnSoft
        : (checkout.paid ? c.readySoft : c.brandSoft);
    final cardBorder = isWarn
        ? c.warn
        : (checkout.paid ? c.ready : c.brandBorder);
    final cardAccent = isWarn ? c.warn : (checkout.paid ? c.ready : c.brand);

    return Container(
      key: const ValueKey('billing-active-checkout-card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isWarn
                    ? Icons.warning_amber_rounded
                    : checkout.paid
                    ? Icons.check_circle_outline
                    : (res.checkoutMode == 'qrcode'
                          ? Icons.qr_code_2
                          : Icons.credit_card),
                size: 18,
                color: cardAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isWarn
                          ? l10n.billingCheckoutDeferredTitle(checkout.planName)
                          : checkout.paid
                          ? l10n.billingCheckoutPaidTitle(checkout.planName)
                          : l10n.billingCheckoutTitle(
                              statusLabel,
                              checkout.planName,
                              checkout.amountLabel,
                            ),
                      style: OnCueTextStyles.sectionTitle(c),
                    ),
                    Text(
                      l10n.billingCheckoutOrderLine(
                        checkout.orderId,
                        statusLabel,
                      ),
                      style: OnCueTextStyles.monoNum(
                        TextStyle(fontSize: 11, color: c.inkMuted),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: onClose, child: Text(l10n.commonClose)),
            ],
          ),
          if (checkout.statusMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              checkout.statusMessage!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: OnCueTextStyles.emphasisWeight,
                color: isWarn
                    ? c.warn
                    : (checkout.paid ? c.ready : c.brandHover),
              ),
            ),
          ],
          if (!checkout.isTerminal) ...[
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
                        l10n.billingQrHint,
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
                            label: Text(
                              checkout.checking
                                  ? l10n.billingChecking
                                  : l10n.billingRefreshPayment,
                            ),
                          ),
                          if (res.checkoutUrl.isNotEmpty)
                            TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: res.checkoutUrl),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.billingCopiedCode),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.copy, size: 14),
                              label: Text(l10n.billingCopyCode),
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
                    label: Text(l10n.billingOpenCheckout),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('billing-refresh-order-btn'),
                    onPressed: checkout.checking ? null : onRefresh,
                    icon: const Icon(Icons.refresh, size: 15),
                    label: Text(
                      checkout.checking
                          ? l10n.billingChecking
                          : l10n.billingRefreshAfterPaid,
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
