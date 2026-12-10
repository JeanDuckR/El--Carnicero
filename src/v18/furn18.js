/* ===================== v18: muebles y utilería de las zonas nuevas ===================== */
const MAT18=(()=>{const nz=(()=>{const[c,k]=cv(128);k.fillStyle='#d0d0d0';k.fillRect(0,0,128,128);noiseL(k,0,0,128,128,2500,.14);return toTex(c,1,1)})();
 const M={wood:new THREE.MeshStandardMaterial({map:WOODTX,vertexColors:true,roughness:.72}),paint:new THREE.MeshStandardMaterial({map:nz,vertexColors:true,roughness:.86}),
  metal:new THREE.MeshStandardMaterial({map:M15('steel').map,vertexColors:true,metalness:.72,roughness:.38}),cloth:new THREE.MeshStandardMaterial({map:CLOTH16,vertexColors:true,roughness:.95}),
  leather:new THREE.MeshStandardMaterial({map:nz,vertexColors:true,roughness:.42,metalness:.05}),glow:new THREE.MeshBasicMaterial({vertexColors:true}),
  glass:new THREE.MeshStandardMaterial({color:0xa8c8b8,transparent:true,opacity:.26,roughness:.05,metalness:.3,depthWrite:false}),
  books:new THREE.MeshStandardMaterial({map:toTex(books18(),1,1),vertexColors:true,roughness:.8}),screen:new THREE.MeshBasicMaterial({map:SCR18.t}),
  blood:new THREE.MeshStandardMaterial({map:BTX[0],transparent:true,depthWrite:false,roughness:.2,polygonOffset:true,polygonOffsetFactor:-2}),
  blood2:new THREE.MeshStandardMaterial({map:BTX[1],transparent:true,depthWrite:false,roughness:.2,polygonOffset:true,polygonOffsetFactor:-2}),
  meat:MEATM,bone:M15('bone'),rust:RUSTM,pipe:M15('pipe'),rubber:M15('rubber'),chain:M15('chain'),
  liquid:new THREE.MeshBasicMaterial({color:0x5aff7a,transparent:true,opacity:.55,depthWrite:false}),
  paper:new THREE.MeshStandardMaterial({color:0xe6dcc0,roughness:.95,emissive:0x1a160e})};
 return M})();
const _b18=(w,h,d,x,y,z)=>new THREE.BoxGeometry(w,h,d).translate(x||0,y||0,z||0);
const _c18=(rt,rb,h,s,x,y,z)=>new THREE.CylinderGeometry(rt,rb,h,s||(PERF?8:12)).translate(x||0,y||0,z||0);
const _s18=(r,x,y,z,ws,hs)=>new THREE.SphereGeometry(r,ws||(PERF?8:12),hs||(PERF?6:9)).translate(x||0,y||0,z||0);
/* silla genérica (frente +z) */
function chair18(o,x,z,ry,wood,seatC,high){const G=[];G.push(_b18(.44,.05,.44,0,.46,0));G.push(_b18(.44,high?.7:.45,.05,0,high?.83:.71,-.2));for(const a of[-1,1])for(const b of[-1,1])G.push(_c18(.02,.02,.46,6,a*.19,.23,b*.19));
 G.forEach(g=>{g.rotateY(ry);g.translate(x,0,z);o.add(wood?'wood':'metal',g,wood||0x5a5a5a)});if(seatC!=null){const s=_b18(.4,.05,.4,0,.5,0);s.rotateY(ry);s.translate(x,0,z);o.add('leather',s,seatC)}}
