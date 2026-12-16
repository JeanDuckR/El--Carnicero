/* v25c: la arena del Endless usa los modelos de la historia (v15): cajas de tablas con esquinas de metal, barriles con aros,
   canales de carne con cadena y gancho, vigas doble T, lámparas de pantalla, mesas de carnicero, huesos, cañerías con válvulas
   y sangre con textura (las mismas manchas y charcos que deja la historia). Antes eran cubos, cilindros, esferas y círculos planos.
   La arena no tiene las luces de la historia: los materiales se copian con brillo propio (emissiveMap = su textura) para que se vean.
   Todo termina unido por material en arMerge24 (endless24.js), así que dibujar la arena sigue costando pocas llamadas. */
const AM25=new Map();
function arM25(src,em,k){const id=src.uuid+'|'+em+'|'+(k||1);let m=AM25.get(id);if(m)return m;m=src.clone();m.emissive=new THREE.Color(em);m.emissiveMap=m.map||null;m.emissiveIntensity=k||1;m.fog=src.fog;AM25.set(id,m);return m}
const arMx25=(o,em,k)=>{o.traverse(q=>{if(q.isMesh&&q.material&&!Array.isArray(q.material))q.material=arM25(q.material,em,k)});return o};
/* caja de tablas de la historia (crateMesh), con su base en y */
function arCrate25(g,x,y,z,s,ry){const c=arMx25(crateMesh(s),0x56483a,1);c.position.set(x,y,z);c.rotation.y=ry||0;g.add(c);return c}
/* barril de la historia, un poco más grande para que tape como antes (radio 0,38 y alto 1,05) */
function arBarrel25(g,x,z){const seg=PERF?8:16,R=.29,col=[0x9a3a2a,0x3a6a8a,0x4a7a3a,0xaa9a40][Math.random()*4|0],o=new THREE.Group();
 const pts=PERF?[[0,.012],[R-.012,0],[R+.01,.06],[R+.02,.27],[R+.016,.45],[R+.02,.63],[R+.01,.84],[R-.012,.9],[0,.88]]:[[0,.012],[R-.012,0],[R+.008,.04],[R+.012,.25],[R+.024,.27],[R+.012,.29],[R+.016,.45],[R+.012,.61],[R+.024,.63],[R+.012,.65],[R+.008,.86],[R-.012,.9],[R-.025,.88],[0,.88]];
 o.add(new THREE.Mesh(lathe(pts,seg),arM25(barrelMat(col),0x5a4c46,1)));
 o.add(new THREE.Mesh(mergeGeos([new THREE.CylinderGeometry(.036,.036,.026,10).translate(.15,.89,.05),new THREE.CylinderGeometry(.022,.022,.02,8).translate(-.14,.888,-.08),new THREE.TorusGeometry(R-.012,.011,4,12).rotateX(Math.PI/2).translate(0,.886,0)]),arM25(RUSTM,0x6a5040,1)));
 o.position.set(x,0,z);o.scale.set(1.3,1.17,1.3);o.rotation.y=Math.random()*6.28;g.add(o);return o}
/* viga doble T del riel (como las de la sala de la historia) con soportes al techo */
function arRail25(g,cx,y,z,L,top){const G=[ibeam(L).translate(cx,y,z)];for(let x=cx-L/2+1;x<=cx+L/2-1;x+=4)G.push(new THREE.BoxGeometry(.04,top-y,.04).translate(x,(y+top)/2,z),new THREE.BoxGeometry(.16,.02,.12).translate(x,top-.01,z));
 g.add(new THREE.Mesh(mergeGeos(G),arM25(M15('steel'),0x4a4c50,1)))}
/* canal de carne colgado del gancho (mismo dibujo que meatHang de la historia): cadena con gancho, canal irregular y la punta del hueso.
   Va dentro del grupo del gancho, que se balancea */
