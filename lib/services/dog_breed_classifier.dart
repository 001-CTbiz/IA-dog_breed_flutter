import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import '../models/prediction.dart';
import '../models/classification_result.dart';

class DogBreedClassifier {
  static const _channel = MethodChannel('dog_breed/classify');

  /// Classifica uma imagem usando o modelo CoreML
  ///
  /// [imagePath] - Caminho para o arquivo de imagem
  /// [topK] - Número de predições a retornar (padrão: 5)
  /// [confidenceThreshold] - Threshold mínimo de confiança (padrão: 0.4)
  ///
  /// Retorna [ClassificationResult] com as predições ou null em caso de erro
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

      // Na web, retornar resultado simulado por enquanto
      if (kIsWeb) {
        print(
          '🌐 DogBreedClassifier: Executando na web - retornando resultado simulado',
        );
        final stopwatch = Stopwatch()..start();

        // Simular tempo de processamento
        await Future.delayed(const Duration(milliseconds: 200));
        stopwatch.stop();

        // Retornar resultado vazio (sem predições) para testar a UI
        return ClassificationResult(
          predictions:
              [], // Lista vazia para testar a mensagem "Nenhuma raça identificada"
          imagePath: imagePath,
          timestamp: DateTime.now(),
          processingTime: stopwatch.elapsed,
        );
      }

      final stopwatch = Stopwatch()..start();

      final result = await _channel.invokeMethod('classifyImage', {
        'path': imagePath,
        'topK': topK,
      });

      stopwatch.stop();
      print(
        '⏱️ DogBreedClassifier: Tempo de processamento: ${stopwatch.elapsedMilliseconds}ms',
      );

      print('📊 DogBreedClassifier: Resultado recebido: $result');
      print('   🔍 Tipo do resultado: ${result.runtimeType}');

      if (result == null) {
        print('❌ DogBreedClassifier: Resultado é null');
        return null;
      }

      if (result is! List) {
        print(
          '❌ DogBreedClassifier: Resultado não é uma List, é ${result.runtimeType}',
        );
        return null;
      }

      print(
        '✅ DogBreedClassifier: Resultado é uma List com ${result.length} itens',
      );

      // 🔧 FILTRO DE CONFIANÇA ADICIONADO
      final predictions = (result as List)
          .map((e) {
            print('   📋 Processando item: $e (${e.runtimeType})');
            // Converte Map<Object?, Object?> para Map<String, dynamic>
            if (e is Map) {
              return Map<String, dynamic>.from(e);
            }
            return e as Map<String, dynamic>;
          })
          .map((map) {
            print('   🏷️ Criando Prediction: $map');
            return Prediction.fromMap(map);
          })
          .where(
            (prediction) => prediction.confidence >= confidenceThreshold,
          ) // 🔧 FILTRO
          .toList();

      print(
        '🎯 DogBreedClassifier: ${predictions.length} predições após filtro de confiança',
      );
      for (var i = 0; i < predictions.length; i++) {
        final pred = predictions[i];
        print(
          '   ${i + 1}. ${pred.label}: ${(pred.confidence * 100).toStringAsFixed(1)}%',
        );
      }

      final classificationResult = ClassificationResult(
        predictions: predictions,
        imagePath: imagePath,
        timestamp: DateTime.now(),
        processingTime: stopwatch.elapsed,
      );

