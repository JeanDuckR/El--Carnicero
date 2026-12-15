/* ===================== v22: música adaptable y efectos de sonido nuevos =====================
   Todo se sintetiza en vivo con WebAudio (ya no hay MP3 de música: build.py lo quita).
   Capas:
   - Zumbido grave en Sol (encaja con el zumbido de 48/51 Hz de la fábrica) con filtro que respira.
   - Tono de Shepard-Risset: 9 senos separados por octavas bajo una campana en frecuencia logarítmica;
     al deslizarlos todos a la vez parece que suben (o bajan) para siempre. Explorando baja despacio;
     con enemigos alertados sube, y en los jefes sube rápido.
   - Caja de música: melodía propia en Sol menor con tritono y segunda menor, desafinada, con eco
     una octava abajo y a veces "se le acaba la cuerda" (se frena y baja de tono).
   - Persecución y jefes: bombo como latido, golpes metálicos y un ostinato grave en 5/4.
   - Golpe de acorde disonante cuando un enemigo te descubre.
   - Reverberación compartida: los efectos de sonido suenan según la sala (sótano con más eco). */
const MZ22={st:'',t:0,dang:0,danS:0,boss:0,next:0,mi:0,rest:0,wind:0,windK:1,ph:0,rate:-.02,shep:0,
 sp:[],bt:0,bstep:0,stingT:-99,duck:1,duckT:0,lastAl:0,zone:'',tick:0,lvl:4.5};
const MB22={mel:[[74,1],[70,1],[67,2],[69,1],[70,.5],[69,.5],[66,2],[67,1],[74,1],[75,2],[74,1],[73,1],[67,2],
 [70,1],[69,1],[68,1],[67,1],[75,1],[74,.5],[72,.5],[70,1],[69,1],[66,1],[67,1],[73,1],[74,1],[67,3]],
 bars:[4,4,4,4,4,4,4,4],bass:[43,38,48,49,39,48,38,43],
 ost:[43,0,43,44,0,43,0,42,43,0]};
function mzF22(m){return 440*Math.pow(2,(m-69)/12)}
function mzIR22(sec,dark){const sr=AC.sampleRate,n=Math.floor(sr*sec),b=AC.createBuffer(2,n,sr);
 for(let c=0;c<2;c++){const d=b.getChannelData(c);let lp=0;for(let i=0;i<n;i++){const t=i/sr,k=Math.min(.985,dark+t*.22);lp=lp*k+(Math.random()*2-1)*(1-k);
  d[i]=lp*Math.pow(1-i/n,2.4)*(t<.01?t/.01:1)*(1+k*6)}}return b}
