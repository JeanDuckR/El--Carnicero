/* ===================== v22: paredes de verdad, ataques con línea de visión, cinemáticas y espejo =====================
   - Línea de visión exacta (los): antes se muestreaba cada 0,3 m y las paredes finas (0,2 m: rejas, portón, vallas) se
     colaban. Ahora es una intersección segmento-rectángulo contra todas las paredes (y la puerta principal cerrada).
   - Golpes y disparos del jugador y de los compañeros solo alcanzan lo que se ve (meleeFrom/gunFrom). Los golpes de los
     enemigos (y el golpe al suelo del jefe) solo hieren si hay línea de visión (hurtP); proyectiles y fuego de los jefes
     no, porque ya viajaron hasta ahí y chocan con las paredes.
   - Balas de enemigos: se revisa todo el tramo de cada paso (iban a 0,3 por paso y atravesaban muros de 0,2).
   - mv(): los empujones largos (retroceso de golpes, ondas) se parten en pasos de 0,15: ya no saltan por encima de un muro.
   - Enemigos atrapados dentro de una pared se sacan al punto libre más cercano.
   - El capataz espera fuera del mapa hasta su cinemática: nada lo alcanza (tampoco las armas de largo alcance) hasta que
     termina; su tarjeta siempre cae dentro del patio; y no puede salir del patio.
   - Durante cinemáticas nadie puede herir enemigos (tampoco el compañero en co-op: el anfitrión ignora sus ataques) y los
     avatares de los compañeros no se ven en la escena.
   - Espejo: se ocultan los objetos de primera persona (brazo, arma, estela) mientras se dibuja el reflejo; si no, se veía
     una segunda mano flotando junto al reflejo.
   - Interacciones: hay que mirar el objeto (lk22) para tomarlo, leerlo o comerlo; los parches están en v12_final.html,
     v13.js, v16/main.js e items18.js, y el envoltorio de abajo es el último. */
const FX22={nolos:0,nolook:0};   /* nolook=1 en las pruebas automáticas: no exigen mirar el objeto */
/* segmento contra un rectángulo (pared): true si lo cruza. pad lo encoge (los muros finos solo hasta el 30 % de su grosor);
   sx,sz: punto a ignorar (si cae dentro del rectángulo ± 0,12, el rectángulo no cuenta) */
function rect22(rx,rz,rw,rd,pad,x1,z1,dx,dz,minx,maxx,minz,maxz,sk){if(rx>maxx||rx+rw<minx||rz>maxz||rz+rd<minz)return false;if(sk&&sk[0]>=rx-.12&&sk[0]<=rx+rw+.12&&sk[1]>=rz-.12&&sk[1]<=rz+rd+.12)return false;
 const px=pad<rw*.3?pad:rw*.3,pz=pad<rd*.3?pad:rd*.3,ax=rx+px,bx=rx+rw-px,az=rz+pz,bz=rz+rd-pz;let t0=0,t1=1;
 if(dx<1e-9&&dx>-1e-9){if(x1<ax||x1>bx)return false}else{let a=(ax-x1)/dx,b=(bx-x1)/dx;if(a>b){const t=a;a=b;b=t}if(a>t0)t0=a;if(b<t1)t1=b;if(t0>t1)return false}
 if(dz<1e-9&&dz>-1e-9){if(z1<az||z1>bz)return false}else{let a=(az-z1)/dz,b=(bz-z1)/dz;if(a>b){const t=a;a=b;b=t}if(a>t0)t0=a;if(b<t1)t1=b;if(t0>t1)return false}
 return true}
/* segmento contra paredes: true si choca. Solo mira las paredes de las casillas de la grilla (HG18, la misma de hit()) que toca la caja del segmento */
function segHit22(x1,z1,x2,z2,pad,sk){pad=pad||0;if(HG18.v!==WV18)hgBuild18();const minx=x1<x2?x1:x2,maxx=x1<x2?x2:x1,minz=z1<z2?z1:z2,maxz=z1<z2?z2:z1,dx=x2-x1,dz=z2-z1,
  i0=Math.floor(minx/2),i1=Math.floor(maxx/2),j0=Math.floor(minz/2),j1=Math.floor(maxz/2);
 for(let i=i0;i<=i1;i++)for(let j=j0;j<=j1;j++){const a=HG18.m.get(i*4096+j);if(!a)continue;for(let q=0;q<a.length;q++){const w=a[q];if(rect22(w[0],w[1],w[2],w[3],pad,x1,z1,dx,dz,minx,maxx,minz,maxz,sk))return true}}
 if(!S.open&&rect22(door[0],door[1],door[2],door[3],pad,x1,z1,dx,dz,minx,maxx,minz,maxz,sk))return true;return false}
los=function(x1,z1,x2,z2){return!segHit22(x1,z1,x2,z2,.04)};
/* 0 si estás mirando el punto (o lo tienes encima); 1000 si no: se suma a la distancia de las interacciones.
   Las paredes que contienen al objeto (mesa, generador, repisa, pared con una nota) no cuentan como obstáculo. */
const LK22={y:NaN,fx:0,fz:0,sk:[0,0]};
function lk22(x,z){if(FX22.nolook)return 0;const dx=x-S.x,dz=z-S.z,d2=dx*dx+dz*dz;if(d2<.3025||d2>20.25)return 0;   /* encima de ti: siempre; a más de 4,5 m ninguna interacción llega (la mayor es de 3) */
 if(yaw!==LK22.y){LK22.y=yaw;LK22.fx=-Math.sin(yaw);LK22.fz=-Math.cos(yaw)}const d=Math.sqrt(d2);if((dx*LK22.fx+dz*LK22.fz)/d<.76)return 1000;
 if(d>.9){LK22.sk[0]=x;LK22.sk[1]=z;if(segHit22(S.x,S.z,x,z,.04,LK22.sk))return 1000}return 0}
