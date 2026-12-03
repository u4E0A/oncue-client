import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/storage/portable_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

class _StubPathProviderDelegate extends PathProviderPlatform {
  _StubPathProviderDelegate(this.tempPath);

  final String tempPath;

  @override
  Future<String?> getTemporaryPath() async => tempPath;

  @override
  Future<String?> getApplicationSupportPath() async =>
      p.join(tempPath, 'default_support');

  @override
  Future<String?> getApplicationCachePath() async =>
      p.join(tempPath, 'default_cache');
}

void main() {
  group('Windows portable storage', () {
    late PathProviderPlatform originalPathProvider;
    late SharedPreferencesStorePlatform originalPrefsStore;

    setUp(() {
      originalPathProvider = PathProviderPlatform.instance;
      originalPrefsStore = SharedPreferencesStorePlatform.instance;
    });

    tearDown(() {
      PathProviderPlatform.instance = originalPathProvider;
      SharedPreferencesStorePlatform.instance = originalPrefsStore;
      WindowsPortableMode.setForTest(active: false);
    });

    test(
      'resolvePortableDataDirectory detects marker file or portable_data dir',
      () {
        final root = Directory.systemTemp.createTempSync('oncue_portable_res_');
        addTearDown(() => root.deleteSync(recursive: true));

        final exePath = p.join(root.path, 'OnCue.exe');
        expect(resolvePortableDataDirectory(executablePath: exePath), isNull);

        final marker = File(p.join(root.path, kWindowsPortableMarkerFile));
        marker.createSync();
        final resolvedFromMarker = resolvePortableDataDirectory(
          executablePath: exePath,
        );
        expect(
          resolvedFromMarker?.path,
          p.join(root.path, kWindowsPortableDataDirName),
        );

        marker.deleteSync();
        expect(resolvePortableDataDirectory(executablePath: exePath), isNull);

        Directory(p.join(root.path, kWindowsPortableDataDirName)).createSync();
        final resolvedFromDir = resolvePortableDataDirectory(
          executablePath: exePath,
        );
        expect(
          resolvedFromDir?.path,
          p.join(root.path, kWindowsPortableDataDirName),
        );
      },
    );

    test(
      'PortablePathProvider redirects support/cache paths and delegates temp path',
      () async {
        final root = Directory.systemTemp.createTempSync('oncue_portable_pp_');
        addTearDown(() => root.deleteSync(recursive: true));

        final dataDir = Directory(p.join(root.path, 'portable_data'));
        final expectedTemp = p.join(root.path, 'sys_temp');
        final provider = PortablePathProvider(
          dataDir: dataDir,
          delegate: _StubPathProviderDelegate(expectedTemp),
        );

        expect(await provider.getApplicationSupportPath(), dataDir.path);
        expect(
          await provider.getApplicationCachePath(),
          p.join(dataDir.path, 'cache'),
        );
        expect(await provider.getTemporaryPath(), expectedTemp);
        expect(dataDir.existsSync(), isTrue);
        expect(Directory(p.join(dataDir.path, 'cache')).existsSync(), isTrue);
      },
    );

    test(
      'PortableSharedPreferencesStore roundtrips all scalar/list types and reloads from disk',
      () async {
        final root = Directory.systemTemp.createTempSync('oncue_portable_sp_');
        addTearDown(() => root.deleteSync(recursive: true));

        final jsonFile = File(p.join(root.path, 'shared_preferences.json'));
        final store = PortableSharedPreferencesStore(jsonFile);

        await store.setValue('String', 'flutter.host', 'https://oncue.local');
        await store.setValue('Bool', 'flutter.tray', true);
        await store.setValue('Int', 'flutter.due_soon', 120);
        await store.setValue('Double', 'flutter.scale', 1.25);
        await store.setValue(
          'StringList',
          'flutter.seen',
          <String>['n1', 'n2'],
        );

        expect(jsonFile.existsSync(), isTrue);

        final reloaded = PortableSharedPreferencesStore(jsonFile);
        final all = await reloaded.getAll();
        expect(all['flutter.host'], 'https://oncue.local');
        expect(all['flutter.tray'], isTrue);
        expect(all['flutter.due_soon'], 120);
        expect(all['flutter.scale'], 1.25);
        expect(all['flutter.seen'], equals(<String>['n1', 'n2']));
        expect(all['flutter.seen'], isA<List<String>>());

        await reloaded.remove('flutter.scale');
        final afterRemove = await PortableSharedPreferencesStore(
          jsonFile,
        ).getAll();
        expect(afterRemove.containsKey('flutter.scale'), isFalse);

        await reloaded.clearWithParameters(
          ClearParameters(
            filter: PreferencesFilter(
              prefix: 'flutter.',
              allowList: {'flutter.host'},
            ),
          ),
        );
        final afterFilteredClear = await PortableSharedPreferencesStore(
          jsonFile,
        ).getAll();
        expect(afterFilteredClear.containsKey('flutter.host'), isFalse);
        expect(afterFilteredClear.containsKey('flutter.tray'), isTrue);
      },
    );

    test(
      'configureWindowsPortableStorageIfNeeded activates portable mode and disables autostart',
      () async {
        final root = Directory.systemTemp.createTempSync('oncue_portable_bt_');
        addTearDown(() => root.deleteSync(recursive: true));

        final exePath = p.join(root.path, 'OnCue.exe');
        final delegate = _StubPathProviderDelegate(
          p.join(root.path, 'sys_temp'),
        );
        PathProviderPlatform.instance = delegate;

        final disabledWithoutMarker =
            await configureWindowsPortableStorageIfNeeded(
              isWindowsOverride: true,
              executablePathOverride: exePath,
            );
        expect(disabledWithoutMarker, isFalse);
        expect(WindowsPortableMode.isActive, isFalse);
        expect(WindowsPortableMode.dataDirPath, isNull);

        File(p.join(root.path, kWindowsPortableMarkerFile)).createSync();
        final enabled = await configureWindowsPortableStorageIfNeeded(
          isWindowsOverride: true,
          executablePathOverride: exePath,
        );
        expect(enabled, isTrue);
        expect(WindowsPortableMode.isActive, isTrue);
        expect(
          WindowsPortableMode.dataDirPath,
          p.join(root.path, kWindowsPortableDataDirName),
        );
        expect(
          await PathProviderPlatform.instance.getApplicationSupportPath(),
          p.join(root.path, kWindowsPortableDataDirName),
        );

        await SharedPreferencesStorePlatform.instance.setValue(
          'String',
          'flutter.portable_probe',
          'ok',
        );
        expect(
          File(
            p.join(
              root.path,
              kWindowsPortableDataDirName,
              'shared_preferences.json',
            ),
          ).existsSync(),
          isTrue,
        );

        expect(const ProcessDesktopAutostartDriver().isSupported, isFalse);
        expect(DesktopTrayService().isAutostartSupported, isFalse);
      },
    );
  });
}
