"""v22: carteles de "monas chinas" del rincón secreto (ilustraciones propias, estilo anime, mujeres adultas).

Uso:  python tools/carteles22.py            -> genera src/v22/carteles22.js (imágenes JPEG en base64)
      python tools/carteles22.py --vista    -> además deja PNG para revisar en dist/carteles22/
Dibuja cada cartel como SVG (vectorial) y lo pasa a imagen con Microsoft Edge (Playwright).
Cada cartel tiene una versión normal y una "maldita" (ojos negros que sangran, boca abierta) para el susto.
Además usa los carteles que mandó el usuario (img/v22/cartel_*.jpg): normal y maldita ("ELLA TE VIO, COCHINO"),
recortados a 3:4. Las malditas también son las imágenes del susto final del rincón.
Necesita playwright y pillow.
"""
import base64, io, json, math, os, random, sys

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
W, H = 400, 600

# carteles del usuario: clave, imagen normal, recorte (izq, arriba, der, abajo) a 3:4, imagen maldita (ya es 3:4)
USUARIO = [('roja', 'cartel_roja.jpg', (0, 30, 736, 1011), 'cartel_roja_maldita.jpg'),
           ('rubia', 'cartel_rubia.jpg', (0, 20, 756, 1028), 'cartel_rubia_maldita.jpg'),
           ('verde', 'cartel_verde.jpg', None, 'cartel_verde_maldita.jpg'),     # ya son 3:4
           ('azul', 'cartel_azul.jpg', None, 'cartel_azul_maldita.jpg')]        # 5:6: se aprieta un 10 % para no cortar el texto de la maldita
# carteles horizontales (clave, normal, maldita, proporción ancho/alto): van sobre la rejilla de la pared sur. Las dos imágenes tienen
# proporciones distintas (3:2 y 16:9): las dos se ajustan a la misma, con un estiramiento de ~9 %.
HORIZ = [('casino', 'cartel_casino.jpg', 'cartel_casino_maldita.jpg', 1.64)]
# orden de los 5 lugares del cuarto: pared norte (izq, centro, der), pared oeste, pared este
ORDEN = ['roja', 'verde', 'rubia', 'azul']   # pared norte (izq, centro, der) y pared oeste

# personajes: pelo, ojos, piel, ropa, accesorio, fondo, texto
PERS_VIEJOS = [   # ilustraciones propias anteriores (luna, mika, kuro): ya no se usan en el juego; se dejan por si se quieren recuperar (poner PERS = PERS_VIEJOS)
    dict(k='luna', hair=('#c7d3ff', '#6f7fd6', '#3d4aa0'), eye=('#2a2a6a', '#8a6cff'), skin='#ffe3d6', outfit='conejo',
         acc='orejas_conejo', bg=('#2b1640', '#a0407a'), deco='luna', kana='ムーン', title='MOON BUNNY', sub='Club nocturno · solo esta noche', mouth='sonrisa'),
    dict(k='mika', hair=('#ffd1e6', '#ff7eb6', '#c2407e'), eye=('#5a1838', '#ff5c9a'), skin='#ffe6da', outfit='idol',
         acc='lazo', bg=('#ffb3d1', '#ff6fa8'), deco='corazones', kana='アイドル', title='MIKA ♡ LIVE', sub='Gira "Corazón de caramelo"', mouth='abierta'),
    dict(k='kuro', hair=('#6b5a7a', '#2c2238', '#120c18'), eye=('#5a0a0a', '#e8343c'), skin='#fbe0d6', outfit='neko',
         acc='orejas_gato', bg=('#140f22', '#6a2a7a'), deco='estrellas', kana='ネコ', title='NEKO NIGHT', sub='Edición limitada', mouth='colmillo'),
]
PERS = []   # nada que dibujar a mano: todos los carteles son imágenes del usuario


def esc(s):
    return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')


