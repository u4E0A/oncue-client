import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../../core/widgets/widgets.dart';

typedef IngestDraft = Map<String, dynamic>;

class ReviewSelection {
  ReviewSelection(this.run)
    : tasks = run.items('drafts').map((v) => {...v}).toList(),
      facts = run.items('fact_candidates') {
    tasksSelected.addAll(tasks.map((d) => d['draft_id'] as String));
    factsSelected.addAll(facts.asMap().keys);
  }
  final IngestRun run;
  final List<IngestDraft> tasks, facts;
  final tasksSelected = <String>{};
  final factsSelected = <int>{};
  final expanded = <String>{};
  final Map<String, GlobalKey> anchors = {};
  String? focus;
  List<IngestDraft> get selectedTasks =>
      tasks.where((v) => tasksSelected.contains(v['draft_id'])).toList();
  List<IngestDraft> get selectedFacts => [
    for (final i in facts.asMap().keys)
      if (factsSelected.contains(i))
        {
          for (final k in ['label', 'definition', 'value'])
            k: facts[i][k] ?? '',
        },
  ];
  void add() {
    final id = const Uuid().v4();
    tasks.add({
      'draft_id': id,
      'title': '',
      'checklist': <String>[],
      'deliverable': null,
      'assignee_id': 'UNASSIGNED',
      'time_mode': 'TBD',
      'duration_minutes': 60,
      'depends_on_draft_ids': <String>[],
      'fact_refs': <String>[],
      'missing_slots': <String>[],
    });
    tasksSelected.add(id);
    expanded.add(id);
  }

  bool valid(InstanceLimits limits) =>
      (tasksSelected.isNotEmpty || factsSelected.isNotEmpty) &&
      selectedTasks.every((d) => issue(d, limits) == null);
  String? issue(IngestDraft d, InstanceLimits limits) {
    final title = (d['title'] as String? ?? '').trim();
    final steps = d['checklist'] as List? ?? const [];
    if (title.isEmpty || visualWidth(title) > limits.maxTaskTitleVisualUnits) {
      return 'title';
    }
    if (steps.length > limits.maxChecklistItems ||
        steps.any(
          (v) => visualWidth(v.toString()) > limits.maxChecklistItemVisualUnits,
        )) {
      return 'steps';
    }
    if ((d['deliverable'] as String? ?? '').length > 500) return 'deliverable';
    final dur = (d['duration_minutes'] as num?)?.toInt() ?? 60;
    if (dur < 1 || dur > kMaxTaskDurationMinutes) return 'duration';
    if (d['time_mode'] == 'EXACT' &&
        DateTime.tryParse(d['exact_datetime'] as String? ?? '') == null) {
      return 'time';
    }
    return null;
  }
}

Widget importChoice(
  String label,
  String? value,
  Map<String, String> options,
  ValueChanged<String> changed, {
  double width = 186,
}) {
  final resolved = options.containsKey(value) ? value : null;
  return SizedBox(
    width: width,
    child: DropdownButtonFormField<String>(
      key: ValueKey((label, resolved, options.length)),
      isExpanded: true,
      initialValue: resolved,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (v != null) changed(v);
      },
    ),
  );
}

class ReviewPanel extends StatelessWidget {
  const ReviewPanel({
    super.key,
    required this.selection,
    required this.names,
    required this.limits,
    required this.changed,
  });
  final ReviewSelection selection;
  final Map<String, String> names;
  final InstanceLimits limits;
  final VoidCallback changed;

