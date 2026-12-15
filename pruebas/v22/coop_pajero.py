import subprocess, time, os, sys, shutil
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
W = RAIZ + '/'
O = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('sin') else RAIZ + '/dist/capturas_v22'
os.makedirs(O, exist_ok=True)
shutil.copy(W + 'dist/game_standalone.html', W + 'server/index.html')
srv = subprocess.Popen(['node', 'server.js'], cwd=W + 'server', env=dict(os.environ, PORT='8098'), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
time.sleep(1.2); errs = {}
def log(*a): print(*a, flush=True)
try:
    with sync_playwright() as p:
        b = p.chromium.launch(channel='msedge', args=['--use-gl=swiftshader', '--mute-audio'])
        def mk(k, pj):
            ctx = b.new_context(viewport={'width': 800, 'height': 450}); errs[k] = []
            ctx.add_init_script("window.AudioContext=undefined;window.webkitAudioContext=undefined;")
            ctx.add_init_script("try{localStorage.setItem('mat3d',JSON.stringify({res:.5,fps:30,autores:false,shadows:false}))}catch(e){}")
            ctx.add_init_script("try{localStorage.setItem('carnicero_logros22',JSON.stringify(%s))}catch(e){}" % ('{"u":{"pajero":1},"st":{},"pj":1}' if pj else '{"u":{},"st":{}}'))
            pg = ctx.new_page(); pg.on('pageerror', lambda e, k=k: errs[k].append('PAGEERROR ' + str(e)))
            pg.goto('http://localhost:8098/', wait_until='load', timeout=120000); pg.wait_for_function("typeof NET!=='undefined'", timeout=120000); return pg
        f = mk('host', True); f.click('button[data-mm=coop]'); f.fill('#nName', 'Javi'); f.click('button[data-co=create]'); f.wait_for_function("NET.role=='host'", timeout=15000); code = f.evaluate("NET.code")
        a = mk('cli', False); a.click('button[data-mm=coop]'); a.fill('#nName', 'Vale'); a.fill('#nCode', code); a.click('button[data-co=join]'); a.wait_for_function("NET.role=='client'", timeout=15000)
        f.click('button[data-co=start]'); a.wait_for_function("S.st=='play'", timeout=30000); f.wait_for_function("S.st=='play'", timeout=30000)
        for pg in (f, a):
            pg.evaluate("if(CN21.on)CN21.t=99;0")
        a.wait_for_function("!CN21.on", timeout=60000); f.wait_for_function("!CN21.on", timeout=60000)
        f.evaluate("R.render=function(){};S.en.forEach(e=>{e.x=200;e.z=200});S.inv=1e9;S.x=12;S.z=6.5;yaw=0;0")
        a.evaluate("S.inv=0;S.x=12;S.z=9.6;yaw=0;pitch=.05;0")
        a.wait_for_timeout(3500)
        log('cliente ve al anfitrión pajero:', a.evaluate("(h=>[!!h.pj22,!!(h.av&&h.av.pjT22)])(NET.P.get(NET.hostId))"))
        log('anfitrión ve al cliente:', f.evaluate("[...NET.P.values()].map(p=>[p.n,!!p.pj22,!!(p.av&&p.av.pjT22)])"))
        log('vida anfitrión (pajero) / cliente:', f.evaluate("[S.hp,S.mhp]"), a.evaluate("[S.hp,S.mhp]"))
        a.screenshot(path=O + '/coop_etiqueta.png')
        # el cliente en modo pajero recibe más daño (el anfitrión también es pajero: no se duplica)
        a.evaluate("LG22.d.pj=1;S.inv=0;window._h0=S.hp;hurt(10);0")
        log('daño 10 al cliente pajero con anfitrión pajero:', a.evaluate("_h0-S.hp"))
        f.evaluate("LG22.d.pj=0;0"); a.wait_for_timeout(2500)
        log('anfitrión deja de ser pajero -> etiqueta:', a.evaluate("(h=>[!!h.pj22,!!(h.av&&h.av.pjT22)])(NET.P.get(NET.hostId))"))
        a.evaluate("S.inv=0;window._h0=S.hp;hurt(10);0")
        log('daño 10 al cliente pajero con anfitrión normal:', a.evaluate("_h0-S.hp"))
        log('anfitrión ve al cliente pajero:', f.evaluate("[...NET.P.values()].map(p=>[p.n,!!p.pj22,!!(p.av&&p.av.pjT22)])"))
        b.close()
finally:
    srv.terminate(); srv.communicate(timeout=5)
    os.remove(W + 'server/index.html')
    for k, v in errs.items(): log('errores', k, len(v), v[:3])
