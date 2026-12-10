/* ===================== v18: mapa ampliado (gerencia, ático y sótano grande) ===================== */
const W18=/*W18DATA*/null;
const V18={g:new THREE.Group(),a:new THREE.Group(),b:new THREE.Group(),bk:{},surf:new Map(),lamps:{g:[],a:[],b:[]},cur:null};
['g','a','b'].forEach(k=>{V18[k].userData.dyn=1;V18[k].visible=false;scene.add(V18[k])});
function put18(r,m,g){(V18.bk[r+'|'+m]||(V18.bk[r+'|'+m]=[])).push(g)}
function reg18(x,z){return x>69&&x<101?'g':(x>W18.AX-2&&x<W18.AX+32)?'a':(x>39&&x<57&&z>15.2)?'b':''}
/* UV en coordenadas del mundo según la normal (texturas continuas entre tramos) */
function wuv18(g,s){s=s||3;if(g.index)g=g.toNonIndexed();const p=g.attributes.position,n=g.attributes.normal,uv=g.attributes.uv;for(let i=0;i<p.count;i++){const ax=Math.abs(n.getX(i)),ay=Math.abs(n.getY(i));if(ay>.5)uv.setXY(i,p.getX(i)/s,-p.getZ(i)/s);else if(ax>.5)uv.setXY(i,p.getZ(i)/s,p.getY(i)/s);else uv.setXY(i,p.getX(i)/s,p.getY(i)/s)}uv.needsUpdate=true;return g}
const MW18={
 g:new THREE.MeshStandardMaterial({map:toTex(wallpaper18()),roughness:.9}),
 a:new THREE.MeshStandardMaterial({map:toTex(planks18(true)),roughness:.92}),
 b:WALLM[0],b2:WALLM[1],
 fg:new THREE.MeshStandardMaterial({map:toTex(parquet18()),roughness:.55,metalness:.05}),
 cg:new THREE.MeshStandardMaterial({map:toTex(ceilTile18()),roughness:1}),
 tl:new THREE.MeshStandardMaterial({map:toTex(tiles18()),roughness:.35}),
 tb:new THREE.MeshStandardMaterial({map:toTex(tiles18('#b8c4c0')),roughness:.3}),
 fa:new THREE.MeshStandardMaterial({map:toTex(planks18(false)),roughness:.9}),
 ra:new THREE.MeshStandardMaterial({map:toTex(planks18(true)),roughness:.95,side:THREE.DoubleSide}),
 pit:new THREE.MeshStandardMaterial({color:0x1a1614,roughness:1,side:THREE.DoubleSide}),
 black:new THREE.MeshBasicMaterial({color:0x000000})};
MW18.a.map.rotation=Math.PI/2;
function wall18(r,w,mat,lo){const rc=[w[0],w[1],w[2],w[3]];if(lo)rc.push('L');walls.push(rc);LEVEL.walls.push(rc);V18.surf.set(rc,3);if(lo){const g=new THREE.BoxGeometry(w[2],1.95,w[3]).translate(w[0]+w[2]/2,2.025,w[1]+w[3]/2);put18(r,mat||r,wuv18(g));return rc}
 const g=new THREE.BoxGeometry(w[2],3,w[3]).translate(w[0]+w[2]/2,1.5,w[1]+w[3]/2);put18(r,mat||r,wuv18(g));return rc}
function plane18(r,mat,x0,z0,x1,z1,y,down,s){const g=new THREE.PlaneGeometry(x1-x0,z1-z0).rotateX(down?Math.PI/2:-Math.PI/2).translate((x0+x1)/2,y,(z0+z1)/2);put18(r,mat,wuv18(g,s||2))}
function vplane18(r,mat,x0,z0,x1,z1,y0,y1){const L=Math.hypot(x1-x0,z1-z0),g=new THREE.PlaneGeometry(L,y1-y0);g.rotateY(Math.atan2(-(z1-z0),x1-x0));g.translate((x0+x1)/2,(y0+y1)/2,(z0+z1)/2);put18(r,mat,wuv18(g,2))}
function solid18(r,f){const rc=[f[1],f[2],f[3],f[4]];walls.push(rc);V18.surf.set(rc,f[5]>0?f[5]:3);return rc}
/* muebles base del juego: alturas para que los objetos caigan encima */
(function(){const near=(a,b)=>Math.abs(a-b)<.06;for(const w of walls){const cx=w[0]+w[2]/2,cz=w[1]+w[3]/2;
 if(TABLE.some(t=>near(t[0],cx)&&near(t[1],cz)))V18.surf.set(w,.89);else if(CRATE.some(c=>near(c[0],cx)&&near(c[1],cz)))V18.surf.set(w,1.0);else if(BAR.some(b=>near(b[0],cx)&&near(b[1],cz)))V18.surf.set(w,.92);else if(CONVS.some(c=>near(c[0],cx)&&near(c[1],cz)))V18.surf.set(w,.78);else if(near(GEN.x,cx)&&near(GEN.z,cz))V18.surf.set(w,1.5)}})();
