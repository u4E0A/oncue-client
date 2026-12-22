// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserPreferences {

@JsonKey(name: 'work_preset') String get workPreset;@JsonKey(name: 'work_start_min') int get workStartMin;@JsonKey(name: 'work_end_min') int get workEndMin; String get timezone;@JsonKey(name: 'quiet_start_min') int? get quietStartMin;@JsonKey(name: 'quiet_end_min') int? get quietEndMin;@JsonKey(name: 'cooldown_minutes') int get cooldownMinutes;@JsonKey(name: 'due_soon_minutes') int get dueSoonMinutes; String? get locale;
/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPreferencesCopyWith<UserPreferences> get copyWith => _$UserPreferencesCopyWithImpl<UserPreferences>(this as UserPreferences, _$identity);

  /// Serializes this UserPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserPreferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPreferences&&(identical(other.workPreset, _this.workPreset) || other.workPreset == _this.workPreset)&&(identical(other.workStartMin, _this.workStartMin) || other.workStartMin == _this.workStartMin)&&(identical(other.workEndMin, _this.workEndMin) || other.workEndMin == _this.workEndMin)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.quietStartMin, _this.quietStartMin) || other.quietStartMin == _this.quietStartMin)&&(identical(other.quietEndMin, _this.quietEndMin) || other.quietEndMin == _this.quietEndMin)&&(identical(other.cooldownMinutes, _this.cooldownMinutes) || other.cooldownMinutes == _this.cooldownMinutes)&&(identical(other.dueSoonMinutes, _this.dueSoonMinutes) || other.dueSoonMinutes == _this.dueSoonMinutes)&&(identical(other.locale, _this.locale) || other.locale == _this.locale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserPreferences;
  return Object.hash(runtimeType,_this.workPreset,_this.workStartMin,_this.workEndMin,_this.timezone,_this.quietStartMin,_this.quietEndMin,_this.cooldownMinutes,_this.dueSoonMinutes,_this.locale);
}

@override
String toString() {
  final _this = this as UserPreferences;
  return 'UserPreferences(workPreset: ${_this.workPreset}, workStartMin: ${_this.workStartMin}, workEndMin: ${_this.workEndMin}, timezone: ${_this.timezone}, quietStartMin: ${_this.quietStartMin}, quietEndMin: ${_this.quietEndMin}, cooldownMinutes: ${_this.cooldownMinutes}, dueSoonMinutes: ${_this.dueSoonMinutes}, locale: ${_this.locale})';
}


}

/// @nodoc
abstract mixin class $UserPreferencesCopyWith<$Res>  {
  factory $UserPreferencesCopyWith(UserPreferences value, $Res Function(UserPreferences) _then) = _$UserPreferencesCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'work_preset') String workPreset,@JsonKey(name: 'work_start_min') int workStartMin,@JsonKey(name: 'work_end_min') int workEndMin, String timezone,@JsonKey(name: 'quiet_start_min') int? quietStartMin,@JsonKey(name: 'quiet_end_min') int? quietEndMin,@JsonKey(name: 'cooldown_minutes') int cooldownMinutes,@JsonKey(name: 'due_soon_minutes') int dueSoonMinutes, String? locale
});




}
/// @nodoc
class _$UserPreferencesCopyWithImpl<$Res>
    implements $UserPreferencesCopyWith<$Res> {
  _$UserPreferencesCopyWithImpl(this._self, this._then);

  final UserPreferences _self;
  final $Res Function(UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? workPreset = null,Object? workStartMin = null,Object? workEndMin = null,Object? timezone = null,Object? quietStartMin = freezed,Object? quietEndMin = freezed,Object? cooldownMinutes = null,Object? dueSoonMinutes = null,Object? locale = freezed,}) {
  return _then(UserPreferences(
workPreset: null == workPreset ? _self.workPreset : workPreset // ignore: cast_nullable_to_non_nullable
as String,workStartMin: null == workStartMin ? _self.workStartMin : workStartMin // ignore: cast_nullable_to_non_nullable
as int,workEndMin: null == workEndMin ? _self.workEndMin : workEndMin // ignore: cast_nullable_to_non_nullable
as int,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,quietStartMin: freezed == quietStartMin ? _self.quietStartMin : quietStartMin // ignore: cast_nullable_to_non_nullable
as int?,quietEndMin: freezed == quietEndMin ? _self.quietEndMin : quietEndMin // ignore: cast_nullable_to_non_nullable
as int?,cooldownMinutes: null == cooldownMinutes ? _self.cooldownMinutes : cooldownMinutes // ignore: cast_nullable_to_non_nullable
as int,dueSoonMinutes: null == dueSoonMinutes ? _self.dueSoonMinutes : dueSoonMinutes // ignore: cast_nullable_to_non_nullable
as int,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPreferences].
extension UserPreferencesPatterns on UserPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPreferences value)  $default,){
final _that = this;
switch (_that) {
case _UserPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'work_preset')  String workPreset, @JsonKey(name: 'work_start_min')  int workStartMin, @JsonKey(name: 'work_end_min')  int workEndMin,  String timezone, @JsonKey(name: 'quiet_start_min')  int? quietStartMin, @JsonKey(name: 'quiet_end_min')  int? quietEndMin, @JsonKey(name: 'cooldown_minutes')  int cooldownMinutes, @JsonKey(name: 'due_soon_minutes')  int dueSoonMinutes,  String? locale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.workPreset,_that.workStartMin,_that.workEndMin,_that.timezone,_that.quietStartMin,_that.quietEndMin,_that.cooldownMinutes,_that.dueSoonMinutes,_that.locale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'work_preset')  String workPreset, @JsonKey(name: 'work_start_min')  int workStartMin, @JsonKey(name: 'work_end_min')  int workEndMin,  String timezone, @JsonKey(name: 'quiet_start_min')  int? quietStartMin, @JsonKey(name: 'quiet_end_min')  int? quietEndMin, @JsonKey(name: 'cooldown_minutes')  int cooldownMinutes, @JsonKey(name: 'due_soon_minutes')  int dueSoonMinutes,  String? locale)  $default,) {final _that = this;
switch (_that) {
case _UserPreferences():
return $default(_that.workPreset,_that.workStartMin,_that.workEndMin,_that.timezone,_that.quietStartMin,_that.quietEndMin,_that.cooldownMinutes,_that.dueSoonMinutes,_that.locale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'work_preset')  String workPreset, @JsonKey(name: 'work_start_min')  int workStartMin, @JsonKey(name: 'work_end_min')  int workEndMin,  String timezone, @JsonKey(name: 'quiet_start_min')  int? quietStartMin, @JsonKey(name: 'quiet_end_min')  int? quietEndMin, @JsonKey(name: 'cooldown_minutes')  int cooldownMinutes, @JsonKey(name: 'due_soon_minutes')  int dueSoonMinutes,  String? locale)?  $default,) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.workPreset,_that.workStartMin,_that.workEndMin,_that.timezone,_that.quietStartMin,_that.quietEndMin,_that.cooldownMinutes,_that.dueSoonMinutes,_that.locale);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserPreferences implements UserPreferences {
  const _UserPreferences({@JsonKey(name: 'work_preset') this.workPreset = 'STANDARD_9_18', @JsonKey(name: 'work_start_min') this.workStartMin = 540, @JsonKey(name: 'work_end_min') this.workEndMin = 1080, this.timezone = 'Asia/Shanghai', @JsonKey(name: 'quiet_start_min') this.quietStartMin, @JsonKey(name: 'quiet_end_min') this.quietEndMin, @JsonKey(name: 'cooldown_minutes') this.cooldownMinutes = 240, @JsonKey(name: 'due_soon_minutes') this.dueSoonMinutes = 120, this.locale});
  factory _UserPreferences.fromJson(Map<String, dynamic> json) => _$UserPreferencesFromJson(json);

@override@JsonKey(name: 'work_preset') final  String workPreset;
@override@JsonKey(name: 'work_start_min') final  int workStartMin;
@override@JsonKey(name: 'work_end_min') final  int workEndMin;
@override@JsonKey() final  String timezone;
@override@JsonKey(name: 'quiet_start_min') final  int? quietStartMin;
@override@JsonKey(name: 'quiet_end_min') final  int? quietEndMin;
@override@JsonKey(name: 'cooldown_minutes') final  int cooldownMinutes;
@override@JsonKey(name: 'due_soon_minutes') final  int dueSoonMinutes;
@override final  String? locale;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPreferencesCopyWith<_UserPreferences> get copyWith => __$UserPreferencesCopyWithImpl<_UserPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPreferences&&(identical(other.workPreset, workPreset) || other.workPreset == workPreset)&&(identical(other.workStartMin, workStartMin) || other.workStartMin == workStartMin)&&(identical(other.workEndMin, workEndMin) || other.workEndMin == workEndMin)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.quietStartMin, quietStartMin) || other.quietStartMin == quietStartMin)&&(identical(other.quietEndMin, quietEndMin) || other.quietEndMin == quietEndMin)&&(identical(other.cooldownMinutes, cooldownMinutes) || other.cooldownMinutes == cooldownMinutes)&&(identical(other.dueSoonMinutes, dueSoonMinutes) || other.dueSoonMinutes == dueSoonMinutes)&&(identical(other.locale, locale) || other.locale == locale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,workPreset,workStartMin,workEndMin,timezone,quietStartMin,quietEndMin,cooldownMinutes,dueSoonMinutes,locale);
}

@override
String toString() {
    return 'UserPreferences(workPreset: $workPreset, workStartMin: $workStartMin, workEndMin: $workEndMin, timezone: $timezone, quietStartMin: $quietStartMin, quietEndMin: $quietEndMin, cooldownMinutes: $cooldownMinutes, dueSoonMinutes: $dueSoonMinutes, locale: $locale)';
}


}

