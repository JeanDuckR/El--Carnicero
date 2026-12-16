/* ===================== v22: el rincón de las monas chinas (secreto) =====================
   Entrada: el hueco que deja caer el retrato del gerente tras su susto (cuadro22.js, GP22); solo existe en
   Difícil o Pesadilla (rcOk22). El cuarto escondido (x 104-110, z 2-8, fuera del plano) se construye recién cuando
   hace falta (rcBuild22: al caer el cuadro o al acercarse), así en Fácil y Normal no cuesta nada: ni texturas ni las
   10 imágenes. Tiene 5 carteles (CART22, de tools/carteles22.py), un letrero de neón, velas y una radio con una
   canción alegre. Si te quedas mirando los carteles RC22.need segundos (5 min):
   la radio se desafina, susurros, los carteles se vuelven malditos, silencio... y susto con gritos, cuelgue
   falso, se borra todo el progreso (logros, notas, contadores), se gana "Eres un pajero", se activa el modo
   pajero y te saca del juego (cierra la app; en el navegador recarga la página).
   Pruebas: RC22.need (segundos) y RC22.noQuit=1 (en vez de salir, vuelve al menú). */
const RC22={x0:104,z0:2,x1:110,z1:8,h:2.8,t:0,out:0,stage:0,done:0,need:300,noQuit:0,ps:[],g:null,in:0,look:0,
 ent:{x:86,z:1.25},ex:{x:107,z:7.2},neon:null,flames:[],radio:null,gl:0,v:null,wh:0};
