/* ===================== v17: retratos realistas y grotescos para las cintas =====================
   Cada retrato se esculpe como un relieve (mapa de alturas): cráneo, pómulos, costillas, tendones,
   piel, pelo y detalles; luego se ilumina píxel por píxel con luz principal, relleno, contraluz,
   sombras proyectadas, oclusión ambiental, dispersión bajo la piel y brillo de sudor. Se genera una
   sola vez por personaje (unos cientos de milisegundos) y queda en caché. */
function pr2Hash(x,y){let h=(x*374761393+y*668265263)|0;h=Math.imul(h^(h>>>13),1274126177);return((h^(h>>>16))>>>0)/4294967296}
function pr2Noise(x,y){const xi=Math.floor(x),yi=Math.floor(y),xf=x-xi,yf=y-yi,u=xf*xf*(3-2*xf),v=yf*yf*(3-2*yf),a=pr2Hash(xi,yi),b=pr2Hash(xi+1,yi),c=pr2Hash(xi,yi+1),d=pr2Hash(xi+1,yi+1);return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v}
function pr2Fbm(x,y,o){let s=0,a=.5,f=1;for(let i=0;i<(o||4);i++){s+=a*pr2Noise(x*f+i*17.3,y*f-i*9.1);f*=2.03;a*=.5}return s}
/* materiales: dispersión bajo la piel, brillo y dureza del brillo */
const PR2M={0:[0,0,1],1:[.8,.34,18],2:[.1,1.2,140],3:[.15,.12,10],4:[0,.05,6],5:[0,.18,14],6:[.05,.04,6],7:[0,.9,40],8:[.2,.9,60],9:[.25,.45,50],10:[.6,.5,30]};
const PR2C={skin:1,eye:2,hair:3,cloth:4,wood:5,paper:6,metal:7,blood:8,tooth:9,wet:10};
function pr2Ctx(W,H){const N=W*H;return{W,H,S:W/600,Z:new Float32Array(N).fill(-1e9),A:new Float32Array(N*3),P:new Float32Array(N),U:new Float32Array(N),M:new Uint8Array(N)}}
const PR2P={dome:r=>Math.sqrt(Math.max(0,1-r*r)),soft:r=>{const q=1-r*r;return q*q},round:r=>1-r*r,flat:r=>1,ridge:r=>.5+.5*Math.cos(Math.PI*r),cone:r=>1-r};
/* primitiva: s.e=[cx,cy,rx,ry,rot] elipse, o s.t=[[x,y,radio,zBase],...] tubo; coordenadas de diseño 600x800 */
function pr2Op(C,s){const{W,H,S,Z,A,P,U,M}=C,op=s.op||(s.c?'max':'add'),pf=PR2P[s.pr||(op=='max'||op=='smax'?'dome':'soft')],h=(s.h||0)*S,k=(s.k||8)*S,col=s.c||[1,1,1],m=s.m==null?1:s.m,mt=PR2M[m],sp=s.sp==null?mt[1]:s.sp,su=s.ss==null?mt[0]:s.ss,amt=s.a==null?1:s.a;
 let x0,x1,y0,y1,fn;
 if(s.e){const[cx,cy,rx,ry,rot]=s.e,cs=Math.cos(rot||0),sn=Math.sin(rot||0),R=Math.max(rx,ry);x0=(cx-R)*S;x1=(cx+R)*S;y0=(cy-R)*S;y1=(cy+R)*S;const zb=(s.z||0)*S;
  fn=(px,py)=>{const dx=px/S-cx,dy=py/S-cy,u=(dx*cs+dy*sn)/rx,v=(-dx*sn+dy*cs)/ry;return[Math.sqrt(u*u+v*v),zb]}}
 else{const T=s.t;let R=0;x0=1e9;x1=-1e9;y0=1e9;y1=-1e9;for(const p of T){R=Math.max(R,p[2]);x0=Math.min(x0,p[0]);x1=Math.max(x1,p[0]);y0=Math.min(y0,p[1]);y1=Math.max(y1,p[1])}x0=(x0-R)*S;x1=(x1+R)*S;y0=(y0-R)*S;y1=(y1+R)*S;
  fn=(px,py)=>{const qx=px/S,qy=py/S;let best=9,bz=0;for(let i=0;i<T.length-1;i++){const a=T[i],b=T[i+1],ex=b[0]-a[0],ey=b[1]-a[1],l2=ex*ex+ey*ey||1e-6;let t=((qx-a[0])*ex+(qy-a[1])*ey)/l2;t=t<0?0:t>1?1:t;const dx=qx-a[0]-ex*t,dy=qy-a[1]-ey*t,rad=a[2]+(b[2]-a[2])*t,r=Math.sqrt(dx*dx+dy*dy)/rad;if(r<best){best=r;bz=(a[3]||0)+((b[3]||0)-(a[3]||0))*t}}return[best,bz*S]}}
 x0=Math.max(0,Math.floor(x0));x1=Math.min(W-1,Math.ceil(x1));y0=Math.max(0,Math.floor(y0));y1=Math.min(H-1,Math.ceil(y1));
 for(let py=y0;py<=y1;py++)for(let px=x0;px<=x1;px++){const q=fn(px+.5,py+.5),r=q[0];if(r>=1)continue;const i=py*W+px,f=pf(r),e=Z[i]>-1e8;
  if(op=='max'){const hz=q[1]+h*f;if(hz>Z[i]){Z[i]=hz;A[i*3]=col[0];A[i*3+1]=col[1];A[i*3+2]=col[2];M[i]=m;P[i]=sp;U[i]=su}}
  else if(op=='smax'){const hz=q[1]+h*f;if(!e){Z[i]=hz;A[i*3]=col[0];A[i*3+1]=col[1];A[i*3+2]=col[2];M[i]=m;P[i]=sp;U[i]=su}else{const a=Z[i],d=Math.abs(a-hz),hh=Math.max(k-d,0)/k,w=Math.max(0,Math.min(1,.5+.5*(hz-a)/k));Z[i]=Math.max(a,hz)+hh*hh*k*.25;if(w>0){A[i*3]+=(col[0]-A[i*3])*w;A[i*3+1]+=(col[1]-A[i*3+1])*w;A[i*3+2]+=(col[2]-A[i*3+2])*w;if(w>.5)M[i]=m;P[i]+=(sp-P[i])*w;U[i]+=(su-U[i])*w}}}
  else if(op=='add'){if(e)Z[i]+=h*f;if(e&&s.c){const w=amt*f;A[i*3]+=(col[0]-A[i*3])*w;A[i*3+1]+=(col[1]-A[i*3+1])*w;A[i*3+2]+=(col[2]-A[i*3+2])*w}}
  else if(op=='paint'){if(!e&&!s.any)continue;const w=amt*f;A[i*3]+=(col[0]-A[i*3])*w;A[i*3+1]+=(col[1]-A[i*3+1])*w;A[i*3+2]+=(col[2]-A[i*3+2])*w;if(s.sp!=null)P[i]+=(s.sp-P[i])*w;if(s.ss!=null)U[i]+=(s.ss-U[i])*w;if(s.m!=null&&w>.5)M[i]=s.m;if(s.h)Z[i]+=h*f}}}
