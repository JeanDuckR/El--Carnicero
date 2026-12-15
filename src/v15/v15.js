/* ===================== v15: gráficos PBR, sombras suaves, partículas y optimización ===================== */
/* --- Funciones "izadas": se usan también durante la carga (antes de que se ejecute este bloque),
       por eso solo usan funciones y cachés propias, nunca constantes declaradas aquí abajo. --- */
/* v24: los mapas de rugosidad y relieve se calculan a media resolución (4 veces menos píxeles; en pantalla no se nota) */
function pbrHeight(src,kind){const w=Math.max(8,src.width>>1),h=Math.max(8,src.height>>1),[c,k]=cv(w,h);k.drawImage(src,0,0,w,h);const d=k.getImageData(0,0,w,h),p=d.data,ru=kind=='rust'||kind=='barrel'||kind=='pipe',me=kind=='meat';
 for(let i=0;i<p.length;i+=4){const r=p[i];let l=r*.3+p[i+1]*.59+p[i+2]*.11;if(ru){if(r>p[i+1]*1.25&&r>p[i+2]*1.4)l=l*.5+110}else if(me)l=255-l*.7;p[i]=p[i+1]=p[i+2]=l}k.putImageData(d,0,0);return c}
function pbrRough(src,kind){const w=Math.max(8,src.width>>1),h=Math.max(8,src.height>>1),[c,k]=cv(w,h);k.drawImage(src,0,0,w,h);const d=k.getImageData(0,0,w,h),p=d.data,
 K=kind=='rust'||kind=='pipe'?1:kind=='barrel'?2:kind=='meat'?3:kind=='wood'?4:kind=='blade'||kind=='steel'?5:kind=='rubber'?6:kind=='paint'?7:kind=='wall'?8:0;
 for(let i=0;i<p.length;i+=4){const r=p[i],g=p[i+1],b=p[i+2],l=(r*.3+g*.59+b*.11)/255,rr=r>g*1.25&&r>b*1.4;let v;
  switch(K){case 1:v=rr?.95:.42+(1-l)*.3;break;case 2:v=rr?.92:.34+(1-l)*.15;break;case 3:v=.22+l*.3;break;case 4:v=.7+(1-l)*.25;break;case 5:v=.2+(1-l)*.35;break;case 6:v=.9;break;case 7:v=rr?.9:.48+(1-l)*.2;break;
   case 8:if(r>g*1.7&&r>60)v=.18;else if(((i>>2)/w|0)/h>.58)v=l>.42?.3:.85;else v=.9+(1-l)*.08;break;default:v=.8}
  v=Math.max(.04,Math.min(1,v))*255;p[i]=p[i+1]=p[i+2]=v}k.putImageData(d,0,0);return c}
function pbrMaps(src){const o={};for(const k in src){const c=src[k];o[k]={b:PERF?null:toTex(pbrHeight(c,k)),r:PERF?null:toTex(pbrRough(c,k))}}return o}
function steelCanvas(){const s=PERF?128:256,[c,k]=cv(s);k.fillStyle='#8a8f95';k.fillRect(0,0,s,s);for(let i=0;i<s*3;i++){const a=Math.random()*.08;k.fillStyle=Math.random()<.5?'rgba(255,255,255,'+a+')':'rgba(0,0,0,'+a+')';k.fillRect(0,Math.random()*s,s,1)}
 for(let i=0;i<10;i++)blot(k,rnd(0,s),rnd(0,s),rnd(6,26)*s/256,Math.random()<.5?'60,45,35':'110,70,40',.35);k.strokeStyle='rgba(255,255,255,.2)';k.lineWidth=.7;for(let i=0;i<16;i++){const x=rnd(0,s),y=rnd(0,s);k.beginPath();k.moveTo(x,y);k.lineTo(x+rnd(-30,30),y+rnd(-8,8));k.stroke()}return c}
function rubberCanvas(){const s=128,[c,k]=cv(s);k.fillStyle='#1c1c1e';k.fillRect(0,0,s,s);noiseL(k,0,0,s,s,1800,.12);k.fillStyle='rgba(0,0,0,.55)';for(let x=0;x<s;x+=16)k.fillRect(x,0,6,s);blot(k,rnd(0,s),rnd(0,s),22,'80,60,40',.35);return c}
function paintCanvas(base){const s=256,[c,k]=cv(s);k.fillStyle=base;k.fillRect(0,0,s,s);noiseL(k,0,0,s,s,3000,.08);for(let i=0;i<9;i++){const x=rnd(0,s),g=k.createLinearGradient(0,0,0,s);g.addColorStop(0,'rgba(70,40,20,0)');g.addColorStop(1,'rgba(70,40,20,.45)');k.fillStyle=g;k.fillRect(x,rnd(0,s*.5),rnd(3,10),s)}
 for(let i=0;i<14;i++)blot(k,rnd(0,s),rnd(s*.45,s),rnd(6,22),'110,60,25',.5);return c}
function boneCanvas(){const s=128,[c,k]=cv(s);k.fillStyle='#d6ccb4';k.fillRect(0,0,s,s);noiseL(k,0,0,s,s,1500,.1);for(let i=0;i<6;i++)blot(k,rnd(0,s),rnd(0,s),rnd(6,18),'120,80,50',.3);return c}
/* materiales PBR compartidos (map + bumpMap + roughnessMap) */
function M15(kind){const C=M15.C||(M15.C={});if(C[kind])return C[kind];let m;const T=(c,rx,ry)=>toTex(c,rx,ry),RF={steel:.35,pipe:.6,rubber:.9,paint:.55,wood:.8},pbr=(c,kd,o,rx,ry)=>new THREE.MeshStandardMaterial(Object.assign({map:T(c,rx,ry),bumpMap:PERF?null:T(pbrHeight(c,kd),rx,ry),bumpScale:.015,roughnessMap:PERF?null:T(pbrRough(c,kd),rx,ry),roughness:PERF?(RF[kd]||.6):1},o,PERF?{roughness:(RF[kd]||.6)}:{}));
 if(kind=='steel')m=pbr(steelCanvas(),'steel',{metalness:.85});
 else if(kind=='chain')m=pbr(steelCanvas(),'steel',{metalness:.9,color:0x6a6560});
 else if(kind=='pipe')m=pbr(paintCanvas('#56625a'),'pipe',{metalness:.45,bumpScale:.02},1,3);
 else if(kind=='pipeR')m=pbr(paintCanvas('#7a3a22'),'pipe',{metalness:.45,bumpScale:.02},1,3);
 else if(kind=='rubber')m=pbr(rubberCanvas(),'rubber',{metalness:0,bumpScale:.03});
 else if(kind=='paintW')m=pbr(paintCanvas('#c9c3b4'),'paint',{metalness:.3});
 else if(kind=='paintR')m=pbr(paintCanvas('#8a2a1c'),'paint',{metalness:.3});
 else if(kind=='bone')m=pbr(boneCanvas(),'wood',{metalness:0,roughness:.85});
 else if(kind=='glass')m=new THREE.MeshStandardMaterial({color:0x0b1216,roughness:.06,metalness:.9});
 else if(kind=='shadeIn')m=new THREE.MeshStandardMaterial({color:0x1a1208,emissive:0xffcf8a,emissiveIntensity:.9,side:THREE.DoubleSide,roughness:.6});
 else if(kind=='lens')m=new THREE.MeshStandardMaterial({color:0x202020,emissive:0xf2f4ff,emissiveIntensity:1.6,roughness:.2});
 else if(kind=='head')m=new THREE.MeshStandardMaterial({color:0x404030,emissive:0xffe8b0,emissiveIntensity:.35,roughness:.3});
 else if(kind=='tail')m=new THREE.MeshStandardMaterial({color:0x300808,emissive:0xff1a10,emissiveIntensity:.7,roughness:.4});
 else if(kind=='led')m=new THREE.MeshStandardMaterial({color:0x101010,emissive:0x40ff60,emissiveIntensity:1.2});
 else if(kind=='dark')m=new THREE.MeshStandardMaterial({color:0x151517,roughness:.55,metalness:.6});
 return C[kind]=m}
