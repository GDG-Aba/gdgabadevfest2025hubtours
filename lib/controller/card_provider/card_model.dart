class VirtualCardModel {
  final String? id;
  final String? cardNumber;
  final String cardID;
  final String? lastFour;
  final String? brand;
  final String? expiry;
  final String? ccv;
  final String? currency;
  final String? balance;
  final String? holderName;
  final String? transId; // <--- ADDED: Needed for the API response

  VirtualCardModel({
    this.id,
    this.cardNumber,
    required this.cardID,
    this.lastFour,
    this.brand,
    this.expiry,
    this.ccv,
    this.currency,
    this.balance,
    this.holderName,
    this.transId, // <--- Added to constructor
  });

  factory VirtualCardModel.fromJson(Map<String, dynamic> json) {
    // FIX: Changed 'as String' to 'as String?' for all fields.
    // This allows the parser to safely handle 'null' values from the API
    // and assign them to the nullable String? properties in the class.
    return VirtualCardModel(
      id: json['id'] as String?,
      cardNumber: json['card_number'] as String?,
      cardID: json['card_id'] as String,
      lastFour: json['last_four'] as String?,
      brand: json['brand'] as String?,
      expiry: json['expiry'] as String?,
      ccv: json['ccv'] as String?,
      currency: json['currency'] as String?,
      balance: json['balance'] as String?,

      // Map trans_id from the API
      transId: json['trans_id'] as String?,

      // Placeholder, still needs to be manually set or pulled from another source
      holderName: "HUSSAIN ZUBIR",
    );
  }
}
