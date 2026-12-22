import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';

final sessionsProvider = FutureProvider<List<AuthSessionInfo>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  final api = ref.watch(apiClientProvider);
  if (!auth.isAuthenticated || api == null) return const <AuthSessionInfo>[];
  return api.listSessions();
});

class SessionSettingsCard extends ConsumerWidget {
  const SessionSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final sessionsAsync = ref.watch(sessionsProvider);
    return Card(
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
                          final ok = await showConfirmDialog(
                            context: context,
                            title: '踢出其他设备',
                            message: '确定要注销除当前设备外的所有其他登录会话吗？其他设备需要重新登录。',
                            confirmLabel: '确认踢出',
                            destructive: true,
                          );
                          if (!ok || !context.mounted) return;
                          final api = ref.read(apiClientProvider);
                          if (api == null) return;
                          try {
                            final count = await api.logoutAll(
                              keepCurrent: true,
                            );
                            if (!context.mounted) return;
                            ref.invalidate(sessionsProvider);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('已退出其他 $count 个设备会话')),
                            );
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
                formatFriendlyError(e, fallback: '暂无法获取设备会话列表（离线状态）'),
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
                            s.isCurrent ? '当前设备会话' : '其他已登录设备',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.ink,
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
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '登录于 ${formatShortDateTime(s.createdAt)} · 过期 ${formatShortDateTime(s.expiresAt)}',
                            style: TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
                          Text(
                            '会话标识：${s.sessionId}',
                            style: OnCueTextStyles.monoNum(
                              TextStyle(fontSize: 10, color: c.inkFaint),
                            ),
                          ),
                        ],
                      ),
                      trailing: s.isCurrent
                          ? null
                          : TextButton(
                              onPressed: () async {
                                final ok = await showConfirmDialog(
                                  context: context,
                                  title: '注销该设备会话',
                                  message: '确定要强制下线该设备的登录会话吗？',
                                  confirmLabel: '确认注销',
                                  destructive: true,
                                );
                                if (!ok || !context.mounted) return;
                                final api = ref.read(apiClientProvider);
                                if (api == null) return;
                                try {
                                  await api.revokeSession(s.sessionId);
                                  if (!context.mounted) return;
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
    );
  }
}
