/* ===================== v25c: ropa con forma (armaduras, escudos, brujos, enemigos del Endless y skins) ===================== */
/* Antes las armaduras eran un cilindro, medias esferas y una caja pegados encima del cerdo, los brujos un cono y un tubo, los
   enemigos del Endless unas cajas, y las skins solo cambiaban el color. Ahora todo se arma con la forma del cuerpo (los mismos
   perfiles de torso, brazos y piernas de person16) en la pose de reposo y se pega al MISMO esqueleto del personaje con pesos
   por hueso: el peto sigue al torso, mangas, brazales y canilleras se doblan en codos y rodillas, y faldas y capas se reparten
   entre la cadera y los muslos (no se quedan quietas cuando camina).
   - Avatares (espejo y compañeros): el traje son hasta 3 mallas con piel: tela (CHM), metal (brilla) y runas (brillan solas).
   - Enemigos: la ropa se une a la malla del cuerpo (ningún dibujo extra por enemigo).
   - Las geometrías de cada traje se arman una sola vez por tipo de cuerpo (cerdo o humano) y se reutilizan (RP25.gc).
   - Escudos: una geometría con colores por vértice por material (madera o tela, metal y runas).
   - Skins: dibujo propio sobre la piel (brasas, podredumbre, escarcha, salpicaduras, grabados, circuitos), ojos de su color,
     adornos (puntadas y vendas, carámbanos, gotas, gema, líneas de neón) y material propio para oro, neón y fantasma. */
const RP25={seg:PERF?14:24,ls:PERF?8:12,gc:new Map()};
const OFF25=[[0,0,0],[0,1.55,0],[-.29,1.3,0],[-.29,.98,0],[.29,1.3,0],[.29,.98,0],[-.1,.72,0],[-.1,.36,0],[.1,.72,0],[.1,.36,0]];
/* perfiles (radio, altura) de person16: torso en el espacio del modelo; brazo y pierna en el de su hueso */
const TP25=[[.165,.665],[.19,.72],[.198,.8],[.186,.9],[.18,.98],[.198,1.08],[.226,1.2],[.236,1.28],[.215,1.36],[.13,1.42],[.06,1.45],[0,1.46]];
const AP25=[[.036,-.64],[.04,-.6],[.046,-.54],[.054,-.46],[.057,-.4],[.053,-.35],[.05,-.31],[.055,-.26],[.063,-.19],[.069,-.11],[.073,-.04],[.07,.01],[.055,.05],[0,.075]];
const LP25=[[.045,-.73],[.048,-.68],[.053,-.62],[.063,-.55],[.067,-.5],[.062,-.43],[.059,-.38],[.063,-.33],[.073,-.26],[.083,-.17],[.091,-.08],[.095,-.01],[.092,.03],[.07,.06],[0,.075]];
function ip25(P,y){if(y<=P[0][1])return P[0][0];for(let i=1;i<P.length;i++)if(y<=P[i][1]){const a=P[i-1],b=P[i],t=(y-a[1])/(b[1]-a[1]);return a[0]+(b[0]-a[0])*t}return P[P.length-1][0]}
/* tipo de cuerpo: los cerdos son más anchos y con delantal (o = separación mínima para no atravesarlo) */
const bt25=pig=>pig?{p:1,tw:1.12,tz:.72,fat:1,o:.042}:{p:0,tw:1,tz:.62,fat:0,o:.034};
function tD25(b){const tw=b.tw;return v=>{const y=v.y;if(v.z>0){v.z*=1+.1*sm16(1.0,1.16,y)*(1-sm16(1.3,1.43,y));if(b.fat)v.z+=.04*Math.max(0,1-Math.abs(y-.97)/.17)*Math.max(0,1-Math.abs(v.x)/(.27*tw))}else v.z*=1+.07*sm16(1.08,1.24,y)*(1-sm16(1.33,1.43,y));if(y>1.3)v.x*=1+.1*sm16(1.3,1.42,y)}}
const c25=h=>new THREE.Color(h);
function h25(x,y,z){const v=Math.sin(x*127.1+y*311.7+z*74.7)*43758.5453;return v-Math.floor(v)}
function nz25(x,y,z){const X=Math.floor(x),Y=Math.floor(y),Z=Math.floor(z),u=x-X,v=y-Y,w=z-Z,a=u*u*(3-2*u),bb=v*v*(3-2*v),c=w*w*(3-2*w),L=(p,q,t)=>p+(q-p)*t;
 return L(L(L(h25(X,Y,Z),h25(X+1,Y,Z),a),L(h25(X,Y+1,Z),h25(X+1,Y+1,Z),a),bb),L(L(h25(X,Y,Z+1),h25(X+1,Y,Z+1),a),L(h25(X,Y+1,Z+1),h25(X+1,Y+1,Z+1),a),bb),c)}
/* ---------- piezas ---------- */
function pt25(O,k,geo,bi,col){if(col!=null)col16(geo,col);O[k].push([geo,bi==null?0:bi]);return geo}
/* lámina que sigue al torso entre y0 e y1 (f: separación, número o función de y), ps/pl: parte de la vuelta (0 = adelante) */
function tS25(b,y0,y1,f,n,ps,pl,pd,seg){const pts=[];for(let i=0;i<=n;i++){const y=y0+(y1-y0)*i/n;pts.push(new THREE.Vector2(Math.max(.002,ip25(TP25,y)+(typeof f=='function'?f(y,i/n):f)),y))}
 const g=new THREE.LatheGeometry(pts,seg||RP25.seg,ps==null?Math.PI:ps,pl||Math.PI*2);g.scale(b.tw,1,b.tz);const D=tD25(b);disp16(g,pd?v=>{D(v);pd(v)}:D);return g}
/* punto sobre esa lámina (para remaches, hebillas, emblemas) */
function tP25(b,a,y,off){const r=ip25(TP25,y)+(off||0),v=new THREE.Vector3(Math.sin(a)*r*b.tw,y,Math.cos(a)*r*b.tz);tD25(b)(v);return v}
/* lámina de brazo ('a') o pierna ('l') del lado sd (-1 izquierda), en el espacio del hueso; queda en el del modelo con pesos de codo/rodilla */
function lS25(k,sd,y0,y1,f,n,ps,pl,col,seg){const P=k=='a'?AP25:LP25,pts=[];for(let i=0;i<=n;i++){const y=y0+(y1-y0)*i/n;pts.push(new THREE.Vector2(Math.max(.002,ip25(P,y)+(typeof f=='function'?f(y,i/n):f)),y))}
 const g=new THREE.LatheGeometry(pts,seg||RP25.ls,ps==null?Math.PI:ps,pl||Math.PI*2);g.scale(1,1,k=='a'?.92:.95);g.computeVertexNormals();if(col!=null)col16(g,col);return lB25(g,k,sd)}
function lB25(g,k,sd){const a=k=='a',bu=a?(sd<0?2:4):(sd<0?6:8),o=OFF25[bu];if(!g.attributes.color)col16(g,0xffffff);skinW16(g,bu,bu+1,(x,y)=>a?sm16(-.27,-.37,y):sm16(-.31,-.41,y));g.translate(o[0],o[1],o[2]);return g}
/* pieza de la cabeza (espacio de la cabeza) con la base repartida hacia el cuello */
function hB25(g,lo,hi){if(!g.attributes.color)col16(g,0xffffff);g.translate(0,1.55,0);if(lo!=null)skinW16(g,0,1,(x,y)=>sm16(lo,hi,y));return g}
/* falda (y0 arriba, y1 abajo): se ensancha hacia abajo y se reparte entre la cadera y los dos muslos */
function sk25(b,y0,y1,r0,r1,n,pd,ps,pl,seg,wT){const pts=[];for(let i=0;i<=n;i++){const t=i/n,y=y1+(y0-y1)*t;pts.push(new THREE.Vector2(r0+(r1-r0)*Math.pow(1-t,1.35),y))}
 const g=new THREE.LatheGeometry(pts,seg||RP25.seg,ps==null?Math.PI:ps,pl||Math.PI*2);g.scale(b.tw,1,b.tz*1.2);if(pd)disp16(g,pd);else g.computeVertexNormals();return skW25(g,wT||y0)}
function skW25(g,yT){const p=g.attributes.position,n=p.count,SI=new Uint16Array(n*4),SW=new Float32Array(n*4);
 for(let i=0;i<n;i++){const x=p.getX(i),y=p.getY(i),t=.88*sm16(yT-.06,yT-.44,y),l=Math.max(0,Math.min(1,.5-x/.26));SI[i*4]=0;SI[i*4+1]=6;SI[i*4+2]=8;SW[i*4]=1-t;SW[i*4+1]=t*l;SW[i*4+2]=t*(1-l)}
 g.setAttribute('skinIndex',new THREE.Uint16BufferAttribute(SI,4));g.setAttribute('skinWeight',new THREE.BufferAttribute(SW,4));return g}
