class Prediction {
  final String label;
  final double confidence;

  const Prediction({required this.label, required this.confidence});

  factory Prediction.fromMap(Map<String, dynamic> map) {
    return Prediction(
      label: map['label'] as String,
      confidence: (map['confidence'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'label': label, 'confidence': confidence};
  }

  @override
  String toString() {
    return 'Prediction{label: $label, confidence: ${(confidence * 100).toStringAsFixed(1)}%}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Prediction &&
        other.label == label &&
        other.confidence == confidence;
  }

  @override
  int get hashCode => label.hashCode ^ confidence.hashCode;
}
