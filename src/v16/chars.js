/* ===================== v16: personajes orgánicos (humanos, prisioneros, cerdos) ===================== */
/* Cada personaje es UNA malla con piel (SkinnedMesh) indexada. Brazos y piernas son tubos continuos con pesos
   mezclados en codos y rodillas (se doblan sin cortes), perfiles suavizados con splines, cara con mandíbula,
   mentón, pómulos, cuencas, nariz y cejas con expresión, y oclusión ambiental falsa horneada en los colores. */
const CH16={seg:PERF?10:16,hs:PERF?12:18,ls:PERF?7:11,rs:PERF?14:26,lr:PERF?14:24};
const CLOTH16=(()=>{const[c,k]=cv(64);k.fillStyle='#d8d8d8';k.fillRect(0,0,64,64);for(let i=0;i<900;i++){const v=200+Math.random()*55|0;k.fillStyle='rgb('+v+','+v+','+v+')';k.fillRect(Math.random()*64,Math.random()*64,1,1+Math.random()*2)}
 k.strokeStyle='rgba(0,0,0,.05)';for(let y=0;y<64;y+=2){k.beginPath();k.moveTo(0,y);k.lineTo(64,y);k.stroke()}const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.repeat.set(3,3);return t})();
const CHM=new THREE.MeshStandardMaterial({vertexColors:true,map:CLOTH16,roughness:.8,metalness:.02});CHM.skinning=true;
const C16=h=>new THREE.Color(h);
const sm16=(a,b,x)=>{const t=Math.max(0,Math.min(1,(x-a)/(b-a)));return t*t*(3-2*t)};
function spl16(pts,n){if(!n||pts.length<4)return pts;const c=new THREE.SplineCurve(pts.map(p=>new THREE.Vector2(p[0],p[1])));return c.getSpacedPoints(n).map(v=>[Math.max(0,v.x),v.y])}
function lp16(pts,seg,ps,pl,n){return new THREE.LatheGeometry(spl16(pts,n).map(p=>new THREE.Vector2(Math.max(0,p[0]),p[1])),seg,ps==null?Math.PI:ps,pl||Math.PI*2)}
function seam16(g){const P=g.parameters.points.length,S=g.parameters.segments,N=g.attributes.normal.array,b=S*P*3;for(let j=0;j<P*3;j+=3){const x=N[j]+N[b+j],y=N[j+1]+N[b+j+1],z=N[j+2]+N[b+j+2],l=Math.hypot(x,y,z)||1;N[j]=N[b+j]=x/l;N[j+1]=N[b+j+1]=y/l;N[j+2]=N[b+j+2]=z/l}}
function disp16(g,f){const p=g.attributes.position,v=new THREE.Vector3();for(let i=0;i<p.count;i++){v.set(p.getX(i),p.getY(i),p.getZ(i));f(v);p.setXYZ(i,v.x,v.y,v.z)}g.computeVertexNormals();const q=g.parameters;if(q&&q.points&&Math.abs(q.phiLength-Math.PI*2)<1e-6)seam16(g);return g}
function skinW16(g,b0,b1,f){const p=g.attributes.position,n=p.count,SI=new Uint16Array(n*4),SW=new Float32Array(n*4);for(let i=0;i<n;i++){const t=f(p.getX(i),p.getY(i),p.getZ(i));SI[i*4]=b0;SI[i*4+1]=b1;SW[i*4]=1-t;SW[i*4+1]=t}g.setAttribute('skinIndex',new THREE.Uint16BufferAttribute(SI,4));g.setAttribute('skinWeight',new THREE.BufferAttribute(SW,4));return g}
function surfZ16(g,x0,y0){const p=g.attributes.position;let b=1e9,bz=0;for(let i=0;i<p.count;i++){const z=p.getZ(i);if(z<=0)continue;const dx=p.getX(i)-x0,dy=p.getY(i)-y0,d=dx*dx+dy*dy;if(d<b){b=d;bz=z}}return bz}
/* superficie de una sección elíptica (torso, chaleco): z frontal del anillo más cercano interpolado en x */
function surfE16(g,x0,y0){const p=g.attributes.position;let by=1e9;for(let i=0;i<p.count;i++){const d=Math.abs(p.getY(i)-y0);if(d<by)by=d}let zm=0,xm=0;for(let i=0;i<p.count;i++)if(Math.abs(Math.abs(p.getY(i)-y0)-by)<1e-4){zm=Math.max(zm,p.getZ(i));xm=Math.max(xm,Math.abs(p.getX(i)))}return xm>0?zm*Math.sqrt(Math.max(0,1-(x0/xm)**2)):zm}
function col16(geo,f){const p=geo.attributes.position,n=p.count,a=new Float32Array(n*3),c=new THREE.Color();for(let i=0;i<n;i++){const v=typeof f=='function'?f(p.getX(i),p.getY(i),p.getZ(i),c):c.set(f);if(v&&v!==c)c.copy(v);a[i*3]=c.r;a[i*3+1]=c.g;a[i*3+2]=c.b}geo.setAttribute('color',new THREE.BufferAttribute(a,3));return geo}
function sph16(r,ws,hs,x,y,z,sx,sy,sz){const g=new THREE.SphereGeometry(r,ws,hs);g.scale(sx||1,sy||1,sz||1);g.translate(x||0,y||0,z||0);return g}
function box16(w,h,d,x,y,z){return new THREE.BoxGeometry(w,h,d).translate(x||0,y||0,z||0)}
function cyl16(r1,r2,h,s,x,y,z){return new THREE.CylinderGeometry(r1,r2,h,s).translate(x||0,y||0,z||0)}
/* une piezas indexadas en una sola geometría con piel (pesos por pieza o por vértice) */
function merge16(parts){let nv=0,ni=0;const L=parts.map(([g,bi])=>{if(!g.attributes.normal)g.computeVertexNormals();if(!g.attributes.color)col16(g,0xffffff);const c=g.attributes.position.count,ix=g.index?g.index.array:null;nv+=c;ni+=ix?ix.length:c;return[g,bi,ix,c]});
 const P=new Float32Array(nv*3),N=new Float32Array(nv*3),U=new Float32Array(nv*2),C=new Float32Array(nv*3),SI=new Uint16Array(nv*4),SW=new Float32Array(nv*4),I=nv>65535?new Uint32Array(ni):new Uint16Array(ni);let v=0,k=0;
 for(const[g,bi,ix,c]of L){const A=g.attributes;P.set(A.position.array.subarray(0,c*3),v*3);N.set(A.normal.array.subarray(0,c*3),v*3);if(A.uv)U.set(A.uv.array.subarray(0,c*2),v*2);C.set(A.color.array.subarray(0,c*3),v*3);
  if(A.skinIndex){SI.set(A.skinIndex.array,v*4);SW.set(A.skinWeight.array,v*4)}else for(let i=0;i<c;i++){SI[(v+i)*4]=bi;SW[(v+i)*4]=1}
  if(ix)for(let i=0;i<ix.length;i++)I[k++]=ix[i]+v;else for(let i=0;i<c;i++)I[k++]=v+i;v+=c}
 /* oclusión falsa: lo que mira hacia abajo y lo que está cerca del suelo se oscurece un poco */
 for(let i=0;i<nv;i++){const f=(.72+.28*(N[i*3+1]*.5+.5))*(.86+.14*Math.min(1,Math.max(0,P[i*3+1]/1.7)));C[i*3]*=f;C[i*3+1]*=f;C[i*3+2]*=f}
 const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(P,3));geo.setAttribute('normal',new THREE.BufferAttribute(N,3));geo.setAttribute('uv',new THREE.BufferAttribute(U,2));geo.setAttribute('color',new THREE.BufferAttribute(C,3));
 geo.setAttribute('skinIndex',new THREE.Uint16BufferAttribute(SI,4));geo.setAttribute('skinWeight',new THREE.BufferAttribute(SW,4));geo.setIndex(new THREE.BufferAttribute(I,1));return geo}
