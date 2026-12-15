"""v22: logo del cerdo (img/v22/logo_cerdo.png) en el juego, el APK y el .exe.

Genera:
  - src/v22/logo22.js: logo del menú principal e ícono de la pestaña (base64) y el código que los pone.
  - .github/workflows/apps.zip: reemplaza los íconos de Android (mipmap-*), la pantalla de carga (splash)
    y el ícono de la versión para PC (pc/icon.png). GitHub Actions compila el APK y el .exe con ese zip.
  - dist/logo22/: copias para mirar.

Uso: python tools/logo22.py
"""
import base64, io, os, zipfile
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(BASE, 'img', 'v22', 'logo_cerdo.png')
ZIP = os.path.join(BASE, '.github', 'workflows', 'apps.zip')
VISTA = os.path.join(BASE, 'dist', 'logo22')
RES = 'android-app/android/app/src/main/res/'


def recorte():
    """El ícono cuadrado con bordes redondeados, sin el fondo negro de alrededor."""
    im = Image.open(SRC).convert('RGB')
    a = np.asarray(im).max(axis=2)
    ys, xs = np.where(a > 28)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    s = max(x1 - x0, y1 - y0)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    return im.crop((int(cx - s / 2), int(cy - s / 2), int(cx + s / 2), int(cy + s / 2)))


def mascara(n, radio=.2, circulo=False):
    m = Image.new('L', (n * 4, n * 4), 0)
    d = ImageDraw.Draw(m)
    if circulo:
        d.ellipse((0, 0, n * 4 - 1, n * 4 - 1), fill=255)
    else:
        d.rounded_rectangle((0, 0, n * 4 - 1, n * 4 - 1), radius=int(n * 4 * radio), fill=255)
    return m.resize((n, n), Image.LANCZOS)


def icono(ic, n, radio=.2):
    o = ic.resize((n, n), Image.LANCZOS).convert('RGBA')
    o.putalpha(mascara(n, radio))
    return o


def redondo(ic, n):
    s = ic.size[0]
    k = int(s * .06)  # sin el borde rojo: el círculo muestra la cara
    o = ic.crop((k, k, s - k, s - k)).resize((n, n), Image.LANCZOS).convert('RGBA')
    o.putalpha(mascara(n, circulo=True))
    return o


