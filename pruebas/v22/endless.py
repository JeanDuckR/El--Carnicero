# -*- coding: utf-8 -*-
# Prueba del modo Endless: lobby, tienda, oleadas, enemigos nuevos, jefe Skibidi en la oleada 100, muerte y reintento.
# Capturas en dist/capturas_v22/endless_*.png. En SwiftShader el juego va lento: se espera con wait_for_function.
import os
from playwright.sync_api import sync_playwright
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..')).replace('\\','/'); O=R+'/dist/capturas_v22/endless_'
os.makedirs(R+'/dist/capturas_v22',exist_ok=True)
errs=[]
with sync_playwright() as p:
    b=p.chromium.launch(channel='msedge',headless=True,args=['--use-gl=swiftshader','--mute-audio'])
    pg=b.new_page(viewport={'width':1000,'height':600}); ev=pg.evaluate
    pg.on('pageerror',lambda e:errs.append(str(e)))
    pg.on('console',lambda m: errs.append('W:'+m.text) if m.type in('error','warning') else None)
    pg.goto('file:///'+R+'/dist/game_standalone.html'); pg.wait_for_selector('button[data-mm=endless]',timeout=60000); pg.wait_for_timeout(1500)
    ev("setDiff('dificil');0")
    pg.click('button[data-mm=endless]'); pg.wait_for_selector('[data-e24=play]'); pg.wait_for_timeout(300); pg.screenshot(path=O+'e1_lobby.png')
    print('vista 3D',ev("$('e24pv').width"))
    ev("enD24().coins=500;0")
    pg.click('[data-e24=shop]'); pg.wait_for_timeout(200); pg.click('[data-e24="buy:skin:zombi"]'); pg.wait_for_timeout(200); pg.screenshot(path=O+'e2_shop.png')
    pg.click('[data-e24="tab:blade"]'); pg.click('[data-e24="buy:blade:rojo"]'); pg.click('[data-e24="tab:hat"]'); pg.click('[data-e24="buy:hat:corona"]'); pg.click('[data-e24="tab:title"]'); pg.click('[data-e24="buy:title:rebelde"]'); pg.wait_for_timeout(200)
    print('datos',ev("JSON.stringify(enD24())")[:300])
    pg.click('[data-e24=lobby]'); pg.wait_for_timeout(200); pg.screenshot(path=O+'e3_lobby.png')
    print('skinning clon',ev("(()=>{let a=0,b=0;av.traverse(o=>{if(o.isSkinnedMesh){a++;if(o.geometry.attributes.skinIndex&&o.geometry.userData.c024)b++}});return a+'/'+b})()"))
    pg.click('[data-e24=play]'); pg.wait_for_function("S.st=='play'&&EN24.on",timeout=60000); pg.wait_for_timeout(1200)
    print('pos',ev("[S.x,S.z,EN24.st,EN24.tm]"))
    ev("FX22.nolook=1;S.hp=9999;S.mhp=9999;0"); pg.screenshot(path=O+'e4_arena.png'); ev("yaw=2.4;0"); pg.wait_for_timeout(800); pg.screenshot(path=O+'e4b_arena.png'); ev("yaw=0;0")
    ev("EN24.tm=1;0"); pg.wait_for_function("EN24.st=='fight'",timeout=60000); ev("EN24.si=2;EN24.sc=1;0"); pg.wait_for_function("S.en.length>=3",timeout=90000)
    print('oleada1',ev("[EN24.w,S.en.length,EN24.q.length,S.en.map(e=>e.t).join()]"))
    pg.screenshot(path=O+'e5_wave.png')
    ev("S.en.forEach(e=>e.hp=0);EN24.q.length=0;0"); pg.wait_for_function("EN24.st=='rest'",timeout=90000)
    print('rest',ev("[EN24.w,EN24.tm,enD24().coins,EN24.kills,EN24.pk.size]")); pg.screenshot(path=O+'e6_rest.png')
    ev("S.hp=100;S.mhp=200;0"); ev("(()=>{const p=[...EN24.pk.values()].find(q=>q.k=='v');S.x=p.x;S.z=p.z})();0"); pg.wait_for_timeout(1500)
    print('botiquin',ev("[S.hp,EN24.pk.size]")); ev("S.hp=9999;S.mhp=9999;0")
    ev("drawMini();0"); pg.wait_for_timeout(300); pg.screenshot(path=O+'e6b_minimapa.png')
    # oleada con todos los tipos
    ev("EN24.tm=1;0"); pg.wait_for_function("EN24.w==2",timeout=90000)
    ev("EN24.q.length=0;['corredor','tanque','explosivo','rafaga'].forEach(t=>enSpawn24(t));S.en.forEach(e=>{e.x=S.x+((Math.random()*8)-4);e.z=S.z-6-Math.random()*3});0"); pg.wait_for_timeout(2500); pg.screenshot(path=O+'e7_tipos.png')
    print('tipos',ev("S.en.map(e=>e.t+':'+e.hp.toFixed(1)).join()"))
    ev("S.en.forEach(e=>e.hp=0);0"); pg.wait_for_timeout(1500)
    print('tema 5/10/15/100',ev("[enTheme24(5),enTheme24(10),enTheme24(15),enTheme24(100)].map(t=>t&&t[0]).join()"))
    ev("EN24.w=20;const e=mk24(S.x+2,S.z-5,'mazo',1,1);0"); pg.wait_for_timeout(1500); print('elite',ev("(()=>{const e=S.en.find(q=>q.el);return e?[e.t,e.hp,e.mhp,!!e.aura]:null})()")); pg.screenshot(path=O+'e7b_elite.png')
    ev("S.en.forEach(e=>e.hp=0);0"); pg.wait_for_timeout(1500)
    # jefe
    ev("EN24.q.length=0;EN24.st='fight';EN24.w=99;S.en.length=0;0")
    ev("enWave24(100);EN24.sc=1;0"); pg.wait_for_function("!!EN24.boss",timeout=90000)
    ev("(()=>{const q=EN24.q.length;EN24.q.length=0;const b=EN24.boss;b.x=S.x;b.z=S.z-7;b.m.position.set(b.x,0,b.z);return q})()")
    ev("EN24.boss.fc=1;0"); pg.wait_for_function("!!EN24.ring",timeout=60000); pg.wait_for_timeout(1500); pg.screenshot(path=O+'e8b_anillo.png')
    pg.wait_for_function("!EN24.ring",timeout=90000); pg.wait_for_timeout(500)
    pg.wait_for_timeout(8000); print('jefe',ev("[!!EN24.boss,EN24.boss&&EN24.boss.hp,EN24.boss&&EN24.boss.mhp,S.hp]")); pg.screenshot(path=O+'e8_jefe.png')
    pg.wait_for_timeout(15000); pg.screenshot(path=O+'e9_jefe2.png')
    print('anillo',ev("!!EN24.ring"),ev("EN24.boss&&EN24.boss.fl"))
    ev("EN24.boss.hp=0;0"); pg.wait_for_timeout(1200); print('jefe muerto',ev("[EN24.boss,enD24().boss]"))
    # muerte
    ev("S.mhp=100;S.hp=1;S.inv=0;hurt(500);0"); pg.wait_for_selector('[data-e24=play]',timeout=15000); pg.wait_for_timeout(300); pg.screenshot(path=O+'e10_over.png')
    print('loc',ev("JSON.stringify(enD24().loc)"))
    pg.click('[data-e24=board]'); pg.wait_for_timeout(300); pg.screenshot(path=O+'e11_board.png')
    pg.click('[data-e24=over]'); pg.keyboard.press('r'); pg.wait_for_function("S.st=='play'&&EN24.on&&EN24.w==0",timeout=60000)
    print('reintento ok',ev("[EN24.st,cfg.diff,EN24.d0]"))
    ev("EN24.w=60;enScale24(60);0")
    ev("init();0"); pg.wait_for_timeout(500); print('al salir',ev("[EN24.on,cfg.diff,document.body.className,EN24.d0,Math.abs(WP.basic.dmg-WP0.basic.dmg*DIF.dificil.dmg*(pjOn22()?1.4:1))<1e-6]"))
    b.close()
print('ERRORES',[e for e in errs if 'favicon' not in e][:10])
