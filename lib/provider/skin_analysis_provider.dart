import 'package:flutter/foundation.dart';
import '../data/skin_questions.dart';
import '../models/skin_question.dart';

class SkinAnalysisProvider extends ChangeNotifier {
  int _currentIndex = 0;
  bool _isCompleted = false;

  final Map<int, int> _selectedAnswers = {};

  // Getters
  int get currentIndex => _currentIndex;

  int get totalQuestions => skinQuestions.length;

  bool get isCompleted => _isCompleted;

  SkinQuestion get currentQuestion =>
      skinQuestions[_currentIndex];

  int? get selectedAnswer =>
      _selectedAnswers[_currentIndex];

  double get progress =>
      _selectedAnswers.length / totalQuestions;

  bool get isLastQuestion =>
      _currentIndex == totalQuestions - 1;

  bool get hasAnswered =>
      _selectedAnswers.containsKey(_currentIndex);

  // Select an answer
  void selectAnswer(int answerIndex) {
    if (_isCompleted ||
        answerIndex < 0 ||
        answerIndex >= currentQuestion.answers.length) {
      return;
    }

    _selectedAnswers[_currentIndex] = answerIndex;
    notifyListeners();
  }

  // Move to the next question
  void nextQuestion() {
    if (_isCompleted || !hasAnswered) return;

    if (!isLastQuestion) {
      _currentIndex++;
      notifyListeners();
    }
  }

  // Return to the previous question
  void previousQuestion() {
    if (_isCompleted) return;

    if (_currentIndex > 0) {
      _currentIndex--;
      notifyListeners();
    }
  }

  // Complete the quiz
  bool completeQuiz() {
    if (_selectedAnswers.length != totalQuestions) {
      return false;
    }

    _isCompleted = true;
    notifyListeners();
    return true;
  }

  // Calculate weighted scores
  Map<String, int> calculateScores() {
    final Map<String, int> scores = {
      'Dry': 0,
      'Oily': 0,
      'Combination': 0,
      'Normal': 0,
      'Sensitive': 0,
      'Acne': 0,
    };

    _selectedAnswers.forEach((questionIndex, answerIndex) {
      final answer =
          skinQuestions[questionIndex].answers[answerIndex];

      if (scores.containsKey(answer.category)) {
        scores[answer.category] =
            scores[answer.category]! + answer.score;
      }
    });

    return scores;
  }

  // Determine skin type
  String get skinType {
    if (!_isCompleted) return 'Not assessed';

    final scores = calculateScores();

    final skinTypeScores = {
      'Dry': scores['Dry']!,
      'Oily': scores['Oily']!,
      'Combination': scores['Combination']!,
      'Normal': scores['Normal']!,
    };

    final highestScore = skinTypeScores.values.reduce(
      (a, b) => a > b ? a : b,
    );

    final highestTypes = skinTypeScores.entries
        .where((entry) => entry.value == highestScore)
        .map((entry) => entry.key)
        .toList();

    // Handle tied scores
    if (highestTypes.length > 1 || highestScore == 0) {
      return 'Inconclusive';
    }

    return highestTypes.first;
  }

  // Sensitivity score
  int get sensitivityScore =>
      calculateScores()['Sensitive']!;

  // Acne score
  int get acneScore =>
      calculateScores()['Acne']!;

  // Prototype concern indicators
  bool get hasSensitivityConcern =>
      _isCompleted && sensitivityScore >= 4;

  bool get hasAcneConcern =>
      _isCompleted && acneScore >= 2;

  // Check uncertain sensitivity response
  bool get sensitivityUncertain {
    final answerIndex = _selectedAnswers[5];

    return answerIndex != null &&
        skinQuestions[5].answers[answerIndex].category ==
            'Unknown';
  }

  // Get the user's main skin concern
  String get mainConcern {
    final answerIndex =
        _selectedAnswers[totalQuestions - 1];

    if (answerIndex == null) {
      return 'Not selected';
    }

    return skinQuestions.last.answers[answerIndex].text;
  }

  // Restart the quiz
  void resetQuiz() {
    _currentIndex = 0;
    _selectedAnswers.clear();
    _isCompleted = false;
    notifyListeners();
  }
}