      print(
        '✅ DogBreedClassifier: ClassificationResult criado com ${predictions.length} predições!',
      );
      return classificationResult;
    } on PlatformException catch (e) {
      print('❌ DogBreedClassifier: PlatformException - ${e.message}');
      print('   Código: ${e.code}');
      print('   Detalhes: ${e.details}');
      return null;
    } catch (e, stackTrace) {
      print('❌ DogBreedClassifier: Erro inesperado - $e');
      print('   StackTrace: $stackTrace');
      return null;
    }
  }

  /// Verifica se o classificador está disponível
  static Future<bool> isAvailable() async {
    try {
      await _channel.invokeMethod('isAvailable');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Formata o nome da raça para exibição
  static String formatBreedName(String breedLabel) {
    // Se o label já é um nome de raça (não um ID), retorna como está
    if (breedLabel.contains(' ') || breedLabel.contains('-')) {
      return breedLabel;
    }
    
    // Se for um ID numérico, converte para nome de raça
    try {
      final id = int.parse(breedLabel);
      return _getBreedNameFromId(id);
    } catch (e) {
      // Se não for um ID válido, tenta formatar como antes
      return breedLabel
          .split('_')
          .map(
            (word) => word.isEmpty
                ? ''
                : word[0].toUpperCase() + word.substring(1).toLowerCase(),
          )
          .join(' ');
    }
  }

  /// Obtém o nome da raça baseado no ID
  static String _getBreedNameFromId(int id) {
    // Mapeamento das 120 raças (Stanford Dogs Dataset)
    const breedNames = [
      "Affenpinscher", "Afghan Hound", "African Hunting Dog", "Airedale", "American Staffordshire Terrier",
      "Appenzeller", "Australian Terrier", "Basenji", "Basset", "Beagle", "Bedlington Terrier",
      "Bernese Mountain Dog", "Black and Tan Coonhound", "Blenheim Spaniel", "Bloodhound",
      "Bluetick", "Border Collie", "Border Terrier", "Borzoi", "Boston Bull", "Bouvier des Flandres",
      "Boxer", "Brabancon Griffon", "Briard", "Brittany Spaniel", "Bull Mastiff", "Cairn",
      "Cardigan", "Chesapeake Bay Retriever", "Chow", "Clumber", "Cocker Spaniel", "Collie",
      "Curly Coated Retriever", "Dandie Dinmont", "Dhole", "Dingo", "Doberman", "English Foxhound",
      "English Setter", "English Springer", "Entlebucher", "Eskimo Dog", "Flat Coated Retriever",
      "French Bulldog", "German Shepherd", "German Short Haired Pointer", "Giant Schnauzer",
      "Golden Retriever", "Gordon Setter", "Great Dane", "Great Pyrenees", "Greater Swiss Mountain Dog",
      "Groenendael", "Ibizan Hound", "Irish Setter", "Irish Terrier", "Irish Water Spaniel",
      "Irish Wolfhound", "Italian Greyhound", "Japanese Spaniel", "Keeshond", "Kelpie",
      "Kerry Blue Terrier", "Komondor", "Kuvasz", "Labrador Retriever", "Lakeland Terrier",
      "Leonberg", "Lhasa", "Malamute", "Malinois", "Maltese Dog", "Mexican Hairless",
      "Miniature Pinscher", "Miniature Poodle", "Miniature Schnauzer", "Newfoundland",
      "Norfolk Terrier", "Norwegian Elkhound", "Norwich Terrier", "Old English Sheepdog",
      "Otterhound", "Papillon", "Pekinese", "Pembroke", "Pomeranian", "Pug", "Redbone",
      "Rhodesian Ridgeback", "Rottweiler", "Saint Bernard", "Saluki", "Samoyed", "Schipperke",
      "Scotch Terrier", "Scottish Deerhound", "Sealyham Terrier", "Shetland Sheepdog",
      "Shih Tzu", "Siberian Husky", "Silky Terrier", "Soft Coated Wheaten Terrier",
      "Staffordshire Bullterrier", "Standard Poodle", "Standard Schnauzer", "Sussex Spaniel",
      "Tibetan Mastiff", "Tibetan Terrier", "Toy Poodle", "Toy Terrier", "Vizsla",
      "Walker Hound", "Weimaraner", "Welsh Springer Spaniel", "West Highland White Terrier",
      "Whippet", "Wire Haired Fox Terrier", "Yorkshire Terrier"
    ];
    
    if (id >= 0 && id < breedNames.length) {
      return _translateToPortuguese(breedNames[id]);
    }
    
    return "Raça Desconhecida";
  }

  /// Traduz nomes de raças para português
  static String _translateToPortuguese(String englishName) {
    const portugueseNames = {
      "French Bulldog": "Bulldog Francês",
      "German Shepherd": "Pastor Alemão",
      "Golden Retriever": "Golden Retriever",
      "Labrador Retriever": "Labrador Retriever",
      "Bulldog": "Bulldog",
      "Poodle": "Poodle",
      "Rottweiler": "Rottweiler",
      "Beagle": "Beagle",
      "Dachshund": "Dachshund",
      "Yorkshire Terrier": "Yorkshire Terrier",
      "Boxer": "Boxer",
      "Chihuahua": "Chihuahua",
      "Great Dane": "Dogue Alemão",
      "Siberian Husky": "Husky Siberiano",
      "Border Collie": "Border Collie",
      "Bernese Mountain Dog": "Cão de Montanha dos Pirenéus",
      "Saint Bernard": "São Bernardo",
      "Newfoundland": "Terra Nova",
      "Mastiff": "Mastiff",
      "Irish Wolfhound": "Wolfhound Irlandês",
      "Shih Tzu": "Shih Tzu",
      "Pomeranian": "Pomerânia",
      "Pug": "Pug",
      "Chow": "Chow Chow",
      "Shar Pei": "Shar Pei",
      "Akita": "Akita",
      "Shiba Inu": "Shiba Inu",
      "Husky": "Husky",
      "Malamute": "Malamute do Alasca",
      "Samoyed": "Samoyed",
      "Pekingese": "Pequinês",
      "Lhasa Apso": "Lhasa Apso",
      "Tibetan Terrier": "Terrier Tibetano",
      "Tibetan Mastiff": "Mastiff Tibetano",
      "Shar-Pei": "Shar-Pei",
      "Akita Inu": "Akita Inu",
      "Shiba": "Shiba",
      "Alaskan Malamute": "Malamute do Alasca",
      "Alaskan Husky": "Husky do Alasca",
      "Greenland Dog": "Cão da Groenlândia",
      "Canadian Eskimo Dog": "Cão Esquimó Canadense",
      "American Eskimo Dog": "Cão Esquimó Americano",
      "Volpino Italiano": "Volpino Italiano",
      "German Spitz": "Spitz Alemão",
      "Japanese Spitz": "Spitz Japonês",
      "Eurasier": "Eurasier",
      "Kai Ken": "Kai Ken",
      "Kishu Ken": "Kishu Ken",
      "Hokkaido": "Hokkaido",
      "Shikoku": "Shikoku",
      "Tosa": "Tosa",
      "Tibetan Spaniel": "Spaniel Tibetano",
    };
    
    return portugueseNames[englishName] ?? englishName;
  }

  /// Obtém a cor baseada na confiança da predição
  static int getConfidenceColor(double confidence) {
    if (confidence >= 0.8) {
      return 0xFF4CAF50; // Verde - Alta confiança
    } else if (confidence >= 0.6) {
      return 0xFFFF9800; // Laranja - Média confiança
    } else {
      return 0xFFF44336; // Vermelho - Baixa confiança
    }
  }
}
