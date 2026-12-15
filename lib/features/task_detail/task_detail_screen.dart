import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  bool _dirty = false;
  bool _saving = false;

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
    if (!force &&
        _hydratedTask?.taskId == task.taskId &&
        (_hydratedTask?.version == task.version || _dirty)) {
      return;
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
    _dirty = false;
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('任务详情', style: TextStyle(fontSize: 16)),
        actions: [
          detailAsync.whenOrNull(
                data: (cached) =>
                    !cached.isFromOfflineCache &&
                        _dirty &&
                        cached.data.state != TaskState.cancelledNotice
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilledButton(
                          onPressed: _saving
                              ? null
                              : () => _saveEdits(cached.data),
                          child: Text(_saving ? '保存中…' : '保存修改'),
                        ),
                      )
                    : null,
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorRetryCard(
              message: formatFriendlyError(err, fallback: '加载任务详情失败，请稍后重试'),
              onRetry: () => ref.invalidate(taskDetailProvider(widget.taskId)),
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
          final accent = parseHexColor(scope?.accentColor, fallback: c.brand);
          final titleUnits = visualWidth(_titleCtrl.text.trim());

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
                children: [
                  if (isReadOnly)
                    OfflineCacheBanner(
                      cachedAt: cached.cachedAt,
                      onRetry: () =>
                          ref.invalidate(taskDetailProvider(widget.taskId)),
                    ),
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
                  // Pending Diff Alert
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
                            TextField(
                              controller: _newStepCtrl,
                              maxLength: 25,
                              decoration: const InputDecoration(
                                hintText: '添加新执行步骤…',
                                counterText: '',
                              ),
                              onChanged: (_) => setState(() => _dirty = true),
                              onSubmitted: (val) {
                                final clean = val.trim();
                                if (clean.isEmpty || _stepCtrls.length >= 3) {
                                  return;
                                }
                                setState(() {
                                  _stepCtrls.add(
                                    TextEditingController(text: clean),
                                  );
                                  _newStepCtrl.clear();
                                  _dirty = true;
                                });
                              },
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

                  // Missing Slots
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

                  // Linked Facts & Semantic Ack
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
            ),
          );
        },
      ),
    );
  }
}
