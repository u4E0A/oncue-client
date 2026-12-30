import 'dart:async';

import 'package:app_links/app_links.dart';

import '../config/app_build_flags.dart';

sealed class ParsedDeepLink {
  const ParsedDeepLink();
}

final class BillingResultDeepLink extends ParsedDeepLink {
  const BillingResultDeepLink({this.orderId, this.result});

  final String? orderId;
  final String? result;
}

final class RouteDeepLink extends ParsedDeepLink {
  const RouteDeepLink(this.routePath);

  final String routePath;
}

final class ResetPasswordDeepLink extends ParsedDeepLink {
  const ResetPasswordDeepLink(this.token);

  final String token;
}

final class InviteDeepLink extends ParsedDeepLink {
  const InviteDeepLink(this.code);

  final String code;
}

final class ScheduleDeepLink extends ParsedDeepLink {
  const ScheduleDeepLink({this.view, this.scopeId, this.weekOffset});

  final String? view;
  final String? scopeId;
  final int? weekOffset;
}

String? _sanitizeTaskRouteId(String raw) {
  final clean = raw.trim();
  if (clean.isEmpty ||
      clean == '.' ||
      clean == '..' ||
      clean.contains('/') ||
      clean.contains('\\') ||
      clean.contains('..')) {
    return null;
  }
  return Uri.encodeComponent(clean);
}

ParsedDeepLink? parseOnCueDeepLink(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  if (scheme == 'http' || scheme == 'https') {
    final qCode = uri.queryParameters['invite']?.trim() ?? '';
    if (qCode.isNotEmpty) {
      return InviteDeepLink(qCode);
    }
    final resetToken = uri.queryParameters['reset_token']?.trim() ?? '';
    if (resetToken.isNotEmpty) {
      return ResetPasswordDeepLink(resetToken);
    }
    final orderId =
        (uri.queryParameters['billing_order'] ??
                uri.queryParameters['order_id'] ??
                '')
            .trim();
    if (orderId.isNotEmpty) {
      final result =
          (uri.queryParameters['billing_result'] ??
                  uri.queryParameters['result'] ??
                  '')
              .trim();
      return BillingResultDeepLink(
        orderId: orderId,
        result: result.isEmpty ? null : result,
      );
    }
    final nav = uri.queryParameters['nav']?.trim() ?? '';
    if (nav == 'inbox' || nav == 'facts') {
      return RouteDeepLink('/$nav');
    }
    if (nav == 'orgs') {
      return const RouteDeepLink('/organizations');
    }
    if (nav.startsWith('team:')) {
      final sid = nav.substring(5).trim();
      if (sid.isNotEmpty) {
        return ScheduleDeepLink(scopeId: sid);
      }
    }
    final taskId = uri.queryParameters['task']?.trim() ?? '';
    if (taskId.isNotEmpty) {
      final encoded = _sanitizeTaskRouteId(taskId);
      if (encoded != null) {
        return RouteDeepLink('/tasks/$encoded');
      }
      return null;
    }
    final view = uri.queryParameters['view']?.trim() ?? '';
    final scope = uri.queryParameters['scope']?.trim() ?? '';
    final weekRaw = uri.queryParameters['week']?.trim() ?? '';
    if (view.isNotEmpty || scope.isNotEmpty || weekRaw.isNotEmpty) {
      final parsedWeek = weekRaw.isEmpty ? null : int.tryParse(weekRaw);
      return ScheduleDeepLink(
        view: view.isEmpty ? null : view,
        scopeId: scope.isEmpty ? null : scope,
        weekOffset: parsedWeek?.clamp(-52, 52),
      );
    }
    return null;
  }
  if (scheme != AppBuildFlags.deepLinkScheme) {
    return null;
  }
  final host = uri.host.toLowerCase();
  if (host == 'invite') {
    final code =
        (uri.queryParameters['code'] ??
                uri.queryParameters['invite'] ??
                (uri.pathSegments.isNotEmpty ? uri.pathSegments.first : ''))
            .trim();
    if (code.isNotEmpty) {
      return InviteDeepLink(code);
    }
    return null;
  }
  final qInvite = uri.queryParameters['invite']?.trim() ?? '';
  if (qInvite.isNotEmpty && host.isEmpty) {
    return InviteDeepLink(qInvite);
  }
  if (host == AppBuildFlags.billingDeepLinkHost) {
    final orderId =
        uri.queryParameters['order_id'] ?? uri.queryParameters['billing_order'];
    final result =
        uri.queryParameters['result'] ?? uri.queryParameters['billing_result'];
    return BillingResultDeepLink(
      orderId: orderId?.trim().isEmpty == true ? null : orderId?.trim(),
      result: result?.trim().isEmpty == true ? null : result?.trim(),
    );
  }
  if (host == 'reset-password' ||
      (host.isEmpty && uri.path.toLowerCase() == '/reset-password')) {
    final token = uri.queryParameters['token']?.trim() ?? '';
    return ResetPasswordDeepLink(token);
  }
  if (host == 'tasks' && uri.pathSegments.isNotEmpty) {
    final encoded = _sanitizeTaskRouteId(uri.pathSegments.first);
    return encoded == null ? null : RouteDeepLink('/tasks/$encoded');
  }
  if (host == 'inbox' ||
      host == 'facts' ||
      host == 'notifications' ||
      host == 'schedule' ||
      host == 'settings' ||
      host == 'organizations') {
    return RouteDeepLink('/$host');
  }
  return null;
}

abstract class DeepLinkSource {
  Future<Uri?> getInitialLink();
  Stream<Uri> get uriLinkStream;
}

class AppLinksDeepLinkSource implements DeepLinkSource {
  AppLinksDeepLinkSource([AppLinks? appLinks])
    : _appLinks = appLinks ?? AppLinks();

  final AppLinks _appLinks;

  @override
  Future<Uri?> getInitialLink() => _appLinks.getInitialLink();

  @override
  Stream<Uri> get uriLinkStream => _appLinks.uriLinkStream;
}

/// Listens for cold-start and foreground incoming `oncue://` URIs and forwards
/// parsed intents to the billing / navigation callbacks.
class DeepLinkHandler {
  DeepLinkHandler({DeepLinkSource? source})
    : _source = source ?? AppLinksDeepLinkSource();

  final DeepLinkSource _source;
  StreamSubscription<Uri>? _sub;

  Future<void> start(void Function(ParsedDeepLink link) onLink) async {
    try {
      final initial = await _source.getInitialLink();
      if (initial != null) {
        final parsed = parseOnCueDeepLink(initial);
        if (parsed != null) onLink(parsed);
      }
    } catch (_) {}

    await _sub?.cancel();
    _sub = _source.uriLinkStream.listen((uri) {
      final parsed = parseOnCueDeepLink(uri);
      if (parsed != null) onLink(parsed);
    }, onError: (_) {});
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
