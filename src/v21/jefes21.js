/* ===================== v21: jefes del ático (final malo) ===================== */
/* El escritor ({D}) se protege con las páginas de su diario: mientras quede alguna no se le puede herir, te drena la vida a
   distancia e invoca poseídos. Cada página rota le quita vida; sin páginas queda a un golpe de cualquier arma.
   El líder ({L}) pelea como el capataz (mismo daño: garrotazo, embestida, golpe al suelo e invocaciones) con sus propias
   animaciones: cae del techo al aparecer, culatazos con todo el torso, embestida de hombro y salto con golpe al suelo. */
WP.lider={rng:1.7,dmg:20,cd:75,spd:.036,hp:28};WP0.lider=Object.assign({},WP.lider);setDiff(cfg.diff);
const PGN21=6,PGL21=[],CONF21=[];
const PGT21=(()=>{const[c,k]=cv(128,160);k.fillStyle='#d8cdb0';k.fillRect(0,0,128,160);noiseL(k,0,0,128,160,500,.12,'90,70,40','255,250,230');
 k.strokeStyle='rgba(30,20,15,.85)';k.lineWidth=1.2;for(let y=18;y<150;y+=9){k.beginPath();let x=10;k.moveTo(x,y);while(x<118){x+=rnd(3,8);k.lineTo(x,y+rnd(-1.6,1.6))}k.stroke()}
 k.fillStyle='rgba(120,10,8,.8)';for(let i=0;i<3;i++){k.beginPath();k.arc(rnd(20,108),rnd(20,140),rnd(3,8),0,7);k.fill()}k.font='bold 22px Georgia';k.fillStyle='rgba(110,8,6,.9)';k.fillText('-3',rnd(20,80),rnd(40,140));
 return new THREE.CanvasTexture(c)})();
const PGM21=new THREE.MeshBasicMaterial({map:PGT21,side:THREE.DoubleSide,transparent:true}),PGG21=new THREE.PlaneGeometry(.3,.38);
const PGS21=new THREE.SpriteMaterial({map:SPT,color:0xffc070,transparent:true,opacity:.35,blending:THREE.AdditiveBlending,depthWrite:false});
const CFG21=new THREE.PlaneGeometry(.07,.09);
function pgMake21(e){if(e.pg21)return e.pg21;e.pg21=[];for(let i=0;i<PGN21;i++){const g=new THREE.Group(),m=new THREE.Mesh(PGG21,PGM21),s=new THREE.Sprite(PGS21);s.scale.set(.7,.7,1);g.add(m,s);g.userData.dyn=1;scene.add(g);PGL21.push(g);e.pg21.push({g,m,on:1})}
 if(e.pa21==null)e.pa21=Math.random()*6;if(e.pgR==null)e.pgR=e.aw?1:.12;
 if(e.m.aLf&&!e.m.book21){const b=new THREE.Mesh(new THREE.BoxGeometry(.16,.045,.22),new THREE.MeshStandardMaterial({color:0x3a1a10,roughness:.8}));b.position.set(0,-.3,.07);e.m.aLf.add(b);e.m.book21=b}return e.pg21}
function pgMask21(e){let m=0;(e.pg21||[]).forEach((p,i)=>{if(p.on)m|=1<<i});return m}
function pgFx21(x,y,z){for(let i=0;i<(PERF?6:12);i++){const m=new THREE.Mesh(CFG21,PGM21);m.position.set(x,y,z);m.userData.dyn=1;scene.add(m);CONF21.push({m,vx:rnd(-.03,.03),vy:rnd(.01,.05),vz:rnd(-.03,.03),s:rnd(-.3,.3),l:70})}
 const d=Math.hypot(x-S.x,z-S.z);if(d<16){burst(2600,1.4,.25,.55,'sfx','highpass');snd(1400,.25,.03);setTimeout(()=>snd(900,.3,.03),80)}}
