import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';

class BillingPlanCard extends StatelessWidget {
  const BillingPlanCard({
    super.key,
    required this.plan,
    required this.subscription,
    required this.cycle,
    required this.currency,
    required this.currencies,
    required this.hasChannel,
    required this.isSubmitting,
    required this.onCheckout,
  });
  final BillingPlan plan;
  final BillingSubscriptionSummary subscription;
  final String cycle;
  final String currency;
  final List<BillingCurrency> currencies;
  final bool hasChannel;
  final bool isSubmitting;
  final VoidCallback? onCheckout;
  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final price = resolvePlanPriceCents(plan, cycle, currency);
    final isCurrent =
        subscription.planId == plan.planId &&
        (subscription.status == 'active' || subscription.status == 'trialing');
    final isDowngradeBlocked = isDowngradeBlockedByActiveSubscription(
      subscription: subscription,
      targetPlan: plan,
    );
    final isFree = price.cents != null && price.cents! <= 0;

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    borderRadius: BorderRadius.circular(6),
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
              style: TextStyle(fontSize: 11, color: c.inkMuted),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            !price.supported || price.cents == null
                ? '该币种未开放'
                : price.cents == 0
                ? formatBillingPrice(0, currency, currencies)
                : '${formatBillingPrice(price.cents!, currency, currencies)} / ${cycle == 'yearly' ? '年' : '月'}',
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
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check, size: 14, color: c.brand),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      feat,
                      style: TextStyle(fontSize: 11, color: c.inkSec),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (isFree)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: c.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                isCurrent ? '当前生效中' : '默认套餐',
                style: TextStyle(fontSize: 12, color: c.inkMuted),
              ),
            )
          else ...[
            FilledButton(
              key: ValueKey('billing-checkout-${plan.planId}'),
              onPressed:
                  (!price.supported ||
                      price.cents == null ||
                      !hasChannel ||
                      isDowngradeBlocked ||
                      isSubmitting)
                  ? null
                  : onCheckout,
              child: Text(
                isSubmitting
                    ? '下单中…'
                    : !hasChannel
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
                style: TextStyle(fontSize: 11, color: c.inkMuted),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
