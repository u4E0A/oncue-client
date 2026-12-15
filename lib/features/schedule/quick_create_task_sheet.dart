import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/workspace_providers.dart';

class QuickCreateTaskSheet extends ConsumerStatefulWidget {
  const QuickCreateTaskSheet({
    super.key,
    required this.scopes,
    required this.membersByScope,
    required this.currentUserId,
    this.initialScopeId,
    this.initialDueLocal,
  });

  final List<Scope> scopes;
  final Map<String, List<ScopeMember>> membersByScope;
  final String currentUserId;
  final String? initialScopeId;
  final DateTime? initialDueLocal;

  @override
  ConsumerState<QuickCreateTaskSheet> createState() =>
      _QuickCreateTaskSheetState();
}

class _QuickCreateTaskSheetState extends ConsumerState<QuickCreateTaskSheet> {
  final _titleCtrl = TextEditingController();
  final _deliverableCtrl = TextEditingController();
  final _checklistCtrl = TextEditingController();

  late String _scopeId;
  String? _assigneeId;
  TimeMode _timeMode = TimeMode.tbd;
  DateTime _dueLocal = DateTime.now().add(const Duration(hours: 2));
  int _durationMinutes = 60;
  Rigidity _rigidity = Rigidity.negotiable;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _scopeId =
        widget.initialScopeId ??
        (widget.scopes.isNotEmpty
            ? widget.scopes.first.scopeId
            : 'personal/${widget.currentUserId}');
    _assigneeId = widget.currentUserId;
    if (widget.initialDueLocal != null) {
      _timeMode = TimeMode.exact;
      _dueLocal = widget.initialDueLocal!.toLocal();
    } else {
      _dueLocal = DateTime(
        _dueLocal.year,
        _dueLocal.month,
        _dueLocal.day,
        _dueLocal.hour,
        0,
      );
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _deliverableCtrl.dispose();
    _checklistCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueLocal,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueLocal),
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
    });
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = '请输入任务标题');
      return;
    }
    if (visualWidth(title) > kMaxTitleVisualUnits) {
      setState(
        () => _errorText = '标题视觉长度不可超过 $kMaxTitleVisualUnits 单位（约 15 个汉字）',
      );
      return;
    }

    final rawLines = _checklistCtrl.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (rawLines.length > 3 || rawLines.any((line) => line.length > 25)) {
      setState(() => _errorText = '执行步骤最多 3 项，每项不超过 25 字');
      return;
    }

    final deliverable = _deliverableCtrl.text.trim();
    if (deliverable.length > 500) {
      setState(() => _errorText = '交付物说明不可超过 500 字');
      return;
    }

    final isPersonal = _scopeId.startsWith('personal/');
    final payload = <String, dynamic>{
      'title': title,
      'checklist': rawLines,
      if (deliverable.isNotEmpty) 'deliverable': deliverable,
      'assignee_id': isPersonal ? widget.currentUserId : _assigneeId,
      'time_mode': _timeMode.name.toUpperCase(),
      if (_timeMode == TimeMode.exact)
        'due_at': _dueLocal.toUtc().toIso8601String(),
      'duration_minutes': _durationMinutes,
      'rigidity': _rigidity == Rigidity.hardLock ? 'HARD_LOCK' : 'NEGOTIABLE',
    };

    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      if (api == null) return;
      await api.createTask(_scopeId, payload);
      invalidateWorkspaceData(ref);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      if (e.isStructuredLimitError) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      } else {
        setState(() => _errorText = e.userMessage);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final titleUnits = visualWidth(_titleCtrl.text.trim());
    final isPersonal = _scopeId.startsWith('personal/');
    final scopeMembers = isPersonal
        ? const <ScopeMember>[]
        : (widget.membersByScope[_scopeId] ?? const <ScopeMember>[]);

    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '新建任务',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: widget.scopes.any((s) => s.scopeId == _scopeId)
                        ? _scopeId
                        : (widget.scopes.isNotEmpty
                              ? widget.scopes.first.scopeId
                              : null),
                    decoration: const InputDecoration(labelText: '目标工作区'),
                    items: widget.scopes
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.scopeId,
                            child: Text(
                              s.effectiveTier == 'PERSONAL'
                                  ? '个人空间'
                                  : s.name,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _scopeId = v;
                        final list = widget.membersByScope[v] ?? const [];
                        if (v.startsWith('personal/')) {
                          _assigneeId = widget.currentUserId;
                        } else if (!list.any((m) => m.userId == _assigneeId)) {
                          _assigneeId = list.isNotEmpty
                              ? list.first.userId
                              : widget.currentUserId;
                        }
                      });
                    },
                  ),
                ),
                if (!isPersonal && scopeMembers.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: scopeMembers.any(
                              (m) => m.userId == _assigneeId,
                            )
                          ? _assigneeId
                          : scopeMembers.first.userId,
                      decoration: const InputDecoration(labelText: '负责人'),
                      items: scopeMembers
                          .map(
                            (m) => DropdownMenuItem(
                              value: m.userId,
                              child: Text(m.displayName),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _assigneeId = v),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '任务标题',
                  style: TextStyle(fontSize: 12, color: c.inkSec),
                ),
                Text(
                  '$titleUnits/$kMaxTitleVisualUnits',
                  style: OnCueTextStyles.monoNum(
                    TextStyle(
                      fontSize: 11,
                      fontWeight: titleUnits > kMaxTitleVisualUnits
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: titleUnits > kMaxTitleVisualUnits
                          ? c.danger
                          : c.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleCtrl,
              maxLength: 30,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: '例如：测场地投影仪 / Check API logs',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<TimeMode>(
              segments: const [
                ButtonSegment(value: TimeMode.exact, label: Text('指定时间')),
                ButtonSegment(value: TimeMode.flexible, label: Text('本周弹性')),
                ButtonSegment(value: TimeMode.tbd, label: Text('待定')),
              ],
              selected: {_timeMode},
              onSelectionChanged: (sel) =>
                  setState(() => _timeMode = sel.first),
            ),
            if (_timeMode == TimeMode.exact) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDateTime,
                      icon: const Icon(Icons.event_outlined, size: 16),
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
                    value: _durationMinutes,
                    items: const [15, 30, 45, 60, 90, 120, 180]
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text('$m 分钟'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _durationMinutes = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('今天 18:00'),
                    onPressed: () {
                      final n = DateTime.now();
                      setState(
                        () => _dueLocal = DateTime(n.year, n.month, n.day, 18),
                      );
                    },
                  ),
                  ActionChip(
                    label: const Text('明天 10:00'),
                    onPressed: () {
                      final t = DateTime.now().add(const Duration(days: 1));
                      setState(
                        () => _dueLocal = DateTime(t.year, t.month, t.day, 10),
                      );
                    },
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _checklistCtrl,
              maxLines: 3,
              minLines: 2,
              decoration: const InputDecoration(
                labelText: '执行步骤（最多 3 行，每行一项，选填）',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deliverableCtrl,
              maxLength: 500,
              decoration: const InputDecoration(labelText: '交付物（选填）'),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('锁定时间', style: TextStyle(fontSize: 13)),
              subtitle: const Text(
                '锁定后不会因协作排期自动顺延',
                style: TextStyle(fontSize: 11),
              ),
              value: _rigidity == Rigidity.hardLock,
              onChanged: (v) => setState(
                () => _rigidity = v ? Rigidity.hardLock : Rigidity.negotiable,
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 6),
              Text(
                _errorText!,
                style: TextStyle(fontSize: 12, color: c.danger),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: Text(_submitting ? '创建中…' : '创建任务'),
            ),
          ],
        ),
      ),
    );
  }
}
