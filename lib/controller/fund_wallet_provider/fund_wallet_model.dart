class AccountDetailsModel {
  final String number;
  final String accountName; // Changed 'name' to 'accountName' for clarity
  final String bankName;

  AccountDetailsModel({
    required this.number,
    required this.accountName,
    required this.bankName,
  });

  // Method to create a new instance with the accountName updated from local storage
  AccountDetailsModel copyWith({String? accountName}) {
    return AccountDetailsModel(
      number: number,
      accountName: accountName ?? this.accountName,
      bankName: bankName,
    );
  }

  factory AccountDetailsModel.fromJson(Map<String, dynamic> json) {
    final virtualAccounts = json['virtual_accounts'] as List<dynamic>?;
    final accountData =
        virtualAccounts?.isNotEmpty == true
            ? virtualAccounts!.first as Map<String, dynamic>
            : null;

    return AccountDetailsModel(
      number: accountData?['number'] as String? ?? 'N/A',
      // The API's 'name' is usually the Bank/Provider name (e.g., Palmpay)
      bankName: accountData?['name'] as String? ?? 'N/A',
      // We'll use a placeholder for the Account Name to be filled from storage later
      accountName: 'Loading Name...',
    );
  }
}
