// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'billing_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BillingCurrency {

 String get code; String get symbol; String get name;@JsonKey(name: 'minor_unit') int get minorUnit; bool get enabled;
/// Create a copy of BillingCurrency
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingCurrencyCopyWith<BillingCurrency> get copyWith => _$BillingCurrencyCopyWithImpl<BillingCurrency>(this as BillingCurrency, _$identity);

  /// Serializes this BillingCurrency to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingCurrency;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingCurrency&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.symbol, _this.symbol) || other.symbol == _this.symbol)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.minorUnit, _this.minorUnit) || other.minorUnit == _this.minorUnit)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingCurrency;
  return Object.hash(runtimeType,_this.code,_this.symbol,_this.name,_this.minorUnit,_this.enabled);
}

@override
String toString() {
  final _this = this as BillingCurrency;
  return 'BillingCurrency(code: ${_this.code}, symbol: ${_this.symbol}, name: ${_this.name}, minorUnit: ${_this.minorUnit}, enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $BillingCurrencyCopyWith<$Res>  {
  factory $BillingCurrencyCopyWith(BillingCurrency value, $Res Function(BillingCurrency) _then) = _$BillingCurrencyCopyWithImpl;
@useResult
$Res call({
 String code, String symbol, String name,@JsonKey(name: 'minor_unit') int minorUnit, bool enabled
});




}
/// @nodoc
class _$BillingCurrencyCopyWithImpl<$Res>
    implements $BillingCurrencyCopyWith<$Res> {
  _$BillingCurrencyCopyWithImpl(this._self, this._then);

  final BillingCurrency _self;
  final $Res Function(BillingCurrency) _then;

/// Create a copy of BillingCurrency
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? symbol = null,Object? name = null,Object? minorUnit = null,Object? enabled = null,}) {
  return _then(BillingCurrency(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,minorUnit: null == minorUnit ? _self.minorUnit : minorUnit // ignore: cast_nullable_to_non_nullable
as int,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingCurrency].
extension BillingCurrencyPatterns on BillingCurrency {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingCurrency value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingCurrency() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingCurrency value)  $default,){
final _that = this;
switch (_that) {
case _BillingCurrency():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingCurrency value)?  $default,){
final _that = this;
switch (_that) {
case _BillingCurrency() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String symbol,  String name, @JsonKey(name: 'minor_unit')  int minorUnit,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingCurrency() when $default != null:
return $default(_that.code,_that.symbol,_that.name,_that.minorUnit,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String symbol,  String name, @JsonKey(name: 'minor_unit')  int minorUnit,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _BillingCurrency():
return $default(_that.code,_that.symbol,_that.name,_that.minorUnit,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String symbol,  String name, @JsonKey(name: 'minor_unit')  int minorUnit,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _BillingCurrency() when $default != null:
return $default(_that.code,_that.symbol,_that.name,_that.minorUnit,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingCurrency implements BillingCurrency {
  const _BillingCurrency({required this.code, required this.symbol, required this.name, @JsonKey(name: 'minor_unit') this.minorUnit = 2, this.enabled = true});
  factory _BillingCurrency.fromJson(Map<String, dynamic> json) => _$BillingCurrencyFromJson(json);

@override final  String code;
@override final  String symbol;
@override final  String name;
@override@JsonKey(name: 'minor_unit') final  int minorUnit;
@override@JsonKey() final  bool enabled;

/// Create a copy of BillingCurrency
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingCurrencyCopyWith<_BillingCurrency> get copyWith => __$BillingCurrencyCopyWithImpl<_BillingCurrency>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingCurrencyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingCurrency&&(identical(other.code, code) || other.code == code)&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.name, name) || other.name == name)&&(identical(other.minorUnit, minorUnit) || other.minorUnit == minorUnit)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,symbol,name,minorUnit,enabled);
}

@override
String toString() {
    return 'BillingCurrency(code: $code, symbol: $symbol, name: $name, minorUnit: $minorUnit, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$BillingCurrencyCopyWith<$Res> implements $BillingCurrencyCopyWith<$Res> {
  factory _$BillingCurrencyCopyWith(_BillingCurrency value, $Res Function(_BillingCurrency) _then) = __$BillingCurrencyCopyWithImpl;
@override @useResult
$Res call({
 String code, String symbol, String name,@JsonKey(name: 'minor_unit') int minorUnit, bool enabled
});




}
/// @nodoc
class __$BillingCurrencyCopyWithImpl<$Res>
    implements _$BillingCurrencyCopyWith<$Res> {
  __$BillingCurrencyCopyWithImpl(this._self, this._then);

  final _BillingCurrency _self;
  final $Res Function(_BillingCurrency) _then;

/// Create a copy of BillingCurrency
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? symbol = null,Object? name = null,Object? minorUnit = null,Object? enabled = null,}) {
  return _then(_BillingCurrency(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,minorUnit: null == minorUnit ? _self.minorUnit : minorUnit // ignore: cast_nullable_to_non_nullable
as int,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BillingUserSettings {

@JsonKey(name: 'default_currency') String? get defaultCurrency;@JsonKey(name: 'enabled_currencies') List<BillingCurrency> get enabledCurrencies;@JsonKey(name: 'enforcement_enabled') bool get enforcementEnabled;@JsonKey(name: 'subscription_management_enabled') bool get subscriptionManagementEnabled;@JsonKey(name: 'checkout_enabled') bool get checkoutEnabled;@JsonKey(name: 'grace_period_days') int get gracePeriodDays;@JsonKey(name: 'contact_email') String get contactEmail;@JsonKey(name: 'invoice_note') String get invoiceNote;
/// Create a copy of BillingUserSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingUserSettingsCopyWith<BillingUserSettings> get copyWith => _$BillingUserSettingsCopyWithImpl<BillingUserSettings>(this as BillingUserSettings, _$identity);

  /// Serializes this BillingUserSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingUserSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingUserSettings&&(identical(other.defaultCurrency, _this.defaultCurrency) || other.defaultCurrency == _this.defaultCurrency)&&const DeepCollectionEquality().equals(other.enabledCurrencies, _this.enabledCurrencies)&&(identical(other.enforcementEnabled, _this.enforcementEnabled) || other.enforcementEnabled == _this.enforcementEnabled)&&(identical(other.subscriptionManagementEnabled, _this.subscriptionManagementEnabled) || other.subscriptionManagementEnabled == _this.subscriptionManagementEnabled)&&(identical(other.checkoutEnabled, _this.checkoutEnabled) || other.checkoutEnabled == _this.checkoutEnabled)&&(identical(other.gracePeriodDays, _this.gracePeriodDays) || other.gracePeriodDays == _this.gracePeriodDays)&&(identical(other.contactEmail, _this.contactEmail) || other.contactEmail == _this.contactEmail)&&(identical(other.invoiceNote, _this.invoiceNote) || other.invoiceNote == _this.invoiceNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingUserSettings;
  return Object.hash(runtimeType,_this.defaultCurrency,const DeepCollectionEquality().hash(_this.enabledCurrencies),_this.enforcementEnabled,_this.subscriptionManagementEnabled,_this.checkoutEnabled,_this.gracePeriodDays,_this.contactEmail,_this.invoiceNote);
}

@override
String toString() {
  final _this = this as BillingUserSettings;
  return 'BillingUserSettings(defaultCurrency: ${_this.defaultCurrency}, enabledCurrencies: ${_this.enabledCurrencies}, enforcementEnabled: ${_this.enforcementEnabled}, subscriptionManagementEnabled: ${_this.subscriptionManagementEnabled}, checkoutEnabled: ${_this.checkoutEnabled}, gracePeriodDays: ${_this.gracePeriodDays}, contactEmail: ${_this.contactEmail}, invoiceNote: ${_this.invoiceNote})';
}


}

/// @nodoc
abstract mixin class $BillingUserSettingsCopyWith<$Res>  {
  factory $BillingUserSettingsCopyWith(BillingUserSettings value, $Res Function(BillingUserSettings) _then) = _$BillingUserSettingsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'default_currency') String? defaultCurrency,@JsonKey(name: 'enabled_currencies') List<BillingCurrency> enabledCurrencies,@JsonKey(name: 'enforcement_enabled') bool enforcementEnabled,@JsonKey(name: 'subscription_management_enabled') bool subscriptionManagementEnabled,@JsonKey(name: 'checkout_enabled') bool checkoutEnabled,@JsonKey(name: 'grace_period_days') int gracePeriodDays,@JsonKey(name: 'contact_email') String contactEmail,@JsonKey(name: 'invoice_note') String invoiceNote
});




}
/// @nodoc
class _$BillingUserSettingsCopyWithImpl<$Res>
    implements $BillingUserSettingsCopyWith<$Res> {
  _$BillingUserSettingsCopyWithImpl(this._self, this._then);

  final BillingUserSettings _self;
  final $Res Function(BillingUserSettings) _then;

/// Create a copy of BillingUserSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultCurrency = freezed,Object? enabledCurrencies = null,Object? enforcementEnabled = null,Object? subscriptionManagementEnabled = null,Object? checkoutEnabled = null,Object? gracePeriodDays = null,Object? contactEmail = null,Object? invoiceNote = null,}) {
  return _then(BillingUserSettings(
defaultCurrency: freezed == defaultCurrency ? _self.defaultCurrency : defaultCurrency // ignore: cast_nullable_to_non_nullable
as String?,enabledCurrencies: null == enabledCurrencies ? _self.enabledCurrencies : enabledCurrencies // ignore: cast_nullable_to_non_nullable
as List<BillingCurrency>,enforcementEnabled: null == enforcementEnabled ? _self.enforcementEnabled : enforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,subscriptionManagementEnabled: null == subscriptionManagementEnabled ? _self.subscriptionManagementEnabled : subscriptionManagementEnabled // ignore: cast_nullable_to_non_nullable
as bool,checkoutEnabled: null == checkoutEnabled ? _self.checkoutEnabled : checkoutEnabled // ignore: cast_nullable_to_non_nullable
as bool,gracePeriodDays: null == gracePeriodDays ? _self.gracePeriodDays : gracePeriodDays // ignore: cast_nullable_to_non_nullable
as int,contactEmail: null == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String,invoiceNote: null == invoiceNote ? _self.invoiceNote : invoiceNote // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingUserSettings].
extension BillingUserSettingsPatterns on BillingUserSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingUserSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingUserSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingUserSettings value)  $default,){
final _that = this;
switch (_that) {
case _BillingUserSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingUserSettings value)?  $default,){
final _that = this;
switch (_that) {
case _BillingUserSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'default_currency')  String? defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies, @JsonKey(name: 'enforcement_enabled')  bool enforcementEnabled, @JsonKey(name: 'subscription_management_enabled')  bool subscriptionManagementEnabled, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled, @JsonKey(name: 'grace_period_days')  int gracePeriodDays, @JsonKey(name: 'contact_email')  String contactEmail, @JsonKey(name: 'invoice_note')  String invoiceNote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingUserSettings() when $default != null:
return $default(_that.defaultCurrency,_that.enabledCurrencies,_that.enforcementEnabled,_that.subscriptionManagementEnabled,_that.checkoutEnabled,_that.gracePeriodDays,_that.contactEmail,_that.invoiceNote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'default_currency')  String? defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies, @JsonKey(name: 'enforcement_enabled')  bool enforcementEnabled, @JsonKey(name: 'subscription_management_enabled')  bool subscriptionManagementEnabled, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled, @JsonKey(name: 'grace_period_days')  int gracePeriodDays, @JsonKey(name: 'contact_email')  String contactEmail, @JsonKey(name: 'invoice_note')  String invoiceNote)  $default,) {final _that = this;
switch (_that) {
case _BillingUserSettings():
return $default(_that.defaultCurrency,_that.enabledCurrencies,_that.enforcementEnabled,_that.subscriptionManagementEnabled,_that.checkoutEnabled,_that.gracePeriodDays,_that.contactEmail,_that.invoiceNote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'default_currency')  String? defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies, @JsonKey(name: 'enforcement_enabled')  bool enforcementEnabled, @JsonKey(name: 'subscription_management_enabled')  bool subscriptionManagementEnabled, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled, @JsonKey(name: 'grace_period_days')  int gracePeriodDays, @JsonKey(name: 'contact_email')  String contactEmail, @JsonKey(name: 'invoice_note')  String invoiceNote)?  $default,) {final _that = this;
switch (_that) {
case _BillingUserSettings() when $default != null:
return $default(_that.defaultCurrency,_that.enabledCurrencies,_that.enforcementEnabled,_that.subscriptionManagementEnabled,_that.checkoutEnabled,_that.gracePeriodDays,_that.contactEmail,_that.invoiceNote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingUserSettings implements BillingUserSettings {
  const _BillingUserSettings({@JsonKey(name: 'default_currency') this.defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies = const <BillingCurrency>[], @JsonKey(name: 'enforcement_enabled') this.enforcementEnabled = false, @JsonKey(name: 'subscription_management_enabled') this.subscriptionManagementEnabled = false, @JsonKey(name: 'checkout_enabled') this.checkoutEnabled = false, @JsonKey(name: 'grace_period_days') this.gracePeriodDays = 0, @JsonKey(name: 'contact_email') this.contactEmail = '', @JsonKey(name: 'invoice_note') this.invoiceNote = ''}): _enabledCurrencies = enabledCurrencies;
  factory _BillingUserSettings.fromJson(Map<String, dynamic> json) => _$BillingUserSettingsFromJson(json);

@override@JsonKey(name: 'default_currency') final  String? defaultCurrency;
 final  List<BillingCurrency> _enabledCurrencies;
@override@JsonKey(name: 'enabled_currencies') List<BillingCurrency> get enabledCurrencies {
  if (_enabledCurrencies is EqualUnmodifiableListView) return _enabledCurrencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_enabledCurrencies);
}

@override@JsonKey(name: 'enforcement_enabled') final  bool enforcementEnabled;
@override@JsonKey(name: 'subscription_management_enabled') final  bool subscriptionManagementEnabled;
@override@JsonKey(name: 'checkout_enabled') final  bool checkoutEnabled;
@override@JsonKey(name: 'grace_period_days') final  int gracePeriodDays;
@override@JsonKey(name: 'contact_email') final  String contactEmail;
@override@JsonKey(name: 'invoice_note') final  String invoiceNote;

/// Create a copy of BillingUserSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingUserSettingsCopyWith<_BillingUserSettings> get copyWith => __$BillingUserSettingsCopyWithImpl<_BillingUserSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingUserSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingUserSettings&&(identical(other.defaultCurrency, defaultCurrency) || other.defaultCurrency == defaultCurrency)&&const DeepCollectionEquality().equals(other.enabledCurrencies, _enabledCurrencies)&&(identical(other.enforcementEnabled, enforcementEnabled) || other.enforcementEnabled == enforcementEnabled)&&(identical(other.subscriptionManagementEnabled, subscriptionManagementEnabled) || other.subscriptionManagementEnabled == subscriptionManagementEnabled)&&(identical(other.checkoutEnabled, checkoutEnabled) || other.checkoutEnabled == checkoutEnabled)&&(identical(other.gracePeriodDays, gracePeriodDays) || other.gracePeriodDays == gracePeriodDays)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.invoiceNote, invoiceNote) || other.invoiceNote == invoiceNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,defaultCurrency,const DeepCollectionEquality().hash(_enabledCurrencies),enforcementEnabled,subscriptionManagementEnabled,checkoutEnabled,gracePeriodDays,contactEmail,invoiceNote);
}

@override
String toString() {
    return 'BillingUserSettings(defaultCurrency: $defaultCurrency, enabledCurrencies: $enabledCurrencies, enforcementEnabled: $enforcementEnabled, subscriptionManagementEnabled: $subscriptionManagementEnabled, checkoutEnabled: $checkoutEnabled, gracePeriodDays: $gracePeriodDays, contactEmail: $contactEmail, invoiceNote: $invoiceNote)';
}


}

/// @nodoc
abstract mixin class _$BillingUserSettingsCopyWith<$Res> implements $BillingUserSettingsCopyWith<$Res> {
  factory _$BillingUserSettingsCopyWith(_BillingUserSettings value, $Res Function(_BillingUserSettings) _then) = __$BillingUserSettingsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'default_currency') String? defaultCurrency,@JsonKey(name: 'enabled_currencies') List<BillingCurrency> enabledCurrencies,@JsonKey(name: 'enforcement_enabled') bool enforcementEnabled,@JsonKey(name: 'subscription_management_enabled') bool subscriptionManagementEnabled,@JsonKey(name: 'checkout_enabled') bool checkoutEnabled,@JsonKey(name: 'grace_period_days') int gracePeriodDays,@JsonKey(name: 'contact_email') String contactEmail,@JsonKey(name: 'invoice_note') String invoiceNote
});




}
/// @nodoc
class __$BillingUserSettingsCopyWithImpl<$Res>
    implements _$BillingUserSettingsCopyWith<$Res> {
  __$BillingUserSettingsCopyWithImpl(this._self, this._then);

  final _BillingUserSettings _self;
  final $Res Function(_BillingUserSettings) _then;

/// Create a copy of BillingUserSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultCurrency = freezed,Object? enabledCurrencies = null,Object? enforcementEnabled = null,Object? subscriptionManagementEnabled = null,Object? checkoutEnabled = null,Object? gracePeriodDays = null,Object? contactEmail = null,Object? invoiceNote = null,}) {
  return _then(_BillingUserSettings(
defaultCurrency: freezed == defaultCurrency ? _self.defaultCurrency : defaultCurrency // ignore: cast_nullable_to_non_nullable
as String?,enabledCurrencies: null == enabledCurrencies ? _self._enabledCurrencies : enabledCurrencies // ignore: cast_nullable_to_non_nullable
as List<BillingCurrency>,enforcementEnabled: null == enforcementEnabled ? _self.enforcementEnabled : enforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,subscriptionManagementEnabled: null == subscriptionManagementEnabled ? _self.subscriptionManagementEnabled : subscriptionManagementEnabled // ignore: cast_nullable_to_non_nullable
as bool,checkoutEnabled: null == checkoutEnabled ? _self.checkoutEnabled : checkoutEnabled // ignore: cast_nullable_to_non_nullable
as bool,gracePeriodDays: null == gracePeriodDays ? _self.gracePeriodDays : gracePeriodDays // ignore: cast_nullable_to_non_nullable
as int,contactEmail: null == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String,invoiceNote: null == invoiceNote ? _self.invoiceNote : invoiceNote // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BillingChannelPublic {

@JsonKey(name: 'channel_id') String get channelId;@JsonKey(name: 'display_name') String get displayName; String get environment;@JsonKey(name: 'supported_currencies') List<String> get supportedCurrencies;@JsonKey(name: 'checkout_mode') String get checkoutMode;
/// Create a copy of BillingChannelPublic
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingChannelPublicCopyWith<BillingChannelPublic> get copyWith => _$BillingChannelPublicCopyWithImpl<BillingChannelPublic>(this as BillingChannelPublic, _$identity);

  /// Serializes this BillingChannelPublic to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingChannelPublic;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingChannelPublic&&(identical(other.channelId, _this.channelId) || other.channelId == _this.channelId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.environment, _this.environment) || other.environment == _this.environment)&&const DeepCollectionEquality().equals(other.supportedCurrencies, _this.supportedCurrencies)&&(identical(other.checkoutMode, _this.checkoutMode) || other.checkoutMode == _this.checkoutMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingChannelPublic;
  return Object.hash(runtimeType,_this.channelId,_this.displayName,_this.environment,const DeepCollectionEquality().hash(_this.supportedCurrencies),_this.checkoutMode);
}

@override
String toString() {
  final _this = this as BillingChannelPublic;
  return 'BillingChannelPublic(channelId: ${_this.channelId}, displayName: ${_this.displayName}, environment: ${_this.environment}, supportedCurrencies: ${_this.supportedCurrencies}, checkoutMode: ${_this.checkoutMode})';
}


}

/// @nodoc
abstract mixin class $BillingChannelPublicCopyWith<$Res>  {
  factory $BillingChannelPublicCopyWith(BillingChannelPublic value, $Res Function(BillingChannelPublic) _then) = _$BillingChannelPublicCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'channel_id') String channelId,@JsonKey(name: 'display_name') String displayName, String environment,@JsonKey(name: 'supported_currencies') List<String> supportedCurrencies,@JsonKey(name: 'checkout_mode') String checkoutMode
});




}
/// @nodoc
class _$BillingChannelPublicCopyWithImpl<$Res>
    implements $BillingChannelPublicCopyWith<$Res> {
  _$BillingChannelPublicCopyWithImpl(this._self, this._then);

  final BillingChannelPublic _self;
  final $Res Function(BillingChannelPublic) _then;

/// Create a copy of BillingChannelPublic
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? channelId = null,Object? displayName = null,Object? environment = null,Object? supportedCurrencies = null,Object? checkoutMode = null,}) {
  return _then(BillingChannelPublic(
channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as String,supportedCurrencies: null == supportedCurrencies ? _self.supportedCurrencies : supportedCurrencies // ignore: cast_nullable_to_non_nullable
as List<String>,checkoutMode: null == checkoutMode ? _self.checkoutMode : checkoutMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingChannelPublic].
extension BillingChannelPublicPatterns on BillingChannelPublic {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingChannelPublic value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingChannelPublic() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingChannelPublic value)  $default,){
final _that = this;
switch (_that) {
case _BillingChannelPublic():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingChannelPublic value)?  $default,){
final _that = this;
switch (_that) {
case _BillingChannelPublic() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'display_name')  String displayName,  String environment, @JsonKey(name: 'supported_currencies')  List<String> supportedCurrencies, @JsonKey(name: 'checkout_mode')  String checkoutMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingChannelPublic() when $default != null:
return $default(_that.channelId,_that.displayName,_that.environment,_that.supportedCurrencies,_that.checkoutMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'display_name')  String displayName,  String environment, @JsonKey(name: 'supported_currencies')  List<String> supportedCurrencies, @JsonKey(name: 'checkout_mode')  String checkoutMode)  $default,) {final _that = this;
switch (_that) {
case _BillingChannelPublic():
return $default(_that.channelId,_that.displayName,_that.environment,_that.supportedCurrencies,_that.checkoutMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'display_name')  String displayName,  String environment, @JsonKey(name: 'supported_currencies')  List<String> supportedCurrencies, @JsonKey(name: 'checkout_mode')  String checkoutMode)?  $default,) {final _that = this;
switch (_that) {
case _BillingChannelPublic() when $default != null:
return $default(_that.channelId,_that.displayName,_that.environment,_that.supportedCurrencies,_that.checkoutMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingChannelPublic implements BillingChannelPublic {
  const _BillingChannelPublic({@JsonKey(name: 'channel_id') required this.channelId, @JsonKey(name: 'display_name') required this.displayName, this.environment = 'production', @JsonKey(name: 'supported_currencies')  List<String> supportedCurrencies = const <String>[], @JsonKey(name: 'checkout_mode') this.checkoutMode = 'redirect'}): _supportedCurrencies = supportedCurrencies;
  factory _BillingChannelPublic.fromJson(Map<String, dynamic> json) => _$BillingChannelPublicFromJson(json);

@override@JsonKey(name: 'channel_id') final  String channelId;
@override@JsonKey(name: 'display_name') final  String displayName;
@override@JsonKey() final  String environment;
 final  List<String> _supportedCurrencies;
@override@JsonKey(name: 'supported_currencies') List<String> get supportedCurrencies {
  if (_supportedCurrencies is EqualUnmodifiableListView) return _supportedCurrencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportedCurrencies);
}

@override@JsonKey(name: 'checkout_mode') final  String checkoutMode;

/// Create a copy of BillingChannelPublic
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingChannelPublicCopyWith<_BillingChannelPublic> get copyWith => __$BillingChannelPublicCopyWithImpl<_BillingChannelPublic>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingChannelPublicToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingChannelPublic&&(identical(other.channelId, channelId) || other.channelId == channelId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.environment, environment) || other.environment == environment)&&const DeepCollectionEquality().equals(other.supportedCurrencies, _supportedCurrencies)&&(identical(other.checkoutMode, checkoutMode) || other.checkoutMode == checkoutMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,channelId,displayName,environment,const DeepCollectionEquality().hash(_supportedCurrencies),checkoutMode);
}

@override
String toString() {
    return 'BillingChannelPublic(channelId: $channelId, displayName: $displayName, environment: $environment, supportedCurrencies: $supportedCurrencies, checkoutMode: $checkoutMode)';
}


}

