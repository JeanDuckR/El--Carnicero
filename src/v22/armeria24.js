/* ===================== v25: armería del Endless (armaduras, escudos, accesorios, magia y brujos elementales) =====================
   Solo en el modo Endless. Tras superar las oleadas 10, 20, 30… el descanso dura 25 s y la tecla B (o el botón) abre
   la ARMERÍA en vez de la expendedora (desde ahí se puede ir a la expendedora). Se paga con las monedas de la partida
   (en co-op las del equipo: el cliente pide `ab24` y el anfitrión valida y descuenta) y todo dura hasta que termina
   la partida. Lo comprado se puede volver a equipar gratis en la armería.
   - Armaduras (ARM24): cuero, malla, hierro, placas del carnicero, capa de sombra, túnica de mago y túnicas de
     fuego/hielo/tierra/aire. Mago: magia +10 %, física 5 %, mágica 20 %. Túnica elemental: su elemento +30 % y el resto
     +10 % de daño, resistencia 50 % a su elemento y 10 % a los demás, física 5 % y no sufre el efecto de su elemento.
     Hierro: velocidad −10 %, ataque −10 %, vida +50, física 30 %.
   - Escudos (SH24): protegen de lo que llega por delante (±70°): madera, hierro, rúnico (también magia y +25 % de
     maná) y púas (devuelve parte de los golpes cuerpo a cuerpo). Se ven en primera persona y en el avatar.
   - Accesorios (AC24): amuleto de maná, anillo de sangre, botas, guantes (se acumulan).
   - Armas (MW24, entran en PW y PWK; Q/rueda/ARMA las cambian): varitas y bastones de los cuatro elementos (gastan
     maná: barra azul bajo la vida, 100 + accesorios, se recarga sola), hacha de guerra (cuerpo a cuerpo) y ballesta
     (perfora, sin munición). Fuego quema, hielo frena (el bastón congela), tierra empuja (el bastón levanta púas en
     línea) y aire atraviesa (el bastón lanza un tornado que arrastra).
   - Brujos elementales (brujo_f/h/t/a, desde la oleada 11 y la oleada especial AQUELARRE): lanzan orbes de su
     elemento. El explosivo hace daño de fuego. El daño que llega a un jugador lleva su tipo y de dónde viene (DT24);
     en co-op viaja en el evento 'hurt' (campos el, ax, az, ml) y cada jugador aplica sus propias resistencias.
   Red: proyectiles mágicos = acción `mg24` del cliente (el anfitrión valida y hace el daño) y evento `mg24` para que
   todos los vean; estados de enemigos `st24`; reflejo del escudo de púas `rf24`; equipo de cada jugador en el campo
   `ag` (armadura,escudo) de los mensajes 'p'. Nada de esto cambia NETV (campos y mensajes nuevos, versión sin publicar). */
const AM24={P:[],fx:[],id:1,mreg:.15,agN:0,hk:''};
const G24={arm:'',sh:'',own:new Set(),acc:new Set(),hpB:0,st:null};
const DT24={el:null,ax:null,az:null,ml:0,e:null};
const ELN24={f:'fuego',h:'hielo',t:'tierra',a:'aire'},ELC24={f:0xff5a1a,h:0x8adcff,t:0xc08a48,a:0xa8f4d8};
const ARM24={
 cuero:{n:'Armadura de cuero',p:70,ph:.10,spd:.05,c:0x7a4a26,d:'Ligera: casi no pesa.'},
 malla:{n:'Cota de malla',p:140,ph:.18,mr:.05,spd:-.05,c:0x9aa0a8,d:'Anillos de acero entrelazados.'},
 hierro:{n:'Armadura de hierro',p:220,ph:.30,hp:50,spd:-.10,asp:-.10,c:0x6c737c,d:'Pesada pero muy resistente.'},
 placas:{n:'Placas del carnicero',p:480,ph:.45,hp:80,spd:-.20,asp:-.15,c:0x3a3c42,t:0x8a1010,d:'Acero de la sala de despiece. Un tanque.'},
 sombra:{n:'Capa de sombra',p:260,ph:.05,spd:.12,asp:.15,dg:.15,c:0x1c1a24,d:'Para los que no se dejan tocar.'},
 mago:{n:'Túnica de mago',p:200,ph:.05,mr:.20,md:.10,c:0x3a2a7a,d:'Para todas las magias.'},
 mago_f:{n:'Túnica de fuego',p:340,ph:.05,mr:.10,md:.10,el:'f',c:0x8a1a10},
 mago_h:{n:'Túnica de hielo',p:340,ph:.05,mr:.10,md:.10,el:'h',c:0x2a6a9a},
 mago_t:{n:'Túnica de tierra',p:340,ph:.05,mr:.10,md:.10,el:'t',c:0x5a4220},
 mago_a:{n:'Túnica de aire',p:340,ph:.05,mr:.10,md:.10,el:'a',c:0x5a8a80}};
const SH24={
 madera:{n:'Escudo de madera',p:60,fph:.15,c:0x7a5030,d:'Tapa algo de lo que viene de frente.'},
 hierro:{n:'Escudo de hierro',p:150,fph:.30,spd:-.05,c:0x80868e,d:'Pesa, pero aguanta.'},
 runico:{n:'Escudo rúnico',p:240,fph:.10,fmr:.25,mreg:.25,c:0x34345a,g:0x8a7aff,d:'Runas que tragan magia.'},
 puas:{n:'Escudo de púas',p:280,fph:.20,rf:.04,c:0x4a3a30,d:'Quien te pega de cerca se pincha.'}};
const AC24={
 amuleto:{n:'Amuleto de maná',p:150,mn:40,mreg:.30,d:'+40 de maná máximo y +30 % de recarga.'},
 anillo:{n:'Anillo de sangre',p:140,hp:30,d:'+30 de vida máxima.'},
 botas:{n:'Botas de corredor',p:120,spd:.08,d:'+8 % de velocidad.'},
 guantes:{n:'Guantes del verdugo',p:160,asp:.10,d:'+10 % de velocidad de ataque.'}};
const MW24={
 v_fuego:{n:'Varita de fuego',ic:'🔥',mag:'f',k:'bolt',dmg:2.2,cd:18,mn:7,v:.5,p:120,d:'Bola rápida que quema.'},
 v_hielo:{n:'Varita de hielo',ic:'❄️',mag:'h',k:'bolt',dmg:1.7,cd:18,mn:7,v:.5,p:120,d:'Esquirla que frena a la mitad.'},
 v_tierra:{n:'Varita de tierra',ic:'🪨',mag:'t',k:'bolt',dmg:2.8,cd:26,mn:9,v:.42,kb:1.1,p:120,d:'Piedra que empuja lejos.'},
 v_aire:{n:'Varita de aire',ic:'🌪️',mag:'a',k:'bolt',dmg:1.5,cd:13,mn:5,v:.62,pc:3,p:120,d:'Ráfaga que atraviesa a 3.'},
 b_fuego:{n:'Bastón de fuego',ic:'🔥',mag:'f',k:'ball',dmg:4.5,cd:52,mn:24,v:.34,R:2.6,p:260,d:'Bola de fuego que explota y quema.'},
 b_hielo:{n:'Bastón de hielo',ic:'❄️',mag:'h',k:'nova',dmg:2.5,cd:56,mn:24,v:.38,R:2.6,p:260,d:'Estalla y congela 2,5 s.'},
 b_tierra:{n:'Bastón de tierra',ic:'🪨',mag:'t',k:'line',dmg:3.8,cd:60,mn:26,L:9,p:260,d:'Púas en línea recta (9 m) que aturden.'},
 b_aire:{n:'Bastón de aire',ic:'🌪️',mag:'a',k:'torn',dmg:.07,cd:75,mn:30,v:.12,life:150,R:1.7,p:260,d:'Tornado que arrastra y golpea.'},
 hacha:{n:'Hacha de guerra',ic:'🪓',dmg:2.6,rng:2.6,arc:.4,cd:32,kb:1.1,p:170,d:'Golpe amplio y pesado.'},
 ballesta:{n:'Ballesta',ic:'🏹',pj:1,k:'bolt',dmg:3.2,cd:40,v:.9,pc:2,p:210,d:'Virote que atraviesa a 2. Sin munición.'}};