/* mano de 5 dedos (humanos) o pezuña partida (cerdos); en el espacio local del antebrazo */
function hand16(side,pig,skin){const G=[],s=CH16.ls;if(pig){const hv=lp16([[0,-.47],[.03,-.46],[.045,-.42],[.05,-.37],[.045,-.33],[0,-.32]],s);col16(hv,skin);G.push(hv);
  for(const t of[-1,1]){const toe=lp16([[0,-.53],[.012,-.52],[.022,-.49],[.025,-.46],[0,-.455]],s);toe.scale(1,1,1.2);toe.translate(t*.018,0,.006);col16(toe,0x2a1810);G.push(toe)}return G}
 const fs=PERF?4:6,palm=sph16(.034,PERF?6:9,PERF?5:7,0,-.372,.004,.95,1.2,.42);col16(palm,skin);G.push(palm);
 for(let f=0;f<4;f++){const fx=-.022+f*.0147,fl=f==0||f==3?.04:.048;const a=cyl16(.0074,.0068,fl*.55,fs,0,-fl*.27,0);a.rotateX(.25);a.translate(fx,-.404,.008);const b=lp16([[0,-fl*.53],[.0045,-fl*.51],[.0064,-fl*.42],[.0068,0],[0,.003]],fs,0);b.rotateX(.65);b.translate(fx,-.404-fl*.5,.018);col16(a,skin);col16(b,skin);G.push(a,b)}
 const th=lp16([[0,-.044],[.005,-.042],[.0075,-.034],[.0082,0],[0,.003]],fs,0);th.rotateZ(side*.8);th.rotateX(.4);th.translate(side*.032,-.352,.014);col16(th,skin);G.push(th);return G}