/// @nodoc
abstract mixin class _$UserPreferencesCopyWith<$Res> implements $UserPreferencesCopyWith<$Res> {
  factory _$UserPreferencesCopyWith(_UserPreferences value, $Res Function(_UserPreferences) _then) = __$UserPreferencesCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'work_preset') String workPreset,@JsonKey(name: 'work_start_min') int workStartMin,@JsonKey(name: 'work_end_min') int workEndMin, String timezone,@JsonKey(name: 'quiet_start_min') int? quietStartMin,@JsonKey(name: 'quiet_end_min') int? quietEndMin,@JsonKey(name: 'cooldown_minutes') int cooldownMinutes,@JsonKey(name: 'due_soon_minutes') int dueSoonMinutes, String? locale
});




}
/// @nodoc
class __$UserPreferencesCopyWithImpl<$Res>
    implements _$UserPreferencesCopyWith<$Res> {
  __$UserPreferencesCopyWithImpl(this._self, this._then);

  final _UserPreferences _self;
  final $Res Function(_UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? workPreset = null,Object? workStartMin = null,Object? workEndMin = null,Object? timezone = null,Object? quietStartMin = freezed,Object? quietEndMin = freezed,Object? cooldownMinutes = null,Object? dueSoonMinutes = null,Object? locale = freezed,}) {
  return _then(_UserPreferences(
workPreset: null == workPreset ? _self.workPreset : workPreset // ignore: cast_nullable_to_non_nullable
as String,workStartMin: null == workStartMin ? _self.workStartMin : workStartMin // ignore: cast_nullable_to_non_nullable
as int,workEndMin: null == workEndMin ? _self.workEndMin : workEndMin // ignore: cast_nullable_to_non_nullable
as int,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,quietStartMin: freezed == quietStartMin ? _self.quietStartMin : quietStartMin // ignore: cast_nullable_to_non_nullable
as int?,quietEndMin: freezed == quietEndMin ? _self.quietEndMin : quietEndMin // ignore: cast_nullable_to_non_nullable
as int?,cooldownMinutes: null == cooldownMinutes ? _self.cooldownMinutes : cooldownMinutes // ignore: cast_nullable_to_non_nullable
as int,dueSoonMinutes: null == dueSoonMinutes ? _self.dueSoonMinutes : dueSoonMinutes // ignore: cast_nullable_to_non_nullable
as int,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$User {

@JsonKey(name: 'user_id') String get userId; String get username; String? get email;@JsonKey(name: 'display_name') String get displayName;@JsonKey(name: 'is_instance_admin') bool get isInstanceAdmin;@JsonKey(name: 'plan_tier') String get planTier;@JsonKey(name: 'email_verified') bool get emailVerified;@JsonKey(name: 'email_verified_at') DateTime? get emailVerifiedAt;@JsonKey(name: 'personal_scope_id') String get personalScopeId; UserPreferences get preferences;
/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserCopyWith<User> get copyWith => _$UserCopyWithImpl<User>(this as User, _$identity);

  /// Serializes this User to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as User;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is User&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.isInstanceAdmin, _this.isInstanceAdmin) || other.isInstanceAdmin == _this.isInstanceAdmin)&&(identical(other.planTier, _this.planTier) || other.planTier == _this.planTier)&&(identical(other.emailVerified, _this.emailVerified) || other.emailVerified == _this.emailVerified)&&(identical(other.emailVerifiedAt, _this.emailVerifiedAt) || other.emailVerifiedAt == _this.emailVerifiedAt)&&(identical(other.personalScopeId, _this.personalScopeId) || other.personalScopeId == _this.personalScopeId)&&(identical(other.preferences, _this.preferences) || other.preferences == _this.preferences));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as User;
  return Object.hash(runtimeType,_this.userId,_this.username,_this.email,_this.displayName,_this.isInstanceAdmin,_this.planTier,_this.emailVerified,_this.emailVerifiedAt,_this.personalScopeId,_this.preferences);
}

@override
String toString() {
  final _this = this as User;
  return 'User(userId: ${_this.userId}, username: ${_this.username}, email: ${_this.email}, displayName: ${_this.displayName}, isInstanceAdmin: ${_this.isInstanceAdmin}, planTier: ${_this.planTier}, emailVerified: ${_this.emailVerified}, emailVerifiedAt: ${_this.emailVerifiedAt}, personalScopeId: ${_this.personalScopeId}, preferences: ${_this.preferences})';
}


}

/// @nodoc
abstract mixin class $UserCopyWith<$Res>  {
  factory $UserCopyWith(User value, $Res Function(User) _then) = _$UserCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId, String username, String? email,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'is_instance_admin') bool isInstanceAdmin,@JsonKey(name: 'plan_tier') String planTier,@JsonKey(name: 'email_verified') bool emailVerified,@JsonKey(name: 'email_verified_at') DateTime? emailVerifiedAt,@JsonKey(name: 'personal_scope_id') String personalScopeId, UserPreferences preferences
});


$UserPreferencesCopyWith<$Res> get preferences;

}
/// @nodoc
class _$UserCopyWithImpl<$Res>
    implements $UserCopyWith<$Res> {
  _$UserCopyWithImpl(this._self, this._then);

  final User _self;
  final $Res Function(User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? username = null,Object? email = freezed,Object? displayName = null,Object? isInstanceAdmin = null,Object? planTier = null,Object? emailVerified = null,Object? emailVerifiedAt = freezed,Object? personalScopeId = null,Object? preferences = null,}) {
  return _then(User(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,isInstanceAdmin: null == isInstanceAdmin ? _self.isInstanceAdmin : isInstanceAdmin // ignore: cast_nullable_to_non_nullable
as bool,planTier: null == planTier ? _self.planTier : planTier // ignore: cast_nullable_to_non_nullable
as String,emailVerified: null == emailVerified ? _self.emailVerified : emailVerified // ignore: cast_nullable_to_non_nullable
as bool,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,personalScopeId: null == personalScopeId ? _self.personalScopeId : personalScopeId // ignore: cast_nullable_to_non_nullable
as String,preferences: null == preferences ? _self.preferences : preferences // ignore: cast_nullable_to_non_nullable
as UserPreferences,
  ));
}
/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserPreferencesCopyWith<$Res> get preferences {
  
  return $UserPreferencesCopyWith<$Res>(_self.preferences, (value) {
    return _then(_self.copyWith(preferences: value));
  });
}
}


/// Adds pattern-matching-related methods to [User].
extension UserPatterns on User {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _User value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _User value)  $default,){
final _that = this;
switch (_that) {
case _User():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _User value)?  $default,){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId,  String username,  String? email, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'is_instance_admin')  bool isInstanceAdmin, @JsonKey(name: 'plan_tier')  String planTier, @JsonKey(name: 'email_verified')  bool emailVerified, @JsonKey(name: 'email_verified_at')  DateTime? emailVerifiedAt, @JsonKey(name: 'personal_scope_id')  String personalScopeId,  UserPreferences preferences)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.userId,_that.username,_that.email,_that.displayName,_that.isInstanceAdmin,_that.planTier,_that.emailVerified,_that.emailVerifiedAt,_that.personalScopeId,_that.preferences);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId,  String username,  String? email, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'is_instance_admin')  bool isInstanceAdmin, @JsonKey(name: 'plan_tier')  String planTier, @JsonKey(name: 'email_verified')  bool emailVerified, @JsonKey(name: 'email_verified_at')  DateTime? emailVerifiedAt, @JsonKey(name: 'personal_scope_id')  String personalScopeId,  UserPreferences preferences)  $default,) {final _that = this;
switch (_that) {
case _User():
return $default(_that.userId,_that.username,_that.email,_that.displayName,_that.isInstanceAdmin,_that.planTier,_that.emailVerified,_that.emailVerifiedAt,_that.personalScopeId,_that.preferences);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId,  String username,  String? email, @JsonKey(name: 'display_name')  String displayName, @JsonKey(name: 'is_instance_admin')  bool isInstanceAdmin, @JsonKey(name: 'plan_tier')  String planTier, @JsonKey(name: 'email_verified')  bool emailVerified, @JsonKey(name: 'email_verified_at')  DateTime? emailVerifiedAt, @JsonKey(name: 'personal_scope_id')  String personalScopeId,  UserPreferences preferences)?  $default,) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.userId,_that.username,_that.email,_that.displayName,_that.isInstanceAdmin,_that.planTier,_that.emailVerified,_that.emailVerifiedAt,_that.personalScopeId,_that.preferences);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _User implements User {
  const _User({@JsonKey(name: 'user_id') required this.userId, required this.username, this.email, @JsonKey(name: 'display_name') required this.displayName, @JsonKey(name: 'is_instance_admin') this.isInstanceAdmin = false, @JsonKey(name: 'plan_tier') this.planTier = 'free', @JsonKey(name: 'email_verified') this.emailVerified = false, @JsonKey(name: 'email_verified_at') this.emailVerifiedAt, @JsonKey(name: 'personal_scope_id') required this.personalScopeId, required this.preferences});
  factory _User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

@override@JsonKey(name: 'user_id') final  String userId;
@override final  String username;
@override final  String? email;
@override@JsonKey(name: 'display_name') final  String displayName;
@override@JsonKey(name: 'is_instance_admin') final  bool isInstanceAdmin;
@override@JsonKey(name: 'plan_tier') final  String planTier;
@override@JsonKey(name: 'email_verified') final  bool emailVerified;
@override@JsonKey(name: 'email_verified_at') final  DateTime? emailVerifiedAt;
@override@JsonKey(name: 'personal_scope_id') final  String personalScopeId;
@override final  UserPreferences preferences;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserCopyWith<_User> get copyWith => __$UserCopyWithImpl<_User>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _User&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.username, username) || other.username == username)&&(identical(other.email, email) || other.email == email)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.isInstanceAdmin, isInstanceAdmin) || other.isInstanceAdmin == isInstanceAdmin)&&(identical(other.planTier, planTier) || other.planTier == planTier)&&(identical(other.emailVerified, emailVerified) || other.emailVerified == emailVerified)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.personalScopeId, personalScopeId) || other.personalScopeId == personalScopeId)&&(identical(other.preferences, preferences) || other.preferences == preferences));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,username,email,displayName,isInstanceAdmin,planTier,emailVerified,emailVerifiedAt,personalScopeId,preferences);
}