function mzInit22(){if(MZ22.mb||!ac())return false;
 try{
 const rv=MZ22.rv=AC.createConvolver();rv.buffer=mzIR22(3.2,.3);const ro=AC.createGain();ro.gain.value=.55;rv.connect(ro);ro.connect(mg);
 MZ22.mb=AC.createGain();MZ22.vol=AC.createGain();MZ22.vol.gain.value=0;MZ22.mb.connect(MZ22.vol);MZ22.vol.connect(mg);
 MZ22.mwet=AC.createGain();MZ22.mwet.gain.value=0;MZ22.vol.connect(MZ22.mwet);MZ22.mwet.connect(rv);
 MZ22.xwet=AC.createGain();MZ22.xwet.gain.value=.9;MZ22.xwet.connect(MZ22.mwet);
 /* efectos y voces humanas: un poco de sala según dónde estás */
 MZ22.fx=AC.createGain();MZ22.fx.gain.value=.25;bs.sfx.connect(MZ22.fx);bs.hum.connect(MZ22.fx);MZ22.fx.connect(rv);
 /* zumbido */
 const dg=MZ22.dg=AC.createGain();dg.gain.value=0;const lp=MZ22.dlp=AC.createBiquadFilter();lp.type='lowpass';lp.frequency.value=240;lp.Q.value=3;lp.connect(dg);dg.connect(MZ22.mb);
 const lfo=AC.createOscillator(),lg=AC.createGain();lfo.frequency.value=.07;lg.gain.value=110;lfo.connect(lg);lg.connect(lp.frequency);lfo.start();
 [[49,'sawtooth',.3,-7],[49,'sawtooth',.3,8],[98,'triangle',.25,0],[147,'sine',.06,4]].forEach(([f,ty,a,dt])=>{const o=AC.createOscillator();o.type=ty;o.frequency.value=f;o.detune.value=dt;const g=AC.createGain();g.gain.value=a;o.connect(g);g.connect(lp);o.start()});
 const ab=AC.createOscillator();ab.type='sawtooth';ab.frequency.value=mzF22(32);MZ22.abg=AC.createGain();MZ22.abg.gain.value=0;ab.connect(MZ22.abg);MZ22.abg.connect(lp);ab.start();
 /* tono de Shepard */
 const sg=MZ22.sg=AC.createGain();sg.gain.value=0;const sh=AC.createBiquadFilter();sh.type='highpass';sh.frequency.value=45;sg.connect(sh);sh.connect(MZ22.mb);sh.connect(MZ22.xwet);
 for(let k=0;k<9;k++){const o=AC.createOscillator();o.type=k%3==1?'triangle':'sine';const g=AC.createGain();g.gain.value=0;o.connect(g);g.connect(sg);o.start();MZ22.sp.push({o,g,k,p:-1})}
 /* caja de música: vibrato de cinta (retardo modulado) */
 const bx=MZ22.bx=AC.createGain();bx.gain.value=.0;const dl=AC.createDelay(.1);dl.delayTime.value=.014;const wl=AC.createOscillator(),wg=AC.createGain();wl.frequency.value=.33;wg.gain.value=.0022;wl.connect(wg);wg.connect(dl.delayTime);wl.start();
 const bh=AC.createBiquadFilter();bh.type='highpass';bh.frequency.value=180;bx.connect(dl);dl.connect(bh);bh.connect(MZ22.mb);bh.connect(MZ22.xwet);
 /* percusión y ostinato */
 MZ22.pg=AC.createGain();MZ22.pg.gain.value=0;MZ22.pg.connect(MZ22.mb);const pw=AC.createGain();pw.gain.value=.35;MZ22.pg.connect(pw);pw.connect(MZ22.mwet);
 /* limitador suave a la salida: nada satura aunque suenen jefe, gritos y música juntos */
 if(!MZ22.lim){MZ22.lim=AC.createDynamicsCompressor();const L=MZ22.lim;L.threshold.value=-7;L.knee.value=5;L.ratio.value=12;L.attack.value=.003;L.release.value=.25;try{mg.disconnect(AC.destination)}catch(e){try{mg.disconnect()}catch(e2){}}mg.connect(L);L.connect(AC.destination)}
 MZ22.next=AC.currentTime+.5;MZ22.bt=AC.currentTime+.2;
 }catch(e){console.warn(e);return false}
 return true}
/* --- instrumentos --- */
function mzBell22(m,t,v,det,out){const f=mzF22(m)*Math.pow(2,(det||0)/1200),g=AC.createGain();g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(v,t+.004);g.gain.exponentialRampToValueAtTime(v*.22,t+.4);g.gain.exponentialRampToValueAtTime(.0001,t+2.8);g.connect(out||MZ22.bx);
 [[1,1,2.8],[2,.3,1.1],[3,.12,.7],[4.17,.08,.45],[5.43,.05,.3]].forEach(([r,a,d])=>{const o=AC.createOscillator();o.frequency.value=f*r;const og=AC.createGain();og.gain.setValueAtTime(a,t);og.gain.exponentialRampToValueAtTime(.0001,t+d);o.connect(og);og.connect(g);o.start(t);o.stop(t+2.9)})}