def estrella(x, y, r, col, op=1.0):
    p = []
    for i in range(8):
        a = i * math.pi / 4
        rr = r if i % 2 == 0 else r * .28
        p.append(f'{x + math.sin(a) * rr:.1f},{y - math.cos(a) * rr:.1f}')
    return f'<polygon points="{" ".join(p)}" fill="{col}" opacity="{op}"/>'


def corazon(x, y, s, col, op=1.0, rot=0):
    return (f'<path transform="translate({x},{y}) rotate({rot}) scale({s})" d="M0,6 C-12,-4 -8,-14 0,-8 C8,-14 12,-4 0,6 Z" '
            f'fill="{col}" opacity="{op}"/>')


def fondo(p, rnd, malo):
    a, b = p['bg']
    if malo:
        a, b = '#0a0000', '#4a0404'
    s = [f'<defs><linearGradient id="bg" x1="0" y1="0" x2=".3" y2="1"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'
         f'<radialGradient id="halo" cx=".5" cy=".42" r=".55"><stop offset="0" stop-color="#fff" stop-opacity="{.05 if malo else .35}"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'
         f'<pattern id="dots" width="14" height="14" patternUnits="userSpaceOnUse"><circle cx="7" cy="7" r="2.2" fill="#fff" opacity=".10"/></pattern></defs>',
         f'<rect width="{W}" height="{H}" fill="url(#bg)"/><rect width="{W}" height="{H}" fill="url(#dots)"/><rect width="{W}" height="{H}" fill="url(#halo)"/>']
    # rayos de fondo
    for i in range(14):
        an = i * math.pi / 7 + .2
        s.append(f'<path d="M200,260 L{200 + math.cos(an) * 700:.0f},{260 + math.sin(an) * 700:.0f} L{200 + math.cos(an + .1) * 700:.0f},{260 + math.sin(an + .1) * 700:.0f} Z" fill="#fff" opacity="{.015 if malo else .06}"/>')
    d = p['deco']
    for i in range(16):
        x, y = rnd.uniform(15, W - 15), rnd.uniform(15, H - 170)
        if malo:
            s.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rnd.uniform(1, 3):.1f}" fill="#7a0000" opacity=".6"/>')
        elif d == 'corazones':
            s.append(corazon(x, y, rnd.uniform(.8, 1.8), '#fff', .55, rnd.uniform(-25, 25)))
        elif d == 'fuegos':
            r = rnd.uniform(14, 34); c = rnd.choice(['#ffd36a', '#ff7a8a', '#8ad8ff', '#c79bff'])
            for k in range(12):
                an = k * math.pi / 6
                s.append(f'<line x1="{x + math.cos(an) * r * .3:.0f}" y1="{y + math.sin(an) * r * .3:.0f}" x2="{x + math.cos(an) * r:.0f}" y2="{y + math.sin(an) * r:.0f}" stroke="{c}" stroke-width="2" stroke-linecap="round" opacity=".7"/>')
        else:
            s.append(estrella(x, y, rnd.uniform(4, 10), '#fff', .7))
    if d == 'luna' and not malo:
        s.append('<circle cx="320" cy="90" r="52" fill="#fff6c8" opacity=".9"/><circle cx="342" cy="78" r="48" fill="' + a + '"/>')
    # texto vertical en japonés
    kana = p['kana']
    for i, ch in enumerate(kana):
        s.append(f'<text x="{W - 30}" y="{150 + i * 40}" font-size="34" font-weight="900" text-anchor="middle" fill="{"#300" if malo else "#fff"}" opacity=".8" '
                 f'font-family="Yu Gothic, Meiryo, MS Gothic, sans-serif" stroke="{"#000" if malo else p["bg"][0]}" stroke-width="1.5">{ch}</text>')
    return ''.join(s)


