# Salto (Espacio y botón del celular), muebles bajos que no tapan golpes ni balas y muertos que no quedan metidos
# en las paredes (salto24.js). Uso: python pruebas/v22/salto.py [carpeta]
import os, sys
from playwright.sync_api import sync_playwright
sys.stdout.reconfigure(encoding='utf-8')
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
    pg.set_default_timeout(120000)
    errs = []
    pg.on('pageerror', lambda e: errs.append('pageerror: ' + str(e)))
    pg.on('console', lambda m: errs.append('console ' + m.type + ': ' + m.text) if m.type == 'error' else None)
    def ev(js): return pg.evaluate(js)
    pg.goto('file:///' + G); pg.wait_for_timeout(2500)
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:normal"]'); pg.wait_for_function("S.st=='play'", timeout=30000)
    pg.wait_for_timeout(600); ev("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000); pg.wait_for_timeout(300)
    ev("FX22.nolook=1;S.en=S.en.filter(e=>e.t!='jefe');S.en.forEach(e=>{e.x=200+Math.random()*9;e.z=200});S.hp=100;S.mhp=100;S.yard=1;S.bph=2;0")
    ev("window.mk=(x,z,t)=>{const e=mkEn(x,z,t||'basic');e.nid=NET.nidN++;e.al=0;S.en.push(e);NET.enMap.set(e.nid,e);return e};0")
    # --- salto con Espacio: sube, baja y no ataca
    ev("S.x=15;S.z=10;S.cd2=0;S.atk=0;window.__y0=null;0")
    pg.wait_for_timeout(400)
    ev("window.__cy0=cam.position.y;window.__mx=0;window.__cmx=0;window.__t=setInterval(()=>{__mx=Math.max(__mx,S.jy||0);__cmx=Math.max(__cmx,cam.position.y)},16);0")
    pg.keyboard.press(' ')
    pg.wait_for_function("S.jn24>=1", timeout=20000)
    pg.wait_for_function("__mx>.4", timeout=30000)
    pg.wait_for_function("S.jy===0&&!S.jv", timeout=60000)
    r = ev("(()=>{clearInterval(__t);return[S.jn24,+__mx.toFixed(3),S.cd2,S.atk,+(__cmx-__cy0).toFixed(3)]})()")
    chk('Espacio salta, sube ~0,55 m, vuelve al suelo y no ataca', r[0] == 1 and 0.5 < r[1] < 0.65 and r[2] == 0 and r[3] == 0, r)
    chk('la cámara sube con el salto', r[4] > 0.35, r[4])
    chk('no se puede saltar en el aire', ev("(()=>{S.jv=.03;S.jy=.3;const k=jump24();S.jv=0;S.jy=0;return k===false})()"))
    chk('ayuda dice "Espacio saltar"', ev("document.body.innerHTML.includes('Espacio saltar')"))
    chk('botón SALTAR existe y no se ve en PC', ev("(()=>{const b=$('bJ');return !!b&&getComputedStyle(b).display=='none'})()"))
    # --- muebles bajos: se busca uno en el mapa (sofá, banca o cama: alto ≤ 0,55) con espacio libre a un lado
    lowr = ev("""(()=>{for(const w of walls){const h=V18.surf.get(w);if(h==null||h>.5||h<.3||w[3]<.4||w[2]<.8)continue;const cx=w[0]+w[2]/2;
       for(const s of[-1,1]){const z=s<0?w[1]-.45:w[1]+w[3]+.45,z2=s<0?w[1]-1.2:w[1]+w[3]+1.2;if(!hit(cx,z,.32)&&!hit(cx,z2,.32))return[w[0],w[1],w[2],w[3],h,cx,z,s]}}return null})()""")
    chk('hay un mueble bajo para probar', lowr is not None, lowr)
    if lowr:
        x0, z0, w, d, h, cx, z, s = lowr
        dz = -s * 0.12
        ev(f"S.x={cx};S.z={z};S.jy=0;S.jv=0;0")
        blocked = ev(f"(()=>{{const z1=S.z;for(let i=0;i<6;i++)mv(S,0,{dz},.3);return Math.abs(S.z-z1)<.2}})()")
        chk('caminando, el mueble bajo frena', blocked, ev("S.z"))
        ok = ev(f"(()=>{{S.x={cx};S.z={z};S.jy=.56;S.jv=0;const z1=S.z;for(let i=0;i<6;i++)mv(S,0,{dz},.3);return Math.abs(S.z-z1)>.5}})()")
        chk('en el aire se pasa por encima', ok, ev("[S.z,S.jy]"))
        pg.wait_for_timeout(300); pg.wait_for_function("!S.jv", timeout=40000)
        land = ev(f"[+S.jy.toFixed(3),{h}]")
        chk('cae parado sobre el mueble', abs(land[0] - land[1]) < 0.01, land)
        ev(f"S.z={z};S.jy=0;S.jv=0;0")
    # --- vista, golpes y balas sobre muebles bajos (mesa) y no a través de un estante alto
    t = ev("""(()=>{for(const w of walls){const h=V18.surf.get(w);if(h==null||h>1.0||h<.6||w[3]>1.4||w[2]<1)continue;const cx=w[0]+w[2]/2,za=w[1]-.5,zb=w[1]+w[3]+.5;
       if(!hit(cx,za,.32)&&!hit(cx,zb,.32)&&zb-za<2.2)return[cx,za,zb,h]}return null})()""")
    chk('hay una mesa para probar', t is not None, t)
    if t:
        cx, za, zb, h = t
        chk('la mesa no tapa la vista', ev(f"los({cx},{za},{cx},{zb})===true"))
        ev(f"S.x={cx};S.z={za};window.E1=mk({cx},{zb});0")
        ev("meleeFrom(S.x,S.z,0,1,PW.cuchilla,1,NET.id);0")
        chk('golpe por encima de la mesa sí hiere', ev("E1.hp<WP.basic.hp"), ev("E1.hp"))
        chk('las balas pasan por encima de la mesa', ev(f"hitB24({cx},{(za+zb)/2})===false&&hit({cx},{(za+zb)/2},.02)===true"))
        ev("S.en=S.en.filter(e=>e!==E1);0")
    # las cercas de los corrales del patio también son bajas (se ve y se dispara por encima, pero no se cruzan caminando)
    chk('las cercas del patio son bajas', ev("lo24(),PPENS.every(r=>r.lo24&&V18.surf.get(r)==1)"))
    tall = ev("""(()=>{for(const w of walls){const h=V18.surf.get(w);if(h==null||h<1.8||h>2.5||w[3]>.7||w[2]<1.4)continue;const cx=w[0]+w[2]/2,za=w[1]-.5,zb=w[1]+w[3]+.5;
       if(!hit(cx,za,.32)&&!hit(cx,zb,.32))return[cx,za,zb]}return null})()""")
    if tall:
        chk('un estante alto sí tapa la vista', ev(f"los({tall[0]},{tall[1]},{tall[0]},{tall[2]})===false"), tall)
    chk('un muro tapa la vista', ev("los(15,34.2,15,38)===false"))
    # --- muertos junto a una pared: el cuerpo tendido queda fuera de los muros
    spots = ev("""(()=>{const L=[];for(let x=2;x<28&&L.length<8;x+=1.7)for(let z=1;z<19&&L.length<8;z+=1.3){if(hit(x,z,.35))continue;
       for(const[a,b]of[[0,-.75],[0,.75],[-.75,0],[.75,0]])if(hit(x+a,z+b,.08)&&!hit(x-a*1.6,z-b*1.6,.3)){L.push([x,z,Math.atan2(a,b)]);break}}return L})()""")
    chk('hay lugares junto a paredes', len(spots) >= 5, len(spots))
    ev("S.x=200;S.z=210;0")
    ev(f"window.__D=[];for(const[x,z,a]of {spots}){{const e=mk(x,z);e.m.rotation.y=a;e.m.position.set(x,0,z);e.awake=0;e.al=0;__D.push(e)}};0")
    pg.wait_for_timeout(500)
    # mueren mirando hacia la pared (el giro se fija justo antes de morir, igual que haría el juego)
    ev(f"(()=>{{const sp={spots};__D.forEach((e,i)=>{{e.x=sp[i][0];e.z=sp[i][1];e.m.position.set(e.x,0,e.z);e.m.rotation.y=sp[i][2];e.hp=0}});S.en=S.en.filter(e=>{{if(e.hp<=0){{die(e);return false}}return true}})}})();0")
    pg.wait_for_function("(S.dead||[]).filter(d=>__D.some(e=>e.m===d.m)).length>=__D.length&&(S.dead||[]).filter(d=>__D.some(e=>e.m===d.m)).every(d=>d.done21)", timeout=120000)
    res = ev("""(()=>{const v=new THREE.Vector3(),out=[];for(const d of S.dead.filter(d=>__D.some(e=>e.m===d.m))){d.m.updateMatrixWorld(true);
       const pts=[];for(const k of['head','body']){const o=d.m[k];if(!o)continue;o.getWorldPosition(v);pts.push([+v.x.toFixed(2),+v.z.toFixed(2),+v.y.toFixed(2),hit(v.x,v.z,.06,true)])}
       out.push([d.m.rotation.order,!!d.fix24,pts])}return out})()""")
    bad = [r for r in res if any(p[3] for p in r[2]) or r[0] != 'YXZ']
    chk('cuerpos tendidos fuera de las paredes', not bad and len(res) >= 5, bad or len(res))
    chk('cabezas en el suelo (cuerpo tendido)', all(p[2] < 0.6 for r in res for p in r[2] if len(p) > 2), [r[2] for r in res][:3])
    pg.screenshot(path=O + '/salto_muertos.png')
    errs2 = [e for e in errs if 'CONTEXT_LOST' not in e and 'GPU stall' not in e]
    chk('sin errores', not errs2, errs2[:5])
    b.close()
print('FALLAS:', fallos if fallos else 'ninguna')
