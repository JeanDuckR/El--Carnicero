/* ===================== v22: jefes más duros =====================
   Más vida y daño, ataques nuevos, furia, animaciones y partículas para los tres jefes.
   - Capataz ({C}) y líder ({L}): combos de hasta 3 golpes (el último, un mazazo por arriba que hace más daño y empuja),
     embestida con aviso (patea el piso y marca una línea roja), golpe al suelo con círculo de aviso, onda y escombros,
     y furia bajo el 35 % de vida (ruge, echa brasas, se mueve y ataca más rápido).
     El capataz lanza su cuchilla de carnicero girando (en furia, dos en abanico); el líder lanza bombas molotov
     que dejan fuego en el piso unos segundos.
   - Escritor ({D}): drena más vida y más seguido cuando le quedan pocas páginas. Sin páginas ya no muere de un golpe:
     se levanta furioso con vida propia, lanza ráfagas de tinta en abanico y se mueve más rápido.
   - Si ya liberaste 4 o más humanos, los jefes del ático no aparecen y, si ya estaban, se van (no se les puede pelear).
   El anfitrión decide golpes y daño. Eventos 'e' para los clientes (los viejos los ignoran, NETV no cambia):
   jw22 (preparar lanzamiento), jt22 (proyectil), jr22 (furia), jh22 (mazazo), jc22 (aviso de embestida), jg22 (se van). */
Object.assign(WP0.jefe,{hp:72,dmg:27,cd:62,spd:.041});Object.assign(WP0.lider,{hp:72,dmg:27,cd:62,spd:.041});
Object.assign(WP0.escritor,{hp:40,dmg:16,cd:34,spd:.056});for(const t of['jefe','lider','escritor'])WP[t].cd=WP0[t].cd;setDiff(cfg.diff);
const JF22={P:[],F:[],L:[],D:[]},JFB22=new Set(['jefe','lider','escritor']);
const JFM22={steel:new THREE.MeshStandardMaterial({color:0xc4c8d0,metalness:.85,roughness:.28}),wood:new THREE.MeshStandardMaterial({color:0x4a2a16,roughness:.8}),
 glass:new THREE.MeshStandardMaterial({color:0x3a7a44,roughness:.12,metalness:.1,transparent:true,opacity:.85}),rag:new THREE.MeshStandardMaterial({color:0xd8c8a0,roughness:1}),
 ink:new THREE.MeshBasicMaterial({color:0x14051c}),rock:new THREE.MeshStandardMaterial({color:0x6a625a,roughness:1}),
 fire:new THREE.SpriteMaterial({map:(()=>{const[c,k]=cv(64,96);const g=k.createRadialGradient(32,64,2,32,58,30);g.addColorStop(0,'rgba(255,250,210,1)');g.addColorStop(.35,'rgba(255,170,50,.9)');g.addColorStop(.75,'rgba(230,60,10,.45)');g.addColorStop(1,'rgba(120,10,0,0)');k.fillStyle=g;k.beginPath();k.moveTo(32,4);k.bezierCurveTo(52,40,62,70,32,94);k.bezierCurveTo(2,70,12,40,32,4);k.fill();return new THREE.CanvasTexture(c)})(),transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}),
 aura:new THREE.SpriteMaterial({map:SPT,color:0xff2a10,transparent:true,opacity:.3,blending:THREE.AdditiveBlending,depthWrite:false}),
 inkA:new THREE.SpriteMaterial({map:SPT,color:0x9a20ff,transparent:true,opacity:.45,blending:THREE.AdditiveBlending,depthWrite:false})};
const JFG22={ring:new THREE.RingGeometry(.9,1,56).rotateX(-Math.PI/2),disc:new THREE.CircleGeometry(1,48).rotateX(-Math.PI/2),rock:new THREE.BoxGeometry(.1,.07,.09),
 blade:new THREE.BoxGeometry(.035,.2,.34),hand:new THREE.BoxGeometry(.045,.05,.16),bot:new THREE.CylinderGeometry(.05,.062,.2,8),neck:new THREE.CylinderGeometry(.02,.03,.09,6),blob:new THREE.SphereGeometry(.13,10,8),
 strip:new THREE.PlaneGeometry(.7,1).rotateX(-Math.PI/2).translate(0,0,.5)};