function immFx21(e){try{FX15.steam(e.x,1.2,e.z,4,[.05,.02,.02])}catch(er){}snd(260,.12,.04);if(!S.imm21&&Math.hypot(e.x-S.x,e.z-S.z)<12){S.imm21=1;say(castTxt('Las páginas del diario protegen a {D}. Destrúyelas primero.'),300)}}
function inkFx21(x,z){try{FX15.puff(x,z,PERF?5:10);FX15.steam(x,.3,z,6,[.06,.02,.02])}catch(er){}if(Math.hypot(x-S.x,z-S.z)<16)snd(60,.6,.08)}
/* romper páginas (lo decide el anfitrión) */
function pgBreak21(e,i){const p=e.pg21&&e.pg21[i];if(!p||!p.on)return;p.on=0;p.g.visible=false;pgFx21(p.g.position.x,p.g.position.y,p.g.position.z);const left=e.pg21.filter(q=>q.on).length;
 e.rhp=Math.max(WP.escritor.hp*.04,WP.escritor.hp*left/PGN21);e.hit=10;if(NET.role=='host')netSend({t:'e',k:'pg',i:e.nid,m:pgMask21(e)});if(!left)pgAll21(e)}
function pgAll21(e){if(e.vuln)return;e.vuln=1;if(NET.role!='client'){e.hp=.001;e.stun=Math.max(e.stun||0,120)}say(castTxt('Las páginas de {D} se deshacen en el aire. Está indefenso: un solo golpe basta.'),360)}
function pgHit21(px,pz,fx,fz,rng,arc,ray){let n=0;for(const e of S.en){if(e.t!='escritor'||!e.pg21||e.hp<=0)continue;for(let i=0;i<e.pg21.length;i++){const p=e.pg21[i];if(!p.on)continue;const gx=p.g.position.x,gz=p.g.position.z,dx=gx-px,dz=gz-pz,d=Math.hypot(dx,dz)||.01;
  if(ray){const t=dx*fx+dz*fz;if(t<=0||t>rng||Math.abs(dx*fz-dz*fx)>.42||!los(px,pz,gx,gz))continue}else if(d>rng+.35||(dx*fx+dz*fz)/d<arc-.08)continue;
  pgBreak21(e,i);n++;if(ray)return n}}return n}
/* golpes al escritor protegido: no le bajan la vida ni lo aturden, solo muestran que está protegido */
function escrImm21(){for(const e of S.en)if(e.t=='escritor'&&!e.vuln&&e.rhp!=null&&e.hp<1e6){e.hp=1e6;e.stun=0;immFx21(e);if(NET.role=='host')netSend({t:'e',k:'pgi',i:e.nid})}}
const _ss21j=spawnSuit;spawnSuit=function(x,z,t,nid){const e=_ss21j(x,z,t,nid);if(t=='escritor'&&e.rhp==null){e.rhp=WP.escritor.hp;e.hp=1e6}return e};
const _mf21j=meleeFrom;meleeFrom=function(px,pz,fx,fz,W,mul,by){const n=pgHit21(px,pz,fx,fz,W.rng,W.arc,false);const r=_mf21j(px,pz,fx,fz,W,mul,by);escrImm21();return r||n>0};
const _gf21j=gunFrom;gunFrom=function(px,pz,ang,W,mul,by){const fx=Math.cos(ang),fz=Math.sin(ang);let n=pgHit21(px,pz,fx,fz,W.range,0,true);if(W.pel&&n)n+=pgHit21(px,pz,fx,fz,W.range,0,true);const r=_gf21j(px,pz,ang,W,mul,by);escrImm21();return r||n>0};
/* rayo que drena la vida (con sangre que vuela hacia el escritor) */
const BEAM21=(()=>{const g=new THREE.Group(),m=new THREE.Mesh(new THREE.CylinderGeometry(.025,.07,1,8,1,true).rotateX(Math.PI/2).translate(0,0,.5),new THREE.MeshBasicMaterial({color:0xff2010,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false}));g.add(m);g.visible=false;g.userData.dyn=1;scene.add(g);return{g,m,t:0,e:null,T:null}})();
function beam21(e,T){BEAM21.e=e;BEAM21.T=T;BEAM21.t=.5;e.cast21=30;if(Math.hypot(e.x-S.x,e.z-S.z)<16){snd(180,.45,.05);snd(95,.5,.06)}}
/* invocaciones (anfitrión) */
function b2Summon21(e,types){const A=W18.AX;let k=0;for(const ty of types){for(let tr=0;tr<14;tr++){const a=Math.random()*6.283,r=2.6+Math.random()*2.6,x=e.x+Math.sin(a)*r,z=e.z+Math.cos(a)*r;
  if(x<A+.8||x>A+29.2||z<.8||z>19.2||hit(x,z,.42))continue;const s=spawnSuit(x,z,ty);s.sm21=1;s.al=9999;inkFx21(x,z);if(NET.role=='host')netSend({t:'e',k:'sp3',ni:s.nid,ty,x:nr2(x),z:nr2(z)});k++;break}}return k}
