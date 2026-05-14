// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'company_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CompanyProfile _$CompanyProfileFromJson(Map<String, dynamic> json) =>
    _CompanyProfile(
      id: json['id'] as String,
      providerId: json['providerId'] as String? ?? '',
      businessName: json['businessName'] as String? ?? '',
      serviceLine: json['serviceLine'] as String? ?? '',
      customerPhone: json['customerPhone'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
    );

Map<String, dynamic> _$CompanyProfileToJson(_CompanyProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'providerId': instance.providerId,
      'businessName': instance.businessName,
      'serviceLine': instance.serviceLine,
      'customerPhone': instance.customerPhone,
      'logoUrl': instance.logoUrl,
      'isDefault': instance.isDefault,
    };
