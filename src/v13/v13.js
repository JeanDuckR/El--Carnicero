/* ===== v13: patio exterior, jefe final, porton, lluvia ===== */
const PFENCE=[[-0.1, 20, 0.2, 16.1], [29.9, 20, 0.2, 16.1], [-0.1, 35.9, 12.1, 0.2], [18, 35.9, 12.1, 0.2]],PTRUCKS=[[9.6, 23.5, 2.4, 7], [16.6, 24.5, 2.4, 7]],PCONTS=[[0.6, 29, 6.4, 2.4], [7.8, 32.2, 2.4, 3.4]],PPENS=[[19.5, 28, 1.4, 0.15], [22.1, 28, 1.4, 0.15], [19.5, 28, 0.15, 6.6], [19.5, 34.45, 4, 0.15], [23.35, 28, 0.15, 6.6]],PPOLES=[[16.9, 21.4], [5, 28.2], [26.8, 28], [11.2, 34.6], [18.8, 35.2]],PGATE=[12, 35.9, 6, 0.2],PBDOOR=[21, 22.2, 0.4, 1.6],PPANEL=[27.8, 34.6];
const ROOFS=[[1,22,6,5],[21,20,8.6,6],[24,30.4,5.6,5.2]];
if(!cfg.naddrO||cfg.naddrO==='el-carnicero.onrender.com')cfg.naddrO='el-carnicero-1.onrender.com';   /* el servicio nuevo de Render (con Upstash); quien tenía guardada la dirección vieja pasa a la nueva */
WP.jefe={rng:1.7,dmg:20,cd:75,spd:.036,hp:28};WP0.jefe=JSON.parse(JSON.stringify(WP.jefe));setDiff(cfg.diff);
PFENCE.concat(PTRUCKS,PCONTS,PPENS,PPOLES.map(p=>[p[0]-.15,p[1]-.15,.3,.3])).forEach(r=>walls.push(r));
ROOMS.push(['Patio de carga',.2,20.2,29.6,15.6],['Oficina del capataz',1.4,22.4,5.2,4.2],['Barracón',21.4,20.2,7.8,5.4],['Torre de vigilancia',24.4,30.8,4.8,4.4],['Corrales',19.65,28.15,3.7,6.3]);
function setRect(r,on){const i=walls.indexOf(r);if(on&&i<0)walls.push(r);if(!on&&i>=0)walls.splice(i,1)}
/* ---- texturas ---- */
function asphaltTex(){const s=TS,z=s/512,[c,k]=cv(s),[rc,rk]=cv(s);k.fillStyle='#2b2b2f';k.fillRect(0,0,s,s);noiseL(k,0,0,s,s,14000*z*z,.15);rk.fillStyle='#d8d8d8';rk.fillRect(0,0,s,s);
 for(let i=0;i<7;i++){const x=rnd(0,s),y=rnd(0,s),r=rnd(25,70)*z;blot(k,x,y,r,'8,8,12',.6);blot(rk,x,y,r,'10,10,10',1)}
 k.strokeStyle='rgba(8,8,8,.85)';for(let i=0;i<7;i++){let x=rnd(0,s),y=rnd(0,s);k.lineWidth=rnd(1,2.5)*z;k.beginPath();k.moveTo(x,y);for(let j=0;j<10;j++){x+=rnd(-16,16)*z;y+=rnd(-16,16)*z;k.lineTo(x,y)}k.stroke()}
 for(let i=0;i<4;i++)blot(k,rnd(0,s),rnd(0,s),rnd(10,30)*z,'45,32,20',.45);splat(k,rnd(0,s),rnd(0,s),rnd(12,26)*z,.55);return[toTex(c,10,6),toTex(rc,10,6)]}
function brickTex(){const s=TS,z=s/512,[c,k]=cv(s);k.fillStyle='#2e1c18';k.fillRect(0,0,s,s);const bh=24*z,bw=64*z;for(let r=0;r*bh<s;r++)for(let q=-1;q*bw<s;q++){const x=q*bw+(r%2?bw/2:0),y=r*bh,v=rnd(-14,14);k.fillStyle='rgb('+(92+v)+','+(42+v*.5)+','+(34+v*.4)+')';k.fillRect(x+2*z,y+2*z,bw-4*z,bh-4*z)}
 noiseL(k,0,0,s,s,8000*z*z,.12);k.fillStyle='#07090c';k.fillRect(s*.3,s*.1,s*.4,s*.3);k.strokeStyle='#242424';k.lineWidth=6*z;k.strokeRect(s*.3,s*.1,s*.4,s*.3);for(let i=1;i<4;i++){k.beginPath();k.moveTo(s*.3+i*s*.1,s*.1);k.lineTo(s*.3+i*s*.1,s*.4);k.stroke()}
 const g=k.createLinearGradient(0,s*.55,0,s);g.addColorStop(0,'rgba(0,0,0,0)');g.addColorStop(1,'rgba(8,5,4,.75)');k.fillStyle=g;k.fillRect(0,s*.55,s,s*.45);for(let i=0;i<3;i++)drip(k,rnd(0,s),rnd(s*.42,s*.6),rnd(30,90)*z,rnd(2,4)*z,.6);return toTex(c)}