function jfD22(o){return Math.hypot(o.x-S.x,o.z-S.z)}
function jfTargets22(){const t=[];if(S.st=='play'&&!S.down)t.push(S);if(NET.role=='host')for(const q of NET.P.values())if(!q.down)t.push(q);return t}
function jfAdd22(m){m.userData.dyn=1;scene.add(m);return m}
/* ---------- proyectiles: cuchilla (c), molotov (m) y tinta (i) ---------- */
function jfMesh22(k){const g=new THREE.Group(),s=new THREE.Group();g.add(s);g.sp=s;
 if(k=='c'){const b=new THREE.Mesh(JFG22.blade,JFM22.steel);b.position.z=.06;const h=new THREE.Mesh(JFG22.hand,JFM22.wood);h.position.set(0,-.06,-.19);s.add(b,h)}
 else if(k=='m'){const b=new THREE.Mesh(JFG22.bot,JFM22.glass),n=new THREE.Mesh(JFG22.neck,JFM22.glass),f=new THREE.Sprite(JFM22.fire);n.position.y=.14;f.scale.set(.22,.3,1);f.position.y=.27;s.add(b,n,f);g.fl=f}
 else{const b=new THREE.Mesh(JFG22.blob,JFM22.ink),a=new THREE.Sprite(JFM22.inkA);a.scale.set(.7,.7,1);s.add(b,a)}
 return jfAdd22(g)}
function jfLaunch22(k,e,x,z,tx,tz){const dx=tx-x,dz=tz-z,d=Math.hypot(dx,dz)||1;let p;
 if(k=='c'){const sp=.24;p={k,x,z,y:1.35,vx:dx/d*sp,vz:dz/d*sp,vy:0,life:80}}
 else if(k=='m'){const tf=Math.max(34,Math.min(72,d/.18)),g=.011;p={k,x,z,y:1.7,vx:dx/tf,vz:dz/tf,vy:(.5*g*tf*tf-1.7)/tf,g,life:tf+30}}
 else{const sp=.2;p={k,x,z,y:1.2,vx:dx/d*sp,vz:dz/d*sp,vy:0,life:75}}
 p.e=e;p.own=NET.role!='client';p.m=jfMesh22(k);p.m.position.set(x,p.y,z);p.m.rotation.y=Math.atan2(p.vx,p.vz);JF22.P.push(p);
 if(jfD22(p)<18){if(k=='c'){snd(520,.12,.05);burst(1100,1.4,.22,.3,'sfx','bandpass')}else if(k=='m'){burst(500,.8,.35,.22,'sfx','lowpass');snd(160,.2,.03)}else{snd(110,.35,.05);burst(300,2,.3,.25,'sfx','bandpass')}}}
function jfKill22(i){const p=JF22.P[i];scene.remove(p.m);JF22.P.splice(i,1)}
function jfProj22(){for(let i=JF22.P.length-1;i>=0;i--){const p=JF22.P[i];
  if(p.stuck>0){if(--p.stuck<=0)jfKill22(i);else if(p.stuck<30)p.m.scale.setScalar(p.stuck/30);continue}
  p.x+=p.vx;p.z+=p.vz;if(p.g){p.vy-=p.g;p.y+=p.vy}p.life--;p.m.position.set(p.x,p.y,p.z);
  if(p.k=='c')p.m.sp.rotation.x+=.55;else if(p.k=='m'){p.m.sp.rotation.x+=.22;p.m.sp.rotation.z+=.1}
  if(p.k=='m'){if(Math.random()<.85)FX15.SP.add({x:p.x,y:p.y+.25,z:p.z,vx:rnd(-.2,.2),vy:rnd(.3,.8),vz:rnd(-.2,.2),gr:-1,dr:.95,l:.25+Math.random()*.3,ml:.6,r:1,g:.5+Math.random()*.35,b:.1});if(S.t%4==0)FX15.steam(p.x,p.y+.3,p.z,1,[.07,.06,.06])}
  else if(p.k=='i'){if(Math.random()<.9)FX15.SP.add({x:p.x+rnd(-.05,.05),y:p.y,z:p.z+rnd(-.05,.05),vx:rnd(-.15,.15),vy:rnd(-.2,.3),vz:rnd(-.15,.15),gr:2,dr:.95,l:.35+Math.random()*.3,ml:.65,r:.35,g:.05,b:.55})}
  else if(Math.random()<.6)FX15.SP.add({x:p.x,y:p.y,z:p.z,vx:0,vy:0,vz:0,gr:0,dr:1,l:.1,ml:.14,r:.85,g:.9,b:1});
  const wall=hit(p.x,p.z,.08);
  if(p.k=='m'){if(p.y<=.06||wall){jfFire22(p.x-(wall?p.vx*2:0),p.z-(wall?p.vz*2:0),p.own,p.e);jfKill22(i)}continue}
  let T=null;if(p.own){for(const q of jfTargets22())if(Math.hypot(q.x-p.x,q.z-p.z)<.62){T=q;break}}else if(S.st=='play'&&Math.hypot(S.x-p.x,S.z-p.z)<.62)T=S;
  if(T){if(p.own){const W=WP[p.e&&p.e.t]||WP.jefe;hurtP(T,Math.max(4,Math.round(W.dmg*(p.k=='c'?.7:.42))),p.e)}
   if(T===S){const v=Math.hypot(p.vx,p.vz)||1;mv(S,p.vx/v*.4,p.vz/v*.4,.3);S.shk=Math.max(S.shk||0,10)}
   bleed(T.x,1.1,T.z,p.k=='c'?8:3,p.vx,p.vz);if(p.k=='i')jfInk22(p.x,p.z);jfKill22(i);continue}
  if(wall||p.life<=0){if(p.k=='c'&&wall){FX15.spark(p.x,p.y,p.z,PERF?6:14,.8);if(jfD22(p)<16){snd(1900,.1,.06);snd(2900,.07,.03)}p.x-=p.vx*1.5;p.z-=p.vz*1.5;p.m.position.set(p.x,p.y,p.z);p.m.sp.rotation.x=.35;p.stuck=150}
   else{if(p.k=='i')jfInk22(p.x,p.z);jfKill22(i)}}}}