function signMat(c,col){const t=new THREE.CanvasTexture(c),m=new THREE.MeshStandardMaterial({map:t,roughness:.8});if(col=='#40d060'||col=='#d83030'){m.emissive=new THREE.Color(col=='#40d060'?0x9affb0:0xff8070);m.emissiveMap=t;m.emissiveIntensity=col=='#40d060'?.55:.25}return m}
/* geometría */
function V2s(a){return a.map(p=>new THREE.Vector2(p[0],p[1]))}
function lathe(pts,seg){return new THREE.LatheGeometry(V2s(pts),seg)}
function tube(pts,r,seg,rad){return new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts.map(p=>new THREE.Vector3(p[0],p[1],p[2])),false,'catmullrom',.15),seg,r,rad||(PERF?5:8),false)}
function roundRect(w,h,r){const s=new THREE.Shape(),x=-w/2,y=-h/2;s.moveTo(x+r,y);s.lineTo(x+w-r,y);s.quadraticCurveTo(x+w,y,x+w,y+r);s.lineTo(x+w,y+h-r);s.quadraticCurveTo(x+w,y+h,x+w-r,y+h);s.lineTo(x+r,y+h);s.quadraticCurveTo(x,y+h,x,y+h-r);s.lineTo(x,y+r);s.quadraticCurveTo(x,y,x+r,y);return s}
function board(len,w,t){if(PERF)return new THREE.BoxGeometry(w,t,len);const e=Math.min(.006,w*.2,t*.2),sh=new THREE.Shape(),hw=w/2-e,ht=t/2-e;sh.moveTo(-hw,-ht);sh.lineTo(hw,-ht);sh.lineTo(hw,ht);sh.lineTo(-hw,ht);sh.lineTo(-hw,-ht);
 const g=new THREE.ExtrudeGeometry(sh,{depth:len-2*e,bevelEnabled:true,bevelThickness:e,bevelSize:e,bevelSegments:1,steps:1});g.translate(0,0,-(len-2*e)/2);return g}
function ibeam(L){if(PERF)return new THREE.BoxGeometry(L,.1,.08);const s=new THREE.Shape(),a=.05,b=.05,t=.008,f=.006;s.moveTo(-a,-b);s.lineTo(a,-b);s.lineTo(a,-b+f);s.lineTo(t,-b+f);s.lineTo(t,b-f);s.lineTo(a,b-f);s.lineTo(a,b);s.lineTo(-a,b);s.lineTo(-a,b-f);s.lineTo(-t,b-f);s.lineTo(-t,-b+f);s.lineTo(-a,-b+f);s.lineTo(-a,-b);
 const g=new THREE.ExtrudeGeometry(s,{depth:L,bevelEnabled:false});g.translate(0,0,-L/2);g.rotateY(Math.PI/2);return g}
function jitterGeo(g,amt,seed){const p=g.attributes.position;for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i),z=p.getZ(i),a=Math.atan2(z,x),f=1+amt*(Math.sin(a*3+y*7+seed)*.6+Math.sin(a*5-y*11+seed*2)*.4);p.setXYZ(i,x*f,y,z*f)}g.computeVertexNormals();return g}
/* ---- utilería detallada (reemplaza las primitivas sueltas) ---- */
function barrelMat(col){const C=barrelMat.C||(barrelMat.C={});return C[col]||(C[col]=new THREE.MeshStandardMaterial({map:BRLTX,bumpMap:PBRX.barrel.b,bumpScale:.02,roughnessMap:PBRX.barrel.r,roughness:PBRX.barrel.r?1:.5,color:col,metalness:.4}))}
function barrel(x,z){const g=new THREE.Group(),seg=PERF?8:16,col=[0x9a3a2a,0x3a6a8a,0x4a7a3a,0xaa9a40][Math.random()*4|0],R=.29,pts=PERF?[[0,.012],[R-.012,0],[R+.01,.06],[R+.02,.27],[R+.016,.45],[R+.02,.63],[R+.01,.84],[R-.012,.9],[0,.88]]:[[0,.012],[R-.012,0],[R+.008,.04],[R+.012,.25],[R+.024,.27],[R+.012,.29],[R+.016,.45],[R+.012,.61],[R+.024,.63],[R+.012,.65],[R+.008,.86],[R-.012,.9],[R-.025,.88],[0,.88]];g.add(new THREE.Mesh(lathe(pts,seg),barrelMat(col)));
 if(!PERF)g.add(new THREE.Mesh(mergeGeos([new THREE.CylinderGeometry(.036,.036,.026,10).translate(.15,.89,.05),new THREE.CylinderGeometry(.022,.022,.02,8).translate(-.14,.888,-.08),new THREE.TorusGeometry(R-.012,.011,4,12).rotateX(Math.PI/2).translate(0,.886,0)]),RUSTM));
 g.rotation.y=Math.random()*6.28;solid(g,x,z,.6,.6)}
