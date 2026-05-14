import 'quote_draft.dart';

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.paidTotal,
    required this.quoteCount,
    required this.activeCount,
    required this.acceptedCount,
    required this.recentQuotes,
  });

  final int paidTotal;
  final int quoteCount;
  final int activeCount;
  final int acceptedCount;
  final List<QuoteDraft> recentQuotes;
}

class QuoteListPage {
  const QuoteListPage({
    required this.quotes,
    required this.total,
    required this.limit,
    required this.offset,
    this.categories = const [],
  });

  final List<QuoteDraft> quotes;
  final int total;
  final int limit;
  final int offset;
  final List<String> categories;
}

class EarningsSnapshot {
  const EarningsSnapshot({
    required this.paidAmount,
    required this.paidCount,
    required this.topCustomers,
  });

  final int paidAmount;
  final int paidCount;
  final List<EarningsTopCustomer> topCustomers;
}

class EarningsTopCustomer {
  const EarningsTopCustomer({required this.name, required this.amount});

  final String name;
  final int amount;
}

class QuoteDetailResult {
  const QuoteDetailResult({required this.quote, required this.timeline});

  final QuoteDraft quote;
  final List<QuoteTimelineEvent> timeline;
}

class QuoteTimelineEvent {
  const QuoteTimelineEvent({
    required this.id,
    required this.kind,
    required this.label,
    required this.at,
  });

  final String id;
  final String kind;
  final String label;
  final DateTime at;

  factory QuoteTimelineEvent.fromJson(Map<String, dynamic> json) {
    final atRaw = json['at'] as String?;
    return QuoteTimelineEvent(
      id: json['id'] as String? ?? '',
      kind: json['kind'] as String? ?? '',
      label: json['label'] as String? ?? '',
      at: atRaw != null
          ? DateTime.tryParse(atRaw) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
