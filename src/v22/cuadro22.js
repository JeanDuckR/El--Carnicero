/* ===================== v22: susto de los cuadros (rehecho) y cuadro del gerente (entrada al rincón) =====================
   Susto: un demonio cerdo en 3D (cabeza con una cuchilla clavada, mandíbula que se abre, ojos encendidos) se dibuja
   una sola vez en texturas (sc22Prep, poco después del primer init) y el susto lo anima en 2D sobre #scr21: el cuadro
   maldito salta hacia ti, el demonio se te tira encima gritando, temblor, cortes de señal, destellos y un último salto
   que te traga. Sonido: golpe grave, chillido de cerdo grave y distorsionado, grito con formantes y pitido de oídos.
   Si las texturas no se pudieron preparar, usa la cara vieja de cuadros21.js.
   Cuadro del gerente (oficina, pared norte, el retrato 'G' de world18): se mira fijo como los otros cuadros
   ("Observar el cuadro de cerca"); después del susto se cae de la pared y deja un hueco con luz rosada:
   "Trepar por el hueco" lleva al rincón (rincon22.js). Se reinicia en cada partida.
   Va antes de logros22.js para que el logro "No debiste mirar" envuelva este scare21. */
const SC22={fr:null,red:null,N:640,busy:0,fail:0,t:0,g:null,nt:0};
/* ---------- texturas del demonio ---------- */
function sc22Skin(){const[c,x]=cv(512,512);let g=x.createLinearGradient(0,0,0,512);g.addColorStop(0,'#8e7e76');g.addColorStop(.6,'#6a5650');g.addColorStop(1,'#463632');x.fillStyle=g;x.fillRect(0,0,512,512);
 for(let i=0;i<6000;i++){x.fillStyle='rgba('+(Math.random()<.55?'40,8,8':'240,215,205')+','+(Math.random()*.09).toFixed(3)+')';const s=1+Math.random()*3;x.fillRect(Math.random()*512,Math.random()*512,s,s)}
 for(let i=0;i<16;i++){const px=Math.random()*512,py=Math.random()*512,r=20+Math.random()*70;g=x.createRadialGradient(px,py,0,px,py,r);g.addColorStop(0,Math.random()<.5?'rgba(70,20,40,.35)':'rgba(120,110,60,.22)');g.addColorStop(1,'rgba(0,0,0,0)');x.fillStyle=g;x.fillRect(px-r,py-r,r*2,r*2)}
 x.lineCap='round';for(let i=0;i<34;i++){let px=Math.random()*512,py=Math.random()*512,a=Math.random()*6.28;x.strokeStyle='rgba('+(40+Math.random()*30|0)+',4,30,'+(.45+Math.random()*.4).toFixed(2)+')';x.lineWidth=1.2+Math.random()*3;x.beginPath();x.moveTo(px,py);
  for(let j=0;j<12;j++){a+=(Math.random()-.5)*1.2;px+=Math.cos(a)*12;py+=Math.sin(a)*12;x.lineTo(px,py);if(Math.random()<.15){x.stroke();x.lineWidth*=.7;x.beginPath();x.moveTo(px,py)}}x.stroke()}
 for(let i=0;i<10;i++){const bx=Math.random()*512,by=Math.random()*420,r=6+Math.random()*26;x.fillStyle='rgba('+(60+Math.random()*30|0)+',0,0,.85)';x.beginPath();x.arc(bx,by,r,0,7);x.fill();
  for(let j=0;j<4;j++){const w=2+Math.random()*5,dx=bx-r+Math.random()*2*r,l=20+Math.random()*130;x.fillRect(dx-w/2,by,w,l);x.beginPath();x.arc(dx,by+l,w*.8,0,7);x.fill()}}
 /* costura de carnicero en la frente */
 x.strokeStyle='#1a0606';x.lineWidth=5;x.beginPath();x.moveTo(40,150);x.bezierCurveTo(170,100,320,200,470,120);x.stroke();x.lineWidth=3;
 for(let i=0;i<14;i++){const u=i/13,px=40+u*430,py=150-Math.sin(u*3.1)*22+u*-25;x.beginPath();x.moveTo(px-7,py-11);x.lineTo(px+7,py+11);x.stroke()}
 return c}
function sc22Snout(){const[c,x]=cv(256,256);const g=x.createRadialGradient(128,110,10,128,128,170);g.addColorStop(0,'#c27a76');g.addColorStop(1,'#5a2a28');x.fillStyle=g;x.fillRect(0,0,256,256);
 for(let i=0;i<2500;i++){x.fillStyle='rgba('+(Math.random()<.5?'30,0,0':'255,200,190')+','+(Math.random()*.1).toFixed(3)+')';x.fillRect(Math.random()*256,Math.random()*256,2,2)}
 x.fillStyle='rgba(80,0,0,.85)';for(let i=0;i<5;i++){const px=60+Math.random()*140;x.fillRect(px,150+Math.random()*30,3+Math.random()*5,40+Math.random()*80)}return c}