/// @nodoc
abstract mixin class _$BillingChannelPublicCopyWith<$Res> implements $BillingChannelPublicCopyWith<$Res> {
  factory _$BillingChannelPublicCopyWith(_BillingChannelPublic value, $Res Function(_BillingChannelPublic) _then) = __$BillingChannelPublicCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'channel_id') String channelId,@JsonKey(name: 'display_name') String displayName, String environment,@JsonKey(name: 'supported_currencies') List<String> supportedCurrencies,@JsonKey(name: 'checkout_mode') String checkoutMode
});




}
/// @nodoc
class __$BillingChannelPublicCopyWithImpl<$Res>
    implements _$BillingChannelPublicCopyWith<$Res> {
  __$BillingChannelPublicCopyWithImpl(this._self, this._then);

  final _BillingChannelPublic _self;
  final $Res Function(_BillingChannelPublic) _then;

/// Create a copy of BillingChannelPublic
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? channelId = null,Object? displayName = null,Object? environment = null,Object? supportedCurrencies = null,Object? checkoutMode = null,}) {
  return _then(_BillingChannelPublic(
channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as String,supportedCurrencies: null == supportedCurrencies ? _self._supportedCurrencies : supportedCurrencies // ignore: cast_nullable_to_non_nullable
as List<String>,checkoutMode: null == checkoutMode ? _self.checkoutMode : checkoutMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BillingPlanPriceOverride {

@JsonKey(name: 'monthly_price_cents') int get monthlyPriceCents;@JsonKey(name: 'yearly_price_cents') int? get yearlyPriceCents;
/// Create a copy of BillingPlanPriceOverride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingPlanPriceOverrideCopyWith<BillingPlanPriceOverride> get copyWith => _$BillingPlanPriceOverrideCopyWithImpl<BillingPlanPriceOverride>(this as BillingPlanPriceOverride, _$identity);

  /// Serializes this BillingPlanPriceOverride to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingPlanPriceOverride;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingPlanPriceOverride&&(identical(other.monthlyPriceCents, _this.monthlyPriceCents) || other.monthlyPriceCents == _this.monthlyPriceCents)&&(identical(other.yearlyPriceCents, _this.yearlyPriceCents) || other.yearlyPriceCents == _this.yearlyPriceCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingPlanPriceOverride;
  return Object.hash(runtimeType,_this.monthlyPriceCents,_this.yearlyPriceCents);
}

@override
String toString() {
  final _this = this as BillingPlanPriceOverride;
  return 'BillingPlanPriceOverride(monthlyPriceCents: ${_this.monthlyPriceCents}, yearlyPriceCents: ${_this.yearlyPriceCents})';
}


}

/// @nodoc
abstract mixin class $BillingPlanPriceOverrideCopyWith<$Res>  {
  factory $BillingPlanPriceOverrideCopyWith(BillingPlanPriceOverride value, $Res Function(BillingPlanPriceOverride) _then) = _$BillingPlanPriceOverrideCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'monthly_price_cents') int monthlyPriceCents,@JsonKey(name: 'yearly_price_cents') int? yearlyPriceCents
});




}
/// @nodoc
class _$BillingPlanPriceOverrideCopyWithImpl<$Res>
    implements $BillingPlanPriceOverrideCopyWith<$Res> {
  _$BillingPlanPriceOverrideCopyWithImpl(this._self, this._then);

  final BillingPlanPriceOverride _self;
  final $Res Function(BillingPlanPriceOverride) _then;

/// Create a copy of BillingPlanPriceOverride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? monthlyPriceCents = null,Object? yearlyPriceCents = freezed,}) {
  return _then(BillingPlanPriceOverride(
monthlyPriceCents: null == monthlyPriceCents ? _self.monthlyPriceCents : monthlyPriceCents // ignore: cast_nullable_to_non_nullable
as int,yearlyPriceCents: freezed == yearlyPriceCents ? _self.yearlyPriceCents : yearlyPriceCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingPlanPriceOverride].
extension BillingPlanPriceOverridePatterns on BillingPlanPriceOverride {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingPlanPriceOverride value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingPlanPriceOverride() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingPlanPriceOverride value)  $default,){
final _that = this;
switch (_that) {
case _BillingPlanPriceOverride():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingPlanPriceOverride value)?  $default,){
final _that = this;
switch (_that) {
case _BillingPlanPriceOverride() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'monthly_price_cents')  int monthlyPriceCents, @JsonKey(name: 'yearly_price_cents')  int? yearlyPriceCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingPlanPriceOverride() when $default != null:
return $default(_that.monthlyPriceCents,_that.yearlyPriceCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'monthly_price_cents')  int monthlyPriceCents, @JsonKey(name: 'yearly_price_cents')  int? yearlyPriceCents)  $default,) {final _that = this;
switch (_that) {
case _BillingPlanPriceOverride():
return $default(_that.monthlyPriceCents,_that.yearlyPriceCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'monthly_price_cents')  int monthlyPriceCents, @JsonKey(name: 'yearly_price_cents')  int? yearlyPriceCents)?  $default,) {final _that = this;
switch (_that) {
case _BillingPlanPriceOverride() when $default != null:
return $default(_that.monthlyPriceCents,_that.yearlyPriceCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingPlanPriceOverride implements BillingPlanPriceOverride {
  const _BillingPlanPriceOverride({@JsonKey(name: 'monthly_price_cents') required this.monthlyPriceCents, @JsonKey(name: 'yearly_price_cents') this.yearlyPriceCents});
  factory _BillingPlanPriceOverride.fromJson(Map<String, dynamic> json) => _$BillingPlanPriceOverrideFromJson(json);

@override@JsonKey(name: 'monthly_price_cents') final  int monthlyPriceCents;
@override@JsonKey(name: 'yearly_price_cents') final  int? yearlyPriceCents;

/// Create a copy of BillingPlanPriceOverride
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingPlanPriceOverrideCopyWith<_BillingPlanPriceOverride> get copyWith => __$BillingPlanPriceOverrideCopyWithImpl<_BillingPlanPriceOverride>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingPlanPriceOverrideToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingPlanPriceOverride&&(identical(other.monthlyPriceCents, monthlyPriceCents) || other.monthlyPriceCents == monthlyPriceCents)&&(identical(other.yearlyPriceCents, yearlyPriceCents) || other.yearlyPriceCents == yearlyPriceCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,monthlyPriceCents,yearlyPriceCents);
}

@override
String toString() {
    return 'BillingPlanPriceOverride(monthlyPriceCents: $monthlyPriceCents, yearlyPriceCents: $yearlyPriceCents)';
}


}

/// @nodoc
abstract mixin class _$BillingPlanPriceOverrideCopyWith<$Res> implements $BillingPlanPriceOverrideCopyWith<$Res> {
  factory _$BillingPlanPriceOverrideCopyWith(_BillingPlanPriceOverride value, $Res Function(_BillingPlanPriceOverride) _then) = __$BillingPlanPriceOverrideCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'monthly_price_cents') int monthlyPriceCents,@JsonKey(name: 'yearly_price_cents') int? yearlyPriceCents
});




}
/// @nodoc
class __$BillingPlanPriceOverrideCopyWithImpl<$Res>
    implements _$BillingPlanPriceOverrideCopyWith<$Res> {
  __$BillingPlanPriceOverrideCopyWithImpl(this._self, this._then);

  final _BillingPlanPriceOverride _self;
  final $Res Function(_BillingPlanPriceOverride) _then;

/// Create a copy of BillingPlanPriceOverride
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? monthlyPriceCents = null,Object? yearlyPriceCents = freezed,}) {
  return _then(_BillingPlanPriceOverride(
monthlyPriceCents: null == monthlyPriceCents ? _self.monthlyPriceCents : monthlyPriceCents // ignore: cast_nullable_to_non_nullable
as int,yearlyPriceCents: freezed == yearlyPriceCents ? _self.yearlyPriceCents : yearlyPriceCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$BillingPlan {

@JsonKey(name: 'plan_id') String get planId;@JsonKey(name: 'subject_type') String get subjectType;@JsonKey(name: 'display_name') String get displayName; String get description; String get currency;@JsonKey(name: 'monthly_price_cents') int get monthlyPriceCents;@JsonKey(name: 'yearly_price_cents') int? get yearlyPriceCents;@JsonKey(name: 'pricing_overrides') Map<String, BillingPlanPriceOverride> get pricingOverrides;@JsonKey(name: 'gateway_price_map') Map<String, String> get gatewayPriceMap;@JsonKey(name: 'daily_ai_limit') int? get dailyAiLimit;@JsonKey(name: 'max_team_members') int? get maxTeamMembers;@JsonKey(name: 'max_org_seats') int? get maxOrgSeats;@JsonKey(name: 'max_free_orgs') int? get maxFreeOrgs;@JsonKey(name: 'max_attachment_bytes') int? get maxAttachmentBytes;@JsonKey(name: 'max_storage_bytes') int? get maxStorageBytes; List<String> get features;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'is_default_free') bool get isDefaultFree;@JsonKey(name: 'sort_order') int get sortOrder;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of BillingPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingPlanCopyWith<BillingPlan> get copyWith => _$BillingPlanCopyWithImpl<BillingPlan>(this as BillingPlan, _$identity);

  /// Serializes this BillingPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingPlan&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.subjectType, _this.subjectType) || other.subjectType == _this.subjectType)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.monthlyPriceCents, _this.monthlyPriceCents) || other.monthlyPriceCents == _this.monthlyPriceCents)&&(identical(other.yearlyPriceCents, _this.yearlyPriceCents) || other.yearlyPriceCents == _this.yearlyPriceCents)&&const DeepCollectionEquality().equals(other.pricingOverrides, _this.pricingOverrides)&&const DeepCollectionEquality().equals(other.gatewayPriceMap, _this.gatewayPriceMap)&&(identical(other.dailyAiLimit, _this.dailyAiLimit) || other.dailyAiLimit == _this.dailyAiLimit)&&(identical(other.maxTeamMembers, _this.maxTeamMembers) || other.maxTeamMembers == _this.maxTeamMembers)&&(identical(other.maxOrgSeats, _this.maxOrgSeats) || other.maxOrgSeats == _this.maxOrgSeats)&&(identical(other.maxFreeOrgs, _this.maxFreeOrgs) || other.maxFreeOrgs == _this.maxFreeOrgs)&&(identical(other.maxAttachmentBytes, _this.maxAttachmentBytes) || other.maxAttachmentBytes == _this.maxAttachmentBytes)&&(identical(other.maxStorageBytes, _this.maxStorageBytes) || other.maxStorageBytes == _this.maxStorageBytes)&&const DeepCollectionEquality().equals(other.features, _this.features)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.isDefaultFree, _this.isDefaultFree) || other.isDefaultFree == _this.isDefaultFree)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingPlan;
  return Object.hashAll([runtimeType,_this.planId,_this.subjectType,_this.displayName,_this.description,_this.currency,_this.monthlyPriceCents,_this.yearlyPriceCents,const DeepCollectionEquality().hash(_this.pricingOverrides),const DeepCollectionEquality().hash(_this.gatewayPriceMap),_this.dailyAiLimit,_this.maxTeamMembers,_this.maxOrgSeats,_this.maxFreeOrgs,_this.maxAttachmentBytes,_this.maxStorageBytes,const DeepCollectionEquality().hash(_this.features),_this.isActive,_this.isDefaultFree,_this.sortOrder,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as BillingPlan;
  return 'BillingPlan(planId: ${_this.planId}, subjectType: ${_this.subjectType}, displayName: ${_this.displayName}, description: ${_this.description}, currency: ${_this.currency}, monthlyPriceCents: ${_this.monthlyPriceCents}, yearlyPriceCents: ${_this.yearlyPriceCents}, pricingOverrides: ${_this.pricingOverrides}, gatewayPriceMap: ${_this.gatewayPriceMap}, dailyAiLimit: ${_this.dailyAiLimit}, maxTeamMembers: ${_this.maxTeamMembers}, maxOrgSeats: ${_this.maxOrgSeats}, maxFreeOrgs: ${_this.maxFreeOrgs}, maxAttachmentBytes: ${_this.maxAttachmentBytes}, maxStorageBytes: ${_this.maxStorageBytes}, features: ${_this.features}, isActive: ${_this.isActive}, isDefaultFree: ${_this.isDefaultFree}, sortOrder: ${_this.sortOrder}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $BillingPlanCopyWith<$Res>  {
  factory $BillingPlanCopyWith(BillingPlan value, $Res Function(BillingPlan) _then) = _$BillingPlanCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'plan_id') String planId,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'display_name') String displayName, String description, String currency,@JsonKey(name: 'monthly_price_cents') int monthlyPriceCents,@JsonKey(name: 'yearly_price_cents') int? yearlyPriceCents,@JsonKey(name: 'pricing_overrides') Map<String, BillingPlanPriceOverride> pricingOverrides,@JsonKey(name: 'gateway_price_map') Map<String, String> gatewayPriceMap,@JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,@JsonKey(name: 'max_team_members') int? maxTeamMembers,@JsonKey(name: 'max_org_seats') int? maxOrgSeats,@JsonKey(name: 'max_free_orgs') int? maxFreeOrgs,@JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,@JsonKey(name: 'max_storage_bytes') int? maxStorageBytes, List<String> features,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'is_default_free') bool isDefaultFree,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$BillingPlanCopyWithImpl<$Res>
    implements $BillingPlanCopyWith<$Res> {
  _$BillingPlanCopyWithImpl(this._self, this._then);

  final BillingPlan _self;
  final $Res Function(BillingPlan) _then;

/// Create a copy of BillingPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planId = null,Object? subjectType = null,Object? displayName = null,Object? description = null,Object? currency = null,Object? monthlyPriceCents = null,Object? yearlyPriceCents = freezed,Object? pricingOverrides = null,Object? gatewayPriceMap = null,Object? dailyAiLimit = freezed,Object? maxTeamMembers = freezed,Object? maxOrgSeats = freezed,Object? maxFreeOrgs = freezed,Object? maxAttachmentBytes = freezed,Object? maxStorageBytes = freezed,Object? features = null,Object? isActive = null,Object? isDefaultFree = null,Object? sortOrder = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(BillingPlan(
planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,monthlyPriceCents: null == monthlyPriceCents ? _self.monthlyPriceCents : monthlyPriceCents // ignore: cast_nullable_to_non_nullable
as int,yearlyPriceCents: freezed == yearlyPriceCents ? _self.yearlyPriceCents : yearlyPriceCents // ignore: cast_nullable_to_non_nullable
as int?,pricingOverrides: null == pricingOverrides ? _self.pricingOverrides : pricingOverrides // ignore: cast_nullable_to_non_nullable
as Map<String, BillingPlanPriceOverride>,gatewayPriceMap: null == gatewayPriceMap ? _self.gatewayPriceMap : gatewayPriceMap // ignore: cast_nullable_to_non_nullable
as Map<String, String>,dailyAiLimit: freezed == dailyAiLimit ? _self.dailyAiLimit : dailyAiLimit // ignore: cast_nullable_to_non_nullable
as int?,maxTeamMembers: freezed == maxTeamMembers ? _self.maxTeamMembers : maxTeamMembers // ignore: cast_nullable_to_non_nullable
as int?,maxOrgSeats: freezed == maxOrgSeats ? _self.maxOrgSeats : maxOrgSeats // ignore: cast_nullable_to_non_nullable
as int?,maxFreeOrgs: freezed == maxFreeOrgs ? _self.maxFreeOrgs : maxFreeOrgs // ignore: cast_nullable_to_non_nullable
as int?,maxAttachmentBytes: freezed == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int?,maxStorageBytes: freezed == maxStorageBytes ? _self.maxStorageBytes : maxStorageBytes // ignore: cast_nullable_to_non_nullable
as int?,features: null == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as List<String>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isDefaultFree: null == isDefaultFree ? _self.isDefaultFree : isDefaultFree // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingPlan].
extension BillingPlanPatterns on BillingPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingPlan value)  $default,){
final _that = this;
switch (_that) {
case _BillingPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingPlan value)?  $default,){
final _that = this;
switch (_that) {
case _BillingPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'display_name')  String displayName,  String description,  String currency, @JsonKey(name: 'monthly_price_cents')  int monthlyPriceCents, @JsonKey(name: 'yearly_price_cents')  int? yearlyPriceCents, @JsonKey(name: 'pricing_overrides')  Map<String, BillingPlanPriceOverride> pricingOverrides, @JsonKey(name: 'gateway_price_map')  Map<String, String> gatewayPriceMap, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'max_free_orgs')  int? maxFreeOrgs, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes,  List<String> features, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'is_default_free')  bool isDefaultFree, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingPlan() when $default != null:
return $default(_that.planId,_that.subjectType,_that.displayName,_that.description,_that.currency,_that.monthlyPriceCents,_that.yearlyPriceCents,_that.pricingOverrides,_that.gatewayPriceMap,_that.dailyAiLimit,_that.maxTeamMembers,_that.maxOrgSeats,_that.maxFreeOrgs,_that.maxAttachmentBytes,_that.maxStorageBytes,_that.features,_that.isActive,_that.isDefaultFree,_that.sortOrder,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'display_name')  String displayName,  String description,  String currency, @JsonKey(name: 'monthly_price_cents')  int monthlyPriceCents, @JsonKey(name: 'yearly_price_cents')  int? yearlyPriceCents, @JsonKey(name: 'pricing_overrides')  Map<String, BillingPlanPriceOverride> pricingOverrides, @JsonKey(name: 'gateway_price_map')  Map<String, String> gatewayPriceMap, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'max_free_orgs')  int? maxFreeOrgs, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes,  List<String> features, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'is_default_free')  bool isDefaultFree, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _BillingPlan():
return $default(_that.planId,_that.subjectType,_that.displayName,_that.description,_that.currency,_that.monthlyPriceCents,_that.yearlyPriceCents,_that.pricingOverrides,_that.gatewayPriceMap,_that.dailyAiLimit,_that.maxTeamMembers,_that.maxOrgSeats,_that.maxFreeOrgs,_that.maxAttachmentBytes,_that.maxStorageBytes,_that.features,_that.isActive,_that.isDefaultFree,_that.sortOrder,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'display_name')  String displayName,  String description,  String currency, @JsonKey(name: 'monthly_price_cents')  int monthlyPriceCents, @JsonKey(name: 'yearly_price_cents')  int? yearlyPriceCents, @JsonKey(name: 'pricing_overrides')  Map<String, BillingPlanPriceOverride> pricingOverrides, @JsonKey(name: 'gateway_price_map')  Map<String, String> gatewayPriceMap, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'max_free_orgs')  int? maxFreeOrgs, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes,  List<String> features, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'is_default_free')  bool isDefaultFree, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _BillingPlan() when $default != null:
return $default(_that.planId,_that.subjectType,_that.displayName,_that.description,_that.currency,_that.monthlyPriceCents,_that.yearlyPriceCents,_that.pricingOverrides,_that.gatewayPriceMap,_that.dailyAiLimit,_that.maxTeamMembers,_that.maxOrgSeats,_that.maxFreeOrgs,_that.maxAttachmentBytes,_that.maxStorageBytes,_that.features,_that.isActive,_that.isDefaultFree,_that.sortOrder,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingPlan implements BillingPlan {
  const _BillingPlan({@JsonKey(name: 'plan_id') required this.planId, @JsonKey(name: 'subject_type') this.subjectType = 'user', @JsonKey(name: 'display_name') required this.displayName, this.description = '', this.currency = 'CNY', @JsonKey(name: 'monthly_price_cents') this.monthlyPriceCents = 0, @JsonKey(name: 'yearly_price_cents') this.yearlyPriceCents, @JsonKey(name: 'pricing_overrides')  Map<String, BillingPlanPriceOverride> pricingOverrides = const <String, BillingPlanPriceOverride>{}, @JsonKey(name: 'gateway_price_map')  Map<String, String> gatewayPriceMap = const <String, String>{}, @JsonKey(name: 'daily_ai_limit') this.dailyAiLimit, @JsonKey(name: 'max_team_members') this.maxTeamMembers, @JsonKey(name: 'max_org_seats') this.maxOrgSeats, @JsonKey(name: 'max_free_orgs') this.maxFreeOrgs, @JsonKey(name: 'max_attachment_bytes') this.maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes') this.maxStorageBytes,  List<String> features = const <String>[], @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'is_default_free') this.isDefaultFree = false, @JsonKey(name: 'sort_order') this.sortOrder = 50, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _pricingOverrides = pricingOverrides,_gatewayPriceMap = gatewayPriceMap,_features = features;
  factory _BillingPlan.fromJson(Map<String, dynamic> json) => _$BillingPlanFromJson(json);

@override@JsonKey(name: 'plan_id') final  String planId;
@override@JsonKey(name: 'subject_type') final  String subjectType;
@override@JsonKey(name: 'display_name') final  String displayName;
@override@JsonKey() final  String description;
@override@JsonKey() final  String currency;
@override@JsonKey(name: 'monthly_price_cents') final  int monthlyPriceCents;
@override@JsonKey(name: 'yearly_price_cents') final  int? yearlyPriceCents;
 final  Map<String, BillingPlanPriceOverride> _pricingOverrides;
@override@JsonKey(name: 'pricing_overrides') Map<String, BillingPlanPriceOverride> get pricingOverrides {
  if (_pricingOverrides is EqualUnmodifiableMapView) return _pricingOverrides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pricingOverrides);
}

 final  Map<String, String> _gatewayPriceMap;
@override@JsonKey(name: 'gateway_price_map') Map<String, String> get gatewayPriceMap {
  if (_gatewayPriceMap is EqualUnmodifiableMapView) return _gatewayPriceMap;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_gatewayPriceMap);
}

@override@JsonKey(name: 'daily_ai_limit') final  int? dailyAiLimit;
@override@JsonKey(name: 'max_team_members') final  int? maxTeamMembers;
@override@JsonKey(name: 'max_org_seats') final  int? maxOrgSeats;
@override@JsonKey(name: 'max_free_orgs') final  int? maxFreeOrgs;
@override@JsonKey(name: 'max_attachment_bytes') final  int? maxAttachmentBytes;
@override@JsonKey(name: 'max_storage_bytes') final  int? maxStorageBytes;
 final  List<String> _features;
@override@JsonKey() List<String> get features {
  if (_features is EqualUnmodifiableListView) return _features;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_features);
}

@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'is_default_free') final  bool isDefaultFree;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of BillingPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingPlanCopyWith<_BillingPlan> get copyWith => __$BillingPlanCopyWithImpl<_BillingPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingPlan&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.subjectType, subjectType) || other.subjectType == subjectType)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.description, description) || other.description == description)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.monthlyPriceCents, monthlyPriceCents) || other.monthlyPriceCents == monthlyPriceCents)&&(identical(other.yearlyPriceCents, yearlyPriceCents) || other.yearlyPriceCents == yearlyPriceCents)&&const DeepCollectionEquality().equals(other.pricingOverrides, _pricingOverrides)&&const DeepCollectionEquality().equals(other.gatewayPriceMap, _gatewayPriceMap)&&(identical(other.dailyAiLimit, dailyAiLimit) || other.dailyAiLimit == dailyAiLimit)&&(identical(other.maxTeamMembers, maxTeamMembers) || other.maxTeamMembers == maxTeamMembers)&&(identical(other.maxOrgSeats, maxOrgSeats) || other.maxOrgSeats == maxOrgSeats)&&(identical(other.maxFreeOrgs, maxFreeOrgs) || other.maxFreeOrgs == maxFreeOrgs)&&(identical(other.maxAttachmentBytes, maxAttachmentBytes) || other.maxAttachmentBytes == maxAttachmentBytes)&&(identical(other.maxStorageBytes, maxStorageBytes) || other.maxStorageBytes == maxStorageBytes)&&const DeepCollectionEquality().equals(other.features, _features)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isDefaultFree, isDefaultFree) || other.isDefaultFree == isDefaultFree)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,planId,subjectType,displayName,description,currency,monthlyPriceCents,yearlyPriceCents,const DeepCollectionEquality().hash(_pricingOverrides),const DeepCollectionEquality().hash(_gatewayPriceMap),dailyAiLimit,maxTeamMembers,maxOrgSeats,maxFreeOrgs,maxAttachmentBytes,maxStorageBytes,const DeepCollectionEquality().hash(_features),isActive,isDefaultFree,sortOrder,createdAt,updatedAt]);
}

