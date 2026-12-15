import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/notifications/local_reminder_service.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../billing/billing_providers.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

enum _NotifFilter { all, unread, schedule, platform }

const _kAllowedDetailKeys = <String>{
  'sender',
  'actor',
  'source',
  'trigger_kind',
  'scope_id',
  'due_at',
  'label',
  'task_title',
  'reason',
};

const _kDetailKeyLabels = <String, String>{
  'sender': '发布人',
  'actor': '操作人',
  'source': '触发来源',
  'trigger_kind': '提醒类型',
  'scope_id': '工作区',
  'due_at': '开始时间',
  'label': '项目资料',
  'task_title': '关联任务',
  'reason': '原因说明',
};

const _kSourceLabels = <String, String>{
  'due_soon': '定时提醒',
  'due_soon_worker': '定时提醒',
  'scheduler': '排期调度',
  'admin': '管理员',
  'system': '系统',
};

const _kTriggerKindLabels = <String, String>{
  'due_soon': '临近截止提醒',
  'before_start': '临近开始提醒',
};

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotifFilter _filter = _NotifFilter.all;
  bool _markingAll = false;
  bool _loadingMore = false;
  final Set<String> _sessionReadIds = <String>{};
  final List<UserNotificationItem> _extraItems = <UserNotificationItem>[];

  Future<void> _markAllRead() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _markingAll = true);
    try {
      await api.markAllNotificationsRead();
      if (mounted) {
        setState(() => _sessionReadIds.clear());
      }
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

  Future<void> _loadMore(int nextOffset) async {
    final api = ref.read(apiClientProvider);
    if (api == null || _loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final res = await api.listNotifications(limit: 50, offset: nextOffset);
      if (!mounted) return;
      setState(() {
        final existingIds = _extraItems.map((e) => e.notifId).toSet();
        for (final item in res.items) {
          if (!existingIds.contains(item.notifId)) {
            _extraItems.add(item);
          }
        }
      });
    } on ApiProblemException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.userMessage)),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _onTapNotification(UserNotificationItem item) async {
    final api = ref.read(apiClientProvider);
    if (!item.read && !_sessionReadIds.contains(item.notifId)) {
      setState(() => _sessionReadIds.add(item.notifId));
      if (api != null) {
        unawaited(
          api
              .markNotificationRead(item.notifId)
              .then((_) => ref.invalidate(notificationsProvider))
              .catchError((_) {}),
        );
      }
    }

    var route = resolveNotificationRoute(
      actionType: item.actionType,
      actionTargetId: item.actionTargetId,
      payload: item.detail,
      kind: item.kind,
    );
    final billingEnabled = ref.read(isBillingEnabledProvider);
    if (route == '/billing' && !billingEnabled) {
      route = '/notifications';
    }
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    if (route.startsWith('/tasks/') || route == '/billing') {
      await router.push(route);
    } else if (route != '/notifications') {
      router.go(route);
    }
  }

  List<({String label, String value})> _buildSanitizedMeta(
    UserNotificationItem item,
    Map<String, Scope> scopesById,
  ) {
    if (item.detail.isEmpty) return const [];
    final out = <({String label, String value})>[];
    for (final entry in item.detail.entries) {
      if (!_kAllowedDetailKeys.contains(entry.key) || entry.value == null) {
        continue;
      }
      final raw = entry.value.toString().trim();
      if (raw.isEmpty) continue;
      final label = _kDetailKeyLabels[entry.key] ?? entry.key;
      final String formatted;
      if (entry.key == 'source') {
        formatted = _kSourceLabels[raw] ?? raw;
      } else if (entry.key == 'trigger_kind') {
        formatted = _kTriggerKindLabels[raw] ?? raw;
      } else if (entry.key == 'scope_id') {
        if (raw.startsWith('personal/')) {
          formatted = '个人空间';
        } else {
          formatted = scopesById[raw]?.name ?? raw;
        }
      } else if (entry.key == 'due_at') {
        final dt = DateTime.tryParse(raw);
        formatted = dt != null ? formatShortDateTime(dt) : raw;
      } else {
        formatted = raw;
      }
      out.add((label: label, value: formatted));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final notifAsync = ref.watch(notificationsProvider);
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _sessionReadIds.clear();
          _extraItems.clear();
        });
        ref.invalidate(notificationsProvider);
        await ref.read(notificationsProvider.future);
      },
      child: notifAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorRetryCard(
              message: formatFriendlyError(
                err,
                fallback: '加载通知中心失败，请稍后重试',
              ),
              onRetry: () => ref.invalidate(notificationsProvider),
            ),
          ),
        ),
        data: (cached) {
          final isReadOnly = cached.isFromOfflineCache;
          final baseIds = cached.data.items.map((e) => e.notifId).toSet();
          final items = <UserNotificationItem>[
            ...cached.data.items,
            ..._extraItems.where((e) => !baseIds.contains(e.notifId)),
          ];
          final totalCount = cached.data.total;
          final unreadCount = cached.data.unreadCount;

          final filtered = switch (_filter) {
            _NotifFilter.all => items,
            _NotifFilter.unread =>
              items
                  .where((x) => !x.read || _sessionReadIds.contains(x.notifId))
                  .toList(),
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

          final hasMore =
              !isReadOnly && totalCount > items.length && items.isNotEmpty;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
            children: [
              OnCueContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            ButtonSegment(
                              value: _NotifFilter.all,
                              label: Text('全部'),
                            ),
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
                              label: Text('系统'),
                            ),
                          ],
                          selected: {_filter},
                          onSelectionChanged: (s) => setState(() {
                            _filter = s.first;
                            _sessionReadIds.clear();
                          }),
                        ),
                        if (!isReadOnly)
                          TextButton.icon(
                            onPressed: (_markingAll || unreadCount == 0)
                                ? null
                                : _markAllRead,
                            icon: const Icon(Icons.done_all, size: 16),
                            label: Text(_markingAll ? '处理中…' : '全部已读'),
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
                        subtitle: '任务变更、协商更新与系统公告都会显示在这里',
                      )
                    else ...[
                      ...filtered.map((item) {
                        final isVisuallyRead =
                            item.read || _sessionReadIds.contains(item.notifId);
                        final catIcon = switch (item.category) {
                          NotificationCategory.schedule =>
                            Icons.event_note_outlined,
                          NotificationCategory.platform =>
                            Icons.campaign_outlined,
                          NotificationCategory.security =>
                            Icons.security_outlined,
                        };
                        final metaChips = _buildSanitizedMeta(item, scopesById);
                        final targetRoute = resolveNotificationRoute(
                          actionType: item.actionType,
                          actionTargetId: item.actionTargetId,
                          payload: item.detail,
                          kind: item.kind,
                        );
                        final hasAction =
                            targetRoute != '/notifications' &&
                            (targetRoute != '/billing' ||
                                ref.watch(isBillingEnabledProvider));

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 17,
                              backgroundColor: isVisuallyRead
                                  ? c.surfaceSubtle
                                  : c.brandSoft,
                              child: Icon(
                                catIcon,
                                size: 17,
                                color: isVisuallyRead ? c.inkMuted : c.brand,
                              ),
                            ),
                            title: Row(
                              children: [
                                if (!isVisuallyRead)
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
                                      fontWeight: isVisuallyRead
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
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.inkSec,
                                    ),
                                  ),
                                ],
                                if (metaChips.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: metaChips
                                        .map(
                                          (m) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: c.surfaceSubtle,
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              '${m.label}：${m.value}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: c.inkMuted,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                                if (item.createdAt != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    formatShortDateTime(item.createdAt),
                                    style: OnCueTextStyles.monoNum(
                                      TextStyle(
                                        fontSize: 10,
                                        color: c.inkFaint,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            trailing: hasAction
                                ? const Icon(Icons.chevron_right, size: 18)
                                : null,
                            onTap: () => _onTapNotification(item),
                          ),
                        );
                      }),
                      if (hasMore)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Center(
                            child: OutlinedButton(
                              key: const ValueKey('notif-load-more-btn'),
                              onPressed: _loadingMore
                                  ? null
                                  : () => _loadMore(items.length),
                              child: Text(
                                _loadingMore
                                    ? '加载中…'
                                    : '加载更多 (${items.length}/$totalCount)',
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