/* IA */
function b2Wake21(e){if(e.aw)return;e.aw=1;S.b2a=1;if(e.t=='lider'&&!e.appD){e.appD=1;e.app=72;b2Say('{L}: "Llegaste, cerdo. Mataste a todos los que confiaron en ti. Ahora te toca a ti."')}
 if(e.t=='escritor'){try{FX15.puff(e.x,e.z,6)}catch(er){}}if(NET.role=='host')netSend({t:'e',k:'b2w',i:e.nid})}
boss2Upd=function(e,T,d,W,dx,dz){if(e.cd>0)e.cd--;const vis=(S.t+(e.nid||0))%5==0?(e.vis=d<14&&los(e.x,e.z,T.x,T.z)):e.vis;
 if(e.t=='escritor'&&e.rhp==null){e.rhp=W.hp;e.hp=1e6}
 if(!e.aw){const hurtE=e.t=='escritor'?(e.hp<1e6||e.rhp<W.hp):e.hp<W.hp;if(vis&&d<10||hurtE)b2Wake21(e);
  else{e.w+=(Math.random()-.5)*.2;mv(e,Math.cos(e.w)*.01,Math.sin(e.w)*.01,.3);e.m.rotation.y=Math.atan2(Math.cos(e.w),Math.sin(e.w));if(e.t=='escritor'&&e.hp<1e6&&!e.vuln)e.hp=1e6;return}}
 e.al=150;if(e.t=='escritor')escr21Upd(e,T,d,W,dx,dz,vis);else lider21Upd(e,T,d,W,dx,dz)};
