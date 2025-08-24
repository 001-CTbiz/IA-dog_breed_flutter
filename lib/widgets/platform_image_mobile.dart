import 'dart:typed_data';

class PlatformImageWeb {
  static Future<Uint8List?> loadImageBytes(dynamic file) async {
    // No mobile, não precisamos implementar isso
    // O Image.file funciona diretamente
    return null;
  }
}
