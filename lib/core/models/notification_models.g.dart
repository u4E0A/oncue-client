// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserNotificationItem _$UserNotificationItemFromJson(
  Map<String, dynamic> json,
) => _UserNotificationItem(
  notifId: json['notif_id'] as String,
  category: $enumDecode(_$NotificationCategoryEnumMap, json['category']),
  kind: json['kind'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  detail: json['detail'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  actionType: json['action_type'] as String?,
  actionTargetId: json['action_target_id'] as String?,
  read: json['read'] as bool? ?? false,
  readAt: json['read_at'] == null
      ? null
      : DateTime.parse(json['read_at'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$UserNotificationItemToJson(
  _UserNotificationItem instance,
) => <String, dynamic>{
  'notif_id': instance.notifId,
  'category': _$NotificationCategoryEnumMap[instance.category]!,
  'kind': instance.kind,
  'title': instance.title,
  'body': instance.body,
  'detail': instance.detail,
  'action_type': instance.actionType,
  'action_target_id': instance.actionTargetId,
  'read': instance.read,
  'read_at': instance.readAt?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
};

const _$NotificationCategoryEnumMap = {
  NotificationCategory.schedule: 'schedule',
  NotificationCategory.platform: 'platform',
  NotificationCategory.security: 'security',
};

_NotificationsResponse _$NotificationsResponseFromJson(
  Map<String, dynamic> json,
) => _NotificationsResponse(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => UserNotificationItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <UserNotificationItem>[],
  unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
  total: (json['total'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$NotificationsResponseToJson(
  _NotificationsResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'unread_count': instance.unreadCount,
  'total': instance.total,
};
