// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'company_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CompanyProfile {

 String get id; String get providerId; String get businessName; String get serviceLine; String get customerPhone; String? get logoUrl; bool get isDefault;
/// Create a copy of CompanyProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanyProfileCopyWith<CompanyProfile> get copyWith => _$CompanyProfileCopyWithImpl<CompanyProfile>(this as CompanyProfile, _$identity);

  /// Serializes this CompanyProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompanyProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.serviceLine, serviceLine) || other.serviceLine == serviceLine)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,providerId,businessName,serviceLine,customerPhone,logoUrl,isDefault);

@override
String toString() {
  return 'CompanyProfile(id: $id, providerId: $providerId, businessName: $businessName, serviceLine: $serviceLine, customerPhone: $customerPhone, logoUrl: $logoUrl, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class $CompanyProfileCopyWith<$Res>  {
  factory $CompanyProfileCopyWith(CompanyProfile value, $Res Function(CompanyProfile) _then) = _$CompanyProfileCopyWithImpl;
@useResult
$Res call({
 String id, String providerId, String businessName, String serviceLine, String customerPhone, String? logoUrl, bool isDefault
});




}
/// @nodoc
class _$CompanyProfileCopyWithImpl<$Res>
    implements $CompanyProfileCopyWith<$Res> {
  _$CompanyProfileCopyWithImpl(this._self, this._then);

  final CompanyProfile _self;
  final $Res Function(CompanyProfile) _then;

/// Create a copy of CompanyProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? providerId = null,Object? businessName = null,Object? serviceLine = null,Object? customerPhone = null,Object? logoUrl = freezed,Object? isDefault = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,serviceLine: null == serviceLine ? _self.serviceLine : serviceLine // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CompanyProfile].
extension CompanyProfilePatterns on CompanyProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompanyProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompanyProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompanyProfile value)  $default,){
final _that = this;
switch (_that) {
case _CompanyProfile():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompanyProfile value)?  $default,){
final _that = this;
switch (_that) {
case _CompanyProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String providerId,  String businessName,  String serviceLine,  String customerPhone,  String? logoUrl,  bool isDefault)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompanyProfile() when $default != null:
return $default(_that.id,_that.providerId,_that.businessName,_that.serviceLine,_that.customerPhone,_that.logoUrl,_that.isDefault);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String providerId,  String businessName,  String serviceLine,  String customerPhone,  String? logoUrl,  bool isDefault)  $default,) {final _that = this;
switch (_that) {
case _CompanyProfile():
return $default(_that.id,_that.providerId,_that.businessName,_that.serviceLine,_that.customerPhone,_that.logoUrl,_that.isDefault);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String providerId,  String businessName,  String serviceLine,  String customerPhone,  String? logoUrl,  bool isDefault)?  $default,) {final _that = this;
switch (_that) {
case _CompanyProfile() when $default != null:
return $default(_that.id,_that.providerId,_that.businessName,_that.serviceLine,_that.customerPhone,_that.logoUrl,_that.isDefault);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompanyProfile implements CompanyProfile {
  const _CompanyProfile({required this.id, this.providerId = '', this.businessName = '', this.serviceLine = '', this.customerPhone = '', this.logoUrl, this.isDefault = false});
  factory _CompanyProfile.fromJson(Map<String, dynamic> json) => _$CompanyProfileFromJson(json);

@override final  String id;
@override@JsonKey() final  String providerId;
@override@JsonKey() final  String businessName;
@override@JsonKey() final  String serviceLine;
@override@JsonKey() final  String customerPhone;
@override final  String? logoUrl;
@override@JsonKey() final  bool isDefault;

/// Create a copy of CompanyProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanyProfileCopyWith<_CompanyProfile> get copyWith => __$CompanyProfileCopyWithImpl<_CompanyProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanyProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompanyProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.serviceLine, serviceLine) || other.serviceLine == serviceLine)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,providerId,businessName,serviceLine,customerPhone,logoUrl,isDefault);

@override
String toString() {
  return 'CompanyProfile(id: $id, providerId: $providerId, businessName: $businessName, serviceLine: $serviceLine, customerPhone: $customerPhone, logoUrl: $logoUrl, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class _$CompanyProfileCopyWith<$Res> implements $CompanyProfileCopyWith<$Res> {
  factory _$CompanyProfileCopyWith(_CompanyProfile value, $Res Function(_CompanyProfile) _then) = __$CompanyProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String providerId, String businessName, String serviceLine, String customerPhone, String? logoUrl, bool isDefault
});




}
/// @nodoc
class __$CompanyProfileCopyWithImpl<$Res>
    implements _$CompanyProfileCopyWith<$Res> {
  __$CompanyProfileCopyWithImpl(this._self, this._then);

  final _CompanyProfile _self;
  final $Res Function(_CompanyProfile) _then;

/// Create a copy of CompanyProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? providerId = null,Object? businessName = null,Object? serviceLine = null,Object? customerPhone = null,Object? logoUrl = freezed,Object? isDefault = null,}) {
  return _then(_CompanyProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,serviceLine: null == serviceLine ? _self.serviceLine : serviceLine // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
