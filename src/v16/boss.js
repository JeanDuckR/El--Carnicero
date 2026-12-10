/* ===================== v16: llegada del capataz (cinemática), golpe al suelo y cerdos de traje ===================== */
WP.traje={rng:1.25,dmg:11,cd:58,spd:.037,hp:5};WP.trajep={ranged:1,rng:11,keep:5.5,dmg:10,cd:100,spd:.03,hp:4};WP0.traje=Object.assign({},WP.traje);WP0.trajep=Object.assign({},WP.trajep);setDiff(cfg.diff);
const _mkEn16=mkEn;mkEn=function(x,z,t){if(t!='traje'&&t!='trajep')return _mkEn16(x,z,t);return{x,z,t,hp:WP[t].hp,cd:40,atk:0,w:0,al:9999,m:person16(0x141418,0x111111,{pig:true,suit:true,skin:0xe8a0a8,w:t=='trajep'?'pistola':'club'})}};
/* camioneta del capataz: pickup con pasos de rueda, caja abierta con barra antivuelco, parrilla cromada,
   espejos, barra de luces ámbar y faros que iluminan de verdad (foco sin sombras, sólo en PC) */
const VAN16=(()=>{const g=new THREE.Group(),seg=PERF?10:18,bev=PERF?0:.05,B=[],GL=[],HL=[],TL=[],CH=[],DK=[];
 const arch=(s,xw)=>{const a0=Math.PI-Math.asin(.16),a1=Math.asin(.16);for(let i=0;i<=12;i++){const a=a0+(a1-a0)*i/12;s.lineTo(xw+.5*Math.cos(a),.42+.5*Math.sin(a))}};
 const sh=new THREE.Shape();sh.moveTo(-2.55,.55);sh.lineTo(-2.05,.5);arch(sh,-1.55);sh.lineTo(1.2,.5);arch(sh,1.7);sh.lineTo(2.5,.5);sh.lineTo(2.52,.85);sh.lineTo(.25,.85);sh.lineTo(.25,1.92);sh.quadraticCurveTo(.25,2.0,.13,2.0);sh.lineTo(-.95,2.0);sh.quadraticCurveTo(-1.06,2.0,-1.11,1.93);sh.lineTo(-1.45,1.45);sh.lineTo(-2.42,1.32);sh.quadraticCurveTo(-2.58,1.28,-2.58,1.1);sh.lineTo(-2.55,.55);
 const body=new THREE.ExtrudeGeometry(sh,{depth:2.0,bevelEnabled:!PERF,bevelThickness:.05,bevelSize:.05,bevelSegments:2,curveSegments:6});body.translate(0,0,-1);body.rotateY(-Math.PI/2);B.push(body);
 const slab=(pts,w,off)=>{const s=new THREE.Shape();s.moveTo(pts[0][0],pts[0][1]);pts.slice(1).forEach(p=>s.lineTo(p[0],p[1]));const q=new THREE.ExtrudeGeometry(s,{depth:w,bevelEnabled:false});q.translate(0,0,off);q.rotateY(-Math.PI/2);return q};
 const SX=1.0+bev,FZ=-2.58-bev,RZ=2.52+bev;
 /* caja abierta: paredes, compuerta, piso oscuro y barra antivuelco */
 for(const sx of[-1,1]){B.push(new THREE.BoxGeometry(.08,.34,2.27).translate(sx*(SX-.04),1.01,1.385));CH.push(new THREE.CylinderGeometry(.035,.035,1.0,8).translate(sx*.84,1.68,.48));TL.push(new THREE.BoxGeometry(.1,.26,.03).translate(sx*(SX-.05),1.0,RZ+.012));
  CH.push(new THREE.BoxGeometry(.05,.05,.2).translate(sx*(SX+.07),1.5,-1.3));DK.push(new THREE.BoxGeometry(.06,.16,.24).translate(sx*(SX+.17),1.5,-1.3));
  HL.push(new THREE.BoxGeometry(.34,.15,.04).translate(sx*.7,1.08,FZ-.012));CH.push(new THREE.BoxGeometry(.4,.21,.03).translate(sx*.7,1.08,FZ-.004))}
 B.push(new THREE.BoxGeometry(1.84,.34,.08).translate(0,1.01,2.48));DK.push(new THREE.BoxGeometry(1.84,.02,2.2).translate(0,.865,1.38));
 const rb=new THREE.CylinderGeometry(.035,.035,1.68,8);rb.rotateZ(Math.PI/2);rb.translate(0,2.18,.48);CH.push(rb);
 /* parrilla, paragolpes y escape */
 DK.push(new THREE.BoxGeometry(1.24,.32,.04).translate(0,1.0,FZ-.006));for(const y of[1.18,.82])CH.push(new THREE.BoxGeometry(1.32,.035,.05).translate(0,y,FZ-.012));for(let i=-2;i<=2;i++)CH.push(new THREE.BoxGeometry(.025,.32,.05).translate(i*.25,1.0,FZ-.014));
 CH.push(new THREE.BoxGeometry(2.14,.2,.18).translate(0,.6,FZ-.04),new THREE.BoxGeometry(2.14,.18,.16).translate(0,.6,RZ+.05));const ex=new THREE.CylinderGeometry(.045,.045,.3,8);ex.rotateX(Math.PI/2);ex.translate(.62,.42,RZ-.02);CH.push(ex);
 /* vidrios: parabrisas, luneta y ventanilla del acompañante (la del conductor va en la puerta) */
 const wl=Math.hypot(.34,.48),wa=Math.atan2(.34,.48),ws=new THREE.BoxGeometry(1.8,wl,.02);ws.rotateX(wa);ws.translate(0,1.69+.589*(bev+.012),-1.28-.808*(bev+.012));GL.push(ws);
 GL.push(new THREE.BoxGeometry(1.5,.48,.02).translate(0,1.62,.25+bev+.012));const sideW=[[.05,1.47],[1.22,1.47],[1.22,1.86],[.42,1.86],[.05,1.5]];
 {const q=slab(sideW,.02,0);q.translate(SX+.012,0,-1.25);GL.push(q)}
 /* barra de luces */
 DK.push(new THREE.BoxGeometry(1.3,.06,.22).translate(0,2.0+bev+.03,-.45));const BLm=new THREE.MeshBasicMaterial({color:0x2a1a08}),BRm=new THREE.MeshBasicMaterial({color:0x2a1a08});
 const bl=new THREE.Mesh(new THREE.BoxGeometry(.52,.09,.17),BLm);bl.position.set(-.34,2.0+bev+.1,-.45);const br=new THREE.Mesh(new THREE.BoxGeometry(.52,.09,.17),BRm);br.position.set(.34,2.0+bev+.1,-.45);g.add(bl,br);
 /* ruedas */
 const tire=lp16([[.2,-.15],[.34,-.16],[.39,-.13],[.41,0],[.39,.13],[.34,.16],[.2,.15]],seg,0),rim=lp16([[0,-.11],[.12,-.11],[.19,-.12],[.205,0],[.19,.12],[.12,.11],[0,.11]],seg,0),T=[],RM=[];
 for(const sx of[-1,1])for(const zz of[-1.55,1.7]){T.push(tire.clone().rotateZ(Math.PI/2).translate(sx*.98,.42,zz));RM.push(rim.clone().rotateZ(Math.PI/2).translate(sx*.98,.42,zz))}
 g.add(new THREE.Mesh(mergeGeos(B),M15('paintR')),new THREE.Mesh(mergeGeos(GL),M15('glass')),new THREE.Mesh(mergeGeos(HL),M15('lens')),new THREE.Mesh(mergeGeos(TL),M15('tail')),new THREE.Mesh(mergeGeos(T.concat(DK)),M15('rubber')),new THREE.Mesh(mergeGeos(RM.concat(CH)),M15('steel')));
 /* puerta del conductor (lado izquierdo, bisagra adelante): panel, ventanilla, manija */
 const door=new THREE.Group();door.position.set(-SX,0,-1.25);
 {const p=slab([[0,.62],[1.3,.62],[1.3,1.44],[0,1.44]],.05,-.03);const f=slab([[0,1.44],[1.3,1.44],[1.3,1.9],[.38,1.9],[0,1.47]],.05,-.03);const gw=slab(sideW,.02,0);gw.translate(-.012,0,0);const hd=new THREE.BoxGeometry(.03,.04,.16).translate(-.04,1.3,1.05);
  door.add(new THREE.Mesh(mergeGeos([p]),M15('paintR')),new THREE.Mesh(gw,M15('glass')),new THREE.Mesh(hd,M15('steel')));const fr=new THREE.Mesh(mergeGeos([f]),M15('paintR'));fr.scale.set(1,1,1);door.add(fr)}
 g.add(door);
 /* conos de luz de los faros */
 const[c,k]=cv(8,64),gr=k.createLinearGradient(0,0,0,64);gr.addColorStop(0,'rgba(255,255,255,0)');gr.addColorStop(.2,'rgba(255,255,255,.8)');gr.addColorStop(1,'rgba(255,255,255,0)');k.fillStyle=gr;k.fillRect(0,0,8,64);
 const bm=new THREE.MeshBasicMaterial({color:0xfff2c8,map:new THREE.CanvasTexture(c),transparent:true,opacity:.16,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide});const beams=new THREE.Group();
 for(const sx of[-1,1]){const cn=new THREE.Mesh(new THREE.ConeGeometry(.9,7,12,1,true),bm);cn.rotation.x=Math.PI/2;cn.position.set(sx*.7,1.0,FZ-3.5);beams.add(cn)}g.add(beams);
 g.userData.dyn=1;g.visible=false;scene.add(g);
 /* foco de los faros: va en la escena (no dentro de la camioneta) para que el número de luces no cambie y no se recompilen sombreadores */
 let sp=null;if(!PERF){sp=new THREE.SpotLight(0xfff0d0,0,24,.6,.55,1.2);sp.position.set(15,1.1,41);sp.target.position.set(15,0,30);scene.add(sp,sp.target)}
 return{g,door,beams,bl:BLm,br:BRm,sp,bar:0,on:0}})();
