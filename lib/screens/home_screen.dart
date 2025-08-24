import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/app_state.dart';
import '../widgets/prediction_card.dart';
import '../widgets/image_source_dialog.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/permission_request_dialog.dart';
import '../widgets/permission_settings_dialog.dart';
import '../widgets/platform_image.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reconhecimento de Raças'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Seção de seleção de imagem
                _buildImageSection(context, appState),

                const SizedBox(height: 24),

                // Botões de ação
                _buildActionButtons(context, appState),

                const SizedBox(height: 24),

                // Seção de resultados
                _buildResultsSection(context, appState),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, AppState appState) {
    if (appState.selectedImage != null) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              PlatformImage(
                file: appState.selectedImage!,
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: FloatingActionButton.small(
                  onPressed: () => appState.clearImage(),
                  backgroundColor: Colors.black54,
                  child: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
          style: BorderStyle.solid,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () => _selectImage(context, appState),
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Selecionar Imagem',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Toque aqui para adicionar uma foto de um cão',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, AppState appState) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: appState.hasImage && !appState.isClassifying
                ? () => _selectImage(context, appState)
                : null,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Nova Imagem'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FilledButton.icon(
            onPressed: appState.hasImage && !appState.isClassifying
                ? () => appState.classifyImage()
                : null,
            icon: appState.isClassifying
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.pets),
            label: Text(
              appState.isClassifying ? 'Analisando...' : 'Identificar Raça',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsSection(BuildContext context, AppState appState) {
    if (appState.isClassifying) {
      return const ClassificationLoadingIndicator();
    }

            if (appState.error != null) {
      return Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.error,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      appState.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
              // Botão para tentar novamente se for erro de permissão
              if (appState.error!.toLowerCase().contains('permissão')) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => appState.retryWithPermissionCheck(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Verificar Permissões'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (appState.hasResult) {
      final result = appState.lastResult!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resultados da Análise',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Tempo de processamento: ${result.processingTime.inMilliseconds}ms',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          
          // Se não há predições, mostrar mensagem
          if (result.predictions.isEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nenhuma raça identificada',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'O modelo não conseguiu identificar uma raça de cão nesta imagem com confiança suficiente.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '💡 Dicas:',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Certifique-se que a foto mostra claramente um cão\n'
                    '• Tente uma foto com boa iluminação\n'
                    '• O cão deve estar bem visível na imagem',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          // Se há predições, mostrar normalmente
          ...result.predictions.asMap().entries.map((entry) {
            final index = entry.key;
            final prediction = entry.value;
            return PredictionCard(prediction: prediction, isTop: index == 0);
          }).toList(),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _selectImage(BuildContext context, AppState appState) async {
    final source = await ImageSourceDialog.show(context);
    if (source != null) {
      if (source == 'camera') {
        await _handleCameraPermission(context, appState);
      } else if (source == 'gallery') {
        await _handleGalleryPermission(context, appState);
      }
    }
  }

  Future<void> _handleCameraPermission(BuildContext context, AppState appState) async {
    final hasPermission = await appState.hasCameraPermission();
    
    if (hasPermission) {
              await appState.captureFromCamera();
    } else {
      final status = await Permission.camera.status;
      
      if (status.isPermanentlyDenied) {
        // Mostrar diálogo para abrir configurações
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => PermissionSettingsDialog(
              title: 'Permissão de Câmera Necessária',
              message: 'Para usar a câmera, você precisa permitir o acesso nas configurações do app.',
              permissionType: 'câmera',
            ),
          );
        }
      } else if (status.isDenied) {
        // Mostrar diálogo para solicitar permissão
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => PermissionRequestDialog(
              title: 'Permissão de Câmera',
              message: 'Este app precisa acessar sua câmera para tirar fotos de cães.',
              permissionType: 'câmera',
              onGranted: () async {
                await appState.captureFromCamera();
              },
            ),
          );
        }
      } else {
        // Status desconhecido, mostrar erro
        appState.setError('Status de permissão desconhecido: $status');
      }
    }
  }

  Future<void> _handleGalleryPermission(BuildContext context, AppState appState) async {
    final hasPermission = await appState.hasGalleryPermission();
    
    if (hasPermission) {
              await appState.pickFromGallery();
    } else {
      final status = await Permission.photos.status;
      
      if (status.isPermanentlyDenied) {
        // Mostrar diálogo para abrir configurações
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => PermissionSettingsDialog(
              title: 'Permissão de Galeria Necessária',
              message: 'Para acessar suas fotos, você precisa permitir o acesso nas configurações do app.',
              permissionType: 'galeria',
            ),
          );
        }
      } else if (status.isDenied) {
        // Mostrar diálogo para solicitar permissão
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => PermissionRequestDialog(
              title: 'Permissão de Galeria',
              message: 'Este app precisa acessar suas fotos para selecionar imagens de cães.',
              permissionType: 'galeria',
              onGranted: () async {
                await appState.pickFromGallery();
              },
            ),
          );
        }
      } else {
        // Status desconhecido, mostrar erro
        appState.setError('Status de permissão desconhecido: $status');
      }
    }
  }
}