def personaje(p, malo):
    h1, h2, h3 = p['hair']
    ed, el = p['eye']
    sk = '#c9b8b0' if malo else p['skin']
    skd = '#9c8a84' if malo else '#f3bfae'
    s = [f'<defs><linearGradient id="hg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{h1}"/><stop offset=".45" stop-color="{h2}"/><stop offset="1" stop-color="{h3}"/></linearGradient>'
         f'<linearGradient id="ig" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{ed}"/><stop offset=".55" stop-color="{el}"/><stop offset="1" stop-color="#fff"/></linearGradient>'
         f'<linearGradient id="sg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{sk}"/><stop offset="1" stop-color="{skd}"/></linearGradient></defs>']
    # pelo de atrás
    s.append(f'<path d="M118,250 C96,170 140,108 200,104 C262,104 306,168 284,250 C300,330 318,420 300,500 L250,470 L246,400 L154,400 L150,470 L100,500 C84,420 102,330 118,250 Z" fill="url(#hg)"/>')
    # cuello y hombros
    s.append(f'<path d="M180,318 L180,360 C150,372 96,380 70,420 L52,600 L348,600 L330,420 C304,380 250,372 220,360 L220,318 Z" fill="url(#sg)"/>')
    s.append(f'<path d="M180,340 C192,352 208,352 220,340 L220,330 C208,342 192,342 180,330 Z" fill="{skd}" opacity=".7"/>')
    # clavículas
    s.append(f'<path d="M150,392 C170,398 186,396 196,388 M250,392 C230,398 214,396 204,388" stroke="{skd}" stroke-width="2.5" fill="none" opacity=".8"/>')
    s.append(ropa(p, malo))
    # cara
    s.append(f'<path d="M141,236 C140,292 162,324 200,342 C238,324 260,292 259,236 C259,180 236,158 200,158 C164,158 141,180 141,236 Z" fill="url(#sg)"/>')
    s.append(f'<path d="M146,262 C150,296 170,318 200,334 C176,312 160,290 150,250 Z" fill="{skd}" opacity=".35"/>')
    # orejas
    for sx in (-1, 1):
        x = 200 + sx * 60
        s.append(f'<path d="M{x},248 C{x + sx * 12},238 {x + sx * 16},262 {x + sx * 4},276 Z" fill="{sk}" stroke="{skd}" stroke-width="1.5"/>')
        s.append(f'<circle cx="{x + sx * 5}" cy="284" r="4" fill="#ffd24a" stroke="#a87a10" stroke-width="1"/>')  # aro
    s.append(ojos(p, malo))
    # cejas
    for sx in (-1, 1):
        x = 200 + sx * 34
        s.append(f'<path d="M{x - 18},{232 if not malo else 238} Q{x},{224 if not malo else 236} {x + 18},{232 if not malo else 230}" stroke="{h3}" stroke-width="3" fill="none" stroke-linecap="round" '
                 f'transform="scale({1 if sx < 0 else -1},1) translate({0 if sx < 0 else -400},0)" />' if False else
                 f'<path d="M{x - sx * 18},{231} Q{x},{223 if not malo else 236} {x + sx * 18},{230 if not malo else 222}" stroke="{h3}" stroke-width="3" fill="none" stroke-linecap="round"/>')
    # nariz, boca, rubor
    s.append(f'<path d="M199,293 L202,298" stroke="{skd}" stroke-width="2" stroke-linecap="round"/>')
    s.append(boca(p, malo))
    if not malo:
        for sx in (-1, 1):
            x = 200 + sx * 40
            s.append(f'<ellipse cx="{x}" cy="300" rx="16" ry="7" fill="#ff6f8f" opacity=".35"/>')
            for k in range(3):
                s.append(f'<line x1="{x - 9 + k * 7}" y1="303" x2="{x - 5 + k * 7}" y2="296" stroke="#ff4f7f" stroke-width="1.4" opacity=".6"/>')
    s.append(f'<path d="M144,236 C150,206 176,196 200,196 C226,196 250,206 256,236 C240,222 220,218 200,218 C180,218 160,222 144,236 Z" fill="{h3}" opacity=".22"/>')
    # pelo de adelante (flequillo con puntas)
    s.append(f'<path d="M134,240 C128,170 160,126 202,124 C246,126 274,170 266,242 L256,226 L250,250 L238,214 L226,244 L214,206 L204,240 L192,204 L180,244 L170,212 L160,246 L150,222 L146,256 Z" fill="url(#hg)"/>')
    # mechones a los lados de la cara
    s.append(f'<path d="M140,214 C124,270 128,330 122,392 C138,350 150,300 156,240 Z" fill="url(#hg)"/><path d="M260,214 C276,270 272,330 278,392 C262,350 250,300 244,240 Z" fill="url(#hg)"/>')
    for k in range(7):
        x0 = 150 + k * 16
        s.append(f'<path d="M{x0},{150 + abs(k - 3) * 6} C{x0 + 2},{180} {x0 - 4},{205} {x0 + 1},{232}" stroke="{h3}" stroke-width="1.3" fill="none" opacity=".35"/>')
    # brillo del pelo
    s.append(f'<path d="M160,158 C180,146 222,146 242,160 C222,154 180,154 160,166 Z" fill="#fff" opacity=".45"/>')
    s.append(f'<path d="M198,124 C206,98 226,88 236,96 C222,98 210,108 204,126 Z" fill="url(#hg)"/>')  # antena
    s.append(accesorio(p, malo))
    return ''.join(s)