@override
String toString() {
    return 'User(userId: $userId, username: $username, email: $email, displayName: $displayName, isInstanceAdmin: $isInstanceAdmin, planTier: $planTier, emailVerified: $emailVerified, emailVerifiedAt: $emailVerifiedAt, personalScopeId: $personalScopeId, preferences: $preferences)';
}


}

/// @nodoc
abstract mixin class _$UserCopyWith<$Res> implements $UserCopyWith<$Res> {
  factory _$UserCopyWith(_User value, $Res Function(_User) _then) = __$UserCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId, String username, String? email,@JsonKey(name: 'display_name') String displayName,@JsonKey(name: 'is_instance_admin') bool isInstanceAdmin,@JsonKey(name: 'plan_tier') String planTier,@JsonKey(name: 'email_verified') bool emailVerified,@JsonKey(name: 'email_verified_at') DateTime? emailVerifiedAt,@JsonKey(name: 'personal_scope_id') String personalScopeId, UserPreferences preferences
});


@override $UserPreferencesCopyWith<$Res> get preferences;

}
/// @nodoc
class __$UserCopyWithImpl<$Res>
    implements _$UserCopyWith<$Res> {
  __$UserCopyWithImpl(this._self, this._then);

  final _User _self;
  final $Res Function(_User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? username = null,Object? email = freezed,Object? displayName = null,Object? isInstanceAdmin = null,Object? planTier = null,Object? emailVerified = null,Object? emailVerifiedAt = freezed,Object? personalScopeId = null,Object? preferences = null,}) {
  return _then(_User(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,isInstanceAdmin: null == isInstanceAdmin ? _self.isInstanceAdmin : isInstanceAdmin // ignore: cast_nullable_to_non_nullable
as bool,planTier: null == planTier ? _self.planTier : planTier // ignore: cast_nullable_to_non_nullable
as String,emailVerified: null == emailVerified ? _self.emailVerified : emailVerified // ignore: cast_nullable_to_non_nullable
as bool,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,personalScopeId: null == personalScopeId ? _self.personalScopeId : personalScopeId // ignore: cast_nullable_to_non_nullable
as String,preferences: null == preferences ? _self.preferences : preferences // ignore: cast_nullable_to_non_nullable
as UserPreferences,
  ));
}

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserPreferencesCopyWith<$Res> get preferences {
  
  return $UserPreferencesCopyWith<$Res>(_self.preferences, (value) {
    return _then(_self.copyWith(preferences: value));
  });
}
}


/// @nodoc
mixin _$AuthMeResponse {

@JsonKey(name: 'principal_type') String get principalType; User get user;
/// Create a copy of AuthMeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthMeResponseCopyWith<AuthMeResponse> get copyWith => _$AuthMeResponseCopyWithImpl<AuthMeResponse>(this as AuthMeResponse, _$identity);

  /// Serializes this AuthMeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthMeResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthMeResponse&&(identical(other.principalType, _this.principalType) || other.principalType == _this.principalType)&&(identical(other.user, _this.user) || other.user == _this.user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthMeResponse;
  return Object.hash(runtimeType,_this.principalType,_this.user);
}

@override
String toString() {
  final _this = this as AuthMeResponse;
  return 'AuthMeResponse(principalType: ${_this.principalType}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $AuthMeResponseCopyWith<$Res>  {
  factory $AuthMeResponseCopyWith(AuthMeResponse value, $Res Function(AuthMeResponse) _then) = _$AuthMeResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'principal_type') String principalType, User user
});


$UserCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthMeResponseCopyWithImpl<$Res>
    implements $AuthMeResponseCopyWith<$Res> {
  _$AuthMeResponseCopyWithImpl(this._self, this._then);

  final AuthMeResponse _self;
  final $Res Function(AuthMeResponse) _then;

/// Create a copy of AuthMeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? principalType = null,Object? user = null,}) {
  return _then(AuthMeResponse(
principalType: null == principalType ? _self.principalType : principalType // ignore: cast_nullable_to_non_nullable
as String,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,
  ));
}
/// Create a copy of AuthMeResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthMeResponse].
extension AuthMeResponsePatterns on AuthMeResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthMeResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthMeResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthMeResponse value)  $default,){
final _that = this;
switch (_that) {
case _AuthMeResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthMeResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AuthMeResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'principal_type')  String principalType,  User user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthMeResponse() when $default != null:
return $default(_that.principalType,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'principal_type')  String principalType,  User user)  $default,) {final _that = this;
switch (_that) {
case _AuthMeResponse():
return $default(_that.principalType,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'principal_type')  String principalType,  User user)?  $default,) {final _that = this;
switch (_that) {
case _AuthMeResponse() when $default != null:
return $default(_that.principalType,_that.user);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthMeResponse implements AuthMeResponse {
  const _AuthMeResponse({@JsonKey(name: 'principal_type') required this.principalType, required this.user});
  factory _AuthMeResponse.fromJson(Map<String, dynamic> json) => _$AuthMeResponseFromJson(json);

@override@JsonKey(name: 'principal_type') final  String principalType;
@override final  User user;

/// Create a copy of AuthMeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthMeResponseCopyWith<_AuthMeResponse> get copyWith => __$AuthMeResponseCopyWithImpl<_AuthMeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthMeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthMeResponse&&(identical(other.principalType, principalType) || other.principalType == principalType)&&(identical(other.user, user) || other.user == user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,principalType,user);
}

@override
String toString() {
    return 'AuthMeResponse(principalType: $principalType, user: $user)';
}


}

/// @nodoc
abstract mixin class _$AuthMeResponseCopyWith<$Res> implements $AuthMeResponseCopyWith<$Res> {
  factory _$AuthMeResponseCopyWith(_AuthMeResponse value, $Res Function(_AuthMeResponse) _then) = __$AuthMeResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'principal_type') String principalType, User user
});


@override $UserCopyWith<$Res> get user;

}
/// @nodoc
class __$AuthMeResponseCopyWithImpl<$Res>
    implements _$AuthMeResponseCopyWith<$Res> {
  __$AuthMeResponseCopyWithImpl(this._self, this._then);

  final _AuthMeResponse _self;
  final $Res Function(_AuthMeResponse) _then;

/// Create a copy of AuthMeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? principalType = null,Object? user = null,}) {
  return _then(_AuthMeResponse(
principalType: null == principalType ? _self.principalType : principalType // ignore: cast_nullable_to_non_nullable
as String,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,
  ));
}

/// Create a copy of AuthMeResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// @nodoc
mixin _$InviteClaimInfo {

@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'reclaimed_tasks') int get reclaimedTasks;
/// Create a copy of InviteClaimInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteClaimInfoCopyWith<InviteClaimInfo> get copyWith => _$InviteClaimInfoCopyWithImpl<InviteClaimInfo>(this as InviteClaimInfo, _$identity);

  /// Serializes this InviteClaimInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InviteClaimInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteClaimInfo&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.reclaimedTasks, _this.reclaimedTasks) || other.reclaimedTasks == _this.reclaimedTasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InviteClaimInfo;
  return Object.hash(runtimeType,_this.scopeId,_this.reclaimedTasks);
}

@override
String toString() {
  final _this = this as InviteClaimInfo;
  return 'InviteClaimInfo(scopeId: ${_this.scopeId}, reclaimedTasks: ${_this.reclaimedTasks})';
}


}

/// @nodoc
abstract mixin class $InviteClaimInfoCopyWith<$Res>  {
  factory $InviteClaimInfoCopyWith(InviteClaimInfo value, $Res Function(InviteClaimInfo) _then) = _$InviteClaimInfoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'reclaimed_tasks') int reclaimedTasks
});




}
/// @nodoc
class _$InviteClaimInfoCopyWithImpl<$Res>
    implements $InviteClaimInfoCopyWith<$Res> {
  _$InviteClaimInfoCopyWithImpl(this._self, this._then);

  final InviteClaimInfo _self;
  final $Res Function(InviteClaimInfo) _then;

/// Create a copy of InviteClaimInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scopeId = null,Object? reclaimedTasks = null,}) {
  return _then(InviteClaimInfo(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,reclaimedTasks: null == reclaimedTasks ? _self.reclaimedTasks : reclaimedTasks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [InviteClaimInfo].
extension InviteClaimInfoPatterns on InviteClaimInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InviteClaimInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InviteClaimInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InviteClaimInfo value)  $default,){
final _that = this;
switch (_that) {
case _InviteClaimInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InviteClaimInfo value)?  $default,){
final _that = this;
switch (_that) {
case _InviteClaimInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'reclaimed_tasks')  int reclaimedTasks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InviteClaimInfo() when $default != null:
return $default(_that.scopeId,_that.reclaimedTasks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'reclaimed_tasks')  int reclaimedTasks)  $default,) {final _that = this;
switch (_that) {
case _InviteClaimInfo():
return $default(_that.scopeId,_that.reclaimedTasks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'reclaimed_tasks')  int reclaimedTasks)?  $default,) {final _that = this;
switch (_that) {
case _InviteClaimInfo() when $default != null:
return $default(_that.scopeId,_that.reclaimedTasks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InviteClaimInfo implements InviteClaimInfo {
  const _InviteClaimInfo({@JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'reclaimed_tasks') this.reclaimedTasks = 0});
  factory _InviteClaimInfo.fromJson(Map<String, dynamic> json) => _$InviteClaimInfoFromJson(json);

@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'reclaimed_tasks') final  int reclaimedTasks;

/// Create a copy of InviteClaimInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteClaimInfoCopyWith<_InviteClaimInfo> get copyWith => __$InviteClaimInfoCopyWithImpl<_InviteClaimInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InviteClaimInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteClaimInfo&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.reclaimedTasks, reclaimedTasks) || other.reclaimedTasks == reclaimedTasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scopeId,reclaimedTasks);
}

@override
String toString() {
    return 'InviteClaimInfo(scopeId: $scopeId, reclaimedTasks: $reclaimedTasks)';
}


}