function chainTex(){const s=128,[c,k]=cv(s);k.clearRect(0,0,s,s);k.strokeStyle='rgba(150,156,162,1)';k.lineWidth=2.2;for(let i=-s;i<s*2;i+=16){k.beginPath();k.moveTo(i,0);k.lineTo(i+s,s);k.stroke();k.beginPath();k.moveTo(i,s);k.lineTo(i+s,0);k.stroke()}return toTex(c)}
function corrTex(col,txt){const s=256,[c,k]=cv(s);k.fillStyle=col;k.fillRect(0,0,s,s);for(let x=0;x<s;x+=16){const g=k.createLinearGradient(x,0,x+16,0);g.addColorStop(0,'rgba(0,0,0,.35)');g.addColorStop(.5,'rgba(255,255,255,.12)');g.addColorStop(1,'rgba(0,0,0,.35)');k.fillStyle=g;k.fillRect(x,0,16,s)}
 for(let i=0;i<18;i++)blot(k,rnd(0,s),rnd(0,s),rnd(8,34),Math.random()<.6?'110,52,22':'40,24,14',.5);noiseL(k,0,0,s,s,3000,.12);if(txt){k.fillStyle='rgba(230,220,200,.55)';k.font='bold 26px Arial';k.textAlign='center';k.fillText(txt,s/2,s*.55)}return toTex(c)}
/* ---- piso, fachada, techos ---- */
const [ASPH,ASPHR]=asphaltTex(),PATM=new THREE.MeshStandardMaterial({map:ASPH,roughnessMap:ASPHR,roughness:.9,metalness:.15,color:0xffffff});
{const p=new THREE.Mesh(new THREE.PlaneGeometry(30,16),PATM);p.rotation.x=-Math.PI/2;p.position.set(15,0,28);p.userData.dyn=1;scene.add(p);
 const t2=ASPH.clone(),r2b=ASPHR.clone();t2.repeat.set(3.4,2.7);r2b.repeat.set(3.4,2.7);t2.needsUpdate=r2b.needsUpdate=true;const road=new THREE.Mesh(new THREE.PlaneGeometry(10,8),new THREE.MeshStandardMaterial({map:t2,roughnessMap:r2b,roughness:.9,metalness:.15}));road.rotation.x=-Math.PI/2;road.position.set(15,0,40);road.userData.dyn=1;scene.add(road)}
{const B=brickTex(),fac=(x0,x1,y0,y1)=>{const t=B.clone();t.repeat.set((x1-x0)/3,(y1-y0)/3);t.needsUpdate=true;const m=new THREE.Mesh(new THREE.PlaneGeometry(x1-x0,y1-y0),new THREE.MeshStandardMaterial({map:t,roughness:.95}));m.position.set((x0+x1)/2,(y0+y1)/2,20.02);scene.add(m)};
 fac(0,13,0,6);fac(16,30,0,6);fac(13,16,2.6,6);const cor=mB(30.4,.3,.5,RUSTM,15,6.1,20.1);scene.add(cor)}
ROOFS.forEach(r=>{const m=new THREE.Mesh(new THREE.PlaneGeometry(r[2],r[3]),CEILM);m.rotation.x=Math.PI/2;m.position.set(r[0]+r[2]/2,2.99,r[1]+r[3]/2);scene.add(m)});
/* ---- reja perimetral y porton ---- */
const CHAINM=new THREE.MeshStandardMaterial({map:chainTex(),alphaTest:.45,side:THREE.DoubleSide,metalness:.6,roughness:.5});
function fenceRun(x0,z0,x1,z1,h){const L=Math.hypot(x1-x0,z1-z0),ang=Math.atan2(x1-x0,z1-z0),t=CHAINM.map.clone();t.repeat.set(L,h);t.needsUpdate=true;const mat=CHAINM.clone();mat.map=t;
 const p=new THREE.Mesh(new THREE.PlaneGeometry(L,h),mat);p.position.set((x0+x1)/2,h/2,(z0+z1)/2);p.rotation.y=ang-Math.PI/2;scene.add(p);
 const n=Math.max(1,Math.round(L/2.5));for(let i=0;i<=n;i++){const q=i/n,c=CY(.05,h+.25,0x555555,.6);c.material=RUSTM;c.position.set(x0+(x1-x0)*q,(h+.25)/2,z0+(z1-z0)*q);scene.add(c)}
 for(const y of[h+.1,h+.28]){const w=new THREE.Mesh(new THREE.CylinderGeometry(.012,.012,L,4),RUSTM);w.rotation.z=Math.PI/2;w.rotation.y=ang-Math.PI/2;w.position.set((x0+x1)/2,y,(z0+z1)/2);scene.add(w)}}
