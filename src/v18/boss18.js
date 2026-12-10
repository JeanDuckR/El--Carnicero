/* ===================== v18: jefe secundario (solo si matas a todos los humanos sin rescatar a nadie) ===================== */
WP.escritor={rng:1.3,dmg:12,cd:40,spd:.05,hp:16};WP.lider={ranged:1,rng:9,keep:5,dmg:9,cd:105,spd:.032,hp:24,pel:4,spread:.17};
WP0.escritor=Object.assign({},WP.escritor);WP0.lider=Object.assign({},WP.lider);setDiff(cfg.diff);
const HUM18=new Set(['basic','club','navaja','cuchillo','mazo','pistola','escopeta']);
function b2Model(t){let g;if(t=='escritor'){g=person16(0x4a3a2e,0xff2222,{w:'',skin:0xc8b8a8,pants:0x22201e});g.scale.set(.88,1.05,.86);
  const gl=new THREE.Group(),fm=new THREE.MeshStandardMaterial({color:0x101010,metalness:.6,roughness:.4});for(const s of[-1,1]){const r=new THREE.Mesh(new THREE.TorusGeometry(.03,.005,5,14),fm);r.position.set(s*.047,.03,.118);gl.add(r)}const br=new THREE.Mesh(new THREE.BoxGeometry(.03,.006,.006),fm);br.position.set(0,.032,.118);gl.add(br);if(g.head)g.head.add(gl);
  const coat=new THREE.Mesh(new THREE.CylinderGeometry(.24,.34,.62,PERF?8:14,1,true),new THREE.MeshStandardMaterial({color:0x3a2c22,roughness:.95,side:THREE.DoubleSide}));coat.position.y=.62;if(g.body)g.body.add(coat);
  try{const w=wpn('navaja');w.scale.setScalar(.9);g.aRf.add(w);g.wm=w}catch(e){}}
 else{g=person16(0x3a4a2a,0xff2222,{w:'',skin:0xb08868,pants:0x2a2a22});g.scale.setScalar(1.06);
  const band=new THREE.Mesh(new THREE.CylinderGeometry(.152,.152,.05,16,1,true),new THREE.MeshStandardMaterial({color:0x8a1410,roughness:.8,side:THREE.DoubleSide}));band.position.set(0,.09,-.005);if(g.head)g.head.add(band);
  const kn=new THREE.Mesh(new THREE.BoxGeometry(.05,.08,.03),band.material);kn.position.set(0,.06,-.16);kn.rotation.x=.4;if(g.head)g.head.add(kn);
  try{const w=wpn('escopeta');g.aRf.add(w);g.wm=w}catch(e){}}
 g.userData.dyn=1;scene.add(g);const tg=nameTag(castTxt(t=='escritor'?'{D}':'{L}'),t=='escritor'?'#c8b8a8':'#ff7050');tg.position.y=2.25;tg.visible=false;g.add(tg);g.tag2=tg;return g}
