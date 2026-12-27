// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'organization_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Organization {

@JsonKey(name: 'org_id') String get orgId; String get name; String? get slug; String get status;@JsonKey(name: 'created_by') String get createdBy;@JsonKey(name: 'archived_at') DateTime? get archivedAt;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;@JsonKey(name: 'my_role') String? get myRole;@JsonKey(name: 'my_status') String? get myStatus;
/// Create a copy of Organization
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizationCopyWith<Organization> get copyWith => _$OrganizationCopyWithImpl<Organization>(this as Organization, _$identity);

  /// Serializes this Organization to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Organization;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Organization&&(identical(other.orgId, _this.orgId) || other.orgId == _this.orgId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.archivedAt, _this.archivedAt) || other.archivedAt == _this.archivedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&(identical(other.myStatus, _this.myStatus) || other.myStatus == _this.myStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Organization;
  return Object.hash(runtimeType,_this.orgId,_this.name,_this.slug,_this.status,_this.createdBy,_this.archivedAt,_this.createdAt,_this.updatedAt,_this.myRole,_this.myStatus);
}

@override
String toString() {
  final _this = this as Organization;
  return 'Organization(orgId: ${_this.orgId}, name: ${_this.name}, slug: ${_this.slug}, status: ${_this.status}, createdBy: ${_this.createdBy}, archivedAt: ${_this.archivedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, myRole: ${_this.myRole}, myStatus: ${_this.myStatus})';
}


}

/// @nodoc
abstract mixin class $OrganizationCopyWith<$Res>  {
  factory $OrganizationCopyWith(Organization value, $Res Function(Organization) _then) = _$OrganizationCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'org_id') String orgId, String name, String? slug, String status,@JsonKey(name: 'created_by') String createdBy,@JsonKey(name: 'archived_at') DateTime? archivedAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'my_role') String? myRole,@JsonKey(name: 'my_status') String? myStatus
});




}
/// @nodoc
class _$OrganizationCopyWithImpl<$Res>
    implements $OrganizationCopyWith<$Res> {
  _$OrganizationCopyWithImpl(this._self, this._then);

  final Organization _self;
  final $Res Function(Organization) _then;

/// Create a copy of Organization
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orgId = null,Object? name = null,Object? slug = freezed,Object? status = null,Object? createdBy = null,Object? archivedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? myRole = freezed,Object? myStatus = freezed,}) {
  return _then(Organization(
orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,myStatus: freezed == myStatus ? _self.myStatus : myStatus // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Organization].
extension OrganizationPatterns on Organization {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Organization value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Organization() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Organization value)  $default,){
final _that = this;
switch (_that) {
case _Organization():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Organization value)?  $default,){
final _that = this;
switch (_that) {
case _Organization() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'org_id')  String orgId,  String name,  String? slug,  String status, @JsonKey(name: 'created_by')  String createdBy, @JsonKey(name: 'archived_at')  DateTime? archivedAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'my_role')  String? myRole, @JsonKey(name: 'my_status')  String? myStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Organization() when $default != null:
return $default(_that.orgId,_that.name,_that.slug,_that.status,_that.createdBy,_that.archivedAt,_that.createdAt,_that.updatedAt,_that.myRole,_that.myStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'org_id')  String orgId,  String name,  String? slug,  String status, @JsonKey(name: 'created_by')  String createdBy, @JsonKey(name: 'archived_at')  DateTime? archivedAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'my_role')  String? myRole, @JsonKey(name: 'my_status')  String? myStatus)  $default,) {final _that = this;
switch (_that) {
case _Organization():
return $default(_that.orgId,_that.name,_that.slug,_that.status,_that.createdBy,_that.archivedAt,_that.createdAt,_that.updatedAt,_that.myRole,_that.myStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'org_id')  String orgId,  String name,  String? slug,  String status, @JsonKey(name: 'created_by')  String createdBy, @JsonKey(name: 'archived_at')  DateTime? archivedAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'my_role')  String? myRole, @JsonKey(name: 'my_status')  String? myStatus)?  $default,) {final _that = this;
switch (_that) {
case _Organization() when $default != null:
return $default(_that.orgId,_that.name,_that.slug,_that.status,_that.createdBy,_that.archivedAt,_that.createdAt,_that.updatedAt,_that.myRole,_that.myStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Organization implements Organization {
  const _Organization({@JsonKey(name: 'org_id') required this.orgId, required this.name, this.slug, this.status = 'active', @JsonKey(name: 'created_by') this.createdBy = '', @JsonKey(name: 'archived_at') this.archivedAt, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'my_role') this.myRole, @JsonKey(name: 'my_status') this.myStatus});
  factory _Organization.fromJson(Map<String, dynamic> json) => _$OrganizationFromJson(json);

@override@JsonKey(name: 'org_id') final  String orgId;
@override final  String name;
@override final  String? slug;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'created_by') final  String createdBy;
@override@JsonKey(name: 'archived_at') final  DateTime? archivedAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override@JsonKey(name: 'my_role') final  String? myRole;
@override@JsonKey(name: 'my_status') final  String? myStatus;

/// Create a copy of Organization
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizationCopyWith<_Organization> get copyWith => __$OrganizationCopyWithImpl<_Organization>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Organization&&(identical(other.orgId, orgId) || other.orgId == orgId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.myStatus, myStatus) || other.myStatus == myStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orgId,name,slug,status,createdBy,archivedAt,createdAt,updatedAt,myRole,myStatus);
}

@override
String toString() {
    return 'Organization(orgId: $orgId, name: $name, slug: $slug, status: $status, createdBy: $createdBy, archivedAt: $archivedAt, createdAt: $createdAt, updatedAt: $updatedAt, myRole: $myRole, myStatus: $myStatus)';
}


}

