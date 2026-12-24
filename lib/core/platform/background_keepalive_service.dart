import 'dart:async';
import 'dart:io' as io;
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../l10n/app_locale.dart';
import '../network/sse_client.dart';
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
          channel ??
          const MethodChannel('io.github.u4e0a.oncue/android_keepalive');

  final MethodChannel _channel;

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> startForegroundSync({
    String title = 'OnCue',
    String text = '',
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
      return await _channel.invokeMethod<bool>('openAppNotificationSettings') ??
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
          channel ??
          const MethodChannel('io.github.u4e0a.oncue/ios_background');

  final MethodChannel _channel;

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> scheduleRefresh({int intervalMinutes = 15}) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('scheduleRefresh', <String, dynamic>{
        'intervalMinutes': intervalMinutes,
      });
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
  <key>ProgramArguments</key><array><string>$escapedExe</string><string>--minimized</string></array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
''';
}

/// Formats the macOS menu bar title beside the tray icon.
@visibleForTesting
String formatMacOsTrayTitle({
  required int unreadCount,
  required bool hasIconImage,
}) {
  final count = unreadCount < 0 ? 0 : unreadCount;
  if (hasIconImage) {
    return count > 0 ? ' $count' : '';
  }
  return count > 0 ? 'OnCue ($count)' : 'OnCue';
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
          await io.Process.run('reg', ['delete', keyPath, '/v', 'OnCue', '/f']);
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

@visibleForTesting
enum TrayMenuAction { open, unread, schedule, inbox, settings, quit }

/// Manages Desktop (Windows / macOS / Linux) system tray icon, minimize-to-tray
/// close interception, unread count badge in menu, and autostart configuration.
class DesktopTrayService {
  DesktopTrayService({
    DesktopAutostartDriver? autostartDriver,
    void Function(int code)? exitProcess,
    this._closeMainWindow,
    this._quitFallbackDelay = const Duration(milliseconds: 500),
    this.platformOverride,
    this._locale = const Locale('en'),
  }) : _autostart = autostartDriver ?? const ProcessDesktopAutostartDriver(),
       _exitProcess = exitProcess ?? io.exit;

  final DesktopAutostartDriver _autostart;
  final void Function(int code) _exitProcess;
  final bool Function()? _closeMainWindow;
  final Duration _quitFallbackDelay;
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
  Image? _trayImage;
  Menu? _menu;
  MenuItem? _openItem;
  MenuItem? _unreadItem;
  MenuItem? _scheduleItem;
  MenuItem? _inboxItem;
  MenuItem? _settingsItem;
  MenuItem? _quitItem;
  Window? _mainWindow;
  ListenerId? _trayListener;
  final List<(MenuItem, ListenerId)> _itemListeners =
      <(MenuItem, ListenerId)>[];
  ListenerId? _windowListener;
  Timer? _quitFallbackTimer;
  void Function(String routePath)? _onNavigateRoute;

  bool _initialized = false;
  bool _minimizeToTray = true;
  bool _startMinimized = false;
  bool _isWindowHidden = false;
  bool _forceQuitting = false;
  bool _quitting = false;
  bool _hasTrayIconImage = false;
  int _unreadCount = 0;
  SseConnectionState _connectionState = SseConnectionState.disconnected;
  Locale _locale;

  bool get minimizeToTray => _minimizeToTray;
  bool get isWindowHidden => _isWindowHidden;
  int get unreadCount => _unreadCount;
  SseConnectionState get connectionState => _connectionState;

  void updateLocale(Locale locale) {
    _locale = locale;
    if (!_initialized) return;
    final l10n = lookupAppL10n(_locale);
    try {
      _openItem?.label = l10n.trayOpen;
      _unreadItem?.label = l10n.trayUnread(_unreadCount);
      _scheduleItem?.label = l10n.traySchedule;
      _inboxItem?.label = l10n.trayInbox;
      _settingsItem?.label = l10n.traySettings;
      _quitItem?.label = l10n.trayQuit;
      _trayIcon?.setTooltip(formatTrayTooltip());
    } catch (_) {}
  }

  @visibleForTesting
  String formatTrayTooltip() {
    final l10n = lookupAppL10n(_locale);
    if (_unreadCount > 0) {
      return l10n.trayTooltipUnread(_unreadCount);
    }
    return switch (_connectionState) {
      SseConnectionState.connected => l10n.trayTooltipConnected,
      SseConnectionState.connecting => l10n.trayTooltipConnecting,
      SseConnectionState.reconnecting => l10n.trayTooltipReconnecting,
      SseConnectionState.rateLimited => l10n.trayTooltipRateLimited,
      SseConnectionState.disconnected => l10n.trayTooltipOffline,
    };
  }

  void _refreshTooltip() {
    if (!_initialized) return;
    try {
      _trayIcon?.setTooltip(formatTrayTooltip());
    } catch (_) {}
  }

  void updateConnectionState(SseConnectionState state) {
    _connectionState = state;
    _refreshTooltip();
  }

  @visibleForTesting
  void setWindowHiddenForTest(bool hidden) {
    _isWindowHidden = hidden;
  }

  Window? _resolveMainWindow() {
    if (_mainWindow != null) return _mainWindow;
    try {
      final win =
          WindowManager.instance.getCurrent() ??
          WindowManager.instance.getAll().firstOrNull;
      _mainWindow = win;
      return win;
    } catch (_) {
      return null;
    }
  }

  bool _attachMainWindowCloseListener() {
    if (_windowListener != null) return true;
    final win = _resolveMainWindow();
    if (win == null) return false;
    _windowListener = win.addListener((event) {
      if (event is WindowCloseRequestedEvent &&
          _minimizeToTray &&
          !_forceQuitting) {
        event.request.cancel();
        _isWindowHidden = true;
        win.hide();
      }
    });
    return true;
  }

  Future<void> _retryAttachMainWindow() async {
    for (var attempt = 0; attempt < 6; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!_initialized || _forceQuitting) return;
      if (_attachMainWindowCloseListener()) {
        if (_startMinimized) {
          _mainWindow?.hide();
        }
        return;
      }
    }
  }

  void _openRoute(String routePath) {
    final handler = _onNavigateRoute;
    if (handler != null) {
      handler(routePath);
    } else {
      showMainWindow();
    }
  }

  void _bindMenuItem(MenuItem? item, TrayMenuAction action) {
    if (item == null) return;
    final listenerId = item.addListener((event) {
      if (event is MenuItemClickedEvent) {
        handleMenuItemAction(action);
      }
    });
    _itemListeners.add((item, listenerId));
  }

  @visibleForTesting
  void handleMenuItemAction(TrayMenuAction action) {
    switch (action) {
      case TrayMenuAction.open:
        showMainWindow();
      case TrayMenuAction.unread:
        _openRoute('/notifications');
      case TrayMenuAction.schedule:
        _openRoute('/schedule');
      case TrayMenuAction.inbox:
        _openRoute('/inbox');
      case TrayMenuAction.settings:
        _openRoute('/settings');
      case TrayMenuAction.quit:
        // Defer teardown until native event delivery and popup menu closing unwind.
        Timer.run(() => unawaited(quitApp()));
    }
  }

  Future<void> initialize({
    required bool minimizeToTray,
    bool startMinimized = false,
    void Function(String routePath)? onNavigateRoute,
  }) async {
    _minimizeToTray = minimizeToTray;
    _startMinimized = startMinimized;
    if (startMinimized) {
      _isWindowHidden = true;
    }
    _onNavigateRoute = onNavigateRoute;
    if (_initialized || !isSupportedPlatform) return;
    try {
      if (!TrayManager.instance.isSupported()) return;
      final icon =
          TrayIcon.createWithIdentifier('io.github.u4e0a.oncue') ??
          TrayIcon.create();
      if (icon == null) return;
      _trayIcon = icon;

      var loadedIcon = false;
      try {
        final trayImage = ImageAsset.fromAsset('assets/icons/tray_icon.png');
        if (trayImage != null) {
          _trayImage?.dispose();
          _trayImage = trayImage;
          icon.icon = trayImage;
          loadedIcon = true;
        }
      } catch (_) {}
      _hasTrayIconImage = loadedIcon;

      if (_isMacOs) {
        icon.setTitle(
          formatMacOsTrayTitle(
            unreadCount: _unreadCount,
            hasIconImage: _hasTrayIconImage,
          ),
        );
      } else {
        icon.setTitle('OnCue');
      }
      icon.setTooltip(formatTrayTooltip());

      final menu = Menu.create();
      if (menu != null) {
        final l10n = lookupAppL10n(_locale);
        _menu = menu;
        _openItem = MenuItem.createWithLabelAndType(
          l10n.trayOpen,
          MenuItemType.normal,
        );
        _unreadItem = MenuItem.createWithLabelAndType(
          l10n.trayUnread(_unreadCount),
          MenuItemType.normal,
        );
        _scheduleItem = MenuItem.createWithLabelAndType(
          l10n.traySchedule,
          MenuItemType.normal,
        );
        _inboxItem = MenuItem.createWithLabelAndType(
          l10n.trayInbox,
          MenuItemType.normal,
        );
        _settingsItem = MenuItem.createWithLabelAndType(
          l10n.traySettings,
          MenuItemType.normal,
        );
        _quitItem = MenuItem.createWithLabelAndType(
          l10n.trayQuit,
          MenuItemType.normal,
        );

        menu.addItem(_openItem);
        menu.addItem(_unreadItem);
        menu.addSeparator();
        menu.addItem(_scheduleItem);
        menu.addItem(_inboxItem);
        menu.addItem(_settingsItem);
        menu.addSeparator();
        menu.addItem(_quitItem);
        icon.setContextMenu(menu);
        icon.setContextMenuTrigger(
          _isMacOs
              ? ContextMenuTrigger.clicked
              : ContextMenuTrigger.rightClicked,
        );

        _bindMenuItem(_openItem, TrayMenuAction.open);
        _bindMenuItem(_unreadItem, TrayMenuAction.unread);
        _bindMenuItem(_scheduleItem, TrayMenuAction.schedule);
        _bindMenuItem(_inboxItem, TrayMenuAction.inbox);
        _bindMenuItem(_settingsItem, TrayMenuAction.settings);
        _bindMenuItem(_quitItem, TrayMenuAction.quit);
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
      _initialized = true;

      if (!_attachMainWindowCloseListener()) {
        unawaited(_retryAttachMainWindow());
      } else if (_startMinimized) {
        _mainWindow?.hide();
      }
    } catch (_) {
      await dispose();
    }
  }

  void setMinimizeToTray(bool enabled) {
    _minimizeToTray = enabled;
  }

  void updateUnreadCount(int count) {
    _unreadCount = count < 0 ? 0 : count;
    if (!_initialized) return;
    try {
      final l10n = lookupAppL10n(_locale);
      _unreadItem?.label = l10n.trayUnread(_unreadCount);
      if (_isMacOs) {
        _trayIcon?.setTitle(
          formatMacOsTrayTitle(
            unreadCount: _unreadCount,
            hasIconImage: _hasTrayIconImage,
          ),
        );
      }
      _trayIcon?.setTooltip(formatTrayTooltip());
    } catch (_) {}
  }

  void showMainWindow() {
    _isWindowHidden = false;
    if (!isSupportedPlatform) return;
    try {
      final win = _resolveMainWindow();
      win?.restore();
      win?.show();
      win?.focus();
    } catch (_) {}
  }

  Future<void> setAutostartEnabled(bool enabled) =>
      _autostart.setEnabled(enabled);

  Future<void> quitApp() async {
    if (_quitting) return;
    _quitting = true;
    _forceQuitting = true;
    final win = _resolveMainWindow();
    await dispose();
    if (!isSupportedPlatform) {
      return;
    }

    var closeRequested = false;
    try {
      final customCloser = _closeMainWindow;
      if (customCloser != null) {
        closeRequested = customCloser();
      } else if (win != null) {
        closeRequested = win.close();
      }
    } catch (_) {}

    if (_isMacOs || !closeRequested) {
      _exitProcess(0);
      return;
    }

    _quitFallbackTimer?.cancel();
    _quitFallbackTimer = Timer(_quitFallbackDelay, () => _exitProcess(0));
  }

  Future<void> dispose() async {
    _quitFallbackTimer?.cancel();
    _quitFallbackTimer = null;
    _initialized = false;
    try {
      if (_windowListener != null && _mainWindow != null) {
        _mainWindow!.removeListener(_windowListener!);
      }
    } catch (_) {}
    _windowListener = null;
    _mainWindow = null;

    try {
      if (_trayListener != null && _trayIcon != null) {
        _trayIcon!.removeListener(_trayListener!);
      }
    } catch (_) {}
    _trayListener = null;

    for (final (item, listenerId) in List<(MenuItem, ListenerId)>.of(
      _itemListeners,
    )) {
      try {
        item.removeListener(listenerId);
      } catch (_) {}
    }
    _itemListeners.clear();

    for (final item in <MenuItem?>[
      _openItem,
      _unreadItem,
      _scheduleItem,
      _inboxItem,
      _settingsItem,
      _quitItem,
    ]) {
      try {
        item?.dispose();
      } catch (_) {}
    }
    _openItem = null;
    _unreadItem = null;
    _scheduleItem = null;
    _inboxItem = null;
    _settingsItem = null;
    _quitItem = null;

    try {
      _menu?.dispose();
    } catch (_) {}
    _menu = null;

    try {
      _trayIcon?.setVisible(false);
      _trayIcon?.dispose();
    } catch (_) {}
    _trayIcon = null;

    try {
      _trayImage?.dispose();
    } catch (_) {}
    _trayImage = null;
  }
}
