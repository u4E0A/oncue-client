import 'dart:async';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../storage/portable_storage.dart';

class AndroidKeepAliveStatus {
  const AndroidKeepAliveStatus({
    this.foregroundSyncRunning = false,
    this.ignoringBatteryOptimizations = false,
  });

  final bool foregroundSyncRunning;
  final bool ignoringBatteryOptimizations;
}

/// Manages legal Android background mechanisms:
/// 1) Opt-in Foreground Service with transparent persistent notification;
/// 2) WorkManager periodic unread notification catch-up;
/// 3) System settings shortcuts for battery optimization & autostart.
class AndroidKeepAliveService {
  AndroidKeepAliveService({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('io.github.u4e0a.oncue/android_keepalive');

  final MethodChannel _channel;

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> startForegroundSync({
    String title = 'OnCue',
    String text = 'OnCue 正在实时同步日程提醒',
  }) async {
    if (!isSupported) return false;
    try {
      final ok = await _channel.invokeMethod<bool>(
        'startForegroundSync',
        <String, dynamic>{'title': title, 'text': text},
      );
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopForegroundSync() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('stopForegroundSync');
    } catch (_) {}
  }

  Future<bool> isForegroundSyncRunning() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('isForegroundSyncRunning') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> schedulePeriodicCatchup({int intervalMinutes = 15}) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>(
        'schedulePeriodicCatchup',
        <String, dynamic>{'intervalMinutes': intervalMinutes},
      );
    } catch (_) {}
  }

  Future<void> cancelPeriodicCatchup() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('cancelPeriodicCatchup');
    } catch (_) {}
  }

  Future<bool> isIgnoringBatteryOptimizations() async {
    if (!isSupported) return true;
    try {
      return await _channel.invokeMethod<bool>(
            'isIgnoringBatteryOptimizations',
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openBatteryOptimizationSettings() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'openBatteryOptimizationSettings',
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openAppNotificationSettings() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'openAppNotificationSettings',
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openAutostartSettings() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('openAutostartSettings') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<AndroidKeepAliveStatus> loadStatus() async {
    if (!isSupported) return const AndroidKeepAliveStatus();
    final running = await isForegroundSyncRunning();
    final battery = await isIgnoringBatteryOptimizations();
    return AndroidKeepAliveStatus(
      foregroundSyncRunning: running,
      ignoringBatteryOptimizations: battery,
    );
  }
}

/// Manages iOS `BGAppRefreshTask` registration & scheduling without violating
/// Apple background execution policies.
class IosBackgroundService {
  IosBackgroundService({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('io.github.u4e0a.oncue/ios_background');

  final MethodChannel _channel;

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> scheduleRefresh({int intervalMinutes = 15}) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>(
        'scheduleRefresh',
        <String, dynamic>{'intervalMinutes': intervalMinutes},
      );
    } catch (_) {}
  }

  Future<void> cancelRefresh() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('cancelRefresh');
    } catch (_) {}
  }
}

