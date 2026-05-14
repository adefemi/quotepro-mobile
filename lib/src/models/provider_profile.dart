import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_profile.freezed.dart';
part 'provider_profile.g.dart';

@freezed
sealed class ProviderProfile with _$ProviderProfile {
  const factory ProviderProfile({
    @Default('') String businessName,
    @Default('') String serviceLine,
    @Default('') String customerPhone,
    String? accountPhone,
    String? googleEmail,
    String? googlePictureUrl,
    @Default(false) bool hasAccount,
    @Default(false) bool hasPin,
    @Default(false) bool hasLogo,
    @Default(false) bool hasPayoutAccount,
    String? payoutBankName,
    String? payoutAccountLast4,
  }) = _ProviderProfile;

  factory ProviderProfile.fromJson(Map<String, dynamic> json) =>
      _$ProviderProfileFromJson(json);
}

extension ProviderProfileX on ProviderProfile {
  bool get hasBusinessBasics =>
      businessName.trim().isNotEmpty && serviceLine.trim().isNotEmpty;
}
