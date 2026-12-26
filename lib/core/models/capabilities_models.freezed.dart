// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'capabilities_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AIQuotaInfo {

@JsonKey(name: 'owner_type') String get ownerType;@JsonKey(name: 'owner_id') String get ownerId;@JsonKey(name: 'plan_id') String? get planId;@JsonKey(name: 'plan_name') String? get planName;@JsonKey(name: 'daily_limit') int? get dailyLimit;@JsonKey(name: 'used_today') int get usedToday;@JsonKey(name: 'remaining_today') int? get remainingToday;@JsonKey(name: 'unlimited_reason') String? get unlimitedReason;
/// Create a copy of AIQuotaInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AIQuotaInfoCopyWith<AIQuotaInfo> get copyWith => _$AIQuotaInfoCopyWithImpl<AIQuotaInfo>(this as AIQuotaInfo, _$identity);

  /// Serializes this AIQuotaInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AIQuotaInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AIQuotaInfo&&(identical(other.ownerType, _this.ownerType) || other.ownerType == _this.ownerType)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.dailyLimit, _this.dailyLimit) || other.dailyLimit == _this.dailyLimit)&&(identical(other.usedToday, _this.usedToday) || other.usedToday == _this.usedToday)&&(identical(other.remainingToday, _this.remainingToday) || other.remainingToday == _this.remainingToday)&&(identical(other.unlimitedReason, _this.unlimitedReason) || other.unlimitedReason == _this.unlimitedReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AIQuotaInfo;
  return Object.hash(runtimeType,_this.ownerType,_this.ownerId,_this.planId,_this.planName,_this.dailyLimit,_this.usedToday,_this.remainingToday,_this.unlimitedReason);
}

@override
String toString() {
  final _this = this as AIQuotaInfo;
  return 'AIQuotaInfo(ownerType: ${_this.ownerType}, ownerId: ${_this.ownerId}, planId: ${_this.planId}, planName: ${_this.planName}, dailyLimit: ${_this.dailyLimit}, usedToday: ${_this.usedToday}, remainingToday: ${_this.remainingToday}, unlimitedReason: ${_this.unlimitedReason})';
}


}

/// @nodoc
abstract mixin class $AIQuotaInfoCopyWith<$Res>  {
  factory $AIQuotaInfoCopyWith(AIQuotaInfo value, $Res Function(AIQuotaInfo) _then) = _$AIQuotaInfoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'owner_type') String ownerType,@JsonKey(name: 'owner_id') String ownerId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'daily_limit') int? dailyLimit,@JsonKey(name: 'used_today') int usedToday,@JsonKey(name: 'remaining_today') int? remainingToday,@JsonKey(name: 'unlimited_reason') String? unlimitedReason
});




}
/// @nodoc
class _$AIQuotaInfoCopyWithImpl<$Res>
    implements $AIQuotaInfoCopyWith<$Res> {
  _$AIQuotaInfoCopyWithImpl(this._self, this._then);

  final AIQuotaInfo _self;
  final $Res Function(AIQuotaInfo) _then;

/// Create a copy of AIQuotaInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerType = null,Object? ownerId = null,Object? planId = freezed,Object? planName = freezed,Object? dailyLimit = freezed,Object? usedToday = null,Object? remainingToday = freezed,Object? unlimitedReason = freezed,}) {
  return _then(AIQuotaInfo(
ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,dailyLimit: freezed == dailyLimit ? _self.dailyLimit : dailyLimit // ignore: cast_nullable_to_non_nullable
as int?,usedToday: null == usedToday ? _self.usedToday : usedToday // ignore: cast_nullable_to_non_nullable
as int,remainingToday: freezed == remainingToday ? _self.remainingToday : remainingToday // ignore: cast_nullable_to_non_nullable
as int?,unlimitedReason: freezed == unlimitedReason ? _self.unlimitedReason : unlimitedReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AIQuotaInfo].
extension AIQuotaInfoPatterns on AIQuotaInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AIQuotaInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AIQuotaInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AIQuotaInfo value)  $default,){
final _that = this;
switch (_that) {
case _AIQuotaInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AIQuotaInfo value)?  $default,){
final _that = this;
switch (_that) {
case _AIQuotaInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'owner_type')  String ownerType, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'daily_limit')  int? dailyLimit, @JsonKey(name: 'used_today')  int usedToday, @JsonKey(name: 'remaining_today')  int? remainingToday, @JsonKey(name: 'unlimited_reason')  String? unlimitedReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AIQuotaInfo() when $default != null:
return $default(_that.ownerType,_that.ownerId,_that.planId,_that.planName,_that.dailyLimit,_that.usedToday,_that.remainingToday,_that.unlimitedReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'owner_type')  String ownerType, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'daily_limit')  int? dailyLimit, @JsonKey(name: 'used_today')  int usedToday, @JsonKey(name: 'remaining_today')  int? remainingToday, @JsonKey(name: 'unlimited_reason')  String? unlimitedReason)  $default,) {final _that = this;
switch (_that) {
case _AIQuotaInfo():
return $default(_that.ownerType,_that.ownerId,_that.planId,_that.planName,_that.dailyLimit,_that.usedToday,_that.remainingToday,_that.unlimitedReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'owner_type')  String ownerType, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'daily_limit')  int? dailyLimit, @JsonKey(name: 'used_today')  int usedToday, @JsonKey(name: 'remaining_today')  int? remainingToday, @JsonKey(name: 'unlimited_reason')  String? unlimitedReason)?  $default,) {final _that = this;
switch (_that) {
case _AIQuotaInfo() when $default != null:
return $default(_that.ownerType,_that.ownerId,_that.planId,_that.planName,_that.dailyLimit,_that.usedToday,_that.remainingToday,_that.unlimitedReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AIQuotaInfo implements AIQuotaInfo {
  const _AIQuotaInfo({@JsonKey(name: 'owner_type') this.ownerType = 'user', @JsonKey(name: 'owner_id') this.ownerId = '', @JsonKey(name: 'plan_id') this.planId, @JsonKey(name: 'plan_name') this.planName, @JsonKey(name: 'daily_limit') this.dailyLimit, @JsonKey(name: 'used_today') this.usedToday = 0, @JsonKey(name: 'remaining_today') this.remainingToday, @JsonKey(name: 'unlimited_reason') this.unlimitedReason});
  factory _AIQuotaInfo.fromJson(Map<String, dynamic> json) => _$AIQuotaInfoFromJson(json);

@override@JsonKey(name: 'owner_type') final  String ownerType;
@override@JsonKey(name: 'owner_id') final  String ownerId;
@override@JsonKey(name: 'plan_id') final  String? planId;
@override@JsonKey(name: 'plan_name') final  String? planName;
@override@JsonKey(name: 'daily_limit') final  int? dailyLimit;
@override@JsonKey(name: 'used_today') final  int usedToday;
@override@JsonKey(name: 'remaining_today') final  int? remainingToday;
@override@JsonKey(name: 'unlimited_reason') final  String? unlimitedReason;

/// Create a copy of AIQuotaInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AIQuotaInfoCopyWith<_AIQuotaInfo> get copyWith => __$AIQuotaInfoCopyWithImpl<_AIQuotaInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AIQuotaInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AIQuotaInfo&&(identical(other.ownerType, ownerType) || other.ownerType == ownerType)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.dailyLimit, dailyLimit) || other.dailyLimit == dailyLimit)&&(identical(other.usedToday, usedToday) || other.usedToday == usedToday)&&(identical(other.remainingToday, remainingToday) || other.remainingToday == remainingToday)&&(identical(other.unlimitedReason, unlimitedReason) || other.unlimitedReason == unlimitedReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ownerType,ownerId,planId,planName,dailyLimit,usedToday,remainingToday,unlimitedReason);
}

@override
String toString() {
    return 'AIQuotaInfo(ownerType: $ownerType, ownerId: $ownerId, planId: $planId, planName: $planName, dailyLimit: $dailyLimit, usedToday: $usedToday, remainingToday: $remainingToday, unlimitedReason: $unlimitedReason)';
}


}

/// @nodoc
abstract mixin class _$AIQuotaInfoCopyWith<$Res> implements $AIQuotaInfoCopyWith<$Res> {
  factory _$AIQuotaInfoCopyWith(_AIQuotaInfo value, $Res Function(_AIQuotaInfo) _then) = __$AIQuotaInfoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'owner_type') String ownerType,@JsonKey(name: 'owner_id') String ownerId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'daily_limit') int? dailyLimit,@JsonKey(name: 'used_today') int usedToday,@JsonKey(name: 'remaining_today') int? remainingToday,@JsonKey(name: 'unlimited_reason') String? unlimitedReason
});




}
/// @nodoc
class __$AIQuotaInfoCopyWithImpl<$Res>
    implements _$AIQuotaInfoCopyWith<$Res> {
  __$AIQuotaInfoCopyWithImpl(this._self, this._then);

  final _AIQuotaInfo _self;
  final $Res Function(_AIQuotaInfo) _then;

/// Create a copy of AIQuotaInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerType = null,Object? ownerId = null,Object? planId = freezed,Object? planName = freezed,Object? dailyLimit = freezed,Object? usedToday = null,Object? remainingToday = freezed,Object? unlimitedReason = freezed,}) {
  return _then(_AIQuotaInfo(
ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,dailyLimit: freezed == dailyLimit ? _self.dailyLimit : dailyLimit // ignore: cast_nullable_to_non_nullable
as int?,usedToday: null == usedToday ? _self.usedToday : usedToday // ignore: cast_nullable_to_non_nullable
as int,remainingToday: freezed == remainingToday ? _self.remainingToday : remainingToday // ignore: cast_nullable_to_non_nullable
as int?,unlimitedReason: freezed == unlimitedReason ? _self.unlimitedReason : unlimitedReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CommercialExtensionSummary {

@JsonKey(name: 'extension_id') String get extensionId;@JsonKey(name: 'display_name') String get displayName; String get version;@JsonKey(name: 'spi_version') int? get spiVersion;
/// Create a copy of CommercialExtensionSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommercialExtensionSummaryCopyWith<CommercialExtensionSummary> get copyWith => _$CommercialExtensionSummaryCopyWithImpl<CommercialExtensionSummary>(this as CommercialExtensionSummary, _$identity);

  /// Serializes this CommercialExtensionSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommercialExtensionSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommercialExtensionSummary&&(identical(other.extensionId, _this.extensionId) || other.extensionId == _this.extensionId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.spiVersion, _this.spiVersion) || other.spiVersion == _this.spiVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommercialExtensionSummary;
  return Object.hash(runtimeType,_this.extensionId,_this.displayName,_this.version,_this.spiVersion);
}

@override
String toString() {
  final _this = this as CommercialExtensionSummary;
  return 'CommercialExtensionSummary(extensionId: ${_this.extensionId}, displayName: ${_this.displayName}, version: ${_this.version}, spiVersion: ${_this.spiVersion})';
}


}

/// @nodoc
abstract mixin class $CommercialExtensionSummaryCopyWith<$Res>  {
  factory $CommercialExtensionSummaryCopyWith(CommercialExtensionSummary value, $Res Function(CommercialExtensionSummary) _then) = _$CommercialExtensionSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'extension_id') String extensionId,@JsonKey(name: 'display_name') String displayName, String version,@JsonKey(name: 'spi_version') int? spiVersion
});




}
/// @nodoc
class _$CommercialExtensionSummaryCopyWithImpl<$Res>
    implements $CommercialExtensionSummaryCopyWith<$Res> {
  _$CommercialExtensionSummaryCopyWithImpl(this._self, this._then);

  final CommercialExtensionSummary _self;
  final $Res Function(CommercialExtensionSummary) _then;

/// Create a copy of CommercialExtensionSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? extensionId = null,Object? displayName = null,Object? version = null,Object? spiVersion = freezed,}) {
  return _then(CommercialExtensionSummary(
extensionId: null == extensionId ? _self.extensionId : extensionId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,spiVersion: freezed == spiVersion ? _self.spiVersion : spiVersion // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [CommercialExtensionSummary].
extension CommercialExtensionSummaryPatterns on CommercialExtensionSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommercialExtensionSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommercialExtensionSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommercialExtensionSummary value)  $default,){
final _that = this;
switch (_that) {
case _CommercialExtensionSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommercialExtensionSummary value)?  $default,){
final _that = this;
switch (_that) {
case _CommercialExtensionSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'extension_id')  String extensionId, @JsonKey(name: 'display_name')  String displayName,  String version, @JsonKey(name: 'spi_version')  int? spiVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommercialExtensionSummary() when $default != null:
return $default(_that.extensionId,_that.displayName,_that.version,_that.spiVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'extension_id')  String extensionId, @JsonKey(name: 'display_name')  String displayName,  String version, @JsonKey(name: 'spi_version')  int? spiVersion)  $default,) {final _that = this;
switch (_that) {
case _CommercialExtensionSummary():
return $default(_that.extensionId,_that.displayName,_that.version,_that.spiVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'extension_id')  String extensionId, @JsonKey(name: 'display_name')  String displayName,  String version, @JsonKey(name: 'spi_version')  int? spiVersion)?  $default,) {final _that = this;
switch (_that) {
case _CommercialExtensionSummary() when $default != null:
return $default(_that.extensionId,_that.displayName,_that.version,_that.spiVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommercialExtensionSummary implements CommercialExtensionSummary {
  const _CommercialExtensionSummary({@JsonKey(name: 'extension_id') required this.extensionId, @JsonKey(name: 'display_name') required this.displayName, required this.version, @JsonKey(name: 'spi_version') this.spiVersion});
  factory _CommercialExtensionSummary.fromJson(Map<String, dynamic> json) => _$CommercialExtensionSummaryFromJson(json);

@override@JsonKey(name: 'extension_id') final  String extensionId;
@override@JsonKey(name: 'display_name') final  String displayName;
@override final  String version;
@override@JsonKey(name: 'spi_version') final  int? spiVersion;

/// Create a copy of CommercialExtensionSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommercialExtensionSummaryCopyWith<_CommercialExtensionSummary> get copyWith => __$CommercialExtensionSummaryCopyWithImpl<_CommercialExtensionSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommercialExtensionSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommercialExtensionSummary&&(identical(other.extensionId, extensionId) || other.extensionId == extensionId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.version, version) || other.version == version)&&(identical(other.spiVersion, spiVersion) || other.spiVersion == spiVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,extensionId,displayName,version,spiVersion);
}

@override
String toString() {
    return 'CommercialExtensionSummary(extensionId: $extensionId, displayName: $displayName, version: $version, spiVersion: $spiVersion)';
}


}

/// @nodoc
abstract mixin class _$CommercialExtensionSummaryCopyWith<$Res> implements $CommercialExtensionSummaryCopyWith<$Res> {
  factory _$CommercialExtensionSummaryCopyWith(_CommercialExtensionSummary value, $Res Function(_CommercialExtensionSummary) _then) = __$CommercialExtensionSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'extension_id') String extensionId,@JsonKey(name: 'display_name') String displayName, String version,@JsonKey(name: 'spi_version') int? spiVersion
});




}
/// @nodoc
class __$CommercialExtensionSummaryCopyWithImpl<$Res>
    implements _$CommercialExtensionSummaryCopyWith<$Res> {
  __$CommercialExtensionSummaryCopyWithImpl(this._self, this._then);

  final _CommercialExtensionSummary _self;
  final $Res Function(_CommercialExtensionSummary) _then;

/// Create a copy of CommercialExtensionSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? extensionId = null,Object? displayName = null,Object? version = null,Object? spiVersion = freezed,}) {
  return _then(_CommercialExtensionSummary(
extensionId: null == extensionId ? _self.extensionId : extensionId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,spiVersion: freezed == spiVersion ? _self.spiVersion : spiVersion // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$CommercialInfo {

 String get edition;@JsonKey(name: 'billing_enabled') bool get billingEnabled;@JsonKey(name: 'subscription_management') bool get subscriptionManagement;@JsonKey(name: 'checkout_enabled') bool get checkoutEnabled;@JsonKey(name: 'quota_enforcement_enabled') bool get quotaEnforcementEnabled; List<CommercialExtensionSummary> get extensions;
/// Create a copy of CommercialInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommercialInfoCopyWith<CommercialInfo> get copyWith => _$CommercialInfoCopyWithImpl<CommercialInfo>(this as CommercialInfo, _$identity);

  /// Serializes this CommercialInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommercialInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommercialInfo&&(identical(other.edition, _this.edition) || other.edition == _this.edition)&&(identical(other.billingEnabled, _this.billingEnabled) || other.billingEnabled == _this.billingEnabled)&&(identical(other.subscriptionManagement, _this.subscriptionManagement) || other.subscriptionManagement == _this.subscriptionManagement)&&(identical(other.checkoutEnabled, _this.checkoutEnabled) || other.checkoutEnabled == _this.checkoutEnabled)&&(identical(other.quotaEnforcementEnabled, _this.quotaEnforcementEnabled) || other.quotaEnforcementEnabled == _this.quotaEnforcementEnabled)&&const DeepCollectionEquality().equals(other.extensions, _this.extensions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommercialInfo;
  return Object.hash(runtimeType,_this.edition,_this.billingEnabled,_this.subscriptionManagement,_this.checkoutEnabled,_this.quotaEnforcementEnabled,const DeepCollectionEquality().hash(_this.extensions));
}

@override
String toString() {
  final _this = this as CommercialInfo;
  return 'CommercialInfo(edition: ${_this.edition}, billingEnabled: ${_this.billingEnabled}, subscriptionManagement: ${_this.subscriptionManagement}, checkoutEnabled: ${_this.checkoutEnabled}, quotaEnforcementEnabled: ${_this.quotaEnforcementEnabled}, extensions: ${_this.extensions})';
}


}

/// @nodoc
abstract mixin class $CommercialInfoCopyWith<$Res>  {
  factory $CommercialInfoCopyWith(CommercialInfo value, $Res Function(CommercialInfo) _then) = _$CommercialInfoCopyWithImpl;
@useResult
$Res call({
 String edition,@JsonKey(name: 'billing_enabled') bool billingEnabled,@JsonKey(name: 'subscription_management') bool subscriptionManagement,@JsonKey(name: 'checkout_enabled') bool checkoutEnabled,@JsonKey(name: 'quota_enforcement_enabled') bool quotaEnforcementEnabled, List<CommercialExtensionSummary> extensions
});




}
/// @nodoc
class _$CommercialInfoCopyWithImpl<$Res>
    implements $CommercialInfoCopyWith<$Res> {
  _$CommercialInfoCopyWithImpl(this._self, this._then);

  final CommercialInfo _self;
  final $Res Function(CommercialInfo) _then;

/// Create a copy of CommercialInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? edition = null,Object? billingEnabled = null,Object? subscriptionManagement = null,Object? checkoutEnabled = null,Object? quotaEnforcementEnabled = null,Object? extensions = null,}) {
  return _then(CommercialInfo(
edition: null == edition ? _self.edition : edition // ignore: cast_nullable_to_non_nullable
as String,billingEnabled: null == billingEnabled ? _self.billingEnabled : billingEnabled // ignore: cast_nullable_to_non_nullable
as bool,subscriptionManagement: null == subscriptionManagement ? _self.subscriptionManagement : subscriptionManagement // ignore: cast_nullable_to_non_nullable
as bool,checkoutEnabled: null == checkoutEnabled ? _self.checkoutEnabled : checkoutEnabled // ignore: cast_nullable_to_non_nullable
as bool,quotaEnforcementEnabled: null == quotaEnforcementEnabled ? _self.quotaEnforcementEnabled : quotaEnforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,extensions: null == extensions ? _self.extensions : extensions // ignore: cast_nullable_to_non_nullable
as List<CommercialExtensionSummary>,
  ));
}

}


