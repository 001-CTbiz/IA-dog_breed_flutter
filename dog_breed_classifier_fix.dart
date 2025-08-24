
// 📝 CORREÇÃO PARA lib/services/dog_breed_classifier.dart

class DogBreedClassifier {
  // ... código existente ...

  /// Classifica uma imagem usando o modelo CoreML
  static Future<ClassificationResult?> classifyImage(
    String imagePath, {
    int topK = 5,
    double confidenceThreshold = 0.4, // 🔧 THRESHOLD AJUSTADO
  }) async {
    try {
      print('🎯 DogBreedClassifier: Iniciando classificação');
      print('   📁 Caminho da imagem: $imagePath');
      print('   🔢 TopK: $topK');
      print('   📊 Threshold: $confidenceThreshold'); // 🔧 LOG ADICIONADO
      
      // ... código de web ...
      
      final stopwatch = Stopwatch()..start();

      final result = await _channel.invokeMethod('classifyImage', {
        'path': imagePath,
        'topK': topK,
      });

      stopwatch.stop();
      print('⏱️ DogBreedClassifier: Tempo de processamento: ${stopwatch.elapsedMilliseconds}ms');

      print('📊 DogBreedClassifier: Resultado recebido: $result');
      
      if (result == null || result is! List) {
        print('❌ DogBreedClassifier: Resultado inválido');
        return null;
      }
      
      print('✅ DogBreedClassifier: Resultado é uma List com ${result.length} itens');

      // 🔧 FILTRO DE CONFIANÇA ADICIONADO
      final predictions = (result as List)
          .map((e) => e as Map<String, dynamic>)
          .map((map) => Prediction.fromMap(map))
          .where((prediction) => prediction.confidence >= confidenceThreshold) // 🔧 FILTRO
          .toList();

      print('🎯 DogBreedClassifier: ${predictions.length} predições após filtro de confiança');
      
      // 🔧 LOG DETALHADO DAS PREDIÇÕES
      for (var i = 0; i < predictions.length; i++) {
        final pred = predictions[i];
        print('   ${i + 1}. ${pred.label}: ${(pred.confidence * 100).toStringAsFixed(1)}%');
      }

      final classificationResult = ClassificationResult(
        predictions: predictions,
        imagePath: imagePath,
        timestamp: DateTime.now(),
        processingTime: stopwatch.elapsed,
      );
      
      print('✅ DogBreedClassifier: ClassificationResult criado com ${predictions.length} predições!');
      return classificationResult;
    } catch (e, stackTrace) {
      print('❌ DogBreedClassifier: Erro - $e');
      print('   StackTrace: $stackTrace');
      return null;
    }
  }
  
  // ... resto do código ...
}
