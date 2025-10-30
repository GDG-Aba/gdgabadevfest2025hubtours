class ExamDataOption {
  final String id;
  final String provider;
  final String name; // e.g., "WAEC"
  final double price; // Stored as double for calculation
  final String status;
  final String planId; // Used for the 'plan' field in the submission body
  final String discount;

  ExamDataOption({
    required this.id,
    required this.provider,
    required this.name,
    required this.price,
    required this.status,
    required this.planId,
    required this.discount,
  });

  factory ExamDataOption.fromJson(Map<String, dynamic> json) {
    return ExamDataOption(
      id: json['id'] as String,
      provider: json['provider'] as String,
      name: json['name'] as String,
      // Safely parse price, assuming it might be a String or int/double
      // Note: We use the raw 'price' here, which in the provided JSON is the unit price.
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      status: json['status'] as String,
      // The planId is used in the submission body
      planId: json['planId'] as String,
      discount: json['discount'] as String,
    );
  }
}
