import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../task_detail/task_action_dialogs.dart';
import '../workspace/workspace_providers.dart';

class ConflictCard extends ConsumerWidget {
  const ConflictCard({
    super.key,
    required this.task,
    required this.isReadOnly,
    required this.scopeName,
  });
  final TaskCard task;
  final bool isReadOnly;
  final String scopeName;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final t = task;
    final busy = ref.watch(
      inFlightTaskActionsProvider.select((s) => s.contains(t.taskId)),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatShortDateTime(t.dueAt, locale: locale, l10n: l10n)} · ${l10n.commonMinutesShort(t.durationMinutes)} · $scopeName',
              style: OnCueTextStyles.monoNum(
                TextStyle(fontSize: 12, color: c.inkMuted),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () =>
                      GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
                  child: Text(l10n.inboxConflictReview),
                ),
                if (!isReadOnly && (t.permissions?.canDirectDecline ?? true))
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => showDeclineDialog(context, ref, t),
                    style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                    child: Text(l10n.inboxDecline),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PendingTaskCard extends ConsumerWidget {
  const PendingTaskCard({
    super.key,
    required this.task,
    required this.isReadOnly,
    required this.scopeName,
    required this.currentUserId,
    required this.assigneeName,
  });
  final TaskCard task;
  final bool isReadOnly;
  final String scopeName;
  final String currentUserId;
  final String assigneeName;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final t = task;
    final busy = ref.watch(
      inFlightTaskActionsProvider.select((s) => s.contains(t.taskId)),
    );
    final canDecline = t.permissions?.canDirectDecline ?? true;
    final isIncomingHandoff = t.pendingHandoffTo == currentUserId;
    final acceptLabel = isIncomingHandoff
        ? l10n.inboxAcceptHandoff
        : (t.pendingDiff.isNotEmpty
              ? l10n.inboxConfirmChanges
              : l10n.schedAccept);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.inboxAssigneeLine(scopeName, assigneeName),
              style: TextStyle(fontSize: 11, color: c.inkMuted),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () =>
                  GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
              child: Text(
                t.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatShortDateTime(t.dueAt, locale: locale, l10n: l10n)} · ${l10n.commonMinutesShort(t.durationMinutes)}',
              style: OnCueTextStyles.monoNum(
                TextStyle(fontSize: 12, color: c.inkMuted),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () =>
                      GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
                  child: Text(l10n.inboxDetails),
                ),
                if (!isReadOnly && canDecline)
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => showDeclineDialog(context, ref, t),
                    style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                    child: Text(l10n.inboxDecline),
                  ),
                if (!isReadOnly)
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () => performTaskActionWithFeedback(
                            context: context,
                            ref: ref,
                            task: t,
                            action: TaskAction.accept,
                          ),
                    child: Text(acceptLabel),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
