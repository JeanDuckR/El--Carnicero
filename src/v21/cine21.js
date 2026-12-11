/* ===================== v21: cinemáticas (llegada y muerte del capataz, jefes del ático y los tres finales) ===================== */
const CN21={on:false,t:0,q:null,kind:'',endK:null,pendBeach:0,beachGo:0,lt:0,fx:{}};
function cnE21(x){x=Math.max(0,Math.min(1,x));return x*x*(3-2*x)}
function cnL21(a,b,t){return[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t]}
{const st=document.createElement('style');st.textContent='#cnf21{position:fixed;inset:0;z-index:29;background:#000;opacity:0;pointer-events:none}body.cut16 #cross,body.cut16 #mt18{visibility:hidden!important}';document.head.appendChild(st);
 document.body.insertAdjacentHTML('beforeend','<div id="cnf21"></div>')}
/* camino de afuera más largo (para ver al cerdo alejarse) con pasto y postes */
const ROAD21=(()=>{const g=new THREE.Group(),t=ASPH.clone();t.repeat.set(3.4,13.5);t.needsUpdate=true;
 const r=new THREE.Mesh(new THREE.PlaneGeometry(10,40),new THREE.MeshStandardMaterial({map:t,roughness:.92,metalness:.1}));r.rotation.x=-Math.PI/2;r.position.set(15,-.004,64);g.add(r);
 const gm=new THREE.MeshStandardMaterial({color:0x161b12,roughness:1});for(const s of[-1,1]){const p=new THREE.Mesh(new THREE.PlaneGeometry(40,48),gm);p.rotation.x=-Math.PI/2;p.position.set(15+s*25,-.01,60.2);g.add(p)}
 const pm=new THREE.MeshStandardMaterial({color:0x2a2420,roughness:.9});for(let i=0;i<6;i++){const z=47+i*7,x=i%2?21.4:8.6,p=new THREE.Mesh(new THREE.CylinderGeometry(.08,.11,6,6),pm);p.position.set(x,3,z);g.add(p);const a=new THREE.Mesh(new THREE.BoxGeometry(1.4,.08,.08),pm);a.position.set(x,5.6,z);g.add(a)}
 g.userData.dyn=1;scene.add(g);return g})();
/* ---- motor: cámara por tiempo, franjas negras, subtítulos, saltar con E / espacio / clic / toque ---- */
function cnPlay21(q){if(CN21.on)cnStop21(true);CN21.on=true;CN21.t=0;CN21.cp=null;CN21.q=q;CN21.kind=q.kind;CN21.lt=performance.now();CN21.fx={};CN21.rs=null;
 document.body.classList.add('cut16');$('cbb16').textContent='';if(q.start)try{q.start()}catch(e){console.error(e)}}
function cnStop21(abort){if(!CN21.on)return;const q=CN21.q;CN21.on=false;CN21.q=null;if(!CUT.on)document.body.classList.remove('cut16');$('cbb16').textContent='';$('cnf21').style.opacity=0;cleaver.visible=true;
 if(q&&q.end)try{q.end(!!abort)}catch(e){console.error(e)}}
function cnSkip21(){const q=CN21.q;if(!CN21.on||!q||CN21.t<.4)return;CN21.t=Math.max(CN21.t,q.dur)}
function cnOnce21(k,t,f){if(CN21.t>=t&&!CN21.fx[k]){CN21.fx[k]=1;try{f()}catch(e){console.warn(e)}}}
function cnBolt21(v){_flash=1;setTimeout(()=>{_flash=Math.max(_flash,.55)},120);try{thunder(v||.8)}catch(e){}}
const _v11f21c=v11frame;v11frame=function(){_v11f21c();if(!CN21.on)return;const now=performance.now(),dt=Math.min(.1,(now-CN21.lt)/1000);CN21.lt=now;const q=CN21.q;
 if(!(paused&&S.st=='play'))CN21.t+=dt;const t=CN21.t;
 try{if(q.frame)q.frame(t,dt);const c=q.cam(t,dt);let x=c.p[0],y=c.p[1],z=c.p[2];const hs=c.hs==null?.01:c.hs,sk=(S.shk||0)/14;
  x+=Math.sin(t*1.3)*hs+(sk?rnd(-.05,.05)*sk:0);y+=Math.sin(t*1.9+1)*hs+(sk?rnd(-.05,.05)*sk:0);
  cam.position.set(x,y,z);CN21.cp=[x,z];cam.lookAt(c.l[0],c.l[1],c.l[2]);if(c.roll)cam.rotateZ(c.roll);const f=c.fov||cfg.fov;if(Math.abs(cam.fov-f)>.01){cam.fov=f;cam.updateProjectionMatrix()}
  cleaver.visible=false;if(q.light)q.light(t);
  const s=(q.sub?q.sub(t):(S.mt>0?S.msg:''))||'';if($('cbb16').textContent!==s)$('cbb16').textContent=s;$('cnf21').style.opacity=q.fade?Math.max(0,Math.min(1,q.fade(t))):0}
 catch(e){console.warn(e);cnStop21(false);return}
 if(t>=q.dur)cnStop21(false)};