function sc22Throat(){const[c,x]=cv(128,128);const g=x.createRadialGradient(64,70,4,64,64,90);g.addColorStop(0,'#000');g.addColorStop(.5,'#2a0204');g.addColorStop(1,'#6a0a0c');x.fillStyle=g;x.fillRect(0,0,128,128);return c}
function sc22Glow(){const[c,x]=cv(64,64);const g=x.createRadialGradient(32,32,0,32,32,32);g.addColorStop(0,'rgba(255,255,240,1)');g.addColorStop(.12,'rgba(255,120,80,.95)');g.addColorStop(.4,'rgba(220,20,10,.45)');g.addColorStop(1,'rgba(120,0,0,0)');x.fillStyle=g;x.fillRect(0,0,64,64);return c}
/* caja con bordes redondeados y bultos (mismo desplazamiento en vértices repetidos para que no se abra) */
function sc22Box(w,h,d,r,s,j){const g=new THREE.BoxGeometry(w,h,d,s,s,s),p=g.attributes.position,v=new THREE.Vector3(),q=new THREE.Vector3(),hw=w/2-r,hh=h/2-r,hd=d/2-r;
 for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i);q.set(Math.max(-hw,Math.min(hw,v.x)),Math.max(-hh,Math.min(hh,v.y)),Math.max(-hd,Math.min(hd,v.z)));v.sub(q);const l=v.length();if(l>1e-6)v.multiplyScalar(r/l);v.add(q);
  if(j){const n=Math.sin(v.x*12.99+v.y*78.23+v.z*37.72)*43758.55;v.multiplyScalar(1+(n-Math.floor(n)-.5)*j)}p.setXYZ(i,v.x,v.y,v.z)}
 g.computeVertexNormals();return g}
