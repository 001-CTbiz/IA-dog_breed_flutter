import 'prediction.dart';

class ClassificationResult {
  final List<Prediction> predictions;
  final String imagePath;
  final DateTime timestamp;
  final Duration processingTime;

  const ClassificationResult({
    required this.predictions,
    required this.imagePath,
    required this.timestamp,
    required this.processingTime,
  });

  factory ClassificationResult.fromMap(Map<String, dynamic> map) {
    return ClassificationResult(
      predictions: (map['predictions'] as List)
          .map((p) => Prediction.fromMap(p as Map<String, dynamic>))
          .toList(),
      imagePath: map['imagePath'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      processingTime: Duration(milliseconds: map['processingTimeMs'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'predictions': predictions.map((p) => p.toMap()).toList(),
      'imagePath': imagePath,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'processingTimeMs': processingTime.inMilliseconds,
    };
  }

  Prediction? get topPrediction {
    if (predictions.isEmpty) return null;
    return predictions.first;
  }

  List<Prediction> getTopK(int k) {
    return predictions.take(k).toList();
  }

  @override
  String toString() {
    return 'ClassificationResult{predictions: ${predictions.length}, topPrediction: ${topPrediction?.toString()}, processingTime: ${processingTime.inMilliseconds}ms}';
  }
}