const _mkEn18=mkEn;mkEn=function(x,z,t){if(t!='escritor'&&t!='lider')return _mkEn18(x,z,t);return{x,z,t,hp:WP[t].hp,cd:60,atk:0,w:Math.random()*6,al:0,b2:1,ph:'idle',pt:0,m:b2Model(t)}};
/* el escritor no habla: solo se le escapa un suspiro al morir */
const _H18=H;H=function(k,e){if(e&&e.t=='escritor'&&k!='death')return;return _H18(k,e)};
function b2Say(t){say(castTxt(t),360)}
/* IA */
function boss2Upd(e,T,d,W,dx,dz){if(e.cd>0)e.cd--;const vis=(S.t+(e.nid||0))%5==0?(e.vis=d<14&&los(e.x,e.z,T.x,T.z)):e.vis;
 if(!e.aw){if(vis&&d<10||e.hp<W.hp){e.aw=1;S.b2a=1;if(e.t=='lider')b2Say('{L}: "Llegaste, cerdo. Mataste a todos los que confiaron en ti. Ahora te toca a ti."');else{try{FX15.puff(e.x,e.z,6)}catch(er){}}if(NET.role=='host')netSend({t:'e',k:'b2w',i:e.nid})}
  else{e.w+=(Math.random()-.5)*.2;mv(e,Math.cos(e.w)*.01,Math.sin(e.w)*.01,.3);e.m.rotation.y=Math.atan2(Math.cos(e.w),Math.sin(e.w));return}}
 e.al=150;if(e.t=='escritor'){/* acecha en zigzag, se lanza y se aleja */
  if(e.hit>10&&e.ph!='back'){e.ph='back';e.pt=40}
  if(e.ph=='idle'||e.ph=='stalk'){if(e.ph=='idle'){e.ph='stalk';e.pt=60+Math.random()*70|0;e.sd=Math.random()<.5?1:-1}const tx=-dz/(d||1)*e.sd,tz=dx/(d||1)*e.sd,rad=d>4.6?1:d<3?-1:0;const zz=Math.sin(S.t*.15+e.nid)*.6;
   mv(e,(tx+dx/(d||1)*rad*.8+tx*zz)*W.spd*1.25,(tz+dz/(d||1)*rad*.8+tz*zz)*W.spd*1.25,.3);if(Math.random()<.01)e.sd*=-1;e.m.rotation.y=Math.atan2(dx,dz);if(--e.pt<=0&&vis){e.ph='lunge';e.pt=34}}
  else if(e.ph=='lunge'){const sp=W.spd*2.7;mv(e,dx/(d||1)*sp,dz/(d||1)*sp,.3);e.m.rotation.y=Math.atan2(dx,dz);if(d<1.25&&e.cd<=0&&!e.hitAt){e.cd=W.cd;e.atk=20;e.pp=!e.pp;e.hitAt=5;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:e.pp?1:0});snd(2600,.05,.03);e.ph='back';e.pt=46}else if(--e.pt<=0){e.ph='back';e.pt=30}}
  else{mv(e,-dx/(d||1)*W.spd*1.5,-dz/(d||1)*W.spd*1.5,.3);e.m.rotation.y=Math.atan2(dx,dz);if(--e.pt<=0){e.ph='stalk';e.pt=50+Math.random()*80|0;e.sd=Math.random()<.5?1:-1}}}
 else{/* el líder: escopeta a media distancia, culatazo si te acercas */
  e.m.rotation.y=Math.atan2(dx,dz);if(e.sdT==null||--e.sdT<=0){e.sdT=60+Math.random()*90|0;e.sd=Math.random()<.5?1:-1}
  const tx=-dz/(d||1)*e.sd,tz=dx/(d||1)*e.sd;let mx=tx*.6,mz=tz*.6;if(d>W.keep+1){mx+=dx/d;mz+=dz/d}else if(d<W.keep-1.5&&d>1.7){mx-=dx/d;mz-=dz/d}mv(e,mx*W.spd,mz*W.spd,.3);
  if(d<1.7&&!(e.mAt>0)&&(e.cd2||0)<=0){e.cd2=70;e.atk=20;e.pp=!e.pp;e.mAt=8;if(NET.role=='host')netSend({t:'e',k:'ea',i:e.nid,p:e.pp?1:0})}if(e.cd2>0)e.cd2--;if(e.mAt>0&&--e.mAt==0&&d<2.1){H('whack',e);hurtP(T,14,e)}
  if(e.cd<=0&&vis&&d<W.rng&&d>1.7){shoot(e,W);e.cd=W.cd+Math.random()*30}
  if(!e.l50&&e.hp<W.hp*.5){e.l50=1;b2Say('{L}: "Te abrimos la puerta de las jaulas... y nos encerraste en una peor."')}}}
/* aparecen en el ático */
function b2Spot(cands){const tgts=[S,...(NET.P?[...NET.P.values()]:[])];let best=cands[0],bd=-1;for(const c of cands){let m=1e9;for(const p of tgts)m=Math.min(m,Math.hypot((p.x||0)-c[0],(p.z||0)-c[1]));if(m>bd){bd=m;best=c}}return best}
function b2Note(){openUI('<div class="paper" style="background:#c8bca0"><h3>Una hoja clavada con un cuchillo</h3><p>'+castTxt('"No quedó nadie. Ni uno. Los que gritaban en las jaulas, los que se escondían en el sótano, los que creyeron en mí... Solo quedamos {D} y yo, arriba, en el ático. Él ya no habla: desde que tomó el agua solo escribe. Sube, cerdo. Termina lo que empezaste. — {L}"')+'</p><div style="text-align:center"><button class="go" data-x="1">Cerrar</button></div></div>');snd(90,.6,.1)}
function b2Trigger(){if(S.b2)return;S.b2=1;const A=W18.AX;const w=b2Spot([[A+24,15.5],[A+26,16],[A+8,15]]),l=b2Spot([[A+12,6],[A+5,8],[A+22,9]]);
 const e1=spawnSuit(w[0],w[1],'escritor'),e2=spawnSuit(l[0],l[1],'lider');e1.al=0;e2.al=0;G+=2;
 if(NET.role=='host'){netSend({t:'e',k:'sp2',ni:e1.nid,ty:'escritor',x:w[0],z:w[1]});netSend({t:'e',k:'sp2',ni:e2.nid,ty:'lider',x:l[0],z:l[1]})}b2Begin()}
