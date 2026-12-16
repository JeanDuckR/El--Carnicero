/* ===================== v25: salto, muebles bajos y muertos que no atraviesan paredes =====================
   Salto (historia y Endless): Espacio (antes atacaba; atacar queda en el clic) o el botón SALTAR del celular.
   S.jy = altura de los pies, S.jv = velocidad vertical: sube unos 0,55 m y dura ~0,5 s. En el aire se pasa por
   encima de los muebles más bajos que los pies (V18.surf) y se puede caer parado sobre ellos (sofá, banca, cama,
   colchón). La cámara sube con jpCam24() (reemplazo en build.py) y al caer se hunde un poco (S.jl).
   En co-op la altura viaja en el campo opcional `j` de los mensajes 'p' (centímetros) y los compañeros la animan
   (piernas recogidas, brazos abiertos); el reflejo del espejo también.
   Muebles bajos (alto ≤ 1,15 m: sillas, mesas, camas, cajas sueltas, barriles): siguen sin dejar pasar caminando,
   pero ya no tapan la vista ni frenan golpes y balas (segHit22 los salta; las balas de los enemigos usan hitB24).
   Muertos: al caer eligen hacia dónde (giro y adelante/atrás) para que el cuerpo tendido no quede metido en una
   pared; si no hay lugar, el cuerpo se corre hacia el espacio libre. La caída ahora sigue al cuerpo (orden de giro
   'YXZ'): antes siempre caían hacia el norte o el sur del mapa, sin importar hacia dónde miraban. */
const JP24={v0:.075,g:.0049,h:0,lo:1.15,step:.03};
/* muebles bajos: marca lo24 en cada rectángulo (se recalcula cuando cambian las paredes: WV18) */
/* decoraciones bajas que no tenían altura: cercas de los corrales del patio (1 m) y la mesa y la silla gamer del rincón */
try{if(typeof PPENS!='undefined')for(const r of PPENS)if(!V18.surf.has(r))V18.surf.set(r,1.0)}catch(e){}
const DEC24=[[104.7,6.55,.6],[108.15,5.05,.55]];
function lo24(){if(JP24.wv===WV18&&JP24.wn===walls.length)return;JP24.wv=WV18;JP24.wn=walls.length;
 for(const w of walls)if(!V18.surf.has(w))for(const d of DEC24)if(Math.abs(w[0]-d[0])<.01&&Math.abs(w[1]-d[1])<.01)V18.surf.set(w,d[2]);
 for(const w of walls){const h=V18.surf.get(w);w.lo24=h!=null&&h<=JP24.lo&&w[4]!='L'?1:0}}
/* segmento contra paredes (misma lógica que fisica22.js) sin contar los muebles bajos */
segHit22=function(x1,z1,x2,z2,pad,sk){pad=pad||0;if(HG18.v!==WV18)hgBuild18();lo24();
 const minx=x1<x2?x1:x2,maxx=x1<x2?x2:x1,minz=z1<z2?z1:z2,maxz=z1<z2?z2:z1,dx=x2-x1,dz=z2-z1,i0=Math.floor(minx/2),i1=Math.floor(maxx/2),j0=Math.floor(minz/2),j1=Math.floor(maxz/2);
 for(let i=i0;i<=i1;i++)for(let j=j0;j<=j1;j++){const a=HG18.m.get(i*4096+j);if(!a)continue;for(let q=0;q<a.length;q++){const w=a[q];if(w.lo24)continue;if(rect22(w[0],w[1],w[2],w[3],pad,x1,z1,dx,dz,minx,maxx,minz,maxz,sk))return true}}
 if(!S.open&&rect22(door[0],door[1],door[2],door[3],pad,x1,z1,dx,dz,minx,maxx,minz,maxz,sk))return true;return false};
/* las balas vuelan a 1,25 m: pasan por encima de los muebles bajos */
function hitB24(px,pz){if(HG18.v!==WV18)hgBuild18();lo24();const r=.02;
 if(!S.open&&px+r>door[0]&&px-r<door[0]+door[2]&&pz+r>door[1]&&pz-r<door[1]+door[3])return true;
 const x0=Math.floor((px-r)/2),x1=Math.floor((px+r)/2),z0=Math.floor((pz-r)/2),z1=Math.floor((pz+r)/2);
 for(let i=x0;i<=x1;i++)for(let j=z0;j<=z1;j++){const a=HG18.m.get(i*4096+j);if(!a)continue;for(let q=0;q<a.length;q++){const w=a[q];if(w.lo24)continue;if(px+r>w[0]&&px-r<w[0]+w[2]&&pz+r>w[1]&&pz-r<w[1]+w[3])return true}}return false}