@override
String toString() {
    return 'BillingPlan(planId: $planId, subjectType: $subjectType, displayName: $displayName, description: $description, currency: $currency, monthlyPriceCents: $monthlyPriceCents, yearlyPriceCents: $yearlyPriceCents, pricingOverrides: $pricingOverrides, gatewayPriceMap: $gatewayPriceMap, dailyAiLimit: $dailyAiLimit, maxTeamMembers: $maxTeamMembers, maxOrgSeats: $maxOrgSeats, maxFreeOrgs: $maxFreeOrgs, maxAttachmentBytes: $maxAttachmentBytes, maxStorageBytes: $maxStorageBytes, features: $features, isActive: $isActive, isDefaultFree: $isDefaultFree, sortOrder: $sortOrder, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$BillingPlanCopyWith<$Res> implements $BillingPlanCopyWith<$Res> {
  factory _$BillingPlanCopyWith(_BillingPlan value, $Res Function(_BillingPlan) _then) = __$BillingPlanCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'plan_id') String planId,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'display_name') String displayName, String description, String currency,@JsonKey(name: 'monthly_price_cents') int monthlyPriceCents,@JsonKey(name: 'yearly_price_cents') int? yearlyPriceCents,@JsonKey(name: 'pricing_overrides') Map<String, BillingPlanPriceOverride> pricingOverrides,@JsonKey(name: 'gateway_price_map') Map<String, String> gatewayPriceMap,@JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,@JsonKey(name: 'max_team_members') int? maxTeamMembers,@JsonKey(name: 'max_org_seats') int? maxOrgSeats,@JsonKey(name: 'max_free_orgs') int? maxFreeOrgs,@JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,@JsonKey(name: 'max_storage_bytes') int? maxStorageBytes, List<String> features,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'is_default_free') bool isDefaultFree,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$BillingPlanCopyWithImpl<$Res>
    implements _$BillingPlanCopyWith<$Res> {
  __$BillingPlanCopyWithImpl(this._self, this._then);

  final _BillingPlan _self;
  final $Res Function(_BillingPlan) _then;

/// Create a copy of BillingPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planId = null,Object? subjectType = null,Object? displayName = null,Object? description = null,Object? currency = null,Object? monthlyPriceCents = null,Object? yearlyPriceCents = freezed,Object? pricingOverrides = null,Object? gatewayPriceMap = null,Object? dailyAiLimit = freezed,Object? maxTeamMembers = freezed,Object? maxOrgSeats = freezed,Object? maxFreeOrgs = freezed,Object? maxAttachmentBytes = freezed,Object? maxStorageBytes = freezed,Object? features = null,Object? isActive = null,Object? isDefaultFree = null,Object? sortOrder = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_BillingPlan(
planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,monthlyPriceCents: null == monthlyPriceCents ? _self.monthlyPriceCents : monthlyPriceCents // ignore: cast_nullable_to_non_nullable
as int,yearlyPriceCents: freezed == yearlyPriceCents ? _self.yearlyPriceCents : yearlyPriceCents // ignore: cast_nullable_to_non_nullable
as int?,pricingOverrides: null == pricingOverrides ? _self._pricingOverrides : pricingOverrides // ignore: cast_nullable_to_non_nullable
as Map<String, BillingPlanPriceOverride>,gatewayPriceMap: null == gatewayPriceMap ? _self._gatewayPriceMap : gatewayPriceMap // ignore: cast_nullable_to_non_nullable
as Map<String, String>,dailyAiLimit: freezed == dailyAiLimit ? _self.dailyAiLimit : dailyAiLimit // ignore: cast_nullable_to_non_nullable
as int?,maxTeamMembers: freezed == maxTeamMembers ? _self.maxTeamMembers : maxTeamMembers // ignore: cast_nullable_to_non_nullable
as int?,maxOrgSeats: freezed == maxOrgSeats ? _self.maxOrgSeats : maxOrgSeats // ignore: cast_nullable_to_non_nullable
as int?,maxFreeOrgs: freezed == maxFreeOrgs ? _self.maxFreeOrgs : maxFreeOrgs // ignore: cast_nullable_to_non_nullable
as int?,maxAttachmentBytes: freezed == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int?,maxStorageBytes: freezed == maxStorageBytes ? _self.maxStorageBytes : maxStorageBytes // ignore: cast_nullable_to_non_nullable
as int?,features: null == features ? _self._features : features // ignore: cast_nullable_to_non_nullable
as List<String>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isDefaultFree: null == isDefaultFree ? _self.isDefaultFree : isDefaultFree // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$BillingEntitlementSummary {

@JsonKey(name: 'subject_type') String get subjectType;@JsonKey(name: 'subject_id') String get subjectId;@JsonKey(name: 'plan_id') String? get planId;@JsonKey(name: 'plan_name') String? get planName;@JsonKey(name: 'subscription_status') String get subscriptionStatus;@JsonKey(name: 'daily_ai_limit') int? get dailyAiLimit;@JsonKey(name: 'used_ai_today') int get usedAiToday;@JsonKey(name: 'remaining_ai_today') int? get remainingAiToday;@JsonKey(name: 'unlimited_reason') String? get unlimitedReason;@JsonKey(name: 'max_team_members') int? get maxTeamMembers;@JsonKey(name: 'max_owned_scope_members') int get maxOwnedScopeMembers;@JsonKey(name: 'max_org_seats') int? get maxOrgSeats;@JsonKey(name: 'max_free_orgs') int? get maxFreeOrgs;@JsonKey(name: 'owned_orgs_count') int? get ownedOrgsCount;@JsonKey(name: 'free_orgs_count') int? get freeOrgsCount;@JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats) int get seatCount;@JsonKey(name: 'max_attachment_bytes') int? get maxAttachmentBytes;@JsonKey(name: 'max_storage_bytes') int? get maxStorageBytes;@JsonKey(name: 'used_storage_bytes') int get usedStorageBytes;
/// Create a copy of BillingEntitlementSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingEntitlementSummaryCopyWith<BillingEntitlementSummary> get copyWith => _$BillingEntitlementSummaryCopyWithImpl<BillingEntitlementSummary>(this as BillingEntitlementSummary, _$identity);

  /// Serializes this BillingEntitlementSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingEntitlementSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingEntitlementSummary&&(identical(other.subjectType, _this.subjectType) || other.subjectType == _this.subjectType)&&(identical(other.subjectId, _this.subjectId) || other.subjectId == _this.subjectId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.subscriptionStatus, _this.subscriptionStatus) || other.subscriptionStatus == _this.subscriptionStatus)&&(identical(other.dailyAiLimit, _this.dailyAiLimit) || other.dailyAiLimit == _this.dailyAiLimit)&&(identical(other.usedAiToday, _this.usedAiToday) || other.usedAiToday == _this.usedAiToday)&&(identical(other.remainingAiToday, _this.remainingAiToday) || other.remainingAiToday == _this.remainingAiToday)&&(identical(other.unlimitedReason, _this.unlimitedReason) || other.unlimitedReason == _this.unlimitedReason)&&(identical(other.maxTeamMembers, _this.maxTeamMembers) || other.maxTeamMembers == _this.maxTeamMembers)&&(identical(other.maxOwnedScopeMembers, _this.maxOwnedScopeMembers) || other.maxOwnedScopeMembers == _this.maxOwnedScopeMembers)&&(identical(other.maxOrgSeats, _this.maxOrgSeats) || other.maxOrgSeats == _this.maxOrgSeats)&&(identical(other.maxFreeOrgs, _this.maxFreeOrgs) || other.maxFreeOrgs == _this.maxFreeOrgs)&&(identical(other.ownedOrgsCount, _this.ownedOrgsCount) || other.ownedOrgsCount == _this.ownedOrgsCount)&&(identical(other.freeOrgsCount, _this.freeOrgsCount) || other.freeOrgsCount == _this.freeOrgsCount)&&(identical(other.seatCount, _this.seatCount) || other.seatCount == _this.seatCount)&&(identical(other.maxAttachmentBytes, _this.maxAttachmentBytes) || other.maxAttachmentBytes == _this.maxAttachmentBytes)&&(identical(other.maxStorageBytes, _this.maxStorageBytes) || other.maxStorageBytes == _this.maxStorageBytes)&&(identical(other.usedStorageBytes, _this.usedStorageBytes) || other.usedStorageBytes == _this.usedStorageBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingEntitlementSummary;
  return Object.hashAll([runtimeType,_this.subjectType,_this.subjectId,_this.planId,_this.planName,_this.subscriptionStatus,_this.dailyAiLimit,_this.usedAiToday,_this.remainingAiToday,_this.unlimitedReason,_this.maxTeamMembers,_this.maxOwnedScopeMembers,_this.maxOrgSeats,_this.maxFreeOrgs,_this.ownedOrgsCount,_this.freeOrgsCount,_this.seatCount,_this.maxAttachmentBytes,_this.maxStorageBytes,_this.usedStorageBytes]);
}

@override
String toString() {
  final _this = this as BillingEntitlementSummary;
  return 'BillingEntitlementSummary(subjectType: ${_this.subjectType}, subjectId: ${_this.subjectId}, planId: ${_this.planId}, planName: ${_this.planName}, subscriptionStatus: ${_this.subscriptionStatus}, dailyAiLimit: ${_this.dailyAiLimit}, usedAiToday: ${_this.usedAiToday}, remainingAiToday: ${_this.remainingAiToday}, unlimitedReason: ${_this.unlimitedReason}, maxTeamMembers: ${_this.maxTeamMembers}, maxOwnedScopeMembers: ${_this.maxOwnedScopeMembers}, maxOrgSeats: ${_this.maxOrgSeats}, maxFreeOrgs: ${_this.maxFreeOrgs}, ownedOrgsCount: ${_this.ownedOrgsCount}, freeOrgsCount: ${_this.freeOrgsCount}, seatCount: ${_this.seatCount}, maxAttachmentBytes: ${_this.maxAttachmentBytes}, maxStorageBytes: ${_this.maxStorageBytes}, usedStorageBytes: ${_this.usedStorageBytes})';
}


}

/// @nodoc
abstract mixin class $BillingEntitlementSummaryCopyWith<$Res>  {
  factory $BillingEntitlementSummaryCopyWith(BillingEntitlementSummary value, $Res Function(BillingEntitlementSummary) _then) = _$BillingEntitlementSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'subscription_status') String subscriptionStatus,@JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,@JsonKey(name: 'used_ai_today') int usedAiToday,@JsonKey(name: 'remaining_ai_today') int? remainingAiToday,@JsonKey(name: 'unlimited_reason') String? unlimitedReason,@JsonKey(name: 'max_team_members') int? maxTeamMembers,@JsonKey(name: 'max_owned_scope_members') int maxOwnedScopeMembers,@JsonKey(name: 'max_org_seats') int? maxOrgSeats,@JsonKey(name: 'max_free_orgs') int? maxFreeOrgs,@JsonKey(name: 'owned_orgs_count') int? ownedOrgsCount,@JsonKey(name: 'free_orgs_count') int? freeOrgsCount,@JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats) int seatCount,@JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,@JsonKey(name: 'max_storage_bytes') int? maxStorageBytes,@JsonKey(name: 'used_storage_bytes') int usedStorageBytes
});




}
/// @nodoc
class _$BillingEntitlementSummaryCopyWithImpl<$Res>
    implements $BillingEntitlementSummaryCopyWith<$Res> {
  _$BillingEntitlementSummaryCopyWithImpl(this._self, this._then);

  final BillingEntitlementSummary _self;
  final $Res Function(BillingEntitlementSummary) _then;

/// Create a copy of BillingEntitlementSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subjectType = null,Object? subjectId = null,Object? planId = freezed,Object? planName = freezed,Object? subscriptionStatus = null,Object? dailyAiLimit = freezed,Object? usedAiToday = null,Object? remainingAiToday = freezed,Object? unlimitedReason = freezed,Object? maxTeamMembers = freezed,Object? maxOwnedScopeMembers = null,Object? maxOrgSeats = freezed,Object? maxFreeOrgs = freezed,Object? ownedOrgsCount = freezed,Object? freeOrgsCount = freezed,Object? seatCount = null,Object? maxAttachmentBytes = freezed,Object? maxStorageBytes = freezed,Object? usedStorageBytes = null,}) {
  return _then(BillingEntitlementSummary(
subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,subscriptionStatus: null == subscriptionStatus ? _self.subscriptionStatus : subscriptionStatus // ignore: cast_nullable_to_non_nullable
as String,dailyAiLimit: freezed == dailyAiLimit ? _self.dailyAiLimit : dailyAiLimit // ignore: cast_nullable_to_non_nullable
as int?,usedAiToday: null == usedAiToday ? _self.usedAiToday : usedAiToday // ignore: cast_nullable_to_non_nullable
as int,remainingAiToday: freezed == remainingAiToday ? _self.remainingAiToday : remainingAiToday // ignore: cast_nullable_to_non_nullable
as int?,unlimitedReason: freezed == unlimitedReason ? _self.unlimitedReason : unlimitedReason // ignore: cast_nullable_to_non_nullable
as String?,maxTeamMembers: freezed == maxTeamMembers ? _self.maxTeamMembers : maxTeamMembers // ignore: cast_nullable_to_non_nullable
as int?,maxOwnedScopeMembers: null == maxOwnedScopeMembers ? _self.maxOwnedScopeMembers : maxOwnedScopeMembers // ignore: cast_nullable_to_non_nullable
as int,maxOrgSeats: freezed == maxOrgSeats ? _self.maxOrgSeats : maxOrgSeats // ignore: cast_nullable_to_non_nullable
as int?,maxFreeOrgs: freezed == maxFreeOrgs ? _self.maxFreeOrgs : maxFreeOrgs // ignore: cast_nullable_to_non_nullable
as int?,ownedOrgsCount: freezed == ownedOrgsCount ? _self.ownedOrgsCount : ownedOrgsCount // ignore: cast_nullable_to_non_nullable
as int?,freeOrgsCount: freezed == freeOrgsCount ? _self.freeOrgsCount : freeOrgsCount // ignore: cast_nullable_to_non_nullable
as int?,seatCount: null == seatCount ? _self.seatCount : seatCount // ignore: cast_nullable_to_non_nullable
as int,maxAttachmentBytes: freezed == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int?,maxStorageBytes: freezed == maxStorageBytes ? _self.maxStorageBytes : maxStorageBytes // ignore: cast_nullable_to_non_nullable
as int?,usedStorageBytes: null == usedStorageBytes ? _self.usedStorageBytes : usedStorageBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingEntitlementSummary].
extension BillingEntitlementSummaryPatterns on BillingEntitlementSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingEntitlementSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingEntitlementSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingEntitlementSummary value)  $default,){
final _that = this;
switch (_that) {
case _BillingEntitlementSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingEntitlementSummary value)?  $default,){
final _that = this;
switch (_that) {
case _BillingEntitlementSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'subscription_status')  String subscriptionStatus, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'used_ai_today')  int usedAiToday, @JsonKey(name: 'remaining_ai_today')  int? remainingAiToday, @JsonKey(name: 'unlimited_reason')  String? unlimitedReason, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'max_owned_scope_members')  int maxOwnedScopeMembers, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'max_free_orgs')  int? maxFreeOrgs, @JsonKey(name: 'owned_orgs_count')  int? ownedOrgsCount, @JsonKey(name: 'free_orgs_count')  int? freeOrgsCount, @JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats)  int seatCount, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes, @JsonKey(name: 'used_storage_bytes')  int usedStorageBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingEntitlementSummary() when $default != null:
return $default(_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.subscriptionStatus,_that.dailyAiLimit,_that.usedAiToday,_that.remainingAiToday,_that.unlimitedReason,_that.maxTeamMembers,_that.maxOwnedScopeMembers,_that.maxOrgSeats,_that.maxFreeOrgs,_that.ownedOrgsCount,_that.freeOrgsCount,_that.seatCount,_that.maxAttachmentBytes,_that.maxStorageBytes,_that.usedStorageBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'subscription_status')  String subscriptionStatus, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'used_ai_today')  int usedAiToday, @JsonKey(name: 'remaining_ai_today')  int? remainingAiToday, @JsonKey(name: 'unlimited_reason')  String? unlimitedReason, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'max_owned_scope_members')  int maxOwnedScopeMembers, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'max_free_orgs')  int? maxFreeOrgs, @JsonKey(name: 'owned_orgs_count')  int? ownedOrgsCount, @JsonKey(name: 'free_orgs_count')  int? freeOrgsCount, @JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats)  int seatCount, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes, @JsonKey(name: 'used_storage_bytes')  int usedStorageBytes)  $default,) {final _that = this;
switch (_that) {
case _BillingEntitlementSummary():
return $default(_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.subscriptionStatus,_that.dailyAiLimit,_that.usedAiToday,_that.remainingAiToday,_that.unlimitedReason,_that.maxTeamMembers,_that.maxOwnedScopeMembers,_that.maxOrgSeats,_that.maxFreeOrgs,_that.ownedOrgsCount,_that.freeOrgsCount,_that.seatCount,_that.maxAttachmentBytes,_that.maxStorageBytes,_that.usedStorageBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'subscription_status')  String subscriptionStatus, @JsonKey(name: 'daily_ai_limit')  int? dailyAiLimit, @JsonKey(name: 'used_ai_today')  int usedAiToday, @JsonKey(name: 'remaining_ai_today')  int? remainingAiToday, @JsonKey(name: 'unlimited_reason')  String? unlimitedReason, @JsonKey(name: 'max_team_members')  int? maxTeamMembers, @JsonKey(name: 'max_owned_scope_members')  int maxOwnedScopeMembers, @JsonKey(name: 'max_org_seats')  int? maxOrgSeats, @JsonKey(name: 'max_free_orgs')  int? maxFreeOrgs, @JsonKey(name: 'owned_orgs_count')  int? ownedOrgsCount, @JsonKey(name: 'free_orgs_count')  int? freeOrgsCount, @JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats)  int seatCount, @JsonKey(name: 'max_attachment_bytes')  int? maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes')  int? maxStorageBytes, @JsonKey(name: 'used_storage_bytes')  int usedStorageBytes)?  $default,) {final _that = this;
switch (_that) {
case _BillingEntitlementSummary() when $default != null:
return $default(_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.subscriptionStatus,_that.dailyAiLimit,_that.usedAiToday,_that.remainingAiToday,_that.unlimitedReason,_that.maxTeamMembers,_that.maxOwnedScopeMembers,_that.maxOrgSeats,_that.maxFreeOrgs,_that.ownedOrgsCount,_that.freeOrgsCount,_that.seatCount,_that.maxAttachmentBytes,_that.maxStorageBytes,_that.usedStorageBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingEntitlementSummary implements BillingEntitlementSummary {
  const _BillingEntitlementSummary({@JsonKey(name: 'subject_type') this.subjectType = 'user', @JsonKey(name: 'subject_id') this.subjectId = '', @JsonKey(name: 'plan_id') this.planId, @JsonKey(name: 'plan_name') this.planName, @JsonKey(name: 'subscription_status') this.subscriptionStatus = 'free', @JsonKey(name: 'daily_ai_limit') this.dailyAiLimit, @JsonKey(name: 'used_ai_today') this.usedAiToday = 0, @JsonKey(name: 'remaining_ai_today') this.remainingAiToday, @JsonKey(name: 'unlimited_reason') this.unlimitedReason, @JsonKey(name: 'max_team_members') this.maxTeamMembers, @JsonKey(name: 'max_owned_scope_members') this.maxOwnedScopeMembers = 0, @JsonKey(name: 'max_org_seats') this.maxOrgSeats, @JsonKey(name: 'max_free_orgs') this.maxFreeOrgs, @JsonKey(name: 'owned_orgs_count') this.ownedOrgsCount, @JsonKey(name: 'free_orgs_count') this.freeOrgsCount, @JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats) this.seatCount = 0, @JsonKey(name: 'max_attachment_bytes') this.maxAttachmentBytes, @JsonKey(name: 'max_storage_bytes') this.maxStorageBytes, @JsonKey(name: 'used_storage_bytes') this.usedStorageBytes = 0});
  factory _BillingEntitlementSummary.fromJson(Map<String, dynamic> json) => _$BillingEntitlementSummaryFromJson(json);

@override@JsonKey(name: 'subject_type') final  String subjectType;
@override@JsonKey(name: 'subject_id') final  String subjectId;
@override@JsonKey(name: 'plan_id') final  String? planId;
@override@JsonKey(name: 'plan_name') final  String? planName;
@override@JsonKey(name: 'subscription_status') final  String subscriptionStatus;
@override@JsonKey(name: 'daily_ai_limit') final  int? dailyAiLimit;
@override@JsonKey(name: 'used_ai_today') final  int usedAiToday;
@override@JsonKey(name: 'remaining_ai_today') final  int? remainingAiToday;
@override@JsonKey(name: 'unlimited_reason') final  String? unlimitedReason;
@override@JsonKey(name: 'max_team_members') final  int? maxTeamMembers;
@override@JsonKey(name: 'max_owned_scope_members') final  int maxOwnedScopeMembers;
@override@JsonKey(name: 'max_org_seats') final  int? maxOrgSeats;
@override@JsonKey(name: 'max_free_orgs') final  int? maxFreeOrgs;
@override@JsonKey(name: 'owned_orgs_count') final  int? ownedOrgsCount;
@override@JsonKey(name: 'free_orgs_count') final  int? freeOrgsCount;
@override@JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats) final  int seatCount;
@override@JsonKey(name: 'max_attachment_bytes') final  int? maxAttachmentBytes;
@override@JsonKey(name: 'max_storage_bytes') final  int? maxStorageBytes;
@override@JsonKey(name: 'used_storage_bytes') final  int usedStorageBytes;

/// Create a copy of BillingEntitlementSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingEntitlementSummaryCopyWith<_BillingEntitlementSummary> get copyWith => __$BillingEntitlementSummaryCopyWithImpl<_BillingEntitlementSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingEntitlementSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingEntitlementSummary&&(identical(other.subjectType, subjectType) || other.subjectType == subjectType)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.subscriptionStatus, subscriptionStatus) || other.subscriptionStatus == subscriptionStatus)&&(identical(other.dailyAiLimit, dailyAiLimit) || other.dailyAiLimit == dailyAiLimit)&&(identical(other.usedAiToday, usedAiToday) || other.usedAiToday == usedAiToday)&&(identical(other.remainingAiToday, remainingAiToday) || other.remainingAiToday == remainingAiToday)&&(identical(other.unlimitedReason, unlimitedReason) || other.unlimitedReason == unlimitedReason)&&(identical(other.maxTeamMembers, maxTeamMembers) || other.maxTeamMembers == maxTeamMembers)&&(identical(other.maxOwnedScopeMembers, maxOwnedScopeMembers) || other.maxOwnedScopeMembers == maxOwnedScopeMembers)&&(identical(other.maxOrgSeats, maxOrgSeats) || other.maxOrgSeats == maxOrgSeats)&&(identical(other.maxFreeOrgs, maxFreeOrgs) || other.maxFreeOrgs == maxFreeOrgs)&&(identical(other.ownedOrgsCount, ownedOrgsCount) || other.ownedOrgsCount == ownedOrgsCount)&&(identical(other.freeOrgsCount, freeOrgsCount) || other.freeOrgsCount == freeOrgsCount)&&(identical(other.seatCount, seatCount) || other.seatCount == seatCount)&&(identical(other.maxAttachmentBytes, maxAttachmentBytes) || other.maxAttachmentBytes == maxAttachmentBytes)&&(identical(other.maxStorageBytes, maxStorageBytes) || other.maxStorageBytes == maxStorageBytes)&&(identical(other.usedStorageBytes, usedStorageBytes) || other.usedStorageBytes == usedStorageBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,subjectType,subjectId,planId,planName,subscriptionStatus,dailyAiLimit,usedAiToday,remainingAiToday,unlimitedReason,maxTeamMembers,maxOwnedScopeMembers,maxOrgSeats,maxFreeOrgs,ownedOrgsCount,freeOrgsCount,seatCount,maxAttachmentBytes,maxStorageBytes,usedStorageBytes]);
}

@override
String toString() {
    return 'BillingEntitlementSummary(subjectType: $subjectType, subjectId: $subjectId, planId: $planId, planName: $planName, subscriptionStatus: $subscriptionStatus, dailyAiLimit: $dailyAiLimit, usedAiToday: $usedAiToday, remainingAiToday: $remainingAiToday, unlimitedReason: $unlimitedReason, maxTeamMembers: $maxTeamMembers, maxOwnedScopeMembers: $maxOwnedScopeMembers, maxOrgSeats: $maxOrgSeats, maxFreeOrgs: $maxFreeOrgs, ownedOrgsCount: $ownedOrgsCount, freeOrgsCount: $freeOrgsCount, seatCount: $seatCount, maxAttachmentBytes: $maxAttachmentBytes, maxStorageBytes: $maxStorageBytes, usedStorageBytes: $usedStorageBytes)';
}


}

