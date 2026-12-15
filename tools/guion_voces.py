# -*- coding: utf-8 -*-
"""Genera docs/GUION_VOCES.pdf: el guion para quienes graban las voces del juego.

Los textos se sacan del juego compilado (dist/game_standalone.html), así que siempre coinciden con él.
Correr después de build.py:   python tools/guion_voces.py
Requiere Playwright para Python (pip install playwright) y Microsoft Edge.

- Cada nota lleva el número que muestra el juego ("Nota 9 de 39"), o sea el índice interno + 1.
- Qué ya está grabado sale de VOICE_SRC (notas) y de audio/v19/voces19.json (frases del jefe).
- Si el juego tiene notas o frases que no están asignadas abajo, el script avisa y las pone en "Sin asignar".
"""
import html, json, os, re, sys
from datetime import date
from playwright.sync_api import sync_playwright

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JUEGO = os.path.join(RAIZ, 'dist', 'game_standalone.html')
SALIDA = os.path.join(RAIZ, 'docs', 'GUION_VOCES.pdf')
VOCES = os.path.join(RAIZ, 'audio', 'v19', 'voces19.json')

# Quién lee cada nota (índices internos) y una guía corta del personaje para quien graba (no se lee en voz alta).
PERSONAJES = [
    ('Benjamín Pérez', 'Jefe de seguridad de la fábrica (un cerdo). Vigila las cámaras, le tiene miedo al capataz y quiere irse.', [8, 17, 18, 29, 36, 38]),
    ('Alonso Pezuña', 'Contador de la fábrica (un cerdo). Cuenta a los humanos como mercadería; la culpa no lo deja dormir.', [5, 15, 16, 33]),
    ('Alonso Menz', 'Gerente general (un cerdo). Frío, de oficina: habla de los humanos como números.', [1, 13, 14, 24, 28, 30, 31, 35]),
    ('Valentino Torres', 'Jefe de mantenimiento (un cerdo). Técnico y cansado: da avisos prácticos.', [3, 19, 20, 26, 27, 34]),
    ('Kimey Pinto', 'Prisionero humano y escritor. Se repite su nombre para no olvidarlo.', [2, 4, 23, 32]),
    ('Zahir Robinson', 'El capataz (un cerdo). Manda en la fábrica con mano dura.', [0, 6, 9]),
    ('Gaspar Kerrol', 'Líder de los rebeldes humanos.', [7, 21, 22]),
    ('Javier Simpape', 'El protagonista: el operario 47, un cerdo que les da comida a los prisioneros.', [10, 11, 12]),
    ('Damián Quiroz', 'Secretario del gerente (un cerdo). Nervioso y chismoso: anota todo y deja post-its.', [25, 37]),
]
# Notas firmadas por un área y no por una persona: el equipo decide quién las graba (esto es solo una sugerencia).
SIN_ASIGNAR = {}
# Notas grabadas que hay que repetir.
REGRABAR = {10: 'La grabación que hay empieza en la segunda frase (falta «Otra vez el turno de noche»). Graba la nota completa de nuevo.'}
# Frases habladas fuera de las notas. El texto se saca del juego; aquí va cómo empieza, quién la dice, cuándo suena
# y su nombre en voces19.json si ya está grabada.
FRASES = [
    ('¿Creíste que te ibas', 'Zahir Robinson', 'Cuando aparece en el patio, justo antes de la pelea.', 'jefe_intro'),
    ('La fábrica... nunca', 'Zahir Robinson', 'Al morir.', 'jefe_muere'),
    ('Nadie sale de aquí', 'Zahir Robinson', 'Escena de su llegada: baja de la camioneta y el portón se cierra de golpe.', None),
    ('¡Muchachos!', 'Zahir Robinson', 'En la pelea, gritando, cuando llama a sus guardias.', None),
    ('Llegaste, cerdo', 'Gaspar Kerrol', 'Pelea en el ático, cuando te ve. Solo pasa si el jugador mató a todos los humanos sin liberar a ninguno.', None),
    ('Te abrimos la puerta', 'Gaspar Kerrol', 'Misma pelea, cuando le queda la mitad de la vida.', None),
    ('¡Kimey Pinto! No', 'Gaspar Kerrol', 'Misma pelea, cuando muere Kimey Pinto (el escritor).', None),
    ('Al menos... nosotros', 'Gaspar Kerrol', 'Al morir.', None),
]
HOJA = ('Gaspar Kerrol', 'Aparece en pantalla justo antes de la pelea del ático. Hoy el juego la muestra sin voz: grabarla es opcional.')
# Cómo se leen algunas cosas (la pista se agrega a cada nota que las tenga).
PISTAS = [(r'F-7', '«F-7» se dice «efe siete».'),
          (r'\b00:\d\d', 'Las horas se dicen así: «00:12» = «cero cero doce».'),
          (r'\bSr\.', '«Sr.» se dice «señor».')]
