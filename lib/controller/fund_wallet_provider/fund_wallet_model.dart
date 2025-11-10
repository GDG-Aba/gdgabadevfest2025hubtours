// --- fund_wallet_model.dart ---

class AccountDetailsModel {
  final String number;
  final String accountName;
  final String bankName;

  AccountDetailsModel({
    required this.number,
    required this.accountName,
    required this.bankName,
  });

  AccountDetailsModel copyWith({String? accountName}) {
    return AccountDetailsModel(
      number: number,
      accountName: accountName ?? this.accountName,
      bankName: bankName,
    );
  }

  factory AccountDetailsModel.fromJson(Map<String, dynamic> json) {
    // Access the 'account' map directly from the API response data
    // Assuming the structure is: response.data = {'account': {'name': 'X', 'number': 'Y'}}
    final accountData = json['account'] as Map<String, dynamic>?;

    // Fallback to a placeholder if accountData is null
    final accountMap = accountData ?? {};

    return AccountDetailsModel(
      // Extract number directly from the account map
      number: accountMap['number'] as String? ?? 'N/A',

      // Extract bank name directly from the account map (API key is 'name')
      bankName: accountMap['name'] as String? ?? 'N/A',

      // Placeholder for the Account Name to be filled from storage later
      accountName: 'Loading Name...',
    );
  }
}
