/* ===================== v18: texturas de las zonas nuevas ===================== */
const T18S=PERF?256:512;
function tx18(c,rx,ry){const t=toTex(c,rx,ry);return t}
/* papel tapiz de la gerencia: damasco verde arriba, friso de madera abajo (1 textura = 3 m x 3 m) */
function wallpaper18(){const s=T18S,z=s/512,[c,k]=cv(s);
 k.fillStyle='#24331f';k.fillRect(0,0,s,s*2/3);
 const fl=(x,y,r)=>{k.save();k.translate(x,y);k.fillStyle='rgba(120,150,90,.16)';k.strokeStyle='rgba(150,170,110,.22)';k.lineWidth=1.4*z;for(let i=0;i<4;i++){k.rotate(Math.PI/2);k.beginPath();k.moveTo(0,0);k.bezierCurveTo(r*.5,-r*.2,r*.6,-r*.9,0,-r);k.bezierCurveTo(-r*.6,-r*.9,-r*.5,-r*.2,0,0);k.fill();k.stroke()}k.beginPath();k.arc(0,0,r*.18,0,7);k.fill();k.restore()};
 for(let y=28*z;y<s*2/3;y+=56*z)for(let x=0;x<=s;x+=64*z)fl(x+((y/56/z|0)%2)*32*z,y,20*z);
 for(let x=0;x<s;x+=32*z){k.fillStyle='rgba(0,0,0,.06)';k.fillRect(x,0,1.5*z,s*2/3)}
 /* manchas de humedad y despegado */
 for(let i=0;i<7;i++){const x=rnd(0,s),y=rnd(0,s*.5);const g=k.createLinearGradient(0,y,0,y+rnd(60,200)*z);g.addColorStop(0,'rgba(60,45,20,.0)');g.addColorStop(.3,'rgba(70,52,25,.32)');g.addColorStop(1,'rgba(70,52,25,0)');k.fillStyle=g;k.fillRect(x,y,rnd(14,40)*z,rnd(60,200)*z)}
 for(let i=0;i<5;i++)blot(k,rnd(0,s),rnd(0,s*.6),rnd(20,50)*z,'30,22,10',.35);
 for(let i=0;i<3;i++){const x=rnd(0,s),y=rnd(30,s*.55);k.fillStyle='rgba(200,190,150,.5)';k.beginPath();k.moveTo(x,y);k.lineTo(x+rnd(10,30)*z,y+rnd(-8,8)*z);k.lineTo(x+rnd(5,20)*z,y+rnd(20,40)*z);k.fill()}
 /* moldura superior */
 k.fillStyle='#3a2a1a';k.fillRect(0,0,s,10*z);k.fillStyle='rgba(255,220,160,.12)';k.fillRect(0,8*z,s,2*z);
 /* friso de madera */
 const y0=s*2/3;k.fillStyle='#3d2416';k.fillRect(0,y0,s,s-y0);
 for(let i=0;i<60;i++){k.strokeStyle='rgba(20,10,4,'+rnd(.1,.35)+')';k.lineWidth=rnd(.5,1.6)*z;k.beginPath();const yy=rnd(y0,s);k.moveTo(0,yy);k.bezierCurveTo(s*.3,yy+rnd(-4,4)*z,s*.6,yy+rnd(-4,4)*z,s,yy+rnd(-3,3)*z);k.stroke()}
 for(let x=0;x<s;x+=s/4){k.strokeStyle='rgba(0,0,0,.55)';k.lineWidth=3*z;k.strokeRect(x+10*z,y0+18*z,s/4-20*z,s-y0-34*z);k.strokeStyle='rgba(255,210,150,.10)';k.lineWidth=1.5*z;k.strokeRect(x+13*z,y0+21*z,s/4-26*z,s-y0-40*z)}
 k.fillStyle='#2a170c';k.fillRect(0,y0-6*z,s,10*z);k.fillStyle='rgba(255,210,150,.15)';k.fillRect(0,y0-6*z,s,2*z);
 k.fillStyle='#1c0f08';k.fillRect(0,s-12*z,s,12*z);
 /* sangre: manos y chorreadas cerca del piso */
 for(let i=0;i<2;i++){const x=rnd(20,s-20)*1,y=rnd(s*.55,s*.8);splat(k,x,y,rnd(6,12)*z,.55);drip(k,x,y,rnd(30,90)*z,rnd(2,4)*z,.6)}
 noiseL(k,0,0,s,s,9000*z*z,.06);return c}
