import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
      if (_hydratedTask?.version == task.version) return;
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
    if (clean.isEmpty || _stepCtrls.length >= 3) return;
    if (clean.length > 25) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('每项执行步骤不可超过 25 字')));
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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已复制任务链接')));
    }
  }

  Future<void> _openAddDependencyDialog(
    TaskCard task,
    List<TaskCard> scopeTasks,
    List<String> currentDependsOn,
  ) async {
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
        title: const Text('添加前置依赖'),
        content: SizedBox(
          width: 380,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: candidates.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('当前工作区暂无可关联的其他任务'),
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: candidates.map((cand) {
                        final meta = TaskStateMeta.of(cand.state, c);
                        return ListTile(
                          dense: true,
                          title: Text(
                            cand.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${formatTimeRange(cand.dueAt, cand.durationMinutes, cand.timeMode)} · ${meta.label}',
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
            child: const Text('取消'),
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

  Future<void> _saveEdits(TaskCard task) async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty || visualWidth(title) > kMaxTitleVisualUnits) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('标题不能为空且视觉长度不可超过 30 单位')));
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;

    final allSteps = [
      ..._stepCtrls.map((c) => c.text.trim()),
      if (_newStepCtrl.text.trim().isNotEmpty) _newStepCtrl.text.trim(),
    ].where((e) => e.isNotEmpty).toList();
    if (allSteps.length > 3 || allSteps.any((e) => e.length > 25)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('执行步骤最多 3 项，每项不超过 25 字')));
      return;
    }

    final deliverable = _deliverableCtrl.text.trim();
    if (deliverable.length > 500) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('交付物说明不可超过 500 字')));
      return;
    }
    final schedule = _scheduleEdit ?? scheduleForTask(task);
    final dependsOn = _dependsOnEdit ?? task.dependsOn;
    setState(() => _saving = true);
    try {
      final updated = await api.patchTask(task.taskId, {
        'title': title,
        'checklist': allSteps,
        'deliverable': deliverable.isEmpty ? null : deliverable,
        'clear_deliverable': deliverable.isEmpty,
        'time_mode': schedule.mode.name.toUpperCase(),
        'due_at': schedule.mode == TimeMode.exact && schedule.dueLocal != null
            ? schedule.dueLocal!.toUtc().toIso8601String()
            : null,
        'clear_due_at':
            schedule.mode != TimeMode.exact || schedule.dueLocal == null,
        'duration_minutes': schedule.durationMinutes,
        'depends_on': dependsOn,
      }, expectedVersion: task.version);
      if (!mounted) return;
      invalidateWorkspaceData(ref);
      ref.invalidate(taskDetailProvider(task.taskId));
      setState(() {
        _dirty = false;
        _applyTaskToFields(updated);
      });
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('日程详情已保存')));
      }
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      if (e.status == 409) {
        invalidateWorkspaceData(ref);
        ref.invalidate(taskDetailProvider(task.taskId));
      }
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        ref.watch(authControllerProvider.select((s) => s.user?.userId)) ?? '';
    final detailAsync = ref.watch(taskDetailProvider(widget.taskId));
    final scopesById = ref.watch(scopesByIdProvider);
    final membersByScope =
        ref.watch(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
    final membersById = ref.watch(membersByIdProvider);
    final scheduleData = ref.watch(myScheduleProvider).valueOrNull?.data;
    final allTasksList = <TaskCard>[
      ...?scheduleData?.scheduledTasks,
      ...?scheduleData?.flexTasks,
    ];
    final tasksById = {for (final t in allTasksList) t.taskId: t};

    final loadedTask = detailAsync.asData?.value;
    final showSaveButton =
        loadedTask != null &&
        !loadedTask.isFromOfflineCache &&
        _dirty &&
        loadedTask.data.state != TaskState.cancelledNotice;
    final canSaveShortcut = showSaveButton && !_saving;
    final isMac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

    return PopScope(
      canPop: !_dirty || _allowNextPop,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await showConfirmDialog(
          context: context,
          title: '放弃未保存的修改？',
          message: '当前任务详情还有未保存的编辑内容，离开后将丢失这些改动。',
          confirmLabel: '放弃并离开',
          cancelLabel: '继续编辑',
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
            title: const Text('任务详情', style: TextStyle(fontSize: 16)),
            actions: [
              if (loadedTask != null)
                IconButton(
                  key: const ValueKey('task-copy-link-btn'),
                  tooltip: '复制任务链接',
                  onPressed: () => _copyTaskLink(loadedTask.data),
                  icon: const Icon(Icons.link, size: 19),
                ),
              if (showSaveButton)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton(
                    key: const ValueKey('task-save-btn'),
                    onPressed: _saving
                        ? null
                        : () => _saveEdits(loadedTask.data),
                    child: Text(_saving ? '保存中…' : '保存修改'),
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
                  message: formatFriendlyError(err, fallback: '加载任务详情失败，请稍后重试'),
                  onRetry: () =>
                      ref.invalidate(taskDetailProvider(widget.taskId)),
                ),
              ),
            ),
            data: (cached) {
              final task = cached.data;
              final revision = (taskId: task.taskId, version: task.version);
              final isReadOnly = cached.isFromOfflineCache;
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
                    if (isReadOnly)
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
                        message: '远端任务已更新（v${task.version}），点此重新加载最新内容',
                        trailing: TextButton(
                          key: const ValueKey('task-reload-latest-btn'),
                          onPressed: () =>
                              setState(() => _applyTaskToFields(task)),
                          child: const Text('重新加载'),
                        ),
                      ),
                    TaskHeaderCard(
                      task: task,
                      scope: scope,
                      titleController: _titleCtrl,
                      isReadOnly: isReadOnly,
                      onTitleChanged: () => setState(() => _dirty = true),
                    ),
                    const SizedBox(height: 12),
                    if (!isReadOnly) ...[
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
                        membersById: membersById,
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