function arMeat25(hk){const seg=PERF?6:10,s=1.18,c=-1.08;
 const pts=[[0,-.5],[.05,-.48],[.1,-.41],[.15,-.29],[.18,-.14],[.17,0],[.15,.12],[.17,.25],[.19,.35],[.16,.44],[.09,.5],[0,.52]],m=jitterGeo(lathe(pts,seg),.07,Math.random()*20);
 m.scale(.95*s,s,.62*s);m.rotateY(Math.random()*6.28);m.rotateZ((Math.random()-.5)*.06);m.translate(0,c,0);hk.add(new THREE.Mesh(m,arM25(MEATM,0x6a2424,1)));
 const top=c+.52*s;hk.add(new THREE.Mesh(mergeGeos([tube([[0,top-.02,0],[0,top+.14,0],[.05,top+.22,0],[0,top+.28,0],[-.04,top+.24,0]],.011,PERF?8:12,PERF?4:5),
  new THREE.CylinderGeometry(.008,.008,-top-.3,5).translate(0,(top+.3)/2-.02,0),new THREE.CylinderGeometry(.03,.03,.04,10).rotateX(Math.PI/2)]),arM25(M15('chain'),0x3a3836,1)));
 hk.add(new THREE.Mesh(new THREE.CylinderGeometry(.022,.022,.12,6).translate(0,c-.5*s-.03,0),arM25(M15('bone'),0x5a5248,1)))}
/* lámpara de pantalla metálica (la de la historia, más grande para el techo alto) con su luz */
function arLamp25(g,x,h,z,lm){const seg=PERF?8:12,k=2.3,y=h-.55,G=[],I=[];
 G.push(lathe([[.026,.2],[.04,.19],[.05,.15],[.08,.1],[.14,.05],[.21,.012],[.225,0],[.222,-.006]].map(p=>[p[0]*k,p[1]*k]),seg).translate(x,y,z),new THREE.TorusGeometry(.2*k,.012,4,seg).rotateX(Math.PI/2).translate(x,y-.08,z),
  new THREE.CylinderGeometry(.012,.012,h-y-.4,5).translate(x,(h+y+.4)/2,z),new THREE.CylinderGeometry(.06,.08,.1,10).translate(x,y+.48,z));
 for(let i=0;i<4;i++){const a=i*Math.PI/2+.4;G.push(new THREE.CylinderGeometry(.008,.008,.22,4).translate(x+Math.cos(a)*.2*k,y-.03,z+Math.sin(a)*.2*k))}
 I.push(lathe([[.03,.185],[.045,.145],[.075,.095],[.13,.046],[.2,.01]].map(p=>[p[0]*k,p[1]*k]),seg).translate(x,y-.01,z),new THREE.CircleGeometry(.2*k*.92,seg).rotateX(Math.PI/2).translate(x,y+.012,z));
 g.add(new THREE.Mesh(mergeGeos(G),arM25(M15('steel'),0x3a3c40,1)));g.add(new THREE.Mesh(mergeGeos(I),lm))}
/* sangre con las texturas de la historia (BTX: salpicaduras y arrastres; POOLTX: charcos), un poco brillante para que se vea mojada */
let BM25=null;function arBlood25(g){const{x0,z0,w,d}=AR24;
 if(!BM25){const mk=t=>new THREE.MeshStandardMaterial({map:t,transparent:true,depthWrite:false,roughness:.12,metalness:.1,polygonOffset:true,polygonOffsetFactor:-2,emissive:0x8a1010,emissiveMap:t,emissiveIntensity:.55});BM25=BTX.map(mk).concat([mk(POOLTX)])}
 const P=(m,x,z,sx,sz,r,y)=>{const p=new THREE.Mesh(new THREE.PlaneGeometry(1,1).rotateX(-Math.PI/2),m);p.position.set(x,y||.012,z);p.rotation.y=r;p.scale.set(sx,1,sz);g.add(p)};
 for(let i=0;i<16;i++){const s=.8+Math.random()*1.8;P(BM25[Math.random()*2|0],x0+3+Math.random()*(w-6),z0+3+Math.random()*(d-6),s,s,Math.random()*6.28)}
 for(let i=0;i<7;i++){const s=1+Math.random()*1.3;P(BM25[3],x0+3+Math.random()*(w-6),z0+3+Math.random()*(d-6),s,s,Math.random()*6.28,.014)}
 /* arrastres: de los portones hacia el centro, como si se hubieran llevado cuerpos */
 for(const[gx,gz]of[[x0+w/2,z0+3],[x0+w/2,z0+d-3],[x0+3,z0+d/2],[x0+w-3,z0+d/2]]){const a=Math.atan2(z0+d/2-gz,x0+w/2-gx);for(let j=0;j<2;j++){const t=1.8+j*2.2;P(BM25[2],gx+Math.cos(a)*t,gz+Math.sin(a)*t,2.6,.9,-a,.013)}}}
