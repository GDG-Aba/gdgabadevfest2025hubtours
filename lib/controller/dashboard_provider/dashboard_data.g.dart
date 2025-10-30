// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DashboardDataImpl _$$DashboardDataImplFromJson(Map<String, dynamic> json) =>
    _$DashboardDataImpl(
      wallet: json['wallet'] as String,
      cashback: json['cashback'] as String,
      transactions:
          (json['transactions'] as List<dynamic>)
              .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$$DashboardDataImplToJson(_$DashboardDataImpl instance) =>
    <String, dynamic>{
      'wallet': instance.wallet,
      'cashback': instance.cashback,
      'transactions': instance.transactions,
    };

_$TransactionImpl _$$TransactionImplFromJson(Map<String, dynamic> json) =>
    _$TransactionImpl(
      tId: json['tId'] as String,
      sId: json['sId'] as String,
      email: json['email'] as String,
      transref: json['transref'] as String,
      servicename: json['servicename'] as String,
      servicedesc: json['servicedesc'] as String,
      amount: json['amount'] as String,
      status: json['status'] as String,
      oldbal: json['oldbal'] as String,
      newbal: json['newbal'] as String,
      token: json['token'] as String?,
      date: json['date'] as String,
      api_response: json['api_response'] as String?,
    );

Map<String, dynamic> _$$TransactionImplToJson(_$TransactionImpl instance) =>
    <String, dynamic>{
      'tId': instance.tId,
      'sId': instance.sId,
      'email': instance.email,
      'transref': instance.transref,
      'servicename': instance.servicename,
      'servicedesc': instance.servicedesc,
      'amount': instance.amount,
      'status': instance.status,
      'oldbal': instance.oldbal,
      'newbal': instance.newbal,
      'token': instance.token,
      'date': instance.date,
      'api_response': instance.api_response,
    };