/* parquet oscuro (1 textura = 2 m x 2 m) */
function parquet18(){const s=T18S,z=s/512,[c,k]=cv(s);const n=8,b=s/n;
 for(let j=0;j<n;j++)for(let i=0;i<n;i++){const h=(i+j)%2==0;for(let p=0;p<4;p++){const v=rnd(-14,14);k.fillStyle='rgb('+(78+v)+','+(46+v*.7|0)+','+(26+v*.5|0)+')';if(h)k.fillRect(i*b,j*b+p*b/4,b,b/4);else k.fillRect(i*b+p*b/4,j*b,b/4,b);
  k.strokeStyle='rgba(0,0,0,.35)';k.lineWidth=1*z;if(h)k.strokeRect(i*b,j*b+p*b/4,b,b/4);else k.strokeRect(i*b+p*b/4,j*b,b/4,b)}
  for(let q=0;q<5;q++){k.strokeStyle='rgba(30,14,6,'+rnd(.08,.25)+')';k.lineWidth=.8*z;k.beginPath();if(h){const yy=j*b+rnd(0,b);k.moveTo(i*b,yy);k.lineTo(i*b+b,yy+rnd(-2,2))}else{const xx=i*b+rnd(0,b);k.moveTo(xx,j*b);k.lineTo(xx+rnd(-2,2),j*b+b)}k.stroke()}}
 for(let i=0;i<14;i++){k.strokeStyle='rgba(200,170,130,'+rnd(.04,.12)+')';k.lineWidth=rnd(.5,1.2)*z;k.beginPath();const x=rnd(0,s),y=rnd(0,s);k.moveTo(x,y);k.lineTo(x+rnd(-60,60)*z,y+rnd(-60,60)*z);k.stroke()}
 for(let i=0;i<6;i++)blot(k,rnd(0,s),rnd(0,s),rnd(20,60)*z,'10,5,2',.35);
 if(Math.random()<.9){const x=rnd(0,s),y=rnd(0,s);splat(k,x,y,rnd(8,16)*z,.45)}
 return c}
/* plafón de oficina manchado (1 textura = 1.2 m) */
function ceilTile18(){const s=PERF?128:256,[c,k]=cv(s);k.fillStyle='#8f8a7c';k.fillRect(0,0,s,s);noiseL(k,0,0,s,s,4000,.12);
 for(let i=0;i<300;i++){k.fillStyle='rgba(40,35,30,.25)';k.fillRect(rnd(0,s),rnd(0,s),1.5,1.5)}
 for(let i=0;i<3;i++)blot(k,rnd(0,s),rnd(0,s),rnd(15,45),'90,70,30',.45);
 k.fillStyle='#4a4640';k.fillRect(0,0,s,4);k.fillRect(0,0,4,s);k.fillRect(0,s/2-2,s,4);k.fillRect(s/2-2,0,4,s);
 if(Math.random()<.5){k.fillStyle='rgba(10,8,6,.9)';k.fillRect(s/2+2,s/2+2,s/2-4,s/2-4)}return c}
/* baldosas blancas sucias (1 textura = 1 m) */
function tiles18(base){const s=PERF?128:256,[c,k]=cv(s);k.fillStyle=base||'#cfd2cc';k.fillRect(0,0,s,s);const n=8,b=s/n;
 for(let j=0;j<n;j++)for(let i=0;i<n;i++){const v=rnd(-12,8);k.fillStyle='rgba('+(v<0?'0,0,0':'255,255,255')+','+Math.abs(v)/80+')';k.fillRect(i*b+1,j*b+1,b-2,b-2)}
 k.fillStyle='rgba(60,55,45,.55)';for(let i=0;i<=n;i++){k.fillRect(i*b-1,0,2,s);k.fillRect(0,i*b-1,s,2)}
 for(let i=0;i<5;i++)blot(k,rnd(0,s),rnd(0,s),rnd(10,40),'70,60,40',.3);if(Math.random()<.7)splat(k,rnd(0,s),rnd(0,s),rnd(6,14),.5);return c}
