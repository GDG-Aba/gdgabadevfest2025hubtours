// model/transaction_response.dart

class TransactionResponse {
  final String status; // 'success' or 'failed'
  final String message;
  final double? amount;
  final String? accountName;
  final String? bankName;

  TransactionResponse({
    required this.status,
    required this.message,
    this.amount,
    this.accountName,
    this.bankName,
  });

  // Optional: Add a factory method to create the model from a Map/JSON if needed later
  // factory TransactionResponse.fromJson(Map<String, dynamic> json) { ... }
}
