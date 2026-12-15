# Paredes, líneas de visión, cinemáticas, espejo e interacciones (fisica22.js).
# Uso: python pruebas/v22/fisica.py [carpeta]
import os, sys, json
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
fallos = []
def chk(nombre, ok, dato=''):
    print(('OK   ' if ok else 'FALLA'), nombre, dato)
    if not ok: fallos.append(nombre)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--mute-audio'])
    pg = b.new_page(viewport={'width': 900, 'height': 520})
    errs = []
    pg.on('pageerror', lambda e: errs.append('pageerror: ' + str(e)))
    pg.on('console', lambda m: errs.append('console ' + m.type + ': ' + m.text) if m.type == 'error' else None)
    def ev(js): return pg.evaluate(js)
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:normal"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(600); ev("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000); pg.wait_for_timeout(300)
    ev("S.en=S.en.filter(e=>e.t!='jefe');S.en.forEach(e=>{e.x=200+Math.random()*9;e.z=200});S.hp=100;S.mhp=100;0")   # el capataz de verdad sale del juego: si no, el recorte al patio lo trae junto al portón y golpea al jugador
    # --- línea de visión contra el portón (0,2 m de grueso) y un muro cualquiera
    chk('el portón bloquea la vista', ev("los(15,34.2,15,38)===false"))
    chk('en campo abierto se ve', ev("los(2,21.5,6,21.5)===true"))
    n = ev("(()=>{const t=performance.now();let k=0;for(let i=0;i<3000;i++)k+=los(2,3+i%10,28,14)?1:0;return (performance.now()-t)/3000})()")
    chk('rapidez de los (ms por llamada)', n < 0.2, round(n, 4) if False else n)
    # --- golpe y disparo a través del portón
    ev("S.yard=1;S.bph=2;S.hp=100;S.x=15;S.z=34.6;yaw=Math.PI;0")   # patio ya visitado: sin la cinemática del capataz
    ev("window.mk=(x,z,t)=>{const e=mkEn(x,z,t||'basic');e.nid=NET.nidN++;e.al=0;S.en.push(e);NET.enMap.set(e.nid,e);return e};0")
    ev("window.E1=mk(15,36.4);0")
    ev("meleeFrom(S.x,S.z,0,1,PW.cuchilla,5,NET.id);0")
    chk('golpe a través del portón no hiere', ev("E1.hp===WP.basic.hp"), ev("E1.hp"))
    ev("gunFrom(S.x,S.z,Math.PI/2,Object.assign({},PW.pistola),5,NET.id);0")
    chk('disparo a través del portón no hiere', ev("E1.hp===WP.basic.hp"), ev("E1.hp"))
    ev("E1.x=15;E1.z=33.4;0")
    ev("meleeFrom(S.x,S.z,0,-1,PW.cuchilla,5,NET.id);0")
    chk('mismo golpe sin pared sí hiere', ev("E1.hp<WP.basic.hp"), ev("E1.hp"))
    ev("S.en=S.en.filter(e=>e!==E1);0")
    # --- el capataz espera fuera del mapa: nadie lo toca hasta su cinemática
    boss = ev("""(()=>{const r={};S.bph=0;const B=mk(15,44,'jefe');B.hp=72;B.awake=0;
      meleeFrom(15,40,0,1,Object.assign({},PW.mazo,{rng:6}),9,NET.id);gunFrom(15,40,Math.PI/2,Object.assign({},PW.escopeta),9,NET.id);r.espera=B.hp;
      S.bph=2;meleeFrom(15,40,0,1,Object.assign({},PW.mazo,{rng:6}),9,NET.id);r.combate=B.hp;
      B.hp=72;S.bph=1;CUT.on=1;meleeFrom(15,40,0,1,Object.assign({},PW.mazo,{rng:6}),9,NET.id);CUT.on=0;r.cine=B.hp;
      S.bph=2;S.en=S.en.filter(e=>e!==B);return r})()""")
    chk('jefe fuera del mapa es intocable', boss['espera'] == 72, boss['espera'])
    chk('jefe en combate sí recibe daño', boss['combate'] < 72, boss['combate'])
    chk('jefe durante su cinemática es intocable', boss['cine'] == 72, boss['cine'])
    # --- tarjeta: si cae fuera, se pone adentro
    ev("S.card=null;S.cardT=0;dropCard(15,44);0")
    chk('la tarjeta cae dentro del patio', ev("S.card&&S.card.z<35.4&&S.card.z>20.8&&!hit(S.card.x,S.card.z,.25)"), ev("S.card&&[S.card.x,S.card.z]"))
    ev("S.card=null;0")
    # --- golpes de enemigos a través de paredes
    ev("S.hp=100;S.inv=0;window.E2=mk(15,36.4);S.x=15;S.z=34.8;0")
    ev("hurtP(S,10,E2);0")
    chk('golpe de enemigo a través del portón no hiere', ev("S.hp===100"), ev("S.hp"))
    ev("E2.x=15;E2.z=33.4;S.inv=0;hurtP(S,10,E2);0")
    chk('golpe de enemigo cara a cara sí hiere', ev("S.hp===90"), ev("S.hp"))
    ev("S.en=S.en.filter(e=>e!==E2);S.hp=100;S.inv=0;0")
    # --- balas de enemigos contra un muro fino (el jugador está lejos: solo importa que la bala muera en el portón)
    ev("S.x=20;S.z=30;S.hp=100;S.inv=0;S.bul.length=0;{const m=new THREE.Mesh(BULGEO,BULMAT);scene.add(m);S.bul.push({m,x:15,z:34.9,vx:0,vz:.3,dmg:10,life:120})};window._mz=0;0")
    for i in range(10): ev("upd();{const b=S.bul[0];if(b)window._mz=Math.max(window._mz,b.z)};0")
    chk('bala no atraviesa el portón', ev("S.bul.length===0&&window._mz<36.1"), ev("[S.bul.length,window._mz]"))
    # --- empujón largo
    ev("window.E3=mk(15,35.45);0")
    ev("mv(E3,0,1.6,.3);0")
    chk('retroceso largo no cruza el muro', ev("E3.z<35.9"), ev("E3.z"))
    ev("S.en=S.en.filter(e=>e!==E3);0")
    # --- enemigo atrapado dentro de una pared sale
    ev("window.E4=mk(15,36.0);S.x=3;S.z=14.7;0")
    for i in range(45): ev("upd();0")
    chk('enemigo dentro de la pared sale', ev("!hit(E4.x,E4.z,.12)"), ev("[E4.x,E4.z,S.st,paused,CUT.on,CN21.on,S.t]"))
    ev("S.en=S.en.filter(e=>e!==E4);0")
    # --- interacciones: hay que mirar el objeto
    ev("S.x=7.0;S.z=9.3;S.crouch=false;0")
    nota = ev("NOTES.map((n,i)=>[i,Math.hypot(n[0]-S.x,n[1]-S.z)]).sort((a,b)=>a[1]-b[1])[0]")
    ev("S.x=NOTES[%d][0]+.9;S.z=NOTES[%d][1];0" % (nota[0], nota[0]))
    ev("yaw=Math.PI/2;pitch=0;0")   # mirando al oeste, hacia la nota
    mira = ev("(nearInter()||{}).l||null")
    ev("yaw=-Math.PI/2;0")
    de_espaldas = ev("(nearInter()||{}).l||null")
    chk('mirando la nota aparece la acción', bool(mira) and 'nota' in mira.lower(), mira)
    chk('de espaldas no aparece', de_espaldas is None, de_espaldas)
    # --- espejo: ningún objeto de primera persona visible mientras se dibuja el reflejo
    ev("S.x=2.6;S.z=14.7;yaw=Math.PI/2;pitch=0;window._vis=[];{const rr=R.render;R.render=function(sc,c){if(R.getRenderTarget()===mirrorRT)window._vis.push(cam.children.filter(o=>!o.isLight&&o.visible).length);return rr.apply(this,arguments)};window._rrOrig=rr};0")
    ev("S.atk=10;0"); pg.wait_for_timeout(700)
    vis = ev("window._vis.slice(-5)")
    chk('espejo sin objetos de primera persona', len(vis) > 0 and all(v == 0 for v in vis), vis)
    chk('al terminar vuelven a verse', ev("cam.children.some(o=>!o.isLight&&o.visible)"))
    pg.screenshot(path=O + '/f1_espejo.png')
    print('\n'.join(errs[:20]) or 'errores de consola: ninguno')
    print('\nFALLAS:', fallos or 'ninguna')
    b.close()
