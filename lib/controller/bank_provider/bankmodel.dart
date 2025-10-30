/// Defines the immutable structure for bank account details.
class BankAccountData {
  final String? accountName;
  final String? bankName;
  final String? accountNumber;
  final double balance; // Represents the current account balance

  BankAccountData({
    this.accountName,
    this.bankName,
    this.accountNumber,
    this.balance = 0.0,
  });

  // --- Core Utility Getters ---

  /// A getter that determines if the essential details for a valid,
  /// complete bank account record are present.
  ///
  /// This is the getter that resolves the original 'isValid' error.
  bool get isValid =>
      accountName != null && accountNumber != null && bankName != null;

  // --- Factory and Copy Methods for Immutability ---

  /// Factory constructor to create a clean, empty initial state.
  factory BankAccountData.empty() => BankAccountData(
    accountName: null,
    bankName: null,
    accountNumber: null,
    balance: 0.0,
  );

  /// Method to create a new instance with updated fields (essential for Riverpod Notifiers).
  BankAccountData copyWith({
    String? accountName,
    String? bankName,
    String? accountNumber,
    double? balance,
  }) {
    return BankAccountData(
      accountName: accountName ?? this.accountName,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      balance: balance ?? this.balance,
    );
  }

  // Optional: Override toString for better debugging
  @override
  String toString() {
    return 'BankAccountData(name: $accountName, bank: $bankName, number: $accountNumber, balance: $balance)';
  }
}
