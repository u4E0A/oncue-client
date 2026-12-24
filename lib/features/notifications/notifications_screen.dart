import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/notifications/local_reminder_service.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../billing/billing_providers.dart';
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

String _detailKeyLabel(String key, AppLocalizations l10n) => switch (key) {
  'sender' => l10n.notifKeySender,
  'actor' => l10n.notifKeyActor,
  'source' => l10n.notifKeySource,
  'trigger_kind' => l10n.notifKeyTriggerKind,
  'scope_id' => l10n.notifKeyScopeId,
  'due_at' => l10n.notifKeyDueAt,
  'label' => l10n.notifKeyLabel,
  'task_title' => l10n.notifKeyTaskTitle,
  'reason' => l10n.notifKeyReason,
  _ => key,
};

String _sourceLabel(String raw, AppLocalizations l10n) => switch (raw) {
  'due_soon' || 'due_soon_worker' => l10n.notifSourceDueSoon,
  'scheduler' => l10n.notifSourceScheduler,
  'admin' => l10n.notifSourceAdmin,
  'system' => l10n.notifSourceSystem,
  _ => raw,
};

String _triggerKindLabel(String raw, AppLocalizations l10n) => switch (raw) {
  'due_soon' => l10n.notifTriggerDueSoon,
  'before_start' => l10n.notifTriggerBeforeStart,
  _ => raw,
};

