import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../config/scope_path.dart';
import '../models/models.dart';
import 'oncue_http_client.dart';

part 'api/auth_api.dart';
part 'api/billing_api.dart';
part 'api/ingest_api.dart';
part 'api/notifications_api.dart';
part 'api/organizations_api.dart';
part 'api/settings_api.dart';
part 'api/scopes_api.dart';
part 'api/suggestions_api.dart';
part 'api/tasks_api.dart';

abstract class _OnCueApiBase {
  const _OnCueApiBase(this._http);

  final OnCueHttpClient _http;

  String get baseUrl => _http.baseUrl;

  List<T> _decodeItems<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson, {
    String key = 'items',
  }) {
    final items = json[key] as List<dynamic>? ?? const [];
    return items.whereType<Map<String, dynamic>>().map(fromJson).toList();
  }
}

/// Typed REST client covering OnCue OpenAPI v1 endpoints (`oncue-core >= 0.1.0`).
class OnCueApiClient extends _OnCueApiBase
    with
        _AuthApiMixin,
        _IngestApiMixin,
        _ScopesApiMixin,
        _TasksApiMixin,
        _SuggestionsApiMixin,
        _NotificationsApiMixin,
        _OrganizationsApiMixin,
        _SettingsApiMixin,
        _BillingApiMixin {
  const OnCueApiClient(super._http);
}