for(const k in MW24){PW[k]=Object.assign({en24:1,rng:2.3,arc:.4,kb:.5},MW24[k]);PWK.push(k)}
/* brujos elementales */
for(const[k,el]of[['brujo_f','f'],['brujo_h','h'],['brujo_t','t'],['brujo_a','a']]){WP[k]={ranged:1,rng:12,keep:7,dmg:11,cd:118,spd:.027,hp:3,el};WP0[k]=JSON.parse(JSON.stringify(WP[k]));TY24.push(k);EL24[k]=['basic',1]}
/* la rotación de oleadas especiales usa todas las de TH24 (antes estaba fija en 4): la 25 es AQUELARRE */
enTheme24=function(n){return n%5==0&&!(n>=100&&n%10==0)?TH24[(n/5-1)%TH24.length]:null};
TH24.push(['AQUELARRE',[['brujo_f',2],['brujo_h',2],['brujo_t',2],['brujo_a',2],['corredor',2]]]);
/* ---------- estadísticas del equipo ---------- */
function gst24(){if(G24.st)return G24.st;const s={ph:0,mr:0,er:{},md:0,ed:{},spd:0,asp:0,hp:0,mn:0,mreg:0,dg:0,imm:''};
 const add=o=>{if(!o)return;for(const k of['ph','mr','md','spd','asp','hp','mn','mreg','dg'])if(o[k])s[k]+=o[k];if(o.el){s.imm=o.el;s.er[o.el]=.5;s.ed[o.el]=.3}};
 add(ARM24[G24.arm]);add(SH24[G24.sh]);for(const k of G24.acc)add(AC24[k]);return G24.st=s}
function resEl24(s,el){return s.er[el]!=null?s.er[el]:s.mr}
function mdEl24(s,el){return s.ed[el]!=null?s.ed[el]:s.md}
function cdMul24(){return EN24.on?1/Math.max(.5,1+gst24().asp):1}
function aoOpen24(){const A=EN24;return!!(A.on&&A.st=='rest'&&A.w>0&&A.w%10==0)}
function gEquip24(){G24.st=null;const s=gst24();if(S&&S.mhp){const dh=s.hp-G24.hpB;if(dh){S.mhp+=dh;S.hp=dh>0?S.hp+dh:Math.min(S.hp,S.mhp);G24.hpB=s.hp}}
 S.mmn=100+s.mn;if(S.mn==null)S.mn=S.mmn;S.mn=Math.min(S.mn,S.mmn);S.spm24=Math.max(.4,1+s.spd)*(S.sl24>0?.6:1);try{gVis24()}catch(e){console.warn(e)}}
function gReset24(){G24.arm='';G24.sh='';G24.own.clear();G24.acc.clear();G24.hpB=0;G24.st=null;for(const P of AM24.P)try{scene.remove(P.m)}catch(e){}AM24.P.length=0;for(const f of AM24.fx)try{scene.remove(f.m)}catch(e){}AM24.fx.length=0;
 if(S){S.mmn=100;S.mn=100;S.bn24=0;S.sl24=0;S.spm24=1}try{gVis24()}catch(e){}}
/* ---------- daño que recibe el jugador: tipo, escudo frontal, resistencias y efectos ---------- */
const _hp24a=hurtP;hurtP=function(T,d,e){const set=DT24.ax==null&&!DT24.el;
 if(set&&e){DT24.ax=e.x;DT24.az=e.z;DT24.e=e;const W=WP[e.t];DT24.ml=W&&!W.ranged?1:0;if(e.t=='explosivo'){DT24.el='f';DT24.ml=0}}
 try{return _hp24a(T,d,e)}finally{if(set){DT24.el=null;DT24.ax=DT24.az=null;DT24.ml=0;DT24.e=null}}};
const _bh24a=bulHit;bulHit=function(b){if(DT24.ax!=null||DT24.el)return _bh24a(b);DT24.ax=b.x-b.vx*8;DT24.az=b.z-b.vz*8;try{return _bh24a(b)}finally{DT24.ax=DT24.az=null}};
const _hu24a=hurt;hurt=function(d){if(EN24.on&&d>0&&S.st=='play'&&!S.down&&!(S.inv>0)){const s=gst24();
  if(!DT24.el&&s.dg&&Math.random()<s.dg){S.inv=20;fxTxt24('¡Esquivado!','#c8b0ff');snd(1200,.05,.03);return}
  d=dmgIn24(d,s)}return _hu24a(d)};
function dmgIn24(d,s){const el=DT24.el;let r=el?resEl24(s,el):s.ph||0;const sh=SH24[G24.sh];
 if(sh&&DT24.ax!=null){const[fx,fz]=fwd(),dx=DT24.ax-S.x,dz=DT24.az-S.z,l=Math.hypot(dx,dz)||1;if((dx*fx+dz*fz)/l>.34){const b=el?(sh.fmr||0):(sh.fph||0);if(b>0){r+=b;AM24.blk=8;snd(el?700:320,.07,.05)}
   if(sh.rf&&DT24.ml&&DT24.e&&DT24.e.hp>0)rf24(DT24.e,d*sh.rf)}}
 r=Math.min(.85,r);if(el)stIn24(el,s);S.lastEl24=el||'';return d*(1-r)}
function stIn24(el,s){if(s.imm===el)return;const dx=S.x-(DT24.ax!=null?DT24.ax:S.x),dz=S.z-(DT24.az!=null?DT24.az:S.z),l=Math.hypot(dx,dz)||1;
 if(el=='f')S.bn24=150;else if(el=='h')S.sl24=120;else if(el=='t')mv(S,dx/l*.9,dz/l*.9,.3);else if(el=='a')mv(S,dx/l*1.4,dz/l*1.4,.3)}
function rf24(e,amt){if(NET.role=='client'){netSend({t:'a',k:'rf24',n:e.nid,d:nr2(amt)});return}dmgE24(e,amt,NET.id,e.x-S.x,e.z-S.z);kill24();try{FX15.spark(e.x,1.1,e.z,6,.8)}catch(er){}}
/* daño directo al jugador sin pausa de invulnerabilidad (quemadura) */
function burnP24(x){if(S.down||S.st!='play'||x<=0)return;if(S.hp-x<=0){S.inv=0;const el=DT24.el;DT24.el=null;try{_hu24a(x)}finally{DT24.el=el}return}S.hp-=x;const hu=$('hurt');if(hu){hu.style.opacity=.22;setTimeout(()=>hu.style.opacity=0,120)}}
function fxTxt24(t,c){const d=document.createElement('div');d.className='fx24';d.textContent=t;d.style.color=c||'#fff';document.body.appendChild(d);setTimeout(()=>d.remove(),900)}
/* ---------- daño a enemigos (anfitrión o solo) ---------- */
function dmgE24(e,d,by,dx,dz){if(!e||e.hp<=0||prot22(e))return false;e.hp-=d;e.hit=12;e.lastBy=by;const l=Math.hypot(dx||0,dz||0)||1;
 if(e.hp>0){H('scream',e);bleed(e.x,1.25,e.z,8,(dx||0)/l,(dz||0)/l);netHitEv(e,(dx||0)/l,(dz||0)/l)}return true}
function kill24(){let k=0;for(const e of S.en)if(e.hp<=0&&!e.kd24){e.kd24=1;S.kills++;H('death',e);bleed(e.x,1.25,e.z,24,0,0);netHitEv(e,0,0);k++}
 if(k)S.en=S.en.filter(e=>{if(e.hp<=0){die(e);return false}return true})}
