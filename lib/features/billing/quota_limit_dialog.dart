import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import 'billing_providers.dart';

String? _buildQuotaUsageSummary(ApiProblemException error) {
  final meta = error.meta;
  if (error.isAiQuotaExceeded) {
    final used = meta['used_today'];
    final limit = meta['daily_limit'];
    final requiredUnits = meta['required_units'];
    if (used is num && limit is num) {
      final base = '今日已用 ${used.toInt()} / ${limit.toInt()} 次';
      if (requiredUnits is num && requiredUnits.toInt() > 1) {
        return '$base · 本次预计消耗 ${requiredUnits.toInt()} 次';
      }
      return base;
    }
    return null;
  }

  switch (error.limitKind) {
    case 'max_storage_bytes':
      final used = meta['used_bytes'];
      final limit = meta['limit'];
      if (used is num && limit is num) {
        return '已用空间 ${formatLimitBytes(used.toInt())} / ${formatLimitBytes(limit.toInt())}';
      }
    case 'max_attachment_bytes':
      final actual = meta['actual_bytes'];
      final limit = meta['limit'];
      if (actual is num && limit is num) {
        return '当前文件 ${formatLimitBytes(actual.toInt())} · 上限 ${formatLimitBytes(limit.toInt())}';
      }
    case 'max_team_members':
      final current = meta['current'];
      final limit = meta['limit'];
      if (current is num && limit is num) {
        return '当前成员 ${current.toInt()} / ${limit.toInt()} 人';
      }
  }
  return null;
}

String? _buildPayloadSizeSummary(ApiProblemException error) {
  if (error.code == 'INPUT_TOO_LARGE') {
    final actualChunks = error.meta['actual_chunks'];
    final maxChunks = error.meta['max_chunks'];
    if (actualChunks is num &&
        actualChunks.toInt() > 0 &&
        maxChunks is num &&
        maxChunks.toInt() > 0) {
      return '当前分段 ${actualChunks.toInt()} 段 · 上限 ${maxChunks.toInt()} 段';
    }
    final actualChars = error.meta['actual_chars'];
    final maxChars = error.meta['max_chars'];
    if (actualChars is num &&
        actualChars.toInt() > 0 &&
        maxChars is num &&
        maxChars.toInt() > 0) {
      return '当前内容 ${actualChars.toInt()} 字 · 上限 ${maxChars.toInt()} 字';
    }
    return null;
  }
  final actual = error.meta['actual_bytes'];
  final maxBytes =
      error.meta['max_file_bytes'] ?? error.meta['max_bytes'];
  if (actual is num &&
      actual.toInt() > 0 &&
      maxBytes is num &&
      maxBytes.toInt() > 0) {
    return '当前大小 ${formatLimitBytes(actual.toInt())} · 上限 ${formatLimitBytes(maxBytes.toInt())}';
  }
  return null;
}

/// Displays a structured dialog for plan/AI quota limits, rate limits (`429`),
/// or payload/attachment size limits (`413`), or a clean SnackBar for other errors.
///
/// Only links to `/billing` when commercial billing is enabled on the connected
/// instance; community/open-source servers remain completely free of billing CTA.
Future<void> showApiErrorOrQuotaDialog({
  required BuildContext context,
  required WidgetRef ref,
  required ApiProblemException error,
}) async {
  if (!error.isStructuredLimitError) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.userMessage)),
    );
    return;
  }

  if (error.isRateLimited) {
    if (!context.mounted) return;
    final title = error.isPendingOrderLimit ? '待支付订单已达上限' : '操作过于频繁';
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
              if (error.isPendingOrderLimit) ...[
                const SizedBox(height: 10),
                Text(
                  '请先完成历史订单中的待支付订单，或等待超时关闭后再发起新订单。',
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
          ],
        );
      },
    );
    return;
  }

  if (error.isPayloadTooLarge) {
    if (!context.mounted) return;
    final title = error.isAttachmentTooLarge
        ? '附件超出大小上限'
        : (error.code == 'PARSER_FILE_TOO_LARGE'
              ? '文件超出解析上限'
              : (error.code == 'INPUT_TOO_LARGE'
                    ? '输入内容超出上限'
                    : '提交内容超出大小上限'));
    final sizeSummary = _buildPayloadSizeSummary(error);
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
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('知道了'),
            ),
          ],
        );
      },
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
      ? '今日 AI 额度已用完'
      : switch (error.limitKind) {
          'max_attachment_bytes' =>
            billingEnabled ? '附件超出当前套餐上限' : '附件超出服务器上限',
          'max_storage_bytes' =>
            billingEnabled ? '附件空间已达当前套餐上限' : '附件空间已达服务器上限',
          'max_team_members' => '工作区成员数已达上限',
          _ => billingEnabled ? '当前套餐额度已达上限' : '当前服务器额度已达上限',
        };
  final usageSummary = _buildQuotaUsageSummary(error);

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
                '你可以在已连接的 OnCue 网页端管理套餐或查看配额',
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
              child: Text(externalCheckoutEnabled ? '套餐与账单' : '查看当前套餐'),
            ),
        ],
      );
    },
  );
}
