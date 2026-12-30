import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

import 'task_actions_card.dart';
import 'task_attachments_section.dart';
import 'task_checklist_section.dart';
import 'task_dependencies_section.dart';
import 'task_detail_providers.dart';
import 'task_handoff_section.dart';
import 'task_header_card.dart';
import 'task_history_section.dart';
import 'task_information_sections.dart';
import 'task_negotiations_section.dart';
import 'task_pending_diff_card.dart';
import 'task_schedule_section.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _titleCtrl = TextEditingController();
  final _deliverableCtrl = TextEditingController();
  final _newStepCtrl = TextEditingController();
  final List<TextEditingController> _stepCtrls = [];

  TaskCard? _hydratedTask;
  TaskScheduleDraft? _scheduleEdit;
  List<String>? _dependsOnEdit;
  bool _dirty = false;
  bool _saving = false;
  bool _allowNextPop = false;
  bool _externalUpdateAvailable = false;
  bool _didInit = false;
  ProviderSubscription<AsyncValue<CachedData<TaskCard>>>? _detailSub;

  @override
  void initState() {
    super.initState();
    _subscribeToTask(widget.taskId);
    _didInit = true;
  }

  @override
  void didUpdateWidget(covariant TaskDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.taskId != widget.taskId) {
      _hydratedTask = null;
      _saving = false;
      _scheduleEdit = null;
      _dependsOnEdit = null;
      _dirty = false;
      _externalUpdateAvailable = false;
      _subscribeToTask(widget.taskId);
    }
  }

  void _subscribeToTask(String taskId) {
    _detailSub?.close();
    _detailSub = ref.listenManual<AsyncValue<CachedData<TaskCard>>>(
      taskDetailProvider(taskId),
      (_, next) {
        final t = next.asData?.value.data;
        if (t != null) _onTaskReceived(t);
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _detailSub?.close();
    _titleCtrl.dispose();
    _deliverableCtrl.dispose();
    _newStepCtrl.dispose();
    for (final c in _stepCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _onTaskReceived(TaskCard task) {
    if (_hydratedTask?.taskId == task.taskId) {
      if (_hydratedTask!.version >= task.version) return;
      if (_dirty) {
        if (!_externalUpdateAvailable && mounted && _didInit) {
          setState(() => _externalUpdateAvailable = true);
        }
        return;
      }
    }
    if (!_didInit) {
      _applyTaskToFields(task);
    } else if (mounted) {
      setState(() => _applyTaskToFields(task));
    }
  }

  void _applyTaskToFields(TaskCard task) {
    _hydratedTask = task;
    _titleCtrl.text = task.title;
    _deliverableCtrl.text = task.deliverable ?? '';
    _newStepCtrl.clear();
    final oldCtrls = List<TextEditingController>.from(_stepCtrls);
    _stepCtrls
      ..clear()
      ..addAll(task.checklist.map((e) => TextEditingController(text: e)));
    if (_didInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final c in oldCtrls) {
          c.dispose();
        }
      });
    } else {
      for (final c in oldCtrls) {
        c.dispose();
      }
    }
    _scheduleEdit = null;
    _dependsOnEdit = null;
    _dirty = false;
    _allowNextPop = false;
    _externalUpdateAvailable = false;
  }

  void _addStepFromInput() {
    final clean = _newStepCtrl.text.trim();
    if (clean.isEmpty || _stepCtrls.length >= kMaxChecklistItems) return;
    if (visualWidth(clean) > kMaxChecklistItemVisualUnits) {
      showOnCueSnackBar(context, context.l10n.taskStepTooLong);
      return;
    }
    setState(() {
      _stepCtrls.add(TextEditingController(text: clean));
      _newStepCtrl.clear();
      _dirty = true;
    });
  }

  void _removeStepAt(int index) {
    setState(() {
      final removed = _stepCtrls.removeAt(index);
      _dirty = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
    });
  }

  Future<void> _copyTaskLink(TaskCard task) async {
    final publicBase =
        ref
            .read(authControllerProvider)
            .capabilities
            ?.site
            ?.publicBaseUrl
            .trim() ??
        '';
    final link = publicBase.isNotEmpty
        ? '${publicBase.replaceFirst(RegExp(r'/+$'), '')}/?task=${Uri.encodeQueryComponent(task.taskId)}'
        : 'oncue://tasks/${task.taskId}';
    await Clipboard.setData(ClipboardData(text: link));
    if (mounted) {
      showOnCueSnackBar(context, context.l10n.taskLinkCopied);
    }
  }

  Future<void> _openAddDependencyDialog(
    TaskCard task,
    List<TaskCard> scopeTasks,
    List<String> currentDependsOn,
  ) async {
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    final candidates = scopeTasks
        .where(
          (t) =>
              t.taskId != task.taskId &&
              t.scopeId == task.scopeId &&
              t.state != TaskState.cancelledNotice &&
              !currentDependsOn.contains(t.taskId),
        )
        .toList();

    final pickedId = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.taskDepsDialogTitle),
        content: SizedBox(
          width: 380,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: candidates.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(l10n.taskDepsDialogEmpty),
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: candidates.map((cand) {
                        final meta = TaskStateMeta.of(
                          cand.state,
                          c,
                          l10n: l10n,
                        );
                        return ListTile(
                          dense: true,
                          title: Text(
                            cand.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${formatTimeRange(cand.dueAt, cand.durationMinutes, cand.timeMode, locale: locale, l10n: l10n)} · ${meta.label}',
                            style: OnCueTextStyles.monoNum(
                              TextStyle(fontSize: 11, color: c.inkMuted),
                            ),
                          ),
                          onTap: () => Navigator.of(ctx).pop(cand.taskId),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
    if (pickedId != null && mounted) {
      setState(() {
        _dependsOnEdit = [...currentDependsOn, pickedId];
        _dirty = true;
      });
    }
  }

  bool _canSave(TaskCard task, {required bool scheduleBlocked}) =>
      !_saving &&
      !_externalUpdateAvailable &&
      _dirty &&
      !scheduleBlocked &&
      _hydratedTask?.taskId == task.taskId &&
      _hydratedTask?.version == task.version &&
      task.state != TaskState.done &&
      task.state != TaskState.cancelledNotice;

  Future<void> _saveEdits(TaskCard task) async {
    final base = _hydratedTask;
    if (base == null || !_canSave(task, scheduleBlocked: false)) return;
    final l10n = context.l10n;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty || visualWidth(title) > kMaxTitleVisualUnits) {
      showOnCueSnackBar(context, l10n.taskTitleInvalid(kMaxTitleVisualUnits));
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;

    final allSteps = [
      ..._stepCtrls.map((c) => c.text.trim()),
      if (_newStepCtrl.text.trim().isNotEmpty) _newStepCtrl.text.trim(),
    ].where((e) => e.isNotEmpty).toList();
    if (allSteps.length > kMaxChecklistItems ||
        allSteps.any((e) => visualWidth(e) > kMaxChecklistItemVisualUnits)) {
      showOnCueSnackBar(context, l10n.qcStepsTooLong);
      return;
    }

    final deliverable = _deliverableCtrl.text.trim();
    if (deliverable.length > 500) {
      showOnCueSnackBar(context, l10n.qcDeliverableTooLong);
      return;
    }
    final edit = _scheduleEdit;
    if (edit != null && edit.mode == TimeMode.exact && edit.dueLocal == null) {
      return;
    }
    final original = scheduleForTask(base);
    final safeEditDur = edit?.durationMinutes.clamp(1, kMaxTaskDurationMinutes);
    final patch = <String, dynamic>{
      if (title != base.title) 'title': title,
      if (!listEquals(allSteps, base.checklist)) 'checklist': allSteps,
      if (deliverable != (base.deliverable ?? ''))
        if (deliverable.isEmpty)
          'clear_deliverable': true
        else
          'deliverable': deliverable,
      if (edit != null) ...{
        if (edit.mode != original.mode)
          'time_mode': edit.mode.name.toUpperCase(),
        if (edit.mode == TimeMode.exact &&
            (edit.mode != original.mode || edit.dueLocal != original.dueLocal))
          'due_at': edit.dueLocal!.toUtc().toIso8601String(),
        if (edit.mode != TimeMode.exact && original.dueLocal != null)
          'clear_due_at': true,
        if (edit.mode == TimeMode.flexible &&
            edit.flexWindowEndLocal != null &&
            (edit.mode != original.mode ||
                edit.flexWindowEndLocal != original.flexWindowEndLocal))
          'flex_window_end': edit.flexWindowEndLocal!.toUtc().toIso8601String(),
        if (original.flexWindowEndLocal != null &&
            (edit.mode != TimeMode.flexible ||
                edit.flexWindowEndLocal == null))
          'clear_flex_window_end': true,
        if (safeEditDur != original.durationMinutes)
          'duration_minutes': safeEditDur,
      },
      if (_dependsOnEdit != null && !listEquals(_dependsOnEdit, base.dependsOn))
        'depends_on': _dependsOnEdit,
    };
    if (patch.isEmpty) {
      setState(() => _applyTaskToFields(base));
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = await api.patchTask(
        base.taskId,
        patch,
        expectedVersion: base.version,
      );
      if (!mounted || widget.taskId != base.taskId) return;
      final latest = ref
          .read(taskDetailProvider(base.taskId))
          .valueOrNull
          ?.data;
      invalidateWorkspaceData(ref);
      ref.invalidate(taskDetailProvider(task.taskId));
      setState(
        () => _applyTaskToFields(
          latest != null && latest.version > updated.version ? latest : updated,
        ),
      );
      if (mounted) {
        showOnCueSnackBar(context, context.l10n.taskSavedToast);
      }
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      if (e.status == 409 || e.status == 412) {
        invalidateWorkspaceData(ref);
        ref.invalidate(taskDetailProvider(task.taskId));
      }
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted && widget.taskId == base.taskId) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentUserId =
        ref.watch(authControllerProvider.select((s) => s.user?.userId)) ?? '';
    final detailAsync = ref.watch(taskDetailProvider(widget.taskId));
    final scopesById = ref.watch(scopesByIdProvider);
    final membersByScope =
        ref.watch(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};

    final scheduleData = ref.watch(myScheduleProvider).valueOrNull?.data;
    final scopeId = detailAsync.valueOrNull?.data.scopeId;
    final teamData =
        scopeId != null &&
            !scopeId.startsWith('personal/') &&
            detailAsync.valueOrNull?.isFromOfflineCache == false
        ? ref.watch(teamScheduleProvider(scopeId)).asData?.value.data
        : null;
    final personalTasks = <TaskCard>[
      ...?scheduleData?.scheduledTasks,
      ...?scheduleData?.flexTasks,
    ];
    final tasksById = {
      for (final t in personalTasks) t.taskId: t,
      for (final t in teamData?.scheduledTasks ?? const <TaskCard>[])
        t.taskId: t,
      for (final t in teamData?.flexTasks ?? const <TaskCard>[]) t.taskId: t,
    };
    final allTasksList = tasksById.values.toList();

    final loadedTask = detailAsync.asData?.value;
    final offline = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final edit = _scheduleEdit;
    final checkTime = edit != null && edit.mode == TimeMode.exact;
    final preview =
        checkTime &&
            edit.dueLocal != null &&
            !offline &&
            loadedTask != null &&
            !loadedTask.isFromOfflineCache
        ? ref.watch(
            taskPreviewProvider((
              taskId: widget.taskId,
              dueAt: edit.dueLocal!,
              durationMinutes: edit.durationMinutes,
            )),
          )
        : null;
    final scheduleBlocked =
        checkTime &&
        (edit.dueLocal == null ||
            preview?.isLoading == true ||
            preview?.valueOrNull?.hasHardConflict == true);
    final showSaveButton =
        loadedTask != null &&
        !loadedTask.isFromOfflineCache &&
        !offline &&
        _dirty &&
        loadedTask.data.state != TaskState.done &&
        loadedTask.data.state != TaskState.cancelledNotice;
    final canSaveShortcut =
        showSaveButton &&
        _canSave(loadedTask.data, scheduleBlocked: scheduleBlocked);
    final isMac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

    return PopScope(
      canPop: !_dirty || _allowNextPop,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await showConfirmDialog(
          context: context,
          title: l10n.taskDiscardTitle,
          message: l10n.taskDiscardMsg,
          confirmLabel: l10n.taskDiscardConfirm,
          cancelLabel: l10n.taskDiscardCancel,
          destructive: true,
        );
        if (discard && mounted) {
          setState(() => _allowNextPop = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).maybePop();
          });
        }
      },
      child: CallbackShortcuts(
        bindings: {
          if (canSaveShortcut)
            SingleActivator(
              LogicalKeyboardKey.keyS,
              meta: isMac,
              control: !isMac,
            ): () =>
                _saveEdits(loadedTask.data),
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.taskDetailTitle,
              style: const TextStyle(fontSize: 16),
            ),
            actions: [
              if (loadedTask != null)
                IconButton(
                  key: const ValueKey('task-copy-link-btn'),
                  tooltip: l10n.taskCopyLinkTooltip,
                  onPressed: () => _copyTaskLink(loadedTask.data),
                  icon: const Icon(Icons.link, size: 19),
                ),
              if (showSaveButton)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton(
                    key: const ValueKey('task-save-btn'),
                    onPressed: !canSaveShortcut
                        ? null
                        : () => _saveEdits(loadedTask.data),
                    child: Text(
                      _saving ? l10n.commonSaving : l10n.taskSaveChangesBtn,
                    ),
                  ),
                ),
            ],
          ),
          body: detailAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ErrorRetryCard(
                  message: formatLocalizedError(
                    err,
                    l10n,
                    fallback: l10n.taskLoadFailed,
                  ),
                  onRetry: () =>
                      ref.invalidate(taskDetailProvider(widget.taskId)),
                ),
              ),
            ),
            data: (cached) {
              final task = cached.data;
              final revision = (taskId: task.taskId, version: task.version);
              final offlineOnly = offline || cached.isFromOfflineCache;
              final isReadOnly =
                  offlineOnly ||
                  _saving ||
                  task.state == TaskState.done ||
                  task.state == TaskState.cancelledNotice;
              final scope = scopesById[task.scopeId];
              final scopeMembers =
                  membersByScope[task.scopeId] ?? const <ScopeMember>[];
              final isPersonal = task.scopeId.startsWith('personal/');
              final effectiveDependsOn = _dependsOnEdit ?? task.dependsOn;

              return OnCueContentContainer(
                maxWidth: 760,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
                  children: [
                    if (cached.isFromOfflineCache)
                      OfflineCacheBanner(
                        cachedAt: cached.cachedAt,
                        onRetry: () =>
                            ref.invalidate(taskDetailProvider(widget.taskId)),
                      ),
                    if (_externalUpdateAvailable)
                      OnCueBanner(
                        key: const ValueKey('task-external-update-banner'),
                        icon: Icons.sync_problem,
                        tone: OnCueBannerTone.warn,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        message: l10n.taskExternalUpdateBanner(task.version),
                        trailing: TextButton(
                          key: const ValueKey('task-reload-latest-btn'),
                          onPressed: _saving
                              ? null
                              : () async {
                                  final ok = await showConfirmDialog(
                                    context: context,
                                    title: l10n.taskDiscardTitle,
                                    message: l10n.taskDiscardMsg,
                                    confirmLabel: l10n.commonReload,
                                    cancelLabel: l10n.taskDiscardCancel,
                                    destructive: true,
                                  );
                                  if (ok && mounted) {
                                    final current = ref
                                        .read(taskDetailProvider(widget.taskId))
                                        .valueOrNull
                                        ?.data;
                                    if (current != null) {
                                      setState(
                                        () => _applyTaskToFields(current),
                                      );
                                    }
                                  }
                                },
                          child: Text(l10n.commonReload),
                        ),
                      ),
                    TaskHeaderCard(
                      members: scopeMembers,
                      currentUserId: currentUserId,
                      allowActions: !isReadOnly && !_dirty,
                      task: task,
                      scope: scope,
                      titleController: _titleCtrl,
                      isReadOnly: isReadOnly,
                      onTitleChanged: () => setState(() => _dirty = true),
                    ),
                    const SizedBox(height: 12),
                    if (!offlineOnly && !_saving && !_dirty) ...[
                      TaskActionsCard(
                        task: task,
                        currentUserId: currentUserId,
                        scopeMembers: scopeMembers,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (task.pendingDiff.isNotEmpty) ...[
                      TaskPendingDiffCard(
                        pendingDiff: task.pendingDiff,
                        membersById: {
                          for (final member in scopeMembers)
                            member.userId: member,
                        },
                        tasksById: tasksById,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TaskChecklistSection(
                      stepControllers: _stepCtrls,
                      newStepController: _newStepCtrl,
                      deliverableController: _deliverableCtrl,
                      isReadOnly: isReadOnly,
                      onChanged: () => setState(() => _dirty = true),
                      onAddStep: _addStepFromInput,
                      onRemoveStepAt: _removeStepAt,
                    ),
                    const SizedBox(height: 12),
                    if (task.missingSlots.isNotEmpty) ...[
                      MissingSlotsSection(task: task, isReadOnly: isReadOnly),
                      const SizedBox(height: 12),
                    ],
                    TaskScheduleSection(
                      task: task,
                      draft: _scheduleEdit,
                      isReadOnly: isReadOnly,
                      onChanged: (schedule) => setState(() {
                        _scheduleEdit = schedule;
                        _dirty = true;
                      }),
                    ),
                    const SizedBox(height: 12),
                    TaskDependenciesSection(
                      dependsOn: effectiveDependsOn,
                      tasksById: tasksById,
                      isReadOnly: isReadOnly,
                      onOpenDependency: (depId) =>
                          GoRouter.maybeOf(context)?.push('/tasks/$depId'),
                      onAddPressed: () => _openAddDependencyDialog(
                        task,
                        allTasksList,
                        effectiveDependsOn,
                      ),
                      onRemoveDependency: (depId) => setState(() {
                        _dependsOnEdit = effectiveDependsOn
                            .where((id) => id != depId)
                            .toList();
                        _dirty = true;
                      }),
                    ),
                    const SizedBox(height: 12),
                    if (!isPersonal &&
                        !isReadOnly &&
                        scopeMembers.isNotEmpty &&
                        (task.permissions?.canAssignOthers ?? true)) ...[
                      TaskHandoffSection(
                        key: ValueKey(revision),
                        task: task,
                        scopeMembers: scopeMembers,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (!isPersonal)
                      TaskNegotiationsSection(
                        key: ValueKey(('neg', revision)),
                        task: task,
                        revision: revision,
                        scopeMembers: scopeMembers,
                        currentUserId: currentUserId,
                        isReadOnly: isReadOnly,
                      ),
                    if (task.linkedFacts.isNotEmpty) ...[
                      LinkedFactsSection(task: task, isReadOnly: isReadOnly),
                      const SizedBox(height: 12),
                    ],
                    TaskAttachmentsSection(
                      key: ValueKey(task.taskId),
                      revision: revision,
                      isReadOnly: isReadOnly,
                      scopeId: task.scopeId,
                    ),
                    const SizedBox(height: 12),
                    TaskHistorySection(
                      key: ValueKey('history-${task.taskId}'),
                      revision: revision,
                      sourceText: task.sourceText,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