fenceRun(0,20,0,36,3.2);fenceRun(30,20,30,36,3.2);fenceRun(0,36,12,36,3.2);fenceRun(18,36,30,36,3.2);
const GATEG=new THREE.Group();{const gp=[];for(let i=0;i<=24;i++)gp.push(new THREE.CylinderGeometry(.035,.035,3,6).translate(12+i*.25,1.55,36));for(const y of[.3,1.6,2.9])gp.push(new THREE.BoxGeometry(6,.1,.08).translate(15,y,36));
 GATEG.add(new THREE.Mesh(mergeGeos(gp.map(g=>vc(g,0x6a2a22))),new THREE.MeshStandardMaterial({vertexColors:true,metalness:.7,roughness:.45})));GATEG.userData.dyn=1;scene.add(GATEG)}
const BDOORM=mB(.12,2.5,1.6,RUSTM,21.2,1.25,23.0);BDOORM.userData.dyn=1;scene.add(BDOORM);
/* ---- camiones, contenedores, corrales, postes, arboles, charcos ---- */
{const CAB=new THREE.MeshStandardMaterial({color:0xb8b2a8,roughness:.6,metalness:.3}),TIRE=new THREE.MeshStandardMaterial({color:0x111111,roughness:.9}),GLASS=new THREE.MeshStandardMaterial({color:0x0a0e12,roughness:.15,metalness:.5}),TRL=new THREE.MeshStandardMaterial({map:corrTex('#9a968e','CARNE PARA TODOS'),roughness:.7,metalness:.3});
 PTRUCKS.forEach((t,i)=>{const x=t[0]+t[2]/2,z0=t[1],L=t[3],cab=2.1,fwd=i==0?1:-1,zc=fwd>0?z0+cab/2:z0+L-cab/2,zt=fwd>0?z0+cab+(L-cab)/2:z0+(L-cab)/2;
  scene.add(mB(2.4,2.8,L-cab-.1,TRL,x,1.85,zt));truck15(x,z0,L,cab,fwd,zc,zt,CAB,TRL)});
 const C1=new THREE.MeshStandardMaterial({map:corrTex('#6e2618','LA MATANZA S.A.'),roughness:.7,metalness:.35}),C2=new THREE.MeshStandardMaterial({map:corrTex('#1d4560'),roughness:.7,metalness:.35});
 PCONTS.forEach((c,i)=>{scene.add(mB(c[2],2.6,c[3],i?C2:C1,c[0]+c[2]/2,1.3,c[1]+c[3]/2));if(i==0)scene.add(mB(c[2]-.6,2.6,c[3],C2,c[0]+c[2]/2+.3,3.9,c[1]+c[3]/2))});
 PPENS.forEach(r=>{const L=Math.max(r[2],r[3]),X=r[2]>r[3];for(const y of[.45,.95]){scene.add(mB(X?L:.07,.08,X?.07:L,WOODM,r[0]+r[2]/2,y,r[1]+r[3]/2))}const n=Math.max(1,Math.round(L/1.2));for(let i=0;i<=n;i++)scene.add(mB(.1,1.1,.1,WOODM,X?r[0]+L*i/n:r[0]+.07,.55,X?r[1]+.07:r[1]+L*i/n))});
 const HAY=new THREE.MeshStandardMaterial({color:0x8a7334,roughness:1});for(let i=0;i<6;i++){const h=new THREE.Mesh(new THREE.CircleGeometry(rnd(.4,.8),10),HAY);h.rotation.x=-Math.PI/2;h.position.set(rnd(20,23),.015,rnd(28.6,34));scene.add(h)}
 PPOLES.forEach(p=>{const c=CY(.07,2.7,0x444444,.6);c.material=RUSTM;c.position.set(p[0],1.35,p[1]);scene.add(c);scene.add(mB(.5,.18,.32,RUSTM,p[0],2.8,p[1]))});
 const TR=new THREE.MeshStandardMaterial({color:0x0c1a10,roughness:1}),TK=new THREE.MeshStandardMaterial({color:0x1a120c,roughness:1});const tg=[],kg=[];
 for(let i=0;i<46;i++){let x,z;const side=i%3;if(side==0){x=rnd(-7,37);z=rnd(37.5,46);if(x>10&&x<20)continue}else if(side==1){x=rnd(-8,-1);z=rnd(20,37)}else{x=rnd(31,38);z=rnd(20,37)}const h=rnd(3.5,6.5);tg.push(new THREE.ConeGeometry(rnd(1,1.7),h,7).translate(x,h/2+.8,z));kg.push(new THREE.CylinderGeometry(.15,.2,1,5).translate(x,.5,z))}
 const tm=new THREE.Mesh(mergeGeos(tg),TR),km=new THREE.Mesh(mergeGeos(kg),TK);tm.userData.dyn=km.userData.dyn=1;scene.add(tm,km);
 const PUD=new THREE.MeshStandardMaterial({color:0x07070b,roughness:.04,metalness:.4,transparent:true,opacity:.82,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-1});const pg=[];
 for(let i=0;i<14;i++){pg.push(new THREE.CircleGeometry(1,16).scale(rnd(.6,1.8),rnd(.4,1),1).rotateZ(rnd(0,3)).rotateX(-Math.PI/2).translate(rnd(1,29),.013,rnd(20.6,35.4)))}const pm2=new THREE.Mesh(mergeGeos(pg),PUD);pm2.userData.dyn=1;scene.add(pm2);
 const TOW=new THREE.Group();TOW.add(mB(5.4,2.8,5,wm,26.8,4.4,33));for(const [dx,dz,w,dd] of[[0,-2.52,3.6,.02],[0,2.52,3.6,.02],[-2.72,0,.02,3.4],[2.72,0,.02,3.4]])TOW.add(mB(w,1,dd,GLASS,26.8+dx,4.6,33+dz));TOW.add(mB(6,.25,5.6,RUSTM,26.8,5.9,33));scene.add(TOW)}
