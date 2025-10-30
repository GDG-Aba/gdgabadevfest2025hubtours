// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referral_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReferralDataImpl _$$ReferralDataImplFromJson(Map<String, dynamic> json) =>
    _$ReferralDataImpl(
      referralCode: (json['referralCode'] as num).toInt(),
      bonus: json['bonus'] as String,
      referralCount: (json['referralCount'] as num).toInt(),
      referralList: json['referralList'] as List<dynamic>,
    );

Map<String, dynamic> _$$ReferralDataImplToJson(_$ReferralDataImpl instance) =>
    <String, dynamic>{
      'referralCode': instance.referralCode,
      'bonus': instance.bonus,
      'referralCount': instance.referralCount,
      'referralList': instance.referralList,
    };
