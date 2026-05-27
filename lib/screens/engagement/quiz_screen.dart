import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../../models/quiz_model.dart';
import '../../services/quiz_service.dart';
import '../../providers/data_provider.dart';
import '../../core/constants/app_colors.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final QuizService _quizService = QuizService();
  late ConfettiController _confettiController;

  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isLoading = true;
  bool _isCompleted = false;
  int? _selectedOptionIndex;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _loadQuestions();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    final questions = await _quizService.getQuestions();
    setState(() {
      _questions = questions..shuffle(); // Randomize
      _isLoading = false;
    });
  }

  void _answerQuestion(int index) {
    if (_answered) return;

    setState(() {
      _selectedOptionIndex = index;
      _answered = true;
      if (index == _questions[_currentQuestionIndex].correctOptionIndex) {
        _score += _questions[_currentQuestionIndex].points;
      }
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedOptionIndex = null;
          _answered = false;
        });
      } else {
        _finishQuiz();
      }
    });
  }

  Future<void> _finishQuiz() async {
    if (!mounted) return;
    setState(() {
      _isCompleted = true;
    });
    // Update points
    if (_score > 0) {
      await Provider.of<DataProvider>(
        context,
        listen: false,
      ).submitQuizResult(_score);
      if (!mounted) return;
      if (_score >= 30) {
        // arbitrary threshold for confetti
        _confettiController.play();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Smart Rewards Quiz")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isCompleted
          ? _buildCompletionScreen()
          : _buildQuestionScreen(),
    );
  }

  Widget _buildQuestionScreen() {
    final question = _questions[_currentQuestionIndex];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _questions.length,
            backgroundColor: Colors.grey[200],
            color: AppColors.primary,
          ),
          const SizedBox(height: 32),
          Text(
            "Question ${_currentQuestionIndex + 1}/${_questions.length}",
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          const SizedBox(height: 16),
          Text(
            question.question,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          ...List.generate(question.options.length, (index) {
            final isSelected = _selectedOptionIndex == index;
            final isCorrect = index == question.correctOptionIndex;

            Color color = Colors.white;
            Color textColor = Colors.black87;

            if (_answered) {
              if (isCorrect) {
                color = Colors.green.shade100;
                textColor = Colors.green.shade900;
              } else if (isSelected) {
                color = Colors.red.shade100;
                textColor = Colors.red.shade900;
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => _answerQuestion(index),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    question.options[index],
                    style: TextStyle(fontSize: 16, color: textColor),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCompletionScreen() {
    return Stack(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
                const SizedBox(height: 24),
                const Text(
                  "Quiz Completed!",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  "You scored $_score points!",
                  style: const TextStyle(
                    fontSize: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 48),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Go Back"),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
            ],
          ),
        ),
      ],
    );
  }
}
