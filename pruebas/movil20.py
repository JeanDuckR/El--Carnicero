"""Prueba de la v20 en un "celular" (Edge sin ventana, 740x360, pantalla densa, táctil).
Revisa: calidad de imagen, nota + menú (pausa por capas y sonido), menú principal desde una nota
y que la cinemática del capataz no muestre otros enemigos. Guarda capturas en dist/capturas_movil20/.
Uso (después de build.py):   python pruebas/movil20.py
"""
import os, sys
from playwright.sync_api import sync_playwright

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
CAP = os.path.join(RAIZ, 'dist', 'capturas_movil20')
fallas = []


def check(nombre, ok, dato=''):
    print(('OK    ' if ok else 'FALLA ') + nombre + (' -> ' + str(dato) if dato != '' else ''), flush=True)
    if not ok:
        fallas.append(nombre)


ESTADO = """({paused, uiOpen, mapOpen, menu: menuOn20(), tape: !!TAPE18,
  gain: Math.round(mg.gain.value*100)/100, st: S.st})"""
VISIBLES = "S.en.filter(e=>e.t!='jefe'&&e.m&&e.m.visible).length"

with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--autoplay-policy=no-user-gesture-required',
                          '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'])
    ctx = b.new_context(viewport={'width': 740, 'height': 360}, device_scale_factor=2.625, is_mobile=True, has_touch=True)
    pg = ctx.new_page()
    errores = []
    pg.on('pageerror', lambda e: errores.append(str(e)[:200]))
    pg.on('console', lambda m: errores.append(m.text[:200]) if m.type == 'error' else None)
    os.makedirs(CAP, exist_ok=True)
    pg.goto('file:///' + os.path.abspath(os.path.join(RAIZ, 'dist', 'game_standalone.html')).replace('\\', '/'))
    pg.wait_for_function("typeof S!='undefined'&&S.st=='title'", timeout=120000)
    pg.wait_for_timeout(3000)
    q = pg.evaluate("({res:cfg.res, ancho:R.domElement.width, aa:R.getContext().getContextAttributes().antialias, touch:cfg.touch})")
    check('controles táctiles activos', q['touch'], q)
    check('resolución de celular 1,25', q['res'] >= 1.2, q['res'])
    pg.screenshot(path=os.path.join(CAP, '1_titulo.png'))

    def partida():
        pg.tap('#ov button[data-mm=play]'); pg.wait_for_timeout(600)
        pg.tap('#ov button[data-mm="d:normal"]'); pg.wait_for_timeout(5000)

    partida()
    pg.screenshot(path=os.path.join(CAP, '2_juego.png'))

    # nota con grabación -> botón de menú -> Continuar -> Cerrar la nota
    pg.evaluate("showNote(0);0"); pg.wait_for_timeout(2000)
    e = pg.evaluate(ESTADO); check('nota abierta: en pausa y con la cinta sonando', e['paused'] and e['uiOpen'] and e['tape'], e)
    pg.tap('#mb'); pg.wait_for_timeout(1200)
    e = pg.evaluate(ESTADO); check('menú encima de la nota: sigue en pausa', e['menu'] and e['paused'] and e['uiOpen'], e)
    pg.screenshot(path=os.path.join(CAP, '3_nota_y_menu.png'))
    pg.tap('#menu button[data-a=go]'); pg.wait_for_timeout(1200)
    e = pg.evaluate(ESTADO); check('Continuar vuelve a la nota, en pausa', (not e['menu']) and e['paused'] and e['uiOpen'], e)
    pg.tap('#ui8 [data-x]', timeout=5000); pg.wait_for_timeout(1500)
    e = pg.evaluate(ESTADO); check('Cerrar la nota: juego corriendo y sonido de vuelta', (not e['paused']) and (not e['uiOpen']) and (not e['tape']) and e['gain'] > 0, e)

    # nota -> menú -> Menú principal
    pg.evaluate("showNote(0);0"); pg.wait_for_timeout(1500)
    pg.tap('#mb'); pg.wait_for_timeout(1000)
    pg.tap('#menu button[data-a=main]'); pg.wait_for_timeout(1500)
    e = pg.evaluate(ESTADO); check('Menú principal desde una nota: la nota se cierra', e['st'] == 'title' and not e['uiOpen'] and not e['tape'], e)

    # cinemática del capataz: ir al patio con otra partida
    partida()
    pg.evaluate("S.hp=S.mhp=99999;S.x=14.5;S.z=22.5;yaw=Math.PI;0")
    pg.wait_for_function("CUT.on", timeout=30000); pg.wait_for_timeout(3000)
    v = pg.evaluate("({cut:CUT.on, visibles:" + VISIBLES + "})")
    check('cinemática: ningún otro enemigo a la vista', v['cut'] and v['visibles'] == 0, v)
    pg.screenshot(path=os.path.join(CAP, '4_cinematica.png'))
    pg.evaluate("CUT.t=14.3;0"); pg.wait_for_function("!CUT.on", timeout=30000); pg.wait_for_timeout(1500)
    v = pg.evaluate("({visibles:" + VISIBLES + ", ocultos:CUTH20.length})")
    check('al terminar la cinemática vuelven los enemigos', v['visibles'] > 0 and v['ocultos'] == 0, v)

    # errores que importan (los 404 de archivos opcionales y el puntero en celular son normales aquí)
    malos = [x for x in errores if '404' not in x and 'Pointer Lock' not in x and 'pointer lock' not in x]
    check('sin errores en la consola', not malos, malos[:5])
    b.close()

print('\n' + ('TODO BIEN' if not fallas else 'FALLAS: ' + ', '.join(fallas)))
sys.exit(1 if fallas else 0)
