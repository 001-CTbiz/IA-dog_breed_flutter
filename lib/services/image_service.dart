import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  /// Verifica o status atual da permissão de câmera
  static Future<PermissionStatus> getCameraPermissionStatus() async {
    if (kIsWeb) {
      // Na web, assumimos que as permissões são concedidas
      return PermissionStatus.granted;
    }
    return await Permission.camera.status;
  }

  /// Verifica o status atual da permissão de galeria
  static Future<PermissionStatus> getGalleryPermissionStatus() async {
    if (kIsWeb) {
      // Na web, assumimos que as permissões são concedidas
      return PermissionStatus.granted;
    }
    return await Permission.photos.status;
  }

  /// Solicita permissão de câmera com melhor tratamento
  static Future<bool> requestCameraPermission() async {
    if (kIsWeb) {
      // Na web, não precisamos solicitar permissões explicitamente
      return true;
    }
    
    final status = await Permission.camera.status;
    
    if (status.isGranted) {
      return true;
    }
    
    if (status.isDenied) {
      final result = await Permission.camera.request();
      return result.isGranted;
    }
    
    if (status.isPermanentlyDenied) {
      // Usuário negou permanentemente, abrir configurações
      await openAppSettings();
      return false;
    }
    
    return false;
  }

  /// Solicita permissão de galeria com melhor tratamento
  static Future<bool> requestGalleryPermission() async {
    if (kIsWeb) {
      // Na web, não precisamos solicitar permissões explicitamente
      return true;
    }
    
    final status = await Permission.photos.status;
    
    if (status.isGranted) {
      return true;
    }
    
    if (status.isDenied) {
      final result = await Permission.photos.request();
      return result.isGranted;
    }
    
    if (status.isPermanentlyDenied) {
      // Usuário negou permanentemente, abrir configurações
      await openAppSettings();
      return false;
    }
    
    return false;
  }

  /// Captura uma imagem da câmera
  static Future<dynamic> captureFromCamera() async {
    try {
      final hasPermission = await requestCameraPermission();
      if (!hasPermission) {
        throw Exception('Permissão de câmera negada. Por favor, permita o acesso à câmera nas configurações.');
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          // Na web, retornar XFile diretamente para evitar problemas de tipo
          return image;
        }
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Erro ao capturar imagem da câmera: $e');
      rethrow;
    }
  }

  /// Seleciona uma imagem da galeria
  static Future<dynamic> pickFromGallery() async {
    try {
      final hasPermission = await requestGalleryPermission();
      if (!hasPermission) {
        throw Exception('Permissão de galeria negada. Por favor, permita o acesso às fotos nas configurações.');
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          // Na web, retornar XFile diretamente para evitar problemas de tipo
          return image;
        }
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Erro ao selecionar imagem da galeria: $e');
      rethrow;
    }
  }

  /// Mostra dialog para escolher fonte da imagem
  static Future<dynamic> showImageSourceDialog() async {
    // Esta função será implementada na UI
    // Por agora, retorna null
    return null;
  }

  /// Verifica se o arquivo de imagem é válido
  static bool isValidImage(dynamic file) {
    if (file == null) {
      return false;
    }

    if (kIsWeb && file is XFile) {
      // Na web, verificar extensão do nome do arquivo
      final name = file.name.toLowerCase();
      return name.endsWith('.jpg') ||
          name.endsWith('.jpeg') ||
          name.endsWith('.png') ||
          name.endsWith('.webp');
    }

    if (file is File) {
      if (!file.existsSync()) {
        return false;
      }
      final extension = file.path.toLowerCase();
      return extension.endsWith('.jpg') ||
          extension.endsWith('.jpeg') ||
          extension.endsWith('.png') ||
          extension.endsWith('.webp');
    }

    return false;
  }

  /// Obtém o tamanho do arquivo em MB
  static double getFileSizeInMB(dynamic file) {
    if (kIsWeb && file is XFile) {
      // Na web, não podemos obter o tamanho exato sem ler os bytes
      // Retornar um valor padrão ou 0
      return 0.0;
    }

    if (file is File) {
      final bytes = file.lengthSync();
      return bytes / (1024 * 1024);
    }

    return 0.0;
  }

  /// Obtém os bytes da imagem (útil para web)
  static Future<Uint8List?> getImageBytes(dynamic file) async {
    try {
      if (kIsWeb && file is XFile) {
        return await file.readAsBytes();
      }

      if (file is File) {
        return await file.readAsBytes();
      }

      return null;
    } catch (e) {
      print('Erro ao ler bytes da imagem: $e');
      return null;
    }
  }

  /// Obtém o caminho da imagem de forma segura para web e mobile
  static String getImagePath(dynamic file) {
    if (kIsWeb && file is XFile) {
      return file.path;
    }

    if (file is File) {
      return file.path;
    }

    return '';
  }
}
