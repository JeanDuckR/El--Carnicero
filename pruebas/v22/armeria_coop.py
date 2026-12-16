# -*- coding: utf-8 -*-
# Armería del Endless en cooperativo (armeria24.js + salto24.js) con el servidor local (puerto 8098):
# la armería abre en los dos tras la oleada 10, el cliente compra con las monedas del equipo (el anfitrión valida),
# el anfitrión ve su armadura y su escudo, la magia del cliente la hace daño el anfitrión, el daño elemental y el
# escudo de púas viajan en el evento 'hurt', los orbes de los brujos y el salto del compañero.
# Copia el juego a server/index.html y lo borra al final.
import subprocess, time, os, shutil, sys
from playwright.sync_api import sync_playwright
sys.stdout.reconfigure(encoding='utf-8')
W = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')) + os.sep
O = W + 'dist' + os.sep + 'capturas_v22' + os.sep + 'arcoop_'; os.makedirs(W + 'dist' + os.sep + 'capturas_v22', exist_ok=True)
shutil.copy(W + 'dist' + os.sep + 'game_standalone.html', W + 'server' + os.sep + 'index.html')
srv = subprocess.Popen(['node', 'server.js'], cwd=W + 'server', env=dict(os.environ, PORT='8098'), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
time.sleep(1.2); errs = {}; fallos = []
def chk(nombre, ok, dato=''):
    print(('OK   ' if ok else 'FALLA'), nombre, dato, flush=True)
    if not ok: fallos.append(nombre)
try:
  with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', args=['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--mute-audio'])
    def mk(k, shot=False):
      ctx = b.new_context(viewport={'width': 640 if shot else 480, 'height': 360 if shot else 270}); errs[k] = []; ctx.set_default_timeout(120000)
      ctx.add_init_script("window.AudioContext=undefined;window.webkitAudioContext=undefined;"); ctx.add_init_script("try{localStorage.setItem('mat3d',JSON.stringify({res:.25,fps:15,autores:false,shadows:false}))}catch(e){}")
      pg = ctx.new_page(); pg.on('pageerror', lambda e, k=k: errs[k].append('PAGEERROR ' + str(e)))
      pg.on('console', lambda m, k=k: errs[k].append('W:' + m.text) if m.type in ('error', 'warning') and 'GL Driver' not in m.text else None)
      pg.goto('http://localhost:8098/', wait_until='load', timeout=120000); pg.wait_for_function("typeof NET!=='undefined'&&typeof EN24!=='undefined'", timeout=120000)
      if not shot: pg.evaluate("R.render=function(){}")
      pg.wait_for_selector('button[data-mm=coop]'); pg.wait_for_timeout(3000)
      return pg
    f = mk('host', shot=True); f.click('button[data-mm=coop]'); f.fill('#nName', 'Javi'); f.click('button[data-co=create]'); f.wait_for_function("NET.role=='host'", timeout=15000); code = f.evaluate("NET.code")
    a = mk('cli'); a.click('button[data-mm=coop]'); a.fill('#nName', 'Vale'); a.fill('#nCode', code); a.click('button[data-co=join]'); a.wait_for_function("NET.role=='client'", timeout=15000)
    f.click('button[data-co24=endless]'); a.wait_for_timeout(1500)
    f.click('button[data-co=start]'); a.wait_for_function("S.st=='play'&&EN24.on", timeout=60000); f.wait_for_function("S.st=='play'&&EN24.on", timeout=60000)
    for pg in (f, a): pg.evaluate("FX22.nolook=1;S.hp=S.mhp=9999;0")
    # --- salto del cliente: el anfitrión lo ve
    a.evaluate("jump24();0")
    f.wait_for_function("[...NET.P.values()].some(p=>p.jt>.2&&p.av&&p.av.position.y>.05)", timeout=60000)
    chk('el anfitrión ve saltar al cliente', True)
    # --- oleada 10 superada en el anfitrión: la armería abre en los dos
    f.evaluate("EN24.w=10;EN24.st='fight';EN24.q.length=0;S.en.forEach(e=>e.hp=0);0")
    a.wait_for_function("aoOpen24()", timeout=90000); f.wait_for_function("aoOpen24()", timeout=30000); a.wait_for_timeout(800)
    chk('armería abierta en los dos', a.evaluate("$('e24sh').textContent.includes('Armería')"), a.evaluate("[EN24.w,EN24.st,EN24.tm]"))
    f.evaluate("S.coins=3000;EN24.tm=1e6;0"); a.wait_for_function("S.coins==3000", timeout=60000)
    # --- el cliente compra: valida el anfitrión
    a.evaluate("arBuy24('a:hierro');0"); a.wait_for_function("G24.arm=='hierro'", timeout=60000)
    a.evaluate("arBuy24('s:puas');0"); a.wait_for_function("G24.sh=='puas'", timeout=60000)
    a.evaluate("arBuy24('w:v_fuego');0"); a.wait_for_function("S.wep=='v_fuego'", timeout=60000)
    chk('el cliente compró con las monedas del equipo', f.evaluate("S.coins") == 3000 - 220 - 280 - 120 and a.evaluate("S.mhp") == 9999 + 50, [f.evaluate("S.coins"), a.evaluate("S.mhp")])
    f.wait_for_function("(()=>{const p=[...NET.P.values()][0];return p&&p.ag=='hierro,puas'&&p.av&&!!p.av.arm24&&!!p.av.sh24})()", timeout=90000)
    chk('el anfitrión ve la armadura y el escudo del cliente', True)
    # --- magia del cliente: el anfitrión hace el daño y quema
    a.evaluate("yaw=0;0"); f.wait_for_timeout(1500)
    f.evaluate("(()=>{const p=[...NET.P.values()][0];window.E=mk24(p.x,p.z-4,'tanque',1);E.hp=E.mhp=40;E.stun=99999;E.awake=0})();0")
    a.wait_for_function("S.en.some(e=>e.t=='tanque')", timeout=60000); a.wait_for_timeout(500)
    a.evaluate("window.__i=AM24.id;S.cd2=0;S.atk=0;S.mn=100;atk();0")
    f.wait_for_function("E.hp<39", timeout=60000)
    chk('la varita del cliente daña en el anfitrión y quema', f.evaluate("E.bn24>0"), [f.evaluate("+E.hp.toFixed(2)"), a.evaluate("AM24.id-__i")])
    f.wait_for_function("AM24.id>1", timeout=30000)
    # --- golpe cuerpo a cuerpo de frente: hierro 30 % + púas 20 % y reflejo
    f.evaluate("(()=>{const p=[...NET.P.values()][0];E.bn24=0;E.x=p.x;E.z=p.z-1.4;E.m.position.set(E.x,0,E.z);window.__eh=E.hp})();0"); f.wait_for_timeout(600)
    a.evaluate("S.inv=0;window.__hp=S.hp;0")
    f.evaluate("(()=>{const p=[...NET.P.values()][0];hurtP(p,10,E)})();0")
    a.wait_for_function("S.hp<__hp", timeout=30000)
    r = a.evaluate("+(__hp-S.hp).toFixed(2)")
    chk('golpe de frente al cliente: −50 % (hierro + púas)', abs(r - 5) < 0.01, r)
    f.wait_for_function("E.hp<__eh-.3", timeout=30000)
    r = f.evaluate("[+(__eh-E.hp).toFixed(2),E.bn24]")
    chk('el escudo de púas del cliente devuelve el golpe (0,4)', abs(r[0] - 0.4) < 0.02 and not r[1], r)
    # --- daño de hielo al cliente desde el anfitrión: el tipo viaja en 'hurt'
    a.evaluate("S.inv=0;S.lastEl24='';window.__hp=S.hp;0")
    f.evaluate("(()=>{const p=[...NET.P.values()][0];DT24.el='h';DT24.ax=p.x;DT24.az=p.z+3;FX22.nolos=1;try{hurtP(p,10,null)}finally{FX22.nolos=0;DT24.el=null;DT24.ax=DT24.az=null}})();0")
    a.wait_for_function("S.lastEl24=='h'", timeout=30000)
    chk('el hielo llega al cliente con su tipo y lo frena', a.evaluate("S.sl24>0&&__hp-S.hp==10"), a.evaluate("[__hp-S.hp,S.sl24]"))
    # --- un brujo de fuego le dispara al cliente (el anfitrión se aleja)
    f.evaluate("E.hp=0;S.x=AR24.x0+3;S.z=AR24.z0+3;0")
    f.evaluate("(()=>{const p=[...NET.P.values()][0];window.BJ=mk24(p.x+1,p.z-6,'brujo_f',1);BJ.hp=BJ.mhp=99})();0")
    a.evaluate("S.lastEl24='';S.inv=0;0")
    a.wait_for_function("S.en.some(e=>e.t=='brujo_f')", timeout=60000)
    a.wait_for_function("S.lastEl24=='f'", timeout=180000)
    chk('el orbe del brujo quema al cliente', a.evaluate("S.bn24>0||S.lastEl24=='f'"), a.evaluate("[S.lastEl24,S.bn24]"))
    f.screenshot(path=O + 'brujo.png')
    # --- la oleada siguiente cierra la armería en los dos
    f.evaluate("BJ.hp=0;EN24.tm=1;0"); a.wait_for_function("EN24.st=='fight'&&!aoOpen24()", timeout=90000)
    chk('al empezar la oleada 11 cierra la armería', f.evaluate("!aoOpen24()"))
    for k in errs:
        e2 = [e for e in errs[k] if 'CONTEXT_LOST' not in e and 'GPU stall' not in e and 'ReadPixels' not in e and 'pointer lock' not in e.lower()]
        chk('sin errores (' + k + ')', not e2, e2[:5])
    b.close()
finally:
  srv.terminate()
  try: os.remove(W + 'server' + os.sep + 'index.html')
  except Exception: pass
print('FALLAS:', fallos if fallos else 'ninguna')
