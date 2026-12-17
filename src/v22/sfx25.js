/* v25d: gruñidos, bufidos, gritos, muertes y dolor de monstruos con muestras reales (CC0: Ogrebane y Darsycho, OpenGameArt).
   Reemplaza solo las voces de enemigos que pasan por H(k,e); si una muestra aún no se decodificó, sigue la voz sintética de siempre. */
const SB25={},LPS25={};let SB25ok=0;
function sfx25Load(){if(!AC||SB25ok||typeof SFX25=='undefined')return;SB25ok=1;for(const k in SFX25){try{AC.decodeAudioData(b64buf(SFX25[k].split(',')[1]),b=>{SB25[k]=b},()=>{})}catch(e){}}}
function sfx25Play(k,e,gap){if(!ac())return false;sfx25Load();const b=SB25[k];if(!b)return false;
 const dx=e.x-S.x,dz=e.z-S.z,d=Math.hypot(dx,dz),v=Math.max(0,1-d/16);if(v<.04)return true;
 if(AC.currentTime-(LPS25[k]||-9)<gap)return true;LPS25[k]=AC.currentTime;
 const s=AC.createBufferSource(),g=AC.createGain();s.buffer=b;s.playbackRate.value=.92+Math.random()*.16;g.gain.value=v*.85;s.connect(g);g.connect(bs.sfx);s.start();return true}
const SFX25MAP={groan:[['gruñido1','gruñido2','gruñido3'],2.5],shout:[['bufido'],3],scream:[['grito'],.5],death:[['muerte'],.8],ouch:[['dolor'],.4]};
const _H25=H;H=function(k,e){const m=SFX25MAP[k];if(m&&e&&e.x!=null){const n=m[0][(Math.random()*m[0].length)|0];if(sfx25Play(n,e,m[1]))return}_H25(k,e)};