function crateMesh(s){const W=[],Mt=[],hw=s/2;
 for(const ax of[-1,1])for(const az of[-1,1])W.push(board(s,.075*s,.075*s).rotateX(Math.PI/2).translate(ax*(hw-.0375*s),s/2,az*(hw-.0375*s)));
 for(const[fx,fz]of[[0,1],[0,-1],[1,0],[-1,0]]){for(let i=0;i<4;i++){const y=(i+.5)*s/4,b=new THREE.BoxGeometry(.225*s,.024*s,s*.85);if(fz){b.rotateY(Math.PI/2);b.rotateX(Math.PI/2);b.translate(0,y,fz*(hw-.012*s))}else{b.rotateZ(Math.PI/2);b.translate(fx*(hw-.012*s),y,0)}W.push(b)}
  const dl=Math.hypot(s*.84,s*.84),d=new THREE.BoxGeometry(.1*s,.02*s,dl);if(fz){d.rotateY(Math.PI/2);d.rotateX(Math.PI/2);d.rotateZ(Math.PI/4*(fz>0?1:-1));d.translate(0,s/2,fz*(hw+.006*s))}else{d.rotateZ(Math.PI/2);d.rotateX(Math.PI/4*(fx>0?1:-1));d.translate(fx*(hw+.006*s),s/2,0)}W.push(d)}
 for(let i=0;i<4;i++)W.push(new THREE.BoxGeometry(.23*s,.024*s,s).rotateY(Math.PI/2).translate(0,s-.012*s,-hw+(i+.5)*s/4));
 if(!PERF)for(const ax of[-1,1])for(const az of[-1,1])for(const ay of[0,1]){Mt.push(new THREE.BoxGeometry(.13*s,.13*s,.008).translate(ax*(hw-.06*s),ay?s-.07*s:.07*s,az*(hw+.004)),new THREE.BoxGeometry(.008,.13*s,.13*s).translate(ax*(hw+.004),ay?s-.07*s:.07*s,az*(hw-.06*s)))}
 const g=new THREE.Group();g.add(new THREE.Mesh(mergeGeos(W),WOODM));if(Mt.length)g.add(new THREE.Mesh(mergeGeos(Mt),RUSTM));return g}
function crate(x,z,st){const g=new THREE.Group();g.add(crateMesh(1));if(st){const t=crateMesh(.8);t.position.set(.1,1,0);t.rotation.y=.4;g.add(t)}g.rotation.y=(Math.random()-.5)*.08;solid(g,x,z,1,1)}
function table(x,z){const g=new THREE.Group(),S=[],D=[],seg=PERF?5:10;
 let top;if(PERF)top=new THREE.BoxGeometry(1.2,.03,.6).translate(0,.855,0);else{top=new THREE.ExtrudeGeometry(roundRect(1.2,.6,.05),{depth:.03,bevelEnabled:true,bevelThickness:.008,bevelSize:.008,bevelSegments:2,curveSegments:4});top.rotateX(-Math.PI/2);top.translate(0,.84,0)}S.push(top);
 S.push(new THREE.BoxGeometry(1.2,.07,.012).translate(0,.91,-.296));
 const shelf=PERF?new THREE.BoxGeometry(1.08,.015,.5).translate(0,.23,0):new THREE.ExtrudeGeometry(roundRect(1.08,.5,.03),{depth:.015,bevelEnabled:false,curveSegments:3}).rotateX(-Math.PI/2).translate(0,.22,0);S.push(shelf);
 for(const sx of[-1,1])for(const sz of[-1,1]){S.push(new THREE.CylinderGeometry(.022,.022,.84,seg).translate(sx*.54,.42,sz*.24),new THREE.CylinderGeometry(.032,.026,.03,seg).translate(sx*.54,.015,sz*.24))}
 g.add(new THREE.Mesh(mergeGeos(S),M15('steel')));
 const cl=new THREE.Shape();cl.moveTo(0,0);cl.lineTo(.2,0);cl.lineTo(.2,.1);cl.lineTo(.03,.12);cl.lineTo(0,.09);cl.lineTo(0,0);const cg=new THREE.ExtrudeGeometry(cl,{depth:.004,bevelEnabled:false});cg.rotateX(-Math.PI/2);cg.translate(-.4,.873,.1);cg.rotateY(.3);
 g.add(new THREE.Mesh(cg,BLADEM));D.push(new THREE.CylinderGeometry(.012,.014,.1,6).rotateZ(Math.PI/2).translate(-.25,.88,.02));g.add(new THREE.Mesh(mergeGeos(D),WOODM));
 const mt=jitterGeo(new THREE.SphereGeometry(.13,PERF?7:11,PERF?5:8),.12,Math.random()*9);mt.scale(1.3,.55,1);mt.translate(.15,.92,.05);g.add(new THREE.Mesh(mt,MEATM));solid(g,x,z,1.2,.6)}
function conv(x,z,w){const g=new THREE.Group(),S=[],R=[],B=[],M=[],seg=PERF?6:10;
 for(const sz of[-1,1]){S.push(board(w,.13,.035).rotateY(Math.PI/2).translate(0,.7,sz*.39));S.push(new THREE.BoxGeometry(w,.02,.06).translate(0,.775,sz*.37))}
 for(let xx=-w/2+.12;xx<=w/2-.1;xx+=.25)R.push(new THREE.CylinderGeometry(.045,.045,.74,PERF?5:8).rotateX(Math.PI/2).translate(xx,.69,0));
 const n=Math.max(2,Math.round(w/1.4));for(let i=0;i<=n;i++){const xx=-w/2+.08+(w-.16)*i/n;for(const sz of[-1,1])S.push(new THREE.BoxGeometry(.05,.64,.05).translate(xx,.32,sz*.34));S.push(new THREE.BoxGeometry(.04,.04,.7).translate(xx,.18,0))}
 B.push(new THREE.BoxGeometry(Math.max(.2,w-.9),.014,.66).translate(0,.742,0));
 S.push(new THREE.BoxGeometry(.32,.3,.4).translate(-w/2+.2,.32,.0));M.push(new THREE.CylinderGeometry(.11,.11,.22,seg).rotateX(Math.PI/2).translate(-w/2+.2,.38,.31));
 g.add(new THREE.Mesh(mergeGeos(S),M15('steel')));g.add(new THREE.Mesh(mergeGeos(R),M15('chain')));g.add(new THREE.Mesh(mergeGeos(B),BELTM));g.add(new THREE.Mesh(mergeGeos(M),RUSTM));
 const led=new THREE.Mesh(new THREE.BoxGeometry(.05,.03,.012),M15('led'));led.position.set(-w/2+.2,.42,.207);g.add(led);
 const mg=[];for(let i=0;i<5;i++){const m=jitterGeo(new THREE.SphereGeometry(.15,PERF?7:10,PERF?5:7),.14,i*3+Math.random()*9);m.scale(1.25,.6,.85);m.rotateY(Math.random()*3);m.translate(-w/2+.45+i*(w-.9)/4,.84,(Math.random()-.5)*.2);mg.push(m)}g.add(new THREE.Mesh(mergeGeos(mg),MEATM));solid(g,x,z,w,.8)}
