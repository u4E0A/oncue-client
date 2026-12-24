import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/l10n/api_problem_localizer.dart';
import 'package:oncue_client/core/l10n/app_locale.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/api_problem.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/utils/date_utils.dart';

import '../../helpers/localized_test_app.dart';

class _CapturingAdapter implements HttpClientAdapter {
  final List<RequestOptions> captured = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured.add(options);
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      200,
      headers: const {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUpAll(ensureTestDateFormatting);

  group('ARB catalog parity & style lint', () {
    test('app_en.arb and app_zh.arb match keys and English omits CJK/fullwidth/ellipsis', () {
      final enMap = jsonDecode(
        File('lib/l10n/app_en.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final zhMap = jsonDecode(
        File('lib/l10n/app_zh.arb').readAsStringSync(),
      ) as Map<String, dynamic>;

      final enKeys = enMap.keys.where((k) => !k.startsWith('@')).toSet();
      final zhKeys = zhMap.keys.where((k) => !k.startsWith('@')).toSet();

      expect(zhKeys.difference(enKeys), isEmpty);
      expect(enKeys.difference(zhKeys), isEmpty);

      final forbiddenEn = RegExp(
        r'[\u4e00-\u9fff\u3000-\u303f\uff00-\uffef\u2026]',
      );
      final badKeys = <String>[];
      for (final key in enKeys) {
        if (key == 'languageChineseSimplified') continue;
        final val = enMap[key].toString();
        if (forbiddenEn.hasMatch(val)) {
          badKeys.add('$key: $val');
        }
      }
      expect(badKeys, isEmpty);
    });
  });

  group('Locale resolution & Accept-Language', () {
    test('resolvePlatformLocale matches ordered preference list and falls back to en', () {
      expect(
        resolvePlatformLocale(const [Locale('ja', 'JP'), Locale('zh', 'CN')]),
        const Locale('zh', 'CN'),
      );
      expect(
        resolvePlatformLocale(const [Locale('fr', 'FR')]),
        const Locale('en'),
      );
      expect(resolvePlatformLocale(const []), const Locale('en'));
      expect(
        resolvePlatformLocale(const [Locale('zh', 'TW')]),
        const Locale('zh', 'CN'),
      );
    });

    test('AppLocalePreference roundtrips storage values and resolves tags', () {
      expect(AppLocalePreference.fromStorage(null), AppLocalePreference.system);
      expect(AppLocalePreference.fromStorage('en-US'), AppLocalePreference.en);
      expect(
        AppLocalePreference.fromStorage('zh_CN'),
        AppLocalePreference.zhCN,
      );
      expect(AppLocalePreference.fromStorage('ja'), AppLocalePreference.system);

      expect(
        AppLocalePreference.en.resolve(const [Locale('zh', 'CN')]),
        const Locale('en'),
      );
      expect(
        AppLocalePreference.zhCN.resolve(const [Locale('en', 'US')]),
        const Locale('zh', 'CN'),
      );
      expect(toAcceptLanguageTag(const Locale('en')), 'en');
      expect(toAcceptLanguageTag(const Locale('zh', 'CN')), 'zh-CN');
      expect(isDefaultSiteSubtitle('团队协作与日程协调系统'), isTrue);
      expect(isDefaultSiteSubtitle('单人 / 团队统一排期工作台'), isTrue);
      expect(isDefaultSiteSubtitle('Team scheduling and coordination'), isTrue);
      expect(
        isDefaultSiteSubtitle('Team collaboration and schedule coordination'),
        isTrue,
      );
      expect(isDefaultSiteSubtitle('Acme Corp Ops'), isFalse);
    });

    test(
      'OnCueHttpClient sends Accept-Language header from provider',
      () async {
        var activeTag = 'en';
        final dio = Dio();
        final adapter = _CapturingAdapter();
        dio.httpClientAdapter = adapter;

        final client = OnCueHttpClient(
          baseUrl: 'https://oncue.example.com',
          tokenProvider: () async => null,
          localeTagProvider: () => activeTag,
          dioOverride: dio,
        );
        addTearDown(client.close);

        await client.getJson('/api/v1/capabilities');
        activeTag = 'zh-CN';
        await client.getJson('/api/v1/capabilities');

        expect(adapter.captured[0].headers['Accept-Language'], 'en');
        expect(adapter.captured[1].headers['Accept-Language'], 'zh-CN');
      },
    );
  });

  group('Bilingual domain adapters', () {
    const enLocale = Locale('en');
    const zhLocale = Locale('zh', 'CN');
    final en = lookupAppL10n(enLocale);
    final zh = lookupAppL10n(zhLocale);

    test('localizeApiProblem handles structured code+meta in en and zh-CN', () {
      const rate = ApiProblemException(
        status: 429,
        code: 'RATE_LIMITED',
        title: 'Rate limited',
        detail: '',
        retryAfterSeconds: 25,
      );
      expect(
        localizeApiProblem(rate, en),
        'Too many requests. Try again in 25s',
      );
      expect(localizeApiProblem(rate, zh), '操作过于频繁，请约 25 秒后再试');

      const redirect = ApiProblemException(
        status: 502,
        code: 'INVALID_REDIRECT',
        title: 'Bad redirect',
        detail: '',
        meta: {'reason': 'scheme'},
      );
      expect(localizeApiProblem(redirect, en), contains('unsupported scheme'));
      expect(localizeApiProblem(redirect, zh), contains('重定向协议无效'));
    });

    test(
      'DesktopTrayService.formatTrayTooltip switches cleanly on updateLocale',
      () {
        final tray = DesktopTrayService(
          platformOverride: TargetPlatform.windows,
          locale: enLocale,
        );
        expect(tray.formatTrayTooltip(), 'OnCue · Offline');
        tray.updateConnectionState(SseConnectionState.connected);
        expect(tray.formatTrayTooltip(), 'OnCue · Live');
        tray.updateUnreadCount(1);
        expect(tray.formatTrayTooltip(), 'OnCue · 1 unread notification');
        tray.updateUnreadCount(3);
        expect(tray.formatTrayTooltip(), 'OnCue · 3 unread notifications');

        tray.updateLocale(zhLocale);
        expect(tray.formatTrayTooltip(), 'OnCue · 3 条未读通知');
      },
    );

    test('computeReminderSchedule formats reminder bodies per locale with pluralization', () {
      final now = DateTime(2026, 12, 3, 9, 0);
      final tasks = [
        TaskCard(
          taskId: 't_rem',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.ready,
          title: 'Design sync',
          timeMode: TimeMode.exact,
          dueAt: DateTime(2026, 12, 3, 14, 0),
        ),
      ];

      final enPlans = computeReminderSchedule(
        tasks,
        now: now,
        dueSoonMinutes: 1,
        locale: enLocale,
      );
      expect(enPlans.single.body, 'Starts at Dec 3 Thu 14:00 (1 min reminder)');

      final zhPlans = computeReminderSchedule(
        tasks,
        now: now,
        dueSoonMinutes: 30,
        locale: zhLocale,
      );
      expect(zhPlans.single.body, '日程将在 12/3 周四 14:00 开始（提前 30 分钟提醒）');
    });

    test('formatDayHeading and formatShortDateTime follow Intl locale', () {
      final dt = DateTime(2026, 12, 22, 9, 5);
      final enHeading = formatDayHeading(
        '2026-12-22',
        now: DateTime(2026, 12, 22, 8, 0),
        locale: enLocale,
        l10n: en,
      );
      final zhHeading = formatDayHeading(
        '2026-12-22',
        now: DateTime(2026, 12, 22, 8, 0),
        locale: zhLocale,
        l10n: zh,
      );
      expect(enHeading.isToday, isTrue);
      expect(enHeading.title, startsWith('Today · '));
      expect(zhHeading.isToday, isTrue);
      expect(zhHeading.title, startsWith('今天 · '));

      expect(formatShortDateTime(dt, locale: enLocale), 'Dec 22 Tue 09:05');
      expect(formatShortDateTime(dt, locale: zhLocale), '12/22 周二 09:05');
      expect(formatShortDateTime(null, locale: enLocale, l10n: en), 'TBD');
      expect(formatShortDateTime(null, locale: zhLocale, l10n: zh), '待定');
    });
  });
}
