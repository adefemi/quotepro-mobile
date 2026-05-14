// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quote_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuoteLineItem {

 String get id; String get title; String get quantityLabel; int get unitAmount; int get totalAmount;
/// Create a copy of QuoteLineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteLineItemCopyWith<QuoteLineItem> get copyWith => _$QuoteLineItemCopyWithImpl<QuoteLineItem>(this as QuoteLineItem, _$identity);

  /// Serializes this QuoteLineItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteLineItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.quantityLabel, quantityLabel) || other.quantityLabel == quantityLabel)&&(identical(other.unitAmount, unitAmount) || other.unitAmount == unitAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,quantityLabel,unitAmount,totalAmount);

@override
String toString() {
  return 'QuoteLineItem(id: $id, title: $title, quantityLabel: $quantityLabel, unitAmount: $unitAmount, totalAmount: $totalAmount)';
}


}

/// @nodoc
abstract mixin class $QuoteLineItemCopyWith<$Res>  {
  factory $QuoteLineItemCopyWith(QuoteLineItem value, $Res Function(QuoteLineItem) _then) = _$QuoteLineItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, String quantityLabel, int unitAmount, int totalAmount
});




}
/// @nodoc
class _$QuoteLineItemCopyWithImpl<$Res>
    implements $QuoteLineItemCopyWith<$Res> {
  _$QuoteLineItemCopyWithImpl(this._self, this._then);

  final QuoteLineItem _self;
  final $Res Function(QuoteLineItem) _then;

/// Create a copy of QuoteLineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? quantityLabel = null,Object? unitAmount = null,Object? totalAmount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,quantityLabel: null == quantityLabel ? _self.quantityLabel : quantityLabel // ignore: cast_nullable_to_non_nullable
as String,unitAmount: null == unitAmount ? _self.unitAmount : unitAmount // ignore: cast_nullable_to_non_nullable
as int,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [QuoteLineItem].
extension QuoteLineItemPatterns on QuoteLineItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuoteLineItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuoteLineItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuoteLineItem value)  $default,){
final _that = this;
switch (_that) {
case _QuoteLineItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuoteLineItem value)?  $default,){
final _that = this;
switch (_that) {
case _QuoteLineItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String quantityLabel,  int unitAmount,  int totalAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuoteLineItem() when $default != null:
return $default(_that.id,_that.title,_that.quantityLabel,_that.unitAmount,_that.totalAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String quantityLabel,  int unitAmount,  int totalAmount)  $default,) {final _that = this;
switch (_that) {
case _QuoteLineItem():
return $default(_that.id,_that.title,_that.quantityLabel,_that.unitAmount,_that.totalAmount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String quantityLabel,  int unitAmount,  int totalAmount)?  $default,) {final _that = this;
switch (_that) {
case _QuoteLineItem() when $default != null:
return $default(_that.id,_that.title,_that.quantityLabel,_that.unitAmount,_that.totalAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuoteLineItem implements QuoteLineItem {
  const _QuoteLineItem({required this.id, required this.title, required this.quantityLabel, required this.unitAmount, required this.totalAmount});
  factory _QuoteLineItem.fromJson(Map<String, dynamic> json) => _$QuoteLineItemFromJson(json);

@override final  String id;
@override final  String title;
@override final  String quantityLabel;
@override final  int unitAmount;
@override final  int totalAmount;

/// Create a copy of QuoteLineItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteLineItemCopyWith<_QuoteLineItem> get copyWith => __$QuoteLineItemCopyWithImpl<_QuoteLineItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteLineItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuoteLineItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.quantityLabel, quantityLabel) || other.quantityLabel == quantityLabel)&&(identical(other.unitAmount, unitAmount) || other.unitAmount == unitAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,quantityLabel,unitAmount,totalAmount);

@override
String toString() {
  return 'QuoteLineItem(id: $id, title: $title, quantityLabel: $quantityLabel, unitAmount: $unitAmount, totalAmount: $totalAmount)';
}


}

/// @nodoc
abstract mixin class _$QuoteLineItemCopyWith<$Res> implements $QuoteLineItemCopyWith<$Res> {
  factory _$QuoteLineItemCopyWith(_QuoteLineItem value, $Res Function(_QuoteLineItem) _then) = __$QuoteLineItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String quantityLabel, int unitAmount, int totalAmount
});




}
/// @nodoc
class __$QuoteLineItemCopyWithImpl<$Res>
    implements _$QuoteLineItemCopyWith<$Res> {
  __$QuoteLineItemCopyWithImpl(this._self, this._then);

  final _QuoteLineItem _self;
  final $Res Function(_QuoteLineItem) _then;

/// Create a copy of QuoteLineItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? quantityLabel = null,Object? unitAmount = null,Object? totalAmount = null,}) {
  return _then(_QuoteLineItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,quantityLabel: null == quantityLabel ? _self.quantityLabel : quantityLabel // ignore: cast_nullable_to_non_nullable
as String,unitAmount: null == unitAmount ? _self.unitAmount : unitAmount // ignore: cast_nullable_to_non_nullable
as int,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$QuoteDraft {

 String get id; String get publicSlug; String get customerName; String get customerPhone; String get customerLocation; String get companyId; String get companyName; String get companyServiceLine; String? get companyLogoUrl; String get jobTitle; String get prompt; bool get collectDeposit; String get status; String? get validUntil; double get vatRate; List<QuoteLineItem> get items;
/// Create a copy of QuoteDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteDraftCopyWith<QuoteDraft> get copyWith => _$QuoteDraftCopyWithImpl<QuoteDraft>(this as QuoteDraft, _$identity);

  /// Serializes this QuoteDraft to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.publicSlug, publicSlug) || other.publicSlug == publicSlug)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.customerLocation, customerLocation) || other.customerLocation == customerLocation)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.companyServiceLine, companyServiceLine) || other.companyServiceLine == companyServiceLine)&&(identical(other.companyLogoUrl, companyLogoUrl) || other.companyLogoUrl == companyLogoUrl)&&(identical(other.jobTitle, jobTitle) || other.jobTitle == jobTitle)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.collectDeposit, collectDeposit) || other.collectDeposit == collectDeposit)&&(identical(other.status, status) || other.status == status)&&(identical(other.validUntil, validUntil) || other.validUntil == validUntil)&&(identical(other.vatRate, vatRate) || other.vatRate == vatRate)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,publicSlug,customerName,customerPhone,customerLocation,companyId,companyName,companyServiceLine,companyLogoUrl,jobTitle,prompt,collectDeposit,status,validUntil,vatRate,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'QuoteDraft(id: $id, publicSlug: $publicSlug, customerName: $customerName, customerPhone: $customerPhone, customerLocation: $customerLocation, companyId: $companyId, companyName: $companyName, companyServiceLine: $companyServiceLine, companyLogoUrl: $companyLogoUrl, jobTitle: $jobTitle, prompt: $prompt, collectDeposit: $collectDeposit, status: $status, validUntil: $validUntil, vatRate: $vatRate, items: $items)';
}


}

/// @nodoc
abstract mixin class $QuoteDraftCopyWith<$Res>  {
  factory $QuoteDraftCopyWith(QuoteDraft value, $Res Function(QuoteDraft) _then) = _$QuoteDraftCopyWithImpl;
@useResult
$Res call({
 String id, String publicSlug, String customerName, String customerPhone, String customerLocation, String companyId, String companyName, String companyServiceLine, String? companyLogoUrl, String jobTitle, String prompt, bool collectDeposit, String status, String? validUntil, double vatRate, List<QuoteLineItem> items
});




}
/// @nodoc
class _$QuoteDraftCopyWithImpl<$Res>
    implements $QuoteDraftCopyWith<$Res> {
  _$QuoteDraftCopyWithImpl(this._self, this._then);

  final QuoteDraft _self;
  final $Res Function(QuoteDraft) _then;

/// Create a copy of QuoteDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? publicSlug = null,Object? customerName = null,Object? customerPhone = null,Object? customerLocation = null,Object? companyId = null,Object? companyName = null,Object? companyServiceLine = null,Object? companyLogoUrl = freezed,Object? jobTitle = null,Object? prompt = null,Object? collectDeposit = null,Object? status = null,Object? validUntil = freezed,Object? vatRate = null,Object? items = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,publicSlug: null == publicSlug ? _self.publicSlug : publicSlug // ignore: cast_nullable_to_non_nullable
as String,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,customerLocation: null == customerLocation ? _self.customerLocation : customerLocation // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,companyServiceLine: null == companyServiceLine ? _self.companyServiceLine : companyServiceLine // ignore: cast_nullable_to_non_nullable
as String,companyLogoUrl: freezed == companyLogoUrl ? _self.companyLogoUrl : companyLogoUrl // ignore: cast_nullable_to_non_nullable
as String?,jobTitle: null == jobTitle ? _self.jobTitle : jobTitle // ignore: cast_nullable_to_non_nullable
as String,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,collectDeposit: null == collectDeposit ? _self.collectDeposit : collectDeposit // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as String?,vatRate: null == vatRate ? _self.vatRate : vatRate // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<QuoteLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [QuoteDraft].
extension QuoteDraftPatterns on QuoteDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuoteDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuoteDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuoteDraft value)  $default,){
final _that = this;
switch (_that) {
case _QuoteDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuoteDraft value)?  $default,){
final _that = this;
switch (_that) {
case _QuoteDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String publicSlug,  String customerName,  String customerPhone,  String customerLocation,  String companyId,  String companyName,  String companyServiceLine,  String? companyLogoUrl,  String jobTitle,  String prompt,  bool collectDeposit,  String status,  String? validUntil,  double vatRate,  List<QuoteLineItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuoteDraft() when $default != null:
return $default(_that.id,_that.publicSlug,_that.customerName,_that.customerPhone,_that.customerLocation,_that.companyId,_that.companyName,_that.companyServiceLine,_that.companyLogoUrl,_that.jobTitle,_that.prompt,_that.collectDeposit,_that.status,_that.validUntil,_that.vatRate,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String publicSlug,  String customerName,  String customerPhone,  String customerLocation,  String companyId,  String companyName,  String companyServiceLine,  String? companyLogoUrl,  String jobTitle,  String prompt,  bool collectDeposit,  String status,  String? validUntil,  double vatRate,  List<QuoteLineItem> items)  $default,) {final _that = this;
switch (_that) {
case _QuoteDraft():
return $default(_that.id,_that.publicSlug,_that.customerName,_that.customerPhone,_that.customerLocation,_that.companyId,_that.companyName,_that.companyServiceLine,_that.companyLogoUrl,_that.jobTitle,_that.prompt,_that.collectDeposit,_that.status,_that.validUntil,_that.vatRate,_that.items);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String publicSlug,  String customerName,  String customerPhone,  String customerLocation,  String companyId,  String companyName,  String companyServiceLine,  String? companyLogoUrl,  String jobTitle,  String prompt,  bool collectDeposit,  String status,  String? validUntil,  double vatRate,  List<QuoteLineItem> items)?  $default,) {final _that = this;
switch (_that) {
case _QuoteDraft() when $default != null:
return $default(_that.id,_that.publicSlug,_that.customerName,_that.customerPhone,_that.customerLocation,_that.companyId,_that.companyName,_that.companyServiceLine,_that.companyLogoUrl,_that.jobTitle,_that.prompt,_that.collectDeposit,_that.status,_that.validUntil,_that.vatRate,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuoteDraft implements QuoteDraft {
  const _QuoteDraft({required this.id, this.publicSlug = '', this.customerName = '', this.customerPhone = '', this.customerLocation = '', this.companyId = '', this.companyName = '', this.companyServiceLine = '', this.companyLogoUrl, this.jobTitle = '', this.prompt = '', this.collectDeposit = true, this.status = 'draft', this.validUntil, this.vatRate = 0.075, final  List<QuoteLineItem> items = const <QuoteLineItem>[]}): _items = items;
  factory _QuoteDraft.fromJson(Map<String, dynamic> json) => _$QuoteDraftFromJson(json);

@override final  String id;
@override@JsonKey() final  String publicSlug;
@override@JsonKey() final  String customerName;
@override@JsonKey() final  String customerPhone;
@override@JsonKey() final  String customerLocation;
@override@JsonKey() final  String companyId;
@override@JsonKey() final  String companyName;
@override@JsonKey() final  String companyServiceLine;
@override final  String? companyLogoUrl;
@override@JsonKey() final  String jobTitle;
@override@JsonKey() final  String prompt;
@override@JsonKey() final  bool collectDeposit;
@override@JsonKey() final  String status;
@override final  String? validUntil;
@override@JsonKey() final  double vatRate;
 final  List<QuoteLineItem> _items;
@override@JsonKey() List<QuoteLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of QuoteDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteDraftCopyWith<_QuoteDraft> get copyWith => __$QuoteDraftCopyWithImpl<_QuoteDraft>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteDraftToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuoteDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.publicSlug, publicSlug) || other.publicSlug == publicSlug)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.customerLocation, customerLocation) || other.customerLocation == customerLocation)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.companyServiceLine, companyServiceLine) || other.companyServiceLine == companyServiceLine)&&(identical(other.companyLogoUrl, companyLogoUrl) || other.companyLogoUrl == companyLogoUrl)&&(identical(other.jobTitle, jobTitle) || other.jobTitle == jobTitle)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.collectDeposit, collectDeposit) || other.collectDeposit == collectDeposit)&&(identical(other.status, status) || other.status == status)&&(identical(other.validUntil, validUntil) || other.validUntil == validUntil)&&(identical(other.vatRate, vatRate) || other.vatRate == vatRate)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,publicSlug,customerName,customerPhone,customerLocation,companyId,companyName,companyServiceLine,companyLogoUrl,jobTitle,prompt,collectDeposit,status,validUntil,vatRate,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'QuoteDraft(id: $id, publicSlug: $publicSlug, customerName: $customerName, customerPhone: $customerPhone, customerLocation: $customerLocation, companyId: $companyId, companyName: $companyName, companyServiceLine: $companyServiceLine, companyLogoUrl: $companyLogoUrl, jobTitle: $jobTitle, prompt: $prompt, collectDeposit: $collectDeposit, status: $status, validUntil: $validUntil, vatRate: $vatRate, items: $items)';
}


}