function jfInk22(x,z){FX15.steam(x,.15,z,PERF?3:7,[.05,0,.07]);for(let i=0;i<(PERF?6:14);i++)FX15.SP.add({x,y:.4,z,vx:rnd(-1.4,1.4),vy:rnd(.5,2),vz:rnd(-1.4,1.4),gr:6,dr:.97,l:.4+Math.random()*.4,ml:.8,r:.3,g:.04,b:.45});if(jfD22({x,z})<14)burst(700,1,.18,.25,'sfx','lowpass')}
/* fuego del molotov: quema a quien lo pise (anfitrión) */
function jfFire22(x,z,own,e){const f={x,z,t:330,own,e,sp:[]};
 for(let i=0;i<(PERF?5:10);i++){const s=new THREE.Sprite(JFM22.fire),a=Math.random()*6.283,r=Math.sqrt(Math.random())*1.35;s.position.set(x+Math.cos(a)*r,.3,z+Math.sin(a)*r);s.b=.5+Math.random()*.6;s.ph=Math.random()*6;jfAdd22(s);f.sp.push(s)}
 JF22.F.push(f);FX15.spark(x,.3,z,PERF?12:28,1);FX15.steam(x,.2,z,PERF?3:7,[.1,.06,.03]);
 const d=jfD22(f);if(d<18){burst(4200,1.6,.18,.55,'sfx','highpass');burst(240,.6,.6,.7,'sfx','lowpass');snd(80,.4,.08)}if(d<5)S.shk=Math.max(S.shk||0,6)}
function jfFireTick22(){for(let i=JF22.F.length-1;i>=0;i--){const f=JF22.F[i];f.t--;
  if(Math.random()<(PERF?.35:.7))FX15.SP.add({x:f.x+rnd(-1.2,1.2),y:.1,z:f.z+rnd(-1.2,1.2),vx:rnd(-.1,.1),vy:rnd(.6,1.5),vz:rnd(-.1,.1),gr:-.3,dr:.97,l:.4+Math.random()*.6,ml:1.1,r:1,g:.4+Math.random()*.35,b:.06});
  if(S.t%10==0)FX15.steam(f.x+rnd(-1,1),.6,f.z+rnd(-1,1),1,[.06,.05,.05]);
  if(S.t%14==0&&jfD22(f)<12)burst(1400+Math.random()*1800,.7,.05,.06+Math.random()*.06,'sfx','bandpass');
  if(f.own&&f.t%30==0){const W=WP[f.e&&f.e.t]||WP.lider,dm=Math.max(3,Math.round(W.dmg*.28));for(const T of jfTargets22())if(Math.hypot(T.x-f.x,T.z-f.z)<1.65)hurtP(T,dm,f.e)}
  if(f.t<=0){f.sp.forEach(s=>scene.remove(s));JF22.F.splice(i,1)}}}