/* ---------- gerencia ---------- */
W18.GW.forEach(w=>wall18('g',w,'g'));
{const H=W18.GHOLE;plane18('g','fg',70,H[1]+H[3],100,20,0);plane18('g','fg',H[0]+H[2],0,100,H[1]+H[3],0);
 plane18('g','tl',87,8.5,99.5,13,.003,0,1);plane18('g','tb',78.5,8.5,83.5,13,.003,0,1);
 /* plafón con el hueco de la trampilla del archivo */const hx0=76,hx1=77.2,hz0=10.3,hz1=11.5;plane18('g','cg',70,0,100,hz0,3,1,1.2);plane18('g','cg',70,hz1,100,20,3,1,1.2);plane18('g','cg',70,hz0,hx0,hz1,3,1,1.2);plane18('g','cg',hx1,hz0,100,hz1,3,1,1.2);
 for(const[x0,z0,x1,z1]of[[hx0,hz0,hx1,hz0],[hx1,hz0,hx1,hz1],[hx1,hz1,hx0,hz1],[hx0,hz1,hx0,hz0]])vplane18('g','pit',x0,z0,x1,z1,3,4.2);plane18('g','black',hx0,hz0,hx1,hz1,4.2,1);
 /* pozo de la escalera */for(const[x0,z0,x1,z1]of[[H[0],H[1],H[0]+H[2],H[1]],[H[0]+H[2],H[1],H[0]+H[2],H[1]+H[3]],[H[0]+H[2],H[1]+H[3],H[0],H[1]+H[3]],[H[0],H[1]+H[3],H[0],H[1]]])vplane18('g','pit',x0,z0,x1,z1,-3.2,0);plane18('g','black',H[0],H[1],H[0]+H[2],H[1]+H[3],-3.2);
 const n=12;for(let i=0;i<n;i++){const z=H[1]+H[3]-(i+.5)*H[3]/n,top=-(i+1)*.27;const g=new THREE.BoxGeometry(H[2]-.1,.08,H[3]/n+.02).translate(H[0]+H[2]/2,top-.04,z);put18('g','wood',col16(g,0x3a2414))}
 const rail=[];for(let i=0;i<=6;i++){const z=H[1]+.05+i*(H[3]-.1)/6;rail.push(new THREE.CylinderGeometry(.025,.025,1,6).translate(H[0]+H[2],.5,z))}rail.push(new THREE.BoxGeometry(.07,.05,H[3]).translate(H[0]+H[2],1.02,H[1]+H[3]/2));rail.forEach(g=>put18('g','wood',col16(g,0x2a1408)));
 const rc=[H[0],H[1],H[2],H[3]];walls.push(rc);LEVEL.walls.push(rc);V18.surf.set(rc,3)}
W18.GF.forEach(f=>{furn18(f,(m,g)=>put18('g',m,g));solid18('g',f)});
/* marcos de puertas */
function doorFrame18(r,d,col,mat){const X=d[2]>d[3],w=X?d[2]:d[3],th=X?d[3]:d[2],cx=d[0]+d[2]/2,cz=d[1]+d[3]/2;const G=[];
 G.push(X?new THREE.BoxGeometry(w,.8,th).translate(cx,2.6,cz):new THREE.BoxGeometry(th,.8,w).translate(cx,2.6,cz));put18(r,mat||r,wuv18(G.pop()));
 const tr=[];if(X){for(const s of[-1,1])tr.push(new THREE.BoxGeometry(.09,2.2,th+.08).translate(cx+s*(w/2-.045),1.1,cz));tr.push(new THREE.BoxGeometry(w,.1,th+.08).translate(cx,2.2,cz))}
 else{for(const s of[-1,1])tr.push(new THREE.BoxGeometry(th+.08,2.2,.09).translate(cx,1.1,cz+s*(w/2-.045)));tr.push(new THREE.BoxGeometry(th+.08,.1,w).translate(cx,2.2,cz))}tr.forEach(g=>put18(r,'wood',col16(g,col)))}
W18.GDOORS.forEach(d=>doorFrame18('g',d,0x2a1408));doorFrame18('g',W18.LABDOOR,0x8a8a8a);
/* cuadros */
W18.PAINT.forEach(p=>{const[x,z,f,k]=p,ang={s:0,n:Math.PI,e:Math.PI/2,w:-Math.PI/2}[f];const pm=new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(painting18(k)),roughness:.7});const m=new THREE.Mesh(new THREE.PlaneGeometry(.8,1),pm);m.position.set(x,1.75,z+(f=='s'?.012:f=='n'?-.012:0));m.rotation.y=ang;V18.g.add(m);
 const fr=[new THREE.BoxGeometry(.94,.07,.04).translate(0,.535,0),new THREE.BoxGeometry(.94,.07,.04).translate(0,-.535,0),new THREE.BoxGeometry(.07,1.14,.04).translate(.47,0,0),new THREE.BoxGeometry(.07,1.14,.04).translate(-.47,0,0)];fr.forEach(g=>{g.rotateY(ang);g.translate(x,1.75,z+(f=='s'?.02:-.02));put18('g','metal',col16(g,0xb08a3a))})});