function escr21Upd(e,T,d,W,dx,dz,vis){
 if(!e.vuln&&e.hp<1e6){e.hp=1e6;immFx21(e);if(NET.role=='host')netSend({t:'e',k:'pgi',i:e.nid})}
 if(e.cast21>0)e.cast21--;
 if(!e.vuln){/* drena a distancia */
  e.dr21=(e.dr21||0)+1;if(e.dr21>=80){e.dr21=0;if(d<13&&(vis||los(e.x,e.z,T.x,T.z))){const D=DIF[cfg.diff]||DIF.normal,dm=Math.max(2,Math.round(5*D.dmg));hurtP(T,dm,e);beam21(e,T);if(NET.role=='host')netSend({t:'e',k:'dr',i:e.nid,to:T===S?NET.id:T.id})}}
  /* invoca poseídos */
  e.su21=(e.su21||0)+1;if(e.su21>=840){e.su21=0;if(S.en.filter(q=>q.sm21&&q.hp>0).length<4){if(b2Summon21(e,['basic','basic']))e.cast21=40}}}
 /* acecha en zigzag, se lanza y se aleja */
 if(e.hit>10&&e.ph!='back'){e.ph='back';e.pt=40}
 if(e.ph=='idle'||e.ph=='stalk'){if(e.ph=='idle'){e.ph='stalk';e.pt=60+Math.random()*70|0;e.sd=Math.random()<.5?1:-1}const tx=-dz/(d||1)*e.sd,tz=dx/(d||1)*e.sd,rad=d>4.6?1:d<3?-1:0,zz=Math.sin(S.t*.15+(e.nid||0))*.6;
  mv(e,(tx+dx/(d||1)*rad*.8+tx*zz)*W.spd*1.25,(tz+dz/(d||1)*rad*.8+tz*zz)*W.spd*1.25,.3);if(Math.random()<.01)e.sd*=-1;e.m.rotation.y=Math.atan2(dx,dz);if(--e.pt<=0&&vis){e.ph='lunge';e.pt=34}}
 else if(e.ph=='lunge'){const sp=W.spd*2.7;mv(e,dx/(d||1)*sp,dz/(d||1)*sp,.3);e.m.rotation.y=Math.atan2(dx,dz);if(d<1.25&&e.cd<=0&&!e.hitAt){e.cd=W.cd;e.atk=20;e.pp=!e.pp;e.hitAt=5;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:e.pp?1:0});snd(2600,.05,.03);e.ph='back';e.pt=46}else if(--e.pt<=0){e.ph='back';e.pt=30}}
 else{mv(e,-dx/(d||1)*W.spd*1.5,-dz/(d||1)*W.spd*1.5,.3);e.m.rotation.y=Math.atan2(dx,dz);if(--e.pt<=0){e.ph='stalk';e.pt=50+Math.random()*80|0;e.sd=Math.random()<.5?1:-1}}}
function lider21Upd(e,T,d,W,dx,dz){
 if(e.app>0)return;   /* todavía está cayendo del techo */
 let dr=Math.atan2(dx,dz)-e.m.rotation.y;dr=Math.atan2(Math.sin(dr),Math.cos(dr));e.m.rotation.y+=dr*.2;
 if(e.sl>0){e.sl--;if(e.sl==14)bossSlam(e);return}if(e.slcd>0)e.slcd--;
 if(d<5.2&&d>1.6&&(e.slcd||0)<=0&&!(e.chg>0)&&!e.hitAt){e.sl=54;e.slcd=420;H('shout',e);if(NET.role=='host')netSend({t:'e',k:'slw',i:e.nid});return}
 const f=e.hp/W.hp;
 if(!e.sum1&&f<.7){e.sum1=1;if(b2Summon21(e,['club','navaja']))b2Say('{L}: "¡Rebeldes! ¡Al cerdo!"')}
 else if(!e.sum2&&f<.35){e.sum2=1;if(b2Summon21(e,['cuchillo','club']))b2Say('{L}: "¡Todavía quedamos algunos!"')}
 else if((e.sumT=(e.sumT||0)+1)>1500){e.sumT=0;if(S.en.filter(q=>q.sm21&&q.hp>0).length<2)b2Summon21(e,['navaja'])}
 if(!e.l50&&f<.5){e.l50=1;b2Say('{L}: "Te abrimos la puerta de las jaulas... y nos encerraste en una peor."')}
 if(e.chg>0){e.chg--;mv(e,e.cvx,e.cvz,.45);if(d<1.5&&!e.hitAt&&e.cd<=0){e.cd=W.cd;e.atk=20;e.hitAt=6;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:1})}return}
 if(e.ccd>0)e.ccd--;if(d>3&&d<9&&(e.ccd||0)<=0&&!e.hitAt&&los(e.x,e.z,T.x,T.z)){e.chg=38;e.ccd=330;e.cvx=dx/d*.11;e.cvz=dz/d*.11;H('shout',e);if(NET.role=='host')netSend({t:'e',k:'chg21',i:e.nid});return}
 if(d>W.rng*.8)mv(e,dx/d*W.spd,dz/d*W.spd,.45);
 if(d<W.rng&&e.cd<=0&&!e.hitAt){e.cd=W.cd;e.atk=20;e.pp=!e.pp;e.hitAt=14;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:e.pp?1:0})}}
