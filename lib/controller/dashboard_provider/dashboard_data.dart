// lib/model/dashboard_data.dart
import 'package:freezed_annotation/freezed_annotation.dart';

// These are the correct part statements for this file
part 'dashboard_data.freezed.dart';
part 'dashboard_data.g.dart';

@freezed
class DashboardData with _$DashboardData {
  const factory DashboardData({
    required String wallet,
    required String cashback,
    required List<Transaction> transactions,
  }) = _DashboardData;

  factory DashboardData.fromJson(Map<String, dynamic> json) =>
      _$DashboardDataFromJson(json);
}

@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String tId,
    required String sId,
    required String email,
    required String transref,
    required String servicename,
    required String servicedesc,
    required String amount,
    required String status,
    required String oldbal,
    required String newbal,
    String? token,
    required String date,
    String? api_response,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}
