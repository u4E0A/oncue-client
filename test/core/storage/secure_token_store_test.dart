import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';

void main() {
  test(
    'SecureTokenStore defaults disable macOS Data Protection Keychain and allow iOS first-unlock reads',
    () {
      expect(SecureTokenStore.defaultStorage.mOptions, isA<MacOsOptions>());
      final macOpts = SecureTokenStore.defaultStorage.mOptions as MacOsOptions;
      expect(macOpts.usesDataProtectionKeychain, isFalse);
      expect(macOpts.toMap()['usesDataProtectionKeychain'], 'false');

      expect(
        SecureTokenStore.defaultStorage.iOptions.accessibility,
        KeychainAccessibility.first_unlock_this_device,
      );
      expect(
        SecureTokenStore.defaultStorage.iOptions.toMap()['accessibility'],
        'first_unlock_this_device',
      );
    },
  );
}