/* las lámparas se tocan por paso (antes de dibujar los brillos) */
const _anim21c=anim;anim=function(){_anim21c();if(CN21.on&&CN21.q&&CN21.q.lamps)try{CN21.q.lamps()}catch(e){console.warn(e)}};
/* durante una cinemática en juego: sin moverse ni atacar, invulnerable y los enemigos quietos */
const _upd21c=upd;upd=function(){let sv=null;if(CN21.on&&S.st=='play'){sv=[keys.w,keys.a,keys.s,keys.d,keys.arrowup,keys.arrowdown,keys.arrowleft,keys.arrowright,keys.shift,TA];
  keys.w=keys.a=keys.s=keys.d=keys.arrowup=keys.arrowdown=keys.arrowleft=keys.arrowright=keys.shift=false;TA=0;S.inv=Math.max(S.inv||0,3);if(NET.role!='client')for(const e of S.en)e.stun=Math.max(e.stun||0,3)}
 try{_upd21c()}finally{if(sv)[keys.w,keys.a,keys.s,keys.d,keys.arrowup,keys.arrowdown,keys.arrowleft,keys.arrowright,keys.shift,TA]=sv}
 /* llegar al ático con los jefes vivos: presentación */
 if(S.st=='play'&&S.b2&&!S.ci21&&V18.cur=='a'&&!CN21.on&&!CUT.on&&!paused){const es=S.en.find(e=>e.t=='escritor'&&e.hp>0),li=S.en.find(e=>e.t=='lider'&&e.hp>0);if(es||li){S.ci21=1;cnAttic21(es,li)}}};
const _atk21c=atk;atk=function(){if(CN21.on){cnSkip21();return}_atk21c()};
const _int21c=inter;inter=function(){if(CN21.on){cnSkip21();return}_int21c()};
addEventListener('keydown',e=>{if(!CN21.on||menuOn20())return;const k=(e.key||'').toLowerCase();if(k==' '||k=='e'||k=='enter'||(k=='escape'&&S.st!='play')){e.preventDefault();e.stopImmediatePropagation();if(!e.repeat)cnSkip21()}},true);
addEventListener('pointerdown',e=>{if(!CN21.on||menuOn20())return;if(e.target&&e.target.closest&&e.target.closest('#menu,#mg21'))return;cnSkip21()},true);
/* cámara que no atraviesa paredes: avanza desde el centro hasta topar */
function cnClear21(cx,cz,a,r){const sx=Math.sin(a),sz=Math.cos(a);let k=.6;for(;k<r;k+=.15)if(hit(cx+sx*k,cz+sz*k,.22))break;k=Math.max(.6,Math.min(r,k)-.25);return[cx+sx*k,cz+sz*k]}
function cnSpot21(e,pref,r0){for(const r of[r0,r0*.8,r0*.6])for(let i=0;i<12;i++){const a=pref+(i%2?1:-1)*Math.ceil(i/2)*Math.PI/6,x=e.x+Math.sin(a)*r,z=e.z+Math.cos(a)*r;if(!hit(x,z,.3)&&los(x,z,e.x,e.z))return[x,z]}
 return[e.x+Math.sin(pref)*.9,e.z+Math.cos(pref)*.9]}