function bones(x,z){const G=[],seg=PERF?4:6,fem=()=>lathe([[0,-.17],[.034,-.155],[.02,-.12],[.015,0],[.02,.12],[.034,.155],[0,.17]],seg);
 for(let i=0;i<(PERF?3:5);i++){const b=fem();b.rotateZ(Math.PI/2);b.rotateY(Math.random()*6.28);b.translate(x+Math.random()*.5,.03,z+Math.random()*.5);G.push(b)}
 const sk=new THREE.SphereGeometry(.09,PERF?7:9,PERF?5:7);sk.scale(1,.9,1.15);sk.translate(x+.2,.085,z+.2);G.push(sk);if(!PERF){const jw=new THREE.SphereGeometry(.062,8,5,0,Math.PI*2,Math.PI*.55,Math.PI*.3);jw.translate(x+.2,.07,z+.25);G.push(jw)}
 scene.add(new THREE.Mesh(mergeGeos(G),M15('bone')));const ey=new THREE.Mesh(mergeGeos([new THREE.SphereGeometry(.022,6,4).translate(x+.17,.1,z+.29),new THREE.SphereGeometry(.022,6,4).translate(x+.23,.1,z+.29)]),M15('dark'));scene.add(ey)}
function meatHang(x,z){const C=meatHang,seg=PERF?6:10;
 if(!C.rails){C.rails=1;const rg=[];for(const rz of[1.4,2.75,4.1]){rg.push(ibeam(14.9).translate(22,2.95,rz));for(let xx=15;xx<=29;xx+=3.5)rg.push(new THREE.BoxGeometry(.03,.06,.03).translate(xx,2.99,rz))}scene.add(new THREE.Mesh(mergeGeos(rg),M15('steel')))}
 const pts=[[0,-.5],[.05,-.48],[.1,-.41],[.15,-.29],[.18,-.14],[.17,0],[.15,.12],[.17,.25],[.19,.35],[.16,.44],[.09,.5],[0,.52]],g=jitterGeo(lathe(pts,seg),.07,Math.random()*20);g.scale(.95,1,.62);g.rotateY(Math.random()*6.28);g.rotateZ((Math.random()-.5)*.06);g.translate(x,2.19,z);
 scene.add(new THREE.Mesh(g,MEATM));
 const H=[tube([[x,2.62,z],[x,2.76,z],[x+.05,2.84,z],[x,2.9,z],[x-.04,2.86,z]],.009,PERF?8:12,PERF?4:5),new THREE.CylinderGeometry(.025,.025,.03,10).rotateX(Math.PI/2).translate(x-.02,2.925,z),new THREE.CylinderGeometry(.018,.018,.09,6).translate(x,1.65,z)];
 scene.add(new THREE.Mesh(mergeGeos(H.slice(0,2)),M15('chain')));scene.add(new THREE.Mesh(H[2],M15('bone')))}
function lampShade(x,z){const G=[],I=[],seg=PERF?8:12,pole=[[16.9,21.4],[5,28.2],[26.8,28],[11.2,34.6],[18.8,35.2]].some(p=>Math.abs(p[0]-x)<.05&&Math.abs(p[1]-z)<.05);
 if(pole){const h=new THREE.ExtrudeGeometry(roundRect(.46,.28,.05),{depth:.16,bevelEnabled:!PERF,bevelThickness:.015,bevelSize:.015,bevelSegments:1,curveSegments:3});h.translate(0,0,-.08);h.rotateX(-Math.PI/2+.35);h.translate(x,2.66,z);G.push(h);
  const l=new THREE.PlaneGeometry(.4,.22);l.rotateX(Math.PI/2+.35);l.translate(x,2.575,z+.03);I.push(l);for(const s of[-1,1])G.push(new THREE.BoxGeometry(.02,.14,.02).translate(x+s*.2,2.76,z))}
 else{G.push(lathe([[.026,.2],[.04,.19],[.05,.15],[.08,.1],[.14,.05],[.21,.012],[.225,0],[.222,-.006]],seg).translate(x,2.68,z),new THREE.CylinderGeometry(.03,.034,.05,10).translate(x,2.9,z),new THREE.TorusGeometry(.2,.006,4,seg).rotateX(Math.PI/2).translate(x,2.6,z));
  for(let i=0;i<4;i++){const a=i*Math.PI/2+.4;G.push(new THREE.CylinderGeometry(.004,.004,.1,4).translate(x+Math.cos(a)*.205,2.645,z+Math.sin(a)*.205))}
  if(!PERF)I.push(lathe([[.03,.185],[.045,.145],[.075,.095],[.13,.046],[.2,.01]],seg).translate(x,2.68,z))}
 scene.add(new THREE.Mesh(mergeGeos(G),LM));if(I.length)scene.add(new THREE.Mesh(mergeGeos(I),pole?M15('lens'):M15('shadeIn')))}
