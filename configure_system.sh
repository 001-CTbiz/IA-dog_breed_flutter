#!/bin/bash

echo "🔧 Configurando sistema para desenvolvimento Flutter/iOS..."

# 1. Configurações do Xcode
echo "📱 Configurando Xcode..."
sudo xcode-select --install 2>/dev/null || echo "Xcode Command Line Tools já instalado"

# 2. Configurações do CocoaPods
echo "🚀 Configurando CocoaPods..."
sudo gem install cocoapods 2>/dev/null || echo "CocoaPods já instalado"

# 3. Limpar cache
echo "🧹 Limpando cache..."
flutter clean
cd ios
pod deintegrate 2>/dev/null || echo "Pods já desintegrados"
pod install
cd ..

# 4. Configurações de privacidade
echo "🔐 Instruções para configurações manuais:"
echo ""
echo "IMPORTANTE: Configure manualmente no macOS:"
echo "1. Configurações do Sistema → Privacidade e Segurança → Automação"
echo "2. Marque: Terminal → Xcode (se aparecer)"
echo "3. Marque: Visual Studio Code → Xcode (se aparecer)"
echo ""
echo "Para abrir as configurações, execute:"
echo "open 'x-apple.systempreferences:com.apple.preference.security?Privacy_Automation'"

# 5. Verificar Flutter
echo "✅ Verificando Flutter..."
flutter doctor

echo ""
echo "🎉 Configuração concluída!"
echo "🚀 Para executar o app: flutter run -d 'iPhone 16 Pro'"
