import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/skin_analysis_provider.dart';

class SkinResultScreen extends StatelessWidget {
  final VoidCallback? onRetakeQuiz;

  const SkinResultScreen({
    super.key,
    this.onRetakeQuiz,
  });

  static const backgroundColor = Color(0xFF170D28);
  static const cardColor = Color(0xFF23143E);
  static const primaryColor = Color(0xFF6B4FA1);
  static const goldColor = Color(0xFFFFD700);
  static const subtitleColor = Color(0xFFB1A0D8);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SkinAnalysisProvider>();

    // Show empty state if quiz is not completed
    if (!provider.isCompleted) {
      return Container(
        width: double.infinity,
        color: backgroundColor,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.analytics_outlined,
                color: goldColor,
                size: 70,
              ),
              const SizedBox(height: 20),
              const Text(
                'No Analysis Result Yet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Complete the skin quiz first.',
                style: TextStyle(
                  color: subtitleColor,
                ),
              ),
              const SizedBox(height: 20),
              if (onRetakeQuiz != null)
                ElevatedButton(
                  onPressed: onRetakeQuiz,
                  child: const Text('Go to Analysis'),
                ),
            ],
          ),
        ),
      );
    }

    final skinType = provider.skinType;
    final scores = provider.calculateScores();

    final ingredients = getIngredients(skinType);

    final cautions = getCautions(
      skinType,
      provider.hasSensitivityConcern,
      provider.sensitivityUncertain,
    );

    return Container(
      color: backgroundColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Your Skin Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Skin type result
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: goldColor),
              ),
              child: Column(
                children: [
                  Icon(
                    getSkinIcon(skinType),
                    color: goldColor,
                    size: 60,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'ESTIMATED SKIN TYPE',
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    skinType == 'Inconclusive'
                        ? 'Inconclusive Result'
                        : '$skinType Skin',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: goldColor,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    getDescription(skinType),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Weighted scores
            _buildCard(
              title: 'Skin Type Scores',
              children: [
                _buildScoreBar('Dry', scores['Dry']!),
                _buildScoreBar('Oily', scores['Oily']!),
                _buildScoreBar(
                  'Combination',
                  scores['Combination']!,
                ),
                _buildScoreBar('Normal', scores['Normal']!),
              ],
            ),

            const SizedBox(height: 16),

            // Skin concerns
            _buildCard(
              title: 'Skin Concerns',
              children: [
                if (provider.hasSensitivityConcern)
                  _buildItem(
                    'Possible sensitivity',
                    Colors.orangeAccent,
                  ),

                if (provider.hasAcneConcern)
                  _buildItem(
                    'Reported acne concerns',
                    Colors.orangeAccent,
                  ),

                if (provider.sensitivityUncertain)
                  _buildItem(
                    'Sensitivity response is uncertain',
                    subtitleColor,
                  ),

                if (!provider.hasSensitivityConcern &&
                    !provider.hasAcneConcern &&
                    !provider.sensitivityUncertain)
                  _buildItem(
                    'No additional concern flagged by the quiz',
                    Colors.white,
                  ),

                const SizedBox(height: 12),

                Text(
                  'Main concern: ${provider.mainConcern}',
                  style: const TextStyle(
                    color: subtitleColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Ingredient recommendations
            _buildCard(
              title: 'Ingredients to Consider',
              titleColor: Colors.greenAccent,
              children: ingredients.map((ingredient) {
                return _buildItem(
                  ingredient,
                  Colors.white,
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Ingredients to use with caution
            _buildCard(
              title: 'Use With Caution',
              titleColor: Colors.redAccent,
              children: cautions.map((ingredient) {
                return _buildItem(
                  ingredient,
                  Colors.white,
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Retake quiz button
            ElevatedButton.icon(
              onPressed: () {
                provider.resetQuiz();
                onRetakeQuiz?.call();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retake Quiz'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'This result is based on self-reported answers '
              'and is for educational purposes only. '
              'It is not a medical diagnosis. '
              'Consult a dermatologist for persistent '
              'skin problems.',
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

  // Skin type descriptions
  String getDescription(String skinType) {
    switch (skinType) {
      case 'Dry':
        return 'Your answers suggest that your skin '
            'often feels dry or tight.';

      case 'Oily':
        return 'Your answers suggest noticeable oiliness '
            'across your face.';

      case 'Combination':
        return 'Your answers suggest an oily T-zone '
            'with normal or drier cheeks.';

      case 'Normal':
        return 'Your answers suggest generally balanced '
            'skin characteristics.';

      default:
        return 'Your answers show mixed characteristics. '
            'A single skin type could not be determined.';
    }
  }

  // General ingredient suggestions
  List<String> getIngredients(String skinType) {
    switch (skinType) {
      case 'Dry':
        return [
          'Ceramides',
          'Glycerin',
          'Hyaluronic acid',
        ];

      case 'Oily':
        return [
          'Glycerin in a lightweight moisturizer',
          'Hyaluronic acid in a lightweight moisturizer',
          'Oil-free, non-comedogenic formulations',
        ];

      case 'Combination':
        return [
          'Hyaluronic acid',
          'Glycerin',
          'Ceramides for drier areas',
        ];

      case 'Normal':
        return [
          'Glycerin',
          'Hyaluronic acid',
        ];

      default:
        return [
          'Gentle moisturizer suited to your skin',
          'No specific ingredients selected for this result',
        ];
    }
  }

  // General product cautions
  List<String> getCautions(
    String skinType,
    bool isSensitive,
    bool sensitivityUncertain,
  ) {
    final List<String> cautions = [
      'Products that cause irritation',
      'Harsh facial scrubs',
    ];

    if (skinType == 'Dry') {
      cautions.add('Strong exfoliating products');
    }

    if (skinType == 'Oily') {
      cautions.add('Harsh alcohol-based cleansers');
    }

    if (isSensitive || sensitivityUncertain) {
      cautions.add('Fragranced skincare products');
      cautions.add('Potentially irritating active ingredients');
    }

    return cautions;
  }

  // Icon for different skin types
  IconData getSkinIcon(String skinType) {
    switch (skinType) {
      case 'Dry':
        return Icons.wb_sunny_outlined;

      case 'Oily':
        return Icons.water_drop;

      case 'Combination':
        return Icons.opacity;

      case 'Normal':
        return Icons.auto_awesome;

      default:
        return Icons.help_outline;
    }
  }

  // Reusable result card
  Widget _buildCard({
    required String title,
    required List<Widget> children,
    Color titleColor = Colors.white,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  // Score progress bar
  Widget _buildScoreBar(String label, int score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                '$score/11',
                style: const TextStyle(color: goldColor),
              ),
            ],
          ),

          const SizedBox(height: 7),

          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (score / 11).clamp(0.0, 1.0).toDouble(),
              minHeight: 6,
              backgroundColor: const Color(0xFF39265B),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(
                goldColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable list item
  Widget _buildItem(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(color: color),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