const VANR=[13.9,29.0,2.2,5.0];
function vanAt(z){VAN16.g.position.set(15,0,z);VAN16.g.visible=true;if(VAN16.sp){VAN16.sp.position.set(15,1.1,z-2.5);VAN16.sp.target.position.set(15,0,z-13)}}
function vanLights(h,bar){VAN16.on=h?1:0;VAN16.bar=bar?1:0;VAN16.beams.visible=!!h;if(VAN16.sp)VAN16.sp.intensity=h&&VAN16.g.visible?2.4:0;if(!bar){VAN16.bl.color.setHex(0x2a1a08);VAN16.br.color.setHex(0x2a1a08)}}
/* saca de la huella de la camioneta a quien haya quedado adentro (enemigos y el jugador local) */
function vanClear(){const[x0,z0,w,d]=VANR,m=.35,out=o=>{if(o.x>x0-m&&o.x<x0+w+m&&o.z>z0-m&&o.z<z0+d+m){const L=o.x-(x0-m),R=x0+w+m-o.x,F=o.z-(z0-m),K=z0+d+m-o.z,mn=Math.min(L,R,F,K);if(mn==L)o.x=x0-m-.05;else if(mn==R)o.x=x0+w+m+.05;else if(mn==F)o.z=z0-m-.05;else o.z=z0+d+m+.05;if(o.m)o.m.position.set(o.x,o.m.position.y,o.z)}};
 if(NET.role!='client')for(const e of S.en)if(e.t!='jefe'&&e.hp>0)out(e);out(S)}
