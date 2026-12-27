import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../auth/auth_controller.dart';

final isBillingEnabledProvider = Provider<bool>((ref) {
  return ref.watch(
    authControllerProvider.select(
      (s) => s.capabilities?.commercial?.billingEnabled == true,
    ),
  );
});

final isSubscriptionManagementEnabledProvider = Provider<bool>((ref) {
  return ref.watch(
    authControllerProvider.select(
      (s) =>
          s.capabilities?.commercial?.billingEnabled == true &&
          s.capabilities?.commercial?.subscriptionManagement == true,
    ),
  );
});

final isCheckoutEnabledProvider = Provider<bool>((ref) {
  return ref.watch(
    authControllerProvider.select(
      (s) =>
          s.capabilities?.commercial?.billingEnabled == true &&
          s.capabilities?.commercial?.subscriptionManagement == true &&
          s.capabilities?.commercial?.checkoutEnabled == true,
    ),
  );
});

typedef BillingSubjectKey = ({String type, String? orgId});

class SelectedBillingSubjectNotifier extends Notifier<BillingSubjectKey> {
  @override
  BillingSubjectKey build() {
    ref.watch(authControllerProvider.select((s) => s.user?.userId));
    ref.watch(instanceRegistryProvider.select((s) => s.activeInstanceId));
    return (type: 'user', orgId: null);
  }

  void selectPersonal() => state = (type: 'user', orgId: null);
  void selectOrganization(String orgId) =>
      state = (type: 'organization', orgId: orgId);
}

final selectedBillingSubjectProvider =
    NotifierProvider<SelectedBillingSubjectNotifier, BillingSubjectKey>(
      SelectedBillingSubjectNotifier.new,
    );

final billingSummaryProvider = FutureProvider<BillingUserSummary?>((ref) async {
  final isAuthenticated = ref.watch(
    authControllerProvider.select((s) => s.isAuthenticated),
  );
  final billingEnabled = ref.watch(isBillingEnabledProvider);
  final api = ref.watch(apiClientProvider);
  final subject = ref.watch(selectedBillingSubjectProvider);
  if (!isAuthenticated || !billingEnabled || api == null) {
    return null;
  }
  if (subject.type == 'organization' &&
      subject.orgId != null &&
      subject.orgId!.isNotEmpty) {
    return api.billingOrganization(subject.orgId!);
  }
  return api.billingMe();
});

typedef BillingPlansQuery = ({String? currency, String subjectType});

final billingPlansProvider =
    FutureProvider.family<BillingPlansResponse?, BillingPlansQuery>((
      ref,
      query,
    ) async {
      final isAuthenticated = ref.watch(
        authControllerProvider.select((s) => s.isAuthenticated),
      );
      final subMgmtEnabled = ref.watch(isSubscriptionManagementEnabledProvider);
      final api = ref.watch(apiClientProvider);
      if (!isAuthenticated || !subMgmtEnabled || api == null) {
        return null;
      }
      return api.billingPlans(
        currency: query.currency,
        subjectType: query.subjectType,
      );
    });

class BillingUpdateBannerNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void show(String message) => state = message;

  void clear() => state = null;
}

final billingUpdateBannerProvider =
    NotifierProvider<BillingUpdateBannerNotifier, String?>(
      BillingUpdateBannerNotifier.new,
    );

class ActiveCheckoutState {
  const ActiveCheckoutState({
    required this.orderId,
    required this.subjectType,
    this.subjectId,
    required this.planName,
    required this.amountLabel,
    required this.channelId,
    required this.response,
    this.orderStatus = 'pending',
    this.fulfillmentStatus = 'pending',
    this.deferredConflict = false,
    this.conflictMessage,
    this.paid = false,
    this.checking = false,
    this.statusMessage,
  });

  final String orderId;
  final String subjectType;
  final String? subjectId;
  final String planName;
  final String amountLabel;
  final String channelId;
  final BillingCheckoutResponse response;
  final String orderStatus;
  final String fulfillmentStatus;
  final bool deferredConflict;
  final String? conflictMessage;
  final bool paid;
  final bool checking;
  final String? statusMessage;

  bool get isTerminal =>
      paid ||
      deferredConflict ||
      orderStatus == 'paid' ||
      orderStatus == 'expired' ||
      orderStatus == 'failed' ||
      orderStatus == 'canceled' ||
      orderStatus == 'refunded';

