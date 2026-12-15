/* ===================== v22: personajes más vivos y cinemáticas con más cine =====================
   - Material de los personajes: brillo de borde que depende de la luz que reciben (las siluetas se leen mejor
     sin iluminar la oscuridad: en un rincón sin luz siguen negros).
   - Parpadeo, cabeza que sigue al jugador cuando están alerta, reacción al recibir un golpe y mareo cuando
     quedan aturdidos. Los jefes tienen sus propias poses en jefes22.js y aquí solo parpadean.
   - Los cadáveres apagan los ojos.
   - Cinemáticas: grano de película, viñeta y cámara en mano muy leve (solo al dibujar: no mueve la cámara real). */
const PJ22={de:new THREE.MeshBasicMaterial({color:0x1a0a08}),q:new THREE.Quaternion(),q0:new THREE.Quaternion(),e:new THREE.Euler(0,0,0,'YXZ'),cn:false,gr:null,BOSS:{jefe:1,lider:1,escritor:1}};

/* ---- material: borde iluminado (tipo tela o piel con luz rasante) ---- */
CHM.onBeforeCompile=function(sh){
 sh.fragmentShader=sh.fragmentShader.replace('#include <output_fragment>',
  '{float fr22=1.0-clamp(dot(normalize(normal),normalize(vViewPosition)),0.0,1.0);fr22=fr22*fr22*fr22;outgoingLight+=outgoingLight*fr22*.9+vec3(.03,.026,.04)*fr22;}\n#include <output_fragment>')};
CHM.needsUpdate=true;

/* ---- parpadeo: los ojos se aplastan hacia su centro (no hacia el centro de la cabeza) ---- */
function pjBlink22(m){const em=m.eyes;if(!em||!em.geometry)return;
 if(em.cy22==null){em.geometry.computeBoundingBox();const b=em.geometry.boundingBox;em.cy22=(b.min.y+b.max.y)/2;em.bt22=S.t+40+Math.random()*240}
 const k=S.t-em.bt22;let sy=1;
 if(k>=0){if(k<9)sy=Math.max(.06,Math.abs(k-4.5)/4.5);else em.bt22=S.t+(Math.random()<.18?12:150+Math.random()*300)}
 em.scale.y=sy;em.position.y=em.cy22*(1-sy)}
function pjAng22(a){return Math.atan2(Math.sin(a),Math.cos(a))}

/* ---- capa de vida sobre walkAnim (que fija casi todas las rotaciones en cada tick): solo sumamos encima ---- */
function pjTick22(){const peace=S.freed>=PF;
 for(const e of S.en){const m=e.m;if(!m||!m.visible||!m.head||!m.body||!m.aL)continue;
  pjBlink22(m);if(PJ22.BOSS[e.t]||e.hid21)continue;
  if(e._hp22!=null&&e.hp<e._hp22-.001){e.fb22=11;e.fs22=Math.random()<.5?-1:1}e._hp22=e.hp;
  const dx=S.x-e.x,dz=S.z-e.z,d=Math.hypot(dx,dz);
  /* mirada: si están alerta y el jugador está cerca, la cabeza lo sigue antes que el cuerpo */
  let ty=0,tx=0;
  if(!peace&&S.st=='play'&&d<9&&(e.al>0||e.atk>0)&&!(e.stun>30)){const rel=pjAng22(Math.atan2(dx,dz)-m.rotation.y);
   if(Math.abs(rel)<2.3){ty=Math.max(-.85,Math.min(.85,rel));tx=-Math.max(-.35,Math.min(.35,Math.atan2((S.crouch?1.05:1.6)-1.62*(m.scale.y||1),Math.max(d,.5))))}}
  m._hy22=(m._hy22||0)+(ty-(m._hy22||0))*.14;m._hx22=(m._hx22||0)+(tx-(m._hx22||0))*.14;
  let hx=m._hx22;m.head.rotation.y+=m._hy22;
  /* mareo: cabeza colgando que da vueltas, brazos sueltos y rodillas flojas */
  if(e.stun>30&&!CN21.on)m._dz22=Math.min(1,(m._dz22||0)+.06);else m._dz22=Math.max(0,(m._dz22||0)-.08);
  const z=m._dz22;
  if(z>0){const t=S.t*.09+(m.ph||0);hx+=(.42+.08*Math.sin(t*1.7))*z;m.head.rotation.z+=.28*Math.sin(t)*z;m.body.rotation.z+=.07*Math.sin(t+.8)*z;m.body.rotation.x+=.12*z;
   m.aL.rotation.x=m.aL.rotation.x*(1-z)+.12*Math.sin(t)*z;m.aR.rotation.x=m.aR.rotation.x*(1-z)-.12*Math.sin(t)*z;m.aLf.rotation.x*=1-z*.8;m.aRf.rotation.x*=1-z*.8;
   m.lLs.rotation.x+=.25*z;m.lRs.rotation.x+=.25*z;m.body.position.y-=.05*z}
  /* golpe recibido: el torso se va hacia atrás y de lado, la cabeza se sacude y los brazos se abren */
  if(e.fb22>0){const k=Math.sin(e.fb22/11*Math.PI*.5);e.fb22--;m.body.rotation.x-=.32*k;m.body.rotation.y+=.22*k*e.fs22;hx-=.38*k;m.head.rotation.z+=.18*k*e.fs22;
   m.aL.rotation.z-=.55*k;m.aR.rotation.z+=.55*k;m.aL.rotation.x-=.35*k;m.aR.rotation.x-=.35*k;m.body.position.y-=.035*k}
  m._hxa22=hx}
 for(const dd of S.dead||[]){const m=dd.m;if(m&&m.eyes&&!dd.eo22){dd.eo22=1;m.eyes.material=PJ22.de;m.eyes.scale.y=1;m.eyes.position.y=0}}}