function sc22Build(){const sc=new THREE.Scene(),cam=new THREE.PerspectiveCamera(40,1,.1,30);cam.position.set(0,-.34,3.05);cam.lookAt(0,-.16,0);
 const T=c=>new THREE.CanvasTexture(c),M=o=>new THREE.MeshStandardMaterial(o),sk=T(sc22Skin()),gl=T(sc22Glow());
 const skM=M({map:sk,bumpMap:sk,bumpScale:.04,roughness:.78}),dk=M({color:0x050101,roughness:1}),snM=M({map:T(sc22Snout()),roughness:.26}),thM=M({color:0xd6c99a,roughness:.42}),
  blM=M({color:0x520000,roughness:.12,metalness:.15}),tgM=M({color:0x7a1820,roughness:.3}),clM=M({color:0x1c2838,roughness:.95}),stM=M({color:0xa0a6ae,metalness:.85,roughness:.26}),wdM=M({color:0x3a2418,roughness:.85}),
  thr=new THREE.MeshBasicMaterial({map:T(sc22Throat())}),eyM=new THREE.MeshBasicMaterial({color:0xfff2e6});
 const head=new THREE.Group();sc.add(head);
 const A=(geo,m,x,y,z,par)=>{const o=new THREE.Mesh(geo,m);o.position.set(x,y,z);(par||head).add(o);return o},B=(w,h,d,m,x,y,z,par)=>A(new THREE.BoxGeometry(w,h,d),m,x,y,z,par);
 A(sc22Box(1.22,.82,1.02,.1,6,.05),skM,0,.15,0);                                /* cráneo */
 const br=A(sc22Box(1.26,.16,.24,.05,3,.06),skM,0,.335,.45);br.rotation.x=-.2;    /* ceño */
 A(new THREE.BoxGeometry(1.0,.56,.7),thr,0,-.42,.05);                            /* garganta */
 const glow=[];
 for(const s of[-1,1]){const so=B(.29,.21,.07,dk,s*.27,.17,.5);so.rotation.z=s*.3;   /* cuencas */
  A(new THREE.SphereGeometry(.033,10,8),eyM,s*.27,.165,.54);
  for(const[sz,op]of[[.5,.9],[.13,1]]){const sp=new THREE.Sprite(new THREE.SpriteMaterial({map:gl,blending:THREE.AdditiveBlending,depthWrite:false,transparent:true,opacity:op}));sp.position.set(s*.27,.165,.57);sp.scale.setScalar(sz);sp.userData.s=sz;head.add(sp);glow.push(sp)}
  B(.024,.34,.02,blM,s*.25,-.02,.506);B(.016,.24,.02,blM,s*.32,.01,.506);          /* lágrimas de sangre */
  const ear=A(new THREE.ConeGeometry(.21,.52,4),skM,s*.47,.63,-.05);ear.rotation.set(0,Math.PI/4,-s*.55);if(s>0){ear.scale.set(1,.62,1);ear.rotation.z-=.25}
 }
 A(sc22Box(.54,.38,.2,.07,3,.06),skM,0,-.07,.52);A(sc22Box(.48,.32,.3,.06,3,.08),snM,0,-.07,.62);   /* hocico */
 for(const s of[-1,1])B(.09,.14,.02,dk,s*.1,-.08,.776);
 const tooth=(x,y,z,h,dn,par)=>{const t=A(new THREE.ConeGeometry(.034+h*.08,h,4),thM,x,y,z,par);t.rotation.set(dn?Math.PI:0,Math.PI/4,(Math.random()-.5)*.3);return t};
 for(let i=0;i<10;i++){if(i==6)continue;const x=-.4+i*.089,h=.1+Math.random()*.09;tooth(x,-.25-h/2,.47,h,1)}   /* dientes de arriba */
 const jaw=new THREE.Group();jaw.position.set(0,-.4,-.4);head.add(jaw);           /* mandíbula: gira hacia abajo */
 A(sc22Box(1.1,.27,.95,.07,4,.05),skM,0,-.14,.4,jaw);
 for(let i=0;i<9;i++){const x=-.36+i*.09,h=.09+Math.random()*.07;tooth(x,.03+h/2,.82,h,0,jaw)}
 for(const s of[-1,1]){const tk=A(new THREE.ConeGeometry(.05,.3,5),thM,s*.45,.1,.8,jaw);tk.rotation.z=-s*.28}
 B(.5,.07,.6,tgM,0,.03,.32,jaw);
 for(let i=0;i<5;i++){const x=-.35+Math.random()*.7,l=.12+Math.random()*.3;B(.02+Math.random()*.02,l,.02,blM,x,-.27-l/2,.85,jaw)}
 {const cl=new THREE.Group();cl.position.set(.2,.57,.05);cl.rotation.set(0,.35,-.45);head.add(cl);   /* cuchilla clavada */
  B(.026,.32,.56,stM,0,.11,0,cl);B(.028,.09,.56,blM,0,.0,0,cl);const hd=A(new THREE.CylinderGeometry(.032,.034,.32,8),wdM,0,.19,-.42,cl);hd.rotation.x=Math.PI/2}
 A(new THREE.CylinderGeometry(.34,.44,.42,10),skM,0,-.66,-.18);                  /* cuello y overol */
 A(sc22Box(1.95,1.0,.95,.12,3,0),clM,0,-1.33,-.25);
 for(const s of[-1,1])B(.13,.95,.03,dk,s*.36,-1.22,.24);
 for(let i=0;i<7;i++)B(.05+Math.random()*.12,.05+Math.random()*.2,.02,blM,(Math.random()-.5)*1.4,-1.0-Math.random()*.5,.25);
 sc.add(new THREE.AmbientLight(0x0c0606,.35));
 const kl=new THREE.PointLight(0xff3a1a,1.25,9,2);kl.position.set(-.55,-1.45,1.6);sc.add(kl);     /* luz roja de abajo, de costado */
 const tp=new THREE.DirectionalLight(0xc8d6ff,.6);tp.position.set(.35,3,1.3);sc.add(tp);             /* luz fría de arriba: deja ver la piel */
 const rim=new THREE.DirectionalLight(0xa8c0ff,1.5);rim.position.set(.7,2.6,-2.6);sc.add(rim);       /* contraluces frías */
 const rim2=new THREE.DirectionalLight(0x8090c0,.7);rim2.position.set(-1.2,1.2,-2);sc.add(rim2);
 const fl=new THREE.DirectionalLight(0xffe0d0,.12);fl.position.set(.5,.3,3);sc.add(fl);
 const el=new THREE.PointLight(0xff2010,1.0,1.3,2);el.position.set(0,.17,.8);sc.add(el);            /* ojos */
 return{scene:sc,cam,head,jaw,glow}}
/* se dibuja una vez: 4 poses (boca cerrada, abriéndose, gritando x2) y una copia roja */
/* Se dibuja en etapas (una pose por vez, separadas ~180 ms y en ratos libres) para no congelar el juego: antes eran 4 renders de 640 px con
   lectura de píxeles de golpe, y en un celular se notaba como un tirón fuerte a los pocos segundos de empezar. sc22Prep(1) lo termina ya. */