  ActiveCheckoutState copyWith({
    String? orderStatus,
    String? fulfillmentStatus,
    bool? deferredConflict,
    String? conflictMessage,
    bool? paid,
    bool? checking,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return ActiveCheckoutState(
      orderId: orderId,
      subjectType: subjectType,
      subjectId: subjectId,
      planName: planName,
      amountLabel: amountLabel,
      channelId: channelId,
      response: response,
      orderStatus: orderStatus ?? this.orderStatus,
      fulfillmentStatus: fulfillmentStatus ?? this.fulfillmentStatus,
      deferredConflict: deferredConflict ?? this.deferredConflict,
      conflictMessage: conflictMessage ?? this.conflictMessage,
      paid: paid ?? this.paid,
      checking: checking ?? this.checking,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}

class ActiveCheckoutNotifier extends Notifier<ActiveCheckoutState?> {
  Timer? _pollTimer;
  int _generation = 0;

  @override
  ActiveCheckoutState? build() {
    ref.watch(isBillingEnabledProvider);
    ref.watch(authControllerProvider.select((auth) => auth.user?.userId));
    ref.watch(selectedBillingSubjectProvider);
    ref.watch(instanceRegistryProvider.select((s) => s.activeInstanceId));
    ref.watch(apiClientProvider);
    ref.onDispose(() {
      _generation++;
      _pollTimer?.cancel();
      _pollTimer = null;
    });
    return null;
  }

  bool startCheckout({
    required String subjectType,
    String? subjectId,
    String? expectedInstanceId,
    required String planName,
    required String amountLabel,
    required BillingCheckoutResponse response,
  }) {
    if (!ref.read(isBillingEnabledProvider)) return false;
    final curSubject = ref.read(selectedBillingSubjectProvider);
    if (curSubject.type != subjectType || curSubject.orgId != subjectId) {
      return false;
    }
    if (expectedInstanceId != null &&
        ref.read(instanceRegistryProvider).activeInstanceId !=
            expectedInstanceId) {
      return false;
    }
    _generation++;
    _pollTimer?.cancel();
    state = ActiveCheckoutState(
      orderId: response.orderId,
      subjectType: subjectType,
      subjectId: subjectId,
      planName: planName,
      amountLabel: amountLabel,
      channelId: response.channel,
      response: response,
      orderStatus: 'pending',
      fulfillmentStatus: 'pending',
      deferredConflict: false,
      paid: false,
    );
    _pollTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => unawaited(checkOrderNow()),
    );
    return true;
  }

  Future<void> checkOrderNow({
    bool manual = false,
    String? orderIdOverride,
  }) async {
    if (!ref.read(isBillingEnabledProvider)) return;
    final generation = _generation;
    final targetOrderId = orderIdOverride ?? state?.orderId;
    if (targetOrderId == null || targetOrderId.isEmpty) return;
    final api = ref.read(apiClientProvider);
    if (api == null) return;

    if (state != null && state!.orderId == targetOrderId && manual) {
      state = state!.copyWith(checking: true, clearStatusMessage: true);
    }

    try {
      final order = await api.billingOrder(targetOrderId);
      if (generation != _generation || order.orderId != targetOrderId) return;
      final current = state;
      if (current != null && current.orderId == targetOrderId) {
        final l10n = ref.read(appL10nProvider);
        final isDeferred = order.deferredConflict;
        final paid = order.status == 'paid' && !isDeferred;
        final next = current.copyWith(
          orderStatus: order.status,
          fulfillmentStatus: order.fulfillmentStatus,
          deferredConflict: isDeferred,
          conflictMessage: order.conflictMessage,
          paid: paid,
          checking: false,
          statusMessage: isDeferred
              ? (order.conflictMessage?.isNotEmpty == true
                    ? order.conflictMessage!
                    : l10n.billingOrderDeferredConflictMsg)
              : (paid
                    ? l10n.billingOrderPaidMsg
                    : l10n.billingOrderStatusMsg(
                        localizedOrderStatusLabel(order.status, l10n),
                      )),
          clearStatusMessage: !manual && order.status == 'pending',
        );
        if (next.isTerminal) {
          _generation++;
          _pollTimer?.cancel();
          _pollTimer = null;
        }
        state = next;
      }
      if (order.status == 'paid' || order.status == 'refunded') {
        await _refreshAfterBillingChange();
      }
    } on ApiProblemException catch (e) {
      if (generation != _generation) return;
      final current = state;
      if (current != null && current.orderId == targetOrderId && manual) {
        state = current.copyWith(
          checking: false,
          statusMessage: localizeApiProblem(e, ref.read(appL10nProvider)),
        );
      }
    } catch (_) {
      if (generation != _generation) return;
      final current = state;
      if (current != null && current.orderId == targetOrderId && manual) {
        state = current.copyWith(
          checking: false,
          statusMessage: ref.read(appL10nProvider).billingOrderCheckFailed,
        );
      }
    }
  }

  Future<void> markUpdatedFromSse({String? orderId}) async {
    if (!ref.read(isBillingEnabledProvider)) return;
    final current = state;
    if (current != null &&
        (orderId == null || orderId.isEmpty || orderId == current.orderId)) {
      final generation = _generation;
      await checkOrderNow();
      if (generation != _generation) return;
    }
    await _refreshAfterBillingChange();
  }

  Future<void> _refreshAfterBillingChange() async {
    final generation = _generation;
    await ref.read(authControllerProvider.notifier).refresh();
    if (generation != _generation) return;
    ref.invalidate(billingSummaryProvider);
    ref.invalidate(billingPlansProvider);
  }

  void clear() {
    _generation++;
    _pollTimer?.cancel();
    _pollTimer = null;
    state = null;
  }
}

final activeCheckoutProvider =
    NotifierProvider<ActiveCheckoutNotifier, ActiveCheckoutState?>(
      ActiveCheckoutNotifier.new,
    );
