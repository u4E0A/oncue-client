import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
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
                          : '${orderStatusLabel(checkout.orderStatus)} · ${checkout.planName}（${checkout.amountLabel}）',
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