/// @nodoc
abstract mixin class _$BillingEntitlementSummaryCopyWith<$Res> implements $BillingEntitlementSummaryCopyWith<$Res> {
  factory _$BillingEntitlementSummaryCopyWith(_BillingEntitlementSummary value, $Res Function(_BillingEntitlementSummary) _then) = __$BillingEntitlementSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'subscription_status') String subscriptionStatus,@JsonKey(name: 'daily_ai_limit') int? dailyAiLimit,@JsonKey(name: 'used_ai_today') int usedAiToday,@JsonKey(name: 'remaining_ai_today') int? remainingAiToday,@JsonKey(name: 'unlimited_reason') String? unlimitedReason,@JsonKey(name: 'max_team_members') int? maxTeamMembers,@JsonKey(name: 'max_owned_scope_members') int maxOwnedScopeMembers,@JsonKey(name: 'max_org_seats') int? maxOrgSeats,@JsonKey(name: 'max_free_orgs') int? maxFreeOrgs,@JsonKey(name: 'owned_orgs_count') int? ownedOrgsCount,@JsonKey(name: 'free_orgs_count') int? freeOrgsCount,@JsonKey(name: 'occupied_org_seats', readValue: _readOccupiedOrgSeats) int seatCount,@JsonKey(name: 'max_attachment_bytes') int? maxAttachmentBytes,@JsonKey(name: 'max_storage_bytes') int? maxStorageBytes,@JsonKey(name: 'used_storage_bytes') int usedStorageBytes
});




}
/// @nodoc
class __$BillingEntitlementSummaryCopyWithImpl<$Res>
    implements _$BillingEntitlementSummaryCopyWith<$Res> {
  __$BillingEntitlementSummaryCopyWithImpl(this._self, this._then);

  final _BillingEntitlementSummary _self;
  final $Res Function(_BillingEntitlementSummary) _then;

/// Create a copy of BillingEntitlementSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subjectType = null,Object? subjectId = null,Object? planId = freezed,Object? planName = freezed,Object? subscriptionStatus = null,Object? dailyAiLimit = freezed,Object? usedAiToday = null,Object? remainingAiToday = freezed,Object? unlimitedReason = freezed,Object? maxTeamMembers = freezed,Object? maxOwnedScopeMembers = null,Object? maxOrgSeats = freezed,Object? maxFreeOrgs = freezed,Object? ownedOrgsCount = freezed,Object? freeOrgsCount = freezed,Object? seatCount = null,Object? maxAttachmentBytes = freezed,Object? maxStorageBytes = freezed,Object? usedStorageBytes = null,}) {
  return _then(_BillingEntitlementSummary(
subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,subscriptionStatus: null == subscriptionStatus ? _self.subscriptionStatus : subscriptionStatus // ignore: cast_nullable_to_non_nullable
as String,dailyAiLimit: freezed == dailyAiLimit ? _self.dailyAiLimit : dailyAiLimit // ignore: cast_nullable_to_non_nullable
as int?,usedAiToday: null == usedAiToday ? _self.usedAiToday : usedAiToday // ignore: cast_nullable_to_non_nullable
as int,remainingAiToday: freezed == remainingAiToday ? _self.remainingAiToday : remainingAiToday // ignore: cast_nullable_to_non_nullable
as int?,unlimitedReason: freezed == unlimitedReason ? _self.unlimitedReason : unlimitedReason // ignore: cast_nullable_to_non_nullable
as String?,maxTeamMembers: freezed == maxTeamMembers ? _self.maxTeamMembers : maxTeamMembers // ignore: cast_nullable_to_non_nullable
as int?,maxOwnedScopeMembers: null == maxOwnedScopeMembers ? _self.maxOwnedScopeMembers : maxOwnedScopeMembers // ignore: cast_nullable_to_non_nullable
as int,maxOrgSeats: freezed == maxOrgSeats ? _self.maxOrgSeats : maxOrgSeats // ignore: cast_nullable_to_non_nullable
as int?,maxFreeOrgs: freezed == maxFreeOrgs ? _self.maxFreeOrgs : maxFreeOrgs // ignore: cast_nullable_to_non_nullable
as int?,ownedOrgsCount: freezed == ownedOrgsCount ? _self.ownedOrgsCount : ownedOrgsCount // ignore: cast_nullable_to_non_nullable
as int?,freeOrgsCount: freezed == freeOrgsCount ? _self.freeOrgsCount : freeOrgsCount // ignore: cast_nullable_to_non_nullable
as int?,seatCount: null == seatCount ? _self.seatCount : seatCount // ignore: cast_nullable_to_non_nullable
as int,maxAttachmentBytes: freezed == maxAttachmentBytes ? _self.maxAttachmentBytes : maxAttachmentBytes // ignore: cast_nullable_to_non_nullable
as int?,maxStorageBytes: freezed == maxStorageBytes ? _self.maxStorageBytes : maxStorageBytes // ignore: cast_nullable_to_non_nullable
as int?,usedStorageBytes: null == usedStorageBytes ? _self.usedStorageBytes : usedStorageBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$BillingSubscriptionSummary {

@JsonKey(name: 'subscription_id') String? get subscriptionId;@JsonKey(name: 'subject_type') String get subjectType;@JsonKey(name: 'subject_id') String get subjectId;@JsonKey(name: 'plan_id') String? get planId;@JsonKey(name: 'plan_name') String? get planName;@JsonKey(name: 'billing_cycle') String get billingCycle; String get status;@JsonKey(name: 'channel_id') String get channelId;@JsonKey(name: 'external_subscription_active') bool get externalSubscriptionActive;@JsonKey(name: 'current_period_start') DateTime? get currentPeriodStart;@JsonKey(name: 'current_period_end') DateTime? get currentPeriodEnd;@JsonKey(name: 'cancel_at_period_end') bool get cancelAtPeriodEnd;
/// Create a copy of BillingSubscriptionSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingSubscriptionSummaryCopyWith<BillingSubscriptionSummary> get copyWith => _$BillingSubscriptionSummaryCopyWithImpl<BillingSubscriptionSummary>(this as BillingSubscriptionSummary, _$identity);

  /// Serializes this BillingSubscriptionSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingSubscriptionSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingSubscriptionSummary&&(identical(other.subscriptionId, _this.subscriptionId) || other.subscriptionId == _this.subscriptionId)&&(identical(other.subjectType, _this.subjectType) || other.subjectType == _this.subjectType)&&(identical(other.subjectId, _this.subjectId) || other.subjectId == _this.subjectId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.billingCycle, _this.billingCycle) || other.billingCycle == _this.billingCycle)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.channelId, _this.channelId) || other.channelId == _this.channelId)&&(identical(other.externalSubscriptionActive, _this.externalSubscriptionActive) || other.externalSubscriptionActive == _this.externalSubscriptionActive)&&(identical(other.currentPeriodStart, _this.currentPeriodStart) || other.currentPeriodStart == _this.currentPeriodStart)&&(identical(other.currentPeriodEnd, _this.currentPeriodEnd) || other.currentPeriodEnd == _this.currentPeriodEnd)&&(identical(other.cancelAtPeriodEnd, _this.cancelAtPeriodEnd) || other.cancelAtPeriodEnd == _this.cancelAtPeriodEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingSubscriptionSummary;
  return Object.hash(runtimeType,_this.subscriptionId,_this.subjectType,_this.subjectId,_this.planId,_this.planName,_this.billingCycle,_this.status,_this.channelId,_this.externalSubscriptionActive,_this.currentPeriodStart,_this.currentPeriodEnd,_this.cancelAtPeriodEnd);
}

@override
String toString() {
  final _this = this as BillingSubscriptionSummary;
  return 'BillingSubscriptionSummary(subscriptionId: ${_this.subscriptionId}, subjectType: ${_this.subjectType}, subjectId: ${_this.subjectId}, planId: ${_this.planId}, planName: ${_this.planName}, billingCycle: ${_this.billingCycle}, status: ${_this.status}, channelId: ${_this.channelId}, externalSubscriptionActive: ${_this.externalSubscriptionActive}, currentPeriodStart: ${_this.currentPeriodStart}, currentPeriodEnd: ${_this.currentPeriodEnd}, cancelAtPeriodEnd: ${_this.cancelAtPeriodEnd})';
}


}

/// @nodoc
abstract mixin class $BillingSubscriptionSummaryCopyWith<$Res>  {
  factory $BillingSubscriptionSummaryCopyWith(BillingSubscriptionSummary value, $Res Function(BillingSubscriptionSummary) _then) = _$BillingSubscriptionSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'subscription_id') String? subscriptionId,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'billing_cycle') String billingCycle, String status,@JsonKey(name: 'channel_id') String channelId,@JsonKey(name: 'external_subscription_active') bool externalSubscriptionActive,@JsonKey(name: 'current_period_start') DateTime? currentPeriodStart,@JsonKey(name: 'current_period_end') DateTime? currentPeriodEnd,@JsonKey(name: 'cancel_at_period_end') bool cancelAtPeriodEnd
});




}
/// @nodoc
class _$BillingSubscriptionSummaryCopyWithImpl<$Res>
    implements $BillingSubscriptionSummaryCopyWith<$Res> {
  _$BillingSubscriptionSummaryCopyWithImpl(this._self, this._then);

  final BillingSubscriptionSummary _self;
  final $Res Function(BillingSubscriptionSummary) _then;

/// Create a copy of BillingSubscriptionSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subscriptionId = freezed,Object? subjectType = null,Object? subjectId = null,Object? planId = freezed,Object? planName = freezed,Object? billingCycle = null,Object? status = null,Object? channelId = null,Object? externalSubscriptionActive = null,Object? currentPeriodStart = freezed,Object? currentPeriodEnd = freezed,Object? cancelAtPeriodEnd = null,}) {
  return _then(BillingSubscriptionSummary(
subscriptionId: freezed == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String?,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,externalSubscriptionActive: null == externalSubscriptionActive ? _self.externalSubscriptionActive : externalSubscriptionActive // ignore: cast_nullable_to_non_nullable
as bool,currentPeriodStart: freezed == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelAtPeriodEnd: null == cancelAtPeriodEnd ? _self.cancelAtPeriodEnd : cancelAtPeriodEnd // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingSubscriptionSummary].
extension BillingSubscriptionSummaryPatterns on BillingSubscriptionSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingSubscriptionSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingSubscriptionSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingSubscriptionSummary value)  $default,){
final _that = this;
switch (_that) {
case _BillingSubscriptionSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingSubscriptionSummary value)?  $default,){
final _that = this;
switch (_that) {
case _BillingSubscriptionSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'subscription_id')  String? subscriptionId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'billing_cycle')  String billingCycle,  String status, @JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'external_subscription_active')  bool externalSubscriptionActive, @JsonKey(name: 'current_period_start')  DateTime? currentPeriodStart, @JsonKey(name: 'current_period_end')  DateTime? currentPeriodEnd, @JsonKey(name: 'cancel_at_period_end')  bool cancelAtPeriodEnd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingSubscriptionSummary() when $default != null:
return $default(_that.subscriptionId,_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.billingCycle,_that.status,_that.channelId,_that.externalSubscriptionActive,_that.currentPeriodStart,_that.currentPeriodEnd,_that.cancelAtPeriodEnd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'subscription_id')  String? subscriptionId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'billing_cycle')  String billingCycle,  String status, @JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'external_subscription_active')  bool externalSubscriptionActive, @JsonKey(name: 'current_period_start')  DateTime? currentPeriodStart, @JsonKey(name: 'current_period_end')  DateTime? currentPeriodEnd, @JsonKey(name: 'cancel_at_period_end')  bool cancelAtPeriodEnd)  $default,) {final _that = this;
switch (_that) {
case _BillingSubscriptionSummary():
return $default(_that.subscriptionId,_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.billingCycle,_that.status,_that.channelId,_that.externalSubscriptionActive,_that.currentPeriodStart,_that.currentPeriodEnd,_that.cancelAtPeriodEnd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'subscription_id')  String? subscriptionId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String? planId, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'billing_cycle')  String billingCycle,  String status, @JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'external_subscription_active')  bool externalSubscriptionActive, @JsonKey(name: 'current_period_start')  DateTime? currentPeriodStart, @JsonKey(name: 'current_period_end')  DateTime? currentPeriodEnd, @JsonKey(name: 'cancel_at_period_end')  bool cancelAtPeriodEnd)?  $default,) {final _that = this;
switch (_that) {
case _BillingSubscriptionSummary() when $default != null:
return $default(_that.subscriptionId,_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.billingCycle,_that.status,_that.channelId,_that.externalSubscriptionActive,_that.currentPeriodStart,_that.currentPeriodEnd,_that.cancelAtPeriodEnd);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingSubscriptionSummary implements BillingSubscriptionSummary {
  const _BillingSubscriptionSummary({@JsonKey(name: 'subscription_id') this.subscriptionId, @JsonKey(name: 'subject_type') this.subjectType = 'user', @JsonKey(name: 'subject_id') this.subjectId = '', @JsonKey(name: 'plan_id') this.planId, @JsonKey(name: 'plan_name') this.planName, @JsonKey(name: 'billing_cycle') this.billingCycle = 'manual', this.status = 'free', @JsonKey(name: 'channel_id') this.channelId = '', @JsonKey(name: 'external_subscription_active') this.externalSubscriptionActive = false, @JsonKey(name: 'current_period_start') this.currentPeriodStart, @JsonKey(name: 'current_period_end') this.currentPeriodEnd, @JsonKey(name: 'cancel_at_period_end') this.cancelAtPeriodEnd = false});
  factory _BillingSubscriptionSummary.fromJson(Map<String, dynamic> json) => _$BillingSubscriptionSummaryFromJson(json);

@override@JsonKey(name: 'subscription_id') final  String? subscriptionId;
@override@JsonKey(name: 'subject_type') final  String subjectType;
@override@JsonKey(name: 'subject_id') final  String subjectId;
@override@JsonKey(name: 'plan_id') final  String? planId;
@override@JsonKey(name: 'plan_name') final  String? planName;
@override@JsonKey(name: 'billing_cycle') final  String billingCycle;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'channel_id') final  String channelId;
@override@JsonKey(name: 'external_subscription_active') final  bool externalSubscriptionActive;
@override@JsonKey(name: 'current_period_start') final  DateTime? currentPeriodStart;
@override@JsonKey(name: 'current_period_end') final  DateTime? currentPeriodEnd;
@override@JsonKey(name: 'cancel_at_period_end') final  bool cancelAtPeriodEnd;

/// Create a copy of BillingSubscriptionSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingSubscriptionSummaryCopyWith<_BillingSubscriptionSummary> get copyWith => __$BillingSubscriptionSummaryCopyWithImpl<_BillingSubscriptionSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingSubscriptionSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingSubscriptionSummary&&(identical(other.subscriptionId, subscriptionId) || other.subscriptionId == subscriptionId)&&(identical(other.subjectType, subjectType) || other.subjectType == subjectType)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.billingCycle, billingCycle) || other.billingCycle == billingCycle)&&(identical(other.status, status) || other.status == status)&&(identical(other.channelId, channelId) || other.channelId == channelId)&&(identical(other.externalSubscriptionActive, externalSubscriptionActive) || other.externalSubscriptionActive == externalSubscriptionActive)&&(identical(other.currentPeriodStart, currentPeriodStart) || other.currentPeriodStart == currentPeriodStart)&&(identical(other.currentPeriodEnd, currentPeriodEnd) || other.currentPeriodEnd == currentPeriodEnd)&&(identical(other.cancelAtPeriodEnd, cancelAtPeriodEnd) || other.cancelAtPeriodEnd == cancelAtPeriodEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,subscriptionId,subjectType,subjectId,planId,planName,billingCycle,status,channelId,externalSubscriptionActive,currentPeriodStart,currentPeriodEnd,cancelAtPeriodEnd);
}

@override
String toString() {
    return 'BillingSubscriptionSummary(subscriptionId: $subscriptionId, subjectType: $subjectType, subjectId: $subjectId, planId: $planId, planName: $planName, billingCycle: $billingCycle, status: $status, channelId: $channelId, externalSubscriptionActive: $externalSubscriptionActive, currentPeriodStart: $currentPeriodStart, currentPeriodEnd: $currentPeriodEnd, cancelAtPeriodEnd: $cancelAtPeriodEnd)';
}


}