/* bota o pie (local de la espinilla) */
function boot16(colB,bare,skin){const sh=new THREE.Shape();sh.moveTo(-.06,0);sh.lineTo(.12,0);sh.quadraticCurveTo(.15,.0,.15,.035);sh.quadraticCurveTo(.14,.065,.08,.07);sh.lineTo(.03,.09);sh.lineTo(-.045,.09);sh.quadraticCurveTo(-.065,.06,-.06,0);
 const g=new THREE.ExtrudeGeometry(sh,{depth:.1,bevelEnabled:!PERF,bevelThickness:.014,bevelSize:.012,bevelSegments:2,curveSegments:5});g.translate(0,0,-.05);g.rotateY(-Math.PI/2);g.translate(0,-.405,.0);
 col16(g,(x,y,z,c)=>bare?c.set(skin):(y<-.395?c.set(0x111111):c.set(colB)));return g}
/* cabeza humana en local de la cabeza: mandíbula, mentón, pómulos, cuencas, nariz, cejas con expresión */
function head16(o){const G=[],s=CH16.hs,sk=C16(o.skin),dk=sk.clone().multiplyScalar(.72);
 const h=lp16([[0,-.135],[.05,-.132],[.085,-.112],[.112,-.07],[.13,-.02],[.138,.03],[.142,.07],[.136,.12],[.114,.168],[.07,.205],[0,.219]],s,null,null,CH16.rs);h.scale(.88,1,1);
 disp16(h,v=>{const y=v.y,fr=v.z>0,ax=Math.abs(v.x);
  if(y<.01){const k=Math.min(1,(.01-y)/.145);v.x*=1-.2*k*k;if(!fr)v.z*=1-.2*k}
  if(fr){if(y<-.07)v.z+=.014*Math.max(0,1-ax/.06)*sm16(-.07,-.11,y)*(1-sm16(-.124,-.136,y));
   v.z+=.011*Math.max(0,1-Math.abs(y-.072)/.024)*Math.max(0,1-ax/.12);
   const ex=Math.abs(ax-.047);if(ex<.036&&y>-.006&&y<.064)v.z-=.013*(1-ex/.036)*Math.max(0,1-Math.abs(y-.028)/.034);
   if(ax>.06&&y>-.05&&y<.03)v.x*=1+.04*Math.max(0,1-Math.abs(y+.01)/.04)}
  else if(y>-.02)v.z*=1.06});
 const cheek=C16(0xc07a70);
 col16(h,(x,y,z,c)=>{c.copy(sk);const ax=Math.abs(x);if(z>.06&&y>-.004&&y<.06&&ax>.02&&ax<.085)c.multiplyScalar(.86);if(z>.07&&y>-.05&&y<.0&&ax>.045&&ax<.09)c.lerp(cheek,.14);if(z>.09&&y>-.072&&y<-.05&&ax<.03)c.lerp(C16(0x8a4a48),.25);if(o.stub&&y<-.035&&z>-.02)c.lerp(C16(0x2a2018),.42);if(o.dirt)c.lerp(C16(0x4a3a2a),Math.max(0,Math.sin(x*40+y*30))*.25);return c});G.push(h);
 const nz=surfZ16(h,0,.0),ns=new THREE.Shape();ns.moveTo(0,.055);ns.lineTo(.03,-.004);ns.quadraticCurveTo(.032,-.02,.018,-.022);ns.lineTo(0,-.024);ns.lineTo(0,.055);
 const nose=new THREE.ExtrudeGeometry(ns,{depth:.024,bevelEnabled:!PERF,bevelThickness:.006,bevelSize:.005,bevelSegments:2,curveSegments:4});nose.translate(0,0,-.012);nose.rotateY(-Math.PI/2);nose.translate(0,-.012,nz-.022);col16(nose,(x,y,z,c)=>c.copy(sk).lerp(dk,y<-.02?.5:.12));G.push(nose);
 const ang=o.sclera?-.24:.2,bz=surfZ16(h,.047,.072);for(const sd of[-1,1]){const b=box16(.054,.013,.02,0,0,0);b.rotateZ(sd*ang);b.translate(sd*.047,.074,bz-.004);col16(b,o.hair||0x2a2018);G.push(b)}
 const mz=surfZ16(h,0,-.06),mouth=box16(.052,.008,.012,0,-.061,mz-.002);col16(mouth,0x3a1410);G.push(mouth);
 for(const sd of[-1,1]){const e=sph16(.04,7,6,sd*.116,.005,-.008,.35,1,.65);col16(e,dk.clone().lerp(sk,.5));G.push(e)}
 if(o.hair){const hr=lp16([[0,.05],[.135,.05],[.148,.1],[.13,.17],[.08,.215],[0,.228]],s,0,Math.PI*2,PERF?0:12);hr.scale(.91,1,1.03);hr.translate(0,.004,-.008);
  disp16(hr,v=>{const f=Math.max(0,v.z)/(Math.hypot(v.x,v.z)||1);if(v.y<.125)v.y+=(.125-v.y)*f*f*.85;if(o.messy&&v.y<.07)v.y-=Math.random()*.03});col16(hr,o.hair);G.push(hr)}
 if(o.capH){const cr=lp16([[0,.1],[.15,.1],[.152,.14],[.13,.19],[0,.205]],s);cr.scale(.95,1,1.04);cr.translate(0,.01,-.005);col16(cr,o.capH);G.push(cr);const br=box16(.19,.012,.1,0,.105,.14);col16(br,C16(o.capH).multiplyScalar(.7));G.push(br)}
 if(o.helmet){const hm=lp16([[0,.06],[.155,.06],[.165,.1],[.15,.17],[.09,.225],[0,.24]],s);col16(hm,o.helmet);G.push(hm)}
 const ez=surfZ16(h,.047,.028),eyes=[];for(const sd of[-1,1])eyes.push(sph16(.016,7,5,sd*.047,.028,ez+.002));
 if(o.sclera){for(const sd of[-1,1]){const w=sph16(.018,7,5,sd*.047,.028,ez-.002);col16(w,0xe8e4d8);G.push(w);const pu=sph16(.008,6,4,sd*.047,.028,ez+.013);col16(pu,0x1a1008);G.push(pu)}}
 return{G,eyes:o.sclera?null:eyes}}