function stE24(e,s,t){if(!e||e.hp<=0)return;const f=s=='b'?'bn24':s=='s'?'sl24':'fr24',was=e[f]>0;e[f]=Math.max(e[f]||0,t);if(s=='f')e.stun=Math.max(e.stun||0,t);if(!was&&NET.role=='host')netSend({t:'e',k:'st24',i:e.nid,s,t})}
const _mv24a=mv;mv=function(o,dx,dz,r){if(o&&o!==S&&o.en24){if(o.fr24>0)return;if(o.sl24>0){dx*=.5;dz*=.5}}return _mv24a(o,dx,dz,r)};
/* ---------- proyectiles: los ven todos; el daño lo hace el anfitrión (o el juego solo) ---------- */
const PJG24={core:new THREE.SphereGeometry(.09,10,8),glow:new THREE.SphereGeometry(.24,10,8),rock:new THREE.DodecahedronGeometry(.14,0),
 shard:new THREE.OctahedronGeometry(.13,0).scale(.6,.6,1.8),bolt:new THREE.CylinderGeometry(.014,.014,.55,6).rotateX(Math.PI/2),
 torn:new THREE.ConeGeometry(.95,2.3,14,1,true).rotateX(Math.PI).translate(0,1.15,0),spike:new THREE.ConeGeometry(.17,.95,6).translate(0,.47,0),boom:new THREE.SphereGeometry(1,16,12)};
const PJM24={};function pjMat24(el,k){const id=el+k;if(PJM24[id])return PJM24[id];const c=el?ELC24[el]:0x9a7a50;
 return PJM24[id]=k=='glow'||k=='soft'||k=='torn'||k=='boom'?new THREE.MeshBasicMaterial({color:c,transparent:true,opacity:k=='torn'?.32:k=='soft'?.16:.38,blending:THREE.AdditiveBlending,depthWrite:false,side:k=='torn'?THREE.DoubleSide:THREE.FrontSide,fog:false})
  :k=='spike'?new THREE.MeshStandardMaterial({color:0x6a4a2a,roughness:.9}):new THREE.MeshBasicMaterial({color:k=='bolt'?0xc8b080:c,fog:false})}
function pjMesh24(P){const g=new THREE.Group(),el=P.el;
 if(P.k=='torn'){const a=new THREE.Mesh(PJG24.torn,pjMat24(el,'torn')),b=new THREE.Mesh(PJG24.torn,pjMat24(el,'torn'));b.scale.set(.6,.85,.6);g.add(a,b);g.ta=a;g.tb=b;g.position.y=0}
 else if(!el){g.add(new THREE.Mesh(PJG24.bolt,pjMat24('', 'bolt')));g.rotation.y=Math.atan2(P.vx,P.vz);g.position.y=1.3}
 else{const c=new THREE.Mesh(el=='t'?PJG24.rock:el=='h'?PJG24.shard:PJG24.core,pjMat24(el,'core'));if(el=='h')c.rotation.y=Math.atan2(P.vx,P.vz);g.add(c);const gl=new THREE.Mesh(PJG24.glow,pjMat24(el,'glow'));if(P.k=='ball'||P.k=='nova'||P.en)gl.scale.setScalar(1.5);g.add(gl);g.core=c;g.position.y=P.en?1.25:1.3}
 g.position.x=P.x;g.position.z=P.z;return g}
function pjCast24(k,x,z,a,by,mul,auth){const W=PW[k];if(!W)return;const el=W.mag||'',ux=Math.cos(a),uz=Math.sin(a);
 if(W.k=='line')return quake24(x,z,ux,uz,W,by,mul,auth);
 const sx=x+ux*.5,sz=z+uz*.5,P={id:AM24.id++,x:sx,z:sz,vx:ux*W.v,vz:uz*W.v,k:W.k,w:k,el,by,mul:mul||1,auth,life:W.life||Math.round(16/W.v),pc:W.pc||1,hs:new Set(),dmg:W.dmg,t:0};
 P.m=pjMesh24(P);scene.add(P.m);AM24.P.push(P);if(segHit22(x,z,sx,sz,0)){P.x=x;P.z=z;pjEnd24(P,true)}return P}
function eoCast24(e,a,W,auth){const ux=Math.cos(a),uz=Math.sin(a),P={id:AM24.id++,en:1,x:e.x+ux*.5,z:e.z+uz*.5,vx:ux*.17,vz:uz*.17,k:'orb',el:W.el,dmg:W.dmg,auth,life:85,src:e,hs:new Set(),t:0};
 P.m=pjMesh24(P);scene.add(P.m);AM24.P.push(P);try{snd(W.el=='h'?900:W.el=='a'?600:W.el=='t'?140:260,.12,.05)}catch(er){}return P}
function boom24(x,z,el,R){const m=new THREE.Mesh(PJG24.boom,pjMat24(el,'boom').clone());/* copia propia: cada explosión se desvanece por su cuenta */m.position.set(x,1,z);m.scale.setScalar(.2);scene.add(m);AM24.fx.push({m,t:0,max:22,k:'boom',R});
 try{FX15.puff(x,z,el=='h'?6:10)}catch(e){}const d=Math.hypot(S.x-x,S.z-z);try{snd(el=='h'?300:70,.3,Math.max(.03,.14-d*.006));if(el!='h')burst(180,.6,.25,Math.max(.1,1-d/16),'sfx','lowpass')}catch(e){}if(d<8)S.shk=Math.max(S.shk||0,8)}
function pjEnd24(P,wall){if(P.dead)return;P.dead=1;if(P.k=='ball'||P.k=='nova'){const W=PW[P.w];boom24(P.x,P.z,P.el,W.R);if(P.auth)aoe24(P,W)}else{try{FX15.spark(P.x,P.en?1.25:1.3,P.z,PERF?3:6,.6)}catch(e){}}}
function aoe24(P,W){for(const e of S.en){if(e.hp<=0)continue;const dx=e.x-P.x,dz=e.z-P.z,d=Math.hypot(dx,dz);if(d>W.R||segHit22(P.x,P.z,e.x,e.z,.04))continue;
  if(dmgE24(e,W.dmg*P.mul*(1-.45*d/W.R),P.by,dx,dz)){if(P.el=='f')stE24(e,'b',180);else if(P.el=='h')stE24(e,'f',150)}}kill24()}
function hitE24(P,e){const W=PW[P.w],dx=P.vx,dz=P.vz,l=Math.hypot(dx,dz)||1;if(!dmgE24(e,P.dmg*P.mul,P.by,dx,dz))return;
 if(P.el=='f')stE24(e,'b',180);else if(P.el=='h')stE24(e,'s',180);else if(P.el=='t')mv(e,dx/l*(W.kb||1),dz/l*(W.kb||1),.3);else if(P.el=='a')mv(e,dx/l*.5,dz/l*.5,.3)}
function quake24(x,z,ux,uz,W,by,mul,auth){let L=.6;while(L<W.L&&!segHit22(x,z,x+ux*(L+.4),z+uz*(L+.4),.05))L+=.4;
 for(let s=.9,i=0;s<=L;s+=.7,i++){const m=new THREE.Mesh(PJG24.spike,pjMat24('t','spike'));m.position.set(x+ux*s+(Math.random()-.5)*.3,0,z+uz*s+(Math.random()-.5)*.3);m.rotation.set((Math.random()-.5)*.4,Math.random()*3,(Math.random()-.5)*.4);m.scale.set(1,.01,1);scene.add(m);AM24.fx.push({m,t:-i*2,max:46,k:'spike'})}
 try{FX15.puff(x+ux*L*.5,z+uz*L*.5,8)}catch(e){}try{snd(55,.35,.12);burst(120,.7,.3,.8,'sfx','lowpass')}catch(e){}S.shk=Math.max(S.shk||0,6);
 if(!auth)return;for(const e of S.en){if(e.hp<=0)continue;const ex=e.x-x,ez=e.z-z,t=ex*ux+ez*uz;if(t<0||t>L+.5)continue;const px=ex-ux*t,pz=ez-uz*t;if(Math.hypot(px,pz)>1.1)continue;if(dmgE24(e,W.dmg*mul,by,ux,uz))e.stun=Math.max(e.stun||0,50)}kill24()}
