import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../../core/widgets/widgets.dart';

class NegotiationChangesSummary extends StatelessWidget {
  const NegotiationChangesSummary({
    super.key,
    required this.proposedChanges,
    this.impactSummary,
    this.suggestedAssigneeName,
    this.assigneeChipLabelBuilder,
  });

  final TaskNegotiationProposedChanges proposedChanges;
  final TaskNegotiationImpactSummary? impactSummary;
  final String? suggestedAssigneeName;
  final String Function(String name)? assigneeChipLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final ch = proposedChanges;
    final assigneeLabel = ch.suggestedAssigneeId == null
        ? suggestedAssigneeName
        : (ch.suggestedAssigneeId == 'UNASSIGNED'
              ? l10n.negSetUnassigned
              : (suggestedAssigneeName ?? l10n.commonCollaborator));

    final checklist = ch.checklist ?? const <String>[];
    final chips = <String>[
      if (ch.dueAt != null)
        l10n.negChipTime(
          formatShortDateTime(ch.dueAt, locale: locale, l10n: l10n),
        ),
      if (ch.timeMode == TimeMode.flexible) l10n.timeModeFlexible,
      if (ch.timeMode == TimeMode.tbd) l10n.timeModeTbd,
      if (ch.durationMinutes != null) l10n.negChipDuration(ch.durationMinutes!),
      if (ch.deliverable != null && ch.deliverable!.isNotEmpty)
        l10n.negChipDeliverable(ch.deliverable!),
      if (assigneeLabel != null && assigneeLabel.isNotEmpty)
        assigneeChipLabelBuilder != null
            ? assigneeChipLabelBuilder!(assigneeLabel)
            : l10n.negChipAssignee(assigneeLabel),
      for (var i = 0; i < checklist.length; i++)
        l10n.negChipStep(i + 1, checklist[i]),
    ];

    final impact = impactSummary;
    final hasImpact =
        impact != null &&
        (impact.hasHardConflict ||
            impact.hasNegotiableConflict ||
            impact.causesCascade);

    if (chips.isEmpty && !hasImpact) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: chips
                .map(
                  (label) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.hair),
                    ),
                    child: Text(
                      label,
                      style: OnCueTextStyles.monoNum(
                        TextStyle(fontSize: 11, color: c.ink),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        if (hasImpact) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.dangerSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              [
                if (impact.hasHardConflict) l10n.negImpactHardConflict,
                if (impact.hasNegotiableConflict && !impact.hasHardConflict)
                  l10n.rippleNegotiable,
                if (impact.causesCascade)
                  l10n.negImpactCascade(
                    impact.downstreamTitles.isNotEmpty
                        ? impact.downstreamTitles.join(l10n.commonListSeparator)
                        : l10n.negImpactCascadeGeneric,
                  ),
              ].join(' · '),
              style: TextStyle(fontSize: 11, color: c.danger),
            ),
          ),
        ],
      ],
    );
  }
}

typedef NegotiationCounterDraft = ({
  DateTime? dueAt,
  bool clearDueAt,
  int? durationMinutes,
  TimeMode? timeMode,
  DateTime? flexWindowEnd,
  bool clearFlexWindowEnd,
  String? deliverable,
  List<String>? checklist,
});

class NegotiationLeaderActions extends StatefulWidget {
  const NegotiationLeaderActions({
    super.key,
    required this.replyController,
    required this.isDecline,
    required this.busy,
    required this.candidates,
    required this.selectedTarget,
    required this.onTargetChanged,
    required this.onDecide,
    this.negotiation,
    this.task,
    this.proposedChanges,
    this.showReassignForProposals = false,
    this.denseInput = false,
  });

  final TextEditingController replyController;
  final bool isDecline;
  final bool busy;
  final List<ScopeMember> candidates;
  final String selectedTarget;
  final ValueChanged<String?> onTargetChanged;
  final Future<bool> Function(
    TaskNegotiationLeaderDecision decision, {
    String? assigneeId,
    NegotiationCounterDraft? counter,
  })
  onDecide;
  final TaskNegotiationItem? negotiation;
  final TaskCard? task;
  final TaskNegotiationProposedChanges? proposedChanges;
  final bool showReassignForProposals;
  final bool denseInput;

  @override
  State<NegotiationLeaderActions> createState() =>
      _NegotiationLeaderActionsState();
}

