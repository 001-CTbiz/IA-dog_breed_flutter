# Modelos CoreML

Esta pasta deve conter o modelo CoreML exportado do seu treinamento YOLO.

## Como adicionar o modelo:

1. Após treinar seu modelo YOLO, execute o comando de exportação:
   ```bash
   python -m src.export_mobile
   ```

2. Copie o arquivo `best.mlmodel` da pasta `exports/coreml/` para esta pasta (`ios/Runner/Models/`)

3. No Xcode, arraste o arquivo `best.mlmodel` para o projeto iOS (target Runner)
   - Marque "Add to targets" para incluí-lo no bundle
   - O Xcode irá compilar automaticamente para `best.mlmodelc`

## Estrutura esperada:
```
ios/Runner/Models/
├── best.mlmodel          # Modelo CoreML original
└── README.md            # Este arquivo
```

## Opcional:
- Você também pode adicionar o arquivo `classes.txt` da pasta `data/` se precisar dos nomes das classes

## Notas:
- O modelo será automaticamente compilado pelo Xcode
- Certifique-se de que o modelo foi exportado corretamente para classificação (YOLOv8-CLS)
- O app irá procurar primeiro por `best.mlmodelc` (compilado) e depois por `best.mlmodel` (original)
