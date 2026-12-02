import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/server_instance.dart';
import '../models/models.dart';

/// Persists configured OnCue server instances, the active instance ID,
/// cached authenticated user profiles per instance, and theme mode.
class InstanceRegistryStore {
  InstanceRegistryStore(this._prefs);

  final SharedPreferences _prefs;

  static const _instancesKey = 'oncue_server_instances_v1';
  static const _activeIdKey = 'oncue_active_instance_id_v1';
  static const _themeModeKey = 'oncue_theme_mode_v1';
  static String _cachedUserKey(String instanceId) =>
      'oncue_cached_user_$instanceId';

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
    return _prefs.setString(_instancesKey, ServerInstance.encodeList(instances));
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
}
