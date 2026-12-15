/* ===================== v18: objetos con física (estilo Granny) y mecanismos nuevos ===================== */
const ITD18=[['key','roja',0xd03030,'safe'],['key','azul',0x3070e0,'azul'],['key','dorada',0xe0b020,'chest'],['wrench','llave inglesa',0xb8bcc4,'wrench'],['cutter','cortacadenas',0xc83a20,'cutter'],['crowbar','palanca',0x8a1a14,'crowbar'],['card','tarjeta del laboratorio',0x30a0c0,'card']];
const KSLOT18=k=>k=='key'||k=='card';
itName=function(t){return t.k=='key'?'la llave '+t.n:t.k=='wrench'?'la llave inglesa':t.k=='cutter'?'el cortacadenas':t.k=='crowbar'?'la palanca':'la tarjeta del laboratorio'};
const _itGeo18=itGeo;itGeo=function(k,col){
 if(k=='crowbar'){const G=[],c=tube([[0,0,-.32],[0,0,.2],[0,.02,.27],[0,.06,.3]],.014,14,6);G.push(c);G.push(new THREE.BoxGeometry(.05,.012,.06).rotateX(-.5).translate(0,.075,.33));G.push(new THREE.BoxGeometry(.035,.01,.05).rotateX(.4).translate(0,-.005,-.35));return{G,S:[],m:new THREE.MeshStandardMaterial({color:col,metalness:.6,roughness:.45})}}
 if(k=='card'){const G=[new THREE.BoxGeometry(.13,.006,.085)],S2=[new THREE.BoxGeometry(.13,.007,.016).translate(0,0,.02),new THREE.BoxGeometry(.022,.007,.018).translate(-.035,0,-.012)];return{G,S:S2,m:new THREE.MeshStandardMaterial({color:0xe8e8e0,roughness:.5,emissive:0x101010}),sm:new THREE.MeshStandardMaterial({color:col,emissive:col,emissiveIntensity:.5,roughness:.4})}}
 return _itGeo18(k,col)};
itMesh=function(t){const g=new THREE.Group(),d=itGeo(t.k,t.col),inner=new THREE.Group();inner.add(new THREE.Mesh(mergeGeos(d.G),d.m));if(d.S.length)inner.add(new THREE.Mesh(mergeGeos(d.S),d.sm||d.m));
 if(t.k!='crowbar'&&t.k!='card')inner.rotation.x=-Math.PI/2;g.add(inner);g.inner=inner;
 const gl=new THREE.Sprite(new THREE.SpriteMaterial({map:SPT,color:t.col,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,opacity:.3}));gl.scale.setScalar(.34);gl.position.y=.04;g.add(gl);g.gl=gl;g.userData.dyn=1;scene.add(g);return g};
/* reparto por partida: cada objeto cae en uno de sus lugares posibles (solo anfitrión / un jugador) */
itReset=function(){ITM.forEach(t=>t.m&&scene.remove(t.m));ITM=ITD18.map((d,i)=>{const t={i,k:d[0],n:d[1],col:d[2],sp:d[3],x:0,y:0,z:0,vx:0,vy:0,vz:0,h:-1,ts:0,m:null,rest:1,ry:Math.random()*6.28,spin:0,seen:0,rx:0,rz:0};
  if(d[3]=='safe'||d[3]=='chest'){t.h=-3;t.x=d[3]=='safe'?SAFE18.x:CHEST18.x;t.z=d[3]=='safe'?SAFE18.iz:CHEST18.z}else{const L=W18.SPOTS[d[3]],p=L[Math.random()*L.length|0];t.x=p[0]+rnd(-.08,.08);t.z=p[1]+rnd(-.08,.08);t.y=surfH18(t.x,t.z,p[2]+.05)}t.rx=t.x;t.rz=t.z;return t});
 ITM.forEach(t=>t.m=itMesh(t));itVis()};
itVis=function(){for(const t of ITM){if(!t.m)continue;t.m.visible=t.h===-1}hbRender()};
function itRelease18(t,x,z,y,vx,vy,vz){t.h=-1;t.x=x;t.z=z;t.y=y;t.vx=vx||0;t.vy=vy||0;t.vz=vz||0;t.rest=!(vx||vy||vz);t.spin=t.rest?0:rnd(-.25,.25);t.rx=x;t.rz=z;t.seen=1}
itPickH=function(i,pid){const t=ITM[i];if(!t||t.h!==-1)return null;let sw=null;
 if(KSLOT18(t.k)){const o=ITM.find(q=>q.h===pid&&KSLOT18(q.k));if(o){itRelease18(o,t.x,t.z,t.y+.05,rnd(-.02,.02),.02,rnd(-.02,.02));sw=o}}
 else{const tl=ITM.filter(q=>q.h===pid&&!KSLOT18(q.k)).sort((a,b)=>a.ts-b.ts);if(tl.length>=2){const o=tl[0];itRelease18(o,t.x,t.z,t.y+.05,rnd(-.02,.02),.02,rnd(-.02,.02));sw=o}}
 t.h=pid;t.ts=++itTS;t.rest=1;itVis();return sw||t};