/* ---------- golpe al suelo: más daño, onda expansiva y escombros ---------- */
function jfWave22(x,z,s,col){s=s||1;const m=new THREE.Mesh(JFG22.ring,new THREE.MeshBasicMaterial({color:col||0xffd8a0,transparent:true,opacity:.75,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));
 m.position.set(x,.07,z);jfAdd22(m);JF22.L.push({m,t:0,s});
 const n=Math.round((PERF?6:14)*s);for(let i=0;i<n;i++){const r=new THREE.Mesh(JFG22.rock,JFM22.rock),a=Math.random()*6.283,sp=rnd(.03,.09)*s;r.position.set(x+Math.cos(a)*.7,.12,z+Math.sin(a)*.7);r.scale.setScalar(rnd(.6,1.5));jfAdd22(r);
  JF22.D.push({m:r,vx:Math.cos(a)*sp,vz:Math.sin(a)*sp,vy:rnd(.06,.17)*s,rx:rnd(-.3,.3),rz:rnd(-.3,.3),l:100})}}
const _sfx22=slamFx;slamFx=function(x,z){_sfx22(x,z);try{jfWave22(x,z,1);FX15.puff(x,z,PERF?6:14)}catch(er){console.warn(er)}};
bossSlam=function(e){slamFx(e.x,e.z);if(NET.role=='host')netSend({t:'e',k:'slam',x:nr2(e.x),z:nr2(e.z)});const R=5.6,mx=Math.round(34*((WP[e.t]||WP.jefe).dmg/27)),
 hit1=T=>{const d=Math.hypot(T.x-e.x,T.z-e.z);if(d<R)hurtP(T,Math.max(4,Math.round(mx*(1-d/(R+1.8)))),e);return d};
 if(!S.down&&S.st=='play'){const d=hit1(S);if(d<R&&d>.01)mv(S,(S.x-e.x)/d*.8,(S.z-e.z)/d*.8,.3)}if(NET.role=='host')for(const p of NET.P.values())if(!p.down)hit1(p)};
/* ---------- furia ---------- */
function jfGrowl22(e){if(!AC||AC.state!='running'||jfD22(e)>22)return;const t=AC.currentTime,f=AC.createBiquadFilter(),g=AC.createGain();f.type='lowpass';f.frequency.value=760;f.Q.value=5;
 g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(.55,t+.08);g.gain.setValueAtTime(.55,t+1);g.gain.exponentialRampToValueAtTime(.001,t+1.45);f.connect(g);g.connect(bs.sfx);
 for(const[a,b,ty]of[[68,52,'sawtooth'],[71,49,'square'],[103,80,'sawtooth']]){const o=AC.createOscillator();o.type=ty;o.frequency.setValueAtTime(a,t);o.frequency.linearRampToValueAtTime(a*1.35,t+.35);o.frequency.linearRampToValueAtTime(b,t+1.35);o.connect(f);o.start(t);o.stop(t+1.5)}
 const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const nf=AC.createBiquadFilter();nf.type='bandpass';nf.frequency.value=950;nf.Q.value=1.4;const ng=AC.createGain();ng.gain.setValueAtTime(0,t);ng.gain.linearRampToValueAtTime(.32,t+.1);ng.gain.exponentialRampToValueAtTime(.001,t+1.35);n.connect(nf);nf.connect(ng);ng.connect(bs.sfx);n.start(t);n.stop(t+1.4)}
function jfRage22(e,own){if(e.rage22)return;e.rage22=1;e.rg22=80;
 const ln=e.t=='jefe'?'{C}: "¡Basta de juegos, cuarenta y siete! ¡Esta fábrica es MÍA!"':e.t=='lider'?'{L}: "¡No me vas a quitar nada más!"':'{D}: "¡Mis páginas! ¡Me las vas a pagar con sangre!"';
 say(castTxt(ln),360);try{H('shout',e)}catch(er){}jfGrowl22(e);jfWave22(e.x,e.z,.7,0xff3a20);FX15.spark(e.x,1.2,e.z,PERF?10:28,1.3);FX15.steam(e.x,1.6,e.z,PERF?3:6,[.12,.03,.02]);
 const d=jfD22(e);if(d<12)S.shk=Math.max(S.shk||0,d<5?16:8);if(own&&NET.role=='host')netSend({t:'e',k:'jr22',i:e.nid})}
/* ---------- lanzamientos ---------- */
function jfThrow22(e,T){const k=e.t=='lider'?'m':e.t=='escritor'?'i':'c';let tx=T.x,tz=T.z;if(T===S&&_ipx!=null){const L=k=='m'?22:12;tx+=(S.x-_ipx)*L;tz+=(S.z-_ipz)*L}
 const d=Math.hypot(tx-e.x,tz-e.z)||1,a0=Math.atan2(tx-e.x,tz-e.z),fan=k=='i'?[-.24,0,.24]:k=='c'&&e.rage22?[-.15,.15]:[0];
 for(const da of fan){const x2=e.x+Math.sin(a0+da)*d,z2=e.z+Math.cos(a0+da)*d;jfLaunch22(k,e,e.x,e.z,x2,z2);if(NET.role=='host')netSend({t:'e',k:'jt22',i:e.nid,q:k,x:nr2(e.x),z:nr2(e.z),tx:nr2(x2),tz:nr2(z2)})}}
/* ---------- IA extra (anfitrión o solo). Devuelve true para saltarse la IA original en este paso ---------- */
function jfPre22(e,T,d,W,dx,dz){const face=()=>{e.m.rotation.y=Math.atan2(dx,dz)};
 if(e.t=='escritor')return jfPreE22(e,T,d,W,dx,dz,face);
 if(e.t=='lider'&&(!e.aw||e.app>0))return false;
 if(e.rg22>0){e.rg22--;face();return true}
 if(!e.rage22&&e.hp/W.hp<.35&&!(e.sl>0)&&!(e.chg>0)&&!e.hitAt){jfRage22(e,true);return true}
 if(e.chw22>0){e.chw22--;face();if(S.t%3==0)FX15.puff(e.x+rnd(-.2,.2),e.z+rnd(-.2,.2),2);if(e.chw22==0){const k=(e.rage22?1.25:1)*.11;e.cvx=dx/(d||1)*k;e.cvz=dz/(d||1)*k}return true}
 if(e.tw22>0){e.tw22--;face();if(e.tw22==0){jfThrow22(e,T);e.tr22=10}return true}
 if(e.tr22>0)e.tr22--;
 if(e.rage22){if(e.cd>0&&Math.random()<.5)e.cd--;if(d>W.rng*.8&&!(e.chg>0)&&!(e.sl>0)&&!e.hitAt)mv(e,dx/(d||1)*W.spd*.35,dz/(d||1)*W.spd*.35,.45)}
 /* combo: hasta dos golpes más; el último es un mazazo */
 if(e.cb22>0&&e.atk<=0&&!e.hitAt&&!(e.sl>0)&&!(e.chg>0)&&S.t>=e.cbw22){if(d<W.rng*1.2){e.cb22--;e.atk=20;e.pp=!e.pp;e.hitAt=9;e.cd=W.cd;e.cbw22=S.t+37;
   if(!e.cb22){e.hv22=S.t+9;if(NET.role=='host')netSend({t:'e',k:'jh22',i:e.nid})}if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:e.pp?1:0});face();return true}e.cb22=0}
 /* lanzamiento a media distancia */
 if(e.th22==null)e.th22=180;if(e.th22>0)e.th22--;
 else if(d>5&&d<13&&!(e.sl>0)&&!(e.chg>0)&&!e.hitAt&&e.atk<=0&&los(e.x,e.z,T.x,T.z)){e.tw22=28;e.th22=e.rage22?200:320;try{H('shout',e)}catch(er){}if(NET.role=='host')netSend({t:'e',k:'jw22',i:e.nid});face();return true}
 return false}
