/* ===================== v16: integración de personajes ===================== */
person=person16;
/* cerdo del espejo: se reemplaza su interior por el modelo nuevo */
{const np=person16(0x2a4a7a,0x111111,{skin:0xe8a0a8,pants:0x2a4a7a});scene.remove(np);while(av.children.length)av.remove(av.children[0]);for(const c of np.children.slice())av.add(c);
 for(const k of['body','head','aL','aLf','aR','aRf','lL','lLs','lR','lRs','sk15','eyes'])av[k]=np[k];av.pigHead=true;
 const sh=new THREE.Shape();sh.moveTo(0,0);sh.lineTo(.28,0);sh.lineTo(.28,.16);sh.lineTo(.05,.19);sh.lineTo(0,.14);sh.lineTo(0,0);const bg=new THREE.ExtrudeGeometry(sh,{depth:.008,bevelEnabled:false});const cb2=new THREE.Mesh(bg,BLADEM);cb2.rotation.set(0,-Math.PI/2,Math.PI/2);cb2.position.set(0,-.4,.02);av.aRf.add(cb2)}
/* avatares de otros jugadores: sin el hocico/orejas viejos (el modelo nuevo ya los trae) */
const _nav16=netAvatar;netAvatar=function(p){_nav16(p);const g=p.av;if(g&&g.pigHead&&g.head)for(const m of g.head.children.slice()){if(m.isMesh&&m!==g.eyes&&m.geometry&&(m.geometry.type=='ConeGeometry'||(m.geometry.type=='CylinderGeometry'&&m.geometry.parameters.radiusTop<.12)))g.head.remove(m)}};
/* brazo en primera persona: antebrazo modelado + pezuña partida agarrando el mango */
{cleaver.children.forEach(m=>{if(m.isMesh&&m.material===HM)m.visible=false});const ls=PERF?8:12,sk=0xe8a0a8,G=[];
 const fa=lp16([[0,-.62],[.062,-.6],[.066,-.5],[.06,-.36],[.054,-.2],[.05,-.08],[.048,0],[0,.02]],ls);col16(fa,sk);G.push(fa);
 const cuff=lp16([[0,-.72],[.078,-.71],[.08,-.6],[.072,-.56],[0,-.55]],ls);col16(cuff,0x2a4a7a);G.push(cuff);
 const hv=lp16([[0,-.02],[.05,0],[.06,.04],[.055,.08],[0,.1]],ls);hv.scale(1,1,1.1);col16(hv,sk);G.push(hv);
 for(const t of[-1,1]){const toe=lp16([[0,.075],[.022,.085],[.028,.12],[.02,.15],[0,.155]],ls);toe.rotateX(-.9);toe.translate(t*.024,.02,.03);col16(toe,0x2a1810);G.push(toe)}
 const am=new THREE.MeshStandardMaterial({vertexColors:true,map:CLOTH16,roughness:.75});const arm=new THREE.Mesh(mergeGeos(G),am);arm.position.set(.02,-.21,.05);arm.rotation.x=1.15;cleaver.add(arm)}