/* curva suave (Catmull-Rom) por puntos [x,y,r,z] */
function pr2Spline(pts,n){const o=[];for(let i=0;i<pts.length-1;i++){const p0=pts[Math.max(0,i-1)],p1=pts[i],p2=pts[i+1],p3=pts[Math.min(pts.length-1,i+2)];for(let j=0;j<n;j++){const t=j/n,t2=t*t,t3=t2*t,q=[];for(let c=0;c<4;c++){const a=p0[c]||0,b=p1[c]||0,cc=p2[c]||0,d=p3[c]||0;q.push(.5*((2*b)+(-a+cc)*t+(2*a-5*b+4*cc-d)*t2+(-a+3*b-3*cc+d)*t3))}o.push(q)}}o.push(pts[pts.length-1].slice());return o}
/* máscara dibujada con canvas (trazos, texto, líneas punteadas) en coordenadas de diseño */
function pr2Mask(C,draw){const c=document.createElement('canvas');c.width=C.W;c.height=C.H;const x=c.getContext('2d');x.scale(C.S,C.S);x.lineCap='round';x.lineJoin='round';draw(x);return x.getImageData(0,0,C.W,C.H).data}
function pr2PaintMask(C,mk,col,amt,o){o=o||{};const{Z,A,P,U,M,S}=C;for(let i=0,n=C.W*C.H;i<n;i++){const al=mk[i*4+3];if(!al||(Z[i]<-1e8&&!o.any))continue;const w=al/255*amt;if(col){A[i*3]+=(col[0]-A[i*3])*w;A[i*3+1]+=(col[1]-A[i*3+1])*w;A[i*3+2]+=(col[2]-A[i*3+2])*w}if(o.h)Z[i]+=o.h*S*w;if(o.sp!=null)P[i]+=(o.sp-P[i])*w;if(o.ss!=null)U[i]+=(o.ss-U[i])*w;if(o.m!=null&&w>.5)M[i]=o.m}}
/* textura fina por material (poros, arrugas, pelo, tela, madera) y moteado de color */
function pr2Detail(C,o){const{W,H,S,Z,A,M}=C;o=o||{};for(let y=0;y<H;y++)for(let x=0;x<W;x++){const i=y*W+x;if(Z[i]<-1e8)continue;const X=x/S,Y=y/S,m=M[i];
 if(m==1||m==10){Z[i]+=S*(.45*(pr2Fbm(X*.35,Y*.35,3)-.5)+.12*(pr2Noise(X*1.4,Y*1.4)-.5)+1.4*(pr2Fbm(X*.06,Y*.06,3)-.5));const mo=.86+.28*pr2Fbm(X*.04+3,Y*.04,4),rd=pr2Fbm(X*.02+40,Y*.02,3);A[i*3]*=mo*(1+(rd-.5)*.25);A[i*3+1]*=mo;A[i*3+2]*=mo*(1-(rd-.5)*.2);const dt=pr2Fbm(X*.03+11,Y*.03+5,4);if(dt>.58){const w=Math.min(1,(dt-.58)*4)*(o.dirt||.5);A[i*3]*=1-.45*w;A[i*3+1]*=1-.5*w;A[i*3+2]*=1-.6*w}}
 else if(m==3){const st=pr2Noise(X*.9+Y*.25,Y*.12);Z[i]+=S*1.4*(st-.5);A[i*3]*=.7+.6*st;A[i*3+1]*=.7+.6*st;A[i*3+2]*=.7+.6*st}
 else if(m==4){const wv=(Math.sin(X*2.1)*Math.sin(Y*2.1))*.5+.5;Z[i]+=S*.35*(wv-.5)+S*1.2*(pr2Fbm(X*.05,Y*.05,3)-.5);const g=.8+.35*pr2Fbm(X*.08+7,Y*.08,3);A[i*3]*=g;A[i*3+1]*=g;A[i*3+2]*=g}
 else if(m==5){const gr=pr2Fbm(X*.012,Y*.25,4),r2=.5+.5*Math.sin(X*.08+gr*9);Z[i]+=S*.6*(r2-.5);const g=.6+.55*r2;A[i*3]*=g;A[i*3+1]*=g;A[i*3+2]*=g}
 else if(m==6){const g=.9+.12*pr2Fbm(X*.06,Y*.06,3);A[i*3]*=g;A[i*3+1]*=g;A[i*3+2]*=g*.96}}}
/* iluminación completa -> RGBA con gradación de cinta VHS */
function pr2Shade(C,o){o=o||{};const{W,H,S,Z,A,P,U,M}=C,N=W*H,out=new Uint8ClampedArray(N*4);
 let zmin=1e9;for(let i=0;i<N;i++)if(Z[i]>-1e8&&Z[i]<zmin)zmin=Z[i];const zf=zmin-30*S,Zc=new Float32Array(N);for(let i=0;i<N;i++)Zc[i]=Z[i]>-1e8?Z[i]:zf;
 const blur=(src,r)=>{const t=new Float32Array(N),d=new Float32Array(N);for(let y=0;y<H;y++){let s=0;const row=y*W;for(let x=-r;x<=r;x++)s+=src[row+Math.min(W-1,Math.max(0,x))];for(let x=0;x<W;x++){t[row+x]=s/(2*r+1);s+=src[row+Math.min(W-1,x+r+1)]-src[row+Math.max(0,x-r)]}}for(let x=0;x<W;x++){let s=0;for(let y=-r;y<=r;y++)s+=t[Math.min(H-1,Math.max(0,y))*W+x];for(let y=0;y<H;y++){d[y*W+x]=s/(2*r+1);s+=t[Math.min(H-1,y+r+1)*W+x]-t[Math.max(0,y-r)*W+x]}}return d};
 const B1=blur(blur(Zc,Math.max(1,Math.round(5*S))),Math.max(1,Math.round(5*S))),B2=blur(blur(Zc,Math.round(20*S)),Math.round(20*S));
 const nrm=(v)=>{const l=Math.hypot(v[0],v[1],v[2]);return[v[0]/l,v[1]/l,v[2]/l]},L=nrm(o.key||[-.5,-.75,.55]),F=nrm(o.fill||[.7,.15,.7]),RM=nrm(o.rim||[.8,-.3,-.25]),Hv=nrm([L[0],L[1],L[2]+1]);
 const kc=o.keyC||[1.25,1.1,.92],fc=o.fillC||[.16,.19,.24],rc=o.rimC||[.55,.5,.45],amb=o.amb||.05,lxy=Math.hypot(L[0],L[1]),sx=L[0]/lxy,sy=L[1]/lxy,slope=L[2]/lxy,maxT=Math.round(90*S);
 const col=new Float32Array(N*3);
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){const i=y*W+x;if(Z[i]<-1e8)continue;const z=Z[i],g=(xx,yy)=>{if(xx<0||yy<0||xx>=W||yy>=H)return z-6*S;const v=Z[yy*W+xx];return v>-1e8?v:z-6*S};
  let nx=-(g(x+1,y)-g(x-1,y))*.5,ny=-(g(x,y+1)-g(x,y-1))*.5,nz=1;const nl=Math.hypot(nx,ny,nz);nx/=nl;ny/=nl;nz/=nl;
  /* sombra proyectada suave sobre el relieve */
  let sh=1,t=1;while(t<maxT){const qx=Math.round(x+sx*t),qy=Math.round(y+sy*t);if(qx<0||qy<0||qx>=W||qy>=H)break;const zq=Z[qy*W+qx];if(zq>-1e8){const d=zq-(z+t*slope);if(d>0){sh=Math.min(sh,Math.max(0,1-d/(1.2*S+.06*t)));if(sh<=0)break}}t+=t<8?1:t<30?1.5:2.5}
  const ao=Math.max(.22,Math.min(1,1-.045*Math.max(0,B1[i]-z)/S-.016*Math.max(0,B2[i]-z)/S)),m=M[i],mt=PR2M[m]||PR2M[0],ss=U[i];
  const ndl=nx*L[0]+ny*L[1]+nz*L[2],dif=Math.max(0,ndl),wrap=Math.max(0,(ndl+.4)/1.4),df=(dif*(1-ss*.5)+wrap*ss*.5)*sh;
  const fd=Math.max(0,nx*F[0]+ny*F[1]+nz*F[2]),rm=Math.pow(Math.max(0,1-nz),2.2)*Math.max(0,nx*RM[0]+ny*RM[1]+nz*RM[2]+.35);
  const nh=Math.max(0,nx*Hv[0]+ny*Hv[1]+nz*Hv[2]),spc=P[i]*(Math.pow(nh,mt[2])+.25*Math.pow(nh,mt[2]*.25))*sh;
  const sssT=ss*Math.max(0,wrap-dif)*sh;
  for(let c=0;c<3;c++){const a=A[i*3+c];let v=a*(amb*ao+kc[c]*df*(.35+.65*ao)+fc[c]*fd*ao+rc[c]*rm*ao)+spc*kc[c]*.9;v+=a*sssT*[1.0,.30,.18][c]*1.35;col[i*3+c]=v}}
 /* gradación: tono, desaturado (los rojos sobreviven), sombras verdosas, negros aplastados, sangrado de color VHS */
 const sat=o.sat==null?.5:o.sat;
 for(let i=0;i<N;i++){if(Z[i]<-1e8)continue;let r=col[i*3],g=col[i*3+1],b=col[i*3+2];r=r/(1+r)*1.55;g=g/(1+g)*1.55;b=b/(1+b)*1.55;const l=.3*r+.59*g+.11*b,red=Math.max(0,Math.min(1,(r-Math.max(g,b))*4)),s2=sat+(1-sat)*red*.8;r=l+(r-l)*s2;g=l+(g-l)*s2;b=l+(b-l)*s2;const sh2=1-Math.min(1,l*2.2);g+=.025*sh2;b-=.01*sh2;r+=.03*l;
  r=Math.pow(Math.max(0,r-.02),.85);g=Math.pow(Math.max(0,g-.02),.85);b=Math.pow(Math.max(0,b-.02),.85);col[i*3]=r;col[i*3+1]=g;col[i*3+2]=b}
 const Yl=new Float32Array(N),Ci=new Float32Array(N),Cq=new Float32Array(N);for(let i=0;i<N;i++){const r=col[i*3],g=col[i*3+1],b=col[i*3+2];Yl[i]=.299*r+.587*g+.114*b;Ci[i]=.596*r-.274*g-.322*b;Cq[i]=.211*r-.523*g+.312*b}
 const cr=Math.max(2,Math.round(4*S)),csh=Math.max(1,Math.round(2*S));
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){const i=y*W+x;if(Z[i]<-1e8){out[i*4+3]=0;continue}const row=y*W;let yl=0,wy=0;for(let d=-1;d<=1;d++){const xx=x+d;if(xx<0||xx>=W||Z[row+xx]<-1e8)continue;const w=d?1:2;yl+=Yl[row+xx]*w;wy+=w}yl/=wy;let ci=0,cq=0,wc=0;for(let d=-cr;d<=cr;d++){const xx=x+d-csh;if(xx<0||xx>=W||Z[row+xx]<-1e8)continue;ci+=Ci[row+xx];cq+=Cq[row+xx];wc++}if(wc){ci/=wc;cq/=wc}else{ci=Ci[i];cq=Cq[i]}
  const r=yl+.956*ci+.621*cq,g=yl-.272*ci-.647*cq,b=yl-1.106*ci+1.703*cq;
  out[i*4]=Math.max(0,Math.min(255,r*255));out[i*4+1]=Math.max(0,Math.min(255,g*255));out[i*4+2]=Math.max(0,Math.min(255,b*255));
  let n=0;for(let dy=-1;dy<=1;dy++)for(let dx=-1;dx<=1;dx++){const xx=x+dx,yy=y+dy;if(xx>=0&&yy>=0&&xx<W&&yy<H&&Z[yy*W+xx]>-1e8)n++}out[i*4+3]=Math.round(255*Math.min(1,n/7))}
 return out}