/* cabeza de cerdo en local de la cabeza: papada, frente inclinada, hocico con fosas, orejas con grosor */
function pighead16(o){const G=[],s=CH16.hs,sk=C16(o.skin),dk=sk.clone().multiplyScalar(.78);
 const h=lp16([[0,-.15],[.07,-.147],[.118,-.122],[.152,-.07],[.167,-.01],[.168,.04],[.16,.095],[.135,.15],[.085,.193],[0,.206]],s,null,null,CH16.rs);h.scale(1.02,1,1.05);
 disp16(h,v=>{const y=v.y;if(y<-.02){const k=Math.min(1,(-.02-y)/.13);v.x*=1+.07*Math.sin(k*Math.PI)}if(v.z>0&&y>.06)v.z*=1-.07*sm16(.06,.17,y);if(v.z<0&&y<.02)v.z*=1-.08*sm16(.02,-.12,y)});
 col16(h,(x,y,z,c)=>{c.copy(sk);if(y<-.08)c.multiplyScalar(.9);if(z>.1&&y>0&&y<.075&&Math.abs(Math.abs(x)-.062)<.034)c.multiplyScalar(.88);return c});G.push(h);
 const snz=surfZ16(h,0,-.045),sn=lp16([[0,-.03],[.08,-.03],[.086,0],[.082,.04],[.07,.058],[0,.06]],s);sn.rotateX(Math.PI/2);sn.scale(1.12,.92,1.45);sn.translate(0,-.045,snz-.035);
 const fz=snz-.035+.06*1.45;col16(sn,(x,y,z,c)=>{c.copy(sk).lerp(C16(0xff9aa8),.35);if(z>fz-.012&&Math.abs(y+.045)<.03&&Math.abs(Math.abs(x)-.03)<.016)c.set(0x3a1418);return c});G.push(sn);
 for(const sd of[-1,1]){const es=new THREE.Shape();es.moveTo(-.055,0);es.quadraticCurveTo(0,.16,.055,0);es.lineTo(-.055,0);const ear=new THREE.ExtrudeGeometry(es,{depth:.01,bevelEnabled:!PERF,bevelThickness:.004,bevelSize:.004,bevelSegments:1,curveSegments:6});ear.translate(0,0,-.005);ear.rotateX(-.35);ear.rotateZ(-sd*.75);ear.translate(sd*.115,.145,.0);col16(ear,(x,y,z,c)=>c.copy(sk).lerp(C16(0xb85a68),.3));G.push(ear)}
 const angry=o.glasses||o.red,ang=angry?.26:-.14,bz=surfZ16(h,.062,.072);for(const sd of[-1,1]){const b=box16(.07,.016,.024,0,0,0);b.rotateZ(sd*ang);b.translate(sd*.062,.074,bz-.004);col16(b,dk);G.push(b)}
 const mz=surfZ16(h,0,-.105),mouth=box16(.09,.01,.012,0,-.106,mz-.003);col16(mouth,0x4a1a1c);G.push(mouth);
 const ez=surfZ16(h,.062,.035),eyes=[];for(const sd of[-1,1])eyes.push(sph16(.019,7,5,sd*.062,.035,ez+.001));
 if(o.glasses){const gl=box16(.17,.038,.014,0,.035,ez+.014);col16(gl,0x050505);G.push(gl);for(const sd of[-1,1]){const br2=box16(.01,.01,.13,sd*.088,.04,ez-.05);col16(br2,0x050505);G.push(br2)}}
 if(o.capH){const cr=lp16([[0,.12],[.17,.12],[.172,.16],[.15,.21],[0,.225]],s);col16(cr,o.capH);G.push(cr);const br=box16(.22,.014,.11,0,.125,.15);col16(br,C16(o.capH).multiplyScalar(.7));G.push(br)}
 return{G,eyes:o.glasses?null:eyes,small:!o.red}}
