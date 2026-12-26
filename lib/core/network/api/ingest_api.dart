part of '../oncue_api_client.dart';

/// Only the server can transition a run or commit drafts.
class IngestRun {
  IngestRun.fromResponse(Map<String, dynamic> response)
    : this._(response['run'] as Map<String, dynamic>);

  IngestRun._(Map<String, dynamic> run)
    : id = run['run_id'] as String,
      status = run['status'] as String,
      scopeId = run['scope_id'] as String?,
      stage = run['stage'] as String? ?? '',
      error = run['error_detail'] as String?,
      review = run['interrupt_payload'] as Map<String, dynamic>? ?? const {},
      result = run['result'] as Map<String, dynamic>? ?? const {};

  final String id, status, stage;
  final String? scopeId, error;
  final Map<String, dynamic> review, result;
  bool get waiting =>
      status == 'WAITING_HUMAN' &&
      const {
        'staging_inbox',
        'review_mode',
        'planner_dag',
      }.contains(review['kind']);
  List<Map<String, dynamic>> items(String key) =>
      (review[key] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
  int count(String key) => (result[key] as List?)?.length ?? 0;
}

mixin _IngestApiMixin on _OnCueApiBase {
  Future<String> parseDocument(String filename, Uint8List bytes) async {
    final response = await _http.postMultipart(
      '/api/v1/parsers/upload',
      formData: FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: filename),
      }),
    );
    return response['raw_text'] as String;
  }

  Future<IngestRun> startIngest({
    required String scopeId,
    required String text,
    required String mode,
    required String speakerId,
    required String perspective,
    String? addresseeId,
    CancelToken? cancelToken,
  }) async => IngestRun.fromResponse(
    await _http.postJson(
      '/api/v1/scopes/${encodeScopeIdPath(scopeId)}/ingest',
      data: {
        'raw_text': text,
        'mode': mode,
        'perspective_meta': {
          'speaker_id': speakerId,
          'input_mode': perspective,
          'addressee_id': perspective == 'pasted_dm_from_me'
              ? addresseeId
              : null,
        },
      },
      receiveTimeout: const Duration(minutes: 5),
      cancelToken: cancelToken,
    ),
  );

  String _run(String id) => '/api/v1/runs/${Uri.encodeComponent(id)}';
  Future<IngestRun> getRun(String id) async =>
      IngestRun.fromResponse(await _http.getJson(_run(id)));
  Future<IngestRun> approveRun(
    String id, {
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> facts,
  }) async => IngestRun.fromResponse(
    await _http.postJson(
      '${_run(id)}/resume',
      data: {
        'resume': {'approved_tasks': tasks, 'approved_facts': facts},
      },
      receiveTimeout: const Duration(minutes: 2),
    ),
  );
  Future<IngestRun> cancelRun(String id) async =>
      IngestRun.fromResponse(await _http.deleteJson(_run(id)));
}