sign('OFICINA DEL|CAPATAZ',7.03,2.3,22.8,Math.PI/2);sign('BARRACÓN',20.97,2.3,21.2,-Math.PI/2);sign('TORRE DE|VIGILANCIA',25,2.3,30.37,Math.PI);sign('SALIDA',15,3.25,35.86,Math.PI,'#40d060','#102a14');sign('CARNICERÍA|LA MATANZA S.A.',14.5,3.7,20.05,0,'#d83030','#1a0808');sign('CORRALES',21.5,1.55,27.9,Math.PI);
batchStatic();
/* ---- haz de la torre, luna, lluvia, luz de luna ---- */
const BEAMP=new THREE.Group();BEAMP.position.set(26.8,5.4,33);{const[c,k]=cv(8,64),g=k.createLinearGradient(0,0,0,64);g.addColorStop(0,'rgba(255,255,255,0)');g.addColorStop(.15,'rgba(255,255,255,.9)');g.addColorStop(1,'rgba(255,255,255,0)');k.fillStyle=g;k.fillRect(0,0,8,64);
 const cone=new THREE.Mesh(new THREE.ConeGeometry(2.2,14,18,1,true),new THREE.MeshBasicMaterial({color:0xdde8ff,map:new THREE.CanvasTexture(c),transparent:true,opacity:.07,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));cone.position.set(0,0,-7);cone.rotation.x=-Math.PI/2;
 const arm=new THREE.Group();arm.rotation.x=-.42;arm.add(cone);BEAMP.add(arm);BEAMP.userData.dyn=1;scene.add(BEAMP)}
const MOON=(()=>{const[c,k]=cv(128);blot(k,64,64,64,'200,215,255',.35);k.fillStyle='#e8eeff';k.beginPath();k.arc(64,64,22,0,7);k.fill();blot(k,58,58,10,'170,180,200',.5);const s=new THREE.Sprite(new THREE.SpriteMaterial({map:new THREE.CanvasTexture(c),fog:false,depthWrite:false,transparent:true}));s.scale.set(5,5,1);s.visible=false;s.userData.dyn=1;scene.add(s);return s})();
const HEMI=new THREE.HemisphereLight(0x5a6a8c,0x101016,0);scene.add(HEMI);
const RN=TOUCH?200:520,RP=new Float32Array(RN*6);for(let i=0;i<RN;i++)RP[i*6+1]=RP[i*6+4]=-9;const rg=new THREE.BufferGeometry();rg.setAttribute('position',new THREE.BufferAttribute(RP,3));
const RAIN=new THREE.LineSegments(rg,new THREE.LineBasicMaterial({color:0x9aaabb,transparent:true,opacity:.35,depthWrite:false}));RAIN.frustumCulled=false;RAIN.visible=false;RAIN.userData.dyn=1;scene.add(RAIN);
{const st=document.createElement('style');st.textContent='#flash{position:fixed;inset:0;background:#dfe8ff;opacity:0;pointer-events:none;z-index:3}#alarmov{position:fixed;inset:0;background:radial-gradient(transparent 40%,rgba(255,0,0,.55));opacity:0;pointer-events:none;z-index:3}#bossbar{position:fixed;left:50%;transform:translateX(-50%);top:calc(26px + env(safe-area-inset-top,0px));width:min(420px,60vw);display:none;text-align:center;font:bold 13px Georgia,serif;color:#ffb0a0;text-shadow:0 0 4px #000;pointer-events:none;z-index:6}#bossbar div{height:10px;border:2px solid #000;background:#2a0505;margin-top:3px}#bossbar i{display:block;height:100%;background:linear-gradient(#e33,#911)}';document.head.appendChild(st);
 for(const id of['flash','alarmov','bossbar']){const d=document.createElement('div');d.id=id;document.body.appendChild(d)}$('bossbar').innerHTML='<span></span><div><i></i></div>'}
/* ---- sonido: lluvia, trueno, sirena ---- */
let RAING=null,SIREN=null,thunderT=600+Math.random()*900,outF=0;
function rainInit(){if(RAING||!AC)return;try{const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const b=AC.createBiquadFilter();b.type='bandpass';b.frequency.value=1300;b.Q.value=.4;const h=AC.createBiquadFilter();h.type='highpass';h.frequency.value=350;RAING=AC.createGain();RAING.gain.value=0;n.connect(b);b.connect(h);h.connect(RAING);RAING.connect(bs.amb);n.start()}catch(e){}}
function thunder(v){if(!ac())return;const t=AC.currentTime,n=AC.createBufferSource();n.buffer=noise();n.loop=true;const lp=AC.createBiquadFilter();lp.type='lowpass';lp.frequency.value=160;const g=AC.createGain();g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(2.2*v,t+.15);g.gain.exponentialRampToValueAtTime(.0001,t+2.8);n.connect(lp);lp.connect(g);g.connect(bs.amb);n.start(t);n.stop(t+3)}
function sirenOn(){if(SIREN||!ac())return;try{const g=AC.createGain();g.gain.value=.11;const lp=AC.createBiquadFilter();lp.type='lowpass';lp.frequency.value=1700;const o=AC.createOscillator();o.type='sawtooth';o.frequency.value=700;const l=AC.createOscillator();l.frequency.value=.45;const lg=AC.createGain();lg.gain.value=190;l.connect(lg);lg.connect(o.frequency);o.connect(lp);lp.connect(g);g.connect(bs.sfx);o.start();l.start();SIREN={o,l,g}}catch(e){}}
function sirenOff(){if(!SIREN)return;try{SIREN.o.stop();SIREN.l.stop()}catch(e){}SIREN=null}
/* ---- jefe: el capataz ---- */
function mkBoss(){const p=person16(0x2a4a7a,0x111111,{skin:0xe8a0a8,pants:0x3a1010,pig:true,boss:true});scene.remove(p);p.scale.setScalar(1.35);
 const cl=new THREE.Group(),csh=new THREE.Shape();csh.moveTo(0,0);csh.lineTo(.46,0);csh.lineTo(.46,.27);csh.lineTo(.08,.31);csh.lineTo(0,.23);csh.lineTo(0,0);const hl=new THREE.Path();hl.absarc(.4,.22,.02,0,6.3,false);csh.holes.push(hl);
 const cbg=new THREE.ExtrudeGeometry(csh,{depth:.01,bevelEnabled:true,bevelThickness:.004,bevelSize:.006,bevelSegments:1});const blM=new THREE.Mesh(cbg,BLADEM);blM.rotation.set(0,-Math.PI/2,Math.PI/2);blM.position.set(.005,-.5,.02);cl.add(blM);
 cl.add(new THREE.Mesh(lp16([[0,-.47],[.03,-.46],[.032,-.3],[.026,-.25],[0,-.24]],10),WOODM));p.aRf.add(cl);
 const tag=nameTag(castTxt('Capataz {C}'),'#ff5050');tag.position.y=2.1;p.add(tag);
 const o=new THREE.Group();o.add(p);o.tag=tag;o.rotation.order='YXZ';for(const k of['body','head','aL','aLf','aR','aRf','lL','lLs','lR','lRs'])o[k]=p[k];o.ph=p.ph;o.userData.dyn=1;scene.add(o);return o}
const _mkEn12=mkEn;mkEn=function(x,z,t){if(t!='jefe')return _mkEn12(x,z,t);return{x:x,z:z,t:'jefe',hp:WP.jefe.hp,cd:60,atk:0,w:0,m:mkBoss()}};
function bossE(){return S.en&&S.en.find(e=>e.t=='jefe')}
function bossIntro(e){say(castTxt('{C?El|La} capataz {C}: "¿Creíste que te ibas a ir, cuarenta y siete? Esta fábrica es mía."'),420);H('shout',e);snd(60,.6,.1)}
function bossUpd(e,T,d,W,dx,dz){if(!e.awake){if((T.z>20.4&&d<12)||e.hp<W.hp){e.awake=1;bossIntro(e)}else{e.w+=(Math.random()-.5)*.2;mv(e,Math.cos(e.w)*.008,Math.sin(e.w)*.008,.45);return}}
 e.al=150;if(e.chg>0){e.chg--;mv(e,e.cvx,e.cvz,.45);if(d<1.5&&!e.hitAt&&e.cd<=0){e.cd=W.cd;e.atk=20;e.hitAt=6;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:1})}return}
 if(e.ccd>0)e.ccd--;if(d>3&&d<9&&e.ccd<=0&&!e.hitAt&&los(e.x,e.z,T.x,T.z)){e.chg=38;e.ccd=330;e.cvx=dx/d*.11;e.cvz=dz/d*.11;H('shout',e);return}
 if(d>W.rng*.8)mv(e,dx/d*W.spd,dz/d*W.spd,.45);if(d<W.rng&&e.cd<=0&&!e.hitAt){e.cd=W.cd;e.atk=20;e.pp=!e.pp;e.hitAt=14;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:e.pp?1:0})}}
