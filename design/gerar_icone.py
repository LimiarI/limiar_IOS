# Gera o ícone do app (claro e escuro). Uso: python3 design/gerar_icone.py
# Fonte do desenho: "A4 refinada" (a onda é a superfície da água que se acalma; o ponto pousa nela).
# Saídas: design/icone.svg, design/icone-escuro.svg e os PNGs 1024 do AppIcon (sem transparência).
import os, subprocess, tempfile
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__))
ICONES = os.path.join(AQUI, '..', 'App', 'Assets.xcassets', 'AppIcon.appiconset')
CLARO = dict(bg='#0E6B62', agua='#1B8374', traco='#FFFFFF', ponto='#F2A516')
ESCURO = dict(bg='#0A1F1C', agua='#16443C', traco='#EAF7F3', ponto='#F2A516')
ONDA = 'C16 22 28 22 33 54S46 82 52 54S59 44 63 54S68 59 74 54'

def svg(p):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="1024" height="1024">'
            f'<rect width="100" height="100" fill="{p["bg"]}"/>'
            f'<path d="M-4 54H12{ONDA}H104V104H-4Z" fill="{p["agua"]}"/>'
            f'<path d="M12 54{ONDA}H90" fill="none" stroke="{p["traco"]}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>'
            f'<circle cx="82" cy="43.5" r="7.5" fill="{p["ponto"]}"/>'
            f'<ellipse cx="82" cy="67" rx="10" ry="3.2" fill="{p["ponto"]}" opacity=".5"/></svg>')

def gerar(p, svg_saida, png_saida):
    open(svg_saida, 'w').write(svg(p))
    tmp = tempfile.mktemp(suffix='.png')
    subprocess.run(['rsvg-convert', '-w', '1024', '-h', '1024', svg_saida, '-o', tmp], check=True)
    Image.open(tmp).convert('RGB').save(png_saida)  # sem canal alfa: a App Store recusa transparência
    os.remove(tmp)

gerar(CLARO, os.path.join(AQUI, 'icone.svg'), os.path.join(ICONES, 'AppIcon.png'))
gerar(ESCURO, os.path.join(AQUI, 'icone-escuro.svg'), os.path.join(ICONES, 'AppIcon-Dark.png'))
print('ok')
