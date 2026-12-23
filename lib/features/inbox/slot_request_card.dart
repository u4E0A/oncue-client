import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../workspace/workspace_providers.dart';

class SlotRequestCard extends StatelessWidget {
  const SlotRequestCard({
    super.key,
    required this.task,
    required this.isReadOnly,
  });
  final TaskCard task;
  final bool isReadOnly;
  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final t = task;
    final requested = t.missingSlots.where((s) => s.requested).toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/tasks/${t.taskId}'),
                  child: Text(context.l10n.inboxSlotOpenDetail),
                ),
              ],
            ),

            for (final slot in requested)
              _SlotField(
                key: ValueKey(slot.slotId),
                task: t,
                slot: slot,
                isReadOnly: isReadOnly,
              ),
          ],
        ),
      ),
    );
  }
}

class _SlotField extends ConsumerStatefulWidget {
  const _SlotField({
    required super.key,
    required this.task,
    required this.isReadOnly,
    required this.slot,
  });
  final TaskCard task;
  final bool isReadOnly;
  final MissingSlot slot;

  @override
  ConsumerState<_SlotField> createState() => _SlotFieldState();
}

class _SlotFieldState extends ConsumerState<_SlotField>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  String _draft = '';

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = widget.task;
    final slot = widget.slot;
    final isReadOnly = widget.isReadOnly;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) => _draft = value,
              enabled: !isReadOnly,
              decoration: InputDecoration(
                labelText: slot.label,
                hintText: context.l10n.inboxSlotHint(slot.label),
              ),
            ),
          ),
          if (!isReadOnly) ...[
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () async {
                final val = _draft.trim();
                if (val.isEmpty) return;
                await performTaskActionWithFeedback(
                  context: context,
                  ref: ref,
                  task: t,
                  action: TaskAction.fillSlot,
                  payload: {
                    'slot_id': slot.slotId,
                    'value': val,
                    'save_as_fact': !t.scopeId.startsWith('personal/'),
                  },
                );
              },
              child: Text(context.l10n.commonSubmit),
            ),
          ],
        ],
      ),
    );
  }
}
