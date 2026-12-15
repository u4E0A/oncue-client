import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/workspace_providers.dart';
import 'task_detail_providers.dart';

Future<bool> showTaskNegotiateDialog({
  required BuildContext context,
  required TaskCard task,
  required List<ScopeMember> scopeMembers,
  required String currentUserId,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (_) => TaskNegotiateDialog(
      task: task,
      scopeMembers: scopeMembers,
      currentUserId: currentUserId,
    ),
  );
  return res == true;
}

class TaskNegotiateDialog extends ConsumerStatefulWidget {
  const TaskNegotiateDialog({
    super.key,
    required this.task,
    required this.scopeMembers,
    required this.currentUserId,
  });

  final TaskCard task;
  final List<ScopeMember> scopeMembers;
  final String currentUserId;

  @override
  ConsumerState<TaskNegotiateDialog> createState() =>
      _TaskNegotiateDialogState();
}

class _TaskNegotiateDialogState extends ConsumerState<TaskNegotiateDialog> {
  final _rawCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();
  final _deliverableCtrl = TextEditingController();

  TaskNegotiationStance _stance = TaskNegotiationStance.counterTerms;
  DateTime? _dueLocal;
  int _durationMinutes = 60;
  String? _suggestedAssigneeId;
  List<NegotiationSuggestionItem> _presets = const [];
  String? _activePresetId;
  RippleImpact? _ripple;
  Timer? _rippleDebounce;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _dueLocal = widget.task.dueAt?.toLocal();
    _durationMinutes = widget.task.durationMinutes;
    _deliverableCtrl.text = widget.task.deliverable ?? '';
    unawaited(_loadSuggestions());
  }

  @override
  void dispose() {
    _rippleDebounce?.cancel();
    _rawCtrl.dispose();
    _summaryCtrl.dispose();
    _deliverableCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSuggestions() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    try {
      final res = await api.getTaskNegotiationSuggestions(widget.task.taskId);
      if (!mounted) return;
      setState(() => _presets = res.negotiationPresets);
    } catch (_) {}
  }

  void _scheduleRippleCheck() {
    _rippleDebounce?.cancel();
    final due = _dueLocal;
    if (due == null || _stance == TaskNegotiationStance.suggestCancel) {
      setState(() => _ripple = null);
      return;
    }
    _rippleDebounce = Timer(const Duration(milliseconds: 220), () async {
      final api = ref.read(apiClientProvider);
      if (api == null) return;
      try {
        final impact = await api.ripplePreview(
          widget.task.taskId,
          proposedDueAt: due,
          proposedDurationMinutes: _durationMinutes,
        );
        if (mounted) setState(() => _ripple = impact);
      } catch (_) {}
    });
  }

  void _applyPreset(NegotiationSuggestionItem item) {
    final ch = item.proposedChanges;
    setState(() {
      _activePresetId = item.suggestionId;
      _stance = item.stance == TaskNegotiationStance.directDecline
          ? TaskNegotiationStance.counterTerms
          : item.stance;
      _rawCtrl.text = item.rawMessage;
      _summaryCtrl.text = item.summaryForRecipient;
      if (ch.dueAt != null) _dueLocal = ch.dueAt!.toLocal();
      if (ch.durationMinutes != null) _durationMinutes = ch.durationMinutes!;
      if (ch.deliverable != null) _deliverableCtrl.text = ch.deliverable!;
      if (ch.suggestedAssigneeId != null) {
        _suggestedAssigneeId = ch.suggestedAssigneeId;
      }
      _errorText = null;
    });
    _scheduleRippleCheck();
  }

  Future<void> _pickDueDateTime() async {
    final initial = _dueLocal ?? DateTime.now().add(const Duration(hours: 2));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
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
    });
    _scheduleRippleCheck();
  }

  Future<void> _submit() async {
    final raw = _rawCtrl.text.trim();
    final summary = _summaryCtrl.text.trim();
    if (raw.isEmpty && summary.isEmpty) {
      setState(() => _errorText = '请填写协商说明或摘要');
      return;
    }
    if (raw.length > 800) {
      setState(() => _errorText = '协商说明不能超过 800 字');
      return;
    }
    if (summary.length > 240) {
      setState(() => _errorText = '摘要不能超过 240 字');
      return;
    }

    final changes = <String, dynamic>{};
    if (_stance != TaskNegotiationStance.suggestCancel) {
      if (_dueLocal != null &&
          _dueLocal != widget.task.dueAt?.toLocal()) {
        changes['due_at'] = _dueLocal!.toUtc().toIso8601String();
        changes['time_mode'] = 'EXACT';
      }
      if (_durationMinutes != widget.task.durationMinutes) {
        changes['duration_minutes'] = _durationMinutes;
      }
      final deliv = _deliverableCtrl.text.trim();
      if (deliv.isNotEmpty && deliv != (widget.task.deliverable ?? '')) {
        if (deliv.length > 500) {
          setState(() => _errorText = '交付物说明不可超过 500 字');
          return;
        }
        changes['deliverable'] = deliv;
      }
      if (_stance == TaskNegotiationStance.requestReassign &&
          _suggestedAssigneeId != null &&
          _suggestedAssigneeId!.isNotEmpty) {
        changes['suggested_assignee_id'] = _suggestedAssigneeId;
      }
    }

    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      await api.submitTaskNegotiation(
        widget.task.taskId,
        rawMessage: raw.isNotEmpty ? raw : summary,
        stance: _stance,
        summaryForRecipient: summary.isNotEmpty
            ? summary
            : raw.substring(0, raw.length > 160 ? 160 : raw.length),
        proposedChanges: changes,
      );
      if (!mounted) return;
      invalidateWorkspaceData(ref);
      ref.invalidate(taskDetailProvider(widget.task.taskId));
      ref.invalidate(
        taskNegotiationsProvider((
          taskId: widget.task.taskId,
          version: widget.task.version,
        )),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('协商提案已发送')),
      );
      Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      if (e.isStructuredLimitError) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      } else {
        setState(() => _errorText = e.userMessage);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorText = formatFriendlyError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final candidates = widget.scopeMembers
        .where((m) => m.userId != widget.currentUserId)
        .toList();
    final durations = <int>{15, 30, 45, 60, 90, 120, 180, _durationMinutes}
      ..removeWhere((v) => v <= 0);
    final sortedDurations = durations.toList()..sort();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '发起协商调整',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        Text(
                          widget.task.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: c.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed:
                        _submitting ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.hair),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_presets.isNotEmpty) ...[
                      Text(
                        '一键套用建议方案',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.inkSec,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _presets.map((p) {
                          final selected = _activePresetId == p.suggestionId;
                          return ChoiceChip(
                            label: Text(p.label),
                            selected: selected,
                            onSelected: (_) => _applyPreset(p),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      '调整诉求',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.inkSec,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final opt in const [
                          (
                            val: TaskNegotiationStance.counterTerms,
                            label: '调整时间 / 时长',
                          ),
                          (
                            val: TaskNegotiationStance.proposeChanges,
                            label: '调整交付物',
                          ),
                          (
                            val: TaskNegotiationStance.requestReassign,
                            label: '建议转派',
                          ),
                          (
                            val: TaskNegotiationStance.suggestCancel,
                            label: '建议取消',
                          ),
                        ])
                          ChoiceChip(
                            label: Text(opt.label),
                            selected: _stance == opt.val,
                            onSelected: (_) {
                              setState(() => _stance = opt.val);
                              _scheduleRippleCheck();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('negotiate-raw-input'),
                      controller: _rawCtrl,
                      maxLength: 800,
                      maxLines: 3,
                      minLines: 2,
                      decoration: const InputDecoration(
                        labelText: '协商说明',
                        hintText: '说明冲突原因、期望的新时间或调整建议…',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _summaryCtrl,
                      maxLength: 240,
                      decoration: const InputDecoration(
                        labelText: '对方可见摘要（选填，留空将自动从说明截取）',
                      ),
                    ),
                    if (_stance != TaskNegotiationStance.suggestCancel) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickDueDateTime,
                              icon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 15,
                              ),
                              label: Text(
                                _dueLocal != null
                                    ? formatShortDateTime(_dueLocal)
                                    : '选择建议时间',
                                style: OnCueTextStyles.monoNum(
                                  const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          DropdownButton<int>(
                            value: _durationMinutes,
                            items: sortedDurations
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text('$m 分钟'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _durationMinutes = v);
                              _scheduleRippleCheck();
                            },
                          ),
                        ],
                      ),
                    ],
                    if (_stance == TaskNegotiationStance.proposeChanges) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _deliverableCtrl,
                        maxLength: 500,
                        decoration: const InputDecoration(labelText: '建议交付物'),
                      ),
                    ],
                    if (_stance == TaskNegotiationStance.requestReassign &&
                        candidates.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue:
                            candidates.any(
                              (m) => m.userId == _suggestedAssigneeId,
                            )
                            ? _suggestedAssigneeId
                            : null,
                        decoration: const InputDecoration(
                          labelText: '建议改派给（选填）',
                        ),
                        items: candidates
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.userId,
                                child: Text(m.displayName),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _suggestedAssigneeId = v),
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
                              ? '建议时段存在已锁定冲突，对方审批前请留意'
                              : _ripple!.causesCascade
                              ? '建议时段将带动 ${_ripple!.downstreamImpacts.where((d) => d.requiresShift).length} 项后续任务顺延'
                              : '建议时段余量充足，不会顺延后续任务',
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
                    if (_errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _errorText!,
                        style: TextStyle(fontSize: 12, color: c.danger),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: c.hair),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _submitting ? null : () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const ValueKey('negotiate-submit-btn'),
                    onPressed: _submitting ? null : _submit,
                    child: Text(_submitting ? '发送中…' : '提交协商'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
