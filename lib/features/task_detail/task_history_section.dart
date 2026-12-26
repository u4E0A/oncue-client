import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../l10n/generated/app_localizations.dart';
import 'task_detail_providers.dart';

String _auditActionLabel(String action, AppLocalizations l10n) {
  return switch (action) {
    'create' => l10n.auditCreate,
    'patch' => l10n.auditPatch,
    'accept' => l10n.auditAccept,
    'decline' => l10n.auditDecline,
    'request_reschedule' => l10n.auditRequestReschedule,
    'complete' => l10n.auditComplete,
    'undo_complete' => l10n.auditUndoComplete,
    'handoff' => l10n.auditHandoff,
    'complete_and_relay' => l10n.auditCompleteAndRelay,
    'toggle_rigidity' => l10n.auditToggleRigidity,
    'cancel' => l10n.auditCancel,
    'ack_cancel' => l10n.auditAckCancel,
    'unassign_member_removed' => l10n.auditUnassignRemoved,
    'fill_slot' => l10n.auditFillSlot,
    'request_slot_fill' => l10n.auditRequestSlotFill,
    'negotiation_submitted' => l10n.auditNegSubmitted,
    'negotiation_accept' => l10n.auditNegAccept,
    'negotiation_counter' => l10n.auditNegCounter,
    'negotiation_reject' => l10n.auditNegReject,
    'negotiation_reassign' => l10n.auditNegReassign,
    'negotiation_release_unassigned' => l10n.auditNegRelease,
    'negotiation_cancel_task' => l10n.auditNegCancel,
    'attachment_added' => l10n.auditAttAdded,
    'attachment_removed' => l10n.auditAttRemoved,
    _ => action,
  };
}

class TaskHistorySection extends ConsumerWidget {
  const TaskHistorySection({
    super.key,
    required this.revision,
    required this.sourceText,
  });

  final TaskRevision revision;
  final String? sourceText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    final history = ref.watch(taskHistoryProvider(revision));
    final audits = history.asData?.value ?? const <TaskAuditItem>[];
    return Card(
      child: ExpansionTile(
        title: Text(
          l10n.taskHistoryTitle,
          style: TextStyle(
            fontSize: 13,
            fontWeight: OnCueTextStyles.headingWeight,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              sourceText ?? l10n.taskHistoryManual,
              style: TextStyle(fontSize: 12, color: c.inkSec),
            ),
          ),
          const SizedBox(height: 10),
          ...audits
              .take(10)
              .map(
                (a) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          _auditActionLabel(a.action, l10n),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: c.inkMuted),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatShortDateTime(a.createdAt, locale: locale),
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
    );
  }
}