const _anim22=anim;anim=function(){_anim22();try{pjTick22()}catch(err){console.warn(err)}};
/* anim2 (base) fija la inclinación de la cabeza en cada tick: la mirada y el mareo se suman después */
const _anim2_22=anim2;anim2=function(){_anim2_22();try{for(const e of S.en){const m=e.m;if(m&&m.head&&m._hxa22&&!PJ22.BOSS[e.t]&&!e.hid21)m.head.rotation.x+=m._hxa22}}catch(err){console.warn(err)}};

/* ---- cinemáticas: grano, viñeta y cámara en mano ---- */
{const[c,k]=cv(128,128),id=k.createImageData(128,128);for(let i=0;i<id.data.length;i+=4){const v=Math.random()*255|0;id.data[i]=id.data[i+1]=id.data[i+2]=v;id.data[i+3]=255}k.putImageData(id,0,0);
 const st=document.createElement('style');
 st.textContent='#gr22{position:fixed;left:-70px;top:-70px;right:-70px;bottom:-70px;z-index:28;pointer-events:none;opacity:0;transition:opacity .7s;background:url('+c.toDataURL()+');mix-blend-mode:overlay}body.cine22 #gr22{opacity:.3}'+
  '#vg22{position:fixed;inset:0;z-index:28;pointer-events:none;opacity:0;transition:opacity .9s;background:radial-gradient(ellipse at 50% 50%,rgba(0,0,0,0) 50%,rgba(0,0,0,.74) 100%)}body.cine22 #vg22{opacity:1}';
 document.head.appendChild(st);document.body.insertAdjacentHTML('beforeend','<div id="vg22"></div><div id="gr22"></div>');PJ22.gr=document.getElementById('gr22')}
const _v15f22pj=v15frame;v15frame=function(){_v15f22pj();try{const on=!!(CN21.on||document.body.classList.contains('cut16'));
 if(on!==PJ22.cn){PJ22.cn=on;document.body.classList.toggle('cine22',on)}
 if(on&&PJ22.gr)PJ22.gr.style.transform='translate('+((Math.random()*70|0)-35)+'px,'+((Math.random()*70|0)-35)+'px)'}catch(err){console.warn(err)}};
const _rr22=R.render;R.render=function(sc,c){
 if(PJ22.cn&&c===cam){const t=performance.now()/1000;PJ22.e.set(Math.sin(t*1.31)*.0035+Math.sin(t*3.7)*.0008,Math.sin(t*.83+1)*.0045,Math.sin(t*.61+2)*.004);
  PJ22.q.setFromEuler(PJ22.e);PJ22.q0.copy(c.quaternion);c.quaternion.multiply(PJ22.q);c.updateMatrixWorld();
  try{return _rr22.call(this,sc,c)}finally{c.quaternion.copy(PJ22.q0);c.updateMatrixWorld()}}
 return _rr22.call(this,sc,c)};
