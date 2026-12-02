/// An item stores its expiration date, not its changing expiration status.
class FoodItem {
  final String id;
  final String name;
  final DateTime expiry;
  final String? barcode;
  final String extraValue;

  const FoodItem({
    required this.id,
    required this.name,
    required this.expiry,
    this.barcode,
    required this.extraValue,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': expiry.toIso8601String(),
        'barcode': barcode,
        'extraValue': extraValue,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiry: DateTime.parse(json['expiry'] as String),
        barcode: json['barcode'] as String?,
        extraValue: json['extraValue'] as String,
      );
}