function* sc22Gen(){let rt=null,b=null;const cc=new THREE.Color();
 try{try{loadSmp()}catch(e){}
  const N=SC22.N;b=sc22Build();yield;
  rt=new THREE.WebGLRenderTarget(N,N);const buf=new Uint8Array(N*N*4),out=[];
  for(const[j,rx,ry,rz]of[[.16,.03,0,0],[.4,-.05,.03,.02],[.66,-.12,-.04,.05],[.6,-.09,.07,-.07]]){b.jaw.rotation.x=j;b.head.rotation.set(rx,ry,rz);for(const s of b.glow)s.scale.setScalar(s.userData.s*(1+j*.6));
   R.getClearColor(cc);const ca=R.getClearAlpha();R.setClearColor(0x000000,1);R.setRenderTarget(rt);R.clear();R.render(b.scene,b.cam);R.readRenderTargetPixels(rt,0,0,N,N,buf);R.setRenderTarget(null);R.setClearColor(cc,ca);
   const[c,x]=cv(N,N),id=x.createImageData(N,N);for(let y=0;y<N;y++)id.data.set(buf.subarray((N-1-y)*N*4,(N-y)*N*4),y*N*4);x.putImageData(id,0,0);out.push(c);yield}
  const[rc,rx]=cv(N,N);rx.drawImage(out[2],0,0);rx.globalCompositeOperation='multiply';rx.fillStyle='rgb(255,30,20)';rx.fillRect(0,0,N,N);
  SC22.fr=out;SC22.red=rc}
 catch(e){console.warn(e);SC22.fail=1}
 finally{try{R.setRenderTarget(null)}catch(e){}
  if(rt)rt.dispose();if(b)b.scene.traverse(o=>{if(o.geometry)o.geometry.dispose();if(o.material){if(o.material.map)o.material.map.dispose();o.material.dispose()}});SC22.busy=0;SC22.g=null}}
function sc22Prep(now){if(SC22.fr||SC22.fail)return;if(!SC22.g){SC22.busy=1;SC22.g=sc22Gen()}
 if(now){while(SC22.g&&!SC22.g.next().done);return}
 if(SC22.nt)return;const step=()=>{SC22.nt=0;if(!SC22.g)return;if(!SC22.g.next().done)SC22.nt=setTimeout(()=>{SC22.nt=0;if(window.requestIdleCallback)requestIdleCallback(step,{timeout:400});else step()},180)};SC22.nt=1;step()}
/* ---------- sonido ---------- */
function sc22Dist(k){const n=1024,c=new Float32Array(n);for(let i=0;i<n;i++){const x=i/(n-1)*2-1;c[i]=(1+k)*x/(1+k*Math.abs(x))}return c}
function sc22Scream(){if(!ac())return;try{loadSmp()}catch(e){}const t=AC.currentTime,out=AC.createGain(),cp=AC.createDynamicsCompressor();
 cp.threshold.value=-20;cp.knee.value=6;cp.ratio.value=10;cp.attack.value=.002;cp.release.value=.2;out.connect(cp);cp.connect(bs.sfx);
 out.gain.setValueAtTime(0,t);out.gain.linearRampToValueAtTime(1,t+.012);out.gain.setValueAtTime(1,t+1.2);out.gain.exponentialRampToValueAtTime(.001,t+1.7);
 const ws=AC.createWaveShaper();ws.curve=sc22Dist(28);ws.oversample='2x';const pre=AC.createGain();pre.gain.value=.75;pre.connect(ws);ws.connect(out);const nz=noise();
 {const o=AC.createOscillator(),g=AC.createGain();o.type='sine';o.frequency.setValueAtTime(95,t);o.frequency.exponentialRampToValueAtTime(26,t+.6);g.gain.setValueAtTime(1.1,t);g.gain.exponentialRampToValueAtTime(.001,t+.7);o.connect(g);g.connect(out);o.start(t);o.stop(t+.75)}
 {const n=AC.createBufferSource();n.buffer=nz;const f=AC.createBiquadFilter();f.type='lowpass';f.frequency.setValueAtTime(7000,t);f.frequency.exponentialRampToValueAtTime(250,t+.3);const g=AC.createGain();g.gain.setValueAtTime(.9,t);g.gain.exponentialRampToValueAtTime(.001,t+.35);n.connect(f);f.connect(g);g.connect(pre);n.start(t);n.stop(t+.4)}
 const b=SB&&SB.squeal;if(b)for(const[r,dl,v]of[[.58,.03,.8],[.67,.06,.6],[.5,.1,.5]]){const s=AC.createBufferSource(),g=AC.createGain();s.buffer=b;s.playbackRate.setValueAtTime(r*1.3,t+dl);s.playbackRate.exponentialRampToValueAtTime(r,t+dl+.9);g.gain.value=v;s.connect(g);g.connect(pre);s.start(t+dl);s.stop(t+1.55)}
 const bus=AC.createGain();bus.gain.value=.5;bus.connect(pre);
 const fl=[[730,6,1],[1090,8,.7],[2440,10,.35]].map(([f,q,v])=>{const bq=AC.createBiquadFilter();bq.type='bandpass';bq.frequency.setValueAtTime(f*.85,t);bq.frequency.linearRampToValueAtTime(f*1.08,t+.25);bq.frequency.linearRampToValueAtTime(f,t+1.2);bq.Q.value=q;const gg=AC.createGain();gg.gain.value=v*3;bq.connect(gg);gg.connect(bus);return bq});
 for(const[f0,dt]of[[290,0],[295,7],[440,-5],[580,3]]){const o=AC.createOscillator(),lf=AC.createOscillator(),lg=AC.createGain();o.type='sawtooth';o.detune.value=dt;o.frequency.setValueAtTime(f0*.7,t);o.frequency.exponentialRampToValueAtTime(f0*1.25,t+.14);o.frequency.exponentialRampToValueAtTime(f0,t+.5);o.frequency.linearRampToValueAtTime(f0*.82,t+1.4);
  lf.frequency.value=6+Math.random()*3;lg.gain.value=f0*.045;lf.connect(lg);lg.connect(o.frequency);fl.forEach(bq=>o.connect(bq));o.start(t+.02);o.stop(t+1.5);lf.start(t);lf.stop(t+1.5)}
 {const n=AC.createBufferSource();n.buffer=nz;n.loop=true;const f=AC.createBiquadFilter();f.type='bandpass';f.Q.value=1.2;f.frequency.setValueAtTime(1500,t);f.frequency.exponentialRampToValueAtTime(3600,t+.3);f.frequency.exponentialRampToValueAtTime(2000,t+1.3);const g=AC.createGain();g.gain.value=.45;n.connect(f);f.connect(g);g.connect(pre);n.start(t);n.stop(t+1.5)}
 {const o=AC.createOscillator(),g=AC.createGain();o.type='sine';o.frequency.value=3600;g.gain.setValueAtTime(0,t+1.1);g.gain.linearRampToValueAtTime(.05,t+1.5);g.gain.exponentialRampToValueAtTime(.0005,t+4.2);o.connect(g);g.connect(bs.sfx);o.start(t+1.1);o.stop(t+4.3)}}