/// @nodoc
abstract mixin class _$OrganizationCopyWith<$Res> implements $OrganizationCopyWith<$Res> {
  factory _$OrganizationCopyWith(_Organization value, $Res Function(_Organization) _then) = __$OrganizationCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'org_id') String orgId, String name, String? slug, String status,@JsonKey(name: 'created_by') String createdBy,@JsonKey(name: 'archived_at') DateTime? archivedAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'my_role') String? myRole,@JsonKey(name: 'my_status') String? myStatus
});




}
/// @nodoc
class __$OrganizationCopyWithImpl<$Res>
    implements _$OrganizationCopyWith<$Res> {
  __$OrganizationCopyWithImpl(this._self, this._then);

  final _Organization _self;
  final $Res Function(_Organization) _then;

/// Create a copy of Organization
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orgId = null,Object? name = null,Object? slug = freezed,Object? status = null,Object? createdBy = null,Object? archivedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? myRole = freezed,Object? myStatus = freezed,}) {
  return _then(_Organization(
orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,myStatus: freezed == myStatus ? _self.myStatus : myStatus // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrganizationMember {

@JsonKey(name: 'org_id') String get orgId;@JsonKey(name: 'user_id') String get userId; String? get username;@JsonKey(name: 'display_name') String? get displayName; String get role; String get status;@JsonKey(name: 'joined_at') DateTime? get joinedAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of OrganizationMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizationMemberCopyWith<OrganizationMember> get copyWith => _$OrganizationMemberCopyWithImpl<OrganizationMember>(this as OrganizationMember, _$identity);

  /// Serializes this OrganizationMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrganizationMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizationMember&&(identical(other.orgId, _this.orgId) || other.orgId == _this.orgId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrganizationMember;
  return Object.hash(runtimeType,_this.orgId,_this.userId,_this.username,_this.displayName,_this.role,_this.status,_this.joinedAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as OrganizationMember;
  return 'OrganizationMember(orgId: ${_this.orgId}, userId: ${_this.userId}, username: ${_this.username}, displayName: ${_this.displayName}, role: ${_this.role}, status: ${_this.status}, joinedAt: ${_this.joinedAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $OrganizationMemberCopyWith<$Res>  {
  factory $OrganizationMemberCopyWith(OrganizationMember value, $Res Function(OrganizationMember) _then) = _$OrganizationMemberCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'org_id') String orgId,@JsonKey(name: 'user_id') String userId, String? username,@JsonKey(name: 'display_name') String? displayName, String role, String status,@JsonKey(name: 'joined_at') DateTime? joinedAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$OrganizationMemberCopyWithImpl<$Res>
    implements $OrganizationMemberCopyWith<$Res> {
  _$OrganizationMemberCopyWithImpl(this._self, this._then);

  final OrganizationMember _self;
  final $Res Function(OrganizationMember) _then;

/// Create a copy of OrganizationMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orgId = null,Object? userId = null,Object? username = freezed,Object? displayName = freezed,Object? role = null,Object? status = null,Object? joinedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(OrganizationMember(
orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizationMember].
extension OrganizationMemberPatterns on OrganizationMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizationMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizationMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizationMember value)  $default,){
final _that = this;
switch (_that) {
case _OrganizationMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizationMember value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizationMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String? displayName,  String role,  String status, @JsonKey(name: 'joined_at')  DateTime? joinedAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizationMember() when $default != null:
return $default(_that.orgId,_that.userId,_that.username,_that.displayName,_that.role,_that.status,_that.joinedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String? displayName,  String role,  String status, @JsonKey(name: 'joined_at')  DateTime? joinedAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _OrganizationMember():
return $default(_that.orgId,_that.userId,_that.username,_that.displayName,_that.role,_that.status,_that.joinedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'user_id')  String userId,  String? username, @JsonKey(name: 'display_name')  String? displayName,  String role,  String status, @JsonKey(name: 'joined_at')  DateTime? joinedAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _OrganizationMember() when $default != null:
return $default(_that.orgId,_that.userId,_that.username,_that.displayName,_that.role,_that.status,_that.joinedAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizationMember implements OrganizationMember {
  const _OrganizationMember({@JsonKey(name: 'org_id') required this.orgId, @JsonKey(name: 'user_id') required this.userId, this.username, @JsonKey(name: 'display_name') this.displayName, this.role = 'MEMBER', this.status = 'active', @JsonKey(name: 'joined_at') this.joinedAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _OrganizationMember.fromJson(Map<String, dynamic> json) => _$OrganizationMemberFromJson(json);

@override@JsonKey(name: 'org_id') final  String orgId;
@override@JsonKey(name: 'user_id') final  String userId;
@override final  String? username;
@override@JsonKey(name: 'display_name') final  String? displayName;
@override@JsonKey() final  String role;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'joined_at') final  DateTime? joinedAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of OrganizationMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizationMemberCopyWith<_OrganizationMember> get copyWith => __$OrganizationMemberCopyWithImpl<_OrganizationMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizationMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizationMember&&(identical(other.orgId, orgId) || other.orgId == orgId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orgId,userId,username,displayName,role,status,joinedAt,updatedAt);
}

@override
String toString() {
    return 'OrganizationMember(orgId: $orgId, userId: $userId, username: $username, displayName: $displayName, role: $role, status: $status, joinedAt: $joinedAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$OrganizationMemberCopyWith<$Res> implements $OrganizationMemberCopyWith<$Res> {
  factory _$OrganizationMemberCopyWith(_OrganizationMember value, $Res Function(_OrganizationMember) _then) = __$OrganizationMemberCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'org_id') String orgId,@JsonKey(name: 'user_id') String userId, String? username,@JsonKey(name: 'display_name') String? displayName, String role, String status,@JsonKey(name: 'joined_at') DateTime? joinedAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$OrganizationMemberCopyWithImpl<$Res>
    implements _$OrganizationMemberCopyWith<$Res> {
  __$OrganizationMemberCopyWithImpl(this._self, this._then);

  final _OrganizationMember _self;
  final $Res Function(_OrganizationMember) _then;

/// Create a copy of OrganizationMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orgId = null,Object? userId = null,Object? username = freezed,Object? displayName = freezed,Object? role = null,Object? status = null,Object? joinedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_OrganizationMember(
orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$OrganizationInvite {

@JsonKey(name: 'invite_id') String get inviteId;@JsonKey(name: 'org_id') String get orgId;@JsonKey(name: 'org_name') String? get orgName;@JsonKey(name: 'target_user_id') String? get targetUserId;@JsonKey(name: 'target_username') String? get targetUsername;@JsonKey(name: 'target_display_name') String? get targetDisplayName;@JsonKey(name: 'inviter_name') String? get inviterName; String get role;@JsonKey(name: 'invited_by') String? get invitedBy; String get status;@JsonKey(name: 'expires_at') DateTime get expiresAt;@JsonKey(name: 'decided_at') DateTime? get decidedAt;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of OrganizationInvite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizationInviteCopyWith<OrganizationInvite> get copyWith => _$OrganizationInviteCopyWithImpl<OrganizationInvite>(this as OrganizationInvite, _$identity);

  /// Serializes this OrganizationInvite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrganizationInvite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizationInvite&&(identical(other.inviteId, _this.inviteId) || other.inviteId == _this.inviteId)&&(identical(other.orgId, _this.orgId) || other.orgId == _this.orgId)&&(identical(other.orgName, _this.orgName) || other.orgName == _this.orgName)&&(identical(other.targetUserId, _this.targetUserId) || other.targetUserId == _this.targetUserId)&&(identical(other.targetUsername, _this.targetUsername) || other.targetUsername == _this.targetUsername)&&(identical(other.targetDisplayName, _this.targetDisplayName) || other.targetDisplayName == _this.targetDisplayName)&&(identical(other.inviterName, _this.inviterName) || other.inviterName == _this.inviterName)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.invitedBy, _this.invitedBy) || other.invitedBy == _this.invitedBy)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrganizationInvite;
  return Object.hash(runtimeType,_this.inviteId,_this.orgId,_this.orgName,_this.targetUserId,_this.targetUsername,_this.targetDisplayName,_this.inviterName,_this.role,_this.invitedBy,_this.status,_this.expiresAt,_this.decidedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as OrganizationInvite;
  return 'OrganizationInvite(inviteId: ${_this.inviteId}, orgId: ${_this.orgId}, orgName: ${_this.orgName}, targetUserId: ${_this.targetUserId}, targetUsername: ${_this.targetUsername}, targetDisplayName: ${_this.targetDisplayName}, inviterName: ${_this.inviterName}, role: ${_this.role}, invitedBy: ${_this.invitedBy}, status: ${_this.status}, expiresAt: ${_this.expiresAt}, decidedAt: ${_this.decidedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $OrganizationInviteCopyWith<$Res>  {
  factory $OrganizationInviteCopyWith(OrganizationInvite value, $Res Function(OrganizationInvite) _then) = _$OrganizationInviteCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'invite_id') String inviteId,@JsonKey(name: 'org_id') String orgId,@JsonKey(name: 'org_name') String? orgName,@JsonKey(name: 'target_user_id') String? targetUserId,@JsonKey(name: 'target_username') String? targetUsername,@JsonKey(name: 'target_display_name') String? targetDisplayName,@JsonKey(name: 'inviter_name') String? inviterName, String role,@JsonKey(name: 'invited_by') String? invitedBy, String status,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'decided_at') DateTime? decidedAt,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$OrganizationInviteCopyWithImpl<$Res>
    implements $OrganizationInviteCopyWith<$Res> {
  _$OrganizationInviteCopyWithImpl(this._self, this._then);

  final OrganizationInvite _self;
  final $Res Function(OrganizationInvite) _then;

/// Create a copy of OrganizationInvite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inviteId = null,Object? orgId = null,Object? orgName = freezed,Object? targetUserId = freezed,Object? targetUsername = freezed,Object? targetDisplayName = freezed,Object? inviterName = freezed,Object? role = null,Object? invitedBy = freezed,Object? status = null,Object? expiresAt = null,Object? decidedAt = freezed,Object? createdAt = freezed,}) {
  return _then(OrganizationInvite(
inviteId: null == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,orgName: freezed == orgName ? _self.orgName : orgName // ignore: cast_nullable_to_non_nullable
as String?,targetUserId: freezed == targetUserId ? _self.targetUserId : targetUserId // ignore: cast_nullable_to_non_nullable
as String?,targetUsername: freezed == targetUsername ? _self.targetUsername : targetUsername // ignore: cast_nullable_to_non_nullable
as String?,targetDisplayName: freezed == targetDisplayName ? _self.targetDisplayName : targetDisplayName // ignore: cast_nullable_to_non_nullable
as String?,inviterName: freezed == inviterName ? _self.inviterName : inviterName // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,invitedBy: freezed == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizationInvite].
extension OrganizationInvitePatterns on OrganizationInvite {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizationInvite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizationInvite() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizationInvite value)  $default,){
final _that = this;
switch (_that) {
case _OrganizationInvite():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizationInvite value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizationInvite() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'invite_id')  String inviteId, @JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'org_name')  String? orgName, @JsonKey(name: 'target_user_id')  String? targetUserId, @JsonKey(name: 'target_username')  String? targetUsername, @JsonKey(name: 'target_display_name')  String? targetDisplayName, @JsonKey(name: 'inviter_name')  String? inviterName,  String role, @JsonKey(name: 'invited_by')  String? invitedBy,  String status, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'decided_at')  DateTime? decidedAt, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizationInvite() when $default != null:
return $default(_that.inviteId,_that.orgId,_that.orgName,_that.targetUserId,_that.targetUsername,_that.targetDisplayName,_that.inviterName,_that.role,_that.invitedBy,_that.status,_that.expiresAt,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'invite_id')  String inviteId, @JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'org_name')  String? orgName, @JsonKey(name: 'target_user_id')  String? targetUserId, @JsonKey(name: 'target_username')  String? targetUsername, @JsonKey(name: 'target_display_name')  String? targetDisplayName, @JsonKey(name: 'inviter_name')  String? inviterName,  String role, @JsonKey(name: 'invited_by')  String? invitedBy,  String status, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'decided_at')  DateTime? decidedAt, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrganizationInvite():
return $default(_that.inviteId,_that.orgId,_that.orgName,_that.targetUserId,_that.targetUsername,_that.targetDisplayName,_that.inviterName,_that.role,_that.invitedBy,_that.status,_that.expiresAt,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'invite_id')  String inviteId, @JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'org_name')  String? orgName, @JsonKey(name: 'target_user_id')  String? targetUserId, @JsonKey(name: 'target_username')  String? targetUsername, @JsonKey(name: 'target_display_name')  String? targetDisplayName, @JsonKey(name: 'inviter_name')  String? inviterName,  String role, @JsonKey(name: 'invited_by')  String? invitedBy,  String status, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'decided_at')  DateTime? decidedAt, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrganizationInvite() when $default != null:
return $default(_that.inviteId,_that.orgId,_that.orgName,_that.targetUserId,_that.targetUsername,_that.targetDisplayName,_that.inviterName,_that.role,_that.invitedBy,_that.status,_that.expiresAt,_that.decidedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizationInvite implements OrganizationInvite {
  const _OrganizationInvite({@JsonKey(name: 'invite_id') required this.inviteId, @JsonKey(name: 'org_id') required this.orgId, @JsonKey(name: 'org_name') this.orgName, @JsonKey(name: 'target_user_id') this.targetUserId, @JsonKey(name: 'target_username') this.targetUsername, @JsonKey(name: 'target_display_name') this.targetDisplayName, @JsonKey(name: 'inviter_name') this.inviterName, this.role = 'MEMBER', @JsonKey(name: 'invited_by') this.invitedBy, this.status = 'pending', @JsonKey(name: 'expires_at') required this.expiresAt, @JsonKey(name: 'decided_at') this.decidedAt, @JsonKey(name: 'created_at') this.createdAt});
  factory _OrganizationInvite.fromJson(Map<String, dynamic> json) => _$OrganizationInviteFromJson(json);

@override@JsonKey(name: 'invite_id') final  String inviteId;
@override@JsonKey(name: 'org_id') final  String orgId;
@override@JsonKey(name: 'org_name') final  String? orgName;
@override@JsonKey(name: 'target_user_id') final  String? targetUserId;
@override@JsonKey(name: 'target_username') final  String? targetUsername;
@override@JsonKey(name: 'target_display_name') final  String? targetDisplayName;
@override@JsonKey(name: 'inviter_name') final  String? inviterName;
@override@JsonKey() final  String role;
@override@JsonKey(name: 'invited_by') final  String? invitedBy;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;
@override@JsonKey(name: 'decided_at') final  DateTime? decidedAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of OrganizationInvite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizationInviteCopyWith<_OrganizationInvite> get copyWith => __$OrganizationInviteCopyWithImpl<_OrganizationInvite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizationInviteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizationInvite&&(identical(other.inviteId, inviteId) || other.inviteId == inviteId)&&(identical(other.orgId, orgId) || other.orgId == orgId)&&(identical(other.orgName, orgName) || other.orgName == orgName)&&(identical(other.targetUserId, targetUserId) || other.targetUserId == targetUserId)&&(identical(other.targetUsername, targetUsername) || other.targetUsername == targetUsername)&&(identical(other.targetDisplayName, targetDisplayName) || other.targetDisplayName == targetDisplayName)&&(identical(other.inviterName, inviterName) || other.inviterName == inviterName)&&(identical(other.role, role) || other.role == role)&&(identical(other.invitedBy, invitedBy) || other.invitedBy == invitedBy)&&(identical(other.status, status) || other.status == status)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,inviteId,orgId,orgName,targetUserId,targetUsername,targetDisplayName,inviterName,role,invitedBy,status,expiresAt,decidedAt,createdAt);
}

@override
String toString() {
    return 'OrganizationInvite(inviteId: $inviteId, orgId: $orgId, orgName: $orgName, targetUserId: $targetUserId, targetUsername: $targetUsername, targetDisplayName: $targetDisplayName, inviterName: $inviterName, role: $role, invitedBy: $invitedBy, status: $status, expiresAt: $expiresAt, decidedAt: $decidedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrganizationInviteCopyWith<$Res> implements $OrganizationInviteCopyWith<$Res> {
  factory _$OrganizationInviteCopyWith(_OrganizationInvite value, $Res Function(_OrganizationInvite) _then) = __$OrganizationInviteCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'invite_id') String inviteId,@JsonKey(name: 'org_id') String orgId,@JsonKey(name: 'org_name') String? orgName,@JsonKey(name: 'target_user_id') String? targetUserId,@JsonKey(name: 'target_username') String? targetUsername,@JsonKey(name: 'target_display_name') String? targetDisplayName,@JsonKey(name: 'inviter_name') String? inviterName, String role,@JsonKey(name: 'invited_by') String? invitedBy, String status,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'decided_at') DateTime? decidedAt,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$OrganizationInviteCopyWithImpl<$Res>
    implements _$OrganizationInviteCopyWith<$Res> {
  __$OrganizationInviteCopyWithImpl(this._self, this._then);

  final _OrganizationInvite _self;
  final $Res Function(_OrganizationInvite) _then;

/// Create a copy of OrganizationInvite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inviteId = null,Object? orgId = null,Object? orgName = freezed,Object? targetUserId = freezed,Object? targetUsername = freezed,Object? targetDisplayName = freezed,Object? inviterName = freezed,Object? role = null,Object? invitedBy = freezed,Object? status = null,Object? expiresAt = null,Object? decidedAt = freezed,Object? createdAt = freezed,}) {
  return _then(_OrganizationInvite(
inviteId: null == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,orgName: freezed == orgName ? _self.orgName : orgName // ignore: cast_nullable_to_non_nullable
as String?,targetUserId: freezed == targetUserId ? _self.targetUserId : targetUserId // ignore: cast_nullable_to_non_nullable
as String?,targetUsername: freezed == targetUsername ? _self.targetUsername : targetUsername // ignore: cast_nullable_to_non_nullable
as String?,targetDisplayName: freezed == targetDisplayName ? _self.targetDisplayName : targetDisplayName // ignore: cast_nullable_to_non_nullable
as String?,inviterName: freezed == inviterName ? _self.inviterName : inviterName // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,invitedBy: freezed == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$MyInvitesResponse {

@JsonKey(name: 'scope_invites') List<ScopeTargetedInvite> get scopeInvites;@JsonKey(name: 'org_invites') List<OrganizationInvite> get orgInvites;
/// Create a copy of MyInvitesResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyInvitesResponseCopyWith<MyInvitesResponse> get copyWith => _$MyInvitesResponseCopyWithImpl<MyInvitesResponse>(this as MyInvitesResponse, _$identity);

  /// Serializes this MyInvitesResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyInvitesResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyInvitesResponse&&const DeepCollectionEquality().equals(other.scopeInvites, _this.scopeInvites)&&const DeepCollectionEquality().equals(other.orgInvites, _this.orgInvites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyInvitesResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.scopeInvites),const DeepCollectionEquality().hash(_this.orgInvites));
}

@override
String toString() {
  final _this = this as MyInvitesResponse;
  return 'MyInvitesResponse(scopeInvites: ${_this.scopeInvites}, orgInvites: ${_this.orgInvites})';
}


}

/// @nodoc
abstract mixin class $MyInvitesResponseCopyWith<$Res>  {
  factory $MyInvitesResponseCopyWith(MyInvitesResponse value, $Res Function(MyInvitesResponse) _then) = _$MyInvitesResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scope_invites') List<ScopeTargetedInvite> scopeInvites,@JsonKey(name: 'org_invites') List<OrganizationInvite> orgInvites
});




}
/// @nodoc
class _$MyInvitesResponseCopyWithImpl<$Res>
    implements $MyInvitesResponseCopyWith<$Res> {
  _$MyInvitesResponseCopyWithImpl(this._self, this._then);

  final MyInvitesResponse _self;
  final $Res Function(MyInvitesResponse) _then;

/// Create a copy of MyInvitesResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scopeInvites = null,Object? orgInvites = null,}) {
  return _then(MyInvitesResponse(
scopeInvites: null == scopeInvites ? _self.scopeInvites : scopeInvites // ignore: cast_nullable_to_non_nullable
as List<ScopeTargetedInvite>,orgInvites: null == orgInvites ? _self.orgInvites : orgInvites // ignore: cast_nullable_to_non_nullable
as List<OrganizationInvite>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyInvitesResponse].
extension MyInvitesResponsePatterns on MyInvitesResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyInvitesResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyInvitesResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyInvitesResponse value)  $default,){
final _that = this;
switch (_that) {
case _MyInvitesResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyInvitesResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MyInvitesResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_invites')  List<ScopeTargetedInvite> scopeInvites, @JsonKey(name: 'org_invites')  List<OrganizationInvite> orgInvites)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyInvitesResponse() when $default != null:
return $default(_that.scopeInvites,_that.orgInvites);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_invites')  List<ScopeTargetedInvite> scopeInvites, @JsonKey(name: 'org_invites')  List<OrganizationInvite> orgInvites)  $default,) {final _that = this;
switch (_that) {
case _MyInvitesResponse():
return $default(_that.scopeInvites,_that.orgInvites);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scope_invites')  List<ScopeTargetedInvite> scopeInvites, @JsonKey(name: 'org_invites')  List<OrganizationInvite> orgInvites)?  $default,) {final _that = this;
switch (_that) {
case _MyInvitesResponse() when $default != null:
return $default(_that.scopeInvites,_that.orgInvites);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MyInvitesResponse implements MyInvitesResponse {
  const _MyInvitesResponse({@JsonKey(name: 'scope_invites')  List<ScopeTargetedInvite> scopeInvites = const <ScopeTargetedInvite>[], @JsonKey(name: 'org_invites')  List<OrganizationInvite> orgInvites = const <OrganizationInvite>[]}): _scopeInvites = scopeInvites,_orgInvites = orgInvites;
  factory _MyInvitesResponse.fromJson(Map<String, dynamic> json) => _$MyInvitesResponseFromJson(json);

 final  List<ScopeTargetedInvite> _scopeInvites;
@override@JsonKey(name: 'scope_invites') List<ScopeTargetedInvite> get scopeInvites {
  if (_scopeInvites is EqualUnmodifiableListView) return _scopeInvites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scopeInvites);
}

 final  List<OrganizationInvite> _orgInvites;
@override@JsonKey(name: 'org_invites') List<OrganizationInvite> get orgInvites {
  if (_orgInvites is EqualUnmodifiableListView) return _orgInvites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orgInvites);
}


/// Create a copy of MyInvitesResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyInvitesResponseCopyWith<_MyInvitesResponse> get copyWith => __$MyInvitesResponseCopyWithImpl<_MyInvitesResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyInvitesResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyInvitesResponse&&const DeepCollectionEquality().equals(other.scopeInvites, _scopeInvites)&&const DeepCollectionEquality().equals(other.orgInvites, _orgInvites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_scopeInvites),const DeepCollectionEquality().hash(_orgInvites));
}

@override
String toString() {
    return 'MyInvitesResponse(scopeInvites: $scopeInvites, orgInvites: $orgInvites)';
}


}

/// @nodoc
abstract mixin class _$MyInvitesResponseCopyWith<$Res> implements $MyInvitesResponseCopyWith<$Res> {
  factory _$MyInvitesResponseCopyWith(_MyInvitesResponse value, $Res Function(_MyInvitesResponse) _then) = __$MyInvitesResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scope_invites') List<ScopeTargetedInvite> scopeInvites,@JsonKey(name: 'org_invites') List<OrganizationInvite> orgInvites
});




}
/// @nodoc
class __$MyInvitesResponseCopyWithImpl<$Res>
    implements _$MyInvitesResponseCopyWith<$Res> {
  __$MyInvitesResponseCopyWithImpl(this._self, this._then);

  final _MyInvitesResponse _self;
  final $Res Function(_MyInvitesResponse) _then;

/// Create a copy of MyInvitesResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scopeInvites = null,Object? orgInvites = null,}) {
  return _then(_MyInvitesResponse(
scopeInvites: null == scopeInvites ? _self._scopeInvites : scopeInvites // ignore: cast_nullable_to_non_nullable
as List<ScopeTargetedInvite>,orgInvites: null == orgInvites ? _self._orgInvites : orgInvites // ignore: cast_nullable_to_non_nullable
as List<OrganizationInvite>,
  ));
}


}


