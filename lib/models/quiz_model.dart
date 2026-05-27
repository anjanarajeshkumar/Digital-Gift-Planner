class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String
  category; // e.g., 'Economy', 'Environment', 'Corporate', 'Festivals'
  final int points;

  QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    required this.category,
    this.points = 10,
  });
}