/* lanzar: sale hacia adelante desde la altura del pecho y rebota */
function itThrowH(t,pid,px,pz,fx,fz){if(!t||t.h!==pid)return;let x=px+fx*.35,z=pz+fz*.35;if(hit(x,z,.08)){x=px;z=pz}const f=Math.hypot(fx,fz)||1;itRelease18(t,x,z,1.05,fx/f*.085,.034,fz/f*.085);itVis()}
itDropH=function(i,pid,x,z){const t=ITM[i];if(t&&t.h===pid){itRelease18(t,x,z,.6,0,.01,0);itVis()}};
itDrop=function(t){if(!t)return;const[fx,fz]=fwd();if(NET.role=='client'){netSend({t:'a',k:'it',o:'drop',it:t.i,x:nr2(S.x),z:nr2(S.z),fx:nr2(fx),fz:nr2(fz)});return}itThrowH(t,LID(),S.x,S.z,fx,fz);say('Lanzaste '+itName(t)+'. Hace ruido al caer.',160)};
itPick=function(t){if(NET.role=='client'){netSend({t:'a',k:'it',o:'pick',it:t.i});return}const r=itPickH(t.i,LID());if(!r)return;snd(900,.12,.07);
 say(r!==t?'Tomas '+itName(t)+' y dejas '+itName(r)+'.':t.k=='key'?'Tomaste la llave '+t.n+'. Abre un candado de la puerta del patio. (T para lanzarla)':t.k=='wrench'?'Tomaste la llave inglesa: arranca el generador y gira válvulas.':t.k=='cutter'?'Tomaste el cortacadenas: corta las cadenas de la puerta del patio.':t.k=='crowbar'?'Tomaste la palanca: arranca tablas y fuerza cerraduras.':'Tomaste la tarjeta del laboratorio.',320)};
/* T: lanza la llave; si no tienes, la herramienta más nueva */
addEventListener('keydown',e=>{if(paused||S.st!='play'||e.repeat)return;if(e.key.toLowerCase()=='t'){if(hasIt('key'))return;const m=mine();const t=m.find(q=>q.k=='card')||m.filter(q=>!KSLOT18(q.k)).sort((a,b)=>b.ts-a.ts)[0];if(t)itDrop(t)}});
hasIt=function(k,n){const id=LID();return ITM.find(t=>t.h===id&&t.k==k&&(n==null||t.n==n))};
/* ---------- física ---------- */
const IG18=.0034;
function itWallAt(x,z,y,r){for(const w of walls){if(x+r>w[0]&&x-r<w[0]+w[2]&&z+r>w[1]&&z-r<w[1]+w[3]){const h=V18.surf.get(w);if(h==null||h>y-.02)return true}}if(!S.open&&x+r>door[0]&&x-r<door[0]+door[2]&&z+r>door[1]&&z-r<door[1]+door[3])return true;return false}
function itPhys18(){if(NET.role=='client')return;for(const t of ITM){if(t.h!==-1||t.rest)continue;
 t.vy-=IG18;const nx=t.x+t.vx;if(itWallAt(nx,t.z,t.y,.05)){t.vx=-t.vx*.35;itClink18(t,Math.abs(t.vx)*2)}else t.x=nx;const nz=t.z+t.vz;if(itWallAt(t.x,nz,t.y,.05)){t.vz=-t.vz*.35;itClink18(t,Math.abs(t.vz)*2)}else t.z=nz;
 t.y+=t.vy;const fl=surfH18(t.x,t.z,t.y+.02);if(t.y<=fl){t.y=fl;if(t.vy<-.025){const v=-t.vy;t.vy=v*.32;t.vx*=.6;t.vz*=.6;t.spin*=.5;itClink18(t,v*14);itNoise18(t.x,t.z,t.k=='key'||t.k=='card'?6.5:9,v)}else{t.vy=0;t.vx*=.72;t.vz*=.72;t.spin*=.7;if(Math.abs(t.vx)+Math.abs(t.vz)<.0015){t.rest=1;t.vx=t.vz=0}}}
 t.ry+=t.spin}}
