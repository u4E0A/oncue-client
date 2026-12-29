import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_x.dart';
import '../network/sse_client.dart';
import '../theme/oncue_theme.dart';
import '../utils/date_utils.dart';

class OfflineCacheBanner extends StatelessWidget {
  const OfflineCacheBanner({super.key, required this.cachedAt, this.onRetry});

  final DateTime? cachedAt;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final stamp = cachedAt != null
        ? formatShortDateTime(cachedAt, locale: context.appLocale, l10n: l10n)
        : l10n.commonLocalSnapshot;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.warnSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.warnBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 16, color: c.warn),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.commonOfflineCacheBanner(stamp),
              style: TextStyle(
                fontSize: 12,
                fontWeight: OnCueTextStyles.labelWeight,
                color: c.warn,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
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
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: OnCueTextStyles.emphasisWeight,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: c.inkMuted),
          ),
          if (action != null) ...[const SizedBox(height: 14), action!],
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
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.dangerSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.dangerBorder),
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
            label: Text(l10n.commonReload),
          ),
        ],
      ),
    );
  }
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
    final l10n = context.l10n;
    final canTapReconnect =
        onTap != null &&
        (state == SseConnectionState.disconnected ||
            state == SseConnectionState.reconnecting ||
            state == SseConnectionState.rateLimited);
    final (Color dot, String text, String fallbackTip) = switch (state) {
      SseConnectionState.connected => (c.ready, l10n.sseLive, l10n.sseLiveTip),
      SseConnectionState.connecting => (
        c.brand,
        l10n.sseConnecting,
        l10n.sseConnectingTip,
      ),
      SseConnectionState.reconnecting => (
        c.warn,
        canTapReconnect ? l10n.sseReconnectingTap : l10n.sseReconnecting,
        l10n.sseReconnectingTip,
      ),
      SseConnectionState.rateLimited => (
        c.warn,
        l10n.sseRateLimited,
        l10n.sseRateLimitedTip,
      ),
      SseConnectionState.disconnected => (
        c.warn,
        canTapReconnect ? l10n.sseOfflineTap : l10n.sseOffline,
        l10n.sseOfflineTip,
      ),
    };
    final bgColor = canTapReconnect ? c.warnSoft : c.surfaceSubtle;
    final borderColor = canTapReconnect ? c.warnBorder : c.hair;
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
              color:
                  state == SseConnectionState.disconnected && !canTapReconnect
                  ? c.inkFaint
                  : dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: canTapReconnect
                    ? OnCueTextStyles.emphasisWeight
                    : OnCueTextStyles.labelWeight,
                color: textColor,
              ),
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