/// @nodoc
abstract mixin class _$QuoteDraftCopyWith<$Res> implements $QuoteDraftCopyWith<$Res> {
  factory _$QuoteDraftCopyWith(_QuoteDraft value, $Res Function(_QuoteDraft) _then) = __$QuoteDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, String publicSlug, String customerName, String customerPhone, String customerLocation, String companyId, String companyName, String companyServiceLine, String? companyLogoUrl, String jobTitle, String prompt, bool collectDeposit, String status, String? validUntil, double vatRate, List<QuoteLineItem> items
});




}
/// @nodoc
class __$QuoteDraftCopyWithImpl<$Res>
    implements _$QuoteDraftCopyWith<$Res> {
  __$QuoteDraftCopyWithImpl(this._self, this._then);

  final _QuoteDraft _self;
  final $Res Function(_QuoteDraft) _then;

/// Create a copy of QuoteDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? publicSlug = null,Object? customerName = null,Object? customerPhone = null,Object? customerLocation = null,Object? companyId = null,Object? companyName = null,Object? companyServiceLine = null,Object? companyLogoUrl = freezed,Object? jobTitle = null,Object? prompt = null,Object? collectDeposit = null,Object? status = null,Object? validUntil = freezed,Object? vatRate = null,Object? items = null,}) {
  return _then(_QuoteDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,publicSlug: null == publicSlug ? _self.publicSlug : publicSlug // ignore: cast_nullable_to_non_nullable
as String,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,customerLocation: null == customerLocation ? _self.customerLocation : customerLocation // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,companyServiceLine: null == companyServiceLine ? _self.companyServiceLine : companyServiceLine // ignore: cast_nullable_to_non_nullable
as String,companyLogoUrl: freezed == companyLogoUrl ? _self.companyLogoUrl : companyLogoUrl // ignore: cast_nullable_to_non_nullable
as String?,jobTitle: null == jobTitle ? _self.jobTitle : jobTitle // ignore: cast_nullable_to_non_nullable
as String,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,collectDeposit: null == collectDeposit ? _self.collectDeposit : collectDeposit // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as String?,vatRate: null == vatRate ? _self.vatRate : vatRate // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<QuoteLineItem>,
  ));
}


}

// dart format on
