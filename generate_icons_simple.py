#!/usr/bin/env python3
"""
Script simples para gerar ícones do app Dog Breeds
Usa apenas Pillow para criar ícones básicos
"""

import os
from PIL import Image, ImageDraw, ImageFont
import math

def create_icon(size):
    """Cria um ícone simples com pata de cachorro"""
    
    # Criar imagem com fundo transparente
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Cores
    background_color = (79, 70, 229, 255)  # Azul
    paw_color = (255, 255, 255, 255)       # Branco
    accent_color = (124, 58, 237, 255)     # Roxo
    
    # Centro da imagem
    center = size // 2
    radius = int(size * 0.4)
    
    # Desenhar fundo circular
    draw.ellipse(
        [center - radius, center - radius, center + radius, center + radius],
        fill=background_color
    )
    
    # Desenhar pata de cachorro
    paw_radius = int(radius * 0.6)
    
    # Pata principal
    draw.ellipse(
        [center - paw_radius, center - paw_radius//2, 
         center + paw_radius, center + paw_radius//2],
        fill=paw_color
    )
    
    # Dedos da pata
    toe_radius = int(paw_radius * 0.3)
    
    # Dedo esquerdo
    draw.ellipse(
        [center - paw_radius - toe_radius//2, center - paw_radius//2 - toe_radius,
         center - paw_radius + toe_radius//2, center - paw_radius//2 + toe_radius],
        fill=paw_color
    )
    
    # Dedo central
    draw.ellipse(
        [center - toe_radius//2, center - paw_radius//2 - toe_radius,
         center + toe_radius//2, center - paw_radius//2 + toe_radius],
        fill=paw_color
    )
    
    # Dedo direito
    draw.ellipse(
        [center + paw_radius - toe_radius//2, center - paw_radius//2 - toe_radius,
         center + paw_radius + toe_radius//2, center - paw_radius//2 + toe_radius],
        fill=paw_color
    )
    
    # Almofada central
    pad_radius = int(paw_radius * 0.4)
    draw.ellipse(
        [center - pad_radius, center + pad_radius//2,
         center + pad_radius, center + pad_radius + pad_radius//2],
        fill=paw_color
    )
    
    # Adicionar alguns detalhes decorativos
    small_radius = int(radius * 0.1)
    
    # Círculos decorativos
    for i in range(4):
        angle = i * math.pi / 2
        x = center + int(radius * 0.7 * math.cos(angle))
        y = center + int(radius * 0.7 * math.sin(angle))
        draw.ellipse(
            [x - small_radius, y - small_radius, x + small_radius, y + small_radius],
            fill=accent_color
        )
    
    return img

def generate_icons():
    """Gera os ícones nos tamanhos necessários"""
    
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
        for name, size in sizes.items():
            output_path = os.path.join(output_dir, f"{name}.png")
            
            # Criar ícone
            icon = create_icon(size)
            
            # Salvar como PNG
            icon.save(output_path, "PNG")
            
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
    print("🚀 Gerador de Ícones Simples para Dog Breeds App")
    print("=" * 55)
    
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
    exit(0 if success else 1)