  Widget _header(String title, int count, int total, ValueChanged<bool> all) {
    return Row(
      children: [
        Checkbox(
          tristate: true,
          value: count == 0
              ? false
              : count == total
              ? true
              : null,
          onChanged: total == 0
              ? null
              : (_) {
                  all(count != total);
                  changed();
                },
        ),
        Flexible(
          child: Text(
            '$title  $count / $total',
            style: TextStyle(fontWeight: OnCueTextStyles.headingWeight),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = selection, l = context.l10n, c = context.oncueColors;
    final obsolete = s.run.review['obsolete_notes'] as List? ?? const [];
    final spans = s.run.items('source_spans');
    final conflicts = s.run.items('conflicts');
    final details = <Widget>[
      if (s.facts.isNotEmpty) ...[
        _header(l.ingestFacts, s.factsSelected.length, s.facts.length, (all) {
          s.factsSelected.clear();
          if (all) s.factsSelected.addAll(s.facts.asMap().keys);
        }),
        for (final i in s.facts.asMap().keys)
          Card(
            child: CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              value: s.factsSelected.contains(i),
              title: Text('${s.facts[i]['label']} · ${s.facts[i]['value']}'),
              subtitle: Text(s.facts[i]['definition'] as String? ?? ''),
              onChanged: (v) {
                if (v == true) {
                  s.factsSelected.add(i);
                } else {
                  s.factsSelected.remove(i);
                }
                changed();
              },
            ),
          ),
      ],
      if (obsolete.isNotEmpty)
        OnCueSectionCard(
          title: l.ingestObsolete,
          child: Text(obsolete.join('\n')),
        ),
      if (conflicts.isNotEmpty)
        OnCueSectionCard(
          title: l.ingestConflicts,
          child: Text(
            [
              for (final item in conflicts)
                item['message'] ??
                    item['title'] ??
                    item['reason'] ??
                    item['draft_id'] ??
                    l.ingestConflicts,
            ].join('\n'),
          ),
        ),
      if (spans.isNotEmpty)
        OnCueSectionCard(
          title: l.ingestSource,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final span in spans)
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  title: Text(span['excerpt'] as String? ?? ''),
                  selected: s.focus == span['draft_id'],
                  selectedTileColor: c.brandSoft,
                  onTap: () {
                    s.focus = span['draft_id'] as String?;
                    changed();
                    final target = s.anchors[s.focus]?.currentContext;
                    if (target != null) {
                      Scrollable.ensureVisible(
                        target,
                        alignment: 0.2,
                        duration: const Duration(milliseconds: 220),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
    ];
    final tasks = <Widget>[
      _header(l.ingestTasks, s.tasksSelected.length, s.tasks.length, (all) {
        s.tasksSelected.clear();
        if (all) {
          s.tasksSelected.addAll(s.tasks.map((v) => v['draft_id'] as String));
        }
      }),
      for (final d in s.tasks)
        Padding(
          key: s.anchors.putIfAbsent(d['draft_id'] as String, GlobalKey.new),
          padding: const EdgeInsets.only(bottom: 9),
          child: _card(context, d),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () {
            s.add();
            changed();
          },
          icon: const Icon(Icons.add, size: 16),
          label: Text(l.ingestAdd),
        ),
      ),
    ];
    Widget list(List<Widget> children) => SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    return LayoutBuilder(
      builder: (_, box) => details.isNotEmpty && box.maxWidth >= 820
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 2, child: list(tasks)),
                const VerticalDivider(width: 1),
                Expanded(child: list(details)),
              ],
            )
          : list([...tasks, ...details]),
    );
  }

  Widget _card(BuildContext context, IngestDraft d) {
    final l = context.l10n, c = context.oncueColors, s = selection;
    final id = d['draft_id'] as String, checked = s.tasksSelected.contains(id);
    final issue = checked ? s.issue(d, limits) : null;
    final open =
        s.expanded.contains(id) || issue == 'steps' || issue == 'deliverable';
    final due = DateTime.tryParse(d['exact_datetime'] as String? ?? '')
        ?.toLocal();
    final flexEnd = DateTime.tryParse(d['flex_window_end'] as String? ?? '')
        ?.toLocal();
    final excerpt = d['source_excerpt'] as String? ?? '';
    final who = d['assignee_id'] as String? ?? 'UNASSIGNED';
    final deps = d['depends_on_draft_ids'] as List? ?? const [];
    final missing = d['missing_slots'] as List? ?? const [];
    final rawDur = (d['duration_minutes'] as num?)?.toInt() ?? 60;
    final rawDurInvalid = rawDur < 1 || rawDur > kMaxTaskDurationMinutes;
    final duration = rawDurInvalid ? 60 : rawDur;
    final options = ({
      ...kTaskDurationPresets,
      duration,
    }.toList()..sort());
    Future<void> pick() async {
      final base = due ?? DateTime.now();
      final v = await pickLocalDateTime(
        context,
        initial: base,
        firstDate: DateTime(base.year - 5),
        lastDate: DateTime(base.year + 6),
      );
      if (v != null && context.mounted) {
        d['exact_datetime'] = v.toUtc().toIso8601String();
        d['time_mode'] = 'EXACT';
        d['flex_window_end'] = null;
        changed();
      } else {
        changed();
      }
    }

    return MouseRegion(
      onEnter: (_) {
        s.focus = id;
        changed();
      },
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: s.focus == id ? c.brand : c.hair),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Checkbox(
                    key: ValueKey('select-$id'),
                    value: checked,
                    onChanged: (v) {
                      if (v == true) {
                        s.tasksSelected.add(id);
                      } else {
                        s.tasksSelected.remove(id);
                      }
                      changed();
                    },
                  ),
                  Expanded(
                    child: TextFormField(
                      key: ValueKey('title-$id'),
                      initialValue: d['title'] as String?,
                      decoration: InputDecoration(
                        hintText: l.qcTitleLabel,
                        errorText: issue == 'title'
                            ? l.taskTitleInvalid(limits.maxTaskTitleVisualUnits)
                            : null,
                        errorMaxLines: 2,
                      ),
                      onChanged: (v) {
                        d['title'] = v.trim();
                        changed();
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: l.commonEdit,
                    onPressed: () {
                      if (open) {
                        s.expanded.remove(id);
                      } else {
                        s.expanded.add(id);
                      }
                      changed();
                    },
                    icon: Icon(
                      open ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  importChoice(
                    l.qcAssignee,
                    who,
                    {
                      'UNASSIGNED': l.commonUnassigned,
                      ...names,
                      if (!names.containsKey(who) && who != 'UNASSIGNED')
                        who: who,
                    },
                    (v) {
                      d['assignee_id'] = v;
                      changed();
                    },
                    width: 156,
                  ),
                  importChoice(
                    l.ingestTiming,
                    d['time_mode'] as String?,
                    {
                      'EXACT': l.timeModeExact,
                      'FLEXIBLE': l.timeModeFlexible,
                      'TBD': l.timeModeTbd,
                    },
                    (v) {
                      if (v == 'EXACT') {
                        pick();
                        return;
                      }
                      d['time_mode'] = v;
                      d['exact_datetime'] = null;
                      if (v != 'FLEXIBLE') {
                        d['flex_window_end'] = null;
                      }
                      changed();
                    },
                    width: 132,
                  ),
                  importChoice(
                    l.fieldDurationMinutes,
                    rawDurInvalid ? null : duration.toString(),
                    {
                      for (final n in options)
                        n.toString(): formatDurationPreset(n, l),
                    },
                    (v) {
                      d['duration_minutes'] = int.parse(v);
                      changed();
                    },
                    width: 122,
                  ),
                  if (d['time_mode'] == 'FLEXIBLE') ...[
                    OutlinedButton.icon(
                      key: ValueKey('flex-window-$id'),
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await pickLocalDateTime(
                          context,
                          initial: flexEnd ?? now.add(const Duration(days: 2)),
                          firstDate: DateTime(now.year, now.month, now.day),
                          lastDate: now.add(const Duration(days: 365)),
                        );
                        if (picked != null && context.mounted) {
                          d['flex_window_end'] = picked
                              .toUtc()
                              .toIso8601String();
                          changed();
                        }
                      },
                      icon: const Icon(Icons.event_outlined, size: 14),
                      label: Text(
                        flexEnd == null
                            ? l.fieldFlexWindowEnd
                            : l.schedFlexWindowBefore(
                                formatShortDateTime(
                                  flexEnd,
                                  locale: context.appLocale,
                                  l10n: l,
                                ),
                              ),
                      ),
                    ),
                    if (flexEnd != null)
                      IconButton(
                        key: ValueKey('flex-window-clear-$id'),
                        tooltip: l.schedFlexWindowClear,
                        onPressed: () {
                          d['flex_window_end'] = null;
                          changed();
                        },
                        icon: const Icon(Icons.close, size: 16),
                      ),
                  ],
                  if (d['time_mode'] == 'EXACT') ...[
                    OutlinedButton.icon(
                      onPressed: pick,
                      icon: const Icon(Icons.calendar_today_outlined, size: 14),
                      label: Text(
                        due == null
                            ? l.timeModeExact
                            : formatShortDateTime(
                                due,
                                locale: context.appLocale,
                              ),
                      ),
                    ),
                    if (due != null) ...[
                      OutlinedButton.icon(
                        key: ValueKey('end-time-$id'),
                        onPressed: () async {
                          final currentEnd = due.add(
                            Duration(minutes: duration),
                          );
                          final maxEnd = due.add(
                            const Duration(minutes: kMaxTaskDurationMinutes),
                          );
                          final picked = await pickLocalDateTime(
                            context,
                            initial: currentEnd,
                            firstDate: DateTime(due.year, due.month, due.day),
                            lastDate: DateTime(
                              maxEnd.year,
                              maxEnd.month,
                              maxEnd.day,
                            ),
                          );
                          if (picked == null || !context.mounted) return;
                          final diffMin = picked.difference(due).inMinutes;
                          if (diffMin < 1 ||
                              diffMin > kMaxTaskDurationMinutes) {
                            showOnCueSnackBar(context, l.schedEndTimeRangeErr);
                            return;
                          }
                          d['duration_minutes'] = diffMin;
                          changed();
                        },
                        icon: const Icon(Icons.event_available, size: 14),
                        label: Text(
                          '${l.fieldEndTime} · ${formatShortDateTime(due.add(Duration(minutes: duration)), locale: context.appLocale, l10n: l)}',
                        ),
                      ),
                      if (taskCrossesLocalMidnight(due, duration))
                        OnCueBadge(
                          label: l.schedOvernightTag(
                            formatClockHHMM(
                              due.add(Duration(minutes: duration)).hour * 60 +
                                  due.add(Duration(minutes: duration)).minute,
                            ),
                          ),
                          color: c.brand,
                          backgroundColor: c.brandSoft,
                          borderColor: c.brandBorder,
                          fontSize: 10,
                        ),
                    ],
                  ],
                  if (issue == 'duration')
                    Text(
                      l.ingestDurationInvalid,
                      style: TextStyle(fontSize: 11, color: c.danger),
                    ),
                ],
              ),
              if (deps.isNotEmpty)
                Text(
                  '${l.ingestDeps} · ${s.tasks.where((v) => deps.contains(v['draft_id'])).map((v) => v['title']).join(' · ')}',
                  style: TextStyle(
                    color: deps.every(s.tasksSelected.contains)
                        ? c.inkMuted
                        : c.warn,
                    fontSize: 12,
                  ),
                ),
              if (missing.isNotEmpty)
                Text(
                  '${l.ingestMissing} · ${missing.join(' · ')}',
                  style: TextStyle(color: c.warn, fontSize: 12),
                ),
              if (excerpt.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    excerpt,
                    maxLines: open ? null : 1,
                    overflow: open ? null : TextOverflow.ellipsis,
                    style: OnCueTextStyles.bodyMuted(c),
                  ),
                ),
              if (open) ...[
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: (d['checklist'] as List? ?? const []).join(
                    '\n',
                  ),
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l.qcStepsLabel,
                    errorText: issue == 'steps' ? l.qcStepsTooLong : null,
                  ),
                  onChanged: (v) {
                    d['checklist'] = v
                        .split('\n')
                        .map((v) => v.trim())
                        .where((v) => v.isNotEmpty)
                        .toList();
                    changed();
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: d['deliverable'] as String?,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l.qcDeliverableLabel,
                    errorText: issue == 'deliverable'
                        ? l.qcDeliverableTooLong
                        : null,
                  ),
                  onChanged: (v) {
                    d['deliverable'] = v.trim().isEmpty ? null : v.trim();
                    changed();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
