import 'dart:ui';

import '../../l10n/generated/app_localizations.dart';
import '../network/api_problem.dart';
import '../utils/formatters.dart';
import 'app_locale.dart';

/// Formats retry wait seconds into a short, calm localized hint.
String localizeRetryAfterHint(int seconds, AppLocalizations l10n) {
  if (seconds < 60) return l10n.errRetryAfterSec(seconds);
  final mins = seconds ~/ 60;
  final rem = seconds % 60;
  if (rem == 0) return l10n.errRetryAfterMin(mins);
  return l10n.errRetryAfterMinSec(mins, rem);
}

/// Resolves an [ApiProblemException] into user-facing copy by preferring
/// machine `code` + `meta` over server `detail` (falling back to `detail` for
/// unknown codes or server-localized extension messages).
String localizeApiProblem(ApiProblemException error, AppLocalizations l10n) {
  final meta = error.meta;
  switch (error.code) {
    case 'VERSION_CONFLICT':
      return l10n.errVersionConflict;
    case 'HARD_LOCK_CONFLICT':
      return l10n.errHardLockConflict;
    case 'IDEMPOTENCY_CONFLICT':
      return l10n.errIdempotencyConflict;
    case 'RATE_LIMITED':
      final sec = error.effectiveRetryAfterSeconds;
      if (sec != null && sec > 0) {
        return l10n.errRateLimitedWait(localizeRetryAfterHint(sec, l10n));
      }
      return error.detail.trim().isNotEmpty
          ? error.detail.trim()
          : l10n.errRateLimited;
    case 'INPUT_TOO_LARGE':
      final maxChunks = meta['max_chunks'];
      if (maxChunks is num && maxChunks.toInt() > 0) {
        return l10n.errInputTooLargeChunks(maxChunks.toInt());
      }
      final maxChars = meta['max_chars'];
      if (maxChars is num && maxChars.toInt() > 0) {
        return l10n.errInputTooLargeChars(maxChars.toInt());
      }
      return error.detail.trim().isNotEmpty
          ? error.detail.trim()
          : l10n.errInputTooLarge;
    case 'REQUEST_TOO_LARGE':
      final maxBytes = meta['max_bytes'];
      if (maxBytes is num && maxBytes.toInt() > 0) {
        return l10n.errRequestTooLargeBytes(
          formatBytes(maxBytes.toInt(), trimExactMb: true),
        );
      }
      return l10n.errRequestTooLarge;
    case 'PARSER_FILE_TOO_LARGE':
      return l10n.errParserFileTooLarge;
    case 'ATTACHMENT_TOO_LARGE':
      final maxFileBytes = meta['max_file_bytes'];
      if (maxFileBytes is num && maxFileBytes.toInt() > 0) {
        return l10n.errAttachmentTooLargeBytes(
          formatBytes(maxFileBytes.toInt(), trimExactMb: true),
        );
      }
      return error.detail.trim().isNotEmpty
          ? error.detail.trim()
          : l10n.errAttachmentTooLarge;
    case 'LLM_NOT_CONFIGURED':
      return l10n.errLlmNotConfigured;
    case 'EMAIL_NOT_VERIFIED':
      return l10n.errEmailNotVerified;
    case 'PLAN_LIMIT_EXCEEDED':
      if (error.detail.trim().isNotEmpty) return error.detail.trim();
      return l10n.errPlanLimitExceeded;
    case 'AI_QUOTA_EXCEEDED':
      if (error.detail.trim().isNotEmpty) return error.detail.trim();
      return l10n.errAiQuotaExceeded;
    case 'BILLING_CONFIG_ERROR':
      return l10n.errBillingConfigError;
    case 'PAYMENT_CHANNEL_DISABLED':
      return l10n.errPaymentChannelDisabled;
    case 'PAYMENT_GATEWAY_ERROR':
      return l10n.errPaymentGatewayError;
    case 'CURRENCY_MISMATCH':
      return l10n.errCurrencyMismatch;
    case 'BILLING_NOT_FOUND':
      return l10n.errBillingNotFound;
    case 'BOT_SELF_APPROVAL_DENIED':
      return l10n.errBotSelfApprovalDenied;
    case 'COORDINATION_UNAVAILABLE':
      return l10n.errCoordinationUnavailable;
    case 'PASSWORD_CONFIRM_REQUIRED':
    case 'PASSWORD_CONFIRMATION_REQUIRED':
      return l10n.errPasswordConfirmationRequired;
    case 'PERSONAL_SCOPE_IMMUTABLE':
      return l10n.errPersonalScopeImmutable;
    case 'QUOTE_EXPIRED':
      return l10n.errQuoteExpired;
    case 'QUOTE_MISMATCH':
      return l10n.errQuoteMismatch;
    case 'QUOTA_DECREASE_ACK_REQUIRED':
      return l10n.errQuotaDecreaseAckRequired;
    case 'EXTERNAL_SUBSCRIPTION_ACTIVE':
      return l10n.errExternalSubscriptionActive;
    case 'NO_SERVER':
      return l10n.authNoServer;
    case 'NETWORK_TIMEOUT':
      return l10n.errNetworkTimeout;
    case 'NETWORK_UNREACHABLE':
      return l10n.errNetworkUnreachable;
    case 'TLS_CERTIFICATE_ERROR':
      return l10n.errTlsCertificate;
    case 'REQUEST_CANCELLED':
      return l10n.errRequestCancelled;
    case 'NETWORK_ERROR':
      return error.detail.trim().isNotEmpty
          ? error.detail.trim()
          : l10n.errNetworkError;
    case 'INVALID_REDIRECT':
      if (meta['reason'] == 'scheme') return l10n.errInvalidRedirectScheme;
      return l10n.errInvalidRedirectLocation;
    case 'HTTP_401':
      return l10n.errUnauthorized;
    case 'HTTP_403':
      return l10n.errForbidden;
    case 'HTTP_502':
    case 'HTTP_503':
    case 'HTTP_504':
      return l10n.errServiceUnavailable;
    default:
      if (error.detail.trim().isNotEmpty) return error.detail.trim();
      if (error.title.trim().isNotEmpty) return error.title.trim();
      return l10n.errHttpStatus(error.status);
  }
}