/// @nodoc
abstract mixin class _$BillingSubscriptionSummaryCopyWith<$Res> implements $BillingSubscriptionSummaryCopyWith<$Res> {
  factory _$BillingSubscriptionSummaryCopyWith(_BillingSubscriptionSummary value, $Res Function(_BillingSubscriptionSummary) _then) = __$BillingSubscriptionSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'subscription_id') String? subscriptionId,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'plan_id') String? planId,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'billing_cycle') String billingCycle, String status,@JsonKey(name: 'channel_id') String channelId,@JsonKey(name: 'external_subscription_active') bool externalSubscriptionActive,@JsonKey(name: 'current_period_start') DateTime? currentPeriodStart,@JsonKey(name: 'current_period_end') DateTime? currentPeriodEnd,@JsonKey(name: 'cancel_at_period_end') bool cancelAtPeriodEnd
});




}
/// @nodoc
class __$BillingSubscriptionSummaryCopyWithImpl<$Res>
    implements _$BillingSubscriptionSummaryCopyWith<$Res> {
  __$BillingSubscriptionSummaryCopyWithImpl(this._self, this._then);

  final _BillingSubscriptionSummary _self;
  final $Res Function(_BillingSubscriptionSummary) _then;

/// Create a copy of BillingSubscriptionSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subscriptionId = freezed,Object? subjectType = null,Object? subjectId = null,Object? planId = freezed,Object? planName = freezed,Object? billingCycle = null,Object? status = null,Object? channelId = null,Object? externalSubscriptionActive = null,Object? currentPeriodStart = freezed,Object? currentPeriodEnd = freezed,Object? cancelAtPeriodEnd = null,}) {
  return _then(_BillingSubscriptionSummary(
subscriptionId: freezed == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String?,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,externalSubscriptionActive: null == externalSubscriptionActive ? _self.externalSubscriptionActive : externalSubscriptionActive // ignore: cast_nullable_to_non_nullable
as bool,currentPeriodStart: freezed == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelAtPeriodEnd: null == cancelAtPeriodEnd ? _self.cancelAtPeriodEnd : cancelAtPeriodEnd // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BillingOrderItem {

@JsonKey(name: 'order_id') String get orderId;@JsonKey(name: 'subject_type') String get subjectType;@JsonKey(name: 'subject_id') String get subjectId;@JsonKey(name: 'buyer_user_id') String get buyerUserId;@JsonKey(name: 'plan_id') String get planId;@JsonKey(name: 'plan_name_snapshot') String get planNameSnapshot;@JsonKey(name: 'billing_cycle') String get billingCycle;@JsonKey(name: 'order_kind') String get orderKind;@JsonKey(name: 'channel_id') String get channelId;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'standard_price_cents') int get standardPriceCents;@JsonKey(name: 'credit_applied_cents') int get creditAppliedCents; String get currency;@JsonKey(name: 'refunded_amount_cents') int get refundedAmountCents; String get status;@JsonKey(name: 'fulfillment_status') String get fulfillmentStatus;@JsonKey(name: 'deferred_conflict') bool get deferredConflict;@JsonKey(name: 'conflict_reason') String? get conflictReason;@JsonKey(name: 'conflict_message') String? get conflictMessage;@JsonKey(name: 'checkout_mode') String get checkoutMode;@JsonKey(name: 'checkout_url') String get checkoutUrl;@JsonKey(name: 'qr_code_url') String? get qrCodeUrl;@JsonKey(name: 'external_session_id') String? get externalSessionId;@JsonKey(name: 'external_trade_no') String? get externalTradeNo;@JsonKey(name: 'paid_at') DateTime? get paidAt;@JsonKey(name: 'expires_at') DateTime? get expiresAt;@JsonKey(name: 'refunded_at') DateTime? get refundedAt;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of BillingOrderItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingOrderItemCopyWith<BillingOrderItem> get copyWith => _$BillingOrderItemCopyWithImpl<BillingOrderItem>(this as BillingOrderItem, _$identity);

  /// Serializes this BillingOrderItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingOrderItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingOrderItem&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.subjectType, _this.subjectType) || other.subjectType == _this.subjectType)&&(identical(other.subjectId, _this.subjectId) || other.subjectId == _this.subjectId)&&(identical(other.buyerUserId, _this.buyerUserId) || other.buyerUserId == _this.buyerUserId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planNameSnapshot, _this.planNameSnapshot) || other.planNameSnapshot == _this.planNameSnapshot)&&(identical(other.billingCycle, _this.billingCycle) || other.billingCycle == _this.billingCycle)&&(identical(other.orderKind, _this.orderKind) || other.orderKind == _this.orderKind)&&(identical(other.channelId, _this.channelId) || other.channelId == _this.channelId)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.standardPriceCents, _this.standardPriceCents) || other.standardPriceCents == _this.standardPriceCents)&&(identical(other.creditAppliedCents, _this.creditAppliedCents) || other.creditAppliedCents == _this.creditAppliedCents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.refundedAmountCents, _this.refundedAmountCents) || other.refundedAmountCents == _this.refundedAmountCents)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.fulfillmentStatus, _this.fulfillmentStatus) || other.fulfillmentStatus == _this.fulfillmentStatus)&&(identical(other.deferredConflict, _this.deferredConflict) || other.deferredConflict == _this.deferredConflict)&&(identical(other.conflictReason, _this.conflictReason) || other.conflictReason == _this.conflictReason)&&(identical(other.conflictMessage, _this.conflictMessage) || other.conflictMessage == _this.conflictMessage)&&(identical(other.checkoutMode, _this.checkoutMode) || other.checkoutMode == _this.checkoutMode)&&(identical(other.checkoutUrl, _this.checkoutUrl) || other.checkoutUrl == _this.checkoutUrl)&&(identical(other.qrCodeUrl, _this.qrCodeUrl) || other.qrCodeUrl == _this.qrCodeUrl)&&(identical(other.externalSessionId, _this.externalSessionId) || other.externalSessionId == _this.externalSessionId)&&(identical(other.externalTradeNo, _this.externalTradeNo) || other.externalTradeNo == _this.externalTradeNo)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.refundedAt, _this.refundedAt) || other.refundedAt == _this.refundedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingOrderItem;
  return Object.hashAll([runtimeType,_this.orderId,_this.subjectType,_this.subjectId,_this.buyerUserId,_this.planId,_this.planNameSnapshot,_this.billingCycle,_this.orderKind,_this.channelId,_this.amountCents,_this.standardPriceCents,_this.creditAppliedCents,_this.currency,_this.refundedAmountCents,_this.status,_this.fulfillmentStatus,_this.deferredConflict,_this.conflictReason,_this.conflictMessage,_this.checkoutMode,_this.checkoutUrl,_this.qrCodeUrl,_this.externalSessionId,_this.externalTradeNo,_this.paidAt,_this.expiresAt,_this.refundedAt,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as BillingOrderItem;
  return 'BillingOrderItem(orderId: ${_this.orderId}, subjectType: ${_this.subjectType}, subjectId: ${_this.subjectId}, buyerUserId: ${_this.buyerUserId}, planId: ${_this.planId}, planNameSnapshot: ${_this.planNameSnapshot}, billingCycle: ${_this.billingCycle}, orderKind: ${_this.orderKind}, channelId: ${_this.channelId}, amountCents: ${_this.amountCents}, standardPriceCents: ${_this.standardPriceCents}, creditAppliedCents: ${_this.creditAppliedCents}, currency: ${_this.currency}, refundedAmountCents: ${_this.refundedAmountCents}, status: ${_this.status}, fulfillmentStatus: ${_this.fulfillmentStatus}, deferredConflict: ${_this.deferredConflict}, conflictReason: ${_this.conflictReason}, conflictMessage: ${_this.conflictMessage}, checkoutMode: ${_this.checkoutMode}, checkoutUrl: ${_this.checkoutUrl}, qrCodeUrl: ${_this.qrCodeUrl}, externalSessionId: ${_this.externalSessionId}, externalTradeNo: ${_this.externalTradeNo}, paidAt: ${_this.paidAt}, expiresAt: ${_this.expiresAt}, refundedAt: ${_this.refundedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $BillingOrderItemCopyWith<$Res>  {
  factory $BillingOrderItemCopyWith(BillingOrderItem value, $Res Function(BillingOrderItem) _then) = _$BillingOrderItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'buyer_user_id') String buyerUserId,@JsonKey(name: 'plan_id') String planId,@JsonKey(name: 'plan_name_snapshot') String planNameSnapshot,@JsonKey(name: 'billing_cycle') String billingCycle,@JsonKey(name: 'order_kind') String orderKind,@JsonKey(name: 'channel_id') String channelId,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'standard_price_cents') int standardPriceCents,@JsonKey(name: 'credit_applied_cents') int creditAppliedCents, String currency,@JsonKey(name: 'refunded_amount_cents') int refundedAmountCents, String status,@JsonKey(name: 'fulfillment_status') String fulfillmentStatus,@JsonKey(name: 'deferred_conflict') bool deferredConflict,@JsonKey(name: 'conflict_reason') String? conflictReason,@JsonKey(name: 'conflict_message') String? conflictMessage,@JsonKey(name: 'checkout_mode') String checkoutMode,@JsonKey(name: 'checkout_url') String checkoutUrl,@JsonKey(name: 'qr_code_url') String? qrCodeUrl,@JsonKey(name: 'external_session_id') String? externalSessionId,@JsonKey(name: 'external_trade_no') String? externalTradeNo,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'refunded_at') DateTime? refundedAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$BillingOrderItemCopyWithImpl<$Res>
    implements $BillingOrderItemCopyWith<$Res> {
  _$BillingOrderItemCopyWithImpl(this._self, this._then);

  final BillingOrderItem _self;
  final $Res Function(BillingOrderItem) _then;

/// Create a copy of BillingOrderItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? subjectType = null,Object? subjectId = null,Object? buyerUserId = null,Object? planId = null,Object? planNameSnapshot = null,Object? billingCycle = null,Object? orderKind = null,Object? channelId = null,Object? amountCents = null,Object? standardPriceCents = null,Object? creditAppliedCents = null,Object? currency = null,Object? refundedAmountCents = null,Object? status = null,Object? fulfillmentStatus = null,Object? deferredConflict = null,Object? conflictReason = freezed,Object? conflictMessage = freezed,Object? checkoutMode = null,Object? checkoutUrl = null,Object? qrCodeUrl = freezed,Object? externalSessionId = freezed,Object? externalTradeNo = freezed,Object? paidAt = freezed,Object? expiresAt = freezed,Object? refundedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(BillingOrderItem(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,buyerUserId: null == buyerUserId ? _self.buyerUserId : buyerUserId // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planNameSnapshot: null == planNameSnapshot ? _self.planNameSnapshot : planNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as String,orderKind: null == orderKind ? _self.orderKind : orderKind // ignore: cast_nullable_to_non_nullable
as String,channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,standardPriceCents: null == standardPriceCents ? _self.standardPriceCents : standardPriceCents // ignore: cast_nullable_to_non_nullable
as int,creditAppliedCents: null == creditAppliedCents ? _self.creditAppliedCents : creditAppliedCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,refundedAmountCents: null == refundedAmountCents ? _self.refundedAmountCents : refundedAmountCents // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,fulfillmentStatus: null == fulfillmentStatus ? _self.fulfillmentStatus : fulfillmentStatus // ignore: cast_nullable_to_non_nullable
as String,deferredConflict: null == deferredConflict ? _self.deferredConflict : deferredConflict // ignore: cast_nullable_to_non_nullable
as bool,conflictReason: freezed == conflictReason ? _self.conflictReason : conflictReason // ignore: cast_nullable_to_non_nullable
as String?,conflictMessage: freezed == conflictMessage ? _self.conflictMessage : conflictMessage // ignore: cast_nullable_to_non_nullable
as String?,checkoutMode: null == checkoutMode ? _self.checkoutMode : checkoutMode // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: null == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: freezed == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String?,externalSessionId: freezed == externalSessionId ? _self.externalSessionId : externalSessionId // ignore: cast_nullable_to_non_nullable
as String?,externalTradeNo: freezed == externalTradeNo ? _self.externalTradeNo : externalTradeNo // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,refundedAt: freezed == refundedAt ? _self.refundedAt : refundedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingOrderItem].
extension BillingOrderItemPatterns on BillingOrderItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingOrderItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingOrderItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingOrderItem value)  $default,){
final _that = this;
switch (_that) {
case _BillingOrderItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingOrderItem value)?  $default,){
final _that = this;
switch (_that) {
case _BillingOrderItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'buyer_user_id')  String buyerUserId, @JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'plan_name_snapshot')  String planNameSnapshot, @JsonKey(name: 'billing_cycle')  String billingCycle, @JsonKey(name: 'order_kind')  String orderKind, @JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'standard_price_cents')  int standardPriceCents, @JsonKey(name: 'credit_applied_cents')  int creditAppliedCents,  String currency, @JsonKey(name: 'refunded_amount_cents')  int refundedAmountCents,  String status, @JsonKey(name: 'fulfillment_status')  String fulfillmentStatus, @JsonKey(name: 'deferred_conflict')  bool deferredConflict, @JsonKey(name: 'conflict_reason')  String? conflictReason, @JsonKey(name: 'conflict_message')  String? conflictMessage, @JsonKey(name: 'checkout_mode')  String checkoutMode, @JsonKey(name: 'checkout_url')  String checkoutUrl, @JsonKey(name: 'qr_code_url')  String? qrCodeUrl, @JsonKey(name: 'external_session_id')  String? externalSessionId, @JsonKey(name: 'external_trade_no')  String? externalTradeNo, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'refunded_at')  DateTime? refundedAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingOrderItem() when $default != null:
return $default(_that.orderId,_that.subjectType,_that.subjectId,_that.buyerUserId,_that.planId,_that.planNameSnapshot,_that.billingCycle,_that.orderKind,_that.channelId,_that.amountCents,_that.standardPriceCents,_that.creditAppliedCents,_that.currency,_that.refundedAmountCents,_that.status,_that.fulfillmentStatus,_that.deferredConflict,_that.conflictReason,_that.conflictMessage,_that.checkoutMode,_that.checkoutUrl,_that.qrCodeUrl,_that.externalSessionId,_that.externalTradeNo,_that.paidAt,_that.expiresAt,_that.refundedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'buyer_user_id')  String buyerUserId, @JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'plan_name_snapshot')  String planNameSnapshot, @JsonKey(name: 'billing_cycle')  String billingCycle, @JsonKey(name: 'order_kind')  String orderKind, @JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'standard_price_cents')  int standardPriceCents, @JsonKey(name: 'credit_applied_cents')  int creditAppliedCents,  String currency, @JsonKey(name: 'refunded_amount_cents')  int refundedAmountCents,  String status, @JsonKey(name: 'fulfillment_status')  String fulfillmentStatus, @JsonKey(name: 'deferred_conflict')  bool deferredConflict, @JsonKey(name: 'conflict_reason')  String? conflictReason, @JsonKey(name: 'conflict_message')  String? conflictMessage, @JsonKey(name: 'checkout_mode')  String checkoutMode, @JsonKey(name: 'checkout_url')  String checkoutUrl, @JsonKey(name: 'qr_code_url')  String? qrCodeUrl, @JsonKey(name: 'external_session_id')  String? externalSessionId, @JsonKey(name: 'external_trade_no')  String? externalTradeNo, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'refunded_at')  DateTime? refundedAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _BillingOrderItem():
return $default(_that.orderId,_that.subjectType,_that.subjectId,_that.buyerUserId,_that.planId,_that.planNameSnapshot,_that.billingCycle,_that.orderKind,_that.channelId,_that.amountCents,_that.standardPriceCents,_that.creditAppliedCents,_that.currency,_that.refundedAmountCents,_that.status,_that.fulfillmentStatus,_that.deferredConflict,_that.conflictReason,_that.conflictMessage,_that.checkoutMode,_that.checkoutUrl,_that.qrCodeUrl,_that.externalSessionId,_that.externalTradeNo,_that.paidAt,_that.expiresAt,_that.refundedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'buyer_user_id')  String buyerUserId, @JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'plan_name_snapshot')  String planNameSnapshot, @JsonKey(name: 'billing_cycle')  String billingCycle, @JsonKey(name: 'order_kind')  String orderKind, @JsonKey(name: 'channel_id')  String channelId, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'standard_price_cents')  int standardPriceCents, @JsonKey(name: 'credit_applied_cents')  int creditAppliedCents,  String currency, @JsonKey(name: 'refunded_amount_cents')  int refundedAmountCents,  String status, @JsonKey(name: 'fulfillment_status')  String fulfillmentStatus, @JsonKey(name: 'deferred_conflict')  bool deferredConflict, @JsonKey(name: 'conflict_reason')  String? conflictReason, @JsonKey(name: 'conflict_message')  String? conflictMessage, @JsonKey(name: 'checkout_mode')  String checkoutMode, @JsonKey(name: 'checkout_url')  String checkoutUrl, @JsonKey(name: 'qr_code_url')  String? qrCodeUrl, @JsonKey(name: 'external_session_id')  String? externalSessionId, @JsonKey(name: 'external_trade_no')  String? externalTradeNo, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'refunded_at')  DateTime? refundedAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _BillingOrderItem() when $default != null:
return $default(_that.orderId,_that.subjectType,_that.subjectId,_that.buyerUserId,_that.planId,_that.planNameSnapshot,_that.billingCycle,_that.orderKind,_that.channelId,_that.amountCents,_that.standardPriceCents,_that.creditAppliedCents,_that.currency,_that.refundedAmountCents,_that.status,_that.fulfillmentStatus,_that.deferredConflict,_that.conflictReason,_that.conflictMessage,_that.checkoutMode,_that.checkoutUrl,_that.qrCodeUrl,_that.externalSessionId,_that.externalTradeNo,_that.paidAt,_that.expiresAt,_that.refundedAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingOrderItem implements BillingOrderItem {
  const _BillingOrderItem({@JsonKey(name: 'order_id') required this.orderId, @JsonKey(name: 'subject_type') this.subjectType = 'user', @JsonKey(name: 'subject_id') this.subjectId = '', @JsonKey(name: 'buyer_user_id') this.buyerUserId = '', @JsonKey(name: 'plan_id') required this.planId, @JsonKey(name: 'plan_name_snapshot') this.planNameSnapshot = '', @JsonKey(name: 'billing_cycle') this.billingCycle = 'monthly', @JsonKey(name: 'order_kind') this.orderKind = 'new', @JsonKey(name: 'channel_id') this.channelId = '', @JsonKey(name: 'amount_cents') this.amountCents = 0, @JsonKey(name: 'standard_price_cents') this.standardPriceCents = 0, @JsonKey(name: 'credit_applied_cents') this.creditAppliedCents = 0, this.currency = 'CNY', @JsonKey(name: 'refunded_amount_cents') this.refundedAmountCents = 0, this.status = 'pending', @JsonKey(name: 'fulfillment_status') this.fulfillmentStatus = 'pending', @JsonKey(name: 'deferred_conflict') this.deferredConflict = false, @JsonKey(name: 'conflict_reason') this.conflictReason, @JsonKey(name: 'conflict_message') this.conflictMessage, @JsonKey(name: 'checkout_mode') this.checkoutMode = 'redirect', @JsonKey(name: 'checkout_url') this.checkoutUrl = '', @JsonKey(name: 'qr_code_url') this.qrCodeUrl, @JsonKey(name: 'external_session_id') this.externalSessionId, @JsonKey(name: 'external_trade_no') this.externalTradeNo, @JsonKey(name: 'paid_at') this.paidAt, @JsonKey(name: 'expires_at') this.expiresAt, @JsonKey(name: 'refunded_at') this.refundedAt, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _BillingOrderItem.fromJson(Map<String, dynamic> json) => _$BillingOrderItemFromJson(json);

@override@JsonKey(name: 'order_id') final  String orderId;
@override@JsonKey(name: 'subject_type') final  String subjectType;
@override@JsonKey(name: 'subject_id') final  String subjectId;
@override@JsonKey(name: 'buyer_user_id') final  String buyerUserId;
@override@JsonKey(name: 'plan_id') final  String planId;
@override@JsonKey(name: 'plan_name_snapshot') final  String planNameSnapshot;
@override@JsonKey(name: 'billing_cycle') final  String billingCycle;
@override@JsonKey(name: 'order_kind') final  String orderKind;
@override@JsonKey(name: 'channel_id') final  String channelId;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'standard_price_cents') final  int standardPriceCents;
@override@JsonKey(name: 'credit_applied_cents') final  int creditAppliedCents;
@override@JsonKey() final  String currency;
@override@JsonKey(name: 'refunded_amount_cents') final  int refundedAmountCents;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'fulfillment_status') final  String fulfillmentStatus;
@override@JsonKey(name: 'deferred_conflict') final  bool deferredConflict;
@override@JsonKey(name: 'conflict_reason') final  String? conflictReason;
@override@JsonKey(name: 'conflict_message') final  String? conflictMessage;
@override@JsonKey(name: 'checkout_mode') final  String checkoutMode;
@override@JsonKey(name: 'checkout_url') final  String checkoutUrl;
@override@JsonKey(name: 'qr_code_url') final  String? qrCodeUrl;
@override@JsonKey(name: 'external_session_id') final  String? externalSessionId;
@override@JsonKey(name: 'external_trade_no') final  String? externalTradeNo;
@override@JsonKey(name: 'paid_at') final  DateTime? paidAt;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;
@override@JsonKey(name: 'refunded_at') final  DateTime? refundedAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of BillingOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingOrderItemCopyWith<_BillingOrderItem> get copyWith => __$BillingOrderItemCopyWithImpl<_BillingOrderItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingOrderItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingOrderItem&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.subjectType, subjectType) || other.subjectType == subjectType)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.buyerUserId, buyerUserId) || other.buyerUserId == buyerUserId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planNameSnapshot, planNameSnapshot) || other.planNameSnapshot == planNameSnapshot)&&(identical(other.billingCycle, billingCycle) || other.billingCycle == billingCycle)&&(identical(other.orderKind, orderKind) || other.orderKind == orderKind)&&(identical(other.channelId, channelId) || other.channelId == channelId)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.standardPriceCents, standardPriceCents) || other.standardPriceCents == standardPriceCents)&&(identical(other.creditAppliedCents, creditAppliedCents) || other.creditAppliedCents == creditAppliedCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.refundedAmountCents, refundedAmountCents) || other.refundedAmountCents == refundedAmountCents)&&(identical(other.status, status) || other.status == status)&&(identical(other.fulfillmentStatus, fulfillmentStatus) || other.fulfillmentStatus == fulfillmentStatus)&&(identical(other.deferredConflict, deferredConflict) || other.deferredConflict == deferredConflict)&&(identical(other.conflictReason, conflictReason) || other.conflictReason == conflictReason)&&(identical(other.conflictMessage, conflictMessage) || other.conflictMessage == conflictMessage)&&(identical(other.checkoutMode, checkoutMode) || other.checkoutMode == checkoutMode)&&(identical(other.checkoutUrl, checkoutUrl) || other.checkoutUrl == checkoutUrl)&&(identical(other.qrCodeUrl, qrCodeUrl) || other.qrCodeUrl == qrCodeUrl)&&(identical(other.externalSessionId, externalSessionId) || other.externalSessionId == externalSessionId)&&(identical(other.externalTradeNo, externalTradeNo) || other.externalTradeNo == externalTradeNo)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.refundedAt, refundedAt) || other.refundedAt == refundedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,orderId,subjectType,subjectId,buyerUserId,planId,planNameSnapshot,billingCycle,orderKind,channelId,amountCents,standardPriceCents,creditAppliedCents,currency,refundedAmountCents,status,fulfillmentStatus,deferredConflict,conflictReason,conflictMessage,checkoutMode,checkoutUrl,qrCodeUrl,externalSessionId,externalTradeNo,paidAt,expiresAt,refundedAt,createdAt,updatedAt]);
}