function dm25(r,sx,sy,sz,th){const g=new THREE.SphereGeometry(r,PERF?8:12,PERF?4:6,0,Math.PI*2,0,th||Math.PI*.5);g.scale(sx,sy,sz);return g}
function tube25(pts,r,seg){return new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts),seg||Math.max(4,pts.length*3),r,PERF?3:5,false)}
function rv25(O,p,r,col,bi){pt25(O,'m',sph16(r||.011,PERF?4:6,PERF?3:4,p.x,p.y,p.z),bi,col||0xa8a8b0)}
/* colores: acero con borde inferior oscuro (sombra de la lámina de arriba) y canto superior; cuero y tela con ruido */
function stl25(c,y0,y1,dk){const C=c25(c),D=C.clone().multiplyScalar(dk||.5);return(x,y,z,o)=>{const t=(y-y0)/((y1-y0)||1);o.copy(C);if(t<.2)o.lerp(D,(1-t/.2)*.85);else if(t>.88)o.lerp(D,(t-.88)/.12*.5);o.multiplyScalar(.9+.18*t);return o}}
function nzc25(c,k,f){const C=c25(c);return(x,y,z,o)=>o.copy(C).multiplyScalar(1-k/2+k*nz25(x*(f||14),y*(f||14),z*(f||14)))}
function bld25(fn,k){const R=c25(0x4a0604);return(x,y,z,o)=>{fn(x,y,z,o);const n=nz25(x*11+7,y*11,z*11);if(n>.64)o.lerp(R,Math.min(1,(n-.64)/.18)*(k||.85));return o}}
/* ---------- piezas comunes de armadura ---------- */
function belt25(O,b,y,h,col,buck){pt25(O,'c',tS25(b,y,y+h,(yy,t)=>b.o+.03+.005*Math.sin(t*Math.PI),3),0,(x,yy,z,o)=>{o.set(col);const d=Math.min(yy-y,y+h-yy);if(d<.008)o.multiplyScalar(.6);return o});
 if(buck!=null){const p=tP25(b,0,y+h/2,b.o+.036);pt25(O,'m',box16(.064,h*1.1,.012,p.x,p.y,p.z),0,buck);pt25(O,'c',box16(.03,h*.56,.014,p.x,p.y,p.z+.002),0,c25(col).multiplyScalar(.7))}}
function pouch25(O,b,a,y,col){const p=tP25(b,a,y,b.o+.06),g=box16(.075,.08,.04,0,0,0);g.rotateY(a);g.translate(p.x,p.y,p.z);pt25(O,'c',g,0,nzc25(col,.25));
 const f=box16(.08,.03,.046,0,.03,0);f.rotateY(a);f.translate(p.x,p.y,p.z);pt25(O,'c',f,0,c25(col).multiplyScalar(.72))}
/* hombrera: cúpula sobre el hombro y n láminas que bajan por el brazo (lado de afuera) */
function pauld25(O,sd,col,n,r,k,spk){const C=k||'m',dm=dm25(r,1,.8,1.08);col16(dm,stl25(col,-.02,r*.8,.55));dm.rotateZ(-sd*.34);dm.translate(sd*.03,.03,0);pt25(O,C,lB25(dm,'a',sd),null);
 for(let i=1;i<n;i++){const y1=.0-i*.042,y0=y1-.058;pt25(O,C,lS25('a',sd,y0,y1,r*.42-i*.006,2,sd*Math.PI*.5-Math.PI*.72,Math.PI*1.44,stl25(col,y0,y1,.5)),null)}
 if(spk)for(let i=0;i<3;i++){const s=new THREE.ConeGeometry(.018,.085,PERF?4:6);s.rotateZ(-sd*(.9+i*.25));s.translate(sd*(.07+i*.025),.07-i*.03,-.03+i*.03);pt25(O,'m',lB25(s,'a',sd),null)}
 const rv=sph16(.012,6,4,sd*.12,.035,0);col16(rv,0xb0b0b8);pt25(O,'m',lB25(rv,'a',sd),null)}
/* brazal, codal y puño */
function vamb25(O,sd,col,k,ridge){const C=k||'m';pt25(O,C,lS25('a',sd,-.585,-.37,y=>.017+.008*sm16(-.5,-.585,y),5,null,null,stl25(col,-.585,-.37,.55)),null);
 const e=dm25(.052,1,1,.75);e.rotateX(-Math.PI/2);e.translate(0,-.32,-.03);col16(e,stl25(col,-.37,-.27,.6));pt25(O,C,lB25(e,'a',sd),null);
 pt25(O,C,lS25('a',sd,-.64,-.585,y=>.03+.022*sm16(-.6,-.64,y),2,null,null,stl25(col,-.64,-.585,.5)),null);
 if(ridge)for(let i=0;i<3;i++){const p=sph16(.009,5,3,sd*.068,-.42-i*.06,0);col16(p,0xc0c0c8);pt25(O,'m',lB25(p,'a',sd),null)}}
/* escarcelas: láminas sobre el muslo que cuelgan del cinturón (arriba siguen a la cadera, abajo al muslo) */
function tasset25(O,b,sd,col,n,k){const C=k||'m',bu=sd<0?6:8;for(let i=0;i<n;i++){const y1=.13-i*.085,y0=y1-.11,pts=[];for(let j=0;j<=3;j++){const y=y0+(y1-y0)*j/3;pts.push(new THREE.Vector2(.145+i*.009+.022*(y1-y)/.11,y))}
  const g=new THREE.LatheGeometry(pts,RP25.ls,sd*Math.PI*.22-Math.PI*.42,Math.PI*.84);g.scale(1,1,.95);g.computeVertexNormals();col16(g,stl25(col,y0,y1,.5));lB25(g,'l',sd);skinW16(g,0,bu,(x,y)=>sm16(.9,.62,y));pt25(O,C,g,null)}}
/* greba y rodillera */
function greave25(O,sd,col,k){const C=k||'m';pt25(O,C,lS25('l',sd,-.66,-.41,y=>.02+.012*sm16(-.47,-.41,y),5,null,null,stl25(col,-.66,-.41,.55)),null);
 const kc=dm25(.06,1.1,1,.7);kc.rotateX(Math.PI/2);kc.translate(0,-.36,.055);col16(kc,stl25(col,-.42,-.3,.6));pt25(O,C,lB25(kc,'l',sd),null)}
function gorget25(O,b,col){pt25(O,'m',tS25(b,1.32,1.43,(y,t)=>b.o+.022+.012*t,4),0,stl25(col,1.32,1.43,.55))}
/* costura: tubo fino de hilo sobre el torso, del ángulo a entre y0 e y1 */
function seam25(O,b,a,y0,y1,off,col){const P=[];for(let i=0;i<=6;i++)P.push(tP25(b,a,y0+(y1-y0)*i/6,off));pt25(O,'c',tube25(P,.0045,10),0,col||0xcaa070)}
/* ---------- trajes ---------- */
const OF25={};
/* cuero: jubón con costuras, cordones al frente, hombreras dobles, brazales con cordones, cinturón con bolsas y rodilleras */
OF25.cuero=O=>{const b=O.b,o=b.o,L=0x6e4526;
 pt25(O,'c',tS25(b,.84,1.41,o+.006,12),0,(x,y,z,c)=>{c.set(L).multiplyScalar(.82+.3*nz25(x*13,y*13,z*13));if(y>1.37||y<.87)c.multiplyScalar(.75);return c});
 for(const a of[-1.05,1.05,-2.2,2.2])seam25(O,b,a,.88,1.38,o+.012);
 for(let i=0;i<5;i++){const y=.98+i*.075,p1=tP25(b,-.07,y,o+.016),p2=tP25(b,.07,y+.06,o+.016),p3=tP25(b,.07,y,o+.016),p4=tP25(b,-.07,y+.06,o+.016);pt25(O,'c',tube25([p1,p2],.005,2),0,0x2a1a10);pt25(O,'c',tube25([p3,p4],.005,2),0,0x2a1a10)}
 pt25(O,'c',tS25(b,1.36,1.44,(y,t)=>o+.03+.02*t,2),0,c25(L).multiplyScalar(.7));
 belt25(O,b,.86,.05,0x2a1a0e,0xa89050);pouch25(O,b,-.85,.84,0x5a3a1e);pouch25(O,b,1.05,.84,0x5a3a1e);
 for(const sd of[-1,1]){pauld25(O,sd,0x7a5030,2,.125,'c');vamb25(O,sd,0x5e3c20,'c');
  for(let i=0;i<3;i++){const y=-.55+i*.055;const a=lS25('a',sd,y,y+.012,.026,1,sd*Math.PI*.5-.5,1,0x2a1a10);pt25(O,'c',a,null)}
  const kp=dm25(.058,1.1,1,.7);kp.rotateX(Math.PI/2);kp.translate(0,-.36,.05);col16(kp,nzc25(0x4a3020,.3));pt25(O,'c',lB25(kp,'l',sd),null);
  pt25(O,'c',lS25('l',sd,-.4,-.33,.012,1,null,null,0x2a1a10),null)}};
/* cota de malla: anillos (dibujo de malla en los vértices) con falda, mangas, cuello de malla y correas de cuero */
function mail25(c,dy){const C=c25(c);return(x,y,z,o)=>{const a=Math.atan2(x,z),i=Math.round(a/(Math.PI*2)*RP25.seg*2),j=Math.round(y/dy);o.copy(C).multiplyScalar(((i+j)&1)?.62:1.08);return o}}
OF25.malla=O=>{const b=O.b,o=b.o,M=0x8a9098;
 pt25(O,'m',tS25(b,.8,1.41,o+.004,30,null,null,null,RP25.seg*2),0,mail25(M,.61/30));
 pt25(O,'m',sk25(b,.86,.5,ip25(TP25,.86)+o+.01,.25,12,null,null,null,RP25.seg*2),0,mail25(M,.03));
 pt25(O,'m',tS25(b,1.34,1.44,(y,t)=>o+.025+.012*t,5,null,null,null,RP25.seg*2),0,mail25(0x9aa0a8,.02));
 for(const sd of[-1,1])pt25(O,'m',lS25('a',sd,-.27,.05,.014,12,null,null,mail25(M,.32/12),RP25.ls*2),null);
 belt25(O,b,.85,.045,0x3a2414,0xb8a060);
 for(const sd of[-1,1]){const P=[];for(let i=0;i<=8;i++){const t=i/8;P.push(tP25(b,sd*(.55-.25*Math.sin(t*Math.PI)),1.4-t*.52,o+.018))}pt25(O,'c',tube25(P,.011,12),0,0x4a2a16)}
 for(const sd of[-1,1])pt25(O,'c',lS25('a',sd,-.6,-.48,.016,3,null,null,nzc25(0x4a2e18,.2)),null)};
