// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProviderProfile {

 String get businessName; String get serviceLine; String get customerPhone; String? get accountPhone; String? get googleEmail; String? get googlePictureUrl; bool get hasAccount; bool get hasPin; bool get hasLogo; bool get hasPayoutAccount; String? get payoutBankName; String? get payoutAccountLast4;
/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderProfileCopyWith<ProviderProfile> get copyWith => _$ProviderProfileCopyWithImpl<ProviderProfile>(this as ProviderProfile, _$identity);

  /// Serializes this ProviderProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderProfile&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.serviceLine, serviceLine) || other.serviceLine == serviceLine)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.accountPhone, accountPhone) || other.accountPhone == accountPhone)&&(identical(other.googleEmail, googleEmail) || other.googleEmail == googleEmail)&&(identical(other.googlePictureUrl, googlePictureUrl) || other.googlePictureUrl == googlePictureUrl)&&(identical(other.hasAccount, hasAccount) || other.hasAccount == hasAccount)&&(identical(other.hasPin, hasPin) || other.hasPin == hasPin)&&(identical(other.hasLogo, hasLogo) || other.hasLogo == hasLogo)&&(identical(other.hasPayoutAccount, hasPayoutAccount) || other.hasPayoutAccount == hasPayoutAccount)&&(identical(other.payoutBankName, payoutBankName) || other.payoutBankName == payoutBankName)&&(identical(other.payoutAccountLast4, payoutAccountLast4) || other.payoutAccountLast4 == payoutAccountLast4));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,businessName,serviceLine,customerPhone,accountPhone,googleEmail,googlePictureUrl,hasAccount,hasPin,hasLogo,hasPayoutAccount,payoutBankName,payoutAccountLast4);

@override
String toString() {
  return 'ProviderProfile(businessName: $businessName, serviceLine: $serviceLine, customerPhone: $customerPhone, accountPhone: $accountPhone, googleEmail: $googleEmail, googlePictureUrl: $googlePictureUrl, hasAccount: $hasAccount, hasPin: $hasPin, hasLogo: $hasLogo, hasPayoutAccount: $hasPayoutAccount, payoutBankName: $payoutBankName, payoutAccountLast4: $payoutAccountLast4)';
}


}

