class Gift {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final bool isPurchased;
  final String reason;
  final String priceRange;
  final String? amazonUrl;

  Gift({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl = '',
    this.category = 'General',
    this.isPurchased = false,
    this.reason = '',
    this.priceRange = '',
    this.amazonUrl,
  });

  factory Gift.fromJson(Map<String, dynamic> json) {
    return Gift(
      id: json['id'],
      name: json['name'],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? 'General',
      isPurchased: json['isPurchased'] ?? false,
      reason: json['reason'] ?? '',
      priceRange: json['priceRange'] ?? '',
      amazonUrl: json['amazonUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'isPurchased': isPurchased,
      'reason': reason,
      'priceRange': priceRange,
      'amazonUrl': amazonUrl,
    };
  }

  Gift copyWith({
    String? id,
    String? name,
    double? price,
    String? imageUrl,
    String? category,
    bool? isPurchased,
    String? reason,
    String? priceRange,
    String? amazonUrl,
  }) {
    return Gift(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      isPurchased: isPurchased ?? this.isPurchased,
      reason: reason ?? this.reason,
      priceRange: priceRange ?? this.priceRange,
      amazonUrl: amazonUrl ?? this.amazonUrl,
    );
  }
}