/* ---------- dibujo del susto (t en segundos, 1,75 s en total) ---------- */
function sc22Draw(c,t,p){const k=c.getContext('2d'),W=c.width,H=c.height,F=SC22.fr,N=SC22.N;k.globalCompositeOperation='source-over';k.globalAlpha=1;
 k.fillStyle='#000';k.fillRect(0,0,W,H);const pul=.5+.5*Math.sin(t*38);
 let g=k.createRadialGradient(W/2,H/2,H*.1,W/2,H/2,Math.max(W,H)*.7);g.addColorStop(0,'rgba(130,0,0,'+(.3+.25*pul).toFixed(2)+')');g.addColorStop(1,'rgba(0,0,0,0)');k.fillStyle=g;k.fillRect(0,0,W,H);
 if(t<.09){/* el cuadro maldito salta hacia ti */const im=p&&(p.c1||p.c0);if(im){const s=H/320*(.75+t/.09*1.7),r=(Math.random()-.5)*.06;k.save();k.translate(W/2,H/2);k.rotate(r);k.drawImage(im,-128*s,-160*s,256*s,320*s);k.restore()}
  k.fillStyle='rgba(255,230,220,'+((1-t/.09)*.45).toFixed(2)+')';k.fillRect(0,0,W,H);return}
 const sh=t<1.25?Math.max(.18,1-(t-.09)/1.15):0;let fi=t<.15?0:t<.21?1:(t*22|0)%2?2:3;if(t>1.25)fi=2;
 const z=t<.24?.55+eo21((t-.09)/.15)*.82:t<1.25?1.37+(t-.24)*.2+Math.sin(t*90)*.015:1.57+eo21((t-1.25)/.2)*2.8;
 const s=H/N*z*1.1,jx=(Math.random()*2-1)*W*.035*sh,jy=(Math.random()*2-1)*H*.035*sh;
 k.save();k.translate(W/2+jx,H*.5+jy);k.rotate((Math.random()-.5)*.1*sh);k.drawImage(F[fi],-N*s/2,-N*s*.5,N*s,N*s);
 if(fi>=2&&SC22.red){k.globalCompositeOperation='lighter';k.globalAlpha=.5;k.drawImage(SC22.red,-N*s/2+W*.013*(1+sh),-N*s*.5,N*s,N*s);k.globalAlpha=.25;k.drawImage(F[fi],-N*s/2-W*.011*(1+sh),-N*s*.5+3,N*s,N*s)}
 k.restore();k.globalAlpha=1;k.globalCompositeOperation='source-over';
 if(t>.2&&t<1.3){const n=2+(Math.random()*5|0);for(let i=0;i<n;i++){const y=Math.random()*H,hh=3+Math.random()*H*.07;try{k.drawImage(c,0,y,W,hh,(Math.random()*2-1)*W*.06,y,W,hh)}catch(e){}}}
 if(t<.14){k.fillStyle='rgba(255,240,230,.8)';k.fillRect(0,0,W,H)}else if(t<1.25&&Math.random()<.12){k.fillStyle='rgba(200,0,0,.35)';k.fillRect(0,0,W,H)}
 if(t>.25&&t<1.2&&Math.random()<.06){k.globalCompositeOperation='difference';k.fillStyle='#fff';k.fillRect(0,0,W,H);k.globalCompositeOperation='source-over'}
 k.fillStyle='rgba(0,0,0,.28)';for(let y=(t*400|0)%4;y<H;y+=4)k.fillRect(0,y,W,1);
 if(t>1.3){k.fillStyle='rgba(0,0,0,'+Math.min(1,(t-1.3)/.18).toFixed(2)+')';k.fillRect(0,0,W,H)}
 if(t>1.48){const a=Math.max(0,1-(t-1.48)/.27);k.fillStyle='rgba(255,40,20,'+a.toFixed(2)+')';for(const sx of[-1,1]){k.beginPath();k.arc(W/2+sx*H*.11,H*.43,H*.012,0,7);k.fill()}}}