/* armadura de hierro: acolchado rojo debajo, peto con arista, espaldar, faldar de 3 láminas, gola, hombreras de 3 láminas,
   brazales con codal y puño, escarcelas, grebas con rodillera y remaches */
function plate25(O,S,dk,sp,blood){const b=O.b,o=b.o,col=fn=>blood?bld25(fn):fn;
 pt25(O,'c',tS25(b,.7,1.4,o-.008,12),0,(x,y,z,c)=>c.set(0x5a2622).multiplyScalar(.82+.18*((Math.floor(y*38)&1))));
 const keel=v=>{if(v.z>0)v.z+=.016*Math.max(0,1-Math.abs(v.x)/.06)*sm16(.98,1.12,v.y)};
 pt25(O,'m',tS25(b,.99,1.4,o+.014,12,-Math.PI*.44,Math.PI*.88,keel),0,col(stl25(S,.99,1.4,.6)));
 pt25(O,'m',tS25(b,.99,1.4,o+.01,10,Math.PI*.58,Math.PI*.84),0,col(stl25(S,.99,1.4,.6)));
 for(let i=0;i<3;i++){const y0=.865+i*.048;pt25(O,'m',tS25(b,y0,y0+.062,o+.026-i*.004,3,-Math.PI*.47,Math.PI*.94),0,col(stl25(S,y0,y0+.062,.45)))}
 gorget25(O,b,S);belt25(O,b,.85,.035,0x2a1a10,0xb8a060);
 for(const a of[-.62,-.3,.3,.62])rv25(O,tP25(b,a,1.36,o+.022),.011);for(const a of[-1.05,1.05])for(const y of[1.05,1.25])rv25(O,tP25(b,a,y,o+.02),.011);
 for(const sd of[-1,1]){pauld25(O,sd,S,sp?4:3,sp?.145:.13,'m',sp);vamb25(O,sd,S,'m',1);tasset25(O,b,sd,S,sp?3:2);greave25(O,sd,S)}}
OF25.hierro=O=>plate25(O,0x9aa0a8,.6,0,0);
/* placas del carnicero: acero oscuro, hombreras con púas, sangre seca, franja roja, cadena cruzada y emblema de cuchilla */
OF25.placas=O=>{const b=O.b,o=b.o;plate25(O,0x4a4e56,.55,1,1);
 pt25(O,'c',sk25(b,.86,.36,ip25(TP25,.86)+o+.04,.2,8,null,-Math.PI*.1,Math.PI*.2),0,bld25(nzc25(0x7a0e0c,.3),.6));
 const P=[];for(let i=0;i<=14;i++){const t=i/14;P.push(tP25(b,-.95+1.9*t,1.36-.36*t,o+.032))}
 for(let i=0;i<14;i++){const p=P[i],q=P[i+1],m=new THREE.TorusGeometry(.016,.0045,PERF?3:4,PERF?6:8);const dx=q.x-p.x,dy=q.y-p.y,dz=q.z-p.z;m.rotateY(i&1?Math.PI/2:0);m.rotateZ(Math.atan2(dy,dx));m.translate((p.x+q.x)/2,(p.y+q.y)/2,(p.z+q.z)/2+.004);pt25(O,'m',m,0,0x6a6a70)}
 const s=new THREE.Shape();s.moveTo(-.05,.03);s.lineTo(.045,.03);s.lineTo(.05,-.035);s.lineTo(-.05,-.025);s.lineTo(-.05,.03);const cl=new THREE.ExtrudeGeometry(s,{depth:.006,bevelEnabled:false});const p=tP25(b,.3,1.15,o+.03);cl.translate(p.x,p.y,p.z);pt25(O,'m',cl,0,0xc8c8cc);
 pt25(O,'m',box16(.022,.045,.008,p.x+.06,p.y,p.z+.002),0,0x3a2014)};
/* capa de sombra: cuero oscuro ceñido con correas y dagas, esclavina y capa hasta las rodillas con borde violeta, cuello alto y vendas */
OF25.sombra=O=>{const b=O.b,o=b.o,D=0x1c1822,V=0x6a3a9a;
 pt25(O,'c',tS25(b,.84,1.41,o+.004,10),0,nzc25(D,.3,18));
 for(const sd of[-1,1]){const P=[];for(let i=0;i<=8;i++){const t=i/8;P.push(tP25(b,sd*(-.75+1.5*t),1.36-.42*t,o+.012))}pt25(O,'c',tube25(P,.009,12),0,0x2a2228);rv25(O,P[4],.013,0x8a8a92)}
 belt25(O,b,.85,.04,0x141016,0x8a8a92);
 for(const a of[-.75,.75]){const p=tP25(b,a,.82,o+.06),sh=box16(.03,.15,.02,0,-.04,0);sh.rotateY(a);sh.rotateZ(a>0?.25:-.25);sh.translate(p.x,p.y,p.z);pt25(O,'c',sh,0,0x2a1a1a);pt25(O,'m',box16(.014,.06,.014,p.x,p.y+.06,p.z),0,0x8a8a92)}
 pt25(O,'c',tS25(b,1.16,1.43,(y,t)=>o+.03+.06*(1-t),6),0,(x,y,z,c)=>{c.set(D).multiplyScalar(.9+.2*nz25(x*9,y*9,z*9));if(y<1.19)c.set(V).multiplyScalar(.8);return c});
 const r88=ip25(TP25,.88)+o+.058,cape=tS25(b,.36,1.36,y=>y>.88?o+.058:r88+(.31-r88)*Math.pow((.88-y)/.52,1.2)-ip25(TP25,y),16,Math.PI*.42,Math.PI*1.16,v=>{v.z*=1+.2*sm16(.85,.5,v.y)});skW25(cape,.86);
 col16(cape,(x,y,z,c)=>{c.set(D).multiplyScalar(.85+.25*nz25(x*6,y*6,z*6));if(y<.42||Math.abs(Math.abs(Math.atan2(x,z))-Math.PI*.42)<.12)c.set(V).multiplyScalar(.75);return c});pt25(O,'c',cape,null);
 pt25(O,'c',tS25(b,1.33,1.47,(y,t)=>o+.03+.03*t,3,Math.PI*.5,Math.PI),0,nzc25(D,.3));
 for(const sd of[-1,1]){pt25(O,'c',lS25('a',sd,-.6,-.36,.014,4,null,null,(x,y,z,c)=>{c.set(0x2a2230);if(Math.round(y*60)%2)c.multiplyScalar(.7);return c}),null);
  pt25(O,'c',lS25('l',sd,-.66,-.42,.014,4,null,null,(x,y,z,c)=>{c.set(0x2a2230);if(Math.round(y*50)%2)c.multiplyScalar(.7);return c}),null)}};
/* túnicas de mago: cuerpo con franja bordada, esclavina, cuello alto, falda larga con ruedo, faja con puntas, mangas acampanadas,
   emblema de runas que brilla y detalles de su elemento; con hood (brujos) lleva capucha y cordón en vez de faja */
function rune25(O,b,el,y,g){const p=tP25(b,0,y,b.o+.016),G=c25(g),pz=p.z+.003;const R=new THREE.TorusGeometry(.046,.0055,4,PERF?12:20);R.translate(p.x,p.y,pz);pt25(O,'g',R,0,G);
 const L=(w,h,a,x,yy)=>{const q=box16(w,h,.004,0,0,0);q.rotateZ(a);q.translate(p.x+x,p.y+yy,pz);pt25(O,'g',q,0,G)};
 if(el=='f'){L(.006,.05,.45,-.008,0);L(.006,.05,-.45,.008,0);L(.006,.03,0,0,-.01)}
 else if(el=='h'){L(.005,.06,0,0,0);L(.005,.06,Math.PI/3,0,0);L(.005,.06,-Math.PI/3,0,0)}
 else if(el=='t'){L(.006,.05,.6,-.012,0);L(.006,.05,-.6,.012,0);L(.05,.006,0,0,-.018)}
 else if(el=='a'){const s=new THREE.TorusGeometry(.022,.004,3,12,Math.PI*1.4);s.translate(p.x,p.y,pz);pt25(O,'g',s,0,G);L(.03,.005,0,.008,-.014)}
 else{L(.006,.055,0,0,0);L(.04,.006,0,0,.01)}}