/* contadores visuales por paso (en todos los equipos) */
const _upd21j=upd;upd=function(){_upd21j();for(const e of S.en){if(e.app>0)e.app--;if(NET.role=='client'){if(e.chg21>0)e.chg21--;if(e.cast21>0)e.cast21--}}};
/* poses y efectos por cuadro */
let _jT21=performance.now();
function b2Frame21(){const now=performance.now(),dt=Math.min(.1,(now-_jT21)/1000),tt=now/1000;_jT21=now;
 for(let i=CONF21.length-1;i>=0;i--){const c=CONF21[i];c.vy-=.0016;c.vx*=.98;c.vz*=.98;c.m.position.x+=c.vx;c.m.position.y=Math.max(.02,c.m.position.y+c.vy);c.m.position.z+=c.vz;c.m.rotation.x+=c.s;c.m.rotation.y+=c.s*.7;if(--c.l<=0){scene.remove(c.m);CONF21.splice(i,1)}}
 const B=BEAM21;if(B.t>0&&B.e&&B.e.m&&B.T){B.t-=dt;const x0=B.e.m.position.x,z0=B.e.m.position.z,y0=1.35,x1=B.T.x,z1=B.T.z,y1=1.05,L=Math.hypot(x1-x0,y1-y0,z1-z0)||.1;
  B.g.position.set(x0,y0,z0);B.g.lookAt(x1,y1,z1);B.g.scale.set(1,1,L);B.m.material.opacity=Math.min(1,B.t/.15)*(.55+.3*Math.sin(now*.05));B.g.visible=true;
  if(Math.random()<.7)bleed(x1+rnd(-.1,.1),y1,z1+rnd(-.1,.1),2,(x0-x1)/L,(z0-z1)/L)}else B.g.visible=false;
 for(const e of S.en){const m=e.m;if(!m||!m.body)continue;
  if(e.t=='escritor'){const P=pgMake21(e);
   if(NET.role=='client'&&e.paT!=null){e.paT+=dt*.85;let dd=e.paT-e.pa21;dd=Math.atan2(Math.sin(dd),Math.cos(dd));e.pa21+=dt*.85+dd*Math.min(1,dt*3)}else e.pa21+=dt*.85;
   if(e.aw&&e.pgR<1&&!CN21.on)e.pgR=Math.min(1,e.pgR+dt/1.4);const R0=e.pgR==null?1:e.pgR;
   for(let i=0;i<P.length;i++){const p=P[i];p.g.visible=m.visible&&!!p.on;if(!p.g.visible)continue;const a=e.pa21+i*Math.PI*2/PGN21,R=.25+(1.55+.22*Math.sin(tt*1.3+i*1.7))*R0;
    p.g.position.set(m.position.x+Math.sin(a)*R,1.05+(.25+.3*Math.sin(tt*1.9+i*2.1))*R0,m.position.z+Math.cos(a)*R);p.m.rotation.set(Math.sin(tt*3+i)*.35,a+Math.PI/2+Math.sin(tt*2.2+i)*.3,Math.sin(tt*2.7+i*1.3)*.25)}
   if(e.cast21>0){/* levanta el diario hacia ti mientras drena o invoca */
    const k=Math.min(1,e.cast21/10);m.aL.rotation.x=-1.35*k+m.aL.rotation.x*(1-k);m.aLf.rotation.x=-.3*k;m.body.rotation.x=-.1*k;if(m.head)m.head.rotation.x=-.2*k}
   if(e.vuln&&e.stun>0){/* sin páginas: se arrodilla, temblando */
    m.body.rotation.x=.5;m.position.y=-.2;m.lL.rotation.x=-1.0;m.lR.rotation.x=-1.0;m.lLs.rotation.x=1.3;m.lRs.rotation.x=1.3;m.aL.rotation.x=-.3;m.aR.rotation.x=-.3;if(m.head)m.head.rotation.x=.4+Math.sin(tt*30)*.03}}
  else if(e.t=='lider'){let y=0;
   if(e.app>0){const a=e.app;
    if(a>48){const u=(72-a)/24;y=3.1*(1-u*u);m.lL.rotation.x=m.lR.rotation.x=-.6;m.lLs.rotation.x=m.lRs.rotation.x=.9;m.aL.rotation.z=.9;m.aR.rotation.z=-.9;m.aL.rotation.x=m.aR.rotation.x=-.5}
    else{if(!e.land21){e.land21=1;try{FX15.puff(e.x,e.z,PERF?8:18)}catch(er){}const dd=Math.hypot(e.x-S.x,e.z-S.z);if(dd<14){S.shk=Math.max(S.shk||0,dd<6?18:9);snd(50,.6,.14);burst(120,.7,.4,.9,'sfx','lowpass')}H('shout',e)}
     if(a>26){m.body.rotation.x=.55;y=-.21;m.lL.rotation.x=m.lR.rotation.x=-1.1;m.lLs.rotation.x=m.lRs.rotation.x=1.4;m.aL.rotation.x=-.35;m.aL.rotation.z=.2;m.aR.rotation.x=-.6;if(m.head)m.head.rotation.x=.25}
     else{const k=Math.sin((26-a)/26*Math.PI);m.aR.rotation.x=m.aL.rotation.x=-2.6*k-.5*(1-k);m.aRf.rotation.x=m.aLf.rotation.x=-.4;m.aL.rotation.z=.15;m.aR.rotation.z=-.15;if(m.head)m.head.rotation.x=-.4*k;m.body.rotation.x=-.12*k}}}
   else if(e.sl>0){/* salto con golpe al suelo */
    const s=e.sl;if(s>44){const k=(54-s)/10;m.body.rotation.x=.4*k;y=-.15*k;m.lLs.rotation.x=m.lRs.rotation.x=1.1*k;m.lL.rotation.x=m.lR.rotation.x=-.8*k;m.aR.rotation.x=m.aL.rotation.x=-.6-1.2*k}
    else if(s>14){const u=(44-s)/30;y=Math.sin(u*Math.PI)*1.0;m.aR.rotation.x=m.aL.rotation.x=-2.8;m.aRf.rotation.x=m.aLf.rotation.x=-.3;m.body.rotation.x=-.15+.6*u;m.lLs.rotation.x=m.lRs.rotation.x=.8}
    else{const k=s/14;m.aR.rotation.x=m.aL.rotation.x=-.5;m.aRf.rotation.x=m.aLf.rotation.x=-.2;m.body.rotation.x=.55*k+.1;y=-.15*k;m.lLs.rotation.x=m.lRs.rotation.x=1.0*k;m.lL.rotation.x=m.lR.rotation.x=-.7*k}}
   else if(e.chg>0||e.chg21>0){/* embestida de hombro */
    m.body.rotation.x=.45;m.body.rotation.y=-.35;m.aR.rotation.x=-.25;m.aRf.rotation.x=-1.6;m.aL.rotation.x=-.4;m.aLf.rotation.x=-1.7;if(m.head)m.head.rotation.x=.3}
   m.position.y=y}}}
