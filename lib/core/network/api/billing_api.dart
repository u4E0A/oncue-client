part of '../oncue_api_client.dart';

mixin _BillingApiMixin on _OnCueApiBase {
  Future<BillingPlansResponse> billingPlans({String? currency}) async {
    final cleanCurrency = currency?.trim();
    final json = await _http.getJson(
      '/api/v1/billing/plans',
      queryParameters: <String, dynamic>{
        if (cleanCurrency != null && cleanCurrency.isNotEmpty)
          'currency': cleanCurrency,
      },
    );
    return BillingPlansResponse.fromJson(json);
  }

  Future<BillingUserSummary> billingMe() async {
    final json = await _http.getJson('/api/v1/billing/me');
    return BillingUserSummary.fromJson(json);
  }

  Future<BillingCheckoutResponse> billingCheckout({
    required String planId,
    required String billingCycle,
    String? paymentChannel,
    String? currency,
    String? successUrl,
    String? cancelUrl,
    String? idempotencyKey,
  }) async {
    final json = await _http.postJson(
      '/api/v1/billing/checkout',
      data: <String, dynamic>{
        'plan_id': planId,
        'billing_cycle': billingCycle,
        if (paymentChannel != null && paymentChannel.trim().isNotEmpty)
          'payment_channel': paymentChannel.trim(),
        if (currency != null && currency.trim().isNotEmpty)
          'currency': currency.trim(),
        if (successUrl != null && successUrl.trim().isNotEmpty)
          'success_url': successUrl.trim(),
        if (cancelUrl != null && cancelUrl.trim().isNotEmpty)
          'cancel_url': cancelUrl.trim(),
      },
      useIdempotency: true,
      idempotencyKey: idempotencyKey,
    );
    return BillingCheckoutResponse.fromJson(json);
  }

  Future<({List<BillingOrderItem> items, int total})> billingOrders({
    int limit = 30,
    int offset = 0,
  }) async {
    final json = await _http.getJson(
      '/api/v1/billing/orders',
      queryParameters: <String, dynamic>{'limit': limit, 'offset': offset},
    );
    final items = _decodeItems(json, BillingOrderItem.fromJson);
    final total = (json['total'] as num?)?.toInt() ?? items.length;
    return (items: items, total: total);
  }

  Future<BillingOrderItem> billingOrder(String orderId) async {
    final json = await _http.getJson(
      '/api/v1/billing/orders/${Uri.encodeComponent(orderId)}',
    );
    return BillingOrderItem.fromJson(json['order'] as Map<String, dynamic>);
  }
}
