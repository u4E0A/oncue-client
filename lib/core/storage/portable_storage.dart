import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

const String kWindowsPortableMarkerFile = 'portable.mode';
const String kWindowsPortableDataDirName = 'portable_data';

/// Tracks whether the running Windows client is operating in zero-residue
/// portable mode with all persistent files stored beside the executable.
class WindowsPortableMode {
  WindowsPortableMode._();

  static bool _isActive = false;
  static String? _dataDirPath;

  static bool get isActive => _isActive;
  static String? get dataDirPath => _dataDirPath;

  @visibleForTesting
  static void setForTest({required bool active, String? dataDirPath}) {
    _isActive = active;
    _dataDirPath = active ? dataDirPath : null;
  }
}

/// Resolves `<exeDir>/portable_data` when `portable.mode` or `portable_data/`
/// exists alongside [executablePath]; otherwise returns `null`.
Directory? resolvePortableDataDirectory({required String executablePath}) {
  final exeDir = p.dirname(executablePath);
  if (exeDir.isEmpty || exeDir == '.') return null;
  final hasMarker = File(
    p.join(exeDir, kWindowsPortableMarkerFile),
  ).existsSync();
  final hasDataDir = Directory(
    p.join(exeDir, kWindowsPortableDataDirName),
  ).existsSync();
  if (!hasMarker && !hasDataDir) {
    return null;
  }
  return Directory(p.join(exeDir, kWindowsPortableDataDirName));
}

/// Ensures [dir] exists and can actually be written (e.g., rejects read-only
/// `Program Files` extractions so the client can fall back cleanly).
bool ensureDirectoryWritable(Directory dir) {
  try {
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final probe = File(p.join(dir.path, '.oncue_write_probe'));
    probe.writeAsStringSync('ok', flush: true);
    if (probe.existsSync()) {
      probe.deleteSync();
    }
    return true;
  } catch (_) {
    return false;
  }
}

/// Redirects `getApplicationSupportDirectory()` and
/// `getApplicationCacheDirectory()` to the executable-adjacent portable data
/// folder while forwarding all other paths to [delegate].
class PortablePathProvider extends PathProviderPlatform {
  PortablePathProvider({
    required this.dataDir,
    required this.delegate,
  });

  final Directory dataDir;
  final PathProviderPlatform delegate;

  @override
  Future<String?> getTemporaryPath() => delegate.getTemporaryPath();

  @override
  Future<String?> getApplicationSupportPath() async {
    if (!dataDir.existsSync()) {
      dataDir.createSync(recursive: true);
    }
    return dataDir.path;
  }

  @override
  Future<String?> getLibraryPath() => delegate.getLibraryPath();

  @override
  Future<String?> getApplicationDocumentsPath() =>
      delegate.getApplicationDocumentsPath();

  @override
  Future<String?> getApplicationCachePath() async {
    final cacheDir = Directory(p.join(dataDir.path, 'cache'));
    if (!cacheDir.existsSync()) {
      cacheDir.createSync(recursive: true);
    }
    return cacheDir.path;
  }

  @override
  Future<String?> getExternalStoragePath() =>
      delegate.getExternalStoragePath();

  @override
  Future<List<String>?> getExternalCachePaths() =>
      delegate.getExternalCachePaths();

  @override
  Future<List<String>?> getExternalStoragePaths({StorageDirectory? type}) =>
      delegate.getExternalStoragePaths(type: type);

  @override
  Future<String?> getDownloadsPath() => delegate.getDownloadsPath();
}

/// File-backed [SharedPreferencesStorePlatform] writing JSON directly to [file]
/// inside the portable data directory instead of `%APPDATA%`.
class PortableSharedPreferencesStore extends SharedPreferencesStorePlatform {
  PortableSharedPreferencesStore(this.file);

  static const String _defaultPrefix = 'flutter.';

  final File file;
  Map<String, Object>? _cache;