function cardMesh(x,z){const g=new THREE.Group(),m=new THREE.Mesh(new THREE.BoxGeometry(.3,.02,.19),new THREE.MeshStandardMaterial({color:0xe8c040,emissive:0xb08010,emissiveIntensity:.8,metalness:.6,roughness:.3}));g.add(m);g.position.set(x,.7,z);g.userData.dyn=1;scene.add(g);objs.push(g);return g}
function dropCard(x,z){if(S.card||S.cardT)return;S.card={x:x,z:z,m:cardMesh(x,z)}}
const _die12=die;die=function(e){_die12(e);if(e.t=='jefe'){S.bossDead=1;{const dd=(S.dead||[]).find(q=>q.m===e.m);if(dd)dd.boss=1}if(e.m.tag)e.m.tag.visible=false;if(NET.role!='client')dropCard(e.x,e.z);say(castTxt('{C?El|La} capataz {C}: "La fábrica... nunca... se detiene." Soltó su tarjeta.'),420)}};
function doTakeCard(){if(S.cardT)return;S.cardT=1;S.bossDead=1;if(S.card&&S.card.m)scene.remove(S.card.m);S.card=null;say(castTxt('Tienen la tarjeta {C?del|de la} capataz. Úsenla en el panel de la torre de vigilancia.'),360);snd(900,.15,.08);setTimeout(()=>snd(1300,.2,.06),120)}
function startAlarm(){if(S.alarm)return;S.alarm=1;setRect(PBDOOR,false);BDOORM.visible=false;sirenOn();say('¡ALARMA! El portón se está abriendo... ¡resistan hasta que se abra!',420);for(const e of S.en)if(e.x>21&&e.z<26)e.al=300}
function panelUse(){if(S.alarm){say(S.gateP>=1?'El portón ya está abierto. ¡Corre!':'El portón se está abriendo ('+Math.round(S.gateP*100)+'%).');return}if(!S.cardT){say(castTxt('El panel pide una tarjeta. La tiene {C?el|la} capataz.'));return}if(NET.role=='client'){netSend({t:'a',k:'i',o:'panel'});return}startAlarm()}
const _ne13=nearEdible;nearEdible=function(){const bs=(S.dead||[]).filter(d=>d.boss&&!d.eaten);bs.forEach(d=>d.eaten=true);const r=_ne13();bs.forEach(d=>d.eaten=false);return r};
const _ni12=nearInter;nearInter=function(){let b=_ni12();if(S.down)return b;let bd=b?Math.hypot(S.x-b.x,S.z-b.z)+lk22(b.x,b.z):1e9;const c=[{x:PPANEL[0],z:PPANEL[1],r:1.6,l:S.cardT?'Usar el panel del portón':'Panel del portón (necesita tarjeta)',f:panelUse}];
 if(S.card&&!S.cardT)c.push({x:S.card.x,z:S.card.z,r:1.5,l:castTxt('Tomar la tarjeta {C?del|de la} capataz'),f:()=>{if(NET.role=='client')netSend({t:'a',k:'i',o:'card'});else doTakeCard()}});
 if(S.gateP<1)c.push({x:15,z:35.3,r:2.2,l:S.alarm?'El portón se está abriendo ('+Math.floor(S.gateP*100)+'%)':'Portón cerrado',f:()=>say(S.alarm?'Se está abriendo... ¡aguanta!':'El portón se abre desde el panel de la torre de vigilancia.')});
 for(const o of c){const d=(Math.hypot(S.x-o.x,S.z-o.z)+lk22(o.x,o.z));if(d<o.r&&d<bd){bd=d;b=o}}return b};
