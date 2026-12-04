import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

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

String _auditActionLabel(String action) {
  return switch (action) {
    'create' => '创建任务',
    'patch' => '编辑详情',
    'accept' => '接受任务',
    'decline' => '直接拒绝',
    'request_reschedule' => '申请改期',
    'complete' => '标记完成',
    'undo_complete' => '撤销完成',
    'handoff' => '转派他人',
    'complete_and_relay' => '完成并交接',
    'toggle_rigidity' => '切换锁定状态',
    'cancel' => '取消任务',
    'ack_cancel' => '知晓取消通知',
    'fill_slot' => '补充待定信息',
    'request_slot_fill' => '请求补充信息',
    'negotiation_submitted' => '发起协商',
    'negotiation_accept' => '采纳协商建议',
    'negotiation_counter' => '提出替代方案',
    'negotiation_reject' => '维持原安排',
    'negotiation_reassign' => '协商转派',
    'negotiation_release_unassigned' => '转为待指派',
    'negotiation_cancel_task' => '同意取消任务',
    'attachment_added' => '上传附件',
    'attachment_removed' => '删除附件',
    _ => action,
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
  TimeMode _timeMode = TimeMode.tbd;
  DateTime? _dueLocal;
  int _durationMin = 60;
  String _handoffTarget = '';
  bool _dirty = false;
  bool _saving = false;

  RippleImpact? _ripple;
  Timer? _rippleDebounce;
  RadarSnapshot? _handoffRadar;
  List<TaskAttachmentItem> _attachments = const [];
  bool _loadingAttachments = false;
  bool _uploadingAttachment = false;
  List<TaskAuditItem> _audits = const [];
  bool _showHistory = false;

  @override
  void dispose() {
    _rippleDebounce?.cancel();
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
    _timeMode = task.timeMode;
    _dueLocal = task.dueAt?.toLocal();
    _durationMin = task.durationMinutes;
    _handoffTarget = task.assigneeId;
    _dirty = false;
    _ripple = null;
    _handoffRadar = null;
    final targetTaskId = task.taskId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _hydratedTask?.taskId == targetTaskId) {
        unawaited(_loadSideData(targetTaskId));
      }
    });
  }

  Future<void> _loadSideData(String taskId) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _loadingAttachments = true);
    try {
      final atts = await api.listTaskAttachments(taskId);
      if (mounted) setState(() => _attachments = atts);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingAttachments = false);
    }
    try {
      final hist = await api.taskHistory(taskId);
      if (mounted) setState(() => _audits = hist);
    } catch (_) {}
  }

  void _scheduleRippleCheck(TaskCard task) {
    _rippleDebounce?.cancel();
    if (_timeMode != TimeMode.exact || _dueLocal == null) {
      setState(() => _ripple = null);
      return;
    }
    final proposed = _dueLocal!;
    _rippleDebounce = Timer(const Duration(milliseconds: 220), () async {
      final api = ref.read(apiClientProvider);
      if (api == null) return;
      try {
        final res = await api.ripplePreview(
          task.taskId,
          proposedDueAt: proposed,
          proposedDurationMinutes: _durationMin,
        );
        if (mounted) setState(() => _ripple = res);
      } catch (_) {}
    });
  }

  Future<void> _pickDueDateTime(TaskCard task) async {
    final initial = _dueLocal ?? DateTime.now().add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _dueLocal = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _dirty = true;
    });
    _scheduleRippleCheck(task);
  }

  Future<void> _saveEdits(TaskCard task) async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty || visualWidth(title) > kMaxTitleVisualUnits) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标题不能为空且视觉长度不可超过 30 单位')),
      );
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;

    final allSteps = [
      ..._stepCtrls.map((c) => c.text.trim()),
      if (_newStepCtrl.text.trim().isNotEmpty) _newStepCtrl.text.trim(),
    ].where((e) => e.isNotEmpty).toList();
    if (allSteps.length > 3 || allSteps.any((e) => e.length > 25)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('执行步骤最多 3 项，每项不超过 25 字')),
      );
      return;
    }
    final checklist = allSteps;

    final deliverable = _deliverableCtrl.text.trim();
    if (deliverable.length > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('交付物说明不可超过 500 字')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = await api.patchTask(
        task.taskId,
        {
          'title': title,
          'checklist': checklist,
          'deliverable': deliverable.isEmpty ? null : deliverable,
          'clear_deliverable': deliverable.isEmpty,
          'time_mode': _timeMode.name.toUpperCase(),
          'due_at': _timeMode == TimeMode.exact && _dueLocal != null
              ? _dueLocal!.toUtc().toIso8601String()
              : null,
          'clear_due_at': _timeMode != TimeMode.exact || _dueLocal == null,
          'duration_minutes': _durationMin,
        },
        expectedVersion: task.version,
      );
      invalidateWorkspaceData(ref);
      ref.invalidate(taskDetailProvider(task.taskId));
      _dirty = false;
      _hydrateFromTask(updated, force: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('日程详情已保存')),
        );
      }
    } on ApiProblemException catch (e) {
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

  ({
    int maxCount,
    int serverMaxBytes,
    int? planMaxBytes,
    int effectiveMaxBytes,
    int? planMaxStorage,
    int usedStorage,
  }) _resolveAttachmentLimits({
    required Capabilities? caps,
    required bool billingEnabled,
    required BillingUserSummary? billingSummary,
  }) {
    final maxCount = caps?.maxAttachmentsPerTask ?? 20;
    final serverMaxBytes = caps?.maxAttachmentBytes ?? 20971520;
    final planMaxBytes = billingEnabled
        ? billingSummary?.entitlement.maxAttachmentBytes
        : null;
    final effectiveMaxBytes =
        planMaxBytes != null && planMaxBytes < serverMaxBytes
        ? planMaxBytes
        : serverMaxBytes;
    final planMaxStorage = billingEnabled
        ? billingSummary?.entitlement.maxStorageBytes
        : null;
    final usedStorage = billingEnabled
        ? (billingSummary?.entitlement.usedStorageBytes ?? 0)
        : 0;
    return (
      maxCount: maxCount,
      serverMaxBytes: serverMaxBytes,
      planMaxBytes: planMaxBytes,
      effectiveMaxBytes: effectiveMaxBytes,
      planMaxStorage: planMaxStorage,
      usedStorage: usedStorage,
    );
  }

  Future<void> _uploadAttachment(TaskCard task) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final caps = ref.read(authControllerProvider).capabilities;
    final billingEnabled = ref.read(isBillingEnabledProvider);
    final billingSummary = billingEnabled
        ? ref.read(billingSummaryProvider).valueOrNull
        : null;
    final limits = _resolveAttachmentLimits(
      caps: caps,
      billingEnabled: billingEnabled,
      billingSummary: billingSummary,
    );

    if (_attachments.length >= limits.maxCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '单个任务最多上传 ${limits.maxCount} 个附件，请先删除旧附件后再试',
          ),
        ),
      );
      return;
    }

    final picked = await FilePicker.pickFile();
    if (picked == null) return;

    setState(() => _uploadingAttachment = true);
    try {
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) {
        setState(() => _uploadingAttachment = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('所选文件为空，无法上传')),
        );
        return;
      }
      final planMaxBytes = limits.planMaxBytes;
      if (planMaxBytes != null &&
          bytes.length > planMaxBytes &&
          bytes.length <= limits.serverMaxBytes) {
        setState(() => _uploadingAttachment = false);
        await showApiErrorOrQuotaDialog(
          context: context,
          ref: ref,
          error: ApiProblemException(
            status: 413,
            code: 'PLAN_LIMIT_EXCEEDED',
            title: 'Subscription plan limit exceeded',
            detail:
                '单个附件大小超出当前套餐上限（最大 ${formatBytes(planMaxBytes)}），请升级套餐或压缩文件。',
            meta: <String, dynamic>{
              'limit_kind': 'max_attachment_bytes',
              'limit': planMaxBytes,
              'actual_bytes': bytes.length,
            },
          ),
        );
        return;
      }
      if (bytes.length > limits.serverMaxBytes) {
        setState(() => _uploadingAttachment = false);
        await showApiErrorOrQuotaDialog(
          context: context,
          ref: ref,
          error: ApiProblemException(
            status: 413,
            code: 'ATTACHMENT_TOO_LARGE',
            title: 'Attachment exceeds maximum allowed size',
            detail:
                '单个附件大小超出服务器上限（最大 ${formatBytes(limits.serverMaxBytes)}），请压缩后重试。',
            meta: <String, dynamic>{
              'max_file_bytes': limits.serverMaxBytes,
              'actual_bytes': bytes.length,
            },
          ),
        );
        return;
      }
      final planMaxStorage = limits.planMaxStorage;
      if (planMaxStorage != null &&
          limits.usedStorage + bytes.length > planMaxStorage) {
        setState(() => _uploadingAttachment = false);
        await showApiErrorOrQuotaDialog(
          context: context,
          ref: ref,
          error: ApiProblemException(
            status: 403,
            code: 'PLAN_LIMIT_EXCEEDED',
            title: 'Subscription plan limit exceeded',
            detail:
                '附件存储空间不足（总容量 ${formatBytes(planMaxStorage)}），请清理旧附件或升级套餐。',
            meta: <String, dynamic>{
              'limit_kind': 'max_storage_bytes',
              'used_bytes': limits.usedStorage,
              'incoming_bytes': bytes.length,
              'limit': planMaxStorage,
            },
          ),
        );
        return;
      }

      final added = await api.uploadTaskAttachment(
        task.taskId,
        filename: picked.name,
        bytes: bytes,
      );
      if (!mounted) return;
      setState(() => _attachments = [..._attachments, added]);
      if (billingEnabled) {
        ref.invalidate(billingSummaryProvider);
      }
      unawaited(_loadSideData(task.taskId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已上传「${picked.name}」')),
      );
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() => _uploadingAttachment = false);
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _uploadingAttachment = false);
    }
  }

  bool _isSafePreviewRaster(TaskAttachmentItem att) {
    final ct = att.contentType.toLowerCase();
    return ct == 'image/png' ||
        ct == 'image/jpeg' ||
        ct == 'image/webp' ||
        ct == 'image/gif';
  }

  Future<void> _previewOrDownload(
    TaskAttachmentItem att, {
    required bool previewIfImage,
  }) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    try {
      final isRaster = previewIfImage && _isSafePreviewRaster(att);
      final downloaded = await api.downloadTaskAttachment(att, inline: isRaster);
      if (!mounted) return;
      if (isRaster) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppBar(
                  title: Text(att.filename, style: const TextStyle(fontSize: 14)),
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Flexible(
                  child: InteractiveViewer(
                    child: Image.memory(downloaded.bytes, fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
        );
        return;
      }

      final savedUri = await FilePicker.saveFile(
        fileName: att.filename,
        bytes: downloaded.bytes,
        mimeType: att.contentType,
      );
      if (mounted && savedUri != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已保存「${att.filename}」')),
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  Future<void> _showDeclineDialog(TaskCard task) async {
    final ctrl = TextEditingController();
    final reason = await showDialog<String?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('直接拒绝此任务'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kQuickDeclineReasons
                      .map(
                        (r) => ActionChip(
                          label: Text(r, style: const TextStyle(fontSize: 11)),
                          onPressed: () => setStateDialog(() => ctrl.text = r),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ctrl,
                  decoration: const InputDecoration(labelText: '拒绝原因（选填）'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ctx.oncueColors.danger,
              ),
              onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
              child: const Text('确认拒绝'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (reason == null || !mounted) return;
    await performTaskActionWithFeedback(
      context: context,
      ref: ref,
      task: task,
      action: TaskAction.decline,
      payload: {'reason': reason},
    );
  }

  Future<void> _showTextInputActionDialog({
    required TaskCard task,
    required TaskAction action,
    required String title,
    required String hint,
    required String fieldKey,
  }) async {
    final ctrl = TextEditingController();
    final val = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('提交'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (val == null || !mounted) return;
    await performTaskActionWithFeedback(
      context: context,
      ref: ref,
      task: task,
      action: action,
      payload: {fieldKey: val.isEmpty ? hint : val},
    );
  }

  Future<void> _showCompleteAndRelayDialog(
    TaskCard task,
    List<ScopeMember> members,
  ) async {
    if (members.isEmpty) return;
    var nextAssignee = members.first.userId;
    final titleCtrl = TextEditingController();
    String? relayError;
    final confirmed = await showDialog<({String assignee, String title})?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          final units = visualWidth(titleCtrl.text.trim());
          return AlertDialog(
            title: const Text('完成并交接下一步'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: nextAssignee,
                  decoration: const InputDecoration(labelText: '交接给成员'),
                  items: members
                      .map(
                        (m) => DropdownMenuItem(
                          value: m.userId,
                          child: Text(m.displayName),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => nextAssignee = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  maxLength: 30,
                  onChanged: (_) => setStateDialog(() => relayError = null),
                  decoration: InputDecoration(
                    labelText: '后续任务标题',
                    counterText: '$units/$kMaxTitleVisualUnits',
                  ),
                ),
                if (relayError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    relayError!,
                    style: TextStyle(
                      fontSize: 12,
                      color: ctx.oncueColors.danger,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () {
                  final t = titleCtrl.text.trim();
                  if (t.isEmpty) {
                    setStateDialog(() => relayError = '请输入后续任务标题');
                    return;
                  }
                  if (visualWidth(t) > kMaxTitleVisualUnits) {
                    setStateDialog(
                      () => relayError =
                          '标题视觉长度不可超过 $kMaxTitleVisualUnits 单位（约 15 个汉字）',
                    );
                    return;
                  }
                  Navigator.of(ctx).pop((assignee: nextAssignee, title: t));
                },
                child: const Text('确认交接'),
              ),
            ],
          );
        },
      ),
    );
    titleCtrl.dispose();
    if (confirmed == null || !mounted) return;
    await performTaskActionWithFeedback(
      context: context,
      ref: ref,
      task: task,
      action: TaskAction.completeAndRelay,
      payload: {
        'next_assignee_id': confirmed.assignee,
        'next_title': confirmed.title,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final billingSummary = billingEnabled
        ? ref.watch(billingSummaryProvider).valueOrNull
        : null;
    final attachmentLimits = _resolveAttachmentLimits(
      caps: auth.capabilities,
      billingEnabled: billingEnabled,
      billingSummary: billingSummary,
    );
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
              message: formatFriendlyError(
                err,
                fallback: '加载任务详情失败，请稍后重试',
              ),
              onRetry: () => ref.invalidate(taskDetailProvider(widget.taskId)),
            ),
          ),
        ),
        data: (cached) {
          final task = cached.data;
          _hydrateFromTask(task);

          final isReadOnly = cached.isFromOfflineCache;
          final scope = scopesById[task.scopeId];
          final scopeMembers =
              membersByScope[task.scopeId] ?? const <ScopeMember>[];
          final membersMap = {for (final m in scopeMembers) m.userId: m};
          final isPersonal = task.scopeId.startsWith('personal/');
          final isAssignee = task.assigneeId == currentUserId;
          final canAccept = canAcceptTask(task, currentUserId, membersMap);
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

                  // Primary FSM Actions
                  if (!isReadOnly)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (task.state == TaskState.ready)
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.ready,
                                ),
                                onPressed: () => performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: task,
                                  action: TaskAction.complete,
                                ),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text('标记完成'),
                              ),
                            if (task.state == TaskState.done)
                              OutlinedButton.icon(
                                onPressed: () => performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: task,
                                  action: TaskAction.undoComplete,
                                ),
                                icon: const Icon(Icons.undo, size: 16),
                                label: const Text('撤销完成'),
                              ),
                            if (task.state == TaskState.pendingConfirm &&
                                canAccept)
                              FilledButton(
                                onPressed: () => performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: task,
                                  action: TaskAction.accept,
                                ),
                                child: Text(
                                  task.pendingHandoffTo == currentUserId
                                      ? '接受转派'
                                      : (task.pendingDiff.isNotEmpty
                                            ? '确认变更'
                                            : '接受'),
                                ),
                              ),
                            if (task.state == TaskState.pendingConfirm ||
                                task.state == TaskState.conflict)
                              (task.permissions?.canDirectDecline ??
                                      (isAssignee ||
                                          task.pendingHandoffTo ==
                                              currentUserId))
                                  ? OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: c.danger,
                                      ),
                                      onPressed: () => _showDeclineDialog(task),
                                      icon: const Icon(Icons.block, size: 15),
                                      label: const Text('拒绝'),
                                    )
                                  : Tooltip(
                                      message:
                                          task.permissions?.declineBlockReason ??
                                          '当前权限设置不允许直接拒绝',
                                      child: OutlinedButton.icon(
                                        onPressed: null,
                                        icon: const Icon(Icons.block, size: 15),
                                        label: const Text('不可拒绝'),
                                      ),
                                    ),
                            if (task.state == TaskState.cancelledNotice)
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.warn,
                                ),
                                onPressed: () => performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: task,
                                  action: TaskAction.ackCancel,
                                ),
                                child: const Text('知晓并移出'),
                              ),
                            if ((isAssignee || isPersonal) &&
                                task.state != TaskState.done &&
                                task.state != TaskState.cancelledNotice)
                              OutlinedButton.icon(
                                onPressed: () => performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: task,
                                  action: TaskAction.toggleRigidity,
                                ),
                                icon: Icon(
                                  task.rigidity == Rigidity.hardLock
                                      ? Icons.lock
                                      : Icons.lock_open_outlined,
                                  size: 15,
                                ),
                                label: Text(
                                  task.rigidity == Rigidity.hardLock
                                      ? '已锁定'
                                      : '可协商',
                                ),
                              ),
                            if (!isPersonal &&
                                (task.state == TaskState.pendingConfirm ||
                                    task.state == TaskState.ready ||
                                    task.state == TaskState.waiting))
                              OutlinedButton(
                                onPressed: () => _showTextInputActionDialog(
                                  task: task,
                                  action: TaskAction.requestReschedule,
                                  title: '申请改期',
                                  hint: '请说明冲突或延后原因…',
                                  fieldKey: 'reason',
                                ),
                                child: const Text('申请改期'),
                              ),
                            if (task.state == TaskState.ready &&
                                !isPersonal &&
                                scopeMembers.isNotEmpty)
                              OutlinedButton(
                                onPressed: () => _showCompleteAndRelayDialog(
                                  task,
                                  scopeMembers,
                                ),
                                child: const Text('完成并交接'),
                              ),
                            if (task.state != TaskState.done &&
                                task.state != TaskState.cancelledNotice &&
                                (task.permissions?.canCancel ?? true))
                              TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: c.danger,
                                ),
                                onPressed: () async {
                                  final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('确认取消此任务？'),
                                      content: const Text(
                                        '取消后将通知当前负责人并移出活跃排期',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(ctx).pop(false),
                                          child: const Text('暂不取消'),
                                        ),
                                        FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor:
                                                ctx.oncueColors.danger,
                                          ),
                                          onPressed: () =>
                                              Navigator.of(ctx).pop(true),
                                          child: const Text('确认取消'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (ok == true && context.mounted) {
                                    await performTaskActionWithFeedback(
                                      context: context,
                                      ref: ref,
                                      task: task,
                                      action: TaskAction.cancel,
                                    );
                                  }
                                },
                                child: const Text('取消任务'),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),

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
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '待补充信息',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...task.missingSlots.map(
                              (slot) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(slot.label),
                                subtitle: Text(
                                  slot.requested ? '已向发起人请求补充' : '尚缺该信息',
                                ),
                                trailing: isReadOnly
                                    ? null
                                    : Wrap(
                                        spacing: 6,
                                        children: [
                                          if (!isPersonal)
                                            TextButton(
                                              onPressed: () =>
                                                  performTaskActionWithFeedback(
                                                    context: context,
                                                    ref: ref,
                                                    task: task,
                                                    action: TaskAction
                                                        .requestSlotFill,
                                                    payload: {
                                                      'slot_id': slot.slotId,
                                                    },
                                                  ),
                                              child: const Text('请发起人补充'),
                                            ),
                                          FilledButton(
                                            onPressed: () async {
                                              final ctrl =
                                                  TextEditingController();
                                              final val = await showDialog<String?>(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                  title: Text('补全：${slot.label}'),
                                                  content: TextField(
                                                    controller: ctrl,
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.of(ctx)
                                                              .pop(),
                                                      child: const Text('取消'),
                                                    ),
                                                    FilledButton(
                                                      onPressed: () =>
                                                          Navigator.of(ctx).pop(
                                                            ctrl.text.trim(),
                                                          ),
                                                      child: const Text('填入'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                              ctrl.dispose();
                                              if (val != null &&
                                                  val.isNotEmpty &&
                                                  context.mounted) {
                                                await performTaskActionWithFeedback(
                                                  context: context,
                                                  ref: ref,
                                                  task: task,
                                                  action: TaskAction.fillSlot,
                                                  payload: {
                                                    'slot_id': slot.slotId,
                                                    'value': val,
                                                    'save_as_fact': !isPersonal,
                                                  },
                                                );
                                              }
                                            },
                                            child: const Text('补全'),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Schedule & Live Ripple Preview
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '时间与排期影响预览',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<TimeMode>(
                            segments: const [
                              ButtonSegment(
                                value: TimeMode.exact,
                                label: Text('指定时间'),
                              ),
                              ButtonSegment(
                                value: TimeMode.flexible,
                                label: Text('本周弹性'),
                              ),
                              ButtonSegment(
                                value: TimeMode.tbd,
                                label: Text('待定'),
                              ),
                            ],
                            selected: {_timeMode},
                            onSelectionChanged: isReadOnly
                                ? null
                                : (sel) {
                                    setState(() {
                                      _timeMode = sel.first;
                                      _dirty = true;
                                    });
                                    _scheduleRippleCheck(task);
                                  },
                          ),
                          if (_timeMode == TimeMode.exact) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: isReadOnly
                                        ? null
                                        : () => _pickDueDateTime(task),
                                    icon: const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 16,
                                    ),
                                    label: Text(
                                      formatShortDateTime(_dueLocal),
                                      style: OnCueTextStyles.monoNum(
                                        const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                DropdownButton<int>(
                                  value: const [30, 60, 90, 120, 180].contains(
                                    _durationMin,
                                  )
                                      ? _durationMin
                                      : 60,
                                  items: const [30, 60, 90, 120, 180]
                                      .map(
                                        (m) => DropdownMenuItem(
                                          value: m,
                                          child: Text('$m 分钟'),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: isReadOnly
                                      ? null
                                      : (v) {
                                          if (v == null) return;
                                          setState(() {
                                            _durationMin = v;
                                            _dirty = true;
                                          });
                                          _scheduleRippleCheck(task);
                                        },
                                ),
                              ],
                            ),
                          ],
                          if (_ripple != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color:
                                    (_ripple!.hasHardConflict ||
                                        _ripple!.causesCascade)
                                    ? c.warnSoft
                                    : c.readySoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _ripple!.hasHardConflict
                                    ? '目标时段与已锁定日程冲突，无法保存'
                                    : _ripple!.causesCascade
                                    ? '将带动 ${_ripple!.downstreamImpacts.where((d) => d.requiresShift).length} 项后续任务顺延'
                                    : '余量充足，无需顺延后续任务',
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      (_ripple!.hasHardConflict ||
                                          _ripple!.causesCascade)
                                      ? c.warn
                                      : c.ready,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Handoff + Radar
                  if (!isPersonal &&
                      !isReadOnly &&
                      scopeMembers.isNotEmpty &&
                      (task.permissions?.canAssignOthers ?? true)) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '负责人与转派',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue: scopeMembers.any(
                                      (m) => m.userId == _handoffTarget,
                                    )
                                  ? _handoffTarget
                                  : null,
                              decoration: const InputDecoration(
                                labelText: '选择目标成员',
                              ),
                              items: scopeMembers
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m.userId,
                                      child: Text(m.displayName),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) async {
                                if (v == null) return;
                                setState(() {
                                  _handoffTarget = v;
                                  _handoffRadar = null;
                                });
                                if (v != task.assigneeId) {
                                  final api = ref.read(apiClientProvider);
                                  if (api != null) {
                                    try {
                                      final snap = await api.radar(
                                        task.scopeId,
                                        v,
                                      );
                                      if (mounted) {
                                        setState(() => _handoffRadar = snap);
                                      }
                                    } catch (_) {}
                                  }
                                }
                              },
                            ),
                            if (_handoffTarget.isNotEmpty &&
                                _handoffTarget != task.assigneeId) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: c.brandSoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _handoffRadar != null
                                          ? '当前进行中 ${_handoffRadar!.activeTaskCount} 项'
                                                '${_handoffRadar!.suggestedSlots.isNotEmpty ? ' · 最近空档 ${formatShortDateTime(_handoffRadar!.suggestedSlots.first.startAt)}' : ''}'
                                          : '已选择转派目标成员',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.brandHover,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: FilledButton(
                                        onPressed: () =>
                                            performTaskActionWithFeedback(
                                              context: context,
                                              ref: ref,
                                              task: task,
                                              action: TaskAction.handoff,
                                              payload: {
                                                'to_user_id': _handoffTarget,
                                              },
                                            ),
                                        child: const Text('确认转派'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Linked Facts & Semantic Ack
                  if (task.linkedFacts.isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '关联项目资料',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...task.linkedFacts.map((f) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: f.semanticChangePending
                                      ? c.warnSoft
                                      : c.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: f.semanticChangePending
                                        ? c.warn.withValues(alpha: 0.4)
                                        : c.hair,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${f.label} (v${f.version})',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: c.ink,
                                            ),
                                          ),
                                        ),
                                        if (f.semanticChangePending &&
                                            !isReadOnly)
                                          FilledButton(
                                            style: FilledButton.styleFrom(
                                              backgroundColor: c.warn,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              minimumSize: Size.zero,
                                            ),
                                            onPressed: () async {
                                              final api = ref.read(
                                                apiClientProvider,
                                              );
                                              if (api == null) return;
                                              try {
                                                await api.ackFactSemantic(
                                                  task.taskId,
                                                  f.factId,
                                                );
                                                invalidateWorkspaceData(ref);
                                                ref.invalidate(
                                                  taskDetailProvider(
                                                    task.taskId,
                                                  ),
                                                );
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
                                            child: const Text(
                                              '确认已核对',
                                              style: TextStyle(fontSize: 11),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      f.value,
                                      style: OnCueTextStyles.monoNum(
                                        TextStyle(fontSize: 12, color: c.ink),
                                      ),
                                    ),
                                    Text(
                                      f.definition,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: c.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Attachments
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '任务附件 (${_attachments.length}/${attachmentLimits.maxCount})',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: c.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      attachmentLimits.planMaxStorage != null
                                          ? '单文件上限 ${formatBytes(attachmentLimits.effectiveMaxBytes)} · 已用 ${formatBytes(attachmentLimits.usedStorage)} / ${formatBytes(attachmentLimits.planMaxStorage!)}'
                                          : '单文件上限 ${formatBytes(attachmentLimits.effectiveMaxBytes)}',
                                      key: const ValueKey(
                                        'task-attachment-limit-hint',
                                      ),
                                      style: OnCueTextStyles.monoNum(
                                        TextStyle(
                                          fontSize: 11,
                                          color: c.inkMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isReadOnly)
                                OutlinedButton.icon(
                                  key: const ValueKey(
                                    'task-upload-attachment-btn',
                                  ),
                                  onPressed:
                                      (_uploadingAttachment ||
                                          _attachments.length >=
                                              attachmentLimits.maxCount)
                                      ? null
                                      : () => _uploadAttachment(task),
                                  icon: _uploadingAttachment
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.upload_file, size: 15),
                                  label: Text(
                                    _uploadingAttachment
                                        ? '上传中…'
                                        : (_attachments.length >=
                                                  attachmentLimits.maxCount
                                              ? '已达附件上限'
                                              : '上传附件'),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_loadingAttachments)
                            const LinearProgressIndicator()
                          else if (_attachments.isEmpty)
                            Text(
                              '暂无附件',
                              style: TextStyle(fontSize: 12, color: c.inkMuted),
                            )
                          else
                            ..._attachments.map(
                              (att) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  _isSafePreviewRaster(att)
                                      ? Icons.image_outlined
                                      : Icons.attach_file,
                                  size: 18,
                                ),
                                title: Text(
                                  att.filename,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  formatBytes(att.sizeBytes),
                                  style: OnCueTextStyles.monoNum(
                                    TextStyle(fontSize: 11, color: c.inkMuted),
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_isSafePreviewRaster(att))
                                      IconButton(
                                        tooltip: '安全预览图片',
                                        onPressed: () => _previewOrDownload(
                                          att,
                                          previewIfImage: true,
                                        ),
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          size: 17,
                                        ),
                                      ),
                                    IconButton(
                                      tooltip: '下载',
                                      onPressed: () => _previewOrDownload(
                                        att,
                                        previewIfImage: false,
                                      ),
                                      icon: const Icon(
                                        Icons.download_outlined,
                                        size: 17,
                                      ),
                                    ),
                                    if (!isReadOnly)
                                      IconButton(
                                        tooltip: '删除',
                                        onPressed: () async {
                                          final api = ref.read(
                                            apiClientProvider,
                                          );
                                          if (api == null) return;
                                          try {
                                            await api.deleteTaskAttachment(
                                              att.attachmentId,
                                            );
                                            if (mounted) {
                                              setState(() {
                                                _attachments = _attachments
                                                    .where(
                                                      (x) =>
                                                          x.attachmentId !=
                                                          att.attachmentId,
                                                    )
                                                    .toList();
                                              });
                                              if (billingEnabled) {
                                                ref.invalidate(
                                                  billingSummaryProvider,
                                                );
                                              }
                                            }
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
                                        icon: Icon(
                                          Icons.delete_outline,
                                          size: 17,
                                          color: c.danger,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Source text & Audit log
                  Card(
                    child: ExpansionTile(
                      initiallyExpanded: _showHistory,
                      onExpansionChanged: (v) =>
                          setState(() => _showHistory = v),
                      title: const Text(
                        '原始记录与操作日志',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            task.sourceText ?? '手动创建',
                            style: TextStyle(fontSize: 12, color: c.inkSec),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._audits.take(10).map(
                          (a) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _auditActionLabel(a.action),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: c.inkMuted,
                                  ),
                                ),
                                Text(
                                  formatShortDateTime(a.createdAt),
                                  style: OnCueTextStyles.monoNum(
                                    TextStyle(fontSize: 11, color: c.inkFaint),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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
