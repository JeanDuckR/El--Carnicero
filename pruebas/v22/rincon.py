import os, sys, json
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('sin') else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--autoplay-policy=no-user-gesture-required'])
    pg = b.new_page(viewport={'width': 1100, 'height': 620})
    errs = []
    pg.on('pageerror', lambda e: errs.append('pageerror: ' + str(e)))
    pg.on('console', lambda m: errs.append('console ' + m.type + ': ' + m.text) if m.type in ('error', 'warning') else None)
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    pg.evaluate("localStorage.removeItem('carnicero_logros22');LG22.d=null;lgUnlock22('fin_fuga_normal');lgUnlock22('notas');0")
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:dificil"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(800)
    pg.evaluate("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000); pg.wait_for_timeout(500)
    def ev(js): return pg.evaluate(js)
    def shot(n): pg.screenshot(path=O + '/' + n + '.png'); print('captura', n, flush=True)
    # oficina del gerente: el cuadro se cae (aquí sin el susto, que se prueba en entrada.py) y deja el hueco
    ev("S.en.forEach(e=>{e.x=200+Math.random()*9;e.z=200});S.x=86;S.z=1.3;yaw=0;pitch=.15;0")
    pg.wait_for_timeout(900)
    print('antes del susto:', ev("(nearInter()||{}).l"))
    ev("cfg.scare21=false;scare21(GP22.p);cfg.scare21=true;0"); pg.wait_for_timeout(1500)
    print('después:', ev("(nearInter()||{}).l"))
    shot('r1_hueco_gerente')
    ev("nearInter().f();0"); pg.wait_for_timeout(1500)
    print('dentro:', ev("[S.x.toFixed(2),S.z.toFixed(2),RC22.in]"))
    ev("yaw=0;pitch=0;S.x=107;S.z=6.6;0"); pg.wait_for_timeout(700); shot('r2_cuarto_norte')
    ev("yaw=Math.PI/2;S.x=107.8;S.z=4.8;0"); pg.wait_for_timeout(600); shot('r3_cuarto_oeste')
    ev("yaw=Math.PI;S.x=107;S.z=3.4;pitch=-.25;0"); pg.wait_for_timeout(600); shot('r4_cuarto_sur')
    # contador de mirada acelerado
    ev("yaw=0;pitch=0;S.x=107;S.z=5.4;RC22.need=5;RC22.noQuit=1;0")
    for i in range(60):
        pg.wait_for_timeout(500)
        st = ev("[RC22.t.toFixed(1),RC22.stage,RC22.look,RC22.done]")
        if i % 4 == 0: print('mirando', st, flush=True)
        if st[1] >= 4 and not ev("window._s4||0"):
            ev("window._s4=1;0"); shot('r5_malditos')
        if st[3]:
            break
    pg.wait_for_timeout(700); shot('r6_susto')
    pg.wait_for_timeout(2600); shot('r7_cuelgue')
    pg.wait_for_timeout(2500); shot('r8_menu')
    # el susto en sí (llamado directo para fotografiarlo)
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:dificil"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(600); ev("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000)
    ev("S.en.forEach(e=>{e.x=200;e.z=200});S.x=107;S.z=6.85;yaw=0;pitch=0;0"); pg.wait_for_timeout(900); shot('r9_entrada')
    ev("rcScream22();0"); pg.wait_for_timeout(250); shot('r10_grito_a'); pg.wait_for_timeout(500); shot('r11_grito_b')
    pg.wait_for_timeout(6000)
    print('estado:', ev("S.st"), 'logros:', json.dumps(ev("(()=>{const d=lgData22();return{u:Object.keys(d.u),pj:d.pj,nuevo:d.nuevo,pjOn:pjOn22()}})()")))
    print('dificultad cerdo jefe dmg:', ev("WP.jefe?WP.jefe.dmg:0"), 'vs base', ev("WP0.jefe?WP0.jefe.dmg:0"))
    ev("localStorage.removeItem('carnicero_logros22');LG22.d=null;0")
    print('\n'.join(errs[:25]))
    b.close()
