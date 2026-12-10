/* ===================== v18: ajustes (menos sangre en pantalla, silencio en las grabaciones, colisiones rápidas) ===================== */
/* --- sangre en pantalla: menos manchas, solo en los bordes, se limpia más rápido --- */
{const[c,k]=cv(512,288);for(let i=0;i<12;i++){const cx=i%4,a=Math.random()*1.4+[0,1.57,3.14,4.71][cx];const x=256+Math.cos(a)*rnd(250,300),y=144+Math.sin(a)*rnd(150,175);splat(k,x,y,rnd(10,24),.75)}
 bov.style.background='url('+c.toDataURL()+') center/100% 100% no-repeat'}
hurt=function(d){if(S.down||S.st!='play'||S.inv>0)return;S.hp-=d;S.inv=30;S.shk=11;snd(70,.3,.12);pigGate(squeal);const hu=$('hurt');hu.style.opacity=.42;setTimeout(()=>hu.style.opacity=0,170);
 S.bov=Math.min(.5,(S.bov||0)+.12+d/110);const[fx,fz]=fwd();bleed(S.x+fx*.45,.55,S.z+fz*.45,3,fx,fz);if(Math.random()<.5)decal(S.x+rnd(-.4,.4),S.z+rnd(-.4,.4),rnd(.25,.5));if(S.hp<=0)end('over')};
const _bleed18=bleed;bleed=function(x,y,z,n,dx,dz){_bleed18(x,y,z,Math.max(1,Math.ceil(n*.6)),dx,dz)};
/* --- grabaciones: el resto del sonido se apaga por completo mientras suenan --- */
let TAPE18=false;
function tapeMute18(on){TAPE18=on;if(!AC)return;try{const t=AC.currentTime;mg.gain.cancelScheduledValues(t);if(on){mg.gain.setValueAtTime(mg.gain.value,t);mg.gain.linearRampToValueAtTime(0,t+.25)}else{mg.gain.setValueAtTime(mg.gain.value,t);mg.gain.linearRampToValueAtTime(cfg.master,t+.6)}}catch(e){}
 try{if(MUS&&!musFB)MUS.volume=on?0:musLevel();if(musG)musG.gain.value=on?0:(cfg.music==null?.55:cfg.music)}catch(e){}}
const _vst18=vcrStart;vcrStart=function(i){_vst18(i);if(UI.classList.contains('tape')&&!TAPE18)tapeMute18(true)};
const _vsp18=vcrStop;vcrStop=function(){_vsp18();if(TAPE18)tapeMute18(false)};
const _sv18=setVol;setVol=function(){_sv18();if(TAPE18&&AC)try{mg.gain.cancelScheduledValues(AC.currentTime);mg.gain.value=0;if(MUS&&!musFB)MUS.volume=0;if(musG)musG.gain.value=0}catch(e){}};
const _mv18=musVol;musVol=function(){_mv18();if(TAPE18||(typeof BEACH!='undefined'&&BEACH.on))try{if(MUS&&!musFB)MUS.volume=0;if(musG)musG.gain.value=0}catch(e){}};
/* --- colisiones con grilla espacial (el mapa ahora es mucho más grande) --- */
let WV18=0;{const P=walls.push,Sp=walls.splice;walls.push=function(){WV18++;return P.apply(this,arguments)};walls.splice=function(){WV18++;return Sp.apply(this,arguments)}}
const HG18={v:-1,m:new Map()};
function hgBuild18(){HG18.m.clear();for(const w of walls){const x0=Math.floor(w[0]/2),x1=Math.floor((w[0]+w[2])/2),z0=Math.floor(w[1]/2),z1=Math.floor((w[1]+w[3])/2);for(let i=x0;i<=x1;i++)for(let j=z0;j<=z1;j++){const k=i*4096+j;let a=HG18.m.get(k);if(!a)HG18.m.set(k,a=[]);a.push(w)}}HG18.v=WV18}
hit=function(px,pz,r,cr){if(HG18.v!==WV18)hgBuild18();if(!S.open&&px+r>door[0]&&px-r<door[0]+door[2]&&pz+r>door[1]&&pz-r<door[1]+door[3])return true;
 const x0=Math.floor((px-r)/2),x1=Math.floor((px+r)/2),z0=Math.floor((pz-r)/2),z1=Math.floor((pz+r)/2);for(let i=x0;i<=x1;i++)for(let j=z0;j<=z1;j++){const a=HG18.m.get(i*4096+j);if(!a)continue;for(let q=0;q<a.length;q++){const w=a[q];if(!(cr&&w[4]=='L')&&px+r>w[0]&&px-r<w[0]+w[2]&&pz+r>w[1]&&pz-r<w[1]+w[3])return true}}return false};
/* --- sonido de lluvia según el piso: en el ático golpea el techo, en el sótano no se oye --- */
const _v15f18t=v15frame;v15frame=function(){_v15f18t();if(S.bov>0){S.bov=Math.max(0,S.bov-.01);bov.style.opacity=S.bov}
 if(V18.cur=='a'&&S.st=='play')HEMI.intensity=Math.max(HEMI.intensity,.13*cfg.bright);
 if(typeof RAING!='undefined'&&RAING&&S.st=='play'){const r=V18.cur;if(r=='a')RAING.gain.value=.2;else if(r=='g')RAING.gain.value=.05;else if(r=='b'||(S.x>39&&S.x<57))RAING.gain.value=0}};
