/* ===================== v19: retratos de los cerdos que graban cintas =====================
   Mismo sistema de relieve de la v17 (pr2Op, pr2Mask, pr2Shade). Una cabeza de cerdo reutilizable
   (pr2PigHead) con variantes de ojos, cejas, boca y orejas, un cuerpo base (pr2PigBody) y luego
   la ropa y los objetos de cada personaje:
   javier = Javier Simpape, el Operario 47 (delantal, manzana)
   capataz = Zahir Robinson (gorra, impermeable mojado, garrote, tarjeta del portón)
   menz = Alonso Menz, gerente (traje, monóculo, puro, copa de vino)
   dante = Benjamín Pérez, seguridad (gorra de guardia, placa, radio, linterna desde abajo)
   julio = Alonso Pezuña, contador (visera verde, lentes, libro de cuentas) */
function p19(C){const O=s=>pr2Op(C,s);return{O,sym:f=>{f(1);f(-1)},X:(sd,x)=>300+sd*(x-300),
 M:(draw,col,amt,o)=>pr2PaintMask(C,pr2Mask(C,draw),col,amt,o),
 ring:(cx,cy,rx,ry,r,z,h,c,m,sp)=>{const pts=[];for(let i=0;i<=28;i++){const a=i/28*6.2832;pts.push([cx+Math.cos(a)*rx,cy+Math.sin(a)*ry,r,z])}O({t:pts,h,c,m,sp,op:'max'})}}}
/* dedo grueso con pezuña oscura en la punta: p=[[x,y,z],...] */
function p19Fing(C,p,r,SK){pr2Op(C,{t:p.map(q=>[q[0],q[1],r,q[2]]),h:r*1.1,c:SK,op:'max'});const a=p[p.length-2],b=p[p.length-1],dx=b[0]-a[0],dy=b[1]-a[1],l=Math.hypot(dx,dy)||1;
 pr2Op(C,{e:[b[0]+dx/l*r*.7,b[1]+dy/l*r*.7,r*.9,r*.85,Math.atan2(dy,dx)],z:b[2]+r*.3,h:r*.9,c:[.12,.09,.08],m:7,sp:.6,op:'max'})}
function p19Star(x,cx,cy,r){x.beginPath();for(let i=0;i<10;i++){const a=-Math.PI/2+i*Math.PI/5,rr=i%2?r*.45:r;x.lineTo(cx+Math.cos(a)*rr,cy+Math.sin(a)*rr)}x.closePath();x.fill()}
/* cuerpo base: torso, hombros y brazos colgando, con la ropa en el color CL */
function pr2PigBody(C,o){const{O,sym,X}=p19(C),CL=o.CL,f=o.fat==null?1:o.fat,m=o.m==null?4:o.m,sp=o.sp;
 O({e:[300,660,150+46*f,210],h:60+14*f,c:CL,m,sp,op:'max'});
 sym(sd=>{O({e:[X(sd,150-22*f),520,52+10*f,46+6*f],z:10,h:48,c:CL,m,sp,op:'smax',k:24});
  O({t:[[X(sd,124-28*f),540,44+8*f,40],[X(sd,112-28*f),700,48+8*f,46],[X(sd,118-28*f),800,50+8*f,46]],h:38,c:CL,m,sp,op:'smax',k:14})})}
