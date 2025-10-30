import 'package:freezed_annotation/freezed_annotation.dart';

part 'referral_data.freezed.dart';
part 'referral_data.g.dart';

@freezed
class ReferralData with _$ReferralData {
  const factory ReferralData({
    required int referralCode,
    required String bonus,
    required int referralCount,
    required List<dynamic> referralList,
  }) = _ReferralData;

  factory ReferralData.fromJson(Map<String, dynamic> json) =>
      _$ReferralDataFromJson(json);
}