function pr2Canvas(C,o){const px=pr2Shade(C,o),c=document.createElement('canvas');c.width=C.W;c.height=C.H;const x=c.getContext('2d'),d=x.createImageData(C.W,C.H);d.data.set(px);x.putImageData(d,0,0);return c}
/* ---- piezas humanas reutilizables (cabeza demacrada y torso en los huesos) ---- */
/* HE: dibuja una primitiva transformada (inclinación de cabeza); o: {closed, beard, hair, look:[dx,dy], SK} */
function pr2Head(C,HE,R,o){const SK=o.SK,LIP=[.58,.31,.30],X=(sd,x)=>300+sd*(x-300),sym=f=>{f(1);f(-1)};
 HE({e:[300,234,81,99],z:40,h:84,c:SK,op:'max'});HE({e:[300,302,64,71],z:40,h:60,c:SK,op:'smax',k:24});
 sym(sd=>{HE({e:[X(sd,219),266,13,28],z:40,h:24,c:[SK[0]*.98,SK[1]*.86,SK[2]*.9],op:'max'});HE({e:[X(sd,220),266,5.5,15],h:-6});HE({e:[X(sd,219),266,15,30],c:[.85,.45,.4],a:.22,op:'paint'});
  HE({e:[X(sd,228),214,18,34],h:-8});HE({e:[X(sd,244),285,26,14,sd*-.35],h:7});
  HE({e:[X(sd,247),322,22,32,sd*.25],h:-12});HE({e:[X(sd,247),324,24,34,sd*.25],c:[.5,.36,.31],a:.28,op:'paint'});
  HE({t:[[X(sd,234),304,9,0],[X(sd,252),350,9,0],[X(sd,290),369,8,0]],h:4});
  HE({t:[[X(sd,287),304,5,0],[X(sd,276),336,5,0]],h:-2.5});
  HE({e:[X(sd,254),302,17,11],c:[.88,.5,.44],a:.16,op:'paint'})});
 HE({t:[[240,230,15,0],[300,236,13,0],[360,230,15,0]],h:7});HE({e:[300,363,24,16],h:12});HE({e:[300,351,16,6],h:-3});
 HE({e:[300,190,60,40],c:[SK[0]*1.02,SK[1]*1.0,SK[2]*.86],a:.25,op:'paint'});
 /* ojos: cuencas suaves, globo, párpados fundidos con la piel */
 const lk=o.look||[0,-3];
 sym(sd=>{const ex=X(sd,265);HE({e:[ex,254,30,22],h:-12});HE({e:[ex,258,34,27],c:[.30,.17,.21],a:.5,op:'paint'});
  if(!o.closed){HE({e:[ex,254,15.5,10.5],z:96,h:12,c:[.84,.38,.32],m:2,op:'smax',k:3});HE({e:[ex,254,15.5,10.5],c:[.55,.08,.07],a:.6,op:'paint',pr:'cone'}.pr&&{e:[ex,254,16,11],c:[.5,.06,.05],a:.5,op:'paint'});
   HE({e:[ex+sd*lk[0]+1.2*sd,254+lk[1],6.4,6.4],c:[.12,.05,.04],a:1,op:'paint',pr:'flat'});HE({e:[ex+sd*lk[0]+1.2*sd,254+lk[1],2.6,2.6],c:[.01,0,0],a:1,op:'paint',pr:'flat'});
   HE({t:[[ex-17,252,5.5,96],[ex,245,6.5,99],[ex+17,252,5.5,96]],h:6,c:SK,op:'smax',k:4});HE({t:[[ex-17,251,5,0],[ex,244,6,0],[ex+17,251,5,0]],c:[.58,.33,.31],a:.4,op:'paint'});
   HE({t:[[ex-15,262,4.2,94],[ex,265,4.6,95],[ex+15,262,4.2,94]],h:4,c:[.74,.46,.42],op:'smax',k:3})}
  else{HE({e:[ex,254,16,11],z:96,h:12,c:[.72,.42,.38],op:'smax',k:4});HE({t:[[ex-16,257,3.2,0],[ex,261,3.6,0],[ex+16,257,3.2,0]],h:-3});HE({t:[[ex-16,257,2.6,0],[ex,261,3,0],[ex+16,257,2.6,0]],c:[.22,.05,.05],a:.85,op:'paint'});HE({e:[ex,254,18,13],c:[.75,.22,.2],a:.42,op:'paint'})}
  HE({t:[[ex-15,239,4,0],[ex,234,4,0],[ex+15,239,4,0]],h:-1.8});
  HE({e:[ex,273,21,8],h:2.5});HE({e:[ex,275,25,10],c:[.36,.22,.26],a:.38,op:'paint'})});
 /* nariz: dorso, punta y aletas suaves; fosas oscuras */
 HE({t:[[300,246,9,0],[300,274,11,0],[300,296,12,0]],h:9});HE({e:[300,302,15,12],h:13});
 sym(sd=>{HE({e:[X(sd,287),306,10,8],h:5});HE({e:[X(sd,291),310,6,4],h:-5});HE({e:[X(sd,291),310,6,4],c:[.12,.05,.05],a:.85,op:'paint'})});
 HE({e:[300,292,8,14],c:[SK[0]*1.04,SK[1]*.98,SK[2]*.9],a:.3,op:'paint'});
 /* boca: labios finos y secos, entreabierta */
 HE({t:[[278,337,6,0],[300,334,7,0],[322,337,6,0]],h:2.5});HE({t:[[278,337,5,0],[300,334,6,0],[322,337,5,0]],c:LIP,a:.55,op:'paint'});
 HE({t:[[282,347,7,0],[300,350,8,0],[318,347,7,0]],h:3.5});HE({t:[[282,347,6,0],[300,350,7,0],[318,347,6,0]],c:LIP,a:.6,op:'paint'});
 const mo=o.mouth==null?1:o.mouth;if(mo){HE({t:[[281,341,4*mo,0],[300,342,4.6*mo,0],[319,341,4*mo,0]],h:-7});HE({t:[[283,341,2.6*mo,0],[300,342,3.2*mo,0],[317,341,2.6*mo,0]],c:[.06,.02,.02],a:1,op:'paint'});
  HE({t:[[290,339.5,1.8*mo,0],[310,339.5,1.8*mo,0]],c:[.6,.52,.34],a:.7,op:'paint'})}
 {const mk=pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=.6;for(let c=0;c<6;c++){const p=R(285+c*6,346);x.beginPath();x.moveTo(p[0],p[1]);x.lineTo(p[0]+1,p[1]+5);x.stroke()}});pr2PaintMask(C,mk,[.3,.1,.09],.45)}
 /* sangre seca de la nariz y comisuras */
 {const mk=pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=2;const a=R(292,313),b=R(290,326),c2=R(293,333);x.beginPath();x.moveTo(a[0],a[1]);x.quadraticCurveTo(b[0],b[1],c2[0],c2[1]);x.stroke();x.lineWidth=1.5;const d=R(321,343),e=R(323,356);x.beginPath();x.moveTo(d[0],d[1]);x.lineTo(e[0],e[1]);x.stroke()});pr2PaintMask(C,mk,[.28,.03,.02],.75,{sp:.5})}
 /* pelo al rape: sombra fina y pareja, entradas suaves */
 {const{W,H,S,Z,A,M,P}=C,hc=o.hairC||[.09,.072,.06];for(let y=0;y<Math.floor(262*S);y++)for(let x=0;x<W;x++){const i=y*W+x;if(M[i]!=1)continue;const hx=x/S,hy=y/S,dx=hx-300,hl=(o.hairLine||192)+.0042*dx*dx+Math.sin(hx*.12)*2.5+8*Math.max(0,1-Math.abs(Math.abs(dx)-40)/26);if(hy>hl+6||Math.abs(dx)>84)continue;const fine=pr2Fbm(hx*.85,hy*.85,2),thin=pr2Fbm(hx*.05+5,hy*.05,3),edge=Math.max(0,Math.min(1,(hl+6-hy)/16));const w=Math.min(1,(.5+.45*fine)*(.75+.35*thin))*edge*edge*(o.hair||1);if(w<=0)continue;A[i*3]+=(hc[0]-A[i*3])*w;A[i*3+1]+=(hc[1]-A[i*3+1])*w;A[i*3+2]+=(hc[2]-A[i*3+2])*w;P[i]=.07+.1*(1-w);if(w>.7)M[i]=3}}
 /* barba (Gaspar) o barba de días */
 {const{W,H,S,Z,A,M,P}=C,bd=o.beard||0;for(let y=Math.floor(280*S);y<Math.floor(410*S);y++)for(let x=Math.floor(215*S);x<Math.floor(385*S);x++){const i=y*W+x;if(M[i]!=1&&M[i]!=3)continue;const hx=x/S,hy=y/S;
  const inMouth=hy>333&&hy<352&&Math.abs(hx-300)<22;const top=318+.006*(hx-300)*(hx-300)-(bd?16:0);if(hy<top)continue;
  if(!bd){if(inMouth)continue;const w=.35*Math.min(1,(hy-top)/10)*(.6+.4*pr2Fbm(hx*.7,hy*.7,2));A[i*3]*=1-w*.55;A[i*3+1]*=1-w*.58;A[i*3+2]*=1-w*.56;continue}
  const n=pr2Fbm(hx*.25+hy*.05,hy*.12,3),edge=Math.min(1,(hy-top)/14);const w=Math.max(0,Math.min(1,(n-.25)*2.2))*Math.max(0,edge)*bd;if(inMouth&&hy>337&&hy<346)continue;
  A[i*3]+=(.09-A[i*3])*w;A[i*3+1]+=(.07-A[i*3+1])*w;A[i*3+2]+=(.055-A[i*3+2])*w;Z[i]+=w*(2.5+3*n)*S;if(w>.5)M[i]=3;P[i]=.08}}
}
/* torso demacrado: pecho plano, costillas, clavículas, esternón, tendones del cuello */
function pr2Torso(C,o){const O=s=>pr2Op(C,s),SK=o.SK,X=(sd,x)=>300+sd*(x-300),sym=f=>{f(1);f(-1)};
 O({e:[300,560,136,190],h:56,c:SK,op:'max',pr:'dome'});
 /* línea de los hombros: se recorta el óvalo y la pendiente la forman los trapecios */
 {const{W,H,S,Z}=C;for(let y=0;y<Math.floor(470*S);y++)for(let x=0;x<W;x++){const X0=x/S,Y0=y/S,ax=300-Math.abs(X0-300);if(ax>264)continue;const ly=390+(264-ax)*(62/92);if(Y0<ly)Z[y*W+x]=-1e9}}
 sym(sd=>{O({t:[[X(sd,268),396,17,8],[X(sd,232),421,19,10],[X(sd,198),447,17,12]],h:24,c:SK,op:'smax',k:20});O({e:[X(sd,194),462,32,25],h:42,c:SK,op:'smax',k:26});
  O({t:pr2Spline([[X(sd,290),442,9,0],[X(sd,250),436,10,0],[X(sd,214),441,9.5,0],[X(sd,192),450,8,0]],4),h:6});O({e:[X(sd,250),426,24,10],h:-4});
  O({e:[X(sd,186),452,12,10],h:4});O({e:[X(sd,250),494,44,34,sd*.15],h:3});
  for(let r=0;r<8;r++){const y0=500+r*19.5,st=332+r*2,len=48+r*8,dr=14+r*6.5;const rib=pr2Spline([[X(sd,st),y0,6.5],[X(sd,st+len*.5),y0+dr*.3,7],[X(sd,st+len),y0+dr,6]].map(p=>[p[0],p[1],p[2],0]),5);const a2=1.4+r*.24;O({t:rib,h:a2});O({t:rib.map(p=>[p[0],p[1]+9.8,5.2,0]),h:-a2*1.05})}
  O({t:pr2Spline([[X(sd,306),604,8,0],[X(sd,350),626,9,0],[X(sd,404),650,9,0]],5),h:4});O({e:[X(sd,330),654,58,22,sd*.35],h:-8});
  O({e:[X(sd,206),560,26,80],c:[.62,.47,.40],a:.22,op:'paint'})});
 O({t:[[300,447,10,0],[300,525,11,0],[300,598,8,0]],h:3});O({e:[300,440,14,9],h:-7});O({e:[300,612,18,14],h:-7});
 O({t:[[300,352,33,6],[300,428,38,8]],h:34,c:SK,op:'smax',k:22});
 sym(sd=>{O({t:[[X(sd,257),324,9,0],[X(sd,275),383,10,0],[X(sd,292),438,8.5,0]],h:6});O({t:[[X(sd,264),332,6,0],[X(sd,283),436,6,0]],c:[.55,.42,.36],a:.22,op:'paint'})});O({e:[300,394,10,13],h:5})}
