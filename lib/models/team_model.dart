class Team {
  final String teamId;
  final String teamName;
  final String joinCode;
  final String createdBy; // User ID of creator
  final List<String> memberIds;
  final int totalScore;
  final DateTime createdAt;

  Team({
    required this.teamId,
    required this.teamName,
    required this.joinCode,
    required this.createdBy,
    required this.memberIds,
    this.totalScore = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'teamId': teamId,
      'teamName': teamName,
      'joinCode': joinCode,
      'createdBy': createdBy,
      'memberIds': memberIds,
      'totalScore': totalScore,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Team.fromMap(Map<String, dynamic> map, String id) {
    return Team(
      teamId: id,
      teamName: map['teamName'] ?? '',
      joinCode: map['joinCode'] ?? '',
      createdBy: map['createdBy'] ?? '',
      memberIds: List<String>.from(map['memberIds'] ?? []),
      totalScore: map['totalScore'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
