import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/config/app_build_flags.dart';
import 'package:oncue_client/core/l10n/api_problem_localizer.dart';
import 'package:oncue_client/core/l10n/app_locale.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/api_problem.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/features/billing/qr_code_widget.dart';

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> captured = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    captured.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, dynamic> json, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(json),
    status,
    headers: const <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  group('Billing models & helpers', () {
    test('formats minor units without rounding or losing leading zeros', () {
      const currencies = [
        BillingCurrency(code: 'TEST', symbol: 'T', name: 'Test', minorUnit: 4),
        BillingCurrency(code: 'JPY', symbol: '¥', name: '日元', minorUnit: 0),
      ];
      expect(formatBillingPrice(9007199254740990, 'CNY'), '¥90071992547409.90');
      expect(formatBillingPrice(1, 'usd'), r'$0.01');
      expect(formatBillingPrice(7, 'TEST', currencies), 'T0.0007');
      expect(
        formatBillingPrice(9007199254740993, 'JPY', currencies),
        '¥9007199254740993',
      );
    });

    test(
      'roundtrips BillingPlansResponse and resolves multi-currency prices',
      () {
        final raw = <String, dynamic>{
          'default_currency': 'CNY',
          'enabled_currencies': [
            {'code': 'CNY', 'symbol': '¥', 'name': '人民币', 'minor_unit': 2},
            {'code': 'USD', 'symbol': '\$', 'name': '美元', 'minor_unit': 2},
            {'code': 'JPY', 'symbol': '¥', 'name': '日元', 'minor_unit': 0},
          ],
          'enforcement_enabled': true,
          'plans': [
            {
              'plan_id': 'pro',
              'tier': 'pro',
              'display_name': 'Pro 团队版',
              'description': '适合高频协作团队',
              'currency': 'CNY',
              'monthly_price_cents': 4900,
              'yearly_price_cents': 49000,
              'pricing_overrides': {
                'USD': {'monthly_price_cents': 700, 'yearly_price_cents': 7000},
              },
              'features': ['每日 200 次 AI 编排', '50 人工作区'],
            },
          ],
          'channels': [
            {
              'channel_id': 'wechat_pay',
              'display_name': '微信支付',
              'environment': 'production',
              'supported_currencies': ['CNY'],
              'checkout_mode': 'qrcode',
            },
            {
              'channel_id': 'stripe',
              'display_name': 'Stripe',
              'environment': 'sandbox',
              'supported_currencies': ['USD', 'CNY'],
              'checkout_mode': 'redirect',
            },
          ],
        };

        final res = BillingPlansResponse.fromJson(raw);
        expect(res.enforcementEnabled, isTrue);
        expect(res.plans.single.planId, 'pro');
        expect(res.channels.length, 2);

        final cnyMonth = resolvePlanPriceCents(
          res.plans.single,
          'monthly',
          'CNY',
        );
        expect(cnyMonth.supported, isTrue);
        expect(cnyMonth.cents, 4900);
        expect(
          formatBillingPrice(cnyMonth.cents!, 'CNY', res.enabledCurrencies),
          '¥49.00',
        );

        final usdYear = resolvePlanPriceCents(
          res.plans.single,
          'yearly',
          'USD',
        );
        expect(usdYear.supported, isTrue);
        expect(usdYear.cents, 7000);
        expect(
          formatBillingPrice(usdYear.cents!, 'USD', res.enabledCurrencies),
          '\$70.00',
        );

        final jpyMissing = resolvePlanPriceCents(
          res.plans.single,
          'monthly',
          'JPY',
        );
        expect(jpyMissing.supported, isFalse);
        expect(formatBillingPrice(1200, 'JPY', res.enabledCurrencies), '¥1200');
      },
    );

    test('ParsedSvgQrMatrix decodes backend inline SVG data URI', () {
      const svg =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 29 29" '
          'width="240" height="240" shape-rendering="crispEdges">'
          '<rect width="29" height="29" fill="#FFFFFF"/>'
          '<path d="M4 4h7v1h-7zM4 5h1v1h-1zM10 5h1v1h-1z" fill="#0F172A"/>'
          '</svg>';
      final dataUri =
          'data:image/svg+xml;base64,${base64Encode(utf8.encode(svg))}';

      final parsed = ParsedSvgQrMatrix.tryParseDataUri(dataUri);
      expect(parsed, isNotNull);
      expect(parsed!.viewBoxSize, 29);
      expect(parsed.rects.length, 3);
      expect(parsed.rects.first, const Rect.fromLTWH(4, 4, 7, 1));
    });
  });

  group('Billing error codes & API client', () {
    test(
      'classifies PLAN_LIMIT_EXCEEDED, AI_QUOTA_EXCEEDED and gateway errors',
      () {
        final zh = lookupAppL10n(const Locale('zh', 'CN'));
        final planErr = ApiProblemException.fromResponseData(
          status: 403,
          data: <String, dynamic>{
            'status': 403,
            'code': 'PLAN_LIMIT_EXCEEDED',
            'detail': '当前工作区成员数已达免费档上限（5人）。',
          },
        );
        expect(planErr.isPlanLimitExceeded, isTrue);
        expect(planErr.isQuotaOrPlanError, isTrue);
        expect(localizeApiProblem(planErr, zh), '当前工作区成员数已达免费档上限（5人）。');

        final aiErr = ApiProblemException.fromResponseData(
          status: 429,
          data: <String, dynamic>{
            'status': 429,
            'code': 'AI_QUOTA_EXCEEDED',
            'detail': '',
          },
        );
        expect(aiErr.isAiQuotaExceeded, isTrue);
        expect(aiErr.isQuotaOrPlanError, isTrue);
        expect(localizeApiProblem(aiErr, zh), contains('AI 额度已用完'));

        for (final code in const <String>[
          'BILLING_CONFIG_ERROR',
          'PAYMENT_CHANNEL_DISABLED',
          'PAYMENT_GATEWAY_ERROR',
          'CURRENCY_MISMATCH',
          'BILLING_NOT_FOUND',
        ]) {
          final err = ApiProblemException(
            status: 400,
            code: code,
            title: code,
            detail: '',
          );
          final msg = localizeApiProblem(err, zh);
          expect(msg.isNotEmpty, isTrue);
          expect(msg, isNot(equals('请求失败（400）')));
        }
      },
    );

    test(
      'OnCueApiClient.billingCheckout sends explicit Idempotency-Key',
      () async {
        final dio = Dio();
        final adapter = _FakeHttpClientAdapter((opts) async {
          if (opts.path == '/api/v1/billing/checkout') {
            return _jsonBody(<String, dynamic>{
              'order_id': 'ord_123',
              'session_id': 'sess_123',
              'channel': 'wechat_pay',
              'checkout_mode': 'qrcode',
              'checkout_url': 'weixin://wxpay/bizpayurl?pr=abc',
              'qr_code_url': 'data:image/svg+xml;base64,abc',
              'expires_at': DateTime.utc(2026, 12, 3, 12, 0).toIso8601String(),
            });
          }
          return _jsonBody(<String, dynamic>{}, status: 404);
        });
        dio.httpClientAdapter = adapter;

        final http = OnCueHttpClient(
          baseUrl: 'https://oncue.example.com',
          tokenProvider: () async => 'tok_1',
          dioOverride: dio,
        );
        final api = OnCueApiClient(http);

        final res = await api.billingCheckout(
          planId: 'pro',
          billingCycle: 'yearly',
          paymentChannel: 'wechat_pay',
          currency: 'CNY',
          idempotencyKey: 'idem_fixed_key_1',
        );
        expect(res.orderId, 'ord_123');
        expect(res.checkoutMode, 'qrcode');
        expect(
          adapter.captured.single.headers['Idempotency-Key'],
          'idem_fixed_key_1',
        );
        expect(
          adapter.captured.single.headers['Authorization'],
          'Bearer tok_1',
        );
        final body = adapter.captured.single.data as Map<String, dynamic>;
        expect(body.containsKey('success_url'), isFalse);
        expect(body.containsKey('cancel_url'), isFalse);
      },
    );

    test('billingTierRank and isDowngradeBlockedByActiveSubscription guard active higher tiers', () {
      expect(billingTierRank('free'), 0);
      expect(billingTierRank('pro'), 1);
      expect(billingTierRank('unlimited'), 2);

      final now = DateTime.utc(2026, 12, 4, 12, 0);
      const proPlan = BillingPlan(
        planId: 'pro',
        tier: 'pro',
        displayName: 'Pro',
      );
      const teamPlan = BillingPlan(
        planId: 'team',
        tier: 'unlimited',
        displayName: 'Team',
      );

      final activeTeam = BillingSubscriptionSummary(
        planId: 'team',
        planTier: 'unlimited',
        status: 'active',
        currentPeriodEnd: now.add(const Duration(days: 10)),
      );
      expect(
        isDowngradeBlockedByActiveSubscription(
          subscription: activeTeam,
          targetPlan: proPlan,
          now: now,
        ),
        isTrue,
      );
      expect(
        isDowngradeBlockedByActiveSubscription(
          subscription: activeTeam,
          targetPlan: teamPlan,
          now: now,
        ),
        isFalse,
      );

      final expiredTeam = BillingSubscriptionSummary(
        planId: 'team',
        planTier: 'unlimited',
        status: 'active',
        currentPeriodEnd: now.subtract(const Duration(minutes: 1)),
      );
      expect(
        isDowngradeBlockedByActiveSubscription(
          subscription: expiredTeam,
          targetPlan: proPlan,
          now: now,
        ),
        isFalse,
      );
    });

    test('AppBuildFlags defaults external checkout on Android/desktop and read-only on iOS', () {
      expect(
        AppBuildFlags.isInAppExternalCheckoutEnabled(
          platformOverride: TargetPlatform.android,
        ),
        isTrue,
      );
      expect(
        AppBuildFlags.isInAppExternalCheckoutEnabled(
          platformOverride: TargetPlatform.windows,
        ),
        isTrue,
      );
      expect(
        AppBuildFlags.isInAppExternalCheckoutEnabled(
          platformOverride: TargetPlatform.iOS,
        ),
        isFalse,
      );
      expect(AppBuildFlags.defaultServerConfig(), isNull);
      expect(
        AppBuildFlags.defaultServerConfig(urlOverride: 'ftp://invalid.example'),
        isNull,
      );
      final normalized = AppBuildFlags.defaultServerConfig(
        urlOverride: 'https://cloud.oncue.example/',
        nameOverride: '  OnCue Cloud  ',
      );
      expect(normalized, isNotNull);
      expect(normalized!.url, 'https://cloud.oncue.example');
      expect(normalized.name, 'OnCue Cloud');
      expect(
        AppBuildFlags.defaultServerConfig(urlOverride: 'http://127.0.0.1:8000')
            ?.name,
        'OnCue Cloud',
      );
    });

    test('Capabilities.fromJson decodes live backend map-shaped plugins and commercial metadata', () {
      final caps = Capabilities.fromJson(<String, dynamic>{
        'api_version': 'v1',
        'server_version': '0.1.0',
        'initialized': false,
        'registration_open': true,
        'registration_mode': 'open',
        'plugins': <String, dynamic>{
          'channels': <String>['web_sim'],
          'llm_providers': <String>['openai_compatible'],
          'calendars': <String>[],
          'commercial_extensions': <String>['billing'],
        },
        'commercial': <String, dynamic>{
          'edition': 'commercial',
          'billing_enabled': true,
          'extensions': <Map<String, dynamic>>[
            <String, dynamic>{
              'extension_id': 'example-billing',
              'display_name': 'OnCue 商业计费与支付网关',
              'version': '0.1.0',
              'admin_panels': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'billing',
                  'label': '计费与支付',
                  'path': '/admin#billing',
                },
              ],
            },
          ],
        },
      });
      expect(caps.initialized, isFalse);
      expect(caps.commercial?.billingEnabled, isTrue);
      expect(caps.plugins['commercial_extensions'], <String>['billing']);
      expect(caps.plugins['channels'], <String>['web_sim']);
    });

    test('Capabilities limits decodes ingest_chunk_size and BillingOrderItem decodes refunded_amount_cents', () {
      final caps = Capabilities.fromJson(<String, dynamic>{
        'api_version': 'v1',
        'server_version': '0.2.0',
        'initialized': true,
        'limits': <String, dynamic>{
          'max_ingest_chars': 24000,
          'ingest_chunk_size': 6000,
          'max_ingest_chunks': 4,
          'max_upload_bytes': 10485760,
          'max_attachments_per_task': 10,
        },
      });
      expect(caps.limits?.maxIngestChars, 24000);
      expect(caps.limits?.ingestChunkSize, 6000);
      expect(caps.limits?.maxIngestChunks, 4);

      final order = BillingOrderItem.fromJson(<String, dynamic>{
        'order_id': 'ord_refund_1',
        'user_id': 'u_1',
        'plan_id': 'pro',
        'plan_name_snapshot': 'Pro 团队版',
        'billing_cycle': 'monthly',
        'channel_id': 'stripe',
        'amount_cents': 4900,
        'refunded_amount_cents': 1500,
        'currency': 'CNY',
        'status': 'partially_refunded',
      });
      expect(order.amountCents, 4900);
      expect(order.refundedAmountCents, 1500);
      expect(order.status, 'partially_refunded');
    });
  });
}