/* lo que la arena no tenía: mesas de carnicero, montones de huesos y cañerías con válvulas en dos muros */
function arExtra25(g,solid){const{x0,z0,w,d,h}=AR24,add=o=>{g.add(o);return o};
 const tb=(x,z)=>{const tg=new THREE.Group();const _s=window.solid;window.solid=(o)=>{tg.add(o)};try{table(0,0)}finally{window.solid=_s}arMx25(tg,0x505256,1);tg.position.set(x,0,z);add(tg);solid(x,z,1.25,.65,'t')};
 tb(x0+6.5,z0+1.3);tb(x0+29.5,z0+1.3);tb(x0+7,z0+d-1.3);
 for(const[px,pz]of[[3,22],[32,3],[24,33],[33,29]]){const tg=new THREE.Group();scene.add=function(o){tg.add(o);return this};try{bones(x0+px,z0+pz)}finally{delete scene.add}arMx25(tg,0x6a6258,1);add(tg)}
 const pipe=(L,r,y,off,col,axis)=>{const G=[],F=[],n=Math.floor(L/2.4);
  if(axis=='x'){const z=z0+off;G.push(new THREE.CylinderGeometry(r,r,L,PERF?6:10).rotateZ(Math.PI/2).translate(x0+w/2,y,z));for(let i=0;i<=n;i++){const x=x0+w/2-L/2+.6+i*(L-1.2)/n;F.push(new THREE.CylinderGeometry(r*1.55,r*1.55,.05,PERF?6:10).rotateZ(Math.PI/2).translate(x,y,z),new THREE.BoxGeometry(.04,.04,off-.4).translate(x,y,z0+.4+(off-.4)/2))}
   F.push(valve(x0+w*.3,y,z+r+.02,'z'))}
  else{const x=x0+w-off;G.push(new THREE.CylinderGeometry(r,r,L,PERF?6:10).rotateX(Math.PI/2).translate(x,y,z0+d/2));for(let i=0;i<=n;i++){const z=z0+d/2-L/2+.6+i*(L-1.2)/n;F.push(new THREE.CylinderGeometry(r*1.55,r*1.55,.05,PERF?6:10).rotateX(Math.PI/2).translate(x,y,z),new THREE.BoxGeometry(off-.4,.04,.04).translate(x0+w-.4-(off-.4)/2,y,z))}
   F.push(valve(x-r-.02,y,z0+d*.7,'x'))}
  add(new THREE.Mesh(mergeGeos(G),arM25(M15(col),0x3a403c,1)));add(new THREE.Mesh(mergeGeos(F),arM25(M15('steel'),0x3a3c40,1)))};
 pipe(w-1.2,.065,3.55,.8,'pipe','x');pipe(w-1.2,.04,3.36,1,'pipeR','x');pipe(d-1.2,.065,3.55,.8,'pipe','z')}
/* chorreón de sangre en una textura de pared: mancha arriba, hilo que se afina con ondas y gota al final */
function drip25(k,x,y,w,L,a){splat(k,x,y,w*1.6,a);k.fillStyle='rgba(98,6,6,'+a+')';k.beginPath();const n=14;
 for(let i=0;i<=n;i++){const t=i/n,ww=w*(1-t*.65)*(.85+Math.random()*.3);k.lineTo(x-ww/2+Math.sin(t*5+x)*1.5,y+t*L)}
 for(let i=n;i>=0;i--){const t=i/n,ww=w*(1-t*.65);k.lineTo(x+ww/2+Math.sin(t*5+x)*1.5,y+t*L)}k.fill();
 k.beginPath();k.ellipse(x+Math.sin(5+x)*1.5,y+L+w*.5,w*.55,w*.8,0,0,7);k.fill();blot(k,x,y+L*.3,w*2,'40,0,0',a*.35)}