def ojos(p, malo):
    ed, el = p['eye']
    s = []
    for sx in (-1, 1):
        x, y = 200 + sx * 33, 266
        if malo:
            s.append(f'<ellipse cx="{x}" cy="{y}" rx="19" ry="21" fill="#000"/>')
            s.append(f'<circle cx="{x + sx * 2}" cy="{y + 2}" r="4.5" fill="#ff1a1a"/><circle cx="{x + sx * 2}" cy="{y + 2}" r="9" fill="#ff1a1a" opacity=".25"/>')
            s.append(f'<path d="M{x - 4},{y + 18} C{x - 6},{y + 50} {x + 2},{y + 70} {x - 2},{y + 110} C{x + 6},{y + 80} {x + 4},{y + 50} {x + 3},{y + 18} Z" fill="#7a0000"/>')
            s.append(f'<path d="M{x - 22},{y - 16} Q{x},{y - 30} {x + 22},{y - 14}" stroke="#000" stroke-width="6" fill="none"/>')
            continue
        # blanco del ojo
        s.append(f'<path d="M{x - 21},{y - 6} C{x - 18},{y - 22} {x + 18},{y - 24} {x + 22},{y - 8} C{x + 20},{y + 16} {x - 18},{y + 18} {x - 21},{y - 6} Z" fill="#fff"/>')
        # iris y pupila
        s.append(f'<ellipse cx="{x}" cy="{y + 1}" rx="14" ry="17" fill="url(#ig)"/><ellipse cx="{x}" cy="{y + 1}" rx="14" ry="17" fill="none" stroke="{ed}" stroke-width="1.5"/>')
        s.append(f'<ellipse cx="{x}" cy="{y + 3}" rx="7" ry="10" fill="{ed}"/>')
        s.append(f'<ellipse cx="{x}" cy="{y + 9}" rx="9" ry="6" fill="{el}" opacity=".5"/>')
        # brillos
        s.append(f'<ellipse cx="{x - sx * 5 - 1}" cy="{y - 7}" rx="5" ry="6" fill="#fff"/><circle cx="{x + sx * 6}" cy="{y + 9}" r="2.6" fill="#fff"/>')
        # párpado superior grueso con pestañas
        s.append(f'<path d="M{x - 24},{y - 4} C{x - 20},{y - 24} {x + 20},{y - 27} {x + 25},{y - 9} L{x + 30},{y - 13} L{x + 26},{y - 4} C{x + 18},{y - 20} {x - 18},{y - 19} {x - 22},{y} Z" fill="#1a0e14"/>')
        s.append(f'<path d="M{x + sx * 24},{y - 8} L{x + sx * 31},{y - 14}" stroke="#1a0e14" stroke-width="2.5" stroke-linecap="round"/>')
        # párpado inferior y pliegue
        s.append(f'<path d="M{x - 15},{y + 16} Q{x},{y + 20} {x + 15},{y + 15}" stroke="#7a4a4a" stroke-width="1.6" fill="none"/>')
        s.append(f'<path d="M{x - 18},{y - 25} Q{x},{y - 33} {x + 19},{y - 25}" stroke="#c98a80" stroke-width="1.5" fill="none" opacity=".8"/>')
        # sombra de ojos
        s.append(f'<path d="M{x - 22},{y - 10} C{x - 16},{y - 30} {x + 18},{y - 32} {x + 24},{y - 12} C{x + 14},{y - 24} {x - 14},{y - 24} {x - 22},{y - 10} Z" fill="{el}" opacity=".25"/>')
    return ''.join(s)


