import os, sys
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('sin') else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--autoplay-policy=no-user-gesture-required'])
    pg = b.new_page(viewport={'width': 900, 'height': 506})
    errs = []
    pg.on('pageerror', lambda e: errs.append('pageerror: ' + str(e)))
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:dificil"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(600); pg.evaluate("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000)
    pg.evaluate("S.en.forEach(e=>{e.x=200;e.z=200});S.x=107;S.z=6.85;RC22.noQuit=1;R.render=function(){};0"); pg.wait_for_timeout(500)
    pg.evaluate("rcScream22();window._t0=performance.now();0")
    for want in (0.4, 1.9, 3.0, 3.6, 4.4, 5.6):
        pg.wait_for_function(f"performance.now()-_t0>{want*1000}", timeout=20000)
        t = pg.evaluate("((performance.now()-_t0)/1000).toFixed(2)")
        pg.screenshot(path=f'{O}/s_{want}.png'); print('captura', want, 'real', t, flush=True)
    pg.wait_for_timeout(4500)
    print('estado', pg.evaluate("S.st"), errs[:5])
    pg.evaluate("localStorage.removeItem('carnicero_logros22');0")
    b.close()
