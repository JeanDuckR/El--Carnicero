/* ===================== v16: percepción de los enemigos (vista 120° + oído) ===================== */
/* ruido del jugador local: correr se oye lejos, caminar cerca, agachado casi nada; golpes, comer y disparos también */
let _nx16=null,_nz16=null,_sn16=0;
function noiseTick(){const mvd=_nx16==null?0:Math.hypot(S.x-_nx16,S.z-_nz16);_nx16=S.x;_nz16=S.z;let n=0;if(mvd>.002&&mvd<1)n=S.crouch?.8:(mvd>.075?7.5:3.2);
 if(S.atk>12)n=Math.max(n,4.5);if(S.eat>0)n=Math.max(n,2.2);if((NET.sN||0)!==_sn16){_sn16=NET.sN||0;S.shotT=60}if(S.shotT>0){S.shotT--;n=Math.max(n,16)}S.noise=n}
function noiseOf(T){if(T===S)return S.noise||0;const now=performance.now();let n=T.noise||0;if(T.shotT&&now-T.shotT<1000)n=Math.max(n,16);if(T.atkT&&now-T.atkT<400)n=Math.max(n,4.5);return n}
/* jugadores remotos (el anfitrión calcula su ruido con la velocidad que traen) */
const _nps16=netPeerState;netPeerState=function(m){const p=NET.P.get(m.i),now=performance.now();if(p){const ox=p.tx,oz=p.tz,ot=p.lnt||now,a0=p.a,s0=p.s;_nps16(m);const dt=Math.max(.05,(now-ot)/1000),sp=ox==null?0:Math.hypot(p.tx-ox,p.tz-oz)/dt;p.lnt=now;
  p.noise=sp<.4?0:p.c?.8:sp>4.8?7.5:3.2;if(a0!=null&&m.a>a0)p.atkT=now;if(s0!=null&&m.s>s0)p.shotT=now}else _nps16(m)};
/* ¿me ve o me oye? */
function perceive(e,T,d,W){if(e.t=='traje'||e.t=='trajep')return d<18&&los(e.x,e.z,T.x,T.z);
 const vr=W.ranged?13:9,crouch=T===S?S.crouch:!!T.c;
 if(e.al>0&&d<vr*1.5){if(los(e.x,e.z,T.x,T.z)){e.lk={x:T.x,z:T.z};return true}return false}
 if(d<1.1)return true;
 const fy=e.m.rotation.y,dot=((T.x-e.x)*Math.sin(fy)+(T.z-e.z)*Math.cos(fy))/(d||1);
 if(d<vr*(crouch?.75:1)&&dot>.5&&los(e.x,e.z,T.x,T.z)){e.lk={x:T.x,z:T.z};return true}
 const nr=noiseOf(T);if(nr>0&&d<nr){const l=los(e.x,e.z,T.x,T.z);if(l&&d<nr*.6){e.lk={x:T.x,z:T.z};return true}if(l||d<nr*.5){e.lure={x:T.x,z:T.z,t:200};e.heard=1}}
 return false}
/* hacia dónde mira: al objetivo si está alerta, al ruido si investiga, si no hacia donde camina o mira alrededor */
function faceUpd(e,dx,dz){let ta;if(e.al>0||e.atk>0||e.t=='traje'||e.t=='trajep')ta=Math.atan2(dx,dz);else if(e.lure&&e.lure.t>0)ta=Math.atan2(e.lure.x-e.x,e.lure.z-e.z);else if(e.wm===false&&e.look!=null)ta=e.look;else ta=Math.atan2(Math.cos(e.w),Math.sin(e.w));
 const r=e.m.rotation.y,df=Math.atan2(Math.sin(ta-r),Math.cos(ta-r));e.m.rotation.y=r+Math.max(-.16,Math.min(.16,df))}
/* deambular: camina un rato, se detiene y mira a los lados */
function wanderUpd(e){if(e.wt==null){e.wt=Math.random()*200|0;e.wm=Math.random()<.5}if(--e.wt<0){e.wm=!e.wm;e.wt=e.wm?(110+Math.random()*170|0):(90+Math.random()*170|0);e.look=e.m.rotation.y+(Math.random()-.5)*2.6}
 if(!e.wm&&Math.random()<.008)e.look=e.m.rotation.y+(Math.random()-.5)*2.2;if(e.wm){e.w+=(Math.random()-.5)*.25;mv(e,Math.cos(e.w)*.012,Math.sin(e.w)*.012,.3)}}
/* al perderte de vista va al último lugar donde te vio */
const _upd16ai=upd;upd=function(){if(S.st=='play'&&!paused)noiseTick();_upd16ai();if(NET.role!='client'&&S.st=='play')for(const e of S.en){if(e.al===1&&e.lk&&!e.vis){e.lure={x:e.lk.x,z:e.lk.z,t:240};e.lk=null}if(e.lure&&e.lure.t<=0){e.lure=null;e.heard=0}}};
/* iconos ? y ! sobre la cabeza */
const ICO16=(()=>{const mk=(t,c)=>{const[cv2,k]=cv(64);k.font='bold 54px Arial';k.textAlign='center';k.textBaseline='middle';k.lineWidth=7;k.strokeStyle='rgba(0,0,0,.85)';k.strokeText(t,32,34);k.fillStyle=c;k.fillText(t,32,34);return new THREE.CanvasTexture(cv2)};return{q:mk('?','#ffd040'),x:mk('!','#ff3a2a')}})();
function aState(e){if(NET.role=='client')return e.ast||0;if(e.t=='jefe'||e.t=='traje'||e.t=='trajep')return 0;return e.al>0?2:(e.lure&&e.lure.t>0&&e.heard)?1:0}
function iconsTick(){for(const e of S.en){const st=e.hp>0?aState(e):0;if(!st&&!e.ico)continue;if(!e.ico){e.ico=new THREE.Sprite(new THREE.SpriteMaterial({map:ICO16.q,transparent:true,depthWrite:false,fog:false}));e.ico.scale.set(.34,.34,1);e.ico.position.y=2.2;e.m.add(e.ico)}
 const show=st>0&&e.m.visible&&Math.abs(e.x-S.x)+Math.abs(e.z-S.z)<16;e.ico.visible=show;if(show){const tx=st==2?ICO16.x:ICO16.q;if(e.ico.material.map!==tx){e.ico.material.map=tx;e.ico.material.needsUpdate=true}e.ico.position.y=2.2+Math.sin(performance.now()/180)*.03}}}
const _die16=die;die=function(e){_die16(e);if(e.ico)e.ico.visible=false;e.ast=0};
const _snx16ai=netSnapX;netSnapX=function(W){_snx16ai(W);const a=[];for(const e of S.en){const st=aState(e);if(st)a.push(e.nid,st)}if(a.length)W.as=a};
const _naw16ai=netApplyW;netApplyW=function(m){_naw16ai(m);if(m.e||m.as){const st=new Map();if(m.as)for(let i=0;i<m.as.length;i+=2)st.set(m.as[i],m.as[i+1]);for(const e of S.en)e.ast=st.get(e.nid)||0}};