def boca(p, malo):
    m = p['mouth']
    if malo:
        t = ''.join(f'<path d="M{168 + i * 8},{308 + (2 if i % 2 else 0)} L{172 + i * 8},{322} L{176 + i * 8},{308}" fill="#e8e0c8"/>' for i in range(8))
        b = ''.join(f'<path d="M{168 + i * 8},{356} L{172 + i * 8},{342} L{176 + i * 8},{356}" fill="#e8e0c8"/>' for i in range(8))
        return (f'<path d="M160,306 C176,300 224,300 240,306 C246,340 226,372 200,374 C174,372 154,340 160,306 Z" fill="#120000"/>' + t + b +
                f'<path d="M196,372 C194,392 200,410 196,430" stroke="#7a0000" stroke-width="5" fill="none"/>')
    lip = '#c8364e'
    if m == 'abierta':
        return (f'<path d="M188,310 C192,306 208,306 212,310 C212,322 206,328 200,328 C194,328 188,322 188,310 Z" fill="#8a2a3a"/>'
                f'<path d="M192,322 C196,318 204,318 208,322 C206,326 194,326 192,322 Z" fill="#ff8a9a"/>')
    if m == 'gato':
        return f'<path d="M188,310 Q194,318 200,310 Q206,318 212,310" stroke="{lip}" stroke-width="2.5" fill="none" stroke-linecap="round"/>'
    if m == 'colmillo':
        return (f'<path d="M188,312 Q200,322 212,310" stroke="{lip}" stroke-width="2.5" fill="none" stroke-linecap="round"/>'
                f'<path d="M204,314 L207,322 L209,313 Z" fill="#fff"/>')
    return (f'<path d="M186,311 C192,307 197,309 200,310 C203,309 208,307 214,311 C208,316 192,316 186,311 Z" fill="{lip}"/>'
            f'<path d="M188,312 C194,322 206,322 212,312 C206,316 194,316 188,312 Z" fill="#e05470"/><path d="M195,317 Q200,319 205,317" stroke="#fff" stroke-width="1.2" opacity=".6" fill="none"/>')