function b2Begin(){misReveal18('ult');setTimeout(()=>{if(S.st=='play')b2Note()},600)}
function b2Check(){if(S.b2||S.st!='play'||NET.role=='client')return;if(S.freed>0||S.cap.some(c=>c.free))return;if(S.en.some(e=>e.hp>0&&HUM18.has(e.t)))return;if(!S.en.length&&!S.kills)return;b2Trigger()}
const _die18=die;die=function(e){_die18(e);if(e.t=='escritor'){S.b2w=1;if(e.m.tag2)e.m.tag2.visible=false;const l=S.en.find(q=>q.t=='lider'&&q.hp>0);if(l)b2Say('{L}: "¡{D}! No... no, no, no."')}
 if(e.t=='lider'){S.b2l=1;if(e.m.tag2)e.m.tag2.visible=false;b2Say('{L}: "Al menos... nosotros morimos con nombre."')}};
const _init18b=init;init=function(){_init18b();S.b2=0;S.b2a=0;S.b2w=0;S.b2l=0};
const _upd18b=upd;upd=function(){_upd18b();if(S.t%60==30)b2Check();if(S.b2&&!S.b2a&&V18.cur=='a')S.b2a=1};
/* barras de vida */
{const st=document.createElement('style');st.textContent='#b2bar{position:fixed;left:50%;top:calc(64px + env(safe-area-inset-top,0px));transform:translateX(-50%);width:min(360px,60vw);z-index:6;pointer-events:none;display:none;font-family:Georgia,serif}#b2bar div.r{margin:3px 0}#b2bar span{display:block;font-size:12px;letter-spacing:2px;color:#e8c8b0;text-shadow:0 0 4px #000}#b2bar i{display:block;height:7px;background:rgba(0,0,0,.6);border:1px solid #5a2a1a}#b2bar i b{display:block;height:100%;background:linear-gradient(#c83020,#6a1008);width:100%}body.cut16 #b2bar{display:none!important}';document.head.appendChild(st);
 const d=document.createElement('div');d.id='b2bar';d.innerHTML='<div class="r" data-t="escritor"><span></span><i><b></b></i></div><div class="r" data-t="lider"><span></span><i><b></b></i></div>';document.body.appendChild(d)}
function b2Bar(){const el=$('b2bar');if(!el)return;let any=0;for(const r of el.children){const t=r.dataset.t,e=S.en.find(q=>q.t==t&&q.hp>0);const f=NET.role=='client'?(S.b2h?S.b2h[t=='escritor'?0:1]/100:1):e?Math.max(0,e.hp)/WP[t].hp:0;
  const on=S.st=='play'&&e&&(e.aw||S.b2a)&&Math.abs(e.x-S.x)+Math.abs(e.z-S.z)<22;r.style.display=on?'block':'none';if(on){any=1;const nm=castTxt(t=='escritor'?'EL ESCRITOR ({D})':'{L}, LÍDER REBELDE').toUpperCase();if(r.firstChild.textContent!==nm)r.firstChild.textContent=nm;r.lastChild.firstChild.style.width=(f*100)+'%';if(e.m.tag2)e.m.tag2.visible=true}}
 el.style.display=any?'block':'none'}
const _v15f18b=v15frame;v15frame=function(){_v15f18b();b2Bar()};
/* sincronización */
const _snx18b=netSnapX;netSnapX=function(W){_snx18b(W);if(S.b2){W.b2=(S.b2w?2:0)|(S.b2l?4:0)|1;const a=S.en.filter(e=>e.t=='escritor'||e.t=='lider');W.b2h=['escritor','lider'].map(t=>{const e=a.find(q=>q.t==t);return e?Math.round(Math.max(0,e.hp)/WP[t].hp*100):0});if(NET.kf===12){const dy=[];for(const e of a)dy.push(e.nid,e.t=='lider'?1:0,Math.round(e.x*100),Math.round(e.z*100));W.dy2=dy}}};
const _naw18b=netApplyW;netApplyW=function(m){if(m.dy2)for(let i=0;i<m.dy2.length;i+=4)if(!NET.enMap.get(m.dy2[i])){spawnSuit(m.dy2[i+2]/100,m.dy2[i+3]/100,m.dy2[i+1]?'lider':'escritor',m.dy2[i]);G++;if(!S.b2){S.b2=1;b2Begin()}}
 _naw18b(m);if(m.b2){if(!S.b2){S.b2=1;b2Begin()}if(m.b2&2)S.b2w=1;if(m.b2&4)S.b2l=1}if(m.b2h)S.b2h=m.b2h};
const _nev18=netEvent;netEvent=function(m){if(NET.role=='client'&&NET.started){if(m.k=='sp2'){if(!NET.enMap.get(m.ni)){spawnSuit(+m.x,+m.z,m.ty=='lider'?'lider':'escritor',m.ni);G++}if(!S.b2){S.b2=1;b2Begin()}return}if(m.k=='b2w'){const e=NET.enMap.get(m.i);if(e){e.aw=1;S.b2a=1}return}}_nev18(m)};
