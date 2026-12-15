import os, sys, json
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('sin') else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader'])
    pg = b.new_page(viewport={'width': 1100, 'height': 620})
    errs = []; pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.add_init_script("localStorage.setItem('carnicero_logros22',JSON.stringify({u:{pajero:1},st:{},pj:1}))")
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    ev = pg.evaluate
    print('antes:', ev("(d=>({pj:d.pj,tg:d.tg,pjOn:pjOn22(),n:Object.keys(d.u).length}))(lgData22())"), 'jefe dmg', ev("WP.jefe.dmg"))
    ev("lgList22().filter(l=>!l.keep).forEach(l=>lgUnlock22(l.id));lgCheckAll22();0"); pg.wait_for_timeout(1500)
    print('después de completar todo:', ev("(d=>({pj:d.pj,tg:d.tg,pjOn:pjOn22(),u:Object.keys(d.u)}))(lgData22())"), 'jefe dmg', ev("WP.jefe.dmg"))
    pg.screenshot(path=O + '/t1_aviso.png')
    ev("lgOpen22();0"); pg.wait_for_timeout(500); pg.screenshot(path=O + '/t2_logros_boton.png')
    ev("document.querySelector('[data-lg=tg]').click();0"); pg.wait_for_timeout(500)
    print('botón -> activado:', ev("pjOn22()"), 'jefe dmg', ev("WP.jefe.dmg")); pg.screenshot(path=O + '/t3_activado.png')
    ev("document.querySelector('[data-lg=tg]').click();0"); pg.wait_for_timeout(300)
    print('botón -> desactivado:', ev("pjOn22()"), 'jefe dmg', ev("WP.jefe.dmg"))
    ev("localStorage.removeItem('carnicero_logros22');0")
    print(errs[:5]); b.close()
