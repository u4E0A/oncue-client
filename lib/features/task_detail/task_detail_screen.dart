import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../auth/auth_controller.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

import 'task_actions_card.dart';
import 'task_attachments_section.dart';
import 'task_handoff_section.dart';
import 'task_history_section.dart';
import 'task_information_sections.dart';
import 'task_negotiations_section.dart';
import 'task_schedule_section.dart';

String _diffFieldLabel(String fieldName) {
  return switch (fieldName) {
    'title' => '任务标题',
    'checklist' => '执行步骤',
    'deliverable' => '交付物',
    'due_at' => '开始时间',
    'duration_minutes' => '预计时长',
    'time_mode' => '时间模式',
    'depends_on' => '前置依赖',
    'rigidity' => '锁定状态',
    _ => fieldName,
  };
}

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

  @override
  void dispose() {
    _titleCtrl.dispose();
    _deliverableCtrl.dispose();
    _newStepCtrl.dispose();
    for (final c in _stepCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _hydrateFromTask(TaskCard task, {bool force = false}) {
    if (!force && _hydratedTask?.taskId == task.taskId) {
      if (_hydratedTask?.version == task.version) {
        return;
      }
      if (_dirty) {
        if (!_externalUpdateAvailable) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _dirty && !_externalUpdateAvailable) {
              setState(() => _externalUpdateAvailable = true);
            }
          });
        }
        return;
      }
    }
    _hydratedTask = task;
    _titleCtrl.text = task.title;
    _deliverableCtrl.text = task.deliverable ?? '';
    _newStepCtrl.clear();
    for (final c in _stepCtrls) {
      c.dispose();
    }
    _stepCtrls
      ..clear()
      ..addAll(task.checklist.map((e) => TextEditingController(text: e)));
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('每项执行步骤不可超过 25 字')),
      );
      return;
    }
    setState(() {
      _stepCtrls.add(TextEditingController(text: clean));
      _newStepCtrl.clear();
      _dirty = true;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已复制任务链接')),
      );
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
    final checklist = allSteps;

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
        'checklist': checklist,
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
      _dirty = false;
      _hydrateFromTask(updated, force: true);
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
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final currentUserId = auth.user?.userId ?? '';
    final detailAsync = ref.watch(taskDetailProvider(widget.taskId));
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};
    final membersByScope =
        ref.watch(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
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
            ): () => _saveEdits(loadedTask.data),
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
                  message: formatFriendlyError(
                    err,
                    fallback: '加载任务详情失败，请稍后重试',
                  ),
                  onRetry: () =>
                      ref.invalidate(taskDetailProvider(widget.taskId)),
                ),
              ),
            ),
            data: (cached) {
              final task = cached.data;
              final revision = (taskId: task.taskId, version: task.version);
              _hydrateFromTask(task);

              final isReadOnly = cached.isFromOfflineCache;
              final scope = scopesById[task.scopeId];
              final scopeMembers =
                  membersByScope[task.scopeId] ?? const <ScopeMember>[];
              final isPersonal = task.scopeId.startsWith('personal/');
              final stateMeta = TaskStateMeta.of(task.state, c);
              final accent = parseHexColor(
                scope?.accentColor,
                fallback: c.brand,
              );
              final titleUnits = visualWidth(_titleCtrl.text.trim());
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
                    if (_externalUpdateAvailable) ...[
                      Container(
                        key: const ValueKey('task-external-update-banner'),
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: c.warnSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: c.warn.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.sync_problem, size: 16, color: c.warn),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '远端任务已更新（v${task.version}），点此重新加载最新内容',
                                style: TextStyle(fontSize: 12, color: c.warn),
                              ),
                            ),
                            TextButton(
                              key: const ValueKey('task-reload-latest-btn'),
                              onPressed: () => setState(
                                () => _hydrateFromTask(task, force: true),
                              ),
                              child: const Text('重新加载'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Header card & Title
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isPersonal
                                      ? '个人空间'
                                      : (scope?.name ?? task.scopeId),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stateMeta.badgeBackground,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    stateMeta.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: stateMeta.color,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'v${task.version}',
                                  style: OnCueTextStyles.monoNum(
                                    TextStyle(fontSize: 11, color: c.inkFaint),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _titleCtrl,
                              enabled: !isReadOnly,
                              maxLength: 30,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                              decoration: InputDecoration(
                                counterText: '$titleUnits/$kMaxTitleVisualUnits',
                              ),
                              onChanged: (_) => setState(() => _dirty = true),
                            ),
                          ],
                        ),
                      ),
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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.confirmSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: c.confirm.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '任务内容有变更，请核对后确认',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: c.confirm,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...task.pendingDiff.map(
                              (d) => Text(
                                '${_diffFieldLabel(d.fieldName)}：${d.before} → ${d.after}',
                                style: TextStyle(fontSize: 12, color: c.inkSec),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Checklist & Deliverable
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '执行步骤（最多 3 项）',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (var i = 0; i < _stepCtrls.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _stepCtrls[i],
                                        enabled: !isReadOnly,
                                        maxLength: 25,
                                        decoration: InputDecoration(
                                          labelText: '步骤 ${i + 1}',
                                          counterText: '',
                                        ),
                                        onChanged: (_) =>
                                            setState(() => _dirty = true),
                                      ),
                                    ),
                                    if (!isReadOnly)
                                      IconButton(
                                        onPressed: () {
                                          setState(() {
                                            _stepCtrls.removeAt(i).dispose();
                                            _dirty = true;
                                          });
                                        },
                                        icon: const Icon(Icons.close, size: 16),
                                      ),
                                  ],
                                ),
                              ),
                            if (!isReadOnly && _stepCtrls.length < 3)
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _newStepCtrl,
                                      maxLength: 25,
                                      decoration: const InputDecoration(
                                        hintText: '添加新执行步骤…',
                                        counterText: '',
                                      ),
                                      onChanged: (_) =>
                                          setState(() => _dirty = true),
                                      onSubmitted: (_) => _addStepFromInput(),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton.filledTonal(
                                    key: const ValueKey('task-add-step-btn'),
                                    tooltip: '添加步骤',
                                    onPressed: _addStepFromInput,
                                    icon: const Icon(Icons.add, size: 18),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _deliverableCtrl,
                              enabled: !isReadOnly,
                              maxLength: 500,
                              decoration: const InputDecoration(labelText: '交付物'),
                              onChanged: (_) => setState(() => _dirty = true),
                            ),
                          ],
                        ),
                      ),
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

                    // Dependencies section
                    _DependenciesSection(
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

                    // Handoff + Radar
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

class _DependenciesSection extends StatelessWidget {
  const _DependenciesSection({
    required this.dependsOn,
    required this.tasksById,
    required this.isReadOnly,
    required this.onOpenDependency,
    required this.onAddPressed,
    required this.onRemoveDependency,
  });

  final List<String> dependsOn;
  final Map<String, TaskCard> tasksById;
  final bool isReadOnly;
  final void Function(String taskId) onOpenDependency;
  final VoidCallback onAddPressed;
  final void Function(String taskId) onRemoveDependency;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Card(
      key: const ValueKey('task-dependencies-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '前置依赖（${dependsOn.length}）',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                const Spacer(),
                if (!isReadOnly)
                  TextButton.icon(
                    key: const ValueKey('task-add-dep-btn'),
                    onPressed: onAddPressed,
                    icon: const Icon(Icons.add_link, size: 16),
                    label: const Text('添加前置'),
                  ),
              ],
            ),
            if (dependsOn.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '暂无前置任务限制',
                  style: TextStyle(fontSize: 12, color: c.inkMuted),
                ),
              )
            else ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: dependsOn.map((depId) {
                  final dep = tasksById[depId];
                  final stateMeta = dep != null
                      ? TaskStateMeta.of(dep.state, c)
                      : null;
                  return InputChip(
                    label: Text(
                      dep != null
                          ? '${dep.title} · ${stateMeta!.label}'
                          : '前置任务 ($depId)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    avatar: stateMeta != null
                        ? CircleAvatar(
                            radius: 4,
                            backgroundColor: stateMeta.color,
                          )
                        : null,
                    onPressed: () => onOpenDependency(depId),
                    onDeleted: isReadOnly
                        ? null
                        : () => onRemoveDependency(depId),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