const _rv22a=new THREE.Vector3(),_rv22b=new THREE.Vector3(),_rv22c=new THREE.Vector3();
/* la sala secreta solo se puede abrir en Difícil o Pesadilla (cfg.diff es la del anfitrión también en cooperativo) */
function rcOk22(){return cfg.diff=='dificil'||cfg.diff=='pesadilla'}
function rcTex22(src){const t=new THREE.Texture();const im=new Image();im.onload=()=>{t.image=im;t.needsUpdate=true};im.src=src;return t}
function rcBuild22(){if(RC22.g)return;const g=RC22.g=new THREE.Group();g.name='rincon22';
 const{x0,z0,x1,z1,h}=RC22,cx=(x0+x1)/2,cz=(z0+z1)/2,wx=x1-x0,wz=z1-z0;
 /* papel tapiz con corazones, manchado */
 const wt=(()=>{const[c,k]=cv(256,256);k.fillStyle='#2a1030';k.fillRect(0,0,256,256);k.fillStyle='rgba(255,120,200,.12)';
  for(let y=0;y<256;y+=32)for(let x=(y/32%2)*16;x<256;x+=32){k.beginPath();k.moveTo(x+8,y+14);k.bezierCurveTo(x-2,y+6,x+2,y-2,x+8,y+5);k.bezierCurveTo(x+14,y-2,x+18,y+6,x+8,y+14);k.fill()}
  for(let i=0;i<40;i++){k.fillStyle='rgba(8,0,6,'+(Math.random()*.3).toFixed(2)+')';k.beginPath();k.arc(Math.random()*256,Math.random()*256,4+Math.random()*26,0,7);k.fill()}
  for(let i=0;i<6;i++){k.strokeStyle='rgba(0,0,0,.35)';k.lineWidth=1+Math.random()*2;k.beginPath();let x=Math.random()*256,y=0;k.moveTo(x,y);while(y<256){x+=(Math.random()-.5)*10;y+=8;k.lineTo(x,y)}k.stroke()}
  return toTex(c,3,1.3)})();
 const ft=(()=>{const[c,k]=cv(256,256);k.fillStyle='#3a0f2a';k.fillRect(0,0,256,256);for(let i=0;i<4000;i++){k.fillStyle='rgba('+(Math.random()<.5?'0,0,0':'255,150,210')+','+(Math.random()*.08).toFixed(3)+')';k.fillRect(Math.random()*256,Math.random()*256,2,2)}
  for(let i=0;i<12;i++){k.fillStyle='rgba(10,0,4,'+(Math.random()*.4).toFixed(2)+')';k.beginPath();k.ellipse(Math.random()*256,Math.random()*256,8+Math.random()*30,5+Math.random()*18,Math.random()*3,0,7);k.fill()}return toTex(c,3,3)})();
 const wm=new THREE.MeshStandardMaterial({map:wt,roughness:.95,emissive:0xffffff,emissiveMap:wt,emissiveIntensity:.42});
 const fm=new THREE.MeshStandardMaterial({map:ft,roughness:1,emissive:0xffffff,emissiveMap:ft,emissiveIntensity:.3});
 const cm=new THREE.MeshStandardMaterial({color:0x120810,roughness:1,emissive:0x1a0614});
 const box=(w,hh,d,m,x,y,z)=>{const b=new THREE.Mesh(new THREE.BoxGeometry(w,hh,d),m);b.position.set(x,y,z);g.add(b);return b};
 const fl=new THREE.Mesh(new THREE.PlaneGeometry(wx,wz),fm);fl.rotation.x=-Math.PI/2;fl.position.set(cx,.003,cz);g.add(fl);
 const ce=new THREE.Mesh(new THREE.PlaneGeometry(wx,wz),cm);ce.rotation.x=Math.PI/2;ce.position.set(cx,h,cz);g.add(ce);
 box(wx,h,.3,wm,cx,h/2,z0+.15);box(wx,h,.3,wm,cx,h/2,z1-.15);box(.3,h,wz,wm,x0+.15,h/2,cz);box(.3,h,wz,wm,x1-.15,h/2,cz);
 walls.push([x0,z0,wx,.3],[x0,z1-.3,wx,.3],[x0,z0,.3,wz],[x1-.3,z0,.3,wz]);
 /* carteles */
 const pos=[[105.4,z0+.31,0],[107,z0+.31,0],[108.6,z0+.31,0],[x0+.31,4.7,Math.PI/2]];
 pos.forEach(([x,z,ry],i)=>{const k=CART22K[i%CART22K.length],tn=rcTex22(CART22[k]),tm=rcTex22(CART22[k+'_m']);
  const ar=(typeof CART22A!='undefined'&&CART22A[k])||0;/* los carteles del usuario son 3:4 */
  const m=new THREE.MeshBasicMaterial({map:tn,color:0xdddddd});const p=new THREE.Mesh(new THREE.PlaneGeometry(ar?1.05:1,ar?1.4:1.5),m);p.position.set(x,1.5,z);p.rotation.y=ry;g.add(p);
  RC22.ps.push({m:p,mat:m,tn,tm,x,y:1.5,z,nx:Math.sin(ry),nz:Math.cos(ry),k})});
 /* cartel horizontal sobre la rejilla de salida (pared sur) */
 for(const k in CART22H){const tn=rcTex22(CART22[k]),tm=rcTex22(CART22[k+'_m']),w=1.7,m=new THREE.MeshBasicMaterial({map:tn,color:0xdddddd}),p=new THREE.Mesh(new THREE.PlaneGeometry(w,w/CART22H[k]),m),x=107,y=1.42,z=z1-.31;
  p.position.set(x,y,z);p.rotation.y=Math.PI;g.add(p);RC22.ps.push({m:p,mat:m,tn,tm,x,y,z,nx:0,nz:-1,k})}
 /* letrero de neón */
 {const[c,k]=cv(512,128);k.textAlign='center';k.textBaseline='middle';k.font='bold 76px Georgia,serif';k.shadowColor='#ff3fb0';k.shadowBlur=26;k.fillStyle='#ffd2ef';
  for(let i=0;i<3;i++)k.fillText('♡ WAIFU ♡',256,66);const t=new THREE.CanvasTexture(c);
  const m=new THREE.MeshBasicMaterial({map:t,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false,color:0xff7ad0});
  const n=new THREE.Mesh(new THREE.PlaneGeometry(1.7,.42),m);n.position.set(107,2.5,z0+.33);g.add(n);RC22.neon=m}
 /* mesa con pañuelos y figura, silla gamer, velas, basura */
 const wood=new THREE.MeshStandardMaterial({color:0x3a2218,roughness:.8,emissive:0x140806});
 box(.9,.05,.55,wood,105.2,.45,6.85);for(const[dx,dz]of[[-.4,-.22],[.4,-.22],[-.4,.22],[.4,.22]])box(.05,.44,.05,wood,105.2+dx,.22,6.85+dz);
 box(.24,.12,.13,new THREE.MeshStandardMaterial({color:0x8ac8ff,emissive:0x101820}),105.0,.535,6.8);
 {const ti=new THREE.Mesh(new THREE.PlaneGeometry(.1,.1),new THREE.MeshBasicMaterial({color:0xeeeeee,side:THREE.DoubleSide}));ti.position.set(105.0,.64,6.8);ti.rotation.y=.4;g.add(ti)}
 {const pk=new THREE.MeshStandardMaterial({color:0xff7eb6,emissive:0x301020}),hair=new THREE.MeshStandardMaterial({color:0xffb3d9,emissive:0x301828});
  const b=new THREE.Mesh(new THREE.ConeGeometry(.06,.16,10),pk);b.position.set(105.45,.555,6.85);g.add(b);const hd=new THREE.Mesh(new THREE.SphereGeometry(.045,10,8),hair);hd.position.set(105.45,.67,6.85);g.add(hd)}
 walls.push([104.7,6.55,1,.6]);
 const red=new THREE.MeshStandardMaterial({color:0x5a0d18,roughness:.6,emissive:0x1a0206}),blk=new THREE.MeshStandardMaterial({color:0x101010,roughness:.5});
 {const ch=new THREE.Group();ch.position.set(108.5,0,5.4);ch.rotation.y=.35;g.add(ch);const pb=(w,hh,d,m,x,y,z,rx)=>{const b=new THREE.Mesh(new THREE.BoxGeometry(w,hh,d),m);b.position.set(x,y,z);if(rx)b.rotation.x=rx;ch.add(b)};
  pb(.56,.1,.55,red,0,.44,0);pb(.5,.62,.09,red,0,.8,.3,-.12);pb(.12,.6,.1,blk,0,.82,.32,-.12);pb(.3,.14,.08,blk,0,1.2,.35,-.12);pb(.07,.38,.07,blk,0,.2,0);pb(.5,.03,.5,blk,0,.02,0);
  pb(.06,.05,.42,blk,-.29,.62,0);pb(.06,.05,.42,blk,.29,.62,0)}
 walls.push([108.15,5.05,.7,.7]);
 const wax=new THREE.MeshStandardMaterial({color:0xf2e6c8,emissive:0x2a2010});
 const fmat=new THREE.SpriteMaterial({color:0xffb050,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false,map:(()=>{const[c,k]=cv(32,64);const gr=k.createRadialGradient(16,40,1,16,36,16);gr.addColorStop(0,'rgba(255,255,220,1)');gr.addColorStop(.4,'rgba(255,170,60,.8)');gr.addColorStop(1,'rgba(255,80,0,0)');k.fillStyle=gr;k.fillRect(0,0,32,64);return new THREE.CanvasTexture(c)})()});
 for(const[x,z]of[[105.2,2.6],[105.6,2.55],[106.6,2.6],[107.4,2.55],[108.4,2.6],[108.8,2.55]]){const hh=.08+Math.random()*.1;box(.05,hh,.05,wax,x,hh/2,z);const s=new THREE.Sprite(fmat);s.scale.set(.07,.14,1);s.position.set(x,hh+.06,z);g.add(s);RC22.flames.push(s)}
 const can=new THREE.MeshStandardMaterial({color:0xc02030,metalness:.6,roughness:.4,emissive:0x200406}),cup=new THREE.MeshStandardMaterial({color:0xf0f0e8,emissive:0x202018});
 for(const[x,z,m,r,hh]of[[104.8,4,can,.035,.12],[108.9,6.9,can,.035,.12],[109.2,3,cup,.06,.1],[105.9,7.3,cup,.06,.1],[108.2,5.9,can,.035,.12]]){const o=new THREE.Mesh(new THREE.CylinderGeometry(r,r*.9,hh,10),m);o.position.set(x,hh/2,z);if(Math.random()<.5){o.rotation.z=Math.PI/2;o.position.y=r}g.add(o)}
 /* rejilla de salida en la pared sur (la entrada es el hueco detrás del cuadro del gerente: cuadro22.js) */
 const vent=(x,z,ry)=>{const vg=new THREE.Group();vg.position.set(x,.24,z);vg.rotation.y=ry;g.add(vg);
  const mt=new THREE.MeshStandardMaterial({color:0x6a6a6a,metalness:.7,roughness:.5});const glow=new THREE.Mesh(new THREE.PlaneGeometry(.5,.28),new THREE.MeshBasicMaterial({color:0x40102c}));glow.position.z=.004;vg.add(glow);
  for(let i=0;i<5;i++){const sl=new THREE.Mesh(new THREE.BoxGeometry(.52,.025,.02),mt);sl.position.set(0,-.12+i*.06,.02);sl.rotation.x=-.5;vg.add(sl)}
  for(const[w,hh,px,py]of[[.58,.03,0,.16],[.58,.03,0,-.16],[.03,.34,-.28,0],[.03,.34,.28,0]]){const f=new THREE.Mesh(new THREE.BoxGeometry(w,hh,.03),mt);f.position.set(px,py,.02);vg.add(f)}
  const sc=new THREE.Mesh(new THREE.SphereGeometry(.012,6,4),mt);sc.position.set(-.25,.13,.04);vg.add(sc);return vg};
 vent(107,z1-.31,Math.PI);RC22.v=new THREE.Group();scene.add(RC22.v);
 scene.add(g)}