@override
String toString() {
    return 'BillingOrderItem(orderId: $orderId, subjectType: $subjectType, subjectId: $subjectId, buyerUserId: $buyerUserId, planId: $planId, planNameSnapshot: $planNameSnapshot, billingCycle: $billingCycle, orderKind: $orderKind, channelId: $channelId, amountCents: $amountCents, standardPriceCents: $standardPriceCents, creditAppliedCents: $creditAppliedCents, currency: $currency, refundedAmountCents: $refundedAmountCents, status: $status, fulfillmentStatus: $fulfillmentStatus, deferredConflict: $deferredConflict, conflictReason: $conflictReason, conflictMessage: $conflictMessage, checkoutMode: $checkoutMode, checkoutUrl: $checkoutUrl, qrCodeUrl: $qrCodeUrl, externalSessionId: $externalSessionId, externalTradeNo: $externalTradeNo, paidAt: $paidAt, expiresAt: $expiresAt, refundedAt: $refundedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$BillingOrderItemCopyWith<$Res> implements $BillingOrderItemCopyWith<$Res> {
  factory _$BillingOrderItemCopyWith(_BillingOrderItem value, $Res Function(_BillingOrderItem) _then) = __$BillingOrderItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'buyer_user_id') String buyerUserId,@JsonKey(name: 'plan_id') String planId,@JsonKey(name: 'plan_name_snapshot') String planNameSnapshot,@JsonKey(name: 'billing_cycle') String billingCycle,@JsonKey(name: 'order_kind') String orderKind,@JsonKey(name: 'channel_id') String channelId,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'standard_price_cents') int standardPriceCents,@JsonKey(name: 'credit_applied_cents') int creditAppliedCents, String currency,@JsonKey(name: 'refunded_amount_cents') int refundedAmountCents, String status,@JsonKey(name: 'fulfillment_status') String fulfillmentStatus,@JsonKey(name: 'deferred_conflict') bool deferredConflict,@JsonKey(name: 'conflict_reason') String? conflictReason,@JsonKey(name: 'conflict_message') String? conflictMessage,@JsonKey(name: 'checkout_mode') String checkoutMode,@JsonKey(name: 'checkout_url') String checkoutUrl,@JsonKey(name: 'qr_code_url') String? qrCodeUrl,@JsonKey(name: 'external_session_id') String? externalSessionId,@JsonKey(name: 'external_trade_no') String? externalTradeNo,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'refunded_at') DateTime? refundedAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$BillingOrderItemCopyWithImpl<$Res>
    implements _$BillingOrderItemCopyWith<$Res> {
  __$BillingOrderItemCopyWithImpl(this._self, this._then);

  final _BillingOrderItem _self;
  final $Res Function(_BillingOrderItem) _then;

/// Create a copy of BillingOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? subjectType = null,Object? subjectId = null,Object? buyerUserId = null,Object? planId = null,Object? planNameSnapshot = null,Object? billingCycle = null,Object? orderKind = null,Object? channelId = null,Object? amountCents = null,Object? standardPriceCents = null,Object? creditAppliedCents = null,Object? currency = null,Object? refundedAmountCents = null,Object? status = null,Object? fulfillmentStatus = null,Object? deferredConflict = null,Object? conflictReason = freezed,Object? conflictMessage = freezed,Object? checkoutMode = null,Object? checkoutUrl = null,Object? qrCodeUrl = freezed,Object? externalSessionId = freezed,Object? externalTradeNo = freezed,Object? paidAt = freezed,Object? expiresAt = freezed,Object? refundedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_BillingOrderItem(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,buyerUserId: null == buyerUserId ? _self.buyerUserId : buyerUserId // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planNameSnapshot: null == planNameSnapshot ? _self.planNameSnapshot : planNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as String,orderKind: null == orderKind ? _self.orderKind : orderKind // ignore: cast_nullable_to_non_nullable
as String,channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,standardPriceCents: null == standardPriceCents ? _self.standardPriceCents : standardPriceCents // ignore: cast_nullable_to_non_nullable
as int,creditAppliedCents: null == creditAppliedCents ? _self.creditAppliedCents : creditAppliedCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,refundedAmountCents: null == refundedAmountCents ? _self.refundedAmountCents : refundedAmountCents // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,fulfillmentStatus: null == fulfillmentStatus ? _self.fulfillmentStatus : fulfillmentStatus // ignore: cast_nullable_to_non_nullable
as String,deferredConflict: null == deferredConflict ? _self.deferredConflict : deferredConflict // ignore: cast_nullable_to_non_nullable
as bool,conflictReason: freezed == conflictReason ? _self.conflictReason : conflictReason // ignore: cast_nullable_to_non_nullable
as String?,conflictMessage: freezed == conflictMessage ? _self.conflictMessage : conflictMessage // ignore: cast_nullable_to_non_nullable
as String?,checkoutMode: null == checkoutMode ? _self.checkoutMode : checkoutMode // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: null == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: freezed == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String?,externalSessionId: freezed == externalSessionId ? _self.externalSessionId : externalSessionId // ignore: cast_nullable_to_non_nullable
as String?,externalTradeNo: freezed == externalTradeNo ? _self.externalTradeNo : externalTradeNo // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,refundedAt: freezed == refundedAt ? _self.refundedAt : refundedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$BillingQuotaDecrease {

 String get field;@JsonKey(name: 'current_limit') int? get currentLimit;@JsonKey(name: 'new_limit') int? get newLimit;
/// Create a copy of BillingQuotaDecrease
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingQuotaDecreaseCopyWith<BillingQuotaDecrease> get copyWith => _$BillingQuotaDecreaseCopyWithImpl<BillingQuotaDecrease>(this as BillingQuotaDecrease, _$identity);

  /// Serializes this BillingQuotaDecrease to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingQuotaDecrease;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingQuotaDecrease&&(identical(other.field, _this.field) || other.field == _this.field)&&(identical(other.currentLimit, _this.currentLimit) || other.currentLimit == _this.currentLimit)&&(identical(other.newLimit, _this.newLimit) || other.newLimit == _this.newLimit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingQuotaDecrease;
  return Object.hash(runtimeType,_this.field,_this.currentLimit,_this.newLimit);
}

@override
String toString() {
  final _this = this as BillingQuotaDecrease;
  return 'BillingQuotaDecrease(field: ${_this.field}, currentLimit: ${_this.currentLimit}, newLimit: ${_this.newLimit})';
}


}

/// @nodoc
abstract mixin class $BillingQuotaDecreaseCopyWith<$Res>  {
  factory $BillingQuotaDecreaseCopyWith(BillingQuotaDecrease value, $Res Function(BillingQuotaDecrease) _then) = _$BillingQuotaDecreaseCopyWithImpl;
@useResult
$Res call({
 String field,@JsonKey(name: 'current_limit') int? currentLimit,@JsonKey(name: 'new_limit') int? newLimit
});




}
/// @nodoc
class _$BillingQuotaDecreaseCopyWithImpl<$Res>
    implements $BillingQuotaDecreaseCopyWith<$Res> {
  _$BillingQuotaDecreaseCopyWithImpl(this._self, this._then);

  final BillingQuotaDecrease _self;
  final $Res Function(BillingQuotaDecrease) _then;

/// Create a copy of BillingQuotaDecrease
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? field = null,Object? currentLimit = freezed,Object? newLimit = freezed,}) {
  return _then(BillingQuotaDecrease(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,currentLimit: freezed == currentLimit ? _self.currentLimit : currentLimit // ignore: cast_nullable_to_non_nullable
as int?,newLimit: freezed == newLimit ? _self.newLimit : newLimit // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingQuotaDecrease].
extension BillingQuotaDecreasePatterns on BillingQuotaDecrease {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingQuotaDecrease value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingQuotaDecrease() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingQuotaDecrease value)  $default,){
final _that = this;
switch (_that) {
case _BillingQuotaDecrease():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingQuotaDecrease value)?  $default,){
final _that = this;
switch (_that) {
case _BillingQuotaDecrease() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String field, @JsonKey(name: 'current_limit')  int? currentLimit, @JsonKey(name: 'new_limit')  int? newLimit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingQuotaDecrease() when $default != null:
return $default(_that.field,_that.currentLimit,_that.newLimit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String field, @JsonKey(name: 'current_limit')  int? currentLimit, @JsonKey(name: 'new_limit')  int? newLimit)  $default,) {final _that = this;
switch (_that) {
case _BillingQuotaDecrease():
return $default(_that.field,_that.currentLimit,_that.newLimit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String field, @JsonKey(name: 'current_limit')  int? currentLimit, @JsonKey(name: 'new_limit')  int? newLimit)?  $default,) {final _that = this;
switch (_that) {
case _BillingQuotaDecrease() when $default != null:
return $default(_that.field,_that.currentLimit,_that.newLimit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingQuotaDecrease implements BillingQuotaDecrease {
  const _BillingQuotaDecrease({required this.field, @JsonKey(name: 'current_limit') this.currentLimit, @JsonKey(name: 'new_limit') this.newLimit});
  factory _BillingQuotaDecrease.fromJson(Map<String, dynamic> json) => _$BillingQuotaDecreaseFromJson(json);

@override final  String field;
@override@JsonKey(name: 'current_limit') final  int? currentLimit;
@override@JsonKey(name: 'new_limit') final  int? newLimit;

/// Create a copy of BillingQuotaDecrease
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingQuotaDecreaseCopyWith<_BillingQuotaDecrease> get copyWith => __$BillingQuotaDecreaseCopyWithImpl<_BillingQuotaDecrease>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingQuotaDecreaseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingQuotaDecrease&&(identical(other.field, field) || other.field == field)&&(identical(other.currentLimit, currentLimit) || other.currentLimit == currentLimit)&&(identical(other.newLimit, newLimit) || other.newLimit == newLimit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,field,currentLimit,newLimit);
}

@override
String toString() {
    return 'BillingQuotaDecrease(field: $field, currentLimit: $currentLimit, newLimit: $newLimit)';
}


}

/// @nodoc
abstract mixin class _$BillingQuotaDecreaseCopyWith<$Res> implements $BillingQuotaDecreaseCopyWith<$Res> {
  factory _$BillingQuotaDecreaseCopyWith(_BillingQuotaDecrease value, $Res Function(_BillingQuotaDecrease) _then) = __$BillingQuotaDecreaseCopyWithImpl;
@override @useResult
$Res call({
 String field,@JsonKey(name: 'current_limit') int? currentLimit,@JsonKey(name: 'new_limit') int? newLimit
});




}
/// @nodoc
class __$BillingQuotaDecreaseCopyWithImpl<$Res>
    implements _$BillingQuotaDecreaseCopyWith<$Res> {
  __$BillingQuotaDecreaseCopyWithImpl(this._self, this._then);

  final _BillingQuotaDecrease _self;
  final $Res Function(_BillingQuotaDecrease) _then;

/// Create a copy of BillingQuotaDecrease
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? field = null,Object? currentLimit = freezed,Object? newLimit = freezed,}) {
  return _then(_BillingQuotaDecrease(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,currentLimit: freezed == currentLimit ? _self.currentLimit : currentLimit // ignore: cast_nullable_to_non_nullable
as int?,newLimit: freezed == newLimit ? _self.newLimit : newLimit // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$BillingCheckoutQuote {

 bool get eligible;@JsonKey(name: 'subject_type') String get subjectType;@JsonKey(name: 'subject_id') String get subjectId;@JsonKey(name: 'plan_id') String get planId;@JsonKey(name: 'plan_name') String get planName;@JsonKey(name: 'billing_cycle') String get billingCycle;@JsonKey(name: 'order_kind') String get orderKind; String get currency;@JsonKey(name: 'standard_price_cents') int get standardPriceCents;@JsonKey(name: 'credit_applied_cents') int get creditAppliedCents;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'current_plan_id') String? get currentPlanId;@JsonKey(name: 'current_plan_name') String? get currentPlanName;@JsonKey(name: 'current_billing_cycle') String? get currentBillingCycle;@JsonKey(name: 'current_period_end') DateTime? get currentPeriodEnd;@JsonKey(name: 'projected_period_start') DateTime? get projectedPeriodStart;@JsonKey(name: 'projected_period_end') DateTime? get projectedPeriodEnd;@JsonKey(name: 'next_renewal_price_cents') int? get nextRenewalPriceCents;@JsonKey(name: 'quota_decreases') List<BillingQuotaDecrease> get quotaDecreases;@JsonKey(name: 'requires_quota_decrease_ack') bool get requiresQuotaDecreaseAck;@JsonKey(name: 'scheduled_segments_count') int get scheduledSegmentsCount;@JsonKey(name: 'reason_code') String? get reasonCode;@JsonKey(name: 'reason_message') String? get reasonMessage;@JsonKey(name: 'quote_snapshot_hash') String? get quoteSnapshotHash;@JsonKey(name: 'expires_at') DateTime? get expiresAt;@JsonKey(name: 'credit_items') List<Map<String, dynamic>> get creditItems;
/// Create a copy of BillingCheckoutQuote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingCheckoutQuoteCopyWith<BillingCheckoutQuote> get copyWith => _$BillingCheckoutQuoteCopyWithImpl<BillingCheckoutQuote>(this as BillingCheckoutQuote, _$identity);

  /// Serializes this BillingCheckoutQuote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingCheckoutQuote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingCheckoutQuote&&(identical(other.eligible, _this.eligible) || other.eligible == _this.eligible)&&(identical(other.subjectType, _this.subjectType) || other.subjectType == _this.subjectType)&&(identical(other.subjectId, _this.subjectId) || other.subjectId == _this.subjectId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.billingCycle, _this.billingCycle) || other.billingCycle == _this.billingCycle)&&(identical(other.orderKind, _this.orderKind) || other.orderKind == _this.orderKind)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.standardPriceCents, _this.standardPriceCents) || other.standardPriceCents == _this.standardPriceCents)&&(identical(other.creditAppliedCents, _this.creditAppliedCents) || other.creditAppliedCents == _this.creditAppliedCents)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.currentPlanId, _this.currentPlanId) || other.currentPlanId == _this.currentPlanId)&&(identical(other.currentPlanName, _this.currentPlanName) || other.currentPlanName == _this.currentPlanName)&&(identical(other.currentBillingCycle, _this.currentBillingCycle) || other.currentBillingCycle == _this.currentBillingCycle)&&(identical(other.currentPeriodEnd, _this.currentPeriodEnd) || other.currentPeriodEnd == _this.currentPeriodEnd)&&(identical(other.projectedPeriodStart, _this.projectedPeriodStart) || other.projectedPeriodStart == _this.projectedPeriodStart)&&(identical(other.projectedPeriodEnd, _this.projectedPeriodEnd) || other.projectedPeriodEnd == _this.projectedPeriodEnd)&&(identical(other.nextRenewalPriceCents, _this.nextRenewalPriceCents) || other.nextRenewalPriceCents == _this.nextRenewalPriceCents)&&const DeepCollectionEquality().equals(other.quotaDecreases, _this.quotaDecreases)&&(identical(other.requiresQuotaDecreaseAck, _this.requiresQuotaDecreaseAck) || other.requiresQuotaDecreaseAck == _this.requiresQuotaDecreaseAck)&&(identical(other.scheduledSegmentsCount, _this.scheduledSegmentsCount) || other.scheduledSegmentsCount == _this.scheduledSegmentsCount)&&(identical(other.reasonCode, _this.reasonCode) || other.reasonCode == _this.reasonCode)&&(identical(other.reasonMessage, _this.reasonMessage) || other.reasonMessage == _this.reasonMessage)&&(identical(other.quoteSnapshotHash, _this.quoteSnapshotHash) || other.quoteSnapshotHash == _this.quoteSnapshotHash)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&const DeepCollectionEquality().equals(other.creditItems, _this.creditItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingCheckoutQuote;
  return Object.hashAll([runtimeType,_this.eligible,_this.subjectType,_this.subjectId,_this.planId,_this.planName,_this.billingCycle,_this.orderKind,_this.currency,_this.standardPriceCents,_this.creditAppliedCents,_this.amountCents,_this.currentPlanId,_this.currentPlanName,_this.currentBillingCycle,_this.currentPeriodEnd,_this.projectedPeriodStart,_this.projectedPeriodEnd,_this.nextRenewalPriceCents,const DeepCollectionEquality().hash(_this.quotaDecreases),_this.requiresQuotaDecreaseAck,_this.scheduledSegmentsCount,_this.reasonCode,_this.reasonMessage,_this.quoteSnapshotHash,_this.expiresAt,const DeepCollectionEquality().hash(_this.creditItems)]);
}

@override
String toString() {
  final _this = this as BillingCheckoutQuote;
  return 'BillingCheckoutQuote(eligible: ${_this.eligible}, subjectType: ${_this.subjectType}, subjectId: ${_this.subjectId}, planId: ${_this.planId}, planName: ${_this.planName}, billingCycle: ${_this.billingCycle}, orderKind: ${_this.orderKind}, currency: ${_this.currency}, standardPriceCents: ${_this.standardPriceCents}, creditAppliedCents: ${_this.creditAppliedCents}, amountCents: ${_this.amountCents}, currentPlanId: ${_this.currentPlanId}, currentPlanName: ${_this.currentPlanName}, currentBillingCycle: ${_this.currentBillingCycle}, currentPeriodEnd: ${_this.currentPeriodEnd}, projectedPeriodStart: ${_this.projectedPeriodStart}, projectedPeriodEnd: ${_this.projectedPeriodEnd}, nextRenewalPriceCents: ${_this.nextRenewalPriceCents}, quotaDecreases: ${_this.quotaDecreases}, requiresQuotaDecreaseAck: ${_this.requiresQuotaDecreaseAck}, scheduledSegmentsCount: ${_this.scheduledSegmentsCount}, reasonCode: ${_this.reasonCode}, reasonMessage: ${_this.reasonMessage}, quoteSnapshotHash: ${_this.quoteSnapshotHash}, expiresAt: ${_this.expiresAt}, creditItems: ${_this.creditItems})';
}


}

/// @nodoc
abstract mixin class $BillingCheckoutQuoteCopyWith<$Res>  {
  factory $BillingCheckoutQuoteCopyWith(BillingCheckoutQuote value, $Res Function(BillingCheckoutQuote) _then) = _$BillingCheckoutQuoteCopyWithImpl;
@useResult
$Res call({
 bool eligible,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'plan_id') String planId,@JsonKey(name: 'plan_name') String planName,@JsonKey(name: 'billing_cycle') String billingCycle,@JsonKey(name: 'order_kind') String orderKind, String currency,@JsonKey(name: 'standard_price_cents') int standardPriceCents,@JsonKey(name: 'credit_applied_cents') int creditAppliedCents,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'current_plan_id') String? currentPlanId,@JsonKey(name: 'current_plan_name') String? currentPlanName,@JsonKey(name: 'current_billing_cycle') String? currentBillingCycle,@JsonKey(name: 'current_period_end') DateTime? currentPeriodEnd,@JsonKey(name: 'projected_period_start') DateTime? projectedPeriodStart,@JsonKey(name: 'projected_period_end') DateTime? projectedPeriodEnd,@JsonKey(name: 'next_renewal_price_cents') int? nextRenewalPriceCents,@JsonKey(name: 'quota_decreases') List<BillingQuotaDecrease> quotaDecreases,@JsonKey(name: 'requires_quota_decrease_ack') bool requiresQuotaDecreaseAck,@JsonKey(name: 'scheduled_segments_count') int scheduledSegmentsCount,@JsonKey(name: 'reason_code') String? reasonCode,@JsonKey(name: 'reason_message') String? reasonMessage,@JsonKey(name: 'quote_snapshot_hash') String? quoteSnapshotHash,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'credit_items') List<Map<String, dynamic>> creditItems
});




}
/// @nodoc
class _$BillingCheckoutQuoteCopyWithImpl<$Res>
    implements $BillingCheckoutQuoteCopyWith<$Res> {
  _$BillingCheckoutQuoteCopyWithImpl(this._self, this._then);

  final BillingCheckoutQuote _self;
  final $Res Function(BillingCheckoutQuote) _then;

/// Create a copy of BillingCheckoutQuote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eligible = null,Object? subjectType = null,Object? subjectId = null,Object? planId = null,Object? planName = null,Object? billingCycle = null,Object? orderKind = null,Object? currency = null,Object? standardPriceCents = null,Object? creditAppliedCents = null,Object? amountCents = null,Object? currentPlanId = freezed,Object? currentPlanName = freezed,Object? currentBillingCycle = freezed,Object? currentPeriodEnd = freezed,Object? projectedPeriodStart = freezed,Object? projectedPeriodEnd = freezed,Object? nextRenewalPriceCents = freezed,Object? quotaDecreases = null,Object? requiresQuotaDecreaseAck = null,Object? scheduledSegmentsCount = null,Object? reasonCode = freezed,Object? reasonMessage = freezed,Object? quoteSnapshotHash = freezed,Object? expiresAt = freezed,Object? creditItems = null,}) {
  return _then(BillingCheckoutQuote(
eligible: null == eligible ? _self.eligible : eligible // ignore: cast_nullable_to_non_nullable
as bool,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as String,orderKind: null == orderKind ? _self.orderKind : orderKind // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,standardPriceCents: null == standardPriceCents ? _self.standardPriceCents : standardPriceCents // ignore: cast_nullable_to_non_nullable
as int,creditAppliedCents: null == creditAppliedCents ? _self.creditAppliedCents : creditAppliedCents // ignore: cast_nullable_to_non_nullable
as int,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currentPlanId: freezed == currentPlanId ? _self.currentPlanId : currentPlanId // ignore: cast_nullable_to_non_nullable
as String?,currentPlanName: freezed == currentPlanName ? _self.currentPlanName : currentPlanName // ignore: cast_nullable_to_non_nullable
as String?,currentBillingCycle: freezed == currentBillingCycle ? _self.currentBillingCycle : currentBillingCycle // ignore: cast_nullable_to_non_nullable
as String?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,projectedPeriodStart: freezed == projectedPeriodStart ? _self.projectedPeriodStart : projectedPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,projectedPeriodEnd: freezed == projectedPeriodEnd ? _self.projectedPeriodEnd : projectedPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,nextRenewalPriceCents: freezed == nextRenewalPriceCents ? _self.nextRenewalPriceCents : nextRenewalPriceCents // ignore: cast_nullable_to_non_nullable
as int?,quotaDecreases: null == quotaDecreases ? _self.quotaDecreases : quotaDecreases // ignore: cast_nullable_to_non_nullable
as List<BillingQuotaDecrease>,requiresQuotaDecreaseAck: null == requiresQuotaDecreaseAck ? _self.requiresQuotaDecreaseAck : requiresQuotaDecreaseAck // ignore: cast_nullable_to_non_nullable
as bool,scheduledSegmentsCount: null == scheduledSegmentsCount ? _self.scheduledSegmentsCount : scheduledSegmentsCount // ignore: cast_nullable_to_non_nullable
as int,reasonCode: freezed == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String?,reasonMessage: freezed == reasonMessage ? _self.reasonMessage : reasonMessage // ignore: cast_nullable_to_non_nullable
as String?,quoteSnapshotHash: freezed == quoteSnapshotHash ? _self.quoteSnapshotHash : quoteSnapshotHash // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,creditItems: null == creditItems ? _self.creditItems : creditItems // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingCheckoutQuote].
extension BillingCheckoutQuotePatterns on BillingCheckoutQuote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingCheckoutQuote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingCheckoutQuote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingCheckoutQuote value)  $default,){
final _that = this;
switch (_that) {
case _BillingCheckoutQuote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingCheckoutQuote value)?  $default,){
final _that = this;
switch (_that) {
case _BillingCheckoutQuote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool eligible, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'plan_name')  String planName, @JsonKey(name: 'billing_cycle')  String billingCycle, @JsonKey(name: 'order_kind')  String orderKind,  String currency, @JsonKey(name: 'standard_price_cents')  int standardPriceCents, @JsonKey(name: 'credit_applied_cents')  int creditAppliedCents, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'current_plan_id')  String? currentPlanId, @JsonKey(name: 'current_plan_name')  String? currentPlanName, @JsonKey(name: 'current_billing_cycle')  String? currentBillingCycle, @JsonKey(name: 'current_period_end')  DateTime? currentPeriodEnd, @JsonKey(name: 'projected_period_start')  DateTime? projectedPeriodStart, @JsonKey(name: 'projected_period_end')  DateTime? projectedPeriodEnd, @JsonKey(name: 'next_renewal_price_cents')  int? nextRenewalPriceCents, @JsonKey(name: 'quota_decreases')  List<BillingQuotaDecrease> quotaDecreases, @JsonKey(name: 'requires_quota_decrease_ack')  bool requiresQuotaDecreaseAck, @JsonKey(name: 'scheduled_segments_count')  int scheduledSegmentsCount, @JsonKey(name: 'reason_code')  String? reasonCode, @JsonKey(name: 'reason_message')  String? reasonMessage, @JsonKey(name: 'quote_snapshot_hash')  String? quoteSnapshotHash, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'credit_items')  List<Map<String, dynamic>> creditItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingCheckoutQuote() when $default != null:
return $default(_that.eligible,_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.billingCycle,_that.orderKind,_that.currency,_that.standardPriceCents,_that.creditAppliedCents,_that.amountCents,_that.currentPlanId,_that.currentPlanName,_that.currentBillingCycle,_that.currentPeriodEnd,_that.projectedPeriodStart,_that.projectedPeriodEnd,_that.nextRenewalPriceCents,_that.quotaDecreases,_that.requiresQuotaDecreaseAck,_that.scheduledSegmentsCount,_that.reasonCode,_that.reasonMessage,_that.quoteSnapshotHash,_that.expiresAt,_that.creditItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool eligible, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'plan_name')  String planName, @JsonKey(name: 'billing_cycle')  String billingCycle, @JsonKey(name: 'order_kind')  String orderKind,  String currency, @JsonKey(name: 'standard_price_cents')  int standardPriceCents, @JsonKey(name: 'credit_applied_cents')  int creditAppliedCents, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'current_plan_id')  String? currentPlanId, @JsonKey(name: 'current_plan_name')  String? currentPlanName, @JsonKey(name: 'current_billing_cycle')  String? currentBillingCycle, @JsonKey(name: 'current_period_end')  DateTime? currentPeriodEnd, @JsonKey(name: 'projected_period_start')  DateTime? projectedPeriodStart, @JsonKey(name: 'projected_period_end')  DateTime? projectedPeriodEnd, @JsonKey(name: 'next_renewal_price_cents')  int? nextRenewalPriceCents, @JsonKey(name: 'quota_decreases')  List<BillingQuotaDecrease> quotaDecreases, @JsonKey(name: 'requires_quota_decrease_ack')  bool requiresQuotaDecreaseAck, @JsonKey(name: 'scheduled_segments_count')  int scheduledSegmentsCount, @JsonKey(name: 'reason_code')  String? reasonCode, @JsonKey(name: 'reason_message')  String? reasonMessage, @JsonKey(name: 'quote_snapshot_hash')  String? quoteSnapshotHash, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'credit_items')  List<Map<String, dynamic>> creditItems)  $default,) {final _that = this;
switch (_that) {
case _BillingCheckoutQuote():
return $default(_that.eligible,_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.billingCycle,_that.orderKind,_that.currency,_that.standardPriceCents,_that.creditAppliedCents,_that.amountCents,_that.currentPlanId,_that.currentPlanName,_that.currentBillingCycle,_that.currentPeriodEnd,_that.projectedPeriodStart,_that.projectedPeriodEnd,_that.nextRenewalPriceCents,_that.quotaDecreases,_that.requiresQuotaDecreaseAck,_that.scheduledSegmentsCount,_that.reasonCode,_that.reasonMessage,_that.quoteSnapshotHash,_that.expiresAt,_that.creditItems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool eligible, @JsonKey(name: 'subject_type')  String subjectType, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'plan_id')  String planId, @JsonKey(name: 'plan_name')  String planName, @JsonKey(name: 'billing_cycle')  String billingCycle, @JsonKey(name: 'order_kind')  String orderKind,  String currency, @JsonKey(name: 'standard_price_cents')  int standardPriceCents, @JsonKey(name: 'credit_applied_cents')  int creditAppliedCents, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'current_plan_id')  String? currentPlanId, @JsonKey(name: 'current_plan_name')  String? currentPlanName, @JsonKey(name: 'current_billing_cycle')  String? currentBillingCycle, @JsonKey(name: 'current_period_end')  DateTime? currentPeriodEnd, @JsonKey(name: 'projected_period_start')  DateTime? projectedPeriodStart, @JsonKey(name: 'projected_period_end')  DateTime? projectedPeriodEnd, @JsonKey(name: 'next_renewal_price_cents')  int? nextRenewalPriceCents, @JsonKey(name: 'quota_decreases')  List<BillingQuotaDecrease> quotaDecreases, @JsonKey(name: 'requires_quota_decrease_ack')  bool requiresQuotaDecreaseAck, @JsonKey(name: 'scheduled_segments_count')  int scheduledSegmentsCount, @JsonKey(name: 'reason_code')  String? reasonCode, @JsonKey(name: 'reason_message')  String? reasonMessage, @JsonKey(name: 'quote_snapshot_hash')  String? quoteSnapshotHash, @JsonKey(name: 'expires_at')  DateTime? expiresAt, @JsonKey(name: 'credit_items')  List<Map<String, dynamic>> creditItems)?  $default,) {final _that = this;
switch (_that) {
case _BillingCheckoutQuote() when $default != null:
return $default(_that.eligible,_that.subjectType,_that.subjectId,_that.planId,_that.planName,_that.billingCycle,_that.orderKind,_that.currency,_that.standardPriceCents,_that.creditAppliedCents,_that.amountCents,_that.currentPlanId,_that.currentPlanName,_that.currentBillingCycle,_that.currentPeriodEnd,_that.projectedPeriodStart,_that.projectedPeriodEnd,_that.nextRenewalPriceCents,_that.quotaDecreases,_that.requiresQuotaDecreaseAck,_that.scheduledSegmentsCount,_that.reasonCode,_that.reasonMessage,_that.quoteSnapshotHash,_that.expiresAt,_that.creditItems);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingCheckoutQuote implements BillingCheckoutQuote {
  const _BillingCheckoutQuote({this.eligible = false, @JsonKey(name: 'subject_type') this.subjectType = 'user', @JsonKey(name: 'subject_id') this.subjectId = '', @JsonKey(name: 'plan_id') required this.planId, @JsonKey(name: 'plan_name') this.planName = '', @JsonKey(name: 'billing_cycle') this.billingCycle = 'monthly', @JsonKey(name: 'order_kind') this.orderKind = 'new', this.currency = 'CNY', @JsonKey(name: 'standard_price_cents') this.standardPriceCents = 0, @JsonKey(name: 'credit_applied_cents') this.creditAppliedCents = 0, @JsonKey(name: 'amount_cents') this.amountCents = 0, @JsonKey(name: 'current_plan_id') this.currentPlanId, @JsonKey(name: 'current_plan_name') this.currentPlanName, @JsonKey(name: 'current_billing_cycle') this.currentBillingCycle, @JsonKey(name: 'current_period_end') this.currentPeriodEnd, @JsonKey(name: 'projected_period_start') this.projectedPeriodStart, @JsonKey(name: 'projected_period_end') this.projectedPeriodEnd, @JsonKey(name: 'next_renewal_price_cents') this.nextRenewalPriceCents, @JsonKey(name: 'quota_decreases')  List<BillingQuotaDecrease> quotaDecreases = const <BillingQuotaDecrease>[], @JsonKey(name: 'requires_quota_decrease_ack') this.requiresQuotaDecreaseAck = false, @JsonKey(name: 'scheduled_segments_count') this.scheduledSegmentsCount = 0, @JsonKey(name: 'reason_code') this.reasonCode, @JsonKey(name: 'reason_message') this.reasonMessage, @JsonKey(name: 'quote_snapshot_hash') this.quoteSnapshotHash, @JsonKey(name: 'expires_at') this.expiresAt, @JsonKey(name: 'credit_items')  List<Map<String, dynamic>> creditItems = const <Map<String, dynamic>>[]}): _quotaDecreases = quotaDecreases,_creditItems = creditItems;
  factory _BillingCheckoutQuote.fromJson(Map<String, dynamic> json) => _$BillingCheckoutQuoteFromJson(json);

@override@JsonKey() final  bool eligible;
@override@JsonKey(name: 'subject_type') final  String subjectType;
@override@JsonKey(name: 'subject_id') final  String subjectId;
@override@JsonKey(name: 'plan_id') final  String planId;
@override@JsonKey(name: 'plan_name') final  String planName;
@override@JsonKey(name: 'billing_cycle') final  String billingCycle;
@override@JsonKey(name: 'order_kind') final  String orderKind;
@override@JsonKey() final  String currency;
@override@JsonKey(name: 'standard_price_cents') final  int standardPriceCents;
@override@JsonKey(name: 'credit_applied_cents') final  int creditAppliedCents;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'current_plan_id') final  String? currentPlanId;
@override@JsonKey(name: 'current_plan_name') final  String? currentPlanName;
@override@JsonKey(name: 'current_billing_cycle') final  String? currentBillingCycle;
@override@JsonKey(name: 'current_period_end') final  DateTime? currentPeriodEnd;
@override@JsonKey(name: 'projected_period_start') final  DateTime? projectedPeriodStart;
@override@JsonKey(name: 'projected_period_end') final  DateTime? projectedPeriodEnd;
@override@JsonKey(name: 'next_renewal_price_cents') final  int? nextRenewalPriceCents;
 final  List<BillingQuotaDecrease> _quotaDecreases;
@override@JsonKey(name: 'quota_decreases') List<BillingQuotaDecrease> get quotaDecreases {
  if (_quotaDecreases is EqualUnmodifiableListView) return _quotaDecreases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quotaDecreases);
}

@override@JsonKey(name: 'requires_quota_decrease_ack') final  bool requiresQuotaDecreaseAck;
@override@JsonKey(name: 'scheduled_segments_count') final  int scheduledSegmentsCount;
@override@JsonKey(name: 'reason_code') final  String? reasonCode;
@override@JsonKey(name: 'reason_message') final  String? reasonMessage;
@override@JsonKey(name: 'quote_snapshot_hash') final  String? quoteSnapshotHash;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;
 final  List<Map<String, dynamic>> _creditItems;
@override@JsonKey(name: 'credit_items') List<Map<String, dynamic>> get creditItems {
  if (_creditItems is EqualUnmodifiableListView) return _creditItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_creditItems);
}


