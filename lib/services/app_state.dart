import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/classification_result.dart';
import '../services/dog_breed_classifier.dart';
import '../services/image_service.dart';

class AppState extends ChangeNotifier {
  dynamic _selectedImage; // Pode ser File (mobile) ou XFile (web)
  ClassificationResult? _lastResult;
  List<ClassificationResult> _history = [];
  bool _isClassifying = false;
  String? _error;

  // Getters
  dynamic get selectedImage => _selectedImage;
  ClassificationResult? get lastResult => _lastResult;
  List<ClassificationResult> get history => _history;
  bool get isClassifying => _isClassifying;
  String? get error => _error;
  bool get hasResult => _lastResult != null;
  bool get hasImage => _selectedImage != null;

  /// Define a imagem selecionada
  void setSelectedImage(dynamic image) {
    if (image == null) {
      _selectedImage = null;
      _lastResult = null;
      _clearError();
      notifyListeners();
      return;
    }

    // Validar se é uma imagem válida
    if (!ImageService.isValidImage(image)) {
      _setError('Arquivo de imagem inválido. Use JPG, PNG ou WebP.');
      return;
    }

    _setSelectedImage(image);
  }

  /// Captura imagem da câmera
  Future<void> captureFromCamera() async {
    try {
      _clearError();
      final image = await ImageService.captureFromCamera();
      
      if (image != null) {
        setSelectedImage(image);
      } else {
        _setError('Nenhuma imagem foi capturada.');
      }
    } catch (e) {
      _setError('Erro ao capturar imagem: $e');
    }
  }

  /// Seleciona imagem da galeria
  Future<void> pickFromGallery() async {
    try {
      _clearError();
      final image = await ImageService.pickFromGallery();
      
      if (image != null) {
        setSelectedImage(image);
      } else {
        _setError('Nenhuma imagem foi selecionada.');
      }
    } catch (e) {
      _setError('Erro ao selecionar imagem: $e');
    }
  }

  /// Solicita permissões necessárias
  Future<void> requestPermissions() async {
    try {
      _clearError();
      
      final cameraStatus = await ImageService.getCameraPermissionStatus();
      final galleryStatus = await ImageService.getGalleryPermissionStatus();
      
      if (cameraStatus == PermissionStatus.granted && galleryStatus == PermissionStatus.granted) {
        // Todas as permissões já foram concedidas
        return;
      }
      
      // Solicitar permissões que não foram concedidas
      bool cameraGranted = true;
      bool galleryGranted = true;
      
      if (cameraStatus != PermissionStatus.granted) {
        cameraGranted = await ImageService.requestCameraPermission();
      }
      
      if (galleryStatus != PermissionStatus.granted) {
        galleryGranted = await ImageService.requestGalleryPermission();
      }
      
      if (!cameraGranted || !galleryGranted) {
        _setError('Permissões ainda não foram concedidas. Tente novamente ou abra as configurações.');
      }
    } catch (e) {
      _setError('Erro ao solicitar permissões: $e');
    }
  }

  /// Verifica se tem permissão de câmera
  Future<bool> hasCameraPermission() async {
    final status = await ImageService.getCameraPermissionStatus();
    return status == PermissionStatus.granted;
  }

  /// Verifica se tem permissão de galeria
  Future<bool> hasGalleryPermission() async {
    final status = await ImageService.getGalleryPermissionStatus();
    return status == PermissionStatus.granted;
  }

  /// Força verificação de permissões e tenta novamente
  Future<void> retryWithPermissionCheck() async {
    _clearError();
    
    // Aguardar um pouco para o sistema processar
    await Future.delayed(const Duration(milliseconds: 1000));
    
    // Verificar permissões novamente
    final cameraPermission = await hasCameraPermission();
    final galleryPermission = await hasGalleryPermission();
    
    print('🔐 Permissões após verificação:');
    print('   Câmera: $cameraPermission');
    print('   Galeria: $galleryPermission');
    
    if (cameraPermission && galleryPermission) {
      _setError('Permissões concedidas! Tente selecionar uma imagem novamente.');
    } else {
      _setError('Permissões ainda não foram concedidas. Tente novamente ou abra as configurações.');
    }
  }

  /// Define uma mensagem de erro
  void setError(String message) {
    _setError(message);
  }

  /// Classifica a imagem selecionada
  Future<void> classifyImage() async {
    print('🚀 AppState: Iniciando classificação de imagem');
    
    if (_selectedImage == null) {
      print('❌ AppState: Nenhuma imagem selecionada');
      _setError('Nenhuma imagem selecionada');
      return;
    }

    // Obter o caminho da imagem de forma segura
    final imagePath = ImageService.getImagePath(_selectedImage);
    print('✅ AppState: Imagem encontrada: $imagePath');

    try {
      _setClassifying(true);
      _clearError();
      print('🔄 AppState: Status atualizado para "classificando"');

      print('📞 AppState: Chamando DogBreedClassifier.classifyImage');
      final result = await DogBreedClassifier.classifyImage(
        imagePath,
        topK: 5,
      );

      print('📨 AppState: Resultado recebido do classificador');
      print('   🔍 Resultado é null? ${result == null}');
      
      if (result != null) {
        print('✅ AppState: Resultado válido recebido');
        print('   🎯 Número de predições: ${result.predictions.length}');
        print('   ⏱️ Tempo de processamento: ${result.processingTime.inMilliseconds}ms');
        
        _setResult(result);
        _addToHistory(result);
        print('✅ AppState: Resultado definido e adicionado ao histórico');
      } else {
        print('❌ AppState: Resultado é null - falha na classificação');
        _setError('Falha na classificação da imagem');
      }
    } catch (e, stackTrace) {
      print('❌ AppState: Erro durante classificação: $e');
      print('   StackTrace: $stackTrace');
      _setError('Erro durante a classificação: $e');
    } finally {
      _setClassifying(false);
      print('🏁 AppState: Classificação finalizada, status atualizado');
    }
  }

  /// Remove a imagem selecionada e resultado
  void clearImage() {
    _selectedImage = null;
    _lastResult = null;
    _clearError();
    notifyListeners();
  }

  /// Limpa apenas o resultado mantendo a imagem
  void clearResult() {
    _lastResult = null;
    _clearError();
    notifyListeners();
  }

  /// Limpa todo o histórico
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  /// Remove um item específico do histórico
  void removeFromHistory(int index) {
    if (index >= 0 && index < _history.length) {
      _history.removeAt(index);
      notifyListeners();
    }
  }

  // Métodos privados
  void _setSelectedImage(dynamic image) {
    _selectedImage = image;
    _lastResult = null;
    _clearError();
    notifyListeners();
  }

  void _setResult(ClassificationResult result) {
    _lastResult = result;
    notifyListeners();
  }

  void _addToHistory(ClassificationResult result) {
    _history.insert(0, result);
    // Manter apenas os últimos 20 resultados
    if (_history.length > 20) {
      _history = _history.take(20).toList();
    }
    notifyListeners();
  }

  void _setClassifying(bool value) {
    _isClassifying = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}

