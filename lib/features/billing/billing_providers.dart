import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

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

final billingSummaryProvider = FutureProvider<BillingUserSummary?>((ref) async {
  final auth = ref.watch(authControllerProvider);
  final billingEnabled = ref.watch(isBillingEnabledProvider);
  final api = ref.watch(apiClientProvider);
  if (!auth.isAuthenticated || !billingEnabled || api == null) {
    return null;
  }
  return api.billingMe();
});

final billingPlansProvider =
    FutureProvider.family<BillingPlansResponse?, String?>((
      ref,
      currency,
    ) async {
      final auth = ref.watch(authControllerProvider);
      final billingEnabled = ref.watch(isBillingEnabledProvider);
      final api = ref.watch(apiClientProvider);
      if (!auth.isAuthenticated || !billingEnabled || api == null) {
        return null;
      }
      return api.billingPlans(currency: currency);
    });

final billingOrdersProvider = FutureProvider<List<BillingOrderItem>>((
  ref,
) async {
  final auth = ref.watch(authControllerProvider);
  final billingEnabled = ref.watch(isBillingEnabledProvider);
  final api = ref.watch(apiClientProvider);
  if (!auth.isAuthenticated || !billingEnabled || api == null) {
    return const <BillingOrderItem>[];
  }
  final res = await api.billingOrders(limit: 30);
  return res.items;
});

final billingUpdateBannerProvider = StateProvider<String?>((ref) => null);

class ActiveCheckoutState {
  const ActiveCheckoutState({
    required this.orderId,
    required this.planName,
    required this.amountLabel,
    required this.channelId,
    required this.response,
    this.orderStatus = 'pending',
    this.paid = false,
    this.checking = false,
    this.statusMessage,
  });

  final String orderId;
  final String planName;
  final String amountLabel;
  final String channelId;
  final BillingCheckoutResponse response;
  final String orderStatus;
  final bool paid;
  final bool checking;
  final String? statusMessage;

  bool get isTerminal =>
      paid ||
      orderStatus == 'paid' ||
      orderStatus == 'expired' ||
      orderStatus == 'failed' ||
      orderStatus == 'canceled' ||
      orderStatus == 'refunded';

  ActiveCheckoutState copyWith({
    String? orderStatus,
    bool? paid,
    bool? checking,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return ActiveCheckoutState(
      orderId: orderId,
      planName: planName,
      amountLabel: amountLabel,
      channelId: channelId,
      response: response,
      orderStatus: orderStatus ?? this.orderStatus,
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
    // A checkout only belongs to the authenticated account on this instance.
    ref.watch(isBillingEnabledProvider);
    ref.watch(authControllerProvider.select((auth) => auth.user?.userId));
    ref.watch(apiClientProvider);
    ref.onDispose(() {
      _generation++;
      _pollTimer?.cancel();
      _pollTimer = null;
    });
    return null;
  }

  void startCheckout({
    required String planName,
    required String amountLabel,
    required BillingCheckoutResponse response,
  }) {
    if (!ref.read(isBillingEnabledProvider)) return;
    _generation++;
    _pollTimer?.cancel();
    state = ActiveCheckoutState(
      orderId: response.orderId,
      planName: planName,
      amountLabel: amountLabel,
      channelId: response.channel,
      response: response,
      orderStatus: 'pending',
      paid: false,
    );
    _pollTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => unawaited(checkOrderNow()),
    );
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
        final paid = order.status == 'paid';
        final next = current.copyWith(
          orderStatus: order.status,
          paid: paid,
          checking: false,
          statusMessage: paid
              ? '支付成功，套餐已生效'
              : '当前订单状态：${orderStatusLabel(order.status)}',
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
        state = current.copyWith(checking: false, statusMessage: e.userMessage);
      }
    } catch (_) {
      if (generation != _generation) return;
      final current = state;
      if (current != null && current.orderId == targetOrderId && manual) {
        state = current.copyWith(
          checking: false,
          statusMessage: '查询订单状态失败，请稍后重试',
        );
      }
    }
  }

  Future<void> markUpdatedFromSse({String? orderId}) async {
    if (!ref.read(isBillingEnabledProvider)) return;
    // A subscription change can also be a refund or a manual adjustment.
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
    ref.invalidate(billingOrdersProvider);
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