/* ---- Kimey Pinto: escribiendo en su celda, en los huesos, ojos rojos y cansados ---- */
function pr2Kimey(C){const O=s=>pr2Op(C,s),SK=[.86,.65,.51],BL=[.33,.03,.02],sym=f=>{f(1);f(-1)},X=(sd,x)=>300+sd*(x-300);
 const TA=-.07,TC=Math.cos(TA),TS=Math.sin(TA),PX=300,PY=380,R=(x,y)=>[PX+(x-PX)*TC-(y-PY)*TS,PY+(x-PX)*TS+(y-PY)*TC];
 const HE=(s)=>{if(s.e){const p=R(s.e[0],s.e[1]);s.e=[p[0],p[1],s.e[2],s.e[3],(s.e[4]||0)+TA]}else s.t=s.t.map(q=>{const p=R(q[0],q[1]);return[p[0],p[1],q[2],q[3]]});O(s)};
 /* escritorio de madera y hoja manchada */
 {const{W,H,S,Z,A,M,P,U}=C;for(let y=Math.floor(652*S);y<H;y++)for(let x=0;x<W;x++){const i=y*W+x,Y=y/S,z=(96+(Y-652)*.12)*S;if(z>Z[i]){Z[i]=z;A[i*3]=.30;A[i*3+1]=.19;A[i*3+2]=.11;M[i]=5;P[i]=.16;U[i]=0}}
  const pts=[[226,694],[414,688],[436,800],[210,800]],inside=(X0,Y0)=>{let c=false;for(let a=0,b=3;a<4;b=a++){const p=pts[a],q=pts[b];if((p[1]>Y0)!=(q[1]>Y0)&&X0<(q[0]-p[0])*(Y0-p[1])/(q[1]-p[1])+p[0])c=!c}return c};
  for(let y=Math.floor(686*S);y<H;y++)for(let x=Math.floor(205*S);x<Math.min(W,440*S);x++){if(!inside(x/S,y/S))continue;const i=y*W+x;Z[i]+=.8*S;A[i*3]=.80;A[i*3+1]=.75;A[i*3+2]=.62;M[i]=6;P[i]=.05}
  pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1.5;for(let l=0;l<8;l++){const y0=712+l*10.5;x.beginPath();x.moveTo(236+l*1.2,y0);for(let s=0;s<26;s++){const xx=236+l*1.2+s*6.6;if(xx>404+l*2.6)break;x.lineTo(xx,y0+Math.sin(s*1.9+l)*2.2+(pr2Hash(s,l)-.5)*1.6)}x.stroke()}}),[.12,.1,.09],.7);
  pr2PaintMask(C,pr2Mask(C,x=>{x.fillStyle='#000';x.globalAlpha=.8;x.beginPath();x.ellipse(392,764,17,10,.5,0,7);x.fill();x.globalAlpha=.55;for(let d=0;d<5;d++){x.beginPath();x.ellipse(372+d*9,746+d*3,3+d*.6,2,0,0,7);x.fill()}}),BL,.85,{sp:.6})}
 pr2Torso(C,{SK});
 pr2Head(C,HE,R,{SK,look:[0,-3.5]});
 {const mk=pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=2.4;const a=R(256,152),b=R(292,154),c=R(334,176);x.beginPath();x.moveTo(a[0],a[1]);x.quadraticCurveTo(b[0],b[1],c[0],c[1]);x.stroke()});pr2PaintMask(C,mk,[.46,.14,.12],.85,{h:2,sp:.45,m:1})}
 {const mk=pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1.2;for(let s=0;s<8;s++){const t=s/7,p=R(256+t*78,152+t*t*24+(1-t)*t*6);x.beginPath();x.moveTo(p[0]-3,p[1]-5);x.lineTo(p[0]+3,p[1]+5);x.stroke()}});pr2PaintMask(C,mk,[.08,.05,.05],.9,{h:1})}
 /* brazos flacos: los antebrazos se apoyan sobre el escritorio */
 sym(sd=>{O({t:[[X(sd,188),468,22,20],[X(sd,177),535,17,24],[X(sd,171),600,16,28]],h:19,c:SK,op:'smax',k:10});O({e:[X(sd,186),478,20,30,sd*.1],h:4,op:'add'});O({e:[X(sd,178),540,11,24],h:2.5,op:'add'});O({e:[X(sd,171),610,13,12],h:6,op:'add'})});
 O({t:[[172,614,16,62],[192,636,16,84],[215,668,13.5,101],[244,700,11.5,104]],h:16,c:SK,op:'max'});O({t:[[428,614,16,62],[408,638,16,85],[387,670,13.5,102],[368,704,11.5,104]],h:16,c:SK,op:'max'});O({e:[196,640,10,20,-.7],h:2.5,op:'add'});O({e:[404,642,10,20,.7],h:2.5,op:'add'});
 /* mano que escribe (con el lápiz) y mano apoyada en la hoja */
 const fing=(p,r,c)=>O({t:p.map(q=>[q[0],q[1],r,q[2]]),h:r*1.1,c:c||SK,op:'max'});
 O({e:[262,716,22,16,-.45],z:104,h:13,c:SK,op:'max'});
 O({t:[[284,684,4.2,128],[308,748,3.6,120]],h:4,c:[.76,.6,.2],m:7,sp:.3,op:'max'});O({t:[[282,679,4.3,129],[285,688,4.3,128]],h:4,c:[.72,.44,.44],op:'max'});O({t:[[306,744,2.9,121],[310,754,1.1,117]],h:3,c:[.2,.18,.17],m:7,op:'max'});
 fing([[272,704,118],[287,712,121],[295,724,120]],5.2);fing([[269,716,114],[284,727,117],[291,738,114]],5.5);fing([[257,725,108],[268,737,109],[274,745,107]],4.9);fing([[249,722,104],[255,734,105],[259,742,103]],4.3);fing([[249,705,112],[266,697,118],[281,700,122]],5.8);
 O({e:[352,724,24,17,.3],z:104,h:9,c:SK,op:'max'});fing([[340,730,108],[328,745,108],[320,758,106]],4.7);fing([[352,738,108],[344,756,108],[339,770,106]],4.9);fing([[364,740,107],[361,758,107],[358,771,105]],4.6);fing([[374,735,106],[375,752,106],[374,764,104]],4);fing([[334,713,108],[319,715,108],[306,722,107]],5.3);
 for(const k of[[287,712],[284,727],[268,737],[344,756],[328,745],[361,758]])O({e:[k[0],k[1],4,4],h:1.5,op:'add'});
 for(const w of[[244,700,.9],[368,704,-.9]]){O({e:[w[0],w[1],15,8,w[2]],c:[.45,.07,.06],a:.8,op:'paint',sp:.7});O({e:[w[0],w[1],13,6,w[2]],h:1.5,op:'add'})}
 /* detalles grotescos: líneas de corte de carnicero, sello de la planta, moretones, llagas, herida cosida */
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=2.4;x.setLineDash([9,7]);x.beginPath();x.moveTo(190,566);x.quadraticCurveTo(300,598,410,566);x.stroke();x.beginPath();x.moveTo(300,448);x.lineTo(300,640);x.stroke();x.beginPath();x.moveTo(202,474);x.quadraticCurveTo(212,560,232,644);x.stroke();x.setLineDash([]);x.font='bold 20px Arial';x.save();x.translate(354,532);x.rotate(-.08);x.fillText('LOMO-3',-36,0);x.restore()}),[.1,.12,.2],.78);
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=2.2;x.save();x.translate(392,490);x.rotate(.25);x.beginPath();x.ellipse(0,0,27,17,0,0,7);x.stroke();x.font='bold 8.5px Arial';x.textAlign='center';x.fillText('LA MATANZA',0,-3);x.font='bold 11px Arial';x.fillText('APTO',0,10);x.restore()}),[.36,.14,.44],.65);
 for(const b of[[216,524,26,36],[386,604,20,26],[168,522,13,22]])O({e:[b[0],b[1],b[2],b[3]],c:[.40,.27,.36],a:.4,op:'paint'});O({e:[218,526,15,21],c:[.55,.5,.26],a:.22,op:'paint'});
 for(const s of[[196,480,5],[420,456,4.5],[182,562,4],[254,616,3.6]]){O({e:[s[0],s[1],s[2],s[2]],h:1.5,op:'add',pr:'ridge'});O({e:[s[0],s[1],s[2]*.7,s[2]*.7],c:[.42,.05,.04],a:.95,op:'paint',sp:.8})}
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=2.2;x.beginPath();x.moveTo(246,630);x.quadraticCurveTo(300,642,356,632);x.stroke()}),[.32,.04,.03],.95,{h:-1.6,sp:.8});
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1.2;for(let s=0;s<11;s++){const t=s/10,px=248+t*106,py=631+Math.sin(t*3.1)*9-t*2;x.beginPath();x.moveTo(px-2,py-5);x.lineTo(px+2,py+5);x.stroke()}x.lineWidth=1.8;for(const d of[[264,634,16],[318,638,12]]){x.beginPath();x.moveTo(d[0],d[1]);x.lineTo(d[0]+1,d[1]+d[2]);x.stroke()}}),[.12,.03,.02],.85,{sp:.7,h:.5});
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1.8;for(const v of[[[180,500],[174,560],[176,600]],[[420,500],[426,560],[424,600]],[[196,640],[216,672],[240,694]],[[404,642],[386,674],[372,700]],[[279,362],[284,400],[288,430]]]){x.beginPath();x.moveTo(v[0][0],v[0][1]);x.quadraticCurveTo(v[1][0],v[1][1],v[2][0],v[2][1]);x.stroke()}}),[.42,.42,.5],.28,{h:1.1});
 pr2Detail(C,{dirt:.45});
 return{key:[-.4,-.78,.5],keyC:[1.45,1.24,1.0],fillC:[.10,.12,.16],amb:.03,sat:.62}}