/// Adds pattern-matching-related methods to [CommercialInfo].
extension CommercialInfoPatterns on CommercialInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommercialInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommercialInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommercialInfo value)  $default,){
final _that = this;
switch (_that) {
case _CommercialInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommercialInfo value)?  $default,){
final _that = this;
switch (_that) {
case _CommercialInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String edition, @JsonKey(name: 'billing_enabled')  bool billingEnabled, @JsonKey(name: 'subscription_management')  bool subscriptionManagement, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled, @JsonKey(name: 'quota_enforcement_enabled')  bool quotaEnforcementEnabled,  List<CommercialExtensionSummary> extensions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommercialInfo() when $default != null:
return $default(_that.edition,_that.billingEnabled,_that.subscriptionManagement,_that.checkoutEnabled,_that.quotaEnforcementEnabled,_that.extensions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String edition, @JsonKey(name: 'billing_enabled')  bool billingEnabled, @JsonKey(name: 'subscription_management')  bool subscriptionManagement, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled, @JsonKey(name: 'quota_enforcement_enabled')  bool quotaEnforcementEnabled,  List<CommercialExtensionSummary> extensions)  $default,) {final _that = this;
switch (_that) {
case _CommercialInfo():
return $default(_that.edition,_that.billingEnabled,_that.subscriptionManagement,_that.checkoutEnabled,_that.quotaEnforcementEnabled,_that.extensions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String edition, @JsonKey(name: 'billing_enabled')  bool billingEnabled, @JsonKey(name: 'subscription_management')  bool subscriptionManagement, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled, @JsonKey(name: 'quota_enforcement_enabled')  bool quotaEnforcementEnabled,  List<CommercialExtensionSummary> extensions)?  $default,) {final _that = this;
switch (_that) {
case _CommercialInfo() when $default != null:
return $default(_that.edition,_that.billingEnabled,_that.subscriptionManagement,_that.checkoutEnabled,_that.quotaEnforcementEnabled,_that.extensions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommercialInfo implements CommercialInfo {
  const _CommercialInfo({this.edition = 'community', @JsonKey(name: 'billing_enabled') this.billingEnabled = false, @JsonKey(name: 'subscription_management') this.subscriptionManagement = false, @JsonKey(name: 'checkout_enabled') this.checkoutEnabled = false, @JsonKey(name: 'quota_enforcement_enabled') this.quotaEnforcementEnabled = false,  List<CommercialExtensionSummary> extensions = const <CommercialExtensionSummary>[]}): _extensions = extensions;
  factory _CommercialInfo.fromJson(Map<String, dynamic> json) => _$CommercialInfoFromJson(json);

@override@JsonKey() final  String edition;
@override@JsonKey(name: 'billing_enabled') final  bool billingEnabled;
@override@JsonKey(name: 'subscription_management') final  bool subscriptionManagement;
@override@JsonKey(name: 'checkout_enabled') final  bool checkoutEnabled;
@override@JsonKey(name: 'quota_enforcement_enabled') final  bool quotaEnforcementEnabled;
 final  List<CommercialExtensionSummary> _extensions;
@override@JsonKey() List<CommercialExtensionSummary> get extensions {
  if (_extensions is EqualUnmodifiableListView) return _extensions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extensions);
}


/// Create a copy of CommercialInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommercialInfoCopyWith<_CommercialInfo> get copyWith => __$CommercialInfoCopyWithImpl<_CommercialInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommercialInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommercialInfo&&(identical(other.edition, edition) || other.edition == edition)&&(identical(other.billingEnabled, billingEnabled) || other.billingEnabled == billingEnabled)&&(identical(other.subscriptionManagement, subscriptionManagement) || other.subscriptionManagement == subscriptionManagement)&&(identical(other.checkoutEnabled, checkoutEnabled) || other.checkoutEnabled == checkoutEnabled)&&(identical(other.quotaEnforcementEnabled, quotaEnforcementEnabled) || other.quotaEnforcementEnabled == quotaEnforcementEnabled)&&const DeepCollectionEquality().equals(other.extensions, _extensions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,edition,billingEnabled,subscriptionManagement,checkoutEnabled,quotaEnforcementEnabled,const DeepCollectionEquality().hash(_extensions));
}

@override
String toString() {
    return 'CommercialInfo(edition: $edition, billingEnabled: $billingEnabled, subscriptionManagement: $subscriptionManagement, checkoutEnabled: $checkoutEnabled, quotaEnforcementEnabled: $quotaEnforcementEnabled, extensions: $extensions)';
}


}

/// @nodoc
abstract mixin class _$CommercialInfoCopyWith<$Res> implements $CommercialInfoCopyWith<$Res> {
  factory _$CommercialInfoCopyWith(_CommercialInfo value, $Res Function(_CommercialInfo) _then) = __$CommercialInfoCopyWithImpl;
@override @useResult
$Res call({
 String edition,@JsonKey(name: 'billing_enabled') bool billingEnabled,@JsonKey(name: 'subscription_management') bool subscriptionManagement,@JsonKey(name: 'checkout_enabled') bool checkoutEnabled,@JsonKey(name: 'quota_enforcement_enabled') bool quotaEnforcementEnabled, List<CommercialExtensionSummary> extensions
});




}
/// @nodoc
class __$CommercialInfoCopyWithImpl<$Res>
    implements _$CommercialInfoCopyWith<$Res> {
  __$CommercialInfoCopyWithImpl(this._self, this._then);

  final _CommercialInfo _self;
  final $Res Function(_CommercialInfo) _then;

/// Create a copy of CommercialInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? edition = null,Object? billingEnabled = null,Object? subscriptionManagement = null,Object? checkoutEnabled = null,Object? quotaEnforcementEnabled = null,Object? extensions = null,}) {
  return _then(_CommercialInfo(
edition: null == edition ? _self.edition : edition // ignore: cast_nullable_to_non_nullable
as String,billingEnabled: null == billingEnabled ? _self.billingEnabled : billingEnabled // ignore: cast_nullable_to_non_nullable
as bool,subscriptionManagement: null == subscriptionManagement ? _self.subscriptionManagement : subscriptionManagement // ignore: cast_nullable_to_non_nullable
as bool,checkoutEnabled: null == checkoutEnabled ? _self.checkoutEnabled : checkoutEnabled // ignore: cast_nullable_to_non_nullable
as bool,quotaEnforcementEnabled: null == quotaEnforcementEnabled ? _self.quotaEnforcementEnabled : quotaEnforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,extensions: null == extensions ? _self._extensions : extensions // ignore: cast_nullable_to_non_nullable
as List<CommercialExtensionSummary>,
  ));
}


}


/// @nodoc
mixin _$SiteConfig {

@JsonKey(name: 'site_name') String get siteName;@JsonKey(name: 'site_subtitle') String get siteSubtitle;@JsonKey(name: 'public_base_url') String get publicBaseUrl;@JsonKey(name: 'announcement_banner') String get announcementBanner;@JsonKey(name: 'footer_text') String get footerText;@JsonKey(name: 'icp_number') String get icpNumber;@JsonKey(name: 'icp_url') String get icpUrl;@JsonKey(name: 'default_timezone') String get defaultTimezone;@JsonKey(name: 'default_locale') String get defaultLocale;
/// Create a copy of SiteConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteConfigCopyWith<SiteConfig> get copyWith => _$SiteConfigCopyWithImpl<SiteConfig>(this as SiteConfig, _$identity);

  /// Serializes this SiteConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SiteConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteConfig&&(identical(other.siteName, _this.siteName) || other.siteName == _this.siteName)&&(identical(other.siteSubtitle, _this.siteSubtitle) || other.siteSubtitle == _this.siteSubtitle)&&(identical(other.publicBaseUrl, _this.publicBaseUrl) || other.publicBaseUrl == _this.publicBaseUrl)&&(identical(other.announcementBanner, _this.announcementBanner) || other.announcementBanner == _this.announcementBanner)&&(identical(other.footerText, _this.footerText) || other.footerText == _this.footerText)&&(identical(other.icpNumber, _this.icpNumber) || other.icpNumber == _this.icpNumber)&&(identical(other.icpUrl, _this.icpUrl) || other.icpUrl == _this.icpUrl)&&(identical(other.defaultTimezone, _this.defaultTimezone) || other.defaultTimezone == _this.defaultTimezone)&&(identical(other.defaultLocale, _this.defaultLocale) || other.defaultLocale == _this.defaultLocale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SiteConfig;
  return Object.hash(runtimeType,_this.siteName,_this.siteSubtitle,_this.publicBaseUrl,_this.announcementBanner,_this.footerText,_this.icpNumber,_this.icpUrl,_this.defaultTimezone,_this.defaultLocale);
}

@override
String toString() {
  final _this = this as SiteConfig;
  return 'SiteConfig(siteName: ${_this.siteName}, siteSubtitle: ${_this.siteSubtitle}, publicBaseUrl: ${_this.publicBaseUrl}, announcementBanner: ${_this.announcementBanner}, footerText: ${_this.footerText}, icpNumber: ${_this.icpNumber}, icpUrl: ${_this.icpUrl}, defaultTimezone: ${_this.defaultTimezone}, defaultLocale: ${_this.defaultLocale})';
}


}

/// @nodoc
abstract mixin class $SiteConfigCopyWith<$Res>  {
  factory $SiteConfigCopyWith(SiteConfig value, $Res Function(SiteConfig) _then) = _$SiteConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'site_name') String siteName,@JsonKey(name: 'site_subtitle') String siteSubtitle,@JsonKey(name: 'public_base_url') String publicBaseUrl,@JsonKey(name: 'announcement_banner') String announcementBanner,@JsonKey(name: 'footer_text') String footerText,@JsonKey(name: 'icp_number') String icpNumber,@JsonKey(name: 'icp_url') String icpUrl,@JsonKey(name: 'default_timezone') String defaultTimezone,@JsonKey(name: 'default_locale') String defaultLocale
});




}
/// @nodoc
class _$SiteConfigCopyWithImpl<$Res>
    implements $SiteConfigCopyWith<$Res> {
  _$SiteConfigCopyWithImpl(this._self, this._then);

  final SiteConfig _self;
  final $Res Function(SiteConfig) _then;

/// Create a copy of SiteConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteName = null,Object? siteSubtitle = null,Object? publicBaseUrl = null,Object? announcementBanner = null,Object? footerText = null,Object? icpNumber = null,Object? icpUrl = null,Object? defaultTimezone = null,Object? defaultLocale = null,}) {
  return _then(SiteConfig(
siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,siteSubtitle: null == siteSubtitle ? _self.siteSubtitle : siteSubtitle // ignore: cast_nullable_to_non_nullable
as String,publicBaseUrl: null == publicBaseUrl ? _self.publicBaseUrl : publicBaseUrl // ignore: cast_nullable_to_non_nullable
as String,announcementBanner: null == announcementBanner ? _self.announcementBanner : announcementBanner // ignore: cast_nullable_to_non_nullable
as String,footerText: null == footerText ? _self.footerText : footerText // ignore: cast_nullable_to_non_nullable
as String,icpNumber: null == icpNumber ? _self.icpNumber : icpNumber // ignore: cast_nullable_to_non_nullable
as String,icpUrl: null == icpUrl ? _self.icpUrl : icpUrl // ignore: cast_nullable_to_non_nullable
as String,defaultTimezone: null == defaultTimezone ? _self.defaultTimezone : defaultTimezone // ignore: cast_nullable_to_non_nullable
as String,defaultLocale: null == defaultLocale ? _self.defaultLocale : defaultLocale // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteConfig].
extension SiteConfigPatterns on SiteConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteConfig value)  $default,){
final _that = this;
switch (_that) {
case _SiteConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteConfig value)?  $default,){
final _that = this;
switch (_that) {
case _SiteConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'site_name')  String siteName, @JsonKey(name: 'site_subtitle')  String siteSubtitle, @JsonKey(name: 'public_base_url')  String publicBaseUrl, @JsonKey(name: 'announcement_banner')  String announcementBanner, @JsonKey(name: 'footer_text')  String footerText, @JsonKey(name: 'icp_number')  String icpNumber, @JsonKey(name: 'icp_url')  String icpUrl, @JsonKey(name: 'default_timezone')  String defaultTimezone, @JsonKey(name: 'default_locale')  String defaultLocale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteConfig() when $default != null:
return $default(_that.siteName,_that.siteSubtitle,_that.publicBaseUrl,_that.announcementBanner,_that.footerText,_that.icpNumber,_that.icpUrl,_that.defaultTimezone,_that.defaultLocale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'site_name')  String siteName, @JsonKey(name: 'site_subtitle')  String siteSubtitle, @JsonKey(name: 'public_base_url')  String publicBaseUrl, @JsonKey(name: 'announcement_banner')  String announcementBanner, @JsonKey(name: 'footer_text')  String footerText, @JsonKey(name: 'icp_number')  String icpNumber, @JsonKey(name: 'icp_url')  String icpUrl, @JsonKey(name: 'default_timezone')  String defaultTimezone, @JsonKey(name: 'default_locale')  String defaultLocale)  $default,) {final _that = this;
switch (_that) {
case _SiteConfig():
return $default(_that.siteName,_that.siteSubtitle,_that.publicBaseUrl,_that.announcementBanner,_that.footerText,_that.icpNumber,_that.icpUrl,_that.defaultTimezone,_that.defaultLocale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'site_name')  String siteName, @JsonKey(name: 'site_subtitle')  String siteSubtitle, @JsonKey(name: 'public_base_url')  String publicBaseUrl, @JsonKey(name: 'announcement_banner')  String announcementBanner, @JsonKey(name: 'footer_text')  String footerText, @JsonKey(name: 'icp_number')  String icpNumber, @JsonKey(name: 'icp_url')  String icpUrl, @JsonKey(name: 'default_timezone')  String defaultTimezone, @JsonKey(name: 'default_locale')  String defaultLocale)?  $default,) {final _that = this;
switch (_that) {
case _SiteConfig() when $default != null:
return $default(_that.siteName,_that.siteSubtitle,_that.publicBaseUrl,_that.announcementBanner,_that.footerText,_that.icpNumber,_that.icpUrl,_that.defaultTimezone,_that.defaultLocale);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SiteConfig implements SiteConfig {
  const _SiteConfig({@JsonKey(name: 'site_name') this.siteName = 'OnCue', @JsonKey(name: 'site_subtitle') this.siteSubtitle = '', @JsonKey(name: 'public_base_url') this.publicBaseUrl = '', @JsonKey(name: 'announcement_banner') this.announcementBanner = '', @JsonKey(name: 'footer_text') this.footerText = '', @JsonKey(name: 'icp_number') this.icpNumber = '', @JsonKey(name: 'icp_url') this.icpUrl = '', @JsonKey(name: 'default_timezone') this.defaultTimezone = 'Asia/Shanghai', @JsonKey(name: 'default_locale') this.defaultLocale = 'en'});
  factory _SiteConfig.fromJson(Map<String, dynamic> json) => _$SiteConfigFromJson(json);

@override@JsonKey(name: 'site_name') final  String siteName;
@override@JsonKey(name: 'site_subtitle') final  String siteSubtitle;
@override@JsonKey(name: 'public_base_url') final  String publicBaseUrl;
@override@JsonKey(name: 'announcement_banner') final  String announcementBanner;
@override@JsonKey(name: 'footer_text') final  String footerText;
@override@JsonKey(name: 'icp_number') final  String icpNumber;
@override@JsonKey(name: 'icp_url') final  String icpUrl;
@override@JsonKey(name: 'default_timezone') final  String defaultTimezone;
@override@JsonKey(name: 'default_locale') final  String defaultLocale;

/// Create a copy of SiteConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteConfigCopyWith<_SiteConfig> get copyWith => __$SiteConfigCopyWithImpl<_SiteConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteConfig&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.siteSubtitle, siteSubtitle) || other.siteSubtitle == siteSubtitle)&&(identical(other.publicBaseUrl, publicBaseUrl) || other.publicBaseUrl == publicBaseUrl)&&(identical(other.announcementBanner, announcementBanner) || other.announcementBanner == announcementBanner)&&(identical(other.footerText, footerText) || other.footerText == footerText)&&(identical(other.icpNumber, icpNumber) || other.icpNumber == icpNumber)&&(identical(other.icpUrl, icpUrl) || other.icpUrl == icpUrl)&&(identical(other.defaultTimezone, defaultTimezone) || other.defaultTimezone == defaultTimezone)&&(identical(other.defaultLocale, defaultLocale) || other.defaultLocale == defaultLocale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,siteName,siteSubtitle,publicBaseUrl,announcementBanner,footerText,icpNumber,icpUrl,defaultTimezone,defaultLocale);
}

@override
String toString() {
    return 'SiteConfig(siteName: $siteName, siteSubtitle: $siteSubtitle, publicBaseUrl: $publicBaseUrl, announcementBanner: $announcementBanner, footerText: $footerText, icpNumber: $icpNumber, icpUrl: $icpUrl, defaultTimezone: $defaultTimezone, defaultLocale: $defaultLocale)';
}


}

/// @nodoc
abstract mixin class _$SiteConfigCopyWith<$Res> implements $SiteConfigCopyWith<$Res> {
  factory _$SiteConfigCopyWith(_SiteConfig value, $Res Function(_SiteConfig) _then) = __$SiteConfigCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'site_name') String siteName,@JsonKey(name: 'site_subtitle') String siteSubtitle,@JsonKey(name: 'public_base_url') String publicBaseUrl,@JsonKey(name: 'announcement_banner') String announcementBanner,@JsonKey(name: 'footer_text') String footerText,@JsonKey(name: 'icp_number') String icpNumber,@JsonKey(name: 'icp_url') String icpUrl,@JsonKey(name: 'default_timezone') String defaultTimezone,@JsonKey(name: 'default_locale') String defaultLocale
});




}
/// @nodoc
class __$SiteConfigCopyWithImpl<$Res>
    implements _$SiteConfigCopyWith<$Res> {
  __$SiteConfigCopyWithImpl(this._self, this._then);

  final _SiteConfig _self;
  final $Res Function(_SiteConfig) _then;

/// Create a copy of SiteConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteName = null,Object? siteSubtitle = null,Object? publicBaseUrl = null,Object? announcementBanner = null,Object? footerText = null,Object? icpNumber = null,Object? icpUrl = null,Object? defaultTimezone = null,Object? defaultLocale = null,}) {
  return _then(_SiteConfig(
siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,siteSubtitle: null == siteSubtitle ? _self.siteSubtitle : siteSubtitle // ignore: cast_nullable_to_non_nullable
as String,publicBaseUrl: null == publicBaseUrl ? _self.publicBaseUrl : publicBaseUrl // ignore: cast_nullable_to_non_nullable
as String,announcementBanner: null == announcementBanner ? _self.announcementBanner : announcementBanner // ignore: cast_nullable_to_non_nullable
as String,footerText: null == footerText ? _self.footerText : footerText // ignore: cast_nullable_to_non_nullable
as String,icpNumber: null == icpNumber ? _self.icpNumber : icpNumber // ignore: cast_nullable_to_non_nullable
as String,icpUrl: null == icpUrl ? _self.icpUrl : icpUrl // ignore: cast_nullable_to_non_nullable
as String,defaultTimezone: null == defaultTimezone ? _self.defaultTimezone : defaultTimezone // ignore: cast_nullable_to_non_nullable
as String,defaultLocale: null == defaultLocale ? _self.defaultLocale : defaultLocale // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$I18nCapabilities {

@JsonKey(name: 'default_locale') String get defaultLocale;@JsonKey(name: 'supported_locales') List<String> get supportedLocales;
/// Create a copy of I18nCapabilities
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$I18nCapabilitiesCopyWith<I18nCapabilities> get copyWith => _$I18nCapabilitiesCopyWithImpl<I18nCapabilities>(this as I18nCapabilities, _$identity);

  /// Serializes this I18nCapabilities to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as I18nCapabilities;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is I18nCapabilities&&(identical(other.defaultLocale, _this.defaultLocale) || other.defaultLocale == _this.defaultLocale)&&const DeepCollectionEquality().equals(other.supportedLocales, _this.supportedLocales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as I18nCapabilities;
  return Object.hash(runtimeType,_this.defaultLocale,const DeepCollectionEquality().hash(_this.supportedLocales));
}

@override
String toString() {
  final _this = this as I18nCapabilities;
  return 'I18nCapabilities(defaultLocale: ${_this.defaultLocale}, supportedLocales: ${_this.supportedLocales})';
}


}

/// @nodoc
abstract mixin class $I18nCapabilitiesCopyWith<$Res>  {
  factory $I18nCapabilitiesCopyWith(I18nCapabilities value, $Res Function(I18nCapabilities) _then) = _$I18nCapabilitiesCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'default_locale') String defaultLocale,@JsonKey(name: 'supported_locales') List<String> supportedLocales
});




}
/// @nodoc
class _$I18nCapabilitiesCopyWithImpl<$Res>
    implements $I18nCapabilitiesCopyWith<$Res> {
  _$I18nCapabilitiesCopyWithImpl(this._self, this._then);

  final I18nCapabilities _self;
  final $Res Function(I18nCapabilities) _then;

/// Create a copy of I18nCapabilities
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultLocale = null,Object? supportedLocales = null,}) {
  return _then(I18nCapabilities(
defaultLocale: null == defaultLocale ? _self.defaultLocale : defaultLocale // ignore: cast_nullable_to_non_nullable
as String,supportedLocales: null == supportedLocales ? _self.supportedLocales : supportedLocales // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [I18nCapabilities].
extension I18nCapabilitiesPatterns on I18nCapabilities {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _I18nCapabilities value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _I18nCapabilities() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _I18nCapabilities value)  $default,){
final _that = this;
switch (_that) {
case _I18nCapabilities():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _I18nCapabilities value)?  $default,){
final _that = this;
switch (_that) {
case _I18nCapabilities() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'default_locale')  String defaultLocale, @JsonKey(name: 'supported_locales')  List<String> supportedLocales)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _I18nCapabilities() when $default != null:
return $default(_that.defaultLocale,_that.supportedLocales);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'default_locale')  String defaultLocale, @JsonKey(name: 'supported_locales')  List<String> supportedLocales)  $default,) {final _that = this;
switch (_that) {
case _I18nCapabilities():
return $default(_that.defaultLocale,_that.supportedLocales);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'default_locale')  String defaultLocale, @JsonKey(name: 'supported_locales')  List<String> supportedLocales)?  $default,) {final _that = this;
switch (_that) {
case _I18nCapabilities() when $default != null:
return $default(_that.defaultLocale,_that.supportedLocales);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _I18nCapabilities implements I18nCapabilities {
  const _I18nCapabilities({@JsonKey(name: 'default_locale') this.defaultLocale = 'en', @JsonKey(name: 'supported_locales')  List<String> supportedLocales = const <String>['en', 'zh-CN']}): _supportedLocales = supportedLocales;
  factory _I18nCapabilities.fromJson(Map<String, dynamic> json) => _$I18nCapabilitiesFromJson(json);

@override@JsonKey(name: 'default_locale') final  String defaultLocale;
 final  List<String> _supportedLocales;
@override@JsonKey(name: 'supported_locales') List<String> get supportedLocales {
  if (_supportedLocales is EqualUnmodifiableListView) return _supportedLocales;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportedLocales);
}


/// Create a copy of I18nCapabilities
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$I18nCapabilitiesCopyWith<_I18nCapabilities> get copyWith => __$I18nCapabilitiesCopyWithImpl<_I18nCapabilities>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$I18nCapabilitiesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _I18nCapabilities&&(identical(other.defaultLocale, defaultLocale) || other.defaultLocale == defaultLocale)&&const DeepCollectionEquality().equals(other.supportedLocales, _supportedLocales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,defaultLocale,const DeepCollectionEquality().hash(_supportedLocales));
}

@override
String toString() {
    return 'I18nCapabilities(defaultLocale: $defaultLocale, supportedLocales: $supportedLocales)';
}


}