/* ===================== v16: objetos y barra rápida (1 llave + 2 herramientas) ===================== */
const ITD=[['key','roja',0xd03030,7.3,1.3],['key','azul',0x3070e0,28.2,15.6],['key','dorada',0xe0b020,53.5,3],['wrench','llave inglesa',0xb8bcc4,19.0,9.1],['cutter','cortacadenas',0xc83a20,51.0,6.9]];
const PADN=['roja','azul','dorada'],PADA=['rojo','azul','dorado'],PADC=[0xd03030,0x3070e0,0xe0b020];
function itName(t){return t.k=='key'?'la llave '+t.n:t.k=='wrench'?'la llave inglesa':'el cortacadenas'}
let ITM=[],itTS=0;
function LID(){return NET.role=='off'?'L':NET.id}
function itGeo(k,col){const G=[],S2=[],seg=PERF?8:14;
 if(k=='key'){const bow=new THREE.TorusGeometry(.055,.016,6,seg);G.push(bow);G.push(new THREE.CylinderGeometry(.012,.012,.2,8).rotateZ(Math.PI/2).translate(.15,0,0));for(let i=0;i<3;i++)G.push(new THREE.BoxGeometry(.014,.035+(i%2)*.015,.012).translate(.19+i*.022,-.025,0));return{G,S:S2,m:new THREE.MeshStandardMaterial({color:col,emissive:col,emissiveIntensity:.45,metalness:.8,roughness:.3})}}
 if(k=='wrench'){const s=new THREE.Shape();s.moveTo(-.03,-.18);s.lineTo(.03,-.18);s.lineTo(.03,.1);s.lineTo(.07,.14);s.lineTo(.07,.22);s.lineTo(.035,.22);s.lineTo(.035,.16);s.lineTo(-.035,.16);s.lineTo(-.035,.22);s.lineTo(-.07,.22);s.lineTo(-.07,.14);s.lineTo(-.03,.1);s.lineTo(-.03,-.18);
  const g=new THREE.ExtrudeGeometry(s,{depth:.025,bevelEnabled:true,bevelThickness:.006,bevelSize:.006,bevelSegments:1});g.translate(0,0,-.0125);G.push(g);const hole=new THREE.TorusGeometry(.02,.008,5,10).translate(0,-.15,0);G.push(hole);return{G,S:S2,m:M15('steel')}}
 const jaw=new THREE.Shape();jaw.moveTo(0,0);jaw.lineTo(.05,.02);jaw.lineTo(.07,.12);jaw.lineTo(.02,.14);jaw.lineTo(-.01,.06);jaw.lineTo(0,0);
 for(const sd of[-1,1]){const j=new THREE.ExtrudeGeometry(jaw,{depth:.02,bevelEnabled:false});j.scale(sd,1,1);j.translate(0,.18,-.01);G.push(j);const h=new THREE.CylinderGeometry(.012,.012,.42,8);h.rotateZ(sd*.12);h.translate(sd*.03,-.03,0);G.push(h);S2.push(new THREE.CylinderGeometry(.019,.019,.2,8).rotateZ(sd*.12).translate(sd*.045,-.15,0))}
 G.push(new THREE.CylinderGeometry(.018,.018,.04,10).rotateX(Math.PI/2).translate(0,.18,0));return{G,S:S2,m:M15('steel'),sm:new THREE.MeshStandardMaterial({color:col,roughness:.8})}}
function itMesh(t){const g=new THREE.Group(),d=itGeo(t.k,t.col);g.add(new THREE.Mesh(mergeGeos(d.G),d.m));if(d.S.length)g.add(new THREE.Mesh(mergeGeos(d.S),d.sm));
 const gl=new THREE.Sprite(new THREE.SpriteMaterial({map:SPT,color:t.col,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,opacity:.55}));gl.scale.setScalar(.55);g.add(gl);g.userData.dyn=1;g.rotation.z=.3;scene.add(g);return g}
