import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';

class StatusBoardView extends StatelessWidget {
  const StatusBoardView({
    super.key,
    this.showAssignee = false,
    required this.tasks,
    required this.scopesById,
    required this.membersMap,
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
  final Map<String, ScopeMember> membersMap;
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
                            membersMap: membersMap,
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
                        membersMap: membersMap,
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
    required this.membersMap,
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
  final Map<String, ScopeMember> membersMap;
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
                      fontWeight: FontWeight.w700,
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
              final acceptOk = canAcceptTask(t, currentUserId, membersMap);
              final busy = inFlightTaskIds.contains(t.taskId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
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
                            Container(width: 3.5, color: accent),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            isPersonal
                                                ? l10n.commonPersonalSpace
                                                : (sc?.name ?? t.scopeId),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: accent,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            t.timeMode == TimeMode.flexible
                                                ? l10n.dateFlexible
                                                : formatShortDateTime(
                                                    t.dueAt,
                                                    locale: locale,
                                                    l10n: l10n,
                                                  ),
                                            textAlign: TextAlign.end,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                            style: OnCueTextStyles.monoNum(
                                              TextStyle(
                                                fontSize: 10,
                                                color: c.inkMuted,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      t.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: c.ink,
                                      ),
                                    ),
                                    if (showAssignee)
                                      Text(
                                        taskOwnerLabel(t, membersMap, l10n),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: c.inkSec,
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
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
              );
            }),
        ],
      ),
    );
  }
}
