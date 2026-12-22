import 'dart:math';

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
}) {
  if (task.dueAt == null ||
      task.timeMode != TimeMode.exact ||
      task.state == TaskState.done ||
      task.state == TaskState.cancelledNotice) {
    return null;
  }
  final startMs = task.dueAt!.millisecondsSinceEpoch;
  final endMs = startMs + max(15, task.durationMinutes) * 60000;
  final nowMs = now.millisecondsSinceEpoch;
  if (nowMs >= endMs) {
    return const TaskTimingStatus(kind: TaskTimingKind.overdue, label: '已逾期');
  }
  if (nowMs >= startMs) {
    return const TaskTimingStatus(
      kind: TaskTimingKind.inProgress,
      label: '进行中',
    );
  }
  if (dueSoonMinutes > 0 && startMs - nowMs <= dueSoonMinutes * 60000) {
    return const TaskTimingStatus(kind: TaskTimingKind.dueSoon, label: '即将开始');
  }
  return null;
}

extension ScopeDisplayX on Scope {
  bool get isPersonal => scopeId.startsWith('personal/');

  String get displayLabel => isPersonal ? '个人空间' : name;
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