function vanPark(){vanAt(31.5);VAN16.door.rotation.y=0;if(walls.indexOf(VANR)<0)walls.push(VANR);vanClear()}
function vanHide(){VAN16.g.visible=false;const i=walls.indexOf(VANR);if(i>=0)walls.splice(i,1);VAN16.door.rotation.y=0;if(VAN16.sp)VAN16.sp.intensity=0}
/* cinemática: llega con la camioneta, se baja, cierra el portón a mano y viene por ti */
const CUT={on:0,t:0,eng:0},CUTL=14.4;
{const st=document.createElement('style');st.textContent='.cbar16{position:fixed;left:0;right:0;height:13vh;background:#000;z-index:30;transition:transform .6s;pointer-events:none}#cbt16{top:0;transform:translateY(-100%)}#cbb16{bottom:0;transform:translateY(100%);display:flex;align-items:center;justify-content:center;color:#e8d8c8;font:16px Georgia,serif;text-align:center;padding:0 8vw}body.cut16 #cbt16,body.cut16 #cbb16{transform:none}body.cut16 #hud,body.cut16 #mini,body.cut16 #tip,body.cut16 #hb16,body.cut16 #bossbar,body.cut16 #tc,body.cut16 #netl,body.cut16 #msg,body.cut16 #ms{visibility:hidden!important}#cskip16{position:fixed;right:14px;bottom:15vh;z-index:31;color:#bba;font:12px monospace;opacity:0;transition:opacity .5s;pointer-events:none}body.cut16 #cskip16{opacity:.7}';document.head.appendChild(st);
 document.body.insertAdjacentHTML('beforeend','<div class="cbar16" id="cbt16"></div><div class="cbar16" id="cbb16"></div><div id="cskip16">E / espacio / tocar: saltar</div>');
 addEventListener('pointerdown',()=>{if(CUT.on)cutSkip()},true)}
