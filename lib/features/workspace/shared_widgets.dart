import 'package:material_ui/material_ui.dart';

import '../../core/network/sse_client.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class OfflineCacheBanner extends StatelessWidget {
  const OfflineCacheBanner({
    super.key,
    required this.cachedAt,
    this.onRetry,
  });

  final DateTime? cachedAt;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final stamp = cachedAt != null ? formatShortDateTime(cachedAt) : '本地快照';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.warnSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.warn.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 16, color: c.warn),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '离线只读缓存（快照：$stamp）· 写操作暂不可用',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.warn,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('重试'),
            ),
        ],
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.hair),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: c.surfaceSubtle,
            child: Icon(icon, size: 22, color: c.inkMuted),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: c.inkMuted),
          ),
          if (action != null) ...[
            const SizedBox(height: 14),
            action!,
          ],
        ],
      ),
    );
  }
}

class ErrorRetryCard extends StatelessWidget {
  const ErrorRetryCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.dangerSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.danger.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: c.danger, size: 24),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.danger),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('重新加载'),
          ),
        ],
      ),
    );
  }
}

class OnCueContentContainer extends StatelessWidget {
  const OnCueContentContainer({
    super.key,
    required this.child,
    this.maxWidth = 980,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = '确认',
  String cancelLabel = '取消',
  bool destructive = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final c = ctx.oncueColors;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: c.danger)
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return ok == true;
}

class SseStatusPill extends StatelessWidget {
  const SseStatusPill({
    super.key,
    required this.state,
    this.tooltip,
    this.onTap,
  });

  final SseConnectionState state;
  final String? tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final canTapReconnect =
        onTap != null &&
        (state == SseConnectionState.disconnected ||
            state == SseConnectionState.reconnecting ||
            state == SseConnectionState.rateLimited);
    final (Color dot, String text, String fallbackTip) = switch (state) {
      SseConnectionState.connected => (c.ready, '实时同步', '实时同步连接正常'),
      SseConnectionState.connecting => (c.brand, '连接中', '正在建立实时同步连接'),
      SseConnectionState.reconnecting => (
        c.warn,
        canTapReconnect ? '重连中 · 重试' : '重连中',
        '正在重新连接实时同步，点击立即重连',
      ),
      SseConnectionState.rateLimited => (
        c.warn,
        '连接达上限',
        '实时同步连接数已达上限，请关闭多余设备或页面后点击重连',
      ),
      SseConnectionState.disconnected => (
        c.warn,
        canTapReconnect ? '离线 · 重连' : '离线',
        '当前处于离线状态，点击尝试重连',
      ),
    };
    final bgColor = canTapReconnect ? c.warnSoft : c.surfaceSubtle;
    final borderColor = canTapReconnect
        ? c.warn.withValues(alpha: 0.35)
        : c.hair;
    final textColor = canTapReconnect ? c.warn : c.inkSec;
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: state == SseConnectionState.disconnected && !canTapReconnect
                  ? c.inkFaint
                  : dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: canTapReconnect ? FontWeight.w600 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
    return Tooltip(
      message: (tooltip != null && tooltip!.isNotEmpty)
          ? tooltip!
          : fallbackTip,
      child: canTapReconnect
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('sse-status-reconnect-btn'),
                borderRadius: BorderRadius.circular(99),
                onTap: onTap,
                child: content,
              ),
            )
          : content,
    );
  }
}