MESES = 'enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre'.split()

# Lee del juego: notas (título, texto, si tiene voz), frases del capataz y de Gaspar, y la hoja del ático.
JS = r"""(()=>{
 const src=[...document.scripts].map(s=>s.text).join('\n');
 const notas=NOTES.map((x,i)=>({i,t:x[2],txt:x[3],voz:!!(typeof VOICE_SRC!='undefined'&&VOICE_SRC[i])}));
 const fr=[];
 for(const m of src.matchAll(/\{C\?El\|La\} capataz \{C\}: "([^"]+)"/g))fr.push(castTxt(m[1]));
 for(const m of src.matchAll(/b2Say\('\{L\}: "([^"]+)"'\)/g))fr.push(castTxt(m[1]));
 const h=src.match(/function b2Note\(\)\{[^]*?<h3>([^<]+)<\/h3><p>'\+castTxt\('"([^']+)"'\)/);
 return {notas,frases:[...new Set(fr)],hoja:h?{t:h[1],txt:castTxt(h[2])}:null};
})()"""

CSS = """
@page{size:A4}
body{font:10.5pt/1.45 "Segoe UI",Arial,sans-serif;color:#1f1b1a;margin:0}
h1{font:700 30pt/1 Georgia,serif;letter-spacing:.14em;color:#9e1b14;margin:0}
.sub{font:italic 15pt Georgia,serif;margin:4px 0 0}
.fecha{color:#777;font-size:9.5pt;margin:4px 0 12px}
.caja{border:1px solid #e3d3cd;background:#fbf6f4;border-radius:8px;padding:8px 14px;margin:10px 0}
.caja h3{margin:4px 0 6px}
ol{margin:0;padding-left:20px}li{margin:3px 0}
table{border-collapse:collapse;width:100%;font-size:10pt;margin-top:4px}
th,td{border-bottom:1px solid #e6dcd8;padding:5px 6px;text-align:left;vertical-align:top}
th{font-size:8.5pt;letter-spacing:.08em;text-transform:uppercase;color:#666}
td.n{font-weight:600;white-space:nowrap}
.total{margin:8px 0 0;font-weight:600}
section{break-before:page}
h2{font:700 19pt Georgia,serif;color:#9e1b14;margin:0;padding-bottom:4px;border-bottom:2px solid #9e1b14}
.rol{color:#6f6764;font-style:italic;margin:6px 0 2px}
.cuenta{margin:2px 0 6px;font-weight:600}
h3{font:700 9pt "Segoe UI",Arial,sans-serif;letter-spacing:.12em;text-transform:uppercase;color:#5a5250;margin:14px 0 6px}
.nota{border:1px solid #d9c9c3;border-radius:8px;margin:0 0 9px;break-inside:avoid;overflow:hidden}
.keep{break-inside:avoid}
.cab{display:flex;align-items:baseline;gap:8px;background:#f4ece9;padding:5px 10px;border-bottom:1px solid #e6d9d4}
.num{font-weight:700;color:#9e1b14;white-space:nowrap}
.tit{font-weight:600;flex:1}
.est{font-size:7pt;font-weight:700;letter-spacing:.1em;padding:2px 8px;border-radius:99px;white-space:nowrap}
.grabar .est{background:#9e1b14;color:#fff}
.regrabar .est{background:#c2621b;color:#fff}
.hecha .est{background:#dde8da;color:#356a2e}
.opcional .est{background:#e8e2df;color:#5a5250}
.txt{padding:8px 12px 6px;font:11.5pt/1.55 Georgia,serif}
.txt p{margin:0 0 3px}
.firma{text-align:right}
.pista{padding:0 12px 7px;color:#7a716e;font-style:italic;font-size:9.5pt}
.hecha .txt{color:#5f5755;font-size:10.5pt}
"""

