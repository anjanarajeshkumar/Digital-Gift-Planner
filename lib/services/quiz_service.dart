import '../models/quiz_model.dart';

class QuizService {
  // Mock Data
  static final List<QuizQuestion> _questions = [
    QuizQuestion(
      id: '1',
      question: "What is the best gift for a corporate client?",
      options: [
        "A personal perfume",
        "A branded diary/pen set",
        "Cash",
        "A political book",
      ],
      correctOptionIndex: 1,
      category: 'Corporate',
    ),
    QuizQuestion(
      id: '2',
      question: "Which material is eco-friendly for gift wrapping?",
      options: ["Plastic wrap", "Recycled paper", "Foil paper", "Bubble wrap"],
      correctOptionIndex: 1,
      category: 'Environment',
    ),
    QuizQuestion(
      id: '3',
      question: "What is a traditional Diwali gift?",
      options: ["Dry Fruits", "Stationery", "Shoes", "Medicine"],
      correctOptionIndex: 0,
      category: 'Festivals',
    ),
    QuizQuestion(
      id: '4',
      question: "How can you save money on holiday shopping?",
      options: [
        "Buy everything last minute",
        "Plan and buy freely",
        "Set a budget and track spending",
        "Use credit cards without limit",
      ],
      correctOptionIndex: 2,
      category: 'Economy',
    ),
    QuizQuestion(
      id: '5',
      question: "What is a thoughtful digital gift?",
      options: [
        "Screenshots",
        "E-Gift Card / Subscription",
        "Forwarded message",
        "Virus link",
      ],
      correctOptionIndex: 1,
      category: 'General',
    ),
  ];

  Future<List<QuizQuestion>> getQuestions() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    return _questions;
  }
}
