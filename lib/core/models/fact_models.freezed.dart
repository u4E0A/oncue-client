// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fact_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CanonicalFact {

@JsonKey(name: 'fact_id') String get factId;@JsonKey(name: 'scope_id') String get scopeId; String get label; String get definition; String get value; int get version;@JsonKey(name: 'semantic_version') int get semanticVersion; Map<String, Map<String, dynamic>> get extensions;@JsonKey(name: 'updated_at') DateTime? get updatedAt;@JsonKey(name: 'reference_count') int? get referenceCount;
/// Create a copy of CanonicalFact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CanonicalFactCopyWith<CanonicalFact> get copyWith => _$CanonicalFactCopyWithImpl<CanonicalFact>(this as CanonicalFact, _$identity);

  /// Serializes this CanonicalFact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CanonicalFact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CanonicalFact&&(identical(other.factId, _this.factId) || other.factId == _this.factId)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.definition, _this.definition) || other.definition == _this.definition)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.semanticVersion, _this.semanticVersion) || other.semanticVersion == _this.semanticVersion)&&const DeepCollectionEquality().equals(other.extensions, _this.extensions)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.referenceCount, _this.referenceCount) || other.referenceCount == _this.referenceCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CanonicalFact;
  return Object.hash(runtimeType,_this.factId,_this.scopeId,_this.label,_this.definition,_this.value,_this.version,_this.semanticVersion,const DeepCollectionEquality().hash(_this.extensions),_this.updatedAt,_this.referenceCount);
}

@override
String toString() {
  final _this = this as CanonicalFact;
  return 'CanonicalFact(factId: ${_this.factId}, scopeId: ${_this.scopeId}, label: ${_this.label}, definition: ${_this.definition}, value: ${_this.value}, version: ${_this.version}, semanticVersion: ${_this.semanticVersion}, extensions: ${_this.extensions}, updatedAt: ${_this.updatedAt}, referenceCount: ${_this.referenceCount})';
}


}

/// @nodoc
abstract mixin class $CanonicalFactCopyWith<$Res>  {
  factory $CanonicalFactCopyWith(CanonicalFact value, $Res Function(CanonicalFact) _then) = _$CanonicalFactCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'fact_id') String factId,@JsonKey(name: 'scope_id') String scopeId, String label, String definition, String value, int version,@JsonKey(name: 'semantic_version') int semanticVersion, Map<String, Map<String, dynamic>> extensions,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'reference_count') int? referenceCount
});




}
/// @nodoc
class _$CanonicalFactCopyWithImpl<$Res>
    implements $CanonicalFactCopyWith<$Res> {
  _$CanonicalFactCopyWithImpl(this._self, this._then);

  final CanonicalFact _self;
  final $Res Function(CanonicalFact) _then;

/// Create a copy of CanonicalFact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? factId = null,Object? scopeId = null,Object? label = null,Object? definition = null,Object? value = null,Object? version = null,Object? semanticVersion = null,Object? extensions = null,Object? updatedAt = freezed,Object? referenceCount = freezed,}) {
  return _then(CanonicalFact(
factId: null == factId ? _self.factId : factId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,semanticVersion: null == semanticVersion ? _self.semanticVersion : semanticVersion // ignore: cast_nullable_to_non_nullable
as int,extensions: null == extensions ? _self.extensions : extensions // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,referenceCount: freezed == referenceCount ? _self.referenceCount : referenceCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [CanonicalFact].
extension CanonicalFactPatterns on CanonicalFact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CanonicalFact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CanonicalFact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CanonicalFact value)  $default,){
final _that = this;
switch (_that) {
case _CanonicalFact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CanonicalFact value)?  $default,){
final _that = this;
switch (_that) {
case _CanonicalFact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'fact_id')  String factId, @JsonKey(name: 'scope_id')  String scopeId,  String label,  String definition,  String value,  int version, @JsonKey(name: 'semantic_version')  int semanticVersion,  Map<String, Map<String, dynamic>> extensions, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'reference_count')  int? referenceCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CanonicalFact() when $default != null:
return $default(_that.factId,_that.scopeId,_that.label,_that.definition,_that.value,_that.version,_that.semanticVersion,_that.extensions,_that.updatedAt,_that.referenceCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'fact_id')  String factId, @JsonKey(name: 'scope_id')  String scopeId,  String label,  String definition,  String value,  int version, @JsonKey(name: 'semantic_version')  int semanticVersion,  Map<String, Map<String, dynamic>> extensions, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'reference_count')  int? referenceCount)  $default,) {final _that = this;
switch (_that) {
case _CanonicalFact():
return $default(_that.factId,_that.scopeId,_that.label,_that.definition,_that.value,_that.version,_that.semanticVersion,_that.extensions,_that.updatedAt,_that.referenceCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'fact_id')  String factId, @JsonKey(name: 'scope_id')  String scopeId,  String label,  String definition,  String value,  int version, @JsonKey(name: 'semantic_version')  int semanticVersion,  Map<String, Map<String, dynamic>> extensions, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'reference_count')  int? referenceCount)?  $default,) {final _that = this;
switch (_that) {
case _CanonicalFact() when $default != null:
return $default(_that.factId,_that.scopeId,_that.label,_that.definition,_that.value,_that.version,_that.semanticVersion,_that.extensions,_that.updatedAt,_that.referenceCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CanonicalFact implements CanonicalFact {
  const _CanonicalFact({@JsonKey(name: 'fact_id') required this.factId, @JsonKey(name: 'scope_id') required this.scopeId, required this.label, required this.definition, required this.value, this.version = 1, @JsonKey(name: 'semantic_version') this.semanticVersion = 1,  Map<String, Map<String, dynamic>> extensions = const <String, Map<String, dynamic>>{}, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'reference_count') this.referenceCount}): _extensions = extensions;
  factory _CanonicalFact.fromJson(Map<String, dynamic> json) => _$CanonicalFactFromJson(json);

@override@JsonKey(name: 'fact_id') final  String factId;
@override@JsonKey(name: 'scope_id') final  String scopeId;
@override final  String label;
@override final  String definition;
@override final  String value;
@override@JsonKey() final  int version;
@override@JsonKey(name: 'semantic_version') final  int semanticVersion;
 final  Map<String, Map<String, dynamic>> _extensions;
@override@JsonKey() Map<String, Map<String, dynamic>> get extensions {
  if (_extensions is EqualUnmodifiableMapView) return _extensions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_extensions);
}

@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override@JsonKey(name: 'reference_count') final  int? referenceCount;

/// Create a copy of CanonicalFact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CanonicalFactCopyWith<_CanonicalFact> get copyWith => __$CanonicalFactCopyWithImpl<_CanonicalFact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CanonicalFactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CanonicalFact&&(identical(other.factId, factId) || other.factId == factId)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.label, label) || other.label == label)&&(identical(other.definition, definition) || other.definition == definition)&&(identical(other.value, value) || other.value == value)&&(identical(other.version, version) || other.version == version)&&(identical(other.semanticVersion, semanticVersion) || other.semanticVersion == semanticVersion)&&const DeepCollectionEquality().equals(other.extensions, _extensions)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.referenceCount, referenceCount) || other.referenceCount == referenceCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,factId,scopeId,label,definition,value,version,semanticVersion,const DeepCollectionEquality().hash(_extensions),updatedAt,referenceCount);
}

@override
String toString() {
    return 'CanonicalFact(factId: $factId, scopeId: $scopeId, label: $label, definition: $definition, value: $value, version: $version, semanticVersion: $semanticVersion, extensions: $extensions, updatedAt: $updatedAt, referenceCount: $referenceCount)';
}


}