function pjTick24(){const L=AM24.P,auth=NET.role!='client';
 for(const P of L){if(P.dead)continue;P.t++;P.life--;
  if(P.k=='torn'){const nx=P.x+P.vx,nz=P.z+P.vz;if(segHit22(P.x,P.z,nx,nz,.3)){P.vx=P.vz=0}else{P.x=nx;P.z=nz}
   if(P.auth){const W=PW[P.w];for(const e of S.en){if(e.hp<=0)continue;const dx=P.x-e.x,dz=P.z-e.z,d=Math.hypot(dx,dz);if(d<W.R){if(d>.25)mv(e,dx/d*.035,dz/d*.035,.3);if(P.t%6==0)dmgE24(e,W.dmg*6*P.mul,P.by,-dx,-dz)}}if(P.t%6==0)kill24()}
   if(P.life<=0)P.dead=1}
  else{const nx=P.x+P.vx,nz=P.z+P.vz;if(segHit22(P.x,P.z,nx,nz,0)){pjEnd24(P,true);continue}P.x=nx;P.z=nz;
   if(P.en){const T=[];if(S.st=='play'&&!S.down)T.push(S);if(auth&&NET.role=='host')for(const p of NET.P.values())if(p.x!=null&&!p.down&&performance.now()-p.seen<4000)T.push(p);
    for(const p of T){if(Math.hypot(p.x-P.x,p.z-P.z)<.5){if(P.auth){DT24.el=P.el;DT24.ax=P.x-P.vx*6;DT24.az=P.z-P.vz*6;DT24.ml=0;DT24.e=P.src;FX22.nolos=1;try{hurtP(p,P.dmg,P.src&&P.src.hp>0?P.src:null)}finally{FX22.nolos=0;DT24.el=null;DT24.ax=DT24.az=null;DT24.e=null}}pjEnd24(P);break}}}
   else for(const e of S.en){if(e.hp<=0||P.hs.has(e))continue;if(Math.hypot(e.x-P.x,e.z-P.z)<.62){P.hs.add(e);if(P.k=='ball'||P.k=='nova'){pjEnd24(P);break}if(P.auth)hitE24(P,e);try{FX15.spark(P.x,1.3,P.z,PERF?3:6,.7)}catch(er){}if(--P.pc<=0){P.dead=1;break}}}
   if(!P.dead&&P.life<=0)pjEnd24(P)}
  const m=P.m;m.position.x=P.x;m.position.z=P.z;if(P.k=='torn'){m.ta.rotation.y+=.35;m.tb.rotation.y-=.5;const k=Math.min(1,P.t/10,P.life/12);m.scale.set(k,k,k)}else if(m.core){m.core.rotation.x+=.2;m.core.rotation.z+=.13}}
 if(auth)kill24();
 for(let i=L.length-1;i>=0;i--)if(L[i].dead){try{scene.remove(L[i].m)}catch(e){}L.splice(i,1)}
 const F=AM24.fx;for(let i=F.length-1;i>=0;i--){const f=F[i];f.t++;const k=f.t/f.max;
  if(f.k=='boom'){const s=.3+(f.R||2.4)*Math.min(1,k*1.6);f.m.scale.setScalar(s);f.m.material.opacity=.42*(1-k)}
  else if(f.k=='spike'){const u=f.t<0?0:f.t<6?f.t/6:f.t>f.max-12?Math.max(0,(f.max-f.t)/12):1;f.m.scale.set(1,Math.max(.01,u),1)}
  if(f.t>=f.max){try{scene.remove(f.m);if(f.k=='boom')f.m.material.dispose()}catch(e){}F.splice(i,1)}}}
/* ---------- estados de enemigos (lógica del anfitrión; todos ven llamas, hielo y escarcha) ---------- */
const STG24={fl:new THREE.ConeGeometry(.16,.5,7).translate(0,.25,0),ice:new THREE.BoxGeometry(.9,2,.9).translate(0,1,0),ring:new THREE.RingGeometry(.4,.62,20).rotateX(-Math.PI/2)};
const STM24={fl:new THREE.MeshBasicMaterial({color:0xff7a20,transparent:true,opacity:.8,blending:THREE.AdditiveBlending,depthWrite:false,fog:false}),
 ice:new THREE.MeshBasicMaterial({color:0x9adfff,transparent:true,opacity:.34,depthWrite:false}),ring:new THREE.MeshBasicMaterial({color:0x9adfff,transparent:true,opacity:.6,side:THREE.DoubleSide,depthWrite:false})};
function stTick24(){const auth=NET.role!='client';let k=0;
 for(const e of S.en){if(e.bn24>0){e.bn24--;if(auth&&e.hp>0){e.hp-=.0075;if(e.hp<=0)k=1;if(e.bn24%30==0)try{FX15.puff(e.x,e.z,2)}catch(er){}}}if(e.sl24>0)e.sl24--;if(e.fr24>0){e.fr24--;if(auth)e.stun=Math.max(e.stun||0,2)}
  const m=e.m;if(!m)continue;
  if(e.bn24>0||m.fl24){if(!m.fl24){m.fl24=new THREE.Group();for(let i=0;i<3;i++){const f=new THREE.Mesh(STG24.fl,STM24.fl);f.position.set((i-1)*.16,.9+i%2*.25,.05);m.fl24.add(f)}m.add(m.fl24)}m.fl24.visible=e.bn24>0;if(e.bn24>0)m.fl24.children.forEach((f,i)=>{f.scale.y=.7+.5*Math.abs(Math.sin(S.t*.4+i*2))})}
  if(e.fr24>0||m.ic24){if(!m.ic24){m.ic24=new THREE.Mesh(STG24.ice,STM24.ice);m.add(m.ic24)}m.ic24.visible=e.fr24>0}
  if(e.sl24>0||m.sr24){if(!m.sr24){m.sr24=new THREE.Mesh(STG24.ring,STM24.ring);m.sr24.position.y=.05;m.add(m.sr24)}m.sr24.visible=e.sl24>0&&!(e.fr24>0)}}
 if(k)kill24()}
/* ---------- ataque: magia y ballesta (las armas de siempre tardan más o menos según la armadura) ---------- */
const _atk24a=atk;atk=function(){const W=PW[S.wep];if(W&&(W.mag||W.pj)){mgCast24(W);return}const c0=S.cd2;_atk24a();if(EN24.on&&!(c0>0)&&S.cd2>0){const m=cdMul24();if(m!==1)S.cd2=Math.max(1,Math.round(S.cd2*m))}};
function castSnd24(W){try{const el=W.mag;if(!el){snd(300,.08,.06);burst(900,.5,.1,.5,'sfx');return}snd(el=='f'?240:el=='h'?1100:el=='t'?120:700,.14,.06);burst(el=='h'?3000:el=='a'?1800:600,.6,.16,.5,'sfx')}catch(e){}}
function mgCast24(W){if(paused||S.atk>0||S.eat>0||S.cd2>0||S.st!='play'||S.down)return;const k=S.wep;
 if(W.mag&&(S.mn||0)<W.mn){if(!(S.mnw>0)){say('Sin maná: espera a que se recargue.',90);S.mnw=90}snd(150,.08,.04);S.cd2=10;return}
 if(W.mag)S.mn-=W.mn;S.cd2=Math.max(1,Math.round(W.cd*cdMul24()));S.atk=20;S.combo=S.combo?0:1;NET.aN++;
 const[fx,fz]=fwd(),a=Math.atan2(fz,fx),mul=S.dmg*(S.str||1)*(W.mag?1+mdEl24(gst24(),W.mag):1);castSnd24(W);
 if(NET.role=='client'){pjCast24(k,S.x,S.z,a,NET.id,mul,false);netSend({t:'a',k:'mg24',w:k,x:nr2(S.x),z:nr2(S.z),a:nr3(a),m:nr2(mul)})}
 else{pjCast24(k,S.x,S.z,a,NET.id,mul,true);if(NET.role=='host')netSend({t:'e',k:'mg24',w:k,x:nr2(S.x),z:nr2(S.z),a:nr3(a),b:NET.id})}}
/* orbes de los brujos (reemplaza las balas solo para los tipos con elemento) */
const _sh24a=shoot;shoot=function(e,W,angs){if(!W||!W.el)return _sh24a(e,W,angs);const T=e._T||S;e.atk=14;
 const a=angs&&angs.length?+angs[0]:Math.atan2(T.z-e.z,T.x-e.x)+(Math.random()-.5)*.06;eoCast24(e,a,W,NET.role!='client');
 if(NET.role=='host')netSend({t:'e',k:'sh',i:e.nid,a:[nr3(a)]})};
