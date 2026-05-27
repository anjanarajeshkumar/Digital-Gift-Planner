class Activity {
  final String id;
  final String userId;
  final String action; // e.g., 'added_contact', 'purchased_gift'
  final String description;
  final DateTime timestamp;
  final String affectedModule; // 'Contact', 'Event', 'Wishlist', 'Budget'

  Activity({
    required this.id,
    required this.userId,
    required this.action,
    required this.description,
    required this.timestamp,
    this.affectedModule = 'General',
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'],
      userId: json['userId'],
      action: json['action'],
      description: json['description'],
      timestamp: DateTime.parse(json['timestamp']),
      affectedModule: json['affectedModule'] ?? 'General',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'action': action,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'affectedModule': affectedModule,
    };
  }
}
