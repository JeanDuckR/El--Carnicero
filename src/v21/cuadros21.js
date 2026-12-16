/* ===================== v21: cuadros grotescos (si miras uno fijo y lo observas de cerca, salta un susto) ===================== */
if(cfg.scare21==null)cfg.scare21=true;DEF.scare21=true;OPT.snd.push(['scare21','Sustos de los cuadros','c']);
function mb21(a){return function(){a|=0;a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
/* pinturas al óleo hechas a mano en un canvas: 5 retratos distintos y su versión "después del susto" */
function ptex21(k,seed,after){const R=mb21(seed*7+(after?3:0)),[c,x]=cv(256,320),rr=(a,b)=>a+R()*(b-a);
 const E=(cx,cy,rx,ry,col)=>{x.fillStyle=col;x.beginPath();x.ellipse(cx,cy,rx,ry,0,0,7);x.fill()};
 const drip=(px,py,len,w,col)=>{x.fillStyle=col;x.fillRect(px-w/2,py,w,len);x.beginPath();x.arc(px,py+len,w*.7,0,7);x.fill()};
 const pal=[['#3a2a1c','#0c0806'],['#1c2a22','#060a08'],['#2a1c26','#0a0608'],['#1e2230','#06070c'],['#30281a','#0a0806']][k];
 let g=x.createRadialGradient(128,130,10,128,160,230);g.addColorStop(0,pal[0]);g.addColorStop(1,pal[1]);x.fillStyle=g;x.fillRect(0,0,256,320);noiseL(x,0,0,256,320,700,.07,'0,0,0','255,235,210');
 if(k==0){/* el dueño: cerdo de traje con los ojos tachados */
  x.fillStyle='#120f0d';x.beginPath();x.moveTo(30,320);x.lineTo(56,238);x.quadraticCurveTo(128,204,200,238);x.lineTo(226,320);x.fill();
  x.fillStyle='#cfc6b4';x.beginPath();x.moveTo(108,226);x.lineTo(128,284);x.lineTo(148,226);x.fill();x.fillStyle='#5a0c08';x.beginPath();x.moveTo(122,234);x.lineTo(134,234);x.lineTo(139,300);x.lineTo(128,314);x.lineTo(117,300);x.fill();
  for(const s of[-1,1]){x.fillStyle='#a86060';x.beginPath();x.moveTo(128+s*34,86);x.lineTo(128+s*66,52);x.lineTo(128+s*62,104);x.fill()}
  g=x.createRadialGradient(118,120,8,128,140,80);g.addColorStop(0,'#e0a4a0');g.addColorStop(1,'#6a2e2c');E(128,142,62,72,g);E(128,174,27,19,'#e6aca8');E(117,174,5,8,'#2a0a0a');E(139,174,5,8,'#2a0a0a');
  x.strokeStyle='#3a1010';x.lineWidth=2;x.beginPath();x.moveTo(104,200);x.quadraticCurveTo(128,after?224:208,152,200);x.stroke();
  for(const s of[-1,1]){const ex=128+s*26,ey=128;if(after){E(ex,ey,10,8,'#000');const eg=x.createRadialGradient(ex,ey,0,ex,ey,12);eg.addColorStop(0,'#fff');eg.addColorStop(.35,'#ff2010');eg.addColorStop(1,'rgba(255,0,0,0)');x.fillStyle=eg;x.beginPath();x.arc(ex,ey,12,0,7);x.fill();drip(ex,ey+8,rr(40,90),3,'#6a0606')}
   else{E(ex,ey,9,7,'#140808');x.strokeStyle='#e8e0d0';x.lineWidth=2;for(let i=0;i<6;i++){x.beginPath();x.moveTo(ex-14+rr(-3,3),ey-10+i*4);x.lineTo(ex+14+rr(-3,3),ey-12+i*4+rr(-2,2));x.stroke()}}}}
 else if(k==1){/* la matriarca: cara derretida con cuatro ojos */
  x.fillStyle='#0e0c10';x.beginPath();x.moveTo(36,320);x.quadraticCurveTo(50,230,128,226);x.quadraticCurveTo(206,230,220,320);x.fill();x.fillStyle='#d8d2c4';for(let i=0;i<9;i++){x.beginPath();x.arc(84+i*11,232+Math.sin(i)*3,7,0,7);x.fill()}
  g=x.createLinearGradient(0,60,0,220);g.addColorStop(0,'#e4dccc');g.addColorStop(1,'#8a8070');E(128,140,48,82,g);for(let i=0;i<8;i++)drip(92+i*10+rr(-3,3),196+rr(-6,6),rr(14,60),rr(5,9),'#a49a88');
  x.fillStyle='#3a2a20';x.beginPath();x.ellipse(128,72,56,34,0,Math.PI,0);x.fill();
  for(const row of[0,1])for(const s of[-1,1]){const ex=128+s*(18+row*4),ey=112+row*26;E(ex,ey,8,5,after?'#000':'#e8e2d8');if(!after)E(ex,ey,3.4,3.4,'#2a1a10')}
  if(after){E(128,192,16,24,'#050303');drip(128,212,rr(30,60),5,'#4a0404')}else{x.strokeStyle='#6a3030';x.lineWidth=2;x.beginPath();x.moveTo(114,184);x.lineTo(142,184);x.stroke()}}
 else if(k==2){/* el niño: sonrisa cosida */
  x.save();x.beginPath();x.moveTo(52,320);x.lineTo(70,250);x.quadraticCurveTo(128,226,186,250);x.lineTo(204,320);x.clip();for(let y=226;y<320;y+=14){x.fillStyle=((y/14)|0)%2?'#6a1612':'#cfc6b6';x.fillRect(40,y,180,14)}x.restore();
  g=x.createRadialGradient(120,140,6,128,150,70);g.addColorStop(0,'#e8d6c4');g.addColorStop(1,'#7a6454');E(128,150,52,60,g);x.fillStyle='#2a1a12';x.beginPath();x.ellipse(128,108,54,26,0,Math.PI,0);x.fill();
  for(const s of[-1,1]){E(128+s*20,140,13,15,'#050303');E(128+s*20+(after?0:3),144,2.5,2.5,'#fff')}
  if(after){E(128,186,30,14,'#140404');x.fillStyle='#e8e0cc';for(let i=0;i<8;i++){x.beginPath();x.moveTo(102+i*7,176);x.lineTo(108+i*7,176);x.lineTo(105+i*7,186);x.fill()}drip(116,196,rr(20,50),3,'#5a0606');drip(140,196,rr(20,50),3,'#5a0606')}
  else{x.strokeStyle='#7a1010';x.lineWidth=2.5;x.beginPath();x.moveTo(94,176);x.quadraticCurveTo(128,204,162,176);x.stroke();x.strokeStyle='#1a0a0a';x.lineWidth=1.5;for(let i=0;i<9;i++){const tx=98+i*7.5,ty=176+Math.sin(i/8*Math.PI)*13;x.beginPath();x.moveTo(tx,ty-5);x.lineTo(tx+1,ty+5);x.stroke()}}}
 else if(k==3){/* naturaleza muerta: cabeza de cerdo con ojos humanos */
  x.fillStyle='#2a1a10';x.fillRect(0,220,256,100);x.fillStyle='#d8d0c0';x.beginPath();x.moveTo(0,228);x.lineTo(256,228);x.lineTo(256,250);x.quadraticCurveTo(128,262,0,250);x.fill();E(128,236,92,20,'#e8e4dc');E(128,234,74,14,'#c8c2b6');
  g=x.createRadialGradient(118,170,8,128,190,80);g.addColorStop(0,'#dc9c98');g.addColorStop(1,'#6a2c2a');E(128,186,64,52,g);for(const s of[-1,1]){x.fillStyle='#a05a58';x.beginPath();x.moveTo(128+s*30,146);x.lineTo(128+s*58,118);x.lineTo(128+s*60,160);x.fill()}
  E(128,206,26,16,'#e4a8a4');E(118,206,4.5,7,'#2a0a0a');E(138,206,4.5,7,'#2a0a0a');for(const s of[-1,1]){const ex=128+s*26,ey=176,ix=ex+(after?0:-s*4);E(ex,ey,11,7,'#f0ece4');E(ix,ey,4.5,4.5,'#3a6a4a');E(ix,ey,2,2,'#000')}
  x.save();x.translate(206,238);x.rotate(-.35);x.fillStyle='#b8b8c0';x.fillRect(-42,-3,60,6);x.fillStyle='#3a2a1a';x.fillRect(18,-4,24,8);x.restore();E(40,226,14,13,'#7a1a12');E(62,230,12,11,'#6a1610');
  if(after){E(128,252,70,10,'rgba(110,6,6,.9)');for(let i=0;i<5;i++)drip(70+i*28+rr(-6,6),256,rr(20,60),4,'#5a0505')}}
 else{/* el operario: colgado de ganchos */
  x.strokeStyle='#5a5a60';x.lineWidth=3;for(const s of[-1,1]){x.beginPath();x.moveTo(128+s*48,0);x.lineTo(128+s*48,184);x.stroke();x.beginPath();x.arc(128+s*48+s*8,190,8,Math.PI,0,s>0);x.stroke()}
  x.fillStyle='#2a2420';x.beginPath();x.moveTo(60,320);x.lineTo(72,196);x.quadraticCurveTo(128,176,184,196);x.lineTo(196,320);x.fill();x.fillStyle='#bfb4a0';x.fillRect(92,214,72,106);for(let i=0;i<6;i++)E(100+rr(0,56),230+rr(0,80),rr(4,12),rr(3,9),'rgba(110,10,8,.85)');
  const hy=after?150:164;g=x.createRadialGradient(124,hy-10,4,128,hy,48);g.addColorStop(0,after?'#cfc0b0':'#4a3a32');g.addColorStop(1,'#120c0a');E(128,hy,36,42,g);
  if(after){E(116,hy-4,7,5,'#fff');E(140,hy-4,7,5,'#fff');x.fillStyle='rgba(150,10,8,.9)';x.font='bold 30px Georgia';x.textAlign='center';x.fillText('TE VI',128,288)}
  for(const s of[-1,1]){E(128+s*48,198,7,7,'#5a0808');drip(128+s*48,200,rr(20,46),3,'#4a0606')}}
 x.strokeStyle='rgba(0,0,0,.22)';x.lineWidth=.7;for(let i=0;i<45;i++){x.beginPath();let px=R()*256,py=R()*320;x.moveTo(px,py);for(let j=0;j<4;j++){px+=(R()-.5)*28;py+=(R()-.5)*28;x.lineTo(px,py)}x.stroke()}
 x.fillStyle='rgba(120,90,30,.1)';x.fillRect(0,0,256,320);g=x.createRadialGradient(128,160,70,128,160,215);g.addColorStop(0,'rgba(0,0,0,0)');g.addColorStop(1,'rgba(0,0,0,.6)');x.fillStyle=g;x.fillRect(0,0,256,320);return c}
/* ---- dónde colgarlos: paredes largas y planas dentro de las salas (siempre los mismos lugares) ---- */
const PNT21=[];
/* se ubican en el primer init (antes no existe el estado S que usa hit) */
function place21(){if(PNT21.placed)return;PNT21.placed=1;
try{const R=mb21(4747),skip=/Patio|Corrales|Torre|INICIO/i,cand=[];
 const isWall=(px,pz)=>{for(const w of walls){if(px>w[0]-.001&&px<w[0]+w[2]+.001&&pz>w[1]-.001&&pz<w[1]+w[3]+.001){if(w[4]=='L')return false;const h=V18.surf.get(w);if(h!=null&&h<2.9)return false;return Math.min(w[2],w[3])<=.5&&Math.max(w[2],w[3])>=1.3}}return false};
 const face=(px,pz,dx,dz)=>{let x=px,z=pz;for(let i=0;i<40;i++){const nx=x+dx*.04,nz=z+dz*.04;if(hit(nx,nz,.01))return[x,z,nx,nz];x=nx;z=nz}return null};
 ROOMS.forEach((r,ri)=>{if(!r[0]||skip.test(r[0]))return;const rx=r[1],rz=r[2],rw=r[3],rd=r[4];
  for(const[dx,dz]of[[0,-1],[0,1],[-1,0],[1,0]]){const len=dx?rd:rw;for(let s=1;s<len-.9;s+=1.1){const px=dx?(dx<0?rx+.7:rx+rw-.7):rx+s+.2,pz=dx?rz+s+.2:(dz<0?rz+.7:rz+rd-.7);
    if(hit(px,pz,.25))continue;const f=face(px,pz,dx,dz);if(!f||!isWall(f[2],f[3]))continue;const tx=-dz,tz=dx;let ok=true;
    for(const o of[-.45,.45]){const q=face(px+tx*o,pz+tz*o,dx,dz);if(!q||Math.abs((q[0]-f[0])*dx+(q[1]-f[1])*dz)>.03||!isWall(q[2],q[3])){ok=false;break}}
    if(!ok||Math.hypot(f[0]-MX,f[1]-MZ)<2||hit(f[0]-dx*.5,f[1]-dz*.5,.28))continue;cand.push({ri,x:f[0],z:f[1],nx:-dx,nz:-dz})}}});
 for(let i=cand.length-1;i>0;i--){const j=Math.floor(R()*(i+1)),t=cand[i];cand[i]=cand[j];cand[j]=t}
 const used=new Set();for(const c of cand){if(PNT21.length>=10)break;if(used.has(c.ri)||PNT21.some(p=>Math.hypot(p.x-c.x,p.z-c.z)<5))continue;used.add(c.ri);PNT21.push(c)}}catch(e){console.warn(e)}
{const fm=new THREE.MeshStandardMaterial({color:0x4a3418,metalness:.55,roughness:.45}),W=.78,Hh=.98,fw=.07;
 const fg=mergeGeos([new THREE.BoxGeometry(W+fw*2,fw,.05).translate(0,Hh/2+fw/2,0),new THREE.BoxGeometry(W+fw*2,fw,.05).translate(0,-Hh/2-fw/2,0),new THREE.BoxGeometry(fw,Hh,.05).translate(-W/2-fw/2,0,0),new THREE.BoxGeometry(fw,Hh,.05).translate(W/2+fw/2,0,0)]),pg=new THREE.PlaneGeometry(W,Hh);
 PNT21.forEach((p,i)=>{p.k=i%5;p.seed=101+i*37;p.c0=ptex21(p.k,p.seed,false);p.tex=new THREE.CanvasTexture(p.c0);p.mat=new THREE.MeshStandardMaterial({map:p.tex,roughness:.75,emissiveMap:p.tex,emissive:0x000000});
  const g=new THREE.Group(),pl=new THREE.Mesh(pg,p.mat);g.add(new THREE.Mesh(fg,fm));pl.position.z=.006;g.add(pl);g.position.set(p.x+p.nx*.03,1.72,p.z+p.nz*.03);g.rotation.y=Math.atan2(p.nx,p.nz);g.userData.dyn=1;scene.add(g);p.g=g;p.gz=0;p.used=0})}}
/* ---- mirar fijo: el cuadro se enciende de a poco y aparece "Observar el cuadro de cerca" ---- */
const _cv21=new THREE.Vector3();let GZ21=null,_gzT=performance.now();
function gaze21(){const now=performance.now(),dt=Math.min(.25,(now-_gzT)/1000);_gzT=now;GZ21=null;if(S.st!='play'||paused||CN21.on||CUT.on||!PNT21.length)return;
 cam.getWorldDirection(_cv21);const cx=cam.position.x,cy=cam.position.y,cz=cam.position.z;
 for(const p of PNT21){const dx=p.x-cx,dz=p.z-cz;if(Math.abs(dx)>4.4||Math.abs(dz)>4.4){if(p.gz){p.gz=0;if(!p.used)p.mat.emissive.setRGB(0,0,0)}continue}
  let k=0;if(!p.used){const dy=Math.max(1.3,Math.min(2.1,cy))-cy,d=Math.hypot(dx,dy,dz);if(d<4.2&&(cx-p.x)*p.nx+(cz-p.z)*p.nz>.25&&(dx*_cv21.x+dy*_cv21.y+dz*_cv21.z)/d>(d<1.9?.84:.93)&&los(cx,cz,p.x+p.nx*.3,p.z+p.nz*.3))k=1}
  p.gz=k?p.gz+dt:Math.max(0,p.gz-dt*2);if(p.gz>=.5&&!p.used)GZ21=p;if(!p.used){const e=Math.min(1,p.gz/.9);p.mat.emissive.setRGB(.5*e,.2*e,.12*e)}}}
const _v11f21q=v11frame;v11frame=function(){_v11f21q();try{gaze21()}catch(e){console.warn(e)}};
/* mirando fijo un cuadro, el cuadro gana a la interacción de al lado (una terminal o una nota bajo el cuadro); al mirar a otro lado vuelve la de siempre */
const _ni21q=nearInter;nearInter=function(){const p=GZ21;if(p&&!p.used&&S.st=='play')return{x:p.x,z:p.z,r:3,l:'Observar el cuadro de cerca',f:()=>scare21(p)};return _ni21q()};
/* ---- el susto: cara a pantalla completa, grito y temblor (el juego queda en pausa ese segundo) ---- */
{const st=document.createElement('style');st.textContent='#scr21{position:fixed;inset:0;z-index:45;display:none;background:#000;pointer-events:none}#scr21 canvas{width:100%;height:100%;display:block}';document.head.appendChild(st);
 const d=document.createElement('div');d.id='scr21';d.innerHTML='<canvas></canvas>';document.body.appendChild(d)}
function scrFace21(){const[c,x]=cv(512,512);x.fillStyle='#000';x.fillRect(0,0,512,512);
 let g=x.createRadialGradient(256,230,30,256,260,260);g.addColorStop(0,'#c8c4b0');g.addColorStop(.6,'#7a7466');g.addColorStop(1,'#1a1814');x.fillStyle=g;x.beginPath();x.ellipse(256,256,190,240,0,0,7);x.fill();
 x.strokeStyle='rgba(120,20,30,.55)';x.lineWidth=2;for(let i=0;i<26;i++){x.beginPath();let px=256+rnd(-160,160),py=256+rnd(-190,190);x.moveTo(px,py);for(let j=0;j<5;j++){px+=rnd(-25,25);py+=rnd(-25,25);x.lineTo(px,py)}x.stroke()}
 for(const s of[-1,1]){const ex=256+s*78;x.fillStyle='#000';x.beginPath();x.ellipse(ex,190,52,64,s*.25,0,7);x.fill();g=x.createRadialGradient(ex,196,0,ex,196,15);g.addColorStop(0,'#fff');g.addColorStop(.4,'#ff3020');g.addColorStop(1,'rgba(255,0,0,0)');x.fillStyle=g;x.beginPath();x.arc(ex,196,15,0,7);x.fill();x.fillStyle='#5a0606';x.fillRect(ex-4,242,8,rnd(60,140))}
 x.fillStyle='#9a8a80';x.beginPath();x.ellipse(256,290,46,32,0,0,7);x.fill();x.fillStyle='#120606';x.beginPath();x.ellipse(238,290,9,14,0,0,7);x.fill();x.beginPath();x.ellipse(274,290,9,14,0,0,7);x.fill();
 const mx=256,my=402,rx=80,ry=86;x.fillStyle='#050202';x.beginPath();x.ellipse(mx,my,rx,ry,0,0,7);x.fill();x.fillStyle='#e8e0c8';
 for(let i=0;i<9;i++){const tx=mx-64+i*16,u=(tx+7-mx)/rx,e=ry*Math.sqrt(Math.max(0,1-u*u));x.beginPath();x.moveTo(tx,my-e+2);x.lineTo(tx+14,my-e+2);x.lineTo(tx+7,my-e+26+rnd(0,12));x.fill();x.beginPath();x.moveTo(tx,my+e-2);x.lineTo(tx+14,my+e-2);x.lineTo(tx+7,my+e-24-rnd(0,12));x.fill()}
 x.fillStyle='#4a0404';for(let i=0;i<4;i++)x.fillRect(mx-50+i*30,my+ry-6,6,rnd(20,50));
 const r=document.createElement('canvas');r.width=r.height=512;const rk=r.getContext('2d');rk.drawImage(c,0,0);rk.globalCompositeOperation='source-atop';rk.fillStyle='rgba(255,0,0,.75)';rk.fillRect(0,0,512,512);return[c,r]}
function scream21(){if(!ac())return;const t=AC.currentTime,out=AC.createGain();out.gain.setValueAtTime(0,t);out.gain.linearRampToValueAtTime(.6,t+.02);out.gain.setValueAtTime(.6,t+.85);out.gain.exponentialRampToValueAtTime(.001,t+1.35);out.connect(bs.sfx);
 const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const bp=AC.createBiquadFilter();bp.type='bandpass';bp.Q.value=1.4;bp.frequency.setValueAtTime(900,t);bp.frequency.exponentialRampToValueAtTime(2800,t+.2);bp.frequency.exponentialRampToValueAtTime(1600,t+1.2);const ng=AC.createGain();ng.gain.value=.55;n.connect(bp);bp.connect(ng);ng.connect(out);n.start(t);n.stop(t+1.4);
 for(const[f,d]of[[480,0],[512,9],[730,-6],[960,4]]){const o=AC.createOscillator(),g=AC.createGain(),lf=AC.createOscillator(),lg=AC.createGain();o.type='sawtooth';o.frequency.setValueAtTime(f*.6,t);o.frequency.exponentialRampToValueAtTime(f*1.3,t+.16);o.frequency.exponentialRampToValueAtTime(f*.9,t+1.25);o.detune.value=d*8;
  lf.frequency.value=16+Math.random()*10;lg.gain.value=f*.07;lf.connect(lg);lg.connect(o.frequency);g.gain.value=.09;o.connect(g);g.connect(out);o.start(t);o.stop(t+1.4);lf.start(t);lf.stop(t+1.4)}
 const b=AC.createOscillator(),bg=AC.createGain();b.type='sine';b.frequency.setValueAtTime(80,t);b.frequency.exponentialRampToValueAtTime(30,t+.8);bg.gain.setValueAtTime(.8,t);bg.gain.exponentialRampToValueAtTime(.001,t+.9);b.connect(bg);bg.connect(out);b.start(t);b.stop(t+1)}
function scrDraw21(){const c=SCR21.cv,k=c.getContext('2d'),W=c.width,H=c.height,t=(performance.now()-SCR21.t0)/1000;k.fillStyle='#000';k.fillRect(0,0,W,H);
 const sc=Math.min(W,H)/512*(1.12+t*.55),sh=Math.max(0,1-t/1.1)*26;k.save();k.translate(W/2+rnd(-sh,sh),H/2+rnd(-sh,sh));k.rotate(rnd(-.03,.03)*sh/26);k.scale(sc,sc);k.drawImage(SCR21.face[0],-256,-256);
 k.globalCompositeOperation='lighter';k.globalAlpha=.3;k.drawImage(SCR21.face[1],-256+rnd(4,12),-256+rnd(-3,3));k.restore();k.globalAlpha=1;k.globalCompositeOperation='source-over';
 if(t<.12){k.fillStyle='rgba(255,255,255,'+(1-t/.12)*.6+')';k.fillRect(0,0,W,H)}k.fillStyle='rgba(0,0,0,.3)';for(let y=0;y<H;y+=4)k.fillRect(0,y,W,1);if(t>.95){k.fillStyle='rgba(0,0,0,'+Math.min(1,(t-.95)/.3)+')';k.fillRect(0,0,W,H)}}
function scare21(p){if(p.used||SCR21.on||MG21.on)return;p.used=1;const after=()=>{if(!p.c1)p.c1=ptex21(p.k,p.seed,true);p.tex.image=p.c1;p.tex.needsUpdate=true;p.mat.emissive.setRGB(.06,.01,.01)};
 if(cfg.scare21===false){after();snd(70,.6,.05);say('Los ojos del cuadro ahora te siguen a todas partes.',260);return}
 SCR21.on=true;SCR21.t0=performance.now();SCR21.face=scrFace21();const d=$('scr21'),c=d.querySelector('canvas'),w=Math.min(innerWidth,1280);c.width=w;c.height=Math.max(1,Math.round(w*innerHeight/innerWidth));SCR21.cv=c;d.style.display='block';
 if(NET.role!='off')S.inv=Math.max(S.inv||0,90);scream21();try{navigator.vibrate&&navigator.vibrate([90,40,160])}catch(e){}
 const tick=()=>{if(!SCR21.on)return;if((performance.now()-SCR21.t0)/1000>=1.3){SCR21.on=false;d.style.display='none';after();S.shk=Math.max(S.shk||0,10);say('El cuadro ya no es el mismo...',220);return}try{scrDraw21()}catch(e){}requestAnimationFrame(tick)};requestAnimationFrame(tick)}
const _init21q=init;init=function(){_init21q();place21();SCR21.on=false;$('scr21').style.display='none';for(const p of PNT21){p.gz=0;if(p.used){p.used=0;p.tex.image=p.c0;p.tex.needsUpdate=true}p.mat.emissive.setRGB(0,0,0)}};