/* el ruido de un objeto al caer atrae a los enemigos cercanos */
function itNoise18(x,z,r,v){if(NET.role=='client'||v<.03)return;r*=Math.min(1.2,.6+v*8);for(const e of S.en){if(e.hp<=0||e.t=='jefe'||e.t=='traje'||e.t=='trajep'||e.t=='escritor'||e.t=='lider')continue;const d=Math.hypot(e.x-x,e.z-z);if(d>r)continue;if(d<r*.55||los(e.x,e.z,x,z)){if(!(e.al>0)){e.lure={x:x+rnd(-.3,.3),z:z+rnd(-.3,.3),t:260};e.heard=1}}}}
let _clk18=0;
function itClink18(t,v){if(!AC||v<.06)return;const now=AC.currentTime;if(now-_clk18<.05)return;_clk18=now;const d=Math.hypot(t.x-S.x,t.z-S.z),vol=Math.min(1,v)*Math.max(0,1-d/16)*.5;if(vol<.01)return;
 const heavy=t.k!='key'&&t.k!='card',g=AC.createGain();g.connect(bs.sfx);g.gain.setValueAtTime(vol,now);g.gain.exponentialRampToValueAtTime(.001,now+(heavy?.35:.22));
 const F=heavy?[420,1130,2470]:[2300,3720,5180];F.forEach((f,i)=>{const o=AC.createOscillator();o.type=i?'sine':'triangle';o.frequency.value=f*(.96+Math.random()*.08);const og=AC.createGain();og.gain.value=[.6,.35,.2][i];o.connect(og);og.connect(g);o.start(now);o.stop(now+.4)});
 if(heavy){const n=AC.createBufferSource();n.buffer=noise();const lp=AC.createBiquadFilter();lp.type='lowpass';lp.frequency.value=300;const ng=AC.createGain();ng.gain.setValueAtTime(vol*1.2,now);ng.gain.exponentialRampToValueAtTime(.001,now+.12);n.connect(lp);lp.connect(ng);ng.connect(bs.sfx);n.start(now);n.stop(now+.15)}}
/* golpear objetos con el arma los empuja */
const _atk18=atk;atk=function(){const a0=S.atk;_atk18();if(NET.role=='client'||!(S.atk>a0))return;const[fx,fz]=fwd();for(const t of ITM){if(t.h!==-1)continue;const dx=t.x-S.x,dz=t.z-S.z,d=Math.hypot(dx,dz);if(d<1.6&&d>.05&&(dx*fx+dz*fz)/d>.45&&t.y<1.3){t.vx+=fx*.07+rnd(-.01,.01);t.vz+=fz*.07+rnd(-.01,.01);t.vy=.035;t.rest=0;t.spin=rnd(-.3,.3)}}};
/* dibujo cuadro a cuadro: posición suave, acostados, girando en el aire */
function itDraw18(){const now=performance.now()/1000;for(const t of ITM){if(!t.m||t.h!==-1)continue;if(NET.role=='client'){t.rx+=(t.x-t.rx)*.35;t.rz+=(t.z-t.rz)*.35;t.ry2=t.ry2==null?t.y:t.ry2+(t.y-t.ry2)*.35}else{t.rx=t.x;t.rz=t.z;t.ry2=t.y}
 t.m.position.set(t.rx,t.ry2+.02,t.rz);t.m.rotation.set(0,t.ry,0);if(!t.rest&&t.m.inner){t.m.inner.rotation.z=Math.sin(now*14+t.i)*.5}else if(t.m.inner)t.m.inner.rotation.z=0;
 if(t.m.gl)t.m.gl.material.opacity=.18+.14*Math.sin(now*2.2+t.i)}}
/* ---------- estado por partida de los mecanismos nuevos ---------- */
function mech18Reset(){srf18('safe',.9);srf18('chest',.7);S.safe=0;S.chest=0;S.board=0;S.lab=0;S.fiebre=0;S.valv=0;S.drain=0;S.codeSeen=0;S.code=String(1000+(Math.random()*9000|0));S.zap18=0;
 SAFE18.g.rotation.y=0;SAFE18.op=0;SAFE18.lt.material.color.set(0xff2010);CHEST18.g.rotation.x=0;CHEST18.op=0;CHEST18.pad.visible=true;CHEST18.pad.position.y=CHEST18.py;CHEST18.fall=0;
 HATCH18.B.visible=true;HATCH18.L.visible=false;HATCH18.t=0;LABD18.m.position.x=LABD18.x0;LABD18.op=0;LABD18.lt.material.color.set(0xff2010);setRect(LABD18.rc,true);
 VIALS18.mat.color.set(0x5aff6a);VIALS18.m.visible=true;VIALS18.gl.visible=true;VALV18.forEach(v=>{v.t=0;v.w.rotation.z=0;v.lt.material.color.set(0xff2010)});WATER18.m.visible=true;WATER18.m.position.y=.32;setRect(WATER18.rc,true);PUMP18.lt.material.color.set(0xff2010);
 writing18(S.code)}
