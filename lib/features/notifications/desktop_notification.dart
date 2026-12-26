import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../l10n/generated/app_localizations.dart';

String? _kind(String raw, AppLocalizations l10n) =>
    switch (raw.toLowerCase().replaceAll('.', '_')) {
      'due_soon_worker' => l10n.notifKindDueSoonWorker,
      'due_soon' => l10n.notifKindDueSoon,
      'task_due_soon' => l10n.notifKindTaskDueSoon,
      'task_created' => l10n.notifKindTaskCreated,
      'task_assigned' => l10n.notifKindTaskAssigned,
      'task_accepted' => l10n.notifKindTaskAccepted,
      'task_declined' => l10n.notifKindTaskDeclined,
      'task_completed' => l10n.notifKindTaskCompleted,
      'task_cancelled' => l10n.notifKindTaskCancelled,
      'task_unlocked' => l10n.notifKindTaskUnlocked,
      'task_slot_requested' => l10n.notifKindTaskSlotRequested,
      'task_negotiation_submitted' => l10n.notifKindTaskNegotiationSubmitted,
      'task_negotiation_resolved' => l10n.notifKindTaskNegotiationResolved,
      'fact_definition_changed' => l10n.notifKindFactDefinitionChanged,
      'rebalance_requested' => l10n.notifKindRebalanceRequested,
      'rebalance_resolved' => l10n.notifKindRebalanceResolved,
      'platform_notice' => l10n.notifKindPlatformNotice,
      'task_negotiation' => l10n.notifKindTaskNegotiation,
      'rebalance' => l10n.notifKindRebalance,
      'fact_updated' => l10n.notifKindFactUpdated,
      'slot_request' => l10n.notifKindSlotRequest,
      'announcement' => l10n.notifKindAnnouncement,

      _ => null,
    };

class DesktopNotification extends StatelessWidget {
  const DesktopNotification({
    super.key,
    required this.item,
    required this.icon,
    required this.meta,
    required this.read,
    required this.expanded,
    required this.onToggle,
    required this.actionRoute,
    required this.onOpen,
  });
  final UserNotificationItem item;
  final IconData icon;
  final List<({String label, String value})> meta;
  final bool read, expanded;
  final VoidCallback onToggle, onOpen;
  final String? actionRoute;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l = context.l10n;
    final (category, tone) = switch (item.category) {
      NotificationCategory.security => (l.desktopSecurity, c.danger),
      NotificationCategory.platform => (l.desktopCategorySystem, c.confirm),
      NotificationCategory.schedule => (l.desktopCategorySchedule, c.brand),
    };
    final action = switch (actionRoute) {
      '/inbox' => l.desktopOpenInbox,
      '/facts' => l.desktopOpenFacts,
      '/settings' => l.desktopOpenAccount,
      '/billing' => l.settingsBillingTitle,
      _ => l.desktopOpenTask,
    };
    final kind = _kind(item.kind, l);
    return Material(
      color: read
          ? c.surface
          : Color.alphaBlend(c.brandSoft.withValues(alpha: 0.45), c.surface),
      shape: Border(bottom: BorderSide(color: c.hair)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    expanded: expanded,
                    child: InkWell(
                      onTap: onToggle,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: tone.withValues(alpha: .09),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Icon(icon, color: tone, size: 15),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (!read)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 6,
                                        ),
                                        child: Icon(
                                          Icons.circle,
                                          color: c.brand,
                                          size: 6,
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        maxLines: expanded ? null : 1,
                                        overflow: expanded
                                            ? null
                                            : TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight:
                                              OnCueTextStyles.headingWeight,
                                          fontSize: 12,
                                          color: c.ink,
                                        ),
                                      ),
                                    ),
                                    if (item.createdAt != null)
                                      Text(
                                        formatShortDateTime(
                                          item.createdAt,
                                          locale: context.appLocale,
                                          l10n: l,
                                        ),
                                        style: OnCueTextStyles.monoNum(
                                          TextStyle(
                                            fontSize: 11,
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (item.body.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      item.body,
                                      maxLines: expanded ? null : 2,
                                      overflow: expanded
                                          ? null
                                          : TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.5,
                                        color: c.inkSec,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (actionRoute != null && !expanded)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: action,
                    onPressed: onOpen,
                    icon: Icon(Icons.north_east, size: 15, color: c.brand),
                  ),
              ],
            ),
            if (expanded)
              Container(
                margin: const EdgeInsets.only(left: 35, top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.hair),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      [category, ?kind].join(' · '),
                      style: OnCueTextStyles.bodyMuted(c),
                    ),
                    if (meta.isNotEmpty) Divider(height: 16, color: c.hair),
                    for (final entry in meta)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.label,
                              style: OnCueTextStyles.bodyMuted(c),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SelectableText(
                                entry.value,
                                textAlign: TextAlign.end,
                                style: TextStyle(fontSize: 12, color: c.ink),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (actionRoute != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton(
                          onPressed: onOpen,
                          child: Text(action),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
