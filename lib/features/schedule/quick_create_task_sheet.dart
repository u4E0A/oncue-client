import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';
import 'assignment_suggestions.dart';

Future<bool?> showQuickCreate(BuildContext context, QuickCreateTaskSheet form) {
  if (OnCueTextStyles.isDesktopLayout(context)) {
    return showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 800),
          child: form,
        ),
      ),
    );
  }
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => SafeArea(child: form),
  );
}

class QuickCreateTaskSheet extends ConsumerStatefulWidget {
  const QuickCreateTaskSheet({
    super.key,
    required this.scopes,
    required this.membersByScope,
    required this.currentUserId,
    this.initialTitle = '',
    this.initialSourceText,
    this.initialAssigneeId,
    this.withSuggestions = false,
    this.initialScopeId,
    this.initialDueLocal,
  });

  final List<Scope> scopes;
  final Map<String, List<ScopeMember>> membersByScope;
  final String currentUserId;
  final String initialTitle;
  final String? initialSourceText;
  final String? initialAssigneeId;
  final bool withSuggestions;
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
  late final String _initialScope;
  bool _keepSource = false;
  String get _sourceText => (widget.initialSourceText ?? widget.initialTitle).trim();
  bool get _hasSource =>
      _sourceText.isNotEmpty &&
      _sourceText.length <= 4000 &&
      _initialScope == _scopeId;
  String? _assigneeId;
  TimeMode _timeMode = TimeMode.tbd;
  DateTime _dueLocal = DateTime.now().add(const Duration(hours: 2));
  DateTime? _flexWindowEndLocal;
  int _durationMinutes = 60;
  Rigidity _rigidity = Rigidity.negotiable;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _titleCtrl.text = widget.initialTitle;
    _scopeId =
        widget.initialScopeId ??
        (widget.scopes.isNotEmpty
            ? widget.scopes.first.scopeId
            : 'personal/${widget.currentUserId}');
    if (widget.scopes.isNotEmpty &&
        !widget.scopes.any((s) => s.scopeId == _scopeId)) {
      _scopeId = widget.scopes.first.scopeId;
    }
    _initialScope = _scopeId;
    _assigneeId = widget.currentUserId;
    final members = widget.membersByScope[_scopeId];
    if (!_scopeId.startsWith('personal/') && members != null && members.isNotEmpty) {
      if (widget.initialAssigneeId != null &&
          members.any((m) => m.userId == widget.initialAssigneeId)) {
        _assigneeId = widget.initialAssigneeId;
      } else if (!members.any((m) => m.userId == _assigneeId)) {
        _assigneeId = members.first.userId;
      }
    }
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
    final now = DateTime.now();
    final picked = await pickLocalDateTime(
      context,
      initial: _dueLocal,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() => _dueLocal = picked);
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = l10n.qcTitleEmpty);
      return;
    }
    if (visualWidth(title) > kMaxTitleVisualUnits) {
      setState(() => _errorText = l10n.qcTitleTooLong(kMaxTitleVisualUnits));
      return;
    }

    final rawLines = _checklistCtrl.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (rawLines.length > kMaxChecklistItems ||
        rawLines.any(
          (line) => visualWidth(line) > kMaxChecklistItemVisualUnits,
        )) {
      setState(() => _errorText = l10n.qcStepsTooLong);
      return;
    }

    final deliverable = _deliverableCtrl.text.trim();
    if (deliverable.length > 500) {
      setState(() => _errorText = l10n.qcDeliverableTooLong);
      return;
    }

    final safeDuration = _durationMinutes > 0
        ? _durationMinutes.clamp(1, kMaxTaskDurationMinutes)
        : 60;
    final isPersonal = _scopeId.startsWith('personal/');
    final payload = <String, dynamic>{
      'title': title,
      if (_keepSource && _hasSource) 'source_text': _sourceText,
      'checklist': rawLines,
      if (deliverable.isNotEmpty) 'deliverable': deliverable,
      'assignee_id': isPersonal ? widget.currentUserId : _assigneeId,
      'time_mode': _timeMode.name.toUpperCase(),
      if (_timeMode == TimeMode.exact)
        'due_at': _dueLocal.toUtc().toIso8601String(),
      if (_timeMode == TimeMode.flexible && _flexWindowEndLocal != null)
        'flex_window_end': _flexWindowEndLocal!.toUtc().toIso8601String(),
      'duration_minutes': safeDuration,
      'rigidity': _rigidity == Rigidity.hardLock ? 'HARD_LOCK' : 'NEGOTIABLE',
    };

    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      if (api == null) return;
      final container = ProviderScope.containerOf(context, listen: false);
      await api.createTask(_scopeId, payload);
      invalidateWorkspaceFromContainer(container);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      if (e.isStructuredLimitError) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      } else {
        setState(() => _errorText = localizeApiProblem(e, context.l10n));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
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
        bottom: OnCueTextStyles.isDesktopLayout(context)
            ? 18
            : MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.schedQuickCreateTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: OnCueTextStyles.headingWeight,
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
          Flexible(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, box) {
                      final stacked = box.maxWidth < 470;
                      Widget field(Widget child) =>
                          stacked ? child : Expanded(child: child);
                      final fields = <Widget>[
                        field(
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            key: ValueKey('quick-scope-$_scopeId'),
                            initialValue:
                                widget.scopes.any((s) => s.scopeId == _scopeId)
                                ? _scopeId
                                : (widget.scopes.isNotEmpty
                                      ? widget.scopes.first.scopeId
                                      : null),
                            decoration: InputDecoration(
                              labelText: l10n.qcTargetWorkspace,
                            ),
                            items: widget.scopes
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s.scopeId,
                                    child: Text(
                                      s.effectiveTier == 'PERSONAL'
                                          ? l10n.commonPersonalSpace
                                          : s.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() {
                                _scopeId = v;
                                _keepSource = false;
                                final list =
                                    widget.membersByScope[v] ?? const [];
                                if (v.startsWith('personal/')) {
                                  _assigneeId = widget.currentUserId;
                                } else if (!list.any(
                                  (m) => m.userId == _assigneeId,
                                )) {
                                  _assigneeId = list.isNotEmpty
                                      ? list.first.userId
                                      : widget.currentUserId;
                                }
                              });
                            },
                          ),
                        ),
                        if (!isPersonal && scopeMembers.isNotEmpty) ...[
                          const SizedBox(width: 10, height: 12),
                          field(
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              key: ValueKey(
                                'quick-assignee-$_scopeId-$_assigneeId',
                              ),
                              initialValue:
                                  scopeMembers.any(
                                    (m) => m.userId == _assigneeId,
                                  )
                                  ? _assigneeId
                                  : scopeMembers.first.userId,
                              decoration: InputDecoration(
                                labelText: l10n.qcAssignee,
                              ),
                              items: scopeMembers
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m.userId,
                                      child: Text(
                                        m.displayName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => _assigneeId = v),
                            ),
                          ),
                        ],
                      ];
                      return stacked
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: fields,
                            )
                          : Row(children: fields);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.qcTitleLabel,
                        style: TextStyle(fontSize: 12, color: c.inkSec),
                      ),
                      Text(
                        '$titleUnits/$kMaxTitleVisualUnits',
                        style: OnCueTextStyles.monoNum(
                          TextStyle(
                            fontSize: 11,
                            fontWeight: titleUnits > kMaxTitleVisualUnits
                                ? OnCueTextStyles.headingWeight
                                : OnCueTextStyles.labelWeight,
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
                    decoration: InputDecoration(
                      hintText: l10n.qcTitleHint,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (widget.withSuggestions) ...[
                    AssignmentSuggestions(
                      key: ValueKey((_scopeId, _assigneeId)),
                      target: (_scopeId, _assigneeId ?? widget.currentUserId),
                      title: _titleCtrl,
                      onMember: (id) {
                        if (scopeMembers.any((m) => m.userId == id)) {
                          setState(() => _assigneeId = id);
                        }
                      },
                      onSlot: (date) => setState(() {
                        _timeMode = TimeMode.exact;
                        _dueLocal = date;
                      }),
                      onApply: (draft) => setState(() {
                        _titleCtrl.text = draft.title;
                        _deliverableCtrl.text = draft.deliverable;
                        _checklistCtrl.text = draft.checklist.join('\n');
                        _timeMode = draft.mode;
                        if (draft.dueAt != null) _dueLocal = draft.dueAt!;
                        _durationMinutes = draft.duration;
                        if (scopeMembers.any(
                          (m) => m.userId == draft.assigneeId,
                        )) {
                          _assigneeId = draft.assigneeId;
                        }
                        _errorText = null;
                      }),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SegmentedButton<TimeMode>(
                    style: OnCueTextStyles.isDesktop
                        ? null
                        : const ButtonStyle(
                            minimumSize: WidgetStatePropertyAll(Size(0, 44)),
                          ),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: TimeMode.exact,
                        label: Text(
                          l10n.timeModeExact,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ButtonSegment(
                        value: TimeMode.flexible,
                        label: Text(
                          l10n.timeModeFlexible,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ButtonSegment(
                        value: TimeMode.tbd,
                        label: Text(
                          l10n.timeModeTbd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    selected: {_timeMode},
                    onSelectionChanged: (sel) =>
                        setState(() => _timeMode = sel.first),
                  ),
                  ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (_timeMode == TimeMode.exact)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickDateTime,
                              icon: const Icon(Icons.event_outlined, size: 16),
                              label: Text(
                                formatShortDateTime(
                                  _dueLocal,
                                  locale: locale,
                                  l10n: l10n,
                                ),
                                style: OnCueTextStyles.monoNum(
                                  const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          )
                        else
                          Expanded(child: Text(l10n.fieldDurationMinutes)),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: _durationMinutes > 0
                              ? _durationMinutes.clamp(
                                  1,
                                  kMaxTaskDurationMinutes,
                                )
                              : 60,
                          items:
                              (<int>{
                                    ...kTaskDurationPresets,
                                    if (_durationMinutes > 0)
                                      _durationMinutes.clamp(
                                        1,
                                        kMaxTaskDurationMinutes,
                                      ),
                                  }.toList()..sort())
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: Text(formatDurationPreset(m, l10n)),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() {
                                _errorText = null;
                                _durationMinutes = v;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    if (_timeMode == TimeMode.flexible) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('qc-flex-window-btn'),
                            onPressed: () async {
                              final now = DateTime.now();
                              final picked = await pickLocalDateTime(
                                context,
                                initial:
                                    _flexWindowEndLocal ??
                                    now.add(const Duration(days: 2)),
                                firstDate: DateTime(
                                  now.year,
                                  now.month,
                                  now.day,
                                ),
                                lastDate: now.add(const Duration(days: 365)),
                              );
                              if (picked == null || !mounted) return;
                              setState(() => _flexWindowEndLocal = picked);
                            },
                            icon: const Icon(Icons.event_outlined, size: 15),
                            label: Text(
                              _flexWindowEndLocal == null
                                  ? l10n.fieldFlexWindowEnd
                                  : l10n.schedFlexWindowBefore(
                                      formatShortDateTime(
                                        _flexWindowEndLocal,
                                        locale: locale,
                                        l10n: l10n,
                                      ),
                                    ),
                              style: OnCueTextStyles.monoNum(
                                const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          if (_flexWindowEndLocal != null)
                            IconButton(
                              key: const ValueKey('qc-flex-window-clear'),
                              tooltip: l10n.schedFlexWindowClear,
                              onPressed: () =>
                                  setState(() => _flexWindowEndLocal = null),
                              icon: const Icon(Icons.close, size: 16),
                            ),
                        ],
                      ),
                    ],
                    if (_timeMode == TimeMode.exact) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('qc-end-time-btn'),
                            onPressed: () async {
                              final safeDur = _durationMinutes > 0
                                  ? _durationMinutes.clamp(
                                      1,
                                      kMaxTaskDurationMinutes,
                                    )
                                  : 60;
                              final currentEnd = _dueLocal.add(
                                Duration(minutes: safeDur),
                              );
                              final maxEnd = _dueLocal.add(
                                const Duration(minutes: kMaxTaskDurationMinutes),
                              );
                              final picked = await pickLocalDateTime(
                                context,
                                initial: currentEnd,
                                firstDate: DateTime(
                                  _dueLocal.year,
                                  _dueLocal.month,
                                  _dueLocal.day,
                                ),
                                lastDate: DateTime(
                                  maxEnd.year,
                                  maxEnd.month,
                                  maxEnd.day,
                                ),
                              );
                              if (picked == null || !mounted) return;
                              final diffMin = picked
                                  .difference(_dueLocal)
                                  .inMinutes;
                              if (diffMin < 1 ||
                                  diffMin > kMaxTaskDurationMinutes) {
                                setState(
                                  () => _errorText = l10n.schedEndTimeRangeErr,
                                );
                                return;
                              }
                              setState(() {
                                _errorText = null;
                                _durationMinutes = diffMin;
                              });
                            },
                            icon: const Icon(Icons.event_available, size: 15),
                            label: Text(
                              '${l10n.fieldEndTime} · ${formatShortDateTime(_dueLocal.add(Duration(minutes: _durationMinutes > 0 ? _durationMinutes : 60)), locale: locale, l10n: l10n)}',
                              style: OnCueTextStyles.monoNum(
                                const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          if (taskCrossesLocalMidnight(
                            _dueLocal,
                            _durationMinutes,
                          ))
                            OnCueBadge(
                              label: l10n.schedOvernightTag(
                                formatClockHHMM(
                                  _dueLocal
                                              .add(
                                                Duration(
                                                  minutes: _durationMinutes,
                                                ),
                                              )
                                              .hour *
                                          60 +
                                      _dueLocal
                                          .add(
                                            Duration(minutes: _durationMinutes),
                                          )
                                          .minute,
                                ),
                              ),
                              color: c.brand,
                              backgroundColor: c.brandSoft,
                              borderColor: c.brandBorder,
                              fontSize: 11,
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    if (_timeMode == TimeMode.exact)
                      Wrap(
                        spacing: 8,
                        children: [
                          ActionChip(
                            label: Text(l10n.dateTodayChip),
                            onPressed: () {
                              final n = DateTime.now();
                              setState(
                                () => _dueLocal = DateTime(
                                  n.year,
                                  n.month,
                                  n.day,
                                  18,
                                ),
                              );
                            },
                          ),
                          ActionChip(
                            label: Text(l10n.dateTomorrowChip),
                            onPressed: () {
                              final t = DateTime.now().add(
                                const Duration(days: 1),
                              );
                              setState(
                                () => _dueLocal = DateTime(
                                  t.year,
                                  t.month,
                                  t.day,
                                  10,
                                ),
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
                    decoration: InputDecoration(labelText: l10n.qcStepsLabel),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _deliverableCtrl,
                    maxLength: 500,
                    decoration: InputDecoration(
                      labelText: l10n.qcDeliverableLabel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.qcLockTitle,
                      style: const TextStyle(fontSize: 13),
                    ),
                    subtitle: Text(
                      l10n.qcLockSubtitle,
                      style: const TextStyle(fontSize: 11),
                    ),
                    value: _rigidity == Rigidity.hardLock,
                    onChanged: (v) => setState(
                      () => _rigidity = v
                          ? Rigidity.hardLock
                          : Rigidity.negotiable,
                    ),
                  ),
                  if (_hasSource)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _keepSource,
                      onChanged: (v) => setState(() => _keepSource = v == true),
                      title: Text(l10n.keepSource),
                      subtitle: Text(
                        _sourceText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 6),
            Text(_errorText!, style: TextStyle(fontSize: 12, color: c.danger)),
          ],
          const SizedBox(height: 12),
          FilledButton(
            style: OnCueTextStyles.isDesktop
                ? null
                : FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? l10n.commonCreating : l10n.qcCreateBtn),
          ),
        ],
      ),
    );
  }
}