/* ---- 1) llegada del capataz: misma escena, ahora con cámara en movimiento, zoom, rayo y cortes suaves ---- */
const _cf21=cutFrame;cutFrame=function(dt){_cf21(dt);if(!CUT.on)return;const t=CUT.t,P=cutBoss(t),bx=P?P.x:15,bz=P?P.z:31,vz=t<1.2?44:t<4.2?44+(31.5-44)*ease((t-1.2)/3.0):31.5,F=cfg.fov;let p,l,fov=F,roll=0;
 if(t<4.4){const q=ease2(t/4.4);p=[12.1+.9*q,2.5-1.0*q,25.5+1.0*q];l=[15,1.15+.2*(1-q),Math.max(30.8,Math.min(37.5,vz-.8))];fov=F*(1-.12*q)}
 else if(t<6.2){const q=ease2((t-4.4)/1.8);p=[12.0+.25*q,.72+.12*q,28.0+.3*q];l=[13.95-.25*q,1.5+.3*q,30.8];fov=F*(.9-.2*q);roll=.06*q}
 else if(t<8.3){const q=ease2((t-6.2)/2.1);if(CUT.fx.c3==null){CUT.fx.c3=1;for(let i=0;i<=6;i++){const pp=pathAt(CUTP1,i/6);if(hit(pp[0]-2.5,pp[1]-1.3,.25)){CUT.fx.c3=0;break}}}
  if(CUT.fx.c3){p=[bx-2.5+.3*q,2.3-.55*q,bz-1.3+.3*q];l=[bx,1.4,bz+.5]}else{p=[16.35,3.9-.4*q,32.7];l=[bx,1.2,bz]}fov=F*.95}
 else if(t<10.2){const q=ease2((t-8.3)/1.9);p=[15.5-.4*q,1.6+.1*q,39.8-1.0*q];l=[(bx+14.6)/2,1.55,35.4];fov=F*(1-.15*q)}
 else{const q=ease2((t-10.2)/4.2),r=P&&P.raise!=null?ease2(P.raise):0;p=[12.35+.35*q,1.45+.3*q,25.3+1.75*q+.5*r];l=[bx,1.85+.35*q,bz];fov=F*(1-.22*r);roll=-.04*r}
 const sk=(S.shk||0)/14;cam.position.set(p[0]+Math.sin(t*1.3)*.014+(sk?rnd(-.04,.04)*sk:0),p[1]+Math.sin(t*1.9+1)*.012+(sk?rnd(-.04,.04)*sk:0),p[2]);cam.lookAt(l[0],l[1],l[2]);if(roll)cam.rotateZ(roll);
 if(Math.abs(cam.fov-fov)>.01){cam.fov=fov;cam.updateProjectionMatrix()}
 if(t>=4.95&&!CUT.fx.l21){CUT.fx.l21=1;cnBolt21(.9)}if(t>=13.05&&!CUT.fx.l22){CUT.fx.l22=1;_flash=Math.max(_flash,.7)}
 let f=0;for(const c of[4.4,6.2,8.3,10.2]){const u=t-c;if(u>=0&&u<.22)f=Math.max(f,1-u/.22)}$('cnf21').style.opacity=f*.75};
const _ce21=cutEnd;cutEnd=function(){_ce21();if(!CN21.on)$('cnf21').style.opacity=0};

/* ---- 2) muerte del capataz: cámara lenta girando alrededor mientras cae ---- */
function cnBoss21(e,d){const bx=e.x,bz=e.z,a0=Math.atan2(S.x-bx,S.z-bz);let rs=null;
 cnPlay21({kind:'jefe',dur:4.8,
  start(){S.hs=Math.max(S.hs||0,9);cnBolt21(.7)},
  frame(t){cnOnce21('th',1.6,()=>{_flash=Math.max(_flash,.6)})},
  cam(t,dt){const m=d&&d.m,cx=m?m.position.x:bx,cz=m?m.position.z:bz,ang=a0+.35+t*.42,P=cnClear21(cx,cz,ang,3.4-.5*cnE21(t/4.8));
   if(!rs)rs=[P[0],P[1]];else{const k=Math.min(1,dt*5);rs[0]+=(P[0]-rs[0])*k;rs[1]+=(P[1]-rs[1])*k}
   return{p:[rs[0],1.75-.6*cnE21(t/3.2),rs[1]],l:[cx,.3+.8*(1-cnE21((t-.2)/1.8)),cz],fov:cfg.fov*.88*(t<.3?.9+t/3:1),roll:.05*Math.sin(t*.6),hs:.006}}})}
const _die21c=die;die=function(e){_die21c(e);if(e.t=='jefe'&&!e.cn21&&S.st=='play'&&!CUT.on){e.cn21=1;const d=(S.dead||[]).find(q=>q.m===e.m);if(d)d.sp=.35;cnBoss21(e,d)}};