/// @nodoc
abstract mixin class $ProviderProfileCopyWith<$Res>  {
  factory $ProviderProfileCopyWith(ProviderProfile value, $Res Function(ProviderProfile) _then) = _$ProviderProfileCopyWithImpl;
@useResult
$Res call({
 String businessName, String serviceLine, String customerPhone, String? accountPhone, String? googleEmail, String? googlePictureUrl, bool hasAccount, bool hasPin, bool hasLogo, bool hasPayoutAccount, String? payoutBankName, String? payoutAccountLast4
});




}
/// @nodoc
class _$ProviderProfileCopyWithImpl<$Res>
    implements $ProviderProfileCopyWith<$Res> {
  _$ProviderProfileCopyWithImpl(this._self, this._then);

  final ProviderProfile _self;
  final $Res Function(ProviderProfile) _then;

/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? businessName = null,Object? serviceLine = null,Object? customerPhone = null,Object? accountPhone = freezed,Object? googleEmail = freezed,Object? googlePictureUrl = freezed,Object? hasAccount = null,Object? hasPin = null,Object? hasLogo = null,Object? hasPayoutAccount = null,Object? payoutBankName = freezed,Object? payoutAccountLast4 = freezed,}) {
  return _then(_self.copyWith(
businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,serviceLine: null == serviceLine ? _self.serviceLine : serviceLine // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,accountPhone: freezed == accountPhone ? _self.accountPhone : accountPhone // ignore: cast_nullable_to_non_nullable
as String?,googleEmail: freezed == googleEmail ? _self.googleEmail : googleEmail // ignore: cast_nullable_to_non_nullable
as String?,googlePictureUrl: freezed == googlePictureUrl ? _self.googlePictureUrl : googlePictureUrl // ignore: cast_nullable_to_non_nullable
as String?,hasAccount: null == hasAccount ? _self.hasAccount : hasAccount // ignore: cast_nullable_to_non_nullable
as bool,hasPin: null == hasPin ? _self.hasPin : hasPin // ignore: cast_nullable_to_non_nullable
as bool,hasLogo: null == hasLogo ? _self.hasLogo : hasLogo // ignore: cast_nullable_to_non_nullable
as bool,hasPayoutAccount: null == hasPayoutAccount ? _self.hasPayoutAccount : hasPayoutAccount // ignore: cast_nullable_to_non_nullable
as bool,payoutBankName: freezed == payoutBankName ? _self.payoutBankName : payoutBankName // ignore: cast_nullable_to_non_nullable
as String?,payoutAccountLast4: freezed == payoutAccountLast4 ? _self.payoutAccountLast4 : payoutAccountLast4 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderProfile].
extension ProviderProfilePatterns on ProviderProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderProfile value)  $default,){
final _that = this;
switch (_that) {
case _ProviderProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderProfile value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String businessName,  String serviceLine,  String customerPhone,  String? accountPhone,  String? googleEmail,  String? googlePictureUrl,  bool hasAccount,  bool hasPin,  bool hasLogo,  bool hasPayoutAccount,  String? payoutBankName,  String? payoutAccountLast4)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
return $default(_that.businessName,_that.serviceLine,_that.customerPhone,_that.accountPhone,_that.googleEmail,_that.googlePictureUrl,_that.hasAccount,_that.hasPin,_that.hasLogo,_that.hasPayoutAccount,_that.payoutBankName,_that.payoutAccountLast4);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String businessName,  String serviceLine,  String customerPhone,  String? accountPhone,  String? googleEmail,  String? googlePictureUrl,  bool hasAccount,  bool hasPin,  bool hasLogo,  bool hasPayoutAccount,  String? payoutBankName,  String? payoutAccountLast4)  $default,) {final _that = this;
switch (_that) {
case _ProviderProfile():
return $default(_that.businessName,_that.serviceLine,_that.customerPhone,_that.accountPhone,_that.googleEmail,_that.googlePictureUrl,_that.hasAccount,_that.hasPin,_that.hasLogo,_that.hasPayoutAccount,_that.payoutBankName,_that.payoutAccountLast4);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String businessName,  String serviceLine,  String customerPhone,  String? accountPhone,  String? googleEmail,  String? googlePictureUrl,  bool hasAccount,  bool hasPin,  bool hasLogo,  bool hasPayoutAccount,  String? payoutBankName,  String? payoutAccountLast4)?  $default,) {final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
return $default(_that.businessName,_that.serviceLine,_that.customerPhone,_that.accountPhone,_that.googleEmail,_that.googlePictureUrl,_that.hasAccount,_that.hasPin,_that.hasLogo,_that.hasPayoutAccount,_that.payoutBankName,_that.payoutAccountLast4);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProviderProfile implements ProviderProfile {
  const _ProviderProfile({this.businessName = '', this.serviceLine = '', this.customerPhone = '', this.accountPhone, this.googleEmail, this.googlePictureUrl, this.hasAccount = false, this.hasPin = false, this.hasLogo = false, this.hasPayoutAccount = false, this.payoutBankName, this.payoutAccountLast4});
  factory _ProviderProfile.fromJson(Map<String, dynamic> json) => _$ProviderProfileFromJson(json);

@override@JsonKey() final  String businessName;
@override@JsonKey() final  String serviceLine;
@override@JsonKey() final  String customerPhone;
@override final  String? accountPhone;
@override final  String? googleEmail;
@override final  String? googlePictureUrl;
@override@JsonKey() final  bool hasAccount;
@override@JsonKey() final  bool hasPin;
@override@JsonKey() final  bool hasLogo;
@override@JsonKey() final  bool hasPayoutAccount;
@override final  String? payoutBankName;
@override final  String? payoutAccountLast4;

/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderProfileCopyWith<_ProviderProfile> get copyWith => __$ProviderProfileCopyWithImpl<_ProviderProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderProfile&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.serviceLine, serviceLine) || other.serviceLine == serviceLine)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.accountPhone, accountPhone) || other.accountPhone == accountPhone)&&(identical(other.googleEmail, googleEmail) || other.googleEmail == googleEmail)&&(identical(other.googlePictureUrl, googlePictureUrl) || other.googlePictureUrl == googlePictureUrl)&&(identical(other.hasAccount, hasAccount) || other.hasAccount == hasAccount)&&(identical(other.hasPin, hasPin) || other.hasPin == hasPin)&&(identical(other.hasLogo, hasLogo) || other.hasLogo == hasLogo)&&(identical(other.hasPayoutAccount, hasPayoutAccount) || other.hasPayoutAccount == hasPayoutAccount)&&(identical(other.payoutBankName, payoutBankName) || other.payoutBankName == payoutBankName)&&(identical(other.payoutAccountLast4, payoutAccountLast4) || other.payoutAccountLast4 == payoutAccountLast4));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,businessName,serviceLine,customerPhone,accountPhone,googleEmail,googlePictureUrl,hasAccount,hasPin,hasLogo,hasPayoutAccount,payoutBankName,payoutAccountLast4);