/* ---------- tick ---------- */
function amTick24(){const s=gst24();
 if(S.mmn==null){S.mmn=100+s.mn;S.mn=S.mmn}if(S.mn<S.mmn)S.mn=Math.min(S.mmn,S.mn+AM24.mreg*(1+s.mreg));if(S.mnw>0)S.mnw--;
 if(S.bn24>0){S.bn24--;if(S.bn24%15==0){DT24.el='f';try{burnP24(.45*(1-resEl24(s,'f')))}finally{DT24.el=null}}}if(S.sl24>0)S.sl24--;
 S.spm24=Math.max(.4,1+s.spd)*(S.sl24>0?.6:1);if(AM24.blk>0)AM24.blk--;
 pjTick24();stTick24();if(S.t%6==0)mnHud24()}
const _upd24a=upd;upd=function(){_upd24a();if(!EN24.on||!S||S.st!='play'||(paused&&NET.role=='off'))return;try{amTick24()}catch(e){console.warn(e)}};
const _init24a=init;init=function(){const r=_init24a.apply(this,arguments);try{S.spm24=1;S.mmn=100;S.mn=100}catch(e){}return r};
/* ---------- red ---------- */
const _ns24a=netSend;netSend=function(o){if(o){if(o.t=='e'&&o.k=='hurt'&&(DT24.el||DT24.ax!=null)){if(DT24.el)o.el=DT24.el;if(DT24.ax!=null){o.ax=nr2(DT24.ax);o.az=nr2(DT24.az)}if(DT24.ml)o.ml=1}
  else if(o.t=='p'&&EN24.on&&(++AM24.agN%20==1))o.ag=G24.arm+','+G24.sh}return _ns24a(o)};
const _nps24a=netPeerState;netPeerState=function(m){_nps24a(m);const p=NET.P.get(m.i);if(p&&m.ag!=null){p.ag=String(m.ag).slice(0,40);agPeer24(p)}};
const _ne24a=netEvent;netEvent=function(m){
 if(m&&m.k=='hurt'&&m.to==NET.id&&(m.el||m.ax!=null)){DT24.el=ELN24[m.el]?m.el:null;DT24.ax=m.ax!=null?+m.ax:null;DT24.az=m.az!=null?+m.az:null;DT24.ml=m.ml?1:0;DT24.e=NET.enMap.get(m.i)||null;try{return _ne24a(m)}finally{DT24.el=null;DT24.ax=DT24.az=null;DT24.ml=0;DT24.e=null}}
 if(m&&EN24.on&&NET.role=='client'){
  if(m.k=='mg24'){if(m.b!==NET.id)pjCast24(m.w,+m.x,+m.z,+m.a,m.b,1,false);return}
  if(m.k=='st24'){const e=NET.enMap.get(m.i);if(e){const f=m.s=='b'?'bn24':m.s=='s'?'sl24':'fr24';e[f]=Math.max(e[f]||0,+m.t||0)}return}
  if(m.k=='ab24'){if(m.to==NET.id){if(m.ok)arGrant24(m.it);else{say('Al equipo no le alcanzan las monedas.');if(uiOpen&&UI.querySelector('.ar24'))UI.innerHTML=arHTML24()}}return}}
 return _ne24a(m)};
const _na24a=netAction;netAction=function(m){if(m&&EN24.on&&NET.role=='host'){const p=NET.P.get(m.i);
  if(m.k=='mg24'){const W=PW[m.w];if(!p||!W||!(W.mag||W.pj))return;if(Math.hypot((p.x||0)-m.x,(p.z||0)-m.z)>3)return;const now=S.t;if(p.mg24t!=null&&now-p.mg24t<W.cd*.5)return;p.mg24t=now;
   pjCast24(m.w,+m.x,+m.z,+m.a,m.i,Math.min(6,Math.max(.1,+m.m||1)),true);netSend({t:'e',k:'mg24',w:m.w,x:m.x,z:m.z,a:m.a,b:m.i});return}
  if(m.k=='rf24'){/* m.i es quien manda la acción; el enemigo va en m.n */const e=NET.enMap.get(m.n);if(e&&p&&Math.hypot(p.x-e.x,p.z-e.z)<3.5){const now=S.t;if(p.rf24t!=null&&now-p.rf24t<6)return;p.rf24t=now;dmgE24(e,Math.min(3,Math.max(0,+m.d||0)),m.i,e.x-p.x,e.z-p.z);kill24()}return}
  if(m.k=='ab24'){const it=arItem24(m.it),ok=!!it&&aoOpen24()&&S.coins>=it.p;if(ok)S.coins-=it.p;netSend({t:'e',k:'ab24',to:m.i,it:m.it,ok:ok?1:0});return}}
 return _na24a(m)};
/* ---------- oleadas: armería cada 10, brujos desde la 11 ---------- */
const _ecf24a=enClearFx24;enClearFx24=function(n){_ecf24a(n);if(n>0&&n%10==0){EN24.tm=Math.max(EN24.tm,1500);enBanner24('⚔ ARMERÍA ABIERTA','Oleada '+n+' superada · armaduras, escudos y magia · pulsa B · 25 s');setTimeout(()=>{snd(520,.18,.06);setTimeout(()=>snd(780,.25,.06),160)},400)}};
const _epk24a=enPick24;enPick24=function(n,th){if(!th&&n>=11&&Math.random()<Math.min(.28,(n-10)*.025))return['brujo_f','brujo_h','brujo_t','brujo_a'][Math.random()*4|0];return _epk24a(n,th)};
const _emk24a=enMake24;enMake24=function(x,z,t,nid,el){const e=_emk24a(x,z,t,nid,el);try{if(WP[t]&&WP[t].el)brDress24(e,WP[t].el)}catch(er){console.warn(er)}return e};
function brDress24(e,el){const m=e.m,c=ELC24[el],dk=new THREE.MeshStandardMaterial({color:new THREE.Color(c).multiplyScalar(.35),roughness:.85});
 if(m.head){const h=new THREE.Mesh(new THREE.ConeGeometry(.21,.46,10),dk);h.position.set(0,.3,-.02);h.rotation.x=-.12;m.head.add(h)}
 if(m.body){const r=new THREE.Mesh(new THREE.CylinderGeometry(.27,.37,.62,12,1,true),new THREE.MeshStandardMaterial({color:new THREE.Color(c).multiplyScalar(.3),roughness:.9,side:THREE.DoubleSide}));r.position.y=.86;m.body.add(r)}
 const hand=m.aRf||m.aR;if(hand){const o=new THREE.Mesh(new THREE.SphereGeometry(.09,10,8),new THREE.MeshBasicMaterial({color:c,fog:false}));o.position.set(0,-.36,.06);hand.add(o);const g=new THREE.Mesh(PJG24.glow,pjMat24(el,'glow'));g.scale.setScalar(.8);o.add(g);e.orb24=o}}
/* ---------- equipo visible: escudo en primera persona, armadura y escudo en los avatares ---------- */
const FSH24=new THREE.Group();FSH24.visible=false;cam.add(FSH24);FSH24.position.set(-.5,-.5,-.6);FSH24.rotation.set(.15,.8,.1);FSH24.scale.setScalar(.8);
function shMk24(id,fp){const S2=SH24[id];if(!S2)return null;const g=new THREE.Group(),m=new THREE.MeshStandardMaterial({color:S2.c,roughness:id=='madera'?.85:.45,metalness:id=='madera'?0:.5,emissive:S2.c,emissiveIntensity:.22});
 const b=new THREE.Mesh(new THREE.CylinderGeometry(.26,.26,.045,id=='runico'?6:18),m);b.rotation.x=Math.PI/2;g.add(b);
 const rim=new THREE.Mesh(new THREE.TorusGeometry(.26,.02,6,id=='runico'?6:22),new THREE.MeshStandardMaterial({color:0x8a8a92,metalness:.7,roughness:.35,emissive:0x303034}));g.add(rim);
 if(id=='runico'){const r=new THREE.Mesh(new THREE.TorusGeometry(.11,.012,6,20),new THREE.MeshBasicMaterial({color:S2.g,fog:false}));r.position.z=.03;g.add(r)}
 else if(id=='puas'){const sm=new THREE.MeshStandardMaterial({color:0xb0b0b8,metalness:.8,roughness:.3});for(let i=0;i<7;i++){const s=new THREE.Mesh(new THREE.ConeGeometry(.025,.12,5),sm);const a=i/6*Math.PI*2;s.position.set(i?Math.cos(a)*.15:0,i?Math.sin(a)*.15:0,.07);s.rotation.x=Math.PI/2;g.add(s)}}
 else{const bs=new THREE.Mesh(new THREE.SphereGeometry(.05,10,8),new THREE.MeshStandardMaterial({color:0x8a8a90,metalness:.8,roughness:.3}));bs.position.z=.03;g.add(bs)}
 return g}