def frente(ic, n):
    """Capa de adelante del ícono adaptable (108 dp; se ve el centro de 72 dp)."""
    s = ic.size[0]
    k = int(s * .06)
    c = ic.crop((k, k, s - k, s - k))
    t = int(n * 72 / 108 * 1.02)
    o = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    o.paste(c.resize((t, t), Image.LANCZOS).convert('RGBA'), ((n - t) // 2, (n - t) // 2))
    return o


def splash(ic, w, h):
    o = Image.new('RGB', (w, h), (0, 0, 0))
    m = min(w, h)
    t = int(m * .44)
    halo = Image.new('RGB', (w, h), (0, 0, 0))
    d = ImageDraw.Draw(halo)
    cx, cy = w // 2, int(h * .45)
    d.ellipse((cx - t * .75, cy - t * .75, cx + t * .75, cy + t * .75), fill=(70, 4, 6))
    o = Image.blend(o, halo.filter(ImageFilter.GaussianBlur(m * .08)), 1)
    o.paste(icono(ic, t, .2), (cx - t // 2, cy - t // 2), icono(ic, t, .2))
    try:
        f = ImageFont.truetype('C:/Windows/Fonts/impact.ttf', int(m * .075))
    except OSError:
        f = ImageFont.load_default()
    d = ImageDraw.Draw(o)
    txt = 'EL CARNICERO'
    tw = d.textlength(txt, font=f)
    d.text((cx - tw / 2, cy + t // 2 + m * .035), txt, font=f, fill=(200, 24, 24))
    return o


def png(im):
    b = io.BytesIO()
    im.save(b, 'PNG', optimize=True)
    return b.getvalue()


def main():
    ic = recorte()
    os.makedirs(VISTA, exist_ok=True)
    nuevos = {}
    z = zipfile.ZipFile(ZIP)
    for f in z.namelist():
        if not f.endswith('.png'):
            continue
        im = Image.open(io.BytesIO(z.read(f)))
        w, h = im.size
        nom = f.rsplit('/', 1)[-1]
        if '/mipmap-' in f and nom == 'ic_launcher.png':
            nuevos[f] = png(icono(ic, w))
        elif '/mipmap-' in f and nom == 'ic_launcher_round.png':
            nuevos[f] = png(redondo(ic, w))
        elif '/mipmap-' in f and nom == 'ic_launcher_foreground.png':
            nuevos[f] = png(frente(ic, w))
        elif nom == 'splash.png':
            nuevos[f] = png(splash(ic, w, h))
        elif f == 'pc/icon.png':
            nuevos[f] = png(icono(ic, 512))
    nuevos[RES + 'values/ic_launcher_background.xml'] = (
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        '    <color name="ic_launcher_background">#000000</color>\n</resources>\n').encode()
    tmp = ZIP + '.tmp'
    with zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as o:
        for info in z.infolist():
            o.writestr(info, nuevos.get(info.filename, z.read(info.filename)))
    z.close()
    os.replace(tmp, ZIP)
    for f, b in nuevos.items():
        if f.endswith('.png') and ('xxxhdpi' in f or f.startswith('pc/') or 'land-xhdpi' in f):
            open(os.path.join(VISTA, f.replace('/', '_')[-60:]), 'wb').write(b)
    print('apps.zip:', len(nuevos), 'archivos cambiados')

    # en el juego: logo del menú (JPEG con esquinas por CSS) e ícono de la pestaña (PNG con transparencia)
    b = io.BytesIO()
    ic.resize((240, 240), Image.LANCZOS).save(b, 'JPEG', quality=86, optimize=True)
    logo = 'data:image/jpeg;base64,' + base64.b64encode(b.getvalue()).decode()
    fav = 'data:image/png;base64,' + base64.b64encode(png(icono(ic, 64))).decode()
    js = ('/* ===================== v22: logo del cerdo (generado por tools/logo22.py; no editar a mano) ===================== */\n'
          'const LOGO22=' + repr(logo) + ',FAV22=' + repr(fav) + ';\n'
          "{const l=document.createElement('link');l.rel='icon';l.href=FAV22;document.head.appendChild(l);\n"
          " const st=document.createElement('style');st.textContent='.logo22{display:block;width:clamp(84px,24vh,176px);height:auto;margin:0 auto 8px;border-radius:19%;"
          "box-shadow:0 0 34px rgba(170,10,10,.55),0 0 0 1px rgba(255,60,60,.25);animation:lg22p 3.2s ease-in-out infinite}"
          "@keyframes lg22p{0%,100%{box-shadow:0 0 26px rgba(170,10,10,.45),0 0 0 1px rgba(255,60,60,.2)}50%{box-shadow:0 0 46px rgba(210,20,20,.7),0 0 0 1px rgba(255,80,80,.35)}}"
          # pantallas bajas (celular acostado): el logo va al lado del título para que entren todos los botones
          "@media (max-height:540px){.logo22{display:inline-block;width:auto;height:1.12em;margin:0 .24em 0 0;vertical-align:-.18em;border-radius:18%}}';document.head.appendChild(st)}\n"
          "const _mm22l=mainMenu;mainMenu=function(){_mm22l.apply(this,arguments);try{const ov=$('ov'),h=ov&&ov.querySelector('h1');"
          "if(h&&!ov.querySelector('.logo22')){const im=new Image();im.className='logo22';im.alt='';im.src=LOGO22;h.insertBefore(im,h.firstChild)}}catch(e){console.warn(e)}};\n")
    open(os.path.join(BASE, 'src', 'v22', 'logo22.js'), 'w', encoding='utf-8').write(js)
    print('logo22.js:', len(js) // 1024, 'KB')


if __name__ == '__main__':
    main()
