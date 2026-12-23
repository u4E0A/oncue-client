import 'package:flutter/foundation.dart';

import 'server_instance.dart';

/// Hosted/default server coordinates optionally injected via `--dart-define`
/// at build time (`DEFAULT_SERVER_URL`, `DEFAULT_SERVER_NAME`).
class DefaultServerConfig {
  const DefaultServerConfig({required this.url, required this.name});

  final String url;
  final String name;
}

/// Build-time flags & deep-link constants controlling store compliance, default
/// hosted server discovery, and payment checkout presentation across platforms.
class AppBuildFlags {
  const AppBuildFlags._();

  static const String _rawExternalCheckout = String.fromEnvironment(
    'ENABLE_IN_APP_EXTERNAL_CHECKOUT',
    defaultValue: '',
  );
  static const String _rawDefaultServerUrl = String.fromEnvironment(
    'DEFAULT_SERVER_URL',
    defaultValue: '',
  );
  static const String _rawDefaultServerName = String.fromEnvironment(
    'DEFAULT_SERVER_NAME',
    defaultValue: '',
  );

  /// Whether the app may directly launch external/QR billing checkouts.
  ///
  /// Defaults to `false` on iOS App Store builds unless explicitly overridden via
  /// `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true`, and defaults to
  /// `true` on Android, Windows, and macOS.
  static bool isInAppExternalCheckoutEnabled({
    TargetPlatform? platformOverride,
  }) {
    final normalized = _rawExternalCheckout.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
      return true;
    }
    if (normalized == 'false' || normalized == '0' || normalized == 'no') {
      return false;
    }
    final platform = platformOverride ?? defaultTargetPlatform;
    return platform != TargetPlatform.iOS;
  }

  /// Returns an optional build-time default server configuration, or `null`
  /// in open-source builds when `DEFAULT_SERVER_URL` is omitted or invalid.
  static DefaultServerConfig? defaultServerConfig({
    String? urlOverride,
    String? nameOverride,
  }) {
    final rawUrl = (urlOverride ?? _rawDefaultServerUrl).trim();
    if (rawUrl.isEmpty) return null;
    try {
      final normalizedUrl = normalizeServerUrl(rawUrl);
      final rawName = (nameOverride ?? _rawDefaultServerName).trim();
      return DefaultServerConfig(
        url: normalizedUrl,
        name: rawName.isNotEmpty ? rawName : 'OnCue Cloud',
      );
    } on FormatException {
      return null;
    }
  }

  static const String deepLinkScheme = 'oncue';
  static const String billingDeepLinkHost = 'billing';
  static const String billingResultPath = '/result';
}
