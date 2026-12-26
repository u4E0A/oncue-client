part of '../oncue_api_client.dart';

// Settings responses stay in memory. Decode only the fields shown in the UI.
typedef ModelConnection = ({
  bool configured,
  String source,
  bool allowPersonal,
  bool hasKey,
  String url,
  String model,
  String planning,
  String negotiation,
  AIQuotaInfo? quota,
});
typedef DeveloperToken = ({
  String id,
  String name,
  String type,
  String prefix,
  List<String> permissions,
  List<String> scopes,
  DateTime? expires,
  DateTime? used,
  bool revoked,
});
typedef WebhookSubscription = ({
  String id,
  String url,
  List<String> events,
  bool active,
});
typedef DeliveryLog = ({
  String id,
  String event,
  String status,
  int attempts,
  int? code,
  DateTime? updated,
});

mixin _SettingsApiMixin on _OnCueApiBase {
  static const _config = '/api/v1/me/llm-config';
  static const _tokens = '/api/v1/tokens';
  static const _hooks = '/api/v1/webhooks';
  Future<ModelConnection> modelConnection() async {
    final data = await _http.getJson(_config);
    return (
      configured: data['configured'] == true,
      source: data['source'] as String? ?? 'none',
      allowPersonal: data['allow_user_byok'] == true,
      hasKey: data['has_api_key'] == true,
      url: data['base_url'] as String? ?? '',
      model: data['model'] as String? ?? '',
      planning: data['planning_model'] as String? ?? '',
      negotiation: data['negotiation_model'] as String? ?? '',
      quota: data['ai_quota'] == null
          ? null
          : AIQuotaInfo.fromJson(data['ai_quota'] as Map<String, dynamic>),
    );
  }

  Future<void> saveModelConnection({
    required String url,
    required String key,
    required String model,
    required String planning,
    required String negotiation,
  }) async {
    await _http.putJson(
      _config,
      data: {
        'base_url': url,
        'api_key': key,
        'model': model,
        if (planning.isNotEmpty) 'planning_model': planning,
        if (negotiation.isNotEmpty) 'negotiation_model': negotiation,
      },
    );
  }

  Future<void> resetModelConnection() async {
    await _http.deleteJson(_config);
  }

  Future<({bool ok, String model, int latency})> testModel({
    required String url,
    required String key,
    required String model,
  }) async {
    final data = await _http.postJson(
      '$_config/test',
      data: {'base_url': url, 'api_key': key, 'model': model},
    );
    return (
      ok: data['ok'] == true,
      model: data['model'] as String? ?? model,
      latency: data['latency_ms'] as int? ?? 0,
    );
  }

  Future<List<String>> listModels({
    required String url,
    required String key,
  }) async {
    final data = await _http.postJson(
      '$_config/models',
      data: {'base_url': url, 'api_key': key},
    );
    return _strings(data['models']);
  }

  List<String> _strings(Object? raw) =>
      raw is List ? raw.whereType<String>().toList() : const [];
  DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
  Future<List<DeveloperToken>> developerTokens() async => _decodeItems(
    await _http.getJson(_tokens),
    (j) => (
      id: j['token_id'] as String,
      name: j['name'] as String,
      type: j['token_type'] as String,
      prefix: j['token_prefix'] as String,
      permissions: _strings(j['permissions']),
      scopes: _strings(j['allowed_scope_ids']),
      expires: _date(j['expires_at']),
      used: _date(j['last_used_at']),
      revoked: j['revoked_at'] != null,
    ),
  );
  Future<String> issueToken({
    required String name,
    required bool bot,
    required List<String> scopes,
    required List<String> permissions,
    int? days,
  }) async {
    if (bot &&
        (scopes.isEmpty || scopes.any((id) => id.startsWith('personal/')))) {
      throw ArgumentError('A bot requires team workspaces');
    }
    final result = await _http.postJson(
      _tokens,
      data: {
        'name': name,
        'token_type': bot ? 'bot' : 'pat',
        'permissions': permissions,
        if (scopes.isNotEmpty) 'allowed_scope_ids': scopes,
        'expires_days': days,
      },
    );
    return result['token'] as String;
  }

  Future<void> revokeDeveloperToken(String id) async {
    await _http.deleteJson('$_tokens/${Uri.encodeComponent(id)}');
  }

  Future<List<WebhookSubscription>> webhookSubscriptions() async =>
      _decodeItems(
        await _http.getJson(_hooks),
        (j) => (
          id: j['webhook_id'] as String,
          url: j['url'] as String,
          events: _strings(j['events']),
          active: j['active'] == true,
        ),
      );
  Future<String> addWebhook(String url) async {
    final data = await _http.postJson(
      _hooks,
      data: {
        'url': url,
        'events': ['*'],
      },
    );
    return data['secret'] as String;
  }

  Future<void> removeWebhook(String id) async {
    await _http.deleteJson('$_hooks/${Uri.encodeComponent(id)}');
  }

  String _deliveries(String id) =>
      '$_hooks/${Uri.encodeComponent(id)}/deliveries';
  Future<List<DeliveryLog>> webhookDeliveries(String id) async => _decodeItems(
    await _http.getJson(_deliveries(id)),
    (j) => (
      id: j['delivery_id'] as String,
      event: j['event_uid'] as String? ?? '',
      status: j['status'] as String,
      attempts: j['attempt_count'] as int? ?? 0,
      code: j['last_status_code'] as int?,
      updated: _date(j['updated_at']),
    ),
  );
  Future<void> replayDelivery(String id, String delivery) async {
    await _http.postJson(
      '${_deliveries(id)}/${Uri.encodeComponent(delivery)}/replay',
    );
  }
}