function itVis(){for(const t of ITM){if(!t.m)continue;t.m.visible=t.h===-1;if(t.h===-1)t.m.position.set(t.x,.32,t.z)}hbRender()}
function itReset(){ITM.forEach(t=>t.m&&scene.remove(t.m));ITM=ITD.map((d,i)=>({i,k:d[0],n:d[1],col:d[2],x:d[3],z:d[4],h:-1,ts:0,m:null}));ITM.forEach(t=>t.m=itMesh(t));itVis()}
function mine(){const id=LID();return ITM.filter(t=>t.h===id).sort((a,b)=>a.ts-b.ts)}
function hasIt(k,n){const id=LID();return ITM.find(t=>t.h===id&&t.k==k&&(n==null||t.n==n))}
function heldBy(pid,k,n){return ITM.find(t=>t.h===pid&&t.k==k&&(n==null||t.n==n))}
function itPickH(i,pid){const t=ITM[i];if(!t||t.h!==-1)return null;let sw=null;if(t.k=='key'){const o=heldBy(pid,'key');if(o){o.h=-1;o.x=t.x+.4;o.z=t.z;sw=o}}else{const tl=ITM.filter(q=>q.h===pid&&q.k!='key').sort((a,b)=>a.ts-b.ts);if(tl.length>=2){const o=tl[0];o.h=-1;o.x=t.x+.4;o.z=t.z;sw=o}}t.h=pid;t.ts=++itTS;itVis();return sw||t}
function itDropH(i,pid,x,z){const t=ITM[i];if(!t||t.h!==pid)return;t.h=-1;t.x=x;t.z=z;itVis()}
function itPick(t){if(NET.role=='client'){netSend({t:'a',k:'it',o:'pick',it:t.i});return}const r=itPickH(t.i,LID());if(r)say(r!==t?'Tomas '+itName(t)+' y dejas '+itName(r)+'.':(t.k=='key'?'Tomaste la llave '+t.n+'. Abre un candado de la puerta del patio.':t.k=='wrench'?'Tomaste la llave inglesa. Con ella puedes arrancar el generador.':'Tomaste el cortacadenas. Sirve para las cadenas de la puerta del patio.'),300);snd(900,.12,.07)}
function itDrop(t){if(!t)return;if(NET.role=='client'){netSend({t:'a',k:'it',o:'drop',it:t.i,x:nr2(S.x),z:nr2(S.z)});return}itDropH(t.i,LID(),S.x,S.z);say('Soltaste '+itName(t)+'.')}
/* barra rápida */
function hbIcon(t){const col='#'+new THREE.Color(t.col).getHexString();
 if(t.k=='key')return '<svg viewBox="0 0 64 64" width="40" height="40"><g fill="none" stroke="'+col+'" stroke-linecap="round"><circle cx="20" cy="32" r="11" stroke-width="7"/><path d="M31 32H56M48 32V42M54 32V40" stroke-width="6"/></g></svg>';
 if(t.k=='wrench')return '<svg viewBox="0 0 64 64" width="40" height="40"><g fill="none" stroke="#c8ccd2" stroke-linecap="round"><path d="M16 50L42 22" stroke-width="9"/><path d="M38 12a10 10 0 1 0 14 14" stroke-width="7"/></g></svg>';
 return '<svg viewBox="0 0 64 64" width="40" height="40"><g fill="none" stroke-linecap="round"><path d="M32 12L20 36M32 12L44 36" stroke="#c8ccd2" stroke-width="5"/><path d="M20 36L14 56M44 36L50 56" stroke="'+col+'" stroke-width="8"/></g></svg>'}
{const st=document.createElement('style');st.textContent='#hb16{position:fixed;left:50%;bottom:12px;transform:translateX(-50%);display:flex;gap:7px;z-index:6;pointer-events:auto;user-select:none}#hb16 .s{width:52px;height:52px;border:2px solid #4a2a1c;border-radius:8px;background:rgba(12,6,4,.62);position:relative;display:flex;align-items:center;justify-content:center;box-shadow:0 0 10px #000 inset}#hb16 .s.k{border-color:#8a6a2a}#hb16 .s img{width:40px;height:40px}#hb16 .s b{position:absolute;left:4px;top:1px;font:11px monospace;color:#c8a080;opacity:.8}#hb16 .s i{position:absolute;bottom:1px;right:4px;font:9px sans-serif;color:#d8b090;font-style:normal;opacity:.75}#hb16.off{display:none}';document.head.appendChild(st);
 const d=document.createElement('div');d.id='hb16';d.className='off';d.innerHTML='<div class="s k" data-s="0"></div><div class="s" data-s="1"></div><div class="s" data-s="2"></div>';document.body.appendChild(d);
 d.addEventListener('pointerdown',e=>{const s=e.target.closest('.s');if(!s||S.st!='play'||paused)return;e.preventDefault();e.stopPropagation();if(s.dataset.s=='0'){const k=hasIt('key');if(k)itDrop(k);else say('Espacio de llave: solo cabe una llave a la vez.')}else say('Herramientas: se usan solas al presionar E donde sirven.')})}
addEventListener('keydown',e=>{if(paused||S.st!='play')return;if(e.key.toLowerCase()=='t'){const k=hasIt('key');if(k)itDrop(k)}});
function hbRender(){const el=$('hb16');if(!el)return;const on=S.st=='play'&&!uiOpen;if(el._on!==on){el._on=on;el.classList.toggle('off',!on)}const m=mine(),k=m.find(t=>t.k=='key'),tl=m.filter(t=>t.k!='key'),sl=[k,tl[0],tl[1]],sig=sl.map(t=>t?t.i:'-').join(',');if(sig===S.hb0)return;S.hb0=sig;
 [...el.children].forEach((c,i)=>{const t=sl[i];c.innerHTML='<b>'+(i?'🛠':'🔑')+'</b>'+(t?hbIcon(t)+'<i>'+(t.k=='key'?t.n:t.k=='wrench'?'llave ingl.':'cortacad.')+'</i>':'')})}