const _fx_ni22f=nearInter;nearInter=function(){const b=_fx_ni22f();if(b&&b.x!=null&&b.l!='Observar el cuadro de cerca'&&lk22(b.x,b.z)>0)return null;return b};
/* ---- quién puede ser herido ahora ---- */
function prot22(e){if(!e)return false;if(CUT.on||CN21.on||e.hid21)return true;if(e.t=='jefe'&&(S.bph||0)<2)return true;return false}
/* corre f con S.en reducido a los enemigos que cumplen ok; al volver, los demás se conservan */
function sub22(ok,f){const full=S.en,sub=full.filter(ok);if(sub.length==full.length)return f();S.en=sub;let r;try{r=f()}finally{const after=new Set(S.en),was=new Set(sub);S.en=full.filter(e=>!was.has(e)||after.has(e))}return r}
const _fx_mf22=meleeFrom;meleeFrom=function(px,pz,fx,fz,W,mul,by){return sub22(e=>!prot22(e)&&los(px,pz,e.x,e.z),()=>_fx_mf22(px,pz,fx,fz,W,mul,by))};
const _fx_gf22=gunFrom;gunFrom=function(px,pz,ang,W,mul,by){for(const e of S.en)if(!prot22(e)&&Math.hypot(e.x-px,e.z-pz)<11)e.al=150;
 return sub22(e=>!prot22(e),()=>_fx_gf22(px,pz,ang,W,mul,by))};
/* golpes de enemigos: tiene que haber línea de visión (los proyectiles y el fuego no pasan por aquí) */
const _fx_hp22=hurtP;hurtP=function(T,d,e){if(e&&T&&!FX22.nolos&&e.x!=null&&T.x!=null&&!los(e.x,e.z,T.x,T.z))return;return _fx_hp22(T,d,e)};
if(typeof jfProj22=='function'){const _fx_jp=jfProj22;jfProj22=function(){FX22.nolos=1;try{_fx_jp()}finally{FX22.nolos=0}}}
if(typeof jfFireTick22=='function'){const _fx_jf=jfFireTick22;jfFireTick22=function(){FX22.nolos=1;try{_fx_jf()}finally{FX22.nolos=0}}}
/* empujones: en pasos cortos para no saltar muros finos */
const _fx_mv22=mv;mv=function(o,dx,dz,r){const m=Math.max(Math.abs(dx),Math.abs(dz));if(m<=.18)return _fx_mv22(o,dx,dz,r);const n=Math.ceil(m/.15);for(let i=0;i<n;i++)_fx_mv22(o,dx/n,dz/n,r)};
/* ---- por paso: balas, enemigos atrapados ---- */
function free22(x,z,r){for(const q of[.3,.6,.9,1.3,1.8,2.4]){let best=null,bd=1e9;for(let i=0;i<12;i++){const a=i/12*6.2832,px=x+Math.cos(a)*q,pz=z+Math.sin(a)*q;if(hit(px,pz,r))continue;const d=Math.hypot(px-S.x,pz-S.z);if(d<bd){bd=d;best=[px,pz]}}if(best)return best}return null}
const _fx_upd22f=upd;upd=function(){
 try{if(S.st=='play'&&!paused){for(const b of S.bul){if(b.dead||b.life<=0)continue;if(segHit22(b.x,b.z,b.x+b.vx,b.z+b.vz,0)){b.life=0;try{fxImpact(b.x,1.25,b.z)}catch(e){}}}
   if(S.t%20==0&&NET.role!='client'&&!CUT.on&&!CN21.on)for(const e of S.en){if(e.hp<=0||e.hid21||e.x>150||prot22(e))continue;if(hit(e.x,e.z,.12)){const p=free22(e.x,e.z,.28);if(p){e.x=p[0];e.z=p[1];if(e.m)e.m.position.set(e.x,0,e.z)}}}}}catch(er){console.warn(er)}
 _fx_upd22f()};
/* ---- capataz: no sale del patio y su tarjeta nunca queda fuera ---- */
const _fx_bu22=bossUpd;bossUpd=function(e,T,d,W,dx,dz){_fx_bu22(e,T,d,W,dx,dz);if((S.bph||0)>=2&&!CUT.on){e.x=Math.max(.9,Math.min(29.1,e.x));e.z=Math.max(20.9,Math.min(35.3,e.z));e.m.position.set(e.x,0,e.z)}};
const _fx_dc22=dropCard;dropCard=function(x,z){if(!(x>.8&&x<29.2&&z>20.8&&z<35.4)||hit(x,z,.25)){const p=free22(Math.max(1,Math.min(29,x)),Math.max(21,Math.min(35,z)),.3)||[13.3,31.5];x=p[0];z=p[1]}_fx_dc22(x,z)};
/* ---- cinemáticas: el compañero no puede golpear ni se ve en la escena ---- */
if(typeof netAction=='function'){const _fx_na22=netAction;netAction=function(m){if((CUT.on||CN21.on)&&m&&m.t=='a'&&(m.k=='m'||m.k=='g'))return;return _fx_na22(m)}}
const _fx_nau22f=netAvUpd;netAvUpd=function(){_fx_nau22f();if(CUT.on||CN21.on)for(const p of NET.P.values())if(p.av)p.av.visible=false};
/* ---- espejo sin la mano de primera persona ---- */
const _fx_mp22=mirrorPass;mirrorPass=function(){const hid=[];for(const c of cam.children)if(!c.isLight&&c.visible){c.visible=false;hid.push(c)}try{_fx_mp22()}finally{for(const c of hid)c.visible=true}};
