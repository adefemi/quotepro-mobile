// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payout_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayoutAccount {

 String get id; String get providerId; String get bankName; String get accountLast4; String? get accountName; bool get isDefault;
/// Create a copy of PayoutAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayoutAccountCopyWith<PayoutAccount> get copyWith => _$PayoutAccountCopyWithImpl<PayoutAccount>(this as PayoutAccount, _$identity);

  /// Serializes this PayoutAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayoutAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.accountLast4, accountLast4) || other.accountLast4 == accountLast4)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,providerId,bankName,accountLast4,accountName,isDefault);

@override
String toString() {
  return 'PayoutAccount(id: $id, providerId: $providerId, bankName: $bankName, accountLast4: $accountLast4, accountName: $accountName, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class $PayoutAccountCopyWith<$Res>  {
  factory $PayoutAccountCopyWith(PayoutAccount value, $Res Function(PayoutAccount) _then) = _$PayoutAccountCopyWithImpl;
@useResult
$Res call({
 String id, String providerId, String bankName, String accountLast4, String? accountName, bool isDefault
});




}
/// @nodoc
class _$PayoutAccountCopyWithImpl<$Res>
    implements $PayoutAccountCopyWith<$Res> {
  _$PayoutAccountCopyWithImpl(this._self, this._then);

  final PayoutAccount _self;
  final $Res Function(PayoutAccount) _then;

/// Create a copy of PayoutAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? providerId = null,Object? bankName = null,Object? accountLast4 = null,Object? accountName = freezed,Object? isDefault = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,accountLast4: null == accountLast4 ? _self.accountLast4 : accountLast4 // ignore: cast_nullable_to_non_nullable
as String,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PayoutAccount].
extension PayoutAccountPatterns on PayoutAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayoutAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayoutAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayoutAccount value)  $default,){
final _that = this;
switch (_that) {
case _PayoutAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayoutAccount value)?  $default,){
final _that = this;
switch (_that) {
case _PayoutAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String providerId,  String bankName,  String accountLast4,  String? accountName,  bool isDefault)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayoutAccount() when $default != null:
return $default(_that.id,_that.providerId,_that.bankName,_that.accountLast4,_that.accountName,_that.isDefault);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String providerId,  String bankName,  String accountLast4,  String? accountName,  bool isDefault)  $default,) {final _that = this;
switch (_that) {
case _PayoutAccount():
return $default(_that.id,_that.providerId,_that.bankName,_that.accountLast4,_that.accountName,_that.isDefault);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String providerId,  String bankName,  String accountLast4,  String? accountName,  bool isDefault)?  $default,) {final _that = this;
switch (_that) {
case _PayoutAccount() when $default != null:
return $default(_that.id,_that.providerId,_that.bankName,_that.accountLast4,_that.accountName,_that.isDefault);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PayoutAccount implements PayoutAccount {
  const _PayoutAccount({required this.id, this.providerId = '', this.bankName = '', this.accountLast4 = '', this.accountName, this.isDefault = false});
  factory _PayoutAccount.fromJson(Map<String, dynamic> json) => _$PayoutAccountFromJson(json);

@override final  String id;
@override@JsonKey() final  String providerId;
@override@JsonKey() final  String bankName;
@override@JsonKey() final  String accountLast4;
@override final  String? accountName;
@override@JsonKey() final  bool isDefault;

/// Create a copy of PayoutAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayoutAccountCopyWith<_PayoutAccount> get copyWith => __$PayoutAccountCopyWithImpl<_PayoutAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayoutAccountToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayoutAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.accountLast4, accountLast4) || other.accountLast4 == accountLast4)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,providerId,bankName,accountLast4,accountName,isDefault);

@override
String toString() {
  return 'PayoutAccount(id: $id, providerId: $providerId, bankName: $bankName, accountLast4: $accountLast4, accountName: $accountName, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class _$PayoutAccountCopyWith<$Res> implements $PayoutAccountCopyWith<$Res> {
  factory _$PayoutAccountCopyWith(_PayoutAccount value, $Res Function(_PayoutAccount) _then) = __$PayoutAccountCopyWithImpl;
@override @useResult
$Res call({
 String id, String providerId, String bankName, String accountLast4, String? accountName, bool isDefault
});




}
/// @nodoc
class __$PayoutAccountCopyWithImpl<$Res>
    implements _$PayoutAccountCopyWith<$Res> {
  __$PayoutAccountCopyWithImpl(this._self, this._then);

  final _PayoutAccount _self;
  final $Res Function(_PayoutAccount) _then;

/// Create a copy of PayoutAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? providerId = null,Object? bankName = null,Object? accountLast4 = null,Object? accountName = freezed,Object? isDefault = null,}) {
  return _then(_PayoutAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,accountLast4: null == accountLast4 ? _self.accountLast4 : accountLast4 // ignore: cast_nullable_to_non_nullable
as String,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