/* ===================== v16: puerta del patio (cadenas, 3 candados, mecanismo) ===================== */
const DOOR16=(()=>{const g=new THREE.Group(),L=[],seg=PERF?6:10,x0=13,z=19.75;
 const leaf=(sx)=>{const lg=new THREE.Group();lg.position.set(sx<0?13:16,0,z);const w=1.49,ox=sx<0?w/2:-w/2,P=[],ST=[];
  const pl=new THREE.ExtrudeGeometry(roundRect(w,2.92,.04),{depth:.1,bevelEnabled:!PERF,bevelThickness:.012,bevelSize:.012,bevelSegments:1,curveSegments:3});pl.translate(ox,1.47,-.05);P.push(pl);
  for(const y of[.35,1.25,2.2])ST.push(new THREE.BoxGeometry(w-.06,.12,.13).translate(ox,y,0));for(const y of[.35,1.25,2.2])for(let i=0;i<6;i++)for(const zz of[-.068,.068])ST.push(new THREE.SphereGeometry(.014,5,4).translate(ox-w/2+.12+i*(w-.24)/5,y,zz));
  ST.push(tube([[ox+(sx<0?.55:-.55),1.05,-.08],[ox+(sx<0?.55:-.55),1.05,-.16],[ox+(sx<0?.55:-.55),1.45,-.16],[ox+(sx<0?.55:-.55),1.45,-.08]],.016,12));
  lg.add(new THREE.Mesh(mergeGeos(P),RUSTM));lg.add(new THREE.Mesh(mergeGeos(ST),M15('steel')));return lg};
 const lL=leaf(-1),lR=leaf(1);g.add(lL,lR);
 /* cadenas en X */
 const CH=[],link=(x,y,zz,a,rot)=>{const t=new THREE.TorusGeometry(.03,.008,PERF?3:4,PERF?6:8);t.scale(1,1.45,1);if(rot)t.rotateY(Math.PI/2);t.rotateZ(a);t.translate(x,y,zz);CH.push(t)};
 const run=(xa,ya,xb,yb,zz)=>{const L2=Math.hypot(xb-xa,yb-ya),n=Math.floor(L2/.066),a=Math.atan2(yb-ya,xb-xa)-Math.PI/2;for(let i=0;i<=n;i++){const q=i/n;link(xa+(xb-xa)*q,ya+(yb-ya)*q,zz,a,i%2)}};
 run(13.12,2.7,15.88,.3,19.6);run(13.12,.3,15.88,2.7,19.61);run(13.1,1.3,15.9,1.3,19.59);
 const chains=new THREE.Mesh(mergeGeos(CH),M15('chain'));g.add(chains);
 /* candados */
 const pads=PADC.map((c,i)=>{const p=new THREE.Group(),body=new THREE.ExtrudeGeometry(roundRect(.11,.1,.02),{depth:.05,bevelEnabled:!PERF,bevelThickness:.006,bevelSize:.006,bevelSegments:1,curveSegments:3});body.translate(0,0,-.025);
  const shk=new THREE.TorusGeometry(.035,.009,5,10,Math.PI);shk.translate(0,.05,0);const kh=new THREE.CylinderGeometry(.008,.008,.06,6).rotateX(Math.PI/2).translate(0,-.01,0);
  p.add(new THREE.Mesh(body,new THREE.MeshStandardMaterial({color:c,emissive:c,emissiveIntensity:.25,metalness:.7,roughness:.35})));p.add(new THREE.Mesh(shk,M15('steel')));p.add(new THREE.Mesh(kh,M15('dark')));
  p.position.set(14.5+(i-1)*.32,1.12+(i==1?.1:0),19.52);g.add(p);return p});
 /* mecanismo en la pared */
 const mech=new THREE.Group();mech.position.set(17.05,1.3,19.47);const hb=new THREE.ExtrudeGeometry(roundRect(.6,.7,.05),{depth:.14,bevelEnabled:!PERF,bevelThickness:.015,bevelSize:.015,bevelSegments:1,curveSegments:3});hb.translate(0,0,-.16);mech.add(new THREE.Mesh(hb,M15('pipe')));
 const gear=(r,n)=>{const s=new THREE.Shape();for(let i=0;i<n*2;i++){const a=i/(n*2)*Math.PI*2,rr=i%2?r*.78:r;const a2=a+Math.PI/(n*2);if(i==0)s.moveTo(Math.cos(a)*rr,Math.sin(a)*rr);else s.lineTo(Math.cos(a)*rr,Math.sin(a)*rr);s.lineTo(Math.cos(a2)*rr,Math.sin(a2)*rr)}const h=new THREE.Path();h.absarc(0,0,r*.25,0,6.3,true);s.holes.push(h);const g2=new THREE.ExtrudeGeometry(s,{depth:.025,bevelEnabled:false,curveSegments:4});return new THREE.Mesh(g2,M15('steel'))};
 const g1=gear(.13,12),g2=gear(.09,9);g1.position.set(-.1,.1,-.01);g2.position.set(.1,.18,-.012);mech.add(g1,g2);
 const lev=new THREE.Group();lev.position.set(.22,-.2,-.02);lev.add(new THREE.Mesh(new THREE.CylinderGeometry(.015,.015,.3,8).translate(0,.15,0),M15('steel')));lev.add(new THREE.Mesh(new THREE.SphereGeometry(.035,10,8).translate(0,.31,0),M15('paintR')));lev.rotation.z=.6;mech.add(lev);
 const lamp=new THREE.Mesh(new THREE.SphereGeometry(.03,10,8),new THREE.MeshStandardMaterial({color:0x300808,emissive:0xff2010,emissiveIntensity:1.2}));lamp.position.set(-.18,-.22,-.02);mech.add(lamp);
 g.add(mech);const wire=tube([[17.05,1.66,19.43],[17.05,2.75,19.43],[16.5,2.85,19.43],[15.2,2.85,19.43]],.018,18);g.add(new THREE.Mesh(wire,M15('dark')));
 g.userData.dyn=1;scene.add(g);return{g,lL,lR,chains,pads,g1,g2,lev,lamp,drop:[]}})();
