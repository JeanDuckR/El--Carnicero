# Tienda nueva (precios por dificultad) y animaciones de los compañeros en línea (agacharse y atacar).
# Uso: python pruebas/v22/tienda_avatar.py [carpeta]   (capturas en dist/capturas_v22 por defecto)
import os, sys, json
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--mute-audio'])
    pg = b.new_page(viewport={'width': 1100, 'height': 620})
    errs = []
    pg.on('pageerror', lambda e: errs.append('pageerror: ' + str(e)))
    pg.on('console', lambda m: errs.append('console ' + m.type + ': ' + m.text) if m.type == 'error' else None)
    def ev(js): return pg.evaluate(js)
    def shot(n): pg.screenshot(path=O + '/' + n + '.png'); print('captura', n, flush=True)
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    precios = {}
    for d in ('facil', 'normal', 'dificil', 'pesadilla'):
        ev("setDiff('%s');0" % d)
        precios[d] = ev("Object.fromEntries(SHOPI.map(i=>[i[0],i[3]]))")
    print('precios:', json.dumps(precios, ensure_ascii=False))
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:dificil"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(800); ev("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000); pg.wait_for_timeout(300)
    ev("S.en.forEach(e=>{e.x=200+Math.random()*9;e.z=200});S.coins=140;S.owned.machete=1;S.up.vida=1;S.hp=60;0")
    ev("openUI(shopHTML());0"); pg.wait_for_timeout(600); shot('t1_tienda')
    print('machete (dificil):', ev("SHOPI.find(i=>i[0]=='machete')[3]"), '| botón mazo desactivado:', ev("UI.querySelector('[data-buy=mazo]').disabled"))
    c0 = ev("S.coins"); ev("UI.querySelector('[data-buy=botiquin]').click();0"); pg.wait_for_timeout(300)
    print('compra botiquín:', c0, '->', ev("S.coins"), '| vida', ev("Math.round(S.hp)"))
    pg.set_viewport_size({'width': 740, 'height': 360}); pg.wait_for_timeout(500); shot('t2_tienda_angosta')
    pg.set_viewport_size({'width': 1100, 'height': 620}); ev("closeUI();0"); pg.wait_for_timeout(400)
    # compañero de prueba frente a la cámara (sin servidor: se llama a netAvUpd a mano)
    ev("""(()=>{S.x=3;S.z=14.7;yaw=0;pitch=-.12;const[fx,fz]=fwd();const p={i:99,n:'Ana',idx:1,x:S.x+fx*2.3,z:S.z+fz*2.3,c:0,w:'espada',h:100,mh:100,a:0,s:0,down:0};
     p.tx=p.x;p.tz=p.z;p.ty=p.yaw=yaw+Math.PI*.72;NET.P.set(99,p);netAvatar(p);setAvWep(p.av,p.w);window._pp=p;return 1})()""")
    def pose(n, js, ticks=1):
        ev("(()=>{const p=window._pp;" + js + ";for(let i=0;i<%d;i++)netAvUpd();return 1})()" % ticks)
        pg.wait_for_timeout(450); shot(n)
    pose('a1_de_pie_espada', "p.c=0", 40)
    print('muñeca:', ev("!!window._pp.av.wr22&&window._pp.av.wm.parent===window._pp.av.wr22"), '| escala y:', ev("window._pp.av.scale.y"))
    pose('a2_agachado_espada', "p.c=1", 40)
    print('agachado: cadera', ev("window._pp.av.lL.position.y.toFixed(2)"), 'rodilla', ev("window._pp.av.lLs.rotation.x.toFixed(2)"), 'escala y', ev("window._pp.av.scale.y"))
    pose('a3_tajo_carga', "p.c=0;for(let i=0;i<40;i++)netAvUpd();p.av._atk=15", 1)
    pose('a4_tajo_golpe', "p.av._atk=11", 1)
    pose('a5_tajo_revés', "p.av._atk=20;netAvUpd();p.av._atk=11", 1)
    pose('a6_mazo', "p.w='mazo';p.av._atk=10", 1)
    pose('a7_pistola', "p.w='pistola';p.s=(p.s||0);netPeerState({i:99,x:Math.round(p.tx*100),z:Math.round(p.tz*100),y:Math.round(p.ty*100),c:0,w:'pistola',h:100,mh:100,d:0,a:p.a||0,s:p.s+1})", 3)
    pose('a8_escopeta_agachado', "p.w='escopeta';p.c=1", 40)
    ev("NET.P.get(99)&&scene.remove(NET.P.get(99).av);NET.P.delete(99);0")
    print('\n'.join(errs[:25]) or 'errores: ninguno')
    b.close()