/* tablones del ático (piso: 1 textura = 2 m) */
function planks18(dark){const s=T18S,z=s/512,[c,k]=cv(s);const n=10,b=s/n;
 for(let i=0;i<n;i++){const v=rnd(-12,12),bs=dark?[58,40,26]:[92,66,42];k.fillStyle='rgb('+(bs[0]+v|0)+','+(bs[1]+v*.8|0)+','+(bs[2]+v*.6|0)+')';k.fillRect(0,i*b,s,b);
  for(let q=0;q<10;q++){k.strokeStyle='rgba(25,12,5,'+rnd(.08,.3)+')';k.lineWidth=rnd(.5,1.5)*z;k.beginPath();const yy=i*b+rnd(2,b-2);k.moveTo(0,yy);k.bezierCurveTo(s*.3,yy+rnd(-3,3),s*.7,yy+rnd(-3,3),s,yy+rnd(-2,2));k.stroke()}
  k.fillStyle='rgba(0,0,0,.6)';k.fillRect(0,i*b,s,1.5*z);const cut=rnd(.2,.8)*s;k.fillRect(cut,i*b,1.5*z,b);
  k.fillStyle='rgba(20,20,20,.8)';for(const x of[cut-8*z,cut+8*z]){k.beginPath();k.arc(x,i*b+b*.3,1.6*z,0,7);k.arc(x,i*b+b*.7,1.6*z,0,7);k.fill()}}
 for(let i=0;i<8;i++)blot(k,rnd(0,s),rnd(0,s),rnd(30,80)*z,'160,150,130',dark?.06:.12);noiseL(k,0,0,s,s,6000*z*z,.07);return c}
/* lienzos: retratos de la gerencia */
function painting18(kind){const W=256,H=320,[c,k]=cv(W,H);const g=k.createLinearGradient(0,0,0,H);g.addColorStop(0,'#2a1c12');g.addColorStop(1,'#0e0906');k.fillStyle=g;k.fillRect(0,0,W,H);
 if(kind=='F'){/* esquema del Proyecto Fiebre */k.fillStyle='#d8d0b8';k.fillRect(14,14,W-28,H-28);k.strokeStyle='#5a1a10';k.lineWidth=3;k.beginPath();k.arc(W/2,H*.42,62,0,7);k.stroke();for(let i=0;i<14;i++){const a=i/14*6.283;k.beginPath();k.moveTo(W/2+Math.cos(a)*62,H*.42+Math.sin(a)*62);k.lineTo(W/2+Math.cos(a)*84,H*.42+Math.sin(a)*84);k.stroke();k.beginPath();k.arc(W/2+Math.cos(a)*88,H*.42+Math.sin(a)*88,5,0,7);k.stroke()}
  k.fillStyle='#5a1a10';k.font='bold 22px Georgia';k.textAlign='center';k.fillText('PROYECTO',W/2,H*.78);k.fillText('FIEBRE',W/2,H*.86);k.font='12px Georgia';k.fillText('cepa F-7 · uso interno',W/2,H*.92);splat(k,W*.8,H*.2,9,.5);return c}
 const bg=kind=='C'?'#3a1210':'#1a2a20';k.fillStyle=bg;k.fillRect(14,14,W-28,H-28);
 const cx=W/2,cy=H*.4;/* traje */k.fillStyle='#141418';k.beginPath();k.moveTo(cx-95,H-14);k.quadraticCurveTo(cx-90,cy+70,cx,cy+60);k.quadraticCurveTo(cx+90,cy+70,cx+95,H-14);k.fill();
 k.fillStyle='#e8e0d0';k.beginPath();k.moveTo(cx-22,cy+62);k.lineTo(cx,H-60);k.lineTo(cx+22,cy+62);k.fill();k.fillStyle=kind=='C'?'#202020':'#8a1a14';k.beginPath();k.moveTo(cx-7,cy+66);k.lineTo(cx+7,cy+66);k.lineTo(cx+4,H-70);k.lineTo(cx,H-60);k.lineTo(cx-4,H-70);k.fill();
 /* cabeza de cerdo */const sk=k.createRadialGradient(cx-10,cy-20,10,cx,cy,90);sk.addColorStop(0,'#e8a8a0');sk.addColorStop(1,'#8a4a44');k.fillStyle=sk;k.beginPath();k.ellipse(cx,cy,62,70,0,0,7);k.fill();
 k.beginPath();k.moveTo(cx-55,cy-40);k.lineTo(cx-70,cy-95);k.lineTo(cx-25,cy-62);k.fill();k.beginPath();k.moveTo(cx+55,cy-40);k.lineTo(cx+70,cy-95);k.lineTo(cx+25,cy-62);k.fill();
 k.fillStyle='#c87a74';k.beginPath();k.ellipse(cx,cy+22,30,22,0,0,7);k.fill();k.fillStyle='#3a1210';k.beginPath();k.ellipse(cx-10,cy+22,5,8,0,0,7);k.ellipse(cx+10,cy+22,5,8,0,0,7);k.fill();
 k.fillStyle='#0a0606';k.beginPath();k.arc(cx-24,cy-14,6,0,7);k.arc(cx+24,cy-14,6,0,7);k.fill();k.fillStyle='rgba(255,240,200,.8)';k.fillRect(cx-26,cy-17,2,2);k.fillRect(cx+22,cy-17,2,2);
 if(kind=='G2'){k.fillStyle='rgba(120,0,0,.85)';k.beginPath();k.arc(cx-24,cy-14,9,0,7);k.fill();drip(k,cx-24,cy-8,60,3,.8);k.strokeStyle='rgba(30,10,5,.9)';k.lineWidth=4;k.beginPath();k.moveTo(cx-80,cy-60);k.lineTo(cx+60,cy+90);k.stroke()}
 k.strokeStyle='rgba(0,0,0,.25)';for(let i=0;i<60;i++){k.lineWidth=rnd(.5,1.5);k.beginPath();const x=rnd(14,W-14),y=rnd(14,H-14);k.moveTo(x,y);k.lineTo(x+rnd(-20,20),y+rnd(-4,4));k.stroke()}
 k.fillStyle='rgba(255,230,180,.08)';k.fillRect(14,14,W-28,40);return c}