function cutStart(){if(CUT.on)return;CUT.on=1;CUT.t=0;CUT.eng=0;CUT.fx={};S.mt=0;S.msg='';document.body.classList.add('cut16');const b=bossE();if(b){b.awake=1;b.intro=0;b.cry=Math.PI}vanAt(44);vanLights(1,1);if(NET.role!='client')S.bph=1}
function cutEnd(){if(!CUT.on)return;CUT.on=0;document.body.classList.remove('cut16');cleaver.visible=true;vanPark();vanLights(1,0);GATEG.position.x=-(S.gateP||0)*5.8;const b=bossE();if(b){b.m.visible=true;bossIntro(b)}if(NET.role!='client'){S.bph=2;if(b){b.x=13.3;b.z=28.8;b.awake=1}}}
function cutSkip(){if(CUT.t<12.9)CUT.t=12.9}
const ease=x=>1-Math.pow(1-Math.max(0,Math.min(1,x)),3),ease2=x=>{x=Math.max(0,Math.min(1,x));return x*x*(3-2*x)};
function cutGate(t){return t<.3?0:t<1.7?ease2((t-.3)/1.4):t<8.4?1:t<9.6?1-Math.pow((t-8.4)/1.2,1.7):0}
function pathAt(P,k){let L=0;const D=[];for(let i=1;i<P.length;i++){const d=Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]);D.push(d);L+=d}let r=Math.max(0,Math.min(1,k))*L;
 for(let i=0;i<D.length;i++){if(r<=D[i]||i==D.length-1){const u=D[i]?Math.min(1,r/D[i]):0,a=P[i],b=P[i+1];return[a[0]+(b[0]-a[0])*u,a[1]+(b[1]-a[1])*u,Math.atan2(b[0]-a[0],b[1]-a[1])]}r-=D[i]}return[P[0][0],P[0][1],0]}