/// @nodoc
abstract mixin class _$I18nCapabilitiesCopyWith<$Res> implements $I18nCapabilitiesCopyWith<$Res> {
  factory _$I18nCapabilitiesCopyWith(_I18nCapabilities value, $Res Function(_I18nCapabilities) _then) = __$I18nCapabilitiesCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'default_locale') String defaultLocale,@JsonKey(name: 'supported_locales') List<String> supportedLocales
});




}
/// @nodoc
class __$I18nCapabilitiesCopyWithImpl<$Res>
    implements _$I18nCapabilitiesCopyWith<$Res> {
  __$I18nCapabilitiesCopyWithImpl(this._self, this._then);

  final _I18nCapabilities _self;
  final $Res Function(_I18nCapabilities) _then;

/// Create a copy of I18nCapabilities
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultLocale = null,Object? supportedLocales = null,}) {
  return _then(_I18nCapabilities(
defaultLocale: null == defaultLocale ? _self.defaultLocale : defaultLocale // ignore: cast_nullable_to_non_nullable
as String,supportedLocales: null == supportedLocales ? _self._supportedLocales : supportedLocales // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$InstanceLimits {

@JsonKey(name: 'max_ingest_chars') int get maxIngestChars;@JsonKey(name: 'max_plan_chars') int get maxPlanChars;@JsonKey(name: 'ingest_chunk_size') int get ingestChunkSize;@JsonKey(name: 'max_ingest_chunks') int get maxIngestChunks;@JsonKey(name: 'max_parser_upload_bytes') int get maxParserUploadBytes;@JsonKey(name: 'max_json_body_bytes') int get maxJsonBodyBytes;@JsonKey(name: 'batch_threshold_chars') int get batchThresholdChars;@JsonKey(name: 'max_task_title_chars') int get maxTaskTitleChars;@JsonKey(name: 'max_task_title_visual_units') int get maxTaskTitleVisualUnits;@JsonKey(name: 'max_checklist_items') int get maxChecklistItems;@JsonKey(name: 'max_checklist_item_chars') int get maxChecklistItemChars;@JsonKey(name: 'max_checklist_item_visual_units') int get maxChecklistItemVisualUnits;@JsonKey(name: 'max_missing_slots') int get maxMissingSlots;@JsonKey(name: 'max_extensions_bytes') int get maxExtensionsBytes;
/// Create a copy of InstanceLimits
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstanceLimitsCopyWith<InstanceLimits> get copyWith => _$InstanceLimitsCopyWithImpl<InstanceLimits>(this as InstanceLimits, _$identity);

  /// Serializes this InstanceLimits to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstanceLimits;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstanceLimits&&(identical(other.maxIngestChars, _this.maxIngestChars) || other.maxIngestChars == _this.maxIngestChars)&&(identical(other.maxPlanChars, _this.maxPlanChars) || other.maxPlanChars == _this.maxPlanChars)&&(identical(other.ingestChunkSize, _this.ingestChunkSize) || other.ingestChunkSize == _this.ingestChunkSize)&&(identical(other.maxIngestChunks, _this.maxIngestChunks) || other.maxIngestChunks == _this.maxIngestChunks)&&(identical(other.maxParserUploadBytes, _this.maxParserUploadBytes) || other.maxParserUploadBytes == _this.maxParserUploadBytes)&&(identical(other.maxJsonBodyBytes, _this.maxJsonBodyBytes) || other.maxJsonBodyBytes == _this.maxJsonBodyBytes)&&(identical(other.batchThresholdChars, _this.batchThresholdChars) || other.batchThresholdChars == _this.batchThresholdChars)&&(identical(other.maxTaskTitleChars, _this.maxTaskTitleChars) || other.maxTaskTitleChars == _this.maxTaskTitleChars)&&(identical(other.maxTaskTitleVisualUnits, _this.maxTaskTitleVisualUnits) || other.maxTaskTitleVisualUnits == _this.maxTaskTitleVisualUnits)&&(identical(other.maxChecklistItems, _this.maxChecklistItems) || other.maxChecklistItems == _this.maxChecklistItems)&&(identical(other.maxChecklistItemChars, _this.maxChecklistItemChars) || other.maxChecklistItemChars == _this.maxChecklistItemChars)&&(identical(other.maxChecklistItemVisualUnits, _this.maxChecklistItemVisualUnits) || other.maxChecklistItemVisualUnits == _this.maxChecklistItemVisualUnits)&&(identical(other.maxMissingSlots, _this.maxMissingSlots) || other.maxMissingSlots == _this.maxMissingSlots)&&(identical(other.maxExtensionsBytes, _this.maxExtensionsBytes) || other.maxExtensionsBytes == _this.maxExtensionsBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstanceLimits;
  return Object.hash(runtimeType,_this.maxIngestChars,_this.maxPlanChars,_this.ingestChunkSize,_this.maxIngestChunks,_this.maxParserUploadBytes,_this.maxJsonBodyBytes,_this.batchThresholdChars,_this.maxTaskTitleChars,_this.maxTaskTitleVisualUnits,_this.maxChecklistItems,_this.maxChecklistItemChars,_this.maxChecklistItemVisualUnits,_this.maxMissingSlots,_this.maxExtensionsBytes);
}

@override
String toString() {
  final _this = this as InstanceLimits;
  return 'InstanceLimits(maxIngestChars: ${_this.maxIngestChars}, maxPlanChars: ${_this.maxPlanChars}, ingestChunkSize: ${_this.ingestChunkSize}, maxIngestChunks: ${_this.maxIngestChunks}, maxParserUploadBytes: ${_this.maxParserUploadBytes}, maxJsonBodyBytes: ${_this.maxJsonBodyBytes}, batchThresholdChars: ${_this.batchThresholdChars}, maxTaskTitleChars: ${_this.maxTaskTitleChars}, maxTaskTitleVisualUnits: ${_this.maxTaskTitleVisualUnits}, maxChecklistItems: ${_this.maxChecklistItems}, maxChecklistItemChars: ${_this.maxChecklistItemChars}, maxChecklistItemVisualUnits: ${_this.maxChecklistItemVisualUnits}, maxMissingSlots: ${_this.maxMissingSlots}, maxExtensionsBytes: ${_this.maxExtensionsBytes})';
}


}

/// @nodoc
abstract mixin class $InstanceLimitsCopyWith<$Res>  {
  factory $InstanceLimitsCopyWith(InstanceLimits value, $Res Function(InstanceLimits) _then) = _$InstanceLimitsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'max_ingest_chars') int maxIngestChars,@JsonKey(name: 'max_plan_chars') int maxPlanChars,@JsonKey(name: 'ingest_chunk_size') int ingestChunkSize,@JsonKey(name: 'max_ingest_chunks') int maxIngestChunks,@JsonKey(name: 'max_parser_upload_bytes') int maxParserUploadBytes,@JsonKey(name: 'max_json_body_bytes') int maxJsonBodyBytes,@JsonKey(name: 'batch_threshold_chars') int batchThresholdChars,@JsonKey(name: 'max_task_title_chars') int maxTaskTitleChars,@JsonKey(name: 'max_task_title_visual_units') int maxTaskTitleVisualUnits,@JsonKey(name: 'max_checklist_items') int maxChecklistItems,@JsonKey(name: 'max_checklist_item_chars') int maxChecklistItemChars,@JsonKey(name: 'max_checklist_item_visual_units') int maxChecklistItemVisualUnits,@JsonKey(name: 'max_missing_slots') int maxMissingSlots,@JsonKey(name: 'max_extensions_bytes') int maxExtensionsBytes
});




}
/// @nodoc
class _$InstanceLimitsCopyWithImpl<$Res>
    implements $InstanceLimitsCopyWith<$Res> {
  _$InstanceLimitsCopyWithImpl(this._self, this._then);

  final InstanceLimits _self;
  final $Res Function(InstanceLimits) _then;

/// Create a copy of InstanceLimits
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxIngestChars = null,Object? maxPlanChars = null,Object? ingestChunkSize = null,Object? maxIngestChunks = null,Object? maxParserUploadBytes = null,Object? maxJsonBodyBytes = null,Object? batchThresholdChars = null,Object? maxTaskTitleChars = null,Object? maxTaskTitleVisualUnits = null,Object? maxChecklistItems = null,Object? maxChecklistItemChars = null,Object? maxChecklistItemVisualUnits = null,Object? maxMissingSlots = null,Object? maxExtensionsBytes = null,}) {
  return _then(InstanceLimits(
maxIngestChars: null == maxIngestChars ? _self.maxIngestChars : maxIngestChars // ignore: cast_nullable_to_non_nullable
as int,maxPlanChars: null == maxPlanChars ? _self.maxPlanChars : maxPlanChars // ignore: cast_nullable_to_non_nullable
as int,ingestChunkSize: null == ingestChunkSize ? _self.ingestChunkSize : ingestChunkSize // ignore: cast_nullable_to_non_nullable
as int,maxIngestChunks: null == maxIngestChunks ? _self.maxIngestChunks : maxIngestChunks // ignore: cast_nullable_to_non_nullable
as int,maxParserUploadBytes: null == maxParserUploadBytes ? _self.maxParserUploadBytes : maxParserUploadBytes // ignore: cast_nullable_to_non_nullable
as int,maxJsonBodyBytes: null == maxJsonBodyBytes ? _self.maxJsonBodyBytes : maxJsonBodyBytes // ignore: cast_nullable_to_non_nullable
as int,batchThresholdChars: null == batchThresholdChars ? _self.batchThresholdChars : batchThresholdChars // ignore: cast_nullable_to_non_nullable
as int,maxTaskTitleChars: null == maxTaskTitleChars ? _self.maxTaskTitleChars : maxTaskTitleChars // ignore: cast_nullable_to_non_nullable
as int,maxTaskTitleVisualUnits: null == maxTaskTitleVisualUnits ? _self.maxTaskTitleVisualUnits : maxTaskTitleVisualUnits // ignore: cast_nullable_to_non_nullable
as int,maxChecklistItems: null == maxChecklistItems ? _self.maxChecklistItems : maxChecklistItems // ignore: cast_nullable_to_non_nullable
as int,maxChecklistItemChars: null == maxChecklistItemChars ? _self.maxChecklistItemChars : maxChecklistItemChars // ignore: cast_nullable_to_non_nullable
as int,maxChecklistItemVisualUnits: null == maxChecklistItemVisualUnits ? _self.maxChecklistItemVisualUnits : maxChecklistItemVisualUnits // ignore: cast_nullable_to_non_nullable
as int,maxMissingSlots: null == maxMissingSlots ? _self.maxMissingSlots : maxMissingSlots // ignore: cast_nullable_to_non_nullable
as int,maxExtensionsBytes: null == maxExtensionsBytes ? _self.maxExtensionsBytes : maxExtensionsBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [InstanceLimits].
extension InstanceLimitsPatterns on InstanceLimits {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstanceLimits value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstanceLimits() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstanceLimits value)  $default,){
final _that = this;
switch (_that) {
case _InstanceLimits():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstanceLimits value)?  $default,){
final _that = this;
switch (_that) {
case _InstanceLimits() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'max_ingest_chars')  int maxIngestChars, @JsonKey(name: 'max_plan_chars')  int maxPlanChars, @JsonKey(name: 'ingest_chunk_size')  int ingestChunkSize, @JsonKey(name: 'max_ingest_chunks')  int maxIngestChunks, @JsonKey(name: 'max_parser_upload_bytes')  int maxParserUploadBytes, @JsonKey(name: 'max_json_body_bytes')  int maxJsonBodyBytes, @JsonKey(name: 'batch_threshold_chars')  int batchThresholdChars, @JsonKey(name: 'max_task_title_chars')  int maxTaskTitleChars, @JsonKey(name: 'max_task_title_visual_units')  int maxTaskTitleVisualUnits, @JsonKey(name: 'max_checklist_items')  int maxChecklistItems, @JsonKey(name: 'max_checklist_item_chars')  int maxChecklistItemChars, @JsonKey(name: 'max_checklist_item_visual_units')  int maxChecklistItemVisualUnits, @JsonKey(name: 'max_missing_slots')  int maxMissingSlots, @JsonKey(name: 'max_extensions_bytes')  int maxExtensionsBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstanceLimits() when $default != null:
return $default(_that.maxIngestChars,_that.maxPlanChars,_that.ingestChunkSize,_that.maxIngestChunks,_that.maxParserUploadBytes,_that.maxJsonBodyBytes,_that.batchThresholdChars,_that.maxTaskTitleChars,_that.maxTaskTitleVisualUnits,_that.maxChecklistItems,_that.maxChecklistItemChars,_that.maxChecklistItemVisualUnits,_that.maxMissingSlots,_that.maxExtensionsBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'max_ingest_chars')  int maxIngestChars, @JsonKey(name: 'max_plan_chars')  int maxPlanChars, @JsonKey(name: 'ingest_chunk_size')  int ingestChunkSize, @JsonKey(name: 'max_ingest_chunks')  int maxIngestChunks, @JsonKey(name: 'max_parser_upload_bytes')  int maxParserUploadBytes, @JsonKey(name: 'max_json_body_bytes')  int maxJsonBodyBytes, @JsonKey(name: 'batch_threshold_chars')  int batchThresholdChars, @JsonKey(name: 'max_task_title_chars')  int maxTaskTitleChars, @JsonKey(name: 'max_task_title_visual_units')  int maxTaskTitleVisualUnits, @JsonKey(name: 'max_checklist_items')  int maxChecklistItems, @JsonKey(name: 'max_checklist_item_chars')  int maxChecklistItemChars, @JsonKey(name: 'max_checklist_item_visual_units')  int maxChecklistItemVisualUnits, @JsonKey(name: 'max_missing_slots')  int maxMissingSlots, @JsonKey(name: 'max_extensions_bytes')  int maxExtensionsBytes)  $default,) {final _that = this;
switch (_that) {
case _InstanceLimits():
return $default(_that.maxIngestChars,_that.maxPlanChars,_that.ingestChunkSize,_that.maxIngestChunks,_that.maxParserUploadBytes,_that.maxJsonBodyBytes,_that.batchThresholdChars,_that.maxTaskTitleChars,_that.maxTaskTitleVisualUnits,_that.maxChecklistItems,_that.maxChecklistItemChars,_that.maxChecklistItemVisualUnits,_that.maxMissingSlots,_that.maxExtensionsBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'max_ingest_chars')  int maxIngestChars, @JsonKey(name: 'max_plan_chars')  int maxPlanChars, @JsonKey(name: 'ingest_chunk_size')  int ingestChunkSize, @JsonKey(name: 'max_ingest_chunks')  int maxIngestChunks, @JsonKey(name: 'max_parser_upload_bytes')  int maxParserUploadBytes, @JsonKey(name: 'max_json_body_bytes')  int maxJsonBodyBytes, @JsonKey(name: 'batch_threshold_chars')  int batchThresholdChars, @JsonKey(name: 'max_task_title_chars')  int maxTaskTitleChars, @JsonKey(name: 'max_task_title_visual_units')  int maxTaskTitleVisualUnits, @JsonKey(name: 'max_checklist_items')  int maxChecklistItems, @JsonKey(name: 'max_checklist_item_chars')  int maxChecklistItemChars, @JsonKey(name: 'max_checklist_item_visual_units')  int maxChecklistItemVisualUnits, @JsonKey(name: 'max_missing_slots')  int maxMissingSlots, @JsonKey(name: 'max_extensions_bytes')  int maxExtensionsBytes)?  $default,) {final _that = this;
switch (_that) {
case _InstanceLimits() when $default != null:
return $default(_that.maxIngestChars,_that.maxPlanChars,_that.ingestChunkSize,_that.maxIngestChunks,_that.maxParserUploadBytes,_that.maxJsonBodyBytes,_that.batchThresholdChars,_that.maxTaskTitleChars,_that.maxTaskTitleVisualUnits,_that.maxChecklistItems,_that.maxChecklistItemChars,_that.maxChecklistItemVisualUnits,_that.maxMissingSlots,_that.maxExtensionsBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstanceLimits implements InstanceLimits {
  const _InstanceLimits({@JsonKey(name: 'max_ingest_chars') this.maxIngestChars = 30000, @JsonKey(name: 'max_plan_chars') this.maxPlanChars = 4000, @JsonKey(name: 'ingest_chunk_size') this.ingestChunkSize = 1600, @JsonKey(name: 'max_ingest_chunks') this.maxIngestChunks = 10, @JsonKey(name: 'max_parser_upload_bytes') this.maxParserUploadBytes = 2097152, @JsonKey(name: 'max_json_body_bytes') this.maxJsonBodyBytes = 1048576, @JsonKey(name: 'batch_threshold_chars') this.batchThresholdChars = 2000, @JsonKey(name: 'max_task_title_chars') this.maxTaskTitleChars = 15, @JsonKey(name: 'max_task_title_visual_units') this.maxTaskTitleVisualUnits = 30, @JsonKey(name: 'max_checklist_items') this.maxChecklistItems = 3, @JsonKey(name: 'max_checklist_item_chars') this.maxChecklistItemChars = 25, @JsonKey(name: 'max_checklist_item_visual_units') this.maxChecklistItemVisualUnits = 50, @JsonKey(name: 'max_missing_slots') this.maxMissingSlots = 2, @JsonKey(name: 'max_extensions_bytes') this.maxExtensionsBytes = 16384});
  factory _InstanceLimits.fromJson(Map<String, dynamic> json) => _$InstanceLimitsFromJson(json);

@override@JsonKey(name: 'max_ingest_chars') final  int maxIngestChars;
@override@JsonKey(name: 'max_plan_chars') final  int maxPlanChars;
@override@JsonKey(name: 'ingest_chunk_size') final  int ingestChunkSize;
@override@JsonKey(name: 'max_ingest_chunks') final  int maxIngestChunks;
@override@JsonKey(name: 'max_parser_upload_bytes') final  int maxParserUploadBytes;
@override@JsonKey(name: 'max_json_body_bytes') final  int maxJsonBodyBytes;
@override@JsonKey(name: 'batch_threshold_chars') final  int batchThresholdChars;
@override@JsonKey(name: 'max_task_title_chars') final  int maxTaskTitleChars;
@override@JsonKey(name: 'max_task_title_visual_units') final  int maxTaskTitleVisualUnits;
@override@JsonKey(name: 'max_checklist_items') final  int maxChecklistItems;
@override@JsonKey(name: 'max_checklist_item_chars') final  int maxChecklistItemChars;
@override@JsonKey(name: 'max_checklist_item_visual_units') final  int maxChecklistItemVisualUnits;
@override@JsonKey(name: 'max_missing_slots') final  int maxMissingSlots;
@override@JsonKey(name: 'max_extensions_bytes') final  int maxExtensionsBytes;

/// Create a copy of InstanceLimits
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstanceLimitsCopyWith<_InstanceLimits> get copyWith => __$InstanceLimitsCopyWithImpl<_InstanceLimits>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstanceLimitsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstanceLimits&&(identical(other.maxIngestChars, maxIngestChars) || other.maxIngestChars == maxIngestChars)&&(identical(other.maxPlanChars, maxPlanChars) || other.maxPlanChars == maxPlanChars)&&(identical(other.ingestChunkSize, ingestChunkSize) || other.ingestChunkSize == ingestChunkSize)&&(identical(other.maxIngestChunks, maxIngestChunks) || other.maxIngestChunks == maxIngestChunks)&&(identical(other.maxParserUploadBytes, maxParserUploadBytes) || other.maxParserUploadBytes == maxParserUploadBytes)&&(identical(other.maxJsonBodyBytes, maxJsonBodyBytes) || other.maxJsonBodyBytes == maxJsonBodyBytes)&&(identical(other.batchThresholdChars, batchThresholdChars) || other.batchThresholdChars == batchThresholdChars)&&(identical(other.maxTaskTitleChars, maxTaskTitleChars) || other.maxTaskTitleChars == maxTaskTitleChars)&&(identical(other.maxTaskTitleVisualUnits, maxTaskTitleVisualUnits) || other.maxTaskTitleVisualUnits == maxTaskTitleVisualUnits)&&(identical(other.maxChecklistItems, maxChecklistItems) || other.maxChecklistItems == maxChecklistItems)&&(identical(other.maxChecklistItemChars, maxChecklistItemChars) || other.maxChecklistItemChars == maxChecklistItemChars)&&(identical(other.maxChecklistItemVisualUnits, maxChecklistItemVisualUnits) || other.maxChecklistItemVisualUnits == maxChecklistItemVisualUnits)&&(identical(other.maxMissingSlots, maxMissingSlots) || other.maxMissingSlots == maxMissingSlots)&&(identical(other.maxExtensionsBytes, maxExtensionsBytes) || other.maxExtensionsBytes == maxExtensionsBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,maxIngestChars,maxPlanChars,ingestChunkSize,maxIngestChunks,maxParserUploadBytes,maxJsonBodyBytes,batchThresholdChars,maxTaskTitleChars,maxTaskTitleVisualUnits,maxChecklistItems,maxChecklistItemChars,maxChecklistItemVisualUnits,maxMissingSlots,maxExtensionsBytes);
}

@override
String toString() {
    return 'InstanceLimits(maxIngestChars: $maxIngestChars, maxPlanChars: $maxPlanChars, ingestChunkSize: $ingestChunkSize, maxIngestChunks: $maxIngestChunks, maxParserUploadBytes: $maxParserUploadBytes, maxJsonBodyBytes: $maxJsonBodyBytes, batchThresholdChars: $batchThresholdChars, maxTaskTitleChars: $maxTaskTitleChars, maxTaskTitleVisualUnits: $maxTaskTitleVisualUnits, maxChecklistItems: $maxChecklistItems, maxChecklistItemChars: $maxChecklistItemChars, maxChecklistItemVisualUnits: $maxChecklistItemVisualUnits, maxMissingSlots: $maxMissingSlots, maxExtensionsBytes: $maxExtensionsBytes)';
}


}

/// @nodoc
abstract mixin class _$InstanceLimitsCopyWith<$Res> implements $InstanceLimitsCopyWith<$Res> {
  factory _$InstanceLimitsCopyWith(_InstanceLimits value, $Res Function(_InstanceLimits) _then) = __$InstanceLimitsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'max_ingest_chars') int maxIngestChars,@JsonKey(name: 'max_plan_chars') int maxPlanChars,@JsonKey(name: 'ingest_chunk_size') int ingestChunkSize,@JsonKey(name: 'max_ingest_chunks') int maxIngestChunks,@JsonKey(name: 'max_parser_upload_bytes') int maxParserUploadBytes,@JsonKey(name: 'max_json_body_bytes') int maxJsonBodyBytes,@JsonKey(name: 'batch_threshold_chars') int batchThresholdChars,@JsonKey(name: 'max_task_title_chars') int maxTaskTitleChars,@JsonKey(name: 'max_task_title_visual_units') int maxTaskTitleVisualUnits,@JsonKey(name: 'max_checklist_items') int maxChecklistItems,@JsonKey(name: 'max_checklist_item_chars') int maxChecklistItemChars,@JsonKey(name: 'max_checklist_item_visual_units') int maxChecklistItemVisualUnits,@JsonKey(name: 'max_missing_slots') int maxMissingSlots,@JsonKey(name: 'max_extensions_bytes') int maxExtensionsBytes
});




}
/// @nodoc
class __$InstanceLimitsCopyWithImpl<$Res>
    implements _$InstanceLimitsCopyWith<$Res> {
  __$InstanceLimitsCopyWithImpl(this._self, this._then);

  final _InstanceLimits _self;
  final $Res Function(_InstanceLimits) _then;

/// Create a copy of InstanceLimits
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxIngestChars = null,Object? maxPlanChars = null,Object? ingestChunkSize = null,Object? maxIngestChunks = null,Object? maxParserUploadBytes = null,Object? maxJsonBodyBytes = null,Object? batchThresholdChars = null,Object? maxTaskTitleChars = null,Object? maxTaskTitleVisualUnits = null,Object? maxChecklistItems = null,Object? maxChecklistItemChars = null,Object? maxChecklistItemVisualUnits = null,Object? maxMissingSlots = null,Object? maxExtensionsBytes = null,}) {
  return _then(_InstanceLimits(
maxIngestChars: null == maxIngestChars ? _self.maxIngestChars : maxIngestChars // ignore: cast_nullable_to_non_nullable
as int,maxPlanChars: null == maxPlanChars ? _self.maxPlanChars : maxPlanChars // ignore: cast_nullable_to_non_nullable
as int,ingestChunkSize: null == ingestChunkSize ? _self.ingestChunkSize : ingestChunkSize // ignore: cast_nullable_to_non_nullable
as int,maxIngestChunks: null == maxIngestChunks ? _self.maxIngestChunks : maxIngestChunks // ignore: cast_nullable_to_non_nullable
as int,maxParserUploadBytes: null == maxParserUploadBytes ? _self.maxParserUploadBytes : maxParserUploadBytes // ignore: cast_nullable_to_non_nullable
as int,maxJsonBodyBytes: null == maxJsonBodyBytes ? _self.maxJsonBodyBytes : maxJsonBodyBytes // ignore: cast_nullable_to_non_nullable
as int,batchThresholdChars: null == batchThresholdChars ? _self.batchThresholdChars : batchThresholdChars // ignore: cast_nullable_to_non_nullable
as int,maxTaskTitleChars: null == maxTaskTitleChars ? _self.maxTaskTitleChars : maxTaskTitleChars // ignore: cast_nullable_to_non_nullable
as int,maxTaskTitleVisualUnits: null == maxTaskTitleVisualUnits ? _self.maxTaskTitleVisualUnits : maxTaskTitleVisualUnits // ignore: cast_nullable_to_non_nullable
as int,maxChecklistItems: null == maxChecklistItems ? _self.maxChecklistItems : maxChecklistItems // ignore: cast_nullable_to_non_nullable
as int,maxChecklistItemChars: null == maxChecklistItemChars ? _self.maxChecklistItemChars : maxChecklistItemChars // ignore: cast_nullable_to_non_nullable
as int,maxChecklistItemVisualUnits: null == maxChecklistItemVisualUnits ? _self.maxChecklistItemVisualUnits : maxChecklistItemVisualUnits // ignore: cast_nullable_to_non_nullable
as int,maxMissingSlots: null == maxMissingSlots ? _self.maxMissingSlots : maxMissingSlots // ignore: cast_nullable_to_non_nullable
as int,maxExtensionsBytes: null == maxExtensionsBytes ? _self.maxExtensionsBytes : maxExtensionsBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Capabilities {

@JsonKey(name: 'api_version') String get apiVersion;@JsonKey(name: 'server_version') String get serverVersion; bool get initialized;@JsonKey(name: 'registration_open') bool get registrationOpen;@JsonKey(name: 'registration_mode') String get registrationMode;@JsonKey(name: 'email_verification_required') bool get emailVerificationRequired;@JsonKey(name: 'smtp_configured') bool get smtpConfigured;@JsonKey(name: 'admin_enabled') bool get adminEnabled;@JsonKey(name: 'allow_user_byok') bool get allowUserByok;@JsonKey(name: 'quota_enforcement_enabled') bool get quotaEnforcementEnabled;@JsonKey(name: 'coordination_mode') String get coordinationMode; SiteConfig? get site; I18nCapabilities? get i18n;@JsonKey(name: 'storage_backend') String get storageBackend;@JsonKey(name: 'blob_backend') String get blobBackend;@JsonKey(name: 'max_attachment_bytes') int get maxAttachmentBytes;@JsonKey(name: 'max_attachments_per_task') int get maxAttachmentsPerTask;@JsonKey(name: 'llm_configured') bool get llmConfigured;@JsonKey(name: 'llm_source') String get llmSource;@JsonKey(name: 'ai_quota') AIQuotaInfo? get aiQuota;@JsonKey(name: 'llm_roles') Map<String, bool> get llmRoles; Map<String, bool> get features;@JsonKey(fromJson: _pluginsFromJson) Map<String, List<String>> get plugins; CommercialInfo? get commercial; InstanceLimits? get limits;
/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CapabilitiesCopyWith<Capabilities> get copyWith => _$CapabilitiesCopyWithImpl<Capabilities>(this as Capabilities, _$identity);

  /// Serializes this Capabilities to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Capabilities;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Capabilities&&(identical(other.apiVersion, _this.apiVersion) || other.apiVersion == _this.apiVersion)&&(identical(other.serverVersion, _this.serverVersion) || other.serverVersion == _this.serverVersion)&&(identical(other.initialized, _this.initialized) || other.initialized == _this.initialized)&&(identical(other.registrationOpen, _this.registrationOpen) || other.registrationOpen == _this.registrationOpen)&&(identical(other.registrationMode, _this.registrationMode) || other.registrationMode == _this.registrationMode)&&(identical(other.emailVerificationRequired, _this.emailVerificationRequired) || other.emailVerificationRequired == _this.emailVerificationRequired)&&(identical(other.smtpConfigured, _this.smtpConfigured) || other.smtpConfigured == _this.smtpConfigured)&&(identical(other.adminEnabled, _this.adminEnabled) || other.adminEnabled == _this.adminEnabled)&&(identical(other.allowUserByok, _this.allowUserByok) || other.allowUserByok == _this.allowUserByok)&&(identical(other.quotaEnforcementEnabled, _this.quotaEnforcementEnabled) || other.quotaEnforcementEnabled == _this.quotaEnforcementEnabled)&&(identical(other.coordinationMode, _this.coordinationMode) || other.coordinationMode == _this.coordinationMode)&&(identical(other.site, _this.site) || other.site == _this.site)&&(identical(other.i18n, _this.i18n) || other.i18n == _this.i18n)&&(identical(other.storageBackend, _this.storageBackend) || other.storageBackend == _this.storageBackend)&&(identical(other.blobBackend, _this.blobBackend) || other.blobBackend == _this.blobBackend)&&(identical(other.maxAttachmentBytes, _this.maxAttachmentBytes) || other.maxAttachmentBytes == _this.maxAttachmentBytes)&&(identical(other.maxAttachmentsPerTask, _this.maxAttachmentsPerTask) || other.maxAttachmentsPerTask == _this.maxAttachmentsPerTask)&&(identical(other.llmConfigured, _this.llmConfigured) || other.llmConfigured == _this.llmConfigured)&&(identical(other.llmSource, _this.llmSource) || other.llmSource == _this.llmSource)&&(identical(other.aiQuota, _this.aiQuota) || other.aiQuota == _this.aiQuota)&&const DeepCollectionEquality().equals(other.llmRoles, _this.llmRoles)&&const DeepCollectionEquality().equals(other.features, _this.features)&&const DeepCollectionEquality().equals(other.plugins, _this.plugins)&&(identical(other.commercial, _this.commercial) || other.commercial == _this.commercial)&&(identical(other.limits, _this.limits) || other.limits == _this.limits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Capabilities;
  return Object.hashAll([runtimeType,_this.apiVersion,_this.serverVersion,_this.initialized,_this.registrationOpen,_this.registrationMode,_this.emailVerificationRequired,_this.smtpConfigured,_this.adminEnabled,_this.allowUserByok,_this.quotaEnforcementEnabled,_this.coordinationMode,_this.site,_this.i18n,_this.storageBackend,_this.blobBackend,_this.maxAttachmentBytes,_this.maxAttachmentsPerTask,_this.llmConfigured,_this.llmSource,_this.aiQuota,const DeepCollectionEquality().hash(_this.llmRoles),const DeepCollectionEquality().hash(_this.features),const DeepCollectionEquality().hash(_this.plugins),_this.commercial,_this.limits]);
}

@override
String toString() {
  final _this = this as Capabilities;
  return 'Capabilities(apiVersion: ${_this.apiVersion}, serverVersion: ${_this.serverVersion}, initialized: ${_this.initialized}, registrationOpen: ${_this.registrationOpen}, registrationMode: ${_this.registrationMode}, emailVerificationRequired: ${_this.emailVerificationRequired}, smtpConfigured: ${_this.smtpConfigured}, adminEnabled: ${_this.adminEnabled}, allowUserByok: ${_this.allowUserByok}, quotaEnforcementEnabled: ${_this.quotaEnforcementEnabled}, coordinationMode: ${_this.coordinationMode}, site: ${_this.site}, i18n: ${_this.i18n}, storageBackend: ${_this.storageBackend}, blobBackend: ${_this.blobBackend}, maxAttachmentBytes: ${_this.maxAttachmentBytes}, maxAttachmentsPerTask: ${_this.maxAttachmentsPerTask}, llmConfigured: ${_this.llmConfigured}, llmSource: ${_this.llmSource}, aiQuota: ${_this.aiQuota}, llmRoles: ${_this.llmRoles}, features: ${_this.features}, plugins: ${_this.plugins}, commercial: ${_this.commercial}, limits: ${_this.limits})';
}


}

/// @nodoc
abstract mixin class $CapabilitiesCopyWith<$Res>  {
  factory $CapabilitiesCopyWith(Capabilities value, $Res Function(Capabilities) _then) = _$CapabilitiesCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'api_version') String apiVersion,@JsonKey(name: 'server_version') String serverVersion, bool initialized,@JsonKey(name: 'registration_open') bool registrationOpen,@JsonKey(name: 'registration_mode') String registrationMode,@JsonKey(name: 'email_verification_required') bool emailVerificationRequired,@JsonKey(name: 'smtp_configured') bool smtpConfigured,@JsonKey(name: 'admin_enabled') bool adminEnabled,@JsonKey(name: 'allow_user_byok') bool allowUserByok,@JsonKey(name: 'quota_enforcement_enabled') bool quotaEnforcementEnabled,@JsonKey(name: 'coordination_mode') String coordinationMode, SiteConfig? site, I18nCapabilities? i18n,@JsonKey(name: 'storage_backend') String storageBackend,@JsonKey(name: 'blob_backend') String blobBackend,@JsonKey(name: 'max_attachment_bytes') int maxAttachmentBytes,@JsonKey(name: 'max_attachments_per_task') int maxAttachmentsPerTask,@JsonKey(name: 'llm_configured') bool llmConfigured,@JsonKey(name: 'llm_source') String llmSource,@JsonKey(name: 'ai_quota') AIQuotaInfo? aiQuota,@JsonKey(name: 'llm_roles') Map<String, bool> llmRoles, Map<String, bool> features,@JsonKey(fromJson: _pluginsFromJson) Map<String, List<String>> plugins, CommercialInfo? commercial, InstanceLimits? limits
});


