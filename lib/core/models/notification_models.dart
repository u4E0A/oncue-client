import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_models.freezed.dart';
part 'notification_models.g.dart';

enum NotificationCategory {
  @JsonValue('schedule')
  schedule('schedule'),
  @JsonValue('platform')
  platform('platform'),
  @JsonValue('security')
  security('security');

  const NotificationCategory(this.apiValue);
  final String apiValue;
}

@freezed
abstract class UserNotificationItem with _$UserNotificationItem {
  const factory UserNotificationItem({
    @JsonKey(name: 'notif_id') required String notifId,
    required NotificationCategory category,
    required String kind,
    required String title,
    required String body,
    @Default(<String, dynamic>{}) Map<String, dynamic> detail,
    @JsonKey(name: 'action_type') String? actionType,
    @JsonKey(name: 'action_target_id') String? actionTargetId,
    @Default(false) bool read,
    @JsonKey(name: 'read_at') DateTime? readAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _UserNotificationItem;

  factory UserNotificationItem.fromJson(Map<String, dynamic> json) =>
      _$UserNotificationItemFromJson(json);
}

@freezed
abstract class NotificationsResponse with _$NotificationsResponse {
  const factory NotificationsResponse({
    @Default(<UserNotificationItem>[]) List<UserNotificationItem> items,
    @JsonKey(name: 'unread_count') @Default(0) int unreadCount,
    @Default(0) int total,
  }) = _NotificationsResponse;

  factory NotificationsResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationsResponseFromJson(json);
}