function robe25(O,P){const b=O.b,o=b.o,B=P.base,T=P.trim,A=P.acc,el=P.el;
 pt25(O,'c',tS25(b,.84,1.42,o+.006,12),0,nzc25(B,.22,9));
 pt25(O,'c',tS25(b,.84,1.38,o+.011,8,-Math.PI*.055,Math.PI*.11),0,(x,y,z,c)=>{c.set(T);if(Math.round(y*40)%3==0)c.multiplyScalar(.7);return c});
 const r0=ip25(TP25,.9)+o+.014,hem=P.hem||null;
 pt25(O,'c',sk25(b,.9,.13,r0,.3,14,hem),0,nzc25(B,.22,9));
 pt25(O,'c',sk25(b,.9,.13,r0+.006,.306,12,hem,-Math.PI*.05,Math.PI*.1,null,.9),0,c25(T));
 if(!P.noHem)pt25(O,'c',sk25(b,.22,.12,.298,.313,2,hem,null,null,null,.9),0,(x,y,z,c)=>c.set(T).multiplyScalar(y<.15?.7:1));
 if(P.hood){const P2=[];for(let i=0;i<=16;i++){const a=i/16*Math.PI*2;P2.push(tP25(b,a,.885,o+.04))}pt25(O,'c',tube25(P2,.012,24),0,A);
  for(const x of[-.04,.04]){const q=tP25(b,x*3,.88,o+.05);pt25(O,'c',tube25([q,new THREE.Vector3(q.x+x*.4,.62,q.z+.06),new THREE.Vector3(q.x+x*.6,.48,q.z+.07)],.007,8),0,A);pt25(O,'c',sph16(.016,6,4,q.x+x*.6,.47,q.z+.07),0,A)}}
 else{pt25(O,'c',tS25(b,.85,.94,(y,t)=>o+.03+.006*Math.sin(t*Math.PI),3),0,nzc25(A,.2));
  for(const k of[0,1]){const ps=-Math.PI*(.22+k*.07);pt25(O,'c',sk25(b,.9,.45-k*.05,r0+.03,.29,6,null,ps,Math.PI*.06,4,.9),0,(x,y,z,c)=>{c.set(A);if(y<.52-k*.05)c.set(T);return c})}}
 pt25(O,'c',tS25(b,1.15,1.43,(y,t)=>o+.03+.06*(1-t)*(1-t),6),0,(x,y,z,c)=>{c.set(B).multiplyScalar(.75);if(y<1.18)c.set(T);return c});
 if(!P.hood){const cp=[];const CP=[[.2,1.35],[.21,1.42],[.215,1.5],[.225,1.58]];const g=new THREE.LatheGeometry(CP.map(q=>new THREE.Vector2(q[0],q[1])),RP25.seg,Math.PI*.52,Math.PI*.96);g.scale(b.tw,1,1.02);g.computeVertexNormals();pt25(O,'c',g,0,(x,y,z,c)=>{c.set(B).multiplyScalar(.6);if(y>1.55)c.set(T);return c})}
 for(const sd of[-1,1]){pt25(O,'c',lS25('a',sd,-.3,.05,.016,6,null,null,nzc25(B,.2,9)),null);
  pt25(O,'c',lS25('a',sd,-.62,-.28,y=>.02+.08*Math.pow(sm16(-.34,-.62,y),1.4),7,null,null,(x,y,z,c)=>{c.set(B).multiplyScalar(.95);if(y<-.585)c.set(T);return c}),null)}
 rune25(O,b,el,1.2,P.glow);
 if(P.ex)P.ex(O,b)}
/* capucha (cabeza humana): pico hacia atrás, abierta adelante, el borde baja a los hombros */
function hood25(O,col,rim){const pts=[[.205,-.25],[.2,-.17],[.18,-.1],[.17,-.02],[.168,.06],[.16,.13],[.135,.2],[.09,.25],[.03,.28],[0,.285]];
 const g=new THREE.LatheGeometry(pts.map(p=>new THREE.Vector2(p[0],p[1])),RP25.seg,Math.PI);g.scale(.96,1,1.07);
 const P=g.attributes.position;for(let i=0;i<P.count;i++){const y=P.getY(i);if(y>.1)P.setZ(i,P.getZ(i)-.075*sm16(.1,.285,y))}
 const I=g.index.array,keep=[];for(let i=0;i<I.length;i+=3){let cx=0,cy=0,cz=0;for(let j=0;j<3;j++){cx+=P.getX(I[i+j]);cy+=P.getY(I[i+j]);cz+=P.getZ(I[i+j])}cx/=3;cy/=3;cz/=3;if(cz>0&&Math.abs(Math.atan2(cx,cz))<.7&&cy>-.14&&cy<.16)continue;keep.push(I[i],I[i+1],I[i+2])}
 g.setIndex(keep);g.computeVertexNormals();col16(g,(x,y,z,c)=>{c.set(col).multiplyScalar(.85+.25*nz25(x*9,y*9,z*9));if(z>0&&Math.abs(Math.atan2(x,z))<1&&y>-.18&&y<.2)c.set(rim);return c});pt25(O,'c',hB25(g,1.34,1.46),null)}
/* detalles por elemento */
const EX25={
 f:(O,b)=>{for(const sd of[-1,1]){const d=dm25(.1,1,.75,1.05);d.rotateZ(-sd*.34);d.translate(sd*.03,.03,0);col16(d,nzc25(0x3a1a10,.4));pt25(O,'m',lB25(d,'a',sd),null);
   for(let i=0;i<3;i++){const f=new THREE.OctahedronGeometry(.026,0);f.scale(1,2.6,1);f.rotateZ(-sd*(.25+i*.3));f.translate(sd*(.04+i*.03),.1-i*.02,-.02+i*.02);col16(f,i==1?0xffd040:0xff6a10);pt25(O,'g',lB25(f,'a',sd),null)}}},
 h:(O,b)=>{const fur=(x,y,z,c)=>c.set(0xeef4ff).multiplyScalar(.82+.22*nz25(x*30,y*30,z*30));
  pt25(O,'c',tS25(b,1.32,1.44,(y,t)=>b.o+.04+.025*Math.sin(t*Math.PI),3,null,null,v=>{const n=nz25(v.x*25,v.y*25,v.z*25);v.x*=1+.06*n;v.z*=1+.06*n}),0,fur);
  for(const sd of[-1,1]){pt25(O,'c',lS25('a',sd,-.6,-.56,y=>.118,1,null,null,fur),null);
   for(let i=0;i<3;i++){const s=new THREE.OctahedronGeometry(.03,0);s.scale(.8,2.8-i*.5,.8);s.rotateZ(-sd*(.15+i*.35));s.rotateX(-.2+i*.15);s.translate(sd*(.05+i*.035),.11-i*.025,-.02+i*.025);col16(s,i==1?0xd8f4ff:0x8adcff);pt25(O,'g',lB25(s,'a',sd),null)}}},
 t:(O,b)=>{for(const sd of[-1,1]){for(let i=0;i<3;i++){const s=new THREE.DodecahedronGeometry(.06-i*.01,0);s.scale(1.2,.55,1.1);s.rotateZ(-sd*(.3+i*.25));s.translate(sd*(.03+i*.05),.05-i*.035,i*.02-.02);col16(s,(x,y,z,c)=>{c.set(0x7a6a58).multiplyScalar(.75+.35*nz25(x*30,y*30,z*30));if(y>1.36)c.lerp(c25(0x4a7a2a),.6);return c});pt25(O,'c',lB25(s,'a',sd),null)}
   const P=[];for(let i=0;i<=10;i++){const t=i/10;P.push(tP25(b,sd*(.3+.5*t),.9+.45*t,b.o+.014))}pt25(O,'c',tube25(P,.006,14),0,0x3a5a1a);
   for(let i=1;i<10;i+=2){const l=sph16(.016,5,3,0,0,0,1,.4,.6);l.rotateZ(sd*.8);l.translate(P[i].x+sd*.012,P[i].y,P[i].z+.004);pt25(O,'c',l,0,0x5a8a2a)}}},
 a:(O,b)=>{const P=[];for(let i=0;i<=40;i++){const t=i/40,a=t*Math.PI*4.4,y=.25+t*1.1,r=(y>.88?ip25(TP25,Math.min(1.4,y))+b.o+.04:.22+.1*(.88-y));P.push(new THREE.Vector3(Math.sin(a)*r*b.tw,y,Math.cos(a)*r*b.tz*(y>.88?1:1.2)))}
  pt25(O,'g',tube25(P,.0065,90),0,0xa8f4e0);
  for(const sd of[-1,1])for(let i=0;i<5;i++){const f=sph16(.022,6,4,0,0,0,.55,.3,3.2);f.rotateX(-.4);f.rotateZ(-sd*(.25+i*.22));f.translate(sd*(.05+i*.018),.06-i*.012,-.03-i*.01);col16(f,(x,y,z,c)=>c.set(0xf4fff8).lerp(c25(0x5ac8a8),Math.min(1,Math.abs(z)*8)));pt25(O,'c',lB25(f,'a',sd),null)}}};
const HEM25={f:v=>{if(v.y<.2){const a=Math.atan2(v.x,v.z),k=Math.abs(((a*7/Math.PI)%2+2)%2-1);v.y+=(.2-v.y)/.08*(k-.5)*.06}},a:v=>{if(v.y<.24){const a=Math.atan2(v.x,v.z);v.y+=Math.sin(a*6)*.025*(.24-v.y)/.12}}};
const MAGO25={mago:{base:0x3a2a6a,trim:0xd8b048,acc:0x6a1a3a,glow:0xb08aff,el:''},mago_f:{base:0x8a1a0a,trim:0xffb030,acc:0x3a0a06,glow:0xff7a20,el:'f'},
 mago_h:{base:0x1a3a6a,trim:0xdaf0ff,acc:0x0a1a3a,glow:0x8adcff,el:'h'},mago_t:{base:0x5a4026,trim:0x8ab040,acc:0x2a3a16,glow:0xffb040,el:'t'},mago_a:{base:0x8ac8c0,trim:0xffffff,acc:0x2a6a6a,glow:0x8affd8,el:'a'}};