String _escapeXmlText(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

/// Builds the per-user LaunchAgent property list for macOS autostart.
@visibleForTesting
String buildMacOsLaunchAgentPlist(String executablePath) {
  final escapedExe = _escapeXmlText(executablePath);
  return '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>io.github.u4e0a.oncue</string>
  <key>ProgramArguments</key><array><string>$escapedExe</string></array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
''';
}

abstract class DesktopAutostartDriver {
  bool get isSupported;
  Future<void> setEnabled(bool enabled);
}

class ProcessDesktopAutostartDriver implements DesktopAutostartDriver {
  const ProcessDesktopAutostartDriver();

  @override
  bool get isSupported =>
      !kIsWeb &&
      !WindowsPortableMode.isActive &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  Future<void> setEnabled(bool enabled) async {
    if (!isSupported) return;
    try {
      final exe = io.Platform.resolvedExecutable;
      if (io.Platform.isWindows) {
        const keyPath = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
        if (enabled) {
          await io.Process.run('reg', [
            'add',
            keyPath,
            '/v',
            'OnCue',
            '/t',
            'REG_SZ',
            '/d',
            '"$exe" --minimized',
            '/f',
          ]);
        } else {
          await io.Process.run('reg', [
            'delete',
            keyPath,
            '/v',
            'OnCue',
            '/f',
          ]);
        }
      } else if (io.Platform.isMacOS) {
        final home = io.Platform.environment['HOME'];
        if (home == null || home.isEmpty) return;
        final agentFile = io.File(
          '$home/Library/LaunchAgents/io.github.u4e0a.oncue.plist',
        );
        if (enabled) {
          await agentFile.parent.create(recursive: true);
          await agentFile.writeAsString(buildMacOsLaunchAgentPlist(exe));
        } else if (await agentFile.exists()) {
          await agentFile.delete();
        }
      }
    } catch (_) {}
  }
}

/// Manages Desktop (Windows / macOS / Linux) system tray icon, minimize-to-tray
/// close interception, unread count badge in menu, and autostart configuration.
class DesktopTrayService {
  DesktopTrayService({
    DesktopAutostartDriver? autostartDriver,
    void Function(int code)? exitProcess,
    this.platformOverride,
  }) : _autostart = autostartDriver ?? const ProcessDesktopAutostartDriver(),
       _exitProcess = exitProcess ?? io.exit;

  final DesktopAutostartDriver _autostart;
  final void Function(int code) _exitProcess;
  @visibleForTesting
  final TargetPlatform? platformOverride;

  TargetPlatform get _platform => platformOverride ?? defaultTargetPlatform;

  bool get _isMacOs => !kIsWeb && _platform == TargetPlatform.macOS;

  bool get isSupportedPlatform =>
      !kIsWeb &&
      (_platform == TargetPlatform.windows ||
          _platform == TargetPlatform.macOS ||
          _platform == TargetPlatform.linux);

  bool get isAutostartSupported => _autostart.isSupported;

  TrayIcon? _trayIcon;
  Menu? _menu;
  MenuItem? _openItem;
  MenuItem? _unreadItem;
  MenuItem? _quitItem;
  ListenerId? _trayListener;
  ListenerId? _menuListener;
  ListenerId? _windowListener;

  bool _initialized = false;
  bool _minimizeToTray = true;
  bool _forceQuitting = false;
  int _unreadCount = 0;

  bool get minimizeToTray => _minimizeToTray;
  int get unreadCount => _unreadCount;

  Future<void> initialize({required bool minimizeToTray}) async {
    _minimizeToTray = minimizeToTray;
    if (_initialized || !isSupportedPlatform) return;
    try {
      if (!TrayManager.instance.isSupported()) return;
      final icon =
          TrayIcon.createWithIdentifier('io.github.u4e0a.oncue') ??
          TrayIcon.create();
      if (icon == null) return;
      _trayIcon = icon;
      icon.setTitle('OnCue');
      icon.setTooltip('OnCue 日程与协作客户端');

      final menu = Menu.create();
      if (menu != null) {
        _menu = menu;
        _openItem = MenuItem.createWithLabelAndType(
          '打开主窗口',
          MenuItemType.normal,
        );
        _unreadItem = MenuItem.createWithLabelAndType(
          '未读通知 ($_unreadCount)',
          MenuItemType.normal,
        );
        final sep = MenuItem.createWithLabelAndType('', MenuItemType.separator);
        _quitItem = MenuItem.createWithLabelAndType(
          '退出 OnCue',
          MenuItemType.normal,
        );

        menu.addItem(_openItem);
        menu.addItem(_unreadItem);
        menu.addItem(sep);
        menu.addItem(_quitItem);
        icon.setContextMenu(menu);
        icon.setContextMenuTrigger(
          _isMacOs
              ? ContextMenuTrigger.clicked
              : ContextMenuTrigger.rightClicked,
        );

        _menuListener = menu.addListener((event) {
          if (event is MenuItemClickedEvent) {
            if (event.itemId == _quitItem?.id) {
              unawaited(quitApp());
            } else if (event.itemId == _openItem?.id ||
                event.itemId == _unreadItem?.id) {
              showMainWindow();
            }
          }
        });
      }

      _trayListener = icon.addListener((event) {
        if (_isMacOs) {
          if (event is TrayIconRightClickedEvent) {
            _trayIcon?.openContextMenu();
          }
          return;
        }
        if (event is TrayIconClickedEvent ||
            event is TrayIconDoubleClickedEvent) {
          showMainWindow();
        }
      });

      icon.setVisible(true);

      _windowListener = WindowManager.instance.addListener((event) {
        if (event is WindowCloseRequestedEvent &&
            _minimizeToTray &&
            !_forceQuitting) {
          event.request.cancel();
          WindowManager.instance.getCurrent()?.hide();
        }
      });

      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  void setMinimizeToTray(bool enabled) {
    _minimizeToTray = enabled;
  }

  void updateUnreadCount(int count) {
    _unreadCount = count < 0 ? 0 : count;
    if (!_initialized) return;
    try {
      _unreadItem?.label = '未读通知 ($_unreadCount)';
      _trayIcon?.setTooltip(
        _unreadCount > 0 ? 'OnCue · $_unreadCount 条未读通知' : 'OnCue · 实时连接中',
      );
    } catch (_) {}
  }

  void showMainWindow() {
    if (!isSupportedPlatform) return;
    try {
      final win = WindowManager.instance.getCurrent();
      win?.show();
      win?.focus();
    } catch (_) {}
  }

  Future<void> setAutostartEnabled(bool enabled) =>
      _autostart.setEnabled(enabled);

  Future<void> quitApp() async {
    _forceQuitting = true;
    await dispose();
    if (isSupportedPlatform) {
      try {
        WindowManager.instance.getCurrent()?.close();
        await SystemNavigator.pop();
      } catch (_) {}
      if (_isMacOs) {
        _exitProcess(0);
      }
    }
  }

  Future<void> dispose() async {
    if (!_initialized) return;
    _initialized = false;
    try {
      if (_windowListener != null) {
        WindowManager.instance.removeListener(_windowListener!);
        _windowListener = null;
      }
      if (_trayListener != null && _trayIcon != null) {
        _trayIcon!.removeListener(_trayListener!);
        _trayListener = null;
      }
      if (_menuListener != null && _menu != null) {
        _menu!.removeListener(_menuListener!);
        _menuListener = null;
      }
      _menu?.dispose();
      _menu = null;
      _trayIcon?.setVisible(false);
      _trayIcon?.dispose();
      _trayIcon = null;
    } catch (_) {}
  }
}
