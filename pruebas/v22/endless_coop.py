# -*- coding: utf-8 -*-
# Prueba del Endless cooperativo con el servidor local: sala, elegir modo, oleadas sincronizadas, monedas,
# botiquines, aspecto de los compañeros, jefe con aro, caer, fin para todos, "Jugar de nuevo" y un tercero que entra tarde.
# Copia el juego a server/index.html y lo borra al final. Capturas en dist/capturas_v22/encoop_*.png.
import subprocess, time, os, shutil
from playwright.sync_api import sync_playwright
W=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+os.sep
O=W+'dist'+os.sep+'capturas_v22'+os.sep+'encoop_';os.makedirs(W+'dist'+os.sep+'capturas_v22',exist_ok=True)
shutil.copy(W+'dist'+os.sep+'game_standalone.html',W+'server'+os.sep+'index.html')
srv=subprocess.Popen(['node','server.js'],cwd=W+'server',env=dict(os.environ,PORT='8097'),stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
time.sleep(1.2);errs={}
import sys; sys.stdout.reconfigure(encoding="utf-8")
def log(*a): print(*a,flush=True)
try:
  with sync_playwright() as p:
    b=p.chromium.launch(channel='msedge',args=['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--mute-audio'])
    def mk(k,look=None,shot=False):
      ctx=b.new_context(viewport={'width':640 if shot else 480,'height':360 if shot else 270});errs[k]=[];ctx.set_default_timeout(120000)
      ctx.add_init_script("window.AudioContext=undefined;window.webkitAudioContext=undefined;");ctx.add_init_script("try{localStorage.setItem('mat3d',JSON.stringify({res:.25,fps:15,autores:false,shadows:false}))}catch(e){}")
      if look: ctx.add_init_script("try{localStorage.setItem('carnicero_endless24',JSON.stringify(%s))}catch(e){}"%look)
      pg=ctx.new_page();pg.on('pageerror',lambda e,k=k:errs[k].append('PAGEERROR '+str(e)));pg.on('crash',lambda _p,k=k:log('CRASH',k))
      pg.on('console',lambda m,k=k: errs[k].append('W:'+m.text) if m.type in('error','warning') and 'GL Driver' not in m.text else None)
      pg.goto('http://localhost:8097/',wait_until='load',timeout=120000);pg.wait_for_function("typeof NET!=='undefined'&&typeof EN24!=='undefined'",timeout=120000)
      if not shot: pg.evaluate("R.render=function(){}")
      pg.wait_for_selector('button[data-mm=coop]');pg.wait_for_timeout(3000)
      return pg
    f=mk('host',shot=True);f.click('button[data-mm=coop]');f.fill('#nName','Javi');f.click('button[data-co=create]');f.wait_for_function("NET.role=='host'",timeout=15000);code=f.evaluate("NET.code")
    a=mk('cli','{"skin":"zombi","hat":"vaquero","title":"maton","own":{"skin:zombi":1,"hat:vaquero":1,"title:maton":1},"coins":3}')
    a.click('button[data-mm=coop]');a.fill('#nName','Vale');a.fill('#nCode',code);a.click('button[data-co=join]');a.wait_for_function("NET.role=='client'",timeout=15000)
    f.click('button[data-co24=endless]');a.wait_for_timeout(1500)
    log('sala cliente dice:',a.evaluate("$('ov').innerText.match(/Modo:.*/)?.[0]"),'| host sin dificultad:',f.evaluate("!$('ov').innerText.includes('Dificultad')"))
    f.screenshot(path=O+'1_sala.png')
    f.click('button[data-co=start]');a.wait_for_function("S.st=='play'&&EN24.on",timeout=60000);f.wait_for_function("S.st=='play'&&EN24.on",timeout=60000)
    for pg in (f,a):pg.evaluate("FX22.nolook=1;S.hp=S.mhp=9999;0")
    log('arranque host/cli:',f.evaluate("[EN24.co,cfg.diff,NET.diff,S.x.toFixed(1),S.z.toFixed(1)]"),a.evaluate("[EN24.co,NET.diff,S.x.toFixed(1),S.z.toFixed(1)]"))
    f.evaluate("EN24.tm=1;0");f.wait_for_function("EN24.st=='fight'",timeout=60000);f.evaluate("EN24.si=2;EN24.sc=1;0")
    a.wait_for_function("S.en.length>=4",timeout=90000);a.wait_for_timeout(1500)
    log('oleada host:',f.evaluate("[EN24.w,S.en.length+EN24.q.length,S.en.map(e=>e.nid).sort().join()]"))
    log('oleada cli :',a.evaluate("[EN24.w,EN24.left,S.en.map(e=>e.nid).sort().join(),$('e24h').innerText.replace(/\\n/g,' | ')]"))
    log('aspecto del cliente en el host:',f.evaluate("(()=>{const p=[...NET.P.values()][0];if(!p||!p.av)return null;let t=0;p.av.traverse(o=>{if(o.geometry&&o.geometry.userData&&o.geometry.userData.c024)t++});return[p.ck,!!p.av.head.hat24,t,!!p.av.tt24,p.av.cap24&&p.av.cap24.visible]})()"))
    # mata a todos en el host -> oleada superada en los dos
    c0=a.evaluate("enD24().coins")
    f.evaluate("EN24.q.length=0;S.en.forEach(e=>{e.hp=0});0");a.wait_for_function("EN24.st=='rest'",timeout=90000);a.wait_for_timeout(1500)
    log('descanso host/cli:',f.evaluate("[EN24.st,EN24.kills,S.coins,EN24.pk.size]"),a.evaluate("[EN24.st,EN24.kills,S.coins,EN24.pk.size,S.en.length]"),'| monedas cli',c0,'->',a.evaluate("enD24().coins"))
    # el cliente recoge un botiquín
    a.evaluate("S.hp=100;S.mhp=500;0");a.evaluate("(()=>{const p=[...EN24.pk.values()].find(q=>q.k=='v');S.x=p.x;S.z=p.z})();0");a.wait_for_timeout(3000)
    log('botiquín cli hp/pk:',a.evaluate("[S.hp,EN24.pk.size]"),'host pk:',f.evaluate("EN24.pk.size"));a.evaluate("S.hp=S.mhp=9999;0")
    # un tercero entra tarde
    c=mk('tarde');c.click('button[data-mm=coop]');c.fill('#nName','Tardio');c.fill('#nCode',code);c.click('button[data-co=join]');c.wait_for_function("S.st=='play'&&EN24.on",timeout=60000);c.evaluate("FX22.nolook=1;S.hp=S.mhp=9999;0")
    f.evaluate("EN24.tm=1;0");f.wait_for_function("EN24.st=='fight'&&S.en.length>=3",timeout=90000);c.wait_for_function("S.en.length>=2",timeout=90000)
    log('tardío:',c.evaluate("[EN24.co,EN24.w,S.en.length,NET.diff]"),'host ve',f.evaluate("NET.P.size"),'jugadores')
    f.evaluate("EN24.q.length=0;S.en.forEach(e=>{e.hp=0});0");c.wait_for_function("EN24.st=='rest'",timeout=90000)
    # jefe
    f.evaluate("enWave24(100);EN24.sc=1;0");f.wait_for_function("!!EN24.boss",timeout=90000);f.evaluate("EN24.q.length=0;const b=EN24.boss;b.x=S.x;b.z=S.z-4;b.m.position.set(b.x,0,b.z);b.fc=1;0")
    a.wait_for_function("!!EN24.boss&&!!EN24.ring",timeout=90000);a.wait_for_timeout(800)
    log('jefe cli:',a.evaluate("[EN24.boss.nid,EN24.bpct,$('e24bos').classList.contains('on')]"),'host:',f.evaluate("[EN24.boss.nid,Math.round(EN24.boss.hp)]"))
    f.screenshot(path=O+'2_jefe.png')
    f.wait_for_function("!EN24.ring",timeout=90000);log('host recibió daño del aro:',f.evaluate("S.hp<9999"))
    f.evaluate("EN24.boss.hp=0;0");a.wait_for_function("!EN24.boss",timeout=60000);log('jefe muerto en cli, título:',a.evaluate("[enD24().boss,enOwns24('title','skib')]"))
    # caen todos
    for pg in (a,c):pg.evaluate("S.inv=0;S.hp=1;S.mhp=100;hurt(999);0")
    a.wait_for_timeout(2500);log('caído cli:',a.evaluate("[S.down,S.st]"),'host ve',f.evaluate("[...NET.P.values()].map(p=>p.down).join()"))
    f.evaluate("S.inv=0;S.hp=1;S.mhp=100;hurt(999);0")
    for pg in (f,a,c):pg.wait_for_function("S.st=='over'",timeout=60000)
    a.wait_for_timeout(1500)
    log('fin host:',f.evaluate("$('ov').innerText.replace(/\\n+/g,' | ')"))
    log('fin cli :',a.evaluate("$('ov').innerText.replace(/\\n+/g,' | ')"))
    f.screenshot(path=O+'3_fin.png')
    f.click('button[data-co=restart]')
    for pg in (f,a,c):pg.wait_for_function("S.st=='play'&&EN24.on&&EN24.w==0",timeout=60000)
    log('de nuevo:',[pg.evaluate("[EN24.st,S.down,S.en.length,EN24.kills]") for pg in (f,a,c)])
    a.click('#menuB') if a.query_selector('#menuB') else None
    a.evaluate("netReset();mainMenu();0");a.wait_for_timeout(500);log('cliente salió:',a.evaluate("[EN24.on,document.body.className]"))
    b.close()
finally:
  srv.terminate();srv.communicate(timeout=5)
  try: os.remove(W+'server'+os.sep+'index.html')
  except Exception: pass
  for k,v in errs.items(): log('errores',k,len(v),[x[:160] for x in v[:4]])
