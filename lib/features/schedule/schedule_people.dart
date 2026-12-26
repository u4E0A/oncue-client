import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/task_rules.dart';
import '../../l10n/generated/app_localizations.dart';

/// Use only the directory of the workspace that owns this task.
String? schedulePeopleLabel(
  TaskCard task,
  Map<String, ScopeMember> members,
  AppLocalizations l10n, {
  required String currentUserId,
  required bool showAssignee,
}) {
  if (!OnCueTextStyles.isDesktop) {
    return showAssignee ? taskOwnerLabel(task, members, l10n) : null;
  }
  String name(String id) {
    if (id == 'UNASSIGNED') return l10n.commonUnassigned;
    return members[id]?.displayName ??
        (id == currentUserId ? l10n.commonMe : l10n.commonUnknown);
  }

  final shadow = members[task.assigneeId]?.status == MemberStatus.shadow;
  final labels = [
    if (showAssignee || task.assigneeId != currentUserId) name(task.assigneeId),
    if (shadow) l10n.schedUnclaimed,
    if (task.pendingHandoffTo case final id?)
      l10n.schedHandoffPending(name(id))
    else if (task.state == TaskState.pendingConfirm &&
        !canAcceptTask(task, currentUserId, members))
      l10n.schedAwaitingPeer,
  ];
  return labels.isEmpty ? null : labels.join(' · ');
}
