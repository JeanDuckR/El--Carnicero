/* v25d: más fácil mirar los cuadros y más miedo en la exploración.
   - gaze21 reemplazada: alcance 5,2 m (antes 4,2), cono más ancho (cos 0,62 de cerca y 0,78 de lejos; antes 0,84 y 0,93),
     se puede mirar desde más de frente (0,1; antes 0,25) y basta 0,3 s de mirada (antes 0,5). Al empezar a mirar un cuadro
     suena un susurro bajo, así se nota que "algo" lo está mirando de vuelta.
   - Crujidos y susurros lejanos de vez en cuando cuando estás explorando sin enemigos cerca (no en zona segura ni en cinemáticas). */
function gaze21(){const now=performance.now(),dt=Math.min(.25,(now-_gzT)/1000);_gzT=now;GZ21=null;if(S.st!='play'||paused||CN21.on||CUT.on||!PNT21.length)return;
 cam.getWorldDirection(_cv21);const cx=cam.position.x,cy=cam.position.y,cz=cam.position.z;
 for(const p of PNT21){const dx=p.x-cx,dz=p.z-cz;if(Math.abs(dx)>5.6||Math.abs(dz)>5.6){if(p.gz){p.gz=0;if(!p.used)p.mat.emissive.setRGB(0,0,0)}continue}
  let k=0;if(!p.used){const dy=Math.max(1.3,Math.min(2.1,cy))-cy,d=Math.hypot(dx,dy,dz);
   if(d<5.2&&(cx-p.x)*p.nx+(cz-p.z)*p.nz>.1&&(dx*_cv21.x+dy*_cv21.y+dz*_cv21.z)/d>(d<2.6?.62:.78)&&los(cx,cz,p.x+p.nx*.3,p.z+p.nz*.3))k=1}
  if(k&&!p.used&&!p.wh25){p.wh25=1;try{snd(92,1.4,.035);burst(700,.8,1.2,.25,'sfx','lowpass')}catch(e){}}
  p.gz=k?p.gz+dt:Math.max(0,p.gz-dt*2);if(p.gz>=.3&&!p.used)GZ21=p;if(!p.used){const e=Math.min(1,p.gz/.6);p.mat.emissive.setRGB(.5*e,.2*e,.12*e)}}}
/* crujidos y susurros de exploración */
const MI25={next:0};
function mi25Creak(){if(!ac())return;const t=AC.currentTime,out=AC.createGain();out.gain.setValueAtTime(0,t);out.gain.linearRampToValueAtTime(.16,t+1.2);out.gain.exponentialRampToValueAtTime(.001,t+3.2);out.connect(bs.sfx);
 const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const bp=AC.createBiquadFilter();bp.type='bandpass';bp.Q.value=6;bp.frequency.setValueAtTime(380,t);bp.frequency.linearRampToValueAtTime(1100,t+1.4);bp.frequency.linearRampToValueAtTime(260,t+3);
 n.connect(bp);bp.connect(out);n.start(t);n.stop(t+3.3);
 const o=AC.createOscillator(),g=AC.createGain();o.type='sine';o.frequency.setValueAtTime(48,t);o.frequency.linearRampToValueAtTime(36,t+3);g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(.22,t+.8);g.gain.exponentialRampToValueAtTime(.001,t+3);o.connect(g);g.connect(out);o.start(t);o.stop(t+3.1)}
function mi25Tick(){const now=performance.now();if(!MI25.next)MI25.next=now+40000+Math.random()*30000;if(now<MI25.next)return;
 if(S.st!='play'||paused||CN21.on||CUT.on||mapOpen||uiOpen)return;MI25.next=now+35000+Math.random()*45000;
 if(typeof inSafe21=='function'&&inSafe21(S.x,S.z))return;
 for(const e of S.en){if(e&&e.hp>0&&Math.hypot(S.x-e.x,S.z-e.z)<12)return}
 try{mi25Creak()}catch(e){}}
const _v11f25=v11frame;v11frame=function(){_v11f25();try{mi25Tick()}catch(e){}};