function mzKick22(t,v){const o=AC.createOscillator(),g=AC.createGain();o.frequency.setValueAtTime(120,t);o.frequency.exponentialRampToValueAtTime(36,t+.13);g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.0001,t+.5);o.connect(g);g.connect(MZ22.pg);o.start(t);o.stop(t+.55)}
function mzMetal22(t,v,f){const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const b=AC.createBiquadFilter();b.type='bandpass';b.frequency.value=f;b.Q.value=22;const b2=AC.createBiquadFilter();b2.type='bandpass';b2.frequency.value=f*1.47;b2.Q.value=30;
 const g=AC.createGain();g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.0001,t+.9);n.connect(b);n.connect(b2);b.connect(g);b2.connect(g);g.connect(MZ22.pg);n.start(t);n.stop(t+.95)}
function mzBass22(m,t,d,v){const o=AC.createOscillator(),o2=AC.createOscillator();o.type='sawtooth';o2.type='square';o.frequency.value=mzF22(m);o2.frequency.value=mzF22(m)/2;o2.detune.value=6;
 const f=AC.createBiquadFilter();f.type='lowpass';f.Q.value=7;f.frequency.setValueAtTime(140,t);f.frequency.exponentialRampToValueAtTime(1500,t+.03);f.frequency.exponentialRampToValueAtTime(160,t+d);
 const g=AC.createGain();g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(v,t+.01);g.gain.exponentialRampToValueAtTime(.0001,t+d);o.connect(f);o2.connect(f);f.connect(g);g.connect(MZ22.pg);o.start(t);o2.start(t);o.stop(t+d+.05);o2.stop(t+d+.05)}
function mzSting22(){if(!MZ22.mb)return;const t=AC.currentTime;
 const n=AC.createBufferSource();n.buffer=noise();n.loop=true;const nf=AC.createBiquadFilter();nf.type='bandpass';nf.Q.value=1.2;nf.frequency.setValueAtTime(400,t);nf.frequency.exponentialRampToValueAtTime(5000,t+.35);
 const ng=AC.createGain();ng.gain.setValueAtTime(.0001,t);ng.gain.exponentialRampToValueAtTime(.25,t+.33);ng.gain.exponentialRampToValueAtTime(.0001,t+.5);n.connect(nf);nf.connect(ng);ng.connect(MZ22.mb);ng.connect(MZ22.xwet);n.start(t);n.stop(t+.55);
 [67,68,73,74,79].forEach((m,i)=>{const o=AC.createOscillator();o.type='sawtooth';o.frequency.value=mzF22(m);o.detune.value=(Math.random()-.5)*30;const f=AC.createBiquadFilter();f.type='lowpass';f.frequency.value=2600;
  const g=AC.createGain();g.gain.setValueAtTime(.0001,t+.3);g.gain.exponentialRampToValueAtTime(.06,t+.36);g.gain.exponentialRampToValueAtTime(.0001,t+2.2);o.connect(f);f.connect(g);g.connect(MZ22.mb);g.connect(MZ22.xwet);o.start(t+.3);o.stop(t+2.3)});
 mzKick22(t+.32,.7)}
/* --- estado del juego -> intensidad --- */
function mzState22(){if(!S)return'menu';if(S.st=='title')return'menu';if(S.st!='play')return'end';if(typeof BEACH!='undefined'&&BEACH.on)return'mute';
 let dang=0,boss=0;for(const e of S.en){if(!e||e.hp<=0)continue;const d=Math.hypot(S.x-e.x,S.z-e.z);
  if(e.t=='jefe'&&(e.intro||d<16))boss=1;else if(e.b2&&e.aw&&d<40)boss=1;
  if(e.al>0&&d<24)dang=Math.max(dang,.45+.55*(1-d/24));else if(d<9)dang=Math.max(dang,.3*(1-d/9))}
 if(typeof inSafe21=='function'&&inSafe21(S.x,S.z))dang=0;
 if(S.hp<30)dang=Math.max(dang,.35);MZ22.dang=dang;MZ22.boss=boss;
 return boss?'boss':dang>.42?'chase':typeof inSafe21=='function'&&inSafe21(S.x,S.z)?'safe':'explore'}