/* ---- 3) final malo: presentación de los jefes al llegar al ático ---- */
function cnAttic21(es,li){const pe=[S.x,S.cy||1.6,S.z],A=es||li,B=li||es,mx=(A.x+B.x)/2,mz=(A.z+B.z)/2;
 const c1=es?cnSpot21(es,Math.atan2(S.x-es.x,S.z-es.z),2.2):null,c2=li?cnSpot21(li,Math.atan2(S.x-li.x,S.z-li.z),3.2):null;
 const t1=es?0:-2.7;   /* sin escritor se salta su toma */
 /* al terminar, el jugador queda mirando a los jefes */
 const fy=Math.atan2(-(mx-S.x),-(mz-S.z));
 cnPlay21({kind:'jefes',dur:7.2+t1,
  start(){if(es){es.ci21=1;es.pgR=.12;if(c1)es.m.rotation.y=Math.atan2(c1[0]-es.x,c1[1]-es.z)}if(li&&c2)li.m.rotation.y=Math.atan2(c2[0]-li.x,c2[1]-li.z)},
  frame(t){const T=t-t1;
   if(es&&T<5.6){es.pgR=T<.6?.12:Math.min(1,.12+(T-.6)/1.6*.88);const m=es.m;if(m.aL&&T<2.7){m.aL.rotation.x=-1.25;m.aLf.rotation.x=-.35;if(m.head)m.head.rotation.x=.18*Math.sin(T*2)}}
   if(li)cnOnce21('drop',2.75+t1,()=>{if(!li.appD){li.appD=1;li.app=72}});
   cnOnce21('bolt',2.75+t1,()=>cnBolt21(.8))},
  cam(t){const T=t-t1;
   if(T<2.7&&es){const k=cnE21(T/2.7),a=Math.atan2(c1[0]-es.x,c1[1]-es.z)+.25*k,r=Math.hypot(c1[0]-es.x,c1[1]-es.z)*(1-.18*k);return{p:[es.x+Math.sin(a)*r,1.3+.25*k,es.z+Math.cos(a)*r],l:[es.x,1.45,es.z],fov:cfg.fov*.8}}
   const L=li||es,C=c2||c1,ly=(L.m.position.y||0)+1.45;
   if(T<5.6){const k=cnE21((T-2.7)/2.9);return{p:[C[0]+(L.x-C[0])*.12*k,.8+.3*k,C[1]+(L.z-C[1])*.12*k],l:[L.x,ly,L.z],fov:cfg.fov*.85}}
   const k=cnE21((T-5.6)/1.6),fx=-Math.sin(fy),fz=-Math.cos(fy);return{p:cnL21([C[0],1.1,C[1]],pe,k),l:cnL21([L.x,ly,L.z],[pe[0]+fx*4,pe[1],pe[2]+fz*4],k),fov:cfg.fov*(.85+.15*k)}},
  sub(t){const T=t-t1;return T<2.7&&es?castTxt('{D}: "Cada nombre que tachaste ya estaba escrito en mi diario. Falta uno: el tuyo."'):T>=2.75&&T<5.6&&li?castTxt('{L}: "Llegaste, cerdo. Mataste a todos los que confiaron en ti. Ahora te toca a ti."'):''},
  end(abort){yaw=fy;pitch=0;if(es)es.pgR=Math.max(es.pgR||0,1);if(li&&!li.appD){li.appD=1}if(NET.role!='client'){if(es&&es.hp>0)b2Wake21(es);if(li&&li.hp>0)b2Wake21(li)}
   if(es&&!S.imm21){S.imm21=1;say(castTxt('Las páginas del diario protegen a {D}. Destrúyelas primero.'),300)}}})}

/* ---- 4) los tres finales ---- */
function cnSave21(){return{lc:LAMPS.map(l=>l.col),gc:GLC.map(c=>c.getHex()),ac:amb.color.getHex(),ai:amb.intensity,fc:scene.fog.color.getHex(),bg:scene.background&&scene.background.isColor?scene.background.getHex():null,
 hc:HEMI.color.getHex(),hg:HEMI.groundColor.getHex(),h2:HEMI21.color.getHex(),h2g:HEMI21.groundColor.getHex(),h2i:HEMI21.intensity,si:spot.intensity}}