/* camiones del patio (los llama v13 al construir el patio) */
function truck15(x,z0,L,cab,fwd,zc,zt,CABM,TRLM){const dz=-fwd,zB=zc-dz*cab/2,P=new THREE.Shape(),seg=PERF?10:18;
 const prof=[[0,.55],[cab,.55],[cab,1.42],[cab-.1,1.58],[cab-.42,2.48],[cab-.58,2.6],[.02,2.6],[0,2.55]];P.moveTo(prof[0][0],prof[0][1]);prof.slice(1).forEach(p=>P.lineTo(p[0],p[1]));P.lineTo(prof[0][0],prof[0][1]);
 const place=(g,w)=>{g.rotateY(dz<0?Math.PI/2:-Math.PI/2);g.translate(x+(dz<0?-w/2:w/2),0,zB);return g};
 const cabG=new THREE.ExtrudeGeometry(P,{depth:2.3,bevelEnabled:!PERF,bevelThickness:.04,bevelSize:.04,bevelSegments:2});scene.add(new THREE.Mesh(place(cabG,2.3),CABM));
 const slab=(pts,w,off)=>{const s=new THREE.Shape();s.moveTo(pts[0][0],pts[0][1]);pts.slice(1).forEach(p=>s.lineTo(p[0],p[1]));const g=new THREE.ExtrudeGeometry(s,{depth:w,bevelEnabled:false});g.translate(0,0,off||0);return place(g,2.3)};
 const GL=M15('glass'),gl=[slab([[cab-.085,1.6],[cab-.405,2.47],[cab-.38,2.48],[cab-.06,1.61]],2.05,.125),slab([[cab*.42,1.72],[cab-.55,1.72],[cab-.78,2.42],[cab*.42,2.42]],.02,-.03),slab([[cab*.42,1.72],[cab-.55,1.72],[cab-.78,2.42],[cab*.42,2.42]],.02,2.31)];
 gl.forEach(g=>scene.add(new THREE.Mesh(g,GL)));
 const zf=zB+dz*cab,D=[],S=[],Hd=[];D.push(new THREE.BoxGeometry(2.4,.22,.16).translate(x,.62,zf+dz*.06),new THREE.BoxGeometry(1.5,.5,.03).translate(x,1.08,zf+dz*.02));
 for(const s of[-1,1]){Hd.push(new THREE.CylinderGeometry(.09,.09,.05,12).rotateX(Math.PI/2).translate(x+s*.82,1.05,zf+dz*.03));S.push(new THREE.BoxGeometry(.04,.16,.25).translate(x+s*1.2,2.05,zf-dz*.4),new THREE.CylinderGeometry(.012,.012,.3,6).rotateX(Math.PI/2).translate(x+s*1.2,2.15,zf-dz*.25))}
 const ex=tube([[x+1.05,.7,zB-dz*.1],[x+1.05,2.4,zB-dz*.1],[x+1.05,2.95,zB-dz*.12],[x+1.0,3.1,zB-dz*.25]],.055,PERF?8:14);S.push(ex);
 S.push(new THREE.CylinderGeometry(.26,.26,.9,seg).rotateX(Math.PI/2).translate(x-1.0,.68,zB+dz*.55));
 for(const s of[-1,1])S.push(new THREE.BoxGeometry(.16,.22,L-.4).translate(x+s*.55,.52,z0+L/2));
 const tz=fwd>0?z0+L:z0;for(let i=0;i<4;i++)S.push(new THREE.CylinderGeometry(.018,.018,2.4,6).translate(x-.9+i*.6,1.85,tz+fwd*.03));S.push(new THREE.BoxGeometry(2.3,.1,.08).translate(x,.55,tz+fwd*.1));
 const TL=[];for(const s of[-1,1])TL.push(new THREE.BoxGeometry(.18,.08,.03).translate(x+s*1.0,.75,tz+fwd*.05));
 scene.add(new THREE.Mesh(mergeGeos(D),M15('dark')));scene.add(new THREE.Mesh(mergeGeos(S),M15('steel')));scene.add(new THREE.Mesh(mergeGeos(Hd),M15('head')));scene.add(new THREE.Mesh(mergeGeos(TL),M15('tail')));
 const tire=lathe([[.19,-.15],[.34,-.155],[.4,-.13],[.42,-.06],[.425,0],[.42,.06],[.4,.13],[.34,.155],[.19,.15]],seg),rim=lathe([[0,-.105],[.12,-.105],[.19,-.12],[.205,-.08],[.205,.08],[.19,.12],[.12,.105],[0,.105]],seg);
 const T=[],Rm=[];for(const s of[-1,1])for(const q of[.15,.45,.85]){const zz=z0+L*q;T.push(tire.clone().rotateZ(Math.PI/2).translate(x+s*1.1,.42,zz));Rm.push(rim.clone().rotateZ(Math.PI/2).translate(x+s*1.1,.42,zz));for(let k=0;k<5;k++){const a=k*Math.PI*2/5;Rm.push(new THREE.CylinderGeometry(.012,.012,.03,5).rotateZ(Math.PI/2).translate(x+s*1.22,.42+Math.cos(a)*.1,zz+Math.sin(a)*.1))}}
 scene.add(new THREE.Mesh(mergeGeos(T),M15('rubber')));scene.add(new THREE.Mesh(mergeGeos(Rm),M15('steel')))}
/* --- interpolación de cámara entre pasos fijos (movimiento suave a cualquier tasa de cuadros) --- */
var _ipx=null,_ipz=null,_pzc=0;
function camIX(){if(_ipx==null||Math.abs(S.x-_ipx)>1)return S.x;return _ipx+(S.x-_ipx)*Math.min(1,_acc/16.6)}
function camIZ(){if(_ipz==null||Math.abs(S.z-_ipz)>1)return S.z;return _ipz+(S.z-_ipz)*Math.min(1,_acc/16.6)}
/* impacto de bala: chispas (lo llama el bucle de balas) */
function fxImpact(x,y,z){try{FX15.spark(x,y,z,PERF?5:9,1)}catch(e){}}

/* ======================= a partir de aquí: código que se ejecuta una vez ======================= */
/* ---- 1) sombras suaves PCF, luz de luna direccional, linterna desplazada ---- */
R.shadowMap.type=THREE.PCFSoftShadowMap;
PRE[2].shadows=true;
spot.position.set(.22,-.16,.05);spot.shadow.bias=-.0005;spot.shadow.normalBias=.02;spot.shadow.camera.near=.25;spot.shadow.camera.far=14;spot.shadow.radius=2;
const MOONL=new THREE.DirectionalLight(0xa9bcff,0);MOONL.position.set(4,16,24);MOONL.target.position.set(15,0,28);if(!PERF)scene.add(MOONL,MOONL.target);
/* en celulares cada luz extra se calcula en cada píxel: la luz del fogonazo se cambia por un destello (sprite) */
if(PERF)scene.remove(mzl);
{const c=MOONL.shadow.camera;c.left=-17;c.right=17;c.top=13;c.bottom=-13;c.near=2;c.far=45;c.updateProjectionMatrix();MOONL.shadow.mapSize.set(1024,1024);MOONL.shadow.bias=-.0007;MOONL.shadow.normalBias=.03}
function shadowPolicy(){const sh=!!cfg.shadows,big=!PERF&&(cfg.res||1)>=1.2;const ms=big?1024:512;if(spot.shadow.mapSize.x!==ms){spot.shadow.mapSize.set(ms,ms);if(spot.shadow.map){spot.shadow.map.dispose();spot.shadow.map=null}}
 MOONL.castShadow=sh;scene.traverse(o=>{if(!(o.isMesh))return;const mt=o.material,noCast=!sh||WALLM.includes(mt)||o===fl||o===ce||o===bfl||o===bce||(mt&&(mt.transparent||mt.isMeshBasicMaterial||mt.emissiveIntensity>1))||o.parent===cam;o.castShadow=!noCast;o.receiveShadow=sh&&!(mt&&mt.isMeshBasicMaterial)})}
const _ag15=applyGfx;applyGfx=function(){_ag15();shadowPolicy()};
/* ---- 2) tuberías de techo, caldera y detalles de contenedores ---- */
function pipeX(x0,x1,y,z,r,M){const L=x1-x0,G=[],F=[];G.push(new THREE.CylinderGeometry(r,r,L,PERF?6:10).rotateZ(Math.PI/2).translate((x0+x1)/2,y,z));
 for(let x=x0+1.2;x<x1-.5;x+=PERF?4.8:2.4){F.push(new THREE.CylinderGeometry(r*1.55,r*1.55,.05,PERF?6:10).rotateZ(Math.PI/2).translate(x,y,z),new THREE.BoxGeometry(.04,2.98-y,.04).translate(x+.12,(y+2.98)/2,z),new THREE.TorusGeometry(r*1.15,.008,4,PERF?6:10).rotateY(Math.PI/2).translate(x+.12,y,z))}
 G.push(tube([[x1,y,z],[x1+.12,y,z],[x1+.2,y+.08,z],[x1+.22,2.99,z]],r,PERF?6:10));return[G,F]}