function mzZone22(){if(!S||S.st!='play')return .22;const x=S.x,z=S.z;if(x>=38&&x<=58)return .62;if(x>=114)return .3;if(x>=68&&x<=102)return .2;if(z>20&&x<32)return .1;return .28}
/* --- programador (cada 50 ms) --- */
function mzLoop22(){if(!MZ22.mb||!AC||AC.state!='running')return;const t=AC.currentTime,dt=Math.min(.2,Math.max(0,t-(MZ22.t||t)));MZ22.t=t;
 const st=mzState22();if(st!=MZ22.st){MZ22.st=st;if(st=='chase'&&t-MZ22.stingT>14){MZ22.stingT=t;mzSting22()}}
 MZ22.danS+=(MZ22.dang-MZ22.danS)*Math.min(1,dt*1.5);const D=MZ22.danS,B=st=='boss';
 /* volumen general de la música */
 const tape=typeof TAPE18!='undefined'&&TAPE18,mus=cfg.music==null?.55:cfg.music;
 if(MZ22.duckT<t)MZ22.duck=Math.min(1,MZ22.duck+dt*.8);
 const vol=st=='mute'||tape?0:mus*MZ22.duck*MZ22.lvl;MZ22.vol.gain.setTargetAtTime(vol,t,.25);MZ22.mwet.gain.setTargetAtTime(st=='mute'?0:.55,t,.3);
 MZ22.fx.gain.setTargetAtTime(mzZone22(),t,.8);
 /* zumbido */
 MZ22.dg.gain.setTargetAtTime(st=='menu'?.035:st=='end'?.035:.045+D*.04+(B?.04:0),t,.8);MZ22.abg.gain.setTargetAtTime(D*.28+(B?.3:0),t,.6);
 /* Shepard */
 const rate=B?.2:st=='chase'?.05+D*.11:st=='safe'?-.008:st=='menu'?-.012:-.02,lv=B?.1:st=='chase'?.06+D*.05:st=='safe'?.0:st=='menu'?.03:st=='end'?.035:.045+D*.04;
 MZ22.rate+=(rate-MZ22.rate)*Math.min(1,dt*.7);MZ22.shep+=(lv-MZ22.shep)*Math.min(1,dt*.9);MZ22.ph=((MZ22.ph+MZ22.rate*dt)%9+9)%9;
 for(const s of MZ22.sp){const p=(s.k+MZ22.ph)%9,f=16.35*Math.pow(2,p),w=Math.pow(.5-.5*Math.cos(2*Math.PI*p/9),1.6);
  if(s.p>=0&&Math.abs(p-s.p)>4)s.o.frequency.setValueAtTime(f,t);else s.o.frequency.setTargetAtTime(f,t,.05);s.p=p;s.g.gain.setTargetAtTime(w*MZ22.shep,t,.08)}
 /* caja de música */
 const mbOn=st=='menu'||st=='explore'||st=='safe'||st=='end';MZ22.bx.gain.setTargetAtTime(mbOn?(st=='safe'?.12:.16):0,t,mbOn?1.2:.4);
 if(mbOn){const bpm=st=='end'?50:st=='safe'?60:66,beat=60/bpm;
  while(MZ22.next<t+.35){if(MZ22.rest>0){MZ22.next+=MZ22.rest;MZ22.rest=0;continue}
   const N=MB22.mel[MZ22.mi],last=MZ22.mi>=MB22.mel.length-1,late=MZ22.mi>=MB22.mel.length-8;
   if(MZ22.mi==0){MZ22.wind=Math.random()<(st=='end'?.6:.3);MZ22.windK=1;MZ22.beatN=0}
   const k=MZ22.wind&&late?(MZ22.windK*=1.09):1,det=(Math.random()-.5)*14-(k-1)*70,d=N[1]*beat*k*(1+(Math.random()-.5)*.06);
   mzBell22(N[0],MZ22.next,.5,det);mzBell22(N[0]-12,MZ22.next+beat*.33*k,.16,det-22);
   if(MZ22.beatN%4==0)mzBell22(MB22.bass[(MZ22.beatN/4|0)%8],MZ22.next,.32,det-8);
   MZ22.beatN+=N[1];MZ22.next+=d;MZ22.mi++;
   if(last){MZ22.mi=0;MZ22.rest=st=='menu'?4+Math.random()*4:st=='end'?6+Math.random()*5:8+Math.random()*12}}}
 else MZ22.next=Math.max(MZ22.next,t+1.5);
 /* persecución y jefes: bombo, metal y ostinato */
 const pOn=B||st=='chase';MZ22.pg.gain.setTargetAtTime(pOn?(B?.3:.14+D*.14):0,t,pOn?.4:1.2);
 if(pOn){const step=60/(B?138:104+D*30)/2;
  while(MZ22.bt<t+.3){const i=MZ22.bstep%10,m=MB22.ost[i];
   if(i==0||i==5)mzKick22(MZ22.bt,B?.9:.75);if(!B&&(i==3||i==8))mzKick22(MZ22.bt,.45);
   if(B&&(i==2||i==7))mzMetal22(MZ22.bt,.5,1700+Math.random()*900);if(!B&&i==7&&Math.random()<.5)mzMetal22(MZ22.bt,.28,2300);
   if(B&&m)mzBass22(m,MZ22.bt,step*1.7,.32);else if(!B&&m&&i<3&&D>.7)mzBass22(m,MZ22.bt,step*1.4,.18);
   MZ22.bstep++;MZ22.bt+=step}}
 else MZ22.bt=Math.max(MZ22.bt,t+.2)}