def ropa(p, malo):
    o = p['outfit']
    if o == 'conejo':
        return ('<path d="M64,430 C90,408 140,404 160,410 L200,428 L240,410 C260,404 310,408 336,430 L352,600 L48,600 Z" fill="#111"/>'
                '<path d="M150,410 C170,440 186,452 200,454 C214,452 230,440 250,410" fill="none" stroke="#2a2a2a" stroke-width="3"/>'
                '<rect x="168" y="350" width="64" height="16" rx="5" fill="#fff"/>'
                '<path d="M200,358 L176,346 L176,372 Z M200,358 L224,346 L224,372 Z" fill="#d0203a"/><circle cx="200" cy="358" r="6" fill="#a0102a"/>')
    if o == 'idol':
        return ('<path d="M70,420 C100,396 150,392 200,396 C250,392 300,396 330,420 L352,600 L48,600 Z" fill="#fff4fa"/>'
                '<path d="M62,436 C70,404 110,390 140,394 C130,420 118,440 100,456 Z M338,436 C330,404 290,390 260,394 C270,420 282,440 300,456 Z" fill="#ffc2dc"/>'
                + ''.join(f'<circle cx="{80 + i * 30}" cy="{452 + (i % 2) * 6}" r="11" fill="#ffd6e8"/>' for i in range(9)) +
                '<path d="M200,420 L164,398 L166,446 Z M200,420 L236,398 L234,446 Z" fill="#ff4f97"/><circle cx="200" cy="420" r="10" fill="#e0206f"/>'
                '<path d="M200,428 L190,470 M200,428 L210,470" stroke="#ff4f97" stroke-width="6"/>')
    if o == 'yukata':
        return ('<path d="M60,600 L74,430 C100,396 150,388 176,392 L200,470 L224,392 C250,388 300,396 326,430 L340,600 Z" fill="#1e2f6a"/>'
                '<path d="M176,392 L200,470 L224,392 L214,392 L200,446 L186,392 Z" fill="#fbe8d8"/>'
                + ''.join(f'<circle cx="{100 + (i * 53) % 220}" cy="{450 + (i * 37) % 130}" r="9" fill="#ff8aa8" opacity=".85"/><circle cx="{100 + (i * 53) % 220}" cy="{450 + (i * 37) % 130}" r="3" fill="#ffe36a"/>' for i in range(9)) +
                '<rect x="60" y="540" width="280" height="40" fill="#e8b04a"/><path d="M190,540 L210,540 L222,580 L178,580 Z" fill="#c8402a"/>')
    if o == 'maid':
        return ('<path d="M64,430 C92,404 140,396 200,398 C260,396 308,404 336,430 L352,600 L48,600 Z" fill="#1a1420"/>'
                '<path d="M150,404 C160,440 170,470 176,600 L224,600 C230,470 240,440 250,404 C230,420 170,420 150,404 Z" fill="#fff"/>'
                '<path d="M160,380 C180,396 220,396 240,380 L246,396 C224,414 176,414 154,396 Z" fill="#fff"/>'
                '<path d="M200,404 L186,394 L186,414 Z M200,404 L214,394 L214,414 Z" fill="#3a5ad0"/>'
                + ''.join(f'<path d="M{150 + i * 12},{404 + (i % 2) * 2} q6,-10 12,0" fill="#fff" stroke="#ddd"/>' for i in range(9)))
    # neko: suéter grande que cae de un hombro, collar con cascabel
    return ('<path d="M58,600 L66,450 C78,420 110,410 140,412 C160,430 240,430 280,400 C310,404 330,420 340,450 L346,600 Z" fill="#7a5aa8"/>'
            '<path d="M130,414 C150,432 250,430 282,400" stroke="#5a3a88" stroke-width="10" fill="none"/>'
            + ''.join(f'<line x1="{90 + i * 22}" y1="470" x2="{86 + i * 22}" y2="600" stroke="#6a4a98" stroke-width="3"/>' for i in range(12)) +
            '<rect x="172" y="350" width="56" height="10" rx="4" fill="#111"/><circle cx="200" cy="366" r="9" fill="#f2c84b" stroke="#a07a10" stroke-width="2"/>'
            '<line x1="192" y1="368" x2="208" y2="368" stroke="#7a5a10" stroke-width="2"/>')