const CUTP1=[[13.25,30.75],[13.2,33.6],[12.6,35.35]],CUTP2=[[15.1,35.35],[13.3,34.55],[13.1,31.2],[13.3,28.8]];
/* pose del capataz en cada instante (igual en todos los equipos) */
function cutBoss(t){if(t<4.9)return null;
 if(t<5.7){const k=ease((t-4.9)/.8);return{x:14.15-.9*k,z:30.75,ry:-Math.PI/2+.4*k,walk:1}}
 if(t<8.2){const p=pathAt(CUTP1,(t-5.7)/2.5);return{x:p[0],z:p[1],ry:p[2],walk:1}}
 if(t<9.6){const edge=18-5.8*cutGate(t),x=Math.max(12.6,Math.min(15.1,edge-.42));return{x,z:35.35,ry:0,walk:t>8.4&&x<15.1?1:0,push:1}}
 if(t<10.2){const k=ease((t-9.6)/.6);return{x:15.1,z:35.35,ry:Math.PI*k,walk:0}}
 if(t<13.0){const p=pathAt(CUTP2,(t-10.2)/2.8);return{x:p[0],z:p[1],ry:p[2],walk:1}}
 return{x:13.3,z:28.8,ry:Math.atan2(S.x-13.3,S.z-28.8),walk:0,raise:Math.min(1,(t-13.0)/.6)}}
function cutOnce(k,f){if(!CUT.fx[k]){CUT.fx[k]=1;f()}}
function cutFrame(dt){CUT.t+=dt;const t=CUT.t,b=bossE(),F=CUT.fx||(CUT.fx={});
 const vz=t<1.2?44:t<4.2?44+(31.5-44)*ease((t-1.2)/3.0):31.5;vanAt(vz);
 /* sonidos y efectos */
 if(t>.2)cutOnce('beep',()=>{snd(1800,.07,.04);setTimeout(()=>snd(1800,.07,.04),120)});
 if(t>.3&&t<1.7&&(CUT.eng-=dt)<=0){CUT.eng=.18;snd(130+Math.random()*40,.12,.03)}
 if(t>1.0&&t<4.2&&(F.en=(F.en||0)-dt)<=0){F.en=.15;snd(46+(t<3.4?30:10),.22,.05);try{FX15.puff(15.62,vz+2.7,2)}catch(e){}}
 if(t>=4.2)cutOnce('brk',()=>{snd(1700,.35,.02);try{FX15.puff(15,29.1,10)}catch(e){}});
 if(t>=4.6)cutOnce('dop',()=>snd(300,.12,.05));if(t>=6.05)cutOnce('dcl',()=>{snd(120,.2,.09);S.shk=Math.max(S.shk||0,4)});
 if(t>=4.95)cutOnce('sting',()=>{snd(52,1.2,.14);setTimeout(()=>snd(39,1.0,.12),180)});
 if(t>8.4&&t<9.6&&(F.gr=(F.gr||0)-dt)<=0){F.gr=.13;snd(190+Math.random()*90,.1,.03)}
 if(t>=9.6)cutOnce('clang',()=>{snd(420,.5,.12);snd(95,.4,.1);S.shk=Math.max(S.shk||0,10);try{FX15.spark(18,1.5,35.9,PERF?6:14,.8)}catch(e){}});
 if(t>=9.8)cutOnce('lock',()=>{snd(1400,.15,.05);say(castTxt('{C?El|La} capataz {C}: "Nadie sale de aquí sin mi permiso."'),200)});
 if(t>=11.0)cutOnce('line',()=>{if(b)bossIntro(b)});if(t>=13.05)cutOnce('shing',()=>snd(2400,.25,.04));
 /* camioneta: puerta, barra de luces (parpadea mientras llega) */
 VAN16.door.rotation.y=t<4.6?0:t<5.0?-(t-4.6)/.4*1.15:t<5.7?-1.15:t<6.05?-1.15+(t-5.7)/.35*1.15:0;
 if(t>6.3&&VAN16.bar)vanLights(1,0);
 GATEG.position.x=-Math.max(S.gateP||0,cutGate(t))*5.8;
 /* capataz */
 const P=cutBoss(t);if(b){b.m.visible=!!P;if(P){if(NET.role!='client'){b.x=P.x;b.z=P.z}b.m.position.set(P.x,0,P.z);const cr=b.cry==null?P.ry:b.cry,dd=Math.atan2(Math.sin(P.ry-cr),Math.cos(P.ry-cr));b.cry=cr+dd*Math.min(1,dt*9);b.m.rotation.y=b.cry;
   walkAnim(b.m,!!P.walk,false,false);if(P.walk&&(F.st=(F.st||0)-dt)<=0){F.st=.42;snd(58,.09,.06)}
   if(P.push){b.m.aR.rotation.x=b.m.aL.rotation.x=-1.35;b.m.aRf.rotation.x=b.m.aLf.rotation.x=-.25}
   if(P.raise!=null){b.m.aR.rotation.x=-2.5*P.raise;b.m.aL.rotation.x=-.4*P.raise}}}
 /* cámara */
 const bx=P?P.x:15,bz=P?P.z:31;let p,l;
 if(t<4.4){const q=ease2(t/4.4);p=[12.45+.45*q,1.45+.1*q,26.2+.3*q];l=[15,1.3,Math.max(30.8,Math.min(37.5,vz-.8))]}
 else if(t<6.2){p=[12.3,1.55,28.35];l=[13.7,1.5,30.8]}
 else if(t<8.3){p=[16.35,3.9,32.7];l=[bx,1.2,bz]}
 else if(t<10.2){const q=ease2((t-8.3)/1.9);p=[15.6-.3*q,1.7,39.8-.4*q];l=[(bx+14.6)/2,1.55,35.4]}
 else{const q=ease2((t-10.2)/4.2);p=[12.35+.35*q,1.55+.25*q,25.3+1.75*q];l=[bx,1.85+.35*q,bz]}
 const hs=.012;cam.position.set(p[0]+Math.sin(t*1.3)*hs,p[1]+Math.sin(t*1.9+1)*hs,p[2]);cam.lookAt(l[0],l[1],l[2]);cleaver.visible=false;$('cbb16').textContent=S.mt>0?S.msg:'';
 if(t>=CUTL&&NET.role!='client')cutEnd();if(t>=CUTL+1.2)cutEnd()}