setInterval(()=>{try{mzLoop22()}catch(e){console.warn(e)}},50);
/* la música vieja ya no existe: arrancar, parar y volumen controlan el motor nuevo */
musPlay=function(){musOn=true;if(document.hidden)return;if(mzInit22()||MZ22.mb){try{if(AC.state=='suspended')AC.resume()}catch(e){}}};
musStop=function(){};
const _mv22=musVol;musVol=function(){_mv22();if(MZ22.mb&&AC)try{MZ22.vol.gain.setTargetAtTime((cfg.music==null?.55:cfg.music)*MZ22.duck,AC.currentTime,.1)}catch(e){}};
/* la música baja mientras habla alguien dentro del juego */
function mzDuck22(sec,k){MZ22.duck=Math.min(MZ22.duck,k==null?.3:k);MZ22.duckT=Math.max(MZ22.duckT,(AC?AC.currentTime:0)+sec)}
const _vl22=vl19;vl19=function(k){const a=_vl22(k);if(a){mzDuck22(4);a.addEventListener('loadedmetadata',()=>{if(isFinite(a.duration))mzDuck22(a.duration+.3)})}return a};

/* --- efectos de sonido: antes todos eran una onda de sierra; ahora cada tono suena a algo --- */
function sndOut22(g,wet){g.connect(bs.sfx)}
snd=function(f,t,v){if(!ac())return;v=(v||.05)*1.7;t=Math.max(.03,t||.1);const T=AC.currentTime,g=AC.createGain();sndOut22(g);
 try{
 if(f<=66){/* golpe grave, latido, caída pesada */
  const o=AC.createOscillator();o.frequency.setValueAtTime(f*2.6,T);o.frequency.exponentialRampToValueAtTime(f*.8,T+Math.min(.14,t*.6));
  g.gain.setValueAtTime(v*3.2,T);g.gain.exponentialRampToValueAtTime(.0001,T+t+.12);o.connect(g);o.start(T);o.stop(T+t+.15);
  const n=AC.createBufferSource();n.buffer=noise();const lf=AC.createBiquadFilter();lf.type='lowpass';lf.frequency.value=260;const ng=AC.createGain();ng.gain.setValueAtTime(v*2.4,T);ng.gain.exponentialRampToValueAtTime(.0001,T+.07);n.connect(lf);lf.connect(ng);ng.connect(g);n.start(T);n.stop(T+.08)}
 else if(f<=150){/* impacto, daño, puerta pesada */
  const o=AC.createOscillator(),o2=AC.createOscillator();o.type='triangle';o2.type='sawtooth';o.frequency.setValueAtTime(f*1.9,T);o.frequency.exponentialRampToValueAtTime(f*.6,T+t);o2.frequency.setValueAtTime(f,T);o2.frequency.exponentialRampToValueAtTime(f*.5,T+t);
  const lp=AC.createBiquadFilter();lp.type='lowpass';lp.frequency.setValueAtTime(1800,T);lp.frequency.exponentialRampToValueAtTime(200,T+t);lp.Q.value=2;
  g.gain.setValueAtTime(v*2.2,T);g.gain.exponentialRampToValueAtTime(.0001,T+t);o.connect(lp);o2.connect(lp);lp.connect(g);o.start(T);o2.start(T);o.stop(T+t+.02);o2.stop(T+t+.02);
  const n=AC.createBufferSource();n.buffer=noise();const bp=AC.createBiquadFilter();bp.type='bandpass';bp.frequency.value=f*5;bp.Q.value=.9;const ng=AC.createGain();ng.gain.setValueAtTime(v*3,T);ng.gain.exponentialRampToValueAtTime(.0001,T+.1);n.connect(bp);bp.connect(ng);ng.connect(g);n.start(T);n.stop(T+.12)}
 else if(f<=520){/* madera, golpe seco, mecanismo */
  const o=AC.createOscillator();o.type='square';o.frequency.setValueAtTime(f*1.3,T);o.frequency.exponentialRampToValueAtTime(f*.7,T+t*.5);const bp=AC.createBiquadFilter();bp.type='bandpass';bp.frequency.value=f*2.2;bp.Q.value=3;
  g.gain.setValueAtTime(v*2,T);g.gain.exponentialRampToValueAtTime(.0001,T+t);o.connect(bp);bp.connect(g);o.start(T);o.stop(T+t+.02);
  const n=AC.createBufferSource();n.buffer=noise();const hp=AC.createBiquadFilter();hp.type='bandpass';hp.frequency.value=f*4;hp.Q.value=2;const ng=AC.createGain();ng.gain.setValueAtTime(v*2.5,T);ng.gain.exponentialRampToValueAtTime(.0001,T+.05);n.connect(hp);hp.connect(ng);ng.connect(g);n.start(T);n.stop(T+.06)}
 else if(f<=1500){/* metal, llaves, interfaz: campana metálica */
  const c=AC.createOscillator(),m=AC.createOscillator(),mi=AC.createGain();c.frequency.value=f;m.frequency.value=f*1.414;mi.gain.setValueAtTime(f*1.6,T);mi.gain.exponentialRampToValueAtTime(f*.05,T+t);m.connect(mi);mi.connect(c.frequency);
  g.gain.setValueAtTime(.0001,T);g.gain.linearRampToValueAtTime(v*1.5,T+.004);g.gain.exponentialRampToValueAtTime(.0001,T+t+.15);c.connect(g);c.start(T);m.start(T);c.stop(T+t+.2);m.stop(T+t+.2)}
 else{/* tic, chispa, moneda */
  const o=AC.createOscillator();o.frequency.setValueAtTime(f,T);o.frequency.exponentialRampToValueAtTime(f*1.08,T+t);g.gain.setValueAtTime(.0001,T);g.gain.linearRampToValueAtTime(v*1.4,T+.003);g.gain.exponentialRampToValueAtTime(.0001,T+t+.05);o.connect(g);o.start(T);o.stop(T+t+.08);
  const n=AC.createBufferSource();n.buffer=noise();const hp=AC.createBiquadFilter();hp.type='highpass';hp.frequency.value=3500;const ng=AC.createGain();ng.gain.setValueAtTime(v*1.6,T);ng.gain.exponentialRampToValueAtTime(.0001,T+.03);n.connect(hp);hp.connect(ng);ng.connect(g);n.start(T);n.stop(T+.04)}
 }catch(e){}};
