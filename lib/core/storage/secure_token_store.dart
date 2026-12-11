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
      : _storage = storage ?? defaultStorage;

  /// Default secure storage options tuned for Apple community builds and iOS background catch-up.
  static const FlutterSecureStorage defaultStorage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    mOptions: MacOsOptions(
      usesDataProtectionKeychain: false,
    ),
  );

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
