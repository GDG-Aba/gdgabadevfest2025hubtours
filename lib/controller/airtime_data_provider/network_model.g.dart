// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NetworkModelImpl _$$NetworkModelImplFromJson(Map<String, dynamic> json) =>
    _$NetworkModelImpl(
      id: (json['id'] as num).toInt(),
      network: json['network'] as String,
      status: json['status'] as String,
      airtime: json['airtime'] as String,
      data: json['data'] as String,
    );

Map<String, dynamic> _$$NetworkModelImplToJson(_$NetworkModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'network': instance.network,
      'status': instance.status,
      'airtime': instance.airtime,
      'data': instance.data,
    };
