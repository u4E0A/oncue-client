import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

enum _NotifFilter { all, unread, schedule, platform }

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotifFilter _filter = _NotifFilter.all;
  bool _markingAll = false;

  Future<void> _markAllRead() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _markingAll = true);
    try {
      await api.markAllNotificationsRead();
      ref.invalidate(notificationsProvider);
    } on ApiProblemException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.userMessage)),
        );
      }
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }

  Future<void> _onTapNotification(UserNotificationItem item) async {
    final api = ref.read(apiClientProvider);
    if (!item.read && api != null) {
      unawaited(
        api
            .markNotificationRead(item.notifId)
            .then((_) => ref.invalidate(notificationsProvider))
            .catchError((_) {}),
      );
    }
    final act = item.actionType;
    if ((act == 'task' || act == 'open_task') &&
        item.actionTargetId != null &&
        item.actionTargetId!.isNotEmpty) {
      await context.push('/tasks/${item.actionTargetId}');
    } else if (act == 'inbox' || act == 'open_inbox') {
      context.go('/inbox');
    } else if (act == 'facts' || act == 'open_facts') {
      context.go('/facts');
    } else if (act == 'settings_account' || act == 'open_settings_account') {
      context.go('/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final notifAsync = ref.watch(notificationsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(notificationsProvider);
        await ref.read(notificationsProvider.future);
      },
      child: notifAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorRetryCard(
              message: err is ApiProblemException
                  ? err.userMessage
                  : '加载通知中心失败：$err',
              onRetry: () => ref.invalidate(notificationsProvider),
            ),
          ),
        ),
        data: (cached) {
          final isReadOnly = cached.isFromOfflineCache;
          final items = cached.data.items;
          final unreadCount = cached.data.unreadCount;

          final filtered = switch (_filter) {
            _NotifFilter.all => items,
            _NotifFilter.unread => items.where((x) => !x.read).toList(),
            _NotifFilter.schedule =>
              items
                  .where((x) => x.category == NotificationCategory.schedule)
                  .toList(),
            _NotifFilter.platform =>
              items
                  .where(
                    (x) =>
                        x.category == NotificationCategory.platform ||
                        x.category == NotificationCategory.security,
                  )
                  .toList(),
          };

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
            children: [
              if (isReadOnly)
                OfflineCacheBanner(
                  cachedAt: cached.cachedAt,
                  onRetry: () => ref.invalidate(notificationsProvider),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<_NotifFilter>(
                    segments: const [
                      ButtonSegment(value: _NotifFilter.all, label: Text('全部')),
                      ButtonSegment(
                        value: _NotifFilter.unread,
                        label: Text('未读'),
                      ),
                      ButtonSegment(
                        value: _NotifFilter.schedule,
                        label: Text('日程'),
                      ),
                      ButtonSegment(
                        value: _NotifFilter.platform,
                        label: Text('平台'),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (s) =>
                        setState(() => _filter = s.first),
                  ),
                  if (!isReadOnly)
                    TextButton.icon(
                      onPressed: (_markingAll || unreadCount == 0)
                          ? null
                          : _markAllRead,
                      icon: const Icon(Icons.done_all, size: 16),
                      label: Text(_markingAll ? '处理中…' : '一键全部已读'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                EmptyStateCard(
                  icon: Icons.notifications_none_outlined,
                  title: _filter == _NotifFilter.unread
                      ? '暂无未读通知'
                      : '暂无该分类通知',
                  subtitle: '任务状态变更、跨组协商及平台公告都会在此实时推送。',
                )
              else
                ...filtered.map((item) {
                  final catIcon = switch (item.category) {
                    NotificationCategory.schedule => Icons.event_note_outlined,
                    NotificationCategory.platform => Icons.campaign_outlined,
                    NotificationCategory.security => Icons.security_outlined,
                  };
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 17,
                        backgroundColor: item.read
                            ? c.surfaceSubtle
                            : c.brandSoft,
                        child: Icon(
                          catIcon,
                          size: 17,
                          color: item.read ? c.inkMuted : c.brand,
                        ),
                      ),
                      title: Row(
                        children: [
                          if (!item.read)
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: c.brand,
                                shape: BoxShape.circle,
                              ),
                            ),
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: item.read
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item.body.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.body,
                              style: TextStyle(fontSize: 12, color: c.inkSec),
                            ),
                          ],
                          if (item.createdAt != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              formatShortDateTime(item.createdAt),
                              style: OnCueTextStyles.monoNum(
                                TextStyle(fontSize: 10, color: c.inkFaint),
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: item.actionType != null
                          ? const Icon(Icons.chevron_right, size: 18)
                          : null,
                      onTap: () => _onTapNotification(item),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
