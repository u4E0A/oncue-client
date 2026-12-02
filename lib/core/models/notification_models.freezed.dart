// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserNotificationItem {

@JsonKey(name: 'notif_id') String get notifId; NotificationCategory get category; String get kind; String get title; String get body; Map<String, dynamic> get detail;@JsonKey(name: 'action_type') String? get actionType;@JsonKey(name: 'action_target_id') String? get actionTargetId; bool get read;@JsonKey(name: 'read_at') DateTime? get readAt;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of UserNotificationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserNotificationItemCopyWith<UserNotificationItem> get copyWith => _$UserNotificationItemCopyWithImpl<UserNotificationItem>(this as UserNotificationItem, _$identity);

  /// Serializes this UserNotificationItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserNotificationItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserNotificationItem&&(identical(other.notifId, _this.notifId) || other.notifId == _this.notifId)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&const DeepCollectionEquality().equals(other.detail, _this.detail)&&(identical(other.actionType, _this.actionType) || other.actionType == _this.actionType)&&(identical(other.actionTargetId, _this.actionTargetId) || other.actionTargetId == _this.actionTargetId)&&(identical(other.read, _this.read) || other.read == _this.read)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserNotificationItem;
  return Object.hash(runtimeType,_this.notifId,_this.category,_this.kind,_this.title,_this.body,const DeepCollectionEquality().hash(_this.detail),_this.actionType,_this.actionTargetId,_this.read,_this.readAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as UserNotificationItem;
  return 'UserNotificationItem(notifId: ${_this.notifId}, category: ${_this.category}, kind: ${_this.kind}, title: ${_this.title}, body: ${_this.body}, detail: ${_this.detail}, actionType: ${_this.actionType}, actionTargetId: ${_this.actionTargetId}, read: ${_this.read}, readAt: ${_this.readAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $UserNotificationItemCopyWith<$Res>  {
  factory $UserNotificationItemCopyWith(UserNotificationItem value, $Res Function(UserNotificationItem) _then) = _$UserNotificationItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'notif_id') String notifId, NotificationCategory category, String kind, String title, String body, Map<String, dynamic> detail,@JsonKey(name: 'action_type') String? actionType,@JsonKey(name: 'action_target_id') String? actionTargetId, bool read,@JsonKey(name: 'read_at') DateTime? readAt,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$UserNotificationItemCopyWithImpl<$Res>
    implements $UserNotificationItemCopyWith<$Res> {
  _$UserNotificationItemCopyWithImpl(this._self, this._then);

  final UserNotificationItem _self;
  final $Res Function(UserNotificationItem) _then;

/// Create a copy of UserNotificationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notifId = null,Object? category = null,Object? kind = null,Object? title = null,Object? body = null,Object? detail = null,Object? actionType = freezed,Object? actionTargetId = freezed,Object? read = null,Object? readAt = freezed,Object? createdAt = freezed,}) {
  return _then(UserNotificationItem(
notifId: null == notifId ? _self.notifId : notifId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,actionType: freezed == actionType ? _self.actionType : actionType // ignore: cast_nullable_to_non_nullable
as String?,actionTargetId: freezed == actionTargetId ? _self.actionTargetId : actionTargetId // ignore: cast_nullable_to_non_nullable
as String?,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserNotificationItem].
extension UserNotificationItemPatterns on UserNotificationItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserNotificationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserNotificationItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserNotificationItem value)  $default,){
final _that = this;
switch (_that) {
case _UserNotificationItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserNotificationItem value)?  $default,){
final _that = this;
switch (_that) {
case _UserNotificationItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'notif_id')  String notifId,  NotificationCategory category,  String kind,  String title,  String body,  Map<String, dynamic> detail, @JsonKey(name: 'action_type')  String? actionType, @JsonKey(name: 'action_target_id')  String? actionTargetId,  bool read, @JsonKey(name: 'read_at')  DateTime? readAt, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserNotificationItem() when $default != null:
return $default(_that.notifId,_that.category,_that.kind,_that.title,_that.body,_that.detail,_that.actionType,_that.actionTargetId,_that.read,_that.readAt,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'notif_id')  String notifId,  NotificationCategory category,  String kind,  String title,  String body,  Map<String, dynamic> detail, @JsonKey(name: 'action_type')  String? actionType, @JsonKey(name: 'action_target_id')  String? actionTargetId,  bool read, @JsonKey(name: 'read_at')  DateTime? readAt, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _UserNotificationItem():
return $default(_that.notifId,_that.category,_that.kind,_that.title,_that.body,_that.detail,_that.actionType,_that.actionTargetId,_that.read,_that.readAt,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'notif_id')  String notifId,  NotificationCategory category,  String kind,  String title,  String body,  Map<String, dynamic> detail, @JsonKey(name: 'action_type')  String? actionType, @JsonKey(name: 'action_target_id')  String? actionTargetId,  bool read, @JsonKey(name: 'read_at')  DateTime? readAt, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _UserNotificationItem() when $default != null:
return $default(_that.notifId,_that.category,_that.kind,_that.title,_that.body,_that.detail,_that.actionType,_that.actionTargetId,_that.read,_that.readAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserNotificationItem implements UserNotificationItem {
  const _UserNotificationItem({@JsonKey(name: 'notif_id') required this.notifId, required this.category, required this.kind, required this.title, required this.body,  Map<String, dynamic> detail = const <String, dynamic>{}, @JsonKey(name: 'action_type') this.actionType, @JsonKey(name: 'action_target_id') this.actionTargetId, this.read = false, @JsonKey(name: 'read_at') this.readAt, @JsonKey(name: 'created_at') this.createdAt}): _detail = detail;
  factory _UserNotificationItem.fromJson(Map<String, dynamic> json) => _$UserNotificationItemFromJson(json);

@override@JsonKey(name: 'notif_id') final  String notifId;
@override final  NotificationCategory category;
@override final  String kind;
@override final  String title;
@override final  String body;
 final  Map<String, dynamic> _detail;
@override@JsonKey() Map<String, dynamic> get detail {
  if (_detail is EqualUnmodifiableMapView) return _detail;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_detail);
}

@override@JsonKey(name: 'action_type') final  String? actionType;
@override@JsonKey(name: 'action_target_id') final  String? actionTargetId;
@override@JsonKey() final  bool read;
@override@JsonKey(name: 'read_at') final  DateTime? readAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of UserNotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserNotificationItemCopyWith<_UserNotificationItem> get copyWith => __$UserNotificationItemCopyWithImpl<_UserNotificationItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserNotificationItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserNotificationItem&&(identical(other.notifId, notifId) || other.notifId == notifId)&&(identical(other.category, category) || other.category == category)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&const DeepCollectionEquality().equals(other.detail, _detail)&&(identical(other.actionType, actionType) || other.actionType == actionType)&&(identical(other.actionTargetId, actionTargetId) || other.actionTargetId == actionTargetId)&&(identical(other.read, read) || other.read == read)&&(identical(other.readAt, readAt) || other.readAt == readAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,notifId,category,kind,title,body,const DeepCollectionEquality().hash(_detail),actionType,actionTargetId,read,readAt,createdAt);
}

@override
String toString() {
    return 'UserNotificationItem(notifId: $notifId, category: $category, kind: $kind, title: $title, body: $body, detail: $detail, actionType: $actionType, actionTargetId: $actionTargetId, read: $read, readAt: $readAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$UserNotificationItemCopyWith<$Res> implements $UserNotificationItemCopyWith<$Res> {
  factory _$UserNotificationItemCopyWith(_UserNotificationItem value, $Res Function(_UserNotificationItem) _then) = __$UserNotificationItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'notif_id') String notifId, NotificationCategory category, String kind, String title, String body, Map<String, dynamic> detail,@JsonKey(name: 'action_type') String? actionType,@JsonKey(name: 'action_target_id') String? actionTargetId, bool read,@JsonKey(name: 'read_at') DateTime? readAt,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$UserNotificationItemCopyWithImpl<$Res>
    implements _$UserNotificationItemCopyWith<$Res> {
  __$UserNotificationItemCopyWithImpl(this._self, this._then);

  final _UserNotificationItem _self;
  final $Res Function(_UserNotificationItem) _then;

/// Create a copy of UserNotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notifId = null,Object? category = null,Object? kind = null,Object? title = null,Object? body = null,Object? detail = null,Object? actionType = freezed,Object? actionTargetId = freezed,Object? read = null,Object? readAt = freezed,Object? createdAt = freezed,}) {
  return _then(_UserNotificationItem(
notifId: null == notifId ? _self.notifId : notifId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self._detail : detail // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,actionType: freezed == actionType ? _self.actionType : actionType // ignore: cast_nullable_to_non_nullable
as String?,actionTargetId: freezed == actionTargetId ? _self.actionTargetId : actionTargetId // ignore: cast_nullable_to_non_nullable
as String?,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$NotificationsResponse {

 List<UserNotificationItem> get items;@JsonKey(name: 'unread_count') int get unreadCount; int get total;
/// Create a copy of NotificationsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsResponseCopyWith<NotificationsResponse> get copyWith => _$NotificationsResponseCopyWithImpl<NotificationsResponse>(this as NotificationsResponse, _$identity);

  /// Serializes this NotificationsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsResponse&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationsResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.unreadCount,_this.total);
}

@override
String toString() {
  final _this = this as NotificationsResponse;
  return 'NotificationsResponse(items: ${_this.items}, unreadCount: ${_this.unreadCount}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $NotificationsResponseCopyWith<$Res>  {
  factory $NotificationsResponseCopyWith(NotificationsResponse value, $Res Function(NotificationsResponse) _then) = _$NotificationsResponseCopyWithImpl;
@useResult
$Res call({
 List<UserNotificationItem> items,@JsonKey(name: 'unread_count') int unreadCount, int total
});




}
/// @nodoc
class _$NotificationsResponseCopyWithImpl<$Res>
    implements $NotificationsResponseCopyWith<$Res> {
  _$NotificationsResponseCopyWithImpl(this._self, this._then);

  final NotificationsResponse _self;
  final $Res Function(NotificationsResponse) _then;

/// Create a copy of NotificationsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? unreadCount = null,Object? total = null,}) {
  return _then(NotificationsResponse(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<UserNotificationItem>,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationsResponse].
extension NotificationsResponsePatterns on NotificationsResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationsResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationsResponse value)  $default,){
final _that = this;
switch (_that) {
case _NotificationsResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationsResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<UserNotificationItem> items, @JsonKey(name: 'unread_count')  int unreadCount,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationsResponse() when $default != null:
return $default(_that.items,_that.unreadCount,_that.total);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<UserNotificationItem> items, @JsonKey(name: 'unread_count')  int unreadCount,  int total)  $default,) {final _that = this;
switch (_that) {
case _NotificationsResponse():
return $default(_that.items,_that.unreadCount,_that.total);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<UserNotificationItem> items, @JsonKey(name: 'unread_count')  int unreadCount,  int total)?  $default,) {final _that = this;
switch (_that) {
case _NotificationsResponse() when $default != null:
return $default(_that.items,_that.unreadCount,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationsResponse implements NotificationsResponse {
  const _NotificationsResponse({ List<UserNotificationItem> items = const <UserNotificationItem>[], @JsonKey(name: 'unread_count') this.unreadCount = 0, this.total = 0}): _items = items;
  factory _NotificationsResponse.fromJson(Map<String, dynamic> json) => _$NotificationsResponseFromJson(json);

 final  List<UserNotificationItem> _items;
@override@JsonKey() List<UserNotificationItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey(name: 'unread_count') final  int unreadCount;
@override@JsonKey() final  int total;

/// Create a copy of NotificationsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationsResponseCopyWith<_NotificationsResponse> get copyWith => __$NotificationsResponseCopyWithImpl<_NotificationsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationsResponse&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),unreadCount,total);
}

@override
String toString() {
    return 'NotificationsResponse(items: $items, unreadCount: $unreadCount, total: $total)';
}


}

/// @nodoc
abstract mixin class _$NotificationsResponseCopyWith<$Res> implements $NotificationsResponseCopyWith<$Res> {
  factory _$NotificationsResponseCopyWith(_NotificationsResponse value, $Res Function(_NotificationsResponse) _then) = __$NotificationsResponseCopyWithImpl;
@override @useResult
$Res call({
 List<UserNotificationItem> items,@JsonKey(name: 'unread_count') int unreadCount, int total
});




}
/// @nodoc
class __$NotificationsResponseCopyWithImpl<$Res>
    implements _$NotificationsResponseCopyWith<$Res> {
  __$NotificationsResponseCopyWithImpl(this._self, this._then);

  final _NotificationsResponse _self;
  final $Res Function(_NotificationsResponse) _then;

/// Create a copy of NotificationsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? unreadCount = null,Object? total = null,}) {
  return _then(_NotificationsResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<UserNotificationItem>,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
