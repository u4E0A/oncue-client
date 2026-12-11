import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/sse_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/push/push_transport.dart';
import '../../core/realtime/realtime_coordinator.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

final sessionsProvider = FutureProvider<List<AuthSessionInfo>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  final api = ref.watch(apiClientProvider);
  if (!auth.isAuthenticated || api == null) return const <AuthSessionInfo>[];
  return api.listSessions();
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _savingPrefs = false;
  bool _syncingUnread = false;
  bool _sendingTestNotif = false;
  bool _androidFgSync = false;
  bool _androidWorkManager = true;
  bool _desktopMinToTray = true;
  bool _desktopAutostart = false;
  bool _ignoringBatteryOpt = false;
  bool _exactAlarmAllowed = true;

  @override
  void initState() {
    super.initState();
    final store = ref.read(instanceRegistryStoreProvider);
    _androidFgSync = store.loadAndroidForegroundSyncEnabled();
    _androidWorkManager = store.loadAndroidPeriodicCatchupEnabled();
    _desktopMinToTray = store.loadDesktopMinimizeToTray();
    _desktopAutostart = store.loadDesktopAutostartEnabled();
    Future.microtask(_loadPlatformStatus);
  }

  Future<void> _loadPlatformStatus() async {
    final android = ref.read(androidKeepAliveServiceProvider);
    final reminders = ref.read(reminderServiceProvider);
    final exact = await reminders.canScheduleExactAlarms();
    var battery = false;
    var fgRunning = _androidFgSync;
    if (android.isSupported) {
      final st = await android.loadStatus();
      battery = st.ignoringBatteryOptimizations;
      fgRunning = st.foregroundSyncRunning || _androidFgSync;
    }
    if (!mounted) return;
    setState(() {
      _exactAlarmAllowed = exact;
      _ignoringBatteryOpt = battery;
      _androidFgSync = fgRunning;
    });
  }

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
      final ok = await ref
          .read(reminderServiceProvider)
          .sendTestNotification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? '已发送测试通知，若未弹窗请检查系统通知权限或勿扰/专注模式'
                  : '无法发送系统通知，请检查系统通知权限设置',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sendingTestNotif = false);
    }
  }

  Future<void> _updateDueSoon(int minutes) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _savingPrefs = true);
    try {
      final updatedUser = await api.patchPreferences({
        'due_soon_minutes': minutes,
      });
      ref.read(authControllerProvider.notifier).updateUser(updatedUser);
      final sched = ref.read(myScheduleProvider).valueOrNull?.data;
      if (sched != null) {
        await ref
            .read(reminderServiceProvider)
            .syncDueReminders(
              [...sched.scheduledTasks, ...sched.flexTasks],
              dueSoonMinutes: updatedUser.preferences.dueSoonMinutes,
            );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('提醒提前量已保存并同步本地日程提醒')),
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _savingPrefs = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final active = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final themeMode = ref.watch(themeModeProvider);
    final sessionsAsync = ref.watch(sessionsProvider);
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final externalCheckoutEnabled = ref.watch(
      inAppExternalCheckoutEnabledProvider,
    );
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
    final dueSoon = user?.preferences.dueSoonMinutes ?? 120;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
      children: [
        if (user != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: c.ink,
                    child: Text(
                      user.displayName.isNotEmpty
                          ? user.displayName.substring(0, 1)
                          : 'U',
                      style: TextStyle(
                        color: c.surface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        Text(
                          '@${user.username}${user.email != null ? ' · ${user.email}' : ''}',
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 12, color: c.inkMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user.isInstanceAdmin)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: c.brandSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '管理员',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.brand,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (billingEnabled) ...[
          const SizedBox(height: 12),
          Card(
            key: const ValueKey('settings-billing-entry'),
            child: ListTile(
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: c.brandSoft,
                child: Icon(
                  Icons.workspace_premium_outlined,
                  size: 18,
                  color: c.brand,
                ),
              ),
              title: Text(
                externalCheckoutEnabled ? '套餐与账单' : '套餐与配额',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
              subtitle: Text(
                () {
                  final tierLabel = switch (user?.planTier ?? 'free') {
                    'pro' => '专业版',
                    'unlimited' => '团队版',
                    _ => '免费版',
                  };
                  return externalCheckoutEnabled
                      ? '当前套餐：$tierLabel · 查看额度、升级或历史订单'
                      : '当前套餐：$tierLabel · 查看实时配额与套餐说明';
                }(),
                style: TextStyle(fontSize: 12, color: c.inkMuted),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/billing'),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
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
                      onPressed: _sendingTestNotif
                          ? null
                          : _sendTestNotification,
                      icon: const Icon(
                        Icons.notifications_active_outlined,
                        size: 16,
                      ),
                      label: Text(_sendingTestNotif ? '发送中…' : '发送测试通知'),
                    ),
                  ],
                ),
                if (androidKeepAlive.isSupported) ...[
                  const Divider(height: 20),
                  SwitchListTile(
                    key: const ValueKey('android-fg-sync-switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      '实时同步服务',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '开启后台常驻通知，实时接收日程变更提醒',
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                    value: _androidFgSync,
                    onChanged: (val) async {
                      setState(() => _androidFgSync = val);
                      await ref
                          .read(instanceRegistryStoreProvider)
                          .saveAndroidForegroundSyncEnabled(val);
                      if (val) {
                        await androidKeepAlive.startForegroundSync();
                      } else {
                        await androidKeepAlive.stopForegroundSync();
                      }
                    },
                  ),
                  SwitchListTile(
                    key: const ValueKey('android-workmanager-switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      '后台定期同步未读通知',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '应用退至后台时定期检查未读提醒',
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                    value: _androidWorkManager,
                    onChanged: (val) async {
                      setState(() => _androidWorkManager = val);
                      await ref
                          .read(instanceRegistryStoreProvider)
                          .saveAndroidPeriodicCatchupEnabled(val);
                      if (val) {
                        await androidKeepAlive.schedulePeriodicCatchup();
                      } else {
                        await androidKeepAlive.cancelPeriodicCatchup();
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  _AndroidPermissionGrid(
                    items: [
                      _AndroidPermissionItem(
                        buttonKey: const ValueKey('android-perm-battery-btn'),
                        icon: _ignoringBatteryOpt
                            ? Icons.battery_saver
                            : Icons.battery_alert_outlined,
                        label: _ignoringBatteryOpt ? '已忽略电池优化' : '忽略电池优化',
                        onPressed: () async {
                          await androidKeepAlive
                              .openBatteryOptimizationSettings();
                          await _loadPlatformStatus();
                        },
                      ),
                      _AndroidPermissionItem(
                        buttonKey: const ValueKey('android-perm-autostart-btn'),
                        icon: Icons.bolt_outlined,
                        label: '自启动权限',
                        onPressed: androidKeepAlive.openAutostartSettings,
                      ),
                      _AndroidPermissionItem(
                        buttonKey: const ValueKey('android-perm-alarm-btn'),
                        icon: _exactAlarmAllowed
                            ? Icons.alarm_on_outlined
                            : Icons.alarm_add_outlined,
                        label: _exactAlarmAllowed ? '精确闹钟已允许' : '授权精确闹钟',
                        onPressed: () async {
                          await ref
                              .read(reminderServiceProvider)
                              .requestExactAlarmPermission();
                          await _loadPlatformStatus();
                        },
                      ),
                      _AndroidPermissionItem(
                        buttonKey: const ValueKey('android-perm-notif-btn'),
                        icon: Icons.notifications_active_outlined,
                        label: '系统通知设置',
                        onPressed: androidKeepAlive.openAppNotificationSettings,
                      ),
                    ],
                  ),
                ],
                if (desktopTray.isSupportedPlatform) ...[
                  const Divider(height: 20),
                  SwitchListTile(
                    key: const ValueKey('desktop-tray-switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      '关闭主窗口时最小化到系统托盘',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '关闭窗口后继续在托盘保持消息连接与提醒',
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                    value: _desktopMinToTray,
                    onChanged: (val) async {
                      setState(() => _desktopMinToTray = val);
                      await ref
                          .read(instanceRegistryStoreProvider)
                          .saveDesktopMinimizeToTray(val);
                      desktopTray.setMinimizeToTray(val);
                    },
                  ),
                  if (desktopTray.isAutostartSupported)
                    SwitchListTile(
                      key: const ValueKey('desktop-autostart-switch'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        '开机自动启动',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: _desktopAutostart,
                      onChanged: (val) async {
                        setState(() => _desktopAutostart = val);
                        await ref
                            .read(instanceRegistryStoreProvider)
                            .saveDesktopAutostartEnabled(val);
                        await desktopTray.setAutostartEnabled(val);
                      },
                    ),
                ],
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) ...[
                  const Divider(height: 20),
                  Text(
                    '后台策略：应用切入后台后采用系统日程提醒与定期后台刷新，不保持常驻连接',
                    style: TextStyle(fontSize: 11, color: c.inkSec),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  pushSupported
                      ? '当前服务器已启用远程推送通知'
                      : '提醒方式：在线实时同步与系统定时提醒',
                  style: TextStyle(fontSize: 11, color: c.inkMuted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '当前连接服务器',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  active?.displayLabel ?? '未配置',
                  style: TextStyle(fontSize: 13, color: c.inkSec),
                ),
                if (active != null)
                  Text(
                    active.baseUrl,
                    style: OnCueTextStyles.monoNum(
                      TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.go('/instances'),
                  icon: const Icon(Icons.dns_outlined, size: 16),
                  label: const Text('管理 / 切换 OnCue 服务器'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '外观主题与本地提醒',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('跟随系统'),
                    ),
                    ButtonSegment(value: ThemeMode.light, label: Text('浅色')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('深色')),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (sel) => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(sel.first),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: const [0, 15, 30, 60, 120, 240].contains(dueSoon)
                      ? dueSoon
                      : 120,
                  decoration: const InputDecoration(labelText: '开始前提醒时间'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('关闭开始前提醒')),
                    DropdownMenuItem(value: 15, child: Text('开始前 15 分钟')),
                    DropdownMenuItem(value: 30, child: Text('开始前 30 分钟')),
                    DropdownMenuItem(value: 60, child: Text('开始前 1 小时')),
                    DropdownMenuItem(value: 120, child: Text('开始前 2 小时')),
                    DropdownMenuItem(value: 240, child: Text('开始前 4 小时')),
                  ],
                  onChanged: _savingPrefs || auth.isOfflineSession
                      ? null
                      : (v) {
                          if (v != null) _updateDueSoon(v);
                        },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '活跃登录会话',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.ink,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: auth.isOfflineSession
                          ? null
                          : () async {
                              final api = ref.read(apiClientProvider);
                              if (api == null) return;
                              try {
                                final count = await api.logoutAll(
                                  keepCurrent: true,
                                );
                                ref.invalidate(sessionsProvider);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('已退出其他 $count 个设备会话'),
                                    ),
                                  );
                                }
                              } on ApiProblemException catch (e) {
                                if (context.mounted) {
                                  await showApiErrorOrQuotaDialog(
                                    context: context,
                                    ref: ref,
                                    error: e,
                                  );
                                }
                              }
                            },
                      child: const Text('踢出其他设备'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                sessionsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(8),
                    child: LinearProgressIndicator(),
                  ),
                  error: (e, _) => Text(
                    formatFriendlyError(
                      e,
                      fallback: '暂无法获取设备会话列表（离线状态）',
                    ),
                    style: TextStyle(fontSize: 12, color: c.inkMuted),
                  ),
                  data: (sessions) {
                    if (sessions.isEmpty) {
                      return Text(
                        '暂无活跃会话',
                        style: TextStyle(fontSize: 12, color: c.inkMuted),
                      );
                    }
                    return Column(
                      children: sessions.map((s) {
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Row(
                            children: [
                              Text(
                                s.sessionId,
                                style: OnCueTextStyles.monoNum(
                                  TextStyle(fontSize: 11, color: c.ink),
                                ),
                              ),
                              if (s.isCurrent) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.readySoft,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '当前设备',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: c.ready,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            '登录于 ${formatShortDateTime(s.createdAt)} · 过期 ${formatShortDateTime(s.expiresAt)}',
                            style: TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
                          trailing: s.isCurrent
                              ? null
                              : TextButton(
                                  onPressed: () async {
                                    final api = ref.read(apiClientProvider);
                                    if (api == null) return;
                                    try {
                                      await api.revokeSession(s.sessionId);
                                      ref.invalidate(sessionsProvider);
                                    } on ApiProblemException catch (e) {
                                      if (context.mounted) {
                                        await showApiErrorOrQuotaDialog(
                                          context: context,
                                          ref: ref,
                                          error: e,
                                        );
                                      }
                                    }
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: c.danger,
                                  ),
                                  child: const Text('注销'),
                                ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) context.go('/auth');
                },
                icon: const Icon(Icons.logout, size: 16),
                label: const Text('退出当前设备'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                onPressed: () async {
                  await ref
                      .read(authControllerProvider.notifier)
                      .logout(revokeAll: true);
                  if (context.mounted) context.go('/auth');
                },
                child: const Text('退出所有设备'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AndroidPermissionItem {
  const _AndroidPermissionItem({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final ValueKey<String> buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Responsive equal-width grid for Android system keep-alive & alarm shortcuts.
class _AndroidPermissionGrid extends StatelessWidget {
  const _AndroidPermissionGrid({required this.items});

  final List<_AndroidPermissionItem> items;

  @override
  Widget build(BuildContext context) {
    final permBtnStyle = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      minimumSize: const Size(0, 42),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    final buttons = items
        .map(
          (item) => OutlinedButton.icon(
            key: item.buttonKey,
            style: permBtnStyle,
            onPressed: item.onPressed,
            icon: Icon(item.icon, size: 15),
            label: Text(
              item.label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList(growable: false);

    return LayoutBuilder(
      key: const ValueKey('android-permission-grid'),
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Row(
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: buttons[i]),
              ],
            ],
          );
        }
        if (constraints.maxWidth < 260) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                buttons[i],
              ],
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: buttons[0]),
                const SizedBox(width: 8),
                Expanded(child: buttons[1]),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: buttons[2]),
                const SizedBox(width: 8),
                Expanded(child: buttons[3]),
              ],
            ),
          ],
        );
      },
    );
  }
}
