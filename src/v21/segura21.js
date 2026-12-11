/* ===================== v21: sala segura (la Cámara de Carga donde apareces) ===================== */
/* Los enemigos no pueden entrar, no te ven ni te oyen mientras estés adentro, y sus balas se pierden en la puerta. */
const SAFE21=[.5,12.5,6.5,4.5];
{const r=ROOMS.find(q=>/INICIO/.test(q[0]));if(r){SAFE21[0]=r[1];SAFE21[1]=r[2];SAFE21[2]=r[3];SAFE21[3]=r[4]}}
function inSafe21(x,z,p){p=p||0;return x>SAFE21[0]-p&&x<SAFE21[0]+SAFE21[2]+p&&z>SAFE21[1]-p&&z<SAFE21[1]+SAFE21[3]+p}
/* no pueden entrar: se frena el paso que los metería en la sala (si alguno quedó adentro, puede salir) */
const _mv21=mv;mv=function(o,dx,dz,r){if(o!==S&&o&&o.t&&o.m&&WP[o.t]){const p=r||.3;if(!inSafe21(o.x,o.z,p)){if(inSafe21(o.x+dx,o.z,p))dx=0;if(inSafe21(o.x+dx,o.z+dz,p))dz=0}}_mv21(o,dx,dz,r)};
/* no te detectan: se olvidan de ti y vuelven a su ronda */
const _pc21=perceive;perceive=function(e,T,d,W){if(T&&inSafe21(T.x,T.z,0)){e.al=0;e.lk=null;e.lure=null;e.heard=0;return false}return _pc21(e,T,d,W)};
/* en cooperativo persiguen al compañero que esté afuera */
const _tgt21=tgt;tgt=function(e){const b=_tgt21(e);if(!b||!inSafe21(b.x,b.z,0)||NET.role!='host')return b;let best=null,bd=1e9;const now=performance.now();
 if(!S.down&&S.st=='play'&&!inSafe21(S.x,S.z,0)){best=S;bd=Math.hypot(S.x-e.x,S.z-e.z)}
 for(const p of NET.P.values()){if(p.down||now-p.seen>4000||inSafe21(p.x,p.z,0))continue;const d=Math.hypot(p.x-e.x,p.z-e.z);if(d<bd){bd=d;best=p}}return best||b};
/* ni golpes desde la puerta ni balas adentro */
const _hp21=hurtP;hurtP=function(T,d,e){if(T&&e&&e.t&&inSafe21(T.x,T.z,0))return;_hp21(T,d,e)};
const _bh21=bulHit;bulHit=function(b){if(inSafe21(b.x,b.z,.05))return true;return _bh21(b)};
/* aviso en pantalla */
{const st=document.createElement('style');st.textContent='#safe21{position:fixed;left:50%;top:calc(46px + env(safe-area-inset-top,0px));transform:translateX(-50%);z-index:6;pointer-events:none;font:bold 12px Georgia,serif;letter-spacing:3px;color:#a8f0b8;background:rgba(10,40,20,.55);border:1px solid rgba(120,220,150,.45);border-radius:14px;padding:4px 14px;opacity:0;transition:opacity .6s;text-shadow:0 0 6px #000}body.cut16 #safe21{display:none}';document.head.appendChild(st);
 const d=document.createElement('div');d.id='safe21';d.textContent='ZONA SEGURA';document.body.appendChild(d)}
const _v11f21g=v11frame;v11frame=function(){_v11f21g();const on=S.st=='play'&&!paused&&inSafe21(S.x,S.z,0),el=$('safe21');if(el._on!==on){el._on=on;el.style.opacity=on?'1':'0'}};