function jfPost22(e,T,d,W){if(e.t=='escritor'||e.t=='lider'&&(!e.aw||e.app>0))return;
 if(e.atk==20&&e.hitAt==14&&!(e.cb22>0)){e.cb22=Math.random()<(e.rage22?.7:.45)?2:0;e.cbw22=S.t+37}
 if(e.chg==38&&!e.chw22s){e.chw22=14;e.chw22s=1;if(NET.role=='host')netSend({t:'e',k:'jc22',i:e.nid})}else if(!(e.chg>0))e.chw22s=0;
 if(e.hv22&&S.t>e.hv22+2)e.hv22=0}
function jfPreE22(e,T,d,W,dx,dz,face){if(!e.aw)return false;
 if(!e.vuln){const left=e.pg21?e.pg21.filter(p=>p.on).length:6;if(left<=3&&e.dr21!=null)e.dr21+=.6;return false}
 if(!e.rage22){jfRage22(e,true);return true}
 if(e.rg22>0){e.rg22--;face();return true}
 if(e.hp>0&&e.hp<1e5)e.rhp=e.hp;
 if(e.iw22>0){e.iw22--;e.cast21=6;face();if(e.iw22==0)jfThrow22(e,T);return true}
 if((e.ic22=(e.ic22||0)+1)>=100&&d>2&&d<12&&los(e.x,e.z,T.x,T.z)){e.ic22=0;e.iw22=22;if(NET.role=='host')netSend({t:'e',k:'jw22',i:e.nid,q:'i'});return true}
 if(e.ph=='lunge'||e.ph=='back'){const s=e.ph=='back'?-1:1;mv(e,s*dx/(d||1)*W.spd*.6,s*dz/(d||1)*W.spd*.6,.3)}
 if(e.cd>0&&Math.random()<.4)e.cd--;return false}