function arMk24(id){const A=ARM24[id];if(!A)return null;const g=new THREE.Group();g.name='arm24';const c=A.c,mag=id.startsWith('mago'),m=new THREE.MeshStandardMaterial({color:c,roughness:mag||id=='cuero'||id=='sombra'?.85:.4,metalness:mag||id=='cuero'||id=='sombra'?0:.65});
 const ch=new THREE.Mesh(new THREE.CylinderGeometry(.255,.225,.52,16),m);ch.scale.z=.8;ch.position.set(0,1.12,0);g.add(ch);
 if(!mag&&id!='sombra')for(const s of[-1,1]){const p=new THREE.Mesh(new THREE.SphereGeometry(.13,10,8,0,Math.PI*2,0,Math.PI/2),m);p.position.set(s*.29,1.33,0);p.scale.set(1,.7,1.1);g.add(p)}
 if(A.t){const tr=new THREE.Mesh(new THREE.BoxGeometry(.06,.5,.42),new THREE.MeshStandardMaterial({color:A.t,roughness:.5}));tr.position.set(0,1.12,0);g.add(tr)}
 if(mag||id=='sombra'){const r=new THREE.Mesh(new THREE.CylinderGeometry(.27,.36,.5,12,1,true),new THREE.MeshStandardMaterial({color:c,roughness:.9,side:THREE.DoubleSide}));r.position.y=.72;g.add(r);
  if(id=='sombra'){const cp=new THREE.Mesh(new THREE.BoxGeometry(.52,.95,.03),m);cp.position.set(0,.98,-.2);cp.rotation.x=.08;g.add(cp)}
  else{const el=A.el,gc=el?ELC24[el]:0xb0a0ff,ru=new THREE.Mesh(new THREE.TorusGeometry(.07,.014,6,16),new THREE.MeshBasicMaterial({color:gc,fog:false}));ru.position.set(0,1.18,.205);g.add(ru)}}
 const bl=new THREE.Mesh(new THREE.CylinderGeometry(.235,.235,.06,16).scale(1,1,.82),new THREE.MeshStandardMaterial({color:0x2a1a10,roughness:.8}));bl.position.y=.88;g.add(bl);return g}
function agSet24(o,arm,sh){if(!o||!o.body)return;const k=arm+','+sh;if(o.ag24===k)return;o.ag24=k;
 if(o.arm24){o.arm24.parent&&o.arm24.parent.remove(o.arm24);o.arm24=null}if(o.sh24){o.sh24.parent&&o.sh24.parent.remove(o.sh24);o.sh24=null}
 if(arm){const g=arMk24(arm);if(g){o.body.add(g);o.arm24=g}}
 if(sh){const g=shMk24(sh);const fa=o.aLf||o.aL;if(g&&fa){g.scale.setScalar(.85);g.position.set(-.07,-.2,0);g.rotation.set(0,-Math.PI/2,0);fa.add(g);o.sh24=g}}}
function agPeer24(p){if(!p.av)return;const[a,s]=String(p.ag||',').split(',');agSet24(p.av,ARM24[a]?a:'',SH24[s]?s:'')}
function gVis24(){const sh=EN24.on?G24.sh:'';const k=sh;if(FSH24.k24!==k){FSH24.k24=k;while(FSH24.children.length)FSH24.remove(FSH24.children[0]);if(sh){const g=shMk24(sh,1);if(g)FSH24.add(g)}}
 FSH24.visible=!!sh;agSet24(av,EN24.on?G24.arm:'',sh)}
/* la ballesta apunta siempre hacia adelante: se anula el giro de la mano (pose de cuchillo) y patea al disparar */
const BM24=new THREE.Matrix4(),BV24=new THREE.Vector3(),BQ24=new THREE.Quaternion(),BS24=new THREE.Vector3();
function bowAim24(){const v=VM.ballesta&&VM.ballesta[0];if(!v||!v.visible)return;cleaver.updateMatrix();FP21.wr.updateMatrix();BM24.multiplyMatrices(cleaver.matrix,FP21.wr.matrix).invert();
 const k=S.atk>0?Math.sin(S.atk/20*Math.PI):0;BV24.set(.24,-.22+k*.025,-.46+k*.07).applyMatrix4(BM24);v.position.copy(BV24);BM24.decompose(BS24,BQ24,BS24);v.quaternion.copy(BQ24);v.scale.setScalar(.78)}
/* el escudo de primera persona se sacude al bloquear */
const _v15f24a=v15frame;v15frame=function(){_v15f24a.apply(this,arguments);try{bowAim24()}catch(e){}try{if(FSH24.visible){FSH24.visible=cleaver.visible;const b=AM24.blk>0?AM24.blk/8:0;FSH24.position.set(-.5+b*.06,-.5+(S.jv?-S.jv*.8:0)+b*.05,-.6+b*.06);FSH24.rotation.y=.8-b*.35}}catch(e){}};
/* ---------- modelos de las armas nuevas ---------- */
function fpMk24(k){const W=PW[k],g=new THREE.Group(),wood=new THREE.MeshStandardMaterial({color:0x5a3a20,roughness:.8}),iron=new THREE.MeshStandardMaterial({color:0x8a9098,metalness:.8,roughness:.35,emissive:0x202428,emissiveIntensity:1});
 if(W.mag){const c=ELC24[W.mag],staff=k[0]=='b',L=staff?.72:.36;
  const st=new THREE.Mesh(new THREE.CylinderGeometry(staff?.017:.011,staff?.021:.015,L,8),staff?wood:new THREE.MeshStandardMaterial({color:0x24160e,roughness:.55}));st.position.y=L/2-.14;g.add(st);
  const gm=new THREE.Mesh(new THREE.OctahedronGeometry(staff?.055:.03,0),new THREE.MeshStandardMaterial({color:c,emissive:c,emissiveIntensity:1.3,roughness:.3}));gm.position.y=L-.1;g.add(gm);
  const gl=new THREE.Mesh(PJG24.glow,pjMat24(W.mag,'soft'));gl.scale.setScalar(staff?.3:.2);gl.position.y=gm.position.y;g.add(gl);g.gm24=gm;
  if(staff)for(let i=0;i<3;i++){const p=new THREE.Mesh(new THREE.ConeGeometry(.012,.12,5),wood);const a=i/3*Math.PI*2;p.position.set(Math.cos(a)*.05,L-.16,Math.sin(a)*.05);p.rotation.set(Math.sin(a)*.5,0,-Math.cos(a)*.5);g.add(p)}
  else{const bd=new THREE.Mesh(new THREE.TorusGeometry(.017,.005,5,10),new THREE.MeshStandardMaterial({color:0xc8a040,metalness:.8,roughness:.3}));bd.rotation.x=Math.PI/2;bd.position.y=L-.15;g.add(bd)}}
 else if(k=='hacha'){const h=new THREE.Mesh(new THREE.CylinderGeometry(.016,.02,.6,8),wood);h.position.y=.16;g.add(h);
  const sh=new THREE.Shape();sh.moveTo(0,0);sh.lineTo(.07,.03);sh.quadraticCurveTo(.2,-.02,.2,-.14);sh.quadraticCurveTo(.13,-.1,.07,-.13);sh.lineTo(0,-.1);sh.lineTo(0,0);
  const bg=new THREE.ExtrudeGeometry(sh,{depth:.012,bevelEnabled:true,bevelThickness:.004,bevelSize:.005,bevelSegments:1});bg.translate(0,0,-.006);const b=new THREE.Mesh(bg,iron);b.position.set(.01,.48,0);g.add(b);const b2=b.clone();b2.scale.x=-.55;g.add(b2)}
 else if(k=='ballesta'){const s=new THREE.Mesh(new THREE.BoxGeometry(.05,.05,.42),wood);s.position.set(0,.02,-.12);g.add(s);const ar=new THREE.Mesh(new THREE.BoxGeometry(.42,.025,.03),iron);ar.position.set(0,.03,-.3);g.add(ar);
  const str=new THREE.Mesh(new THREE.BoxGeometry(.4,.006,.006),new THREE.MeshBasicMaterial({color:0xd8d0b0}));str.position.set(0,.04,-.22);g.add(str);const bo=new THREE.Mesh(PJG24.bolt,pjMat24('','bolt'));bo.scale.set(1,1,.7);bo.position.set(0,.055,-.26);g.add(bo)}
 return g}