def accesorio(p, malo):
    a = p['acc']
    if a == 'orejas_conejo':
        return ('<path d="M168,140 C140,60 150,8 166,6 C184,8 190,70 186,138 Z" fill="#111"/><path d="M170,128 C156,70 160,30 166,26 C174,30 178,80 178,128 Z" fill="#ff9ac0"/>'
                '<path d="M232,138 C232,66 246,10 262,14 C280,20 268,80 240,142 Z" fill="#111"/><path d="M236,126 C240,76 250,38 258,36 C264,42 256,86 244,128 Z" fill="#ff9ac0"/>'
                '<path d="M150,150 C180,128 220,128 252,150" stroke="#111" stroke-width="8" fill="none"/>')
    if a == 'orejas_gato':
        return ('<path d="M142,168 L150,96 L196,136 Z" fill="#2c2238"/><path d="M152,156 L156,112 L184,138 Z" fill="#ff9ac0"/>'
                '<path d="M258,168 L250,96 L204,136 Z" fill="#2c2238"/><path d="M248,156 L244,112 L216,138 Z" fill="#ff9ac0"/>')
    if a == 'lazo':
        return ('<path d="M246,150 L292,124 L290,182 Z M246,150 L230,104 L274,112 Z" fill="#ff4f97"/><circle cx="248" cy="150" r="10" fill="#e0206f"/>'
                + estrella(162, 150, 14, '#ffe66a'))
    if a == 'flor':
        return ''.join(f'<circle cx="{252 + math.cos(i * 1.2566) * 12:.1f}" cy="{150 + math.sin(i * 1.2566) * 12:.1f}" r="10" fill="#ff7a9a"/>' for i in range(5)) + '<circle cx="252" cy="150" r="7" fill="#ffe36a"/>'
    if a == 'cofia':
        return ('<path d="M150,150 C176,124 226,124 252,150 L246,160 C224,140 178,140 156,160 Z" fill="#fff"/>'
                + ''.join(f'<circle cx="{156 + i * 12}" cy="{146 - math.sin(i / 8 * math.pi) * 16:.1f}" r="7" fill="#fff" stroke="#ddd"/>' for i in range(9)))
    return ''


def texto(p, malo):
    t, sub = p['title'], p['sub']
    if malo:
        t, sub = 'NO MIRES', 'ella ya te vio'
    c1 = '#2a0000' if malo else '#ffffff'
    c2 = '#ff2020' if malo else p['bg'][0]
    return (f'<rect x="0" y="508" width="{W}" height="92" fill="#000" opacity=".45"/>'
            f'<text x="200" y="556" text-anchor="middle" font-family="Arial Black, Impact, sans-serif" font-size="38" font-weight="900" fill="{c2}" stroke="{c1}" stroke-width="2.5" paint-order="stroke">{esc(t)}</text>'
            f'<text x="200" y="584" text-anchor="middle" font-family="Georgia, serif" font-size="17" fill="{"#ff5050" if malo else "#fff"}" font-style="italic">{esc(sub)}</text>')


def grietas(rnd):
    s = []
    for _ in range(7):
        x, y = rnd.uniform(0, W), rnd.uniform(0, H)
        pts = [f'{x:.0f},{y:.0f}']
        for _ in range(6):
            x += rnd.uniform(-40, 40); y += rnd.uniform(-10, 50); pts.append(f'{x:.0f},{y:.0f}')
        s.append(f'<polyline points="{" ".join(pts)}" stroke="#000" stroke-width="{rnd.uniform(1, 3):.1f}" fill="none" opacity=".8"/>')
    for _ in range(5):
        x = rnd.uniform(40, W - 40)
        s.append(f'<path d="M{x:.0f},0 C{x + 6:.0f},{rnd.uniform(60, 160):.0f} {x - 4:.0f},{rnd.uniform(160, 260):.0f} {x + 2:.0f},{rnd.uniform(220, 420):.0f}" stroke="#6a0000" stroke-width="{rnd.uniform(3, 7):.1f}" fill="none" opacity=".85"/>')
    return ''.join(s)