function crt18(o,x,y,z,ry,s){s=s||1;const b=_b18(.42*s,.36*s,.4*s,0,.18*s,-.02);b.rotateY(ry);b.translate(x,y,z);o.add('paint',b,0xb8b0a0);const sc=new THREE.PlaneGeometry(.32*s,.25*s).translate(0,.19*s,.181*s);sc.rotateY(ry);sc.translate(x,y,z);o.add('screen',sc)}
function papers18(o,x,y,z,n){for(let i=0;i<n;i++){const g=_b18(.21,.004,.29,0,0,0);g.rotateY(rnd(-.5,.5));g.translate(x+rnd(-.15,.15),y+i*.004,z+rnd(-.1,.1));o.add('paint',g,0xe8e0cc)}}
const F18={
 desk(o,W,D,h){o.add('wood',_b18(W,.05,D,0,h-.025,0),0x5a3a22);o.add('wood',_b18(W,h-.05,.04,0,(h-.05)/2,D/2-.03),0x4a2e1a);for(const s of[-1,1])o.add('wood',_b18(.04,h-.05,D,s*(W/2-.02),(h-.05)/2,0),0x4a2e1a);
  crt18(o,-.5,h,-.05,0);o.add('paint',_b18(.42,.02,.15,-.5,h+.01,.2),0x9a9488);papers18(o,.4,h+.002,0,6);o.add('paint',_b18(.18,.07,.2,.9,h+.035,-.1),0x1a1a1a);o.add('metal',_c18(.04,.04,.03,8,-1.1,h+.015,.1),0x8a7a50);
  chair18(o,-.3,-.75,Math.PI,0x3a3a3a,0x2a2a2a)},
 sofa(o,W,D,h){o.add('leather',_b18(W,.35,D,0,.2,0),0x4a1612);o.add('leather',_b18(W,.5,.18,0,.55,-D/2+.09),0x4a1612);for(const s of[-1,1])o.add('leather',_b18(.16,.3,D,s*(W/2-.08),.5,0),0x3e120e);
  for(let i=0;i<2;i++)o.add('leather',_b18(W/2-.18,.1,D-.22,(i-.5)*(W/2-.14),.42,.06),0x56201a);for(const a of[-1,1])for(const b of[-1,1])o.add('wood',_c18(.03,.025,.06,6,a*(W/2-.08),.03,b*(D/2-.08)),0x2a180c)},
 coat(o){o.add('wood',_c18(.025,.03,1.8,8,0,.9,0),0x3a2414);o.add('wood',_c18(.2,.22,.04,10,0,.02,0),0x3a2414);for(let i=0;i<4;i++){const a=i/4*6.283;o.add('wood',_b18(.2,.025,.025).rotateY(-a).translate(Math.cos(a)*.1,1.72,Math.sin(a)*.1),0x3a2414)}
  o.add('cloth',_b18(.36,.9,.14).rotateZ(.06).translate(.1,1.2,0),0x2a2a30)},
 bdesk(o,W,D,h){o.add('wood',_b18(W,.06,D,0,h-.03,0),0x3a1c0e);o.add('leather',_b18(W*.55,.006,D*.5,0,h+.003,.05),0x1a3a1a);for(const s of[-1,1]){o.add('wood',_b18(.55,h-.06,D-.06,s*(W/2-.3),(h-.06)/2,0),0x34180a);
   for(let i=0;i<3;i++){o.add('wood',_b18(.48,.18,.02,s*(W/2-.3),.14+i*.22,-D/2+.02),0x2a1206);o.add('metal',_b18(.12,.02,.02,s*(W/2-.3),.18+i*.22,-D/2),0xc8a050)}}
  o.add('wood',_b18(W-1.2,h-.25,.03,0,(h-.06)/2+.08,D/2-.05),0x2a1206);
  /* lámpara de banquero */o.add('metal',_c18(.06,.07,.02,10,.8,h+.01,-.2),0xc8a050);o.add('metal',_c18(.01,.01,.3,6,.8,h+.16,-.2),0xc8a050);o.add('glow',_c18(.06,.12,.12,10).rotateX(.3).translate(.8,h+.32,-.15),0x2a7a3a);
  papers18(o,-.3,h+.006,.05,5);o.add('paint',_b18(.3,.06,.08,0,h+.03,.42),0x1a1a1a);o.add('metal',_b18(.28,.04,.06,0,h+.03,.42),0xc8a050);o.add('metal',_c18(.05,.06,.1,8,-.85,h+.05,-.25),0xc8c8c8);
  o.add('paint',_c18(.06,.06,.03,10,.4,h+.015,.3),0x2a2a2a);o.add('meat',_c18(.012,.012,.12,6).rotateZ(1.3).translate(.4,h+.05,.3),0x6a3a1a);
  /* sillón del gerente */const cg=[_b18(.6,.12,.55,0,.5,-D/2-.4),_b18(.6,.8,.12,0,.96,-D/2-.65),_b18(.08,.25,.5,-.32,.66,-D/2-.42),_b18(.08,.25,.5,.32,.66,-D/2-.42)];cg.forEach(g=>o.add('leather',g,0x2a0e08));o.add('metal',_c18(.03,.03,.4,6,0,.25,-D/2-.42),0x3a3a3a);o.add('metal',_c18(.3,.3,.03,10,0,.03,-D/2-.42),0x2a2a2a);
  chair18(o,-.5,D/2+.55,Math.PI,0x3a1c0e,0x4a1612);chair18(o,.5,D/2+.55,Math.PI,0x3a1c0e,0x4a1612)},
 shelf(o,W,D,h){for(const s of[-1,1])o.add('wood',_b18(.04,h,D,s*(W/2-.02),h/2,0),0x3a2010);o.add('wood',_b18(W,.04,D,0,h-.02,0),0x3a2010);o.add('wood',_b18(W,h,.02,0,h/2,-D/2+.01),0x2a1608);
  const n=5;for(let i=0;i<n;i++){const y=.08+i*(h-.1)/n;o.add('wood',_b18(W-.06,.025,D-.03,0,y,0),0x3a2010);let x=-W/2+.06;while(x<W/2-.12){const bw=Math.min(rnd(.25,.7),W/2-.06-x),bh=rnd(.2,.3);if(Math.random()<.85){const g=_b18(bw,bh,D-.1,x+bw/2,y+.012+bh/2,.02);o.add('books',g,[0xffffff,0xd8c8b0,0xb8a890][Math.random()*3|0])}x+=bw+rnd(0,.06)}}
  o.add('bone',_s18(.08,W/2-.25,h-.1+.09,0),0xe8dcc0)},
 safe(o,W,D,h){const c=0x3a4a3e,t=.06;o.add('metal',_b18(W,h,t,0,h/2,-D/2+t/2),c);for(const s of[-1,1])o.add('metal',_b18(t,h,D-.06,s*(W/2-t/2),h/2,-.03),c);o.add('metal',_b18(W,t,D-.06,0,h-t/2,-.03),c);o.add('metal',_b18(W,.1,D-.06,0,.05,-.03),c);
  o.add('metal',_b18(W-2*t,h-.16,.01,0,h/2,-D/2+t+.005),0x121212);o.add('metal',_b18(W-2*t,.02,D-.16,0,.43,-.05),0x2a2a2a);o.add('metal',_b18(W+.04,.06,D,0,.03,0),0x202020)},
 globe(o){o.add('wood',_c18(.03,.18,.06,10,0,.03,0),0x3a1c0e);o.add('wood',_c18(.02,.02,.7,6,0,.38,0),0x3a1c0e);o.add('paint',_s18(.22,0,.92,0,16,12),0x6a7a5a);o.add('metal',new THREE.TorusGeometry(.24,.01,4,20).rotateY(.4).translate(0,.92,0),0xc8a050)},
 table(o,W,D,h){o.add('wood',_b18(W,.06,D,0,h-.03,0),0x2a1408);for(const a of[-1,1])for(const b of[-1,1])o.add('wood',_b18(.08,h-.06,.08,a*(W/2-.2),(h-.06)/2,b*(D/2-.15)),0x24120a);
  const n=Math.max(2,Math.round(W/1.1));for(let i=0;i<n;i++){const x=-W/2+(i+.5)*W/n;chair18(o,x+rnd(-.05,.05),D/2+.42,Math.PI+rnd(-.2,.2),0x2a1408,0x3a1a10,1);chair18(o,x+rnd(-.05,.05),-D/2-.42,rnd(-.2,.2),0x2a1408,0x3a1a10,1);papers18(o,x,h+.004,rnd(-.2,.2),2)}
  chair18(o,W/2+.45,0,-Math.PI/2,0x2a1408,0x5a1a10,1);o.add('glass',_c18(.04,.03,.12,8,.4,h+.06,.1));o.add('glass',_c18(.04,.03,.12,8,-.9,h+.06,-.1));o.add('blood',new THREE.PlaneGeometry(.5,.4).rotateX(-Math.PI/2).translate(.6,h+.004,0))},
 cab(o,W,D,h){const n=Math.max(1,Math.round(W/.5)),uw=W/n;for(let i=0;i<n;i++){const x=-W/2+(i+.5)*uw,cl=Math.random()<.2?0x5a5a4a:0x4a5446;o.add('metal',_b18(uw-.01,h,D,x,h/2,0),cl);const m=Math.max(2,Math.round(h/.32));
  for(let j=0;j<m;j++){const y=.06+(j+.5)*(h-.1)/m,op=Math.random()<.12?.18:0;o.add('metal',_b18(uw-.06,(h-.1)/m-.03,.02,x,y,D/2+.01+op),cl+0x080808);o.add('metal',_b18(.12,.02,.025,x,y+.05,D/2+.03+op),0xa8a8a0);if(op)papers18(o,x,y+.02,D/2+op/2,3)}}},
 boxes(o,W,D,h){let y=0;const n=Math.ceil(h/.3)+1;for(let i=0;i<n;i++){const bw=Math.min(W,rnd(.45,.65)),bd=Math.min(D,rnd(.4,.6)),bh=rnd(.25,.38),x=rnd(-(W-bw)/2,(W-bw)/2),z=rnd(-(D-bd)/2,(D-bd)/2),ry=rnd(-.2,.2);
  const g=_b18(bw,bh,bd,0,bh/2,0).rotateY(ry).translate(x,y,z);o.add('paint',g,[0x9a7a50,0x8a6a40,0xa8885a][i%3]);o.add('paint',_b18(bw+.004,.005,.06,0,bh,0).rotateY(ry).translate(x,y,z),0xc8b890);if(i%2==1)y+=bh*.9;if(y>h)break}
  for(let i=0;i<2;i++){const bw=rnd(.4,.6),bd=rnd(.35,.55),bh=rnd(.25,.35),x=(i?1:-1)*W*.25,z=rnd(-.1,.1);o.add('paint',_b18(bw,bh,bd,x,bh/2,z).rotateY(rnd(-.3,.3)),0x8a6a40)}},
 tub(o,W,D,h){const sh=new THREE.Shape(),w=W/2,d=D/2,r=.3;sh.moveTo(-w+r,-d);sh.lineTo(w-r,-d);sh.quadraticCurveTo(w,-d,w,-d+r);sh.lineTo(w,d-r);sh.quadraticCurveTo(w,d,w-r,d);sh.lineTo(-w+r,d);sh.quadraticCurveTo(-w,d,-w,d-r);sh.lineTo(-w,-d+r);sh.quadraticCurveTo(-w,-d,-w+r,-d);
  const g=new THREE.ExtrudeGeometry(sh,{depth:h-.1,bevelEnabled:false,curveSegments:4});g.rotateX(-Math.PI/2);g.translate(0,.1,0);o.add('paint',g,0xd8d4c8);o.add('glow',new THREE.PlaneGeometry(W-.14,D-.14).rotateX(-Math.PI/2).translate(0,h-.06,0),0x3a0604);
  for(const a of[-1,1])for(const b of[-1,1])o.add('metal',_s18(.05,a*(W/2-.15),.06,b*(D/2-.12)),0xc8a050);o.add('blood',new THREE.PlaneGeometry(1.2,.9).rotateX(-Math.PI/2).translate(-.2,.004,D/2+.4));o.add('metal',_c18(.015,.015,.25,6,W/2-.12,h+.1,-D/2+.08),0xb8b8b0)},
 toilet(o,W,D,h){o.add('paint',_c18(.2,.15,.4,12,0,.2,.08),0xd8d4c8);o.add('paint',_b18(.42,.36,.16,0,.62,-D/2+.08),0xd0ccc0);o.add('paint',new THREE.TorusGeometry(.17,.03,6,14).rotateX(Math.PI/2).translate(0,.42,.08),0xc8c0b0);o.add('glow',new THREE.CircleGeometry(.13,10).rotateX(-Math.PI/2).translate(0,.39,.08),0x2a1a08)},
 sink(o,W,D,h){o.add('paint',_c18(.07,.1,h-.12,10,0,(h-.12)/2,-.05),0xd8d4c8);o.add('paint',_b18(.6,.12,.45,0,h-.06,0),0xd8d4c8);o.add('glow',_b18(.45,.01,.3,0,h,.02),0x2a2620);o.add('metal',_c18(.015,.015,.2,6,0,h+.1,-.18),0xb8b8b0);
  o.add('glass',new THREE.PlaneGeometry(.7,.9).translate(0,1.6,-D/2+.005));o.add('wood',_b18(.78,.98,.02,0,1.6,-D/2-.005),0x2a1a0a);o.add('blood2',new THREE.PlaneGeometry(.45,.45).translate(.1,1.7,-D/2+.01))},
 lab(o,W,D,h){o.add('paint',_b18(W,h-.05,D,0,(h-.05)/2,0),0xd8dcd8);o.add('paint',_b18(W+.04,.05,D+.04,0,h-.025,0),0x1a1a1c);for(let i=0;i<Math.floor(W/.6);i++)o.add('metal',_b18(.12,.02,.02,-W/2+.3+i*.6,h-.2,D/2+.01),0x9a9a9a);
  for(let i=0;i<5;i++){const x=rnd(-W/2+.15,W/2-.15),z=rnd(-D/2+.12,D/2-.12),r=rnd(.03,.06),hh=rnd(.1,.22);o.add('glass',_c18(r,r,hh,8,x,h+hh/2,z));o.add('glow',_c18(r*.85,r*.85,hh*.5,8,x,h+hh*.25,z),[0x5aff7a,0x3ad0ff,0xff6a3a,0xe8ff5a][i%4])}
  o.add('metal',_b18(.12,.04,.18,W/2-.3,h+.02,0),0x2a2a2a);o.add('metal',_c18(.025,.025,.3,6).rotateX(-.2).translate(W/2-.3,h+.17,-.05),0x2a2a2a);papers18(o,-W/2+.35,h+.004,0,3)},
 tank(o,W,D,h){const r=Math.min(W,D)/2-.05,H=2.5;o.add('metal',_c18(r+.06,r+.1,.25,16,0,.125,0),0x3a4a48);o.add('metal',_c18(r+.08,r+.06,.2,16,0,H-.1,0),0x3a4a48);o.add('glass',_c18(r,r,H-.45,16,0,.25+(H-.45)/2,0));o.add('liquid',_c18(r-.02,r-.02,H-.6,16,0,.27+(H-.6)/2,0));
  /* figura flotando */const P=[[0,1.62,0,.12],[0,1.35,0,.17],[0,1.08,.02,.16],[.12,1.25,.08,.06],[-.12,1.3,.06,.06],[.07,.75,.05,.08],[-.07,.72,.02,.08],[.05,.45,.1,.06],[-.06,.42,.06,.06]];P.forEach(p=>o.add('paint',_s18(p[3]).scale(1,1.4,1).translate(p[0],p[1]+.2,p[2]),0x3a5a40));
  for(let i=0;i<3;i++)o.add('rubber',_c18(.025,.025,1.2,6,(i-1)*.12,H+.3,0),0x1a1a1a)},
 vials(o,W,D,h){for(const s of[-1,1])o.add('metal',_b18(.04,h+.4,D,s*(W/2-.02),(h+.4)/2,0),0x8a8a8a);for(let i=0;i<4;i++)o.add('metal',_b18(W,.03,D,0,.4+i*.42,0),0x8a8a8a);o.add('metal',_b18(W,h+.4,.02,0,(h+.4)/2,-D/2+.01),0x6a6a6a)},
 mon(o,W,D,h){o.add('paint',_b18(W,.05,D,0,h-.025,0),0x3a3a3a);for(const s of[-1,1])o.add('paint',_b18(.05,h-.05,D,s*(W/2-.03),(h-.05)/2,0),0x2a2a2a);
  const n=Math.floor(W/.55);for(let i=0;i<n;i++){const x=-W/2+(i+.5)*W/n;crt18(o,x,h,-.1,0,.95);if(i%2==0)crt18(o,x+W/n/2,h+.36,-.12,0,.85)}chair18(o,0,D/2+.4,Math.PI,0x2a2a2a,0x1a1a1a);
  o.add('paint',_c18(.05,.05,.1,8,W/2-.3,h+.05,.2),0xe8e0d0)},
 rack(o,W,D,h){o.add('metal',_b18(W,h,D,0,h/2,0),0x202224);for(let i=0;i<12;i++)o.add('glow',_b18(.03,.015,.01,-W/2+.15+(i%4)*.18,.4+(i/4|0)*.5,D/2+.005),[0x40ff60,0xffa020,0xff3020][i%3]);for(let i=0;i<6;i++)o.add('metal',_b18(W-.08,.02,.01,0,.3+i*.25,D/2+.004),0x3a3a3c)},
 dine(o,W,D,h){o.add('wood',_b18(W,.06,D,0,h-.03,0),0x2a1408);o.add('cloth',_b18(W-.1,.012,D+.2,0,h+.006,0),0xe8e0d0);for(const a of[-1,1])for(const b of[-1,1])o.add('wood',_b18(.09,h-.06,.09,a*(W/2-.2),(h-.06)/2,b*(D/2-.15)),0x24120a);
  const n=Math.max(2,Math.round(W/1.05));for(let i=0;i<n;i++){const x=-W/2+(i+.5)*W/n;for(const s of[-1,1]){chair18(o,x,s*(D/2+.4),s>0?Math.PI:0,0x2a1408,0x5a1a14,1);o.add('paint',_c18(.13,.11,.02,14,x,h+.02,s*(D/2-.25)),0xf0ece0);o.add('glass',_c18(.035,.02,.16,8,x+.18,h+.09,s*(D/2-.3)));o.add('metal',_b18(.02,.005,.2,x-.18,h+.015,s*(D/2-.25)),0xc8c8c8)}}
  o.add('metal',_c18(.3,.32,.03,16,0,h+.025,0),0xc8c8c0);o.add('meat',_s18(.18).scale(1.4,.8,1).translate(0,h+.14,0),0x8a3a20);o.add('bone',_c18(.025,.03,.35,6).rotateZ(1.1).translate(.25,h+.18,0),0xe8dcc0);o.add('bone',_s18(.05,.4,h+.25,0),0xe8dcc0);
  for(const x of[-W/3,W/3]){o.add('metal',_c18(.05,.07,.04,8,x,h+.02,0),0xc8a050);o.add('metal',_c18(.012,.012,.3,6,x,h+.17,0),0xc8a050);for(const dx of[-.1,0,.1]){o.add('paint',_c18(.018,.018,.16,6,x+dx,h+.4,0),0xf0e8d0);o.add('glow',_s18(.018,x+dx,h+.5,0,6,4),0xffc860)}}
  o.add('blood',new THREE.PlaneGeometry(.8,.5).rotateX(-Math.PI/2).translate(-W/4,h+.014,.1));o.add('blood2',new THREE.PlaneGeometry(1.2,.9).rotateX(-Math.PI/2).translate(W/3,.004,D/2+.6))},
 side(o,W,D,h){o.add('wood',_b18(W,h,D,0,h/2,0),0x3a1c0e);o.add('wood',_b18(W/2-.03,h-.15,.02,-W/4,h/2,D/2+.005),0x2e1608);o.add('wood',_b18(W/2-.03,h-.15,.02,W/4,h/2,D/2+.005),0x2e1608);
  for(let i=0;i<4;i++){const x=-W/2+.2+i*.25;o.add('glass',_c18(.04,.045,.26,8,x,h+.13,0));o.add('glow',_c18(.036,.04,.12,8,x,h+.06,0),[0x6a1a08,0x3a1a04,0x6a5a20,0x2a0606][i])}},
 bed(o,W,D,h){o.add('wood',_b18(W,.3,D,0,.15,0),0x2a1408);o.add('cloth',_b18(W-.08,.22,D-.08,0,.41,0),0xd8d0bc);o.add('wood',_b18(W+.04,1.1,.08,0,.55,-D/2-.02),0x24100a);
  o.add('cloth',_b18(W*.42,.12,.38,-W*.24,.58,-D/2+.28),0xe8e0d0);o.add('cloth',_b18(W*.42,.12,.38,W*.24,.58,-D/2+.28),0xe8e0d0);o.add('cloth',_b18(W-.04,.06,D*.6,0,.54,D*.18),0x6a1a14);
  o.add('blood',new THREE.PlaneGeometry(.9,.7).rotateX(-Math.PI/2).translate(.2,.58,0))},
 night(o,W,D,h){o.add('wood',_b18(W,h,D,0,h/2,0),0x2a1408);o.add('metal',_c18(.06,.08,.02,10,0,h+.01,0),0xc8a050);o.add('metal',_c18(.01,.01,.26,6,0,h+.14,0),0xc8a050);o.add('glow',_c18(.06,.11,.14,10,0,h+.3,0),0xe8c890);
  o.add('wood',_b18(.12,.16,.02).rotateX(-.2).translate(.12,h+.08,-.1),0x6a5020)},
 ward(o,W,D,h){o.add('wood',_b18(W,h,D,0,h/2,0),0x2a1408);o.add('wood',_b18(W/2-.02,h-.2,.02,-W/4,h/2,D/2+.005),0x34180c);o.add('wood',_b18(W/2-.02,h-.2,.02,W/4,h/2,D/2+.005),0x34180c);
  o.add('metal',_s18(.02,-.06,h/2,D/2+.03),0xc8a050);o.add('cloth',_b18(.35,.9,.08,.25,h-.75,D/2-.15),0x1a1a20)},
 bench(o,W,D,h){o.add('wood',_b18(W,.05,D,0,h-.025,0),0x5a3a20);for(const s of[-1,1])o.add('metal',_b18(.04,h-.05,D-.05,s*(W/2-.1),(h-.05)/2,0),0x2a2a2a)},
 cooler(o,W,D,h){o.add('paint',_b18(W-.1,h-.05,D-.1,0,(h-.05)/2,0),0xe0e0d8);o.add('glass',_c18(.15,.15,.4,12,0,h+.2,0));o.add('glow',_c18(.13,.13,.2,12,0,h+.1,0),0x3a6a9a);o.add('metal',_b18(.05,.04,.05,0,h-.35,D/2-.04),0x3a6aff)},
 plant(o){o.add('paint',_c18(.2,.15,.38,10,0,.19,0),0x8a4a2a);o.add('paint',_c18(.18,.18,.02,10,0,.37,0),0x2a1a0a);for(let i=0;i<7;i++){const a=i/7*6.283,g=_c18(.008,.012,rnd(.5,.9),5,0,0,0);g.translate(0,.3,0);g.rotateZ(rnd(.15,.5));g.rotateY(a);g.translate(0,.38,0);o.add('wood',g,0x3a2a14)}},
 /* ático */
 sheet(o,W,D,h){const g=new THREE.BoxGeometry(W,h,D,6,3,6),p=g.attributes.position;for(let i=0;i<p.count;i++){const y=p.getY(i);if(y>-h/2+.01){p.setX(i,p.getX(i)*(1+rnd(-.04,.06)));p.setZ(i,p.getZ(i)*(1+rnd(-.04,.06)));p.setY(i,y+rnd(-.03,.03))}else{p.setX(i,p.getX(i)*1.08);p.setZ(i,p.getZ(i)*1.08)}}g.computeVertexNormals();g.translate(0,h/2,0);o.add('cloth',g,0xc8c0ac)},
 mattress(o,W,D,h){o.add('cloth',_b18(W,h,D,0,h/2,0),0x9a8a6a);o.add('cloth',_b18(W*.9,.08,D*.5,0,h+.03,D*.15).rotateY(.1),0x4a3a2a);o.add('cloth',_b18(.5,.12,.35,-W/2+.35,h+.06,-D/2+.25),0xb8a888);o.add('blood',new THREE.PlaneGeometry(.7,.5).rotateX(-Math.PI/2).translate(.2,h+.01,-.1))},
 chest(o,W,D,h){o.add('wood',_b18(W,h-.18,D,0,(h-.18)/2,0),0x4a2a14);for(const x of[-W/3,W/3])o.add('metal',_b18(.06,h-.17,D+.02,x,(h-.18)/2,0),0x2a2a2a)},
 desk2(o,W,D,h){o.add('wood',_b18(W,.05,D,0,h-.025,0),0x4a2e1a);for(const a of[-1,1])for(const b of[-1,1])o.add('wood',_b18(.05,h-.05,.05,a*(W/2-.05),(h-.05)/2,b*(D/2-.05)),0x3a2210);
  o.add('metal',_b18(.36,.1,.28,0,h+.05,0),0x1a1a1a);o.add('metal',_b18(.38,.06,.1,0,h+.13,-.1),0x222222);o.add('paint',_b18(.21,.2,.004).rotateX(-.25).translate(0,h+.22,-.08),0xe8e0cc);papers18(o,-.5,h+.004,0,12);
  for(const x of[.45,.6,-.65]){o.add('paint',_c18(.025,.03,rnd(.08,.18),6,x,h+.06,-.25),0xf0e8d0);o.add('glow',_s18(.02,x,h+.17,-.25,6,4),0xffb050)}
  for(let i=0;i<9;i++)o.add('paint',_s18(rnd(.04,.07),rnd(-1.2,1.2),.05,rnd(-.2,1.1)),0xd8d0b8);chair18(o,0,-.55,0,0x3a2210)},
 cage2(o,W,D,h){const G=[];for(let i=0;i<=6;i++){const x=-W/2+i*W/6;G.push(_c18(.006,.006,h,4,x,h/2,-D/2));G.push(_c18(.006,.006,h,4,x,h/2,D/2))}for(let i=0;i<=5;i++){const z=-D/2+i*D/5;G.push(_c18(.006,.006,h,4,-W/2,h/2,z));G.push(_c18(.006,.006,h,4,W/2,h/2,z))}
  G.forEach(g=>o.add('metal',g,0x6a6a5a));o.add('wood',_b18(W,.04,D,0,.02,0),0x3a2a1a);o.add('wood',_b18(W,.03,D,0,h,0),0x3a2a1a);for(let i=0;i<3;i++)o.add('paint',_s18(.06).scale(1.4,.7,1).translate(rnd(-.3,.3),.08,rnd(-.2,.2)),0x6a6a70)},
 /* sótano */
 wtank(o,W,D,h){const r=Math.min(W,D)/2;o.add('rust',_c18(r,r,2.4,PERF?12:20,0,1.2,0),0x9a9a9a);for(const y of[.3,1.2,2.1])o.add('metal',new THREE.TorusGeometry(r+.01,.02,4,PERF?12:20).rotateX(Math.PI/2).translate(0,y,0),0x3a3a3a);
  o.add('pipe',_c18(.08,.08,.7,8,0,2.75,0),0xffffff);o.add('pipe',_c18(.07,.07,1.2,8).rotateZ(Math.PI/2).translate(r+.6,.6,0),0xffffff);o.add('metal',_c18(.09,.09,.08,8).rotateZ(Math.PI/2).translate(r+.02,.6,0),0x2a2a2a)},
 panel(o,W,D,h){o.add('metal',_b18(W,h+.6,D,0,(h+.6)/2,0),0x4a5a50);for(let i=0;i<3;i++){o.add('paint',_c18(.07,.07,.02,12).rotateX(Math.PI/2).translate(-.2+i*.2,h+.25,D/2+.01),0xe8e0c8);o.add('metal',_b18(.005,.06,.01).translate(0,.03,0).rotateZ(rnd(-1,1)).translate(-.2+i*.2,h+.25,D/2+.025),0x111111)}
  o.add('metal',_b18(.1,.1,.05,.3,h-.2,D/2+.02),0x2a2a2a)},
 surg(o,W,D,h){o.add('metal',_b18(W,.05,D,0,h-.025,0),0xb8b8b0);for(const a of[-1,1])for(const b of[-1,1])o.add('metal',_c18(.025,.025,h-.05,6,a*(W/2-.1),(h-.05)/2,b*(D/2-.1)),0x8a8a8a);
  for(const x of[-W/3,0,W/3])o.add('leather',_b18(.06,.012,D+.02,x,h+.006,0),0x3a2a1a);o.add('blood',new THREE.PlaneGeometry(W*.7,D*.8).rotateX(-Math.PI/2).translate(0,h+.004,0));o.add('blood2',new THREE.PlaneGeometry(1,1).rotateX(-Math.PI/2).translate(.2,.004,D/2+.3));
  o.add('metal',_b18(.4,.02,.3,W/2+.35,.95,0),0xb8b8b0);o.add('metal',_c18(.015,.015,.95,6,W/2+.35,.47,0),0x8a8a8a);for(let i=0;i<4;i++)o.add('metal',_b18(.015,.005,.18,W/2+.22+i*.08,.965,0),0xd8d8d8)},
 ttank(o,W,D,h){const r=Math.min(W,D)/2-.05;o.add('metal',_c18(r+.06,r+.08,.2,16,0,.1,0),0x3a4a48);o.add('glass',_c18(r,r,1.8,16,0,1.1,0));o.add('liquid',_c18(r-.02,r-.02,1.4,16,0,.9,0),0x6a8a5a);o.add('chain',_c18(.012,.012,1.6,4,0,1.6,0),0xffffff);o.add('metal',_c18(r+.06,r+.06,.12,16,0,2.06,0),0x3a4a48)},
 chair(o,W,D,h){o.add('wood',_b18(.6,.08,.6,0,.5,0),0x3a2a1a);o.add('wood',_b18(.6,1.1,.08,0,1.0,-.28),0x3a2a1a);for(const a of[-1,1]){o.add('wood',_b18(.08,.3,.6,a*.3,.68,0),0x3a2a1a);for(const b of[-1,1])o.add('wood',_b18(.07,.5,.07,a*.26,.25,b*.26),0x2a1a0a)}
  for(const a of[-1,1])o.add('leather',_b18(.1,.03,.14,a*.3,.84,.05),0x1a1a1a);o.add('metal',_s18(.17).scale(1,.8,1).translate(0,1.62,-.18),0x6a6a6a);o.add('rubber',_c18(.015,.015,1.4,5,.1,2.25,-.25),0x1a1a1a)},
 drawers(o,W,D,h){o.add('metal',_b18(W,h+.6,D,0,(h+.6)/2,0),0x8a8e90);const r=3,cN=Math.max(1,Math.round(D/1.1));for(let j=0;j<r;j++)for(let i=0;i<cN;i++){const y=.35+j*.75,z=-D/2+(i+.5)*D/cN;o.add('metal',_b18(.02,.62,D/cN-.08,W/2+.01,y,z),0xa8acae);o.add('metal',_b18(.04,.04,.25,W/2+.04,y,z),0x3a3a3a)}
  o.add('metal',_b18(1.4,.06,.6,W/2+.7,.35+.75,-D/2+D/cN/2),0xa8acae);o.add('cloth',_b18(1.2,.12,.5,W/2+.7,.35+.75+.09,-D/2+D/cN/2),0xd8d4c8);o.add('paint',_b18(.08,.06,.12,W/2+1.32,.35+.75+.04,-D/2+D/cN/2),0xc8b8a8)},
 autopsy(o,W,D,h){o.add('metal',_b18(W,.06,D,0,h-.03,0),0xc8c8c4);o.add('metal',_c18(.15,.2,h-.06,10,0,(h-.06)/2,0),0x8a8a8a);const g=new THREE.BoxGeometry(W*.8,.2,D*.6,8,2,3),p=g.attributes.position;
  for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i);if(y>0)p.setY(i,y+Math.sin(x*4+1)*.04+(Math.abs(x)<W*.3?.05:0))}g.computeVertexNormals();g.translate(0,h+.1,0);o.add('cloth',g,0xd8d4c8);o.add('blood',new THREE.PlaneGeometry(.6,.5).rotateX(-Math.PI/2).translate(.3,h+.21,0));o.add('paint',_s18(.1,-W/2+.25,h+.18,0),0xb8a090)},
 bags(o,W,D,h){for(let i=0;i<3;i++){const g=_s18(.25,0,0,0).scale(3,1,1);g.scale(1,.55,1);g.rotateY(rnd(-.3,.3));g.translate(rnd(-.2,.2),.12+i*.02,-D/2+.25+i*.35);o.add('rubber',g,0xffffff)}},
 incin(o,W,D,h){o.add('rust',_b18(W,1.6,D,0,.8,0),0x6a6a6a);o.add('metal',_b18(W*.6,.5,.03,0,.7,D/2+.01),0x2a2a2a);o.add('glow',_b18(W*.5,.06,.01,0,.86,D/2+.03),0xff6a10);o.add('pipe',_c18(.18,.18,1.4,10,W/4,2.3,-D/4),0xffffff);o.add('blood',new THREE.PlaneGeometry(1,.8).rotateX(-Math.PI/2).translate(0,.004,D/2+.5))}
};
/* construye un mueble del tipo t en el rectángulo (x,z,w,d) con frente f */
function furn18(f,put){const[t,x,z,w,d,h,fc]=f,ew=fc=='e'||fc=='w',W=ew?d:w,D=ew?w:d,ang={s:0,n:Math.PI,e:Math.PI/2,w:-Math.PI/2}[fc||'s'];const fn=F18[t];if(!fn)return;
 const o={add(m,g,c){if(c!=null)col16(g,c);g.rotateY(ang);g.translate(x+w/2,0,z+d/2);put(m,g)}};fn(o,W,D,h||0)}
