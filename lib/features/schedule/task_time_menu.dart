import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

Future<void> _performReschedule({
  required ProviderContainer container,
  required OnCueApiClient api,
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required TaskCard task,
  required DateTime? start,
  required int duration,
  required TimeMode mode,
  required bool allowUndo,
  BuildContext? originContext,
}) async {
  void refresh() {
    invalidateWorkspaceFromContainer(container);
    container.invalidate(taskDetailProvider(task.taskId));
  }

  await container.read(inFlightTaskActionsProvider.notifier).runGuarded<void>(
    task.taskId,
    () async {
      try {
        if (container.read(apiClientProvider) != api ||
            container.read(authControllerProvider).isOfflineSession) {
          return;
        }
        if (start != null) {
          final impact = await api.ripplePreview(
            task.taskId,
            proposedDueAt: start,
            proposedDurationMinutes: duration,
          );
          if (container.read(apiClientProvider) != api ||
              container.read(authControllerProvider).isOfflineSession) {
            return;
          }
          if (impact.hasHardConflict) {
            if (messenger.mounted) {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.errHardLockConflict)),
              );
            }
            return;
          }
        }
        final saved = await api.patchTask(task.taskId, {
          'time_mode': mode.name.toUpperCase(),
          if (duration != task.durationMinutes) 'duration_minutes': duration,
          if (start == null)
            'clear_due_at': true
          else
            'due_at': start.toUtc().toIso8601String(),
        }, expectedVersion: task.version);
        refresh();
        if (allowUndo) {
          container
              .read(pendingUndoProvider.notifier)
              .set(
                PendingUndoAction(
                  api: api,
                  expiresAt: DateTime.now().add(const Duration(seconds: 10)),
                  run: () async {
                    if (container.read(apiClientProvider) != api ||
                        container
                            .read(authControllerProvider)
                            .isOfflineSession) {
                      return;
                    }
                    await _performReschedule(
                      container: container,
                      api: api,
                      messenger: messenger,
                      l10n: l10n,
                      task: saved,
                      start: task.dueAt?.toLocal(),
                      duration: task.durationMinutes,
                      mode: task.timeMode,
                      allowUndo: false,
                    );
                  },
                ),
              );
        }
        if (messenger.mounted) {
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.schedMoved),
              action: !allowUndo
                  ? null
                  : SnackBarAction(
                      label: l10n.taskUndoBtn,
                      onPressed: () {
                        container.read(pendingUndoProvider.notifier).clear();
                        if (container.read(apiClientProvider) != api ||
                            container
                                .read(authControllerProvider)
                                .isOfflineSession) {
                          return;
                        }
                        unawaited(
                          _performReschedule(
                            container: container,
                            api: api,
                            messenger: messenger,
                            l10n: l10n,
                            task: saved,
                            start: task.dueAt?.toLocal(),
                            duration: task.durationMinutes,
                            mode: task.timeMode,
                            allowUndo: false,
                          ),
                        );
                      },
                    ),
            ),
          );
        }
      } on ApiProblemException catch (e) {
        if (e.status == 409 || e.status == 412) refresh();
        if (originContext != null && originContext.mounted) {
          await showApiErrorOrQuotaDialog(context: originContext, error: e);
        } else if (messenger.mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text(localizeApiProblem(e, l10n))),
          );
        }
      } on Exception catch (e) {
        if (messenger.mounted) {
          messenger.showSnackBar(SnackBar(content: Text('$e')));
        }
      }
    },
  );
}

Future<void> rescheduleTask(
  BuildContext source,
  TaskCard task,
  DateTime? start,
  int duration, {
  TimeMode mode = TimeMode.exact,
  bool allowUndo = true,
}) async {
  final context = Scaffold.maybeOf(source)?.context ?? source;
  final container = ProviderScope.containerOf(context, listen: false);
  final api = container.read(apiClientProvider);
  if (api == null || container.read(authControllerProvider).isOfflineSession) {
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final l10n = source.l10n;
  await _performReschedule(
    container: container,
    api: api,
    messenger: messenger,
    l10n: l10n,
    task: task,
    start: start,
    duration: duration,
    mode: mode,
    allowUndo: allowUndo,
    originContext: context,
  );
}

enum _Move { nextHour, tomorrow, choose, flexible }

class TaskTimeMenu extends StatelessWidget {
  const TaskTimeMenu({
    super.key,
    required this.task,
    required this.busy,
    this.inline = false,
  });
  final TaskCard task;
  final bool busy;
  final bool inline;

  Future<void> _move(BuildContext context, _Move move) async {
    final now = DateTime.now();
    final start = switch (move) {
      _Move.nextHour => DateTime(now.year, now.month, now.day, now.hour + 1),
      _Move.tomorrow => DateTime(now.year, now.month, now.day + 1, 10),
      _Move.choose => await pickLocalDateTime(context, initial: task.dueAt),
      _Move.flexible => null,
    };
    if (!context.mounted || (start == null && move != _Move.flexible)) return;
    await rescheduleTask(
      context,
      task,
      start,
      task.durationMinutes,
      mode: start == null ? TimeMode.flexible : TimeMode.exact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = {
      _Move.nextHour: l10n.schedNextHour,
      _Move.tomorrow: l10n.dateTomorrowChip,
      _Move.choose: l10n.schedChooseStart,
      if (task.timeMode != TimeMode.flexible)
        _Move.flexible: l10n.schedMoveFlex,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (inline)
          for (final move in [_Move.nextHour, _Move.tomorrow])
            TextButton(
              onPressed: busy ? null : () => _move(context, move),
              child: Text(options[move]!, style: const TextStyle(fontSize: 12)),
            ),
        PopupMenuButton<_Move>(
          tooltip: l10n.schedReschedule,
          enabled: !busy,
          onSelected: (move) => _move(context, move),
          itemBuilder: (_) => [
            for (final option in options.entries)
              PopupMenuItem(value: option.key, child: Text(option.value)),
          ],
          child: const SizedBox.square(
            dimension: 34,
            child: Icon(Icons.more_horiz, size: 18),
          ),
        ),
      ],
    );
  }
}
