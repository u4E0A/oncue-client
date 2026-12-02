import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.userMessage)),
        );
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
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '当前连接实例',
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
                  decoration: const InputDecoration(labelText: '本地日程到期提醒提前量'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('关闭到期前提醒')),
                    DropdownMenuItem(value: 15, child: Text('到期前 15 分钟')),
                    DropdownMenuItem(value: 30, child: Text('到期前 30 分钟')),
                    DropdownMenuItem(value: 60, child: Text('到期前 1 小时')),
                    DropdownMenuItem(value: 120, child: Text('到期前 2 小时')),
                    DropdownMenuItem(value: 240, child: Text('到期前 4 小时')),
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.userMessage)),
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
                    e is ApiProblemException
                        ? e.userMessage
                        : '暂无法获取设备会话列表（离线状态）',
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
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(e.userMessage),
                                          ),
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
