import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_service.dart';

// Import condicional para web
import 'platform_image_web.dart' if (dart.library.io) 'platform_image_mobile.dart';

class PlatformImage extends StatefulWidget {
  final dynamic file; // Pode ser File (mobile) ou XFile (web)
  final Uint8List? bytes;
  final double? width;
  final double? height;
  final BoxFit? fit;

  const PlatformImage({
    super.key,
    this.file,
    this.bytes,
    this.width,
    this.height,
    this.fit,
  });

  @override
  State<PlatformImage> createState() => _PlatformImageState();
}

class _PlatformImageState extends State<PlatformImage> {
  Uint8List? _webBytes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb && widget.file != null) {
      _loadWebBytes();
    }
  }

  Future<void> _loadWebBytes() async {
    if (widget.file == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      // Na web, tentar ler os bytes do arquivo
      if (kIsWeb) {
        final bytes = await ImageService.getImageBytes(widget.file);
        setState(() {
          _webBytes = bytes;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Erro ao carregar bytes na web: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // Na web, tentar usar Image.network se o path for uma URL válida
      if (widget.file != null) {
        final imagePath = ImageService.getImagePath(widget.file);
        
        if (imagePath.startsWith('http') || imagePath.startsWith('blob:')) {
          return Image.network(
            imagePath,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                          : null,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Carregando imagem...',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              print('Erro ao carregar imagem na web: $error');
              return _buildWebPlaceholder(context);
            },
          );
        }
        
        // Se não for uma URL válida, tentar usar os bytes carregados
        if (_webBytes != null) {
          return Image.memory(
            _webBytes!,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
          );
        }
      }
      
      // Se não for uma URL válida ou não tiver bytes, mostrar placeholder
      return _buildWebPlaceholder(context);
    } else {
      // No mobile, usar File normalmente
      if (widget.file != null && widget.file is File) {
        return Image.file(
          widget.file as File,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
        );
      }
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.image,
          size: 48,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }
  }

  Widget _buildWebPlaceholder(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            'Imagem Selecionada',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pronto para análise',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