ESTADOS = {'grabar': 'PARA GRABAR', 'regrabar': 'GRABAR DE NUEVO', 'hecha': 'YA GRABADA', 'opcional': 'OPCIONAL'}


def esc(s):
    return html.escape(s, quote=False)


def texto(t):
    # la firma del final ("— Nombre") va en su propia línea, a la derecha
    if ' — ' in t:
        cuerpo, firma = t.rsplit(' — ', 1)
        if len(firma) <= 70:
            return '<p>%s</p><p class="firma">— %s</p>' % (esc(cuerpo), esc(firma))
    return '<p>%s</p>' % esc(t)


def tarjeta(etiqueta, titulo, txt, estado, pistas=()):
    h = ('<div class="nota %s"><div class="cab"><span class="num">%s</span><span class="tit">%s</span>'
         '<span class="est">%s</span></div><div class="txt">%s</div>') % (estado, esc(etiqueta), esc(titulo), ESTADOS[estado], texto(txt))
    for p in pistas:
        h += '<div class="pista">%s</div>' % esc(p)
    return h + '</div>'


def grupo(titulo, cards):
    # el título va pegado a la primera tarjeta, para que no quede solo al pie de una página
    if not cards:
        return ''
    return '<div class="keep"><h3>%s</h3>%s</div>%s' % (esc(titulo), cards[0], ''.join(cards[1:]))


def lista(nums):
    s = [str(n) for n in nums]
    return s[0] if len(s) == 1 else ', '.join(s[:-1]) + ' y ' + s[-1]


def cuenta(n, uno, varios):
    return '%d %s' % (n, uno if n == 1 else varios)