for(const k in MAGO25){const P=MAGO25[k];OF25[k]=O=>{robe25(O,Object.assign({ex:EX25[P.el],hem:HEM25[P.el]},P));if(P.el=='f')OF25.flame25(O)}}
/* llamas del ruedo de la túnica de fuego (brillan) */
OF25.flame25=O=>{const b=O.b;pt25(O,'g',sk25(b,.3,.115,.29,.322,4,v=>{const a=Math.atan2(v.x,v.z),k=Math.abs(((a*9/Math.PI)%2+2)%2-1);if(v.y>.2)v.y+=(v.y-.2)/.1*(1-k)*.12},null,null,null,.9),0,(x,y,z,c)=>c.set(0xff4a08).lerp(c25(0xffd060),Math.min(1,Math.max(0,(y-.14)/.2))))};
/* brujos (enemigos humanos): túnica oscura de su elemento con capucha, cordón y bordes de su color */
const BRU25={f:{base:0x3a0e08,trim:0xff6a20,acc:0x1a0a06,glow:0xff7a20},h:{base:0x10223a,trim:0x9adcff,acc:0x0a1424,glow:0x8adcff},t:{base:0x3a2a18,trim:0x8ab040,acc:0x1a1408,glow:0xffb040},a:{base:0x2a4a48,trim:0xcafff0,acc:0x10302e,glow:0x8affd8}};
for(const el in BRU25)OF25['brujo_'+el]=O=>{const P=BRU25[el];robe25(O,Object.assign({el,hood:1,noHem:0,ex:EX25[el],hem:HEM25[el]},P));hood25(O,P.base,c25(P.base).multiplyScalar(.45).getHex());if(el=='f')OF25.flame25(O)};
/* ---------- enemigos del Endless ---------- */
/* corredor: chaleco corto rojo, pañuelo con nudo, tapabocas, vendas en las manos, rodilleras y cuchillos en los muslos */
OF25.corredor=O=>{const b=O.b,o=b.o,R=0x8a1410;
 pt25(O,'c',tS25(b,.98,1.41,o+.004,8,Math.PI*.12,Math.PI*1.76),0,nzc25(0x2a2a2e,.3));
 const bd=new THREE.LatheGeometry([[.156,.055],[.16,.085],[.156,.115]].map(p=>new THREE.Vector2(p[0],p[1])),RP25.seg);bd.scale(.9,1,1.03);bd.computeVertexNormals();col16(bd,nzc25(R,.3));pt25(O,'c',hB25(bd),1);
 pt25(O,'c',hB25(sph16(.03,6,4,0,.085,-.16)),1,R);for(const sd of[-1,1]){const t=box16(.03,.11,.008,0,-.05,0);t.rotateZ(sd*.3);t.rotateX(-.3);t.translate(sd*.02,.06,-.165);col16(t,R);pt25(O,'c',hB25(t),1)}
 const mk=new THREE.LatheGeometry([[.15,-.14],[.158,-.09],[.16,-.04],[.156,.005]].map(p=>new THREE.Vector2(p[0],p[1])),RP25.seg,-Math.PI*.48,Math.PI*.96);mk.scale(.92,1,1.12);mk.computeVertexNormals();col16(mk,nzc25(0x3a1010,.3));pt25(O,'c',hB25(mk),1);
 for(const sd of[-1,1]){pt25(O,'c',lS25('a',sd,-.62,-.5,.012,4,null,null,(x,y,z,c)=>c.set(0xd8d0c0).multiplyScalar(Math.round(y*70)%2?.82:1)),null);
  const kp=dm25(.056,1.1,1,.7);kp.rotateX(Math.PI/2);kp.translate(0,-.36,.05);col16(kp,0x1a1a1c);pt25(O,'c',lB25(kp,'l',sd),null);
  const sh=box16(.03,.13,.02,sd*.095,-.12,.03);col16(sh,0x2a1a10);pt25(O,'c',lB25(sh,'l',sd),null);const hd=box16(.016,.05,.016,sd*.095,-.03,.03);col16(hd,0x5a5a60);pt25(O,'m',lB25(hd,'l',sd),null)}};
/* tanque: máscara de soldar con visor, hombrera grande a la izquierda, cadena cruzada, brazaletes con tachas, rodilleras y ganchos */
OF25.tanque=O=>{const b=O.b,o=b.o,S=0x5a5c62;
 const mk=new THREE.LatheGeometry([[.15,-.15],[.165,-.08],[.17,0],[.168,.09],[.155,.17],[.12,.215]].map(p=>new THREE.Vector2(p[0],p[1])),RP25.seg,-Math.PI*.45,Math.PI*.9);mk.scale(.94,1,1.1);mk.computeVertexNormals();col16(mk,stl25(S,-.15,.22,.6));pt25(O,'m',hB25(mk),1);
 pt25(O,'c',hB25(box16(.2,.035,.03,0,.03,.188)),1,0x0a0a0c);pt25(O,'c',hB25(box16(.15,.012,.032,0,.03,.19)),1,0xff3010);
 pauld25(O,-1,S,4,.16,'m',1);pt25(O,'c',lS25('a',1,-.6,-.42,.02,3,null,null,nzc25(0x2a1a10,.3)),null);
 for(let i=0;i<4;i++){const p=sph16(.012,5,3,.075,-.45-i*.045,0);col16(p,0xb0b0b8);pt25(O,'m',lB25(p,'a',1),null)}
 const P=[];for(let i=0;i<=14;i++){const t=i/14;P.push(tP25(b,.95-1.9*t,1.36-.4*t,o+.04))}
 for(let i=0;i<14;i++){const p=P[i],q=P[i+1],m=new THREE.TorusGeometry(.02,.006,PERF?3:4,PERF?6:8);m.rotateY(i&1?Math.PI/2:0);m.rotateZ(Math.atan2(q.y-p.y,q.x-p.x));m.translate((p.x+q.x)/2,(p.y+q.y)/2,(p.z+q.z)/2+.004);pt25(O,'m',m,0,0x707078)}
 belt25(O,b,.84,.06,0x1a120c,0x8a8a92);for(const a of[-.9,-.5,.5,.9]){const p=tP25(b,a,.83,o+.07);const hk=new THREE.TorusGeometry(.025,.005,4,8,Math.PI*1.3);hk.rotateZ(Math.PI*.85);hk.translate(p.x,p.y-.04,p.z);pt25(O,'m',hk,0,0x9a9aa2)}
 for(const sd of[-1,1])greave25(O,sd,S)};
/* explosivo: chaleco con cartuchos de dinamita y mechas, cables, caja del temporizador (la luz va aparte), gafas y cinturón */
OF25.explosivo=O=>{const b=O.b,o=b.o;
 pt25(O,'c',tS25(b,.9,1.38,o+.006,8),0,nzc25(0x4a4a2a,.3));
 for(let i=0;i<9;i++){const a=-1.15+i*.2875;if(Math.abs(a)<.2)continue;const p=tP25(b,a,1.02,o+.03),d=new THREE.CylinderGeometry(.022,.022,.2,PERF?6:8);d.translate(p.x,p.y,p.z);pt25(O,'c',d,0,0xb01a10);
  for(const y of[-.1,.1])pt25(O,'c',cyl16(.0225,.0225,.012,PERF?6:8,p.x,p.y+y,p.z),0,0xd8c890);pt25(O,'c',tube25([new THREE.Vector3(p.x,p.y+.1,p.z),new THREE.Vector3(p.x,p.y+.14,p.z+.02),new THREE.Vector3(p.x*.5,1.22,tP25(b,0,1.22,o+.05).z)],.003,6),0,0x2a2a2a)}
 for(let i=0;i<5;i++){const a=Math.PI*.7+i*.15,p=tP25(b,a,1.05,o+.03);pt25(O,'c',cyl16(.022,.022,.2,PERF?6:8,p.x,p.y,p.z),0,0xb01a10)}
 const tp=tP25(b,0,1.22,o+.03);pt25(O,'c',box16(.1,.07,.04,tp.x,tp.y,tp.z+.01),0,0x1a1a1c);pt25(O,'c',box16(.06,.022,.006,tp.x,tp.y+.008,tp.z+.031),0,0x30ff50);
 for(const c of[0xd02020,0x2050d0,0xd0d020]){const P=[new THREE.Vector3(tp.x-.04,tp.y-.03,tp.z+.03),tP25(b,-.4,1.1,o+.05),tP25(b,-.7,.95,o+.045)];P[1].x+=c&1?.01:-.01;pt25(O,'c',tube25(P,.004,8),0,c)}
 const st=new THREE.LatheGeometry([[.155,.06],[.158,.08],[.155,.1]].map(p=>new THREE.Vector2(p[0],p[1])),RP25.seg);st.scale(.9,1,1.03);st.computeVertexNormals();col16(st,0x2a2a2a);pt25(O,'c',hB25(st),1);
 for(const sd of[-1,1]){const l=new THREE.CylinderGeometry(.034,.034,.03,PERF?8:12);l.rotateX(Math.PI/2);l.translate(sd*.05,.08,.15);col16(l,(x,y,z,c)=>c.set(z>.16?0xb0d8ff:0x3a3a30));pt25(O,'c',hB25(l),1)}
 belt25(O,b,.84,.05,0x2a2a1a,0x8a8a92);pouch25(O,b,-.9,.82,0x4a4a2a);pouch25(O,b,.9,.82,0x4a4a2a)};