/// @nodoc
mixin _$OrganizationScopeRow {

@JsonKey(name: 'scope_id') String get scopeId; String get name;@JsonKey(name: 'organization_id') String? get organizationId;@JsonKey(name: 'liaison_user_id') String get liaisonUserId;@JsonKey(name: 'accent_color') String get accentColor; bool get joined;@JsonKey(name: 'member_count') int get memberCount;@JsonKey(name: 'storage_bytes') int get storageBytes;
/// Create a copy of OrganizationScopeRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizationScopeRowCopyWith<OrganizationScopeRow> get copyWith => _$OrganizationScopeRowCopyWithImpl<OrganizationScopeRow>(this as OrganizationScopeRow, _$identity);

  /// Serializes this OrganizationScopeRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrganizationScopeRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizationScopeRow&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.organizationId, _this.organizationId) || other.organizationId == _this.organizationId)&&(identical(other.liaisonUserId, _this.liaisonUserId) || other.liaisonUserId == _this.liaisonUserId)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&(identical(other.storageBytes, _this.storageBytes) || other.storageBytes == _this.storageBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrganizationScopeRow;
  return Object.hash(runtimeType,_this.scopeId,_this.name,_this.organizationId,_this.liaisonUserId,_this.accentColor,_this.joined,_this.memberCount,_this.storageBytes);
}

@override
String toString() {
  final _this = this as OrganizationScopeRow;
  return 'OrganizationScopeRow(scopeId: ${_this.scopeId}, name: ${_this.name}, organizationId: ${_this.organizationId}, liaisonUserId: ${_this.liaisonUserId}, accentColor: ${_this.accentColor}, joined: ${_this.joined}, memberCount: ${_this.memberCount}, storageBytes: ${_this.storageBytes})';
}


}

/// @nodoc
abstract mixin class $OrganizationScopeRowCopyWith<$Res>  {
  factory $OrganizationScopeRowCopyWith(OrganizationScopeRow value, $Res Function(OrganizationScopeRow) _then) = _$OrganizationScopeRowCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId, String name,@JsonKey(name: 'organization_id') String? organizationId,@JsonKey(name: 'liaison_user_id') String liaisonUserId,@JsonKey(name: 'accent_color') String accentColor, bool joined,@JsonKey(name: 'member_count') int memberCount,@JsonKey(name: 'storage_bytes') int storageBytes
});




}
/// @nodoc
class _$OrganizationScopeRowCopyWithImpl<$Res>
    implements $OrganizationScopeRowCopyWith<$Res> {
  _$OrganizationScopeRowCopyWithImpl(this._self, this._then);

  final OrganizationScopeRow _self;
  final $Res Function(OrganizationScopeRow) _then;

/// Create a copy of OrganizationScopeRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scopeId = null,Object? name = null,Object? organizationId = freezed,Object? liaisonUserId = null,Object? accentColor = null,Object? joined = null,Object? memberCount = null,Object? storageBytes = null,}) {
  return _then(OrganizationScopeRow(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,liaisonUserId: null == liaisonUserId ? _self.liaisonUserId : liaisonUserId // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,storageBytes: null == storageBytes ? _self.storageBytes : storageBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizationScopeRow].
extension OrganizationScopeRowPatterns on OrganizationScopeRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizationScopeRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizationScopeRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizationScopeRow value)  $default,){
final _that = this;
switch (_that) {
case _OrganizationScopeRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizationScopeRow value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizationScopeRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId,  String name, @JsonKey(name: 'organization_id')  String? organizationId, @JsonKey(name: 'liaison_user_id')  String liaisonUserId, @JsonKey(name: 'accent_color')  String accentColor,  bool joined, @JsonKey(name: 'member_count')  int memberCount, @JsonKey(name: 'storage_bytes')  int storageBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizationScopeRow() when $default != null:
return $default(_that.scopeId,_that.name,_that.organizationId,_that.liaisonUserId,_that.accentColor,_that.joined,_that.memberCount,_that.storageBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId,  String name, @JsonKey(name: 'organization_id')  String? organizationId, @JsonKey(name: 'liaison_user_id')  String liaisonUserId, @JsonKey(name: 'accent_color')  String accentColor,  bool joined, @JsonKey(name: 'member_count')  int memberCount, @JsonKey(name: 'storage_bytes')  int storageBytes)  $default,) {final _that = this;
switch (_that) {
case _OrganizationScopeRow():
return $default(_that.scopeId,_that.name,_that.organizationId,_that.liaisonUserId,_that.accentColor,_that.joined,_that.memberCount,_that.storageBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scope_id')  String scopeId,  String name, @JsonKey(name: 'organization_id')  String? organizationId, @JsonKey(name: 'liaison_user_id')  String liaisonUserId, @JsonKey(name: 'accent_color')  String accentColor,  bool joined, @JsonKey(name: 'member_count')  int memberCount, @JsonKey(name: 'storage_bytes')  int storageBytes)?  $default,) {final _that = this;
switch (_that) {
case _OrganizationScopeRow() when $default != null:
return $default(_that.scopeId,_that.name,_that.organizationId,_that.liaisonUserId,_that.accentColor,_that.joined,_that.memberCount,_that.storageBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizationScopeRow implements OrganizationScopeRow {
  const _OrganizationScopeRow({@JsonKey(name: 'scope_id') required this.scopeId, required this.name, @JsonKey(name: 'organization_id') this.organizationId, @JsonKey(name: 'liaison_user_id') this.liaisonUserId = '', @JsonKey(name: 'accent_color') this.accentColor = '#0E7490', this.joined = false, @JsonKey(name: 'member_count') this.memberCount = 0, @JsonKey(name: 'storage_bytes') this.storageBytes = 0});
  factory _OrganizationScopeRow.fromJson(Map<String, dynamic> json) => _$OrganizationScopeRowFromJson(json);

@override@JsonKey(name: 'scope_id') final  String scopeId;
@override final  String name;
@override@JsonKey(name: 'organization_id') final  String? organizationId;
@override@JsonKey(name: 'liaison_user_id') final  String liaisonUserId;
@override@JsonKey(name: 'accent_color') final  String accentColor;
@override@JsonKey() final  bool joined;
@override@JsonKey(name: 'member_count') final  int memberCount;
@override@JsonKey(name: 'storage_bytes') final  int storageBytes;

/// Create a copy of OrganizationScopeRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizationScopeRowCopyWith<_OrganizationScopeRow> get copyWith => __$OrganizationScopeRowCopyWithImpl<_OrganizationScopeRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizationScopeRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizationScopeRow&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.organizationId, organizationId) || other.organizationId == organizationId)&&(identical(other.liaisonUserId, liaisonUserId) || other.liaisonUserId == liaisonUserId)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.storageBytes, storageBytes) || other.storageBytes == storageBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scopeId,name,organizationId,liaisonUserId,accentColor,joined,memberCount,storageBytes);
}

@override
String toString() {
    return 'OrganizationScopeRow(scopeId: $scopeId, name: $name, organizationId: $organizationId, liaisonUserId: $liaisonUserId, accentColor: $accentColor, joined: $joined, memberCount: $memberCount, storageBytes: $storageBytes)';
}


}

/// @nodoc
abstract mixin class _$OrganizationScopeRowCopyWith<$Res> implements $OrganizationScopeRowCopyWith<$Res> {
  factory _$OrganizationScopeRowCopyWith(_OrganizationScopeRow value, $Res Function(_OrganizationScopeRow) _then) = __$OrganizationScopeRowCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId, String name,@JsonKey(name: 'organization_id') String? organizationId,@JsonKey(name: 'liaison_user_id') String liaisonUserId,@JsonKey(name: 'accent_color') String accentColor, bool joined,@JsonKey(name: 'member_count') int memberCount,@JsonKey(name: 'storage_bytes') int storageBytes
});




}
/// @nodoc
class __$OrganizationScopeRowCopyWithImpl<$Res>
    implements _$OrganizationScopeRowCopyWith<$Res> {
  __$OrganizationScopeRowCopyWithImpl(this._self, this._then);

  final _OrganizationScopeRow _self;
  final $Res Function(_OrganizationScopeRow) _then;

/// Create a copy of OrganizationScopeRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scopeId = null,Object? name = null,Object? organizationId = freezed,Object? liaisonUserId = null,Object? accentColor = null,Object? joined = null,Object? memberCount = null,Object? storageBytes = null,}) {
  return _then(_OrganizationScopeRow(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,liaisonUserId: null == liaisonUserId ? _self.liaisonUserId : liaisonUserId // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,storageBytes: null == storageBytes ? _self.storageBytes : storageBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$OrganizationScopeTransfer {

@JsonKey(name: 'transfer_id') String get transferId;@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'org_id') String get orgId; String get kind; String get status;@JsonKey(name: 'from_org_id') String? get fromOrgId;@JsonKey(name: 'to_org_id') String? get toOrgId;@JsonKey(name: 'transfer_existing_attachments') bool get transferExistingAttachments;@JsonKey(name: 'attachment_policy') String get attachmentPolicy;@JsonKey(name: 'requested_by') String get requestedBy;@JsonKey(name: 'approved_by') String? get approvedBy; String get reason; Map<String, dynamic> get snapshot;@JsonKey(name: 'expires_at') DateTime? get expiresAt;@JsonKey(name: 'effective_at') DateTime? get effectiveAt;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of OrganizationScopeTransfer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizationScopeTransferCopyWith<OrganizationScopeTransfer> get copyWith => _$OrganizationScopeTransferCopyWithImpl<OrganizationScopeTransfer>(this as OrganizationScopeTransfer, _$identity);

  /// Serializes this OrganizationScopeTransfer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrganizationScopeTransfer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizationScopeTransfer&&(identical(other.transferId, _this.transferId) || other.transferId == _this.transferId)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.orgId, _this.orgId) || other.orgId == _this.orgId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.fromOrgId, _this.fromOrgId) || other.fromOrgId == _this.fromOrgId)&&(identical(other.toOrgId, _this.toOrgId) || other.toOrgId == _this.toOrgId)&&(identical(other.transferExistingAttachments, _this.transferExistingAttachments) || other.transferExistingAttachments == _this.transferExistingAttachments)&&(identical(other.attachmentPolicy, _this.attachmentPolicy) || other.attachmentPolicy == _this.attachmentPolicy)&&(identical(other.requestedBy, _this.requestedBy) || other.requestedBy == _this.requestedBy)&&(identical(other.approvedBy, _this.approvedBy) || other.approvedBy == _this.approvedBy)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&const DeepCollectionEquality().equals(other.snapshot, _this.snapshot)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.effectiveAt, _this.effectiveAt) || other.effectiveAt == _this.effectiveAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrganizationScopeTransfer;
  return Object.hash(runtimeType,_this.transferId,_this.scopeId,_this.orgId,_this.kind,_this.status,_this.fromOrgId,_this.toOrgId,_this.transferExistingAttachments,_this.attachmentPolicy,_this.requestedBy,_this.approvedBy,_this.reason,const DeepCollectionEquality().hash(_this.snapshot),_this.expiresAt,_this.effectiveAt,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as OrganizationScopeTransfer;
  return 'OrganizationScopeTransfer(transferId: ${_this.transferId}, scopeId: ${_this.scopeId}, orgId: ${_this.orgId}, kind: ${_this.kind}, status: ${_this.status}, fromOrgId: ${_this.fromOrgId}, toOrgId: ${_this.toOrgId}, transferExistingAttachments: ${_this.transferExistingAttachments}, attachmentPolicy: ${_this.attachmentPolicy}, requestedBy: ${_this.requestedBy}, approvedBy: ${_this.approvedBy}, reason: ${_this.reason}, snapshot: ${_this.snapshot}, expiresAt: ${_this.expiresAt}, effectiveAt: ${_this.effectiveAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $OrganizationScopeTransferCopyWith<$Res>  {
  factory $OrganizationScopeTransferCopyWith(OrganizationScopeTransfer value, $Res Function(OrganizationScopeTransfer) _then) = _$OrganizationScopeTransferCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'transfer_id') String transferId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'org_id') String orgId, String kind, String status,@JsonKey(name: 'from_org_id') String? fromOrgId,@JsonKey(name: 'to_org_id') String? toOrgId,@JsonKey(name: 'transfer_existing_attachments') bool transferExistingAttachments,@JsonKey(name: 'attachment_policy') String attachmentPolicy,@JsonKey(name: 'requested_by') String requestedBy,@JsonKey(name: 'approved_by') String? approvedBy, String reason, Map<String, dynamic> snapshot,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'effective_at') DateTime? effectiveAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$OrganizationScopeTransferCopyWithImpl<$Res>
    implements $OrganizationScopeTransferCopyWith<$Res> {
  _$OrganizationScopeTransferCopyWithImpl(this._self, this._then);

  final OrganizationScopeTransfer _self;
  final $Res Function(OrganizationScopeTransfer) _then;

/// Create a copy of OrganizationScopeTransfer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transferId = null,Object? scopeId = null,Object? orgId = null,Object? kind = null,Object? status = null,Object? fromOrgId = freezed,Object? toOrgId = freezed,Object? transferExistingAttachments = null,Object? attachmentPolicy = null,Object? requestedBy = null,Object? approvedBy = freezed,Object? reason = null,Object? snapshot = null,Object? expiresAt = freezed,Object? effectiveAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(OrganizationScopeTransfer(
transferId: null == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,fromOrgId: freezed == fromOrgId ? _self.fromOrgId : fromOrgId // ignore: cast_nullable_to_non_nullable
as String?,toOrgId: freezed == toOrgId ? _self.toOrgId : toOrgId // ignore: cast_nullable_to_non_nullable
as String?,transferExistingAttachments: null == transferExistingAttachments ? _self.transferExistingAttachments : transferExistingAttachments // ignore: cast_nullable_to_non_nullable
as bool,attachmentPolicy: null == attachmentPolicy ? _self.attachmentPolicy : attachmentPolicy // ignore: cast_nullable_to_non_nullable
as String,requestedBy: null == requestedBy ? _self.requestedBy : requestedBy // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,effectiveAt: freezed == effectiveAt ? _self.effectiveAt : effectiveAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizationScopeTransfer].
extension OrganizationScopeTransferPatterns on OrganizationScopeTransfer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizationScopeTransfer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizationScopeTransfer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizationScopeTransfer value)  $default,){
final _that = this;
switch (_that) {
case _OrganizationScopeTransfer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizationScopeTransfer value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizationScopeTransfer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'transfer_id')  String transferId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'org_id')  String orgId,  String kind,  String status, @JsonKey(name: 'from_org_id')  String? fromOrgId, @JsonKey(name: 'to_org_id')  String? toOrgId, @JsonKey(name: 'transfer_existing_attachments')  bool transferExistingAttachments, @JsonKey(name: 'attachment_policy')  String attachmentPolicy, @JsonKey(name: 'requested_by')  String requestedBy, @JsonKey(name: 'approved_by')  String? approvedBy,  String reason,  Map<String, dynamic> snapshot, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'effective_at')  DateTime? effectiveAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizationScopeTransfer() when $default != null:
return $default(_that.transferId,_that.scopeId,_that.orgId,_that.kind,_that.status,_that.fromOrgId,_that.toOrgId,_that.transferExistingAttachments,_that.attachmentPolicy,_that.requestedBy,_that.approvedBy,_that.reason,_that.snapshot,_that.expiresAt,_that.effectiveAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'transfer_id')  String transferId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'org_id')  String orgId,  String kind,  String status, @JsonKey(name: 'from_org_id')  String? fromOrgId, @JsonKey(name: 'to_org_id')  String? toOrgId, @JsonKey(name: 'transfer_existing_attachments')  bool transferExistingAttachments, @JsonKey(name: 'attachment_policy')  String attachmentPolicy, @JsonKey(name: 'requested_by')  String requestedBy, @JsonKey(name: 'approved_by')  String? approvedBy,  String reason,  Map<String, dynamic> snapshot, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'effective_at')  DateTime? effectiveAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _OrganizationScopeTransfer():
return $default(_that.transferId,_that.scopeId,_that.orgId,_that.kind,_that.status,_that.fromOrgId,_that.toOrgId,_that.transferExistingAttachments,_that.attachmentPolicy,_that.requestedBy,_that.approvedBy,_that.reason,_that.snapshot,_that.expiresAt,_that.effectiveAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'transfer_id')  String transferId, @JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'org_id')  String orgId,  String kind,  String status, @JsonKey(name: 'from_org_id')  String? fromOrgId, @JsonKey(name: 'to_org_id')  String? toOrgId, @JsonKey(name: 'transfer_existing_attachments')  bool transferExistingAttachments, @JsonKey(name: 'attachment_policy')  String attachmentPolicy, @JsonKey(name: 'requested_by')  String requestedBy, @JsonKey(name: 'approved_by')  String? approvedBy,  String reason,  Map<String, dynamic> snapshot, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'effective_at')  DateTime? effectiveAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _OrganizationScopeTransfer() when $default != null:
return $default(_that.transferId,_that.scopeId,_that.orgId,_that.kind,_that.status,_that.fromOrgId,_that.toOrgId,_that.transferExistingAttachments,_that.attachmentPolicy,_that.requestedBy,_that.approvedBy,_that.reason,_that.snapshot,_that.expiresAt,_that.effectiveAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizationScopeTransfer implements OrganizationScopeTransfer {
  const _OrganizationScopeTransfer({@JsonKey(name: 'transfer_id') required this.transferId, @JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'org_id') required this.orgId, required this.kind, this.status = 'pending', @JsonKey(name: 'from_org_id') this.fromOrgId, @JsonKey(name: 'to_org_id') this.toOrgId, @JsonKey(name: 'transfer_existing_attachments') this.transferExistingAttachments = false, @JsonKey(name: 'attachment_policy') this.attachmentPolicy = '', @JsonKey(name: 'requested_by') this.requestedBy = '', @JsonKey(name: 'approved_by') this.approvedBy, this.reason = '',  Map<String, dynamic> snapshot = const <String, dynamic>{}, @JsonKey(name: 'expires_at') this.expiresAt, @JsonKey(name: 'effective_at') this.effectiveAt, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _snapshot = snapshot;
  factory _OrganizationScopeTransfer.fromJson(Map<String, dynamic> json) => _$OrganizationScopeTransferFromJson(json);

@override@JsonKey(name: 'transfer_id') final  String transferId;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'org_id') final  String orgId;
@override final  String kind;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'from_org_id') final  String? fromOrgId;
@override@JsonKey(name: 'to_org_id') final  String? toOrgId;
@override@JsonKey(name: 'transfer_existing_attachments') final  bool transferExistingAttachments;
@override@JsonKey(name: 'attachment_policy') final  String attachmentPolicy;
@override@JsonKey(name: 'requested_by') final  String requestedBy;
@override@JsonKey(name: 'approved_by') final  String? approvedBy;
@override@JsonKey() final  String reason;
 final  Map<String, dynamic> _snapshot;
@override@JsonKey() Map<String, dynamic> get snapshot {
  if (_snapshot is EqualUnmodifiableMapView) return _snapshot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_snapshot);
}