/* ---- constructor principal ---- */
function person16(col,eye,o){o=o||{};const pig=eye===0x111111||o.pig,pris=eye===0xddddff,w=o.w||'',s=CH16.seg,ls=CH16.ls,rs=CH16.rs,guard=(w=='pistola'||w=='escopeta')&&!o.suit,butch=w=='mazo'||w=='cuchillo'||w=='navaja',suit=o.suit;
 const g=new THREE.Group(),body=new THREE.Group();g.add(body);g.body=body;const head=new THREE.Group();head.position.y=1.55;body.add(head);g.head=head;
 const mk=(px,py,pz)=>{const b=new THREE.Group();b.position.set(px,py,pz);return b};
 g.aL=mk(-.29,1.3,0);g.aR=mk(.29,1.3,0);body.add(g.aL,g.aR);g.aLf=mk(0,-.32,0);g.aRf=mk(0,-.32,0);g.aL.add(g.aLf);g.aR.add(g.aRf);
 g.lL=mk(-.1,.72,0);g.lR=mk(.1,.72,0);g.add(g.lL,g.lR);g.lLs=mk(0,-.36,0);g.lRs=mk(0,-.36,0);g.lL.add(g.lLs);g.lR.add(g.lRs);
 const skin=C16(o.skin||(pig?0xe8a0a8:0xd9bda3));let shirt=C16(col),pants=C16(o.pants||0x2a2a30),boots=C16(0x1c1612),sleeveLong=true;
 if(pris){shirt=C16(0xdc6b1e);pants=shirt;boots=C16(0x2a2a2e)}   /* overol naranja de preso con rayas oscuras y zapatos (antes beige, igual que la piel: parecían desnudos) */
 if(butch){shirt=C16(w=='mazo'?0x5a5048:0x6a6a6a);boots=C16(0xd8d4c0);sleeveLong=w!='mazo'}
 if(w=='basic'){sleeveLong=false;shirt=C16(0xcfc6b2)}
 if(suit){shirt=C16(0x141418);pants=C16(0x141418);boots=C16(0x080808)}
 if(guard){shirt=C16(0x2a3446);pants=C16(0x22262e)}
 if(pig&&!suit&&!o.boss){shirt=C16(o.sleeve?0xe8a0a8:0x2a4a7a);pants=C16(o.pants||0x2a4a7a);sleeveLong=false}
 if(o.boss){shirt=C16(0x2a3a5a);pants=C16(0x3a1010)}
 if(!suit&&!o.boss&&!pris&&!(pig&&!o.pig)){const v=.9+Math.random()*.2;shirt.multiplyScalar(v);pants.multiplyScalar(.92+Math.random()*.16)}
 const stripe=(y,c)=>{if(pris&&((y*16)|0)%2==0)return c.copy(shirt).multiplyScalar(.62);return c.copy(shirt)};
 const P=[];const add=(geo,bi)=>{P.push([geo,bi])};
 const OFF=[[0,0,0],[0,1.55,0],[-.29,1.3,0],[-.29,.98,0],[.29,1.3,0],[.29,.98,0],[-.1,.72,0],[-.1,.36,0],[.1,.72,0],[.1,.36,0]];
 const B=(geo,bi)=>{const o2=OFF[bi];geo.translate(o2[0],o2[1],o2[2]);add(geo,bi)};
 /* torso: pecho, omóplatos, hombros cuadrados y barriga en cerdos y en el capataz */
 const tw=pris?.92:pig?1.12:1,tzs=pig?.72:.62,fat=pig||o.boss;
 const torD=v=>{const y=v.y;if(v.z>0){v.z*=1+.1*sm16(1.0,1.16,y)*(1-sm16(1.3,1.43,y));if(fat)v.z+=.04*Math.max(0,1-Math.abs(y-.97)/.17)*Math.max(0,1-Math.abs(v.x)/(.27*tw))}else v.z*=1+.07*sm16(1.08,1.24,y)*(1-sm16(1.33,1.43,y));if(y>1.3)v.x*=1+.1*sm16(1.3,1.42,y)};
 const tor=lp16([[0,.66],[.165,.665],[.19,.72],[.198,.8],[.186,.9],[.18,.98],[.198,1.08],[.226,1.2],[.236,1.28],[.215,1.36],[.13,1.42],[.06,1.45],[0,1.46]],s,null,null,rs);tor.scale(tw,1,tzs);disp16(tor,torD);
 col16(tor,(x,y,z,c)=>{if(y<.86)return c.copy(pants);if(y<.9&&!pris)return c.set(suit?0x080808:0x2a1a10);if(!sleeveLong&&w=='basic'&&y>1.25&&Math.abs(x)<.12&&z>0)return c.copy(skin);if(pig&&!suit&&!o.boss&&y>1.25)return c.copy(skin);stripe(y,c);if(y>.9&&y<.97)c.multiplyScalar(.9);if(o.dirt||pris)c.lerp(C16(0x3a2a1a),Math.max(0,Math.sin(x*23+y*17)*Math.cos(z*19))*.35);return c});B(tor,0);
 const nk=lp16([[0,1.38],[.06,1.38],[.057,1.45],[.062,1.52],[0,1.53]],s);col16(nk,skin);B(nk,0);
 if(!pris&&!suit){const belt=new THREE.TorusGeometry(.19,.018,PERF?4:6,s);belt.rotateX(Math.PI/2);belt.scale(tw,1,tzs+.04);belt.translate(0,.875,0);disp16(belt,torD);col16(belt,0x241810);B(belt,0);const bkz=surfE16(belt,0,.875);const bk=box16(.05,.035,.012,0,.875,bkz+.002);col16(bk,0xb09a50);B(bk,0)}
 let apZ=0;
 if(butch||(pig&&!suit&&!o.boss)){const ap=lp16([[.205,.72],[.2,.9],[.19,1.0],[.205,1.1],[.235,1.22],[.24,1.3]],s,-Math.PI*.36,Math.PI*.72,PERF?0:14);ap.scale(tw,1,tzs+.05);disp16(ap,torD);apZ=surfZ16(ap,.07,1.2);
  const sd16=Math.random()*99;col16(ap,(x,y,z,c)=>{c.set(pig?0xd8d0c0:0xe0dccc);const h=(a,b2)=>{const v=Math.sin(a*127.1+b2*311.7+sd16)*43758.5453;return v-Math.floor(v)},cx=Math.floor(x*14),cy=Math.floor(y*9),cz=Math.floor(z*14),r=h(cx+cz*3,cy);if(r>.62||(y<.85&&h(cx,cz)>.45)||(h(cx+cz,7)>.8&&y<1.1))c.lerp(C16(0x6a0806),.55+r*.35);return c});B(ap,0);
  for(const sd of[-1,1]){const pts=[];for(let i=0;i<=6;i++){const y=1.25+i*.03,x=sd*tw*(.1-(y-1.24)*.2);pts.push(new THREE.Vector3(x,y,surfE16(tor,x,y)+.009))}const st=new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts),8,.011,4,false);col16(st,pig?0xd0c8b8:0xd8d4c4);B(st,0)}}
 if(guard){const vest=lp16([[.2,.92],[.19,1.0],[.205,1.1],[.235,1.22],[.24,1.31]],s,null,null,PERF?0:12);vest.scale(1.04,1,.68);disp16(vest,torD);col16(vest,(x,y,z,c)=>c.set(0x111317).multiplyScalar(.9+.2*((Math.floor(y*24)&1))));B(vest,0);const bd=box16(.05,.06,.01,.09,1.2,surfE16(vest,.09,1.2)+.003);col16(bd,0xc8a040);B(bd,0);const hs=box16(.06,.1,.05,.21,.82,.05);col16(hs,0x111111);B(hs,0)}
 if(suit){const shirtV=lp16([[.16,1.1],[.2,1.22],[.21,1.3],[.13,1.4]],s,-.32,.64);shirtV.scale(1.12,1,tzs+.04);disp16(shirtV,torD);col16(shirtV,0xe8e8e8);B(shirtV,0);
  let tz=0;for(let y=1.16;y<=1.38;y+=.04)tz=Math.max(tz,surfZ16(shirtV,0,y));
  const tie=new THREE.Shape();tie.moveTo(-.02,0);tie.lineTo(.02,0);tie.lineTo(.03,-.2);tie.lineTo(0,-.24);tie.lineTo(-.03,-.2);tie.lineTo(-.02,0);const tg=new THREE.ExtrudeGeometry(tie,{depth:.01,bevelEnabled:false});tg.translate(0,1.38,tz+.002);col16(tg,0x9a0c0c);B(tg,0);
  for(const sd of[-1,1]){const lap=new THREE.Shape();lap.moveTo(0,0);lap.lineTo(sd*.07,-.02);lap.lineTo(sd*.03,-.25);lap.lineTo(0,-.2);lap.lineTo(0,0);const lg=new THREE.ExtrudeGeometry(lap,{depth:.008,bevelEnabled:false});lg.translate(sd*.035,1.4,tz-.002);col16(lg,0x0a0a0c);B(lg,0)}}
 if(pris){const n=box16(.1,.055,.008,.085,1.2,surfE16(tor,.085,1.2)+.003);col16(n,0xe8e2cc);B(n,0);const n2=box16(.06,.012,.009,.085,1.2,surfE16(tor,.085,1.2)+.004);col16(n2,0x2a2018);B(n2,0)}   /* parche con el número del preso */
 /* cabeza */
 let H;if(pig)H=pighead16({skin:skin.getHex(),glasses:suit,capH:o.boss?0x1a1a1a:(o.cap||null),red:o.boss});
 else{const hair=pris?0x4a3a2a:w=='mazo'?null:[0x1a120c,0x2a1a10,0x3a3028,0x0c0c0c,0x6a5a4a][Math.random()*5|0];H=head16({skin:skin.getHex(),hair:guard?null:hair,messy:pris,capH:guard?0x1c2638:(w=='club'&&Math.random()<.5?0x3a2a1a:null),stub:!pris&&Math.random()<.6,dirt:pris,sclera:pris})}
 H.G.forEach(geo=>B(geo,1));
 /* brazos: un solo tubo del hombro a la muñeca, con el codo repartido entre los dos huesos */
 const sleeve=sleeveLong||guard||suit;
 for(const sd of[-1,1]){const bu=sd<0?2:4,bf=sd<0?3:5;
  const dl=sph16(.074,s,PERF?6:9,sd*-.008,.004,0,.92,.9,.88);col16(dl,sleeve?shirt:(pig?skin:shirt));B(dl,bu);
  const arm=lp16([[0,-.645],[.036,-.64],[.04,-.6],[.046,-.54],[.054,-.46],[.057,-.4],[.053,-.35],[.05,-.31],[.055,-.26],[.063,-.19],[.069,-.11],[.073,-.04],[.07,.01],[.055,.05],[0,.075]],ls,null,null,CH16.lr);arm.scale(1,1,.92);
  col16(arm,(x,y,z,c)=>{if(sleeve){if(y>-.52){stripe(y,c);if(suit&&y<-.49)c.set(0xe8e8e8);else if(y<-.505)c.multiplyScalar(.78);return c}return c.copy(skin)}if(!pig&&y>-.12){stripe(y,c);if(y<-.105)c.multiplyScalar(.78);return c}return c.copy(skin)});
  skinW16(arm,bu,bf,(x,y)=>sm16(-.27,-.37,y));B(arm,bu);
  if(pris){const sh=new THREE.TorusGeometry(.05,.012,4,ls);sh.rotateX(Math.PI/2);sh.translate(0,-.28,0);col16(sh,0x6a6660);B(sh,bf)}
  hand16(sd,pig,skin.getHex()).forEach(geo=>B(geo,bf))}
 /* piernas: muslo y pantorrilla continuos, rodilla repartida */
 for(const sd of[-1,1]){const bu=sd<0?6:8,bs=sd<0?7:9;
  const leg=lp16([[0,-.735],[.045,-.73],[.048,-.68],[.053,-.62],[.063,-.55],[.067,-.5],[.062,-.43],[.059,-.38],[.063,-.33],[.073,-.26],[.083,-.17],[.091,-.08],[.095,-.01],[.092,.03],[.07,.06],[0,.075]],ls,null,null,CH16.lr);leg.scale(1,1,.95);
  col16(leg,(x,y,z,c)=>{if(boots&&y<-.56&&(butch||guard||suit))return c.copy(boots);c.copy(pants);if(y>-.4&&y<-.32&&z>0)c.multiplyScalar(.92);return c});
  skinW16(leg,bu,bs,(x,y)=>sm16(-.31,-.41,y));B(leg,bu);
  if(pris){const sh=new THREE.TorusGeometry(.056,.012,4,ls);sh.rotateX(Math.PI/2);sh.translate(0,-.33,0);col16(sh,0x6a6660);B(sh,bs)}
  if(pig&&!suit){const hv=lp16([[0,-.44],[.05,-.43],[.062,-.39],[.06,-.36],[0,-.355]],ls);hv.scale(1,1,1.25);hv.translate(0,0,.02);col16(hv,0x2a1810);B(hv,bs)}
  else B(boot16(boots||skin,!boots,skin.getHex()),bs)}
 /* malla con piel */
 const bones=[body,head,g.aL,g.aLf,g.aR,g.aRf,g.lL,g.lLs,g.lR,g.lRs];const geo=merge16(P);geo.computeBoundingSphere();geo.boundingSphere.radius+=.45;
 g.updateMatrixWorld(true);const sm=new THREE.SkinnedMesh(geo,CHM);g.add(sm);sm.bind(new THREE.Skeleton(bones));g.sk15=sm;sm.castShadow=!!cfg.shadows;sm.receiveShadow=!!cfg.shadows;
 if(H.eyes){const em=new THREE.Mesh(mergeGeos(H.eyes),pig&&!o.boss&&!o.red?new THREE.MeshBasicMaterial({color:0x140808}):EYEM);head.add(em);g.eyes=em}
 if(pig&&!suit&&!o.boss){const[c2,k2]=cv(64,32);k2.fillStyle='#7a0a08';k2.font='bold 26px Arial';k2.textAlign='center';k2.fillText('47',32,26);const t47=new THREE.CanvasTexture(c2);const pl=new THREE.Mesh(new THREE.PlaneGeometry(.12,.06),new THREE.MeshBasicMaterial({map:t47,transparent:true,depthWrite:false}));pl.position.set(.07,1.2,(apZ||.183)+.004);body.add(pl)}
 if(w&&w!='basic')g.aRf.add(wpn(w));g.ph=Math.random()*6;g.rotation.order='YXZ';g.userData.dyn=1;g.pigHead=pig;scene.add(g);return g}