/// Create a copy of BillingCheckoutQuote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingCheckoutQuoteCopyWith<_BillingCheckoutQuote> get copyWith => __$BillingCheckoutQuoteCopyWithImpl<_BillingCheckoutQuote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingCheckoutQuoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingCheckoutQuote&&(identical(other.eligible, eligible) || other.eligible == eligible)&&(identical(other.subjectType, subjectType) || other.subjectType == subjectType)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.billingCycle, billingCycle) || other.billingCycle == billingCycle)&&(identical(other.orderKind, orderKind) || other.orderKind == orderKind)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.standardPriceCents, standardPriceCents) || other.standardPriceCents == standardPriceCents)&&(identical(other.creditAppliedCents, creditAppliedCents) || other.creditAppliedCents == creditAppliedCents)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currentPlanId, currentPlanId) || other.currentPlanId == currentPlanId)&&(identical(other.currentPlanName, currentPlanName) || other.currentPlanName == currentPlanName)&&(identical(other.currentBillingCycle, currentBillingCycle) || other.currentBillingCycle == currentBillingCycle)&&(identical(other.currentPeriodEnd, currentPeriodEnd) || other.currentPeriodEnd == currentPeriodEnd)&&(identical(other.projectedPeriodStart, projectedPeriodStart) || other.projectedPeriodStart == projectedPeriodStart)&&(identical(other.projectedPeriodEnd, projectedPeriodEnd) || other.projectedPeriodEnd == projectedPeriodEnd)&&(identical(other.nextRenewalPriceCents, nextRenewalPriceCents) || other.nextRenewalPriceCents == nextRenewalPriceCents)&&const DeepCollectionEquality().equals(other.quotaDecreases, _quotaDecreases)&&(identical(other.requiresQuotaDecreaseAck, requiresQuotaDecreaseAck) || other.requiresQuotaDecreaseAck == requiresQuotaDecreaseAck)&&(identical(other.scheduledSegmentsCount, scheduledSegmentsCount) || other.scheduledSegmentsCount == scheduledSegmentsCount)&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.reasonMessage, reasonMessage) || other.reasonMessage == reasonMessage)&&(identical(other.quoteSnapshotHash, quoteSnapshotHash) || other.quoteSnapshotHash == quoteSnapshotHash)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&const DeepCollectionEquality().equals(other.creditItems, _creditItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,eligible,subjectType,subjectId,planId,planName,billingCycle,orderKind,currency,standardPriceCents,creditAppliedCents,amountCents,currentPlanId,currentPlanName,currentBillingCycle,currentPeriodEnd,projectedPeriodStart,projectedPeriodEnd,nextRenewalPriceCents,const DeepCollectionEquality().hash(_quotaDecreases),requiresQuotaDecreaseAck,scheduledSegmentsCount,reasonCode,reasonMessage,quoteSnapshotHash,expiresAt,const DeepCollectionEquality().hash(_creditItems)]);
}

@override
String toString() {
    return 'BillingCheckoutQuote(eligible: $eligible, subjectType: $subjectType, subjectId: $subjectId, planId: $planId, planName: $planName, billingCycle: $billingCycle, orderKind: $orderKind, currency: $currency, standardPriceCents: $standardPriceCents, creditAppliedCents: $creditAppliedCents, amountCents: $amountCents, currentPlanId: $currentPlanId, currentPlanName: $currentPlanName, currentBillingCycle: $currentBillingCycle, currentPeriodEnd: $currentPeriodEnd, projectedPeriodStart: $projectedPeriodStart, projectedPeriodEnd: $projectedPeriodEnd, nextRenewalPriceCents: $nextRenewalPriceCents, quotaDecreases: $quotaDecreases, requiresQuotaDecreaseAck: $requiresQuotaDecreaseAck, scheduledSegmentsCount: $scheduledSegmentsCount, reasonCode: $reasonCode, reasonMessage: $reasonMessage, quoteSnapshotHash: $quoteSnapshotHash, expiresAt: $expiresAt, creditItems: $creditItems)';
}


}

/// @nodoc
abstract mixin class _$BillingCheckoutQuoteCopyWith<$Res> implements $BillingCheckoutQuoteCopyWith<$Res> {
  factory _$BillingCheckoutQuoteCopyWith(_BillingCheckoutQuote value, $Res Function(_BillingCheckoutQuote) _then) = __$BillingCheckoutQuoteCopyWithImpl;
@override @useResult
$Res call({
 bool eligible,@JsonKey(name: 'subject_type') String subjectType,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'plan_id') String planId,@JsonKey(name: 'plan_name') String planName,@JsonKey(name: 'billing_cycle') String billingCycle,@JsonKey(name: 'order_kind') String orderKind, String currency,@JsonKey(name: 'standard_price_cents') int standardPriceCents,@JsonKey(name: 'credit_applied_cents') int creditAppliedCents,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'current_plan_id') String? currentPlanId,@JsonKey(name: 'current_plan_name') String? currentPlanName,@JsonKey(name: 'current_billing_cycle') String? currentBillingCycle,@JsonKey(name: 'current_period_end') DateTime? currentPeriodEnd,@JsonKey(name: 'projected_period_start') DateTime? projectedPeriodStart,@JsonKey(name: 'projected_period_end') DateTime? projectedPeriodEnd,@JsonKey(name: 'next_renewal_price_cents') int? nextRenewalPriceCents,@JsonKey(name: 'quota_decreases') List<BillingQuotaDecrease> quotaDecreases,@JsonKey(name: 'requires_quota_decrease_ack') bool requiresQuotaDecreaseAck,@JsonKey(name: 'scheduled_segments_count') int scheduledSegmentsCount,@JsonKey(name: 'reason_code') String? reasonCode,@JsonKey(name: 'reason_message') String? reasonMessage,@JsonKey(name: 'quote_snapshot_hash') String? quoteSnapshotHash,@JsonKey(name: 'expires_at') DateTime? expiresAt,@JsonKey(name: 'credit_items') List<Map<String, dynamic>> creditItems
});




}
/// @nodoc
class __$BillingCheckoutQuoteCopyWithImpl<$Res>
    implements _$BillingCheckoutQuoteCopyWith<$Res> {
  __$BillingCheckoutQuoteCopyWithImpl(this._self, this._then);

  final _BillingCheckoutQuote _self;
  final $Res Function(_BillingCheckoutQuote) _then;

/// Create a copy of BillingCheckoutQuote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eligible = null,Object? subjectType = null,Object? subjectId = null,Object? planId = null,Object? planName = null,Object? billingCycle = null,Object? orderKind = null,Object? currency = null,Object? standardPriceCents = null,Object? creditAppliedCents = null,Object? amountCents = null,Object? currentPlanId = freezed,Object? currentPlanName = freezed,Object? currentBillingCycle = freezed,Object? currentPeriodEnd = freezed,Object? projectedPeriodStart = freezed,Object? projectedPeriodEnd = freezed,Object? nextRenewalPriceCents = freezed,Object? quotaDecreases = null,Object? requiresQuotaDecreaseAck = null,Object? scheduledSegmentsCount = null,Object? reasonCode = freezed,Object? reasonMessage = freezed,Object? quoteSnapshotHash = freezed,Object? expiresAt = freezed,Object? creditItems = null,}) {
  return _then(_BillingCheckoutQuote(
eligible: null == eligible ? _self.eligible : eligible // ignore: cast_nullable_to_non_nullable
as bool,subjectType: null == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as String,orderKind: null == orderKind ? _self.orderKind : orderKind // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,standardPriceCents: null == standardPriceCents ? _self.standardPriceCents : standardPriceCents // ignore: cast_nullable_to_non_nullable
as int,creditAppliedCents: null == creditAppliedCents ? _self.creditAppliedCents : creditAppliedCents // ignore: cast_nullable_to_non_nullable
as int,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currentPlanId: freezed == currentPlanId ? _self.currentPlanId : currentPlanId // ignore: cast_nullable_to_non_nullable
as String?,currentPlanName: freezed == currentPlanName ? _self.currentPlanName : currentPlanName // ignore: cast_nullable_to_non_nullable
as String?,currentBillingCycle: freezed == currentBillingCycle ? _self.currentBillingCycle : currentBillingCycle // ignore: cast_nullable_to_non_nullable
as String?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,projectedPeriodStart: freezed == projectedPeriodStart ? _self.projectedPeriodStart : projectedPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,projectedPeriodEnd: freezed == projectedPeriodEnd ? _self.projectedPeriodEnd : projectedPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,nextRenewalPriceCents: freezed == nextRenewalPriceCents ? _self.nextRenewalPriceCents : nextRenewalPriceCents // ignore: cast_nullable_to_non_nullable
as int?,quotaDecreases: null == quotaDecreases ? _self._quotaDecreases : quotaDecreases // ignore: cast_nullable_to_non_nullable
as List<BillingQuotaDecrease>,requiresQuotaDecreaseAck: null == requiresQuotaDecreaseAck ? _self.requiresQuotaDecreaseAck : requiresQuotaDecreaseAck // ignore: cast_nullable_to_non_nullable
as bool,scheduledSegmentsCount: null == scheduledSegmentsCount ? _self.scheduledSegmentsCount : scheduledSegmentsCount // ignore: cast_nullable_to_non_nullable
as int,reasonCode: freezed == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String?,reasonMessage: freezed == reasonMessage ? _self.reasonMessage : reasonMessage // ignore: cast_nullable_to_non_nullable
as String?,quoteSnapshotHash: freezed == quoteSnapshotHash ? _self.quoteSnapshotHash : quoteSnapshotHash // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,creditItems: null == creditItems ? _self._creditItems : creditItems // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}


}


/// @nodoc
mixin _$BillingUserSummary {

 BillingUserSettings get settings; BillingSubscriptionSummary get subscription; BillingEntitlementSummary get entitlement; List<BillingOrderItem> get orders;
/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingUserSummaryCopyWith<BillingUserSummary> get copyWith => _$BillingUserSummaryCopyWithImpl<BillingUserSummary>(this as BillingUserSummary, _$identity);

  /// Serializes this BillingUserSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingUserSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingUserSummary&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.entitlement, _this.entitlement) || other.entitlement == _this.entitlement)&&const DeepCollectionEquality().equals(other.orders, _this.orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingUserSummary;
  return Object.hash(runtimeType,_this.settings,_this.subscription,_this.entitlement,const DeepCollectionEquality().hash(_this.orders));
}

@override
String toString() {
  final _this = this as BillingUserSummary;
  return 'BillingUserSummary(settings: ${_this.settings}, subscription: ${_this.subscription}, entitlement: ${_this.entitlement}, orders: ${_this.orders})';
}


}

/// @nodoc
abstract mixin class $BillingUserSummaryCopyWith<$Res>  {
  factory $BillingUserSummaryCopyWith(BillingUserSummary value, $Res Function(BillingUserSummary) _then) = _$BillingUserSummaryCopyWithImpl;
@useResult
$Res call({
 BillingUserSettings settings, BillingSubscriptionSummary subscription, BillingEntitlementSummary entitlement, List<BillingOrderItem> orders
});


$BillingUserSettingsCopyWith<$Res> get settings;$BillingSubscriptionSummaryCopyWith<$Res> get subscription;$BillingEntitlementSummaryCopyWith<$Res> get entitlement;

}
/// @nodoc
class _$BillingUserSummaryCopyWithImpl<$Res>
    implements $BillingUserSummaryCopyWith<$Res> {
  _$BillingUserSummaryCopyWithImpl(this._self, this._then);

  final BillingUserSummary _self;
  final $Res Function(BillingUserSummary) _then;

/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? settings = null,Object? subscription = null,Object? entitlement = null,Object? orders = null,}) {
  return _then(BillingUserSummary(
settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as BillingUserSettings,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as BillingSubscriptionSummary,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as BillingEntitlementSummary,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<BillingOrderItem>,
  ));
}
/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingUserSettingsCopyWith<$Res> get settings {
  
  return $BillingUserSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingSubscriptionSummaryCopyWith<$Res> get subscription {
  
  return $BillingSubscriptionSummaryCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingEntitlementSummaryCopyWith<$Res> get entitlement {
  
  return $BillingEntitlementSummaryCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}


/// Adds pattern-matching-related methods to [BillingUserSummary].
extension BillingUserSummaryPatterns on BillingUserSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingUserSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingUserSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingUserSummary value)  $default,){
final _that = this;
switch (_that) {
case _BillingUserSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingUserSummary value)?  $default,){
final _that = this;
switch (_that) {
case _BillingUserSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BillingUserSettings settings,  BillingSubscriptionSummary subscription,  BillingEntitlementSummary entitlement,  List<BillingOrderItem> orders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingUserSummary() when $default != null:
return $default(_that.settings,_that.subscription,_that.entitlement,_that.orders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BillingUserSettings settings,  BillingSubscriptionSummary subscription,  BillingEntitlementSummary entitlement,  List<BillingOrderItem> orders)  $default,) {final _that = this;
switch (_that) {
case _BillingUserSummary():
return $default(_that.settings,_that.subscription,_that.entitlement,_that.orders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BillingUserSettings settings,  BillingSubscriptionSummary subscription,  BillingEntitlementSummary entitlement,  List<BillingOrderItem> orders)?  $default,) {final _that = this;
switch (_that) {
case _BillingUserSummary() when $default != null:
return $default(_that.settings,_that.subscription,_that.entitlement,_that.orders);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingUserSummary implements BillingUserSummary {
  const _BillingUserSummary({required this.settings, required this.subscription, required this.entitlement,  List<BillingOrderItem> orders = const <BillingOrderItem>[]}): _orders = orders;
  factory _BillingUserSummary.fromJson(Map<String, dynamic> json) => _$BillingUserSummaryFromJson(json);

@override final  BillingUserSettings settings;
@override final  BillingSubscriptionSummary subscription;
@override final  BillingEntitlementSummary entitlement;
 final  List<BillingOrderItem> _orders;
@override@JsonKey() List<BillingOrderItem> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}


/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingUserSummaryCopyWith<_BillingUserSummary> get copyWith => __$BillingUserSummaryCopyWithImpl<_BillingUserSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingUserSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingUserSummary&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement)&&const DeepCollectionEquality().equals(other.orders, _orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,settings,subscription,entitlement,const DeepCollectionEquality().hash(_orders));
}

@override
String toString() {
    return 'BillingUserSummary(settings: $settings, subscription: $subscription, entitlement: $entitlement, orders: $orders)';
}


}

/// @nodoc
abstract mixin class _$BillingUserSummaryCopyWith<$Res> implements $BillingUserSummaryCopyWith<$Res> {
  factory _$BillingUserSummaryCopyWith(_BillingUserSummary value, $Res Function(_BillingUserSummary) _then) = __$BillingUserSummaryCopyWithImpl;
@override @useResult
$Res call({
 BillingUserSettings settings, BillingSubscriptionSummary subscription, BillingEntitlementSummary entitlement, List<BillingOrderItem> orders
});


@override $BillingUserSettingsCopyWith<$Res> get settings;@override $BillingSubscriptionSummaryCopyWith<$Res> get subscription;@override $BillingEntitlementSummaryCopyWith<$Res> get entitlement;

}
/// @nodoc
class __$BillingUserSummaryCopyWithImpl<$Res>
    implements _$BillingUserSummaryCopyWith<$Res> {
  __$BillingUserSummaryCopyWithImpl(this._self, this._then);

  final _BillingUserSummary _self;
  final $Res Function(_BillingUserSummary) _then;

/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? settings = null,Object? subscription = null,Object? entitlement = null,Object? orders = null,}) {
  return _then(_BillingUserSummary(
settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as BillingUserSettings,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as BillingSubscriptionSummary,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as BillingEntitlementSummary,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<BillingOrderItem>,
  ));
}