/// Converts any thrown error into safe localized copy without leaking internals.
String formatLocalizedError(
  Object error,
  AppLocalizations l10n, {
  String? fallback,
}) {
  if (error is ApiProblemException) {
    return localizeApiProblem(error, l10n);
  }
  return fallback ?? l10n.commonOperationFailed;
}

/// Localized dialog title for structured rate, payload, or quota errors.
String localizedApiProblemTitle(
  ApiProblemException error,
  AppLocalizations l10n, {
  required bool billingEnabled,
}) {
  if (error.isRateLimited) {
    return error.isPendingOrderLimit
        ? l10n.errDialogPendingOrdersTitle
        : l10n.errDialogRateLimitedTitle;
  }
  if (error.isPayloadTooLarge) {
    if (error.isAttachmentTooLarge) return l10n.errDialogAttachmentTitle;
    if (error.code == 'PARSER_FILE_TOO_LARGE') {
      return l10n.errDialogParserFileTitle;
    }
    if (error.code == 'INPUT_TOO_LARGE') return l10n.errDialogInputTitle;
    return l10n.errDialogRequestTitle;
  }
  if (error.isAiQuotaExceeded) return l10n.errDialogAiQuotaTitle;
  return switch (error.limitKind) {
    'max_attachment_bytes' =>
      billingEnabled
          ? l10n.errDialogPlanAttachmentTitle
          : l10n.errDialogServerAttachmentTitle,
    'max_storage_bytes' =>
      billingEnabled
          ? l10n.errDialogPlanStorageTitle
          : l10n.errDialogServerStorageTitle,
    'max_team_members' => l10n.errDialogMembersTitle,
    _ =>
      billingEnabled
          ? l10n.errDialogPlanGenericTitle
          : l10n.errDialogServerGenericTitle,
  };
}

