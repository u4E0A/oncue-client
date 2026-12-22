import '../models/models.dart';
import 'date_utils.dart';

const Map<String, String> kTaskFieldLabels = {
  'title': '任务名称',
  'due_at': '交付时间',
  'duration_minutes': '预计耗时',
  'deliverable': '交付物',
  'checklist': '执行步骤',
  'assignee_id': '负责人',
  'time_mode': '时间模式',
  'rigidity': '日程锁定',
  'depends_on': '前置任务',
  'fact_refs': '关联项目资料',
};

const Map<String, String> _kTimeModeLabels = {
  'EXACT': '指定时间',
  'FLEXIBLE': '本周弹性',
  'TBD': '待定',
};

const Map<String, String> _kRigidityLabels = {
  'HARD_LOCK': '已锁定',
  'NEGOTIABLE': '可协商',
};

String formatBytes(int bytes, {bool trimExactMb = false}) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  final mb = bytes / (1024 * 1024);
  final decimals = trimExactMb && bytes % (1024 * 1024) == 0 ? 0 : 1;
  return '${mb.toStringAsFixed(decimals)} MB';
}

String formatDiffFieldLabel(String fieldName) =>
    kTaskFieldLabels[fieldName] ?? fieldName;

String formatDiffValue(
  String fieldName,
  Object? value, {
  Map<String, ScopeMember>? membersMap,
  Map<String, TaskCard>? tasksMap,
}) {
  if (value == null) return '无';
  if (value is String && value.isEmpty) return '无';

  if (fieldName == 'time_mode') {
    final key = value.toString();
    return _kTimeModeLabels[key] ?? key;
  }
  if (fieldName == 'rigidity') {
    final key = value.toString();
    return _kRigidityLabels[key] ?? key;
  }
  if (fieldName == 'due_at') {
    final parsed = value is DateTime
        ? value
        : DateTime.tryParse(value.toString());
    if (parsed != null) return formatShortDateTime(parsed);
    return value.toString();
  }
  if (fieldName == 'duration_minutes') {
    final mins = value is num ? value.toInt().toString() : value.toString();
    return '$mins 分钟';
  }
  if (fieldName == 'assignee_id') {
    final id = value.toString();
    if (id == 'UNASSIGNED') return '待指派';
    return membersMap?[id]?.displayName ?? '协作者';
  }
  if (fieldName == 'depends_on' && value is List) {
    if (value.isEmpty) return '无';
    return value
        .map((id) => tasksMap?[id.toString()]?.title ?? '前置任务')
        .join('、');
  }
  if (value is List) {
    final cleaned = value
        .map((v) => v?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    return cleaned.isNotEmpty ? cleaned.join('、') : '无';
  }
  return value.toString();
}

extension NullableStringX on String? {
  String? get trimmedOrNull {
    final value = this?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }
}