def pistas_de(txt):
    return ['Para ti (no se lee): ' + p for r, p in PISTAS if re.search(r, txt)]


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    grabadas = {c['linea'] for c in json.load(open(VOCES, encoding='utf-8-sig'))['clips'] if c.get('linea')}
    with sync_playwright() as p:
        b = p.chromium.launch(channel='msedge', headless=True, args=['--use-angle=swiftshader', '--enable-unsafe-swiftshader'])
        pg = b.new_page()
        pg.goto('file:///' + JUEGO.replace('\\', '/'))
        pg.wait_for_function("typeof NOTES!='undefined'&&NOTES.length>0&&typeof S!='undefined'&&!!S.st", timeout=60000)
        d = pg.evaluate(JS)
        notas = d['notas']

        # --- asignar notas: cada una a un solo personaje (o a "sin asignar") ---
        avisos = []
        dueno = {}
        for nombre, _, idx in PERSONAJES:
            for i in idx:
                if i >= len(notas):
                    avisos.append('la nota %d de %s ya no existe en el juego' % (i + 1, nombre))
                elif i in dueno:
                    avisos.append('la nota %d está asignada dos veces' % (i + 1))
                else:
                    dueno[i] = nombre
        sueltas = dict((i, s) for i, s in SIN_ASIGNAR.items() if i < len(notas) and i not in dueno)
        for x in notas:
            if x['i'] not in dueno and x['i'] not in sueltas:
                sueltas[x['i']] = '—'
                avisos.append('la nota %d («%s») no tiene personaje: quedó en "Sin asignar"' % (x['i'] + 1, x['t']))
            if re.search(r'\{[A-Z]', x['txt']):
                avisos.append('la nota %d tiene un nombre sin reemplazar' % (x['i'] + 1))

        # --- frases: emparejar las del juego con FRASES ---
        frases = {nombre: [] for nombre, _, _ in PERSONAJES}
        frases['Sin asignar'] = []
        usadas = set()
        for txt in d['frases']:
            f = next((f for f in FRASES if txt.startswith(f[0])), None)
            if f:
                usadas.add(f[0])
                frases[f[1]].append((txt, f[2], bool(f[3] and f[3] in grabadas)))
            else:
                frases['Sin asignar'].append((txt, 'Frase nueva: falta decir quién la dice y cuándo.', False))
                avisos.append('frase sin asignar: ' + txt)
        for f in FRASES:
            if f[0] not in usadas:
                avisos.append('la frase «%s...» ya no está en el juego' % f[0])
        if not d['hoja']:
            avisos.append('no se encontró la hoja del ático (b2Note)')

        def pendientes(idx):
            return [i for i in idx if i < len(notas) and (not notas[i]['voz'] or i in REGRABAR)]

        def hechas(idx):
            return [i for i in idx if i < len(notas) and notas[i]['voz'] and i not in REGRABAR]

        # --- resumen ---
        filas = []
        tot_n = tot_f = 0
        for nombre, _, idx in PERSONAJES:
            pn, hn = pendientes(idx), hechas(idx)
            pf = [f for f in frases[nombre] if not f[2]]
            hf = [f for f in frases[nombre] if f[2]]
            tot_n += len(pn)
            tot_f += len(pf)
            falta = []
            if pn:
                falta.append(('Nota ' if len(pn) == 1 else 'Notas ') + lista([i + 1 for i in pn]) + (' (de nuevo)' if all(i in REGRABAR for i in pn) else ''))
            if pf:
                falta.append(cuenta(len(pf), 'frase', 'frases'))
            if nombre == HOJA[0] and d['hoja']:
                falta.append('1 hoja (opcional)')
            listo = []
            if hn:
                listo.append(('Nota ' if len(hn) == 1 else 'Notas ') + lista([i + 1 for i in hn]))
            if hf:
                listo.append(cuenta(len(hf), 'frase', 'frases'))
            filas.append('<tr><td class="n">%s</td><td>%s</td><td>%s</td></tr>' % (esc(nombre), esc(' · '.join(falta) or 'Nada'), esc(' · '.join(listo) or '—')))
        if sueltas:
            tot_n += len(sueltas)
            filas.append('<tr><td class="n">Sin personaje</td><td>%s</td><td>—</td></tr>' % esc('Notas ' + lista([i + 1 for i in sorted(sueltas)]) + ' (decidir quién las graba)'))
        hoy = date.today()
        fecha = '%d de %s de %d' % (hoy.day, MESES[hoy.month - 1], hoy.year)
        nfr = sum(len(v) for v in frases.values())

        out = ['<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>Carne de Corral — Guion de voces</title><style>%s</style></head><body>' % CSS]
        out.append('<h1>EL CARNICERO</h1><p class="sub">Guion de voces</p><p class="fecha">%s · %d notas y %d frases</p>' % (fecha, len(notas), nfr))
        out.append('<p>Aquí están todas las notas del juego y las frases que dicen los personajes. Cada personaje tiene su sección: '
                   'primero lo que falta grabar y después lo que ya está grabado (eso no hace falta repetirlo).</p>')
        out.append('<div class="caja"><h3>Cómo grabar</h3><ol>'
                   '<li>Busca un lugar silencioso: sin tele, ventilador ni música, y con poco eco (una habitación con cortinas o ropa colgada sirve).</li>'
                   '<li>Pon el celular a un palmo de la boca. Sirve una nota de voz de WhatsApp.</li>'
                   '<li>Graba cada nota en un audio aparte. Al empezar, di el número y el título («Nota nueve, Registro de cámaras»), espera dos segundos en silencio y lee.</li>'
                   '<li>Lee solo lo que está dentro del recuadro, incluida la firma del final.</li>'
                   '<li><b>Lo que está en gris y en cursiva es para ti: no lo leas en voz alta.</b></li>'
                   '<li>Si te equivocas, no cortes: haz una pausa y repite la frase completa.</li>'
                   '<li>Las frases sueltas (las que no tienen número) van juntas en un audio, con dos segundos de silencio entre una y otra.</li>'
                   '<li>En el juego, cada nota es una cinta que grabó quien la firma: léela como si la estuvieras grabando tú, con calma.</li>'
                   '</ol></div>')
        out.append('<div class="caja"><h3>Cómo se leen algunas cosas</h3>«F-7» = «efe siete» · «00:12» = «cero cero doce» · «Sr.» = «señor»</div>')
        out.append('<h3>Qué le toca a cada uno</h3><table><tr><th>Personaje</th><th>Falta grabar</th><th>Ya grabado</th></tr>%s</table>' % ''.join(filas))
        out.append('<p class="total">En total faltan %s y %s%s.</p>' % (cuenta(tot_n, 'nota', 'notas'), cuenta(tot_f, 'frase', 'frases'), ', más una hoja opcional' if d['hoja'] else ''))

        # --- una sección por personaje ---
        for nombre, rol, idx in PERSONAJES:
            pn, hn = pendientes(idx), hechas(idx)
            pf = [f for f in frases[nombre] if not f[2]]
            hf = [f for f in frases[nombre] if f[2]]
            out.append('<section><h2>%s</h2><p class="rol">Para ti (no se lee): %s</p>' % (esc(nombre), esc(rol)))
            falta = []
            if pn:
                falta.append(cuenta(len(pn), 'nota', 'notas'))
            if pf:
                falta.append(cuenta(len(pf), 'frase', 'frases'))
            out.append('<p class="cuenta">Para grabar: %s.</p>' % (' y '.join(falta) if falta else 'nada, ya está todo grabado'))
            tp = []
            for i in pn:
                x = notas[i]
                if i in REGRABAR:
                    tp.append(tarjeta('Nota %d' % (i + 1), x['t'], x['txt'], 'regrabar', ['Para ti (no se lee): ' + REGRABAR[i]] + pistas_de(x['txt'])))
                else:
                    tp.append(tarjeta('Nota %d' % (i + 1), x['t'], x['txt'], 'grabar', pistas_de(x['txt'])))
            for txt, cuando, _ in pf:
                tp.append(tarjeta('Frase', '', txt, 'grabar', ['Cuándo suena (no se lee): ' + cuando]))
            if nombre == HOJA[0] and d['hoja']:
                tp.append(tarjeta('Hoja', d['hoja']['t'], d['hoja']['txt'], 'opcional', ['Para ti (no se lee): ' + HOJA[1]]))
            th = [tarjeta('Nota %d' % (i + 1), notas[i]['t'], notas[i]['txt'], 'hecha') for i in hn]
            th += [tarjeta('Frase', '', txt, 'hecha', ['Cuándo suena: ' + cuando]) for txt, cuando, _ in hf]
            out.append(grupo('Para grabar', tp) + grupo('Ya grabado (no hace falta repetirlo)', th) + '</section>')

        if sueltas or frases['Sin asignar']:
            out.append('<section><h2>Notas sin personaje</h2><p class="rol">Las firma un área de la fábrica, no una persona. '
                       'Decidan entre todos quién las graba; en cada una va una sugerencia.</p>')
            ts = []
            for i in sorted(sueltas):
                x = notas[i]
                pist = (['Sugerencia (no se lee): ' + sueltas[i]] if sueltas[i] != '—' else []) + pistas_de(x['txt'])
                ts.append(tarjeta('Nota %d' % (i + 1), x['t'], x['txt'], 'hecha' if x['voz'] else 'grabar', pist))
            ts += [tarjeta('Frase', '', txt, 'grabar', ['Cuándo suena (no se lee): ' + cuando]) for txt, cuando, _ in frases['Sin asignar']]
            out.append(grupo('Para grabar', ts) + '</section>')
        out.append('</body></html>')

        pg2 = b.new_page()
        pg2.set_content(''.join(out), wait_until='load')
        os.makedirs(os.path.dirname(SALIDA), exist_ok=True)
        pg2.pdf(path=SALIDA, format='A4', print_background=True, display_header_footer=True,
                header_template='<div></div>',
                footer_template='<div style="width:100%;font:8px \'Segoe UI\',Arial,sans-serif;color:#888;text-align:center">'
                                'El Carnicero · Guion de voces · página <span class="pageNumber"></span> de <span class="totalPages"></span></div>',
                margin={'top': '14mm', 'bottom': '16mm', 'left': '14mm', 'right': '14mm'})
        b.close()

    print('Listo:', SALIDA)
    print('Faltan %d notas y %d frases.' % (tot_n, tot_f))
    for a in avisos:
        print('AVISO:', a)


if __name__ == '__main__':
    main()