/* golpe al suelo */
const SLAMR=(()=>{const m=new THREE.Mesh(new THREE.RingGeometry(.86,1,48),new THREE.MeshBasicMaterial({color:0xff9050,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide,fog:false}));m.rotation.x=-Math.PI/2;m.visible=false;m.userData.dyn=1;scene.add(m);return m})();
let _slamT=0;
function slamFx(x,z){SLAMR.position.set(x,.05,z);SLAMR.visible=true;_slamT=0;try{FX15.puff(x,z,PERF?10:22);FX15.spark(x,.2,z,PERF?6:14,.9)}catch(e){}snd(55,.6,.16);setTimeout(()=>snd(38,.5,.12),60);const d=Math.hypot(S.x-x,S.z-z);if(d<8)S.shk=Math.max(S.shk||0,d<4?22:12);decal(x,z,1.4)}
function bossSlam(e){slamFx(e.x,e.z);if(NET.role=='host')netSend({t:'e',k:'slam',x:nr2(e.x),z:nr2(e.z)});const R=5.2,hit1=(T)=>{const d=Math.hypot(T.x-e.x,T.z-e.z);if(d<R)hurtP(T,Math.round(24*(1-d/(R+1.5))),e);return d};
 if(!S.down&&S.st=='play'){const d=hit1(S);if(d<R&&d>.01)mv(S,(S.x-e.x)/d*.6,(S.z-e.z)/d*.6,.3)}if(NET.role=='host')for(const p of NET.P.values())if(!p.down)hit1(p)}
