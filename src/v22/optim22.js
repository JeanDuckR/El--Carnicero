/* ===================== v24: optimización (carga, cuadros y tirones) =====================
   Va al final de todo (después de fisica22.js). Los arreglos de carga que viven en funciones de arriba (ruido de las
   texturas, mapas de relieve y rugosidad, audio) están en v12_final.html y v15.js; aquí van los que se pueden poner
   como envoltura:
   - Matrices: three.js recalculaba las matrices de TODA la escena en cada cuadro (unos 1800 objetos), también las de
     los enemigos lejanos que v7frame ya oculta. Ahora scene.autoUpdate=false y se actualiza solo lo que está visible
     (mismo cálculo que three.js, pero saltando las ramas ocultas). Bajó de ~0,8 ms a ~0,25 ms por cuadro.
   - Personajes: lp16/hand16/boot16/head16/pighead16 guardan su resultado (clonado cada vez) en vez de rehacer los
     mismos tornos y colores para cada enemigo: armar a los 27 enemigos (cada vez que empieza una partida) tarda menos.
   - HUD: la pista "[E] ..." (nearInter/nearEdible) se calcula 1 de cada 3 cuadros; al apretar E se vuelve a calcular.
   - Shaders: R.compile al cargar para que los programas estén listos antes de jugar (antes se compilaban al ver cada
     material por primera vez: tirones al entrar a una sala nueva). */
const OPT24={cache:1,hud:1,umw:1,compileMs:0,progs:0,hits:0};

/* ---- 1. matrices solo de lo visible ---- */
scene.autoUpdate=false;
function umw22(o,force){if(!o.visible)return;if(o.matrixAutoUpdate)o.updateMatrix();
 if(o.matrixWorldNeedsUpdate||force){if(o.parent===null)o.matrixWorld.copy(o.matrix);else o.matrixWorld.multiplyMatrices(o.parent.matrixWorld,o.matrix);o.matrixWorldNeedsUpdate=false;force=true;
  /* lo que three.js hace en su updateMatrixWorld y esta función se saltaba: sin esto los personajes con esqueleto se dibujan corridos (enemigos que "se teletransportan", sin reflejo en el espejo) */
  if(o.isSkinnedMesh){if(o.bindMode==='attached')o.bindMatrixInverse.copy(o.matrixWorld).invert();else o.bindMatrixInverse.copy(o.bindMatrix).invert()}else if(o.isCamera)o.matrixWorldInverse.copy(o.matrixWorld).invert()}
 const c=o.children;for(let i=0,n=c.length;i<n;i++)umw22(c[i],force)}
{const _rr=R.render;R.render=function(sc,c){if(sc===scene){if(OPT24.umw){if(!(F20.skip&&c===cam&&!R.getRenderTarget()&&!uiOpen))umw22(sc,false)}else sc.updateMatrixWorld()}
  const r=_rr.apply(this,arguments);if(OPT24.cm&&sc===scene&&R.info.render.frame>=OPT24.f0+12){OPT24.cm=0;compile24()}return r}}

/* ---- 2. personajes: piezas repetidas ---- */
const CC24={lp:new Map(),hand:new Map(),boot:new Map(),head:new Map(),pig:new Map()};
/* BufferGeometry.clone() de r128 no copia 'parameters' y disp16/seam16 los necesita (puntos y segmentos del torno para unir la costura) */
const cl24=g=>{const c=g.clone();if(g.parameters)c.parameters=g.parameters;return c};
const _lp16c=lp16;lp16=function(pts,seg,ps,pl,n){if(!OPT24.cache)return _lp16c(pts,seg,ps,pl,n);const k=JSON.stringify([pts,seg,ps,pl,n]),c=CC24.lp.get(k);if(c){OPT24.hits++;return cl24(c)}const g=_lp16c(pts,seg,ps,pl,n);CC24.lp.set(k,cl24(g));return g};
const _hand16c=hand16;hand16=function(side,pig,skin){if(!OPT24.cache)return _hand16c(side,pig,skin);const k=side+'|'+(pig?1:0)+'|'+skin,c=CC24.hand.get(k);if(c){OPT24.hits++;return c.map(cl24)}const G=_hand16c(side,pig,skin);CC24.hand.set(k,G.map(cl24));return G};
const _boot16c=boot16;boot16=function(colB,bare,skin){if(!OPT24.cache)return _boot16c(colB,bare,skin);const k=(colB&&colB.isColor?colB.getHex():colB)+'|'+(bare?1:0)+'|'+skin,c=CC24.boot.get(k);if(c){OPT24.hits++;return cl24(c)}const g=_boot16c(colB,bare,skin);CC24.boot.set(k,cl24(g));return g};
function head24(M,f,o){if(!OPT24.cache)return f(o);const k=JSON.stringify(o),c=M.get(k);if(c){OPT24.hits++;return{G:c.G.map(cl24),eyes:c.eyes&&c.eyes.map(cl24),small:c.small}}const r=f(o);M.set(k,{G:r.G.map(cl24),eyes:r.eyes&&r.eyes.map(cl24),small:r.small});return r}
const _head16c=head16;head16=function(o){return head24(CC24.head,_head16c,o)};
const _pighead16c=pighead16;pighead16=function(o){return head24(CC24.pig,_pighead16c,o)};

/* ---- 3. HUD: la pista de interacción se recalcula 1 de cada 3 cuadros ---- */
const HUD24={c:0,ni:null,ne:null};
{const _hud=hud;hud=function(){
  if(!OPT24.hud||S.st!='play'||paused){_hud();return}
  const a=nearInter,b=nearEdible;
  if(++HUD24.c%3){nearInter=()=>HUD24.ni;nearEdible=()=>HUD24.ne}
  else{nearInter=function(){return HUD24.ni=a()};nearEdible=function(){return HUD24.ne=b()}}
  try{_hud()}finally{nearInter=a;nearEdible=b}}}

/* ---- 4. shaders listos antes de jugar ---- */
/* Se compilan después de 12 cuadros dibujados de verdad: el navegador a veces pierde el contexto de WebGL un momento al cargar
   (y lo devuelve solo) y los programas compilados en ese momento salen rotos. Si el contexto vuelve, se arma otra vez. */
function compile24(){try{if(R.getContext().isContextLost()){OPT24.cm=1;OPT24.f0=R.info.render.frame;return}const t=performance.now();R.compile(scene,cam);OPT24.compileMs=performance.now()-t;OPT24.progs=R.info.programs?R.info.programs.length:0}catch(e){console.warn(e)}}
OPT24.cm=/[?&]nocompile/.test(location.search)?0:1;OPT24.f0=0;
R.domElement.addEventListener('webglcontextrestored',()=>{OPT24.cm=/[?&]nocompile/.test(location.search)?0:1;OPT24.f0=R.info.render.frame});
