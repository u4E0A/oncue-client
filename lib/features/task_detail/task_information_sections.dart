import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

class MissingSlotsSection extends ConsumerWidget {
  const MissingSlotsSection({
    super.key,
    required this.task,
    required this.isReadOnly,
  });
  final TaskCard task;
  final bool isReadOnly;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final isPersonal = task.scopeId.startsWith('personal/');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.taskMissingSlotsTitle,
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
                  slot.requested
                      ? l10n.taskSlotRequested
                      : l10n.taskSlotMissing,
                ),
                trailing: isReadOnly
                    ? null
                    : Wrap(
                        spacing: 6,
                        children: [
                          if (!isPersonal)
                            TextButton(
                              onPressed: () => performTaskActionWithFeedback(
                                context: context,
                                ref: ref,
                                task: task,
                                action: TaskAction.requestSlotFill,
                                payload: {'slot_id': slot.slotId},
                              ),
                              child: Text(l10n.taskSlotRequestBtn),
                            ),
                          FilledButton(
                            onPressed: () async {
                              final result =
                                  await showDialog<
                                    ({String value, bool saveAsFact})
                                  >(
                                    context: context,
                                    builder: (_) => _FillSlotDialog(
                                      slotLabel: slot.label,
                                      showSaveAsFact: !isPersonal,
                                    ),
                                  );
                              if (result != null &&
                                  result.value.isNotEmpty &&
                                  context.mounted) {
                                await performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: task,
                                  action: TaskAction.fillSlot,
                                  payload: {
                                    'slot_id': slot.slotId,
                                    'value': result.value,
                                    'save_as_fact': result.saveAsFact,
                                  },
                                );
                              }
                            },
                            child: Text(l10n.taskSlotFillBtn),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LinkedFactsSection extends ConsumerWidget {
  const LinkedFactsSection({
    super.key,
    required this.task,
    required this.isReadOnly,
  });
  final TaskCard task;
  final bool isReadOnly;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.taskLinkedFactsTitle,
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
                  color: f.semanticChangePending ? c.warnSoft : c.surfaceSubtle,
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
                        if (f.semanticChangePending && !isReadOnly)
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.warn,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                            ),
                            onPressed: () async {
                              final api = ref.read(apiClientProvider);
                              if (api == null) return;
                              try {
                                await api.ackFactSemantic(
                                  task.taskId,
                                  f.factId,
                                );
                                if (!context.mounted) return;
                                invalidateWorkspaceData(ref);
                                ref.invalidate(taskDetailProvider(task.taskId));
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
                            child: Text(
                              l10n.taskFactAckBtn,
                              style: const TextStyle(fontSize: 11),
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
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _FillSlotDialog extends StatefulWidget {
  const _FillSlotDialog({
    required this.slotLabel,
    required this.showSaveAsFact,
  });

  final String slotLabel;
  final bool showSaveAsFact;

  @override
  State<_FillSlotDialog> createState() => _FillSlotDialogState();
}

class _FillSlotDialogState extends State<_FillSlotDialog> {
  final _ctrl = TextEditingController();
  bool _saveAsFact = true;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final val = _ctrl.text.trim();
    if (val.isEmpty) return;
    Navigator.of(context)
        .pop((value: val, saveAsFact: widget.showSaveAsFact && _saveAsFact));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.taskSlotFillTitle(widget.slotLabel)),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _ctrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.taskSlotFillHint(widget.slotLabel),
                ),
                onSubmitted: (_) => _submit(),
              ),
              if (widget.showSaveAsFact) ...[
                const SizedBox(height: 6),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _saveAsFact,
                  onChanged: (v) => setState(() => _saveAsFact = v ?? true),
                  title: Text(
                    l10n.taskSlotSaveAsFact,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.taskSlotFillBtn)),
      ],
    );
  }
}