const _v15f21j=v15frame;v15frame=function(){_v15f21j();try{b2Frame21()}catch(er){console.warn(er)}};
/* al morir el escritor se borran sus páginas */
const _die21j=die;die=function(e){if(e.t=='escritor'&&e.pg21){for(const p of e.pg21){if(p.on)pgFx21(p.g.position.x,p.g.position.y,p.g.position.z);p.on=0;scene.remove(p.g)}}_die21j(e)};
const _init21j=init;init=function(){_init21j();PGL21.forEach(g=>scene.remove(g));PGL21.length=0;CONF21.forEach(c=>scene.remove(c.m));CONF21.length=0;BEAM21.t=0;BEAM21.g.visible=false;S.imm21=0};
/* barras de vida: el escritor muestra su vida real (baja con cada página rota) y cuántas páginas le quedan */
b2Bar=function(){const el=$('b2bar');if(!el)return;let any=0;for(const r of el.children){const t=r.dataset.t,e=S.en.find(q=>q.t==t&&q.hp>0);
  const f=NET.role=='client'?(S.b2h?S.b2h[t=='escritor'?0:1]/100:1):e?Math.max(0,t=='escritor'&&e.rhp!=null?e.rhp:e.hp)/WP[t].hp:0;
  const on=S.st=='play'&&e&&(e.aw||S.b2a)&&Math.abs(e.x-S.x)+Math.abs(e.z-S.z)<22;r.style.display=on?'block':'none';
  if(on){any=1;let nm=castTxt(t=='escritor'?'EL ESCRITOR ({D})':'{L}, LÍDER REBELDE').toUpperCase();if(t=='escritor'){const n=e.pg21?e.pg21.filter(p=>p.on).length:PGN21;nm+=n?' · PÁGINAS: '+n:' · ¡INDEFENSO!'}
   if(r.firstChild.textContent!==nm)r.firstChild.textContent=nm;r.lastChild.firstChild.style.width=(Math.max(0,Math.min(1,f))*100)+'%';if(e.m.tag2)e.m.tag2.visible=true}}
 el.style.display=any?'block':'none'};
