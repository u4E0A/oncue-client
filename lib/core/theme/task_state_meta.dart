import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../l10n/app_locale.dart';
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

  static TaskStateMeta of(
    TaskState state,
    OnCueColors c, {
    AppLocalizations? l10n,
  }) {
    final tr = l10n ?? lookupAppL10n(const Locale('en'));
    switch (state) {
      case TaskState.pendingConfirm:
        return TaskStateMeta(
          label: tr.statePending,
          color: c.confirm,
          badgeBackground: c.confirmSoft,
        );
      case TaskState.waiting:
        return TaskStateMeta(
          label: tr.stateWaiting,
          color: c.inkMuted,
          badgeBackground: c.surfaceSubtle,
        );
      case TaskState.ready:
        return TaskStateMeta(
          label: tr.stateReady,
          color: c.ready,
          badgeBackground: c.readySoft,
        );
      case TaskState.conflict:
        return TaskStateMeta(
          label: tr.stateConflict,
          color: c.warn,
          badgeBackground: c.warnSoft,
        );
      case TaskState.done:
        return TaskStateMeta(
          label: tr.stateDone,
          color: c.inkFaint,
          badgeBackground: c.surfaceSubtle,
        );
      case TaskState.cancelledNotice:
        return TaskStateMeta(
          label: tr.stateCancelled,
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
