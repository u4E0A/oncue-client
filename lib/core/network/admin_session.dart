import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'api_problem.dart';
import 'oncue_http_client.dart';

typedef AdminData = Map<String, dynamic>;

/// Owned by a single console route. Credentials never enter the regular
/// request headers, persistent stores, URLs, or the app's authentication state.
class AdminSession {
  AdminSession(this._http, {required this.userId, required this.onExpired});
  final OnCueHttpClient _http;
  final String userId;
  final void Function() onExpired;
  String? _token;
  Timer? _expiry;
  bool _closed = false;
  bool get unlocked => !_closed && _token != null;

  void _expire() {
    if (!unlocked) return;
    _token = null;
    _expiry?.cancel();
    onExpired();
  }

  Future<void> unlock(String password) async {
    final response = await _send(
      '/auth/step-up',
      method: 'POST',
      data: {'password': password},
    );
    final token = response['admin_token'] as String?;
    final expires = DateTime.tryParse(response['expires_at']?.toString() ?? '');
    if (_closed ||
        token == null ||
        token.isEmpty ||
        expires == null ||
        !expires.isAfter(DateTime.now()) ||
        (response['admin'] as Map?)?['user_id'] != userId) {
      if (token != null && token.isNotEmpty) await _revoke(token);
      throw const FormatException('Invalid admin session');
    }
    _token = token;
    _expiry?.cancel();
    _expiry = Timer(expires.difference(DateTime.now()), _expire);
  }

  Future<void> _revoke(String token) async {
    try {
      await _send('/auth/logout', method: 'POST', token: token);
    } on ApiProblemException {
      // Local access has already been cleared. A remote session also has a TTL.
    }
  }

  Future<void> close() async {
    final token = _token;
    _closed = true;
    _token = null;
    _expiry?.cancel();
    if (token != null) await _revoke(token);
  }

  Future<AdminData> request(
    String path, {
    String method = 'GET',
    AdminData? data,
    AdminData? query,
  }) async {
    if (!unlocked ||
        path.startsWith('/auth/') ||
        !path.startsWith('/') ||
        path.contains('..') ||
        path.contains('?') ||
        path.contains('#')) {
      throw StateError('Invalid admin request');
    }
    final token = _token;
    final response = await _send(
      path,
      method: method,
      data: data,
      query: query,
      token: token,
    );
    if (!unlocked || token != _token) throw StateError('Expired admin request');
    return response;
  }

  Options _options(String method, String? token, {bool binary = false}) =>
      Options(
        method: method,
        followRedirects: false,
        responseType: binary ? ResponseType.bytes : ResponseType.json,
        headers: {'X-Admin-Token': ?token},
      );

  Never _fail(DioException error, String? token) {
    final problem = ApiProblemException.fromDioException(error);
    if (token == _token && (problem.status == 401 || problem.status == 403)) {
      _expire();
    }
    throw problem;
  }

  Future<AdminData> _send(
    String path, {
    required String method,
    AdminData? data,
    AdminData? query,
    String? token,
  }) async {
    try {
      final response = await _http.rawDio.request<AdminData>(
        '/api/v1/admin$path',
        data: data,
        queryParameters: query,
        options: _options(method, token),
      );
      return response.data ?? {};
    } on DioException catch (error) {
      _fail(error, token);
    }
  }

  Future<Uint8List> backup() async {
    if (!unlocked) throw StateError('Locked');
    final token = _token;
    try {
      final r = await _http.rawDio.get<List<int>>(
        '/api/v1/admin/backup',
        options: _options('GET', token, binary: true),
      );
      if (!unlocked || token != _token || r.data == null || r.data!.isEmpty) {
        throw StateError('Invalid backup');
      }
      return Uint8List.fromList(r.data!);
    } on DioException catch (error) {
      _fail(error, token);
    }
  }
}