/* ---- red: el anfitrion manda el estado del patio ---- */
const _na12=netAction;netAction=function(m){const p=NET.P.get(m.i);if(m.k=='i'&&(m.o=='panel'||m.o=='card')){if(!p)return;if(m.o=='panel'){if(S.cardT&&!S.alarm&&Math.hypot(p.tx-PPANEL[0],p.tz-PPANEL[1])<3)startAlarm()}else if(S.card&&!S.cardT&&Math.hypot(p.tx-S.card.x,p.tz-S.card.z)<3)doTakeCard();return}_na12(m)};
function netSnapX(W){let ya=S.yard;for(const p of NET.P.values())if(p.tz>20.6)ya=1;S.yard=ya;W.ya=ya?1:0;const b=bossE();if(b){if(b.awake)W.ba=1;W.bh=Math.round(Math.max(0,b.hp)/WP.jefe.hp*100)}W.ct=S.cardT?1:0;if(S.card&&!S.cardT)W.cp=[nr2(S.card.x),nr2(S.card.z)];if(S.alarm)W.am=1;W.gp=Math.round(S.gateP*1000)}
const _naw12=netApplyW;netApplyW=function(m){_naw12(m);if(m.ya&&!S.yard)S.yard=1;const b=bossE();if(m.ba&&b&&!b.awake){b.awake=1;bossIntro(b)}if(m.bh!=null)S.bossHP=m.bh/100;
 if(m.cp&&!S.card&&!S.cardT){S.card={x:m.cp[0],z:m.cp[1],m:cardMesh(m.cp[0],m.cp[1])}}if(m.ct&&!S.cardT)doTakeCard();if(m.am&&!S.alarm)startAlarm();if(m.gp!=null)S.gateP=m.gp/1000};
