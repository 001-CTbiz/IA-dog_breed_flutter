import 'package:flutter/material.dart';
import '../models/prediction.dart';
import '../services/dog_breed_classifier.dart';

class PredictionCard extends StatelessWidget {
  final Prediction prediction;
  final bool isTop;

  const PredictionCard({
    super.key,
    required this.prediction,
    this.isTop = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confidencePercentage = (prediction.confidence * 100).toStringAsFixed(
      1,
    );
    final formattedLabel = DogBreedClassifier.formatBreedName(prediction.label);
    final confidenceColor = Color(
      DogBreedClassifier.getConfidenceColor(prediction.confidence),
    );

    return Card(
      elevation: isTop ? 8 : 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isTop
            ? BorderSide(color: confidenceColor, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Ícone da raça
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: confidenceColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.pets, color: confidenceColor, size: 28),
            ),

            const SizedBox(width: 16),

            // Informações da predição
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formattedLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: isTop ? FontWeight.bold : FontWeight.w500,
                      color: isTop ? confidenceColor : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Confiança: ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '$confidencePercentage%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: confidenceColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Barra de confiança
            Container(
              width: 60,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: theme.colorScheme.surfaceVariant,
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: prediction.confidence,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: confidenceColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