@override
String toString() {
  return 'ProviderProfile(businessName: $businessName, serviceLine: $serviceLine, customerPhone: $customerPhone, accountPhone: $accountPhone, googleEmail: $googleEmail, googlePictureUrl: $googlePictureUrl, hasAccount: $hasAccount, hasPin: $hasPin, hasLogo: $hasLogo, hasPayoutAccount: $hasPayoutAccount, payoutBankName: $payoutBankName, payoutAccountLast4: $payoutAccountLast4)';
}


}

/// @nodoc
abstract mixin class _$ProviderProfileCopyWith<$Res> implements $ProviderProfileCopyWith<$Res> {
  factory _$ProviderProfileCopyWith(_ProviderProfile value, $Res Function(_ProviderProfile) _then) = __$ProviderProfileCopyWithImpl;
@override @useResult
$Res call({
 String businessName, String serviceLine, String customerPhone, String? accountPhone, String? googleEmail, String? googlePictureUrl, bool hasAccount, bool hasPin, bool hasLogo, bool hasPayoutAccount, String? payoutBankName, String? payoutAccountLast4
});




}
/// @nodoc
class __$ProviderProfileCopyWithImpl<$Res>
    implements _$ProviderProfileCopyWith<$Res> {
  __$ProviderProfileCopyWithImpl(this._self, this._then);

  final _ProviderProfile _self;
  final $Res Function(_ProviderProfile) _then;

/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? businessName = null,Object? serviceLine = null,Object? customerPhone = null,Object? accountPhone = freezed,Object? googleEmail = freezed,Object? googlePictureUrl = freezed,Object? hasAccount = null,Object? hasPin = null,Object? hasLogo = null,Object? hasPayoutAccount = null,Object? payoutBankName = freezed,Object? payoutAccountLast4 = freezed,}) {
  return _then(_ProviderProfile(
businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,serviceLine: null == serviceLine ? _self.serviceLine : serviceLine // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,accountPhone: freezed == accountPhone ? _self.accountPhone : accountPhone // ignore: cast_nullable_to_non_nullable
as String?,googleEmail: freezed == googleEmail ? _self.googleEmail : googleEmail // ignore: cast_nullable_to_non_nullable
as String?,googlePictureUrl: freezed == googlePictureUrl ? _self.googlePictureUrl : googlePictureUrl // ignore: cast_nullable_to_non_nullable
as String?,hasAccount: null == hasAccount ? _self.hasAccount : hasAccount // ignore: cast_nullable_to_non_nullable
as bool,hasPin: null == hasPin ? _self.hasPin : hasPin // ignore: cast_nullable_to_non_nullable
as bool,hasLogo: null == hasLogo ? _self.hasLogo : hasLogo // ignore: cast_nullable_to_non_nullable
as bool,hasPayoutAccount: null == hasPayoutAccount ? _self.hasPayoutAccount : hasPayoutAccount // ignore: cast_nullable_to_non_nullable
as bool,payoutBankName: freezed == payoutBankName ? _self.payoutBankName : payoutBankName // ignore: cast_nullable_to_non_nullable
as String?,payoutAccountLast4: freezed == payoutAccountLast4 ? _self.payoutAccountLast4 : payoutAccountLast4 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
