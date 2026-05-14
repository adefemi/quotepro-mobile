import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uuid/uuid.dart';

part 'quote_draft.freezed.dart';
part 'quote_draft.g.dart';

const _uuid = Uuid();

@freezed
sealed class QuoteLineItem with _$QuoteLineItem {
  const factory QuoteLineItem({
    required String id,
    required String title,
    required String quantityLabel,
    required int unitAmount,
    required int totalAmount,
  }) = _QuoteLineItem;

  factory QuoteLineItem.fromJson(Map<String, dynamic> json) =>
      _$QuoteLineItemFromJson(json);
}

@freezed
sealed class QuoteDraft with _$QuoteDraft {
  const factory QuoteDraft({
    required String id,
    @Default('') String publicSlug,
    @Default('') String customerName,
    @Default('') String customerPhone,
    @Default('') String customerLocation,
    @Default('') String companyId,
    @Default('') String companyName,
    @Default('') String companyServiceLine,
    String? companyLogoUrl,
    @Default('') String jobTitle,
    @Default('') String prompt,
    @Default(true) bool collectDeposit,
    @Default('draft') String status,
    String? validUntil,
    @Default(0.075) double vatRate,
    @Default(<QuoteLineItem>[]) List<QuoteLineItem> items,
  }) = _QuoteDraft;

  factory QuoteDraft.fromJson(Map<String, dynamic> json) =>
      _$QuoteDraftFromJson(json);

  factory QuoteDraft.empty() => QuoteDraft(id: _quoteId());
}

String _quoteId() {
  final short = _uuid.v4().substring(0, 4).toUpperCase();
  return 'Q-$short';
}

List<QuoteLineItem> seededLineItems() {
  return const [
    QuoteLineItem(
      id: 'item-01',
      title: 'PPR piping · 20mm',
      quantityLabel: '60 m',
      unitAmount: 1800,
      totalAmount: 108000,
    ),
    QuoteLineItem(
      id: 'item-02',
      title: 'PPR piping · 25mm',
      quantityLabel: '24 m',
      unitAmount: 2400,
      totalAmount: 57600,
    ),
    QuoteLineItem(
      id: 'item-03',
      title: 'Fittings, elbows, tees',
      quantityLabel: '1 lot',
      unitAmount: 18500,
      totalAmount: 18500,
    ),
    QuoteLineItem(
      id: 'item-04',
      title: 'Shut-off valves',
      quantityLabel: '6 pcs',
      unitAmount: 4200,
      totalAmount: 25200,
    ),
    QuoteLineItem(
      id: 'item-05',
      title: 'Labour · 2 plumbers × 3 days',
      quantityLabel: '6 days',
      unitAmount: 18000,
      totalAmount: 108000,
    ),
    QuoteLineItem(
      id: 'item-06',
      title: 'Removal of old copper + disposal',
      quantityLabel: '1 job',
      unitAmount: 15000,
      totalAmount: 15000,
    ),
  ];
}

extension QuoteDraftX on QuoteDraft {
  int get subtotal => items.fold<int>(0, (sum, item) => sum + item.totalAmount);
  int get vatAmount => (subtotal * vatRate).round();
  int get totalAmount => subtotal + vatAmount;
  int get depositAmount => (totalAmount * 0.5).round();
  bool get isReadyToPreview =>
      customerName.trim().isNotEmpty &&
      customerLocation.trim().isNotEmpty &&
      prompt.trim().isNotEmpty &&
      items.isNotEmpty;
}