function pipeZ(z0,z1,y,x,r){const L=z1-z0,G=[],F=[];G.push(new THREE.CylinderGeometry(r,r,L,PERF?6:10).rotateX(Math.PI/2).translate(x,y,(z0+z1)/2));
 for(let z=z0+1.2;z<z1-.5;z+=PERF?4.8:2.4){F.push(new THREE.CylinderGeometry(r*1.55,r*1.55,.05,PERF?6:10).rotateX(Math.PI/2).translate(x,y,z),new THREE.BoxGeometry(.04,2.98-y,.04).translate(x,(y+2.98)/2,z+.12))}
 G.push(tube([[x,y,z1],[x,y,z1+.12],[x,y+.08,z1+.2],[x,2.99,z1+.22]],r,PERF?6:10));return[G,F]}
function valve(x,y,z,ax){const v=[],seg=PERF?8:14;v.push(new THREE.TorusGeometry(.1,.012,5,seg),new THREE.CylinderGeometry(.02,.02,.06,8).rotateX(Math.PI/2));for(let i=0;i<4;i++)v.push(new THREE.CylinderGeometry(.006,.006,.2,4).rotateZ(i*Math.PI/4));const m=mergeGeos(v);if(ax=='x')m.rotateY(Math.PI/2);m.translate(x,y,z);return m}
{const PG=[],PR=[],FL=[];const add=(a,arr)=>{arr.push(...a[0]);FL.push(...a[1])};
 add(pipeX(.6,29.3,2.78,5.72,.06),PG);add(pipeX(.6,29.3,2.62,5.92,.035),PR);add(pipeZ(.6,11.8,2.78,.72,.05),PG);add(pipeX(8.1,20.8,2.76,17.72,.06),PG);add(pipeX(8.1,20.8,2.6,17.9,.03),PR);add(pipeZ(7.1,14.8,2.74,41.25,.07),PR);
 PR.push(tube([[49.3,0,2.0],[49.3,2.3,2.0],[49.35,2.72,2.2],[49.6,2.8,3.4],[52,2.8,3.6],[54.5,2.8,3.6],[54.65,2.45,3.6],[54.7,0,3.6]],.09,PERF?24:48),tube([[54.6,0,6.8],[54.6,2.1,6.8],[54.5,2.7,6.6],[53.6,2.82,5.2],[51.6,2.82,5.0],[50.2,2.82,5.0]],.065,PERF?18:36));
 FL.push(valve(49.3,1.3,2.13,'x'),valve(54.6,1.2,6.68,'x'),valve(5,2.62,6.05,'z'),valve(14.5,2.6,18.03,'z'));
 const bt=lathe([[0,-.9],[.3,-.9],[.5,-.82],[.56,-.66],[.57,-.4],[.57,.4],[.56,.66],[.5,.82],[.3,.9],[0,.9]],PERF?12:22);bt.rotateZ(Math.PI/2);bt.translate(52,.78,2.25);PR.push(bt);
 for(let i=0;i<8;i++){const a=i/8*Math.PI*2;FL.push(new THREE.SphereGeometry(.02,5,4).translate(51.45,.78+Math.cos(a)*.56,2.25+Math.sin(a)*.56),new THREE.SphereGeometry(.02,5,4).translate(52.55,.78+Math.cos(a)*.56,2.25+Math.sin(a)*.56))}
 FL.push(new THREE.BoxGeometry(.16,.34,1.0).translate(51.45,.17,2.25),new THREE.BoxGeometry(.16,.34,1.0).translate(52.55,.17,2.25),new THREE.CylinderGeometry(.05,.05,.35,10).translate(52.4,1.5,2.25),new THREE.CylinderGeometry(.08,.08,.06,10).translate(52.4,1.7,2.25));
 walls.push([51.05,1.65,1.9,1.2]);
 scene.add(new THREE.Mesh(mergeGeos(PG),M15('pipe')));scene.add(new THREE.Mesh(mergeGeos(PR),M15('pipeR')));scene.add(new THREE.Mesh(mergeGeos(FL),M15('steel')));
 const gauge=new THREE.Mesh(new THREE.CircleGeometry(.07,16),M15('led'));gauge.position.set(51.4,1.15,2.83);scene.add(gauge);
 /* contenedores: barras de cierre y esquineros */
 const CB=[];PCONTS.forEach((c,i)=>{for(let k=0;k<4;k++){if(c[2]>c[3])CB.push(new THREE.CylinderGeometry(.02,.02,2.5,6).translate(c[0]+c[2]+.03,1.3,c[1]+.35+k*(c[3]-.7)/3));else CB.push(new THREE.CylinderGeometry(.02,.02,2.5,6).translate(c[0]+.35+k*(c[2]-.7)/3,1.3,c[1]+c[3]+.03))}
  for(const ax of[0,1])for(const az of[0,1])for(const ay of[0,1])CB.push(new THREE.BoxGeometry(.18,.12,.18).translate(c[0]+ax*c[2]+(ax?-.07:.07),ay?2.55:.06,c[1]+az*c[3]+(az?-.07:.07)))});
 scene.add(new THREE.Mesh(mergeGeos(CB),M15('steel')))}
batchStatic();
/* ---- 3) congelar matrices de lo estático (menos trabajo de CPU por cuadro) ---- */
for(const o of scene.children){if(o.isMesh&&!o.isSkinnedMesh&&o.userData.dyn&&!o.children.length&&o.position.lengthSq()===0&&o.rotation.x===0&&o.rotation.y===0&&o.rotation.z===0&&o.scale.x===1&&o.scale.y===1&&o.scale.z===1){o.updateMatrix();o.updateMatrixWorld(true);o.matrixAutoUpdate=false}}
/* ---- 3b) lotes estáticos partidos en trozos de 10 m: la cámara solo dibuja los trozos que ve ---- */
function chunkStatic(cell,minT){const out=[],kill=[];for(const o of scene.children){if(!o.isMesh||o.isSkinnedMesh||o.matrixAutoUpdate||!o.geometry||o.geometry.index)continue;const g=o.geometry,pos=g.attributes.position,n=pos.count/3|0;if(n<minT)continue;
 const groups=new Map();for(let t=0;t<n;t++){const i=t*3,cx=(pos.getX(i)+pos.getX(i+1)+pos.getX(i+2))/3,cz=(pos.getZ(i)+pos.getZ(i+1)+pos.getZ(i+2))/3,key=Math.floor(cx/cell)+','+Math.floor(cz/cell);let a=groups.get(key);if(!a){a=[];groups.set(key,a)}a.push(t)}
 if(groups.size<2)continue;
 for(const tris of groups.values()){const ng=new THREE.BufferGeometry();for(const name in g.attributes){const at=g.attributes[name],is=at.itemSize,arr=new at.array.constructor(tris.length*3*is);let k=0;for(const t of tris)for(let v=0;v<3;v++){const q=(t*3+v)*is;for(let c=0;c<is;c++)arr[k++]=at.array[q+c]}ng.setAttribute(name,new THREE.BufferAttribute(arr,is,at.normalized))}
  ng.computeBoundingSphere();const m=new THREE.Mesh(ng,o.material);m.userData.dyn=1;m.matrixAutoUpdate=false;m.castShadow=o.castShadow;m.receiveShadow=o.receiveShadow;out.push(m)}kill.push(o)}
 kill.forEach(o=>{scene.remove(o);o.geometry.dispose()});out.forEach(m=>scene.add(m))}
