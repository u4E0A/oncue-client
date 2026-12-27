import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/server_instance.dart';
import '../l10n/app_locale.dart';
import '../models/models.dart';

/// Persists configured OnCue server instances, the active instance ID,
/// cached authenticated user profiles per instance, and theme mode.
class InstanceRegistryStore {
  InstanceRegistryStore(this._prefs);

  final SharedPreferences _prefs;

  static const _instancesKey = 'oncue_server_instances_v1';
  static const _activeIdKey = 'oncue_active_instance_id_v1';
  static const _themeModeKey = 'oncue_theme_mode_v1';
  static const _appLocaleKey = 'oncue_app_locale_v1';
  static const _androidForegroundSyncKey = 'oncue_android_fg_sync_v1';
  static const _androidPeriodicCatchupKey = 'oncue_android_catchup_v1';
  static const _desktopMinimizeToTrayKey = 'oncue_desktop_min_to_tray_v1';
  static const _desktopAutostartKey = 'oncue_desktop_autostart_v1';
  static const _suppressForegroundNotifKey = 'oncue_suppress_fg_notif_v1';

  static String _cachedUserKey(String instanceId) =>
      'oncue_cached_user_$instanceId';
  static String _lastEventIdKey(String instanceId) =>
      'oncue_last_event_id_$instanceId';
  static String _seenNotifIdsKey(String instanceId) =>
      'oncue_seen_notif_ids_$instanceId';
  static String _pendingInviteKey(String instanceId) =>
      'oncue_pending_invite_code_$instanceId';

  List<ServerInstance> loadInstances() {
    final raw = _prefs.getString(_instancesKey);
    if (raw == null || raw.isEmpty) return const <ServerInstance>[];
    try {
      return ServerInstance.decodeList(raw);
    } catch (_) {
      return const <ServerInstance>[];
    }
  }

  Future<void> saveInstances(List<ServerInstance> instances) {
    return _prefs.setString(
      _instancesKey,
      ServerInstance.encodeList(instances),
    );
  }

  String? loadActiveInstanceId() => _prefs.getString(_activeIdKey);

  Future<void> saveActiveInstanceId(String? id) {
    if (id == null || id.isEmpty) {
      return _prefs.remove(_activeIdKey);
    }
    return _prefs.setString(_activeIdKey, id);
  }

  ThemeMode loadThemeMode() {
    switch (_prefs.getString(_themeModeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) {
    return _prefs.setString(_themeModeKey, mode.name);
  }

  AppLocalePreference loadAppLocalePreference() {
    return AppLocalePreference.fromStorage(_prefs.getString(_appLocaleKey));
  }

  Future<void> saveAppLocalePreference(AppLocalePreference preference) {
    return _prefs.setString(_appLocaleKey, preference.storageValue);
  }

  User? loadCachedUser(String instanceId) {
    final raw = _prefs.getString(_cachedUserKey(instanceId));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return User.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCachedUser(String instanceId, User user) {
    return _prefs.setString(
      _cachedUserKey(instanceId),
      jsonEncode(user.toJson()),
    );
  }

  Future<void> clearCachedUser(String instanceId) {
    return _prefs.remove(_cachedUserKey(instanceId));
  }

  String? loadLastEventId(String instanceId) {
    final val = _prefs.getString(_lastEventIdKey(instanceId));
    return (val == null || val.isEmpty) ? null : val;
  }

  Future<void> saveLastEventId(String instanceId, String? eventId) {
    if (eventId == null || eventId.isEmpty) {
      return _prefs.remove(_lastEventIdKey(instanceId));
    }
    return _prefs.setString(_lastEventIdKey(instanceId), eventId);
  }

  Future<void> clearLastEventId(String instanceId) {
    return _prefs.remove(_lastEventIdKey(instanceId));
  }

  Set<String> loadSeenNotifIds(String instanceId) {
    final list = _prefs.getStringList(_seenNotifIdsKey(instanceId));
    if (list == null) return <String>{};
    return list.where((e) => e.isNotEmpty).toSet();
  }

  Future<void> saveSeenNotifIds(String instanceId, Iterable<String> ids) {
    final list = ids.where((e) => e.isNotEmpty).toList();
    final capped = list.length > 200 ? list.sublist(list.length - 200) : list;
    return _prefs.setStringList(_seenNotifIdsKey(instanceId), capped);
  }

  Future<void> clearSeenNotifIds(String instanceId) {
    return _prefs.remove(_seenNotifIdsKey(instanceId));
  }

  String? loadPendingInviteCode(String instanceId) {
    final val = _prefs.getString(_pendingInviteKey(instanceId));
    return (val == null || val.isEmpty) ? null : val;
  }

  Future<void> savePendingInviteCode(String instanceId, String? code) {
    final clean = code?.trim() ?? '';
    if (clean.isEmpty) {
      return _prefs.remove(_pendingInviteKey(instanceId));
    }
    return _prefs.setString(_pendingInviteKey(instanceId), clean);
  }

  Future<void> clearPendingInviteCode(String instanceId) {
    return _prefs.remove(_pendingInviteKey(instanceId));
  }

  bool loadAndroidForegroundSyncEnabled() =>
      _prefs.getBool(_androidForegroundSyncKey) ?? false;

  Future<void> saveAndroidForegroundSyncEnabled(bool enabled) =>
      _prefs.setBool(_androidForegroundSyncKey, enabled);

  bool loadAndroidPeriodicCatchupEnabled() =>
      _prefs.getBool(_androidPeriodicCatchupKey) ?? true;

  Future<void> saveAndroidPeriodicCatchupEnabled(bool enabled) =>
      _prefs.setBool(_androidPeriodicCatchupKey, enabled);

  bool loadDesktopMinimizeToTray() =>
      _prefs.getBool(_desktopMinimizeToTrayKey) ?? true;

  Future<void> saveDesktopMinimizeToTray(bool enabled) =>
      _prefs.setBool(_desktopMinimizeToTrayKey, enabled);

  bool loadDesktopAutostartEnabled() =>
      _prefs.getBool(_desktopAutostartKey) ?? false;

  Future<void> saveDesktopAutostartEnabled(bool enabled) =>
      _prefs.setBool(_desktopAutostartKey, enabled);

  bool loadSuppressForegroundNotifications() =>
      _prefs.getBool(_suppressForegroundNotifKey) ?? true;

  Future<void> saveSuppressForegroundNotifications(bool enabled) =>
      _prefs.setBool(_suppressForegroundNotifKey, enabled);
}