/* alfombras */
[[83.2,2.4,4.4,1.9,'#5a1410'],[92.2,3.4,6.2,1.4,'#1a2a4a'],[95.2,17.2,3.6,2.0,'#4a1a10'],[71.4,6.0,27.6,1.5,'#3a0e0a']].forEach(r=>{const m=new THREE.Mesh(new THREE.PlaneGeometry(r[2],r[3]).rotateX(-Math.PI/2),new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(rug18(r[4])),roughness:1,polygonOffset:true,polygonOffsetFactor:-1}));m.position.set(r[0]+r[2]/2,.005,r[1]+r[3]/2);V18.g.add(m)});
/* sangre en el piso de la gerencia */
for(let i=0;i<10;i++){const x=rnd(71,99),z=rnd(5.8,7.8),g=new THREE.PlaneGeometry(rnd(.5,1.2),rnd(.4,1)).rotateX(-Math.PI/2).rotateY(rnd(0,6)).translate(x,.006+i*.0003,z);put18('g',i%2?'blood':'blood2',g)}
/* ---------- ático ---------- */
const AX=W18.AX;
W18.AW.forEach(w=>wall18('a',w,'a'));W18.ALOW.forEach(w=>wall18('a',w,'a',true));
{const H=W18.AHOLE;plane18('a','fa',AX,0,AX+30,H[1],0);plane18('a','fa',AX,H[1]+H[3],AX+30,20,0);plane18('a','fa',AX,H[1],H[0],H[1]+H[3],0);plane18('a','fa',H[0]+H[2],H[1],AX+30,H[1]+H[3],0);
 for(const[x0,z0,x1,z1]of[[H[0],H[1],H[0]+H[2],H[1]],[H[0]+H[2],H[1],H[0]+H[2],H[1]+H[3]],[H[0]+H[2],H[1]+H[3],H[0],H[1]+H[3]],[H[0],H[1]+H[3],H[0],H[1]]])vplane18('a','pit',x0,z0,x1,z1,-3,0);plane18('a','black',H[0],H[1],H[0]+H[2],H[1]+H[3],-3);
 /* escalera de mano asomando */const lg=[];for(const s of[-1,1])lg.push(new THREE.BoxGeometry(.05,1.6,.05).translate(H[0]+H[2]/2+s*.22,-.6,H[1]+.15));for(let i=0;i<5;i++)lg.push(new THREE.BoxGeometry(.44,.04,.04).translate(H[0]+H[2]/2,-1.25+i*.3,H[1]+.15));lg.forEach(g=>put18('a','wood',col16(g,0x6a4a2a)));
 const lid=new THREE.BoxGeometry(H[2],.05,H[3]).translate(0,0,H[3]/2).rotateX(-1.9).translate(H[0]+H[2]/2,0,H[1]+H[3]);put18('a','wood',col16(lid,0x4a3020));
 const rc=[H[0],H[1],H[2],H[3]];walls.push(rc);LEVEL.walls.push(rc);V18.surf.set(rc,3)}
/* techo a dos aguas: cumbrera a lo largo de x en z=10 */
{const yE=2.25,yR=4.1,sl=(z)=>yE+(yR-yE)*(1-Math.abs(z-10)/10);
 for(const[z0,z1]of[[0,10],[10,20]]){const g=new THREE.PlaneGeometry(30,Math.hypot(10,yR-yE));const ang=Math.atan2(yR-yE,10);if(z0==0){g.rotateX(Math.PI/2-ang)}else{g.rotateX(Math.PI/2+ang)}g.translate(AX+15,(yE+yR)/2,(z0+z1)/2);put18('a','ra',wuv18(g,2))}
 /* hastiales */const sA=10*(3-yE)/(yR-yE);for(const x of[AX+.5,AX+29.5]){const s=new THREE.Shape();s.moveTo(sA,3);s.lineTo(20-sA,3);s.lineTo(10,yR);s.lineTo(sA,3);const g=new THREE.ShapeGeometry(s);g.rotateY(x<AX+15?Math.PI/2:-Math.PI/2);if(x<AX+15)g.translate(x,0,20);else g.translate(x,0,0);const gg=new THREE.BufferGeometry().copy(g);put18('a','a',wuv18(gg,3))}
 /* cabios, cumbrera y postes */const B=[];for(let x=AX+1;x<AX+30;x+=2.5){for(const s of[-1,1]){const g=new THREE.BoxGeometry(.12,.16,10.4);g.rotateX(-s*Math.atan2(yR-yE,10));g.translate(x,(yE+yR)/2-.12,10+s*-5);B.push(g)}}
 B.push(new THREE.BoxGeometry(30,.2,.18).translate(AX+15,yR-.15,10));for(const[x,z]of W18.POSTS){const h=sl(z);B.push(new THREE.BoxGeometry(.24,h,.24).translate(x,h/2,z));const rc=[x-.15,z-.15,.3,.3];walls.push(rc);V18.surf.set(rc,3)}
 for(let x=AX+1;x<AX+30;x+=5)B.push(new THREE.BoxGeometry(.14,.14,15).translate(x,2.75,10));B.forEach(g=>put18('a','wood',col16(g,0x4a3222)));
 /* telarañas */for(let i=0;i<10;i++){const g=new THREE.PlaneGeometry(rnd(.6,1.2),rnd(.4,.8)).rotateY(rnd(0,6)).translate(rnd(AX+1,AX+29),rnd(2.3,3.5),rnd(1,19));put18('a','cloth',col16(g,0x9a9a9a))}}
