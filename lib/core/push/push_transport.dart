import '../models/models.dart';

/// Supported remote push transports alongside local SSE/Alarm scheduling.
enum PushProviderType { apns, fcm, unifiedPush, localOnly }

/// Minimal device registration DTO aligned with the documented future
/// `POST /api/v1/me/push-devices` SPI extension in `docs/push-architecture.md`.
class DevicePushRegistration {
  const DevicePushRegistration({
    required this.deviceId,
    required this.platform,
    required this.provider,
    required this.pushToken,
    this.appVersion = '',
    this.locale = 'zh-CN',
  });

  final String deviceId;
  final String platform;
  final PushProviderType provider;
  final String pushToken;
  final String appVersion;
  final String locale;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'device_id': deviceId,
    'platform': platform,
    'provider': switch (provider) {
      PushProviderType.apns => 'apns',
      PushProviderType.fcm => 'fcm',
      PushProviderType.unifiedPush => 'unified_push',
      PushProviderType.localOnly => 'local_only',
    },
    'push_token': pushToken,
    'app_version': appVersion,
    'locale': locale,
  };
}

class PushCapabilitySnapshot {
  const PushCapabilitySnapshot({
    required this.serverSupportsPushDevices,
    required this.transportType,
    this.deviceTokenAvailable = false,
  });

  final bool serverSupportsPushDevices;
  final PushProviderType transportType;
  final bool deviceTokenAvailable;
}

/// Pluggable remote push abstraction so commercial distributions can attach
/// APNs / FCM / UnifiedPush plugins without coupling core business logic.
abstract class PushTransport {
  PushProviderType get providerType;
  bool get isSupportedOnCurrentPlatform;

  Future<String?> getToken();
  Stream<String> get onTokenRefresh;

  Future<bool> registerWithServer({
    required Capabilities? capabilities,
    required Future<void> Function(DevicePushRegistration registration)
    submitRegistration,
    required String deviceId,
    required String platform,
  });

  Future<void> unregisterFromServer({
    required Capabilities? capabilities,
    required Future<void> Function(String deviceId) submitUnregister,
    required String deviceId,
  });

  static bool serverSupportsPushDevices(Capabilities? capabilities) {
    return capabilities?.features['push_devices'] == true;
  }
}

/// Default zero-mock implementation using client-local SSE + OS scheduled
/// reminders when no proprietary APNs/FCM SDK credential plugin is attached.
class LocalOnlyPushTransport implements PushTransport {
  const LocalOnlyPushTransport();

  @override
  PushProviderType get providerType => PushProviderType.localOnly;

  @override
  bool get isSupportedOnCurrentPlatform => true;

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream<String>.empty();

  @override
  Future<bool> registerWithServer({
    required Capabilities? capabilities,
    required Future<void> Function(DevicePushRegistration registration)
    submitRegistration,
    required String deviceId,
    required String platform,
  }) async {
    if (!PushTransport.serverSupportsPushDevices(capabilities)) {
      return false;
    }
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return false;
    }
    await submitRegistration(
      DevicePushRegistration(
        deviceId: deviceId,
        platform: platform,
        provider: providerType,
        pushToken: token,
      ),
    );
    return true;
  }

  @override
  Future<void> unregisterFromServer({
    required Capabilities? capabilities,
    required Future<void> Function(String deviceId) submitUnregister,
    required String deviceId,
  }) async {
    if (!PushTransport.serverSupportsPushDevices(capabilities)) {
      return;
    }
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return;
    }
    await submitUnregister(deviceId);
  }
}
