import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/network/sse_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/push/push_transport.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';

import 'android_sync_settings.dart';
import 'desktop_tray_settings.dart';

class SyncSettingsCard extends ConsumerStatefulWidget {
  const SyncSettingsCard({super.key});

  @override
  ConsumerState<SyncSettingsCard> createState() => _SyncSettingsCardState();
}

class _SyncSettingsCardState extends ConsumerState<SyncSettingsCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _syncingUnread = false;
  bool _sendingTestNotif = false;

  Future<void> _catchUpNow() async {
    setState(() => _syncingUnread = true);
    try {
      final alerted =
          await (ref.read(manualCatchupRunnerProvider)?.call() ??
              Future<int>.value(0));
      if (mounted) {
        final l10n = context.l10n;
        showOnCueSnackBar(
          context,
          alerted > 0
              ? l10n.settingsSyncCaughtUp(alerted)
              : l10n.settingsSyncNoNew,
        );
      }
    } finally {
      if (mounted) setState(() => _syncingUnread = false);
    }
  }

  Future<void> _sendTestNotification() async {
    setState(() => _sendingTestNotif = true);
    try {
      final ok = await ref.read(reminderServiceProvider).sendTestNotification();
      if (mounted) {
        final l10n = context.l10n;
        showOnCueSnackBar(
          context,
          ok ? l10n.settingsTestNotifSent : l10n.settingsTestNotifFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _sendingTestNotif = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    final caps = ref.watch(
      authControllerProvider.select((s) => s.capabilities),
    );
    final isOfflineSession = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final sseState =
        ref.watch(sseConnectionStateProvider).valueOrNull ??
        SseConnectionState.disconnected;
    final sseNotice = ref.watch(sseStatusNoticeProvider).valueOrNull;
    final lastCatchup = ref.watch(lastCatchupSyncAtProvider);
    final androidKeepAlive = ref.watch(androidKeepAliveServiceProvider);
    final desktopTray = ref.watch(desktopTrayServiceProvider);
    final pushSupported = PushTransport.serverSupportsPushDevices(caps);

    return Card(
      key: const ValueKey('settings-push-keepalive-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.settingsSyncTitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                ),
                SseStatusPill(state: sseState, tooltip: sseNotice),
              ],
            ),
            if (sseState == SseConnectionState.rateLimited) ...[
              const SizedBox(height: 10),
              Container(
                key: const ValueKey('sse-rate-limit-banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: c.warnSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.warn.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule_outlined, size: 16, color: c.warn),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        (sseNotice != null && sseNotice.isNotEmpty)
                            ? sseNotice
                            : l10n.settingsSyncRateLimitedFallback,
                        style: TextStyle(fontSize: 12, color: c.warn),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(sseClientProvider)?.reconnectNow(),
                      child: Text(l10n.settingsSyncReconnectNow),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              lastCatchup != null
                  ? l10n.settingsSyncLastCatchup(
                      formatShortDateTime(lastCatchup, locale: locale),
                    )
                  : l10n.settingsSyncAutoCatchup,
              style: TextStyle(fontSize: 11, color: c.inkMuted),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('settings-catchup-now-btn'),
                  onPressed: (_syncingUnread || isOfflineSession)
                      ? null
                      : _catchUpNow,
                  icon: const Icon(Icons.sync, size: 16),
                  label: Text(
                    _syncingUnread
                        ? l10n.settingsSyncing
                        : l10n.settingsSyncNowBtn,
                  ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('settings-test-notif-btn'),
                  onPressed: _sendingTestNotif ? null : _sendTestNotification,
                  icon: const Icon(
                    Icons.notifications_active_outlined,
                    size: 16,
                  ),
                  label: Text(
                    _sendingTestNotif
                        ? l10n.settingsSending
                        : l10n.settingsTestNotifBtn,
                  ),
                ),
              ],
            ),
            if (androidKeepAlive.isSupported) const AndroidSyncSettings(),
            if (desktopTray.isSupportedPlatform) const DesktopTraySettings(),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) ...[
              const Divider(height: 20),
              Text(
                l10n.settingsIosBgNote,
                style: TextStyle(fontSize: 11, color: c.inkSec),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              pushSupported ? l10n.settingsPushEnabled : l10n.settingsPushLocal,
              style: TextStyle(fontSize: 11, color: c.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