W18.AF.forEach(f=>{furn18(f,(m,g)=>put18('a',m,g));solid18('a',f)});
W18.ADOORS.forEach(d=>doorFrame18('a',d,0x3a2a1a,'a'));
/* ventana redonda del palomar (luz de luna) */
{const m=new THREE.Mesh(new THREE.CircleGeometry(.45,20),new THREE.MeshBasicMaterial({color:0x5a6a9a}));m.position.set(AX+25,1.9,.52);V18.a.add(m);const bars=[new THREE.BoxGeometry(.9,.04,.04).translate(AX+25,1.9,.55),new THREE.BoxGeometry(.04,.9,.04).translate(AX+25,1.9,.55)];bars.forEach(g=>put18('a','wood',col16(g,0x1a1410)));
 const sh=new THREE.Mesh(new THREE.CylinderGeometry(.42,1.1,3.2,14,1,true),new THREE.MeshBasicMaterial({color:0x6a7aaa,transparent:true,opacity:.07,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));sh.rotation.x=-1.05;sh.position.set(AX+25,1.25,1.8);V18.a.add(sh)}
/* plumas y huesitos de paloma */for(let i=0;i<24;i++){const g=new THREE.PlaneGeometry(.06,.14).rotateX(-Math.PI/2).rotateY(rnd(0,6)).translate(AX+rnd(21,29),.006,rnd(1,5.8));put18('a','paint',col16(g,0xd8d8d0))}
/* ---------- sótano ampliado ---------- */
W18.BW.forEach((w,i)=>wall18('b',w,i%3?'b':'b2'));
plane18('b','fbm',40,16,56,35,0);plane18('b','cbm',40,16,56,35,3,1,1.5);
W18.BF.forEach(f=>{furn18(f,(m,g)=>put18('b',m,g));solid18('b',f)});
W18.BDOORS.forEach(d=>doorFrame18('b',d,0x3a3a3a,'b'));
/* caños por las paredes de la planta */
{const P=[[[48.2,2.8,16.3],[54.8,2.8,16.3]],[[54.7,2.6,16.3],[54.7,2.6,25.7]],[[48.3,2.4,25.7],[54.8,2.4,25.7]],[[49.4,2.8,16.3],[49.4,1.4,16.3]],[[54.7,2.6,18],[54.7,1.4,18]],[[51.6,2.4,25.7],[51.6,1.4,25.7]],[[41.2,2.7,16.4],[41.2,2.7,25.6]],[[47.3,2.5,16.4],[47.3,2.5,25.6]]];
 P.forEach(p=>{const a=new THREE.Vector3(...p[0]),b=new THREE.Vector3(...p[1]),L=a.distanceTo(b),g=new THREE.CylinderGeometry(.07,.07,L,8);g.translate(0,L/2,0);const dir=b.clone().sub(a).normalize();g.applyMatrix4(new THREE.Matrix4().makeRotationFromQuaternion(new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,1,0),dir)));g.translate(a.x,a.y,a.z);put18('b','pipe',g)})}
for(let i=0;i<8;i++){const g=new THREE.PlaneGeometry(rnd(.6,1.4),rnd(.5,1.1)).rotateX(-Math.PI/2).rotateY(rnd(0,6)).translate(rnd(41.5,54.5),.006+i*.0003,rnd(26.8,33.6));put18('b',i%2?'blood':'blood2',g)}
/* materiales del sótano: los del juego base */
Object.assign(MW18,{fbm:bfl.material,cbm:CEILM});
/* ---------- escalera de la planta baja (Pasillo oeste) ---------- */
{const G=W18.STAIRG,n=12,L=[],RL=[];for(let i=0;i<n;i++){const z=G[1]+G[3]-(i+.5)*G[3]/n,h=(i+1)*.25;L.push(new THREE.BoxGeometry(G[2]-.06,h,G[3]/n+.01).translate(G[0]+G[2]/2,h/2,z))}
 for(let i=0;i<=6;i++){const z=G[1]+G[3]-.05-i*(G[3]-.1)/6,h=(G[3]-(z-G[1]))/G[3]*3;RL.push(new THREE.CylinderGeometry(.02,.02,.95,6).translate(G[0]+G[2]-.06,h+.48,z))}
 const m1=new THREE.Mesh(mergeGeos(L.map(g=>col16(g,0x7a6e64))),MAT18.paint);m1.userData.dyn=1;scene.add(m1);
 const rail=new THREE.Mesh(mergeGeos(RL.map(g=>col16(g,0x3a2a1a))),MAT18.wood);rail.userData.dyn=1;scene.add(rail);
 const hole=new THREE.Mesh(new THREE.PlaneGeometry(G[2],1.6).rotateX(Math.PI/2),MW18.black);hole.position.set(G[0]+G[2]/2,2.995,G[1]+.8);hole.userData.dyn=1;scene.add(hole);
 const rc=[G[0],G[1],G[2],G[3]];walls.push(rc);LEVEL.walls.push(rc);V18.surf.set(rc,3);
 addGate('esc',W18.STAIRGATE[0],W18.STAIRGATE[1],W18.STAIRGATE[2],W18.STAIRGATE[3]);
 sign('GERENCIA|SEGUNDO PISO',.52,2.25,4.7,Math.PI/2,'#d8a030');
 const wc=warn18('PRIVADO|SOLO GERENCIA');const wm=new THREE.Mesh(new THREE.PlaneGeometry(.7,.35),new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(wc),roughness:.8}));wm.position.set(2.47,1.5,4.3);wm.rotation.y=-Math.PI/2;wm.userData.dyn=1;scene.add(wm)}