function fpEnsure24(k){if(VM[k])return;const g=fpMk24(k),W=PW[k];if(W.pj){g.position.set(.02,-.08,.05).sub(FP21.P)}else{g.rotation.y=Math.PI/2;g.scale.setScalar(.82);g.position.set(0,-.02,-.04).sub(FP21.P)}g.visible=false;FP21.wr.add(g);VM[k]=[g]}
for(const k in MW24)try{fpEnsure24(k)}catch(e){console.warn(e)}
const _saw24a=setAvWep;setAvWep=function(g,w){if(!MW24[w])return _saw24a(g,w);if(g.wk==w)return;if(g.wm&&g.wm.parent)g.wm.parent.remove(g.wm);
 const s=new THREE.Group(),m=fpMk24(w);m.rotation.x=Math.PI;m.position.y=-.42;s.add(m);g.wm=s;g.aRf.add(s);g.wk=w};
/* ---------- HUD de maná ---------- */
{const st=document.createElement('style');st.textContent='#mn24{display:none;width:176px;height:8px;margin-top:3px;background:#0c1028;border:1px solid #3a4a9a;border-radius:4px;overflow:hidden;position:relative}#mn24 u{position:absolute;left:0;top:0;bottom:0;background:linear-gradient(90deg,#2a50e0,#7ab0ff);text-decoration:none}'
 +'#mn24s{display:none;font:bold 12px Georgia,serif;margin-top:2px;color:#cfe0ff;text-shadow:0 0 3px #000}.touch #mn24{width:132px}'
 +'.fx24{position:fixed;left:50%;top:44%;transform:translate(-50%,-50%);font:bold 22px Georgia,serif;text-shadow:0 0 6px #000;z-index:30;pointer-events:none;animation:fx24 .9s ease-out forwards}@keyframes fx24{to{opacity:0;transform:translate(-50%,-110%)}}'
 +'#e24sh.ao{background:#4a1a0acc;color:#ffd0a0;border-color:#ff9050;box-shadow:0 0 14px #ff6a2066;animation:ao24 1.2s ease-in-out infinite alternate}@keyframes ao24{to{box-shadow:0 0 22px #ff6a20aa}}'
 /* celular: el botón de la tienda tapaba AGACHAR y COMER; va a la izquierda, bajo los datos */
 +'.touch #e24sh{right:auto;left:calc(12px + env(safe-area-inset-left,0px));top:112px;padding:6px 10px;font-size:13px}'
 +'.ar24 .tdk{color:#ff9a3a}.ar24 .tdx b{color:#ffd6a0;font-weight:normal}.ar24 .pre{display:flex;gap:8px;justify-content:center;flex-wrap:wrap;margin-top:12px}';document.head.appendChild(st);
 const hp=$('hp');if(hp){const d=document.createElement('div');d.id='mn24';d.innerHTML='<u></u>';hp.insertAdjacentElement('afterend',d);const s=document.createElement('div');s.id='mn24s';d.insertAdjacentElement('afterend',s)}}
function mnHud24(){const d=$('mn24'),s=$('mn24s');if(!d)return;const show=EN24.on&&S.owned&&Object.keys(MW24).some(k=>MW24[k].mag&&S.owned[k]);
 d.style.display=show?'block':'none';if(show)d.firstChild.style.width=Math.max(0,Math.min(100,(S.mn||0)/(S.mmn||100)*100))+'%';
 const t=(S.bn24>0?'🔥 Quemándote ':'')+(S.sl24>0?'❄ Frenado ':'')+(G24.arm?'🛡 '+ARM24[G24.arm].n:'');if(s.textContent!==t)s.textContent=t;s.style.display=EN24.on&&t?'block':'none';
 const b=$('e24sh');if(b){const ao=aoOpen24(),k=(ao?'ao':'no')+(cfg.touch?'t':'');if(b.dataset.ao24!==k){b.dataset.ao24=k;b.textContent=(ao?'⚔ Armería':'🛒 Tienda')+(cfg.touch?'':' (B)');b.classList.toggle('ao',ao)}}}
/* ---------- la armería ---------- */
function arItem24(key){const[c,id]=String(key||'').split(':');return c=='a'?ARM24[id]:c=='s'?SH24[id]:c=='x'?AC24[id]:c=='w'?MW24[id]:null}
const pc24=v=>Math.round(v*100)+' %';
function arTxt24(c,id,it){const L=[];
 if(c=='w'){const W=PW[id];if(W.mag)L.push('Daño '+String(W.dmg*(W.k=='torn'?6:1)).replace('.',',')+(W.k=='torn'?'/s':'')+' · '+W.mn+' de maná · '+ELN24[W.mag]);else if(W.pj)L.push('Daño '+String(W.dmg).replace('.',',')+' · a distancia');else L.push('Daño '+String(W.dmg).replace('.',',')+' · cuerpo a cuerpo');L.push(it.d);return L.join(' · ')}
 if(it.el){L.push('<b>+30 % daño de '+ELN24[it.el]+'</b>, +10 % las demás magias');L.push('resiste '+ELN24[it.el]+' 50 %, otras magias 10 %');L.push('física 5 %');L.push('no te '+({f:'quemas',h:'congelas',t:'empujan',a:'arrastran'})[it.el]);return L.join(' · ')}
 if(it.ph)L.push('física '+pc24(it.ph));if(it.fph)L.push('de frente: física '+pc24(it.fph));if(it.fmr)L.push('de frente: magia '+pc24(it.fmr));if(it.mr)L.push('mágica '+pc24(it.mr));if(it.md)L.push('<b>magia +'+pc24(it.md)+'</b>');
 if(it.hp)L.push('<b>vida +'+it.hp+'</b>');if(it.mn)L.push('maná +'+it.mn);if(it.mreg)L.push('recarga de maná +'+pc24(it.mreg));if(it.dg)L.push('esquiva '+pc24(it.dg));if(it.rf)L.push('devuelve golpes');
 if(it.spd)L.push('velocidad '+(it.spd>0?'+':'−')+pc24(Math.abs(it.spd)));if(it.asp)L.push('ataque '+(it.asp>0?'+':'−')+pc24(Math.abs(it.asp)));if(it.d&&c!='x')L.push(it.d);return L.join(' · ')}