/* ráfaga: chaleco táctico con portacargadores, canana con balas cruzada, radio al hombro, funda en el muslo y rodilleras */
OF25.rafaga=O=>{const b=O.b,o=b.o,V=0x1e242c;
 pt25(O,'c',tS25(b,.9,1.38,o+.008,8,-Math.PI*.46,Math.PI*.92),0,nzc25(V,.25));pt25(O,'c',tS25(b,.9,1.38,o+.006,8,Math.PI*.56,Math.PI*.88),0,nzc25(V,.25));
 for(const a of[-.42,-.14,.14,.42]){const p=tP25(b,a,1.0,o+.035),m=box16(.06,.09,.03,0,0,0);m.rotateY(a);m.translate(p.x,p.y,p.z);pt25(O,'c',m,0,0x2a323c);const f=box16(.064,.025,.034,0,.04,0);f.rotateY(a);f.translate(p.x,p.y,p.z);pt25(O,'c',f,0,0x161a20)}
 const P=[];for(let i=0;i<=12;i++){const t=i/12;P.push(tP25(b,-.85+1.7*t,1.36-.42*t,o+.04))}pt25(O,'c',tube25(P,.016,16),0,0x4a3a22);
 for(let i=1;i<12;i++){const p=P[i],q=P[i+1]||p,c=new THREE.CylinderGeometry(.007,.007,.04,5);c.rotateZ(Math.atan2(q.y-p.y,q.x-p.x)+Math.PI/2);c.translate(p.x,p.y,p.z+.014);pt25(O,'m',c,0,0xc8a040)}
 const rp=tP25(b,.55,1.34,o+.04);pt25(O,'c',box16(.05,.08,.03,rp.x,rp.y,rp.z),0,0x1a1a1a);pt25(O,'c',cyl16(.004,.004,.12,4,rp.x+.015,rp.y+.09,rp.z),0,0x1a1a1a);
 for(const sd of[-1,1]){const kp=dm25(.056,1.1,1,.7);kp.rotateX(Math.PI/2);kp.translate(0,-.36,.05);col16(kp,0x14181c);pt25(O,'c',lB25(kp,'l',sd),null)}
 const hs=box16(.05,.13,.05,.1,-.13,.0);col16(hs,0x111316);pt25(O,'c',lB25(hs,'l',1),null);pt25(O,'c',lS25('l',1,-.2,-.16,.012,1,null,null,0x111316),null)};
/* ---------- armado, caché y uso ---------- */
function og25(key,pig){const k=key+(pig?'|p':'|h');let r=RP25.gc.get(k);if(r)return r;r={};const O={b:bt25(pig),c:[],m:[],g:[]};
 try{if(OF25[key])OF25[key](O)}catch(e){console.warn('ropa25',key,e)}
 for(const t of['c','m','g'])if(O[t].length){if(t=='g')for(const[g]of O[t]){const c=g.attributes.color;if(c)for(let i=0;i<c.array.length;i++)c.array[i]=Math.min(1,c.array[i]*1.3)}
  const geo=merge16(O[t]);geo.computeBoundingSphere();geo.boundingSphere.radius+=.45;r[t]=geo}
 RP25.gc.set(k,r);return r}
const RPM25=(()=>{const m=new THREE.MeshStandardMaterial({vertexColors:true,metalness:.42,roughness:.32,emissive:0x101012});m.skinning=true;const g=new THREE.MeshBasicMaterial({vertexColors:true,fog:false});g.skinning=true;
 return{c:CHM,m,g,cs:new THREE.MeshStandardMaterial({vertexColors:true,map:CLOTH16,roughness:.82,metalness:.02}),ms:new THREE.MeshStandardMaterial({vertexColors:true,metalness:.42,roughness:.32,emissive:0x101012}),gs:new THREE.MeshBasicMaterial({vertexColors:true,fog:false})}})();
/* traje en mallas aparte con piel (avatares) */
function wear25(root,key,pig){const sm=root&&root.sk15;if(!sm||!sm.skeleton)return null;const G=og25(key,pig!==false),grp=new THREE.Group();grp.name='rp25';
 for(const t of['c','m','g'])if(G[t]){const m=new THREE.SkinnedMesh(G[t],RPM25[t]);m.bind(sm.skeleton,sm.bindMatrix);m.castShadow=sm.castShadow;grp.add(m)}
 (sm.parent||root).add(grp);return grp}
/* une dos geometrías de person16/merge16 (mismos atributos) */
function cat25(a,b){const o=new THREE.BufferGeometry(),na=a.attributes.position.count,nb=b.attributes.position.count;
 for(const k in a.attributes){const A=a.attributes[k],B=b.attributes[k],s=A.itemSize,arr=new A.array.constructor((na+nb)*s);arr.set(A.array.subarray(0,na*s));if(B&&B.itemSize==s)arr.set(B.array.subarray(0,nb*s),na*s);o.setAttribute(k,new THREE.BufferAttribute(arr,s,A.normalized))}
 const ia=a.index.array,ib=b.index.array,I=na+nb>65535?new Uint32Array(ia.length+ib.length):new Uint16Array(ia.length+ib.length);I.set(ia);for(let i=0;i<ib.length;i++)I[ia.length+i]=ib[i]+na;o.setIndex(new THREE.BufferAttribute(I,1));return o}
/* viste a un enemigo: la ropa pasa a ser parte de su malla (shade: oscurece la cara, para la capucha) */
function dress25(e,key,shade){const sm=e&&e.m&&e.m.sk15;if(!sm||!sm.geometry||!sm.geometry.index)return;const G=og25(key,false);let g=sm.geometry;const old=g;
 for(const t of['c','m','g'])if(G[t])g=cat25(g,G[t]);if(g===old)return;
 if(shade){const C=g.attributes.color,SI=g.attributes.skinIndex,SW=g.attributes.skinWeight,P=g.attributes.position,n=old.attributes.position.count;
  for(let i=0;i<n;i++)if(SI.getX(i)==1&&SW.getX(i)>.5&&P.getZ(i)>.02){const k=.35+.3*sm16(1.36,1.43,P.getY(i));C.setXYZ(i,C.getX(i)*k,C.getY(i)*k,C.getZ(i)*k)}}
 g.computeBoundingSphere();g.boundingSphere.radius+=.45;sm.geometry=g;try{old.dispose()}catch(er){}}
/* ---------- armaduras y escudos en los avatares ---------- */
agSet24=function(o,arm,sh){if(!o||!o.body)return;const k=arm+','+sh;if(o.ag24===k)return;o.ag24=k;
 if(o.arm24){o.arm24.parent&&o.arm24.parent.remove(o.arm24);o.arm24=null}if(o.sh24){o.sh24.parent&&o.sh24.parent.remove(o.sh24);o.sh24=null}
 if(o.n47_25===undefined){o.n47_25=null;o.body.children.forEach(c=>{if(c.isMesh&&c.geometry&&c.geometry.type=='PlaneGeometry'&&c.material&&c.material.map)o.n47_25=c})}
 if(arm&&OF25[arm]){const g=wear25(o,arm,o.pigHead!==false);if(g)o.arm24=g}
 if(o.n47_25)o.n47_25.visible=!o.arm24;
 if(sh){const g=shMk24(sh);const fa=o.aLf||o.aL;if(g&&fa){g.scale.setScalar(.85);g.position.set(-.07,-.2,0);g.rotation.set(0,-Math.PI/2,0);fa.add(g);o.sh24=g}}};
/* escudos: madera de tablas con bandas, remaches y umbo; hierro de punta (curvo) con franja roja y cuchilla; rúnico hexagonal
   con líneas que brillan; de púas con anillo y pinchos. Atrás, dos correas */
const SHG25={};
function plank25(x0,x1,R,d){const s=new THREE.Shape(),N=6,yy=x=>Math.sqrt(Math.max(0,R*R-x*x));s.moveTo(x0,-yy(x0));s.lineTo(x0,yy(x0));for(let i=1;i<=N;i++){const x=x0+(x1-x0)*i/N;s.lineTo(x,yy(x))}s.lineTo(x1,-yy(x1));for(let i=N-1;i>0;i--){const x=x0+(x1-x0)*i/N;s.lineTo(x,-yy(x))}s.lineTo(x0,-yy(x0));
 return new THREE.ExtrudeGeometry(s,{depth:d,bevelEnabled:!PERF,bevelThickness:.003,bevelSize:.003,bevelSegments:1,curveSegments:4})}
