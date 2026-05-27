import 'gift_model.dart';

class Event {
  final String id;
  final String contactId;
  final String title; // "Anna's Birthday"
  final DateTime date;
  final String type; // Birthday, Anniversary, etc.
  final double budget;
  final double amountSpent;
  final Gift? selectedGift;

  Event({
    required this.id,
    required this.contactId,
    required this.title,
    required this.date,
    required this.type,
    this.budget = 0.0,
    this.amountSpent = 0.0,
    this.selectedGift,
  });

  double get remainingBudget => budget - amountSpent;

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      contactId: json['contactId'],
      title: json['title'],
      date: DateTime.parse(json['date']),
      type: json['type'],
      budget: (json['budget'] ?? 0).toDouble(),
      amountSpent: (json['amountSpent'] ?? 0).toDouble(),
      selectedGift: json['selectedGift'] != null
          ? Gift.fromJson(json['selectedGift'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contactId': contactId,
      'title': title,
      'date': date.toIso8601String(),
      'type': type,
      'budget': budget,
      'amountSpent': amountSpent,
      'selectedGift': selectedGift?.toJson(),
    };
  }
}
