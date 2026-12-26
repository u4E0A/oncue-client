import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/formatters.dart';
import '../schedule/schedule_people.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

class DesktopTaskMeta extends ConsumerWidget {
  const DesktopTaskMeta({
    super.key,
    required this.task,
    required this.members,
    required this.currentUserId,
    required this.allowActions,
  });
  final TaskCard task;
  final List<ScopeMember> members;
  final String currentUserId;
  final bool allowActions;

  Future<void> _patch(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> payload,
  ) async {
    final api = ref.read(apiClientProvider);
    if (api == null || !allowActions) return;
    final container = ProviderScope.containerOf(context, listen: false);
    await ref.read(inFlightTaskActionsProvider.notifier).runGuarded<void>(
      task.taskId,
      () async {
        try {
          await api.patchTask(
            task.taskId,
            payload,
            expectedVersion: task.version,
          );
          container.invalidate(taskDetailProvider(task.taskId));
          invalidateWorkspaceFromContainer(container);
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
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final l = context.l10n;
    final byId = {for (final m in members) m.userId: m};
    final people = schedulePeopleLabel(
      task,
      byId,
      l,
      currentUserId: currentUserId,
      showAssignee: true,
    );
    final busy = ref.watch(
      inFlightTaskActionsProvider.select((ids) => ids.contains(task.taskId)),
    );
    final team = !task.scopeId.startsWith('personal/');
    final author = byId[task.creatorId];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (team)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                '${l.fieldAssigneeId} · ${people ?? l.commonUnassigned}',
                style: OnCueTextStyles.bodyMuted(c),
              ),
              if (author != null && task.creatorId != task.assigneeId)
                Text(
                  l.desktopAssignedBy(author.displayName),
                  style: OnCueTextStyles.bodyMuted(c),
                ),
              if (task.assigneeId == 'UNASSIGNED' &&
                  allowActions &&
                  members.isNotEmpty &&
                  task.permissions?.canAssignOthers != false)
                PopupMenuButton<String>(
                  enabled: !busy,
                  onSelected: (id) => _patch(context, ref, {'assignee_id': id}),
                  itemBuilder: (_) => [
                    for (final m in members)
                      PopupMenuItem(
                        value: m.userId,
                        child: Text(m.displayName),
                      ),
                  ],
                  child: Text(
                    l.taskHandoffSelect,
                    style: TextStyle(color: c.brand, fontSize: 12),
                  ),
                ),
            ],
          ),
        if (task.lockedFields.isNotEmpty)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                l.desktopLocked(
                  task.lockedFields
                      .map((field) => formatDiffFieldLabel(field, l10n: l))
                      .join(' · '),
                ),
                style: OnCueTextStyles.bodyMuted(c),
              ),
              if (allowActions)
                TextButton.icon(
                  onPressed: busy
                      ? null
                      : () => _patch(context, ref, {
                          'unlock_fields': task.lockedFields,
                        }),
                  icon: const Icon(Icons.lock_open_outlined, size: 14),
                  label: Text(l.desktopUnlock),
                ),
            ],
          ),
      ],
    );
  }
}
