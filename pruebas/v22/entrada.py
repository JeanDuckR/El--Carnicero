# Logo del menú, susto nuevo de los cuadros (cuadros del demonio cerdo) y la entrada al rincón por el cuadro del gerente.
# Uso: python pruebas/v22/entrada.py [carpeta]   (capturas en dist/capturas_v22 por defecto)
import os, sys, base64
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--autoplay-policy=no-user-gesture-required'])
    pg = b.new_page(viewport={'width': 1100, 'height': 620})
    errs = []
    pg.on('pageerror', lambda e: errs.append('pageerror: ' + str(e)))
    pg.on('console', lambda m: errs.append('console ' + m.type + ': ' + m.text) if m.type in ('error', 'warning') else None)
    def ev(js): return pg.evaluate(js)
    def shot(n): pg.screenshot(path=O + '/' + n + '.png'); print('captura', n, flush=True)
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    print('logo en el menú:', ev("!!document.querySelector('#ov .logo22')"), '| ícono:', ev("!!document.querySelector('link[rel=icon]')"))
    shot('e1_menu_logo')
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:dificil"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(800); ev("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000); pg.wait_for_timeout(400)
    # el demonio dibujado en texturas
    ev("sc22Prep();0")
    print('poses del demonio:', ev("SC22.fr?SC22.fr.length:0"), '| falló:', ev("SC22.fail"))
    for i in range(ev("SC22.fr?SC22.fr.length:0")):
        d = ev("SC22.fr[%d].toDataURL('image/png')" % i)
        open(O + '/e2_demonio_%d.png' % i, 'wb').write(base64.b64decode(d.split(',')[1]))
    # oficina del gerente, frente al cuadro
    ev("S.en.forEach(e=>{e.x=200+Math.random()*9;e.z=200});S.x=86;S.z=1.3;yaw=0;pitch=.2;0")
    pg.wait_for_timeout(1500)
    print('cuadro del gerente en PNT21:', ev("!!(GP22.p&&PNT21.includes(GP22.p))"), '| mirando:', ev("GZ21===GP22.p"), '| acción:', ev("(nearInter()||{}).l"))
    shot('e3_cuadro_gerente')
    print('susto en pantalla:', ev("(()=>{nearInter().f();return[SCR21.on,$('scr21').style.display]})()"))
    # cuadros del susto dibujados a tiempo fijo (en SwiftShader las capturas tardan más que el susto)
    for t in (.05, .13, .2, .45, .9, 1.35, 1.55):
        d = ev("(()=>{const c=document.createElement('canvas');c.width=960;c.height=540;sc22Draw(c,%s,GP22.p);return c.toDataURL('image/jpeg',.85)})()" % t)
        open(O + '/e4_susto_%03d.jpg' % int(t * 100), 'wb').write(base64.b64decode(d.split(',')[1]))
    pg.wait_for_timeout(3200)
    print('abierto:', ev("[GP22.open,GP22.fall.toFixed(2),GP22.hole.visible]"), '| acción:', ev("(nearInter()||{}).l"))
    ev("pitch=-.05;S.z=1.6;0"); pg.wait_for_timeout(700); shot('e8_hueco')
    ev("S.z=1.25;0"); pg.wait_for_timeout(200)
    ev("nearInter().f();0"); pg.wait_for_timeout(1600)
    print('dentro del rincón:', ev("[S.x.toFixed(2),S.z.toFixed(2),RC22.in]"))
    ev("yaw=0;pitch=0;S.x=107;S.z=6.6;0"); pg.wait_for_timeout(800); shot('e9_rincon_carteles')
    ev("S.x=107;S.z=7.1;0"); pg.wait_for_timeout(300)
    print('salida:', ev("(nearInter()||{}).l"))
    ev("nearInter().f();0"); pg.wait_for_timeout(1600)
    print('de vuelta en la oficina:', ev("[S.x.toFixed(2),S.z.toFixed(2),Math.hypot(S.x-86,S.z-1.25)<.3]"))
    # nueva partida: el cuadro vuelve a la pared
    ev("init();0"); pg.wait_for_timeout(500)
    print('reinicio:', ev("[GP22.open,GP22.p.used,GP22.hole.visible,GP22.p.g.position.y.toFixed(2)]"))
    print('\n'.join(errs[:25]) or 'errores: ninguno')
    b.close()
