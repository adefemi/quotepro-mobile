import 'package:freezed_annotation/freezed_annotation.dart';

part 'company_profile.freezed.dart';
part 'company_profile.g.dart';

@freezed
sealed class CompanyProfile with _$CompanyProfile {
  const factory CompanyProfile({
    required String id,
    @Default('') String providerId,
    @Default('') String businessName,
    @Default('') String serviceLine,
    @Default('') String customerPhone,
    String? logoUrl,
    @Default(false) bool isDefault,
  }) = _CompanyProfile;

  factory CompanyProfile.fromJson(Map<String, dynamic> json) =>
      _$CompanyProfileFromJson(json);
}

extension CompanyProfileX on CompanyProfile {
  bool get hasBusinessBasics =>
      businessName.trim().isNotEmpty && serviceLine.trim().isNotEmpty;
}