@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;
@override@JsonKey(name: 'effective_at') final  DateTime? effectiveAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of OrganizationScopeTransfer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizationScopeTransferCopyWith<_OrganizationScopeTransfer> get copyWith => __$OrganizationScopeTransferCopyWithImpl<_OrganizationScopeTransfer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizationScopeTransferToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizationScopeTransfer&&(identical(other.transferId, transferId) || other.transferId == transferId)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.orgId, orgId) || other.orgId == orgId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.status, status) || other.status == status)&&(identical(other.fromOrgId, fromOrgId) || other.fromOrgId == fromOrgId)&&(identical(other.toOrgId, toOrgId) || other.toOrgId == toOrgId)&&(identical(other.transferExistingAttachments, transferExistingAttachments) || other.transferExistingAttachments == transferExistingAttachments)&&(identical(other.attachmentPolicy, attachmentPolicy) || other.attachmentPolicy == attachmentPolicy)&&(identical(other.requestedBy, requestedBy) || other.requestedBy == requestedBy)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.reason, reason) || other.reason == reason)&&const DeepCollectionEquality().equals(other.snapshot, _snapshot)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.effectiveAt, effectiveAt) || other.effectiveAt == effectiveAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,transferId,scopeId,orgId,kind,status,fromOrgId,toOrgId,transferExistingAttachments,attachmentPolicy,requestedBy,approvedBy,reason,const DeepCollectionEquality().hash(_snapshot),expiresAt,effectiveAt,createdAt,updatedAt);
}

@override
String toString() {
    return 'OrganizationScopeTransfer(transferId: $transferId, scopeId: $scopeId, orgId: $orgId, kind: $kind, status: $status, fromOrgId: $fromOrgId, toOrgId: $toOrgId, transferExistingAttachments: $transferExistingAttachments, attachmentPolicy: $attachmentPolicy, requestedBy: $requestedBy, approvedBy: $approvedBy, reason: $reason, snapshot: $snapshot, expiresAt: $expiresAt, effectiveAt: $effectiveAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$OrganizationScopeTransferCopyWith<$Res> implements $OrganizationScopeTransferCopyWith<$Res> {
  factory _$OrganizationScopeTransferCopyWith(_OrganizationScopeTransfer value, $Res Function(_OrganizationScopeTransfer) _then) = __$OrganizationScopeTransferCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'transfer_id') String transferId,@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'org_id') String orgId, String kind, String status,@JsonKey(name: 'from_org_id') String? fromOrgId,@JsonKey(name: 'to_org_id') String? toOrgId,@JsonKey(name: 'transfer_existing_attachments') bool transferExistingAttachments,@JsonKey(name: 'attachment_policy') String attachmentPolicy,@JsonKey(name: 'requested_by') String requestedBy,@JsonKey(name: 'approved_by') String? approvedBy, String reason, Map<String, dynamic> snapshot,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'effective_at') DateTime? effectiveAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$OrganizationScopeTransferCopyWithImpl<$Res>
    implements _$OrganizationScopeTransferCopyWith<$Res> {
  __$OrganizationScopeTransferCopyWithImpl(this._self, this._then);

  final _OrganizationScopeTransfer _self;
  final $Res Function(_OrganizationScopeTransfer) _then;

/// Create a copy of OrganizationScopeTransfer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transferId = null,Object? scopeId = null,Object? orgId = null,Object? kind = null,Object? status = null,Object? fromOrgId = freezed,Object? toOrgId = freezed,Object? transferExistingAttachments = null,Object? attachmentPolicy = null,Object? requestedBy = null,Object? approvedBy = freezed,Object? reason = null,Object? snapshot = null,Object? expiresAt = freezed,Object? effectiveAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_OrganizationScopeTransfer(
transferId: null == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,fromOrgId: freezed == fromOrgId ? _self.fromOrgId : fromOrgId // ignore: cast_nullable_to_non_nullable
as String?,toOrgId: freezed == toOrgId ? _self.toOrgId : toOrgId // ignore: cast_nullable_to_non_nullable
as String?,transferExistingAttachments: null == transferExistingAttachments ? _self.transferExistingAttachments : transferExistingAttachments // ignore: cast_nullable_to_non_nullable
as bool,attachmentPolicy: null == attachmentPolicy ? _self.attachmentPolicy : attachmentPolicy // ignore: cast_nullable_to_non_nullable
as String,requestedBy: null == requestedBy ? _self.requestedBy : requestedBy // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,snapshot: null == snapshot ? _self._snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,effectiveAt: freezed == effectiveAt ? _self.effectiveAt : effectiveAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$OrganizationUsageSummary {

@JsonKey(name: 'owner_type') String get ownerType;@JsonKey(name: 'owner_id') String get ownerId;@JsonKey(name: 'plan_id') String? get planId;@JsonKey(name: 'plan_name') String? get planName;@JsonKey(name: 'occupied_seats') int get occupiedSeats;@JsonKey(name: 'max_org_seats') int? get maxOrgSeats;@JsonKey(name: 'workspace_count') int get workspaceCount;@JsonKey(name: 'max_workspace_members') int get maxWorkspaceMembers;@JsonKey(name: 'max_team_members') int? get maxTeamMembers;@JsonKey(name: 'used_storage_bytes') int get usedStorageBytes;@JsonKey(name: 'max_storage_bytes') int? get maxStorageBytes;@JsonKey(name: 'max_attachment_bytes') int? get maxAttachmentBytes;@JsonKey(name: 'used_ai_today') int get usedAiToday;@JsonKey(name: 'daily_ai_limit') int? get dailyAiLimit;@JsonKey(name: 'remaining_ai_today') int? get remainingAiToday;
/// Create a copy of OrganizationUsageSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizationUsageSummaryCopyWith<OrganizationUsageSummary> get copyWith => _$OrganizationUsageSummaryCopyWithImpl<OrganizationUsageSummary>(this as OrganizationUsageSummary, _$identity);

  /// Serializes this OrganizationUsageSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrganizationUsageSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizationUsageSummary&&(identical(other.ownerType, _this.ownerType) || other.ownerType == _this.ownerType)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.occupiedSeats, _this.occupiedSeats) || other.occupiedSeats == _this.occupiedSeats)&&(identical(other.maxOrgSeats, _this.maxOrgSeats) || other.maxOrgSeats == _this.maxOrgSeats)&&(identical(other.workspaceCount, _this.workspaceCount) || other.workspaceCount == _this.workspaceCount)&&(identical(other.maxWorkspaceMembers, _this.maxWorkspaceMembers) || other.maxWorkspaceMembers == _this.maxWorkspaceMembers)&&(identical(other.maxTeamMembers, _this.maxTeamMembers) || other.maxTeamMembers == _this.maxTeamMembers)&&(identical(other.usedStorageBytes, _this.usedStorageBytes) || other.usedStorageBytes == _this.usedStorageBytes)&&(identical(other.maxStorageBytes, _this.maxStorageBytes) || other.maxStorageBytes == _this.maxStorageBytes)&&(identical(other.maxAttachmentBytes, _this.maxAttachmentBytes) || other.maxAttachmentBytes == _this.maxAttachmentBytes)&&(identical(other.usedAiToday, _this.usedAiToday) || other.usedAiToday == _this.usedAiToday)&&(identical(other.dailyAiLimit, _this.dailyAiLimit) || other.dailyAiLimit == _this.dailyAiLimit)&&(identical(other.remainingAiToday, _this.remainingAiToday) || other.remainingAiToday == _this.remainingAiToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrganizationUsageSummary;
  return Object.hash(runtimeType,_this.ownerType,_this.ownerId,_this.planId,_this.planName,_this.occupiedSeats,_this.maxOrgSeats,_this.workspaceCount,_this.maxWorkspaceMembers,_this.maxTeamMembers,_this.usedStorageBytes,_this.maxStorageBytes,_this.maxAttachmentBytes,_this.usedAiToday,_this.dailyAiLimit,_this.remainingAiToday);
}

