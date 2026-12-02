import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction over per-instance Bearer token persistence.
abstract class TokenStore {
  Future<String?> readToken(String instanceId);
  Future<void> writeToken(String instanceId, String token);
  Future<void> deleteToken(String instanceId);
}

/// System-backed secure storage (Keychain / Keystore / Secret Service / Credential Manager).
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _keyFor(String instanceId) => 'oncue_session_token_$instanceId';

  @override
  Future<String?> readToken(String instanceId) {
    return _storage.read(key: _keyFor(instanceId));
  }

  @override
  Future<void> writeToken(String instanceId, String token) {
    return _storage.write(key: _keyFor(instanceId), value: token);
  }

  @override
  Future<void> deleteToken(String instanceId) {
    return _storage.delete(key: _keyFor(instanceId));
  }
}