/* --- entrar y salir --- */
function rcEnter22(){if(!rcOk22()){say('El hueco está tapiado. Algo ahí dentro solo se atreve a salir en Difícil o Pesadilla.',260);return}rcBuild22();tp(RC22.ex.x,RC22.ex.z-.35,'Un cuarto escondido. Huele a encierro... y a perfume barato.');setTimeout(()=>{yaw=0;pitch=0},390)}
function rcExit22(){tp(RC22.ent.x,RC22.ent.z,'Vuelves a la oficina del gerente.');setTimeout(()=>{yaw=Math.PI;pitch=0},390)}
const _ni22r=nearInter;nearInter=function(){const r=_ni22r();if(!S||S.st!='play')return r;
 const x=RC22.ex;if(Math.hypot(S.x-x.x,S.z-x.z)<1.1)return{x:x.x,z:x.z,r:1.1,l:'Volver a la oficina por la rejilla',f:rcExit22};return r};
/* --- radio: canción alegre que se va pudriendo --- */
const RADIO22={mel:[76,79,84,83,79,76,79,81, 77,81,84,81,79,76,74,72, 76,79,84,86,84,83,81,79, 77,76,74,76,72,0,72,0],bass:[48,45,41,43]};
function rcRadio22(on){if(!AC||AC.state!='running')return;const R=RC22.radio;
 if(on&&!R){const out=AC.createGain();out.gain.value=0;const lp=AC.createBiquadFilter();lp.type='lowpass';lp.frequency.value=3200;lp.connect(out);out.connect(mg);RC22.radio={out,lp,next:AC.currentTime+.2,i:0};return}
 if(!on&&R){try{R.out.gain.setTargetAtTime(0,AC.currentTime,.15);setTimeout(()=>{try{R.out.disconnect()}catch(e){}},900)}catch(e){}RC22.radio=null}}