/* ---------- carteles de las zonas nuevas ---------- */
function wsign18(r,t,x,y,z,ry,w,col,bg){const m=new THREE.Mesh(new THREE.PlaneGeometry(w||.9,(w||.9)/2),new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(warn18(t,col,bg)),roughness:.8}));m.position.set(x,y,z);m.rotation.y=ry;V18[r].add(m);return m}
wsign18('g','LABORATORIO|ACCESO RESTRINGIDO',92,2.45,13.53,0,1);wsign18('g','ARCHIVO',74,2.45,7.98,Math.PI,.6,'#111','#c8b890');wsign18('g','GERENCIA|GENERAL',86,2.45,5.53,0,.8,'#111','#c8b890');
wsign18('b','PELIGRO|AGUA ELECTRIFICADA',44,2.2,15.97,Math.PI,.9);wsign18('b','PLANTA|DE AGUA',52,2.45,15.97,Math.PI,.7,'#111','#8ab0c8');wsign18('b','MORGUE',48.53,2.2,30,Math.PI/2,.6,'#111','#c8c8c8');
wsign18('a','NO SUBIR|CLAUSURADO',AX+3.4,1.6,.52,0,.7,'#fff','#8a1a10');
/* ---------- luces ---------- */
function lamp18(r,x,z,col){const G=[];const style=r=='g'?0:r=='a'?1:2,rh=2.25+1.85*(1-Math.abs(z-10)/10),by=style==1?rh-.42:2.64;
 G.push([new THREE.CylinderGeometry(.006,.006,style==1?.4:.28,4).translate(x,style==1?rh-.2:2.86,z),'metal',0x111111]);
 if(style==0){G.push([new THREE.CylinderGeometry(.05,.22,.16,PERF?8:14,1,true).translate(x,2.69,z),'metal',0xb08a3a]);G.push([new THREE.CylinderGeometry(.03,.03,.03,8).translate(x,2.78,z),'metal',0x6a5a2a])}
 else if(style==2){G.push([new THREE.CylinderGeometry(.08,.16,.12,10,1,true).translate(x,2.7,z),'metal',0x3a4a3a]);for(let i=0;i<4;i++){const a=i/4*6.283;G.push([new THREE.BoxGeometry(.01,.14,.01).translate(x+Math.cos(a)*.1,2.58,z+Math.sin(a)*.1),'metal',0x2a2a2a])}}
 G.forEach(([g,m,c])=>put18(r,m,col16(g,c)));
 const bm=new THREE.MeshBasicMaterial({color:0xffddaa}),b=new THREE.Mesh(new THREE.SphereGeometry(style==1?.05:.07,8,6),bm);b.position.set(x,by,z);V18[r].add(b);
 const L={x,z,col,bm,ph:Math.random()*9,k:1,r,y:by};LAMPS.push(L);GLC.push(new THREE.Color(col));V18.lamps[r].push(L)}