class _NegotiationLeaderActionsState extends State<NegotiationLeaderActions> {
  bool _counterOpen = false;
  late TimeMode _counterMode;
  DateTime? _counterDue;
  DateTime? _counterFlexEnd;
  int _counterDuration = 60;
  final _counterDeliverable = TextEditingController();
  final _counterChecklist = TextEditingController();
  String? _counterError;

  @override
  void initState() {
    super.initState();
    _seedFromProposal();
  }

  @override
  void didUpdateWidget(NegotiationLeaderActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.negotiation?.negotiationId !=
        widget.negotiation?.negotiationId) {
      _counterOpen = false;
      _seedFromProposal();
    }
  }

  void _seedFromProposal() {
    final ch = widget.proposedChanges ?? widget.negotiation?.proposedChanges;
    final task = widget.task;
    final neg = widget.negotiation;
    _counterMode =
        ch?.timeMode ??
        (ch?.dueAt != null
            ? TimeMode.exact
            : (task?.timeMode ?? neg?.taskTimeMode ?? TimeMode.tbd));
    _counterDue =
        ch?.dueAt?.toLocal() ??
        task?.dueAt?.toLocal() ??
        neg?.taskDueAt?.toLocal();
    _counterFlexEnd =
        task?.flexWindowEnd?.toLocal() ?? neg?.taskFlexWindowEnd?.toLocal();
    final dur =
        ch?.durationMinutes ??
        task?.durationMinutes ??
        neg?.taskDurationMinutes ??
        60;
    _counterDuration = dur > 0 ? dur.clamp(1, kMaxTaskDurationMinutes) : 60;
    _counterDeliverable.text =
        ch?.deliverable ?? task?.deliverable ?? neg?.taskDeliverable ?? '';
    final seedChecklist = ch?.checklist ??
        task?.checklist ??
        (neg?.taskChecklist.isNotEmpty == true
            ? neg!.taskChecklist
            : const <String>[]);
    _counterChecklist.text = seedChecklist.join('\n');
    _counterError = null;
  }

  @override
  void dispose() {
    _counterDeliverable.dispose();
    _counterChecklist.dispose();
    super.dispose();
  }

  Future<void> _submitCounter() async {
    final l10n = context.l10n;
    if (_counterMode == TimeMode.exact && _counterDue == null) {
      setState(() => _counterError = l10n.negCounterNeedTime);
      return;
    }
    if (_counterDuration < 1 || _counterDuration > kMaxTaskDurationMinutes) {
      setState(() => _counterError = l10n.ingestDurationInvalid);
      return;
    }
    final deliv = _counterDeliverable.text.trim();
    if (deliv.length > 500) {
      setState(() => _counterError = l10n.qcDeliverableTooLong);
      return;
    }
    final checklist = _counterChecklist.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (checklist.length > kMaxChecklistItems ||
        checklist.any((l) => visualWidth(l) > kMaxChecklistItemVisualUnits)) {
      setState(() => _counterError = l10n.negCounterChecklistErr);
      return;
    }
    setState(() => _counterError = null);

    final ch = widget.proposedChanges ?? widget.negotiation?.proposedChanges;
    final task = widget.task;
    final neg = widget.negotiation;
    final baseMode = task?.timeMode ?? neg?.taskTimeMode ?? TimeMode.tbd;
    final baseDue = task?.dueAt?.toLocal() ?? neg?.taskDueAt?.toLocal();
    final baseFlexEnd =
        task?.flexWindowEnd?.toLocal() ?? neg?.taskFlexWindowEnd?.toLocal();
    final baseDur = task?.durationMinutes ?? neg?.taskDurationMinutes;
    final baseDeliv = (task?.deliverable ?? neg?.taskDeliverable ?? '').trim();
    final baseChecklist = task?.checklist ?? neg?.taskChecklist ?? const <String>[];

    final modeChanged = _counterMode != baseMode || ch?.timeMode != null;
    final dueChanged =
        _counterMode == TimeMode.exact &&
        _counterDue != null &&
        (_counterDue != baseDue || modeChanged || ch?.dueAt != null);
    final clearDue = _counterMode != TimeMode.exact && baseDue != null;
    final flexChanged =
        _counterMode == TimeMode.flexible && _counterFlexEnd != baseFlexEnd;
    final clearFlex =
        (_counterMode != TimeMode.flexible && baseFlexEnd != null) ||
        (_counterMode == TimeMode.flexible &&
            _counterFlexEnd == null &&
            baseFlexEnd != null);
    final durChanged =
        _counterDuration != baseDur || ch?.durationMinutes != null;
    final delivChanged =
        deliv != baseDeliv || (ch?.deliverable != null && deliv.isNotEmpty);
    final checklistChanged =
        checklist.join('\n') != baseChecklist.join('\n') ||
        ch?.checklist != null;

    final ok = await widget.onDecide(
      TaskNegotiationLeaderDecision.counter,
      counter: (
        dueAt: dueChanged ? _counterDue : null,
        clearDueAt: clearDue,
        durationMinutes: durChanged ? _counterDuration : null,
        timeMode: modeChanged ? _counterMode : null,
        flexWindowEnd: flexChanged ? _counterFlexEnd : null,
        clearFlexWindowEnd: clearFlex,
        deliverable: delivChanged ? deliv : null,
        checklist: checklistChanged ? checklist : null,
      ),
    );
    if (ok && mounted) {
      setState(() => _counterOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final showReassign =
        widget.candidates.isNotEmpty &&
        (widget.isDecline || widget.showReassignForProposals);
    final safeDur = _counterDuration > 0
        ? _counterDuration.clamp(1, kMaxTaskDurationMinutes)
        : 60;
    final durations = (<int>{...kTaskDurationPresets, safeDur}.toList()
      ..sort());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        TextField(
          controller: widget.replyController,
          decoration: InputDecoration(
            hintText: l10n.negReplyHint,
            isDense: widget.denseInput,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!widget.isDecline) ...[
              FilledButton(
                onPressed: widget.busy
                    ? null
                    : () => widget.onDecide(
                        TaskNegotiationLeaderDecision.accept,
                      ),
                child: Text(l10n.negAccept),
              ),
              OutlinedButton(
                key: const ValueKey('neg-counter-toggle'),
                onPressed: widget.busy
                    ? null
                    : () => setState(() {
                        _counterOpen = !_counterOpen;
                        if (_counterOpen) _seedFromProposal();
                      }),
                child: Text(l10n.negCounterOffer),
              ),
              OutlinedButton(
                onPressed: widget.busy
                    ? null
                    : () => widget.onDecide(
                        TaskNegotiationLeaderDecision.reject,
                      ),
                child: Text(l10n.negKeepOriginal),
              ),
            ],
            if (showReassign) ...[
              DropdownButton<String>(
                value: widget.selectedTarget,
                items: widget.candidates
                    .map(
                      (m) => DropdownMenuItem(
                        value: m.userId,
                        child: Text(m.displayName),
                      ),
                    )
                    .toList(),
                onChanged: widget.busy ? null : widget.onTargetChanged,
              ),
              FilledButton.tonal(
                onPressed: widget.busy || widget.selectedTarget.isEmpty
                    ? null
                    : () => widget.onDecide(
                        TaskNegotiationLeaderDecision.reassign,
                        assigneeId: widget.selectedTarget,
                      ),
                child: Text(l10n.negConfirmReassign),
              ),
            ],
            if (widget.isDecline)
              OutlinedButton(
                onPressed: widget.busy
                    ? null
                    : () => widget.onDecide(
                        TaskNegotiationLeaderDecision.releaseUnassigned,
                      ),
                child: Text(l10n.negSetUnassigned),
              ),
            TextButton(
              onPressed: widget.busy
                  ? null
                  : () => widget.onDecide(
                      TaskNegotiationLeaderDecision.cancelTask,
                    ),
              style: TextButton.styleFrom(foregroundColor: c.danger),
              child: Text(l10n.negCancelTask),
            ),
          ],
        ),
        if (!widget.isDecline && _counterOpen) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('neg-counter-form'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.hair),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entry in {
                      TimeMode.exact: l10n.timeModeExact,
                      TimeMode.flexible: l10n.timeModeFlexible,
                      TimeMode.tbd: l10n.timeModeTbd,
                    }.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: _counterMode == entry.key,
                        onSelected: widget.busy
                            ? null
                            : (_) => setState(() {
                                _counterMode = entry.key;
                                _counterError = null;
                              }),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_counterMode == TimeMode.flexible) ...[
                      OutlinedButton.icon(
                        key: const ValueKey('neg-counter-flex-end-btn'),
                        onPressed: widget.busy
                            ? null
                            : () async {
                                final now = DateTime.now();
                                final picked = await pickLocalDateTime(
                                  context,
                                  initial:
                                      _counterFlexEnd ??
                                      now.add(const Duration(days: 2)),
                                  firstDate: now.subtract(
                                    const Duration(days: 30),
                                  ),
                                  lastDate: now.add(const Duration(days: 365)),
                                );
                                if (picked != null && mounted) {
                                  setState(() {
                                    _counterFlexEnd = picked;
                                    _counterError = null;
                                  });
                                }
                              },
                        icon: const Icon(Icons.event_outlined, size: 14),
                        label: Text(
                          _counterFlexEnd == null
                              ? l10n.fieldFlexWindowEnd
                              : l10n.schedFlexWindowBefore(
                                  formatShortDateTime(
                                    _counterFlexEnd,
                                    locale: locale,
                                    l10n: l10n,
                                  ),
                                ),
                          style: OnCueTextStyles.monoNum(
                            const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      if (_counterFlexEnd != null)
                        IconButton(
                          tooltip: l10n.schedFlexWindowClear,
                          icon: const Icon(Icons.close, size: 15),
                          onPressed: widget.busy
                              ? null
                              : () => setState(() => _counterFlexEnd = null),
                        ),
                    ],
                    if (_counterMode == TimeMode.exact)
                      OutlinedButton.icon(
                        key: const ValueKey('neg-counter-start-btn'),
                        onPressed: widget.busy
                            ? null
                            : () async {
                                final now = DateTime.now();
                                final picked = await pickLocalDateTime(
                                  context,
                                  initial:
                                      _counterDue ??
                                      now.add(const Duration(hours: 2)),
                                  firstDate: now.subtract(
                                    const Duration(days: 30),
                                  ),
                                  lastDate: now.add(const Duration(days: 365)),
                                );
                                if (picked != null && mounted) {
                                  setState(() {
                                    _counterDue = picked;
                                    _counterError = null;
                                  });
                                }
                              },
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                        ),
                        label: Text(
                          _counterDue == null
                              ? l10n.taskNegPickTime
                              : formatShortDateTime(
                                  _counterDue,
                                  locale: locale,
                                  l10n: l10n,
                                ),
                          style: OnCueTextStyles.monoNum(
                            const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    DropdownButton<int>(
                      value: safeDur,
                      items: durations
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(formatDurationPreset(m, l10n)),
                            ),
                          )
                          .toList(),
                      onChanged: widget.busy
                          ? null
                          : (v) {
                              if (v != null) {
                                setState(() {
                                  _counterDuration = v;
                                  _counterError = null;
                                });
                              }
                            },
                    ),
                    if (_counterMode == TimeMode.exact &&
                        _counterDue != null) ...[
                      OutlinedButton.icon(
                        key: const ValueKey('neg-counter-end-btn'),
                        onPressed: widget.busy
                            ? null
                            : () async {
                                final due = _counterDue!;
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
                                        _counterError = l10n.schedEndTimeRangeErr,
                                  );
                                  return;
                                }
                                setState(() {
                                  _counterDuration = diffMin;
                                  _counterError = null;
                                });
                              },
                        icon: const Icon(Icons.event_available, size: 14),
                        label: Text(
                          '${l10n.fieldEndTime} · ${formatShortDateTime(_counterDue!.add(Duration(minutes: safeDur)), locale: locale, l10n: l10n)}',
                          style: OnCueTextStyles.monoNum(
                            const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      if (taskCrossesLocalMidnight(_counterDue, safeDur))
                        OnCueBadge(
                          label: l10n.schedOvernightTag(
                            formatClockHHMM(
                              _counterDue!
                                          .add(Duration(minutes: safeDur))
                                          .hour *
                                      60 +
                                  _counterDue!
                                      .add(Duration(minutes: safeDur))
                                      .minute,
                            ),
                          ),
                          color: c.brand,
                          backgroundColor: c.brandSoft,
                          borderColor: c.brandBorder,
                          fontSize: 10,
                        ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _counterDeliverable,
                  enabled: !widget.busy,
                  maxLength: 500,
                  decoration: InputDecoration(
                    labelText: l10n.taskNegDeliverableLabel,
                    isDense: true,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('neg-counter-checklist-input'),
                  controller: _counterChecklist,
                  enabled: !widget.busy,
                  maxLines: 3,
                  minLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.fieldChecklist,
                    hintText: l10n.negCounterChecklistHint,
                    isDense: true,
                  ),
                ),
                if (_counterError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _counterError!,
                    style: TextStyle(fontSize: 11, color: c.danger),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    key: const ValueKey('neg-counter-submit'),
                    onPressed: widget.busy ? null : _submitCounter,
                    child: Text(l10n.negCounterSend),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
