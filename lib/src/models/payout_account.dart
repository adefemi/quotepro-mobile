import 'package:freezed_annotation/freezed_annotation.dart';

part 'payout_account.freezed.dart';
part 'payout_account.g.dart';

@freezed
sealed class PayoutAccount with _$PayoutAccount {
  const factory PayoutAccount({
    required String id,
    @Default('') String providerId,
    @Default('') String bankName,
    @Default('') String accountLast4,
    String? accountName,
    @Default(false) bool isDefault,
  }) = _PayoutAccount;

  factory PayoutAccount.fromJson(Map<String, dynamic> json) =>
      _$PayoutAccountFromJson(json);
}