function cnRestore21(s){LAMPS.forEach((l,i)=>l.col=s.lc[i]);GLC.forEach((c,i)=>c.setHex(s.gc[i]));amb.color.setHex(s.ac);amb.intensity=s.ai;scene.fog.color.setHex(s.fc);if(s.bg!=null)scene.background.setHex(s.bg);
 HEMI.color.setHex(s.hc);HEMI.groundColor.setHex(s.hg);HEMI21.color.setHex(s.h2);HEMI21.groundColor.setHex(s.h2g);HEMI21.intensity=s.h2i;spot.intensity=s.si;for(const L of POOL)if(L.lp)L.color.set(L.lp.col)}
/* ojos rojos del cerdo (final malo) */
let EYE21=null;
function cnEyes21(on){if(!av.head||!av.eyes)return;if(!EYE21){const g=av.eyes.geometry;g.computeBoundingBox();const b=g.boundingBox,cy=(b.min.y+b.max.y)/2,cz=b.max.z,ex=b.max.x*.7;
  const m=new THREE.SpriteMaterial({map:SPT,color:0xff2010,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false,opacity:.9});
  EYE21={sp:[-1,1].map(s=>{const sp=new THREE.Sprite(m);sp.position.set(s*ex,cy,cz+.01);sp.scale.set(.15,.15,1);sp.visible=false;av.head.add(sp);return sp}),m0:av.eyes.material,m1:new THREE.MeshBasicMaterial({color:0xff3018}),sm:m}}
 EYE21.sp.forEach(s=>s.visible=on);av.eyes.material=on?EYE21.m1:EYE21.m0}
function cnBeachOk21(){return(S.freed||0)==0&&S.cap&&!S.cap.some(c=>c.free)}
const _bs21=beachStart;beachStart=function(){if(CN21.endK=='malo')return;if(CN21.on&&CN21.kind=='end'){CN21.pendBeach=1;return}if(CN21.beachGo)return;_bs21()};
/* v7frame oculta todo lo que está a más de 14 m del jugador. En una cinemática v21 la cámara está lejos del jugador:
   ahí se mide desde la última posición de la cámara de la cinemática (CN21.cp; cam todavía está en el jugador a esta altura del cuadro). Los enemigos ocultos a propósito (e.hid21, o la cinemática del capataz) siguen ocultos. */
function hideEn21(e){return !!e.hid21||CUT.on&&e.t!='jefe'}
const _v7f21=v7frame;v7frame=function(){_v7f21();if(!S||!S.en)return;const cn=CN21.on&&CN21.cp;if(!cn&&_vf%6)return;
 if(cn){const cx=CN21.cp[0],cz=CN21.cp[1],cull=m=>{if(m)m.visible=Math.hypot(m.position.x-cx,m.position.z-cz)<18};
  (S.food||[]).forEach(f=>{if(!f.eaten)cull(f.m)});(S.keys0||[]).forEach(k=>{if(!k.taken)cull(k.m)});S.en.forEach(e=>cull(e.m));
  S.cap.forEach(c=>{if(!c.free)cull(c.m)});S.al.forEach(a=>cull(a.m));(S.dead||[]).forEach(d=>{if(!d.eaten)cull(d.m)})}
 for(const e of S.en)if(e.m&&e.m.visible&&hideEn21(e))e.m.visible=false};
function cnEnding21(kind){const sv=cnSave21(),ens=S.en.map(e=>[e,e.m&&e.m.visible]);ens.forEach(([e])=>{if(e.m)e.m.visible=false;e.hid21=1});
 S.gateP=1;try{setAvWep(av,S.wep||'cuchilla')}catch(er){}av.visible=true;av.rotation.set(0,0,0);av.position.set(15,0,kind=='malo'?37.4:34.4);
 const q=kind=='malo'?cnMalo21():kind=='bueno'?cnBueno21():cnCanon21(),end0=q.end;q.kind='end';
 q.end=function(abort){try{if(end0)end0(abort)}catch(er){console.error(er)}cnRestore21(sv);ens.forEach(([e,v])=>{if(e.m)e.m.visible=v;e.hid21=0});av.visible=false;cnEyes21(false);if(abort)return;
  if(S.st!='win')return;if(kind!='malo'&&(CN21.pendBeach||cnBeachOk21())){CN21.pendBeach=0;CN21.beachGo=1;_bs21()}else $('ov').style.display='flex'};
 cnPlay21(q)}
