import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../utils/task_rules.dart';
import 'oncue_theme.dart';

class TaskStateMeta {
  const TaskStateMeta({
    required this.label,
    required this.color,
    required this.badgeBackground,
  });

  final String label;
  final Color color;
  final Color badgeBackground;

  static TaskStateMeta of(TaskState state, OnCueColors c) {
    switch (state) {
      case TaskState.pendingConfirm:
        return TaskStateMeta(
          label: '待确认',
          color: c.confirm,
          badgeBackground: c.confirmSoft,
        );
      case TaskState.waiting:
        return TaskStateMeta(
          label: '等待前置',
          color: c.inkMuted,
          badgeBackground: c.surfaceSubtle,
        );
      case TaskState.ready:
        return TaskStateMeta(
          label: '可执行',
          color: c.ready,
          badgeBackground: c.readySoft,
        );
      case TaskState.conflict:
        return TaskStateMeta(
          label: '排期冲突',
          color: c.warn,
          badgeBackground: c.warnSoft,
        );
      case TaskState.done:
        return TaskStateMeta(
          label: '已完成',
          color: c.inkFaint,
          badgeBackground: c.surfaceSubtle,
        );
      case TaskState.cancelledNotice:
        return TaskStateMeta(
          label: '已取消',
          color: c.danger,
          badgeBackground: c.dangerSoft,
        );
    }
  }
}

class TaskTimingVisual {
  const TaskTimingVisual({
    required this.color,
    required this.background,
    required this.border,
  });

  final Color color;
  final Color background;
  final Color border;

  static TaskTimingVisual of(TaskTimingKind kind, OnCueColors c) {
    switch (kind) {
      case TaskTimingKind.inProgress:
        return TaskTimingVisual(
          color: c.brand,
          background: c.brandSoft,
          border: c.brandBorder,
        );
      case TaskTimingKind.overdue:
        return TaskTimingVisual(
          color: c.danger,
          background: c.dangerSoft,
          border: c.dangerBorder,
        );
      case TaskTimingKind.dueSoon:
        return TaskTimingVisual(
          color: c.warn,
          background: c.warnSoft,
          border: c.warnBorder,
        );
    }
  }
}
