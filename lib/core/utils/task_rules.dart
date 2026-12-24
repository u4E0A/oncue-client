import 'dart:math';
import 'dart:ui';

import '../../l10n/generated/app_localizations.dart';
import '../l10n/app_locale.dart';
import '../models/models.dart';

bool canAcceptTask(
  TaskCard task,
  String currentUserId,
  Map<String, ScopeMember> membersMap,
) {
  if (task.state != TaskState.pendingConfirm) return false;
  if (task.pendingHandoffTo != null) {
    return task.pendingHandoffTo == currentUserId;
  }
  return task.assigneeId == currentUserId ||
      task.assigneeId == 'UNASSIGNED' ||
      task.scopeId.startsWith('personal/') ||
      membersMap[task.assigneeId]?.status == MemberStatus.shadow;
}

String taskOwnerLabel(
  TaskCard task,
  Map<String, ScopeMember> members,
  AppLocalizations l10n,
) => task.assigneeId == 'UNASSIGNED'
    ? l10n.commonUnassigned
    : members[task.assigneeId]?.displayName ?? task.assigneeId;

enum TaskTimingKind { inProgress, overdue, dueSoon }

class TaskTimingStatus {
  const TaskTimingStatus({required this.kind, required this.label});

  final TaskTimingKind kind;
  final String label;
}

TaskTimingStatus? getTaskTimingStatus(
  TaskCard task,
  DateTime now, {
  int dueSoonMinutes = 120,
  AppLocalizations? l10n,
  Locale locale = const Locale('en'),
}) {
  if (task.dueAt == null ||
      task.timeMode != TimeMode.exact ||
      task.state == TaskState.done ||
      task.state == TaskState.cancelledNotice) {
    return null;
  }
  final tr = l10n ?? lookupAppL10n(locale);
  final startMs = task.dueAt!.millisecondsSinceEpoch;
  final endMs = startMs + max(15, task.durationMinutes) * 60000;
  final nowMs = now.millisecondsSinceEpoch;
  if (nowMs >= endMs) {
    return TaskTimingStatus(
      kind: TaskTimingKind.overdue,
      label: tr.timingOverdue,
    );
  }
  if (nowMs >= startMs) {
    return TaskTimingStatus(
      kind: TaskTimingKind.inProgress,
      label: tr.timingInProgress,
    );
  }
  if (dueSoonMinutes > 0 && startMs - nowMs <= dueSoonMinutes * 60000) {
    return TaskTimingStatus(
      kind: TaskTimingKind.dueSoon,
      label: tr.timingDueSoon,
    );
  }
  return null;
}

extension ScopeDisplayX on Scope {
  bool get isPersonal => scopeId.startsWith('personal/');

  String localizedLabel(AppLocalizations l10n) =>
      isPersonal ? l10n.commonPersonalSpace : name;

  String get displayLabel =>
      isPersonal ? lookupAppL10n(const Locale('en')).commonPersonalSpace : name;
}

extension MyInboxCountsX on MyInboxResponse {
  int get actionableCount =>
      cancelledNotices.length +
      conflicts.length +
      pendingConfirm.length +
      slotRequests.length +
      myRebalances.where((r) => r.status == 'PENDING_USER').length +
      teamAApprovals.length +
      taskNegotiations.length;

  int get totalCount =>
      cancelledNotices.length +
      conflicts.length +
      pendingConfirm.length +
      slotRequests.length +
      myRebalances.length +
      teamAApprovals.length +
      taskNegotiations.length;
}

extension TaskAttachmentX on TaskAttachmentItem {
  bool get isImage => contentType.toLowerCase().startsWith('image/');
}
