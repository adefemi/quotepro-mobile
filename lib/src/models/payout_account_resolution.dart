class PayoutAccountResolution {
  const PayoutAccountResolution({
    required this.accountNumber,
    required this.accountName,
  });

  factory PayoutAccountResolution.fromJson(Map<String, dynamic> json) {
    return PayoutAccountResolution(
      accountNumber: json['accountNumber'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
    );
  }

  final String accountNumber;
  final String accountName;
}