/* ---------- el susto nuevo (reemplaza el de cuadros21; logros22 lo envuelve) ---------- */
scare21=function(p){if(p.used||SCR21.on||MG21.on)return;p.used=1;if(!p.c1)p.c1=ptex21(p.k,p.seed,true);
 const after=()=>{p.tex.image=p.c1;p.tex.needsUpdate=true;p.mat.emissive.setRGB(.06,.01,.01);if(p.gp22)gpOpen22()};
 if(cfg.scare21===false){after();snd(70,.6,.05);say(p.gp22?'El cuadro se suelta de la pared y cae.':'Los ojos del cuadro ahora te siguen a todas partes.',260);return}
 if(!SC22.fr)sc22Prep(1);const old=!SC22.fr;
 SCR21.on=true;SCR21.t0=performance.now();const d=$('scr21'),c=d.querySelector('canvas'),w=Math.min(innerWidth,1280);c.width=w;c.height=Math.max(1,Math.round(w*innerHeight/innerWidth));SCR21.cv=c;d.style.display='block';
 if(old)SCR21.face=scrFace21();if(NET.role!='off')S.inv=Math.max(S.inv||0,120);
 try{old?scream21():sc22Scream()}catch(e){console.warn(e)}try{navigator.vibrate&&navigator.vibrate([120,30,90,30,200,60,320])}catch(e){}
 const D=old?1.3:1.75,tick=()=>{if(!SCR21.on)return;const t=(performance.now()-SCR21.t0)/1000;
  if(t>=D){SCR21.on=false;d.style.display='none';after();S.shk=Math.max(S.shk||0,12);if(!p.gp22)say('El cuadro ya no es el mismo...',220);return}
  try{old?scrDraw21():sc22Draw(c,t,p)}catch(e){console.warn(e)}requestAnimationFrame(tick)};requestAnimationFrame(tick)};
/* ---------- cuadro del gerente: se cae y deja el hueco al rincón ---------- */
const GP22={p:null,x:86,z:.5,open:0,fall:0,t0:0,hole:null,deb:null,old:null};
function gpCurse22(c0){const[c,x]=cv(256,320);x.drawImage(c0,0,0);x.globalCompositeOperation='multiply';x.fillStyle='#b05048';x.fillRect(0,0,256,320);x.globalCompositeOperation='source-over';
 const cx=128,cy=128;for(const s of[-1,1]){const ex=cx+s*24,ey=cy-14;x.fillStyle='#000';x.beginPath();x.ellipse(ex,ey,12,14,s*.3,0,7);x.fill();
  const g=x.createRadialGradient(ex,ey,0,ex,ey,9);g.addColorStop(0,'#fff');g.addColorStop(.35,'#ff2a10');g.addColorStop(1,'rgba(255,0,0,0)');x.fillStyle=g;x.beginPath();x.arc(ex,ey,9,0,7);x.fill();
  x.fillStyle='#5a0000';x.fillRect(ex-2,ey+10,4,40+Math.random()*50)}
 x.fillStyle='#080202';x.beginPath();x.ellipse(cx,cy+48,26,10,0,0,7);x.fill();x.fillStyle='#d8cca0';for(let i=0;i<7;i++){const tx=cx-21+i*7;x.beginPath();x.moveTo(tx,cy+41);x.lineTo(tx+5,cy+41);x.lineTo(tx+2.5,cy+48);x.fill()}
 x.strokeStyle='rgba(20,0,0,.7)';x.lineWidth=2;for(let i=0;i<9;i++){x.beginPath();const sx=20+Math.random()*216,sy=20+Math.random()*280;x.moveTo(sx,sy);x.lineTo(sx+(Math.random()-.5)*60,sy+Math.random()*50);x.stroke()}return c}