/* en el aire (o parado encima de un mueble) los muebles más bajos que los pies no frenan al jugador */
const _hit24=hit;hit=function(px,pz,r,cr){const H=JP24.h;if(!H)return _hit24(px,pz,r,cr);
 if(HG18.v!==WV18)hgBuild18();if(!S.open&&px+r>door[0]&&px-r<door[0]+door[2]&&pz+r>door[1]&&pz-r<door[1]+door[3])return true;
 const x0=Math.floor((px-r)/2),x1=Math.floor((px+r)/2),z0=Math.floor((pz-r)/2),z1=Math.floor((pz+r)/2);
 for(let i=x0;i<=x1;i++)for(let j=z0;j<=z1;j++){const a=HG18.m.get(i*4096+j);if(!a)continue;for(let q=0;q<a.length;q++){const w=a[q];if(cr&&w[4]=='L')continue;
  if(px+r>w[0]&&px-r<w[0]+w[2]&&pz+r>w[1]&&pz-r<w[1]+w[3]){const s=V18.surf.get(w);if(s!=null&&s<H)continue;return true}}}return false};
const _mv24=mv;mv=function(o,dx,dz,r){if(o!==S||!(S.jy>.02))return _mv24(o,dx,dz,r);JP24.h=S.jy+JP24.step;try{return _mv24(o,dx,dz,r)}finally{JP24.h=0}};
/* piso bajo el jugador: el mueble bajo más alto que tiene debajo y que no está por encima de sus pies */
function jpFloor24(top){if(HG18.v!==WV18)hgBuild18();let f=0;const r=.2,px=S.x,pz=S.z,x0=Math.floor((px-r)/2),x1=Math.floor((px+r)/2),z0=Math.floor((pz-r)/2),z1=Math.floor((pz+r)/2);
 for(let i=x0;i<=x1;i++)for(let j=z0;j<=z1;j++){const a=HG18.m.get(i*4096+j);if(!a)continue;for(const w of a){if(!(px+r>w[0]&&px-r<w[0]+w[2]&&pz+r>w[1]&&pz-r<w[1]+w[3]))continue;const s=V18.surf.get(w);if(s!=null&&s<=.8&&s<=top+JP24.step+.001&&s>f)f=s}}return f}
function jpCan24(){return S&&S.st=='play'&&!paused&&!S.down&&!(S.eat>0)&&!(S.hp<=0)&&!(typeof CN21!='undefined'&&CN21.on)&&!(typeof CUT!='undefined'&&CUT.on)}
function jump24(){if(!jpCan24())return false;const f=jpFloor24(S.jy||0);if(S.jv||Math.abs((S.jy||0)-f)>.01)return false;if(inLow(S.x,S.z))return false;
 if(keys.c){keys.c=0;try{$('bC').classList.remove('on')}catch(e){}}
 S.jv=JP24.v0;S.jy=(S.jy||0)+.001;S.jn24=(S.jn24||0)+1;try{snd(210,.07,.035);burst(500,.4,.06,.25,'sfx','lowpass')}catch(e){}return true}
function jpTick24(){if(!S)return;if(S.st!='play'||S.down||(typeof CN21!='undefined'&&CN21.on)){S.jy=0;S.jv=0;S.jl=0;return}
 if(S.jl>0)S.jl--;const y=S.jy||0;if(!S.jv&&!y)return;
 const f=jpFloor24(y);
 if(S.jv||y>f+.001){S.jv=(S.jv||0)-JP24.g;let ny=y+S.jv;if(ny<=f){const hard=S.jv<-.05;ny=f;S.jv=0;S.jl=hard?8:5;try{snd(70,.12,hard?.07:.045);if(hard)burst(160,.6,.12,.4,'sfx','lowpass')}catch(e){}}S.jy=ny}
 else S.jy=f}
/* cámara: altura del salto menos el golpe al caer */
function jpCam24(){if(!S)return 0;return(S.jy||0)-(S.jl>0?Math.sin(S.jl/8*Math.PI)*.07:0)}
const _upd24j=upd;upd=function(){_upd24j();try{if(!paused||NET.role!='off')jpTick24()}catch(e){console.warn(e)}};
const _init24j=init;init=function(){const r=_init24j.apply(this,arguments);S.jy=0;S.jv=0;S.jl=0;return r};
/* el arma en primera persona sube y baja un poco con el salto */
const _v15f24j=v15frame;v15frame=function(){_v15f24j.apply(this,arguments);try{if(S&&(S.jv||S.jl>0)&&cleaver){const k=(S.jv||0)*-1.6+(S.jl>0?Math.sin(S.jl/8*Math.PI)*.03:0);cleaver.position.y+=Math.max(-.08,Math.min(.08,k))}}catch(e){}};
/* pose de salto (avatares): piernas recogidas y brazos abiertos */
function jpPose24(o,h){const k=Math.min(1,h/.28);if(!o||!o.lL)return;
 o.lL.rotation.x=-.85*k;o.lR.rotation.x=-.45*k;if(o.lLs)o.lLs.rotation.x=1.25*k;if(o.lRs)o.lRs.rotation.x=.95*k;
 if(o.aL){o.aL.rotation.z=-.55*k;o.aL.rotation.x=-.35*k}if(o.aR&&!(o.aR.rotation.x<-.9))o.aR.rotation.z=.55*k;
 if(o.body)o.body.rotation.x=.12*k}