@override
String toString() {
  final _this = this as OrganizationUsageSummary;
  return 'OrganizationUsageSummary(ownerType: ${_this.ownerType}, ownerId: ${_this.ownerId}, planId: ${_this.planId}, planName: ${_this.planName}, occupiedSeats: ${_this.occupiedSeats}, maxOrgSeats: ${_this.maxOrgSeats}, workspaceCount: ${_this.workspaceCount}, maxWorkspaceMembers: ${_this.maxWorkspaceMembers}, maxTeamMembers: ${_this.maxTeamMembers}, usedStorageBytes: ${_this.usedStorageBytes}, maxStorageBytes: ${_this.maxStorageBytes}, maxAttachmentBytes: ${_this.maxAttachmentBytes}, usedAiToday: ${_this.usedAiToday}, dailyAiLimit: ${_this.dailyAiLimit}, remainingAiToday: ${_this.remainingAiToday})';
}


}

/// @nodoc
abstract mixin class $OrganizationUsageSummaryCopyWith<$Res>  {
  factory $OrganizationUsageSummaryCopyWith(OrganizationUsageSummary value, $Res Function(OrganizationUsageSummary) _then) = _$OrganizationUsageSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'owner_type') String ownerType,@JsonKey(name: 'owner_id') String ownerId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'occupied_seats') int occupiedSeats,@JsonKey(name: 'max_org_seats') int? maxOrgSeats,@JsonKey(name: 'workspace_count') int workspaceCount,@JsonKey(name: 'max_workspace_members') int maxWorkspaceMembers,@JsonKey(name: 'max_team_members') int? maxTeamMembers,@JsonKey(name: 'used_storage_bytes') int usedStorageBytes,@JsonKey(name: 'max_storage_bytes') int? maxStorageBytes,@JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,@JsonKey(name: 'used_ai_today') int usedAiToday,@JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,@JsonKey(name: 'remaining_ai_today') int? remainingAiToday
});




}
/// @nodoc
class _$OrganizationUsageSummaryCopyWithImpl<$Res>
    implements $OrganizationUsageSummaryCopyWith<$Res> {
  _$OrganizationUsageSummaryCopyWithImpl(this._self, this._then);

  final OrganizationUsageSummary _self;
  final $Res Function(OrganizationUsageSummary) _then;

/// Create a copy of OrganizationUsageSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerType = null,Object? ownerId = null,Object? planId = freezed,Object? planName = freezed,Object? occupiedSeats = null,Object? maxOrgSeats = freezed,Object? workspaceCount = null,Object? maxWorkspaceMembers = null,Object? maxTeamMembers = freezed,Object? usedStorageBytes = null,Object? maxStorageBytes = freezed,Object? maxAttachmentBytes = freezed,Object? usedAiToday = null,Object? dailyAiLimit = freezed,Object? remainingAiToday = freezed,}) {
  return _then(OrganizationUsageSummary(
ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,occupiedSeats: null == occupiedSeats ? _self.occupiedSeats : occupiedSeats // ignore: cast_nullable_to_non_nullable
as int,maxOrgSeats: freezed == maxOrgSeats ? _self.maxOrgSeats : maxOrgSeats // ignore: cast_nullable_to_non_nullable
as int?,workspaceCount: null == workspaceCount ? _self.workspaceCount : workspaceCount // ignore: cast_nullable_to_non_nullable
as int,maxWorkspaceMembers: null == maxWorkspaceMembers ? _self.maxWorkspaceMembers : maxWorkspaceMembers // ignore: cast_nullable_to_non_nullable
as int,maxTeamMembers: freezed == maxTeamMembers ? _self.maxTeamMembers : maxTeamMembers // ignore: cast_nullable_to_non_nullable
as int?,usedStorageBytes: null == usedStorageBytes ? _self.usedStorageBytes : usedStorageBytes // ignore: cast_nullable_to_non_nullable
as int,maxStorageBytes: freezed == maxStorageBytes ? _self.maxStorageBytes : maxStorageBytes // ignore: cast_nullable_to_non_nullable
as int?,maxAttachmentBytes: freezed == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int?,usedAiToday: null == usedAiToday ? _self.usedAiToday : usedAiToday // ignore: cast_nullable_to_non_nullable
as int,dailyAiLimit: freezed == dailyAiLimit ? _self.dailyAiLimit : dailyAiLimit // ignore: cast_nullable_to_non_nullable
as int?,remainingAiToday: freezed == remainingAiToday ? _self.remainingAiToday : remainingAiToday // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizationUsageSummary].
extension OrganizationUsageSummaryPatterns on OrganizationUsageSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizationUsageSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizationUsageSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizationUsageSummary value)  $default,){
final _that = this;
switch (_that) {
case _OrganizationUsageSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizationUsageSummary value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizationUsageSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'owner_type')  String ownerType, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'occupied_seats')  int occupiedSeats, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'workspace_count')  int workspaceCount, @JsonKey(name: 'max_workspace_members')  int maxWorkspaceMembers, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'used_storage_bytes')  int usedStorageBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'used_ai_today')  int usedAiToday, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'remaining_ai_today')  int? remainingAiToday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizationUsageSummary() when $default != null:
return $default(_that.ownerType,_that.ownerId,_that.planId,_that.planName,_that.occupiedSeats,_that.maxOrgSeats,_that.workspaceCount,_that.maxWorkspaceMembers,_that.maxTeamMembers,_that.usedStorageBytes,_that.maxStorageBytes,_that.maxAttachmentBytes,_that.usedAiToday,_that.dailyAiLimit,_that.remainingAiToday);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'owner_type')  String ownerType, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'occupied_seats')  int occupiedSeats, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'workspace_count')  int workspaceCount, @JsonKey(name: 'max_workspace_members')  int maxWorkspaceMembers, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'used_storage_bytes')  int usedStorageBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'used_ai_today')  int usedAiToday, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'remaining_ai_today')  int? remainingAiToday)  $default,) {final _that = this;
switch (_that) {
case _OrganizationUsageSummary():
return $default(_that.ownerType,_that.ownerId,_that.planId,_that.planName,_that.occupiedSeats,_that.maxOrgSeats,_that.workspaceCount,_that.maxWorkspaceMembers,_that.maxTeamMembers,_that.usedStorageBytes,_that.maxStorageBytes,_that.maxAttachmentBytes,_that.usedAiToday,_that.dailyAiLimit,_that.remainingAiToday);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'owner_type')  String ownerType, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'occupied_seats')  int occupiedSeats, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'workspace_count')  int workspaceCount, @JsonKey(name: 'max_workspace_members')  int maxWorkspaceMembers, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'used_storage_bytes')  int usedStorageBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'used_ai_today')  int usedAiToday, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'remaining_ai_today')  int? remainingAiToday)?  $default,) {final _that = this;
switch (_that) {
case _OrganizationUsageSummary() when $default != null:
return $default(_that.ownerType,_that.ownerId,_that.planId,_that.planName,_that.occupiedSeats,_that.maxOrgSeats,_that.workspaceCount,_that.maxWorkspaceMembers,_that.maxTeamMembers,_that.usedStorageBytes,_that.maxStorageBytes,_that.maxAttachmentBytes,_that.usedAiToday,_that.dailyAiLimit,_that.remainingAiToday);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizationUsageSummary implements OrganizationUsageSummary {
  const _OrganizationUsageSummary({@JsonKey(name: 'owner_type') this.ownerType = 'organization', @JsonKey(name: 'owner_id') this.ownerId = '', @JsonKey(name: 'plan_id') this.planId, @JsonKey(name: 'plan_name') this.planName, @JsonKey(name: 'occupied_seats') this.occupiedSeats = 0, @JsonKey(name: 'max_org_seats') this.maxOrgSeats, @JsonKey(name: 'workspace_count') this.workspaceCount = 0, @JsonKey(name: 'max_workspace_members') this.maxWorkspaceMembers = 0, @JsonKey(name: 'max_team_members') this.maxTeamMembers, @JsonKey(name: 'used_storage_bytes') this.usedStorageBytes = 0, @JsonKey(name: 'max_storage_bytes') this.maxStorageBytes, @JsonKey(name: 'max_attachment_bytes') this.maxAttachmentBytes, @JsonKey(name: 'used_ai_today') this.usedAiToday = 0, @JsonKey(name: 'daily_ai_limit') this.dailyAiLimit, @JsonKey(name: 'remaining_ai_today') this.remainingAiToday});
  factory _OrganizationUsageSummary.fromJson(Map<String, dynamic> json) => _$OrganizationUsageSummaryFromJson(json);

@override@JsonKey(name: 'owner_type') final  String ownerType;
@override@JsonKey(name: 'owner_id') final  String ownerId;
@override@JsonKey(name: 'plan_id') final  String? planId;
@override@JsonKey(name: 'plan_name') final  String? planName;
@override@JsonKey(name: 'occupied_seats') final  int occupiedSeats;
@override@JsonKey(name: 'max_org_seats') final  int? maxOrgSeats;
@override@JsonKey(name: 'workspace_count') final  int workspaceCount;
@override@JsonKey(name: 'max_workspace_members') final  int maxWorkspaceMembers;
@override@JsonKey(name: 'max_team_members') final  int? maxTeamMembers;
@override@JsonKey(name: 'used_storage_bytes') final  int usedStorageBytes;
@override@JsonKey(name: 'max_storage_bytes') final  int? maxStorageBytes;
@override@JsonKey(name: 'max_attachment_bytes') final  int? maxAttachmentBytes;
@override@JsonKey(name: 'used_ai_today') final  int usedAiToday;
@override@JsonKey(name: 'daily_ai_limit') final  int? dailyAiLimit;
@override@JsonKey(name: 'remaining_ai_today') final  int? remainingAiToday;

/// Create a copy of OrganizationUsageSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizationUsageSummaryCopyWith<_OrganizationUsageSummary> get copyWith => __$OrganizationUsageSummaryCopyWithImpl<_OrganizationUsageSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizationUsageSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizationUsageSummary&&(identical(other.ownerType, ownerType) || other.ownerType == ownerType)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.occupiedSeats, occupiedSeats) || other.occupiedSeats == occupiedSeats)&&(identical(other.maxOrgSeats, maxOrgSeats) || other.maxOrgSeats == maxOrgSeats)&&(identical(other.workspaceCount, workspaceCount) || other.workspaceCount == workspaceCount)&&(identical(other.maxWorkspaceMembers, maxWorkspaceMembers) || other.maxWorkspaceMembers == maxWorkspaceMembers)&&(identical(other.maxTeamMembers, maxTeamMembers) || other.maxTeamMembers == maxTeamMembers)&&(identical(other.usedStorageBytes, usedStorageBytes) || other.usedStorageBytes == usedStorageBytes)&&(identical(other.maxStorageBytes, maxStorageBytes) || other.maxStorageBytes == maxStorageBytes)&&(identical(other.maxAttachmentBytes, maxAttachmentBytes) || other.maxAttachmentBytes == maxAttachmentBytes)&&(identical(other.usedAiToday, usedAiToday) || other.usedAiToday == usedAiToday)&&(identical(other.dailyAiLimit, dailyAiLimit) || other.dailyAiLimit == dailyAiLimit)&&(identical(other.remainingAiToday, remainingAiToday) || other.remainingAiToday == remainingAiToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ownerType,ownerId,planId,planName,occupiedSeats,maxOrgSeats,workspaceCount,maxWorkspaceMembers,maxTeamMembers,usedStorageBytes,maxStorageBytes,maxAttachmentBytes,usedAiToday,dailyAiLimit,remainingAiToday);
}

@override
String toString() {
    return 'OrganizationUsageSummary(ownerType: $ownerType, ownerId: $ownerId, planId: $planId, planName: $planName, occupiedSeats: $occupiedSeats, maxOrgSeats: $maxOrgSeats, workspaceCount: $workspaceCount, maxWorkspaceMembers: $maxWorkspaceMembers, maxTeamMembers: $maxTeamMembers, usedStorageBytes: $usedStorageBytes, maxStorageBytes: $maxStorageBytes, maxAttachmentBytes: $maxAttachmentBytes, usedAiToday: $usedAiToday, dailyAiLimit: $dailyAiLimit, remainingAiToday: $remainingAiToday)';
}


}

/// @nodoc
abstract mixin class _$OrganizationUsageSummaryCopyWith<$Res> implements $OrganizationUsageSummaryCopyWith<$Res> {
  factory _$OrganizationUsageSummaryCopyWith(_OrganizationUsageSummary value, $Res Function(_OrganizationUsageSummary) _then) = __$OrganizationUsageSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'owner_type') String ownerType,@JsonKey(name: 'owner_id') String ownerId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'occupied_seats') int occupiedSeats,@JsonKey(name: 'max_org_seats') int? maxOrgSeats,@JsonKey(name: 'workspace_count') int workspaceCount,@JsonKey(name: 'max_workspace_members') int maxWorkspaceMembers,@JsonKey(name: 'max_team_members') int? maxTeamMembers,@JsonKey(name: 'used_storage_bytes') int usedStorageBytes,@JsonKey(name: 'max_storage_bytes') int? maxStorageBytes,@JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,@JsonKey(name: 'used_ai_today') int usedAiToday,@JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,@JsonKey(name: 'remaining_ai_today') int? remainingAiToday
});




}
/// @nodoc
class __$OrganizationUsageSummaryCopyWithImpl<$Res>
    implements _$OrganizationUsageSummaryCopyWith<$Res> {
  __$OrganizationUsageSummaryCopyWithImpl(this._self, this._then);

  final _OrganizationUsageSummary _self;
  final $Res Function(_OrganizationUsageSummary) _then;

/// Create a copy of OrganizationUsageSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerType = null,Object? ownerId = null,Object? planId = freezed,Object? planName = freezed,Object? occupiedSeats = null,Object? maxOrgSeats = freezed,Object? workspaceCount = null,Object? maxWorkspaceMembers = null,Object? maxTeamMembers = freezed,Object? usedStorageBytes = null,Object? maxStorageBytes = freezed,Object? maxAttachmentBytes = freezed,Object? usedAiToday = null,Object? dailyAiLimit = freezed,Object? remainingAiToday = freezed,}) {
  return _then(_OrganizationUsageSummary(
ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,occupiedSeats: null == occupiedSeats ? _self.occupiedSeats : occupiedSeats // ignore: cast_nullable_to_non_nullable
as int,maxOrgSeats: freezed == maxOrgSeats ? _self.maxOrgSeats : maxOrgSeats // ignore: cast_nullable_to_non_nullable
as int?,workspaceCount: null == workspaceCount ? _self.workspaceCount : workspaceCount // ignore: cast_nullable_to_non_nullable
as int,maxWorkspaceMembers: null == maxWorkspaceMembers ? _self.maxWorkspaceMembers : maxWorkspaceMembers // ignore: cast_nullable_to_non_nullable
as int,maxTeamMembers: freezed == maxTeamMembers ? _self.maxTeamMembers : maxTeamMembers // ignore: cast_nullable_to_non_nullable
as int?,usedStorageBytes: null == usedStorageBytes ? _self.usedStorageBytes : usedStorageBytes // ignore: cast_nullable_to_non_nullable
as int,maxStorageBytes: freezed == maxStorageBytes ? _self.maxStorageBytes : maxStorageBytes // ignore: cast_nullable_to_non_nullable
as int?,maxAttachmentBytes: freezed == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int?,usedAiToday: null == usedAiToday ? _self.usedAiToday : usedAiToday // ignore: cast_nullable_to_non_nullable
as int,dailyAiLimit: freezed == dailyAiLimit ? _self.dailyAiLimit : dailyAiLimit // ignore: cast_nullable_to_non_nullable
as int?,remainingAiToday: freezed == remainingAiToday ? _self.remainingAiToday : remainingAiToday // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$OrganizationAuditLog {

@JsonKey(name: 'log_id') String get logId;@JsonKey(name: 'org_id') String get orgId;@JsonKey(name: 'actor_user_id') String get actorUserId;@JsonKey(name: 'actor_label') String get actorLabel; String get action;@JsonKey(name: 'target_type') String get targetType;@JsonKey(name: 'target_id') String? get targetId; String get summary; Map<String, dynamic> get meta;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of OrganizationAuditLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizationAuditLogCopyWith<OrganizationAuditLog> get copyWith => _$OrganizationAuditLogCopyWithImpl<OrganizationAuditLog>(this as OrganizationAuditLog, _$identity);

  /// Serializes this OrganizationAuditLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrganizationAuditLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizationAuditLog&&(identical(other.logId, _this.logId) || other.logId == _this.logId)&&(identical(other.orgId, _this.orgId) || other.orgId == _this.orgId)&&(identical(other.actorUserId, _this.actorUserId) || other.actorUserId == _this.actorUserId)&&(identical(other.actorLabel, _this.actorLabel) || other.actorLabel == _this.actorLabel)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.meta, _this.meta)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrganizationAuditLog;
  return Object.hash(runtimeType,_this.logId,_this.orgId,_this.actorUserId,_this.actorLabel,_this.action,_this.targetType,_this.targetId,_this.summary,const DeepCollectionEquality().hash(_this.meta),_this.createdAt);
}

@override
String toString() {
  final _this = this as OrganizationAuditLog;
  return 'OrganizationAuditLog(logId: ${_this.logId}, orgId: ${_this.orgId}, actorUserId: ${_this.actorUserId}, actorLabel: ${_this.actorLabel}, action: ${_this.action}, targetType: ${_this.targetType}, targetId: ${_this.targetId}, summary: ${_this.summary}, meta: ${_this.meta}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $OrganizationAuditLogCopyWith<$Res>  {
  factory $OrganizationAuditLogCopyWith(OrganizationAuditLog value, $Res Function(OrganizationAuditLog) _then) = _$OrganizationAuditLogCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'log_id') String logId,@JsonKey(name: 'org_id') String orgId,@JsonKey(name: 'actor_user_id') String actorUserId,@JsonKey(name: 'actor_label') String actorLabel, String action,@JsonKey(name: 'target_type') String targetType,@JsonKey(name: 'target_id') String? targetId, String summary, Map<String, dynamic> meta,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$OrganizationAuditLogCopyWithImpl<$Res>
    implements $OrganizationAuditLogCopyWith<$Res> {
  _$OrganizationAuditLogCopyWithImpl(this._self, this._then);

  final OrganizationAuditLog _self;
  final $Res Function(OrganizationAuditLog) _then;

/// Create a copy of OrganizationAuditLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? logId = null,Object? orgId = null,Object? actorUserId = null,Object? actorLabel = null,Object? action = null,Object? targetType = null,Object? targetId = freezed,Object? summary = null,Object? meta = null,Object? createdAt = freezed,}) {
  return _then(OrganizationAuditLog(
logId: null == logId ? _self.logId : logId // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,actorUserId: null == actorUserId ? _self.actorUserId : actorUserId // ignore: cast_nullable_to_non_nullable
as String,actorLabel: null == actorLabel ? _self.actorLabel : actorLabel // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizationAuditLog].
extension OrganizationAuditLogPatterns on OrganizationAuditLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizationAuditLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizationAuditLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizationAuditLog value)  $default,){
final _that = this;
switch (_that) {
case _OrganizationAuditLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizationAuditLog value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizationAuditLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'log_id')  String logId, @JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'actor_user_id')  String actorUserId, @JsonKey(name: 'actor_label')  String actorLabel,  String action, @JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String? targetId,  String summary,  Map<String, dynamic> meta, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizationAuditLog() when $default != null:
return $default(_that.logId,_that.orgId,_that.actorUserId,_that.actorLabel,_that.action,_that.targetType,_that.targetId,_that.summary,_that.meta,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'log_id')  String logId, @JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'actor_user_id')  String actorUserId, @JsonKey(name: 'actor_label')  String actorLabel,  String action, @JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String? targetId,  String summary,  Map<String, dynamic> meta, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrganizationAuditLog():
return $default(_that.logId,_that.orgId,_that.actorUserId,_that.actorLabel,_that.action,_that.targetType,_that.targetId,_that.summary,_that.meta,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'log_id')  String logId, @JsonKey(name: 'org_id')  String orgId, @JsonKey(name: 'actor_user_id')  String actorUserId, @JsonKey(name: 'actor_label')  String actorLabel,  String action, @JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String? targetId,  String summary,  Map<String, dynamic> meta, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrganizationAuditLog() when $default != null:
return $default(_that.logId,_that.orgId,_that.actorUserId,_that.actorLabel,_that.action,_that.targetType,_that.targetId,_that.summary,_that.meta,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizationAuditLog implements OrganizationAuditLog {
  const _OrganizationAuditLog({@JsonKey(name: 'log_id') required this.logId, @JsonKey(name: 'org_id') required this.orgId, @JsonKey(name: 'actor_user_id') this.actorUserId = '', @JsonKey(name: 'actor_label') this.actorLabel = '', required this.action, @JsonKey(name: 'target_type') this.targetType = '', @JsonKey(name: 'target_id') this.targetId, this.summary = '',  Map<String, dynamic> meta = const <String, dynamic>{}, @JsonKey(name: 'created_at') this.createdAt}): _meta = meta;
  factory _OrganizationAuditLog.fromJson(Map<String, dynamic> json) => _$OrganizationAuditLogFromJson(json);

@override@JsonKey(name: 'log_id') final  String logId;
@override@JsonKey(name: 'org_id') final  String orgId;
@override@JsonKey(name: 'actor_user_id') final  String actorUserId;
@override@JsonKey(name: 'actor_label') final  String actorLabel;
@override final  String action;
@override@JsonKey(name: 'target_type') final  String targetType;
@override@JsonKey(name: 'target_id') final  String? targetId;
@override@JsonKey() final  String summary;
 final  Map<String, dynamic> _meta;
@override@JsonKey() Map<String, dynamic> get meta {
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_meta);
}

@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of OrganizationAuditLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizationAuditLogCopyWith<_OrganizationAuditLog> get copyWith => __$OrganizationAuditLogCopyWithImpl<_OrganizationAuditLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizationAuditLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizationAuditLog&&(identical(other.logId, logId) || other.logId == logId)&&(identical(other.orgId, orgId) || other.orgId == orgId)&&(identical(other.actorUserId, actorUserId) || other.actorUserId == actorUserId)&&(identical(other.actorLabel, actorLabel) || other.actorLabel == actorLabel)&&(identical(other.action, action) || other.action == action)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.meta, _meta)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,logId,orgId,actorUserId,actorLabel,action,targetType,targetId,summary,const DeepCollectionEquality().hash(_meta),createdAt);
}