/* LA FUGA: el cerdo corre solo hacia la niebla */
function cnCanon21(){const Z0=34.4,zAt=t=>t<.3?Z0:Z0+(t-.3)*3.1;
 return{dur:9.6,
  frame(t,dt){const z=zAt(t);av.position.set(15+Math.sin(t*1.7)*.15,0,z);av.rotation.y=Math.sin(t*1.7)*.08;walkAnim(av,t>.3,true,false);
   if(t>.3&&(CN21.fx.st=(CN21.fx.st||0)-dt)<=0){CN21.fx.st=.27;snd(62,.07,Math.max(.015,.07-Math.max(0,t-6)*.015))}
   cnOnce21('b1',4.3,()=>cnBolt21(.9))},
  cam(t){const z=zAt(t);
   if(t<3.2){const k=cnE21(t/3.2);return{p:[13.7+.5*k,1.0+.5*k,31.6+1.6*k],l:[15,1.15,z+.5],fov:cfg.fov*.9}}
   if(t<6.4)return{p:[17.2,1.25,50.5],l:[15,1.2,z],fov:cfg.fov*.85};
   const k=cnE21((t-6.4)/3.2);return{p:[13,5.5+1.5*k,48],l:[15,.6,z],fov:cfg.fov}},
  light(t){spot.intensity=.9},
  sub(t){return t>3.9&&t<6.6?castTxt('{P} no miró atrás.'):''},
  fade(t){return t>7.8?(t-7.8)/1.8:0}}}
/* LA REVOLUCIÓN: todos salen juntos mientras amanece */
function cnBueno21(){const sp=1.2,L=S.al.map((a,i)=>{const r=Math.floor(i/3)+1,c=(i%3)-1;return{a,x:15+c*1.05+(r%2)*.35,z:34.4-r*1.25,dl:.2+r*.22+Math.random()*.15}}),pz=t=>34.4+Math.max(0,t-.15)*sp;
 const C0=new THREE.Color(),C1=new THREE.Color(0x5a4038),B1=new THREE.Color(0x6a4a40),A1=new THREE.Color(0x7a5a48);let f0=null,b0=null,a0=null,ai=0;
 return{dur:12.5,
  start(){f0=scene.fog.color.clone();b0=scene.background&&scene.background.isColor?scene.background.clone():null;a0=amb.color.clone();ai=amb.intensity;
   for(const o of L){o.a.x=o.x;o.a.z=o.z;o.a.m.position.set(o.x,0,o.z);o.a.m.rotation.y=0;o.a.m.visible=true}},
  frame(t){const z=pz(t);av.position.set(15,0,z);av.rotation.y=0;walkAnim(av,t>.15,false,false);
   for(const o of L){const zz=o.z+Math.max(0,t-o.dl)*sp;o.a.x=o.x+Math.sin(t*.9+o.dl*7)*.08;o.a.z=zz;o.a.m.position.set(o.a.x,0,zz);o.a.m.rotation.y=Math.sin(t*.7+o.dl*5)*.12}},
  light(t){const k=cnE21(t/9);scene.fog.color.copy(f0).lerp(C1,k);if(b0)scene.background.copy(b0).lerp(B1,k);amb.color.copy(a0).lerp(A1,k);amb.intensity=ai+.45*k;
   HEMI21.color.setHex(0xffc8a0);HEMI21.intensity=.16+.3*k;spot.intensity=.75;RAIN.visible=RAIN.visible&&k<.5},
  cam(t){const z=pz(t);
   if(t<4.6){const k=cnE21(t/4.6);return{p:[13.6,.85+.15*k,41.6+1.4*k],l:[15,1.35,Math.max(35.5,z-1.2)],fov:cfg.fov*.95}}
   if(t<8.6){const k=cnE21((t-4.6)/4);return{p:[17.8+.8*k,1.2+4.6*k,40.6+4*k],l:[15,1.0,z-1.8],fov:cfg.fov}}
   const k=cnE21((t-8.6)/3.9);return{p:[15.4,2.4+.6*k,39+2*k],l:[15,1.3,z+6],fov:cfg.fov*.92}},
  sub(t){return t>4.9&&t<8.3?'Por primera vez, nadie los contó.':t>8.9&&t<11.8?'Nadie volvió a ponerles un número.':''},
  fade(t){return t>10.6?(t-10.6)/1.9:0}}}
