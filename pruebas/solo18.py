import time,sys,json
from playwright.sync_api import sync_playwright
import os
W=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')+os.sep;errs=[]
def log(*a):print(*a,flush=True)
with sync_playwright() as p:
    try: b = p.chromium.launch(args=['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--mute-audio'])
    except Exception: b = p.chromium.launch(channel='msedge', args=['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--mute-audio'])  # sin el Chromium de Playwright: usar Edge
    ctx=b.new_context(viewport={'width':640,'height':360});ctx.add_init_script("try{localStorage.setItem('mat3d',JSON.stringify({res:.3,fps:20,autores:false,shadows:false}))}catch(e){};window.AudioContext=undefined;window.webkitAudioContext=undefined;")
    pg=ctx.new_page();pg.on('pageerror',lambda e:errs.append('PAGEERR '+str(e)));pg.on('console',lambda m:errs.append(m.type+': '+m.text) if m.type in('error',) else None);pg.on('crash',lambda _p:log('CRASH'))
    pg.goto('file://'+W+'dist/game_standalone.html',wait_until='load',timeout=300000);pg.wait_for_function("typeof S!=='undefined'&&S&&S.st=='title'",timeout=300000)
    pg.evaluate("R.render=function(){}")
    pg.click('button[data-mm=play]');pg.click('button[data-mm="d:normal"]');pg.wait_for_function("S.st=='play'",timeout=30000);pg.evaluate("if(typeof MG21!='undefined')MG21.auto=1;if(typeof FX22!='undefined')FX22.nolook=1;0")
    pg.evaluate("S.inv=1e9;S.hp=S.mhp=999;window.__near=function(x,z,r){for(let rr=.15;rr<=(r||1.25);rr+=.05)for(let a=0;a<6.28;a+=.25){const px=x+Math.cos(a)*rr,pz=z+Math.sin(a)*rr;if(!hit(px,pz,.31)){S.x=px;S.z=pz;return [px,pz]}}return null};0")
    def nap(t):pg.wait_for_timeout(int(t*1000))
    def go(x,z,t=.5):pg.evaluate(f"S.x={x};S.z={z}");nap(t)
    def near(x,z,r=1.25,t=.4):v=pg.evaluate(f"__near({x},{z},{r})");nap(t);return v
    def use():return pg.evaluate("(()=>{const o=nearInter();const l=o&&o.l;inter();return l})()")
    def opt():return pg.evaluate("(()=>{const o=nearInter();return o&&o.l})()")
    def held():return pg.evaluate("mine().map(t=>t.k+(t.k=='key'?':'+t.n:'')).join(',')")
    def it(i):return pg.evaluate(f"(t=>({{h:t.h,x:+t.x.toFixed(2),z:+t.z.toFixed(2),y:+t.y.toFixed(2),rest:t.rest}}))(ITM[{i}])")
    def take(i):
        t=it(i);near(t['x'],t['z']);o=opt();u=use();nap(.3);return o,held()
    def panel():return pg.evaluate("document.getElementById('ms').innerText.replace(/\\n/g,' / ')")
    log('objetos:',[it(i) for i in range(7)])
    log('panel inicial:',panel())
    # notas -> misiones
    go(3.5,14.1);log('nota 0:',use());nap(.3);pg.evaluate("closeUI()");nap(.3);log('  panel:',panel()[:200])
    pg.keyboard.press('o');nap(.3);log('  panel plegado:',panel()[:120]);pg.keyboard.press('o');nap(.3)
    # 1) llave inglesa y generador
    log('1) llave inglesa:',take(3));go(11.2,8.8);log('   generador:',use());nap(.4);log('   gen',pg.evaluate("S.gen"),'reja escalera abierta',pg.evaluate("gates.find(g=>g.id=='esc').m.visible==false"))
    # física: lanzar la llave inglesa contra el piso y que quede quieta
    go(5,6.5);pg.evaluate("yaw=Math.PI/2;itDrop(hasIt('wrench'))");nap(.15);a=it(3);nap(2.5);c=it(3);log('   lanzada:',a,'->',c)
    log('   la retomo:',take(3))
    # tirar sobre una mesa (TABLE)
    tb=pg.evaluate("TABLE[0]");log('   mesa',tb);go(tb[0]+1.3,tb[1],.3);pg.evaluate("yaw=Math.PI/2;itDrop(hasIt('wrench'))");nap(3);log('   sobre la mesa?',it(3),'superficie',pg.evaluate(f"surfH18({tb[0]},{tb[1]},2)"));log('   la retomo:',take(3))
    # ruido: un enemigo cerca investiga
    e=pg.evaluate("(()=>{const e=S.en.find(q=>q.t=='basic');e.x=S.x+4;e.z=S.z;e.al=0;e.lure=null;e.vis=false;return [e.x,e.z]})()");pg.evaluate("yaw=-Math.PI/2;itDrop(hasIt('wrench'))");nap(1.2);log('   enemigo atraído por el ruido:',pg.evaluate("(e=>!!(e.lure||e.al>0))(S.en.find(q=>q.t=='basic'))"));log('   la retomo:',take(3))
    # 2) escalera a la gerencia
    go(1.5,4.5);log('2) escalera:',opt(),'->',use());nap(1);log('   en',pg.evaluate("[+S.x.toFixed(1),+S.z.toFixed(1),V18.cur,V18.g.visible]"))
    go(6.4,11.8);go(1.5,4.5);use();nap(1)
    # nota N1 en planta baja (oficinas)
    go(6.4,11.8);log('   nota N1:',use());pg.evaluate("closeUI()");nap(.3);log('   panel:',panel()[:300])
    go(1.5,4.5);use();nap(1)
    # 3) tarjeta y laboratorio
    log('3) tarjeta:',take(6));pg.evaluate("S.x=LABD18.rx;S.z=LABD18.rz");nap(.4);log('   lab:',opt(),'->',use());nap(1.5);log('   lab abierto',pg.evaluate("[S.lab,walls.indexOf(LABD18.rc)<0]"),'| tengo',held())
    pg.evaluate("S.x=VIALS18.x-.6;S.z=VIALS18.z");nap(.4);log('   muestras:',opt(),'->',use(),'| vida máx',pg.evaluate("S.mhp"))
    # 4) trampilla sin palanca
    go(76.6,10.6);log('4) trampilla:',opt())
    # caja fuerte con código equivocado y correcto
    pg.evaluate("S.x=SAFE18.x;S.z=SAFE18.z+.7");nap(.4);log('5) caja:',opt(),'->',use(),'| teclado',pg.evaluate("KP18.on"))
    pg.evaluate("kpKey('0');kpKey('0');kpKey('0');kpKey('0')");nap(.6);log('   código malo, abierta?',pg.evaluate("S.safe"))
    code=pg.evaluate("S.code");[pg.evaluate(f"kpKey('{c}')") for c in code];nap(.8);log('   código',code,'abierta?',pg.evaluate("S.safe"),'| llave roja',it(0))
    log('   tomo la roja:',take(0))
    # 6) sótano: válvulas y drenaje
    go(44,13.2);log('6) agua:',opt());go(44.2,16.6,1.2);log('   descarga eléctrica? vida',pg.evaluate("S.hp"))
    for i,(x,z) in enumerate(pg.evaluate("W18.VPTS")):go(x,z);log('   válvula',i,':',use())
    nap(.5);log('   drenaje',pg.evaluate("S.drain"));pg.evaluate("S.drain=.995");nap(.8);log('   seco',pg.evaluate("[S.drain,walls.indexOf(WATER18.rc)<0]"))
    log('   llave azul:',take(1));log('   palanca:',take(5))
    # 7) trampilla del archivo y ático
    go(76.6,10.6);log('7) trampilla:',use());nap(.4);log('   tablas',pg.evaluate("S.board"));go(76.6,10.6);log('   ',opt(),'->',use());nap(1);log('   en',pg.evaluate("[+S.x.toFixed(1),+S.z.toFixed(1),V18.cur]"))
    pg.evaluate("S.x=W18.WRITING[0];S.z=W18.WRITING[1]+.9");nap(.4);log('   pared:',opt(),'->',use());pg.evaluate("closeUI()")
    pg.evaluate("S.x=CHEST18.x;S.z=CHEST18.z-.8");nap(.4);log('   baúl:',opt(),'->',use());nap(.5);log('   dorada',it(2))
    log('   tomo la dorada (dejo la roja):',take(2),'roja en',it(0))
    # 8) puerta del patio: abrir los tres candados con viajes
    go(14.5,18.9);log('8) candado:',use(),pg.evaluate("S.pad.join('')"))
    t=it(0);pg.evaluate(f"S.x={t['x']};S.z={t['z']}");nap(.3);log('   roja:',take(0));go(14.5,18.9);log('   ',use(),pg.evaluate("S.pad.join('')"))
    t=it(1);log('   azul',t);near(t['x'],t['z']);log('   ',use());go(14.5,18.9);log('   ',use(),pg.evaluate("S.pad.join('')"))
    log('   cortacadenas:',take(4),'| tengo',held());go(14.5,18.9);log('   ',use(),'cadenas',pg.evaluate("S.chainCut"))
    go(17.05,18.6);log('   mecanismo:',use());nap(2.5);log('   abierta',pg.evaluate("S.open"))
    log('panel:',panel())
    # mapa por piso
    for x,z in [(73.6,4.2),(pg.evaluate("W18.AX")+3.2,3.6),(44,25)]:
        go(x,z,.3);pg.evaluate("openMap()");nap(.3);log('   mapa',x,z,pg.evaluate("[$('mapc').width,$('mapc').height]"));pg.evaluate("closeMap()")
    log('errores',errs[:10]);b.close()
