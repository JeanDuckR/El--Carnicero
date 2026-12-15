/* ===================== v22: modo pajero en línea =====================
   Quien está en modo pajero (pjOn22, logros22.js) manda pj:1 junto a su posición ('p'). Los demás le ven un
   cartel rosado "PAJERO" encima del nombre. El campo extra pasa por el servidor sin cambios: NETV sigue en 5.
   Dificultad: en solo y como anfitrión la dan los multiplicadores de setDiff (logros22.js). Como cliente,
   los enemigos son del anfitrión, así que el daño que recibes sube ×1,4 (si el anfitrión no es pajero también). */
const _ns22p=netSend;netSend=function(o){if(o&&o.t=='p'){if(pjOn22())o.pj=1;else delete o.pj}return _ns22p(o)};
function pjTag22(){const[c,k]=cv(256,64);k.font='900 36px "Arial Black",Impact,sans-serif';k.textAlign='center';k.textBaseline='middle';
 k.lineWidth=8;k.strokeStyle='rgba(0,0,0,.9)';k.strokeText('PAJERO',128,33);k.shadowColor='#ff4fa3';k.shadowBlur=16;k.fillStyle='#ff4fa3';k.fillText('PAJERO',128,33);
 k.shadowBlur=0;k.fillStyle='#ffd0e8';k.font='22px sans-serif';k.fillText('🫣',22,33);k.fillText('🫣',234,33);
 const s=new THREE.Sprite(new THREE.SpriteMaterial({map:new THREE.CanvasTexture(c),transparent:true,depthWrite:false,fog:false}));s.scale.set(1.3,.33,1);return s}
function pjTagSet22(p){const a=p&&p.av;if(!a)return;
 if(p.pj22&&!a.pjT22){const s=pjTag22();s.position.y=2.36;a.add(s);a.pjT22=s}
 else if(!p.pj22&&a.pjT22){a.remove(a.pjT22);a.pjT22.material.map.dispose();a.pjT22.material.dispose();a.pjT22=null}}
const _nps22=netPeerState;netPeerState=function(m){_nps22(m);const p=NET.P.get(m.i);if(!p)return;const on=!!m.pj;
 if(on!==!!p.pj22){p.pj22=on;pjTagSet22(p)}else if(on&&p.av&&!p.av.pjT22)pjTagSet22(p)};
const _hu22p=hurt;hurt=function(d){try{if(NET.role=='client'&&pjOn22()){const h=NET.P.get(NET.hostId);if(!(h&&h.pj22))d*=1.4}}catch(e){}return _hu22p(d)};
/* el cartel late un poco para que se note */
const _v15f22p=v15frame;v15frame=function(){_v15f22p();try{if(NET.role!='off'){const t=performance.now()/1000;NET.P.forEach(p=>{const s=p.av&&p.av.pjT22;if(s){const k=1+Math.sin(t*5)*.06;s.scale.set(1.3*k,.33*k,1);s.material.opacity=.8+Math.sin(t*9)*.2}})}}catch(e){console.warn(e)}};
/* en el celular el aviso del modo pajero va arriba al centro (abajo a la izquierda está el joystick) */
{const st=document.createElement('style');st.textContent='.touch #pj22b{left:50%;bottom:auto;top:calc(4px + env(safe-area-inset-top,0px));transform:translateX(-50%);font-size:11px}';document.head.appendChild(st)}