W18.LAMPS.forEach(l=>lamp18(reg18(l[0],l[1])||'b',l[0],l[1],l[2]));
/* destellos de los focos nuevos */
const GLW18={};['g','a','b'].forEach(r=>{const L=V18.lamps[r],n=L.length;if(!n)return;const P=new Float32Array(n*3),C=new Float32Array(n*3);L.forEach((l,i)=>{P[i*3]=l.x;P[i*3+1]=l.y-.02;P[i*3+2]=l.z});const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('color',new THREE.BufferAttribute(C,3));
 const pt=new THREE.Points(g,new THREE.PointsMaterial({map:GLT,size:1.3,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));pt.frustumCulled=false;V18[r].add(pt);GLW18[r]={pt,C,L}});
function glow18(r){const q=GLW18[r];if(!q)return;q.L.forEach((l,i)=>{const c=new THREE.Color(l.col),k=(l.k==null?1:l.k)*.9;q.C[i*3]=c.r*k;q.C[i*3+1]=c.g*k;q.C[i*3+2]=c.b*k});q.pt.geometry.attributes.color.needsUpdate=true}
/* ---------- piezas móviles ---------- */
/* caja fuerte: puerta con bisagra a la izquierda */
const SAFE18=(()=>{const f=W18.GF.find(q=>q[0]=='safe'),x=f[1],z=f[2],w=f[3],d=f[4],h=f[5];const g=new THREE.Group();g.position.set(x+.04,0,z+d-.04);
 const dr=new THREE.Mesh(new THREE.BoxGeometry(w-.08,h-.08,.06).translate((w-.08)/2,h/2,0),MAT18.metal);col16(dr.geometry,0x46584a);g.add(dr);
 const dial=new THREE.Mesh(new THREE.CylinderGeometry(.07,.07,.03,16).rotateX(Math.PI/2),MAT18.metal);col16(dial.geometry,0xc8c8c0);dial.position.set(w*.5,h*.55,.045);g.add(dial);
 const hd=new THREE.Mesh(new THREE.BoxGeometry(.03,.18,.04),MAT18.metal);col16(hd.geometry,0xa8a8a0);hd.position.set(w*.75,h*.4,.05);g.add(hd);
 const lt=new THREE.Mesh(new THREE.SphereGeometry(.018,8,6),new THREE.MeshBasicMaterial({color:0xff2010}));lt.position.set(w*.5,h*.8,.04);g.add(lt);V18.g.add(g);return{g,dial,lt,op:0,x:x+w/2,z:z+d,y:.08,iz:z+d/2}})();
/* baúl del escritor: tapa y candado */
const CHEST18=(()=>{const f=W18.AF.find(q=>q[0]=='chest'),x=f[1],z=f[2],w=f[3],d=f[4],h=f[5];const g=new THREE.Group();g.position.set(x+w/2,h-.18,z+d);
 const lid=new THREE.Mesh(new THREE.BoxGeometry(w+.02,.18,d+.02).translate(0,.09,-d/2),MAT18.wood);col16(lid.geometry,0x3e2210);g.add(lid);
 const pad=new THREE.Group();pad.add(new THREE.Mesh(new THREE.BoxGeometry(.09,.08,.03),MAT18.metal));pad.children[0].geometry=col16(pad.children[0].geometry,0x8a7a40);const sk=new THREE.Mesh(new THREE.TorusGeometry(.03,.007,4,10,Math.PI),MAT18.metal);col16(sk.geometry,0xb8b8b0);sk.position.y=.04;pad.add(sk);
 pad.position.set(x+w/2,h-.2,z-.02);V18.a.add(pad);V18.a.add(g);return{g,pad,op:0,x:x+w/2,z:z+d/2,y:.24,fall:0,py:h-.2}})();
/* tablas clavadas en la trampilla del archivo y escalera plegable */
const HATCH18=(()=>{const B=new THREE.Group();for(let i=0;i<3;i++){const m=new THREE.Mesh(new THREE.BoxGeometry(1.5,.04,.16),MAT18.wood);col16(m.geometry,0x6a4a2a);m.position.set(76.6,2.97,10.45+i*.42);m.rotation.y=rnd(-.25,.25);B.add(m)}
 const sg=new THREE.Mesh(new THREE.PlaneGeometry(.5,.25).rotateX(Math.PI/2),new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(warn18('CLAUSURADO','#fff','#8a1a10')),roughness:.8}));sg.position.set(76.6,2.94,10.9);B.add(sg);V18.g.add(B);
 const L=new THREE.Group(),G=[];for(const s of[-1,1])G.push(new THREE.BoxGeometry(.05,3.3,.05).translate(s*.22,1.65,0));for(let i=0;i<10;i++)G.push(new THREE.BoxGeometry(.44,.04,.05).translate(0,.25+i*.3,0));const lm=new THREE.Mesh(mergeGeos(G.map(g=>col16(g,0x7a5a3a))),MAT18.wood);L.add(lm);
 const lid=new THREE.Mesh(new THREE.BoxGeometry(1.1,.04,1.1).translate(0,0,.55),MAT18.wood);col16(lid.geometry,0x5a3a20);lid.position.set(0,3,-.55);lid.rotation.x=1.45;L.add(lid);
 L.position.set(76.6,0,11.85);L.rotation.x=-.32;L.visible=false;V18.g.add(L);return{B,L,t:0}})();
/* puerta corrediza del laboratorio y lector de tarjetas */
const LABD18=(()=>{const d=W18.LABDOOR,m=new THREE.Mesh(new THREE.BoxGeometry(d[2],2.2,.08),MAT18.metal);col16(m.geometry,0x9aa4a8);m.position.set(d[0]+d[2]/2,1.1,d[1]+d[3]/2);V18.g.add(m);
 const win=new THREE.Mesh(new THREE.PlaneGeometry(.5,.35),MAT18.glass);win.position.set(0,.45,.045);m.add(win);
 const rd=new THREE.Mesh(new THREE.BoxGeometry(.14,.22,.05),MAT18.metal);col16(rd.geometry,0x2a2a2a);rd.position.set(d[0]+d[2]+.25,1.25,d[1]+d[3]+.03);V18.g.add(rd);
 const lt=new THREE.Mesh(new THREE.BoxGeometry(.08,.03,.01),new THREE.MeshBasicMaterial({color:0xff2010}));lt.position.set(d[0]+d[2]+.25,1.33,d[1]+d[3]+.06);V18.g.add(lt);
 const rc=[d[0],d[1],d[2],d[3]];walls.push(rc);LEVEL.walls.push(rc);V18.surf.set(rc,3);return{m,lt,rc,x0:d[0]+d[2]/2,op:0,rx:d[0]+d[2]+.25,rz:d[1]+d[3]+.5}})();