/* cabeza de cerdo con variantes */
function pr2PigHead(C,o){const{O,sym,X,M}=p19(C),SK=o.SK,SKD=[SK[0]*.77,SK[1]*.71,SK[2]*.76],f=o.fat==null?1:o.fat,lk=o.look||[0,0],er=o.eyeR||[15,13],bw=Array.isArray(o.brow)?o.brow:[o.brow||0,o.brow||0];
 /* cuello, cabeza, mofletes y papada */
 O({t:[[300,430,58+24*f,20],[300,500,66+26*f,10]],h:44,c:SK,op:'smax',k:30});
 O({e:[300,296,112+14*f,124+8*f],z:50,h:92,c:SK,op:'smax',k:34});
 O({e:[300,356,100+18*f,92+6*f],z:46,h:80,c:SK,op:'smax',k:34});
 sym(sd=>{O({e:[X(sd,226-4*f),362,58+16*f,52+12*f],h:12+12*f});O({e:[X(sd,250),300,40,30],h:6})});
 if(f>.3)O({e:[300,418,74+26*f,36+10*f],z:30,h:52+12*f,c:SK,op:'smax',k:30});
 if(o.gaunt)sym(sd=>{O({e:[X(sd,232),346,26,30],h:-7});O({e:[X(sd,232),350,28,32],c:SKD,a:.35,op:'paint'})});
 O({t:[[216,405,8,0],[300,438,9,0],[384,405,8,0]],h:-4*Math.max(.3,f)});
 /* orejas: paradas o caídas; una puede estar desgarrada */
 sym(sd=>{if(o.ears=='up'){O({e:[X(sd,190),148,30,58,sd*-.5],z:62,h:22,c:SK,op:'max'});O({e:[X(sd,192),156,17,38,sd*-.5],h:-7});O({e:[X(sd,192),156,19,40,sd*-.5],c:[.78,.38,.4],a:.5,op:'paint'})}
  else{O({e:[X(sd,170),168,36,66,sd*-.62],z:56,h:20,c:SK,op:'max'});O({e:[X(sd,172),174,22,46,sd*-.62],h:-7});O({e:[X(sd,172),174,24,48,sd*-.62],c:[.78,.38,.4],a:.5,op:'paint'})}});
 if(o.torn){const{W,H,S,Z}=C,tx=o.torn[0],ty=o.torn[1];for(let y=0;y<H;y++)for(let x=0;x<W;x++)if(Math.hypot((x/S-tx)/14,(y/S-ty)/18)<1)Z[y*W+x]=-1e9;O({e:[tx+6,ty+12,12,14],c:[.45,.05,.05],a:.9,op:'paint',sp:.7})}
 /* cejas (b>0 enojado: el lado interior baja; b<0 preocupado: el lado interior sube) y arrugas */
 sym(sd=>{const b=bw[sd>0?0:1];O({t:[[X(sd,204),234-b*4,6,0],[X(sd,238),228+b*2,7.5,0],[X(sd,274),230+b*14,6.5,0]],h:6+Math.abs(b)*3});if(b>.4)O({t:[[X(sd,292),224,2.5,0],[X(sd,290),246,2.5,0]],h:-2})});
 if(o.wrinkle)for(let k=0;k<2;k++){const yy=210+k*8;O({t:pr2Spline([[262,yy+4,3.5,0],[284,yy-1+k,4,0],[300,yy+2,4,0],[318,yy-2,4,0],[338,yy+5,3.5,0]],4),h:-1.8})}
 /* ojos: cuenca, globo con venitas, iris, párpado superior (lid 0 abierto .. 1 cerrado), párpado inferior y ojeras */
 sym(sd=>{const ex=X(sd,238),ey=262;
  O({e:[ex,ey,er[0]+12,er[1]+10],h:-10});O({e:[ex,ey+4,er[0]+18,er[1]+16],c:SKD,a:.5,op:'paint'});
  O({e:[ex,ey,er[0],er[1]],z:118,h:10,c:o.white||[.88,.82,.72],m:2,op:'smax',k:3});
  M(x=>{x.strokeStyle='#000';x.lineWidth=.8;for(let v=0;v<12;v++){const a=v/12*6.28;x.beginPath();x.moveTo(ex+Math.cos(a)*er[0],ey+Math.sin(a)*er[1]);x.quadraticCurveTo(ex+Math.cos(a+.3)*er[0]*.72,ey+Math.sin(a+.3)*er[1]*.72,ex+Math.cos(a)*er[0]*.5,ey+Math.sin(a)*er[1]*.5);x.stroke()}},[.62,.08,.07],o.veins==null?.45:o.veins);
  const ix=ex+lk[0]+sd*(o.splay||0),iy=ey+lk[1]+1,ir=o.iris||5.6,pr=o.pup||1.8;
  O({e:[ix,iy,ir,ir],c:o.irisC||[.22,.12,.06],a:1,op:'paint',pr:'flat'});O({e:[ix,iy,pr,pr],c:[.01,0,0],a:1,op:'paint',pr:'flat'});O({e:[ix-2,iy-2.5,1.3,1.3],c:[1,1,1],a:.8,op:'paint',pr:'flat',sp:2});
  const lid=o.lid||0,tl=o.lidTilt||0,L=ey-er[1]+2*er[1]*lid,xo=ex-sd*(er[0]+4),xi=ex+sd*(er[0]+4),Lo=L-tl,Li=L+tl;
  if(lid>0)M(x=>{x.save();x.beginPath();x.ellipse(ex,ey,er[0]+2,er[1]+2,0,0,7);x.clip();x.fillStyle='#000';x.beginPath();x.moveTo(xo,ey-er[1]-8);x.lineTo(xi,ey-er[1]-8);x.lineTo(xi,Li);x.lineTo(xo,Lo);x.closePath();x.fill();x.restore()},SK,1,{h:3,m:1,sp:.3,ss:.8});
  O({t:lid>0?[[xo,Lo,4,126],[ex,L-1,4.5,128],[xi,Li,4,126]]:[[ex-er[0]-2,ey-er[1]+3,4,126],[ex,ey-er[1]-2,4.5,128],[ex+er[0]+2,ey-er[1]+3,4,126]],h:4,c:SK,op:'smax',k:3});
  O({t:[[ex-er[0]-2,ey+er[1]-1,3.6,124],[ex,ey+er[1]+4,4,125],[ex+er[0]+2,ey+er[1]-1,3.6,124]],h:3.5,c:[SK[0]*.96,SK[1]*.82,SK[2]*.86],op:'smax',k:3});
  if(o.bags){O({e:[ex,ey+er[1]+12,er[0]+6,8],h:3*o.bags});O({e:[ex,ey+er[1]+11,er[0]+10,11],c:[.36,.22,.26],a:.42*o.bags,op:'paint'});O({t:[[ex-er[0]-4,ey+er[1]+18,2.4,0],[ex,ey+er[1]+22,2.6,0],[ex+er[0]+4,ey+er[1]+18,2.4,0]],h:-1.8})}});
 /* hocico */
 const sn=o.sn||1,SNC=o.snC||[Math.min(1,SK[0]*1.02),SK[1]*.95,SK[2]*.98];
 O({e:[300,330,56*sn,44*sn],z:136,h:38,c:SNC,op:'smax',k:8});
 sym(sd=>{O({e:[X(sd,300-18*sn),334,9.5*sn,13.5*sn,sd*.15],h:-15});O({e:[X(sd,300-18*sn),334,9.5*sn,13.5*sn,sd*.15],c:[.12,.03,.04],a:1,op:'paint'})});
 O({e:[300,330,54*sn,42*sn],c:[.95,.6,.6],a:.22,op:'paint'});for(let k=0;k<2;k++)O({t:pr2Spline([[268,292-k*9,3,0],[286,287-k*9,3.4,0],[302,289-k*9,3.4,0],[318,286-k*9,3.4,0],[334,292-k*9,3,0]],4),h:-1.6});
 /* boca */
 const mt=o.mouth||'flat';
 if(mt=='open'){const q=o.mo||1,ty=398-22*q+7;O({e:[300,398,46*q,26*q],h:-18});O({e:[300,398,42*q,22*q],c:[.16,.04,.05],a:1,op:'paint'});O({e:[300,398+12*q,26*q,9*q],c:[.5,.2,.24],a:.85,op:'paint',sp:.7});
  O({t:[[300-44*q,396,7,0],[300,398+28*q,8.5,0],[300+44*q,396,7,0]],h:5});
  for(const k of[-2.2,-1,0,1.1,2.3]){const w=k==0?5.4:4.4;O({e:[300+k*10*q,ty+Math.abs(k)*1.5,w*q+1,(6.2-Math.abs(k)*.5)*q+1],c:[.76,.67,.46],a:1,op:'paint',sp:.45,h:2.2,pr:'flat'})}}
 else if(mt=='scowl'){O({t:[[250,412,5,0],[276,401,6,0],[300,398,6.5,0],[324,401,6,0],[350,412,5,0]],h:-7});O({t:[[252,412,3,0],[276,401,3.6,0],[300,398,4,0],[324,401,3.6,0],[348,412,3,0]],c:[.08,.02,.02],a:1,op:'paint'});
  O({t:[[262,420,7,0],[300,416,8,0],[338,420,7,0]],h:4});O({t:[[262,420,6,0],[300,416,7,0],[338,420,6,0]],c:[.72,.42,.42],a:.35,op:'paint'});
  sym(sd=>O({t:[[X(sd,264),416,6.5,o.tuskZ||98],[X(sd,270),398,5,(o.tuskZ||98)+6],[X(sd,265),380,1.6,(o.tuskZ||98)+9]],h:5,c:[.82,.74,.54],m:9,op:'max'}))}
 else if(mt=='grin'){sym(sd=>O({e:[X(sd,250),370,30,20],h:8}));
  O({t:[[244,382,5,0],[270,400,7,0],[300,406,8,0],[330,400,7,0],[356,382,5,0]],h:-8});O({t:[[246,382,3.5,0],[270,399,5.5,0],[300,405,6.5,0],[330,399,5.5,0],[354,382,3.5,0]],c:[.12,.03,.04],a:1,op:'paint'});
  for(let k=-3;k<=3;k++){const tx=300+k*11.5,ty=402-.0062*(tx-300)*(tx-300);O({e:[tx,ty,4.6,5],c:k==2?[.95,.72,.22]:[.78,.70,.50],a:1,op:'paint',pr:'flat',sp:k==2?1.6:.45,h:2,m:k==2?7:9})}
  O({t:[[240,374,5,0],[300,392,6,0],[360,374,5,0]],h:3})}
 else{O({t:[[268,406,4,0],[284,402,4.5,0],[300,401,4.5,0],[316,402,4.5,0],[332,406,4,0]],h:-5});O({t:[[270,406,2,0],[300,401,2.4,0],[330,406,2,0]],c:[.12,.04,.04],a:1,op:'paint'});O({t:[[276,414,6,0],[300,412,7,0],[324,414,6,0]],h:3.5})}
 /* sudor frío */
 for(let s=0;s<(o.sweat||0);s++){const px=212+pr2Hash(s,11)*176,py=214+pr2Hash(s,13)*180;if(Math.hypot(px-300,py-330)<44||Math.abs(py-262)<20&&Math.abs(Math.abs(px-300)-62)<26)continue;const r=2.4+pr2Hash(s,17)*2.8;O({e:[px,py,r,r*1.35],h:2.4,pr:'dome'});O({e:[px,py,r,r*1.35],c:[.98,.9,.88],a:.45,op:'paint',sp:2.2});O({t:[[px,py,r*.4,0],[px+1,py+r*3,r*.25,0]],c:[.98,.9,.88],a:.3,op:'paint',sp:1.8})}
 /* cerdas finas */
 M(x=>{x.strokeStyle='#000';x.lineWidth=.6;for(let s=0;s<380;s++){const px=184+pr2Hash(s,21)*232,py=190+pr2Hash(s,23)*250,a=-1.2+pr2Hash(s,27)*.6,l=3+pr2Hash(s,29)*4;x.beginPath();x.moveTo(px,py);x.lineTo(px+Math.cos(a)*l,py+Math.sin(a)*l);x.stroke()}},[.98,.86,.78],.3);
 /* cuello de la camisa: tapa la base del cuello */
 if(o.collar)sym(sd=>O({t:[[X(sd,300-(58+24*f)),446,13,62],[X(sd,300-(30+12*f)),476,15,74],[X(sd,298),492,10,70]],h:12,c:o.collar,m:4,op:'smax',k:6}))}

