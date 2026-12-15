import os, sys, json, math
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('sin') else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
def log(*a): print(*a, flush=True)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--autoplay-policy=no-user-gesture-required'])
    pg = b.new_page(viewport={'width': 960, 'height': 540})
    errs = []
    pg.on('pageerror', lambda e: errs.append('pageerror: ' + str(e)))
    pg.on('console', lambda m: errs.append(m.type + ': ' + m.text) if m.type in ('error', 'warning') and 'GPU stall' not in m.text and 'CONTEXT_LOST' not in m.text else None)
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    ev = pg.evaluate
    def nap(t): pg.wait_for_timeout(int(t * 1000))
    def shot(n): pg.screenshot(path=O + '/' + n + '.png'); log('   captura', n)
    def look(bx, bz): ev(f"yaw=Math.atan2(-({bx}-S.x),-({bz}-S.z));pitch=-.05;0")
    ev("window.__kn=0;{const _l=jfLaunch22;jfLaunch22=function(){__kn++;return _l.apply(this,arguments)}};0")   # cuenta los lanzamientos: el proyectil dura pocos cuadros y la espera por JF22.P.length podía no verlo
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:normal"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    nap(.6); ev("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000)
    log('stats', ev("['jefe','lider','escritor'].map(t=>t+' hp '+WP[t].hp+' dmg '+WP[t].dmg+' cd '+WP[t].cd)"))
    ev("S.hp=S.mhp=999;S.inv=0;0")
    # ---- capataz ----
    if 'sincapataz' in sys.argv: pass
    if 'sincapataz' not in sys.argv:
        log('== capataz ==')
        ev("S.open=true;S.x=13.3;S.z=26;0"); nap(1.2); ev("try{cutSkip()}catch(e){};0"); pg.wait_for_function("S.bph>=2", timeout=60000); nap(.5)
        for k in range(3):
            ev("if(CN21.on)CN21.t=99;if(typeof CUT!='undefined'&&CUT.on)try{cutSkip()}catch(e){};0"); nap(1)
        log('   cinemáticas', ev("[CN21.on,CUT.on,bossE().stun||0]"))
        log('   fase', ev("S.bph"), 'jefe', ev("(b=>b&&[+b.x.toFixed(1),+b.z.toFixed(1),b.hp])(bossE())"))
        ev("(b=>{S.x=b.x;S.z=b.z-8;b.th22=0;b.cb22=0})(bossE());S.hp=999;0")
        bx, bz = ev("[bossE().x,bossE().z]"); look(bx, bz)
        pg.wait_for_function("bossE().tw22>0||JF22.P.length>0", timeout=20000); nap(.25); shot('j1_capataz_prepara')
        pg.wait_for_function("JF22.P.length>0||__kn>0", timeout=20000, polling=5); nap(.05); shot('j2_capataz_cuchilla')
        h0 = ev("S.hp"); nap(2.5); log('   cuchilla: vida', h0, '->', ev("S.hp"))
        # combos cuerpo a cuerpo
        ev("(b=>{S.x=b.x;S.z=b.z-1.3})(bossE());S.hp=999;window._hl=[];window._cb=[];window._hi=setInterval(()=>{_hl.push(S.hp);const b=bossE();if(b)_cb.push((b.cb22||0)+(b.hv22?'H':''))},60);0")
        bx, bz = ev("[bossE().x,bossE().z]"); look(bx, bz)
        nap(14); ev("clearInterval(_hi);0"); log('   combo', ''.join(str(x) for x in ev("_cb"))[:300])
        hl = ev("_hl"); drops = [round(hl[i-1]-hl[i]) for i in range(1, len(hl)) if hl[i] < hl[i-1]]
        log('   golpes recibidos de cerca:', drops)
        # golpe al suelo con aviso
        ev("(b=>{S.x=b.x;S.z=b.z-3.5;b.sl=54;b.slcd=400;b.cb22=0})(bossE());S.hp=999;0")
        bx, bz = ev("[bossE().x,bossE().z]"); look(bx, bz); ev("pitch=-.35;0")
        pg.wait_for_function("bossE().sl<36", timeout=20000); shot('j3_capataz_aviso_suelo')
        pg.wait_for_function("bossE().sl<14", timeout=20000); nap(.1); shot('j4_capataz_onda')
        # furia
        ev("(b=>{b.hp=WP.jefe.hp*.3;S.x=b.x;S.z=b.z-4})(bossE());S.hp=999;0"); bx, bz = ev("[bossE().x,bossE().z]"); look(bx, bz); ev("pitch=0;0")
        pg.wait_for_function("bossE().rg22>0", timeout=20000); nap(.5); shot('j5_capataz_furia')
        nap(2.5); shot('j6_capataz_aura')
        log('   furia', ev("[bossE().rage22,bossE().rg22]"))

    # ---- ático ----
    log('== ático ==')
    ev("init();applyGfx();start();0"); pg.wait_for_function("S.st=='play'", timeout=30000); nap(.5); ev("if(CN21.on)CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000)
    ev("cfg.scare21=false;MG21.auto=1;FX22.nolook=1;S.hp=S.mhp=999;S.kills=G;b2Trigger();0"); nap(1.2)
    for k in range(4):
        ev("if(uiOpen)closeUI();if(menuOn20())closeMenu();if(CN21.on)CN21.t=99;0"); nap(.6)
    ev("S.x=W18.AX+3.2;S.z=3.6;0")
    for k in range(10):
        ev("if(uiOpen)closeUI();if(CN21.on)CN21.t=99;S.en.filter(e=>e.b2).forEach(e=>{if(!e.aw)b2Wake21(e);e.app=0});0"); nap(.7)
    log('   pausa', ev("[paused,uiOpen,typeof pauseX20=='function'?pauseX20():null,MG21.on,menuOn20()]"))
    li = "S.en.find(e=>e.t=='lider')"; es = "S.en.find(e=>e.t=='escritor')"
    log('   jefes', ev("S.en.filter(e=>e.b2).map(e=>e.t+':'+!!e.aw+' hp '+(e.rhp!=null?e.rhp:e.hp))"))
    # molotov
    ev(f"(e=>{{e.app=0;e.th22=0;e.cb22=0;S.x=e.x;S.z=e.z+8;if(hit(S.x,S.z,.31)){{S.x=e.x+8;S.z=e.z}}}})({li});S.hp=999;0")
    lx, lz = ev(f"[{li}.x,{li}.z]"); look(lx, lz)
    ev(f"(e=>{{e.th22=0;e.ccd=400;e.slcd=400}})({li});0")
    pg.wait_for_function(f"{li}.tw22>0||JF22.P.length>0", timeout=25000); nap(.2); shot('j7_lider_prepara')
    pg.wait_for_function("JF22.P.length>0||__kn>0", timeout=20000, polling=5); nap(.1); shot('j8_lider_molotov')
    pg.wait_for_function("JF22.F.length>0", timeout=20000); nap(.4); shot('j9_fuego')
    log('   fuego en', ev("JF22.F.map(f=>[+f.x.toFixed(1),+f.z.toFixed(1)])"), 'jugador', ev("[+S.x.toFixed(1),+S.z.toFixed(1)]"))
    # escritor: páginas -> fase 2
    ev(f"(e=>{{S.x=e.x-3;S.z=e.z}})({es});0"); ex, ez = ev(f"[{es}.x,{es}.z]"); look(ex, ez)
    for i in range(6):
        ev(f"(e=>{{const p=e.pg21.find(q=>q.on);if(p){{pgBreak21(e,e.pg21.indexOf(p))}}}})({es});0"); nap(.15)
    log('   escritor sin páginas: vida', ev(f"{es}.hp"), 'real', ev(f"{es}.rhp"), 'vulnerable', ev(f"{es}.vuln"), 'aturdido', ev(f"{es}.stun"))
    ev(f"(e=>{{S.x=e.x-1;S.z=e.z;meleeFrom(S.x,S.z,1,0,PW.cuchilla,.2,NET.id)}})({es});0"); nap(.4)
    log('   un golpe débil -> sigue vivo:', ev(f"!!{es}"), 'vida', ev(f"({es}||{{}}).hp"))
    pg.wait_for_function(f"!{es}||{es}.rg22>0", timeout=30000); nap(.4); shot('j10_escritor_furia')
    log('   lugar', ev(f"(e=>{{if(!e)return 'sin escritor';e.rg22=0;e.ic22=99;e.stun=0;for(let r=6;r>3;r-=.5)for(let a=0;a<6.28;a+=.2){{const x=e.x+Math.cos(a)*r,z=e.z+Math.sin(a)*r;if(!hit(x,z,.35)&&los(e.x,e.z,x,z)){{S.x=x;S.z=z;return [r,+a.toFixed(1)]}}}}return 'nada'}})({es})")); ex, ez = ev(f"[{es}.x,{es}.z]"); look(ex, ez)
    pg.wait_for_function("JF22.P.some(p=>p.k=='i')", timeout=25000); nap(.2); shot('j11_tinta')
    # 4 o más humanos liberados: se van
    ev("S.freed=PF;0"); nap(2.5)
    log('   con 4 liberados quedan jefes del ático:', ev("S.en.filter(e=>e.b2).length"), '| mensaje', ev("$('msg').textContent.slice(0,60)"))
    shot('j12_se_van')
    ev("init();applyGfx();start();0"); pg.wait_for_function("S.st=='play'", timeout=30000); nap(.4)
    ev("S.freed=PF;S.kills=G;S.en.forEach(e=>{if(HUM18.has(e.t))e.hp=0});b2Check();b2Trigger();0"); nap(.5)
    log('   con 4 liberados b2Trigger:', ev("S.b2||0"))
    log('errores', errs[:12])
    b.close()
