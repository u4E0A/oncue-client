import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/sse_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/push/push_transport.dart';
import '../../core/realtime/realtime_coordinator.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
import '../workspace/shared_widgets.dart';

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
      final alerted = await ref
          .read(realtimeCoordinatorProvider)
          .catchUpUnread();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              alerted > 0 ? '已补拉并同步 $alerted 条未读通知' : '未读消息已全部同步，暂无漏收提醒',
            ),
          ),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok ? '已发送测试通知，若未弹窗请检查系统通知权限或勿扰/专注模式' : '无法发送系统通知，请检查系统通知权限设置',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sendingTestNotif = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final sseState =
        ref.watch(sseConnectionStateProvider).valueOrNull ??
        SseConnectionState.disconnected;
    final sseNotice = ref.watch(sseStatusNoticeProvider).valueOrNull;
    final lastCatchup = ref.watch(lastCatchupSyncAtProvider);
    final androidKeepAlive = ref.watch(androidKeepAliveServiceProvider);
    final desktopTray = ref.watch(desktopTrayServiceProvider);
    final pushSupported = PushTransport.serverSupportsPushDevices(
      auth.capabilities,
    );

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
                    '消息推送与后台保活',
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
                            : '实时同步连接数已达上限，请关闭多余设备或页面后重试',
                        style: TextStyle(fontSize: 12, color: c.warn),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(sseClientProvider)?.reconnectNow(),
                      child: const Text('立即重连'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              lastCatchup != null
                  ? '上次未读同步：${formatShortDateTime(lastCatchup)}'
                  : '切回前台或恢复网络时自动补拉未读通知',
              style: TextStyle(fontSize: 11, color: c.inkMuted),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('settings-catchup-now-btn'),
                  onPressed: (_syncingUnread || auth.isOfflineSession)
                      ? null
                      : _catchUpNow,
                  icon: const Icon(Icons.sync, size: 16),
                  label: Text(_syncingUnread ? '同步中…' : '立即同步未读消息'),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('settings-test-notif-btn'),
                  onPressed: _sendingTestNotif ? null : _sendTestNotification,
                  icon: const Icon(
                    Icons.notifications_active_outlined,
                    size: 16,
                  ),
                  label: Text(_sendingTestNotif ? '发送中…' : '发送测试通知'),
                ),
              ],
            ),
            if (androidKeepAlive.isSupported) const AndroidSyncSettings(),
            if (desktopTray.isSupportedPlatform) const DesktopTraySettings(),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) ...[
              const Divider(height: 20),
              Text(
                '后台策略：应用切入后台后采用系统日程提醒与定期后台刷新，不保持常驻连接',
                style: TextStyle(fontSize: 11, color: c.inkSec),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              pushSupported ? '当前服务器已启用远程推送通知' : '提醒方式：在线实时同步与系统定时提醒',
              style: TextStyle(fontSize: 11, color: c.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
