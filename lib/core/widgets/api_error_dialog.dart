import 'package:material_ui/material_ui.dart';

import '../l10n/api_problem_localizer.dart';
import '../l10n/l10n_x.dart';
import '../network/api_problem.dart';
import '../theme/oncue_theme.dart';

/// Pure UI dialog rendering RFC 7807 rate, payload, or quota/plan limit
/// problems without coupling `core/` to Riverpod or billing feature providers.
Future<void> showApiErrorDialog({
  required BuildContext context,
  required ApiProblemException error,
  required bool billingEnabled,
  required bool externalCheckoutEnabled,
  VoidCallback? onOpenBilling,
}) async {
  final l10n = context.l10n;
  final message = localizeApiProblem(error, l10n);
  if (!error.isStructuredLimitError) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    return;
  }

  if (error.isRateLimited) {
    if (!context.mounted) return;
    final title = localizedApiProblemTitle(
      error,
      l10n,
      billingEnabled: billingEnabled,
    );
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final c = dialogCtx.oncueColors;
        return AlertDialog(
          key: const ValueKey('rate-limit-dialog'),
          title: Row(
            children: [
              Icon(Icons.schedule_outlined, color: c.warn, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: OnCueTextStyles.headingWeight,
                    color: c.ink,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: TextStyle(fontSize: 13, color: c.inkSec)),
                if (error.isPendingOrderLimit) ...[
                  const SizedBox(height: 10),
                  Text(
                    dialogCtx.l10n.errDialogPendingOrdersNote,
                    style: TextStyle(fontSize: 12, color: c.inkMuted),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(dialogCtx.l10n.commonGotIt),
            ),
          ],
        );
      },
    );
    return;
  }

  if (error.isPayloadTooLarge) {
    if (!context.mounted) return;
    final title = localizedApiProblemTitle(
      error,
      l10n,
      billingEnabled: billingEnabled,
    );
    final sizeSummary = buildPayloadSizeSummary(error, l10n);
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final c = dialogCtx.oncueColors;
        return AlertDialog(
          key: const ValueKey('payload-limit-dialog'),
          title: Row(
            children: [
              Icon(Icons.data_usage_outlined, color: c.warn, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: OnCueTextStyles.headingWeight,
                    color: c.ink,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: TextStyle(fontSize: 13, color: c.inkSec)),
                if (sizeSummary != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    sizeSummary,
                    style: OnCueTextStyles.monoNum(
                      TextStyle(fontSize: 12, color: c.inkMuted),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(dialogCtx.l10n.commonGotIt),
            ),
          ],
        );
      },
    );
    return;
  }

  if (!context.mounted) return;
  final isAi = error.isAiQuotaExceeded;
  final title = localizedApiProblemTitle(
    error,
    l10n,
    billingEnabled: billingEnabled,
  );
  final usageSummary = buildQuotaUsageSummary(error, l10n);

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
                  fontWeight: OnCueTextStyles.headingWeight,
                  color: c.ink,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: TextStyle(fontSize: 13, color: c.inkSec)),
              if (usageSummary != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: c.surfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.hair),
                  ),
                  child: Text(
                    usageSummary,
                    style: OnCueTextStyles.monoNum(
                      TextStyle(fontSize: 12, color: c.inkSec),
                    ),
                  ),
                ),
              ],
              if (billingEnabled && !externalCheckoutEnabled) ...[
                const SizedBox(height: 10),
                Text(
                  dialogCtx.l10n.errDialogWebBillingNote,
                  style: TextStyle(fontSize: 12, color: c.inkMuted),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(dialogCtx.l10n.commonGotIt),
          ),
          if (billingEnabled && onOpenBilling != null)
            FilledButton(
              key: const ValueKey('quota-open-billing-btn'),
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                onOpenBilling();
              },
              child: Text(
                externalCheckoutEnabled
                    ? dialogCtx.l10n.navPlansAndBilling
                    : dialogCtx.l10n.navPlansAndQuota,
              ),
            ),
        ],
      );
    },
  );
}