const _wa24=walkAnim;walkAnim=function(o,mvg,run,fwd){_wa24(o,mvg,run,fwd);if(o===av&&S&&S.jy>.02){o.position.y=S.jy;jpPose24(o,S.jy)}};
const _ns24j=netSend;netSend=function(o){if(o&&o.t=='p'&&S&&S.jy>.02)o.j=Math.round(S.jy*100);return _ns24j(o)};
const _nps24j=netPeerState;netPeerState=function(m){_nps24j(m);const p=NET.P.get(m.i);if(p)p.jt=m.j?Math.min(150,+m.j||0)/100:0};
const _nau24j=netAvUpd;netAvUpd=function(){_nau24j();for(const p of NET.P.values()){p.jy=(p.jy||0)+((p.jt||0)-(p.jy||0))*.45;if(p.jy<.005)p.jy=0;if(!p.av||!p.av.visible||!p.jy)continue;p.av.position.y+=p.jy;try{jpPose24(p.av,p.jy)}catch(e){}}};
/* teclado: Espacio salta (reemplazo en build.py); botón SALTAR en el celular */
{const st=document.createElement('style');st.textContent='#bJ{display:none}.touch #bJ{display:flex}#bJ{width:56px;height:56px;right:calc(118px + env(safe-area-inset-right,0px));bottom:calc(166px + env(safe-area-inset-bottom,0px))}'
 +'@media (max-width:700px){#bJ{width:50px;height:50px;right:calc(104px + env(safe-area-inset-right,0px));bottom:calc(152px + env(safe-area-inset-bottom,0px))}}';document.head.appendChild(st);
 const ref=$('bC');if(ref){const b=document.createElement('div');b.className='tb';b.id='bJ';
  b.innerHTML='<svg class="i20" viewBox="0 0 24 24"><path d="M12 4.5v11"/><path d="M7.5 9L12 4.5 16.5 9"/><path d="M5 19.5h14"/></svg><b>SALTAR</b>';
  ref.parentNode.appendChild(b);b.addEventListener('pointerdown',e=>{e.preventDefault();b.classList.add('on');jump24()});const off=()=>b.classList.remove('on');b.addEventListener('pointerup',off);b.addEventListener('pointercancel',off);b.addEventListener('pointerleave',off)}}
/* ---------- muertos que no atraviesan paredes ---------- */
function dpFree24(x,z,ux,uz,L){let free=0;for(let s=.3;s<=L+.001;s+=.3){if(hit(x+ux*s,z+uz*s,.2,true))break;free=s}if(free>=L-.3&&!hit(x+ux*L,z+uz*L,.2,true))free=L;return free}
const _dp24=deathPose21;deathPose21=function(d){const first=d&&d.fw==null;_dp24(d);if(!first||!d.m||d.fw==null)return;try{dpFix24(d)}catch(e){console.warn(e)}};
function dpFix24(d){const m=d.m;m.rotation.order='YXZ';const L=1.55*(d.sz||1),x=m.position.x,z=m.position.z,yaw=d.ry0+d.hs*.28;
 const C=[];for(const da of[0,Math.PI,Math.PI/4,-Math.PI/4,Math.PI/2,-Math.PI/2,3*Math.PI/4,-3*Math.PI/4])for(const dir of(d.fw?[1,-1]:[-1,1]))C.push([yaw+da,dir]);
 /* dirección de la cabeza con el orden YXZ: giro a, caída dir·90° y la leve inclinación lateral rz */
 const rz=d.hs*.16,cz=Math.cos(rz),sz=Math.sin(rz);
 let best=null,bf=-1;for(const[a,dir]of C){const ux=dir*cz*Math.sin(a)-sz*Math.cos(a),uz=sz*Math.sin(a)+dir*cz*Math.cos(a),f=dpFree24(x,z,ux,uz,L);if(f>=L-.001){best=[a,dir,ux,uz];bf=f;break}if(f>bf){bf=f;best=[a,dir,ux,uz]}}
 const[a,dir,ux,uz]=best;d.fw=dir>0;d.ry0=a-d.hs*.28;
 /* no cabe entero: se corre hacia atrás (los pies se alejan de la pared) si ahí hay lugar */
 if(bf<L-.001){const need=L-bf;for(let s=need;s>=.1;s-=.1){const nx=x-ux*s,nz=z-uz*s;if(!hit(nx,nz,.2,true)&&dpFree24(nx,nz,ux,uz,L)>bf){m.position.x=nx;m.position.z=nz;if(d.bl){d.bl.position.x=nx;d.bl.position.z=nz}break}}}
 d.fix24=1}
/* arena del Endless: los barriles son bajos (las balas y la vista pasan por encima) */
if(typeof enBuild24=='function'){const _eb24j=enBuild24;enBuild24=function(){const r=_eb24j.apply(this,arguments);try{for(const[w,k]of AR24.rects)if(k=='b')V18.surf.set(w,.95);else if(k=='t')V18.surf.set(w,.9);JP24.wv=-1}catch(e){}return r}}
