// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayoutAccount _$PayoutAccountFromJson(Map<String, dynamic> json) =>
    _PayoutAccount(
      id: json['id'] as String,
      providerId: json['providerId'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      accountLast4: json['accountLast4'] as String? ?? '',
      accountName: json['accountName'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
    );

Map<String, dynamic> _$PayoutAccountToJson(_PayoutAccount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'providerId': instance.providerId,
      'bankName': instance.bankName,
      'accountLast4': instance.accountLast4,
      'accountName': instance.accountName,
      'isDefault': instance.isDefault,
    };
