# Dog Breed Recognition App

Uma aplicação móvel desenvolvida em **Flutter** para identificação automática de raças de cães usando inteligência artificial.

## 🎯 Sobre o Projeto

Esta aplicação permite aos usuários identificar raças de cães através de fotos tiradas diretamente do dispositivo ou selecionadas da galeria. Utiliza um modelo de machine learning treinado especificamente para classificação de raças caninas, oferecendo uma experiência intuitiva e precisa.

## 🚀 Tecnologias Utilizadas

- **Flutter**: Framework de desenvolvimento multiplataforma
- **CoreML**: Biblioteca de machine learning da Apple para iOS
- **YOLOv8**: Modelo de deep learning para classificação de imagens
- **Dart**: Linguagem de programação principal

## 📱 Funcionalidades

- **Identificação de Raças**: Reconhecimento automático de mais de 120 raças de cães
- **Interface Intuitiva**: Design moderno e fácil de usar
- **Histórico**: Armazenamento local das identificações realizadas
- **Múltiplas Fontes**: Captura de câmera e seleção da galeria
- **Resultados Precisos**: Exibição das top predições com scores de confiança

## 🏗️ Arquitetura

A aplicação é construída seguindo as melhores práticas de desenvolvimento Flutter:

- **Screens**: Telas principais (Home, History)
- **Services**: Lógica de negócio e integração com CoreML
- **Models**: Estruturas de dados para resultados de classificação
- **Widgets**: Componentes reutilizáveis da interface
- **Utils**: Utilitários e helpers

## 🔧 Integração com CoreML

O modelo de machine learning utilizado nesta aplicação foi desenvolvido e treinado usando o projeto detalhado em:

**[Dog Breed Recognition with YOLOv8 (Classification)](/Users/ceogrouppra/projects/IA/IA-dog_breed/mobile/dog_breed_app_new/README%20copy.md)**

Este projeto inclui:
- Treinamento completo do modelo YOLOv8 para classificação
- Sistema de configurações para diferentes cenários
- Pipeline automatizado de preparação de dados
- Exportação otimizada para CoreML (iOS)
- Suporte para múltiplas plataformas mobile

## 📱 Plataformas Suportadas

- **iOS**: Nativo com CoreML
- **Android**: Suporte via Flutter
- **Web**: Interface web responsiva
- **Desktop**: Versões para macOS, Windows e Linux

## 🚀 Como Executar

### Pré-requisitos
- Flutter SDK (versão 3.0 ou superior)
- Dart SDK
- Xcode (para iOS)
- Android Studio (para Android)

### Instalação

```bash
# 1. Clone o repositório
git clone [URL_DO_REPOSITORIO]

# 2. Navegue para o diretório
cd dog_breed_app_new

# 3. Instale as dependências
flutter pub get

# 4. Execute a aplicação
flutter run
```

### Configuração iOS (CoreML)

Para iOS, certifique-se de que o modelo CoreML está presente em:
```
ios/Runner/Models/best.mlpackage
```

## 📊 Modelo de Machine Learning

O modelo utilizado foi treinado com:
- **Dataset**: Stanford Dogs (120 raças, 20k+ imagens)
- **Framework**: Ultralytics YOLOv8 Classification
- **Arquitetura**: Transfer Learning com modelos pré-treinados
- **Otimização**: Específica para dispositivos móveis

## 🎨 Interface do Usuário

A aplicação apresenta uma interface moderna e intuitiva:
- **Tela Principal**: Captura e seleção de imagens
- **Resultados**: Exibição clara das predições
- **Histórico**: Lista organizada das identificações anteriores
- **Navegação**: Sistema de navegação intuitivo

## 🔒 Permissões

A aplicação solicita as seguintes permissões:
- **Câmera**: Para captura de fotos
- **Galeria**: Para seleção de imagens existentes
- **Armazenamento**: Para salvar histórico local

## 📈 Performance

- **Tempo de Inferência**: < 2 segundos em dispositivos modernos
- **Precisão**: Acurácia superior a 88% no conjunto de validação
- **Otimização**: Modelo quantizado para eficiência mobile
- **Memória**: Uso otimizado de recursos do dispositivo

## 🛠️ Desenvolvimento

### Estrutura do Projeto
```
lib/
├── main.dart                 # Ponto de entrada da aplicação
├── models/                   # Modelos de dados
├── screens/                  # Telas da aplicação
├── services/                 # Serviços e lógica de negócio
├── utils/                    # Utilitários
└── widgets/                  # Componentes reutilizáveis
```

### Comandos Úteis

```bash
# Análise estática
flutter analyze

# Testes
flutter test

# Build para produção
flutter build ios
flutter build apk 
```

## 🤝 Contribuição

Contribuições são bem-vindas! Para contribuir:

1. Fork o projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request

## 📄 Licença

Este projeto está licenciado sob a **Licença AGPL v3.0** - veja o arquivo [LICENSE.txt](LICENSE.txt) para detalhes.

A Licença AGPL (GNU Affero General Public License) é uma licença de software livre que:
- Permite uso, modificação e distribuição
- Requer que o código fonte seja disponibilizado
- Aplica-se também ao uso em rede
- Garante que as liberdades sejam preservadas

## 👨‍💻 Autor

**Jonas Santos da Silva**  
CEO | CONTADOR | Desenvolvedor de Software | Pesquisador em IA  
[linkedin.com/in/jonas-ceo](https://linkedin.com/in/jonas-ceo)

## 🙏 Agradecimentos

- **Flutter Team** pelo framework excepcional
- **Apple** pela biblioteca CoreML
- **Ultralytics** pelo YOLOv8
- **Stanford Dogs Dataset** pelos dados de treinamento
- **Comunidade Flutter** pelo suporte contínuo

## 📚 Recursos Adicionais

- [Documentação Flutter](https://docs.flutter.dev/)
- [CoreML Documentation](https://developer.apple.com/documentation/coreml)
- [YOLOv8 Documentation](https://docs.ultralytics.com/)
- [Projeto de Treinamento](/Users/ceogrouppra/projects/IA/IA-dog_breed/mobile/dog_breed_app_new/README%20copy.md)

---

**🚀 Desenvolvido com ❤️ usando Flutter e CoreML para democratizar a identificação de raças de cães!**
