// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuoteLineItem _$QuoteLineItemFromJson(Map<String, dynamic> json) =>
    _QuoteLineItem(
      id: json['id'] as String,
      title: json['title'] as String,
      quantityLabel: json['quantityLabel'] as String,
      unitAmount: (json['unitAmount'] as num).toInt(),
      totalAmount: (json['totalAmount'] as num).toInt(),
    );

Map<String, dynamic> _$QuoteLineItemToJson(_QuoteLineItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'quantityLabel': instance.quantityLabel,
      'unitAmount': instance.unitAmount,
      'totalAmount': instance.totalAmount,
    };

_QuoteDraft _$QuoteDraftFromJson(Map<String, dynamic> json) => _QuoteDraft(
  id: json['id'] as String,
  publicSlug: json['publicSlug'] as String? ?? '',
  customerName: json['customerName'] as String? ?? '',
  customerPhone: json['customerPhone'] as String? ?? '',
  customerLocation: json['customerLocation'] as String? ?? '',
  companyId: json['companyId'] as String? ?? '',
  companyName: json['companyName'] as String? ?? '',
  companyServiceLine: json['companyServiceLine'] as String? ?? '',
  companyLogoUrl: json['companyLogoUrl'] as String?,
  jobTitle: json['jobTitle'] as String? ?? '',
  prompt: json['prompt'] as String? ?? '',
  collectDeposit: json['collectDeposit'] as bool? ?? true,
  status: json['status'] as String? ?? 'draft',
  validUntil: json['validUntil'] as String?,
  vatRate: (json['vatRate'] as num?)?.toDouble() ?? 0.075,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => QuoteLineItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <QuoteLineItem>[],
);

Map<String, dynamic> _$QuoteDraftToJson(_QuoteDraft instance) =>
    <String, dynamic>{
      'id': instance.id,
      'publicSlug': instance.publicSlug,
      'customerName': instance.customerName,
      'customerPhone': instance.customerPhone,
      'customerLocation': instance.customerLocation,
      'companyId': instance.companyId,
      'companyName': instance.companyName,
      'companyServiceLine': instance.companyServiceLine,
      'companyLogoUrl': instance.companyLogoUrl,
      'jobTitle': instance.jobTitle,
      'prompt': instance.prompt,
      'collectDeposit': instance.collectDeposit,
      'status': instance.status,
      'validUntil': instance.validUntil,
      'vatRate': instance.vatRate,
      'items': instance.items,
    };