const _init18=init;init=function(){_init18();mech18Reset();V18.cur=null};
/* acciones (anfitrión o un jugador) */
function safeH(code){if(S.safe||String(code)!==S.code)return false;S.safe=1;safeFx18();const t=ITM[0];if(t&&t.h===-3)itRelease18(t,SAFE18.x+rnd(-.1,.1),SAFE18.iz+.05,.45);itVis();return true}
function safeFx18(){SAFE18.op=1;srf18('safe',.45);SAFE18.lt.material.color.set(0x30ff40);snd(1400,.08,.05);setTimeout(()=>snd(600,.25,.07),120)}
function chestH(pid){if(S.chest||!heldBy(pid,'crowbar'))return false;S.chest=1;chestFx18();const t=ITM[2];if(t&&t.h===-3)itRelease18(t,CHEST18.x,CHEST18.z,.53);itVis();return true}
function chestFx18(){CHEST18.op=1;CHEST18.fall=1;srf18('chest',.53);woodCrack18(CHEST18.x,CHEST18.z)}
function boardH(pid){if(S.board||!heldBy(pid,'crowbar'))return false;S.board=1;boardFx18();return true}
function boardFx18(){HATCH18.B.visible=false;HATCH18.L.visible=true;HATCH18.t=1;woodCrack18(76.6,10.9);try{FX15.puff(76.6,10.9,6)}catch(e){}}
function labH(pid){const c=heldBy(pid,'card');if(S.lab||!c)return false;c.h=-2;S.lab=1;labFx18();itVis();return true}
function labFx18(){LABD18.op=1;LABD18.lt.material.color.set(0x30ff40);setRect(LABD18.rc,false);snd(1800,.06,.04);setTimeout(()=>snd(240,.6,.06),100)}
function vialH(me){if(S.fiebre||!S.lab)return false;S.fiebre=1;vialFx18();if(me)vialGift18();return true}
function vialGift18(){S.mhp+=20;S.hp=S.mhp}
function vialFx18(){VIALS18.mat.color.set(0x0a1a0a);VIALS18.gl.visible=false;try{FX15.spark(VIALS18.x+.3,1.2,VIALS18.z,PERF?8:18,1.2)}catch(e){}for(let i=0;i<6;i++)setTimeout(()=>{snd(2400+Math.random()*1500,.06,.04)},i*60);
 const g=new THREE.Mesh(new THREE.CircleGeometry(.9,16).rotateX(-Math.PI/2),new THREE.MeshBasicMaterial({color:0x2a8a3a,transparent:true,opacity:.55,depthWrite:false}));g.position.set(VIALS18.x,.008,VIALS18.z);V18.g.add(g);S.vpool18=g}
