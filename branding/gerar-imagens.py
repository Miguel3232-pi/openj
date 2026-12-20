#!/usr/bin/env python3
"""Gera as imagens do OpenJ: logo (hexágono roxo), papel de parede,
tela azul provisória e as imagens do instalador.
Uso: python3 branding/gerar-imagens.py   (precisa de: pip install cairosvg)
A tela azul gerada aqui é provisória: troque branding/bluescreen.png pela sua."""
import math, os, shutil
import cairosvg

AQUI = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.dirname(AQUI)
FONTE = "DejaVu Sans, Noto Sans, Arial, sans-serif"

DEFS = """<defs>
<linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#A66BFF"/><stop offset="1" stop-color="#4A1FB0"/></linearGradient>
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1A0B3B"/><stop offset="1" stop-color="#4B1FA8"/></linearGradient>
</defs>"""

LOGO = ('<polygon points="256,28 453.4,142 453.4,370 256,484 58.6,370 58.6,142" fill="url(#g)"/>'
        '<path d="M296 158 V290 Q296 352 246 352 Q206 352 190 316" fill="none" stroke="#fff" '
        'stroke-width="38" stroke-linecap="round" stroke-linejoin="round"/>')

def hexpts(cx, cy, r):
    return " ".join(f"{cx + r*math.cos(math.radians(-90+60*k)):.1f},{cy + r*math.sin(math.radians(-90+60*k)):.1f}" for k in range(6))

def favo(w, h, r, opac):
    out, dx, dy = [], math.sqrt(3) * r, 1.5 * r
    lin = 0
    y = -r
    while y < h + r:
        x = -dx + (dx / 2 if lin % 2 else 0)
        while x < w + dx:
            out.append(f'<polygon points="{hexpts(x, y, r*0.94)}" fill="none" stroke="#fff" stroke-opacity="{opac}" stroke-width="2"/>')
            x += dx
        y += dy
        lin += 1
    return "".join(out)

def png(svg, destino, w, h):
    cairosvg.svg2png(bytestring=svg.encode(), write_to=destino, output_width=w, output_height=h)

# logo
logo_svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">{DEFS}{LOGO}</svg>'
open(os.path.join(AQUI, "openj-logo.svg"), "w").write(logo_svg)
for t in (256, 512):
    png(logo_svg, os.path.join(AQUI, f"openj-logo-{t}.png"), t, t)

# papel de parede 1920x1080
papel = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1920 1080">{DEFS}'
         f'<rect width="1920" height="1080" fill="url(#bg)"/>{favo(1920,1080,90,0.07)}'
         f'<g transform="translate(1180,230) scale(1.25)">{LOGO}</g>'
         f'<text x="120" y="960" font-family="{FONTE}" font-size="110" font-weight="bold" fill="#fff" fill-opacity="0.92">OpenJ</text></svg>')
png(papel, os.path.join(AQUI, "openj-wallpaper.png"), 1920, 1080)

# tela azul provisória
azul = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1920 1080">{DEFS}<rect width="1920" height="1080" fill="#0B57D0"/>'
        f'<text x="200" y="400" font-family="{FONTE}" font-size="260" fill="#fff">:(</text>'
        f'<text x="200" y="560" font-family="{FONTE}" font-size="52" fill="#fff">O OpenJ encontrou um problema e precisa reiniciar.</text>'
        f'<text x="200" y="640" font-family="{FONTE}" font-size="34" fill="#cfe0ff">(imagem provisória: troque branding/bluescreen.png pela sua)</text>'
        f'<g transform="translate(200,760) scale(0.45)">{LOGO}</g></svg>')
png(azul, os.path.join(AQUI, "bluescreen.png"), 1920, 1080)

# imagens do instalador (Calamares)
welcome = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 640">{DEFS}<rect width="1024" height="640" fill="url(#bg)"/>'
           f'{favo(1024,640,70,0.08)}<g transform="translate(362,60) scale(0.6)">{LOGO}</g>'
           f'<text x="512" y="520" text-anchor="middle" font-family="{FONTE}" font-size="72" font-weight="bold" fill="#fff">OpenJ</text></svg>')
dest = os.path.join(KIT, "build", "calamares")
os.makedirs(dest, exist_ok=True)
png(welcome, os.path.join(dest, "welcome.png"), 1024, 640)
shutil.copy(os.path.join(AQUI, "openj-logo-256.png"), os.path.join(dest, "logo.png"))

# dentro do pacote
pk = os.path.join(KIT, "openj-desktop", "usr", "share")
shutil.copy(os.path.join(AQUI, "openj-logo.svg"), os.path.join(pk, "icons", "hicolor", "scalable", "apps", "openj.svg"))
shutil.copy(os.path.join(AQUI, "openj-wallpaper.png"), os.path.join(pk, "openj", "openj-wallpaper.png"))
shutil.copy(os.path.join(AQUI, "bluescreen.png"), os.path.join(pk, "openj", "bluescreen.png"))
print("Imagens geradas.")