chunkStatic(10,1200);
/* ---- 4) personajes con piel (SkinnedMesh): de ~12 dibujos por personaje a 3 ---- */
let HMS=null;
function skinify(g){try{if(!g||!g.body||!g.aRf||!g.lLs||g.sk15)return g;if(!HMS){HMS=HM.clone();HMS.skinning=true}
 const bones=[g.body,g.head,g.aL,g.aLf,g.aR,g.aRf,g.lL,g.lLs,g.lR,g.lRs];g.updateMatrixWorld(true);const inv=new THREE.Matrix4().copy(g.matrixWorld).invert(),m4=new THREE.Matrix4(),parts=[];
 bones.forEach((b,bi)=>{for(const m of b.children.slice()){if(!m.isMesh||m.material!==HM)continue;const geo=m.geometry.index?m.geometry.toNonIndexed():m.geometry.clone();m4.multiplyMatrices(inv,m.matrixWorld);geo.applyMatrix4(m4);parts.push([geo,bi]);b.remove(m)}});
 if(!parts.length)return g;let n=0;for(const[p]of parts)n+=p.attributes.position.count;
 const P=new Float32Array(n*3),N=new Float32Array(n*3),U=new Float32Array(n*2),Cc=new Float32Array(n*3),SI=new Uint16Array(n*4),SW=new Float32Array(n*4);let o=0;
 for(const[p,bi]of parts){const c=p.attributes.position.count;P.set(p.attributes.position.array,o*3);if(p.attributes.normal)N.set(p.attributes.normal.array,o*3);if(p.attributes.uv)U.set(p.attributes.uv.array,o*2);if(p.attributes.color)Cc.set(p.attributes.color.array,o*3);else Cc.fill(1,o*3,(o+c)*3);for(let i=0;i<c;i++){SI[(o+i)*4]=bi;SW[(o+i)*4]=1}o+=c}
 const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(P,3));geo.setAttribute('normal',new THREE.BufferAttribute(N,3));geo.setAttribute('uv',new THREE.BufferAttribute(U,2));geo.setAttribute('color',new THREE.BufferAttribute(Cc,3));
 geo.setAttribute('skinIndex',new THREE.Uint16BufferAttribute(SI,4));geo.setAttribute('skinWeight',new THREE.BufferAttribute(SW,4));geo.computeBoundingSphere();geo.boundingSphere.radius+=.45;
 const sm=new THREE.SkinnedMesh(geo,HMS);g.add(sm);sm.bind(new THREE.Skeleton(bones));g.sk15=sm;sm.castShadow=!!cfg.shadows;sm.receiveShadow=!!cfg.shadows}catch(e){console.warn('skinify',e)}return g}
const _person15=person;person=function(c,e,o){return skinify(_person15(c,e,o))};
/* ---- 5) partículas: chispas, vapor, polvo en el aire y estelas de bala ---- */
const SPT=(()=>{const[c,k]=cv(32);const g=k.createRadialGradient(16,16,0,16,16,16);g.addColorStop(0,'rgba(255,255,255,1)');g.addColorStop(.25,'rgba(255,255,255,.8)');g.addColorStop(1,'rgba(255,255,255,0)');k.fillStyle=g;k.fillRect(0,0,32,32);return new THREE.CanvasTexture(c)})();
const SMT=(()=>{const[c,k]=cv(64);for(let i=0;i<7;i++){const x=rnd(18,46),y=rnd(18,46),r=rnd(10,20),g=k.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,'rgba(255,255,255,.35)');g.addColorStop(1,'rgba(255,255,255,0)');k.fillStyle=g;k.fillRect(0,0,64,64)}return new THREE.CanvasTexture(c)})();
function mkPS(N,size,map){const pos=new Float32Array(N*3),col=new Float32Array(N*3),geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(pos,3));geo.setAttribute('color',new THREE.BufferAttribute(col,3));geo.attributes.position.setUsage(THREE.DynamicDrawUsage);geo.attributes.color.setUsage(THREE.DynamicDrawUsage);geo.setDrawRange(0,0);
 const pts=new THREE.Points(geo,new THREE.PointsMaterial({size,map,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,sizeAttenuation:true}));pts.frustumCulled=false;pts.userData.dyn=1;scene.add(pts);
 const P=[];return{pts,P,N,pos,col,geo,add(o){if(P.length>=N)P.shift();P.push(o)},
  step(dt){let j=0;for(let i=P.length-1;i>=0;i--){const p=P[i];p.l-=dt;if(p.l<=0){P.splice(i,1);continue}}
   for(const p of P){p.vy-=p.gr*dt;p.vx*=p.dr;p.vy*=p.dr;p.vz*=p.dr;p.x+=p.vx*dt;p.y+=p.vy*dt;p.z+=p.vz*dt;if(p.y<.02&&p.gr>0){p.y=.02;p.vy*=-.35;p.vx*=.5;p.vz*=.5}const k=Math.max(0,p.l/p.ml)*(p.fi?Math.min(1,(p.ml-p.l)/p.fi):1);pos[j*3]=p.x;pos[j*3+1]=p.y;pos[j*3+2]=p.z;col[j*3]=p.r*k;col[j*3+1]=p.g*k;col[j*3+2]=p.b*k;j++}
   geo.setDrawRange(0,j);if(j){geo.attributes.position.needsUpdate=true;geo.attributes.color.needsUpdate=true}}}}