let JFin22=null;
const _bu22=bossUpd;bossUpd=function(e,T,d,W,dx,dz){if((S.bph||0)<2)return _bu22(e,T,d,W,dx,dz);JFin22=e;try{if(!jfPre22(e,T,d,W,dx,dz))_bu22(e,T,d,W,dx,dz);jfPost22(e,T,d,W)}finally{JFin22=null}};
const _b2u22=boss2Upd;boss2Upd=function(e,T,d,W,dx,dz){if(e.gone22)return;JFin22=e;try{if(!jfPre22(e,T,d,W,dx,dz))_b2u22(e,T,d,W,dx,dz);jfPost22(e,T,d,W)}finally{JFin22=null}};
/* daño: el drenaje del escritor sube y el mazazo del combo pega más fuerte */
const _hp22j=hurtP;hurtP=function(T,d,e){if(e){if(e.t=='escritor'&&JFin22===e&&!e.vuln)d=Math.round(d*1.6);
  if(e.hv22&&e.hv22===S.t){d=Math.round(d*1.35);e.hv22=0;if(T===S){const v=Math.hypot(S.x-e.x,S.z-e.z)||1;mv(S,(S.x-e.x)/v*.7,(S.z-e.z)/v*.7,.3);S.shk=Math.max(S.shk||0,16)}
   FX15.spark(T.x,1.1,T.z,PERF?6:14,.9);if(jfD22(T)<14){snd(60,.4,.12);burst(180,.8,.3,.5,'sfx','lowpass')}}}return _hp22j(T,d,e)};
/* escritor sin páginas: fase 2 con vida propia en vez de morir de un golpe */
const _pga22=pgAll21;pgAll21=function(e){const was=e.vuln;_pga22(e);if(was)return;
 if(NET.role!='client'){e.hp=Math.max(1,WP.escritor.hp*.75);e.rhp=e.hp;e.stun=Math.max(e.stun||0,90)}
 say(castTxt('Las páginas de {D} se deshacen en el aire. Cae de rodillas... y se levanta furioso.'),360)};
const _b2b22=b2Bar;b2Bar=function(){_b2b22();const el=$('b2bar');if(el)for(const r of el.children){const f=r.firstChild;if(f&&f.textContent.indexOf('¡INDEFENSO!')>=0)f.textContent=f.textContent.replace('¡INDEFENSO!','¡FURIOSO!')}};
/* ---------- con 4 o más humanos liberados no hay pelea contra los jefes del ático ---------- */
const _b2c22=b2Check;b2Check=function(){if(S&&S.freed>=PF)return;_b2c22()};
const _b2t22=b2Trigger;b2Trigger=function(){if(S&&S.freed>=PF)return;_b2t22()};
function jfGone22(e){if(e.gone22)return;e.gone22=1;try{FX15.puff(e.x,e.z,PERF?10:24);FX15.steam(e.x,1.2,e.z,PERF?4:9,[.05,.05,.06])}catch(er){}
 if(e.pg21)for(const p of e.pg21){p.on=0;scene.remove(p.g)}scene.remove(e.m);if(e.nid!=null)NET.enMap.delete(e.nid);S.en=S.en.filter(q=>q!==e);e.hp=0;e.dead2=1;
 if(!S.jg22){S.jg22=1;say(castTxt('{L} y {D} ven a los humanos que liberaste. Bajan las armas y se pierden por el techo: esta pelea ya no es tuya.'),420)}}
function jfLeave22(){if(NET.role=='client'||!S.b2||S.freed<PF)return;const L=S.en.filter(e=>e.b2&&e.hp>0&&!e.gone22);for(const e of L){if(NET.role=='host')netSend({t:'e',k:'jg22',i:e.nid});jfGone22(e)}}
/* ---------- paso fijo: proyectiles, fuego, contadores de los clientes ---------- */
const _upd22j=upd;upd=function(){_upd22j();if(!S||S.st!='play'||paused)return;try{jfProj22();jfFireTick22();if(S.t%30==0)jfLeave22();
  if(NET.role=='client')for(const e of S.en){if(e.tw22>0&&--e.tw22==0)e.tr22=10;else if(e.tr22>0)e.tr22--;if(e.rg22>0)e.rg22--;if(e.chw22>0)e.chw22--;if(e.iw22>0){e.iw22--;e.cast21=6}if(e.hv22&&e.atk<=0&&e.hvS22!==S.t)e.hv22=0}}catch(er){console.warn(er)}};