function rcRadioTick22(){const R=RC22.radio;if(!R||!AC)return;const t=AC.currentTime,st=RC22.stage,k=Math.min(1,RC22.t/RC22.need);
 R.out.gain.setTargetAtTime(st>=5?0:(cfg.music==null?.55:cfg.music)*.5,t,.3);R.lp.frequency.setTargetAtTime(3200-k*2600,t,.5);
 const step=60/(150-k*70)/2;
 while(R.next<t+.25){const m=RADIO22.mel[R.i%32],det=(Math.random()-.5)*k*90+(k>.6?-k*60:0),T=R.next;
  if(m){const o=AC.createOscillator(),g=AC.createGain();o.type='square';o.frequency.value=mzF22(m)*Math.pow(2,det/1200);g.gain.setValueAtTime(0,T);g.gain.linearRampToValueAtTime(.08,T+.01);g.gain.exponentialRampToValueAtTime(.0001,T+step*.95);o.connect(g);g.connect(R.lp);o.start(T);o.stop(T+step)}
  if(R.i%8==0){const b=AC.createOscillator(),g=AC.createGain();b.type='triangle';b.frequency.value=mzF22(RADIO22.bass[(R.i/8|0)%4])*Math.pow(2,det/1200);g.gain.setValueAtTime(.16,T);g.gain.exponentialRampToValueAtTime(.0001,T+step*7.5);b.connect(g);g.connect(R.lp);b.start(T);b.stop(T+step*8)}
  R.i++;R.next+=step*(1+(k>.5?(Math.random()-.5)*k*.5:0))}}
