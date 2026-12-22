import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';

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

class BillingSummaryCard extends StatelessWidget {
  const BillingSummaryCard({super.key, required this.summary});
  final BillingUserSummary summary;
  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final ent = summary.entitlement;
    final sub = summary.subscription;

    return Container(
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
              final tileWidth = (constraints.maxWidth - (cols - 1) * 8) / cols;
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
    );
  }
}

class BillingOrderHistory extends StatelessWidget {
  const BillingOrderHistory({
    super.key,
    required this.orders,
    required this.currencies,
  });
  final List<BillingOrderItem> orders;
  final List<BillingCurrency> currencies;
  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '历史订单（${orders.length}）',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 8),
            ...orders.map(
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
                      formatBillingPrice(o.amountCents, o.currency, currencies),
                      style: OnCueTextStyles.monoNum(
                        TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                    ),
                    Text(
                      o.refundedAmountCents > 0
                          ? '${orderStatusLabel(o.status)} · 已退 ${formatBillingPrice(o.refundedAmountCents, o.currency, currencies)}'
                          : orderStatusLabel(o.status),
                      style: TextStyle(
                        fontSize: 10,
                        color: o.refundedAmountCents > 0
                            ? c.warn
                            : (o.status == 'paid' ? c.ready : c.inkMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
