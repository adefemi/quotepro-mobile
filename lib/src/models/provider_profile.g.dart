// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProviderProfile _$ProviderProfileFromJson(Map<String, dynamic> json) =>
    _ProviderProfile(
      businessName: json['businessName'] as String? ?? '',
      serviceLine: json['serviceLine'] as String? ?? '',
      customerPhone: json['customerPhone'] as String? ?? '',
      accountPhone: json['accountPhone'] as String?,
      googleEmail: json['googleEmail'] as String?,
      googlePictureUrl: json['googlePictureUrl'] as String?,
      hasAccount: json['hasAccount'] as bool? ?? false,
      hasPin: json['hasPin'] as bool? ?? false,
      hasLogo: json['hasLogo'] as bool? ?? false,
      hasPayoutAccount: json['hasPayoutAccount'] as bool? ?? false,
      payoutBankName: json['payoutBankName'] as String?,
      payoutAccountLast4: json['payoutAccountLast4'] as String?,
    );

Map<String, dynamic> _$ProviderProfileToJson(_ProviderProfile instance) =>
    <String, dynamic>{
      'businessName': instance.businessName,
      'serviceLine': instance.serviceLine,
      'customerPhone': instance.customerPhone,
      'accountPhone': instance.accountPhone,
      'googleEmail': instance.googleEmail,
      'googlePictureUrl': instance.googlePictureUrl,
      'hasAccount': instance.hasAccount,
      'hasPin': instance.hasPin,
      'hasLogo': instance.hasLogo,
      'hasPayoutAccount': instance.hasPayoutAccount,
      'payoutBankName': instance.payoutBankName,
      'payoutAccountLast4': instance.payoutAccountLast4,
    };