/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingUserSettingsCopyWith<$Res> get settings {
  
  return $BillingUserSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingSubscriptionSummaryCopyWith<$Res> get subscription {
  
  return $BillingSubscriptionSummaryCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of BillingUserSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingEntitlementSummaryCopyWith<$Res> get entitlement {
  
  return $BillingEntitlementSummaryCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}


/// @nodoc
mixin _$BillingPlansResponse {

@JsonKey(name: 'default_currency') String? get defaultCurrency;@JsonKey(name: 'enabled_currencies') List<BillingCurrency> get enabledCurrencies;@JsonKey(name: 'enforcement_enabled') bool get enforcementEnabled;@JsonKey(name: 'subscription_management_enabled') bool get subscriptionManagementEnabled;@JsonKey(name: 'checkout_enabled') bool get checkoutEnabled; List<BillingPlan> get plans; List<BillingChannelPublic> get channels;
/// Create a copy of BillingPlansResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingPlansResponseCopyWith<BillingPlansResponse> get copyWith => _$BillingPlansResponseCopyWithImpl<BillingPlansResponse>(this as BillingPlansResponse, _$identity);

  /// Serializes this BillingPlansResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingPlansResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingPlansResponse&&(identical(other.defaultCurrency, _this.defaultCurrency) || other.defaultCurrency == _this.defaultCurrency)&&const DeepCollectionEquality().equals(other.enabledCurrencies, _this.enabledCurrencies)&&(identical(other.enforcementEnabled, _this.enforcementEnabled) || other.enforcementEnabled == _this.enforcementEnabled)&&(identical(other.subscriptionManagementEnabled, _this.subscriptionManagementEnabled) || other.subscriptionManagementEnabled == _this.subscriptionManagementEnabled)&&(identical(other.checkoutEnabled, _this.checkoutEnabled) || other.checkoutEnabled == _this.checkoutEnabled)&&const DeepCollectionEquality().equals(other.plans, _this.plans)&&const DeepCollectionEquality().equals(other.channels, _this.channels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingPlansResponse;
  return Object.hash(runtimeType,_this.defaultCurrency,const DeepCollectionEquality().hash(_this.enabledCurrencies),_this.enforcementEnabled,_this.subscriptionManagementEnabled,_this.checkoutEnabled,const DeepCollectionEquality().hash(_this.plans),const DeepCollectionEquality().hash(_this.channels));
}

@override
String toString() {
  final _this = this as BillingPlansResponse;
  return 'BillingPlansResponse(defaultCurrency: ${_this.defaultCurrency}, enabledCurrencies: ${_this.enabledCurrencies}, enforcementEnabled: ${_this.enforcementEnabled}, subscriptionManagementEnabled: ${_this.subscriptionManagementEnabled}, checkoutEnabled: ${_this.checkoutEnabled}, plans: ${_this.plans}, channels: ${_this.channels})';
}


}

/// @nodoc
abstract mixin class $BillingPlansResponseCopyWith<$Res>  {
  factory $BillingPlansResponseCopyWith(BillingPlansResponse value, $Res Function(BillingPlansResponse) _then) = _$BillingPlansResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'default_currency') String? defaultCurrency,@JsonKey(name: 'enabled_currencies') List<BillingCurrency> enabledCurrencies,@JsonKey(name: 'enforcement_enabled') bool enforcementEnabled,@JsonKey(name: 'subscription_management_enabled') bool subscriptionManagementEnabled,@JsonKey(name: 'checkout_enabled') bool checkoutEnabled, List<BillingPlan> plans, List<BillingChannelPublic> channels
});




}
/// @nodoc
class _$BillingPlansResponseCopyWithImpl<$Res>
    implements $BillingPlansResponseCopyWith<$Res> {
  _$BillingPlansResponseCopyWithImpl(this._self, this._then);

  final BillingPlansResponse _self;
  final $Res Function(BillingPlansResponse) _then;

/// Create a copy of BillingPlansResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultCurrency = freezed,Object? enabledCurrencies = null,Object? enforcementEnabled = null,Object? subscriptionManagementEnabled = null,Object? checkoutEnabled = null,Object? plans = null,Object? channels = null,}) {
  return _then(BillingPlansResponse(
defaultCurrency: freezed == defaultCurrency ? _self.defaultCurrency : defaultCurrency // ignore: cast_nullable_to_non_nullable
as String?,enabledCurrencies: null == enabledCurrencies ? _self.enabledCurrencies : enabledCurrencies // ignore: cast_nullable_to_non_nullable
as List<BillingCurrency>,enforcementEnabled: null == enforcementEnabled ? _self.enforcementEnabled : enforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,subscriptionManagementEnabled: null == subscriptionManagementEnabled ? _self.subscriptionManagementEnabled : subscriptionManagementEnabled // ignore: cast_nullable_to_non_nullable
as bool,checkoutEnabled: null == checkoutEnabled ? _self.checkoutEnabled : checkoutEnabled // ignore: cast_nullable_to_non_nullable
as bool,plans: null == plans ? _self.plans : plans // ignore: cast_nullable_to_non_nullable
as List<BillingPlan>,channels: null == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as List<BillingChannelPublic>,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingPlansResponse].
extension BillingPlansResponsePatterns on BillingPlansResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingPlansResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingPlansResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingPlansResponse value)  $default,){
final _that = this;
switch (_that) {
case _BillingPlansResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingPlansResponse value)?  $default,){
final _that = this;
switch (_that) {
case _BillingPlansResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'default_currency')  String? defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies, @JsonKey(name: 'enforcement_enabled')  bool enforcementEnabled, @JsonKey(name: 'subscription_management_enabled')  bool subscriptionManagementEnabled, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled,  List<BillingPlan> plans,  List<BillingChannelPublic> channels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingPlansResponse() when $default != null:
return $default(_that.defaultCurrency,_that.enabledCurrencies,_that.enforcementEnabled,_that.subscriptionManagementEnabled,_that.checkoutEnabled,_that.plans,_that.channels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'default_currency')  String? defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies, @JsonKey(name: 'enforcement_enabled')  bool enforcementEnabled, @JsonKey(name: 'subscription_management_enabled')  bool subscriptionManagementEnabled, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled,  List<BillingPlan> plans,  List<BillingChannelPublic> channels)  $default,) {final _that = this;
switch (_that) {
case _BillingPlansResponse():
return $default(_that.defaultCurrency,_that.enabledCurrencies,_that.enforcementEnabled,_that.subscriptionManagementEnabled,_that.checkoutEnabled,_that.plans,_that.channels);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'default_currency')  String? defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies, @JsonKey(name: 'enforcement_enabled')  bool enforcementEnabled, @JsonKey(name: 'subscription_management_enabled')  bool subscriptionManagementEnabled, @JsonKey(name: 'checkout_enabled')  bool checkoutEnabled,  List<BillingPlan> plans,  List<BillingChannelPublic> channels)?  $default,) {final _that = this;
switch (_that) {
case _BillingPlansResponse() when $default != null:
return $default(_that.defaultCurrency,_that.enabledCurrencies,_that.enforcementEnabled,_that.subscriptionManagementEnabled,_that.checkoutEnabled,_that.plans,_that.channels);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingPlansResponse implements BillingPlansResponse {
  const _BillingPlansResponse({@JsonKey(name: 'default_currency') this.defaultCurrency, @JsonKey(name: 'enabled_currencies')  List<BillingCurrency> enabledCurrencies = const <BillingCurrency>[], @JsonKey(name: 'enforcement_enabled') this.enforcementEnabled = false, @JsonKey(name: 'subscription_management_enabled') this.subscriptionManagementEnabled = false, @JsonKey(name: 'checkout_enabled') this.checkoutEnabled = false,  List<BillingPlan> plans = const <BillingPlan>[],  List<BillingChannelPublic> channels = const <BillingChannelPublic>[]}): _enabledCurrencies = enabledCurrencies,_plans = plans,_channels = channels;
  factory _BillingPlansResponse.fromJson(Map<String, dynamic> json) => _$BillingPlansResponseFromJson(json);

@override@JsonKey(name: 'default_currency') final  String? defaultCurrency;
 final  List<BillingCurrency> _enabledCurrencies;
@override@JsonKey(name: 'enabled_currencies') List<BillingCurrency> get enabledCurrencies {
  if (_enabledCurrencies is EqualUnmodifiableListView) return _enabledCurrencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_enabledCurrencies);
}

@override@JsonKey(name: 'enforcement_enabled') final  bool enforcementEnabled;
@override@JsonKey(name: 'subscription_management_enabled') final  bool subscriptionManagementEnabled;
@override@JsonKey(name: 'checkout_enabled') final  bool checkoutEnabled;
 final  List<BillingPlan> _plans;
@override@JsonKey() List<BillingPlan> get plans {
  if (_plans is EqualUnmodifiableListView) return _plans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plans);
}

 final  List<BillingChannelPublic> _channels;
@override@JsonKey() List<BillingChannelPublic> get channels {
  if (_channels is EqualUnmodifiableListView) return _channels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_channels);
}


/// Create a copy of BillingPlansResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingPlansResponseCopyWith<_BillingPlansResponse> get copyWith => __$BillingPlansResponseCopyWithImpl<_BillingPlansResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingPlansResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingPlansResponse&&(identical(other.defaultCurrency, defaultCurrency) || other.defaultCurrency == defaultCurrency)&&const DeepCollectionEquality().equals(other.enabledCurrencies, _enabledCurrencies)&&(identical(other.enforcementEnabled, enforcementEnabled) || other.enforcementEnabled == enforcementEnabled)&&(identical(other.subscriptionManagementEnabled, subscriptionManagementEnabled) || other.subscriptionManagementEnabled == subscriptionManagementEnabled)&&(identical(other.checkoutEnabled, checkoutEnabled) || other.checkoutEnabled == checkoutEnabled)&&const DeepCollectionEquality().equals(other.plans, _plans)&&const DeepCollectionEquality().equals(other.channels, _channels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,defaultCurrency,const DeepCollectionEquality().hash(_enabledCurrencies),enforcementEnabled,subscriptionManagementEnabled,checkoutEnabled,const DeepCollectionEquality().hash(_plans),const DeepCollectionEquality().hash(_channels));
}

@override
String toString() {
    return 'BillingPlansResponse(defaultCurrency: $defaultCurrency, enabledCurrencies: $enabledCurrencies, enforcementEnabled: $enforcementEnabled, subscriptionManagementEnabled: $subscriptionManagementEnabled, checkoutEnabled: $checkoutEnabled, plans: $plans, channels: $channels)';
}


}

/// @nodoc
abstract mixin class _$BillingPlansResponseCopyWith<$Res> implements $BillingPlansResponseCopyWith<$Res> {
  factory _$BillingPlansResponseCopyWith(_BillingPlansResponse value, $Res Function(_BillingPlansResponse) _then) = __$BillingPlansResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'default_currency') String? defaultCurrency,@JsonKey(name: 'enabled_currencies') List<BillingCurrency> enabledCurrencies,@JsonKey(name: 'enforcement_enabled') bool enforcementEnabled,@JsonKey(name: 'subscription_management_enabled') bool subscriptionManagementEnabled,@JsonKey(name: 'checkout_enabled') bool checkoutEnabled, List<BillingPlan> plans, List<BillingChannelPublic> channels
});




}
/// @nodoc
class __$BillingPlansResponseCopyWithImpl<$Res>
    implements _$BillingPlansResponseCopyWith<$Res> {
  __$BillingPlansResponseCopyWithImpl(this._self, this._then);

  final _BillingPlansResponse _self;
  final $Res Function(_BillingPlansResponse) _then;

/// Create a copy of BillingPlansResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultCurrency = freezed,Object? enabledCurrencies = null,Object? enforcementEnabled = null,Object? subscriptionManagementEnabled = null,Object? checkoutEnabled = null,Object? plans = null,Object? channels = null,}) {
  return _then(_BillingPlansResponse(
defaultCurrency: freezed == defaultCurrency ? _self.defaultCurrency : defaultCurrency // ignore: cast_nullable_to_non_nullable
as String?,enabledCurrencies: null == enabledCurrencies ? _self._enabledCurrencies : enabledCurrencies // ignore: cast_nullable_to_non_nullable
as List<BillingCurrency>,enforcementEnabled: null == enforcementEnabled ? _self.enforcementEnabled : enforcementEnabled // ignore: cast_nullable_to_non_nullable
as bool,subscriptionManagementEnabled: null == subscriptionManagementEnabled ? _self.subscriptionManagementEnabled : subscriptionManagementEnabled // ignore: cast_nullable_to_non_nullable
as bool,checkoutEnabled: null == checkoutEnabled ? _self.checkoutEnabled : checkoutEnabled // ignore: cast_nullable_to_non_nullable
as bool,plans: null == plans ? _self._plans : plans // ignore: cast_nullable_to_non_nullable
as List<BillingPlan>,channels: null == channels ? _self._channels : channels // ignore: cast_nullable_to_non_nullable
as List<BillingChannelPublic>,
  ));
}


}


/// @nodoc
mixin _$BillingCheckoutResponse {

@JsonKey(name: 'order_id') String get orderId;@JsonKey(name: 'session_id') String get sessionId; String get channel;@JsonKey(name: 'checkout_mode') String get checkoutMode;@JsonKey(name: 'checkout_url') String get checkoutUrl;@JsonKey(name: 'qr_code_url') String? get qrCodeUrl;@JsonKey(name: 'expires_at') DateTime? get expiresAt;
/// Create a copy of BillingCheckoutResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingCheckoutResponseCopyWith<BillingCheckoutResponse> get copyWith => _$BillingCheckoutResponseCopyWithImpl<BillingCheckoutResponse>(this as BillingCheckoutResponse, _$identity);

  /// Serializes this BillingCheckoutResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillingCheckoutResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingCheckoutResponse&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.channel, _this.channel) || other.channel == _this.channel)&&(identical(other.checkoutMode, _this.checkoutMode) || other.checkoutMode == _this.checkoutMode)&&(identical(other.checkoutUrl, _this.checkoutUrl) || other.checkoutUrl == _this.checkoutUrl)&&(identical(other.qrCodeUrl, _this.qrCodeUrl) || other.qrCodeUrl == _this.qrCodeUrl)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillingCheckoutResponse;
  return Object.hash(runtimeType,_this.orderId,_this.sessionId,_this.channel,_this.checkoutMode,_this.checkoutUrl,_this.qrCodeUrl,_this.expiresAt);
}

@override
String toString() {
  final _this = this as BillingCheckoutResponse;
  return 'BillingCheckoutResponse(orderId: ${_this.orderId}, sessionId: ${_this.sessionId}, channel: ${_this.channel}, checkoutMode: ${_this.checkoutMode}, checkoutUrl: ${_this.checkoutUrl}, qrCodeUrl: ${_this.qrCodeUrl}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $BillingCheckoutResponseCopyWith<$Res>  {
  factory $BillingCheckoutResponseCopyWith(BillingCheckoutResponse value, $Res Function(BillingCheckoutResponse) _then) = _$BillingCheckoutResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'session_id') String sessionId, String channel,@JsonKey(name: 'checkout_mode') String checkoutMode,@JsonKey(name: 'checkout_url') String checkoutUrl,@JsonKey(name: 'qr_code_url') String? qrCodeUrl,@JsonKey(name: 'expires_at') DateTime? expiresAt
});




}
/// @nodoc
class _$BillingCheckoutResponseCopyWithImpl<$Res>
    implements $BillingCheckoutResponseCopyWith<$Res> {
  _$BillingCheckoutResponseCopyWithImpl(this._self, this._then);

  final BillingCheckoutResponse _self;
  final $Res Function(BillingCheckoutResponse) _then;

/// Create a copy of BillingCheckoutResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? sessionId = null,Object? channel = null,Object? checkoutMode = null,Object? checkoutUrl = null,Object? qrCodeUrl = freezed,Object? expiresAt = freezed,}) {
  return _then(BillingCheckoutResponse(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as String,checkoutMode: null == checkoutMode ? _self.checkoutMode : checkoutMode // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: null == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: freezed == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillingCheckoutResponse].
extension BillingCheckoutResponsePatterns on BillingCheckoutResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingCheckoutResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingCheckoutResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingCheckoutResponse value)  $default,){
final _that = this;
switch (_that) {
case _BillingCheckoutResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingCheckoutResponse value)?  $default,){
final _that = this;
switch (_that) {
case _BillingCheckoutResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'session_id')  String sessionId,  String channel, @JsonKey(name: 'checkout_mode')  String checkoutMode, @JsonKey(name: 'checkout_url')  String checkoutUrl, @JsonKey(name: 'qr_code_url')  String? qrCodeUrl, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingCheckoutResponse() when $default != null:
return $default(_that.orderId,_that.sessionId,_that.channel,_that.checkoutMode,_that.checkoutUrl,_that.qrCodeUrl,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'session_id')  String sessionId,  String channel, @JsonKey(name: 'checkout_mode')  String checkoutMode, @JsonKey(name: 'checkout_url')  String checkoutUrl, @JsonKey(name: 'qr_code_url')  String? qrCodeUrl, @JsonKey(name: 'expires_at')  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _BillingCheckoutResponse():
return $default(_that.orderId,_that.sessionId,_that.channel,_that.checkoutMode,_that.checkoutUrl,_that.qrCodeUrl,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'session_id')  String sessionId,  String channel, @JsonKey(name: 'checkout_mode')  String checkoutMode, @JsonKey(name: 'checkout_url')  String checkoutUrl, @JsonKey(name: 'qr_code_url')  String? qrCodeUrl, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _BillingCheckoutResponse() when $default != null:
return $default(_that.orderId,_that.sessionId,_that.channel,_that.checkoutMode,_that.checkoutUrl,_that.qrCodeUrl,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillingCheckoutResponse implements BillingCheckoutResponse {
  const _BillingCheckoutResponse({@JsonKey(name: 'order_id') required this.orderId, @JsonKey(name: 'session_id') this.sessionId = '', this.channel = '', @JsonKey(name: 'checkout_mode') this.checkoutMode = 'redirect', @JsonKey(name: 'checkout_url') this.checkoutUrl = '', @JsonKey(name: 'qr_code_url') this.qrCodeUrl, @JsonKey(name: 'expires_at') this.expiresAt});
  factory _BillingCheckoutResponse.fromJson(Map<String, dynamic> json) => _$BillingCheckoutResponseFromJson(json);

@override@JsonKey(name: 'order_id') final  String orderId;
@override@JsonKey(name: 'session_id') final  String sessionId;
@override@JsonKey() final  String channel;
@override@JsonKey(name: 'checkout_mode') final  String checkoutMode;
@override@JsonKey(name: 'checkout_url') final  String checkoutUrl;
@override@JsonKey(name: 'qr_code_url') final  String? qrCodeUrl;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;

/// Create a copy of BillingCheckoutResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingCheckoutResponseCopyWith<_BillingCheckoutResponse> get copyWith => __$BillingCheckoutResponseCopyWithImpl<_BillingCheckoutResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillingCheckoutResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingCheckoutResponse&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.channel, channel) || other.channel == channel)&&(identical(other.checkoutMode, checkoutMode) || other.checkoutMode == checkoutMode)&&(identical(other.checkoutUrl, checkoutUrl) || other.checkoutUrl == checkoutUrl)&&(identical(other.qrCodeUrl, qrCodeUrl) || other.qrCodeUrl == qrCodeUrl)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderId,sessionId,channel,checkoutMode,checkoutUrl,qrCodeUrl,expiresAt);
}

@override
String toString() {
    return 'BillingCheckoutResponse(orderId: $orderId, sessionId: $sessionId, channel: $channel, checkoutMode: $checkoutMode, checkoutUrl: $checkoutUrl, qrCodeUrl: $qrCodeUrl, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$BillingCheckoutResponseCopyWith<$Res> implements $BillingCheckoutResponseCopyWith<$Res> {
  factory _$BillingCheckoutResponseCopyWith(_BillingCheckoutResponse value, $Res Function(_BillingCheckoutResponse) _then) = __$BillingCheckoutResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'session_id') String sessionId, String channel,@JsonKey(name: 'checkout_mode') String checkoutMode,@JsonKey(name: 'checkout_url') String checkoutUrl,@JsonKey(name: 'qr_code_url') String? qrCodeUrl,@JsonKey(name: 'expires_at') DateTime? expiresAt
});




}
/// @nodoc
class __$BillingCheckoutResponseCopyWithImpl<$Res>
    implements _$BillingCheckoutResponseCopyWith<$Res> {
  __$BillingCheckoutResponseCopyWithImpl(this._self, this._then);

  final _BillingCheckoutResponse _self;
  final $Res Function(_BillingCheckoutResponse) _then;

/// Create a copy of BillingCheckoutResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? sessionId = null,Object? channel = null,Object? checkoutMode = null,Object? checkoutUrl = null,Object? qrCodeUrl = freezed,Object? expiresAt = freezed,}) {
  return _then(_BillingCheckoutResponse(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as String,checkoutMode: null == checkoutMode ? _self.checkoutMode : checkoutMode // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: null == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: freezed == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