/* ---- Gaspar: sentado en el suelo abrazando las rodillas, ojos cerrados e hinchados, barba ---- */
function pr2Gaspar(C){const O=s=>pr2Op(C,s),SK=[.84,.64,.52],sym=f=>{f(1);f(-1)},X=(sd,x)=>300+sd*(x-300);
 const TA=.16,TC=Math.cos(TA),TS=Math.sin(TA),PX=300,PY=390,R=(x,y)=>[PX+(x-PX)*TC-(y-PY)*TS,PY+(x-PX)*TS+(y-PY)*TC];
 const HE=(s)=>{if(s.e){const p=R(s.e[0],s.e[1]+18);s.e=[p[0],p[1],s.e[2],s.e[3],(s.e[4]||0)+TA]}else s.t=s.t.map(q=>{const p=R(q[0],q[1]+18);return[p[0],p[1],q[2],q[3]]});O(s)};
 const RH=(x,y)=>R(x,y+18);
 /* suelo de cemento húmedo */
 {const{W,H,S,Z,A,M,P,U}=C;for(let y=Math.floor(740*S);y<H;y++)for(let x=0;x<W;x++){const i=y*W+x,Y=y/S,z=(2+(Y-740)*.5)*S;if(z>Z[i]){Z[i]=z;const n=pr2Fbm(x/S*.04,Y*.04,4);A[i*3]=.16*(.8+.4*n);A[i*3+1]=.155*(.8+.4*n);A[i*3+2]=.145*(.8+.4*n);M[i]=0;P[i]=.18+.25*Math.max(0,n-.5);U[i]=0}}}
 pr2Torso(C,{SK});
 /* piernas recogidas: muslos hacia atrás, rodillas huesudas al frente, canillas hasta el suelo */
 sym(sd=>{O({t:[[X(sd,222),724,31,22],[X(sd,236),612,28,56],[X(sd,246),570,26,72]],h:26,c:SK,op:'max'});
  O({e:[X(sd,246),562,33,31],z:80,h:34,c:SK,op:'smax',k:10});O({e:[X(sd,246),553,19,13],h:6});O({e:[X(sd,240),578,12,9],h:-4});
  O({t:[[X(sd,248),586,23,104],[X(sd,254),690,17,88],[X(sd,260),772,15,72]],h:18,c:SK,op:'smax',k:8});O({t:[[X(sd,250),600,6,0],[X(sd,258),760,5,0]],h:3});
  O({e:[X(sd,266),790,34,16],z:66,h:16,c:SK,op:'max'});for(let f=0;f<4;f++)O({e:[X(sd,240+f*10),798,5,6],h:2});
  O({e:[X(sd,246),560,42,40],c:[.78,.52,.44],a:.25,op:'paint'})});
 /* brazos que rodean las piernas; manos entrelazadas al frente */
 sym(sd=>{O({t:[[X(sd,190),470,21,24],[X(sd,178),540,17,30],[X(sd,180),604,16,40]],h:18,c:SK,op:'max'});O({e:[X(sd,180),610,13,12],h:5});
  O({t:[[X(sd,182),612,16,98],[X(sd,215),640,15,138],[X(sd,262),652,12.5,146]],h:16,c:SK,op:'max'});O({e:[X(sd,218),642,10,18,sd*-1.1],h:2.5});
  O({e:[X(sd,280),652,18,14,sd*.3],z:146,h:12,c:SK,op:'max'})});
 const fing=(p,r)=>O({t:p.map(q=>[q[0],q[1],r,q[2]]),h:r*1.1,c:SK,op:'max'});
 for(let f=0;f<4;f++){fing([[268,646+f*7,158],[290,644+f*7,162],[306,650+f*7,158]],4.4);fing([[332,649+f*7,157],[310,647+f*7,161],[294,653+f*7,157]],4.2)}
 /* grilletes de hierro con cadena */
 sym(sd=>{const wx=X(sd,256),wy=651;O({e:[wx,wy,14,18,sd*.25],z:150,h:8,c:[.30,.27,.24],m:7,op:'max'});O({e:[wx,wy,8,12,sd*.25],h:-6});O({e:[wx,wy,16,20,sd*.25],c:[.42,.06,.05],a:.5,op:'paint',sp:.6})});
 for(let l=0;l<7;l++){const y=672+l*17,x=262+Math.sin(l*.9)*6;O({e:[x,y,6,10,l%2?0:1.4],z:120-l*6,h:6,c:[.32,.29,.26],m:7,op:'max'});O({e:[x,y,3,6,l%2?0:1.4],h:-5})}
 /* cabeza inclinada: ojos cerrados, barba, pelo largo y sucio */
 pr2Head(C,HE,RH,{SK,closed:1,beard:1,mouth:.5,hair:1,hairLine:178,hairC:[.08,.065,.055]});
 {const{W,H,S,Z,A,M,P}=C;for(let y=Math.floor(100*S);y<Math.floor(330*S);y++)for(let x=Math.floor(196*S);x<Math.floor(424*S);x++){const i=y*W+x;if(Z[i]<-1e8||M[i]==2)continue;const hx=(x/S-PX)*TC+(y/S-PY)*TS+PX,hy=-(x/S-PX)*TS+(y/S-PY)*TC+PY-18,dx=hx-300,ad=Math.abs(dx);const st=pr2Noise(hx*.16,hy*.025+hx*.01),lock=pr2Noise(hx*.07,7.3);let lim=176+.0045*dx*dx+lock*22;if(ad>62)lim=Math.max(lim,150+(ad-62)*3.4+lock*40);if(hy>lim||ad>90)continue;const edge=Math.min(1,(lim-hy)/10);const w=Math.min(1,.65+.45*st)*edge;A[i*3]+=(.07-A[i*3])*w;A[i*3+1]+=(.056-A[i*3+1])*w;A[i*3+2]+=(.046-A[i*3+2])*w;Z[i]+=(1+3*st)*S*edge;if(w>.5)M[i]=3;P[i]=.1+.15*st}}
 /* lágrimas de sangre secas */
 {const mk=pr2Mask(C,x=>{x.strokeStyle='#000';for(const sd of[1,-1]){const a=RH(X(sd,262),262),b=RH(X(sd,257),300),c=RH(X(sd,262),336);x.lineWidth=2.6;x.beginPath();x.moveTo(a[0],a[1]);x.quadraticCurveTo(b[0],b[1],c[0],c[1]);x.stroke()}});pr2PaintMask(C,mk,[.30,.03,.02],.85,{sp:.55})}
 /* moretones, llagas, mugre */
 for(const b of[[200,500,22,30],[400,470,18,24],[230,600,20,16]])O({e:[b[0],b[1],b[2],b[3]],c:[.40,.27,.36],a:.4,op:'paint'});
 for(const s of[[180,486,4.5],[410,520,4],[262,700,4]]){O({e:[s[0],s[1],s[2],s[2]],h:1.4,pr:'ridge'});O({e:[s[0],s[1],s[2]*.7,s[2]*.7],c:[.42,.05,.04],a:.95,op:'paint',sp:.8})}
 pr2PaintMask(C,pr2Mask(C,x=>{x.font='bold 17px Arial';x.save();x.translate(222,468);x.rotate(-.12);x.fillText('PALETA-7',-20,0);x.restore();x.strokeStyle='#000';x.lineWidth=2.2;x.setLineDash([8,6]);x.beginPath();x.moveTo(206,440);x.quadraticCurveTo(230,480,300,500);x.stroke()}),[.1,.12,.2],.72);
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1.8;for(const v of[[[186,500],[180,560],[182,600]],[[414,500],[420,560],[418,600]],[[200,622],[226,640],[250,650]],[[400,622],[374,640],[350,650]]]){x.beginPath();x.moveTo(v[0][0],v[0][1]);x.quadraticCurveTo(v[1][0],v[1][1],v[2][0],v[2][1]);x.stroke()}}),[.42,.42,.5],.28,{h:1.1});
 pr2Detail(C,{dirt:.6});
 return{key:[.5,-.78,.45],keyC:[1.4,1.2,.98],fillC:[.09,.11,.15],rim:[-.8,-.3,-.25],amb:.03,sat:.6}}
