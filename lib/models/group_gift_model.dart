class GroupGift {
  final String id;
  final String title;
  final String description;
  final double goalAmount;
  final double collectedAmount;
  final String creatorId; // User ID
  final List<String> contributors; // List of user IDs or emails
  final List<Map<String, dynamic>> contributions; // Detailed contributions
  final DateTime deadline;
  final String status; // active, completed, expired

  GroupGift({
    required this.id,
    required this.title,
    required this.description,
    required this.goalAmount,
    required this.collectedAmount,
    required this.creatorId,
    required this.contributors,
    this.contributions = const [],
    required this.deadline,
    this.status = 'active',
  });

  GroupGift copyWith({
    String? id,
    String? title,
    String? description,
    double? goalAmount,
    double? collectedAmount,
    String? creatorId,
    List<String>? contributors,
    List<Map<String, dynamic>>? contributions,
    DateTime? deadline,
    String? status,
  }) {
    return GroupGift(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      goalAmount: goalAmount ?? this.goalAmount,
      collectedAmount: collectedAmount ?? this.collectedAmount,
      creatorId: creatorId ?? this.creatorId,
      contributors: contributors ?? this.contributors,
      contributions: contributions ?? this.contributions,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
    );
  }

  factory GroupGift.fromJson(Map<String, dynamic> json) {
    return GroupGift(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      goalAmount: (json['goalAmount'] as num).toDouble(),
      collectedAmount: (json['collectedAmount'] as num).toDouble(),
      creatorId: json['creatorId'] as String,
      contributors: List<String>.from(json['contributors'] ?? []),
      contributions: List<Map<String, dynamic>>.from(json['contributions'] ?? []),
      deadline: DateTime.parse(json['deadline'] as String),
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'goalAmount': goalAmount,
      'collectedAmount': collectedAmount,
      'creatorId': creatorId,
      'contributors': contributors,
      'contributions': contributions,
      'deadline': deadline.toIso8601String(),
      'status': status,
    };
  }
}