final _unreadPageProvider =
    FutureProvider.autoDispose<CachedData<NotificationsResponse>>((ref) async {
      final api = ref.watch(apiClientProvider);
      final first = await ref.watch(notificationsProvider.future);
      if (first.isFromOfflineCache || api == null) return first;
      return CachedData(
        data: await api.listNotifications(unreadOnly: true, limit: 50),
        isFromOfflineCache: false,
      );
    });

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

  int _generation = 0;
  final _opened = <String, UserNotificationItem>{};

  void _resetPages() {
    ++_generation;
    _extraItems.clear();
    _sessionReadIds.clear();
    _opened.clear();
    _loadingMore = false;
  }

  Future<void> _markAllRead() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _markingAll = true);
    try {
      await api.markAllNotificationsRead();
      if (!mounted) return;
      setState(_resetPages);
      ref.invalidate(notificationsProvider);
    } on ApiProblemException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeApiProblem(e, context.l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }

  Future<void> _loadMore(int nextOffset) async {
    final api = ref.read(apiClientProvider);
    if (api == null || _loadingMore) return;
    final generation = _generation;
    setState(() => _loadingMore = true);
    try {
      final res = await api.listNotifications(
        limit: 50,
        offset: nextOffset,
        unreadOnly: _filter == _NotifFilter.unread,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        final existingIds = _extraItems.map((e) => e.notifId).toSet();
        for (final item in res.items) {
          if (existingIds.add(item.notifId)) {
            _extraItems.add(item);
          }
        }
      });
    } on ApiProblemException catch (e) {
      if (mounted && generation == _generation) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeApiProblem(e, context.l10n))),
        );
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loadingMore = false);
      }
    }
  }

  Future<void> _onTapNotification(UserNotificationItem item) async {
    final api = ref.read(apiClientProvider);
    if (!item.read &&
        api != null &&
        !_sessionReadIds.contains(item.notifId) &&
        ref.read(notificationsProvider).valueOrNull?.isFromOfflineCache ==
            false) {
      final generation = _generation;
      setState(() {
        _sessionReadIds.add(item.notifId);
        if (_filter == _NotifFilter.unread) _opened[item.notifId] = item;
      });
      unawaited(() async {
        try {
          await api.markNotificationRead(item.notifId);
          if (!mounted) return;
          if (generation == _generation && _filter == _NotifFilter.unread) {
            setState(() {
              ++_generation;
              _loadingMore = false;
              _extraItems.clear();
            });
          }
          ref.invalidate(notificationsProvider);
        } on ApiProblemException catch (e) {
          if (!mounted) return;
          setState(() {
            _sessionReadIds.remove(item.notifId);
            _opened.remove(item.notifId);
          });
          showOnCueSnackBar(context, localizeApiProblem(e, context.l10n));
        }
      }());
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
    AppLocalizations l10n,
    Locale locale,
  ) {
    if (item.detail.isEmpty) return const [];
    final out = <({String label, String value})>[];
    for (final entry in item.detail.entries) {
      if (!_kAllowedDetailKeys.contains(entry.key) || entry.value == null) {
        continue;
      }
      final raw = entry.value.toString().trim();
      if (raw.isEmpty) continue;
      final label = _detailKeyLabel(entry.key, l10n);
      final String formatted;
      if (entry.key == 'source') {
        formatted = _sourceLabel(raw, l10n);
      } else if (entry.key == 'trigger_kind') {
        formatted = _triggerKindLabel(raw, l10n);
      } else if (entry.key == 'scope_id') {
        if (raw.startsWith('personal/')) {
          formatted = l10n.commonPersonalSpace;
        } else {
          formatted = scopesById[raw]?.name ?? raw;
        }
      } else if (entry.key == 'due_at') {
        final dt = DateTime.tryParse(raw);
        formatted = dt != null
            ? formatShortDateTime(dt, locale: locale, l10n: l10n)
            : raw;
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
    final l10n = context.l10n;
    final locale = context.appLocale;
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final notifAsync = _filter == _NotifFilter.unread
        ? ref.watch(_unreadPageProvider)
        : ref.watch(notificationsProvider);
    ref.listen(apiClientProvider, (previous, next) {
      if (previous != next) setState(_resetPages);
    });
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};

    return RefreshIndicator(
      onRefresh: () async {
        setState(_resetPages);
        ref.invalidate(notificationsProvider);
        await ref.read(notificationsProvider.future);
      },
      child: notifAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorRetryCard(
              message: formatLocalizedError(
                err,
                l10n,
                fallback: l10n.notifLoadFailed,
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

          final loadedIds = items.map((x) => x.notifId).toSet();
          final filtered = switch (_filter) {
            _NotifFilter.all => items,
            _NotifFilter.unread => [
              ..._opened.values.where((x) => !loadedIds.contains(x.notifId)),
              ...items.where(
                (x) => !x.read || _sessionReadIds.contains(x.notifId),
              ),
            ],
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

          final hasMore = !isReadOnly && totalCount > items.length;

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
                          segments: [
                            ButtonSegment(
                              value: _NotifFilter.all,
                              label: Text(l10n.notifFilterAll),
                            ),
                            ButtonSegment(
                              value: _NotifFilter.unread,
                              label: Text(l10n.notifFilterUnread),
                            ),
                            ButtonSegment(
                              value: _NotifFilter.schedule,
                              label: Text(l10n.notifFilterSchedule),
                            ),
                            ButtonSegment(
                              value: _NotifFilter.platform,
                              label: Text(l10n.notifFilterSystem),
                            ),
                          ],
                          selected: {_filter},
                          onSelectionChanged: (s) => setState(() {
                            _filter = s.first;
                            _resetPages();
                          }),
                        ),
                        if (!isReadOnly)
                          TextButton.icon(
                            onPressed: (_markingAll || unreadCount == 0)
                                ? null
                                : _markAllRead,
                            icon: const Icon(Icons.done_all, size: 16),
                            label: Text(
                              _markingAll
                                  ? l10n.notifMarking
                                  : l10n.notifMarkAllRead,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (filtered.isEmpty && !hasMore)
                      EmptyStateCard(
                        icon: Icons.notifications_none_outlined,
                        title: _filter == _NotifFilter.unread
                            ? l10n.notifEmptyUnread
                            : l10n.notifEmptyCategory,
                        subtitle: l10n.notifEmptySubtitle,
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
                        final metaChips = _buildSanitizedMeta(
                          item,
                          scopesById,
                          l10n,
                          locale,
                        );
                        final targetRoute = resolveNotificationRoute(
                          actionType: item.actionType,
                          actionTargetId: item.actionTargetId,
                          payload: item.detail,
                          kind: item.kind,
                        );
                        final hasAction =
                            targetRoute != '/notifications' &&
                            (targetRoute != '/billing' || billingEnabled);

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
                                              locale.languageCode == 'zh'
                                                  ? '${m.label}: ${m.value}'
                                                  : '${m.label}: ${m.value}',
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
                                    formatShortDateTime(
                                      item.createdAt,
                                      locale: locale,
                                      l10n: l10n,
                                    ),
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
                              onPressed: _loadingMore || _markingAll
                                  ? null
                                  : () => _loadMore(items.length),
                              child: Text(
                                _loadingMore
                                    ? l10n.commonLoading
                                    : l10n.notifLoadMore(
                                        items.length,
                                        totalCount,
                                      ),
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