function valveH(i,pid){if(S.valv&(1<<i)||!heldBy(pid,'wrench'))return false;S.valv|=1<<i;valveFx18(i);return true}
function valveFx18(i){const v=VALV18[i];v.t=1;v.lt.material.color.set(0x30ff40);snd(110,.5,.06)}
function woodCrack18(x,z){if(!AC)return;for(let i=0;i<4;i++)setTimeout(()=>{snd(160+Math.random()*120,.08,.08);snd(900+Math.random()*400,.04,.03)},i*90)}
/* superficie interior al abrir la caja o el baúl */
function srf18(t,h){const L=t=='safe'?W18.GF:W18.AF,f=L.find(q=>q[0]==t);if(!f)return;for(const[rc]of V18.surf)if(Math.abs(rc[0]-f[1])<.01&&Math.abs(rc[1]-f[2])<.01&&Math.abs(rc[2]-f[3])<.01){V18.surf.set(rc,h);break}}
/* ---------- teclado de la caja fuerte ---------- */
const KP18={on:false,v:''};
function kpHTML(){const d=KP18.v.padEnd(4,'·');return'<div class="paper" style="max-width:300px;text-align:center"><h3>Caja fuerte</h3><p style="font:bold 34px monospace;letter-spacing:10px;background:#1a1a14;color:#7aff7a;padding:6px;margin:6px 0">'+d+'</p><div style="display:grid;grid-template-columns:repeat(3,64px);gap:6px;justify-content:center">'+[1,2,3,4,5,6,7,8,9,'C',0,'OK'].map(k=>'<button data-k18="'+k+'" style="height:48px;font-size:18px">'+k+'</button>').join('')+'</div><p class="hint">Teclea los 4 números (también con el teclado).</p><div style="text-align:center"><button class="go" data-x="1">Cerrar</button></div></div>'}
function kpOpen(){KP18.on=true;KP18.v='';openUI(kpHTML())}
function kpKey(k){if(k=='C'){KP18.v='';}else if(k=='OK'){kpTry();return}else if(KP18.v.length<4){KP18.v+=k;snd(1200,.04,.03)}UI.innerHTML=kpHTML();if(KP18.v.length==4)setTimeout(()=>{if(KP18.on&&KP18.v.length==4)kpTry()},250)}
function kpTry(){const v=KP18.v;if(v===S.code){KP18.on=false;closeUI();if(NET.role=='client')netSend({t:'a',k:'it',o:'safe',c:v});else safeH(v);say('Clic. La caja fuerte se abre.',260)}else{snd(140,.35,.08);KP18.v='';UI.innerHTML=kpHTML();const p=UI.querySelector('p');if(p)p.style.color='#ff5a4a'}}
UI.addEventListener('click',e=>{const k=e.target&&e.target.dataset&&e.target.dataset.k18;if(k!=null){e.stopPropagation();kpKey(k)}});
addEventListener('keydown',e=>{if(!KP18.on||!uiOpen)return;if(e.key>='0'&&e.key<='9')kpKey(e.key);else if(e.key=='Enter')kpKey('OK');else if(e.key=='Backspace')kpKey('C')});
const _cui18=closeUI;closeUI=function(){KP18.on=false;_cui18()};
function wallRead18(){S.codeSeen=1;openUI('<div class="paper" style="background:#3a2a20;color:#e8d8c8"><h3>Escrito en la pared</h3><p style="font-style:italic">"'+castTxt('Soy {D}. Soy {D}. Soy {D}.')+' Lo repito para no olvidarlo, como dicen que pasa con el agua.<br><br>Desde la rejilla vi al gerente abrir su caja de hierro. Movía los labios mientras giraba la perilla:</p><p style="font:bold 40px Georgia;color:#c22;text-align:center;letter-spacing:12px">'+S.code+'</p><p style="font-style:italic">Ahí guardó la llave roja. Yo me quedé con la dorada. Está en mi baúl y no se la voy a dar a nadie."</p><div style="text-align:center"><button class="go" data-x="1">Cerrar</button></div></div>')}
/* ---------- escaleras ---------- */
function stairGo18(s,m){const ox=S.x,oz=S.z;tp(s.tx,s.tz,m);setTimeout(()=>{yaw=s.yaw;if(NET.role!='client')(S.al||[]).forEach((a,i)=>{if(Math.hypot(a.x-ox,a.z-oz)<9){const ang=i*1.3;for(let r=.8;r<2;r+=.2){const x=s.tx+Math.cos(ang)*r,z=s.tz+Math.sin(ang)*r;if(!hit(x,z,.3)){a.x=x;a.z=z;if(a.m)a.m.position.set(x,0,z);break}}}})},390)}
/* ---------- interacción ---------- */
const _ni18=nearInter;nearInter=function(){let b=_ni18();if(S.down)return b;let bd=b?Math.hypot(S.x-b.x,S.z-b.z)+lk22(b.x,b.z):1e9;const c=[],cl=NET.role=='client',me=LID();
 const ST=W18.STAIRS;
 if(S.gen)c.push({x:ST[0].x,z:ST[0].z,r:ST[0].r,l:'Subir a la gerencia',f:()=>stairGo18(ST[0],'Segundo piso: la gerencia. Alfombras, papel tapiz... y olor a sangre vieja.')});
 c.push({x:ST[1].x,z:ST[1].z,r:ST[1].r,l:'Bajar a la planta baja',f:()=>stairGo18(ST[1],'Vuelves al Pasillo oeste.')});
 if(S.board)c.push({x:ST[2].x,z:ST[2].z,r:ST[2].r,l:'Subir al ático',f:()=>stairGo18(ST[2],'El ático. Polvo, palomas muertas y algo que se mueve entre las vigas.')});
 else c.push({x:ST[2].x,z:ST[2].z,r:ST[2].r,l:hasIt('crowbar')?'Arrancar las tablas (palanca)':'Trampilla clausurada (falta una palanca)',f:()=>{if(!hasIt('crowbar'))return say('La trampilla del techo está clavada con tablas. Con una palanca podrías arrancarlas.',300);if(cl)netSend({t:'a',k:'it',o:'board'});else if(boardH(me))say('Las tablas ceden. Baja una escalera plegable desde el ático.',300)}});
 c.push({x:ST[3].x,z:ST[3].z,r:ST[3].r,l:'Bajar al archivo',f:()=>stairGo18(ST[3],'Bajas al Archivo de la gerencia.')});
 if(!S.safe)c.push({x:SAFE18.x,z:SAFE18.z+.55,r:1.3,l:'Abrir la caja fuerte (código)',f:kpOpen});
 if(!S.chest)c.push({x:CHEST18.x,z:CHEST18.z-.75,r:1.3,l:hasIt('crowbar')?'Forzar el baúl (palanca)':'Baúl con candado (falta una palanca)',f:()=>{if(!hasIt('crowbar'))return say('Un baúl con un candado oxidado. Una palanca lo abriría.',300);if(cl)netSend({t:'a',k:'it',o:'chest'});else if(chestH(me))say('El candado salta. Dentro del baúl brilla algo dorado.',300)}});
 if(!S.lab)c.push({x:LABD18.rx,z:LABD18.rz,r:1.3,l:hasIt('card')?'Pasar la tarjeta del laboratorio':'Lector de tarjetas (falta la tarjeta)',f:()=>{if(!hasIt('card'))return say('Puerta del laboratorio: necesita la tarjeta magnética del gerente.',300);if(cl)netSend({t:'a',k:'it',o:'lab'});else if(labH(me))say('Bip. La puerta del laboratorio se desliza.',260)}});
 else if(!S.fiebre)c.push({x:VIALS18.x,z:VIALS18.z,r:1.7,l:'Destruir las muestras de la Fiebre',f:()=>{if(cl){netSend({t:'a',k:'it',o:'vial'});vialGift18();say('Rompes los frascos de la cepa F-7. En el estante hay una jeringa con suero: te la inyectas. +20 de vida máxima.',420)}else if(vialH(1))say('Rompes los frascos de la cepa F-7. En el estante hay una jeringa con suero: te la inyectas. +20 de vida máxima.',420)}});
 VALV18.forEach((v,i)=>{if(S.valv&(1<<i))return;const p=W18.VPTS[i];c.push({x:p[0],z:p[1],r:1.2,l:hasIt('wrench')?'Girar la válvula (llave inglesa)':'Válvula trabada (falta una llave inglesa)',f:()=>{if(!hasIt('wrench'))return say('La válvula está trabada por el óxido. Con una llave inglesa podrías girarla.',300);if(cl)netSend({t:'a',k:'it',o:'valve',vi:i});else if(valveH(i,me)){const n=[0,1,2].filter(j=>S.valv&(1<<j)).length;say(n<3?'Válvula abierta ('+n+'/3).':S.gen?'Las tres válvulas abiertas. La bomba empieza a drenar el pasillo.':'Las tres válvulas abiertas, pero la bomba no tiene energía. Arranca el generador.',320)}}})});
 {const f=W18.BF.find(q=>q[0]=='panel');c.push({x:f[1]-.5,z:f[2]+f[4]/2,r:1.2,l:'Revisar la bomba',f:()=>{const n=[0,1,2].filter(j=>S.valv&(1<<j)).length;say(S.drain>=1?'La bomba terminó: el pasillo está seco.':S.drain>0?'La bomba está drenando el pasillo ('+Math.round(S.drain*100)+'%).':'Bomba de drenaje. Válvulas abiertas: '+n+'/3. Energía: '+(S.gen?'sí':'no')+'.',320)}})}
 if(S.drain<1)c.push({x:44.25,z:16.2,r:1.4,l:'Agua electrificada',f:()=>say('Un cable pelado cuelga dentro del agua. Si la tocas, te fríes. Hay que drenar el pasillo desde la planta de agua.',360)});
 c.push({x:W18.WRITING[0],z:W18.WRITING[1]+.9,r:1.8,l:'Leer la pared',f:wallRead18});
 for(const o of c){const d=(Math.hypot(S.x-o.x,S.z-o.z)+lk22(o.x,o.z));if(d<o.r&&d<bd){bd=d;b=o}}return b};