/* ---- Javier Simpape, el Operario 47: delantal manchado, gorro de carnicero, una manzana para los prisioneros ---- */
function pr2Javier(C){const{O,sym,X,M}=p19(C),SK=[.90,.64,.60],CL=[.16,.27,.44];
 pr2PigBody(C,{CL,fat:.6});
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(232,468);x.lineTo(368,468);x.lineTo(386,560);x.lineTo(430,800);x.lineTo(170,800);x.lineTo(214,560);x.closePath();x.fill();x.lineWidth=15;x.strokeStyle='#000';x.beginPath();x.moveTo(240,474);x.lineTo(266,420);x.moveTo(360,474);x.lineTo(334,420);x.stroke()},[.84,.82,.75],1,{h:4,m:4,sp:.12});
 M(x=>{x.fillStyle='#000';for(let s=0;s<46;s++){const px=200+pr2Hash(s,41)*200,py=560+pr2Hash(s,43)*230,sz=1.5+pr2Hash(s,47)*7;x.beginPath();x.ellipse(px,py,sz,sz*(.5+pr2Hash(s,49)),pr2Hash(s,51)*3,0,7);x.fill()}x.beginPath();x.ellipse(262,690,30,18,.3,0,7);x.fill();x.strokeStyle='#000';x.lineWidth=3;for(const d of[[258,700,60],[275,705,44],[245,700,30],[340,620,50]]){x.beginPath();x.moveTo(d[0],d[1]);x.lineTo(d[0]+2,d[1]+d[2]);x.stroke()}
  x.beginPath();x.ellipse(330,640,9,13,-.2,0,7);x.fill();x.beginPath();x.ellipse(351,642,9,13,.2,0,7);x.fill()},[.36,.03,.02],.85,{sp:.6});
 M(x=>{x.fillStyle='#000';x.fillRect(232,492,58,40)},[.74,.68,.52],1,{h:1.5});
 M(x=>{x.font='bold 30px Arial';x.textAlign='center';x.fillText('47',261,524)},[.10,.07,.05],.95);
 M(x=>{x.strokeStyle='#000';x.lineWidth=1.4;x.setLineDash([4,3]);x.strokeRect(235,495,52,34)},[.3,.22,.15],.9,{h:.6});
 M(x=>{x.fillStyle='#000';x.fillRect(326,498,66,18)},[.62,.6,.55],1,{h:2,m:7,sp:.8});
 M(x=>{x.font='bold 9px Arial';x.textAlign='center';x.fillText('J. SIMPAPE',359,511)},[.08,.08,.08],.95);
 pr2PigHead(C,{SK,fat:.6,ears:'droop',eyeR:[14,12],lid:.3,lidTilt:-2.5,brow:-.8,bags:1,look:[3,3],mouth:'flat',veins:.5,wrinkle:1,collar:[.14,.24,.40]});
 /* gorro de carnicero */
 O({e:[300,168,100,44],z:104,h:44,c:[.86,.85,.80],m:4,op:'max'});O({t:[[196,198,9,118],[300,210,10,128],[404,198,9,118]],h:7,c:[.80,.79,.73],m:4,op:'max'});
 O({e:[342,168,22,13],c:[.4,.05,.04],a:.45,op:'paint'});
 /* lágrima y salpicaduras en la cara */
 M(x=>{x.strokeStyle='#000';x.lineWidth=2.4;x.beginPath();x.moveTo(228,282);x.quadraticCurveTo(222,312,224,346);x.stroke()},[.95,.86,.84],.4,{sp:1.8});
 M(x=>{x.fillStyle='#000';for(let s=0;s<16;s++){const px=320+pr2Hash(s,71)*70,py=360+pr2Hash(s,73)*70;x.beginPath();x.arc(px,py,.8+pr2Hash(s,77)*1.8,0,7);x.fill()}},[.4,.04,.03],.8,{sp:.6});
 /* brazo y pezuña con la manzana */
 O({t:[[480,720,30,80],[440,672,28,120],[402,642,24,150]],h:24,c:CL,m:4,op:'max'});O({e:[404,642,22,18,-.7],z:158,h:10,c:[.12,.2,.34],m:4,op:'max'});
 O({e:[388,628,28,18,-.3],z:168,h:14,c:SK,op:'max'});
 O({e:[376,594,31,29],z:178,h:28,c:[.58,.07,.05],sp:.85,op:'max'});O({e:[366,582,10,7,-.5],c:[1,.85,.8],a:.35,op:'paint',sp:2});
 O({t:[[378,568,2.6,198],[382,552,2,202]],h:3,c:[.25,.16,.08],m:5,op:'max'});O({e:[392,556,9,4,-.5],z:200,h:3,c:[.2,.4,.12],op:'max'});
 p19Fing(C,[[366,632,176],[350,620,186],[346,604,194]],8,SK);p19Fing(C,[[384,636,178],[368,626,190],[360,612,200]],8.5,SK);p19Fing(C,[[406,624,176],[412,606,186],[406,590,196]],8,SK);
 return{key:[-.45,-.75,.5],keyC:[1.35,1.18,1.0],fillC:[.12,.13,.18],amb:.035,sat:.58}}