function arIcon24(c,id,it){const hex=v=>'#'+(v>>>0).toString(16).padStart(6,'0');let s='';
 if(c=='a'){const col=hex(it.c);s='<path d="M14 9 L20 6 Q24 10 28 6 L34 9 L40 16 L35 21 L33 18 V41 H15 V18 L13 21 L8 16 Z" fill="'+col+'" stroke="#000" stroke-opacity=".5" stroke-width="1.2"/>'+(it.el?'<circle cx="24" cy="24" r="5" fill="'+hex(ELC24[it.el])+'"/>':it.md?'<circle cx="24" cy="24" r="4" fill="#b0a0ff"/>':'<path d="M24 12 V38" stroke="#000" stroke-opacity=".35" stroke-width="2"/>')}
 else if(c=='s'){s='<path d="M24 5 L40 11 Q40 32 24 43 Q8 32 8 11 Z" fill="'+hex(it.c)+'" stroke="#bbb" stroke-width="1.5"/>'+(id=='runico'?'<circle cx="24" cy="22" r="6" fill="none" stroke="#a090ff" stroke-width="2"/>':id=='puas'?'<g fill="#ddd"><path d="M24 10l2 6h-4z"/><path d="M24 34l2-6h-4z"/><path d="M13 22l6 2-6 2z"/><path d="M35 22l-6 2 6 2z"/></g>':'<circle cx="24" cy="22" r="3.5" fill="#999"/>')}
 else if(c=='x'){const k={amuleto:'<path d="M16 6 Q24 18 32 6" fill="none" stroke="#c8a040" stroke-width="2"/><path d="M24 18 L32 28 L24 40 L16 28 Z" fill="#3a6aff" stroke="#9ab8ff" stroke-width="1.5"/>',anillo:'<circle cx="24" cy="28" r="11" fill="none" stroke="#c8a040" stroke-width="4"/><path d="M24 9 L29 15 L24 21 L19 15 Z" fill="#c8202a"/>',botas:'<path d="M14 8 H26 V30 L38 34 V40 H12 Z" fill="#6a4226" stroke="#3a2010" stroke-width="1.5"/><path d="M10 30 L6 26 M10 35 L4 33" stroke="#9ad0ff" stroke-width="2"/>',guantes:'<path d="M14 40 V20 Q14 14 18 14 V8 h3 V14 h2 V7 h3 V14 h2 V9 h3 V18 Q34 26 30 40 Z" fill="#5a2a1a" stroke="#2a100a" stroke-width="1.4"/>'};s=k[id]||''}
 else{const W=MW24[id];if(W.mag){const col=hex(ELC24[W.mag]),staff=id[0]=='b';s='<path d="M'+(staff?'10 42 L33 13':'14 38 L30 18')+'" stroke="'+(staff?'#7a5030':'#2a1a10')+'" stroke-width="'+(staff?4:3)+'" stroke-linecap="round"/><circle cx="'+(staff?35:31)+'" cy="'+(staff?11:16)+'" r="'+(staff?7:5)+'" fill="'+col+'"/><circle cx="'+(staff?35:31)+'" cy="'+(staff?11:16)+'" r="'+(staff?11:8)+'" fill="'+col+'" opacity=".3"/>'}
  else if(id=='hacha')s='<path d="M14 42 L32 10" stroke="#7a5030" stroke-width="4" stroke-linecap="round"/><path d="M27 12 Q40 10 42 24 Q34 20 25 22 Z" fill="#a0a8b0" stroke="#555" stroke-width="1.2"/>';
  else s='<path d="M8 24 H40" stroke="#7a5030" stroke-width="5"/><path d="M30 8 Q22 24 30 40" fill="none" stroke="#8a9098" stroke-width="3"/><path d="M30 8 L30 40" stroke="#ddd" stroke-width="1"/><path d="M14 24 H44 l-4-3 v6z" fill="#c8b080"/>'}
 return'<svg viewBox="0 0 48 48">'+s+'</svg>'}
function arCard24(c,id){const it=arItem24(c+':'+id),key=c+':'+id,own=c=='w'?!!(S.owned&&S.owned[id]):G24.own.has(key),eq=(c=='a'&&G24.arm==id)||(c=='s'&&G24.sh==id)||(c=='x'&&G24.acc.has(id))||(c=='w'&&own&&S.wep==id),falta=it.p-S.coins;
 const dis=eq||(c=='x'&&own)||(!own&&falta>0),lbl=eq?(c=='w'?'EN MANO':'✓'):own?(c=='w'?'USAR':'EQUIPAR'):it.p+' '+TD22C,bad=eq?(c=='x'?'TUYO':'EQUIPADA'):own?'TUYA':'';
 return'<div class="tdi'+(own?' own':'')+(dis&&!own?' no':'')+'">'+arIcon24(c,id,it)+'<div class="tdm"><div class="tdn">'+it.n+(bad?'<span class="tdb">'+bad+'</span>':'')+'</div><div class="tdx">'+arTxt24(c,id,it)+'</div>'+(!own&&falta>0?'<div class="tdf">Te faltan '+falta+'</div>':'')+'</div><button data-ab24="'+key+'"'+(dis?' disabled':'')+'>'+lbl+'</button></div>'}
function arHTML24(){const cats=[['ARMADURAS','a',Object.keys(ARM24)],['ESCUDOS','s',Object.keys(SH24)],['ARMAS MÁGICAS','w',Object.keys(MW24).filter(k=>MW24[k].mag)],['ARMAS','w',['hacha','ballesta']],['ACCESORIOS','x',Object.keys(AC24)]];
 let h='<div class="box td22 ar24"><div class="tdh"><h2>⚔ ARMERÍA</h2><div class="tdc">'+TD22C+S.coins+'</div></div><p class="tdd">Abre cada 10 oleadas. Lo que compras dura hasta el final de esta partida y se puede volver a equipar gratis'+(NET.role!='off'?' · el equipo comparte las monedas':'')+'.</p>';
 for(const[n,c,ks]of cats)h+='<div class="tdk">'+n+'</div><div class="tdg">'+ks.map(k=>arCard24(c,k)).join('')+'</div>';
 return h+'<div class="pre"><button data-ar24="shop">🛒 Expendedora (munición, vida y fuerza)</button><button class="go" data-x="1">Cerrar</button></div></div>'}
function arOpen24(){if(!EN24.on||S.st!='play'||S.down)return;if(!aoOpen24()){say('La armería abre al superar cada 10 oleadas.',120);return}if(uiOpen)UI.innerHTML=arHTML24();else openUI(arHTML24())}
function arBuy24(key){const it=arItem24(key);if(!it)return;if(!aoOpen24()){say('La armería ya cerró: abre cada 10 oleadas.',120);return}const[c,id]=key.split(':');
 const own=c=='w'?!!(S.owned&&S.owned[id]):G24.own.has(key);
 if(own){if(c=='a')G24.arm=id;else if(c=='s')G24.sh=id;else if(c=='w')setWep(id);gEquip24();snd(600,.06,.04);if(uiOpen)UI.innerHTML=arHTML24();return}
 if(S.coins<it.p)return;if(NET.role=='client'){netSend({t:'a',k:'ab24',it:key});return}S.coins-=it.p;arGrant24(key)}
function arGrant24(key){const it=arItem24(key);if(!it)return;const[c,id]=key.split(':');G24.own.add(key);snd(900,.1,.06);
 if(c=='a')G24.arm=id;else if(c=='s')G24.sh=id;else if(c=='x')G24.acc.add(id);else if(c=='w'){S.owned[id]=1;fpEnsure24(id);setWep(id)}
 gEquip24();say('Equipado: '+it.n+'.',120);if(uiOpen&&UI.querySelector('.ar24'))UI.innerHTML=arHTML24()}
UI.addEventListener('click',e=>{const d=e.target.dataset||{};if(d.ab24)arBuy24(d.ab24);else if(d.ar24=='shop')UI.innerHTML=shopHTML();else if(d.ar24=='arm')arOpen24()});
const _shH24=shopHTML;shopHTML=function(){const h=_shH24.apply(this,arguments);if(!aoOpen24())return h;return h.replace(/(<div class="pre">)/,'$1<button data-ar24="arm" style="margin-right:8px">⚔ Volver a la armería</button>')};
const _esr24=enShopRun24;enShopRun24=function(){if(aoOpen24()&&EN24.on&&S.st=='play'&&!paused&&!S.down){arOpen24();return}return _esr24()};
/* ---------- empezar y terminar ---------- */
const _es24a=enSetup24;enSetup24=function(co){const r=_es24a.apply(this,arguments);gReset24();return r};
const _eo24a=enOff24;enOff24=function(){const was=EN24.on;const r=_eo24a.apply(this,arguments);if(was){gReset24();for(const p of NET.P.values())if(p.av)agSet24(p.av,'','')}return r};