dm.visible=false;
function doorVisReset(){const D=DOOR16;D.lL.rotation.y=0;D.lR.rotation.y=0;D.chains.visible=true;D.pads.forEach((p,i)=>{p.visible=true;p.position.y=1.12+(i==1?.1:0);p.userData.fall=0});D.lev.rotation.z=.6;D.lamp.material.emissive.set(0xff2010);D.lamp.material.color.set(0x300808)}
function doorFx(kind,c){const D=DOOR16;if(kind=='pad'){const p=D.pads[c];p.userData.fall=1;snd(1200,.12,.06);setTimeout(()=>snd(700,.1,.05),90)}
 else if(kind=='cut'){D.chains.visible=false;try{FX15.spark(14.5,1.3,19.55,PERF?12:26,1.1)}catch(e){}snd(1600,.2,.08);setTimeout(()=>snd(240,.25,.1),80);for(let i=0;i<6;i++)decal(14+Math.random(),19.2+Math.random()*.25,rnd(.05,.1))}
 else if(kind=='mech'){D.lamp.material.emissive.set(0x30ff40);D.lamp.material.color.set(0x083008);snd(80,1.2,.12);setTimeout(()=>snd(140,.8,.08),400)}}
function doorTick(){const D=DOOR16;D.pads.forEach(p=>{if(p.userData.fall&&p.visible){p.position.y-=.035;if(p.position.y<.05){p.visible=false}}});
 if(S.mech){S.doorP=Math.min(1,(S.doorP||0)+1/100);const a=S.doorP*1.55;D.lL.rotation.y=-a;D.lR.rotation.y=a;D.lev.rotation.z=.6-S.doorP*1.2;D.g1.rotation.z+=.05*(1-S.doorP*.5);D.g2.rotation.z-=.07*(1-S.doorP*.5)}}