function rcWhisper22(v){if(!AC||AC.state!='running')return;const t=AC.currentTime,pan=AC.createStereoPanner?AC.createStereoPanner():null,out=AC.createGain();out.gain.value=(v||1)*.9*(cfg.hum==null?1:cfg.hum);
 if(pan){pan.pan.value=Math.random()<.5?-.85:.85;out.connect(pan);pan.connect(mg)}else out.connect(mg);let T=t;const n=5+(Math.random()*6|0);
 for(let i=0;i<n;i++){const d=.07+Math.random()*.12,src=AC.createBufferSource();src.buffer=noise();src.playbackRate.value=.8+Math.random()*.5;
  const f1=AC.createBiquadFilter(),f2=AC.createBiquadFilter(),g=AC.createGain();f1.type=f2.type='bandpass';f1.Q.value=4;f2.Q.value=6;
  f1.frequency.setValueAtTime(600+Math.random()*700,T);f1.frequency.linearRampToValueAtTime(500+Math.random()*900,T+d);f2.frequency.value=1800+Math.random()*1400;
  g.gain.setValueAtTime(0,T);g.gain.linearRampToValueAtTime(Math.random()<.3?.5:.28,T+d*.3);g.gain.linearRampToValueAtTime(0,T+d);src.connect(f1);src.connect(f2);f1.connect(g);f2.connect(g);g.connect(out);
  src.start(T,Math.random()*.5);src.stop(T+d+.02);T+=d+(Math.random()<.25?.12:.02)}}
setInterval(()=>{try{rcRadio22(!!(RC22.in&&S&&S.st=='play'&&!RC22.done&&RC22.stage<5));rcRadioTick22();if(RC22.in&&!RC22.done&&!paused&&RC22.stage>=2&&RC22.stage<5&&S.st=='play'&&Math.random()<.004*RC22.stage)rcWhisper22(.6+RC22.stage*.15)}catch(e){console.warn(e)}},60);
/* --- música: en el cuarto manda la radio; al final, tensión y luego silencio --- */
const _ms22r=mzState22;mzState22=function(){if(RC22.in&&S&&S.st=='play'&&!RC22.done){if(RC22.stage==4){MZ22.dang=.6;MZ22.boss=0;return'chase'}return'mute'}return _ms22r()};
/* --- mirar los carteles --- */
function rcTick22(){if(!S||S.st!='play'||paused)return;const inR=S.x>RC22.x0&&S.x<RC22.x1&&S.z>RC22.z0&&S.z<RC22.z1;RC22.in=inR;
 if(!inR){if(RC22.t>0&&!RC22.done){RC22.out+=1/60;if(RC22.out>20){RC22.t=0;RC22.stage=0;rcLook22(0)}}return}
 RC22.out=0;if(RC22.done)return;cam.getWorldDirection(_rv22a);cam.getWorldPosition(_rv22b);let best=0;
 for(const p of RC22.ps){_rv22c.set(p.x-_rv22b.x,p.y-_rv22b.y,p.z-_rv22b.z);const d=_rv22c.length();if(d>6.5||d<.05)continue;_rv22c.multiplyScalar(1/d);const dot=_rv22c.dot(_rv22a);
  if(dot>best&&p.nx*(_rv22b.x-p.x)+p.nz*(_rv22b.z-p.z)>0)best=dot}
 RC22.look=best>.93;RC22.t=RC22.look?RC22.t+1/60:Math.max(0,RC22.t-1/180);rcStage22()}
