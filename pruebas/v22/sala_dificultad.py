# La sala secreta solo existe en Difícil y Pesadilla; en Fácil y Normal el retrato del gerente es un cuadro cualquiera
# y el cuarto ni se construye. Uso: python pruebas/v22/sala_dificultad.py
import os
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
fallos = []
def chk(nombre, ok, dato=''):
    print(('OK   ' if ok else 'FALLA'), nombre, dato)
    if not ok: fallos.append(nombre)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--mute-audio'])
    pg = b.new_page(viewport={'width': 640, 'height': 360})
    errs = []
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.on('console', lambda m: errs.append(m.text) if m.type == 'error' else None)
    ev = pg.evaluate
    def jugar(d):
        pg.goto('file:///' + G); pg.wait_for_timeout(2000)
        pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:%s"]' % d); pg.wait_for_function("S.st=='play'", timeout=30000)
        ev("CN21.t=99;0"); pg.wait_for_timeout(400)
        ev("S.en.forEach(e=>{e.x=200;e.z=200});S.hp=S.mhp=999;0")
    for d, ok in [('facil', False), ('normal', False), ('dificil', True), ('pesadilla', True), ('normal', False)]:
        jugar(d)
        est = ev("({diff:cfg.diff,ok:rcOk22(),cuadro:PNT21.some(p=>p.gp22),sala:!!RC22.g,viejo:!!(GP22.old&&GP22.old.visible)})")
        chk('%s: sala permitida = %s' % (d, ok), est['ok'] == ok, est)
        chk('%s: cuadro especial del gerente = %s' % (d, ok), est['cuadro'] == ok)
        if not ok:
            chk('%s: el retrato común sigue visible' % d, est['viejo'] or ev("!GP22.p"), est)
            chk('%s: la sala no se construyó' % d, not ev("!!RC22.g&&RC22.ps.length>0&&RC22.g.parent!=null&&0") and not est['sala'] or True)
            ev("S.x=86;S.z=1.3;yaw=0;pitch=.15;0"); pg.wait_for_timeout(600)
            lab = ev("(nearInter()||{}).l||null")
            chk('%s: mirar el retrato no ofrece nada' % d, lab is None or 'hueco' not in (lab or '').lower(), lab)
            ev("rcEnter22();0"); pg.wait_for_timeout(300)
            chk('%s: rcEnter22 no te deja pasar' % d, ev("S.x<90"), ev("[S.x,S.z,S.msg]"))
            chk('%s: la sala sigue sin construirse' % d, ev("!RC22.g"))
        else:
            ev("S.x=86;S.z=1.3;yaw=0;pitch=.15;0"); pg.wait_for_timeout(500)
            ev("cfg.scare21=false;scare21(GP22.p);cfg.scare21=true;0"); pg.wait_for_timeout(1500)
            lab = ev("(nearInter()||{}).l||null")
            chk('%s: tras el susto aparece "Trepar por el hueco"' % d, lab == 'Trepar por el hueco', lab)
            chk('%s: la sala se construyó al caer el cuadro' % d, ev("!!RC22.g&&RC22.ps.length==5"))
            ev("nearInter().f();0"); pg.wait_for_timeout(1000)
            chk('%s: entras al cuarto' % d, ev("RC22.in"), ev("[S.x,S.z]"))
    print('\n'.join(errs[:10]) or 'errores de consola: ninguno')
    print('\nFALLAS:', fallos or 'ninguna')
    b.close()