/* ---- Zahir Robinson, el capataz: bruto, gorra, impermeable mojado, cicatriz, colmillos, garrote, tarjeta del portón ---- */
function pr2Zahir(C){const{O,sym,X,M}=p19(C),SK=[.80,.56,.50],CL=[.11,.12,.08],sp=.3;
 pr2PigBody(C,{CL,fat:1.25,sp});
 O({t:[[300,470,4,0],[300,800,4,0]],h:2});M(x=>{x.strokeStyle='#000';x.lineWidth=3;x.setLineDash([3,2]);x.beginPath();x.moveTo(300,470);x.lineTo(302,800);x.stroke()},[.5,.48,.42],.9,{m:7,sp:.8});
 pr2PigHead(C,{SK,fat:1.25,ears:'droop',torn:[414,120],eyeR:[11,9],lid:.42,lidTilt:4,brow:1,look:[0,1],iris:4.6,pup:1.6,irisC:[.38,.06,.04],mouth:'scowl',veins:.7,sn:1.08});
 /* cuello del impermeable, cordón y tarjeta */
 sym(sd=>O({t:[[X(sd,222),432,24,70],[X(sd,240),482,26,86],[X(sd,284),540,16,84]],h:22,c:[.09,.10,.07],m:4,sp,op:'smax',k:10}));
 sym(sd=>O({t:pr2Spline([[X(sd,262),470,2.6,104],[X(sd,276),530,2.6,92],[X(sd,292),580,2.6,84]],4),h:2.5,c:[.55,.53,.48],m:7,sp:.9,op:'max'}));
 M(x=>{x.fillStyle='#000';x.save();x.translate(300,606);x.rotate(.08);x.fillRect(-34,-24,68,48);x.restore()},[.62,.06,.05],1,{h:3,sp:.7});
 M(x=>{x.fillStyle='#000';x.save();x.translate(300,606);x.rotate(.08);x.fillRect(-34,10,68,8);x.restore()},[.05,.04,.04],.95);
 M(x=>{x.save();x.translate(300,606);x.rotate(.08);x.textAlign='center';x.font='bold 12px Arial';x.fillText('PORTÓN',0,2);x.font='bold 6px Arial';x.fillText('LA MATANZA S.A.',0,-13);x.restore()},[.92,.86,.74],.95);
 /* cicatriz que cruza la cara, con puntos */
 M(x=>{x.strokeStyle='#000';x.lineWidth=5;x.beginPath();x.moveTo(236,214);x.quadraticCurveTo(300,300,352,372);x.stroke()},[.52,.24,.24],.85,{h:-2.2,sp:.5});
 M(x=>{x.strokeStyle='#000';x.lineWidth=1.4;for(let s=0;s<10;s++){const t=s/9,px=(1-t)*(1-t)*236+2*(1-t)*t*300+t*t*352,py=(1-t)*(1-t)*214+2*(1-t)*t*300+t*t*372;x.beginPath();x.moveTo(px-6,py+4);x.lineTo(px+6,py-4);x.stroke()}},[.1,.04,.04],.8,{h:.6});
 /* gorra de capataz */
 O({e:[300,158,120,54],z:112,h:38,c:[.12,.12,.11],m:4,op:'max'});O({e:[300,212,98,26],z:156,h:10,c:[.07,.07,.07],m:7,sp:.35,op:'max'});
 M(x=>{x.fillStyle='#000';x.fillRect(262,148,76,20)},[.75,.6,.12],.9,{h:1});M(x=>{x.font='bold 11px Arial';x.textAlign='center';x.fillText('CAPATAZ',300,162)},[.08,.07,.05],.95);
 /* garrote con clavos sobre el hombro, ensangrentado */
 const cl=(t)=>[452+(540-452)*t,694+(360-694)*t,140+(96-140)*t];
 O({t:[[452,694,13,140],[496,527,18,118],[540,360,25,96]],h:16,c:[.36,.22,.12],m:5,op:'max'});
 for(let s=0;s<7;s++){const q=cl(.55+s*.065);O({e:[q[0]+(s%2?17:-17),q[1]+(s%2?4:-4),4,4],z:q[2]+16,h:8,c:[.42,.4,.37],m:7,sp:.8,op:'max'})}
 M(x=>{x.fillStyle='#000';x.beginPath();x.ellipse(534,392,22,40,.25,0,7);x.fill();for(let d=0;d<4;d++){x.beginPath();x.ellipse(520+d*5,440+d*14,3,6,0,0,7);x.fill()}},[.36,.03,.02],.8,{sp:.7});
 O({t:[[520,790,40,60],[486,730,34,104],[464,708,28,124]],h:28,c:CL,m:4,sp,op:'max'});
 for(let f=0;f<4;f++){const y0=676+f*14;p19Fing(C,[[478,y0+4,152],[458,y0,160],[440,y0+3,158]],8,SK)}
 /* gotas de lluvia */
 for(let s=0;s<80;s++){const px=80+pr2Hash(s,61)*440,py=120+pr2Hash(s,63)*660,r=1.6+pr2Hash(s,67)*2.4;O({e:[px,py,r,r*1.3],h:2,pr:'dome'});O({e:[px,py,r,r*1.3],c:[.9,.92,.95],a:.35,op:'paint',sp:2.4})}
 pr2Detail(C,{dirt:.6});
 return{key:[.45,-.8,.45],keyC:[1.2,1.24,1.32],fillC:[.08,.10,.14],rim:[-.8,-.3,-.25],rimC:[.5,.55,.65],amb:.03,sat:.5}}

