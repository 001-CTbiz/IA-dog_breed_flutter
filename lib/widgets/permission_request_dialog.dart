import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionRequestDialog extends StatelessWidget {
  final String title;
  final String message;
  final String permissionType;
  final VoidCallback? onGranted;
  final VoidCallback? onDenied;

  const PermissionRequestDialog({
    super.key,
    required this.title,
    required this.message,
    required this.permissionType,
    this.onGranted,
    this.onDenied,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: 16),
          Text(
            'Este app precisa de permissão para acessar sua $permissionType para funcionar corretamente.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDenied?.call();
          },
          child: const Text('Não Agora'),
        ),
        FilledButton(
          onPressed: () async {
            Navigator.of(context).pop();
            
            try {
              PermissionStatus status;
              
              if (permissionType.toLowerCase().contains('câmera')) {
                status = await Permission.camera.request();
                print('🔐 Status da permissão de câmera: $status');
              } else if (permissionType.toLowerCase().contains('galeria') || 
                         permissionType.toLowerCase().contains('fotos')) {
                status = await Permission.photos.request();
                print('🔐 Status da permissão de galeria: $status');
              } else {
                return;
              }
              
              // Aguardar um pouco para o sistema processar
              await Future.delayed(const Duration(milliseconds: 500));
              
              if (status.isGranted) {
                print('✅ Permissão concedida! Executando callback...');
                onGranted?.call();
              } else {
                print('❌ Permissão negada. Status: $status');
                // Se foi negada, mostrar mensagem
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Permissão de $permissionType negada. Tente novamente.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              }
            } catch (e) {
              print('❌ Erro ao solicitar permissão: $e');
            }
          },
          child: const Text('Permitir'),
        ),
      ],
    );
  }
}