/// @nodoc
abstract mixin class _$InviteClaimInfoCopyWith<$Res> implements $InviteClaimInfoCopyWith<$Res> {
  factory _$InviteClaimInfoCopyWith(_InviteClaimInfo value, $Res Function(_InviteClaimInfo) _then) = __$InviteClaimInfoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'reclaimed_tasks') int reclaimedTasks
});




}
/// @nodoc
class __$InviteClaimInfoCopyWithImpl<$Res>
    implements _$InviteClaimInfoCopyWith<$Res> {
  __$InviteClaimInfoCopyWithImpl(this._self, this._then);

  final _InviteClaimInfo _self;
  final $Res Function(_InviteClaimInfo) _then;

/// Create a copy of InviteClaimInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scopeId = null,Object? reclaimedTasks = null,}) {
  return _then(_InviteClaimInfo(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,reclaimedTasks: null == reclaimedTasks ? _self.reclaimedTasks : reclaimedTasks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$InvitePreview {

@JsonKey(name: 'scope_id') String get scopeId;@JsonKey(name: 'scope_name') String get scopeName;@JsonKey(name: 'inviter_name') String get inviterName;@JsonKey(name: 'shadow_user_id') String? get shadowUserId;@JsonKey(name: 'shadow_display_name') String? get shadowDisplayName;@JsonKey(name: 'shadow_task_count') int get shadowTaskCount;@JsonKey(name: 'expires_at') DateTime get expiresAt;
/// Create a copy of InvitePreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitePreviewCopyWith<InvitePreview> get copyWith => _$InvitePreviewCopyWithImpl<InvitePreview>(this as InvitePreview, _$identity);

  /// Serializes this InvitePreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvitePreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitePreview&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.scopeName, _this.scopeName) || other.scopeName == _this.scopeName)&&(identical(other.inviterName, _this.inviterName) || other.inviterName == _this.inviterName)&&(identical(other.shadowUserId, _this.shadowUserId) || other.shadowUserId == _this.shadowUserId)&&(identical(other.shadowDisplayName, _this.shadowDisplayName) || other.shadowDisplayName == _this.shadowDisplayName)&&(identical(other.shadowTaskCount, _this.shadowTaskCount) || other.shadowTaskCount == _this.shadowTaskCount)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvitePreview;
  return Object.hash(runtimeType,_this.scopeId,_this.scopeName,_this.inviterName,_this.shadowUserId,_this.shadowDisplayName,_this.shadowTaskCount,_this.expiresAt);
}

@override
String toString() {
  final _this = this as InvitePreview;
  return 'InvitePreview(scopeId: ${_this.scopeId}, scopeName: ${_this.scopeName}, inviterName: ${_this.inviterName}, shadowUserId: ${_this.shadowUserId}, shadowDisplayName: ${_this.shadowDisplayName}, shadowTaskCount: ${_this.shadowTaskCount}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $InvitePreviewCopyWith<$Res>  {
  factory $InvitePreviewCopyWith(InvitePreview value, $Res Function(InvitePreview) _then) = _$InvitePreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'scope_name') String scopeName,@JsonKey(name: 'inviter_name') String inviterName,@JsonKey(name: 'shadow_user_id') String? shadowUserId,@JsonKey(name: 'shadow_display_name') String? shadowDisplayName,@JsonKey(name: 'shadow_task_count') int shadowTaskCount,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class _$InvitePreviewCopyWithImpl<$Res>
    implements $InvitePreviewCopyWith<$Res> {
  _$InvitePreviewCopyWithImpl(this._self, this._then);

  final InvitePreview _self;
  final $Res Function(InvitePreview) _then;

/// Create a copy of InvitePreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scopeId = null,Object? scopeName = null,Object? inviterName = null,Object? shadowUserId = freezed,Object? shadowDisplayName = freezed,Object? shadowTaskCount = null,Object? expiresAt = null,}) {
  return _then(InvitePreview(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,scopeName: null == scopeName ? _self.scopeName : scopeName // ignore: cast_nullable_to_non_nullable
as String,inviterName: null == inviterName ? _self.inviterName : inviterName // ignore: cast_nullable_to_non_nullable
as String,shadowUserId: freezed == shadowUserId ? _self.shadowUserId : shadowUserId // ignore: cast_nullable_to_non_nullable
as String?,shadowDisplayName: freezed == shadowDisplayName ? _self.shadowDisplayName : shadowDisplayName // ignore: cast_nullable_to_non_nullable
as String?,shadowTaskCount: null == shadowTaskCount ? _self.shadowTaskCount : shadowTaskCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [InvitePreview].
extension InvitePreviewPatterns on InvitePreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvitePreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvitePreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvitePreview value)  $default,){
final _that = this;
switch (_that) {
case _InvitePreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvitePreview value)?  $default,){
final _that = this;
switch (_that) {
case _InvitePreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'scope_name')  String scopeName, @JsonKey(name: 'inviter_name')  String inviterName, @JsonKey(name: 'shadow_user_id')  String? shadowUserId, @JsonKey(name: 'shadow_display_name')  String? shadowDisplayName, @JsonKey(name: 'shadow_task_count')  int shadowTaskCount, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvitePreview() when $default != null:
return $default(_that.scopeId,_that.scopeName,_that.inviterName,_that.shadowUserId,_that.shadowDisplayName,_that.shadowTaskCount,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'scope_name')  String scopeName, @JsonKey(name: 'inviter_name')  String inviterName, @JsonKey(name: 'shadow_user_id')  String? shadowUserId, @JsonKey(name: 'shadow_display_name')  String? shadowDisplayName, @JsonKey(name: 'shadow_task_count')  int shadowTaskCount, @JsonKey(name: 'expires_at')  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _InvitePreview():
return $default(_that.scopeId,_that.scopeName,_that.inviterName,_that.shadowUserId,_that.shadowDisplayName,_that.shadowTaskCount,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scope_id')  String scopeId, @JsonKey(name: 'scope_name')  String scopeName, @JsonKey(name: 'inviter_name')  String inviterName, @JsonKey(name: 'shadow_user_id')  String? shadowUserId, @JsonKey(name: 'shadow_display_name')  String? shadowDisplayName, @JsonKey(name: 'shadow_task_count')  int shadowTaskCount, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _InvitePreview() when $default != null:
return $default(_that.scopeId,_that.scopeName,_that.inviterName,_that.shadowUserId,_that.shadowDisplayName,_that.shadowTaskCount,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvitePreview implements InvitePreview {
  const _InvitePreview({@JsonKey(name: 'scope_id') required this.scopeId, @JsonKey(name: 'scope_name') required this.scopeName, @JsonKey(name: 'inviter_name') required this.inviterName, @JsonKey(name: 'shadow_user_id') this.shadowUserId, @JsonKey(name: 'shadow_display_name') this.shadowDisplayName, @JsonKey(name: 'shadow_task_count') this.shadowTaskCount = 0, @JsonKey(name: 'expires_at') required this.expiresAt});
  factory _InvitePreview.fromJson(Map<String, dynamic> json) => _$InvitePreviewFromJson(json);

@override@JsonKey(name: 'scope_id') final  String scopeId;
@override@JsonKey(name: 'scope_name') final  String scopeName;
@override@JsonKey(name: 'inviter_name') final  String inviterName;
@override@JsonKey(name: 'shadow_user_id') final  String? shadowUserId;
@override@JsonKey(name: 'shadow_display_name') final  String? shadowDisplayName;
@override@JsonKey(name: 'shadow_task_count') final  int shadowTaskCount;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;

/// Create a copy of InvitePreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvitePreviewCopyWith<_InvitePreview> get copyWith => __$InvitePreviewCopyWithImpl<_InvitePreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvitePreviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvitePreview&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.scopeName, scopeName) || other.scopeName == scopeName)&&(identical(other.inviterName, inviterName) || other.inviterName == inviterName)&&(identical(other.shadowUserId, shadowUserId) || other.shadowUserId == shadowUserId)&&(identical(other.shadowDisplayName, shadowDisplayName) || other.shadowDisplayName == shadowDisplayName)&&(identical(other.shadowTaskCount, shadowTaskCount) || other.shadowTaskCount == shadowTaskCount)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scopeId,scopeName,inviterName,shadowUserId,shadowDisplayName,shadowTaskCount,expiresAt);
}

@override
String toString() {
    return 'InvitePreview(scopeId: $scopeId, scopeName: $scopeName, inviterName: $inviterName, shadowUserId: $shadowUserId, shadowDisplayName: $shadowDisplayName, shadowTaskCount: $shadowTaskCount, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$InvitePreviewCopyWith<$Res> implements $InvitePreviewCopyWith<$Res> {
  factory _$InvitePreviewCopyWith(_InvitePreview value, $Res Function(_InvitePreview) _then) = __$InvitePreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scope_id') String scopeId,@JsonKey(name: 'scope_name') String scopeName,@JsonKey(name: 'inviter_name') String inviterName,@JsonKey(name: 'shadow_user_id') String? shadowUserId,@JsonKey(name: 'shadow_display_name') String? shadowDisplayName,@JsonKey(name: 'shadow_task_count') int shadowTaskCount,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class __$InvitePreviewCopyWithImpl<$Res>
    implements _$InvitePreviewCopyWith<$Res> {
  __$InvitePreviewCopyWithImpl(this._self, this._then);

  final _InvitePreview _self;
  final $Res Function(_InvitePreview) _then;

/// Create a copy of InvitePreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scopeId = null,Object? scopeName = null,Object? inviterName = null,Object? shadowUserId = freezed,Object? shadowDisplayName = freezed,Object? shadowTaskCount = null,Object? expiresAt = null,}) {
  return _then(_InvitePreview(
scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,scopeName: null == scopeName ? _self.scopeName : scopeName // ignore: cast_nullable_to_non_nullable
as String,inviterName: null == inviterName ? _self.inviterName : inviterName // ignore: cast_nullable_to_non_nullable
as String,shadowUserId: freezed == shadowUserId ? _self.shadowUserId : shadowUserId // ignore: cast_nullable_to_non_nullable
as String?,shadowDisplayName: freezed == shadowDisplayName ? _self.shadowDisplayName : shadowDisplayName // ignore: cast_nullable_to_non_nullable
as String?,shadowTaskCount: null == shadowTaskCount ? _self.shadowTaskCount : shadowTaskCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$LoginResponse {

 User get user;@JsonKey(name: 'session_token') String get sessionToken;@JsonKey(name: 'invite_claimed') InviteClaimInfo? get inviteClaimed;
/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginResponseCopyWith<LoginResponse> get copyWith => _$LoginResponseCopyWithImpl<LoginResponse>(this as LoginResponse, _$identity);

  /// Serializes this LoginResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LoginResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginResponse&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.sessionToken, _this.sessionToken) || other.sessionToken == _this.sessionToken)&&(identical(other.inviteClaimed, _this.inviteClaimed) || other.inviteClaimed == _this.inviteClaimed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LoginResponse;
  return Object.hash(runtimeType,_this.user,_this.sessionToken,_this.inviteClaimed);
}

@override
String toString() {
  final _this = this as LoginResponse;
  return 'LoginResponse(user: ${_this.user}, sessionToken: ${_this.sessionToken}, inviteClaimed: ${_this.inviteClaimed})';
}


}

/// @nodoc
abstract mixin class $LoginResponseCopyWith<$Res>  {
  factory $LoginResponseCopyWith(LoginResponse value, $Res Function(LoginResponse) _then) = _$LoginResponseCopyWithImpl;
@useResult
$Res call({
 User user,@JsonKey(name: 'session_token') String sessionToken,@JsonKey(name: 'invite_claimed') InviteClaimInfo? inviteClaimed
});


$UserCopyWith<$Res> get user;$InviteClaimInfoCopyWith<$Res>? get inviteClaimed;

}
/// @nodoc
class _$LoginResponseCopyWithImpl<$Res>
    implements $LoginResponseCopyWith<$Res> {
  _$LoginResponseCopyWithImpl(this._self, this._then);

  final LoginResponse _self;
  final $Res Function(LoginResponse) _then;

/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? sessionToken = null,Object? inviteClaimed = freezed,}) {
  return _then(LoginResponse(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,sessionToken: null == sessionToken ? _self.sessionToken : sessionToken // ignore: cast_nullable_to_non_nullable
as String,inviteClaimed: freezed == inviteClaimed ? _self.inviteClaimed : inviteClaimed // ignore: cast_nullable_to_non_nullable
as InviteClaimInfo?,
  ));
}
/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteClaimInfoCopyWith<$Res>? get inviteClaimed {
    if (_self.inviteClaimed == null) {
    return null;
  }

  return $InviteClaimInfoCopyWith<$Res>(_self.inviteClaimed!, (value) {
    return _then(_self.copyWith(inviteClaimed: value));
  });
}
}


/// Adds pattern-matching-related methods to [LoginResponse].
extension LoginResponsePatterns on LoginResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginResponse value)  $default,){
final _that = this;
switch (_that) {
case _LoginResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LoginResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( User user, @JsonKey(name: 'session_token')  String sessionToken, @JsonKey(name: 'invite_claimed')  InviteClaimInfo? inviteClaimed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginResponse() when $default != null:
return $default(_that.user,_that.sessionToken,_that.inviteClaimed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( User user, @JsonKey(name: 'session_token')  String sessionToken, @JsonKey(name: 'invite_claimed')  InviteClaimInfo? inviteClaimed)  $default,) {final _that = this;
switch (_that) {
case _LoginResponse():
return $default(_that.user,_that.sessionToken,_that.inviteClaimed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( User user, @JsonKey(name: 'session_token')  String sessionToken, @JsonKey(name: 'invite_claimed')  InviteClaimInfo? inviteClaimed)?  $default,) {final _that = this;
switch (_that) {
case _LoginResponse() when $default != null:
return $default(_that.user,_that.sessionToken,_that.inviteClaimed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LoginResponse implements LoginResponse {
  const _LoginResponse({required this.user, @JsonKey(name: 'session_token') required this.sessionToken, @JsonKey(name: 'invite_claimed') this.inviteClaimed});
  factory _LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);

@override final  User user;
@override@JsonKey(name: 'session_token') final  String sessionToken;
@override@JsonKey(name: 'invite_claimed') final  InviteClaimInfo? inviteClaimed;

/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginResponseCopyWith<_LoginResponse> get copyWith => __$LoginResponseCopyWithImpl<_LoginResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoginResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginResponse&&(identical(other.user, user) || other.user == user)&&(identical(other.sessionToken, sessionToken) || other.sessionToken == sessionToken)&&(identical(other.inviteClaimed, inviteClaimed) || other.inviteClaimed == inviteClaimed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,user,sessionToken,inviteClaimed);
}

@override
String toString() {
    return 'LoginResponse(user: $user, sessionToken: $sessionToken, inviteClaimed: $inviteClaimed)';
}


}

/// @nodoc
abstract mixin class _$LoginResponseCopyWith<$Res> implements $LoginResponseCopyWith<$Res> {
  factory _$LoginResponseCopyWith(_LoginResponse value, $Res Function(_LoginResponse) _then) = __$LoginResponseCopyWithImpl;
@override @useResult
$Res call({
 User user,@JsonKey(name: 'session_token') String sessionToken,@JsonKey(name: 'invite_claimed') InviteClaimInfo? inviteClaimed
});


@override $UserCopyWith<$Res> get user;@override $InviteClaimInfoCopyWith<$Res>? get inviteClaimed;

}
/// @nodoc
class __$LoginResponseCopyWithImpl<$Res>
    implements _$LoginResponseCopyWith<$Res> {
  __$LoginResponseCopyWithImpl(this._self, this._then);

  final _LoginResponse _self;
  final $Res Function(_LoginResponse) _then;

/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? sessionToken = null,Object? inviteClaimed = freezed,}) {
  return _then(_LoginResponse(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,sessionToken: null == sessionToken ? _self.sessionToken : sessionToken // ignore: cast_nullable_to_non_nullable
as String,inviteClaimed: freezed == inviteClaimed ? _self.inviteClaimed : inviteClaimed // ignore: cast_nullable_to_non_nullable
as InviteClaimInfo?,
  ));
}

/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of LoginResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteClaimInfoCopyWith<$Res>? get inviteClaimed {
    if (_self.inviteClaimed == null) {
    return null;
  }

  return $InviteClaimInfoCopyWith<$Res>(_self.inviteClaimed!, (value) {
    return _then(_self.copyWith(inviteClaimed: value));
  });
}
}


/// @nodoc
mixin _$RegisterResponse {

 User get user;@JsonKey(name: 'session_token') String? get sessionToken;@JsonKey(name: 'invite_claimed') InviteClaimInfo? get inviteClaimed;@JsonKey(name: 'verification_required') bool get verificationRequired;@JsonKey(name: 'verification_delivery') String get verificationDelivery; String? get message;
/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterResponseCopyWith<RegisterResponse> get copyWith => _$RegisterResponseCopyWithImpl<RegisterResponse>(this as RegisterResponse, _$identity);

  /// Serializes this RegisterResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RegisterResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterResponse&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.sessionToken, _this.sessionToken) || other.sessionToken == _this.sessionToken)&&(identical(other.inviteClaimed, _this.inviteClaimed) || other.inviteClaimed == _this.inviteClaimed)&&(identical(other.verificationRequired, _this.verificationRequired) || other.verificationRequired == _this.verificationRequired)&&(identical(other.verificationDelivery, _this.verificationDelivery) || other.verificationDelivery == _this.verificationDelivery)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RegisterResponse;
  return Object.hash(runtimeType,_this.user,_this.sessionToken,_this.inviteClaimed,_this.verificationRequired,_this.verificationDelivery,_this.message);
}

@override
String toString() {
  final _this = this as RegisterResponse;
  return 'RegisterResponse(user: ${_this.user}, sessionToken: ${_this.sessionToken}, inviteClaimed: ${_this.inviteClaimed}, verificationRequired: ${_this.verificationRequired}, verificationDelivery: ${_this.verificationDelivery}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $RegisterResponseCopyWith<$Res>  {
  factory $RegisterResponseCopyWith(RegisterResponse value, $Res Function(RegisterResponse) _then) = _$RegisterResponseCopyWithImpl;
@useResult
$Res call({
 User user,@JsonKey(name: 'session_token') String? sessionToken,@JsonKey(name: 'invite_claimed') InviteClaimInfo? inviteClaimed,@JsonKey(name: 'verification_required') bool verificationRequired,@JsonKey(name: 'verification_delivery') String verificationDelivery, String? message
});


$UserCopyWith<$Res> get user;$InviteClaimInfoCopyWith<$Res>? get inviteClaimed;

}
/// @nodoc
class _$RegisterResponseCopyWithImpl<$Res>
    implements $RegisterResponseCopyWith<$Res> {
  _$RegisterResponseCopyWithImpl(this._self, this._then);

  final RegisterResponse _self;
  final $Res Function(RegisterResponse) _then;

/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? sessionToken = freezed,Object? inviteClaimed = freezed,Object? verificationRequired = null,Object? verificationDelivery = null,Object? message = freezed,}) {
  return _then(RegisterResponse(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,sessionToken: freezed == sessionToken ? _self.sessionToken : sessionToken // ignore: cast_nullable_to_non_nullable
as String?,inviteClaimed: freezed == inviteClaimed ? _self.inviteClaimed : inviteClaimed // ignore: cast_nullable_to_non_nullable
as InviteClaimInfo?,verificationRequired: null == verificationRequired ? _self.verificationRequired : verificationRequired // ignore: cast_nullable_to_non_nullable
as bool,verificationDelivery: null == verificationDelivery ? _self.verificationDelivery : verificationDelivery // ignore: cast_nullable_to_non_nullable
as String,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteClaimInfoCopyWith<$Res>? get inviteClaimed {
    if (_self.inviteClaimed == null) {
    return null;
  }

  return $InviteClaimInfoCopyWith<$Res>(_self.inviteClaimed!, (value) {
    return _then(_self.copyWith(inviteClaimed: value));
  });
}
}


/// Adds pattern-matching-related methods to [RegisterResponse].
extension RegisterResponsePatterns on RegisterResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterResponse value)  $default,){
final _that = this;
switch (_that) {
case _RegisterResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( User user, @JsonKey(name: 'session_token')  String? sessionToken, @JsonKey(name: 'invite_claimed')  InviteClaimInfo? inviteClaimed, @JsonKey(name: 'verification_required')  bool verificationRequired, @JsonKey(name: 'verification_delivery')  String verificationDelivery,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterResponse() when $default != null:
return $default(_that.user,_that.sessionToken,_that.inviteClaimed,_that.verificationRequired,_that.verificationDelivery,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( User user, @JsonKey(name: 'session_token')  String? sessionToken, @JsonKey(name: 'invite_claimed')  InviteClaimInfo? inviteClaimed, @JsonKey(name: 'verification_required')  bool verificationRequired, @JsonKey(name: 'verification_delivery')  String verificationDelivery,  String? message)  $default,) {final _that = this;
switch (_that) {
case _RegisterResponse():
return $default(_that.user,_that.sessionToken,_that.inviteClaimed,_that.verificationRequired,_that.verificationDelivery,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( User user, @JsonKey(name: 'session_token')  String? sessionToken, @JsonKey(name: 'invite_claimed')  InviteClaimInfo? inviteClaimed, @JsonKey(name: 'verification_required')  bool verificationRequired, @JsonKey(name: 'verification_delivery')  String verificationDelivery,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _RegisterResponse() when $default != null:
return $default(_that.user,_that.sessionToken,_that.inviteClaimed,_that.verificationRequired,_that.verificationDelivery,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegisterResponse implements RegisterResponse {
  const _RegisterResponse({required this.user, @JsonKey(name: 'session_token') this.sessionToken, @JsonKey(name: 'invite_claimed') this.inviteClaimed, @JsonKey(name: 'verification_required') this.verificationRequired = false, @JsonKey(name: 'verification_delivery') this.verificationDelivery = 'none', this.message});
  factory _RegisterResponse.fromJson(Map<String, dynamic> json) => _$RegisterResponseFromJson(json);

@override final  User user;
@override@JsonKey(name: 'session_token') final  String? sessionToken;
@override@JsonKey(name: 'invite_claimed') final  InviteClaimInfo? inviteClaimed;
@override@JsonKey(name: 'verification_required') final  bool verificationRequired;
@override@JsonKey(name: 'verification_delivery') final  String verificationDelivery;
@override final  String? message;

/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterResponseCopyWith<_RegisterResponse> get copyWith => __$RegisterResponseCopyWithImpl<_RegisterResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterResponse&&(identical(other.user, user) || other.user == user)&&(identical(other.sessionToken, sessionToken) || other.sessionToken == sessionToken)&&(identical(other.inviteClaimed, inviteClaimed) || other.inviteClaimed == inviteClaimed)&&(identical(other.verificationRequired, verificationRequired) || other.verificationRequired == verificationRequired)&&(identical(other.verificationDelivery, verificationDelivery) || other.verificationDelivery == verificationDelivery)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,user,sessionToken,inviteClaimed,verificationRequired,verificationDelivery,message);
}

@override
String toString() {
    return 'RegisterResponse(user: $user, sessionToken: $sessionToken, inviteClaimed: $inviteClaimed, verificationRequired: $verificationRequired, verificationDelivery: $verificationDelivery, message: $message)';
}


}

/// @nodoc
abstract mixin class _$RegisterResponseCopyWith<$Res> implements $RegisterResponseCopyWith<$Res> {
  factory _$RegisterResponseCopyWith(_RegisterResponse value, $Res Function(_RegisterResponse) _then) = __$RegisterResponseCopyWithImpl;
@override @useResult
$Res call({
 User user,@JsonKey(name: 'session_token') String? sessionToken,@JsonKey(name: 'invite_claimed') InviteClaimInfo? inviteClaimed,@JsonKey(name: 'verification_required') bool verificationRequired,@JsonKey(name: 'verification_delivery') String verificationDelivery, String? message
});


@override $UserCopyWith<$Res> get user;@override $InviteClaimInfoCopyWith<$Res>? get inviteClaimed;

}
/// @nodoc
class __$RegisterResponseCopyWithImpl<$Res>
    implements _$RegisterResponseCopyWith<$Res> {
  __$RegisterResponseCopyWithImpl(this._self, this._then);

  final _RegisterResponse _self;
  final $Res Function(_RegisterResponse) _then;

/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? sessionToken = freezed,Object? inviteClaimed = freezed,Object? verificationRequired = null,Object? verificationDelivery = null,Object? message = freezed,}) {
  return _then(_RegisterResponse(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,sessionToken: freezed == sessionToken ? _self.sessionToken : sessionToken // ignore: cast_nullable_to_non_nullable
as String?,inviteClaimed: freezed == inviteClaimed ? _self.inviteClaimed : inviteClaimed // ignore: cast_nullable_to_non_nullable
as InviteClaimInfo?,verificationRequired: null == verificationRequired ? _self.verificationRequired : verificationRequired // ignore: cast_nullable_to_non_nullable
as bool,verificationDelivery: null == verificationDelivery ? _self.verificationDelivery : verificationDelivery // ignore: cast_nullable_to_non_nullable
as String,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of RegisterResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteClaimInfoCopyWith<$Res>? get inviteClaimed {
    if (_self.inviteClaimed == null) {
    return null;
  }

  return $InviteClaimInfoCopyWith<$Res>(_self.inviteClaimed!, (value) {
    return _then(_self.copyWith(inviteClaimed: value));
  });
}
}


/// @nodoc
mixin _$VerifyEmailResponse {

 bool get verified; String get username; String? get email;@JsonKey(name: 'email_verified_at') DateTime? get emailVerifiedAt;
/// Create a copy of VerifyEmailResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyEmailResponseCopyWith<VerifyEmailResponse> get copyWith => _$VerifyEmailResponseCopyWithImpl<VerifyEmailResponse>(this as VerifyEmailResponse, _$identity);

  /// Serializes this VerifyEmailResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VerifyEmailResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyEmailResponse&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.emailVerifiedAt, _this.emailVerifiedAt) || other.emailVerifiedAt == _this.emailVerifiedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VerifyEmailResponse;
  return Object.hash(runtimeType,_this.verified,_this.username,_this.email,_this.emailVerifiedAt);
}

@override
String toString() {
  final _this = this as VerifyEmailResponse;
  return 'VerifyEmailResponse(verified: ${_this.verified}, username: ${_this.username}, email: ${_this.email}, emailVerifiedAt: ${_this.emailVerifiedAt})';
}


}

/// @nodoc
abstract mixin class $VerifyEmailResponseCopyWith<$Res>  {
  factory $VerifyEmailResponseCopyWith(VerifyEmailResponse value, $Res Function(VerifyEmailResponse) _then) = _$VerifyEmailResponseCopyWithImpl;
@useResult
$Res call({
 bool verified, String username, String? email,@JsonKey(name: 'email_verified_at') DateTime? emailVerifiedAt
});




}
/// @nodoc
class _$VerifyEmailResponseCopyWithImpl<$Res>
    implements $VerifyEmailResponseCopyWith<$Res> {
  _$VerifyEmailResponseCopyWithImpl(this._self, this._then);

  final VerifyEmailResponse _self;
  final $Res Function(VerifyEmailResponse) _then;

/// Create a copy of VerifyEmailResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verified = null,Object? username = null,Object? email = freezed,Object? emailVerifiedAt = freezed,}) {
  return _then(VerifyEmailResponse(
verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [VerifyEmailResponse].
extension VerifyEmailResponsePatterns on VerifyEmailResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerifyEmailResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerifyEmailResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerifyEmailResponse value)  $default,){
final _that = this;
switch (_that) {
case _VerifyEmailResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerifyEmailResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VerifyEmailResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool verified,  String username,  String? email, @JsonKey(name: 'email_verified_at')  DateTime? emailVerifiedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerifyEmailResponse() when $default != null:
return $default(_that.verified,_that.username,_that.email,_that.emailVerifiedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool verified,  String username,  String? email, @JsonKey(name: 'email_verified_at')  DateTime? emailVerifiedAt)  $default,) {final _that = this;
switch (_that) {
case _VerifyEmailResponse():
return $default(_that.verified,_that.username,_that.email,_that.emailVerifiedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool verified,  String username,  String? email, @JsonKey(name: 'email_verified_at')  DateTime? emailVerifiedAt)?  $default,) {final _that = this;
switch (_that) {
case _VerifyEmailResponse() when $default != null:
return $default(_that.verified,_that.username,_that.email,_that.emailVerifiedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VerifyEmailResponse implements VerifyEmailResponse {
  const _VerifyEmailResponse({required this.verified, required this.username, this.email, @JsonKey(name: 'email_verified_at') this.emailVerifiedAt});
  factory _VerifyEmailResponse.fromJson(Map<String, dynamic> json) => _$VerifyEmailResponseFromJson(json);

@override final  bool verified;
@override final  String username;
@override final  String? email;
@override@JsonKey(name: 'email_verified_at') final  DateTime? emailVerifiedAt;

/// Create a copy of VerifyEmailResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerifyEmailResponseCopyWith<_VerifyEmailResponse> get copyWith => __$VerifyEmailResponseCopyWithImpl<_VerifyEmailResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerifyEmailResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerifyEmailResponse&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.username, username) || other.username == username)&&(identical(other.email, email) || other.email == email)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,verified,username,email,emailVerifiedAt);
}

@override
String toString() {
    return 'VerifyEmailResponse(verified: $verified, username: $username, email: $email, emailVerifiedAt: $emailVerifiedAt)';
}


}

/// @nodoc
abstract mixin class _$VerifyEmailResponseCopyWith<$Res> implements $VerifyEmailResponseCopyWith<$Res> {
  factory _$VerifyEmailResponseCopyWith(_VerifyEmailResponse value, $Res Function(_VerifyEmailResponse) _then) = __$VerifyEmailResponseCopyWithImpl;
@override @useResult
$Res call({
 bool verified, String username, String? email,@JsonKey(name: 'email_verified_at') DateTime? emailVerifiedAt
});




}
/// @nodoc
class __$VerifyEmailResponseCopyWithImpl<$Res>
    implements _$VerifyEmailResponseCopyWith<$Res> {
  __$VerifyEmailResponseCopyWithImpl(this._self, this._then);

  final _VerifyEmailResponse _self;
  final $Res Function(_VerifyEmailResponse) _then;

/// Create a copy of VerifyEmailResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verified = null,Object? username = null,Object? email = freezed,Object? emailVerifiedAt = freezed,}) {
  return _then(_VerifyEmailResponse(
verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ResendVerificationResponse {

 String get delivery; bool get sent; String get message;
/// Create a copy of ResendVerificationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResendVerificationResponseCopyWith<ResendVerificationResponse> get copyWith => _$ResendVerificationResponseCopyWithImpl<ResendVerificationResponse>(this as ResendVerificationResponse, _$identity);

  /// Serializes this ResendVerificationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ResendVerificationResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResendVerificationResponse&&(identical(other.delivery, _this.delivery) || other.delivery == _this.delivery)&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ResendVerificationResponse;
  return Object.hash(runtimeType,_this.delivery,_this.sent,_this.message);
}

@override
String toString() {
  final _this = this as ResendVerificationResponse;
  return 'ResendVerificationResponse(delivery: ${_this.delivery}, sent: ${_this.sent}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $ResendVerificationResponseCopyWith<$Res>  {
  factory $ResendVerificationResponseCopyWith(ResendVerificationResponse value, $Res Function(ResendVerificationResponse) _then) = _$ResendVerificationResponseCopyWithImpl;
@useResult
$Res call({
 String delivery, bool sent, String message
});




}
/// @nodoc
class _$ResendVerificationResponseCopyWithImpl<$Res>
    implements $ResendVerificationResponseCopyWith<$Res> {
  _$ResendVerificationResponseCopyWithImpl(this._self, this._then);

  final ResendVerificationResponse _self;
  final $Res Function(ResendVerificationResponse) _then;

/// Create a copy of ResendVerificationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? delivery = null,Object? sent = null,Object? message = null,}) {
  return _then(ResendVerificationResponse(
delivery: null == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as String,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ResendVerificationResponse].
extension ResendVerificationResponsePatterns on ResendVerificationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResendVerificationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResendVerificationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResendVerificationResponse value)  $default,){
final _that = this;
switch (_that) {
case _ResendVerificationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResendVerificationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ResendVerificationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String delivery,  bool sent,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResendVerificationResponse() when $default != null:
return $default(_that.delivery,_that.sent,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String delivery,  bool sent,  String message)  $default,) {final _that = this;
switch (_that) {
case _ResendVerificationResponse():
return $default(_that.delivery,_that.sent,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String delivery,  bool sent,  String message)?  $default,) {final _that = this;
switch (_that) {
case _ResendVerificationResponse() when $default != null:
return $default(_that.delivery,_that.sent,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResendVerificationResponse implements ResendVerificationResponse {
  const _ResendVerificationResponse({required this.delivery, required this.sent, required this.message});
  factory _ResendVerificationResponse.fromJson(Map<String, dynamic> json) => _$ResendVerificationResponseFromJson(json);

@override final  String delivery;
@override final  bool sent;
@override final  String message;

/// Create a copy of ResendVerificationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResendVerificationResponseCopyWith<_ResendVerificationResponse> get copyWith => __$ResendVerificationResponseCopyWithImpl<_ResendVerificationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResendVerificationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResendVerificationResponse&&(identical(other.delivery, delivery) || other.delivery == delivery)&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,delivery,sent,message);
}

@override
String toString() {
    return 'ResendVerificationResponse(delivery: $delivery, sent: $sent, message: $message)';
}


}

/// @nodoc
abstract mixin class _$ResendVerificationResponseCopyWith<$Res> implements $ResendVerificationResponseCopyWith<$Res> {
  factory _$ResendVerificationResponseCopyWith(_ResendVerificationResponse value, $Res Function(_ResendVerificationResponse) _then) = __$ResendVerificationResponseCopyWithImpl;
@override @useResult
$Res call({
 String delivery, bool sent, String message
});




}
/// @nodoc
class __$ResendVerificationResponseCopyWithImpl<$Res>
    implements _$ResendVerificationResponseCopyWith<$Res> {
  __$ResendVerificationResponseCopyWithImpl(this._self, this._then);

  final _ResendVerificationResponse _self;
  final $Res Function(_ResendVerificationResponse) _then;

/// Create a copy of ResendVerificationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? delivery = null,Object? sent = null,Object? message = null,}) {
  return _then(_ResendVerificationResponse(
delivery: null == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as String,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AuthSessionInfo {

@JsonKey(name: 'session_id') String get sessionId;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'expires_at') DateTime get expiresAt;@JsonKey(name: 'is_current') bool get isCurrent;
/// Create a copy of AuthSessionInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSessionInfoCopyWith<AuthSessionInfo> get copyWith => _$AuthSessionInfoCopyWithImpl<AuthSessionInfo>(this as AuthSessionInfo, _$identity);

  /// Serializes this AuthSessionInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthSessionInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSessionInfo&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.isCurrent, _this.isCurrent) || other.isCurrent == _this.isCurrent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthSessionInfo;
  return Object.hash(runtimeType,_this.sessionId,_this.createdAt,_this.expiresAt,_this.isCurrent);
}

@override
String toString() {
  final _this = this as AuthSessionInfo;
  return 'AuthSessionInfo(sessionId: ${_this.sessionId}, createdAt: ${_this.createdAt}, expiresAt: ${_this.expiresAt}, isCurrent: ${_this.isCurrent})';
}


}

/// @nodoc
abstract mixin class $AuthSessionInfoCopyWith<$Res>  {
  factory $AuthSessionInfoCopyWith(AuthSessionInfo value, $Res Function(AuthSessionInfo) _then) = _$AuthSessionInfoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'session_id') String sessionId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'is_current') bool isCurrent
});




}
/// @nodoc
class _$AuthSessionInfoCopyWithImpl<$Res>
    implements $AuthSessionInfoCopyWith<$Res> {
  _$AuthSessionInfoCopyWithImpl(this._self, this._then);

  final AuthSessionInfo _self;
  final $Res Function(AuthSessionInfo) _then;

/// Create a copy of AuthSessionInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? createdAt = null,Object? expiresAt = null,Object? isCurrent = null,}) {
  return _then(AuthSessionInfo(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthSessionInfo].
extension AuthSessionInfoPatterns on AuthSessionInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthSessionInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthSessionInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthSessionInfo value)  $default,){
final _that = this;
switch (_that) {
case _AuthSessionInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthSessionInfo value)?  $default,){
final _that = this;
switch (_that) {
case _AuthSessionInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'session_id')  String sessionId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'is_current')  bool isCurrent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthSessionInfo() when $default != null:
return $default(_that.sessionId,_that.createdAt,_that.expiresAt,_that.isCurrent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'session_id')  String sessionId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'is_current')  bool isCurrent)  $default,) {final _that = this;
switch (_that) {
case _AuthSessionInfo():
return $default(_that.sessionId,_that.createdAt,_that.expiresAt,_that.isCurrent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'session_id')  String sessionId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'is_current')  bool isCurrent)?  $default,) {final _that = this;
switch (_that) {
case _AuthSessionInfo() when $default != null:
return $default(_that.sessionId,_that.createdAt,_that.expiresAt,_that.isCurrent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthSessionInfo implements AuthSessionInfo {
  const _AuthSessionInfo({@JsonKey(name: 'session_id') required this.sessionId, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'expires_at') required this.expiresAt, @JsonKey(name: 'is_current') this.isCurrent = false});
  factory _AuthSessionInfo.fromJson(Map<String, dynamic> json) => _$AuthSessionInfoFromJson(json);

@override@JsonKey(name: 'session_id') final  String sessionId;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;
@override@JsonKey(name: 'is_current') final  bool isCurrent;

/// Create a copy of AuthSessionInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthSessionInfoCopyWith<_AuthSessionInfo> get copyWith => __$AuthSessionInfoCopyWithImpl<_AuthSessionInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthSessionInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthSessionInfo&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,createdAt,expiresAt,isCurrent);
}

@override
String toString() {
    return 'AuthSessionInfo(sessionId: $sessionId, createdAt: $createdAt, expiresAt: $expiresAt, isCurrent: $isCurrent)';
}


}

/// @nodoc
abstract mixin class _$AuthSessionInfoCopyWith<$Res> implements $AuthSessionInfoCopyWith<$Res> {
  factory _$AuthSessionInfoCopyWith(_AuthSessionInfo value, $Res Function(_AuthSessionInfo) _then) = __$AuthSessionInfoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'session_id') String sessionId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'is_current') bool isCurrent
});




}
/// @nodoc
class __$AuthSessionInfoCopyWithImpl<$Res>
    implements _$AuthSessionInfoCopyWith<$Res> {
  __$AuthSessionInfoCopyWithImpl(this._self, this._then);

  final _AuthSessionInfo _self;
  final $Res Function(_AuthSessionInfo) _then;

/// Create a copy of AuthSessionInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? createdAt = null,Object? expiresAt = null,Object? isCurrent = null,}) {
  return _then(_AuthSessionInfo(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ForgotPasswordResponse {

 bool get sent; String get message;
/// Create a copy of ForgotPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForgotPasswordResponseCopyWith<ForgotPasswordResponse> get copyWith => _$ForgotPasswordResponseCopyWithImpl<ForgotPasswordResponse>(this as ForgotPasswordResponse, _$identity);

  /// Serializes this ForgotPasswordResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForgotPasswordResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForgotPasswordResponse&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForgotPasswordResponse;
  return Object.hash(runtimeType,_this.sent,_this.message);
}

@override
String toString() {
  final _this = this as ForgotPasswordResponse;
  return 'ForgotPasswordResponse(sent: ${_this.sent}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $ForgotPasswordResponseCopyWith<$Res>  {
  factory $ForgotPasswordResponseCopyWith(ForgotPasswordResponse value, $Res Function(ForgotPasswordResponse) _then) = _$ForgotPasswordResponseCopyWithImpl;
@useResult
$Res call({
 bool sent, String message
});




}
/// @nodoc
class _$ForgotPasswordResponseCopyWithImpl<$Res>
    implements $ForgotPasswordResponseCopyWith<$Res> {
  _$ForgotPasswordResponseCopyWithImpl(this._self, this._then);

  final ForgotPasswordResponse _self;
  final $Res Function(ForgotPasswordResponse) _then;

/// Create a copy of ForgotPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sent = null,Object? message = null,}) {
  return _then(ForgotPasswordResponse(
sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ForgotPasswordResponse].
extension ForgotPasswordResponsePatterns on ForgotPasswordResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForgotPasswordResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForgotPasswordResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForgotPasswordResponse value)  $default,){
final _that = this;
switch (_that) {
case _ForgotPasswordResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForgotPasswordResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ForgotPasswordResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool sent,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForgotPasswordResponse() when $default != null:
return $default(_that.sent,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool sent,  String message)  $default,) {final _that = this;
switch (_that) {
case _ForgotPasswordResponse():
return $default(_that.sent,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool sent,  String message)?  $default,) {final _that = this;
switch (_that) {
case _ForgotPasswordResponse() when $default != null:
return $default(_that.sent,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ForgotPasswordResponse implements ForgotPasswordResponse {
  const _ForgotPasswordResponse({required this.sent, required this.message});
  factory _ForgotPasswordResponse.fromJson(Map<String, dynamic> json) => _$ForgotPasswordResponseFromJson(json);

@override final  bool sent;
@override final  String message;

/// Create a copy of ForgotPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForgotPasswordResponseCopyWith<_ForgotPasswordResponse> get copyWith => __$ForgotPasswordResponseCopyWithImpl<_ForgotPasswordResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForgotPasswordResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForgotPasswordResponse&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sent,message);
}

@override
String toString() {
    return 'ForgotPasswordResponse(sent: $sent, message: $message)';
}


}

/// @nodoc
abstract mixin class _$ForgotPasswordResponseCopyWith<$Res> implements $ForgotPasswordResponseCopyWith<$Res> {
  factory _$ForgotPasswordResponseCopyWith(_ForgotPasswordResponse value, $Res Function(_ForgotPasswordResponse) _then) = __$ForgotPasswordResponseCopyWithImpl;
@override @useResult
$Res call({
 bool sent, String message
});




}
/// @nodoc
class __$ForgotPasswordResponseCopyWithImpl<$Res>
    implements _$ForgotPasswordResponseCopyWith<$Res> {
  __$ForgotPasswordResponseCopyWithImpl(this._self, this._then);

  final _ForgotPasswordResponse _self;
  final $Res Function(_ForgotPasswordResponse) _then;

/// Create a copy of ForgotPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sent = null,Object? message = null,}) {
  return _then(_ForgotPasswordResponse(
sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ResetPasswordResponse {

 bool get reset; String get username;
/// Create a copy of ResetPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResetPasswordResponseCopyWith<ResetPasswordResponse> get copyWith => _$ResetPasswordResponseCopyWithImpl<ResetPasswordResponse>(this as ResetPasswordResponse, _$identity);

  /// Serializes this ResetPasswordResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ResetPasswordResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordResponse&&(identical(other.reset, _this.reset) || other.reset == _this.reset)&&(identical(other.username, _this.username) || other.username == _this.username));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ResetPasswordResponse;
  return Object.hash(runtimeType,_this.reset,_this.username);
}

@override
String toString() {
  final _this = this as ResetPasswordResponse;
  return 'ResetPasswordResponse(reset: ${_this.reset}, username: ${_this.username})';
}


}

/// @nodoc
abstract mixin class $ResetPasswordResponseCopyWith<$Res>  {
  factory $ResetPasswordResponseCopyWith(ResetPasswordResponse value, $Res Function(ResetPasswordResponse) _then) = _$ResetPasswordResponseCopyWithImpl;
@useResult
$Res call({
 bool reset, String username
});




}
/// @nodoc
class _$ResetPasswordResponseCopyWithImpl<$Res>
    implements $ResetPasswordResponseCopyWith<$Res> {
  _$ResetPasswordResponseCopyWithImpl(this._self, this._then);

  final ResetPasswordResponse _self;
  final $Res Function(ResetPasswordResponse) _then;

/// Create a copy of ResetPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reset = null,Object? username = null,}) {
  return _then(ResetPasswordResponse(
reset: null == reset ? _self.reset : reset // ignore: cast_nullable_to_non_nullable
as bool,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ResetPasswordResponse].
extension ResetPasswordResponsePatterns on ResetPasswordResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResetPasswordResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResetPasswordResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResetPasswordResponse value)  $default,){
final _that = this;
switch (_that) {
case _ResetPasswordResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResetPasswordResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ResetPasswordResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool reset,  String username)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResetPasswordResponse() when $default != null:
return $default(_that.reset,_that.username);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool reset,  String username)  $default,) {final _that = this;
switch (_that) {
case _ResetPasswordResponse():
return $default(_that.reset,_that.username);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool reset,  String username)?  $default,) {final _that = this;
switch (_that) {
case _ResetPasswordResponse() when $default != null:
return $default(_that.reset,_that.username);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResetPasswordResponse implements ResetPasswordResponse {
  const _ResetPasswordResponse({required this.reset, required this.username});
  factory _ResetPasswordResponse.fromJson(Map<String, dynamic> json) => _$ResetPasswordResponseFromJson(json);

@override final  bool reset;
@override final  String username;

/// Create a copy of ResetPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResetPasswordResponseCopyWith<_ResetPasswordResponse> get copyWith => __$ResetPasswordResponseCopyWithImpl<_ResetPasswordResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResetPasswordResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResetPasswordResponse&&(identical(other.reset, reset) || other.reset == reset)&&(identical(other.username, username) || other.username == username));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reset,username);
}

@override
String toString() {
    return 'ResetPasswordResponse(reset: $reset, username: $username)';
}


}

/// @nodoc
abstract mixin class _$ResetPasswordResponseCopyWith<$Res> implements $ResetPasswordResponseCopyWith<$Res> {
  factory _$ResetPasswordResponseCopyWith(_ResetPasswordResponse value, $Res Function(_ResetPasswordResponse) _then) = __$ResetPasswordResponseCopyWithImpl;
@override @useResult
$Res call({
 bool reset, String username
});




}
/// @nodoc
class __$ResetPasswordResponseCopyWithImpl<$Res>
    implements _$ResetPasswordResponseCopyWith<$Res> {
  __$ResetPasswordResponseCopyWithImpl(this._self, this._then);

  final _ResetPasswordResponse _self;
  final $Res Function(_ResetPasswordResponse) _then;

/// Create a copy of ResetPasswordResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reset = null,Object? username = null,}) {
  return _then(_ResetPasswordResponse(
reset: null == reset ? _self.reset : reset // ignore: cast_nullable_to_non_nullable
as bool,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