/* ---- Valentino Torres, el técnico: cerdo grande y gordo, aterrado, casco, radio en la oreja ---- */
function pr2Tecnico(C){const O=s=>pr2Op(C,s),SK=[.86,.62,.58],SKD=[.66,.44,.44],CL=[.22,.25,.28],sym=f=>{f(1);f(-1)},X=(sd,x)=>300+sd*(x-300);
 /* cuerpo gordo con uniforme de mantención */
 O({e:[300,660,196,210],h:74,c:CL,m:4,op:'max'});
 sym(sd=>{O({e:[X(sd,128),520,62,52],z:10,h:52,c:CL,m:4,op:'smax',k:24});O({t:[[X(sd,96),540,52,40],[X(sd,84),700,56,46],[X(sd,90),800,58,46]],h:40,c:CL,m:4,op:'smax',k:14})});
 O({t:[[300,470,8,0],[300,800,8,0]],h:2.5});pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=3;x.beginPath();x.moveTo(300,470);x.lineTo(302,800);x.stroke()}),[.08,.08,.09],.8,{h:-1,sp:.5});
 for(const y of[662,736]){O({t:[[110,y+10,15,0],[300,y,15,0],[490,y+10,15,0]],c:[.80,.78,.60],a:1,op:'paint',pr:'flat',sp:.6,m:7});O({t:[[110,y+10,15,0],[300,y,15,0],[490,y+10,15,0]],h:1.2,pr:'flat'})}
 O({e:[375,560,34,28],h:4});pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1.6;x.strokeRect(343,536,64,48);x.beginPath();x.moveTo(343,548);x.lineTo(407,548);x.stroke()}),[.1,.11,.12],.7);
 O({t:[[352,522,3.4,96],[354,560,3,94]],h:3,c:[.7,.1,.1],m:7,op:'max'});
 pr2PaintMask(C,pr2Mask(C,x=>{x.fillStyle='#000';x.fillRect(218,532,72,26)}),[.78,.76,.68],.95,{h:1});pr2PaintMask(C,pr2Mask(C,x=>{x.font='bold 10px Arial';x.fillText('V. TORRES',224,544);x.font='8px Arial';x.fillText('MANTENCIÓN',224,554)}),[.1,.1,.12],.95);
 pr2PaintMask(C,pr2Mask(C,x=>{x.fillStyle='#000';for(let s=0;s<38;s++){const a=pr2Hash(s,3)*6.28,r=pr2Hash(s,5)*70,px=330+Math.cos(a)*r*1.3,py=640+Math.sin(a)*r*.8,sz=1+pr2Hash(s,9)*5;x.beginPath();x.ellipse(px,py,sz,sz*(.6+pr2Hash(s,1)),a,0,7);x.fill()}x.beginPath();x.ellipse(250,700,22,12,.4,0,7);x.fill()}),[.25,.03,.02],.8,{sp:.55});
 /* cuello y papada */
 O({e:[300,440,120,60],z:30,h:62,c:SK,op:'smax',k:20});
 /* cabeza grande con mofletes */
 O({e:[300,296,126,132],z:50,h:92,c:SK,op:'max'});sym(sd=>{O({e:[X(sd,224),362,74,64],h:24});O({e:[X(sd,250),300,40,30],h:6})});O({e:[300,422,108,52],z:10,h:84,c:SK,op:'smax',k:14});
 O({t:[[216,405,8,0],[300,438,9,0],[384,405,8,0]],h:-4});
 /* orejas grandes y caídas (una desgarrada) */
 sym(sd=>{O({e:[X(sd,170),168,36,66,sd*-.62],z:56,h:20,c:SK,op:'max'});O({e:[X(sd,172),174,22,46,sd*-.62],h:-7});O({e:[X(sd,172),174,24,48,sd*-.62],c:[.78,.38,.4],a:.5,op:'paint'});
  pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1.4;for(let v=0;v<3;v++){x.beginPath();x.moveTo(X(sd,186),214-v*4);x.quadraticCurveTo(X(sd,170+v*4),170,X(sd,150-v*3),126+v*6);x.stroke()}}),[.55,.22,.28],.4)});
 {const{W,H,S,Z}=C;for(let y=0;y<H;y++)for(let x=0;x<W;x++){const X0=x/S,Y0=y/S,d=Math.hypot((X0-414)/14,(Y0-120)/18);if(d<1)Z[y*W+x]=-1e9}}
 O({e:[420,132,12,14],c:[.45,.05,.05],a:.9,op:'paint',sp:.7});
 /* frente arrugada de terror, cejas levantadas */
 for(let k=0;k<2;k++){const yy=222+k*8;O({t:pr2Spline([[262,yy+4,3.5,0],[284,yy-1+k,4,0],[300,yy+2,4,0],[318,yy-2,4,0],[338,yy+5,3.5,0]],4),h:-1.8})}
 sym(sd=>{O({t:[[X(sd,270),232,7,0],[X(sd,236),222,8,0],[X(sd,206),232,6,0]],h:6})});
 /* ojos desorbitados de terror: blanco alrededor del iris, pupilas diminutas, párpados recogidos */
 sym(sd=>{const ex=X(sd,236);O({e:[ex,262,27,23],h:-10});O({e:[ex,266,33,29],c:SKD,a:.5,op:'paint'});
  O({e:[ex,262,17.5,15.5],z:118,h:11,c:[.90,.86,.76],m:2,op:'smax',k:3});O({e:[ex,262,17.5,15.5],c:[.75,.25,.22],a:.4,op:'paint',pr:'cone'}.pr?{e:[ex,262,18,16],c:[.7,.2,.18],a:.35,op:'paint'}:{});
  O({e:[ex+sd*3,264,5.6,5.6],c:[.22,.12,.06],a:1,op:'paint',pr:'flat'});O({e:[ex+sd*3,264,1.7,1.7],c:[.01,0,0],a:1,op:'paint',pr:'flat'});O({e:[ex+sd*3-2,261,1.3,1.3],c:[1,1,1],a:.8,op:'paint',pr:'flat',sp:2});
  O({t:[[ex-19,252,4,126],[ex,244,4.5,129],[ex+19,252,4,126]],h:4,c:SK,op:'smax',k:3});O({t:[[ex-17,276,3.6,124],[ex,281,4,125],[ex+17,276,3.6,124]],h:3.5,c:[.84,.52,.52],op:'smax',k:3});
  O({t:[[ex-20,286,3,0],[ex,293,3.4,0],[ex+20,286,3,0]],h:-2.2});O({t:[[ex-18,236,3,0],[ex,230,3,0],[ex+18,236,3,0]],h:-2})});
 {const mk=pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=.8;for(const ex of[236,364])for(let v=0;v<14;v++){const a=v/14*6.28;x.beginPath();x.moveTo(ex+Math.cos(a)*17,262+Math.sin(a)*15);x.quadraticCurveTo(ex+Math.cos(a+.3)*12,262+Math.sin(a+.3)*11,ex+Math.cos(a)*8.5,262+Math.sin(a)*8);x.stroke()}});pr2PaintMask(C,mk,[.62,.08,.07],.6)}
 /* hocico enorme con fosas, arrugas encima */
 O({e:[300,330,56,44],z:136,h:38,c:[.90,.60,.58],op:'smax',k:8});O({e:[300,330,60,48],c:[.5,.32,.32],a:.0,op:'paint'});O({e:[300,332,46,35],h:4,pr:'flat'}.pr&&{e:[300,332,44,33],h:3});
 sym(sd=>{O({e:[X(sd,282),334,9.5,13.5,sd*.15],h:-15});O({e:[X(sd,282),334,9.5,13.5,sd*.15],c:[.12,.03,.04],a:1,op:'paint'})});
 O({e:[300,330,54,42],c:[.95,.6,.6],a:.25,op:'paint'});for(let k=0;k<2;k++)O({t:pr2Spline([[268,292-k*9,3,0],[286,287-k*9,3.4,0],[302,289-k*9,3.4,0],[318,286-k*9,3.4,0],[334,292-k*9,3,0]],4),h:-1.6});
 /* boca abierta de miedo: labio colgando, dientes amarillos, colmillos, baba */
 O({e:[300,398,46,26],h:-18});O({e:[300,398,42,22],c:[.16,.04,.05],a:1,op:'paint'});O({e:[300,410,26,9],c:[.5,.2,.24],a:.85,op:'paint',sp:.7});
 O({t:[[258,396,7,0],[300,426,8.5,0],[342,396,7,0]],h:5});O({t:[[258,398,6,0],[300,428,7.5,0],[342,398,6,0]],c:[.72,.40,.42],a:.55,op:'paint',sp:.5});
 for(const k of[-2.2,-1,0,1.1,2.3]){const w=k==0?5.4:4.4;O({e:[300+k*10,380+Math.abs(k)*1.5+(k==1.1?1.5:0),w,6.2-Math.abs(k)*.5],c:[.76,.67,.46],a:1,op:'paint',sp:.45,h:2.2,pr:'flat'})}O({e:[311,382,4.5,6],c:[.4,.32,.2],a:.5,op:'paint'});
 sym(sd=>{O({t:[[X(sd,266),384,4.5,0],[X(sd,270),404,2,0]],c:[.86,.8,.62],a:1,op:'paint',sp:.6,h:3,pr:'flat'});O({t:[[X(sd,250),392,4,0],[X(sd,240),418,4,0]],h:-3})});
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=2.4;x.beginPath();x.moveTo(318,424);x.quadraticCurveTo(323,460,316,496);x.stroke();x.beginPath();x.arc(316,500,3.4,0,7);x.fill();x.lineWidth=1.4;x.beginPath();x.moveTo(282,422);x.quadraticCurveTo(280,440,284,452);x.stroke()}),[.86,.76,.76],.55,{sp:1.4,h:1.6});
 /* sudor frío en frente y hocico */
 for(let s=0;s<16;s++){const px=212+pr2Hash(s,11)*176,py=226+pr2Hash(s,13)*170;if(Math.hypot(px-300,py-330)<40)continue;const r=2.4+pr2Hash(s,17)*2.8;O({e:[px,py,r,r*1.35],h:2.4,pr:'dome'});O({e:[px,py,r,r*1.35],c:[.98,.9,.88],a:.45,op:'paint',sp:2.2});O({t:[[px,py,r*.4,0],[px+1,py+r*3,r*.25,0]],c:[.98,.9,.88],a:.3,op:'paint',sp:1.8})}
 /* cerdas finas */
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=.6;for(let s=0;s<420;s++){const px=180+pr2Hash(s,21)*240,py=190+pr2Hash(s,23)*260,a=-1.2+pr2Hash(s,27)*.6,l=3+pr2Hash(s,29)*4;x.beginPath();x.moveTo(px,py);x.lineTo(px+Math.cos(a)*l,py+Math.sin(a)*l);x.stroke()}}),[.98,.86,.78],.35);
 /* casco azul de faena, rayado y abollado */
 {const{W,H,S,Z,A,M,P,U}=C;for(let y=0;y<Math.floor(214*S);y++)for(let x=0;x<W;x++){const X0=x/S,Y0=y/S,u=(X0-300)/140,v=(Y0-178)/96,r=u*u+v*v;if(r>=1||Y0>206)continue;const dent=Math.max(0,1-Math.hypot((X0-352)/26,(Y0-128)/18))*7;const z=(108+74*Math.sqrt(1-r)-dent)*S,i=y*W+x;if(z>Z[i]){Z[i]=z;const sc=pr2Fbm(X0*.05,Y0*.05,4);A[i*3]=.10*(.8+.4*sc);A[i*3+1]=.22*(.8+.4*sc);A[i*3+2]=.46*(.8+.4*sc);M[i]=7;P[i]=.55;U[i]=0}}}
 O({e:[300,206,168,24],z:150,h:10,c:[.09,.20,.42],m:7,sp:.5,op:'max'});
 for(const xx of[262,300,338])O({t:[[xx,96,6,0],[xx+(xx-300)*.12,196,7,0]],h:4});
 pr2PaintMask(C,pr2Mask(C,x=>{x.strokeStyle='#000';x.lineWidth=1;for(let s=0;s<16;s++){const px=200+pr2Hash(s,31)*200,py=110+pr2Hash(s,33)*80;x.beginPath();x.moveTo(px,py);x.lineTo(px+12+pr2Hash(s,35)*14,py+3*pr2Hash(s,37));x.stroke()}}),[.6,.62,.66],.5);
 pr2PaintMask(C,pr2Mask(C,x=>{x.fillStyle='#000';x.save();x.translate(300,160);x.rotate(-.04);x.fillRect(-34,-9,68,18);x.restore()}),[.85,.72,.2],.85);pr2PaintMask(C,pr2Mask(C,x=>{x.font='bold 9px Arial';x.textAlign='center';x.save();x.translate(300,164);x.rotate(-.04);x.fillText('MANTENCIÓN',0,0);x.restore()}),[.1,.08,.05],.9);
 /* radio en la oreja, sostenida con una mano de cerdo (dedos gruesos con pezuñas) */
 O({t:[[150,382,30,150],[116,480,38,120],[96,580,44,90]],h:30,c:CL,m:4,op:'max'});O({t:[[160,370,26,152],[150,388,26,152]],h:6,c:[.16,.18,.2],m:4,op:'max'});
 {const{W,H,S,Z,A,M,P,U}=C,cx=150,cy=292,ca=Math.cos(-.18),sa=Math.sin(-.18);for(let y=Math.floor(220*S);y<Math.floor(370*S);y++)for(let x=Math.floor(100*S);x<Math.floor(205*S);x++){const dx=x/S-cx,dy=y/S-cy,u=dx*ca+dy*sa,v=-dx*sa+dy*ca;if(Math.abs(u)>24||Math.abs(v)>52)continue;const e=Math.min(24-Math.abs(u),52-Math.abs(v)),z=(176+Math.min(6,e*.8))*S,i=y*W+x;if(z>Z[i]){Z[i]=z;A[i*3]=.06;A[i*3+1]=.06;A[i*3+2]=.07;M[i]=7;P[i]=.45;U[i]=0;if(v<-20&&v>-44&&Math.abs(u)<15&&((Math.round(u/4)+Math.round(v/4))&1)){Z[i]-=1.5*S;A[i*3]=.02;A[i*3+1]=.02;A[i*3+2]=.02}}}}
 O({t:[[132,246,4,182],[120,170,3,182]],h:4,c:[.05,.05,.06],m:7,op:'max'});O({e:[120,168,5,5],z:182,h:5,c:[.05,.05,.06],m:7,op:'max'});O({e:[162,252,3,3],c:[1,.1,.05],a:1,op:'paint',sp:1.5});
 O({e:[178,330,32,26,-.4],z:182,h:20,c:SK,op:'max'});
 const fing=(p,r,c)=>O({t:p.map(q=>[q[0],q[1],r,q[2]]),h:r*1.1,c:c||SK,op:'max'});
 for(let f=0;f<3;f++){const y0=300+f*20;fing([[190,y0+8,200],[172,y0,204],[152,y0+2,204]],9);O({e:[146,y0+3,8,7.5],z:204,h:7,c:[.12,.09,.08],m:7,sp:.6,op:'max'})}
 fing([[198,350,198],[206,316,202],[198,290,204]],9.5);O({e:[196,284,8,8],z:206,h:7,c:[.12,.09,.08],m:7,sp:.6,op:'max'});
 pr2Detail(C,{dirt:.55});
 return{key:[-.45,-.75,.5],keyC:[1.35,1.18,1.0],fillC:[.12,.13,.17],amb:.035,sat:.58}}
