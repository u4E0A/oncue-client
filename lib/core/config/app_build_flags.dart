import 'package:flutter/foundation.dart';

/// Build-time flags & deep-link constants controlling store compliance and
/// payment checkout presentation across target platforms.
class AppBuildFlags {
  const AppBuildFlags._();

  static const String _rawExternalCheckout = String.fromEnvironment(
    'ENABLE_IN_APP_EXTERNAL_CHECKOUT',
    defaultValue: '',
  );

  /// Whether the app may directly launch external/QR billing checkouts.
  ///
  /// Defaults to `false` on iOS App Store builds unless explicitly overridden via
  /// `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true`, and defaults to
  /// `true` on Android, Windows, macOS, and Linux.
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

  static const String deepLinkScheme = 'oncue';
  static const String billingDeepLinkHost = 'billing';
  static const String billingResultPath = '/result';
}
