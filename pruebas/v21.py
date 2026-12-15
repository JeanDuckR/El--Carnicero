"""Pruebas de la v21 (Edge/Chromium con SwiftShader).
Uso: python pruebas/v21.py [secciones...]   secciones: humo cuadros mini espada segura muerte jefes finales capataz shaders
Deja capturas en dist/capturas_v21/."""
import sys, os, json
from playwright.sync_api import sync_playwright
W = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..') + os.sep
OUT = W + 'dist' + os.sep + 'capturas_v21' + os.sep
os.makedirs(OUT, exist_ok=True)
SEC = sys.argv[1:] or ['humo', 'cuadros', 'mini', 'espada', 'segura', 'muerte', 'jefes', 'finales']
errs = []
def log(*a): print(*a, flush=True)
with sync_playwright() as p:
    try: b = p.chromium.launch(args=['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--mute-audio'])
    except Exception: b = p.chromium.launch(channel='msedge', args=['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--mute-audio'])  # sin el Chromium de Playwright: usar Edge
    ctx = b.new_context(viewport={'width': 800, 'height': 450})
    ctx.add_init_script("try{localStorage.setItem('mat3d',JSON.stringify({res:.5,fps:30,autores:false,shadows:false}))}catch(e){};window.AudioContext=undefined;window.webkitAudioContext=undefined;")
    pg = ctx.new_page()
    pg.on('pageerror', lambda e: errs.append('PAGEERR ' + str(e)))
    pg.on('console', lambda m: errs.append(m.type + ': ' + m.text) if m.type in ('error', 'warning') else None)
    pg.goto('file://' + W + 'dist/game_standalone.html', wait_until='load', timeout=300000)
    pg.wait_for_function("typeof S!=='undefined'&&S&&S.st=='title'", timeout=300000)
    def nap(t): pg.wait_for_timeout(int(t * 1000))
    def ev(js): return pg.evaluate(js)
    def shot(n): pg.screenshot(path=OUT + n + '.png'); log('   captura', n)
    def start():
        pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:normal"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
        ev("S.inv=1e9;S.hp=S.mhp=999;0")
    def norender(): ev("window._RR=window._RR||R.render;R.render=function(){};0")
    def render(): ev("if(window._RR)R.render=window._RR;0")
    def errores(t):
        e = [x for x in errs if 'GPU stall' not in x and 'Automatic fallback' not in x]
        log('   errores ' + t + ':', e[:8] if e else 'ninguno'); errs.clear()
    start()
    ev("if(typeof FX22!='undefined')FX22.nolook=1;0")   # las pruebas teletransportan al jugador sin mirar el objeto
    if 'humo' in SEC:
        log('== humo ==')
        nap(3); log('   cuadros:', ev("PNT21.length"), ev("PNT21.map(p=>[+p.x.toFixed(1),+p.z.toFixed(1)]).join(' ')"))
        log('   espada en tienda:', ev("SHOPI.some(s=>s[0]=='espada')"), '| arma en PW:', ev("!!PW.espada"))
        log('   luces POOL:', ev("POOL.length"), '| haces:', ev("VOL21.length"))
        shot('humo_inicio')
        for m in [1, 2, 3, 4]:
            ev(f"cfg.shader={m};0"); nap(1.2); shot(f'shader_{m}')
        ev("cfg.shader=0;0")
        errores('humo')
    if 'cuadros' in SEC:
        log('== cuadros ==')
        p0 = ev("(p=>({x:p.x,z:p.z,nx:p.nx,nz:p.nz}))(PNT21.find(p=>p.z<20&&p.x<30))")
        log('   cuadro de prueba', p0)
        ev(f"S.x={p0['x']}+{p0['nx']}*1.6;S.z={p0['z']}+{p0['nz']}*1.6;yaw=Math.atan2({p0['nx']},{p0['nz']});pitch=.12;0")
        nap(4); log('   mirando, etiqueta:', ev("(o=>o&&o.l)(nearInter())"), '| brillo', ev("PNT21.find(p=>p.z<20&&p.x<30).mat.emissive.r.toFixed(3)"))
        shot('cuadro_mirando')
        ev("inter();0"); nap(.35); log('   susto activo:', ev("SCR21.on"), '| pausa', ev("paused"))
        shot('cuadro_susto')
        nap(1.8); log('   después: susto', ev("SCR21.on"), 'pausa', ev("paused"), 'usado', ev("PNT21.find(p=>p.z<20&&p.x<30).used"))
        shot('cuadro_despues')
        errores('cuadros')
    if 'mini' in SEC:
        log('== minijuegos ==')
        ev("S.x=11.2;S.z=8.8;0"); nap(.5)
        log('   generador sin llave:', ev("(o=>o&&o.l)(nearInter())"))
        ev("(()=>{const t=ITM[3];S.x=t.x;S.z=t.z})();0"); nap(.5); ev("inter();0"); nap(.3)
        ev("S.x=11.2;S.z=8.8;0"); nap(.5); log('   generador:', ev("(o=>o&&o.l)(nearInter())"))
        ev("inter();0"); nap(.4); log('   minijuego', ev("MG21.on"), ev("MG21.k"), '| pausa', ev("paused"))
        shot('mini_generador')
        ev("mgPress21();0"); nap(.2); log('   presión fuera de zona -> aciertos', ev("MG21.n"))
        for i in range(3): ev("MG21.x=MG21.z;mgPress21();0"); nap(.15)
        pg.wait_for_function("!MG21.on", timeout=8000); nap(.4); log('   cerrado', not ev("MG21.on"), '| generador encendido', ev("S.gen"), '| pausa', ev("paused"))
        # mantener (válvula o mecanismo) y presionar rápido: se prueban directo
        ev("mgStart21('hd','PRUEBA','prueba',()=>{window._w='hd'},{art:'valvula'});0"); nap(.3); shot('mini_valvula')
        ev("MG21.p=.99;MG21.hold=true;MG21.x=MG21.z;mgUpd21(.05);0"); pg.wait_for_function("!MG21.on", timeout=8000); nap(.2); log('   mantener ->', ev("window._w"))
        ev("mgStart21('ms','PRUEBA','prueba',()=>{window._w='ms'},{art:'cadena'});0"); nap(.3)
        for i in range(16): ev("mgPress21();0")
        pg.wait_for_function("!MG21.on", timeout=8000); nap(.2); log('   presionar rápido ->', ev("window._w"))
        ev("mgStart21('lk','PRUEBA','prueba',()=>{window._w='lk'},{art:'llave',need:3});0"); nap(.3); shot('mini_llave'); pg.keyboard.press('Escape'); nap(.6)
        log('   cancelado con Esc', not ev("MG21.on"), '| menú abierto', ev("menuOn20()"), '| pausa', ev("paused"))
        errores('mini')
    if 'espada' in SEC:
        log('== espada ==')
        ev("S.owned.espada=1;setWep('espada');0"); nap(.5); log('   arma', ev("S.wep"), '| modelo visible', ev("SWD21.g.visible"))
        shot('espada_quieta')
        ev("S.atk=20;S.combo=0;0"); nap(.12); shot('espada_tajo')
        r = ev("(()=>{S.x=3;S.z=14.7;const e=S.en.find(q=>q.hp>0&&HUM18.has(q.t));const hp=e.hp;e.x=S.x+Math.sin(yaw)*-1.2;e.z=S.z+Math.cos(yaw)*-1.2;meleeFrom(S.x,S.z,-Math.sin(yaw),-Math.cos(yaw),PW.espada,1,NET.id);return [e.t,hp,e.hp]})()")
        log('   humano', r[0], 'vida', r[1], '->', r[2])
        errores('espada')
    if 'segura' in SEC:
        log('== sala segura ==')
        ev("S.x=3;S.z=14.7;0"); nap(.3)
        r = ev("(()=>{const e=S.en.find(q=>q.hp>0&&q.t=='club'||q.t=='basic');e.x=7.6;e.z=14.7;e.al=150;e.stun=0;window._se=e;return [e.t,e.x,e.z]})()")
        nap(4); log('   enemigo', r[0], 'ahora en', ev("[+_se.x.toFixed(2),+_se.z.toFixed(2)]"), '| adentro?', ev("inSafe21(_se.x,_se.z,0)"), '| alerta', ev("_se.al"))
        log('   cartel', ev("$('safe21').style.opacity"))
        errores('segura')
    if 'muerte' in SEC:
        log('== muertes ==')
        ev("S.x=4.5;S.z=6.5;yaw=-Math.PI/2;pitch=-.22;0"); nap(.3)
        ev("(()=>{const es=S.en.filter(q=>q.hp>0&&q.t!='jefe'&&!q.b2).slice(0,3);es.forEach((e,i)=>{e.x=7.2+i*1.1;e.z=6.0+(i%2)*.9;e.m.position.set(e.x,0,e.z);e.m.rotation.y=-Math.PI/2;e.hp=0;die(e)})})();0")
        nap(.5); shot('muerte_cayendo'); nap(3); shot('muerte_suelo')
        log('   poses', ev("S.dead.slice(-3).map(d=>[+d.m.rotation.x.toFixed(2),+d.m.aL.rotation.x.toFixed(2),+d.m.aR.rotation.x.toFixed(2),+d.m.position.y.toFixed(2)])"))
        errores('muerte')
    if 'jefes' in SEC:
        log('== jefes del ático ==')
        ev("S.kills=G;b2Trigger();0"); nap(1.5); log('   nota del ático abierta', ev("uiOpen")); ev("if(uiOpen)closeUI();0"); nap(.5)
        log('   jefes', ev("S.en.filter(e=>e.b2).map(e=>e.t+'@'+e.x.toFixed(1)+','+e.z.toFixed(1))"))
        ev("S.x=W18.AX+3.2;S.z=3.6;0")
        for i in range(6): nap(.4); log('     ', ev("[CN21.on,+CN21.t.toFixed(2),V18.cur]"))
        log('   presentación', ev("CN21.on"), ev("CN21.kind"))
        for t in [1.3, 3.6, 4.6, 6.4]: ev(f"CN21.t={t};0"); nap(1.2); shot(f'atico_{t}')
        ev("cnSkip21();0"); nap(1.5)
        log('   terminó', not ev("CN21.on"), '| despiertos', ev("S.en.filter(e=>e.b2).map(e=>e.t+':'+!!e.aw)"), '| páginas abiertas', ev("(e=>e&&+e.pgR.toFixed(2))(S.en.find(e=>e.t=='escritor'))"))
        es = "S.en.find(e=>e.t=='escritor')"
        ev(f"(e=>{{S.x=e.x-2;S.z=e.z;}})({es});0"); nap(1.5)
        log('   escritor inmune: vida', ev(f"{es}.hp"), 'real', ev(f"{es}.rhp"), 'páginas', ev(f"{es}.pg21.filter(p=>p.on).length"))
        ev(f"(e=>{{meleeFrom(S.x,S.z,1,0,PW.mazo,5,NET.id)}})({es});0"); nap(.6)
        log('   golpe directo -> vida', ev(f"{es}.hp"), 'real', ev(f"{es}.rhp"))
        shot('atico_paginas')
        for i in range(6):
            ev(f"(e=>{{const p=e.pg21.find(q=>q.on);if(p){{pgBreak21(e,e.pg21.indexOf(p))}}}})({es});0"); nap(.2)
        log('   sin páginas: vida', ev(f"{es}.hp"), 'real', ev(f"{es}.rhp"), 'vulnerable', ev(f"{es}.vuln"))
        ev(f"(e=>{{e.stun=0;S.x=e.x-1;S.z=e.z;meleeFrom(S.x,S.z,1,0,PW.cuchilla,.2,NET.id)}})({es});0"); nap(.5)
        log('   un golpe débil -> sigue vivo (v22: segunda fase con furia)?', ev(f"!!{es}"), '| vida', ev(f"(e=>e&&+e.hp.toFixed(1))({es})"))
        for i in range(12):
            ev(f"(e=>{{if(e){{e.stun=0;S.x=e.x-1;S.z=e.z;meleeFrom(S.x,S.z,1,0,PW.mazo,5,NET.id)}}}})({es});0"); nap(.35)
        log('   golpes fuertes -> muerto?', not ev(f"!!{es}"))
        li = "S.en.find(e=>e.t=='lider')"
        log('   líder', ev(f"(e=>e&&[e.hp,WP.lider.hp,WP.lider.dmg])({li})"))
        errores('jefes')
    if 'finales' in SEC:
        log('== finales ==')
        T = {'malo': [1.6, 5.2, 7.4, 9.4], 'bueno': [2.2, 6.6, 10.4], 'canon': [1.6, 4.6, 8.2], 'playa': [2.0]}
        for kind, js in [('malo', "S.kills=G;S.freed=0"), ('bueno', "S.kills=0;S.freed=PF"), ('canon', "S.kills=0;S.freed=1"), ('playa', "S.kills=0;S.freed=0")]:
            ev("init();applyGfx();start();0"); pg.wait_for_function("S.st=='play'", timeout=30000)
            ev("S.inv=1e9;S.hp=S.mhp=999;" + js + ";S.gateP=1;S.open=true;S.yard=1;S.bph=2;0")
            ev("S.x=15;S.z=36.8;0"); nap(1.2)
            log('  ', kind, '-> cinemática', ev("CN21.on"), ev("CN21.endK"), '| ov', ev("$('ov').style.display"))
            for t in T[kind]: ev(f"CN21.t={t};0"); nap(1.3); shot(f'final_{kind}_{t}')
            ev("cnSkip21();0"); nap(2.5)
            log('   después: cinemática', ev("CN21.on"), '| ov', ev("$('ov').style.display"), '| playa', ev("BEACH.on"), '| lámpara0', ev("LAMPS[0].col.toString(16)"), '| niebla', ev("scene.fog.color.getHexString()"), '| cerdo visible', ev("av.visible"))
            if ev("BEACH.on"): nap(1); shot('final_playa_playa'); ev("beachEnd();0"); nap(.5)
        errores('finales')
    if 'capataz' in SEC:
        log('== capataz ==')
        ev("init();applyGfx();start();0"); pg.wait_for_function("S.st=='play'", timeout=30000); ev("S.inv=1e9;S.hp=S.mhp=999;0")
        ev("S.open=true;S.x=13.3;S.z=26;0"); nap(1.5); log('   cinemática', ev("CUT.on"))
        for t in [2.5, 5.2, 7.2, 9.6, 13.2]:
            ev(f"CUT.t={t};0"); nap(.35); shot(f'capataz_{t}')
        nap(2.5); log('   terminó', not ev("CUT.on"))
        ev("(()=>{const b=bossE();b.hp=0;die(b)})();0"); nap(.6); log('   muerte del capataz: cinemática', ev("CN21.on"), ev("CN21.kind"))
        for t in [0.9, 2.3, 3.8]: ev(f"CN21.t={t};0"); nap(1.2); shot(f'capataz_muere_{t}')
        ev("CN21.t=4.7;0"); pg.wait_for_function("!CN21.on", timeout=60000); nap(.5)
        log('   terminó', not ev("CN21.on"), '| sigue jugando', ev("S.st"), '| pausa', ev("paused"), '| cuerpo en el suelo', ev("(d=>d?+d.m.rotation.x.toFixed(2)+'/'+d.m.position.y.toFixed(2):null)((S.dead||[]).find(d=>d.e&&d.e.t=='jefe'||d.t=='jefe'))"))
        errores('capataz')
    b.close()