/* ---- Alonso Menz, el gerente general: gordo, traje y corbata, peinado con gomina, monóculo, puro, diente de oro, copa ---- */
function pr2Menz(C){const{O,sym,X,M,ring}=p19(C),SK=[.93,.67,.63],CL=[.13,.13,.16];
 pr2PigBody(C,{CL,fat:1.45});
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(256,440);x.lineTo(344,440);x.lineTo(322,640);x.lineTo(300,664);x.lineTo(278,640);x.closePath();x.fill()},[.86,.84,.78],1,{h:2,sp:.15});
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(288,468);x.lineTo(312,468);x.lineTo(306,488);x.lineTo(294,488);x.closePath();x.fill();x.beginPath();x.moveTo(294,488);x.lineTo(306,488);x.lineTo(318,640);x.lineTo(300,662);x.lineTo(282,640);x.closePath();x.fill()},[.55,.06,.07],1,{h:4,sp:.45});
 M(x=>{x.strokeStyle='#000';x.lineWidth=2;for(let k=0;k<9;k++){x.beginPath();x.moveTo(284,504+k*17);x.lineTo(316,492+k*17);x.stroke()}},[.32,.03,.04],.6);
 O({e:[300,560,9,4],c:[.88,.68,.22],a:1,op:'paint',pr:'flat',m:7,sp:1.2,h:2});
 sym(sd=>{O({t:[[X(sd,258),444,13,0],[X(sd,236),530,15,0],[X(sd,280),650,12,0]],h:7});O({t:[[X(sd,258),444,12,0],[X(sd,236),530,14,0],[X(sd,280),650,11,0]],c:[.09,.09,.12],a:.6,op:'paint',sp:.3})});
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(206,566);x.lineTo(218,540);x.lineTo(228,560);x.lineTo(240,538);x.lineTo(248,568);x.closePath();x.fill()},[.7,.08,.08],1,{h:3,sp:.4});
 O({t:pr2Spline([[232,700,3,92],[270,730,3,96],[312,736,3,96],[350,712,3,92]],5),h:3,c:[.86,.66,.22],m:7,sp:1,op:'max'});
 pr2PigHead(C,{SK,fat:1.45,ears:'up',eyeR:[14,12],lid:.5,lidTilt:-1,brow:[.25,-.9],look:[-3,1],mouth:'grin',veins:.2,sn:1.05,collar:[.86,.84,.78]});
 /* peinado con gomina (mechones brillantes cruzando la cabeza) */
 M(x=>{x.strokeStyle='#000';x.lineWidth=1.3;for(let s=0;s<34;s++){const y0=172+s*1.2;x.beginPath();x.moveTo(212,y0+20);x.quadraticCurveTo(300,y0-14-s*.3,392,y0+4);x.stroke()}},[.10,.08,.06],.85,{h:1.4,m:3,sp:.6});
 /* monóculo con cadena */
 ring(362,262,24,23,3.2,132,4,[.86,.68,.24],7,1.1);O({e:[354,252,14,9,-.6],c:[1,1,1],a:.25,op:'paint',sp:2.2});
 O({t:pr2Spline([[386,280,1.6,134],[404,330,1.6,120],[410,390,1.6,106],[396,446,1.6,98]],5),h:1.6,c:[.86,.68,.24],m:7,sp:1,op:'max'});
 /* puro en la comisura */
 O({t:[[338,396,7,150],[372,406,7.5,152],[404,416,7,150]],h:7,c:[.34,.19,.09],m:5,op:'max'});O({t:[[350,399,7.6,151],[356,401,7.6,151]],h:7.6,c:[.8,.6,.2],m:7,sp:.9,op:'max'});
 O({e:[408,417,6,7],z:150,h:6,c:[1,.42,.08],sp:1.5,op:'max'});O({e:[410,418,3,3],c:[1,.85,.4],a:.9,op:'paint',pr:'flat',sp:2});
 /* hilo de sangre en la otra comisura */
 M(x=>{x.strokeStyle='#000';x.fillStyle='#000';x.lineWidth=2.6;x.beginPath();x.moveTo(248,386);x.quadraticCurveTo(243,404,250,424);x.stroke();x.beginPath();x.arc(250,427,3.2,0,7);x.fill()},[.4,.03,.03],.85,{sp:.9,h:.6});
 /* pezuña con la copa de vino tinto y anillo de oro */
 O({t:[[500,740,34,70],[462,690,30,110],[424,664,26,140]],h:26,c:CL,m:4,op:'max'});O({e:[424,664,20,16,-.6],z:150,h:10,c:[.86,.84,.78],m:4,op:'max'});
 O({e:[404,588,32,26],z:168,h:24,c:[.78,.74,.62],m:7,sp:1.1,op:'max'});O({e:[404,577,27,10],z:186,h:4,c:[.30,.02,.03],sp:1.2,op:'max'});
 O({t:[[404,612,4,170],[404,650,4,170]],h:4,c:[.78,.74,.62],m:7,sp:1,op:'max'});O({e:[404,654,18,6],z:166,h:5,c:[.78,.74,.62],m:7,sp:1,op:'max'});
 for(let f=0;f<3;f++){const y0=622+f*11;p19Fing(C,[[434,y0,178],[416,y0-2,182],[398,y0+1,180]],6.5,SK)}
 O({e:[420,633,7,4],c:[.9,.7,.25],a:1,op:'paint',pr:'flat',m:7,sp:1.3,h:1.5});
 pr2Detail(C,{dirt:.25});
 return{key:[-.5,-.72,.5],keyC:[1.5,1.15,.82],fillC:[.12,.10,.10],amb:.035,sat:.62}}

