import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/skin_analysis_provider.dart';

class SkinQuizScreen extends StatelessWidget {
  final VoidCallback? onViewResult;

  const SkinQuizScreen({
    super.key,
    this.onViewResult,
  });

  static const backgroundColor = Color(0xFF170D28);
  static const cardColor = Color(0xFF23143E);
  static const primaryColor = Color(0xFF6B4FA1);
  static const goldColor = Color(0xFFFFD700);
  static const subtitleColor = Color(0xFFB1A0D8);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SkinAnalysisProvider>();

    if (provider.isCompleted) {
      return _buildCompletedScreen(provider);
    }

    final question = provider.currentQuestion;

    return Container(
      color: backgroundColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Screen title
            const Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: goldColor,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Smart Skin Analysis',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Question number and progress percentage
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${provider.currentIndex + 1} '
                  'of ${provider.totalQuestions}',
                  style: const TextStyle(
                    color: goldColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(provider.progress * 100).round()}%',
                  style: const TextStyle(
                    color: subtitleColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: provider.progress,
                minHeight: 7,
                backgroundColor: const Color(0xFF39265B),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(
                  goldColor,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Question
            Text(
              question.question,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 24),

            // Answer options
            ...List.generate(question.answers.length, (index) {
              return _buildOptionCard(
                index: index,
                answer: question.answers[index].text,
                isSelected: provider.selectedAnswer == index,
                onTap: () => provider.selectAnswer(index),
              );
            }),

            const SizedBox(height: 24),

            // Navigation buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: provider.currentIndex == 0
                        ? null
                        : provider.previousQuestion,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: primaryColor,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Previous'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: !provider.hasAnswered
                        ? null
                        : () {
                            if (provider.isLastQuestion) {
                              if (provider.completeQuiz()) {
                                onViewResult?.call();
                              }
                            } else {
                              provider.nextQuestion();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: cardColor,
                      disabledForegroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      provider.isLastQuestion
                          ? 'View Results'
                          : 'Next Question',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              'Answer based on your usual skin condition.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: subtitleColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Answer selection card
  Widget _buildOptionCard({
    required int index,
    required String answer,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isSelected
            ? const Color(0xFF3F2668)
            : cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected
                ? goldColor
                : const Color(0xFF39265B),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isSelected
                      ? goldColor
                      : const Color(0xFF39265B),
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: TextStyle(
                      color: isSelected
                          ? backgroundColor
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    answer,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),

                if (isSelected)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      Icons.check_circle,
                      color: goldColor,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Quiz completed screen
  Widget _buildCompletedScreen(
    SkinAnalysisProvider provider,
  ) {
    return Container(
      width: double.infinity,
      color: backgroundColor,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: goldColor,
                size: 80,
              ),

              const SizedBox(height: 20),

              const Text(
                'Quiz Completed!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Your skin analysis is ready.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: subtitleColor,
                ),
              ),

              const SizedBox(height: 24),

              if (onViewResult != null)
                ElevatedButton(
                  onPressed: onViewResult,
                  child: const Text('View Results'),
                ),

              TextButton(
                onPressed: provider.resetQuiz,
                child: const Text(
                  'Retake Quiz',
                  style: TextStyle(color: goldColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