/* ---- reinicio del patio en cada partida ---- */
function patioReset(){S.alarm=0;S.gateP=0;S.cardT=0;S.yard=0;S.card=null;S.bossDead=0;S.bossHP=1;setRect(PGATE,true);setRect(PBDOOR,true);BDOORM.visible=true;GATEG.position.x=0;sirenOff();$('alarmov').style.opacity=0;$('bossbar').style.display='none'}
const _init13=init;init=function(){_init13();patioReset()};
/* ---- objetivos ---- */
function objHTML(){const ck=b=>b?'✔':'☐',kk=S.keys.length;let h=ck(S.gen)+' Enciende el generador<br>'+ck(kk>=3)+' Encuentra las llaves ('+kk+'/3) '+S.keys.map(n=>({roja:'\u{1F7E5}',azul:'\u{1F7E6}',dorada:'\u{1F7E8}'})[n]).join('')+'<br>';
 if(S.open||S.yard){h+=ck(S.yard)+' Sal al patio<br>'+ck(S.cardT)+castTxt(' Derrota {C?al|a la} capataz y toma su tarjeta')+'<br>'+(S.alarm?(S.gateP<1?'⏳ Resiste: el portón se abre ('+Math.round(S.gateP*100)+'%)':'✔ Portón abierto'):ck(0)+' Abre el portón desde la torre de vigilancia')+'<br>'+ck(0)+' Escapa por el portón<br>'}
 else h+=ck(0)+' Abre la puerta principal y sal al patio<br>';
 return h+'<span style="opacity:.75">Rebeldes vencidos '+Math.min(S.kills,G)+'/'+G+' · Prisioneros '+S.freed+'/'+S.cap.length+' (se calman con '+PF+')</span>'}
function endTxt(c,r){const co=NET.role!='off'&&NET.P.size>0;let t=co?(c?castTxt('Silencio. El portón se abre sobre un patio lleno de cuerpos. Se reparten los delantales {C?del|de la} capataz: ahora la fábrica es de ustedes.'):r?castTxt('{L} cruza el portón con ustedes. Cerdos y humanos se pierden juntos en el bosque, bajo la lluvia. Nadie vuelve a ser comida.'):'Cruzan el portón juntos. Detrás de ustedes, la sirena sigue sonando y la fábrica sigue funcionando.'):c?castTxt('Silencio. El portón se abre sobre un patio lleno de cuerpos. Te pones el delantal {C?del|de la} capataz: ahora la fábrica es tuya.'):r?castTxt('{L} cruza el portón a tu lado. Cerdos y humanos se pierden juntos en el bosque, bajo la lluvia. Nadie vuelve a ser comida.'):castTxt('Cruzas el portón {P?solo|sola}. Detrás de ti, la sirena sigue sonando y la fábrica sigue funcionando.');
 if(Object.keys(READ).length>=NOTES.length)t+=' Y ahora sabes la verdad sobre la Gran Fiebre.';return t}
/* ---- por paso: porton y salida al patio ---- */
const _pu12=physUpd;physUpd=function(){_pu12();if(S.st!='play')return;
 if(!S.yard&&S.z>20.6){S.yard=1;say('Sales al patio. Llueve. Al fondo, el portón de salida.',300)}
 if(S.alarm&&S.gateP<1){if(NET.role!='client')S.gateP=Math.min(1,S.gateP+1/1500);if(S.gateP>=1){setRect(PGATE,false);say('¡El portón está abierto! ¡Corran!',300)}}
 else if(S.gateP>=1&&walls.indexOf(PGATE)>=0)setRect(PGATE,false)};