/* ---- Benjamín Pérez, jefe de seguridad: gorra de guardia, placa, radio al hombro; sin dormir, la linterna lo alumbra desde abajo ---- */
function pr2Dante(C){const{O,sym,X,M}=p19(C),SK=[.88,.63,.60],CL=[.10,.13,.22];
 pr2PigBody(C,{CL,fat:.85});
 sym(sd=>{O({t:[[X(sd,250),448,7,0],[X(sd,172),488,7,0]],h:4});O({e:[X(sd,236),540,32,22],h:3});M(x=>{x.strokeStyle='#000';x.lineWidth=1.5;x.strokeRect(X(sd,236)-30,520,60,40)},[.05,.07,.12],.7)});
 O({t:[[300,470,6,0],[300,800,6,0]],h:2.5});for(const y of[540,610,680,750])O({e:[303,y,4.5,4.5],c:[.7,.6,.3],a:1,op:'paint',pr:'flat',m:7,sp:1,h:2});
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(346,484);x.lineTo(382,484);x.lineTo(380,506);x.quadraticCurveTo(372,522,364,528);x.quadraticCurveTo(356,522,348,506);x.closePath();x.fill()},[.82,.64,.22],1,{h:3.5,m:7,sp:1});
 M(x=>{x.fillStyle='#000';p19Star(x,364,503,9)},[.4,.28,.08],.9,{h:.8});
 M(x=>{x.fillStyle='#000';x.fillRect(206,500,60,14)},[.8,.78,.7],.95,{h:1});M(x=>{x.font='bold 9px Arial';x.textAlign='center';x.fillText('D. PÉREZ',236,511)},[.06,.06,.08],.95);
 /* radio en el hombro */
 O({e:[192,470,22,34,-.3],z:110,h:14,c:[.06,.06,.07],m:7,sp:.3,op:'max'});O({t:[[200,440,3,124],[210,384,2.4,128]],h:3,c:[.05,.05,.06],m:7,op:'max'});O({e:[198,454,3,3],c:[1,.1,.05],a:1,op:'paint',sp:1.5,pr:'flat'});
 M(x=>{x.strokeStyle='#000';x.lineWidth=1;for(let k=0;k<5;k++){x.beginPath();x.moveTo(182,470+k*5);x.lineTo(202,466+k*5);x.stroke()}},[.25,.25,.27],.8);
 pr2PigHead(C,{SK,fat:.85,ears:'droop',eyeR:[17,15],lid:0,brow:-.9,bags:1.4,look:[-7,-1],iris:5,pup:1.3,mouth:'open',mo:.55,veins:.6,wrinkle:1,sweat:18,collar:[.09,.12,.20]});
 /* gorra de guardia con visera de charol y placa */
 O({e:[300,148,130,50],z:116,h:34,c:CL,m:4,op:'max'});O({t:[[194,192,12,128],[300,202,13,138],[406,192,12,128]],h:8,c:[.04,.04,.05],m:4,sp:.3,op:'max'});O({e:[300,216,94,24],z:160,h:10,c:[.03,.03,.04],m:7,sp:.9,op:'max'});
 M(x=>{x.fillStyle='#000';p19Star(x,300,156,14)},[.82,.64,.22],1,{h:3,m:7,sp:1});
 /* linterna apuntando hacia arriba */
 O({t:[[360,800,32,60],[330,724,28,110],[312,700,24,140]],h:24,c:CL,m:4,op:'max'});
 O({t:[[300,770,15,150],[300,692,16,168]],h:14,c:[.12,.12,.13],m:7,sp:.6,op:'max'});O({e:[300,684,22,12],z:176,h:10,c:[.2,.2,.21],m:7,sp:.8,op:'max'});O({e:[300,682,17,8],z:184,h:4,c:[1,.97,.82],sp:2.5,op:'max'});
 for(let f=0;f<4;f++){const y0=708+f*13;p19Fing(C,[[328,y0,182],[308,y0-1,186],[290,y0+2,182]],7.5,SK)}
 /* mancha de café */
 M(x=>{x.fillStyle='#000';x.beginPath();x.ellipse(250,620,14,9,.4,0,7);x.fill();x.beginPath();x.ellipse(262,640,4,6,0,0,7);x.fill()},[.22,.14,.08],.55);
 pr2Detail(C,{dirt:.35});
 return{key:[.05,.82,.55],keyC:[1.3,1.28,1.2],fill:[-.6,-.4,.7],fillC:[.10,.16,.32],rim:[.8,-.4,-.25],rimC:[.3,.4,.65],amb:.03,sat:.55}}