/* cerdos de traje */
NET.nidN=1000;
function spawnSuit(x,z,t,nid){const e=mkEn(x,z,t);e.nid=nid!=null?nid:NET.nidN++;e.al=9999;e.m.position.set(x,0,z);S.en.push(e);NET.enMap.set(e.nid,e);objs.push(e.m);try{FX15.puff(x,z,8)}catch(er){}return e}
function bossSummon(e){const n=S.en.filter(q=>q.t=='traje'||q.t=='trajep').length;if(n>=4)return;say(castTxt('{C?El|La} capataz {C}: "¡Muchachos! Encárguense del cuarenta y siete."'),300);H('shout',e);
 [[13.1,34.7,'trajep'],[16.6,34.7,'traje']].forEach(([x,z,t])=>{const s=spawnSuit(x,z,t);if(NET.role=='host')netSend({t:'e',k:'sp',ni:s.nid,ty:t,x,z})})}
/* IA del jefe: espera fuera hasta la cinemática; luego carga, golpe al suelo, garrotazo e invocaciones */
function bossUpd(e,T,d,W,dx,dz){if((S.bph||0)<2){if(!CUT.on){e.x=15;e.z=44}e.m.position.set(e.x,0,e.z);return}
 e.awake=1;e.al=150;if(e.sl>0){e.sl--;if(e.sl==14)bossSlam(e);return}if(e.slcd>0)e.slcd--;
 if(d<5.2&&d>1.6&&(e.slcd||0)<=0&&!(e.chg>0)&&!e.hitAt){e.sl=54;e.slcd=400;H('shout',e);if(NET.role=='host')netSend({t:'e',k:'slw',i:e.nid});return}
 const f=e.hp/W.hp;if(!e.sum1&&f<.7){e.sum1=1;bossSummon(e)}else if(!e.sum2&&f<.35){e.sum2=1;bossSummon(e)}else if((e.sumT=(e.sumT||0)+1)>1500){e.sumT=0;if(S.en.filter(q=>q.t=='traje'||q.t=='trajep').length<2)bossSummon(e)}
 if(e.chg>0){e.chg--;mv(e,e.cvx,e.cvz,.45);if(d<1.5&&!e.hitAt&&e.cd<=0){e.cd=W.cd;e.atk=20;e.hitAt=6;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:1})}return}
 if(e.ccd>0)e.ccd--;if(d>3&&d<9&&e.ccd<=0&&!e.hitAt&&los(e.x,e.z,T.x,T.z)){e.chg=38;e.ccd=330;e.cvx=dx/d*.11;e.cvz=dz/d*.11;H('shout',e);return}
 if(d>W.rng*.8)mv(e,dx/d*W.spd,dz/d*W.spd,.45);if(d<W.rng&&e.cd<=0&&!e.hitAt){e.cd=W.cd;e.atk=20;e.pp=!e.pp;e.hitAt=14;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:e.pp?1:0})}}
function bossIntro(e){if(e.intro)return;e.intro=1;say(castTxt('{C?El|La} capataz {C}: "¿Creíste que te ibas a ir, cuarenta y siete? Esta fábrica es mía."'),420);H('shout',e)}
/* entradas bloqueadas durante la cinemática (sirven para saltarla) */
const _atk16=atk;atk=function(){if(CUT.on){cutSkip();return}_atk16()};
const _int16=inter;inter=function(){if(CUT.on){cutSkip();return}_int16()};
/* por paso: inicio de la cinemática, congelar todo durante ella, contadores del golpe en clientes */
const _upd16b=upd;upd=function(){let sv=null;if(CUT.on&&S.st=='play'){sv=[keys.w,keys.a,keys.s,keys.d,keys.arrowup,keys.arrowdown,keys.arrowleft,keys.arrowright,TA];keys.w=keys.a=keys.s=keys.d=keys.arrowup=keys.arrowdown=keys.arrowleft=keys.arrowright=false;TA=0;S.inv=Math.max(S.inv||0,2);for(const e of S.en)if(e.t!='jefe')e.stun=Math.max(e.stun||0,2)}
 try{_upd16b()}finally{if(sv){[keys.w,keys.a,keys.s,keys.d,keys.arrowup,keys.arrowdown,keys.arrowleft,keys.arrowright,TA]=sv}}
 if(S.st!='play')return;if(NET.role!='client'&&S.yard&&!(S.bph>0)&&bossE())cutStart();
 if(NET.role=='client')for(const e of S.en)if(e.sl>0){e.sl--;if(e.sl==14&&!e.slFx){}}};