/* ---- por cuadro: lluvia, luna, rayos, alarma, barra del jefe ---- */
let _lfT=0,_flash=0;
function inRoof(x,z){for(const r of ROOFS)if(x>r[0]&&x<r[0]+r[2]&&z>r[1]&&z<r[1]+r[3])return true;return false}
const _v11f=v11frame;v11frame=function(){_v11f();const now=performance.now(),dt=Math.min(.1,(now-(_lfT||now))/1000);_lfT=now;
 const out=S.z>20.2&&S.x<30?(inRoof(S.x,S.z)?.2:1):(S.open&&S.z>17.6&&S.x>11&&S.x<18&&S.x<30?.3:0);outF+=(out-outF)*Math.min(1,dt*2.5);
 HEMI.intensity=outF*.32*cfg.bright+_flash*2.4;if(_flash>0)_flash=Math.max(0,_flash-dt*4);$('flash').style.opacity=_flash*.55;scene.fog.density=cfg.fog*(1-outF*.2);
 if(AC){rainInit();if(RAING)RAING.gain.value=(.06+outF*.5)*(S.z>17?1:0)}
 const show=outF>.02||S.z>19;RAIN.visible=show;MOON.visible=show;
 if(show){const ax=RAIN.geometry.attributes.position,a=ax.array,sp=13*dt;for(let i=0;i<RN;i++){const j=i*6;a[j+1]-=sp;a[j+4]-=sp;if(a[j+1]<0){const x=S.x+rnd(-9,9),z=S.z+rnd(-9,9);if(z<20.1||x<0||x>30||inRoof(x,z)){a[j+1]=a[j+4]=-9}else{const y=rnd(2,6);a[j]=x;a[j+1]=y;a[j+2]=z;a[j+3]=x+.03;a[j+4]=y+.45;a[j+5]=z+.03}}}ax.needsUpdate=true;
  MOON.position.set(cam.position.x+7,cam.position.y+11,cam.position.z+15);
  if(--thunderT<=0){thunderT=(TOUCH?20:30)*(15+Math.random()*20);if(outF>.3){_flash=1;setTimeout(()=>{_flash=Math.max(_flash,.6)},120);setTimeout(()=>thunder(.5+outF*.5),700+Math.random()*1200)}}}
 BEAMP.rotation.y=Math.sin(now*.00035)*1.2+Math.PI*.8;GATEG.position.x=-S.gateP*5.8;
 if(S.alarm&&S.gateP<1){$('alarmov').style.opacity=.35+.35*Math.sin(now*.008)}else{$('alarmov').style.opacity=0;if(SIREN&&S.gateP>=1&&!S._sOff){S._sOff=1;setTimeout(()=>{sirenOff();S._sOff=0},6000)}}
 const b=bossE(),bb=$('bossbar');if(b&&b.awake&&S.st=='play'){const f=NET.role=='client'?(S.bossHP==null?1:S.bossHP):Math.max(0,b.hp)/WP.jefe.hp;if(bb.style.display!='block'){bb.style.display='block';bb.firstChild.textContent=castTxt('CAPATAZ {C}').toUpperCase()}bb.lastChild.firstChild.style.width=(f*100)+'%'}else if(bb.style.display!='none')bb.style.display='none'};
/* ---- mapa del patio ---- */
const _dmo12=drawMapOn;drawMapOn=function(cv2,x0,z0,sc,full){_dmo12(cv2,x0,z0,sc,full);if(S.x>30)return;const g=cv2.getContext('2d'),R2=(r,col)=>{g.fillStyle=col;g.fillRect((r[0]-x0)*sc,(r[1]-z0)*sc,Math.max(1,r[2]*sc),Math.max(1,r[3]*sc))};
 PFENCE.forEach(r=>R2(r,'#8a8f96'));PTRUCKS.concat(PCONTS).forEach(r=>R2(r,'#5a4636'));PPENS.forEach(r=>R2(r,'#7a6040'));R2(PGATE,S.gateP>=1?'#30c060':'#c02020');if(walls.indexOf(PBDOOR)>=0)R2(PBDOOR,'#c02020');
 const dot=(x,z,c,r)=>{g.fillStyle=c;g.beginPath();g.arc((x-x0)*sc,(z-z0)*sc,r,0,7);g.fill()};dot(PPANEL[0],PPANEL[1],'#40c0ff',Math.max(3,sc*.3));if(S.card&&!S.cardT)dot(S.card.x,S.card.z,'#ffd030',Math.max(3,sc*.35));const b=bossE();if(b&&b.awake)dot(b.x,b.z,'#ff2020',Math.max(4,sc*.45));
 if(full){g.fillStyle='#40ff80';g.font=Math.max(10,sc*.55|0)+'px Georgia';g.textAlign='center';g.fillText('SALIDA ▼',(15-x0)*sc,(36.9-z0)*sc)}};
