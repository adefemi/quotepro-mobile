class ProviderNotification {
  const ProviderNotification({
    required this.id,
    required this.quoteId,
    required this.kind,
    required this.title,
    required this.body,
    required this.readAt,
    required this.createdAt,
  });

  final String id;
  final String? quoteId;
  final String kind;
  final String title;
  final String body;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isUnread => readAt == null;

  ProviderNotification copyWith({
    String? id,
    String? quoteId,
    String? kind,
    String? title,
    String? body,
    DateTime? readAt,
    DateTime? createdAt,
  }) {
    return ProviderNotification(
      id: id ?? this.id,
      quoteId: quoteId ?? this.quoteId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      body: body ?? this.body,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory ProviderNotification.fromJson(Map<String, dynamic> json) {
    return ProviderNotification(
      id: json['id'] as String,
      quoteId: json['quoteId'] as String?,
      kind: json['kind'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      readAt: json['readAt'] != null
          ? DateTime.tryParse(json['readAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
