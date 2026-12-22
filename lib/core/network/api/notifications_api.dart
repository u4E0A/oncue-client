part of '../oncue_api_client.dart';

mixin _NotificationsApiMixin on _OnCueApiBase {
  Future<NotificationsResponse> listNotifications({
    NotificationCategory? category,
    bool unreadOnly = false,
    int limit = 50,
    int offset = 0,
  }) async {
    final json = await _http.getJson(
      '/api/v1/me/notifications',
      queryParameters: <String, dynamic>{
        if (category != null) 'category': category.apiValue,
        if (unreadOnly) 'unread_only': true,
        'limit': limit,
        'offset': offset,
      },
    );
    return NotificationsResponse.fromJson(json);
  }

  Future<int> markNotificationRead(String notifId) async {
    final json = await _http.postJson(
      '/api/v1/me/notifications/${Uri.encodeComponent(notifId)}/read',
    );
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<int> markAllNotificationsRead({NotificationCategory? category}) async {
    final json = await _http.postJson(
      '/api/v1/me/notifications/read-all',
      data: <String, dynamic>{'category': category?.apiValue},
    );
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }
}