function shGeo25(id){if(SHG25[id])return SHG25[id];const O={c:[],m:[],g:[]},R=.26,ring=(r,t,z,c,k,n)=>{const g=new THREE.TorusGeometry(r,t,PERF?4:6,n||32);g.translate(0,0,z);pt25(O,k||'m',g,0,c)},
  studs=(r,n,z,c,s)=>{for(let i=0;i<n;i++){const a=i/n*Math.PI*2;pt25(O,'m',sph16(s||.011,6,4,Math.cos(a)*r,Math.sin(a)*r,z),0,c||0xb8b8c0)}};
 const back=()=>{for(const y of[-.07,.07])pt25(O,'c',box16(.36,.035,.01,0,y,-.022),0,0x3a2414);pt25(O,'c',box16(.04,.12,.03,0,0,-.035),0,0x2a1a10)};
 if(id=='madera'){const W=2*R/5;for(let i=0;i<5;i++){const x0=-R+i*W+.003,x1=x0+W-.006,g=plank25(x0,x1,R-.004,.026);g.translate(0,0,-.013);const t=.85+.25*h25(i,3,7);pt25(O,'c',g,0,(x,y,z,c)=>c.set(0x7a5232).multiplyScalar(t*(.85+.2*nz25(x*4,y*40,i))))}
  pt25(O,'c',new THREE.CylinderGeometry(R-.004,R-.004,.01,32).rotateX(Math.PI/2).translate(0,0,-.018),0,0x2a1a0e);
  ring(R,.016,0,0x5a5a60);for(const y of[-.1,.1]){const w=2*Math.sqrt(R*R-y*y)-.02;pt25(O,'m',box16(w,.03,.008,0,y,.018),0,0x5a5a62);for(let i=-2;i<=2;i++)pt25(O,'m',sph16(.009,6,4,i*w/5,y,.024),0,0xa0a0a8)}
  const bs=dm25(.065,1,1,.8);bs.rotateX(Math.PI/2);bs.translate(0,0,.014);pt25(O,'m',bs,0,stl25(0x8a8a92,-.07,.07,.6));studs(R-.014,14,.014);back()}
 else if(id=='hierro'){const sh=(k)=>{const s=new THREE.Shape();s.moveTo(-.22*k,.25*k);s.quadraticCurveTo(0,.29*k,.22*k,.25*k);s.lineTo(.22*k,.04*k);s.quadraticCurveTo(.2*k,-.18*k,0,-.31*k);s.quadraticCurveTo(-.2*k,-.18*k,-.22*k,.04*k);s.lineTo(-.22*k,.25*k);return s};
  const body=new THREE.ExtrudeGeometry(sh(1),{depth:.022,bevelEnabled:!PERF,bevelThickness:.005,bevelSize:.005,bevelSegments:2,curveSegments:10});body.translate(0,0,-.011);pt25(O,'m',body,0,(x,y,z,c)=>c.set(0x9aa0a8).multiplyScalar(.8+.25*(y+.3)/.6));
  const rim=new THREE.ExtrudeGeometry(sh(1.07),{depth:.014,bevelEnabled:false,curveSegments:10});rim.translate(0,-.004,-.02);pt25(O,'m',rim,0,0x4a4e56);
  const st=new THREE.Shape();st.moveTo(-.06,.255);st.lineTo(.06,.26);st.lineTo(.06,-.2);st.lineTo(0,-.285);st.lineTo(-.06,-.2);st.lineTo(-.06,.255);const sg=new THREE.ExtrudeGeometry(st,{depth:.004,bevelEnabled:false});sg.translate(0,0,.016);pt25(O,'c',sg,0,0x8a1410);
  const cl=new THREE.Shape();cl.moveTo(-.035,.11);cl.lineTo(.04,.11);cl.lineTo(.045,.02);cl.lineTo(-.035,.03);cl.lineTo(-.035,.11);const cg=new THREE.ExtrudeGeometry(cl,{depth:.004,bevelEnabled:false});cg.translate(0,0,.021);pt25(O,'m',cg,0,0xd8d8dc);pt25(O,'c',box16(.016,.09,.006,0,-.03,.022),0,0x3a2014);
  for(let i=0;i<9;i++){const t=i/8,x=-.2+.4*t;pt25(O,'m',sph16(.009,6,4,x,.245+.035*(1-(2*t-1)**2),.016),0,0xb8b8c0)}for(const sd of[-1,1])for(const y of[.15,.05,-.06])pt25(O,'m',sph16(.009,6,4,sd*.2,y,.016),0,0xb8b8c0);
  for(const[g]of O.m.concat(O.c)){const p=g.attributes.position;for(let i=0;i<p.count;i++)p.setZ(i,p.getZ(i)-p.getX(i)*p.getX(i)*.75)}for(const[g]of O.m.concat(O.c))g.computeVertexNormals();back()}
 else if(id=='runico'){const h=new THREE.CylinderGeometry(R,R,.03,6);h.rotateX(Math.PI/2);h.rotateZ(Math.PI/6);pt25(O,'m',h,0,(x,y,z,c)=>c.set(0x2a3448).multiplyScalar(.8+.3*nz25(x*20,y*20,3)));
  const h2=new THREE.CylinderGeometry(R*.78,R*.82,.014,6);h2.rotateX(Math.PI/2);h2.rotateZ(Math.PI/6);h2.translate(0,0,.018);pt25(O,'m',h2,0,0x3a4a66);
  const hr=new THREE.TorusGeometry(R*.8,.006,4,6);hr.rotateZ(Math.PI/6);hr.translate(0,0,.026);pt25(O,'g',hr,0,0x8af0ff);const hr2=new THREE.TorusGeometry(R*.5,.005,4,6);hr2.translate(0,0,.026);pt25(O,'g',hr2,0,0x8af0ff);
  const L=(w,hh,a,x,y)=>{const q=box16(w,hh,.004,0,0,0);q.rotateZ(a);q.translate(x,y,.027);pt25(O,'g',q,0,0xaaf8ff)};L(.008,.16,0,0,0);L(.008,.08,.6,-.03,.05);L(.008,.08,-.6,.03,.05);L(.008,.07,-.7,-.028,-.055);L(.008,.07,.7,.028,-.055);
  const gm=new THREE.OctahedronGeometry(.03,0);gm.scale(1,1.3,.6);gm.translate(0,0,.035);pt25(O,'g',gm,0,0xd0ffff);for(let i=0;i<6;i++){const a=i/6*Math.PI*2+Math.PI/6+Math.PI/6;pt25(O,'m',sph16(.013,6,4,Math.cos(a)*R*.9,Math.sin(a)*R*.9,.02),0,0x8a9ab0)}back()}
 else{pt25(O,'m',new THREE.CylinderGeometry(R,R*.97,.03,32).rotateX(Math.PI/2),0,(x,y,z,c)=>c.set(0x4a4e56).multiplyScalar(.8+.3*nz25(x*12,y*12,5)));ring(R,.018,.012,0x2a2c30);ring(.17,.012,.018,0x6a6e76);studs(R-.02,16,.018,0x9a9aa2);
  const bs=dm25(.07,1,1,.7);bs.rotateX(Math.PI/2);bs.translate(0,0,.012);pt25(O,'m',bs,0,stl25(0x6a6e76,-.07,.07,.6));const cs=new THREE.ConeGeometry(.035,.13,PERF?6:8);cs.rotateX(Math.PI/2);cs.translate(0,0,.11);pt25(O,'m',cs,0,(x,y,z,c)=>c.set(0xc8c8d0).lerp(c25(0x5a0806),z>.15?.5:0));
  for(let i=0;i<8;i++){const a=i/8*Math.PI*2,s=new THREE.ConeGeometry(.02,.085,PERF?5:6);s.rotateX(Math.PI/2);s.rotateX(-.35);s.rotateZ(a-Math.PI/2);s.translate(Math.cos(a)*.215,Math.sin(a)*.215,.05);pt25(O,'m',s,0,0xb8b8c0)}back()}
 const r={};for(const t of['c','m','g'])if(O[t].length)r[t]=merge16(O[t]);return SHG25[id]=r}
shMk24=function(id,fp){if(!SH24[id])return null;const G=shGeo25(id),g=new THREE.Group();g.name='sh25';for(const t of['c','m','g'])if(G[t])g.add(new THREE.Mesh(G[t],RPM25[t+'s']));return g};
/* brujos: túnica con capucha (la cara queda en sombra y brillan los ojos) y el orbe de su elemento en la mano */
brDress24=function(e,el){dress25(e,'brujo_'+el,1);const m=e.m,c=ELC24[el],hand=m.aRf||m.aR;
 if(hand){const o=new THREE.Mesh(PJG24.core,ORB25[el]||(ORB25[el]=new THREE.MeshBasicMaterial({color:c,fog:false})));o.scale.setScalar(1);o.position.set(0,-.36,.06);hand.add(o);const g=new THREE.Mesh(PJG24.glow,pjMat24(el,'glow'));g.scale.setScalar(.8);o.add(g);e.orb24=o}};
const ORB25={};
/* enemigos del Endless con su ropa (la luz del explosivo se comparte entre todos) */
const LMP25={g:new THREE.SphereGeometry(.018,6,4),m:new THREE.MeshBasicMaterial({color:0xff2010,fog:false})};
/* geometrías compartidas entre enemigos: no se liberan al borrar un cadáver (enDisp24) */
for(const g of[LMP25.g,ELG24.r,ELG24.g,POOLGEO,...Object.values(PJG24)])if(g&&g.userData)g.userData.sh24=1;
const _emk25a=enMake24;enMake24=function(x,z,t,nid,el){const e=_emk25a(x,z,t,nid,el);try{if(OF25[t]&&!WP[t].el){dress25(e,t);
  if(t=='explosivo'&&e.m.body){const l=new THREE.Mesh(LMP25.g,LMP25.m);const p=tP25(bt25(0),0,1.22,bt25(0).o+.03);l.position.set(p.x+.035,p.y+.022,p.z+.034);e.m.body.add(l);e.lamp=l}}}catch(er){console.warn(er)}return e};