/* muestras de la Fiebre */
const VIALS18=(()=>{const f=W18.GF.find(q=>q[0]=='vials'),x=f[1],z=f[2],w=f[3],d=f[4];const G=[],B=[];for(let s=0;s<4;s++)for(let i=0;i<9;i++){const zz=z+.2+i*(d-.4)/8,xx=x+w/2+rnd(-.1,.1),y=.43+s*.42;G.push(new THREE.CylinderGeometry(.025,.025,.14,6).translate(xx,y+.07,zz));B.push(new THREE.CylinderGeometry(.03,.03,.16,6,1,true).translate(xx,y+.08,zz))}
 const mat=new THREE.MeshBasicMaterial({color:0x5aff6a});const m=new THREE.Mesh(mergeGeos(G),mat);V18.g.add(m);const gl=new THREE.Mesh(mergeGeos(B),MAT18.glass);V18.g.add(gl);return{m,gl,mat,x:x-.2,z:z+d/2}})();
/* volantes de las válvulas */
const VALV18=W18.VALVES.map(([x,z,f])=>{const g=new THREE.Group(),ang={s:0,n:Math.PI,e:Math.PI/2,w:-Math.PI/2}[f];g.position.set(x,1.25,z);g.rotation.y=ang;
 const w=new THREE.Group();w.add(new THREE.Mesh(new THREE.TorusGeometry(.2,.025,6,16),M15('paintR')));for(let i=0;i<3;i++){const s=new THREE.Mesh(new THREE.BoxGeometry(.4,.025,.025),M15('paintR'));s.rotation.z=i/3*Math.PI;w.add(s)}w.position.z=.22;g.add(w);
 const st=new THREE.Mesh(new THREE.CylinderGeometry(.04,.04,.24,8).rotateX(Math.PI/2).translate(0,0,.11),M15('steel'));g.add(st);const pp=new THREE.Mesh(new THREE.CylinderGeometry(.09,.09,.4,10),M15('pipe'));pp.position.y=-.05;g.add(pp);
 const lt=new THREE.Mesh(new THREE.SphereGeometry(.03,8,6),new THREE.MeshBasicMaterial({color:0xff2010}));lt.position.set(0,.32,.08);g.add(lt);V18.b.add(g);return{g,w,lt,t:0}});
/* agua electrificada del pasillo inundado */
const WATER18=(()=>{const F=W18.FLOOD,[c,k]=cv(128);k.fillStyle='#1c3a34';k.fillRect(0,0,128,128);for(let i=0;i<40;i++)blot(k,rnd(0,128),rnd(0,128),rnd(6,20),'60,110,90',.25);for(let i=0;i<6;i++)blot(k,rnd(0,128),rnd(0,128),rnd(8,16),'90,20,10',.3);
 const t=toTex(c,3,4);const m=new THREE.Mesh(new THREE.PlaneGeometry(6.5,10).rotateX(-Math.PI/2),new THREE.MeshStandardMaterial({map:t,color:0x8ab0a0,transparent:true,opacity:.86,roughness:.05,metalness:.4,depthWrite:false}));m.position.set(44.25,.32,21);V18.b.add(m);
 const cg=new THREE.Mesh(tube([[45.6,3,19.5],[45.8,2.2,19.9],[45.5,1.2,20.4],[45.9,.3,20.9]],.025,16),M15('dark'));V18.b.add(cg);
 const rc=[F[0],F[1],F[2],F[3]];walls.push(rc);V18.surf.set(rc,3);return{m,t,rc,lv:1}})();
/* luz del tablero de la bomba */
const PUMP18=(()=>{const f=W18.BF.find(q=>q[0]=='panel');const lt=new THREE.Mesh(new THREE.SphereGeometry(.04,8,6),new THREE.MeshBasicMaterial({color:0xff2010}));lt.position.set(f[1]-.01,f[5]+.45,f[2]+f[4]/2);V18.b.add(lt);return{lt}})();
/* escritura en la pared de la guarida */
const WRIT18=(()=>{const[c,k]=cv(1024,512),t=new THREE.CanvasTexture(c);const m=new THREE.Mesh(new THREE.PlaneGeometry(6,3),new THREE.MeshStandardMaterial({map:t,transparent:true,roughness:.9,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2}));m.position.set(W18.WRITING[0],1.55,W18.WRITING[1]+.02);V18.a.add(m);return{c,k,t,m,code:null}})();
function writing18(code){const{c,k,t}=WRIT18;k.clearRect(0,0,1024,512);const nm=(castTxt('{D}')||'KIMEY').toUpperCase();
 k.save();k.font='italic 30px Georgia';k.fillStyle='rgba(40,20,12,.82)';for(let i=0;i<9;i++){k.save();k.translate(30+rnd(-10,10),45+i*52);k.rotate(rnd(-.06,.06));k.fillText(('SOY '+nm+'. ').repeat(4),0,0);k.restore()}k.restore();
 for(let i=0;i<70;i++){const x=640+(i%14)*22,y=330+(i/14|0)*30;k.strokeStyle='rgba(30,15,10,.85)';k.lineWidth=3;k.beginPath();k.moveTo(x,y);k.lineTo(x+rnd(-3,3),y+24);k.stroke();if(i%5==4){k.beginPath();k.moveTo(x-90,y+18);k.lineTo(x+4,y+4);k.stroke()}}
 k.save();k.translate(250,300);k.rotate(-.05);k.fillStyle='rgba(120,8,6,.95)';k.font='bold 54px Georgia';k.fillText('LA CAJA DEL GERENTE:',0,0);k.font='bold 150px Georgia';k.fillText(String(code||'????').split('').join(' '),30,150);k.restore();
 for(let i=0;i<6;i++){const x=300+rnd(0,500),y=rnd(320,470);drip(k,x,y,rnd(30,80),rnd(3,6),.8)}splat(k,900,120,26,.7);splat(k,140,460,20,.6);t.needsUpdate=true;WRIT18.code=code}