$SiteConfigCopyWith<$Res>? get site;$I18nCapabilitiesCopyWith<$Res>? get i18n;$AIQuotaInfoCopyWith<$Res>? get aiQuota;$CommercialInfoCopyWith<$Res>? get commercial;$InstanceLimitsCopyWith<$Res>? get limits;

}
/// @nodoc
class _$CapabilitiesCopyWithImpl<$Res>
    implements $CapabilitiesCopyWith<$Res> {
  _$CapabilitiesCopyWithImpl(this._self, this._then);

  final Capabilities _self;
  final $Res Function(Capabilities) _then;

/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? apiVersion = null,Object? serverVersion = null,Object? initialized = null,Object? registrationOpen = null,Object? registrationMode = null,Object? emailVerificationRequired = null,Object? smtpConfigured = null,Object? adminEnabled = null,Object? allowUserByok = null,Object? quotaEnforcementEnabled = null,Object? coordinationMode = null,Object? site = freezed,Object? i18n = freezed,Object? storageBackend = null,Object? blobBackend = null,Object? maxAttachmentBytes = null,Object? maxAttachmentsPerTask = null,Object? llmConfigured = null,Object? llmSource = null,Object? aiQuota = freezed,Object? llmRoles = null,Object? features = null,Object? plugins = null,Object? commercial = freezed,Object? limits = freezed,}) {
  return _then(Capabilities(
apiVersion: null == apiVersion ? _self.apiVersion : apiVersion // ignore: cast_nullable_to_non_nullable
as String,serverVersion: null == serverVersion ? _self.serverVersion : serverVersion // ignore: cast_nullable_to_non_nullable
as String,initialized: null == initialized ? _self.initialized : initialized // ignore: cast_nullable_to_non_nullable
as bool,registrationOpen: null == registrationOpen ? _self.registrationOpen : registrationOpen // ignore: cast_nullable_to_non_nullable
as bool,registrationMode: null == registrationMode ? _self.registrationMode : registrationMode // ignore: cast_nullable_to_non_nullable
as String,emailVerificationRequired: null == emailVerificationRequired ? _self.emailVerificationRequired : emailVerificationRequired // ignore: cast_nullable_to_non_nullable
as bool,smtpConfigured: null == smtpConfigured ? _self.smtpConfigured : smtpConfigured // ignore: cast_nullable_to_non_nullable
as bool,adminEnabled: null == adminEnabled ? _self.adminEnabled : adminEnabled // ignore: cast_nullable_to_non_nullable
as bool,allowUserByok: null == allowUserByok ? _self.allowUserByok : allowUserByok // ignore: cast_nullable_to_non_nullable
as bool,quotaEnforcementEnabled: null == quotaEnforcementEnabled ? _self.quotaEnforcementEnabled : quotaEnforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,coordinationMode: null == coordinationMode ? _self.coordinationMode : coordinationMode // ignore: cast_nullable_to_non_nullable
as String,site: freezed == site ? _self.site : site // ignore: cast_nullable_to_non_nullable
as SiteConfig?,i18n: freezed == i18n ? _self.i18n : i18n // ignore: cast_nullable_to_non_nullable
as I18nCapabilities?,storageBackend: null == storageBackend ? _self.storageBackend : storageBackend // ignore: cast_nullable_to_non_nullable
as String,blobBackend: null == blobBackend ? _self.blobBackend : blobBackend // ignore: cast_nullable_to_non_nullable
as String,maxAttachmentBytes: null == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int,maxAttachmentsPerTask: null == maxAttachmentsPerTask ? _self.maxAttachmentsPerTask : maxAttachmentsPerTask // ignore: cast_nullable_to_non_nullable
as int,llmConfigured: null == llmConfigured ? _self.llmConfigured : llmConfigured // ignore: cast_nullable_to_non_nullable
as bool,llmSource: null == llmSource ? _self.llmSource : llmSource // ignore: cast_nullable_to_non_nullable
as String,aiQuota: freezed == aiQuota ? _self.aiQuota : aiQuota // ignore: cast_nullable_to_non_nullable
as AIQuotaInfo?,llmRoles: null == llmRoles ? _self.llmRoles : llmRoles // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,features: null == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,plugins: null == plugins ? _self.plugins : plugins // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as CommercialInfo?,limits: freezed == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as InstanceLimits?,
  ));
}
/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteConfigCopyWith<$Res>? get site {
    if (_self.site == null) {
    return null;
  }

  return $SiteConfigCopyWith<$Res>(_self.site!, (value) {
    return _then(_self.copyWith(site: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$I18nCapabilitiesCopyWith<$Res>? get i18n {
    if (_self.i18n == null) {
    return null;
  }

  return $I18nCapabilitiesCopyWith<$Res>(_self.i18n!, (value) {
    return _then(_self.copyWith(i18n: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AIQuotaInfoCopyWith<$Res>? get aiQuota {
    if (_self.aiQuota == null) {
    return null;
  }

  return $AIQuotaInfoCopyWith<$Res>(_self.aiQuota!, (value) {
    return _then(_self.copyWith(aiQuota: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommercialInfoCopyWith<$Res>? get commercial {
    if (_self.commercial == null) {
    return null;
  }

  return $CommercialInfoCopyWith<$Res>(_self.commercial!, (value) {
    return _then(_self.copyWith(commercial: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstanceLimitsCopyWith<$Res>? get limits {
    if (_self.limits == null) {
    return null;
  }

  return $InstanceLimitsCopyWith<$Res>(_self.limits!, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}


/// Adds pattern-matching-related methods to [Capabilities].
extension CapabilitiesPatterns on Capabilities {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Capabilities value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Capabilities() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Capabilities value)  $default,){
final _that = this;
switch (_that) {
case _Capabilities():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Capabilities value)?  $default,){
final _that = this;
switch (_that) {
case _Capabilities() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'api_version')  String apiVersion, @JsonKey(name: 'server_version')  String serverVersion,  bool initialized, @JsonKey(name: 'registration_open')  bool registrationOpen, @JsonKey(name: 'registration_mode')  String registrationMode, @JsonKey(name: 'email_verification_required')  bool emailVerificationRequired, @JsonKey(name: 'smtp_configured')  bool smtpConfigured, @JsonKey(name: 'admin_enabled')  bool adminEnabled, @JsonKey(name: 'allow_user_byok')  bool allowUserByok, @JsonKey(name: 'quota_enforcement_enabled')  bool quotaEnforcementEnabled, @JsonKey(name: 'coordination_mode')  String coordinationMode,  SiteConfig? site,  I18nCapabilities? i18n, @JsonKey(name: 'storage_backend')  String storageBackend, @JsonKey(name: 'blob_backend')  String blobBackend, @JsonKey(name: 'max_attachment_bytes')  int maxAttachmentBytes, @JsonKey(name: 'max_attachments_per_task')  int maxAttachmentsPerTask, @JsonKey(name: 'llm_configured')  bool llmConfigured, @JsonKey(name: 'llm_source')  String llmSource, @JsonKey(name: 'ai_quota')  AIQuotaInfo? aiQuota, @JsonKey(name: 'llm_roles')  Map<String, bool> llmRoles,  Map<String, bool> features, @JsonKey(fromJson: _pluginsFromJson)  Map<String, List<String>> plugins,  CommercialInfo? commercial,  InstanceLimits? limits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Capabilities() when $default != null:
return $default(_that.apiVersion,_that.serverVersion,_that.initialized,_that.registrationOpen,_that.registrationMode,_that.emailVerificationRequired,_that.smtpConfigured,_that.adminEnabled,_that.allowUserByok,_that.quotaEnforcementEnabled,_that.coordinationMode,_that.site,_that.i18n,_that.storageBackend,_that.blobBackend,_that.maxAttachmentBytes,_that.maxAttachmentsPerTask,_that.llmConfigured,_that.llmSource,_that.aiQuota,_that.llmRoles,_that.features,_that.plugins,_that.commercial,_that.limits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'api_version')  String apiVersion, @JsonKey(name: 'server_version')  String serverVersion,  bool initialized, @JsonKey(name: 'registration_open')  bool registrationOpen, @JsonKey(name: 'registration_mode')  String registrationMode, @JsonKey(name: 'email_verification_required')  bool emailVerificationRequired, @JsonKey(name: 'smtp_configured')  bool smtpConfigured, @JsonKey(name: 'admin_enabled')  bool adminEnabled, @JsonKey(name: 'allow_user_byok')  bool allowUserByok, @JsonKey(name: 'quota_enforcement_enabled')  bool quotaEnforcementEnabled, @JsonKey(name: 'coordination_mode')  String coordinationMode,  SiteConfig? site,  I18nCapabilities? i18n, @JsonKey(name: 'storage_backend')  String storageBackend, @JsonKey(name: 'blob_backend')  String blobBackend, @JsonKey(name: 'max_attachment_bytes')  int maxAttachmentBytes, @JsonKey(name: 'max_attachments_per_task')  int maxAttachmentsPerTask, @JsonKey(name: 'llm_configured')  bool llmConfigured, @JsonKey(name: 'llm_source')  String llmSource, @JsonKey(name: 'ai_quota')  AIQuotaInfo? aiQuota, @JsonKey(name: 'llm_roles')  Map<String, bool> llmRoles,  Map<String, bool> features, @JsonKey(fromJson: _pluginsFromJson)  Map<String, List<String>> plugins,  CommercialInfo? commercial,  InstanceLimits? limits)  $default,) {final _that = this;
switch (_that) {
case _Capabilities():
return $default(_that.apiVersion,_that.serverVersion,_that.initialized,_that.registrationOpen,_that.registrationMode,_that.emailVerificationRequired,_that.smtpConfigured,_that.adminEnabled,_that.allowUserByok,_that.quotaEnforcementEnabled,_that.coordinationMode,_that.site,_that.i18n,_that.storageBackend,_that.blobBackend,_that.maxAttachmentBytes,_that.maxAttachmentsPerTask,_that.llmConfigured,_that.llmSource,_that.aiQuota,_that.llmRoles,_that.features,_that.plugins,_that.commercial,_that.limits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'api_version')  String apiVersion, @JsonKey(name: 'server_version')  String serverVersion,  bool initialized, @JsonKey(name: 'registration_open')  bool registrationOpen, @JsonKey(name: 'registration_mode')  String registrationMode, @JsonKey(name: 'email_verification_required')  bool emailVerificationRequired, @JsonKey(name: 'smtp_configured')  bool smtpConfigured, @JsonKey(name: 'admin_enabled')  bool adminEnabled, @JsonKey(name: 'allow_user_byok')  bool allowUserByok, @JsonKey(name: 'quota_enforcement_enabled')  bool quotaEnforcementEnabled, @JsonKey(name: 'coordination_mode')  String coordinationMode,  SiteConfig? site,  I18nCapabilities? i18n, @JsonKey(name: 'storage_backend')  String storageBackend, @JsonKey(name: 'blob_backend')  String blobBackend, @JsonKey(name: 'max_attachment_bytes')  int maxAttachmentBytes, @JsonKey(name: 'max_attachments_per_task')  int maxAttachmentsPerTask, @JsonKey(name: 'llm_configured')  bool llmConfigured, @JsonKey(name: 'llm_source')  String llmSource, @JsonKey(name: 'ai_quota')  AIQuotaInfo? aiQuota, @JsonKey(name: 'llm_roles')  Map<String, bool> llmRoles,  Map<String, bool> features, @JsonKey(fromJson: _pluginsFromJson)  Map<String, List<String>> plugins,  CommercialInfo? commercial,  InstanceLimits? limits)?  $default,) {final _that = this;
switch (_that) {
case _Capabilities() when $default != null:
return $default(_that.apiVersion,_that.serverVersion,_that.initialized,_that.registrationOpen,_that.registrationMode,_that.emailVerificationRequired,_that.smtpConfigured,_that.adminEnabled,_that.allowUserByok,_that.quotaEnforcementEnabled,_that.coordinationMode,_that.site,_that.i18n,_that.storageBackend,_that.blobBackend,_that.maxAttachmentBytes,_that.maxAttachmentsPerTask,_that.llmConfigured,_that.llmSource,_that.aiQuota,_that.llmRoles,_that.features,_that.plugins,_that.commercial,_that.limits);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Capabilities implements Capabilities {
  const _Capabilities({@JsonKey(name: 'api_version') this.apiVersion = 'v1', @JsonKey(name: 'server_version') this.serverVersion = '', this.initialized = true, @JsonKey(name: 'registration_open') this.registrationOpen = true, @JsonKey(name: 'registration_mode') this.registrationMode = 'open', @JsonKey(name: 'email_verification_required') this.emailVerificationRequired = false, @JsonKey(name: 'smtp_configured') this.smtpConfigured = false, @JsonKey(name: 'admin_enabled') this.adminEnabled = false, @JsonKey(name: 'allow_user_byok') this.allowUserByok = false, @JsonKey(name: 'quota_enforcement_enabled') this.quotaEnforcementEnabled = false, @JsonKey(name: 'coordination_mode') this.coordinationMode = 'memory', this.site, this.i18n, @JsonKey(name: 'storage_backend') this.storageBackend = 'sqlite', @JsonKey(name: 'blob_backend') this.blobBackend = 'local', @JsonKey(name: 'max_attachment_bytes') this.maxAttachmentBytes = 20971520, @JsonKey(name: 'max_attachments_per_task') this.maxAttachmentsPerTask = 20, @JsonKey(name: 'llm_configured') this.llmConfigured = false, @JsonKey(name: 'llm_source') this.llmSource = 'none', @JsonKey(name: 'ai_quota') this.aiQuota, @JsonKey(name: 'llm_roles')  Map<String, bool> llmRoles = const <String, bool>{},  Map<String, bool> features = const <String, bool>{}, @JsonKey(fromJson: _pluginsFromJson)  Map<String, List<String>> plugins = const <String, List<String>>{}, this.commercial, this.limits}): _llmRoles = llmRoles,_features = features,_plugins = plugins;
  factory _Capabilities.fromJson(Map<String, dynamic> json) => _$CapabilitiesFromJson(json);

@override@JsonKey(name: 'api_version') final  String apiVersion;
@override@JsonKey(name: 'server_version') final  String serverVersion;
@override@JsonKey() final  bool initialized;
@override@JsonKey(name: 'registration_open') final  bool registrationOpen;
@override@JsonKey(name: 'registration_mode') final  String registrationMode;
@override@JsonKey(name: 'email_verification_required') final  bool emailVerificationRequired;
@override@JsonKey(name: 'smtp_configured') final  bool smtpConfigured;
@override@JsonKey(name: 'admin_enabled') final  bool adminEnabled;
@override@JsonKey(name: 'allow_user_byok') final  bool allowUserByok;
@override@JsonKey(name: 'quota_enforcement_enabled') final  bool quotaEnforcementEnabled;
@override@JsonKey(name: 'coordination_mode') final  String coordinationMode;
@override final  SiteConfig? site;
@override final  I18nCapabilities? i18n;
@override@JsonKey(name: 'storage_backend') final  String storageBackend;
@override@JsonKey(name: 'blob_backend') final  String blobBackend;
@override@JsonKey(name: 'max_attachment_bytes') final  int maxAttachmentBytes;
@override@JsonKey(name: 'max_attachments_per_task') final  int maxAttachmentsPerTask;
@override@JsonKey(name: 'llm_configured') final  bool llmConfigured;
@override@JsonKey(name: 'llm_source') final  String llmSource;
@override@JsonKey(name: 'ai_quota') final  AIQuotaInfo? aiQuota;
 final  Map<String, bool> _llmRoles;
@override@JsonKey(name: 'llm_roles') Map<String, bool> get llmRoles {
  if (_llmRoles is EqualUnmodifiableMapView) return _llmRoles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_llmRoles);
}

 final  Map<String, bool> _features;
@override@JsonKey() Map<String, bool> get features {
  if (_features is EqualUnmodifiableMapView) return _features;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_features);
}

 final  Map<String, List<String>> _plugins;
@override@JsonKey(fromJson: _pluginsFromJson) Map<String, List<String>> get plugins {
  if (_plugins is EqualUnmodifiableMapView) return _plugins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_plugins);
}

@override final  CommercialInfo? commercial;
@override final  InstanceLimits? limits;

/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CapabilitiesCopyWith<_Capabilities> get copyWith => __$CapabilitiesCopyWithImpl<_Capabilities>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CapabilitiesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Capabilities&&(identical(other.apiVersion, apiVersion) || other.apiVersion == apiVersion)&&(identical(other.serverVersion, serverVersion) || other.serverVersion == serverVersion)&&(identical(other.initialized, initialized) || other.initialized == initialized)&&(identical(other.registrationOpen, registrationOpen) || other.registrationOpen == registrationOpen)&&(identical(other.registrationMode, registrationMode) || other.registrationMode == registrationMode)&&(identical(other.emailVerificationRequired, emailVerificationRequired) || other.emailVerificationRequired == emailVerificationRequired)&&(identical(other.smtpConfigured, smtpConfigured) || other.smtpConfigured == smtpConfigured)&&(identical(other.adminEnabled, adminEnabled) || other.adminEnabled == adminEnabled)&&(identical(other.allowUserByok, allowUserByok) || other.allowUserByok == allowUserByok)&&(identical(other.quotaEnforcementEnabled, quotaEnforcementEnabled) || other.quotaEnforcementEnabled == quotaEnforcementEnabled)&&(identical(other.coordinationMode, coordinationMode) || other.coordinationMode == coordinationMode)&&(identical(other.site, site) || other.site == site)&&(identical(other.i18n, i18n) || other.i18n == i18n)&&(identical(other.storageBackend, storageBackend) || other.storageBackend == storageBackend)&&(identical(other.blobBackend, blobBackend) || other.blobBackend == blobBackend)&&(identical(other.maxAttachmentBytes, maxAttachmentBytes) || other.maxAttachmentBytes == maxAttachmentBytes)&&(identical(other.maxAttachmentsPerTask, maxAttachmentsPerTask) || other.maxAttachmentsPerTask == maxAttachmentsPerTask)&&(identical(other.llmConfigured, llmConfigured) || other.llmConfigured == llmConfigured)&&(identical(other.llmSource, llmSource) || other.llmSource == llmSource)&&(identical(other.aiQuota, aiQuota) || other.aiQuota == aiQuota)&&const DeepCollectionEquality().equals(other.llmRoles, _llmRoles)&&const DeepCollectionEquality().equals(other.features, _features)&&const DeepCollectionEquality().equals(other.plugins, _plugins)&&(identical(other.commercial, commercial) || other.commercial == commercial)&&(identical(other.limits, limits) || other.limits == limits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,apiVersion,serverVersion,initialized,registrationOpen,registrationMode,emailVerificationRequired,smtpConfigured,adminEnabled,allowUserByok,quotaEnforcementEnabled,coordinationMode,site,i18n,storageBackend,blobBackend,maxAttachmentBytes,maxAttachmentsPerTask,llmConfigured,llmSource,aiQuota,const DeepCollectionEquality().hash(_llmRoles),const DeepCollectionEquality().hash(_features),const DeepCollectionEquality().hash(_plugins),commercial,limits]);
}

@override
String toString() {
    return 'Capabilities(apiVersion: $apiVersion, serverVersion: $serverVersion, initialized: $initialized, registrationOpen: $registrationOpen, registrationMode: $registrationMode, emailVerificationRequired: $emailVerificationRequired, smtpConfigured: $smtpConfigured, adminEnabled: $adminEnabled, allowUserByok: $allowUserByok, quotaEnforcementEnabled: $quotaEnforcementEnabled, coordinationMode: $coordinationMode, site: $site, i18n: $i18n, storageBackend: $storageBackend, blobBackend: $blobBackend, maxAttachmentBytes: $maxAttachmentBytes, maxAttachmentsPerTask: $maxAttachmentsPerTask, llmConfigured: $llmConfigured, llmSource: $llmSource, aiQuota: $aiQuota, llmRoles: $llmRoles, features: $features, plugins: $plugins, commercial: $commercial, limits: $limits)';
}


}

/// @nodoc
abstract mixin class _$CapabilitiesCopyWith<$Res> implements $CapabilitiesCopyWith<$Res> {
  factory _$CapabilitiesCopyWith(_Capabilities value, $Res Function(_Capabilities) _then) = __$CapabilitiesCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'api_version') String apiVersion,@JsonKey(name: 'server_version') String serverVersion, bool initialized,@JsonKey(name: 'registration_open') bool registrationOpen,@JsonKey(name: 'registration_mode') String registrationMode,@JsonKey(name: 'email_verification_required') bool emailVerificationRequired,@JsonKey(name: 'smtp_configured') bool smtpConfigured,@JsonKey(name: 'admin_enabled') bool adminEnabled,@JsonKey(name: 'allow_user_byok') bool allowUserByok,@JsonKey(name: 'quota_enforcement_enabled') bool quotaEnforcementEnabled,@JsonKey(name: 'coordination_mode') String coordinationMode, SiteConfig? site, I18nCapabilities? i18n,@JsonKey(name: 'storage_backend') String storageBackend,@JsonKey(name: 'blob_backend') String blobBackend,@JsonKey(name: 'max_attachment_bytes') int maxAttachmentBytes,@JsonKey(name: 'max_attachments_per_task') int maxAttachmentsPerTask,@JsonKey(name: 'llm_configured') bool llmConfigured,@JsonKey(name: 'llm_source') String llmSource,@JsonKey(name: 'ai_quota') AIQuotaInfo? aiQuota,@JsonKey(name: 'llm_roles') Map<String, bool> llmRoles, Map<String, bool> features,@JsonKey(fromJson: _pluginsFromJson) Map<String, List<String>> plugins, CommercialInfo? commercial, InstanceLimits? limits
});


@override $SiteConfigCopyWith<$Res>? get site;@override $I18nCapabilitiesCopyWith<$Res>? get i18n;@override $AIQuotaInfoCopyWith<$Res>? get aiQuota;@override $CommercialInfoCopyWith<$Res>? get commercial;@override $InstanceLimitsCopyWith<$Res>? get limits;

}
/// @nodoc
class __$CapabilitiesCopyWithImpl<$Res>
    implements _$CapabilitiesCopyWith<$Res> {
  __$CapabilitiesCopyWithImpl(this._self, this._then);

  final _Capabilities _self;
  final $Res Function(_Capabilities) _then;

/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? apiVersion = null,Object? serverVersion = null,Object? initialized = null,Object? registrationOpen = null,Object? registrationMode = null,Object? emailVerificationRequired = null,Object? smtpConfigured = null,Object? adminEnabled = null,Object? allowUserByok = null,Object? quotaEnforcementEnabled = null,Object? coordinationMode = null,Object? site = freezed,Object? i18n = freezed,Object? storageBackend = null,Object? blobBackend = null,Object? maxAttachmentBytes = null,Object? maxAttachmentsPerTask = null,Object? llmConfigured = null,Object? llmSource = null,Object? aiQuota = freezed,Object? llmRoles = null,Object? features = null,Object? plugins = null,Object? commercial = freezed,Object? limits = freezed,}) {
  return _then(_Capabilities(
apiVersion: null == apiVersion ? _self.apiVersion : apiVersion // ignore: cast_nullable_to_non_nullable
as String,serverVersion: null == serverVersion ? _self.serverVersion : serverVersion // ignore: cast_nullable_to_non_nullable
as String,initialized: null == initialized ? _self.initialized : initialized // ignore: cast_nullable_to_non_nullable
as bool,registrationOpen: null == registrationOpen ? _self.registrationOpen : registrationOpen // ignore: cast_nullable_to_non_nullable
as bool,registrationMode: null == registrationMode ? _self.registrationMode : registrationMode // ignore: cast_nullable_to_non_nullable
as String,emailVerificationRequired: null == emailVerificationRequired ? _self.emailVerificationRequired : emailVerificationRequired // ignore: cast_nullable_to_non_nullable
as bool,smtpConfigured: null == smtpConfigured ? _self.smtpConfigured : smtpConfigured // ignore: cast_nullable_to_non_nullable
as bool,adminEnabled: null == adminEnabled ? _self.adminEnabled : adminEnabled // ignore: cast_nullable_to_non_nullable
as bool,allowUserByok: null == allowUserByok ? _self.allowUserByok : allowUserByok // ignore: cast_nullable_to_non_nullable
as bool,quotaEnforcementEnabled: null == quotaEnforcementEnabled ? _self.quotaEnforcementEnabled : quotaEnforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,coordinationMode: null == coordinationMode ? _self.coordinationMode : coordinationMode // ignore: cast_nullable_to_non_nullable
as String,site: freezed == site ? _self.site : site // ignore: cast_nullable_to_non_nullable
as SiteConfig?,i18n: freezed == i18n ? _self.i18n : i18n // ignore: cast_nullable_to_non_nullable
as I18nCapabilities?,storageBackend: null == storageBackend ? _self.storageBackend : storageBackend // ignore: cast_nullable_to_non_nullable
as String,blobBackend: null == blobBackend ? _self.blobBackend : blobBackend // ignore: cast_nullable_to_non_nullable
as String,maxAttachmentBytes: null == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int,maxAttachmentsPerTask: null == maxAttachmentsPerTask ? _self.maxAttachmentsPerTask : maxAttachmentsPerTask // ignore: cast_nullable_to_non_nullable
as int,llmConfigured: null == llmConfigured ? _self.llmConfigured : llmConfigured // ignore: cast_nullable_to_non_nullable
as bool,llmSource: null == llmSource ? _self.llmSource : llmSource // ignore: cast_nullable_to_non_nullable
as String,aiQuota: freezed == aiQuota ? _self.aiQuota : aiQuota // ignore: cast_nullable_to_non_nullable
as AIQuotaInfo?,llmRoles: null == llmRoles ? _self._llmRoles : llmRoles // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,features: null == features ? _self._features : features // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,plugins: null == plugins ? _self._plugins : plugins // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,commercial: freezed == commercial ? _self.commercial : commercial // ignore: cast_nullable_to_non_nullable
as CommercialInfo?,limits: freezed == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as InstanceLimits?,
  ));
}

/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteConfigCopyWith<$Res>? get site {
    if (_self.site == null) {
    return null;
  }

  return $SiteConfigCopyWith<$Res>(_self.site!, (value) {
    return _then(_self.copyWith(site: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$I18nCapabilitiesCopyWith<$Res>? get i18n {
    if (_self.i18n == null) {
    return null;
  }

  return $I18nCapabilitiesCopyWith<$Res>(_self.i18n!, (value) {
    return _then(_self.copyWith(i18n: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AIQuotaInfoCopyWith<$Res>? get aiQuota {
    if (_self.aiQuota == null) {
    return null;
  }

  return $AIQuotaInfoCopyWith<$Res>(_self.aiQuota!, (value) {
    return _then(_self.copyWith(aiQuota: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommercialInfoCopyWith<$Res>? get commercial {
    if (_self.commercial == null) {
    return null;
  }

  return $CommercialInfoCopyWith<$Res>(_self.commercial!, (value) {
    return _then(_self.copyWith(commercial: value));
  });
}/// Create a copy of Capabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstanceLimitsCopyWith<$Res>? get limits {
    if (_self.limits == null) {
    return null;
  }

  return $InstanceLimitsCopyWith<$Res>(_self.limits!, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}

// dart format on