const _up22r=upd;upd=function(){_up22r();try{rcTick22()}catch(e){console.warn(e)}};
/* cada partida empieza sin tiempo mirado */
const _init22r=init;init=function(){_init22r();RC22.t=0;RC22.out=0;RC22.stage=0;RC22.look=0;RC22.in=0;if(RC22.g)rcLook22(0)};
function rcStage22(){const n=RC22.need,t=RC22.t,st=t>=n?6:t>=n*.95?5:t>=n*.8?4:t>=n*.6?3:t>=n*.4?2:t>=n*.2?1:0;if(st<=RC22.stage)return;RC22.stage=st;
 if(st==1)say('La canción de la radio se desafina un poco.',260);
 else if(st==2)say('"¿Sigues aquí?" — algo susurra detrás del papel tapiz.',320);
 else if(st==3){say('Las chicas de los carteles ya no sonríen igual.',320);RC22.gl=.5}
 else if(st==4){say('"Ellas también te miran, cerdo."',360);rcLook22(1);rcWhisper22(1.4);try{S.shk=8}catch(e){}}
 else if(st==5)say('',1);
 else if(st==6)rcScream22()}
function rcLook22(on){for(const p of RC22.ps){p.mat.map=on?p.tm:p.tn;p.mat.needsUpdate=true}RC22.cursed=on}
const _v15f22r=v15frame;v15frame=function(){_v15f22r();try{rcFrame22()}catch(e){console.warn(e)}};
function rcFrame22(){if(!S)return;if(!RC22.g){if(rcOk22()&&S.x>101&&S.x<113)rcBuild22();else return}RC22.v.visible=S.x>69&&S.x<101;const near=S.x>101&&S.x<113;RC22.g.visible=near;if(!near)return;const st=RC22.stage,n=RC22.neon;
 if(n){const fl=Math.random()<.01+st*.035;n.opacity=fl?.15+Math.random()*.3:1;if(st>=4)n.color.setRGB(1,.12,.1);else n.color.setRGB(1,.48,.82)}
 for(const f of RC22.flames){const s=.9+Math.random()*.25;f.scale.set(.07*s,.14*s,1)}
 if(st==3&&!RC22.cursed){if(RC22.glT>0){RC22.glT--;if(!RC22.glT)for(const p of RC22.ps){p.mat.map=p.tn;p.mat.needsUpdate=true}}
  else if(Math.random()<.006){RC22.glT=6+(Math.random()*8|0);const p=RC22.ps[Math.random()*RC22.ps.length|0];p.mat.map=p.tm;p.mat.needsUpdate=true}}}
/* --- el susto --- */
function rcScreamAudio22(D,V){D=D||2.7;V=V||1.3;if(!ac())return;const t=AC.currentTime,out=AC.createGain();out.gain.setValueAtTime(0,t);out.gain.linearRampToValueAtTime(V,t+.03);out.gain.setValueAtTime(V,t+D-.4);out.gain.exponentialRampToValueAtTime(.001,t+D);
 const ws=AC.createWaveShaper(),cu=new Float32Array(1024);for(let i=0;i<1024;i++)cu[i]=Math.tanh((i/512-1)*4);ws.curve=cu;out.connect(ws);ws.connect(mg);
 [[620,1500,.9],[900,2000,.7],[330,880,.85],[1200,2600,.5]].forEach(([a,b,v],j)=>{const o=AC.createOscillator();o.type='sawtooth';o.frequency.setValueAtTime(a,t);o.frequency.exponentialRampToValueAtTime(b,t+.3+j*.08);o.frequency.setValueAtTime(b,t+D*.55);o.frequency.exponentialRampToValueAtTime(a*.6,t+D-.1);
  const l=AC.createOscillator(),lg=AC.createGain();l.frequency.value=6+j*2.5;lg.gain.value=b*.05;l.connect(lg);lg.connect(o.frequency);const g=AC.createGain();g.gain.value=v*.3;
  for(const f of[850,2300,3500]){const bp=AC.createBiquadFilter();bp.type='bandpass';bp.frequency.value=f*(1+j*.07);bp.Q.value=5;o.connect(bp);bp.connect(g)}g.connect(out);o.start(t);l.start(t);o.stop(t+D+.1);l.stop(t+D+.1)});
 const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const nf=AC.createBiquadFilter();nf.type='highpass';nf.frequency.value=1000;const ng=AC.createGain();ng.gain.value=.45;n.connect(nf);nf.connect(ng);ng.connect(out);n.start(t);n.stop(t+D);
 const k=AC.createOscillator(),kg=AC.createGain();k.frequency.setValueAtTime(95,t);k.frequency.exponentialRampToValueAtTime(28,t+.7);kg.gain.setValueAtTime(1.6,t);kg.gain.exponentialRampToValueAtTime(.001,t+1);k.connect(kg);kg.connect(out);k.start(t);k.stop(t+1.1);
 try{scream21()}catch(e){}}
