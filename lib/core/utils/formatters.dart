import 'dart:ui';

import '../../l10n/generated/app_localizations.dart';
import '../l10n/app_locale.dart';
import '../models/models.dart';
import 'date_utils.dart';

String formatBytes(int bytes, {bool trimExactMb = false}) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  final mb = bytes / (1024 * 1024);
  final decimals = trimExactMb && bytes % (1024 * 1024) == 0 ? 0 : 1;
  return '${mb.toStringAsFixed(decimals)} MB';
}

String formatDiffFieldLabel(
  String fieldName, {
  AppLocalizations? l10n,
  Locale locale = const Locale('en'),
}) {
  final tr = l10n ?? lookupAppL10n(locale);
  return switch (fieldName) {
    'title' => tr.fieldTitle,
    'due_at' => tr.fieldDueAt,
    'flex_window_end' => tr.fieldFlexWindowEnd,
    'duration_minutes' => tr.fieldDurationMinutes,
    'deliverable' => tr.fieldDeliverable,
    'checklist' => tr.fieldChecklist,
    'assignee_id' => tr.fieldAssigneeId,
    'time_mode' => tr.fieldTimeMode,
    'rigidity' => tr.fieldRigidity,
    'depends_on' => tr.fieldDependsOn,
    'fact_refs' => tr.fieldFactRefs,
    _ => fieldName,
  };
}

String formatDiffValue(
  String fieldName,
  Object? value, {
  Map<String, ScopeMember>? membersMap,
  Map<String, TaskCard>? tasksMap,
  AppLocalizations? l10n,
  Locale locale = const Locale('en'),
}) {
  final tr = l10n ?? lookupAppL10n(locale);
  if (value == null) return tr.commonNone;
  if (value is String && value.isEmpty) return tr.commonNone;

  if (fieldName == 'time_mode') {
    final key = value.toString();
    return switch (key) {
      'EXACT' => tr.timeModeExact,
      'FLEXIBLE' => tr.dateFlexible,
      'TBD' => tr.dateTbd,
      _ => key,
    };
  }
  if (fieldName == 'rigidity') {
    final key = value.toString();
    return switch (key) {
      'HARD_LOCK' => tr.rigidityLocked,
      'NEGOTIABLE' => tr.rigidityNegotiable,
      _ => key,
    };
  }
  if (fieldName == 'due_at' || fieldName == 'flex_window_end') {
    final parsed = value is DateTime
        ? value
        : DateTime.tryParse(value.toString());
    if (parsed != null) {
      return formatShortDateTime(parsed, locale: locale, l10n: tr);
    }
    return value.toString();
  }
  if (fieldName == 'duration_minutes') {
    final mins = value is num ? value.toInt() : int.tryParse(value.toString());
    if (mins != null) return tr.commonDurationMinutes(mins);
    return value.toString();
  }
  if (fieldName == 'assignee_id') {
    final id = value.toString();
    if (id == 'UNASSIGNED') return tr.commonUnassigned;
    return membersMap?[id]?.displayName ?? tr.commonCollaborator;
  }
  if (fieldName == 'depends_on' && value is List) {
    if (value.isEmpty) return tr.commonNone;
    return value
        .map((id) => tasksMap?[id.toString()]?.title ?? tr.fieldDependsOn)
        .join(tr.commonListSeparator);
  }
  if (value is List) {
    final cleaned = value
        .map((v) => v?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    return cleaned.isNotEmpty
        ? cleaned.join(tr.commonListSeparator)
        : tr.commonNone;
  }
  return value.toString();
}

extension NullableStringX on String? {
  String? get trimmedOrNull {
    final value = this?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }
}
