class Contact {
  final String id;
  final String name;
  final DateTime dob;
  final String relationship;
  final String eventType; // 'Birthday', 'Anniversary', 'Custom'
  final List<String> interests;
  final String? notes;

  Contact({
    required this.id,
    required this.name,
    required this.dob,
    required this.relationship,
    this.eventType = 'Birthday',
    required this.interests,
    this.notes,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'],
      name: json['name'],
      dob: DateTime.parse(json['dob']),
      relationship: json['relationship'],
      eventType: json['eventType'] ?? 'Birthday',
      interests: List<String>.from(json['interests'] ?? []),
      notes: json['notes'],
    );
  }

  int get age {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  DateTime get nextEventDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime nextEvent = DateTime(now.year, dob.month, dob.day);

    if (nextEvent.isBefore(today)) {
      nextEvent = DateTime(now.year + 1, dob.month, dob.day);
    }
    return nextEvent;
  }

  int get daysUntilNextEvent {
    // We access nextEventDate to ensure consistency
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return nextEventDate.difference(today).inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dob': dob.toIso8601String(),
      'relationship': relationship,
      'eventType': eventType,
      'interests': interests,
      'notes': notes,
    };
  }
}