function rcStutter22(){if(!AC)return;const t=AC.currentTime;for(let i=0;i<9;i++){const o=AC.createOscillator(),g=AC.createGain();o.type='square';o.frequency.value=170+(i%3)*40;const s=t+i*.085;g.gain.setValueAtTime(.25,s);g.gain.setValueAtTime(0,s+.055);o.connect(g);g.connect(mg);o.start(s);o.stop(s+.06)}}
function rcScream22(){if(RC22.done)return;RC22.done=1;rcRadio22(false);
 /* el progreso se borra apenas empieza el susto (aunque cierren el juego a la fuerza) */
 const d=lgData22();lgWipe22(true);d.u.pajero=d.u.pajero||Date.now();d.pj=1;d.nuevo=1;lgSave22();try{setDiff(cfg.diff)}catch(e){}
 const us=CART22K.filter(k=>typeof CART22A!='undefined'&&CART22A[k]),ks=us.length>=2?us.slice().sort(()=>Math.random()-.5):CART22K.slice().sort(()=>Math.random()-.5),img=new Image(),img2=new Image();img.src=CART22[ks[0]+'_m'];img2.src=CART22[ks[1]+'_m'];
 const ov=document.createElement('div');ov.id='scr22';ov.style.cssText='position:fixed;inset:0;z-index:10070;background:#000;cursor:none';ov.innerHTML='<canvas style="width:100%;height:100%;display:block"></canvas>';document.body.appendChild(ov);
 const c=ov.firstChild,x=c.getContext('2d');c.width=Math.min(1280,innerWidth);c.height=Math.round(c.width*innerHeight/Math.max(1,innerWidth));
 /* susto 1 (0-2,4 s), silencio con susurro (2,4-3,3 s), susto 2 más cerca y más fuerte (3,3-4,9 s), cuelgue */
 rcScreamAudio22(2.5,1.25);setTimeout(()=>{try{rcWhisper22(1.8)}catch(e){}},2500);setTimeout(()=>{try{rcScreamAudio22(1.7,1.5);S.shk=14}catch(e){}},3300);const t0=performance.now();
 const draw=now=>{const t=(now-t0)/1000;if(t>=4.9){rcCrash22(c,x);return}requestAnimationFrame(draw);const W=c.width,H=c.height;
  x.globalCompositeOperation='source-over';x.globalAlpha=1;
  if(t>=2.4&&t<3.3){x.fillStyle='#000';x.fillRect(0,0,W,H);if(t>2.85){x.fillStyle='rgba(160,0,0,'+((t-2.85)*1.6).toFixed(2)+')';x.textAlign='center';x.font='bold '+(H*.06|0)+'px Georgia,serif';x.fillText('ella ya te vio',W/2,H/2)}return}
  const im=t<2.4?img:img2,u=t<2.4?t:(t-3.3)*1.7;x.fillStyle=(t*16|0)%2?'#000':'#2a0000';x.fillRect(0,0,W,H);
  if(im.complete&&im.naturalWidth){const iw=im.naturalWidth,ih=im.naturalHeight,jx=(Math.random()-.5)*W*.05,jy=(Math.random()-.5)*H*.05;
   if(iw/ih>.7){/* cartel del usuario (3:4, con el texto arriba): fondo cubriendo la pantalla y la imagen entera que se viene encima */
    const cs=Math.max(W/iw,H/ih)*1.08;x.globalAlpha=.32;x.drawImage(im,W/2-iw*cs/2+jx,H/2-ih*cs/2+jy,iw*cs,ih*cs);x.globalAlpha=1;
    x.fillStyle='rgba(90,0,0,.45)';x.fillRect(0,0,W,H);
    const z=t<2.4?1.02+eo21(t/.18)*.12+u*.55:1.5+u*.9,s=Math.min(W/iw,H/ih)*(z+Math.sin(t*60)*.03),fy=t<2.4?.5-Math.min(.06,u*.05):.44;
    x.save();x.translate(W/2+jx,H/2+jy);x.rotate((Math.random()-.5)*.08);x.drawImage(im,-iw*s/2,-ih*s*fy,iw*s,ih*s);
    x.globalAlpha=.4;x.globalCompositeOperation='lighter';x.drawImage(im,-iw*s/2+W*.012,-ih*s*fy,iw*s,ih*s);x.restore()}
   else{const s=Math.max(W/320,H/300)*(1.05+u*.45+Math.sin(t*60)*.04)*(t<2.4?1:1.35);
   x.save();x.translate(W/2+jx,H/2+jy);x.rotate((Math.random()-.5)*.1);x.drawImage(im,-160*s,-205*s,320*s,480*s);
   x.globalAlpha=.45;x.globalCompositeOperation='lighter';x.drawImage(im,-160*s+W*.012,-205*s,320*s,480*s);x.restore()}}
  x.globalAlpha=1;x.globalCompositeOperation='source-over';
  if(Math.random()<.3){x.fillStyle='rgba(255,0,0,.35)';x.fillRect(0,0,W,H)}
  if(Math.random()<.14){x.globalCompositeOperation='difference';x.fillStyle='#fff';x.fillRect(0,0,W,H);x.globalCompositeOperation='source-over'}
  for(let i=0;i<6;i++){const y=Math.random()*H,hh=4+Math.random()*30;try{x.drawImage(c,0,y,W,hh,(Math.random()-.5)*60,y,W,hh)}catch(e){}}};
 requestAnimationFrame(draw)}