/* ---------- skins con detalles ---------- */
const SKX25={
 carbon:{eye:0xff7a20,mat:null,pat:(x,y,z,c)=>{const n=nz25(x*13,y*13,z*13);c.multiplyScalar(.75+.3*nz25(x*40,y*40,z*40));if(n>.7)c.lerp(c25(0xff5a10),Math.min(1,(n-.7)/.08));return c}},
 zombi:{eye:0xe8f040,pat:(x,y,z,c)=>{const n=nz25(x*7+3,y*7,z*7),m=nz25(x*11,y*11+5,z*11);if(n>.6)c.lerp(c25(0x4a5a22),Math.min(1,(n-.6)/.12));if(m>.74)c.lerp(c25(0x6a3a5a),Math.min(1,(m-.74)/.1)*.8);return c}},
 hielo:{eye:0x8af0ff,pat:(x,y,z,c)=>{const n=nz25(x*24,y*24,z*24);if(n>.58)c.lerp(c25(0xffffff),Math.min(.85,(n-.58)/.15));if(y<.5)c.lerp(c25(0x4a8ad8),(.5-y)*.6);return c}},
 sangre:{eye:0xff2a10,pat:(x,y,z,c)=>{const n=nz25(x*9,y*9,z*9),d=nz25(x*30,0,z*30);if(n>.58)c.lerp(c25(0x3a0402),Math.min(1,(n-.58)/.12));if(d>.72)c.lerp(c25(0x5a0604),Math.min(.8,(d-.72)/.1));return c}},
 oro:{eye:0xfff0a0,mat:{metalness:.4,roughness:.28,emissive:0x4a3000},pat:(x,y,z,c)=>{c.multiplyScalar(.82+.22*Math.abs(Math.sin(y*55+Math.sin(x*20)*2)));if(nz25(x*16,y*16,z*16)>.72)c.lerp(c25(0xfff4c0),.5);return c}},
 neon:{eye:0x40ffff,mat:{emissive:0x401060,emissiveIntensity:1},pat:(x,y,z,c)=>{c.multiplyScalar(.7+.3*nz25(x*10,y*10,z*10));return c}},
 fantasma:{eye:0xd0e0ff,mat:{transparent:true,opacity:.6,emissive:0x6070ff,emissiveIntensity:.45},pat:(x,y,z,c)=>{c.lerp(c25(0xb8c4ff),.35+Math.max(0,.7-y)*.6);return c}}};
/* adornos de cada skin (cuerpo de cerdo) */
OF25.sk_zombi=O=>{const H=(g,c)=>pt25(O,'c',hB25(g),1,c);const P=[];for(let i=0;i<=8;i++){const a=-.9+1.5*i/8;P.push(new THREE.Vector3(Math.sin(a)*.172,.11+.06*Math.cos(a*1.4),Math.cos(a)*.175))}
 H(tube25(P,.004,14),0x1a1a12);for(let i=1;i<8;i++){const p=P[i],q=box16(.004,.03,.004,0,0,0);q.rotateZ(.3);q.translate(p.x,p.y,p.z+.002);H(q,0x1a1a12)}
 const b=O.b;const B=[];for(let i=0;i<=6;i++)B.push(tP25(b,-.4+.8*i/6,.95+.18*i/6,.012));pt25(O,'c',tube25(B,.004,10),0,0x1a1a12);for(let i=1;i<6;i++){const p=B[i],q=box16(.004,.03,.004,0,0,0);q.rotateZ(.2);q.translate(p.x,p.y,p.z+.002);pt25(O,'c',q,0,0x1a1a12)}
 pt25(O,'c',lS25('a',-1,-.56,-.38,(y,t)=>.012+.004*Math.sin(t*9),6,null,null,(x,y,z,c)=>c.set(0xd8d0b0).multiplyScalar(.75+.3*nz25(x*40,y*40,z*40))),null);
 pt25(O,'c',lS25('l',1,-.6,-.45,.012,4,null,null,(x,y,z,c)=>c.set(0xc8c0a0).multiplyScalar(.75+.3*nz25(x*40,y*40,z*40))),null)};
OF25.sk_hielo=O=>{for(let i=0;i<3;i++){const s=new THREE.ConeGeometry(.012-i*.002,.06-i*.012,5);s.rotateX(Math.PI);s.translate(-.03+i*.03,-.165-i*.003,.16);pt25(O,'g',hB25(s),1,0xbff0ff)}
 for(const sd of[-1,1])for(let i=0;i<3;i++){const s=new THREE.OctahedronGeometry(.024,0);s.scale(.8,2.6-i*.5,.8);s.rotateZ(-sd*(.2+i*.4));s.translate(sd*(.03+i*.03),.08-i*.02,-.04+i*.03);pt25(O,'g',lB25(s,'a',sd),null,i==1?0xe8faff:0x8ad8ff)}};
OF25.sk_sangre=O=>{for(const[x,y,z,l]of[[-.04,-.13,.2,.05],[.05,-.12,.2,.035],[.1,.0,.15,.04],[-.12,.05,.12,.03]]){pt25(O,'m',hB25(sph16(.012,6,5,x,y-l/2,z,1,l/.024,1)),1,0x7a0806)}
 for(const sd of[-1,1]){const d=sph16(.013,6,5,0,-.66,.02,1,2.2,1);col16(d,0x6a0604);pt25(O,'m',lB25(d,'a',sd),null)}};
OF25.sk_oro=O=>{const g=new THREE.OctahedronGeometry(.022,0);g.scale(1,1.3,.6);g.translate(0,.1,.168);pt25(O,'g',hB25(g),1,0xff2030);pt25(O,'m',hB25(new THREE.TorusGeometry(.026,.005,4,12).translate(0,.1,.164)),1,0xe8c040);
 for(const sd of[-1,1]){for(const y of[-.5,-.56])pt25(O,'m',lS25('a',sd,y,y+.018,.01,1,null,null,0xf0c840),null);pt25(O,'m',lS25('l',sd,-.6,-.58,.012,1,null,null,0xf0c840),null)}};
OF25.sk_neon=O=>{const b=O.b,G=0x40ffff;for(const sd of[-1,1]){for(const y of[-.12,-.48])pt25(O,'g',lS25('a',sd,y,y+.01,.006,1,null,null,G),null);for(const y of[-.2,-.55])pt25(O,'g',lS25('l',sd,y,y+.01,.006,1,null,null,G),null)}
 for(const a of[-.5,.5,Math.PI]){const P=[];for(let i=0;i<=8;i++)P.push(tP25(b,a+.15*Math.sin(i),.9+.45*i/8,.012));pt25(O,'g',tube25(P,.005,12),0,G)}
 pt25(O,'g',hB25(new THREE.TorusGeometry(.17,.005,3,24).rotateX(Math.PI/2).translate(0,.06,0).scale(1.02,1,1.05)),1,G)};
OF25.sk_carbon=O=>{const b=O.b;for(let k=0;k<5;k++){const a=-1.2+k*.6,P=[];for(let i=0;i<=5;i++)P.push(tP25(b,a+(h25(k,i,1)-.5)*.3,.95+.08*i+.02*k,.008));pt25(O,'g',tube25(P,.0045,8),0,0xff6a18)}};
function skDeco25(root,id){if(root.skd25){root.skd25.parent&&root.skd25.parent.remove(root.skd25);root.skd25=null}const X=SKX25[id];
 if(root.eyes&&root.eyes.material&&root.eyes.material!==EYEM){if(root.eyes.ec25==null)root.eyes.ec25=root.eyes.material.color.getHex();root.eyes.material.color.setHex(X?X.eye:root.eyes.ec25)}
 const sm=root.sk15;if(sm){if(!sm.m025)sm.m025=sm.material;if(X&&X.mat){if(!sm.mx25||sm.mx25.id25!==id){sm.mx25=sm.m025.clone();sm.mx25.skinning=true;Object.assign(sm.mx25,X.mat);if(X.mat.emissive!=null)sm.mx25.emissive=new THREE.Color(X.mat.emissive);sm.mx25.id25=id}sm.material=sm.mx25}else sm.material=sm.m025}
 if(OF25['sk_'+id]){const g=wear25(root,'sk_'+id,true);if(g)root.skd25=g}}
const _esg25=enSkinGeo24;enSkinGeo24=function(root,hex){const same=root.sk24===hex;_esg25(root,hex);if(same&&root.skk25===hex)return;root.skk25=hex;const sk=SK24.find(s=>s[4]===hex),id=sk?sk[0]:'rosa',X=SKX25[id];
 root.traverse(o=>{if(!o.isMesh||!o.geometry||!o.geometry.userData||!o.geometry.userData.sk24)return;for(let q=o.parent;q&&q!==root;q=q.parent)if(q.name=='hat24'||q.name=='rp25')return;
  const g=o.geometry,a=g.attributes.color,p=g.attributes.position,m=g.userData.sk24,c=new THREE.Color();if(!X)return;for(let i=0;i<a.count;i++)if(m[i]){c.setRGB(a.getX(i),a.getY(i),a.getZ(i));X.pat(p.getX(i),p.getY(i),p.getZ(i),c);a.setXYZ(i,Math.min(1,c.r),Math.min(1,c.g),Math.min(1,c.b))}a.needsUpdate=true});
 try{skDeco25(root,id)}catch(e){console.warn(e)}};