@override
String toString() {
    return 'OrganizationAuditLog(logId: $logId, orgId: $orgId, actorUserId: $actorUserId, actorLabel: $actorLabel, action: $action, targetType: $targetType, targetId: $targetId, summary: $summary, meta: $meta, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrganizationAuditLogCopyWith<$Res> implements $OrganizationAuditLogCopyWith<$Res> {
  factory _$OrganizationAuditLogCopyWith(_OrganizationAuditLog value, $Res Function(_OrganizationAuditLog) _then) = __$OrganizationAuditLogCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'log_id') String logId,@JsonKey(name: 'org_id') String orgId,@JsonKey(name: 'actor_user_id') String actorUserId,@JsonKey(name: 'actor_label') String actorLabel, String action,@JsonKey(name: 'target_type') String targetType,@JsonKey(name: 'target_id') String? targetId, String summary, Map<String, dynamic> meta,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$OrganizationAuditLogCopyWithImpl<$Res>
    implements _$OrganizationAuditLogCopyWith<$Res> {
  __$OrganizationAuditLogCopyWithImpl(this._self, this._then);

  final _OrganizationAuditLog _self;
  final $Res Function(_OrganizationAuditLog) _then;

/// Create a copy of OrganizationAuditLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? logId = null,Object? orgId = null,Object? actorUserId = null,Object? actorLabel = null,Object? action = null,Object? targetType = null,Object? targetId = freezed,Object? summary = null,Object? meta = null,Object? createdAt = freezed,}) {
  return _then(_OrganizationAuditLog(
logId: null == logId ? _self.logId : logId // ignore: cast_nullable_to_non_nullable
as String,orgId: null == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String,actorUserId: null == actorUserId ? _self.actorUserId : actorUserId // ignore: cast_nullable_to_non_nullable
as String,actorLabel: null == actorLabel ? _self.actorLabel : actorLabel // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$BotScopeGrant {

@JsonKey(name: 'grant_id') String get grantId;@JsonKey(name: 'token_id') String get tokenId;@JsonKey(name: 'scope_id') String get scopeId; String get status; List<String> get permissions;@JsonKey(name: 'resource_owner_type') String get resourceOwnerType;@JsonKey(name: 'resource_owner_id') String get resourceOwnerId;@JsonKey(name: 'granted_by') String get grantedBy;@JsonKey(name: 'approved_by') String? get approvedBy;@JsonKey(name: 'expires_at') DateTime? get expiresAt;@JsonKey(name: 'grant_version') int get grantVersion;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;@JsonKey(name: 'revoked_at') DateTime? get revokedAt;@JsonKey(name: 'token_name') String? get tokenName;@JsonKey(name: 'token_prefix') String? get tokenPrefix;@JsonKey(name: 'bot_kind') String? get botKind;@JsonKey(name: 'organization_id') String? get organizationId;@JsonKey(name: 'token_revoked_at') DateTime? get tokenRevokedAt;@JsonKey(name: 'token_permissions') List<String> get tokenPermissions;
/// Create a copy of BotScopeGrant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BotScopeGrantCopyWith<BotScopeGrant> get copyWith => _$BotScopeGrantCopyWithImpl<BotScopeGrant>(this as BotScopeGrant, _$identity);

  /// Serializes this BotScopeGrant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BotScopeGrant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BotScopeGrant&&(identical(other.grantId, _this.grantId) || other.grantId == _this.grantId)&&(identical(other.tokenId, _this.tokenId) || other.tokenId == _this.tokenId)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions)&&(identical(other.resourceOwnerType, _this.resourceOwnerType) || other.resourceOwnerType == _this.resourceOwnerType)&&(identical(other.resourceOwnerId, _this.resourceOwnerId) || other.resourceOwnerId == _this.resourceOwnerId)&&(identical(other.grantedBy, _this.grantedBy) || other.grantedBy == _this.grantedBy)&&(identical(other.approvedBy, _this.approvedBy) || other.approvedBy == _this.approvedBy)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.grantVersion, _this.grantVersion) || other.grantVersion == _this.grantVersion)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.revokedAt, _this.revokedAt) || other.revokedAt == _this.revokedAt)&&(identical(other.tokenName, _this.tokenName) || other.tokenName == _this.tokenName)&&(identical(other.tokenPrefix, _this.tokenPrefix) || other.tokenPrefix == _this.tokenPrefix)&&(identical(other.botKind, _this.botKind) || other.botKind == _this.botKind)&&(identical(other.organizationId, _this.organizationId) || other.organizationId == _this.organizationId)&&(identical(other.tokenRevokedAt, _this.tokenRevokedAt) || other.tokenRevokedAt == _this.tokenRevokedAt)&&const DeepCollectionEquality().equals(other.tokenPermissions, _this.tokenPermissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BotScopeGrant;
  return Object.hashAll([runtimeType,_this.grantId,_this.tokenId,_this.scopeId,_this.status,const DeepCollectionEquality().hash(_this.permissions),_this.resourceOwnerType,_this.resourceOwnerId,_this.grantedBy,_this.approvedBy,_this.expiresAt,_this.grantVersion,_this.createdAt,_this.updatedAt,_this.revokedAt,_this.tokenName,_this.tokenPrefix,_this.botKind,_this.organizationId,_this.tokenRevokedAt,const DeepCollectionEquality().hash(_this.tokenPermissions)]);
}

@override
String toString() {
  final _this = this as BotScopeGrant;
  return 'BotScopeGrant(grantId: ${_this.grantId}, tokenId: ${_this.tokenId}, scopeId: ${_this.scopeId}, status: ${_this.status}, permissions: ${_this.permissions}, resourceOwnerType: ${_this.resourceOwnerType}, resourceOwnerId: ${_this.resourceOwnerId}, grantedBy: ${_this.grantedBy}, approvedBy: ${_this.approvedBy}, expiresAt: ${_this.expiresAt}, grantVersion: ${_this.grantVersion}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, revokedAt: ${_this.revokedAt}, tokenName: ${_this.tokenName}, tokenPrefix: ${_this.tokenPrefix}, botKind: ${_this.botKind}, organizationId: ${_this.organizationId}, tokenRevokedAt: ${_this.tokenRevokedAt}, tokenPermissions: ${_this.tokenPermissions})';
}


}

/// @nodoc
abstract mixin class $BotScopeGrantCopyWith<$Res>  {
  factory $BotScopeGrantCopyWith(BotScopeGrant value, $Res Function(BotScopeGrant) _then) = _$BotScopeGrantCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'grant_id') String grantId,@JsonKey(name: 'token_id') String tokenId,@JsonKey(name: 'scope_id') String scopeId, String status, List<String> permissions,@JsonKey(name: 'resource_owner_type') String resourceOwnerType,@JsonKey(name: 'resource_owner_id') String resourceOwnerId,@JsonKey(name: 'granted_by') String grantedBy,@JsonKey(name: 'approved_by') String? approvedBy,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'grant_version') int grantVersion,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'token_name') String? tokenName,@JsonKey(name: 'token_prefix') String? tokenPrefix,@JsonKey(name: 'bot_kind') String? botKind,@JsonKey(name: 'organization_id') String? organizationId,@JsonKey(name: 'token_revoked_at') DateTime? tokenRevokedAt,@JsonKey(name: 'token_permissions') List<String> tokenPermissions
});




}
/// @nodoc
class _$BotScopeGrantCopyWithImpl<$Res>
    implements $BotScopeGrantCopyWith<$Res> {
  _$BotScopeGrantCopyWithImpl(this._self, this._then);

  final BotScopeGrant _self;
  final $Res Function(BotScopeGrant) _then;

/// Create a copy of BotScopeGrant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? grantId = null,Object? tokenId = null,Object? scopeId = null,Object? status = null,Object? permissions = null,Object? resourceOwnerType = null,Object? resourceOwnerId = null,Object? grantedBy = null,Object? approvedBy = freezed,Object? expiresAt = freezed,Object? grantVersion = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? revokedAt = freezed,Object? tokenName = freezed,Object? tokenPrefix = freezed,Object? botKind = freezed,Object? organizationId = freezed,Object? tokenRevokedAt = freezed,Object? tokenPermissions = null,}) {
  return _then(BotScopeGrant(
grantId: null == grantId ? _self.grantId : grantId // ignore: cast_nullable_to_non_nullable
as String,tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,resourceOwnerType: null == resourceOwnerType ? _self.resourceOwnerType : resourceOwnerType // ignore: cast_nullable_to_non_nullable
as String,resourceOwnerId: null == resourceOwnerId ? _self.resourceOwnerId : resourceOwnerId // ignore: cast_nullable_to_non_nullable
as String,grantedBy: null == grantedBy ? _self.grantedBy : grantedBy // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,grantVersion: null == grantVersion ? _self.grantVersion : grantVersion // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tokenName: freezed == tokenName ? _self.tokenName : tokenName // ignore: cast_nullable_to_non_nullable
as String?,tokenPrefix: freezed == tokenPrefix ? _self.tokenPrefix : tokenPrefix // ignore: cast_nullable_to_non_nullable
as String?,botKind: freezed == botKind ? _self.botKind : botKind // ignore: cast_nullable_to_non_nullable
as String?,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,tokenRevokedAt: freezed == tokenRevokedAt ? _self.tokenRevokedAt : tokenRevokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tokenPermissions: null == tokenPermissions ? _self.tokenPermissions : tokenPermissions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [BotScopeGrant].
extension BotScopeGrantPatterns on BotScopeGrant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BotScopeGrant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BotScopeGrant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BotScopeGrant value)  $default,){
final _that = this;
switch (_that) {
case _BotScopeGrant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BotScopeGrant value)?  $default,){
final _that = this;
switch (_that) {
case _BotScopeGrant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'grant_id')  String grantId, @JsonKey(name: 'token_id')  String tokenId, @JsonKey(name: 'scope_id')  String scopeId,  String status,  List<String> permissions, @JsonKey(name: 'resource_owner_type')  String resourceOwnerType, @JsonKey(name: 'resource_owner_id')  String resourceOwnerId, @JsonKey(name: 'granted_by')  String grantedBy, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'grant_version')  int grantVersion, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'token_name')  String? tokenName, @JsonKey(name: 'token_prefix')  String? tokenPrefix, @JsonKey(name: 'bot_kind')  String? botKind, @JsonKey(name: 'organization_id')  String? organizationId, @JsonKey(name: 'token_revoked_at')  DateTime? tokenRevokedAt, @JsonKey(name: 'token_permissions')  List<String> tokenPermissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BotScopeGrant() when $default != null:
return $default(_that.grantId,_that.tokenId,_that.scopeId,_that.status,_that.permissions,_that.resourceOwnerType,_that.resourceOwnerId,_that.grantedBy,_that.approvedBy,_that.expiresAt,_that.grantVersion,_that.createdAt,_that.updatedAt,_that.revokedAt,_that.tokenName,_that.tokenPrefix,_that.botKind,_that.organizationId,_that.tokenRevokedAt,_that.tokenPermissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'grant_id')  String grantId, @JsonKey(name: 'token_id')  String tokenId, @JsonKey(name: 'scope_id')  String scopeId,  String status,  List<String> permissions, @JsonKey(name: 'resource_owner_type')  String resourceOwnerType, @JsonKey(name: 'resource_owner_id')  String resourceOwnerId, @JsonKey(name: 'granted_by')  String grantedBy, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'grant_version')  int grantVersion, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'token_name')  String? tokenName, @JsonKey(name: 'token_prefix')  String? tokenPrefix, @JsonKey(name: 'bot_kind')  String? botKind, @JsonKey(name: 'organization_id')  String? organizationId, @JsonKey(name: 'token_revoked_at')  DateTime? tokenRevokedAt, @JsonKey(name: 'token_permissions')  List<String> tokenPermissions)  $default,) {final _that = this;
switch (_that) {
case _BotScopeGrant():
return $default(_that.grantId,_that.tokenId,_that.scopeId,_that.status,_that.permissions,_that.resourceOwnerType,_that.resourceOwnerId,_that.grantedBy,_that.approvedBy,_that.expiresAt,_that.grantVersion,_that.createdAt,_that.updatedAt,_that.revokedAt,_that.tokenName,_that.tokenPrefix,_that.botKind,_that.organizationId,_that.tokenRevokedAt,_that.tokenPermissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'grant_id')  String grantId, @JsonKey(name: 'token_id')  String tokenId, @JsonKey(name: 'scope_id')  String scopeId,  String status,  List<String> permissions, @JsonKey(name: 'resource_owner_type')  String resourceOwnerType, @JsonKey(name: 'resource_owner_id')  String resourceOwnerId, @JsonKey(name: 'granted_by')  String grantedBy, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'grant_version')  int grantVersion, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'token_name')  String? tokenName, @JsonKey(name: 'token_prefix')  String? tokenPrefix, @JsonKey(name: 'bot_kind')  String? botKind, @JsonKey(name: 'organization_id')  String? organizationId, @JsonKey(name: 'token_revoked_at')  DateTime? tokenRevokedAt, @JsonKey(name: 'token_permissions')  List<String> tokenPermissions)?  $default,) {final _that = this;
switch (_that) {
case _BotScopeGrant() when $default != null:
return $default(_that.grantId,_that.tokenId,_that.scopeId,_that.status,_that.permissions,_that.resourceOwnerType,_that.resourceOwnerId,_that.grantedBy,_that.approvedBy,_that.expiresAt,_that.grantVersion,_that.createdAt,_that.updatedAt,_that.revokedAt,_that.tokenName,_that.tokenPrefix,_that.botKind,_that.organizationId,_that.tokenRevokedAt,_that.tokenPermissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BotScopeGrant implements BotScopeGrant {
  const _BotScopeGrant({@JsonKey(name: 'grant_id') required this.grantId, @JsonKey(name: 'token_id') required this.tokenId, @JsonKey(name: 'scope_id') required this.scopeId, this.status = 'active',  List<String> permissions = const <String>[], @JsonKey(name: 'resource_owner_type') this.resourceOwnerType = 'user', @JsonKey(name: 'resource_owner_id') this.resourceOwnerId = '', @JsonKey(name: 'granted_by') this.grantedBy = '', @JsonKey(name: 'approved_by') this.approvedBy, @JsonKey(name: 'expires_at') this.expiresAt, @JsonKey(name: 'grant_version') this.grantVersion = 1, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'revoked_at') this.revokedAt, @JsonKey(name: 'token_name') this.tokenName, @JsonKey(name: 'token_prefix') this.tokenPrefix, @JsonKey(name: 'bot_kind') this.botKind, @JsonKey(name: 'organization_id') this.organizationId, @JsonKey(name: 'token_revoked_at') this.tokenRevokedAt, @JsonKey(name: 'token_permissions')  List<String> tokenPermissions = const <String>[]}): _permissions = permissions,_tokenPermissions = tokenPermissions;
  factory _BotScopeGrant.fromJson(Map<String, dynamic> json) => _$BotScopeGrantFromJson(json);

@override@JsonKey(name: 'grant_id') final  String grantId;
@override@JsonKey(name: 'token_id') final  String tokenId;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey() final  String status;
 final  List<String> _permissions;
@override@JsonKey() List<String> get permissions {
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permissions);
}

@override@JsonKey(name: 'resource_owner_type') final  String resourceOwnerType;
@override@JsonKey(name: 'resource_owner_id') final  String resourceOwnerId;
@override@JsonKey(name: 'granted_by') final  String grantedBy;
@override@JsonKey(name: 'approved_by') final  String? approvedBy;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;
@override@JsonKey(name: 'grant_version') final  int grantVersion;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override@JsonKey(name: 'revoked_at') final  DateTime? revokedAt;
@override@JsonKey(name: 'token_name') final  String? tokenName;
@override@JsonKey(name: 'token_prefix') final  String? tokenPrefix;
@override@JsonKey(name: 'bot_kind') final  String? botKind;
@override@JsonKey(name: 'organization_id') final  String? organizationId;
@override@JsonKey(name: 'token_revoked_at') final  DateTime? tokenRevokedAt;
 final  List<String> _tokenPermissions;
@override@JsonKey(name: 'token_permissions') List<String> get tokenPermissions {
  if (_tokenPermissions is EqualUnmodifiableListView) return _tokenPermissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tokenPermissions);
}


/// Create a copy of BotScopeGrant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BotScopeGrantCopyWith<_BotScopeGrant> get copyWith => __$BotScopeGrantCopyWithImpl<_BotScopeGrant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BotScopeGrantToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BotScopeGrant&&(identical(other.grantId, grantId) || other.grantId == grantId)&&(identical(other.tokenId, tokenId) || other.tokenId == tokenId)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.permissions, _permissions)&&(identical(other.resourceOwnerType, resourceOwnerType) || other.resourceOwnerType == resourceOwnerType)&&(identical(other.resourceOwnerId, resourceOwnerId) || other.resourceOwnerId == resourceOwnerId)&&(identical(other.grantedBy, grantedBy) || other.grantedBy == grantedBy)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.grantVersion, grantVersion) || other.grantVersion == grantVersion)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.tokenName, tokenName) || other.tokenName == tokenName)&&(identical(other.tokenPrefix, tokenPrefix) || other.tokenPrefix == tokenPrefix)&&(identical(other.botKind, botKind) || other.botKind == botKind)&&(identical(other.organizationId, organizationId) || other.organizationId == organizationId)&&(identical(other.tokenRevokedAt, tokenRevokedAt) || other.tokenRevokedAt == tokenRevokedAt)&&const DeepCollectionEquality().equals(other.tokenPermissions, _tokenPermissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,grantId,tokenId,scopeId,status,const DeepCollectionEquality().hash(_permissions),resourceOwnerType,resourceOwnerId,grantedBy,approvedBy,expiresAt,grantVersion,createdAt,updatedAt,revokedAt,tokenName,tokenPrefix,botKind,organizationId,tokenRevokedAt,const DeepCollectionEquality().hash(_tokenPermissions)]);
}

