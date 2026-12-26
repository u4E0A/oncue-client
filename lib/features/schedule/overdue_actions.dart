import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

enum _Batch { next, tomorrow, flexible, undo }

/// Re-read the server's available slots after each save. Calendar permissions,
/// working hours and cross-workspace conflicts remain server decisions.
Future<DateTime?> _available(
  OnCueApiClient api,
  TaskCard task,
  DateTime from,
  bool Function() active,
) async {
  final suggestions = await api.scopeSuggestions(task.scopeId, task.assigneeId);
  for (final slot in suggestions.slots) {
    if (!active()) return null;
    if (slot.start.isBefore(from)) continue;
    final impact = await api.ripplePreview(
      task.taskId,
      proposedDueAt: slot.start,
      proposedDurationMinutes: task.durationMinutes,
    );
    if (!impact.hasHardConflict &&
        !impact.hasNegotiableConflict &&
        !impact.causesCascade) {
      return slot.start;
    }
  }
  return null;
}

Future<void> _applyBatch(
  BuildContext context,
  List<TaskCard> tasks,
  _Batch mode,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final api = container.read(apiClientProvider);
  if (api == null) return;
  bool active() =>
      context.mounted &&
      container.read(apiClientProvider) == api &&
      !container.read(authControllerProvider).isOfflineSession;
  if (!active()) return;
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final guard = container.read(inFlightTaskActionsProvider.notifier);
  final undo = <TaskCard>[];
  final now = DateTime.now();
  final from = mode == _Batch.tomorrow
      ? DateTime(now.year, now.month, now.day + 1)
      : now;
  ApiProblemException? error;
  final pending = tasks.where((t) => guard.tryAcquire(t.taskId)).toList();
  if (pending.isEmpty) return;
  try {
    for (final t in pending) {
      if (!active()) break;
      try {
        DateTime? time;
        if (mode == _Batch.undo) {
          time = t.dueAt;
        } else if (mode != _Batch.flexible) {
          time = await _available(api, t, from, active);
          if (time == null || !active()) continue;
        }
        final saved = await api.patchTask(t.taskId, {
          'time_mode': time == null ? 'FLEXIBLE' : 'EXACT',
          if (time == null)
            'clear_due_at': true
          else
            'due_at': time.toUtc().toIso8601String(),
        }, expectedVersion: t.version);
        undo.add(t.copyWith(version: saved.version));
      } on ApiProblemException catch (e) {
        error = e;
        if (e.isNetworkError ||
            e.isStructuredLimitError ||
            e.status == 401 ||
            e.status >= 500) {
          break;
        }
      }
    }
  } finally {
    for (final t in pending) {
      guard.release(t.taskId);
    }
    if (container.read(apiClientProvider) == api) {
      invalidateWorkspaceFromContainer(container);
      for (final t in pending) {
        container.invalidate(taskDetailProvider(t.taskId));
      }
    }
  }
  if (!context.mounted || !active()) return;
  if (error != null && (error.isStructuredLimitError || undo.isEmpty)) {
    await showApiErrorOrQuotaDialog(context: context, error: error);
    if (!active()) return;
  }
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        [
          '${l.batchUpdated} ${l.commonCountItems(undo.length)}',
          if (undo.length != tasks.length)
            '${l.batchSkipped} ${l.commonCountItems(tasks.length - undo.length)}',
        ].join(' · '),
      ),
      action: mode == _Batch.undo || undo.isEmpty
          ? null
          : SnackBarAction(
              label: l.taskUndoBtn,
              onPressed: () {
                if (active()) {
                  _applyBatch(context, undo.reversed.toList(), _Batch.undo);
                }
              },
            ),
    ),
  );
}

class OverdueActions extends StatelessWidget {
  const OverdueActions({super.key, required this.tasks, required this.busy});
  final List<TaskCard> tasks;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.oncueColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        children: [
          Text(
            '${l.timingOverdue} · ${l.commonCountItems(tasks.length)}',
            style: TextStyle(fontSize: 12, color: c.warn),
          ),
          PopupMenuButton<_Batch>(
            key: const ValueKey('batch-overdue'),
            enabled: !busy,
            onSelected: (mode) =>
                _applyBatch(Scaffold.of(context).context, tasks, mode),
            itemBuilder: (_) => [
              PopupMenuItem(value: _Batch.next, child: Text(l.batchNext)),
              PopupMenuItem(
                value: _Batch.tomorrow,
                child: Text(l.batchTomorrow),
              ),
              PopupMenuItem(
                value: _Batch.flexible,
                child: Text(l.schedMoveFlex),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.schedReschedule,
                    style: TextStyle(
                      fontSize: 12,
                      color: busy ? c.inkMuted : c.brand,
                    ),
                  ),
                  Icon(Icons.expand_more, size: 16, color: c.brand),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
