class WishListItem {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;
  final String? amazonUrl;
  final String? category;
  final DateTime addedDate;
  final String status; // 'wishlisted', 'planned', 'purchased', 'gifted'
  final String? contactId;
  final String? eventId;
  final Map<String, DateTime> statusHistory;

  static const String statusWishlisted = 'wishlisted';
  static const String statusPlanned = 'planned';
  static const String statusPurchased = 'purchased';
  static const String statusGifted = 'gifted';

  WishListItem({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.amazonUrl,
    this.category,
    required this.addedDate,
    this.status = 'wishlisted',
    this.contactId,
    this.eventId,
    this.statusHistory = const {},
  });

  factory WishListItem.fromJson(Map<String, dynamic> json) {
    return WishListItem(
      id: json['id'],
      name: json['name'],
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'],
      amazonUrl: json['amazonUrl'],
      category: json['category'],
      addedDate: DateTime.parse(json['addedDate']),
      status: json['status'] ?? 'wishlisted',
      contactId: json['contactId'],
      eventId: json['eventId'],
      statusHistory:
          (json['statusHistory'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, DateTime.parse(v)),
          ) ??
          {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'amazonUrl': amazonUrl,
      'category': category,
      'addedDate': addedDate.toIso8601String(),
      'status': status,
      'contactId': contactId,
      'eventId': eventId,
      'statusHistory': statusHistory.map(
        (k, v) => MapEntry(k, v.toIso8601String()),
      ),
    };
  }
}