function rcCrash22(c,x){const W=c.width,H=c.height;for(let i=0;i<50;i++){const y=Math.random()*H,hh=3+Math.random()*40;try{x.drawImage(c,0,y,W,hh,(Math.random()-.5)*160,y,W,hh)}catch(e){}}
 rcStutter22();
 setTimeout(()=>{x.fillStyle='#000';x.fillRect(0,0,W,H);x.fillStyle='#d8d8d8';x.textAlign='left';const fs=Math.max(13,H*.034|0);x.font=fs+'px Consolas,monospace';
  ['El Carnicero dejó de responder.','','ERROR 0xPAJ3R0: demasiado tiempo mirando a las monas chinas.','Se borró todo tu progreso: logros, notas y contadores.','Modo pajero activado: etiqueta "PAJERO" en línea y más dificultad.','','Cerrando el juego...'].forEach((s,i)=>x.fillText(s,W*.07,H*.28+i*fs*1.6))},650);
 setTimeout(rcKick22,4300)}
function rcKick22(){try{if(NET.role!='off')netReset()}catch(e){}
 if(RC22.noQuit){const o=$('scr22');if(o)o.remove();RC22.done=0;RC22.t=0;RC22.stage=0;rcLook22(0);try{$('menu').style.display='none';paused=false;try{document.exitPointerLock()}catch(e){}init();applyGfx()}catch(e){console.warn(e)}return}
 try{const A=window.Capacitor&&window.Capacitor.Plugins&&window.Capacitor.Plugins.App;if(A&&A.exitApp){A.exitApp();return}}catch(e){}
 try{window.close()}catch(e){}setTimeout(()=>{try{location.reload()}catch(e){}},400)}
/* (el cuarto ya no se construye al cargar: rcBuild22 corre al caer el cuadro, al entrar o al acercarse) */