/* ---------- validación en el anfitrión ---------- */
const _na18=netAction;netAction=function(m){const p=NET.P.get(m.i);if(m.k=='it'&&p){const near=(x,z,r)=>Math.hypot(p.tx-x,p.tz-z)<(r||3);
  if(m.o=='drop'){const t=ITM[+m.it];if(t&&t.h===m.i&&near(+m.x||0,+m.z||0))itThrowH(t,m.i,p.tx,p.tz,+m.fx||0,+m.fz||0);return}
  if(m.o=='safe'){if(near(SAFE18.x,SAFE18.z))safeH(String(m.c));return}if(m.o=='chest'){if(near(CHEST18.x,CHEST18.z))chestH(m.i);return}if(m.o=='board'){if(near(76.6,10.9))boardH(m.i);return}
  if(m.o=='lab'){if(near(LABD18.rx,LABD18.rz))labH(m.i);return}if(m.o=='vial'){if(near(VIALS18.x,VIALS18.z))vialH(0);return}if(m.o=='valve'){const v=W18.VPTS[+m.vi];if(v&&near(v[0],v[1]))valveH(+m.vi,m.i);return}}
 _na18(m)};
/* ---------- sincronización ---------- */
const _snx18=netSnapX;netSnapX=function(W){_snx18(W);delete W.it;const a=[];for(const t of ITM)a.push(t.h,Math.round(t.x*100),Math.round(t.y*100),Math.round(t.z*100),Math.round(t.ry*100)%629);W.it2=a;
 W.ds2=(S.safe?1:0)|(S.chest?2:0)|(S.board?4:0)|(S.lab?8:0)|(S.fiebre?16:0)|((S.valv||0)<<5);W.dr=Math.round((S.drain||0)*100);W.sc=S.code};
