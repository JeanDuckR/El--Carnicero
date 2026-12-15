import subprocess, time, os
from playwright.sync_api import sync_playwright
import os
W=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')+os.sep
srv=subprocess.Popen(['node','server.js'],cwd=W+'server',env=dict(os.environ,PORT='8098'),stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
time.sleep(1.2);errs={}
def log(*a): print(*a,flush=True)
try:
  with sync_playwright() as p:
    try: b = p.chromium.launch(args=['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--mute-audio'])
    except Exception: b = p.chromium.launch(channel='msedge', args=['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--mute-audio'])  # sin el Chromium de Playwright: usar Edge
    def mk(k):
      ctx=b.new_context(viewport={'width':480,'height':270});errs[k]=[]
      ctx.add_init_script("window.AudioContext=undefined;window.webkitAudioContext=undefined;");ctx.add_init_script("try{localStorage.setItem('mat3d',JSON.stringify({res:.25,fps:15,autores:false,shadows:false}))}catch(e){}")
      pg=ctx.new_page();pg.on('pageerror',lambda e,k=k:errs[k].append('PAGEERROR '+str(e)));pg.on('crash',lambda _p,k=k:log('CRASH',k))
      pg.goto('http://localhost:8098/',wait_until='load',timeout=120000);pg.wait_for_function("typeof NET!=='undefined'",timeout=120000);pg.evaluate("R.render=function(){}");return pg
    f=mk('host');f.click('button[data-mm=coop]');f.fill('#nName','Javi');f.click('button[data-co=create]');f.wait_for_function("NET.role=='host'",timeout=15000);code=f.evaluate("NET.code")
    a=mk('cli');a.click('button[data-mm=coop]');a.fill('#nName','Vale');a.fill('#nCode',code);a.click('button[data-co=join]');a.wait_for_function("NET.role=='client'",timeout=15000)
    f.click('button[data-co=start]');a.wait_for_function("S.st=='play'",timeout=30000);f.wait_for_function("S.st=='play'",timeout=30000)
    for pg in (f,a):pg.evaluate("if(typeof MG21!='undefined')MG21.auto=1;if(typeof FX22!='undefined')FX22.nolook=1;S.inv=1e9;S.hp=S.mhp=999;window.__near=function(x,z,r){for(let rr=.15;rr<=(r||1.25);rr+=.05)for(let q=0;q<6.28;q+=.25){const px=x+Math.cos(q)*rr,pz=z+Math.sin(q)*rr;if(!hit(px,pz,.31)){S.x=px;S.z=pz;return [px,pz]}}return null};0")
    a.wait_for_timeout(2500)
    log('objetos host:',f.evaluate("ITM.map(t=>[t.h,+t.x.toFixed(1),+t.z.toFixed(1)]).join(' ')"))
    log('objetos cli :',a.evaluate("ITM.map(t=>[t.h,+t.x.toFixed(1),+t.z.toFixed(1)]).join(' ')"))
    log('código host/cli:',f.evaluate("S.code"),a.evaluate("S.code"),'| pared cli',a.evaluate("WRIT18.code"))
    # el cliente toma la llave inglesa
    x,z=a.evaluate("[ITM[3].x,ITM[3].z]");a.evaluate(f"__near({x},{z})");a.wait_for_timeout(800);log('cli opción:',a.evaluate("(()=>{const o=nearInter();return o&&o.l})()"));a.evaluate("inter()");a.wait_for_timeout(2000)
    cid=a.evaluate("NET.id");log('llave inglesa h en host/cli:',f.evaluate("ITM[3].h"),a.evaluate("ITM[3].h"),'id cli',cid,'| barra cli',a.evaluate("mine().map(t=>t.k).join(',')"))
    # el cliente la lanza
    a.evaluate("S.x=5;S.z=6.5;yaw=Math.PI/2");a.wait_for_timeout(1200);a.evaluate("itDrop(hasIt('wrench'))");a.wait_for_timeout(500)
    log('en el aire (host):',f.evaluate("(t=>[t.h,+t.x.toFixed(2),+t.y.toFixed(2),t.rest])(ITM[3])"));a.wait_for_timeout(5000)
    log('quieta host/cli:',f.evaluate("(t=>[t.h,+t.x.toFixed(2),+t.y.toFixed(2),t.rest])(ITM[3])"),a.evaluate("(t=>[t.h,+t.x.toFixed(2),+t.y.toFixed(2)])(ITM[3])"))
    # válvula desde el cliente (con la llave inglesa)
    x,z=a.evaluate("[ITM[3].x,ITM[3].z]");a.evaluate(f"__near({x},{z})");a.wait_for_timeout(800);a.evaluate("inter()");a.wait_for_timeout(1500)
    vx,vz=a.evaluate("W18.VPTS[0]");a.evaluate(f"S.x={vx};S.z={vz}");a.wait_for_timeout(1000);log('cli válvula:',a.evaluate("(()=>{const o=nearInter();return o&&o.l})()"));a.evaluate("inter()");a.wait_for_timeout(1800)
    log('válvulas host/cli:',f.evaluate("S.valv"),a.evaluate("S.valv"))
    # caja fuerte desde el cliente
    a.evaluate("S.x=SAFE18.x;S.z=SAFE18.z+.7");a.wait_for_timeout(1000);a.evaluate("kpOpen()");c=a.evaluate("S.code")
    for ch in c:a.evaluate(f"kpKey('{ch}')")
    a.wait_for_timeout(2500);log('caja host/cli:',f.evaluate("S.safe"),a.evaluate("S.safe"),'| roja host',f.evaluate("(t=>[t.h,+t.x.toFixed(1),+t.y.toFixed(2)])(ITM[0])"),'cli',a.evaluate("(t=>[t.h,+t.x.toFixed(1),+t.y.toFixed(2)])(ITM[0])"))
    # nota y misión en el cliente
    a.evaluate("S.x=NOTES[NI18.N2][0];S.z=NOTES[NI18.N2][1]+.4");a.wait_for_timeout(800);a.evaluate("inter()");a.wait_for_timeout(500);a.evaluate("closeUI()");a.wait_for_timeout(500)
    log('misiones cli:',a.evaluate("[...S.mrev].join(',')"),'host:',f.evaluate("[...S.mrev].join(',')"))
    # jefe secundario: el host mata a todos los humanos
    f.evaluate("for(const e of S.en)if(HUM18.has(e.t)){e.hp=0;S.kills++}");f.wait_for_function("S.b2",timeout=30000);a.wait_for_timeout(3000)
    log('jefes host:',f.evaluate("S.en.filter(e=>e.b2).map(e=>e.t+':'+e.nid).join(',')"),'cli:',a.evaluate("S.en.filter(e=>e.b2).map(e=>e.t+':'+e.nid).join(',')"),'| G host/cli',f.evaluate("G"),a.evaluate("G"),'| nota cli',a.evaluate("uiOpen"))
    for pg in (f,a):pg.evaluate("closeUI()")
    b.close()
finally:
  srv.terminate();srv.communicate(timeout=5)
  for k,v in errs.items(): log('errores',k,len(v),v[:3])