function doorMissing(){const f=[];const p=PADA.filter((n,i)=>!S.pad[i]);if(p.length)f.push((p.length>1?'los candados ':'el candado ')+p.join(', '));if(!S.chainCut)f.push('las cadenas');return f}
function padH(c,pid){const k=heldBy(pid,'key',PADN[c]);if(!k||S.pad[c])return false;k.h=-2;S.pad[c]=1;itVis();doorFx('pad',c);return true}
function cutH(pid){if(S.chainCut||!heldBy(pid,'cutter'))return false;S.chainCut=1;doorFx('cut');return true}
function mechH(){if(S.mech||!S.gen||!(S.pad[0]&&S.pad[1]&&S.pad[2]&&S.chainCut))return false;S.mech=1;doorFx('mech');return true}
/* interacción */
const _ni16=nearInter;nearInter=function(){let b=_ni16();if(b&&typeof b.l=='string'&&b.l.indexOf('Revisar la puerta principal')==0)b=null;
 if(b&&b.l=='Encender el generador'){if(!hasIt('wrench'))b=Object.assign({},b,{l:'Generador (falta una llave inglesa)',f:()=>say('El generador está trabado. Necesitas una llave inglesa para arrancarlo.',300)});else b=Object.assign({},b,{l:'Arrancar el generador (llave inglesa)'})}
 if(S.down)return b;let bd=b?Math.hypot(S.x-b.x,S.z-b.z)+lk22(b.x,b.z):1e9;const c=[];
 for(const t of ITM)if(t.h===-1)c.push({x:t.x,z:t.z,r:1.4,l:'Tomar '+itName(t)+(t.k=='key'&&hasIt('key')?' (dejas la '+hasIt('key').n+')':''),f:()=>itPick(t)});
 if(!S.mech){const myK=hasIt('key'),ci=myK?PADN.indexOf(myK.n):-1;let o;
  if(myK&&!S.pad[ci])o={l:'Abrir el candado '+PADA[ci],f:()=>{if(NET.role=='client')netSend({t:'a',k:'it',o:'pad',c:ci});else if(padH(ci,LID()))say('Abriste el candado '+PADA[ci]+'. '+(doorMissing().length?'Falta: '+doorMissing().join(' y ')+'.':'Ahora acciona el mecanismo.'),300)}};
  else if(hasIt('cutter')&&!S.chainCut)o={l:'Cortar las cadenas',f:()=>{if(NET.role=='client')netSend({t:'a',k:'it',o:'cut'});else if(cutH(LID()))say('Las cadenas caen al suelo. '+(doorMissing().length?'Falta: '+doorMissing().join(' y ')+'.':'Ahora acciona el mecanismo.'),300)}};
  else o={l:'Revisar la puerta del patio',f:()=>{const m=doorMissing();say(m.length?'Puerta trabada: '+m.join(' y ')+'. Después, el mecanismo de la derecha.':'Ya está libre. Acciona el mecanismo de la derecha.',360)}};
  c.push(Object.assign({x:14.5,z:19.1,r:2},o));
  c.push({x:17.05,z:19.15,r:1.3,l:'Accionar el mecanismo',f:()=>{if(!S.gen)return say('El mecanismo no tiene energía. Arranca el generador.',300);const m=doorMissing();if(m.length)return say('La palanca no baja: falta '+m.join(' y ')+'.',300);if(NET.role=='client')netSend({t:'a',k:'it',o:'mech'});else if(mechH())say('Los engranajes giran... la puerta del patio se abre.',300)}})}
 for(const o of c){const d=Math.hypot(S.x-o.x,S.z-o.z)+lk22(o.x,o.z);if(d<o.r&&d<bd){bd=d;b=o}}return b};
/* anfitrión: valida acciones de objetos y la llave inglesa del generador */
const _na16=netAction;netAction=function(m){const p=NET.P.get(m.i);if(m.k=='it'&&p){const near=(x,z,r)=>Math.hypot(p.tx-x,p.tz-z)<(r||3);
  if(m.o=='pick'){const t=ITM[+m.it];if(t&&near(t.x,t.z))itPickH(t.i,m.i)}
  else if(m.o=='drop'){const t=ITM[+m.it];if(t&&near(+m.x||0,+m.z||0))itDropH(t.i,m.i,+m.x,+m.z)}
  else if(m.o=='pad'){if(near(14.5,19.2))padH(+m.c,m.i)}else if(m.o=='cut'){if(near(14.5,19.2))cutH(m.i)}else if(m.o=='mech'){if(near(17.05,19.2))mechH()}return}
 if(m.k=='i'&&m.o=='gen'&&!heldBy(m.i,'wrench'))return;if(m.k=='i'&&m.o=='cap'&&m.ci!=null){const c=S.cap[+m.ci];if(c&&!c.free&&p&&Math.hypot(p.tx-c.x,p.tz-c.z)<3)doFree(c);return}if(m.k=='i'&&m.o=='key')return;_na16(m)};
/* (el servidor pone el id del jugador en el campo "i": por eso los objetos viajan en "it"/"c"/"ci")
   arreglo: liberar prisioneros desde un cliente usaba el id del jugador como número de jaula */