const _naw18=netApplyW;netApplyW=function(m){_naw18(m);
 if(m.it2){const me=LID(),had=new Set(mine().map(t=>t.i));for(let i=0;i<ITM.length&&i*5<m.it2.length;i++){const t=ITM[i],h=m.it2[i*5];const wasG=t.h===-1;t.h=h;t.x=m.it2[i*5+1]/100;t.y=m.it2[i*5+2]/100;t.z=m.it2[i*5+3]/100;t.ry=m.it2[i*5+4]/100;t.rest=1;if(h===-1&&!wasG){t.rx=t.x;t.rz=t.z;t.ry2=t.y}
   if(h===me&&!had.has(i)){t.ts=++itTS;say('Tienes '+itName(t)+'.',200);snd(900,.12,.07)}}itVis()}
 if(m.sc&&m.sc!==S.code){S.code=String(m.sc);writing18(S.code)}
 if(m.ds2!=null){const b=m.ds2;if(b&1&&!S.safe){S.safe=1;safeFx18()}if(b&2&&!S.chest){S.chest=1;chestFx18()}if(b&4&&!S.board){S.board=1;boardFx18()}if(b&8&&!S.lab){S.lab=1;labFx18()}if(b&16&&!S.fiebre){S.fiebre=1;vialFx18()}
  for(let i=0;i<3;i++)if((b>>(5+i))&1&&!(S.valv&(1<<i))){S.valv|=1<<i;valveFx18(i)}}
 if(m.dr!=null)S.drain=m.dr/100};
/* ---------- cuadro a cuadro ---------- */
let _buzz18=null,_pump18=null;
function sound18(){if(!AC)return;try{if(!_buzz18){const o=AC.createOscillator();o.type='sawtooth';o.frequency.value=120;const o2=AC.createOscillator();o2.type='square';o2.frequency.value=241;const bp=AC.createBiquadFilter();bp.type='bandpass';bp.frequency.value=900;bp.Q.value=2;_buzz18=AC.createGain();_buzz18.gain.value=0;o.connect(bp);o2.connect(bp);bp.connect(_buzz18);_buzz18.connect(bs.amb);o.start();o2.start()}
 if(!_pump18){const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const lp=AC.createBiquadFilter();lp.type='lowpass';lp.frequency.value=140;_pump18=AC.createGain();_pump18.gain.value=0;n.connect(lp);lp.connect(_pump18);_pump18.connect(bs.amb);n.start()}}catch(e){return}
 const play=S.st=='play';const dW=Math.hypot(S.x-44.25,Math.max(0,Math.abs(S.z-21)-4.5)),bz=play&&S.drain<1&&S.x>39&&S.x<57?Math.max(0,1-dW/9)*.12*(1-S.drain):0;_buzz18.gain.value+=(bz*(.6+Math.random()*.4)-_buzz18.gain.value)*.2;
 const pu=play&&S.drain>0&&S.drain<1&&S.x>39&&S.x<57?Math.max(0,1-Math.hypot(S.x-52,S.z-22)/14)*.5:0;_pump18.gain.value+=(pu-_pump18.gain.value)*.05}
function tick18(){if(S.st!='play')return;itPhys18();
 if(NET.role!='client'&&S.valv==7&&S.gen&&S.drain<1){S.drain=Math.min(1,S.drain+1/600)}
 if(S.drain>=1&&walls.indexOf(WATER18.rc)>=0)setRect(WATER18.rc,false);
 /* tocar el agua electrificada */
 if(S.drain<1&&S.zap18<=0&&!S.down){const F=W18.FLOOD;if(S.x>F[0]-.33&&S.x<F[0]+F[2]+.33&&S.z>F[1]-.33&&S.z<F[1]+F[3]+.33){S.zap18=80;hurt(6);S.shk=16;say('¡El agua está electrificada!',160);try{FX15.spark(S.x,.4,S.z,PERF?6:12,1)}catch(e){}snd(80,.3,.1)}}if(S.zap18>0)S.zap18--;
 /* zonas visitadas */const r=reg18(S.x,S.z);if(r=='g')S.vg=1;else if(r=='a')S.va=1;if(S.x>40&&S.x<48&&S.z>26.5)S.vpr=1;
 if(S.t%10==0)for(const t of ITM)if(t.h===-1&&!t.seen&&Math.abs(t.x-S.x)+Math.abs(t.z-S.z)<8&&los(S.x,S.z,t.x,t.z))t.seen=1}