/* ---- integración con las cintas: los dibujos se reemplazan por los retratos esculpidos ---- */
const PR2F={kimey:pr2Kimey,gaspar:pr2Gaspar,tecnico:pr2Tecnico},PR2K={};
function pr2Make(k){const w=PERF?270:360,C=pr2Ctx(w,Math.round(w*4/3)),o=PR2F[k](C)||{},c=pr2Canvas(C,o),x=c.getContext('2d');
 /* bordes que se desvanecen: el escritorio o el suelo no cortan en seco sobre la cinta */
 x.globalCompositeOperation='destination-in';let g=x.createLinearGradient(0,0,0,c.height);g.addColorStop(0,'rgba(0,0,0,1)');g.addColorStop(.86,'rgba(0,0,0,1)');g.addColorStop(1,'rgba(0,0,0,0)');x.fillStyle=g;x.fillRect(0,0,c.width,c.height);
 g=x.createLinearGradient(0,0,c.width,0);g.addColorStop(0,'rgba(0,0,0,0)');g.addColorStop(.1,'rgba(0,0,0,1)');g.addColorStop(.9,'rgba(0,0,0,1)');g.addColorStop(1,'rgba(0,0,0,0)');x.fillStyle=g;x.fillRect(0,0,c.width,c.height);x.globalCompositeOperation='source-over';return c}
/* se genera la primera vez que se abre una nota de ese personaje (con el juego en pausa) y queda guardado */
function sepiaPort(k){if(!PR2F[k])return null;const e=PR2K[k];if(e)return e.c||null;PR2K[k]={c:null};setTimeout(()=>{try{PR2K[k].c=pr2Make(k)}catch(err){console.warn('retrato',k,err)}},40);return null}
PORT_EYES.kimey=[[256,253],[326,248]];PORT_EYES.gaspar=[[284,268],[353,279]];PORT_EYES.tecnico=[];