/* ---------- visibilidad por zona y cuadro a cuadro ---------- */
(function(){for(const key in V18.bk){const[r,m]=key.split('|'),mat=MAT18[m]||MW18[m];if(!mat){console.warn('v18: material',m);continue}const mesh=new THREE.Mesh(mergeGeos(V18.bk[key]),mat);V18[r].add(mesh)}V18.bk={}})();
function vis18(){const r=S.x>39&&S.x<57?'b':reg18(S.x,S.z);if(r===V18.cur)return;V18.cur=r;V18.g.visible=r=='g';V18.a.visible=r=='a';V18.b.visible=r=='b'}
function surfH18(x,z,y){let h=0;for(const[rc,t]of V18.surf){if(t>=3)continue;if(x>rc[0]&&x<rc[0]+rc[2]&&z>rc[1]&&z<rc[1]+rc[3]&&t<=y+.02&&t>h)h=t}return h}
/* salas en el mapa */
ROOMS.push(...W18.GROOMS,...W18.AROOMS,...W18.BROOMS,['',84,8.5,2.5,4.5],['',W18.AX+20.5,6.5,9,4.5],['',W18.AX+10.5,12.5,7.5,7]);
/* enemigos, prisioneros, comida y monedas de las zonas nuevas (antes de init) */
ENEMIES.push(...W18.ENE);CAPS.push(...W18.CAPS);FOODS.push(...W18.FOODS);COINSPOTS.push(...W18.COINS);
/* ---------- mapa por piso ---------- */
const _om18=openMap;openMap=function(){const cv=$('mapc');if(S.st!='play'||paused)return;const r=S.x>W18.AX-2?'a':S.x>65?'g':S.x>30?'b':'';if(!r){cv.width=900;return _om18()}
 mapOpen=true;paused=true;try{document.exitPointerLock()}catch(e){}let x0,z0,w,h;if(r=='b'){x0=39.5;z0=-.5;w=17;h=36}else{x0=(r=='a'?W18.AX:70)-.5;z0=-.5;w=31;h=21}const sc=Math.min(900/w,1100/h);cv.width=Math.round(w*sc);cv.height=Math.round(h*sc);drawMapOn(cv,x0,z0,sc,true);$('mapov').style.display='flex'};
const _dm18=drawMapOn;drawMapOn=function(cv2,x0,z0,sc,full){_dm18(cv2,x0,z0,sc,full);const g=cv2.getContext('2d'),tx=v=>(v-x0)*sc,tz=v=>(v-z0)*sc,W=cv2.width,H=cv2.height,inV=(x,z)=>tx(x)>-20&&tz(z)>-20&&tx(x)<W+20&&tz(z)<H+20;
 const T=(t,x,z,c,f)=>{if(!inV(x,z))return;g.fillStyle=c;g.font=f;g.textAlign='center';g.fillText(t,tx(x),tz(z))};const fs=Math.max(9,Math.min(16,sc*.55));
 if(walls.indexOf(WATER18.rc)>=0&&inV(44,21)){const F=W18.FLOOD;g.fillStyle='rgba(40,140,200,.45)';g.fillRect(tx(F[0]),tz(F[1]),F[2]*sc,F[3]*sc)}
 if(walls.indexOf(LABD18.rc)>=0){const d=LABD18.rc;g.fillStyle='#e03030';g.fillRect(tx(d[0]),tz(d[1]),d[2]*sc,d[3]*sc)}
 const ST=W18.STAIRS;T('▲',ST[0].x,ST[0].z+.3,S.gen?'#40c0ff':'#a05050',(sc*.8)+'px sans-serif');T('▼',ST[1].x,ST[1].z+.3,'#40c0ff',(sc*.8)+'px sans-serif');T(S.board?'▲':'✖',ST[2].x,ST[2].z+.3,S.board?'#40c0ff':'#a05050',(sc*.8)+'px sans-serif');T('▼',ST[3].x,ST[3].z+.3,'#40c0ff',(sc*.8)+'px sans-serif');
 if(S.hint0){if(!S.safe)T('★',SAFE18.x,SAFE18.z,'#ff4040',(sc*.9)+'px sans-serif');if(!S.drain||S.drain<1)T('★',44.5,30,'#4080ff',(sc*.9)+'px sans-serif');if(!S.chest)T('★',CHEST18.x,CHEST18.z,'#ffd030',(sc*.9)+'px sans-serif')}
 if(full){if(inV(85,10))T('SEGUNDO PISO · GERENCIA',85,-.05+.6,'#e8b050',fs+'px Georgia');if(inV(W18.AX+15,10))T('ÁTICO',W18.AX+15,.55,'#e8b050',fs+'px Georgia')}};