const _upd18=upd;upd=function(){_upd18();if(!paused)tick18()};
const _v15f18=v15frame;v15frame=function(){_v15f18();vis18();itDraw18();if(V18.cur)glow18(V18.cur);if(V18.cur=='g')scr18Tick();sound18();
 if(SAFE18.op&&SAFE18.g.rotation.y>-1.7)SAFE18.g.rotation.y-=.04;if(CHEST18.op&&CHEST18.g.rotation.x<1.25)CHEST18.g.rotation.x+=.04;if(CHEST18.fall&&CHEST18.pad.visible){CHEST18.pad.position.y-=.03;if(CHEST18.pad.position.y<.03){CHEST18.pad.visible=false}}
 if(LABD18.op&&LABD18.m.position.x<LABD18.x0+1.9)LABD18.m.position.x+=.03;VALV18.forEach(v=>{if(v.t>0&&v.t<120){v.t++;v.w.rotation.z+=.06}});
 const dr=S.drain||0;WATER18.m.position.y=.32-dr*.38;WATER18.m.visible=dr<1;WATER18.t.offset.x+=.0006;WATER18.t.offset.y+=.0004;PUMP18.lt.material.color.set(dr>=1?0x30ff40:dr>0?0xffb020:0xff2010);
 if(dr<1&&V18.cur=='b'&&Math.random()<.18)try{FX15.spark(45.9+rnd(-.2,.2),.35-dr*.38,20.9+rnd(-.2,.2),PERF?1:3,.7)}catch(e){}
 if(dr<1&&V18.cur=='b'&&Math.random()<.05)try{FX15.spark(rnd(41.3,47.2),.36-dr*.38,rnd(17.2,25.8),1,.5)}catch(e){}};
/* ---------- barra rápida ---------- */
const _hbIcon18=hbIcon;hbIcon=function(t){if(t.k=='crowbar')return '<svg viewBox="0 0 64 64" width="40" height="40"><g fill="none" stroke="#b02a20" stroke-linecap="round"><path d="M14 54L44 16" stroke-width="7"/><path d="M44 16Q50 8 56 12" stroke-width="6"/></g></svg>';
 if(t.k=='card')return '<svg viewBox="0 0 64 64" width="40" height="40"><rect x="8" y="16" width="48" height="32" rx="4" fill="#e8e8e0"/><rect x="8" y="22" width="48" height="7" fill="#30a0c0"/><rect x="14" y="34" width="10" height="8" fill="#c8a040"/></svg>';return _hbIcon18(t)};
hbRender=function(){const el=$('hb16');if(!el)return;const on=S.st=='play'&&!uiOpen;if(el._on!==on){el._on=on;el.classList.toggle('off',!on)}const m=mine(),k=m.find(t=>KSLOT18(t.k)),tl=m.filter(t=>!KSLOT18(t.k)).sort((a,b)=>a.ts-b.ts),sl=[k,tl[0],tl[1]],sig=sl.map(t=>t?t.i:'-').join(',');if(sig===S.hb0)return;S.hb0=sig;
 [...el.children].forEach((c,i)=>{const t=sl[i];c.dataset.it=t?t.i:'';c.innerHTML='<b>'+(i?'🛠':'🔑')+'</b>'+(t?hbIcon(t)+'<i>'+(t.k=='key'?t.n:t.k=='card'?'tarjeta':t.k=='wrench'?'llave ingl.':t.k=='cutter'?'cortacad.':'palanca')+'</i>':'')})};
{const el=$('hb16');if(el)el.addEventListener('pointerdown',e=>{const s=e.target.closest('.s');if(!s||S.st!='play'||paused)return;const t=ITM[+s.dataset.it];if(s.dataset.it!==''&&t&&t.h===LID()){e.preventDefault();e.stopImmediatePropagation();itDrop(t)}},true)}
/* ---------- mapa: solo los objetos que ya viste ---------- */
const _dmo18=drawMapOn;drawMapOn=function(cv2,x0,z0,sc,full){const keep=ITM;ITM=keep.filter(t=>t.seen);try{_dmo18(cv2,x0,z0,sc,full)}finally{ITM=keep}};
