#!/usr/bin/env python3
"""
Script para gerar ícones do app Dog Breeds
Converte SVG para PNG nos tamanhos necessários para iOS e Android
"""

import os
import subprocess
import sys

def check_dependencies():
    """Verifica se as dependências estão instaladas"""
    try:
        import cairosvg
        print("✅ cairosvg encontrado")
        return True
    except ImportError:
        print("❌ cairosvg não encontrado")
        print("Instalando...")
        try:
            subprocess.check_call([sys.executable, "-m", "pip", "install", "cairosvg"])
            print("✅ cairosvg instalado com sucesso")
            return True
        except subprocess.CalledProcessError:
            print("❌ Falha ao instalar cairosvg")
            return False

def generate_icons():
    """Gera os ícones nos tamanhos necessários"""
    
    # Verificar se o SVG existe
    svg_path = "assets/icon/icon.svg"
    if not os.path.exists(svg_path):
        print(f"❌ Arquivo SVG não encontrado: {svg_path}")
        return False
    
    # Criar pasta de saída
    output_dir = "assets/icon"
    os.makedirs(output_dir, exist_ok=True)
    
    # Tamanhos necessários para iOS e Android
    sizes = {
        # iOS
        "ios_1024": 1024,      # App Store
        "ios_180": 180,         # iPhone
        "ios_167": 167,         # iPad
        
        # Android
        "android_512": 512,     # Play Store
        "android_192": 192,     # Launcher
        "android_108": 108,     # Adaptive
        
        # Outros
        "web_512": 512,         # Web
        "macos_512": 512,       # macOS
    }
    
    print("🎨 Gerando ícones...")
    
    try:
        import cairosvg
        
        for name, size in sizes.items():
            output_path = os.path.join(output_dir, f"{name}.png")
            
            # Converter SVG para PNG
            cairosvg.svg2png(
                url=svg_path,
                write_to=output_path,
                output_width=size,
                output_height=size
            )
            
            print(f"✅ {name}.png ({size}x{size})")
        
        print("\n🎉 Todos os ícones foram gerados com sucesso!")
        return True
        
    except Exception as e:
        print(f"❌ Erro ao gerar ícones: {e}")
        return False

def create_flutter_launcher_icons_config():
    """Cria configuração para flutter_launcher_icons"""
    
    config = '''# Configuração para flutter_launcher_icons
flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  image_path: "assets/icon/ios_1024.png"
  min_sdk_android: 21
  remove_alpha_ios: true
  
  # Configurações específicas
  adaptive_icon_background: "#4F46E5"
  adaptive_icon_foreground: "assets/icon/android_108.png"
  
  # Web
  web:
    generate: true
    image_path: "assets/icon/web_512.png"
    background_color: "#4F46E5"
    theme_color: "#7C3AED"
  
  # macOS
  macos:
    generate: true
    image_path: "assets/icon/macos_512.png"
    icon_size: 512
  
  # Windows
  windows:
    generate: true
    image_path: "assets/icon/android_512.png"
    icon_size: 48
'''
    
    with open("pubspec.yaml", "r") as f:
        content = f.read()
    
    # Verificar se já existe a configuração
    if "flutter_launcher_icons:" in content:
        print("⚠️ Configuração flutter_launcher_icons já existe no pubspec.yaml")
        return
    
    # Adicionar ao final do arquivo
    with open("pubspec.yaml", "a") as f:
        f.write("\n" + config)
    
    print("✅ Configuração flutter_launcher_icons adicionada ao pubspec.yaml")

def main():
    """Função principal"""
    print("🚀 Gerador de Ícones para Dog Breeds App")
    print("=" * 50)
    
    # Verificar dependências
    if not check_dependencies():
        return False
    
    # Gerar ícones
    if not generate_icons():
        return False
    
    # Criar configuração
    create_flutter_launcher_icons_config()
    
    print("\n📱 Próximos passos:")
    print("1. Execute: flutter pub get")
    print("2. Execute: flutter pub run flutter_launcher_icons:main")
    print("3. Build e instale o app")
    
    return True

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)