freeCap=(f=>function(c){if(NET.role=='client'){netSend({t:'a',k:'i',o:'cap',ci:S.cap.indexOf(c)});return}f(c)})(freeCap);
/* sincronización */
const _snx16=netSnapX;netSnapX=function(W){_snx16(W);const it=[];for(const t of ITM)it.push(t.h,Math.round(t.x*100),Math.round(t.z*100));W.it=it;W.ds=(S.pad[0]?1:0)|(S.pad[1]?2:0)|(S.pad[2]?4:0)|(S.chainCut?8:0)|(S.mech?16:0)};
const _naw16=netApplyW;netApplyW=function(m){_naw16(m);if(m.it){const me=LID(),had=new Set(mine().map(t=>t.i));for(let i=0;i<ITM.length&&i*3<m.it.length;i++){const t=ITM[i];t.h=m.it[i*3];t.x=m.it[i*3+1]/100;t.z=m.it[i*3+2]/100;if(t.h===me&&!had.has(i)){t.ts=++itTS;say('Tienes '+itName(t)+'.',200);snd(900,.12,.07)}}itVis()}
 if(m.ds!=null){for(let i=0;i<3;i++)if((m.ds>>i)&1&&!S.pad[i]){S.pad[i]=1;doorFx('pad',i)}if(m.ds&8&&!S.chainCut){S.chainCut=1;doorFx('cut')}if(m.ds&16&&!S.mech){S.mech=1;doorFx('mech');say('La puerta del patio se abre.',240)}}};
/* por partida y por paso */
const _init16=init;init=function(){_init16();S.pad=[0,0,0];S.chainCut=0;S.mech=0;S.doorP=0;S.hb0='';(S.keys0||[]).forEach(k=>{k.taken=true;scene.remove(k.m)});itReset();doorVisReset()};
const _upd16=upd;upd=function(){_upd16();if(S.st!='play')return;doorTick();S.open=!!S.mech&&S.doorP>=.6};
/* objetivos */
function objHTML(){const ck=b=>b?'✔':'☐',pc=S.pad.filter(x=>x).length,wr=S.gen||!!hasIt('wrench');let h=ck(wr)+' Consigue una llave inglesa<br>'+ck(S.gen)+' Arranca el generador<br>'+ck(pc>=3)+' Abre los candados ('+pc+'/3) '+PADN.map((n,i)=>S.pad[i]?({roja:'\u{1F7E5}',azul:'\u{1F7E6}',dorada:'\u{1F7E8}'})[n]:'').join('')+'<br>'+ck(S.chainCut)+' Corta las cadenas (cortacadenas)<br>'+ck(S.mech)+' Acciona el mecanismo de la puerta<br>';
 if(S.open||S.yard){h+=ck(S.yard)+' Sal al patio<br>'+ck(S.cardT)+castTxt(' Derrota {C?al|a la} capataz y toma su tarjeta')+'<br>'+(S.alarm?(S.gateP<1?'⏳ Resiste: el portón se abre ('+Math.round(S.gateP*100)+'%)':'✔ Portón abierto'):ck(0)+' Abre el portón desde la torre de vigilancia')+'<br>'+ck(0)+' Escapa por el portón<br>'}
 return h+'<span style="opacity:.75">Rebeldes vencidos '+Math.min(S.kills,G)+'/'+G+' · Prisioneros '+S.freed+'/'+S.cap.length+' (se calman con '+PF+')</span>'}
/* mapa: objetos en el suelo */
const _dmo16=drawMapOn;drawMapOn=function(cv2,x0,z0,sc,full){_dmo16(cv2,x0,z0,sc,full);const g=cv2.getContext('2d');for(const t of ITM){if(t.h!==-1)continue;const X=(t.x-x0)*sc,Y=(t.z-z0)*sc;if(X<-8||Y<-8||X>cv2.width+8||Y>cv2.height+8)continue;g.fillStyle='#'+new THREE.Color(t.col).getHexString();g.beginPath();g.arc(X,Y,Math.max(3,sc*.18),0,7);g.fill();g.fillStyle='#fff';g.font=Math.max(8,sc*.35|0)+'px sans-serif';g.textAlign='center';g.fillText(t.k=='key'?'🔑':t.k=='wrench'?'🔧':'✂',X,Y-Math.max(5,sc*.25))}};
/* animación de objetos en el suelo */
const _v15f16=v15frame;v15frame=function(){_v15f16();hbRender();const t=performance.now()/1000;for(const it of ITM)if(it.h===-1&&it.m&&it.m.visible){it.m.position.y=.32+Math.sin(t*2+it.i)*.04;it.m.rotation.y=t*.8+it.i}};
