import os, sys
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
O = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('sin') else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader'])
    pg = b.new_page(viewport={'width': 1280, 'height': 640})
    msgs = []; pg.on('console', lambda m: msgs.append(m.type + ': ' + m.text[:300]) if m.type in ('warning', 'error') and 'AudioContext' not in m.text else None)
    errs = []; pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:normal"]')
    pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(700)
    print('cine', pg.evaluate("[CN21.on,CN21.kind,document.body.className,document.body.classList.contains('cine22'),getComputedStyle(document.getElementById('gr22')).opacity]"))
    pg.screenshot(path=O + '/v0_cine.png')
    pg.evaluate("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000)
    tipos = ['basic', 'navaja', 'club', 'cuchillo', 'mazo', 'pistola', 'escopeta', 'traje']
    pg.evaluate("""(T=>{cfg.scare21=false;S.inv=1e9;S.hp=S.mhp=9999;const used=new Set();
      S.en.forEach(e=>{e.x=200;e.z=200});
      T.forEach((t,i)=>{let e=S.en.find(q=>q.t==t&&!used.has(q));if(!e)return;used.add(e);e.x=22.6+i*.95;e.z=2.2;e.stun=1e9;e.al=0;e.m.rotation.y=0;e.m.position.set(e.x,0,e.z)});
      S.x=26;S.z=4.9;yaw=0;pitch=-.08})(%s);0""" % str(tipos))
    pg.wait_for_timeout(1500); pg.screenshot(path=O + '/v1_mareo.png')
    print('mareo', pg.evaluate("S.en.filter(e=>e.x<40&&e.x>20).map(e=>e.t+':'+(e.m._dz22||0).toFixed(2)+'/'+e.m.head.rotation.x.toFixed(2)).join(' ')"))
    pg.evaluate("S.en.filter(e=>e.x<40&&e.x>20).forEach(e=>{e.stun=0;e.al=0});0")
    print('golpe', pg.evaluate("""(async()=>{const e=S.en.find(q=>q.t=='cuchillo');let mx=0,mn=9;e.hp-=.5;for(let i=0;i<30;i++){await new Promise(r=>setTimeout(r,16));mx=Math.max(mx,e.fb22||0);mn=Math.min(mn,e.m.body.rotation.x)}return [mx,+mn.toFixed(2)]})()"""))
    pg.evaluate("(e=>{e.hp-=.3})(S.en.find(q=>q.t=='cuchillo'));0"); pg.wait_for_timeout(60); pg.screenshot(path=O + '/v2_golpe.png')
    print('parpadeo', pg.evaluate("(()=>{let n=0,c=0;for(const e of S.en)if(e.m&&e.m.eyes){n++;if(e.m.eyes.cy22!=null)c++}return n+' con ojos, '+c+' listos'})()"))
    pg.evaluate("(e=>{e.al=150;e.stun=29;e.m.rotation.y=0;S.x=e.x+3;S.z=e.z+1.2;yaw=Math.atan2(-(e.x-S.x),-(e.z-S.z));pitch=0})(S.en.find(q=>q.t=='club'));0")
    pg.wait_for_timeout(450); pg.evaluate("(e=>{e.stun=29;e.al=150})(S.en.find(q=>q.t=='club'));0"); pg.wait_for_timeout(450)
    print('mirada', pg.evaluate("(e=>[(e.m._hy22||0).toFixed(2),e.m.head.rotation.y.toFixed(2),(e.m._dz22||0).toFixed(2)])(S.en.find(q=>q.t=='club'))"))
    pg.screenshot(path=O + '/v3_mirada.png')
    print('consola', msgs[:6]); print('errores', errs[:5])
    b.close()