def svg(p, malo=False):
    rnd = random.Random(p['k'] + ('m' if malo else ''))
    body = fondo(p, rnd, malo) + personaje(p, malo) + texto(p, malo)
    if malo:
        body += grietas(rnd)
    # marco de cartel: esquinas dobladas y cinta adhesiva
    body += ('<rect x="3" y="3" width="394" height="594" fill="none" stroke="#000" stroke-opacity=".35" stroke-width="6"/>'
             '<rect x="160" y="-6" width="80" height="22" fill="#f4eed0" opacity=".75" transform="rotate(-3 200 5)"/>')
    filt = ('<filter id="vie"><feColorMatrix type="matrix" values=".9 .1 0 0 0  .1 .8 .1 0 0  0 .1 .8 0 0  0 0 0 1 0"/></filter>' if not malo else
            '<filter id="vie"><feColorMatrix type="matrix" values="1.2 0 0 0 -.05  .2 .6 0 0 -.05  .2 0 .6 0 -.05  0 0 0 1 0"/></filter>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs>{filt}</defs><g filter="url(#vie)">{body}</g></svg>'


def main():
    vista = '--vista' in sys.argv
    from playwright.sync_api import sync_playwright
    from PIL import Image
    out = {}
    vdir = os.path.join(BASE, 'dist', 'carteles22')
    if vista: os.makedirs(vdir, exist_ok=True)
    with sync_playwright() as pw:
        b = pw.chromium.launch(channel='msedge', headless=True)
        pg = b.new_page(viewport={'width': W, 'height': H})
        for p in PERS:
            for malo in (False, True):
                pg.set_content(f'<html><body style="margin:0;background:#000">{svg(p, malo)}</body></html>')
                png = pg.screenshot(clip={'x': 0, 'y': 0, 'width': W, 'height': H})
                im = Image.open(io.BytesIO(png)).convert('RGB').resize((320, 480), Image.LANCZOS)
                buf = io.BytesIO(); im.save(buf, 'JPEG', quality=80, optimize=True, progressive=True)
                key = p['k'] + ('_m' if malo else '')
                out[key] = 'data:image/jpeg;base64,' + base64.b64encode(buf.getvalue()).decode()
                if vista: im.save(os.path.join(vdir, key + '.png'))
                print(key, len(buf.getvalue()) // 1024, 'KB')
        b.close()
    for k, fn, box, fm in USUARIO:
        for key, f, crop, size, q in ((k, fn, box, (480, 640), 78), (k + '_m', fm, None, (600, 800), 80)):
            im = Image.open(os.path.join(BASE, 'img', 'v22', f)).convert('RGB')
            if crop: im = im.crop(crop)
            im = im.resize(size, Image.LANCZOS)
            buf = io.BytesIO(); im.save(buf, 'JPEG', quality=q, optimize=True, progressive=True)
            out[key] = 'data:image/jpeg;base64,' + base64.b64encode(buf.getvalue()).decode()
            if vista: im.save(os.path.join(vdir, key + '.png'))
            print(key, len(buf.getvalue()) // 1024, 'KB')
    for k, fn, fm, asp in HORIZ:
        for key, f in ((k, fn), (k + '_m', fm)):
            im = Image.open(os.path.join(BASE, 'img', 'v22', f)).convert('RGB').resize((820, 500), Image.LANCZOS)
            buf = io.BytesIO(); im.save(buf, 'JPEG', quality=80, optimize=True, progressive=True)
            out[key] = 'data:image/jpeg;base64,' + base64.b64encode(buf.getvalue()).decode()
            if vista: im.save(os.path.join(vdir, key + '.png'))
            print(key, len(buf.getvalue()) // 1024, 'KB')
    js = ('/* ===== v22: carteles del rincón secreto (generado por tools/carteles22.py; no editar a mano) ===== */\n'
          'const CART22=' + json.dumps(out) + ';\n'
          'const CART22K=' + json.dumps(ORDEN) + ';\n'
          '/* proporción ancho/alto de los carteles que no son 2:3 */\n'
          'const CART22A=' + json.dumps({k[0]: .75 for k in USUARIO}) + ';\n'
          '/* carteles horizontales: clave -> proporción ancho/alto */\n'
          'const CART22H=' + json.dumps({k[0]: k[3] for k in HORIZ}) + ';\n')
    open(os.path.join(BASE, 'src', 'v22', 'carteles22.js'), 'w', encoding='utf-8').write(js)
    print('carteles22.js:', len(js) // 1024, 'KB')


if __name__ == '__main__':
    main()