const FX15=(()=>{const SP=mkPS(PERF?140:360,.055,SPT),SM=mkPS(PERF?40:110,.85,SMT);
 return{SP,SM,
  spark(x,y,z,n,s){for(let i=0;i<n;i++){const a=Math.random()*6.283,u=Math.random(),sp=(1.2+Math.random()*2.6)*(s||1);SP.add({x,y,z,vx:Math.cos(a)*sp*Math.sqrt(1-u*u),vy:sp*u+.6,vz:Math.sin(a)*sp*Math.sqrt(1-u*u),gr:9,dr:.985,l:.35+Math.random()*.5,ml:.85,r:1,g:.62+Math.random()*.25,b:.22})}},
  steam(x,y,z,n,c){for(let i=0;i<n;i++)SM.add({x:x+rnd(-.05,.05),y,z:z+rnd(-.05,.05),vx:rnd(-.08,.08),vy:rnd(.25,.5),vz:rnd(-.08,.08),gr:-.05,dr:.99,l:2+Math.random()*1.5,ml:3.5,fi:.5,r:c?c[0]:.22,g:c?c[1]:.22,b:c?c[2]:.24})},
  puff(x,z,n){for(let i=0;i<n;i++)SM.add({x:x+rnd(-.2,.2),y:.1,z:z+rnd(-.2,.2),vx:rnd(-.35,.35),vy:rnd(.05,.25),vz:rnd(-.35,.35),gr:0,dr:.96,l:.8+Math.random()*.6,ml:1.4,fi:.15,r:.13,g:.11,b:.09})},
  step(dt){SP.step(dt);SM.step(dt)}}})();
/* polvo en suspensión alrededor del jugador (se ve en el haz de la linterna) */
const MOTE=(()=>{const N=PERF?70:200,pos=new Float32Array(N*3),seed=new Float32Array(N);for(let i=0;i<N;i++){pos[i*3]=rnd(-5,5);pos[i*3+1]=rnd(.2,2.8);pos[i*3+2]=rnd(-5,5);seed[i]=Math.random()*100}
 const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(pos,3));geo.attributes.position.setUsage(THREE.DynamicDrawUsage);
 const pts=new THREE.Points(geo,new THREE.PointsMaterial({size:.03,map:SPT,color:0xffe2c0,transparent:true,opacity:.55,depthWrite:false,blending:THREE.AdditiveBlending}));pts.frustumCulled=false;pts.userData.dyn=1;scene.add(pts);
 let cx=null,cz=null;return{pts,step(t,dt){if(cx==null){cx=S.x;cz=S.z}const ox=S.x-cx,oz=S.z-cz;cx=S.x;cz=S.z;for(let i=0;i<N;i++){const j=i*3,s=seed[i];pos[j]+=Math.sin(t*.3+s)*.002-ox*.0;pos[j+1]+=Math.sin(t*.5+s*1.7)*.0012;pos[j+2]+=Math.cos(t*.27+s)*.002;
   let dx=pos[j]-S.x,dz=pos[j+2]-S.z;if(dx>5)pos[j]-=10;else if(dx<-5)pos[j]+=10;if(dz>5)pos[j+2]-=10;else if(dz<-5)pos[j+2]+=10;if(pos[j+1]>2.9)pos[j+1]=.2;else if(pos[j+1]<.15)pos[j+1]=2.8}geo.attributes.position.needsUpdate=true}}})();

try{dust.material.map=SPT;dust.material.size=.045;dust.material.blending=THREE.AdditiveBlending;dust.material.opacity=.5;dust.material.needsUpdate=true}catch(e){}
/* estelas de bala */
const TRC=(()=>{const N=40,pos=new Float32Array(N*6),col=new Float32Array(N*6),geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(pos,3));geo.setAttribute('color',new THREE.BufferAttribute(col,3));geo.setDrawRange(0,0);
 const ln=new THREE.LineSegments(geo,new THREE.LineBasicMaterial({vertexColors:true,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}));ln.frustumCulled=false;ln.userData.dyn=1;scene.add(ln);
 return{step(){let j=0;for(const b of S.bul||[]){if(j>=N)break;const k=Math.min(1,b.life/30);pos[j*6]=b.x;pos[j*6+1]=1.25;pos[j*6+2]=b.z;pos[j*6+3]=b.x-b.vx*3.2;pos[j*6+4]=1.25;pos[j*6+5]=b.z-b.vz*3.2;col[j*6]=1*k;col[j*6+1]=.85*k;col[j*6+2]=.45*k;col[j*6+3]=0;col[j*6+4]=0;col[j*6+5]=0;j++}
  geo.setDrawRange(0,j*2);if(j){geo.attributes.position.needsUpdate=true;geo.attributes.color.needsUpdate=true}}}})();
/* ---- 6) eventos con chispas y vapor ---- */
const MFL=new THREE.Sprite(new THREE.SpriteMaterial({map:SPT,color:0xffb050,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));MFL.visible=false;MFL.userData.dyn=1;scene.add(MFL);
let _g15=false,_lt15=0,_fx15t=0;
const VENTS=[[52.4,1.75,2.25],[49.3,2.25,2.0]];
function v15frame(){const now=performance.now(),dt=Math.min(.05,(now-(_lt15||now))/1000);_lt15=now;_fx15t+=dt;if(paused&&uiOpen)return;
 if(S.gen&&!_g15){FX15.spark(GEN.x+.2,1.3,GEN.z-.3,PERF?18:40,1.3);FX15.steam(GEN.x-.7,2.2,GEN.z+.25,6,[.25,.24,.22])}_g15=!!S.gen;
 if(S.gen&&Math.random()<dt*.6)FX15.steam(GEN.x-.7,2.25,GEN.z+.25,1,[.16,.15,.14]);
 if(S.x>40){for(const v of VENTS)if(Math.random()<dt*3)FX15.steam(v[0],v[1],v[2],1)}
 if(S.x>8.5&&S.x<14&&S.z<5&&Math.random()<dt*2)FX15.steam(rnd(9,13.5),.12,rnd(1,4.5),1,[.1,.12,.15]);
 for(const l of LAMPS){if(l.k<.12&&Math.random()<.08){const d=Math.abs(l.x-S.x)+Math.abs(l.z-S.z);if(d<10)FX15.spark(l.x,2.62,l.z,PERF?2:4,.5)}}
 if(S.alarm&&S.gateP<1&&Math.random()<dt*6)FX15.spark(18.1,.9+Math.random()*.5,35.85,PERF?2:3,.8);
 const b=typeof bossE=='function'?bossE():null;if(b&&b.chg>0&&Math.random()<.5)FX15.puff(b.x,b.z,1);
 MFL.visible=S.mf>0;if(MFL.visible){MFL.position.copy(mzl.position);MFL.scale.setScalar(.45+Math.random()*.35)}
 FX15.step(dt);MOTE.pts.visible=!!cfg.dust;if(cfg.dust)MOTE.step(_fx15t,dt);TRC.step();
{const fd=scene.fog&&scene.fog.density||.13,far=Math.min(26,Math.max(12,2.4/fd));if(Math.abs(cam.far-far)>.4){cam.far=far;cam.updateProjectionMatrix()}}
 MOONL.intensity=(typeof outF=='number'?outF:0)*.6*cfg.bright;MOONL.shadow.autoUpdate=!!cfg.shadows&&MOONL.intensity>.05}
const _v11f15=v11frame;v11frame=function(){_v11f15();try{v15frame()}catch(e){console.warn(e)}};
shadowPolicy();
