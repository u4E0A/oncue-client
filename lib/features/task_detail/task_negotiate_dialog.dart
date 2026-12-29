import 'dart:async';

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
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/negotiation_widgets.dart';
import '../workspace/ripple_impact_banner.dart';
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

  final _stepsCtrl = TextEditingController();
  List<NegotiationSuggestionItem> _aiPresets = const [];
  bool _generating = false;
  String _parseSource = 'manual';
  String? _notice;
  int _rippleRevision = 0;
  late TimeMode _mode;

  TaskNegotiationStance _stance = TaskNegotiationStance.counterTerms;
  DateTime? _dueLocal;
  int _durationMinutes = 60;
  String? _suggestedAssigneeId;
  List<NegotiationSuggestionItem> _presets = const [];
  String? _activePresetId;
  RippleImpact? _ripple;
  TaskNegotiationImpactSummary? _presetImpact;
  Timer? _rippleDebounce;
  bool _submitting = false;
  String? _errorText;

  int _sanitizeDuration(int? v) =>
      (v != null && v > 0) ? v.clamp(1, kMaxTaskDurationMinutes) : 60;

  @override
  void initState() {
    super.initState();
    _dueLocal = widget.task.dueAt?.toLocal();
    _mode = widget.task.timeMode;
    _stepsCtrl.text = widget.task.checklist.join('\n');
    _durationMinutes = _sanitizeDuration(widget.task.durationMinutes);
    _deliverableCtrl.text = widget.task.deliverable ?? '';
    unawaited(_loadSuggestions());
  }

  @override
  void dispose() {
    _rippleDebounce?.cancel();
    _rawCtrl.dispose();
    _summaryCtrl.dispose();
    _stepsCtrl.dispose();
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

  Object get _draft => (
    _rawCtrl.text,
    _summaryCtrl.text,
    _stance,
    _durationMinutes,
    _mode,
    _dueLocal,
    _deliverableCtrl.text,
    _stepsCtrl.text,
    _suggestedAssigneeId,
  );

  Future<void> _suggest({required bool parse}) async {
    final api = ref.read(apiClientProvider);
    if (api == null || _generating || _submitting) return;
    final l = context.l10n;
    final message = _rawCtrl.text.trim();
    if (parse && message.isEmpty) {
      setState(() => _errorText = l.taskNegErrEmpty);
      return;
    }
    final draft = _draft;
    setState(() {
      _generating = true;
      _errorText = null;
      _notice = null;
    });
    try {
      if (parse) {
        final result = await api.parseNegotiation(widget.task.taskId, message);
        if (!mounted || api != ref.read(apiClientProvider)) return;
        if (draft != _draft) {
          setState(() => _notice = l.negStale);
          return;
        }
        _applyPreset(result);
      } else {
        final items = await api.suggestNegotiations(widget.task.taskId);
        if (!mounted || api != ref.read(apiClientProvider)) return;
        setState(() {
          _aiPresets = items;
          if (items.isEmpty) _notice = l.draftEmpty;
        });
      }
    } catch (e) {
      if (!mounted) return;
      if (e is ApiProblemException && e.isStructuredLimitError) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      } else {
        setState(() => _errorText = formatLocalizedError(e, l));
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  void _scheduleRippleCheck() {
    final revision = ++_rippleRevision;
    setState(() {
      _ripple = null;
      _presetImpact = null;
    });
    _rippleDebounce?.cancel();
    final due = _dueLocal;
    if (_mode != TimeMode.exact ||
        due == null ||
        _stance == TaskNegotiationStance.suggestCancel) {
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
        if (mounted && revision == _rippleRevision) {
          setState(() => _ripple = impact);
        }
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
      _parseSource = item.source == 'llm' ? 'llm' : 'manual';
      _notice = _parseSource == 'llm' ? context.l10n.negParsed : null;
      _mode =
          ch.timeMode ??
          (ch.dueAt != null ? TimeMode.exact : widget.task.timeMode);
      _dueLocal = (ch.dueAt ?? widget.task.dueAt)?.toLocal();
      _durationMinutes = _sanitizeDuration(
        ch.durationMinutes ?? widget.task.durationMinutes,
      );
      _deliverableCtrl.text = ch.deliverable ?? widget.task.deliverable ?? '';
      _stepsCtrl.text = (ch.checklist ?? widget.task.checklist).join('\n');
      _suggestedAssigneeId =
          ch.suggestedAssigneeId == 'UNASSIGNED' ||
              widget.scopeMembers.any(
                (m) =>
                    m.userId == ch.suggestedAssigneeId &&
                    m.userId != widget.currentUserId,
              )
          ? ch.suggestedAssigneeId
          : null;
      _errorText = null;
    });
    _scheduleRippleCheck();
    final summary = item.impactSummary;
    if (summary != null &&
        _dueLocal != null &&
        _mode == TimeMode.exact &&
        _stance != TaskNegotiationStance.suggestCancel) {
      setState(() => _presetImpact = summary);
    }
  }

  Future<void> _pickDueDateTime() async {
    final now = DateTime.now();
    final picked = await pickLocalDateTime(
      context,
      initial: _dueLocal ?? now.add(const Duration(hours: 2)),
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() => _dueLocal = picked);
    _scheduleRippleCheck();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final raw = _rawCtrl.text.trim();
    final summary = _summaryCtrl.text.trim();
    if (raw.isEmpty && summary.isEmpty) {
      setState(() => _errorText = l10n.taskNegErrEmpty);
      return;
    }
    if (raw.length > 800) {
      setState(() => _errorText = l10n.taskNegErrRawLen);
      return;
    }
    if (summary.length > 240) {
      setState(() => _errorText = l10n.taskNegErrSummaryLen);
      return;
    }

    final changes = <String, dynamic>{};
    if (_stance != TaskNegotiationStance.suggestCancel) {
      if (_mode != widget.task.timeMode) {
        changes['time_mode'] = _mode.name.toUpperCase();
      }
      if (_mode == TimeMode.exact &&
          _dueLocal != null &&
          (_mode != widget.task.timeMode ||
              _dueLocal != widget.task.dueAt?.toLocal())) {
        changes['due_at'] = _dueLocal!.toUtc().toIso8601String();
        changes['time_mode'] = 'EXACT';
      }
      if (_durationMinutes < 1 || _durationMinutes > kMaxTaskDurationMinutes) {
        setState(() => _errorText = l10n.ingestDurationInvalid);
        return;
      }
      if (_durationMinutes != widget.task.durationMinutes) {
        changes['duration_minutes'] = _durationMinutes;
      }
      final deliv = _deliverableCtrl.text.trim();
      if (deliv.isNotEmpty && deliv != (widget.task.deliverable ?? '')) {
        if (deliv.length > 500) {
          setState(() => _errorText = l10n.qcDeliverableTooLong);
          return;
        }
        changes['deliverable'] = deliv;
      }
      final steps = _stepsCtrl.text
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (steps.length > kMaxChecklistItems ||
          steps.any((s) => visualWidth(s) > kMaxChecklistItemVisualUnits)) {
        setState(() => _errorText = l10n.qcStepsTooLong);
        return;
      }
      if (steps.join('\n') != widget.task.checklist.join('\n')) {
        changes['checklist'] = steps;
      }
      if (_suggestedAssigneeId != null && _suggestedAssigneeId!.isNotEmpty) {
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
        parseSource: _parseSource,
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.taskNegSentToast)));
      Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      if (e.isStructuredLimitError) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      } else {
        setState(() => _errorText = localizeApiProblem(e, context.l10n));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorText = formatLocalizedError(e, context.l10n);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    final ai = ref.watch(
      authControllerProvider.select(
        (s) =>
            (s.capabilities?.llmRoles['negotiation'] ??
                    s.capabilities?.llmConfigured) ==
                true &&
            !s.isOfflineSession,
      ),
    );
    final presets = [..._presets, if (ai) ..._aiPresets];
    final candidates = widget.scopeMembers
        .where((m) => m.userId != widget.currentUserId)
        .toList();
    final durations = <int>{...kTaskDurationPresets, _durationMinutes}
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
                          l10n.taskNegDialogTitle,
                          style: OnCueTextStyles.cardTitle(c),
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
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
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
                    if (ai)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const ValueKey('generate-negotiations'),
                          icon: const Icon(
                            Icons.auto_awesome_outlined,
                            size: 15,
                          ),
                          onPressed: _generating || _submitting
                              ? null
                              : () => _suggest(parse: false),
                          label: Text(l10n.draftSuggestions),
                        ),
                      ),
                    if (_generating)
                      const LinearProgressIndicator(minHeight: 2),
                    if (presets.isNotEmpty) ...[
                      Text(
                        l10n.taskNegPresetsLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: OnCueTextStyles.emphasisWeight,
                          color: c.inkSec,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: presets.map((p) {
                          final selected = _activePresetId == p.suggestionId;
                          return ChoiceChip(
                            tooltip: p.description.isEmpty
                                ? null
                                : p.description,
                            label: Text(
                              p.source == 'llm' ? 'AI · ${p.label}' : p.label,
                            ),
                            selected: selected,
                            onSelected: (_) => _applyPreset(p),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      l10n.taskNegStanceLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: OnCueTextStyles.emphasisWeight,
                        color: c.inkSec,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final opt in [
                          (
                            val: TaskNegotiationStance.counterTerms,
                            label: l10n.taskNegStanceTime,
                          ),
                          (
                            val: TaskNegotiationStance.proposeChanges,
                            label: l10n.taskNegStanceDeliverable,
                          ),
                          (
                            val: TaskNegotiationStance.requestReassign,
                            label: l10n.taskNegStanceReassign,
                          ),
                          (
                            val: TaskNegotiationStance.suggestCancel,
                            label: l10n.taskNegStanceCancel,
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
                      onChanged: (_) => setState(() {
                        _parseSource = 'manual';
                        _activePresetId = null;
                        _notice = null;
                      }),
                      maxLength: 800,
                      maxLines: 3,
                      minLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.taskNegRawLabel,
                        hintText: l10n.taskNegRawHint,
                      ),
                    ),
                    if (ai)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const ValueKey('parse-negotiation'),
                          icon: const Icon(
                            Icons.auto_fix_high_outlined,
                            size: 15,
                          ),
                          onPressed: _generating || _submitting
                              ? null
                              : () => _suggest(parse: true),
                          label: Text(l10n.negParse),
                        ),
                      ),
                    if (_notice != null)
                      Text(
                        _notice!,
                        style: TextStyle(fontSize: 12, color: c.brand),
                      ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _summaryCtrl,
                      maxLength: 240,
                      decoration: InputDecoration(
                        labelText: l10n.taskNegSummaryLabel,
                      ),
                    ),
                    if (_stance != TaskNegotiationStance.suggestCancel) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final m in {
                            TimeMode.exact: l10n.timeModeExact,
                            TimeMode.flexible: l10n.timeModeFlexible,
                            TimeMode.tbd: l10n.timeModeTbd,
                          }.entries)
                            ChoiceChip(
                              label: Text(m.value),
                              selected: _mode == m.key,
                              onSelected: (_) async {
                                if (m.key == TimeMode.exact &&
                                    _dueLocal == null) {
                                  await _pickDueDateTime();
                                  if (!mounted || _dueLocal == null) return;
                                }
                                setState(() => _mode = m.key);
                                _scheduleRippleCheck();
                              },
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          if (_mode == TimeMode.exact)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickDueDateTime,
                                icon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 15,
                                ),
                                label: Text(
                                  _dueLocal != null
                                      ? formatShortDateTime(
                                          _dueLocal,
                                          locale: locale,
                                        )
                                      : l10n.taskNegPickTime,
                                  style: OnCueTextStyles.monoNum(
                                    const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            )
                          else
                            Expanded(child: Text(l10n.fieldDurationMinutes)),
                          const SizedBox(width: 10),
                          DropdownButton<int>(
                            value: _sanitizeDuration(_durationMinutes),
                            items: sortedDurations
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(formatDurationPreset(m, l10n)),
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
                      if (_mode == TimeMode.exact && _dueLocal != null) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('negotiate-end-time-btn'),
                              onPressed: () async {
                                final due = _dueLocal!;
                                final safeDur = _sanitizeDuration(
                                  _durationMinutes,
                                );
                                final currentEnd = due.add(
                                  Duration(minutes: safeDur),
                                );
                                final maxEnd = due.add(
                                  const Duration(
                                    minutes: kMaxTaskDurationMinutes,
                                  ),
                                );
                                final picked = await pickLocalDateTime(
                                  context,
                                  initial: currentEnd,
                                  firstDate: DateTime(
                                    due.year,
                                    due.month,
                                    due.day,
                                  ),
                                  lastDate: DateTime(
                                    maxEnd.year,
                                    maxEnd.month,
                                    maxEnd.day,
                                  ),
                                );
                                if (picked == null || !mounted) return;
                                final diffMin = picked
                                    .difference(due)
                                    .inMinutes;
                                if (diffMin < 1 ||
                                    diffMin > kMaxTaskDurationMinutes) {
                                  setState(
                                    () =>
                                        _errorText = l10n.schedEndTimeRangeErr,
                                  );
                                  return;
                                }
                                setState(() {
                                  _errorText = null;
                                  _durationMinutes = diffMin;
                                });
                                _scheduleRippleCheck();
                              },
                              icon: const Icon(Icons.event_available, size: 15),
                              label: Text(
                                '${l10n.fieldEndTime} · ${formatShortDateTime(_dueLocal!.add(Duration(minutes: _sanitizeDuration(_durationMinutes))), locale: locale, l10n: l10n)}',
                                style: OnCueTextStyles.monoNum(
                                  const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            if (taskCrossesLocalMidnight(
                              _dueLocal,
                              _sanitizeDuration(_durationMinutes),
                            ))
                              OnCueBadge(
                                label: l10n.schedOvernightTag(
                                  formatClockHHMM(
                                    _dueLocal!
                                                .add(
                                                  Duration(
                                                    minutes: _sanitizeDuration(
                                                      _durationMinutes,
                                                    ),
                                                  ),
                                                )
                                                .hour *
                                            60 +
                                        _dueLocal!
                                            .add(
                                              Duration(
                                                minutes: _sanitizeDuration(
                                                  _durationMinutes,
                                                ),
                                              ),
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
                    ],
                    if (_stance != TaskNegotiationStance.suggestCancel)
                      ExpansionTile(
                        key: ValueKey((_activePresetId, _stance, _parseSource)),
                        title: Text(
                          l10n.negMoreFields,
                          style: const TextStyle(fontSize: 13),
                        ),
                        tilePadding: EdgeInsets.zero,
                        initiallyExpanded:
                            _stance == TaskNegotiationStance.proposeChanges ||
                            _stance == TaskNegotiationStance.requestReassign ||
                            _parseSource == 'llm' ||
                            _suggestedAssigneeId != null ||
                            _stepsCtrl.text !=
                                widget.task.checklist.join('\n') ||
                            _deliverableCtrl.text !=
                                (widget.task.deliverable ?? ''),
                        children: [
                          const SizedBox(height: 10),
                          TextField(
                            controller: _deliverableCtrl,
                            maxLength: 500,
                            decoration: InputDecoration(
                              labelText: l10n.taskNegDeliverableLabel,
                            ),
                          ),
                          TextField(
                            controller: _stepsCtrl,
                            minLines: 2,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: l10n.qcStepsLabel,
                            ),
                          ),
                          if (candidates.isNotEmpty ||
                              _suggestedAssigneeId != null) ...[
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              key: ValueKey(
                                'negotiate-assignee-$_suggestedAssigneeId',
                              ),
                              isExpanded: true,
                              initialValue: _suggestedAssigneeId ?? '',
                              decoration: InputDecoration(
                                labelText: l10n.taskNegAssigneeLabel,
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: '',
                                  child: Text(l10n.commonNone),
                                ),
                                DropdownMenuItem(
                                  value: 'UNASSIGNED',
                                  child: Text(l10n.negSetUnassigned),
                                ),
                                for (final m in candidates)
                                  DropdownMenuItem(
                                    value: m.userId,
                                    child: Text(
                                      m.displayName,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (v) => setState(
                                () => _suggestedAssigneeId = v == '' ? null : v,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                        ],
                      ),
                    if (_ripple == null && _presetImpact != null)
                      NegotiationChangesSummary(
                        proposedChanges: const TaskNegotiationProposedChanges(),
                        impactSummary: _presetImpact,
                      ),
                    if (_ripple != null) ...[
                      const SizedBox(height: 10),
                      RippleImpactBanner(impact: _ripple!, isProposal: true),
                    ],
                  ],
                ),
              ),
            ),
            if (_errorText != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  _errorText!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: c.danger),
                ),
              ),
            Divider(height: 1, color: c.hair),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const ValueKey('negotiate-submit-btn'),
                    style: OnCueTextStyles.isDesktop
                        ? null
                        : FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                    onPressed: _submitting || _generating ? null : _submit,
                    child: Text(
                      _submitting
                          ? l10n.commonSubmitting
                          : l10n.taskNegSubmitBtn,
                    ),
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