/* ---- Alonso Pezuña, el contador: flaco y ojeroso, visera verde, lentes redondos, lápiz en la oreja, libro de cuentas ---- */
function pr2Julio(C){const{O,sym,X,M,ring}=p19(C),SK=[.86,.66,.64],CL=[.80,.78,.70];
 pr2PigBody(C,{CL,fat:.1});
 sym(sd=>M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(X(sd,240)-11,440);x.lineTo(X(sd,240)+11,440);x.lineTo(X(sd,234)+12,800);x.lineTo(X(sd,234)-12,800);x.closePath();x.fill()},[.36,.08,.08],1,{h:2,sp:.25}));
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(296,462);x.lineTo(316,462);x.lineTo(312,480);x.lineTo(300,480);x.closePath();x.fill();x.beginPath();x.moveTo(300,480);x.lineTo(312,480);x.lineTo(330,640);x.lineTo(318,656);x.lineTo(310,640);x.closePath();x.fill()},[.1,.1,.11],1,{h:3,sp:.3});
 sym(sd=>M(x=>{x.fillStyle='#000';x.fillRect(X(sd,121)-54,594,108,12)},[.06,.06,.06],.95,{h:3}));
 pr2PigHead(C,{SK,fat:.05,gaunt:1,ears:'droop',eyeR:[14,12],lid:.22,brow:-.5,bags:1.6,look:[0,2],mouth:'flat',veins:.65,wrinkle:1,collar:[.82,.80,.72]});
 /* lentes redondos de alambre */
 sym(sd=>{const ex=X(sd,238);ring(ex,262,27,25,2.6,134,3,[.5,.48,.42],7,1);O({e:[ex-8,252,12,7,-.6],c:[1,1,1],a:.22,op:'paint',sp:2.4})});
 O({t:[[265,256,2.4,136],[300,250,2.4,138],[335,256,2.4,136]],h:3,c:[.5,.48,.42],m:7,sp:1,op:'max'});
 sym(sd=>O({t:[[X(sd,211),258,2.2,132],[X(sd,188),250,2.2,110]],h:2.5,c:[.5,.48,.42],m:7,sp:1,op:'max'}));
 /* visera verde de contador */
 O({t:[[188,212,8,104],[300,196,9,136],[412,212,8,104]],h:6,c:[.12,.30,.18],m:4,op:'max'});O({e:[300,214,100,28],z:150,h:8,c:[.20,.52,.30],m:7,sp:.55,op:'max'});
 M(x=>{x.strokeStyle='#000';x.lineWidth=1.2;for(let s=0;s<14;s++){const px=262+s*6;x.beginPath();x.moveTo(px,184);x.lineTo(px+(pr2Hash(s,81)-.5)*10,170-pr2Hash(s,83)*10);x.stroke()}},[.2,.15,.12],.6,{h:1,m:3});
 /* lápiz detrás de la oreja */
 O({t:[[150,226,5,112],[226,150,5,124]],h:5,c:[.86,.66,.14],m:5,op:'max'});O({t:[[226,150,5,124],[238,138,1.5,126]],h:4,c:[.75,.6,.45],m:5,op:'max'});O({e:[146,230,5.5,5.5],z:110,h:5,c:[.85,.5,.5],op:'max'});
 /* libro de cuentas: "yo solo cuento" a la izquierda, cifras con los -3 marcados en rojo a la derecha */
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(180,664);x.lineTo(420,654);x.lineTo(440,800);x.lineTo(160,800);x.closePath();x.fill()},[.30,.08,.06],1,{h:34,sp:.25});
 M(x=>{x.fillStyle='#000';x.beginPath();x.moveTo(192,670);x.lineTo(298,664);x.lineTo(298,800);x.lineTo(176,800);x.closePath();x.fill();x.beginPath();x.moveTo(302,664);x.lineTo(408,660);x.lineTo(426,800);x.lineTo(302,800);x.closePath();x.fill()},[.84,.80,.66],1,{h:3,m:6,sp:.06});
 O({t:[[300,662,4,0],[300,800,5,0]],h:-4});
 M(x=>{x.font='italic 9px Georgia';for(let l=0;l<11;l++)x.fillText('yo solo cuento',196-l*1.2,688+l*10.5)},[.14,.11,.10],.85);
 const nums=['214','-3','230','190','-3','211','-3','208','-3','205','-3'];
 M(x=>{x.font='bold 9px monospace';for(let l=0;l<11;l++)x.fillText(nums[l].padStart(4),316,688+l*10.5)},[.14,.11,.10],.85);
 M(x=>{x.strokeStyle='#000';x.lineWidth=1.6;for(let l=0;l<11;l++)if(nums[l]=='-3'){x.beginPath();x.ellipse(332,685+l*10.5,14,6.5,0,0,7);x.stroke()}},[.5,.04,.03],.85);
 /* pezuña que escribe, manchada de tinta */
 O({t:[[480,800,34,70],[440,752,30,110],[398,726,24,128]],h:24,c:CL,m:4,op:'max'});M(x=>{x.fillStyle='#000';x.fillRect(420,728,24,40)},[.06,.06,.06],.9,{h:2});
 O({e:[384,716,22,16,-.4],z:134,h:12,c:SK,op:'max'});
 O({t:[[372,690,3.6,150],[352,744,3,140]],h:3.5,c:[.86,.66,.14],m:5,op:'max'});O({t:[[352,744,3,140],[348,754,1,136]],h:3,c:[.2,.18,.17],m:7,op:'max'});
 p19Fing(C,[[394,706,140],[376,700,148],[362,708,150]],6,SK);p19Fing(C,[[396,720,138],[378,722,146],[364,730,146]],6,SK);
 M(x=>{x.fillStyle='#000';for(const b of[[378,712,6],[368,726,4],[390,722,3]]){x.beginPath();x.arc(b[0],b[1],b[2],0,7);x.fill()}},[.05,.05,.12],.7,{sp:.8});
 pr2Detail(C,{dirt:.3});
 return{key:[.3,-.85,.45],keyC:[1.45,1.3,.92],fillC:[.08,.14,.10],amb:.03,sat:.52}}

Object.assign(PR2F,{javier:pr2Javier,capataz:pr2Zahir,menz:pr2Menz,dante:pr2Dante,julio:pr2Julio});
Object.assign(PORT_EYES,{javier:[],capataz:[[238,264],[362,264]],menz:[],dante:[],julio:[]});