String? buildQuotaUsageSummary(
  ApiProblemException error,
  AppLocalizations l10n,
) {
  final meta = error.meta;
  if (error.isAiQuotaExceeded) {
    final used = meta['used_today'];
    final limit = meta['daily_limit'];
    final requiredUnits = meta['required_units'];
    if (used is num && limit is num) {
      if (requiredUnits is num && requiredUnits.toInt() > 1) {
        return l10n.errUsageAiWithReq(
          used.toInt(),
          limit.toInt(),
          requiredUnits.toInt(),
        );
      }
      return l10n.errUsageAi(used.toInt(), limit.toInt());
    }
    return null;
  }
  switch (error.limitKind) {
    case 'max_storage_bytes':
      final used = meta['used_bytes'];
      final limit = meta['limit'];
      if (used is num && limit is num) {
        return l10n.errUsageStorage(
          formatBytes(used.toInt(), trimExactMb: true),
          formatBytes(limit.toInt(), trimExactMb: true),
        );
      }
    case 'max_attachment_bytes':
      final actual = meta['actual_bytes'];
      final limit = meta['limit'];
      if (actual is num && limit is num) {
        return l10n.errUsageAttachment(
          formatBytes(actual.toInt(), trimExactMb: true),
          formatBytes(limit.toInt(), trimExactMb: true),
        );
      }
    case 'max_team_members':
      final current = meta['current'];
      final limit = meta['limit'];
      if (current is num && limit is num) {
        return l10n.errUsageMembers(current.toInt(), limit.toInt());
      }
  }
  return null;
}

String? buildPayloadSizeSummary(
  ApiProblemException error,
  AppLocalizations l10n,
) {
  if (error.code == 'INPUT_TOO_LARGE') {
    final actualChunks = error.meta['actual_chunks'];
    final maxChunks = error.meta['max_chunks'];
    if (actualChunks is num &&
        actualChunks.toInt() > 0 &&
        maxChunks is num &&
        maxChunks.toInt() > 0) {
      return l10n.errPayloadChunks(actualChunks.toInt(), maxChunks.toInt());
    }
    final actualChars = error.meta['actual_chars'];
    final maxChars = error.meta['max_chars'];
    if (actualChars is num &&
        actualChars.toInt() > 0 &&
        maxChars is num &&
        maxChars.toInt() > 0) {
      return l10n.errPayloadChars(actualChars.toInt(), maxChars.toInt());
    }
    return null;
  }
  final actual = error.meta['actual_bytes'];
  final maxBytes = error.meta['max_file_bytes'] ?? error.meta['max_bytes'];
  if (actual is num &&
      actual.toInt() > 0 &&
      maxBytes is num &&
      maxBytes.toInt() > 0) {
    return l10n.errPayloadBytes(
      formatBytes(actual.toInt(), trimExactMb: true),
      formatBytes(maxBytes.toInt(), trimExactMb: true),
    );
  }
  return null;
}

String localizedOrderStatusLabel(String status, AppLocalizations l10n) {
  return switch (status) {
    'pending' => l10n.orderStatusPending,
    'paid' => l10n.orderStatusPaid,
    'deferred_conflict' => l10n.orderStatusDeferredConflict,
    'failed' => l10n.orderStatusFailed,
    'expired' => l10n.orderStatusExpired,
    'refunded' => l10n.orderStatusRefunded,
    'canceled' => l10n.orderStatusCanceled,
    _ => status,
  };
}

List<String> localizedQuickDeclineReasons(AppLocalizations l10n) => <String>[
  l10n.declineQuickReason1,
  l10n.declineQuickReason2,
  l10n.declineQuickReason3,
];

/// Convenience helper for translating an [ApiProblemException] with a [Locale].
String localizeApiProblemForLocale(ApiProblemException error, Locale locale) =>
    localizeApiProblem(error, lookupAppL10n(locale));