/// @nodoc
abstract mixin class _$CanonicalFactCopyWith<$Res> implements $CanonicalFactCopyWith<$Res> {
  factory _$CanonicalFactCopyWith(_CanonicalFact value, $Res Function(_CanonicalFact) _then) = __$CanonicalFactCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'fact_id') String factId,@JsonKey(name: 'scope_id') String scopeId, String label, String definition, String value, int version,@JsonKey(name: 'semantic_version') int semanticVersion, Map<String, Map<String, dynamic>> extensions,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'reference_count') int? referenceCount
});




}
/// @nodoc
class __$CanonicalFactCopyWithImpl<$Res>
    implements _$CanonicalFactCopyWith<$Res> {
  __$CanonicalFactCopyWithImpl(this._self, this._then);

  final _CanonicalFact _self;
  final $Res Function(_CanonicalFact) _then;

/// Create a copy of CanonicalFact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? factId = null,Object? scopeId = null,Object? label = null,Object? definition = null,Object? value = null,Object? version = null,Object? semanticVersion = null,Object? extensions = null,Object? updatedAt = freezed,Object? referenceCount = freezed,}) {
  return _then(_CanonicalFact(
factId: null == factId ? _self.factId : factId // ignore: cast_nullable_to_non_nullable
as String,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,semanticVersion: null == semanticVersion ? _self.semanticVersion : semanticVersion // ignore: cast_nullable_to_non_nullable
as int,extensions: null == extensions ? _self._extensions : extensions // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,referenceCount: freezed == referenceCount ? _self.referenceCount : referenceCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$UpdateFactResponse {

 CanonicalFact get fact;@JsonKey(name: 'affected_task_ids') List<String> get affectedTaskIds;
/// Create a copy of UpdateFactResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateFactResponseCopyWith<UpdateFactResponse> get copyWith => _$UpdateFactResponseCopyWithImpl<UpdateFactResponse>(this as UpdateFactResponse, _$identity);

  /// Serializes this UpdateFactResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateFactResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateFactResponse&&(identical(other.fact, _this.fact) || other.fact == _this.fact)&&const DeepCollectionEquality().equals(other.affectedTaskIds, _this.affectedTaskIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateFactResponse;
  return Object.hash(runtimeType,_this.fact,const DeepCollectionEquality().hash(_this.affectedTaskIds));
}

@override
String toString() {
  final _this = this as UpdateFactResponse;
  return 'UpdateFactResponse(fact: ${_this.fact}, affectedTaskIds: ${_this.affectedTaskIds})';
}


}

/// @nodoc
abstract mixin class $UpdateFactResponseCopyWith<$Res>  {
  factory $UpdateFactResponseCopyWith(UpdateFactResponse value, $Res Function(UpdateFactResponse) _then) = _$UpdateFactResponseCopyWithImpl;
@useResult
$Res call({
 CanonicalFact fact,@JsonKey(name: 'affected_task_ids') List<String> affectedTaskIds
});


$CanonicalFactCopyWith<$Res> get fact;

}
/// @nodoc
class _$UpdateFactResponseCopyWithImpl<$Res>
    implements $UpdateFactResponseCopyWith<$Res> {
  _$UpdateFactResponseCopyWithImpl(this._self, this._then);

  final UpdateFactResponse _self;
  final $Res Function(UpdateFactResponse) _then;

/// Create a copy of UpdateFactResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fact = null,Object? affectedTaskIds = null,}) {
  return _then(UpdateFactResponse(
fact: null == fact ? _self.fact : fact // ignore: cast_nullable_to_non_nullable
as CanonicalFact,affectedTaskIds: null == affectedTaskIds ? _self.affectedTaskIds : affectedTaskIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of UpdateFactResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CanonicalFactCopyWith<$Res> get fact {
  
  return $CanonicalFactCopyWith<$Res>(_self.fact, (value) {
    return _then(_self.copyWith(fact: value));
  });
}
}


/// Adds pattern-matching-related methods to [UpdateFactResponse].
extension UpdateFactResponsePatterns on UpdateFactResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateFactResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateFactResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateFactResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpdateFactResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateFactResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateFactResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CanonicalFact fact, @JsonKey(name: 'affected_task_ids')  List<String> affectedTaskIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateFactResponse() when $default != null:
return $default(_that.fact,_that.affectedTaskIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CanonicalFact fact, @JsonKey(name: 'affected_task_ids')  List<String> affectedTaskIds)  $default,) {final _that = this;
switch (_that) {
case _UpdateFactResponse():
return $default(_that.fact,_that.affectedTaskIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CanonicalFact fact, @JsonKey(name: 'affected_task_ids')  List<String> affectedTaskIds)?  $default,) {final _that = this;
switch (_that) {
case _UpdateFactResponse() when $default != null:
return $default(_that.fact,_that.affectedTaskIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateFactResponse implements UpdateFactResponse {
  const _UpdateFactResponse({required this.fact, @JsonKey(name: 'affected_task_ids')  List<String> affectedTaskIds = const <String>[]}): _affectedTaskIds = affectedTaskIds;
  factory _UpdateFactResponse.fromJson(Map<String, dynamic> json) => _$UpdateFactResponseFromJson(json);

@override final  CanonicalFact fact;
 final  List<String> _affectedTaskIds;
@override@JsonKey(name: 'affected_task_ids') List<String> get affectedTaskIds {
  if (_affectedTaskIds is EqualUnmodifiableListView) return _affectedTaskIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_affectedTaskIds);
}


/// Create a copy of UpdateFactResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateFactResponseCopyWith<_UpdateFactResponse> get copyWith => __$UpdateFactResponseCopyWithImpl<_UpdateFactResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateFactResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateFactResponse&&(identical(other.fact, fact) || other.fact == fact)&&const DeepCollectionEquality().equals(other.affectedTaskIds, _affectedTaskIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fact,const DeepCollectionEquality().hash(_affectedTaskIds));
}

@override
String toString() {
    return 'UpdateFactResponse(fact: $fact, affectedTaskIds: $affectedTaskIds)';
}


}

/// @nodoc
abstract mixin class _$UpdateFactResponseCopyWith<$Res> implements $UpdateFactResponseCopyWith<$Res> {
  factory _$UpdateFactResponseCopyWith(_UpdateFactResponse value, $Res Function(_UpdateFactResponse) _then) = __$UpdateFactResponseCopyWithImpl;
@override @useResult
$Res call({
 CanonicalFact fact,@JsonKey(name: 'affected_task_ids') List<String> affectedTaskIds
});


@override $CanonicalFactCopyWith<$Res> get fact;

}
/// @nodoc
class __$UpdateFactResponseCopyWithImpl<$Res>
    implements _$UpdateFactResponseCopyWith<$Res> {
  __$UpdateFactResponseCopyWithImpl(this._self, this._then);

  final _UpdateFactResponse _self;
  final $Res Function(_UpdateFactResponse) _then;

/// Create a copy of UpdateFactResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fact = null,Object? affectedTaskIds = null,}) {
  return _then(_UpdateFactResponse(
fact: null == fact ? _self.fact : fact // ignore: cast_nullable_to_non_nullable
as CanonicalFact,affectedTaskIds: null == affectedTaskIds ? _self._affectedTaskIds : affectedTaskIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of UpdateFactResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CanonicalFactCopyWith<$Res> get fact {
  
  return $CanonicalFactCopyWith<$Res>(_self.fact, (value) {
    return _then(_self.copyWith(fact: value));
  });
}
}

// dart format on