/* ---------- red ---------- */
const _nev22j=netEvent;netEvent=function(m){if(NET.role=='client'&&NET.started&&m&&typeof m.k=='string'&&/22$/.test(m.k)){const e=m.i!=null?NET.enMap.get(m.i):null;
  try{if(m.k=='jt22')jfLaunch22(m.q,e,+m.x,+m.z,+m.tx,+m.tz);else if(e){if(m.k=='jw22'){if(m.q=='i')e.iw22=22;else e.tw22=28}else if(m.k=='jr22')jfRage22(e,false);else if(m.k=='jh22'){e.hv22=1;e.hvS22=S.t}else if(m.k=='jc22')e.chw22=14;else if(m.k=='jg22')jfGone22(e)}}catch(er){console.warn(er)}return}
 _nev22j(m)};
/* ---------- poses y efectos por cuadro ---------- */
let _jfT22=performance.now(),_jfN22=0;
function jfFrame22(){const now=performance.now(),dt=Math.min(.1,(now-_jfT22)/1000),tt=now/1000,k60=dt*60;_jfT22=now;_jfN22++;
 for(let i=JF22.L.length-1;i>=0;i--){const w=JF22.L[i];w.t+=dt;const r=.6+w.t*15*w.s;w.m.scale.set(r,1,r);w.m.material.opacity=Math.max(0,.75*(1-w.t/.42));if(w.t>.42){scene.remove(w.m);w.m.material.dispose();JF22.L.splice(i,1)}}
 for(let i=JF22.D.length-1;i>=0;i--){const b=JF22.D[i],p=b.m.position;b.vy-=.008*k60;p.x+=b.vx*k60;p.y+=b.vy*k60;p.z+=b.vz*k60;if(p.y<.04){p.y=.04;b.vy*=-.35;b.vx*=.6;b.vz*=.6;b.rx*=.6;b.rz*=.6}
  b.m.rotation.x+=b.rx*k60;b.m.rotation.z+=b.rz*k60;b.l-=k60;if(b.l<25)b.m.scale.multiplyScalar(.96);if(b.l<=0){scene.remove(b.m);JF22.D.splice(i,1)}}
 for(const f of JF22.F){const fade=Math.min(1,f.t/60);for(const s of f.sp){const q=.75+.35*Math.sin(tt*14+s.ph)+.15*Math.random();s.scale.set(.55*s.b*q*fade,.85*s.b*q*fade,1);s.position.y=.38*s.b*q*fade}}
 for(const p of JF22.P)if(p.m.fl){const q=.85+.3*Math.random();p.m.fl.scale.set(.22*q,.3*q,1)}
 if(!S||!S.en)return;
 for(const e of S.en){if(!JFB22.has(e.t)||e.hp<=0)continue;const m=e.m;if(!m||!m.body)continue;const sc=m.scale.x||1;
  /* aviso del golpe al suelo */
  if(e.sl>14&&!(e.app>0)){if(!m.wr22){const g=new THREE.Group(),r=new THREE.Mesh(JFG22.ring,new THREE.MeshBasicMaterial({color:0xff1408,transparent:true,opacity:.6,depthWrite:false,side:THREE.DoubleSide,fog:false})),c=new THREE.Mesh(JFG22.disc,new THREE.MeshBasicMaterial({color:0xd00a04,transparent:true,opacity:.25,depthWrite:false,side:THREE.DoubleSide,fog:false}));g.add(r,c);g.r=r;g.c=c;m.add(g);m.wr22=g}
   const g=m.wr22,u=Math.min(1,(54-e.sl)/40),R=5.6/sc;g.visible=true;g.position.y=(.06-m.position.y)/sc;g.r.scale.set(R,1,R);g.c.scale.set(R*u,1,R*u);g.r.material.opacity=.5+.35*Math.abs(Math.sin(tt*12));g.c.material.opacity=.16+.26*u}
  else if(m.wr22)m.wr22.visible=false;
  /* aviso de la embestida */
  if(e.chw22>0){if(!m.cw22){const s=new THREE.Mesh(JFG22.strip,new THREE.MeshBasicMaterial({color:0xff1408,transparent:true,opacity:.5,depthWrite:false,side:THREE.DoubleSide,fog:false}));m.add(s);m.cw22=s}
   const s=m.cw22;s.visible=true;s.position.y=(.07-m.position.y)/sc;s.scale.set(1/sc,1,4.6/sc);s.material.opacity=.35+.4*Math.abs(Math.sin(tt*16));
   m.lR.rotation.x=-.5+Math.sin(tt*22)*.5;m.body.rotation.x=.35;if(m.head)m.head.rotation.x=.25}
  else if(m.cw22)m.cw22.visible=false;
  /* polvo al embestir y pisadas pesadas */
  if((e.chg>0||e.chg21>0)&&_jfN22%3==0)FX15.puff(m.position.x,m.position.z,2);
  const ox=e.px22==null?m.position.x:e.px22,oz=e.pz22==null?m.position.z:e.pz22;e.st22=(e.st22||0)+Math.min(.5,Math.hypot(m.position.x-ox,m.position.z-oz));e.px22=m.position.x;e.pz22=m.position.z;
  if(e.st22>1.15){e.st22=0;FX15.puff(m.position.x,m.position.z,1);if(e.t!='escritor'&&jfD22(e)<10)snd(46,.14,.045)}
  /* preparar y soltar el lanzamiento */
  if(e.tw22>0){const k=1-e.tw22/28;m.aR.rotation.x=-.5-2.3*k;m.aR.rotation.z=-.3*k;m.aRf.rotation.x=-.7*k;m.body.rotation.y=.45*k;m.body.rotation.x=-.12*k;m.aL.rotation.x=-.7*k;if(m.head)m.head.rotation.x=-.12*k}
  else if(e.tr22>0){const k=e.tr22/10;m.aR.rotation.x=.9*k-.35;m.aR.rotation.z=0;m.aRf.rotation.x=-.2;m.body.rotation.y=-.4*k;m.body.rotation.x=.2*k}
  /* rugido de furia */
  if(e.rg22>0&&!(e.stun>0)){const a=e.rg22,k=Math.min(1,(80-a)/10)*Math.min(1,a/10);m.aL.rotation.x=m.aR.rotation.x=-1.9*k;m.aL.rotation.z=.9*k;m.aR.rotation.z=-.9*k;m.aLf.rotation.x=m.aRf.rotation.x=-.5*k;
   m.body.rotation.x=-.32*k+Math.sin(tt*40)*.025*k;if(m.head){m.head.rotation.x=-.55*k;m.head.rotation.z=Math.sin(tt*30)*.06*k}if(_jfN22%2==0)FX15.steam(m.position.x,1.7,m.position.z,1,[.1,.04,.03])}
  /* mazazo: brazos arriba y golpe hacia abajo */
  if(e.hv22&&e.atk>0){const u=(20-e.atk)/20;if(u<.45){const k=u/.45;m.aR.rotation.x=m.aL.rotation.x=-2.9*k;m.aRf.rotation.x=m.aLf.rotation.x=-.3*k;m.body.rotation.x=-.22*k}else{const k=(u-.45)/.55;m.aR.rotation.x=m.aL.rotation.x=-2.9+3.4*k;m.body.rotation.x=-.22+.7*k}}
  /* retroceso al recibir un golpe */
  const hp=e.t=='escritor'?(e.hp<1e5?e.hp:e.rhp):e.hp;if(e.lh22!=null&&hp<e.lh22-.01)e.fl22=8;e.lh22=hp;
  if(e.fl22>0){e.fl22=Math.max(0,e.fl22-k60);const k=e.fl22/8;m.body.rotation.x=-.24*k;if(m.head)m.head.rotation.x=-.3*k}
  /* furia: aura roja, brasas y vapor */
  if(e.rage22){if(!m.au22){const s=new THREE.Sprite(JFM22.aura.clone());s.position.y=1.05/sc;s.scale.set(2.9/sc,3.3/sc,1);m.add(s);m.au22=s}m.au22.visible=m.visible;m.au22.material.opacity=.36+.12*Math.sin(tt*7)+.06*Math.random();
   if(Math.random()<(PERF?.3:.65))FX15.SP.add({x:m.position.x+rnd(-.35,.35),y:rnd(.3,1.8),z:m.position.z+rnd(-.35,.35),vx:rnd(-.2,.2),vy:rnd(.4,1.1),vz:rnd(-.2,.2),gr:-.4,dr:.97,l:.5+Math.random()*.5,ml:1,r:1,g:.2+Math.random()*.3,b:.05});
   if(_jfN22%20==0)FX15.steam(m.position.x,1.65,m.position.z,1,[.09,.06,.06])}}}
const _v15f22j=v15frame;v15frame=function(){_v15f22j();try{jfFrame22()}catch(er){console.warn(er)}};
const _in22j=init;init=function(){_in22j();for(const p of JF22.P)scene.remove(p.m);JF22.P.length=0;for(const f of JF22.F)f.sp.forEach(s=>scene.remove(s));JF22.F.length=0;
 for(const w of JF22.L)scene.remove(w.m);JF22.L.length=0;for(const b of JF22.D)scene.remove(b.m);JF22.D.length=0};
