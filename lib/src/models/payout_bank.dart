class PayoutBank {
  const PayoutBank({required this.name, required this.code});

  factory PayoutBank.fromJson(Map<String, dynamic> json) {
    return PayoutBank(
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
    );
  }

  final String name;
  final String code;
}