@override
String toString() {
    return 'BotScopeGrant(grantId: $grantId, tokenId: $tokenId, scopeId: $scopeId, status: $status, permissions: $permissions, resourceOwnerType: $resourceOwnerType, resourceOwnerId: $resourceOwnerId, grantedBy: $grantedBy, approvedBy: $approvedBy, expiresAt: $expiresAt, grantVersion: $grantVersion, createdAt: $createdAt, updatedAt: $updatedAt, revokedAt: $revokedAt, tokenName: $tokenName, tokenPrefix: $tokenPrefix, botKind: $botKind, organizationId: $organizationId, tokenRevokedAt: $tokenRevokedAt, tokenPermissions: $tokenPermissions)';
}


}

/// @nodoc
abstract mixin class _$BotScopeGrantCopyWith<$Res> implements $BotScopeGrantCopyWith<$Res> {
  factory _$BotScopeGrantCopyWith(_BotScopeGrant value, $Res Function(_BotScopeGrant) _then) = __$BotScopeGrantCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'grant_id') String grantId,@JsonKey(name: 'token_id') String tokenId,@JsonKey(name: 'scope_id') String scopeId, String status, List<String> permissions,@JsonKey(name: 'resource_owner_type') String resourceOwnerType,@JsonKey(name: 'resource_owner_id') String resourceOwnerId,@JsonKey(name: 'granted_by') String grantedBy,@JsonKey(name: 'approved_by') String? approvedBy,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'grant_version') int grantVersion,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'token_name') String? tokenName,@JsonKey(name: 'token_prefix') String? tokenPrefix,@JsonKey(name: 'bot_kind') String? botKind,@JsonKey(name: 'organization_id') String? organizationId,@JsonKey(name: 'token_revoked_at') DateTime? tokenRevokedAt,@JsonKey(name: 'token_permissions') List<String> tokenPermissions
});




}
/// @nodoc
class __$BotScopeGrantCopyWithImpl<$Res>
    implements _$BotScopeGrantCopyWith<$Res> {
  __$BotScopeGrantCopyWithImpl(this._self, this._then);

  final _BotScopeGrant _self;
  final $Res Function(_BotScopeGrant) _then;

/// Create a copy of BotScopeGrant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? grantId = null,Object? tokenId = null,Object? scopeId = null,Object? status = null,Object? permissions = null,Object? resourceOwnerType = null,Object? resourceOwnerId = null,Object? grantedBy = null,Object? approvedBy = freezed,Object? expiresAt = freezed,Object? grantVersion = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? revokedAt = freezed,Object? tokenName = freezed,Object? tokenPrefix = freezed,Object? botKind = freezed,Object? organizationId = freezed,Object? tokenRevokedAt = freezed,Object? tokenPermissions = null,}) {
  return _then(_BotScopeGrant(
grantId: null == grantId ? _self.grantId : grantId // ignore: cast_nullable_to_non_nullable
as String,tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,resourceOwnerType: null == resourceOwnerType ? _self.resourceOwnerType : resourceOwnerType // ignore: cast_nullable_to_non_nullable
as String,resourceOwnerId: null == resourceOwnerId ? _self.resourceOwnerId : resourceOwnerId // ignore: cast_nullable_to_non_nullable
as String,grantedBy: null == grantedBy ? _self.grantedBy : grantedBy // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,grantVersion: null == grantVersion ? _self.grantVersion : grantVersion // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tokenName: freezed == tokenName ? _self.tokenName : tokenName // ignore: cast_nullable_to_non_nullable
as String?,tokenPrefix: freezed == tokenPrefix ? _self.tokenPrefix : tokenPrefix // ignore: cast_nullable_to_non_nullable
as String?,botKind: freezed == botKind ? _self.botKind : botKind // ignore: cast_nullable_to_non_nullable
as String?,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,tokenRevokedAt: freezed == tokenRevokedAt ? _self.tokenRevokedAt : tokenRevokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tokenPermissions: null == tokenPermissions ? _self._tokenPermissions : tokenPermissions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$BotAuditLog {

@JsonKey(name: 'log_id') String get logId;@JsonKey(name: 'token_id') String get tokenId;@JsonKey(name: 'bot_kind') String get botKind;@JsonKey(name: 'org_id') String? get orgId;@JsonKey(name: 'scope_id') String? get scopeId;@JsonKey(name: 'actor_user_id') String? get actorUserId; String get action;@JsonKey(name: 'target_id') String? get targetId;@JsonKey(name: 'grant_version') int get grantVersion; String get decision; String get summary; Map<String, dynamic> get meta;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of BotAuditLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BotAuditLogCopyWith<BotAuditLog> get copyWith => _$BotAuditLogCopyWithImpl<BotAuditLog>(this as BotAuditLog, _$identity);

  /// Serializes this BotAuditLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BotAuditLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BotAuditLog&&(identical(other.logId, _this.logId) || other.logId == _this.logId)&&(identical(other.tokenId, _this.tokenId) || other.tokenId == _this.tokenId)&&(identical(other.botKind, _this.botKind) || other.botKind == _this.botKind)&&(identical(other.orgId, _this.orgId) || other.orgId == _this.orgId)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.actorUserId, _this.actorUserId) || other.actorUserId == _this.actorUserId)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.grantVersion, _this.grantVersion) || other.grantVersion == _this.grantVersion)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.meta, _this.meta)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BotAuditLog;
  return Object.hash(runtimeType,_this.logId,_this.tokenId,_this.botKind,_this.orgId,_this.scopeId,_this.actorUserId,_this.action,_this.targetId,_this.grantVersion,_this.decision,_this.summary,const DeepCollectionEquality().hash(_this.meta),_this.createdAt);
}

@override
String toString() {
  final _this = this as BotAuditLog;
  return 'BotAuditLog(logId: ${_this.logId}, tokenId: ${_this.tokenId}, botKind: ${_this.botKind}, orgId: ${_this.orgId}, scopeId: ${_this.scopeId}, actorUserId: ${_this.actorUserId}, action: ${_this.action}, targetId: ${_this.targetId}, grantVersion: ${_this.grantVersion}, decision: ${_this.decision}, summary: ${_this.summary}, meta: ${_this.meta}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $BotAuditLogCopyWith<$Res>  {
  factory $BotAuditLogCopyWith(BotAuditLog value, $Res Function(BotAuditLog) _then) = _$BotAuditLogCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'log_id') String logId,@JsonKey(name: 'token_id') String tokenId,@JsonKey(name: 'bot_kind') String botKind,@JsonKey(name: 'org_id') String? orgId,@JsonKey(name: 'scope_id') String? scopeId,@JsonKey(name: 'actor_user_id') String? actorUserId, String action,@JsonKey(name: 'target_id') String? targetId,@JsonKey(name: 'grant_version') int grantVersion, String decision, String summary, Map<String, dynamic> meta,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$BotAuditLogCopyWithImpl<$Res>
    implements $BotAuditLogCopyWith<$Res> {
  _$BotAuditLogCopyWithImpl(this._self, this._then);

  final BotAuditLog _self;
  final $Res Function(BotAuditLog) _then;

/// Create a copy of BotAuditLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? logId = null,Object? tokenId = null,Object? botKind = null,Object? orgId = freezed,Object? scopeId = freezed,Object? actorUserId = freezed,Object? action = null,Object? targetId = freezed,Object? grantVersion = null,Object? decision = null,Object? summary = null,Object? meta = null,Object? createdAt = freezed,}) {
  return _then(BotAuditLog(
logId: null == logId ? _self.logId : logId // ignore: cast_nullable_to_non_nullable
as String,tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,botKind: null == botKind ? _self.botKind : botKind // ignore: cast_nullable_to_non_nullable
as String,orgId: freezed == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String?,scopeId: freezed == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String?,actorUserId: freezed == actorUserId ? _self.actorUserId : actorUserId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,grantVersion: null == grantVersion ? _self.grantVersion : grantVersion // ignore: cast_nullable_to_non_nullable
as int,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BotAuditLog].
extension BotAuditLogPatterns on BotAuditLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BotAuditLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BotAuditLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BotAuditLog value)  $default,){
final _that = this;
switch (_that) {
case _BotAuditLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BotAuditLog value)?  $default,){
final _that = this;
switch (_that) {
case _BotAuditLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'log_id')  String logId, @JsonKey(name: 'token_id')  String tokenId, @JsonKey(name: 'bot_kind')  String botKind, @JsonKey(name: 'org_id')  String? orgId, @JsonKey(name: 'scope_id')  String? scopeId, @JsonKey(name: 'actor_user_id')  String? actorUserId,  String action, @JsonKey(name: 'target_id')  String? targetId, @JsonKey(name: 'grant_version')  int grantVersion,  String decision,  String summary,  Map<String, dynamic> meta, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BotAuditLog() when $default != null:
return $default(_that.logId,_that.tokenId,_that.botKind,_that.orgId,_that.scopeId,_that.actorUserId,_that.action,_that.targetId,_that.grantVersion,_that.decision,_that.summary,_that.meta,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'log_id')  String logId, @JsonKey(name: 'token_id')  String tokenId, @JsonKey(name: 'bot_kind')  String botKind, @JsonKey(name: 'org_id')  String? orgId, @JsonKey(name: 'scope_id')  String? scopeId, @JsonKey(name: 'actor_user_id')  String? actorUserId,  String action, @JsonKey(name: 'target_id')  String? targetId, @JsonKey(name: 'grant_version')  int grantVersion,  String decision,  String summary,  Map<String, dynamic> meta, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _BotAuditLog():
return $default(_that.logId,_that.tokenId,_that.botKind,_that.orgId,_that.scopeId,_that.actorUserId,_that.action,_that.targetId,_that.grantVersion,_that.decision,_that.summary,_that.meta,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'log_id')  String logId, @JsonKey(name: 'token_id')  String tokenId, @JsonKey(name: 'bot_kind')  String botKind, @JsonKey(name: 'org_id')  String? orgId, @JsonKey(name: 'scope_id')  String? scopeId, @JsonKey(name: 'actor_user_id')  String? actorUserId,  String action, @JsonKey(name: 'target_id')  String? targetId, @JsonKey(name: 'grant_version')  int grantVersion,  String decision,  String summary,  Map<String, dynamic> meta, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _BotAuditLog() when $default != null:
return $default(_that.logId,_that.tokenId,_that.botKind,_that.orgId,_that.scopeId,_that.actorUserId,_that.action,_that.targetId,_that.grantVersion,_that.decision,_that.summary,_that.meta,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BotAuditLog implements BotAuditLog {
  const _BotAuditLog({@JsonKey(name: 'log_id') required this.logId, @JsonKey(name: 'token_id') required this.tokenId, @JsonKey(name: 'bot_kind') this.botKind = 'workspace', @JsonKey(name: 'org_id') this.orgId, @JsonKey(name: 'scope_id') this.scopeId, @JsonKey(name: 'actor_user_id') this.actorUserId, required this.action, @JsonKey(name: 'target_id') this.targetId, @JsonKey(name: 'grant_version') this.grantVersion = 1, this.decision = 'allowed', this.summary = '',  Map<String, dynamic> meta = const <String, dynamic>{}, @JsonKey(name: 'created_at') this.createdAt}): _meta = meta;
  factory _BotAuditLog.fromJson(Map<String, dynamic> json) => _$BotAuditLogFromJson(json);

@override@JsonKey(name: 'log_id') final  String logId;
@override@JsonKey(name: 'token_id') final  String tokenId;
@override@JsonKey(name: 'bot_kind') final  String botKind;
@override@JsonKey(name: 'org_id') final  String? orgId;
@override@JsonKey(name: 'scope_id') final  String? scopeId;
@override@JsonKey(name: 'actor_user_id') final  String? actorUserId;
@override final  String action;
@override@JsonKey(name: 'target_id') final  String? targetId;
@override@JsonKey(name: 'grant_version') final  int grantVersion;
@override@JsonKey() final  String decision;
@override@JsonKey() final  String summary;
 final  Map<String, dynamic> _meta;
@override@JsonKey() Map<String, dynamic> get meta {
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_meta);
}

@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of BotAuditLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BotAuditLogCopyWith<_BotAuditLog> get copyWith => __$BotAuditLogCopyWithImpl<_BotAuditLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BotAuditLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BotAuditLog&&(identical(other.logId, logId) || other.logId == logId)&&(identical(other.tokenId, tokenId) || other.tokenId == tokenId)&&(identical(other.botKind, botKind) || other.botKind == botKind)&&(identical(other.orgId, orgId) || other.orgId == orgId)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.actorUserId, actorUserId) || other.actorUserId == actorUserId)&&(identical(other.action, action) || other.action == action)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.grantVersion, grantVersion) || other.grantVersion == grantVersion)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.meta, _meta)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,logId,tokenId,botKind,orgId,scopeId,actorUserId,action,targetId,grantVersion,decision,summary,const DeepCollectionEquality().hash(_meta),createdAt);
}

