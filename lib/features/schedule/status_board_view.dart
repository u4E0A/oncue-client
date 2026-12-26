import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import 'schedule_focus.dart';
import 'schedule_people.dart';

class StatusBoardView extends StatelessWidget {
  const StatusBoardView({
    super.key,
    this.showAssignee = false,
    required this.tasks,
    required this.scopesById,
    required this.membersByScope,
    required this.currentUserId,
    required this.showCompleted,
    required this.isReadOnly,
    required this.onOpenTask,
    required this.onAction,
    this.inFlightTaskIds = const <String>{},
  });

  final bool showAssignee;
  final List<TaskCard> tasks;
  final Map<String, Scope> scopesById;
  final Map<String, Map<String, ScopeMember>> membersByScope;
  final String currentUserId;
  final bool showCompleted;
  final bool isReadOnly;
  final void Function(String taskId) onOpenTask;
  final Future<void> Function(TaskCard task, TaskAction action) onAction;
  final Set<String> inFlightTaskIds;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final columns = <({TaskState state, String title, Color dot})>[
      if (tasks.any((t) => t.state == TaskState.conflict))
        (state: TaskState.conflict, title: l10n.stateConflict, dot: c.warn),
      (
        state: TaskState.pendingConfirm,
        title: l10n.statePending,
        dot: c.confirm,
      ),
      (state: TaskState.waiting, title: l10n.stateWaiting, dot: c.inkFaint),
      (state: TaskState.ready, title: l10n.stateReady, dot: c.ready),
      if (showCompleted)
        (state: TaskState.done, title: l10n.stateDone, dot: c.hairStrong),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= columns.length * 186;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: columns
                    .map(
                      (col) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: _BoardColumn(
                            title: col.title,
                            showAssignee: showAssignee,
                            dot: col.dot,
                            tasks: tasks
                                .where((t) => t.state == col.state)
                                .toList(),
                            scopesById: scopesById,
                            membersByScope: membersByScope,
                            currentUserId: currentUserId,
                            isReadOnly: isReadOnly,
                            inFlightTaskIds: inFlightTaskIds,
                            onOpenTask: onOpenTask,
                            onAction: onAction,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            }

            return Column(
              children: columns
                  .map(
                    (col) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BoardColumn(
                        title: col.title,
                        showAssignee: showAssignee,
                        dot: col.dot,
                        tasks: tasks
                            .where((t) => t.state == col.state)
                            .toList(),
                        scopesById: scopesById,
                        membersByScope: membersByScope,
                        currentUserId: currentUserId,
                        isReadOnly: isReadOnly,
                        inFlightTaskIds: inFlightTaskIds,
                        onOpenTask: onOpenTask,
                        onAction: onAction,
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _BoardColumn extends StatelessWidget {
  const _BoardColumn({
    required this.title,
    required this.dot,
    this.showAssignee = false,
    required this.tasks,
    required this.scopesById,
    required this.membersByScope,
    required this.currentUserId,
    required this.isReadOnly,
    required this.onOpenTask,
    required this.onAction,
    this.inFlightTaskIds = const <String>{},
  });

  final String title;
  final Color dot;
  final bool showAssignee;
  final List<TaskCard> tasks;
  final Map<String, Scope> scopesById;
  final Map<String, Map<String, ScopeMember>> membersByScope;
  final String currentUserId;
  final bool isReadOnly;
  final void Function(String taskId) onOpenTask;
  final Future<void> Function(TaskCard task, TaskAction action) onAction;
  final Set<String> inFlightTaskIds;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.sidebar,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hair),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: OnCueTextStyles.headingWeight,
                      color: c.ink,
                    ),
                  ),
                ),
                Text(
                  '${tasks.length}',
                  style: OnCueTextStyles.monoNum(
                    TextStyle(fontSize: 11, color: c.inkMuted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                l10n.commonEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: c.inkFaint),
              ),
            )
          else
            ...tasks.map((t) {
              final sc = scopesById[t.scopeId];
              final accent = parseHexColor(sc?.accentColor, fallback: c.brand);
              final isPersonal = t.scopeId.startsWith('personal/');
              final members =
                  membersByScope[t.scopeId] ?? const <String, ScopeMember>{};
              final acceptOk = canAcceptTask(t, currentUserId, members);
              final desktop = OnCueTextStyles.isDesktop;
              final people = schedulePeopleLabel(
                t,
                members,
                l10n,
                currentUserId: currentUserId,
                showAssignee: showAssignee,
              );
              final busy = inFlightTaskIds.contains(t.taskId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ScheduleFocus(
                  task: t,
                  onOpen: () => onOpenTask(t.taskId),
                  child: Material(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () => onOpenTask(t.taskId),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.hair),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: desktop ? 3 : 3.5,
                                color: accent,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _BoardTaskHeader(
                                        label: isPersonal
                                            ? l10n.commonPersonalSpace
                                            : (sc?.name ?? t.scopeId),
                                        color: c.accentText(accent),
                                        date: t.timeMode == TimeMode.flexible
                                            ? l10n.dateFlexible
                                            : formatShortDateTime(
                                                t.dueAt,
                                                locale: locale,
                                                l10n: l10n,
                                              ),
                                        duration: l10n.commonMinutesShort(
                                          t.durationMinutes,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        t.title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight:
                                              OnCueTextStyles.emphasisWeight,
                                          color: c.ink,
                                        ),
                                      ),
                                      if (people != null)
                                        Text(
                                          people,
                                          maxLines: desktop ? null : 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: c.inkSec,
                                          ),
                                        ),
                                      if (t.checklist.isNotEmpty)
                                        for (final step in t.checklist)
                                          Text(
                                            '• $step',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: c.inkSec,
                                            ),
                                          ),
                                      if (t.deliverable?.isNotEmpty == true)
                                        Text(
                                          l10n.schedDeliverablePrefix(
                                            t.deliverable!,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          if (desktop &&
                                              t.rigidity ==
                                                  Rigidity.hardLock) ...[
                                            Icon(
                                              Icons.lock_outline,
                                              size: 12,
                                              color: c.inkMuted,
                                            ),
                                            const SizedBox(width: 3),
                                          ],
                                          Expanded(
                                            child: Text(
                                              t.rigidity == Rigidity.hardLock
                                                  ? l10n.rigidityLocked
                                                  : l10n.rigidityNegotiable,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: c.inkMuted,
                                              ),
                                            ),
                                          ),
                                          if (!isReadOnly &&
                                              t.state ==
                                                  TaskState.pendingConfirm &&
                                              acceptOk)
                                            FilledButton(
                                              onPressed: busy
                                                  ? null
                                                  : () => onAction(
                                                      t,
                                                      TaskAction.accept,
                                                    ),
                                              style: FilledButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                minimumSize: const Size(0, 30),
                                                visualDensity:
                                                    VisualDensity.standard,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              child: Text(
                                                l10n.schedAccept,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                              ),
                                            )
                                          else if (!isReadOnly &&
                                              t.state == TaskState.ready)
                                            OutlinedButton(
                                              onPressed: busy
                                                  ? null
                                                  : () => onAction(
                                                      t,
                                                      TaskAction.complete,
                                                    ),
                                              style: OutlinedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                minimumSize: const Size(0, 30),
                                                visualDensity:
                                                    VisualDensity.standard,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              child: Text(
                                                l10n.schedComplete,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _BoardTaskHeader extends StatelessWidget {
  const _BoardTaskHeader({
    required this.label,
    required this.color,
    required this.date,
    required this.duration,
  });

  final String label;
  final Color color;
  final String date;
  final String duration;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final desktop = OnCueTextStyles.isDesktop;
    final workspace = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: OnCueTextStyles.pillLabel(color),
    );
    final time = Text(
      '$date · $duration',
      textAlign: TextAlign.end,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
      style: OnCueTextStyles.monoNum(
        TextStyle(fontSize: desktop ? 11 : 10, color: c.inkMuted),
      ),
    );
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 6,
        runSpacing: 2,
        children: [workspace, time],
      ),
    );
  }
}