function gpHoleTex22(){const[c,x]=cv(256,320),cx=128,cy=160,pts=[];
 for(let i=0;i<40;i++){const a=i/40*6.283,ca=Math.cos(a),sa=Math.sin(a),m=1/Math.max(Math.abs(ca)/108,Math.abs(sa)/138);pts.push([cx+ca*m*(.82+Math.random()*.16),cy+sa*m*(.82+Math.random()*.16)])}
 const path=()=>{x.beginPath();pts.forEach(([px,py],i)=>i?x.lineTo(px,py):x.moveTo(px,py));x.closePath()};
 x.save();path();x.clip();let g=x.createRadialGradient(cx,cy-4,3,cx,cy,150);g.addColorStop(0,'#ffb0e6');g.addColorStop(.14,'#c03a90');g.addColorStop(.4,'#3a0c2a');g.addColorStop(1,'#040103');x.fillStyle=g;x.fillRect(0,0,256,320);
 x.strokeStyle='rgba(255,150,220,.22)';x.lineWidth=2;const ix=cx-30,iy=cy-36,iw=60,ih=72;x.strokeRect(ix,iy,iw,ih);for(const[a,b,e,f]of[[0,0,ix,iy],[256,0,ix+iw,iy],[0,320,ix,iy+ih],[256,320,ix+iw,iy+ih]]){x.beginPath();x.moveTo(a,b);x.lineTo(e,f);x.stroke()}
 x.restore();path();x.strokeStyle='#b8ae9c';x.lineWidth=7;x.stroke();x.strokeStyle='rgba(50,34,24,.9)';x.lineWidth=2.5;x.stroke();return c}
function gpBuild22(){if(GP22.p||typeof W18=='undefined')return;const pp=(W18.PAINT||[]).find(q=>q[3]=='G');if(!pp)return;const x=GP22.x=pp[0],z=GP22.z=pp[1];let c0=null;
 V18.g.children.forEach(o=>{const pr=o.isMesh&&o.geometry&&o.geometry.parameters;if(pr&&pr.width==.8&&pr.height==1&&Math.abs(o.position.x-x)<.05&&Math.abs(o.position.z-z)<.06){o.visible=false;GP22.old=o;c0=o.material.map&&o.material.map.image}});
 if(!c0)c0=painting18('G');
 const fm=new THREE.MeshStandardMaterial({color:0x4a3418,metalness:.55,roughness:.45}),W=.78,Hh=.98,fw=.07,tex=new THREE.CanvasTexture(c0),mat=new THREE.MeshStandardMaterial({map:tex,roughness:.75,emissiveMap:tex,emissive:0x000000});
 const fg=mergeGeos([new THREE.BoxGeometry(W+fw*2,fw,.05).translate(0,Hh/2+fw/2,0),new THREE.BoxGeometry(W+fw*2,fw,.05).translate(0,-Hh/2-fw/2,0),new THREE.BoxGeometry(fw,Hh,.05).translate(-W/2-fw/2,0,0),new THREE.BoxGeometry(fw,Hh,.05).translate(W/2+fw/2,0,0)]);
 const g=new THREE.Group(),pl=new THREE.Mesh(new THREE.PlaneGeometry(W,Hh),mat);g.add(new THREE.Mesh(fg,fm));pl.position.z=.006;g.add(pl);g.userData.dyn=1;scene.add(g);
 const p={x,z,nx:0,nz:1,k:0,seed:977,c0,c1:gpCurse22(c0),tex,mat,g,gz:0,used:0,gp22:1,ri:-1};GP22.p=p;PNT21.push(p);
 const hm=new THREE.MeshBasicMaterial({map:new THREE.CanvasTexture(gpHoleTex22()),transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2});
 const ho=GP22.hole=new THREE.Group();const hp=new THREE.Mesh(new THREE.PlaneGeometry(.84,1.06),hm);ho.add(hp);
 const[gc,gx]=cv(64,64),gg=gx.createRadialGradient(32,32,4,32,32,32);gg.addColorStop(0,'rgba(255,90,200,.55)');gg.addColorStop(1,'rgba(255,60,180,0)');gx.fillStyle=gg;gx.fillRect(0,0,64,64);
 const halo=new THREE.Mesh(new THREE.PlaneGeometry(1.9,2.1),new THREE.MeshBasicMaterial({map:new THREE.CanvasTexture(gc),transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,polygonOffset:true,polygonOffsetFactor:-1}));halo.position.z=-.002;ho.add(halo);
 ho.position.set(x,1.72,z+.008);ho.visible=false;scene.add(ho);
 const dm=new THREE.MeshStandardMaterial({color:0xb4ab98,roughness:1}),deb=GP22.deb=new THREE.Group();
 for(let i=0;i<9;i++){const s=.04+Math.random()*.09,b=new THREE.Mesh(new THREE.BoxGeometry(s,s*.6,s*1.2),dm);b.position.set(x+(Math.random()-.5)*1.1,s*.3,z+.15+Math.random()*.5);b.rotation.set(Math.random(),Math.random()*3,Math.random());deb.add(b)}
 deb.visible=false;scene.add(deb)}