/* pose del golpe (en todos) y anillo expansivo */
const _v15f16b=v15frame;v15frame=function(){_v15f16b();const now=performance.now(),dt=Math.min(.25,(now-(CUT.lt||now))/1000);CUT.lt=now;try{iconsTick()}catch(e){}
 if(CUT.on&&!paused)cutFrame(dt);if(VAN16.bar){const on=((now/240)|0)%2;VAN16.bl.color.setHex(on?0xffa020:0x2a1a08);VAN16.br.color.setHex(on?0x2a1a08:0xffa020)}
 const b=bossE();if(b&&!CUT.on){if(!(S.bph>=1))b.m.visible=false;if(b.sl>0){const k=b.sl;const up=k>14?Math.min(1,(54-k)/14):Math.max(0,k/14)*.3;b.m.aR.rotation.x=b.m.aL.rotation.x=-2.9*up;b.m.body.rotation.x=k>14?-.15*up:.25}}
 if(SLAMR.visible){_slamT+=dt;const q=_slamT/.55;SLAMR.scale.setScalar(.3+q*5.6);SLAMR.material.opacity=Math.max(0,.85*(1-q));if(q>=1)SLAMR.visible=false}};
/* red: fase del jefe, invocados y golpes */
const _snx16b=netSnapX;netSnapX=function(W){_snx16b(W);W.bph=S.bph||0;if(NET.kf===12){const dy=[];for(const e of S.en)if(e.t=='traje'||e.t=='trajep')dy.push(e.nid,e.t=='trajep'?1:0,Math.round(e.x*100),Math.round(e.z*100));W.dy=dy}};
const _naw16b=netApplyW;netApplyW=function(m){if(m.dy)for(let i=0;i<m.dy.length;i+=4)if(!NET.enMap.get(m.dy[i]))spawnSuit(m.dy[i+2]/100,m.dy[i+3]/100,m.dy[i+1]?'trajep':'traje',m.dy[i]);
 _naw16b(m);if(m.bph!=null){if(m.bph>=1&&!(S.bph>=1)&&m.bph<2)cutStart();if(m.bph>=2){if(CUT.on)cutEnd();else if(!(S.bph>=2)){vanPark();vanLights(1,0)}}S.bph=m.bph}};
const _nev16=netEvent;netEvent=function(m){if(NET.role=='client'&&NET.started){if(m.k=='sp'){if(!NET.enMap.get(m.ni))spawnSuit(+m.x,+m.z,m.ty=='trajep'?'trajep':'traje',m.ni);const nw=performance.now();if(!(nw-(NET._ss||0)<2500)){NET._ss=nw;say(castTxt('{C?El|La} capataz {C}: "¡Muchachos! Encárguense del cuarenta y siete."'),300)}return}if(m.k=='slam'){slamFx(+m.x,+m.z);return}if(m.k=='slw'){const e=NET.enMap.get(m.i);if(e){e.sl=54;H('shout',e)}return}}_nev16(m)};
/* los cerdos de traje no cuentan como rebeldes vencidos */
const _die16b=die;die=function(e){_die16b(e);if((e.t=='traje'||e.t=='trajep')&&NET.role!='client')S.kills=Math.max(0,S.kills-1)};
/* reinicio */
const _init16b=init;init=function(){_init16b();S.bph=0;CUT.on=0;CUT.fx={};document.body.classList.remove('cut16');vanHide();vanLights(0,0);const b=bossE();if(b){b.x=15;b.z=44;b.m.position.set(15,0,44);b.m.visible=false;b.intro=0}};