  Map<String, Object> _loadCache() {
    final cached = _cache;
    if (cached != null) return cached;

    final loaded = <String, Object>{};
    try {
      if (file.existsSync()) {
        final raw = file.readAsStringSync();
        if (raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            decoded.forEach((key, value) {
              if (key is! String || value == null) return;
              if (value is List) {
                loaded[key] = value.map((e) => e.toString()).toList();
              } else if (value is bool ||
                  value is int ||
                  value is double ||
                  value is String) {
                loaded[key] = value;
              }
            });
          }
        }
      }
    } catch (_) {
      // Ignore corrupt/unreadable preferences JSON and start clean.
    }
    _cache = loaded;
    return loaded;
  }

  bool _persist(Map<String, Object> data) {
    try {
      final parent = file.parent;
      if (!parent.existsSync()) {
        parent.createSync(recursive: true);
      }
      final encoded = jsonEncode(data);
      final tempFile = File('${file.path}.tmp');
      tempFile.writeAsStringSync(encoded, flush: true);
      try {
        if (file.existsSync()) {
          file.deleteSync();
        }
        tempFile.renameSync(file.path);
      } catch (_) {
        file.writeAsStringSync(encoded, flush: true);
        if (tempFile.existsSync()) {
          tempFile.deleteSync();
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> clear() => clearWithParameters(
    ClearParameters(filter: PreferencesFilter(prefix: _defaultPrefix)),
  );

  @override
  Future<bool> clearWithPrefix(String prefix) => clearWithParameters(
    ClearParameters(filter: PreferencesFilter(prefix: prefix)),
  );

  @override
  Future<bool> clearWithParameters(ClearParameters parameters) async {
    final filter = parameters.filter;
    final data = _loadCache();
    data.removeWhere(
      (key, _) =>
          key.startsWith(filter.prefix) &&
          (filter.allowList == null || filter.allowList!.contains(key)),
    );
    return _persist(data);
  }

  @override
  Future<Map<String, Object>> getAll() => getAllWithParameters(
    GetAllParameters(filter: PreferencesFilter(prefix: _defaultPrefix)),
  );

  @override
  Future<Map<String, Object>> getAllWithPrefix(String prefix) =>
      getAllWithParameters(
        GetAllParameters(filter: PreferencesFilter(prefix: prefix)),
      );

  @override
  Future<Map<String, Object>> getAllWithParameters(
    GetAllParameters parameters,
  ) async {
    final filter = parameters.filter;
    final data = Map<String, Object>.from(_loadCache());
    data.removeWhere(
      (key, _) =>
          !key.startsWith(filter.prefix) ||
          (filter.allowList != null && !filter.allowList!.contains(key)),
    );
    return data;
  }

  @override
  Future<bool> remove(String key) async {
    final data = _loadCache();
    data.remove(key);
    return _persist(data);
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    final data = _loadCache();
    data[key] = value is List<String> ? List<String>.from(value) : value;
    return _persist(data);
  }
}

/// Configures executable-local storage on Windows when running as a portable
/// bundle (`portable.mode` or `portable_data/` beside `OnCue.exe`).
Future<bool> configureWindowsPortableStorageIfNeeded({
  bool? isWindowsOverride,
  String? executablePathOverride,
}) async {
  if (kIsWeb || !(isWindowsOverride ?? Platform.isWindows)) {
    WindowsPortableMode._isActive = false;
    WindowsPortableMode._dataDirPath = null;
    return false;
  }

  final portableDir = resolvePortableDataDirectory(
    executablePath: executablePathOverride ?? Platform.resolvedExecutable,
  );
  if (portableDir == null || !ensureDirectoryWritable(portableDir)) {
    WindowsPortableMode._isActive = false;
    WindowsPortableMode._dataDirPath = null;
    return false;
  }

  PathProviderPlatform.instance = PortablePathProvider(
    dataDir: portableDir,
    delegate: PathProviderPlatform.instance,
  );
  SharedPreferencesStorePlatform.instance = PortableSharedPreferencesStore(
    File(p.join(portableDir.path, 'shared_preferences.json')),
  );

  WindowsPortableMode._isActive = true;
  WindowsPortableMode._dataDirPath = portableDir.path;
  return true;
}
