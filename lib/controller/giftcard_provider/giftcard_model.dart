// lib/models/giftcard_model.dart

class GiftCardModel {
  final String name;
  final String category;
  final List<String> country;
  final String acceptableTypes;
  final List<int> amounts;
  final double rate;

  GiftCardModel({
    required this.name,
    required this.category,
    required this.country,
    required this.acceptableTypes,
    required this.amounts,
    required this.rate,
  });

  factory GiftCardModel.fromJson(Map<String, dynamic> json) {
    return GiftCardModel(
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      country: List<String>.from(json['country'] ?? []),
      acceptableTypes: json['acceptable_types'] ?? '',
      amounts:
          (json['amounts'] as String?)
              ?.split(',')
              .map((e) => int.tryParse(e.trim()) ?? 0)
              .where((amount) => amount > 0)
              .toList() ??
          [],
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'country': country,
      'acceptable_types': acceptableTypes,
      'amounts': amounts.join(','),
      'rate': rate,
    };
  }

  @override
  String toString() {
    return 'GiftCardModel(name: $name, category: $category, countries: ${country.join(", ")}, rate: ₦$rate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GiftCardModel && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}