/* EL CARNICERO: ojos rojos, vuelve a entrar, el portón se cierra y las luces se apagan */
function cnMalo21(){const Z0=37.4,zAt=t=>t<4.3?Z0:t<7.6?Z0-(t-4.3)*1.25:Z0-3.3*1.25;let ai=0;
 return{dur:11.2,
  start(){cnEyes21(true);ai=amb.intensity;for(const l of LAMPS){l.col=0xff2a14;l.off21=Math.random()}GLC.forEach(c=>c.setHex(0xff2a14));for(const L of POOL)L.color.setHex(0xff2a14);
   amb.color.setHex(0x4a0806);HEMI.color.setHex(0x7a1810);HEMI21.color.setHex(0x8a1a10);HEMI21.groundColor.setHex(0x200404)},
  frame(t){const z=zAt(t);let ry=0,mv=false;if(t>=3.4&&t<4.3)ry=Math.PI*cnE21((t-3.4)/.9);else if(t>=4.3&&t<7.6){ry=Math.PI;mv=true}else if(t>=7.6)ry=Math.PI*(1-cnE21((t-7.6)/1.0));
   av.position.set(15,0,z);av.rotation.y=ry;walkAnim(av,mv,false,false);if(t<3.4&&av.body){av.body.position.y+=Math.sin(t*5)*.012;if(av.head)av.head.rotation.x=-.08+Math.sin(t*5)*.03}
   if(EYE21){const p=.12+.04*Math.sin(t*6);EYE21.sp.forEach(s=>s.scale.set(p,p,1))}
   S.gateP=t<5.8?1:t<7.1?1-cnE21((t-5.8)/1.3):0;
   cnOnce21('b1',1.2,()=>cnBolt21(.8));cnOnce21('clang',7.1,()=>{snd(420,.5,.12);snd(95,.4,.1);S.shk=Math.max(S.shk||0,8);try{FX15.spark(15,1.4,35.9,PERF?6:14,.8)}catch(e){}});
   cnOnce21('hum',8.2,()=>{snd(55,2.4,.08);burst(90,.6,2.2,.5,'sfx','lowpass')})},
  lamps(){const t=CN21.t;for(const l of LAMPS){const k=t>8.2+(l.off21||0)*1.8?0:l.k;l.k=k;l.bm.color.setRGB(.2+.8*k,.03*k,.02*k)}for(const L of POOL)if(L.lp)L.intensity=.9*L.lp.k*(S.gen?1.3:1)},
  light(t){const k=cnE21((t-8.2)/1.8);amb.intensity=ai*(1-k);HEMI.intensity*=1-k;spot.intensity=.66*(1-k)},
  cam(t){const z=zAt(t);
   if(t<3.4){const k=cnE21(t/3.4);return{p:[15.12,1.62,39.0-.6*k],l:[15,1.58,Z0],fov:cfg.fov*.75,hs:.004}}
   if(t<7.6){const k=cnE21((t-3.4)/4.2);return{p:[14.0+.4*k,1.4+.1*k,41-1.4*k],l:[15,1.3,z],fov:cfg.fov*.9}}
   const k=cnE21((t-7.6)/3.6);return{p:[15.35,1.55,36.9-.15*k],l:[15,1.5,z],fov:cfg.fov*(.85-.15*k),hs:.004}},
  sub(t){return t>.6&&t<3.3?castTxt('{P} podía irse.'):t>3.8&&t<7.4?'Pero alguien tenía que quedarse a cargo de la carnicería.':t>8.1&&t<10.6?'La fábrica tiene un nuevo dueño.':''},
  fade(t){return t>10.2?(t-10.2)/.9:0}}}
/* al ganar: la cinemática del final que corresponde y después la pantalla final (o la playa) */
const _end21c=end;end=function(k){const was=S.st;if(k=='over'&&CN21.on)cnStop21(true);_end21c(k);
 if(k!='win'||S.st!='win'||was!='play')return;const c=S.kills>=G&&S.freed<PF,r=S.freed>=PF;CN21.endK=c?'malo':r?'bueno':'canon';
 $('ov').style.display='none';try{cnEnding21(CN21.endK)}catch(e){console.error(e);$('ov').style.display='flex'}};
const _init21c=init;init=function(){if(CN21.on)cnStop21(true);_init21c();CN21.endK=null;CN21.pendBeach=0;CN21.beachGo=0;S.ci21=0;$('cnf21').style.opacity=0};