/* red: páginas, ángulo de giro, drenaje, invocaciones, embestida y aparición del líder */
const _snx21j=netSnapX;netSnapX=function(W){_snx21j(W);const es=S.en.filter(e=>e.t=='escritor'&&e.pg21);if(!es.length)return;W.pg=[];W.pa=[];
 for(const e of es){W.pg.push(e.nid,pgMask21(e));W.pa.push(e.nid,Math.round(((e.pa21%6.2832)+6.2832)%6.2832*100))}
 if(W.b2h){const e=es[0];W.b2h[0]=Math.round(Math.max(0,e.rhp!=null?e.rhp:WP.escritor.hp)/WP.escritor.hp*100)}};
function pgApply21(e,mask){const P=pgMake21(e);P.forEach((p,i)=>{const on=!!(mask&(1<<i));if(p.on&&!on){p.on=0;p.g.visible=false;pgFx21(p.g.position.x,p.g.position.y,p.g.position.z)}});if(!mask)pgAll21(e)}
const _naw21j=netApplyW;netApplyW=function(m){_naw21j(m);if(NET.role!='client')return;
 if(m.pg)for(let i=0;i<m.pg.length;i+=2){const e=NET.enMap.get(m.pg[i]);if(e&&e.t=='escritor')pgApply21(e,m.pg[i+1])}
 if(m.pa)for(let i=0;i<m.pa.length;i+=2){const e=NET.enMap.get(m.pa[i]);if(e&&e.t=='escritor')e.paT=m.pa[i+1]/100}};
const _nev21j=netEvent;netEvent=function(m){if(NET.role=='client'&&NET.started){const e=m.i!=null?NET.enMap.get(m.i):null;
  if(m.k=='pg'){if(e&&e.t=='escritor')pgApply21(e,+m.m);return}
  if(m.k=='pgi'){if(e)immFx21(e);return}
  if(m.k=='dr'){if(e){const T=m.to==NET.id?S:[...NET.P.values()].find(p=>p.id==m.to);if(T)beam21(e,T)}return}
  if(m.k=='sp3'){if(!NET.enMap.get(m.ni)){const s=spawnSuit(+m.x,+m.z,HUM18.has(m.ty)?m.ty:'basic',m.ni);s.sm21=1;inkFx21(+m.x,+m.z)}return}
  if(m.k=='chg21'){if(e)e.chg21=38;return}
  if(m.k=='b2w'&&e&&e.t=='lider'&&!e.appD){e.appD=1;e.app=72;b2Say('{L}: "Llegaste, cerdo. Mataste a todos los que confiaron en ti. Ahora te toca a ti."')}}
 _nev21j(m)};
