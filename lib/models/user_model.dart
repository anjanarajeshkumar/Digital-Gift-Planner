class User {
  final String id;
  final String email;
  final String username;
  final double totalBudget;
  final String? fullName;
  final DateTime? dob;
  final String currency;
  final String themeMode;
  final int rewardPoints;
  final List<String> badges;
  final List<int> reminderDays;
  final Map<String, double> categoryBudgets;
  final DateTime createdDate;
  final String? teamId;

  User({
    required this.id,
    required this.email,
    required this.username,
    this.totalBudget = 0.0,
    this.fullName,
    this.dob,
    this.currency = 'INR',
    this.themeMode = 'system',
    this.rewardPoints = 0,
    this.badges = const [],
    this.reminderDays = const [7, 3],
    this.categoryBudgets = const {},
    DateTime? createdDate,
    this.teamId,
  }) : createdDate = createdDate ?? DateTime.now();

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      totalBudget: (json['totalBudget'] ?? 0.0).toDouble(),
      fullName: json['fullName'],
      dob: json['dob'] != null ? DateTime.parse(json['dob']) : null,
      currency: json['currency'] ?? 'INR',
      themeMode: json['themeMode'] ?? 'system',
      rewardPoints: json['rewardPoints'] ?? 0,
      badges: (json['badges'] as List<dynamic>?)?.cast<String>() ?? [],
      reminderDays:
          (json['reminderDays'] as List<dynamic>?)?.cast<int>() ?? [7, 3],
      categoryBudgets:
          (json['categoryBudgets'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toDouble()),
          ) ??
          {},
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'])
          : null,
      teamId: json['teamId'],
    );
  }

  User copyWith({
    String? id,
    String? email,
    String? username,
    double? totalBudget,
    String? fullName,
    DateTime? dob,
    String? currency,
    String? themeMode,
    int? rewardPoints,
    List<String>? badges,
    List<int>? reminderDays,
    Map<String, double>? categoryBudgets,
    DateTime? createdDate,
    String? teamId,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      totalBudget: totalBudget ?? this.totalBudget,
      fullName: fullName ?? this.fullName,
      dob: dob ?? this.dob,
      currency: currency ?? this.currency,
      themeMode: themeMode ?? this.themeMode,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      badges: badges ?? this.badges,
      reminderDays: reminderDays ?? this.reminderDays,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
      createdDate: createdDate ?? this.createdDate,
      teamId: teamId ?? this.teamId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'totalBudget': totalBudget,
      'fullName': fullName,
      'dob': dob?.toIso8601String(),
      'currency': currency,
      'themeMode': themeMode,
      'rewardPoints': rewardPoints,
      'badges': badges,
      'reminderDays': reminderDays,
      'categoryBudgets': categoryBudgets,
      'createdDate': createdDate.toIso8601String(),
      'teamId': teamId,
    };
  }
}