/* en Fácil y Normal el retrato del gerente es un cuadro cualquiera: sin mirada fija, sin susto especial y sin hueco */
function gpSet22(on){const p=GP22.p;
 if(on){if(!p)gpBuild22();else{if(PNT21.indexOf(p)<0)PNT21.push(p);p.g.visible=true;if(GP22.old)GP22.old.visible=false}gpReset22()}
 else if(p){const i=PNT21.indexOf(p);if(i>=0)PNT21.splice(i,1);p.g.visible=false;GP22.hole.visible=false;GP22.deb.visible=false;GP22.open=0;GP22.fall=0;if(GP22.old)GP22.old.visible=true}}
function gpReset22(){const p=GP22.p;if(!p)return;GP22.open=0;GP22.fall=0;p.g.position.set(GP22.x,1.72,GP22.z+.03);p.g.rotation.set(0,0,0);GP22.hole.visible=false;GP22.deb.visible=false}
function gpOpen22(){if(!GP22.p||GP22.open)return;GP22.open=1;GP22.fall=0;GP22.t0=performance.now();GP22.hole.visible=true;try{rcBuild22()}catch(e){console.warn(e)}
 setTimeout(()=>{try{snd(60,.5,.12);snd(140,.25,.05);if(AC){const t=AC.currentTime,n=AC.createBufferSource(),f=AC.createBiquadFilter(),g=AC.createGain();n.buffer=noise();f.type='lowpass';f.frequency.value=900;g.gain.setValueAtTime(.35,t);g.gain.exponentialRampToValueAtTime(.001,t+.6);n.connect(f);f.connect(g);g.connect(bs.sfx);n.start(t);n.stop(t+.65)}GP22.deb.visible=true;S.shk=Math.max(S.shk||0,5)}catch(e){}},520);
 say('El cuadro se cae... detrás hay un hueco con una luz rosada.',320)}
/* caída: se despega por arriba, cae y queda apoyado contra la pared, debajo del hueco */
function gpFrame22(){const p=GP22.p;if(!p||!GP22.open||GP22.fall>=1)return;const u=Math.min(1,(performance.now()-GP22.t0)/700);GP22.fall=u;const g=p.g,z0=GP22.z;
 if(u<.3){const a=sm21(0,.3,u);g.rotation.x=.38*a;g.position.set(GP22.x,1.72-.06*a,z0+.03+.12*a)}
 else{const a=eo21((u-.3)/.55),b=u>.85?Math.sin((u-.85)/.15*Math.PI)*.04:0;g.rotation.x=.38+(-.27-.38)*a;g.position.set(GP22.x,1.66+(.54-1.66)*a+b,z0+.15+(.17-.15)*a)}}
const _v15f22g=v15frame;v15frame=function(){_v15f22g();try{gpFrame22()}catch(e){console.warn(e)}};
const _ni22g=nearInter;nearInter=function(){if(S&&S.st=='play'&&GP22.open&&GP22.fall>=1&&typeof rcEnter22=='function'&&Math.hypot(S.x-GP22.x,S.z-(GP22.z+.7))<1.3)
 return{x:GP22.x,z:GP22.z+.5,r:1.3,l:'Trepar por el hueco',f:()=>{snd(200,.15,.05);rcEnter22()}};return _ni22g()};
const _init22g=init;init=function(){_init22g();try{gpSet22(rcOk22())}catch(e){console.warn(e)}
 if(!SC22.fr&&!SC22.fail&&!SC22.t)SC22.t=setTimeout(()=>{const go=()=>{SC22.t=0;sc22Prep()};if(window.requestIdleCallback)requestIdleCallback(go,{timeout:2500});else go()},2500)};
