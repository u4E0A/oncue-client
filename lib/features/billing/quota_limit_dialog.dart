import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import 'billing_providers.dart';

/// Displays either a structured upgrade/limit dialog for `403 PLAN_LIMIT_EXCEEDED`
/// / `429 AI_QUOTA_EXCEEDED` (linking to `/billing` ONLY if commercial billing
/// is enabled on the connected instance), or a clean SnackBar for other errors.
Future<void> showApiErrorOrQuotaDialog({
  required BuildContext context,
  required WidgetRef ref,
  required ApiProblemException error,
}) async {
  if (!error.isQuotaOrPlanError) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.userMessage)),
    );
    return;
  }

  final billingEnabled = ref.read(isBillingEnabledProvider);
  final externalCheckoutEnabled = ref.read(
    inAppExternalCheckoutEnabledProvider,
  );
  if (!context.mounted) return;

  final isAi = error.isAiQuotaExceeded;
  final title = isAi
      ? '今日 AI 编排次数已用完'
      : (billingEnabled ? '当前套餐额度已达上限' : '当前实例额度已达上限');

  await showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      final c = dialogCtx.oncueColors;
      return AlertDialog(
        title: Row(
          children: [
            Icon(
              isAi ? Icons.auto_awesome_outlined : Icons.lock_outline,
              color: c.warn,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              error.userMessage,
              style: TextStyle(fontSize: 13, color: c.inkSec),
            ),
            if (billingEnabled && !externalCheckoutEnabled) ...[
              const SizedBox(height: 10),
              Text(
                '您可以在已连接的 OnCue Web 控制台管理订阅或提升配额。',
                style: TextStyle(fontSize: 12, color: c.inkMuted),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('知道了'),
          ),
          if (billingEnabled)
            FilledButton(
              key: const ValueKey('quota-open-billing-btn'),
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                context.push('/billing');
              },
              child: Text(externalCheckoutEnabled ? '查看套餐与账单' : '查看当前方案'),
            ),
        ],
      );
    },
  );
}