/* lomos de libros */
function books18(){const s=PERF?128:256,[c,k]=cv(s);let x=0;while(x<s){const w=rnd(6,16)*s/256,cl=['#5a1a14','#1a2a4a','#2a3a1a','#4a3a1a','#3a1a3a','#6a5a3a','#1a1a1a'][Math.random()*7|0];k.fillStyle=cl;k.fillRect(x,0,w,s);k.fillStyle='rgba(255,220,150,.35)';k.fillRect(x,s*.15,w,2);k.fillRect(x,s*.82,w,2);k.fillStyle='rgba(0,0,0,.4)';k.fillRect(x+w-1,0,1,s);x+=w}noiseL(k,0,0,s,s,1500,.1);return c}
/* alfombra persa gastada */
function rug18(col){const W=256,H=160,[c,k]=cv(W,H);k.fillStyle=col||'#5a1410';k.fillRect(0,0,W,H);k.strokeStyle='#c8a050';k.lineWidth=4;k.strokeRect(10,10,W-20,H-20);k.strokeStyle='#1a1a3a';k.lineWidth=6;k.strokeRect(22,22,W-44,H-44);
 k.fillStyle='rgba(200,160,80,.5)';for(let i=0;i<5;i++){k.save();k.translate(W/2,H/2);k.rotate(i/5*3.14);k.beginPath();k.ellipse(0,0,50,14,0,0,7);k.fill();k.restore()}
 for(let i=0;i<10;i++)blot(k,rnd(0,W),rnd(0,H),rnd(10,30),'0,0,0',.25);splat(k,rnd(40,W-40),rnd(30,H-30),10,.6);noiseL(k,0,0,W,H,4000,.1);return c}
/* estática de monitores CRT (animada) */
const SCR18=(()=>{const W=64,H=48,[c,k]=cv(W,H);const t=new THREE.CanvasTexture(c);t.minFilter=THREE.LinearFilter;return{c,k,t,W,H,n:0}})();
function scr18Tick(){const s=SCR18;if(++s.n%4)return;const id=s.k.createImageData(s.W,s.H),d=id.data;const band=(performance.now()/40)%s.H;
 for(let y=0;y<s.H;y++){const b=Math.abs(y-band)<3?60:0;for(let x=0;x<s.W;x++){const v=Math.random()*150+b|0,i=(y*s.W+x)*4;d[i]=v*.75;d[i+1]=v;d[i+2]=v*.8;d[i+3]=255}}s.k.putImageData(id,0,0);
 s.k.fillStyle='rgba(255,40,30,.9)';s.k.font='8px monospace';s.k.fillText('REC',3,9);s.t.needsUpdate=true}
/* cartel de advertencia */
function warn18(t,col,bg){const c=document.createElement('canvas');c.width=256;c.height=128;const k=c.getContext('2d');k.fillStyle=bg||'#c8a020';k.fillRect(0,0,256,128);k.fillStyle='#111';for(let i=-8;i<40;i++){k.save();k.beginPath();k.rect(0,0,256,14);k.rect(0,114,256,14);k.clip();k.translate(i*18,0);k.rotate(.6);k.fillRect(0,-20,8,60);k.restore()}
 k.fillStyle=col||'#111';k.font='bold 24px Arial';k.textAlign='center';const ls=t.split('|');ls.forEach((s,i)=>k.fillText(s,128,(ls.length>1?56:72)+i*30));noiseL(k,0,0,256,128,800,.15);return c}
