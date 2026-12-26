part of '../oncue_api_client.dart';

typedef AssignmentSuggestion = ({
  String title,
  String description,
  String? assigneeId,
  String? assigneeName,
  List<String> checklist,
  String deliverable,
  int duration,
  DateTime? dueAt,
  TimeMode mode,
});

typedef ScopeSuggestions = ({
  List<({DateTime start, DateTime end})> slots,
  List<({String id, String name, int count})> loads,
  List<AssignmentSuggestion> tasks,
});

AssignmentSuggestion _assignment(Map<String, dynamic> json) => (
  title: json['title'] as String,
  description: json['description'] as String? ?? '',
  assigneeId: json['assignee_id'] as String?,
  assigneeName: json['assignee_name'] as String?,
  checklist: List<String>.from(json['checklist'] as List? ?? const []),
  deliverable: json['deliverable'] as String? ?? '',
  duration: json['duration_minutes'] as int,
  dueAt: DateTime.tryParse(json['due_at'] as String? ?? '')?.toLocal(),
  mode: TimeMode.values.byName((json['time_mode'] as String).toLowerCase()),
);

mixin _SuggestionsApiMixin on _OnCueApiBase {
  Future<ScopeSuggestions> scopeSuggestions(
    String scopeId,
    String assigneeId,
  ) async {
    final data = await _http.getJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/suggestions',
      queryParameters: {'assignee_id': assigneeId},
    );
    return (
      slots: _decodeItems(
        data,
        (s) => (
          start: DateTime.parse(s['start_at'] as String).toLocal(),
          end: DateTime.parse(s['end_at'] as String).toLocal(),
        ),
        key: 'assignee_free_slots',
      ),
      loads: _decodeItems(
        data,
        (m) => (
          id: m['user_id'] as String,
          name: m['display_name'] as String,
          count: m['active_count'] as int,
        ),
        key: 'member_loads',
      ),
      tasks: _decodeItems(data, _assignment, key: 'task_suggestions'),
    );
  }

  Future<List<AssignmentSuggestion>> suggestAssignments(
    String scopeId,
    String assigneeId,
    String hint,
  ) async {
    final data = await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/suggestions/ai',
      data: {'assignee_id': assigneeId, if (hint.isNotEmpty) 'hint': hint},
    );
    return _decodeItems(data, _assignment);
  }

  Future<List<NegotiationSuggestionItem>> suggestNegotiations(
    String taskId,
  ) async {
    final data = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations/suggestions/ai',
    );
    return _decodeItems(data, NegotiationSuggestionItem.fromJson);
  }

  Future<NegotiationSuggestionItem> parseNegotiation(
    String taskId,
    String message,
  ) async {
    final data = await _http.postJson(
      '/api/v1/tasks/${Uri.encodeComponent(taskId)}/negotiations/parse',
      data: {'message': message},
    );
    // Parsed drafts and presets share all editable fields.
    return NegotiationSuggestionItem.fromJson({
      ...data,
      'source': data['parse_source'],
      'suggestion_id': '',
      'label': '',
    });
  }
}
