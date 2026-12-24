import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/l10n/app_locale.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/settings/reminder_settings_card.dart';
import 'package:oncue_client/features/shell/desktop_sidebar.dart';
import 'package:oncue_client/features/shell/shell_header_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _StaticAuth extends AuthController {
  _StaticAuth(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

void main() {
  setUpAll(ensureTestDateFormatting);

  const sampleUser = User(
    userId: 'u_1',
    username: 'shang',
    displayName: '刘上',
    email: 'shang@example.com',
    isInstanceAdmin: true,
    personalScopeId: 'personal/u_1',
    preferences: UserPreferences(dueSoonMinutes: 120),
  );

  const sampleScopes = [
    Scope(
      scopeId: 'personal/u_1',
      name: '个人空间',
      liaisonUserId: 'u_1',
      effectiveTier: 'PERSONAL',
      accentColor: '#7C3AED',
    ),
    Scope(
      scopeId: 'team_default',
      name: '默认工作区',
      liaisonUserId: 'u_1',
      effectiveTier: 'SHARED',
      accentColor: '#0E7490',
    ),
  ];

  testWidgets(
    'DesktopSidebar renders all nav items, workspaces, and account menu across active tabs without crashing',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final activeIdx in <int>[0, 1, 4]) {
        int? tappedBranch;
        String? tappedScope;

        await tester.pumpWidget(
          buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: Row(
                children: [
                  DesktopSidebar(
                    siteName: 'OnCue',
                    currentIdx: activeIdx,
                    scheduleCount: 3,
                    inboxCount: 2,
                    factsCount: 5,
                    unreadNotifs: 4,
                    scopes: sampleScopes,
                    scopeFilter: 'ALL',
                    isOfflineSession: false,
                    user: sampleUser,
                    billingEnabled: false,
                    themeMode: ThemeMode.system,
                    localePref: AppLocalePreference.system,
                    onSelectBranch: (idx) => tappedBranch = idx,
                    onCreateScope: () {},
                    onSelectScopeFilter: (id) => tappedScope = id,
                    onAccountAction: (_) {},
                    onSelectThemeMode: (_) {},
                    onSelectLocale: (_) {},
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('我的排期'), findsOneWidget);
        expect(find.text('待处理'), findsOneWidget);
        expect(find.text('项目资料'), findsOneWidget);
        expect(find.text('通知中心'), findsOneWidget);
        expect(find.text('设置'), findsOneWidget);
        expect(find.text('个人空间'), findsOneWidget);
        expect(find.text('默认工作区'), findsOneWidget);
        expect(find.text('刘上'), findsOneWidget);

        if (activeIdx == 1) {
          await tester.tap(find.text('我的排期'));
          await tester.pump();
          expect(tappedBranch, 0);

          await tester.tap(find.text('设置'));
          await tester.pump();
          expect(tappedBranch, 4);

          await tester.tap(find.text('默认工作区'));
          await tester.pump();
          expect(tappedScope, 'team_default');
        }
      }
    },
  );

  testWidgets(
    'DesktopShellHeader aligns search bar width/height, hides date on Settings, and opens 2-tab Help modal',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var notifTapped = false;
      var searchTapped = false;

      Widget buildHeader({required String title, required bool showDateStamp}) {
        return buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => DesktopShellHeader(
                title: title,
                headerSummary: showDateStamp ? '今日 2 项 · 1 项可执行' : null,
                showDateStamp: showDateStamp,
                sseState: SseConnectionState.connected,
                sseNotice: null,
                unreadNotifs: 3,
                isMac: false,
                availableWidth: 1048,
                onOpenSearch: () => searchTapped = true,
                onOpenNotifications: () => notifTapped = true,
                onReconnectSse: () {},
                onShowShortcutsHelp: () =>
                    showShortcutsHelpDialog(ctx, isMac: false),
              ),
            ),
          ),
        );
      }

      // Schedule header: shows compact MM/dd date badge.
      await tester.pumpWidget(buildHeader(title: '我的排期', showDateStamp: true));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('今天 · '), findsNothing);
      expect(find.text('今日 2 项 · 1 项可执行'), findsOneWidget);

      final searchFinder = find.byKey(const ValueKey('shell-search-btn'));
      final searchSize = tester.getSize(searchFinder);
      expect(searchSize.width, greaterThanOrEqualTo(180));
      expect(searchSize.height, greaterThanOrEqualTo(32));
      expect(find.text('搜索任务、资料或命令…'), findsOneWidget);
      expect(find.text('Ctrl+K'), findsOneWidget);

      await tester.tap(searchFinder);
      await tester.pump();
      expect(searchTapped, isTrue);

      final notifBtn = find.byKey(const ValueKey('shell-notifications-btn'));
      expect(find.text('3'), findsOneWidget);
      await tester.tap(notifBtn);
      await tester.pump();
      expect(notifTapped, isTrue);

      // Open Help (?) modal and verify both tabs.
      await tester.tap(find.byKey(const ValueKey('shell-help-btn')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('操作演示'), findsOneWidget);
      expect(find.text('键盘快捷键'), findsOneWidget);
      expect(find.text('点击周视图空白时段快速新建'), findsOneWidget);
      expect(find.text('锁定个人重要时段'), findsOneWidget);
      expect(find.text('协商改期 · 预览顺延影响'), findsOneWidget);
      expect(find.text('全局搜索任务、资料与快捷命令'), findsOneWidget);

      await tester.tap(find.text('键盘快捷键'));
      await tester.pumpAndSettle();
      expect(find.text('全局与导航'), findsOneWidget);
      expect(find.text('排期与操作'), findsOneWidget);
      expect(find.text('命令与搜索'), findsOneWidget);
      expect(find.text('仅看可执行'), findsOneWidget);

      // Dismiss modal cleanly.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Settings header: hides date stamp.
      await tester.pumpWidget(buildHeader(title: '设置', showDateStamp: false));
      await tester.pumpAndSettle();
      final todayRegex = RegExp(r'^\d{2}/\d{2}\s');
      expect(find.textContaining(todayRegex), findsNothing);
    },
  );

  testWidgets(
    'ReminderSettingsCard and LanguageSwitcherField use compact 13px typography without overflow',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_app_locale_v1': 'zh-CN',
      });
      final prefs = await SharedPreferences.getInstance();

      for (final size in const <Size>[Size(390, 844), Size(1280, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              authControllerProvider.overrideWith(
                () => _StaticAuth(
                  const AuthState(
                    status: AuthStatus.authenticated,
                    user: sampleUser,
                  ),
                ),
              ),
            ],
            child: buildLocalizedTestApp(
              theme: OnCueTheme.light(),
              home: const Scaffold(
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: ReminderSettingsCard(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('简体中文'), findsWidgets);
        final langText = tester.widget<Text>(find.text('简体中文').first);
        final langDropdown = tester.widget<DropdownButton<AppLocalePreference>>(
          find.byType(DropdownButton<AppLocalePreference>),
        );
        final theme = OnCueTheme.light();
        expect(theme.textTheme.titleMedium?.fontSize, lessThanOrEqualTo(14));
        expect(theme.textTheme.bodyLarge?.fontSize, lessThanOrEqualTo(14));
        expect(langDropdown.style?.fontSize, 13);
        expect(
          (langText.style?.fontSize ?? langDropdown.style?.fontSize)!,
          lessThanOrEqualTo(14),
        );
      }

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );
}