@override
String toString() {
    return 'BotAuditLog(logId: $logId, tokenId: $tokenId, botKind: $botKind, orgId: $orgId, scopeId: $scopeId, actorUserId: $actorUserId, action: $action, targetId: $targetId, grantVersion: $grantVersion, decision: $decision, summary: $summary, meta: $meta, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$BotAuditLogCopyWith<$Res> implements $BotAuditLogCopyWith<$Res> {
  factory _$BotAuditLogCopyWith(_BotAuditLog value, $Res Function(_BotAuditLog) _then) = __$BotAuditLogCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'log_id') String logId,@JsonKey(name: 'token_id') String tokenId,@JsonKey(name: 'bot_kind') String botKind,@JsonKey(name: 'org_id') String? orgId,@JsonKey(name: 'scope_id') String? scopeId,@JsonKey(name: 'actor_user_id') String? actorUserId, String action,@JsonKey(name: 'target_id') String? targetId,@JsonKey(name: 'grant_version') int grantVersion, String decision, String summary, Map<String, dynamic> meta,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$BotAuditLogCopyWithImpl<$Res>
    implements _$BotAuditLogCopyWith<$Res> {
  __$BotAuditLogCopyWithImpl(this._self, this._then);

  final _BotAuditLog _self;
  final $Res Function(_BotAuditLog) _then;

/// Create a copy of BotAuditLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? logId = null,Object? tokenId = null,Object? botKind = null,Object? orgId = freezed,Object? scopeId = freezed,Object? actorUserId = freezed,Object? action = null,Object? targetId = freezed,Object? grantVersion = null,Object? decision = null,Object? summary = null,Object? meta = null,Object? createdAt = freezed,}) {
  return _then(_BotAuditLog(
logId: null == logId ? _self.logId : logId // ignore: cast_nullable_to_non_nullable
as String,tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,botKind: null == botKind ? _self.botKind : botKind // ignore: cast_nullable_to_non_nullable
as String,orgId: freezed == orgId ? _self.orgId : orgId // ignore: cast_nullable_to_non_nullable
as String?,scopeId: freezed == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String?,actorUserId: freezed == actorUserId ? _self.actorUserId : actorUserId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,grantVersion: null == grantVersion ? _self.grantVersion : grantVersion // ignore: cast_nullable_to_non_nullable
as int,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
