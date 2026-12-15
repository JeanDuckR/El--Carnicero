# Comprueba las optimizaciones de la v24 (src/v22/optim22.js y los arreglos de carga):
#  - los clones de las piezas de personajes dan exactamente la misma geometría que armarlas desde cero
#  - las matrices que calcula umw22 (solo lo visible) coinciden con las de three.js (toda la escena)
#  - el HUD sigue mostrando la pista al apretar E y no se atrasa más de 3 cuadros
#  - R.compile deja listos los programas: después de recorrer el mapa no aparecen programas nuevos
#  - sin errores de consola
# Uso: python pruebas/v22/optim.py
import os, json, time
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
G = RAIZ + '/dist/game_standalone.html'
fallos = []
def chk(nombre, ok, dato=''):
    print(('OK   ' if ok else 'FALLA'), nombre, dato)
    if not ok: fallos.append(nombre)

SEED = """
/* three.js gasta 4 Math.random() por cada geometría nueva (UUID) y no se puede cambiar (MathUtils está congelado), así que clonar altera la secuencia:
   por eso el azar de la prueba es constante y se compara todo lo demás exacto */
window.__seed=function(s){Math.random=function(){return .4137}};
window.__geo=function(g){const A=g.attributes,o={};for(const k of ['position','normal','color','skinIndex','skinWeight'])o[k]=Array.from(A[k].array);o.index=Array.from(g.index.array);return o};
window.__eq=function(a,b){for(const k in a){if(a[k].length!=b[k].length)return k+' largo';for(let i=0;i<a[k].length;i++)if(Math.abs(a[k][i]-b[k][i])>1e-6)return k+'['+i+']'}return ''};
"""
RECETAS = [
    ("mazo", "0x3a3a4a,0xff2222,{w:'mazo',skin:0xcdb89f}"),
    ("pistola (guardia)", "0x3a3a4a,0xff2222,{w:'pistola',skin:0xcdb89f}"),
    ("basic", "0xb8b0a0,0xff2222,{w:'basic',skin:0xcdb89f}"),
    ("cerdo", "0x2a4a7a,0x111111,{skin:0xe8a0a8,pants:0x2a4a7a}"),
    ("jefe", "0x2a3a5a,0x111111,{skin:0xe8a0a8,boss:1,cap:0x1a1a1a}"),
]
with sync_playwright() as p:
    b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--mute-audio'])
    pg = b.new_page(viewport={'width': 640, 'height': 360})
    errs = []
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.on('console', lambda m: errs.append(m.text[:300]) if m.type == 'error' else None)
    pg.goto('file:///' + G, wait_until='load', timeout=120000)
    pg.wait_for_selector('button[data-mm=play]', timeout=120000)
    ev = pg.evaluate
    ev(SEED)
    # --- 1. piezas clonadas = piezas nuevas
    ev("OPT24.cache=0;0")
    para = lambda args: ("(()=>{const r=%s;return r})()")
    for nombre, args in RECETAS:
        js = "(()=>{const mk=()=>{__seed(777);const g=person16(%s);scene.remove(g);return __geo(g.sk15.geometry)};" \
             "OPT24.cache=0;const A=mk();OPT24.cache=1;for(const k in CC24)CC24[k].clear();const B=mk();const h0=OPT24.hits;const C=mk();const h1=OPT24.hits;" \
             "return {ab:__eq(A,B),ac:__eq(A,C),hits:h1-h0,verts:A.position.length/3}})()" % args
        r = ev(js)
        chk('personaje %s: de cero = primera con caché = con aciertos' % nombre, r['ab'] == '' and r['ac'] == '' and r['hits'] > 0, r)
    chk('el clon de un torno conserva parameters (costura de la malla)', ev("(()=>{const g=lp16([[0,0],[.1,.1],[0,.2]],8);const c=lp16([[0,0],[.1,.1],[0,.2]],8);return !!(c.parameters&&c.parameters.points&&c.parameters.segments==8)})()"))
    # --- 2. empezar partida
    pg.click('button[data-mm=play]'); pg.click('button[data-mm="d:normal"]'); pg.wait_for_function("S.st=='play'", timeout=60000)
    ev("CN21.t=99;0"); pg.wait_for_function("!CN21.on", timeout=60000); pg.wait_for_timeout(1500)
    ev("S.hp=S.mhp=9999;S.inv=1e9;0")
    pg.wait_for_function("OPT24.compileMs>0", timeout=120000)   # el calentamiento de shaders espera 12 cuadros dibujados (en SwiftShader tarda)
    prog0 = ev("R.info.programs.length")
    chk('R.compile corrió (programas > 26)', ev("OPT24.progs")>26 and ev("OPT24.compileMs")>0, [prog0, ev("OPT24.compileMs")])
    # --- 3. matrices
    def matrices():
        return ev("""(()=>{
          const vis=[];(function w(o){if(!o.visible)return;vis.push(o);for(const c of o.children)w(c)})(scene);
          umw22(scene,false);const A=vis.map(o=>o.matrixWorld.elements.slice()),BI=vis.map(o=>o.isSkinnedMesh?o.bindMatrixInverse.elements.slice():null);
          scene.updateMatrixWorld(true);let mal=0,ej='';for(let i=0;i<vis.length;i++){const e=vis[i].matrixWorld.elements;for(let k=0;k<16;k++)if(Math.abs(e[k]-A[i][k])>1e-5){mal++;ej=ej||(vis[i].type+':'+(vis[i].name||'')+':'+k);break}}
          let sk=0,skmal=0;for(let i=0;i<vis.length;i++){const o=vis[i];if(o.isSkinnedMesh){sk++;const e=o.bindMatrixInverse.elements;for(let k=0;k<16;k++)if(Math.abs(e[k]-BI[i][k])>1e-5){skmal++;break}}}   /* three.js recalcula bindMatrixInverse en su updateMatrixWorld: si no, los personajes se dibujan corridos */
          mal+=skmal;if(skmal)ej=ej||'SkinnedMesh bindMatrixInverse';
          return {skinned:sk,visibles:vis.length,total:(()=>{let n=0;scene.traverse(()=>n++);return n})(),mal,ej}})()""")
    for (x, z) in [(3, 14.7), (15, 6.5), (25, 14), (12, 28), (60, 14)]:
        ev("S.x=%s;S.z=%s;keys.w=false;yaw+=1.3;0" % (x, z)); pg.wait_for_timeout(700)
        r = matrices()
        chk('matrices iguales a las de three.js en (%s, %s)' % (x, z), r['mal'] == 0 and r['visibles'] < r['total'], r)
    # una escena en movimiento: mover enemigos y volver a comparar
    ev("S.en.forEach((e,i)=>{e.x+=Math.sin(i)*.8;e.z+=Math.cos(i)*.8;e.m.position.set(e.x,0,e.z);e.m.rotation.y+=.7});0")
    r = matrices(); chk('matrices iguales después de mover a los enemigos', r['mal'] == 0, r)
    # --- 4. HUD: la pista que se ve es la que da nearInter()/nearEdible() (con 1 de cada 3 cuadros de retraso como mucho)
    esperado = """(()=>{const ni=nearInter(),ne=nearEdible();return (ni?K20('E')+ni.l+'<br>':'')+(ne?K20('F')+'Comer '+ne.label:'')})()"""
    hay = 0
    for (x, z) in [(3, 14.7), (6, 14.7), (9, 11), (20, 14.7), (3, 14.7)]:
        f0 = ev("R.info.render.frame"); ev("S.x=%s;S.z=%s;keys.w=false;0" % (x, z))
        pg.wait_for_function("R.info.render.frame>%d" % (f0 + 8), timeout=60000)   # el HUD se refresca 1 de cada 3 cuadros
        a1 = ev(esperado); a2 = ev("$('tip').innerHTML")
        if a1: hay += 1
        chk('la pista del HUD coincide con nearInter/nearEdible en (%s, %s)' % (x, z), a1 == a2, [a1, a2])
    chk('hubo al menos un sitio con pista', hay > 0)
    # --- 5. programas: ninguno nuevo recorriendo el mapa
    for (x, z) in [(3, 14.7), (15, 6.5), (25, 14), (12, 28), (6, 10), (60, 14), (75, 10), (90, 5), (20, 14.7), (22, 5)]:
        ev("S.x=%s;S.z=%s;yaw+=1;0" % (x, z)); pg.wait_for_timeout(450)
    prog1 = ev("R.info.programs.length")
    chk('no aparecen programas nuevos al recorrer el mapa', prog1 == prog0, [prog0, prog1])
    chk('sin errores de consola', not errs, errs[:3])
    print('\nFALLAS:', fallos or 'ninguna')
    b.close()
