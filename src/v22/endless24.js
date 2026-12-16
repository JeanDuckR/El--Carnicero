/* ===================== v25: modo Endless (solo y cooperativo) =====================
   Oleadas sin fin en una arena propia (x200-236, z-40..-4, lejos del mapa; z negativa para no activar el patio),
   10 s de descanso entre oleadas, portones por donde entran los enemigos, oleadas especiales cada 5, élites,
   botiquines y munición entre oleadas, enemigos nuevos (corredor, tanque, explosivo, ráfaga) y, desde la oleada 100
   (cada 10), el jefe Skibidi Inodoro. Lobby con vista 3D del cerdo y tienda (skins, sombreros, filos y títulos; 1 moneda
   por oleada superada) y tabla de clasificación local y en línea (/api/cuenta/tabla y /api/cuenta/puntaje).
   Co-op: el anfitrión elige "Endless" en la sala (viaja como dificultad 'endless') y manda todo: aparición de enemigos
   (evento sp24 + lista d24 en los cuadros clave), estado de la oleada (x24 en cada estado), oleada nueva/superada
   (w24/c24), aro del jefe (r24), explosiones (x24e), botiquines (pk24/pg24 y p24). Cada jugador manda su aspecto
   (skin, sombrero, filo y título) en el campo ck de sus mensajes 'p'. */
const EN24={on:0,co:0,w:0,q:[],st:'',tm:0,kills:0,earn:0,d:null,d0:null,base:null,boss:null,bossN:0,sc:0,si:50,cap:12,ring:null,tab:'loc',stab:'skin',from:'',over:0,hudk:'',left:0,bpct:0,th:'',pk:new Map(),pkN:1,gl:0,res:null,ckN:0};
const ENK24='carnicero_endless24',AR24={x0:200,z0:-40,w:36,d:36,h:4.4,g:null,rects:[],gates:[],strip:null,hooks:[]};
/* ---------- tienda: [id, nombre, precio, ...] ---------- */
const SK24=[['rosa','Cerdo clásico',0,0xffffff,0xe8a0a8,0],['carbon','Cerdo carbón',60,0x6a6a78,0x55555f,0],['zombi','Cerdo zombi',80,0x9fd47a,0x8fbf6a,0],['hielo','Cerdo de hielo',80,0x9fd8ff,0x9fd0f0,0],
 ['sangre','Cerdo sangriento',100,0xff6a5a,0xc0392b,0],['oro','Cerdo de oro',150,0xffd24a,0xf2c230,1],['neon','Cerdo neón',180,0xd070ff,0xc050ff,1],['fantasma','Cerdo fantasma',220,0xeef0ff,0xe8ecff,2]];
const HT24=[['nada','Sin sombrero',0],['gorra','Gorra roja',30],['chef','Gorro de chef',45],['vaquero','Sombrero vaquero',60],['casco','Casco de minero',70],['copa','Sombrero de copa',90],['cuernos','Cuernos de demonio',120],['corona','Corona de oro',200],['aureola','Aureola',260]];
const BL24=[['acero','Filo de acero',0,BLADEM.color.getHex()],['rojo','Filo carmesí',50,0xcc2222],['hielo','Filo de hielo',70,0x88ccff],['oro','Filo dorado',90,0xe0b030],['toxico','Filo tóxico',110,0x66ee44],['neon','Filo neón',160,0xff40ff]];
const TI24=[['novato','Novato',0],['rebelde','Rebelde',10],['maton','Matón de corral',20],['superv','Superviviente',35],['valiente','Cerdo valiente',50],['carnicero','El Carnicero',75],
 ['cazador','Cazador de inodoros',100],['leyenda','Leyenda de la matanza',150],['inmortal','Inmortal',220],['rey','Rey del Corral',300],['skib','Rey del Inodoro',-1]];   /* -1: se gana al vencer al Skibidi */
const CAT24={skin:SK24,hat:HT24,blade:BL24,title:TI24};
/* ---------- enemigos nuevos (estadísticas base; se escalan por oleada) ---------- */
WP.corredor={rng:1,dmg:7,cd:34,spd:.066,hp:2};WP.tanque={rng:1.75,dmg:30,cd:120,spd:.02,hp:26};WP.explosivo={rng:1.1,dmg:36,cd:60,spd:.05,hp:2};
WP.rafaga={ranged:1,rng:12,keep:7,dmg:5,cd:22,spd:.03,hp:3};WP.skibidi={rng:2.6,dmg:30,cd:80,spd:.032,hp:300};
['corredor','tanque','explosivo','rafaga','skibidi'].forEach(k=>{WP0[k]=JSON.parse(JSON.stringify(WP[k]))});
const TY24=['basic','club','navaja','cuchillo','mazo','pistola','escopeta','corredor','tanque','explosivo','rafaga','skibidi'];   /* código de tipo para la red */
/* ---------- datos guardados ---------- */
function enD24(){if(EN24.d)return EN24.d;let d=null;try{d=JSON.parse(localStorage.getItem(ENK24))}catch(e){}
 d=d&&typeof d=='object'?d:{};d.coins=d.coins|0;d.tot=d.tot|0;d.own=d.own&&typeof d.own=='object'?d.own:{};d.skin=d.skin||'rosa';d.hat=d.hat||'nada';d.blade=d.blade||'acero';d.title=d.title||'novato';
 d.best=d.best|0;d.bk=d.bk|0;d.boss=d.boss|0;d.loc=Array.isArray(d.loc)?d.loc.slice(0,10):[];return EN24.d=d}
function enSave24(){try{localStorage.setItem(ENK24,JSON.stringify(EN24.d))}catch(e){}}
const enFind24=(cat,id)=>(CAT24[cat]||[]).find(q=>q[0]==id);
function enTitle24(id){const t=enFind24('title',id||enD24().title);return t?t[1]:'Novato'}
function enOwns24(cat,id){const it=enFind24(cat,id),d=enD24();if(!it)return false;return it[2]===0||!!d.own[cat+':'+id]||(id=='skib'&&d.boss>0)}
const enHex24=c=>'#'+('000000'+(c>>>0).toString(16)).slice(-6);
/* ---------- sombreros (primitivas; se ponen en la cabeza del cerdo) ---------- */
function enHat24(id){if(!id||id=='nada')return null;const g=new THREE.Group(),M=(c,o)=>new THREE.MeshStandardMaterial(Object.assign({color:c,roughness:.6},o||{})),add=(geo,m,x,y,z)=>{const o=new THREE.Mesh(geo,m);o.position.set(x||0,y||0,z||0);g.add(o);return o};
 if(id=='gorra'){const m=M(0xc8201a);add(new THREE.SphereGeometry(.17,14,8,0,Math.PI*2,0,Math.PI/2),m,0,.12,0);add(new THREE.BoxGeometry(.24,.02,.16),m,0,.13,.17)}
 else if(id=='chef'){const m=M(0xf4f4f0,{roughness:.9});add(new THREE.CylinderGeometry(.15,.15,.16,14),m,0,.2,0);add(new THREE.SphereGeometry(.19,14,10),m,0,.33,0).scale.set(1,.7,1)}
 else if(id=='vaquero'){const m=M(0x7a5230);add(new THREE.CylinderGeometry(.32,.32,.02,20),m,0,.14,0);add(new THREE.CylinderGeometry(.14,.17,.17,14),m,0,.23,0);add(new THREE.CylinderGeometry(.175,.175,.03,14),M(0x2a1a10),0,.16,0)}
 else if(id=='casco'){const m=M(0xe8c020,{roughness:.4});add(new THREE.SphereGeometry(.19,16,10,0,Math.PI*2,0,Math.PI/2),m,0,.11,0);add(new THREE.CylinderGeometry(.22,.22,.02,18),m,0,.11,0);
  const l=add(new THREE.CylinderGeometry(.04,.045,.05,10),new THREE.MeshBasicMaterial({color:0xfff6c0}),0,.2,.16);l.rotation.x=Math.PI/2}
 else if(id=='copa'){const m=M(0x141418,{roughness:.5});add(new THREE.CylinderGeometry(.28,.28,.02,20),m,0,.14,0);add(new THREE.CylinderGeometry(.15,.15,.3,16),m,0,.3,0);add(new THREE.CylinderGeometry(.152,.152,.04,16),M(0x8a1010),0,.18,0)}
 else if(id=='cuernos'){const m=M(0x8a1010,{roughness:.4,emissive:0x300000});for(const s of[-1,1]){const c=add(new THREE.ConeGeometry(.045,.22,8),m,s*.12,.2,.02);c.rotation.z=-s*.45}}
 else if(id=='corona'){const m=M(0xf2c230,{metalness:.8,roughness:.3,emissive:0x3a2a00});add(new THREE.CylinderGeometry(.16,.16,.08,16,1,true),m,0,.17,0);for(let i=0;i<6;i++){const a=i/6*Math.PI*2;add(new THREE.ConeGeometry(.03,.09,6),m,Math.sin(a)*.15,.25,Math.cos(a)*.15)}
  add(new THREE.SphereGeometry(.025,8,6),new THREE.MeshBasicMaterial({color:0xff2040}),0,.18,.16)}
 else if(id=='aureola'){const r=add(new THREE.TorusGeometry(.17,.022,8,28),new THREE.MeshBasicMaterial({color:0xfff2a0}),0,.38,0);r.rotation.x=Math.PI/2}
 g.name='hat24';return g}
function enSetHat24(head,id,capMesh){if(!head)return;if(head.hat24){head.remove(head.hat24);head.hat24=null}const h=enHat24(id);if(h){head.add(h);head.hat24=h}if(capMesh)capMesh.visible=!h}
/* ---------- aspecto: skin (espejo, mano y compañeros), sombrero y filo ---------- */
let BLP24=null;
/* tiñe solo la piel: el color del cerdo va en los vértices del modelo (person16), así que se cambian los vértices rosados
   multiplicando por skin/rosa (conserva sombras y manchas). La geometría se clona una vez y se guarda el color original. */
const enPk24=new THREE.Color(0xe8a0a8),enC24=new THREE.Color(),enHs24={};
function enSkinGeo24(root,hex){if(root.sk24===hex)return;root.sk24=hex;const t=new THREE.Color(hex),fr=t.r/enPk24.r,fg=t.g/enPk24.g,fb=t.b/enPk24.b;
 root.traverse(o=>{if(!o.isMesh||!o.geometry||!o.geometry.attributes||!o.geometry.attributes.color)return;for(let q=o.parent;q&&q!==root;q=q.parent)if(q.name=='hat24'||q.name=='rp25'||q.name=='sh25')return;   /* ni sombreros ni ropa ni escudos (ropa25.js) */
  let g=o.geometry;if(!g.userData.c024){g=o.geometry=g.clone();g.userData={};const a=g.attributes.color,n=a.count,c0=new Float32Array(n*3),m=new Uint8Array(n);
   for(let i=0;i<n;i++){const r=a.getX(i),gg=a.getY(i),b=a.getZ(i);c0[i*3]=r;c0[i*3+1]=gg;c0[i*3+2]=b;enC24.setRGB(r,gg,b).getHSL(enHs24);if((enHs24.h>.88||enHs24.h<.04)&&enHs24.s>.18&&enHs24.l>.3)m[i]=1}g.userData.c024=c0;g.userData.sk24=m}
  const a=g.attributes.color,c0=g.userData.c024,m=g.userData.sk24;for(let i=0;i<a.count;i++)if(m[i])a.setXYZ(i,Math.min(1,c0[i*3]*fr),Math.min(1,c0[i*3+1]*fg),Math.min(1,c0[i*3+2]*fb));a.needsUpdate=true})}
function enApply24(){try{const d=enD24(),sk=enFind24('skin',d.skin)||SK24[0],bl=enFind24('blade',d.blade)||BL24[0];
 pinkM.color.setHex(sk[4]);enSkinGeo24(av,sk[4]);if(av.head&&av.head.hatId24!==d.hat){enSetHat24(av.head,d.hat);av.head.hatId24=d.hat}
 if(!BLP24){BLP24=BLADEM.clone();BLP24.userData.bl24=1;}
 BLP24.color.setHex(bl[3]);if(BLP24.emissive){if(bl[0]=='acero'){BLP24.emissive.setHex(0x34383e);BLP24.emissiveIntensity=1}   /* acero: un poco de brillo propio para que no se vea negro en lugares oscuros */else{BLP24.emissive.setHex(bl[3]);BLP24.emissiveIntensity=.35}}
 cam.traverse(o=>{if(!o.isMesh||!o.material)return;const m=o.material;if(m===BLADEM)o.material=BLP24;else if(m.userData&&m.userData.skin24)m.color.setHex(sk[4]);else if(m.color&&!m.map&&m.color.getHex()==0xe8a0a8&&m!==pinkM){m.userData.skin24=1;m.color.setHex(sk[4])}})}catch(e){console.warn(e)}}
const enCk24=()=>{const d=enD24();return[d.skin,d.blade,d.hat,d.title].join(',')};
/* el aspecto de cada compañero viaja en sus mensajes 'p' (campo ck, cada ~1,5 s) */
const _ns24=netSend;netSend=function(o){if(o&&o.t=='p'&&(++EN24.ckN%20==1))o.ck=enCk24();return _ns24(o)};
function enPeerLook24(p){const av2=p.av;if(!av2||!p.ck)return;if(av2.ck24===p.ck)return;av2.ck24=p.ck;const[s,,h,t]=String(p.ck).split(',');
 try{const sk=enFind24('skin',s)||SK24[0];if(!av2.cap24)av2.head.children.forEach(c=>{if(c.isMesh&&c.geometry&&c.geometry.type=='CylinderGeometry'&&c.material.color&&c.material.color.getHex()==PCOLH[p.idx%4])av2.cap24=c});
  enSkinGeo24(av2,sk[4]);enSetHat24(av2.head,enFind24('hat',h)?h:'nada',av2.cap24);
  if(av2.tt24){av2.remove(av2.tt24);av2.tt24=null}const ti=enFind24('title',t);if(ti&&t!='novato'){const tg=nameTag(ti[1],'#ffd890');tg.scale.set(1.05,.27,1);tg.position.y=1.8;av2.add(tg);av2.tt24=tg}}catch(e){console.warn(e)}}
const _nps24=netPeerState;netPeerState=function(m){_nps24(m);const p=NET.P.get(m.i);if(p){if(m.ck)p.ck=String(m.ck).slice(0,80);enPeerLook24(p)}};
/* ---------- vista 3D del cerdo en el lobby (se dibuja una vez en un render target) ---------- */
let PV24=null;
function enPreview24(c){if(!c)return;try{if(!PV24){const sc2=new THREE.Scene(),cm=new THREE.PerspectiveCamera(30,150/180,.1,20);sc2.add(new THREE.AmbientLight(0xffffff,.55));const dl=new THREE.DirectionalLight(0xfff0e0,1.25);dl.position.set(1.5,2.5,2.5);sc2.add(dl);
   const rl=new THREE.DirectionalLight(0xff5040,.6);rl.position.set(-2,1,-1.5);sc2.add(rl);PV24={sc:sc2,cm,rt:new THREE.WebGLRenderTarget(300,360),px:new Uint8Array(300*360*4)}}
  enApply24();const P=PV24,par=av.parent,vis=av.visible,pos=av.position.clone(),ry=av.rotation.y,rx=av.rotation.x;
  P.sc.add(av);av.visible=true;av.position.set(0,0,0);av.rotation.set(0,.55,0);try{walkAnim(av,false,false,0)}catch(e){}P.cm.position.set(0,1.2,4.1);P.cm.lookAt(0,.95,0);
  const cc=new THREE.Color();R.getClearColor(cc);const ca=R.getClearAlpha(),rt0=R.getRenderTarget();R.setRenderTarget(P.rt);R.setClearColor(0x000000,0);R.clear();R.render(P.sc,P.cm);R.readRenderTargetPixels(P.rt,0,0,300,360,P.px);R.setRenderTarget(rt0);R.setClearColor(cc,ca);
  if(par)par.add(av);av.visible=vis;av.position.copy(pos);av.rotation.set(rx,ry,0);
  c.width=300;c.height=360;const x=c.getContext('2d'),im=x.createImageData(300,360);for(let y=0;y<360;y++)im.data.set(P.px.subarray((359-y)*1200,(360-y)*1200),y*1200);
  let any=0;for(let i=3;i<im.data.length;i+=4*97)if(im.data[i]){any=1;break}if(!any)throw new Error('vacío');x.putImageData(im,0,0)}
 catch(e){console.warn(e);const d=enD24();c.width=130;c.height=150;enPig24(c,enFind24('skin',d.skin)||SK24[0],enFind24('blade',d.blade)||BL24[0])}}
/* dibujo plano de respaldo si WebGL no puede */
function enPig24(c,sk,bl){const x=c.getContext('2d'),W=c.width,H=c.height;x.clearRect(0,0,W,H);
 const tint=b=>'rgb('+(((b>>16)&255)*((sk[3]>>16)&255)/255|0)+','+(((b>>8)&255)*((sk[3]>>8)&255)/255|0)+','+((b&255)*(sk[3]&255)/255|0)+')',skin=tint(0xe8a0a8),ov=tint(0x2a4a7a),dark=tint(0xb87880);
 x.fillStyle=ov;x.fillRect(W*.3,H*.5,W*.4,H*.42);x.fillStyle=skin;x.fillRect(W*.18,H*.52,W*.12,H*.3);x.fillRect(W*.7,H*.52,W*.12,H*.3);x.fillStyle=ov;x.fillRect(W*.34,H*.9,W*.12,H*.1);x.fillRect(W*.54,H*.9,W*.12,H*.1);
 x.fillStyle=skin;x.beginPath();x.arc(W*.5,H*.34,W*.24,0,7);x.fill();x.beginPath();x.moveTo(W*.3,H*.2);x.lineTo(W*.22,H*.04);x.lineTo(W*.42,H*.14);x.fill();x.beginPath();x.moveTo(W*.7,H*.2);x.lineTo(W*.78,H*.04);x.lineTo(W*.58,H*.14);x.fill();
 x.fillStyle=dark;x.beginPath();x.ellipse(W*.5,H*.4,W*.11,H*.075,0,0,7);x.fill();x.fillStyle='#111';x.beginPath();x.arc(W*.41,H*.3,W*.028,0,7);x.fill();x.beginPath();x.arc(W*.59,H*.3,W*.028,0,7);x.fill();
 x.save();x.translate(W*.86,H*.55);x.rotate(-.5);x.fillStyle=enHex24(bl[3]);x.fillRect(-4,-W*.28,8,W*.3);x.restore()}
/* ---------- estilos, HUD y pantallas ---------- */
{const st=document.createElement('style');st.textContent='#e24h,#e24b,#e24bos,#e24sh,#e24tm{display:none}body.en24 #ms{display:none!important}body.en24.en24on #e24h,body.en24.en24on #e24sh{display:block}body.en24.en24on #e24bos.on,body.en24.en24on #e24tm.on{display:block}'
 +'#e24h{position:fixed;top:8px;left:50%;transform:translateX(-50%);z-index:12;text-align:center;font-family:Georgia,serif;color:#ead9c0;text-shadow:0 2px 6px #000;pointer-events:none;min-width:280px}#e24h b{font-size:26px;letter-spacing:3px;color:#ff6a50}#e24h .th{display:block;font-size:13px;color:#ffb070;letter-spacing:2px}#e24h small{display:block;font-size:13px;opacity:.88}'
 +'#e24h .cd{display:block;font-size:34px;color:#ffd890;margin-top:2px}'
 +'#e24b{position:fixed;left:0;right:0;top:24%;z-index:13;text-align:center;font-family:Georgia,serif;font-size:44px;letter-spacing:5px;color:#ffb090;text-shadow:0 0 18px #b00,0 3px 8px #000;pointer-events:none;opacity:0}#e24b small{display:block;font-size:18px;letter-spacing:2px;color:#ead9c0;margin-top:6px}'
 +'@keyframes e24b{0%{opacity:0;transform:scale(1.25)}12%{opacity:1;transform:scale(1)}78%{opacity:1}100%{opacity:0}}'
 +'#e24bos{position:fixed;top:92px;left:50%;transform:translateX(-50%);width:min(520px,70vw);z-index:12;text-align:center;font-family:Georgia,serif;color:#fff;text-shadow:0 2px 6px #000;pointer-events:none}#e24bos i{display:block;height:12px;background:#2a0a0a;border:1px solid #000;margin-top:3px}#e24bos u{display:block;height:100%;background:linear-gradient(#ff5a3a,#a01808);width:100%}'
 +'#e24tm{position:fixed;left:12px;top:118px;z-index:12;font:13px Georgia,serif;color:#ead9c0;text-shadow:0 1px 4px #000;pointer-events:none;line-height:1.5}#e24tm span{display:block}'
 +'#e24sh{position:fixed;right:14px;top:200px;z-index:12;padding:8px 14px;font:bold 15px Georgia,serif;background:#3a2410cc;color:#ffd890;border:1px solid #a07838;border-radius:6px;cursor:pointer}#e24sh.off{opacity:.45}'
 +'.e24box{width:min(680px,94vw);max-height:56vh;overflow:auto;text-align:left;margin:6px auto}.e24t{display:flex;gap:6px;justify-content:center;margin:6px 0;flex-wrap:wrap}.e24t button{padding:6px 12px;font:15px Georgia,serif;background:#2a1a12;color:#ead9c0;border:1px solid #6a4a30;border-radius:5px;cursor:pointer}.e24t button.on{background:#7a2a18;border-color:#c06040}'
 +'.e24i{display:flex;align-items:center;gap:10px;padding:7px 8px;border-bottom:1px solid #ffffff18}.e24i .sw{width:34px;height:34px;border-radius:50%;border:2px solid #0008;flex:none;display:flex;align-items:center;justify-content:center;font-size:18px}.e24i span{flex:1}.e24i small{display:block;opacity:.7;font-size:12px}.e24i button{padding:6px 12px;font:14px Georgia,serif;background:#3a2410;color:#ffd890;border:1px solid #a07838;border-radius:5px;cursor:pointer;min-width:96px}.e24i button:disabled{opacity:.45;cursor:default}.e24i button.eq{background:#1c4a24;border-color:#4a9a58;color:#cfe;opacity:1}'
 +'.e24r{display:flex;gap:10px;padding:5px 8px;border-bottom:1px solid #ffffff14;font-size:15px}.e24r .p{width:34px;opacity:.7}.e24r .n{flex:1}.e24r .n small{opacity:.65;margin-left:6px}.e24r.me{background:#7a2a1830}.e24ms{opacity:.8;font-size:14px;margin:8px 0;text-align:center}'
 +'.e24top{display:flex;align-items:center;justify-content:center;gap:14px}.e24top canvas{width:125px;height:150px;flex:none}.e24top .inf{text-align:left;font-size:15px;line-height:1.6}';
 document.head.appendChild(st);
 const h=document.createElement('div');h.id='e24h';h.innerHTML='<b></b><span class="th"></span><small></small><span class="cd"></span>';document.body.appendChild(h);
 const b=document.createElement('div');b.id='e24b';document.body.appendChild(b);
 const bs=document.createElement('div');bs.id='e24bos';bs.innerHTML='<span>SKIBIDI INODORO</span><i><u></u></i>';document.body.appendChild(bs);
 const tm=document.createElement('div');tm.id='e24tm';document.body.appendChild(tm);
 const sh=document.createElement('button');sh.id='e24sh';sh.textContent='🛒 Tienda (B)';sh.onclick=()=>enShopRun24();document.body.appendChild(sh)}
function enBanner24(t,s){const b=$('e24b');b.innerHTML=t+(s?'<small>'+s+'</small>':'');b.style.animation='none';void b.offsetWidth;b.style.animation='e24b 2.8s ease-out forwards'}
function enOv24(h){$('ov').style.display='flex';$('ov').innerHTML=h}
function enInfo24(){const d=enD24();return'<div class="inf"><b>'+esc(enTitle24())+'</b><br>Récord: oleada <b>'+d.best+'</b> · '+d.bk+' bajas<br>Monedas: <b>'+d.coins+'</b> 🪙'+(d.boss?'<br>Skibidis vencidos: <b>'+d.boss+'</b>':'')+'</div>'}
function enLobby24(){enOv24('<h1>♾ MODO ENDLESS</h1><p>Oleadas sin fin con 10 segundos de descanso. Cada oleada superada te da 1 🪙. Desde la oleada 100, algo sale del inodoro.</p>'
  +'<div class="e24top"><canvas id="e24pv"></canvas>'+enInfo24()+'</div>'
  +'<div class="mm"><button data-e24="play" class="go">▶ JUGAR SOLO</button><button data-e24="shop">🛒 TIENDA</button><button data-e24="board">🏆 CLASIFICACIÓN</button><button data-mm="back">⬅ VOLVER</button></div>'
  +'<p class="hint2" style="opacity:.75">Para jugar con amigos: Cooperativo → crea una sala → elige el modo Endless.</p>');enPreview24($('e24pv'))}
function enShop24(tab){tab=tab||EN24.stab||'skin';EN24.stab=tab;const d=enD24(),L=CAT24[tab],cur=d[tab];
 const rows=L.map(it=>{const id=it[0],pr=it[2],own=enOwns24(tab,id),eq=cur==id;
  const sw=tab=='skin'?'<div class="sw" style="background:'+enHex24(it[4])+'"></div>':tab=='blade'?'<div class="sw" style="background:'+enHex24(it[3])+'"></div>':tab=='hat'?'<div class="sw" style="background:#2a1e18">🎩</div>':'<div class="sw" style="background:#3a2a20">🏷</div>';
  const b=eq?'<button class="eq" disabled>✔ Puesto</button>':own?'<button data-e24="eq:'+tab+':'+id+'">Ponerme</button>':pr<0?'<button disabled>Vence al Skibidi</button>':'<button data-e24="buy:'+tab+':'+id+'"'+(d.coins<pr?' disabled':'')+'>'+pr+' 🪙</button>';
  return'<div class="e24i">'+sw+'<span>'+it[1]+'<small>'+(eq?'Lo llevas puesto':own?'Tuyo':pr<0?'Se gana al derrotar al jefe Skibidi Inodoro':d.coins<pr?'Te faltan '+(pr-d.coins)+' 🪙':'')+'</small></span>'+b+'</div>'}).join('');
 enOv24('<h1 style="margin-bottom:4px">🛒 TIENDA</h1><div class="e24top"><canvas id="e24pv"></canvas>'+enInfo24()+'</div><div class="e24t">'+[['skin','Skins'],['hat','Sombreros'],['blade','Filos'],['title','Títulos']].map(q=>'<button data-e24="tab:'+q[0]+'"'+(tab==q[0]?' class="on"':'')+'>'+q[1]+'</button>').join('')+'</div>'
  +'<div class="e24box">'+rows+'</div><div class="mm"><button data-e24="lobby" class="go">⬅ Volver al lobby</button></div>');enPreview24($('e24pv'))}
function enMe24(){const s=typeof CU22!='undefined'&&CU22.s;return s&&!s.venc?s.u:''}
function enRows24(L,me){return L.length?L.map((e,i)=>'<div class="e24r'+(me&&e.u==me?' me':'')+'"><span class="p">#'+(i+1)+'</span><span class="n">'+esc(e.u||'Tú')+(e.c>1?' <small>👥'+e.c+'</small>':'')+(e.ti?'<small>'+esc(e.ti)+'</small>':'')+'</span><span>Oleada <b>'+e.ola+'</b></span><span style="opacity:.7">'+e.k+' bajas</span></div>').join(''):'<div class="e24ms">Todavía no hay puntajes.</div>'}
async function enBoard24(tab){tab=tab||EN24.tab||'loc';EN24.tab=tab;const d=enD24(),me=enMe24();
 const head='<h1>🏆 CLASIFICACIÓN</h1><div class="e24t"><button data-e24="btab:loc"'+(tab=='loc'?' class="on"':'')+'>Este aparato</button><button data-e24="btab:net"'+(tab=='net'?' class="on"':'')+'>En línea</button></div>';
 const foot='<div class="mm"><button data-e24="'+(EN24.from=='over'?'over':'lobby')+'" class="go">⬅ Volver</button></div>';
 if(tab=='loc'){enOv24(head+'<div class="e24box">'+enRows24(d.loc.map(e=>({u:me||'Tú',ola:e.ola,k:e.k,ti:e.ti,c:e.c})),'')+'</div>'+foot);return}
 enOv24(head+'<div class="e24box"><div class="e24ms">Conectando con el servidor… (si estaba dormido puede tardar un minuto)</div></div>'+foot);
 let h;try{const j=await cuFetch22('tabla','GET',null,null,null,70000);if(!j.ok)throw j;h='<div class="e24box">'+enRows24(j.tabla||[],me)+'</div>'+(me?'':'<div class="e24ms">Para salir en la tabla en línea inicia sesión en Opciones → Cuenta.</div>')}
 catch(e){h='<div class="e24box"><div class="e24ms">No se pudo cargar la tabla en línea: '+esc((e&&e.mensaje)||'sin conexión')+'</div></div>'}
 if(EN24.tab=='net'&&$('ov').querySelector('.e24ms')&&$('ov').querySelector('[data-e24="btab:net"].on'))enOv24(head+h+foot)}
function enShopRun24(){if(!EN24.on||S.st!='play'||paused||S.down)return;if(EN24.st!='rest'){say('La tienda de armas abre entre oleadas.',120);return}openUI(shopHTML())}
/* ---------- arena: muros, portones por donde entran, cobertura, ganchos con carne, luces de alarma ---------- */
function enBuild24(){if(AR24.g)return;const g=AR24.g=new THREE.Group();g.name='endless24';const{x0,z0,w,d,h}=AR24,cx=x0+w/2,cz=z0+d/2;
 const ft=(()=>{const[c,k]=cv(256,256);k.fillStyle='#4a4a50';k.fillRect(0,0,256,256);for(let i=0;i<3500;i++){k.fillStyle='rgba('+(Math.random()<.5?'0,0,0':'255,255,255')+','+(Math.random()*.07).toFixed(3)+')';k.fillRect(Math.random()*256,Math.random()*256,2,2)}
  k.strokeStyle='rgba(0,0,0,.55)';k.lineWidth=3;k.strokeRect(0,0,256,256);k.strokeStyle='rgba(0,0,0,.25)';k.lineWidth=1;k.beginPath();k.moveTo(128,0);k.lineTo(128,256);k.moveTo(0,128);k.lineTo(256,128);k.stroke();
  for(let i=0;i<3;i++)splat(k,20+Math.random()*216,20+Math.random()*216,4+Math.random()*9,(.35+Math.random()*.35).toFixed(2));   /* manchas como las de la historia (antes óvalos lisos) */
  return toTex(c,9,9)})();
 const wt=(()=>{const[c,k]=cv(256,256);k.fillStyle='#d8d2c4';k.fillRect(0,0,256,256);k.strokeStyle='rgba(60,50,40,.45)';k.lineWidth=2;for(let y=0;y<=256;y+=32){k.beginPath();k.moveTo(0,y);k.lineTo(256,y);k.stroke()}for(let x=0;x<=256;x+=32){k.beginPath();k.moveTo(x,0);k.lineTo(x,256);k.stroke()}
  for(let i=0;i<2500;i++){k.fillStyle='rgba('+(Math.random()<.6?'40,30,20':'255,240,220')+','+(Math.random()*.1).toFixed(3)+')';k.fillRect(Math.random()*256,Math.random()*256,2,2)}
  for(let i=0;i<9;i++)drip25(k,Math.random()*256,Math.random()*110,2+Math.random()*4,40+Math.random()*130,.3+Math.random()*.4);   /* chorreones que se afinan y terminan en gota (antes rectángulos) */
  k.fillStyle='rgba(40,30,20,.5)';k.fillRect(0,200,256,56);return toTex(c,9,1.1)})();
 const fm=new THREE.MeshStandardMaterial({map:ft,roughness:.95,emissive:0xffffff,emissiveMap:ft,emissiveIntensity:.75}),wm=new THREE.MeshStandardMaterial({map:wt,roughness:.9,emissive:0xffffff,emissiveMap:wt,emissiveIntensity:.72}),cm=new THREE.MeshStandardMaterial({color:0x18181c,roughness:1,emissive:0x0c0c10});
 const box=(bw,bh,bd,m,x,y,z)=>{const b=new THREE.Mesh(new THREE.BoxGeometry(bw,bh,bd),m);b.position.set(x,y,z);g.add(b);return b},solid=(x,z,bw,bd,kind)=>{const r=[x-bw/2,z-bd/2,bw,bd];walls.push(r);AR24.rects.push([r,kind])};
 const fl=new THREE.Mesh(new THREE.PlaneGeometry(w,d),fm);fl.rotation.x=-Math.PI/2;fl.position.set(cx,.004,cz);g.add(fl);
 const ce=new THREE.Mesh(new THREE.PlaneGeometry(w,d),cm);ce.rotation.x=Math.PI/2;ce.position.set(cx,h,cz);g.add(ce);
 box(w,h,.4,wm,cx,h/2,z0+.2);box(w,h,.4,wm,cx,h/2,z0+d-.2);box(.4,h,d,wm,x0+.2,h/2,cz);box(.4,h,d,wm,x0+w-.2,h/2,cz);
 walls.push([x0,z0,w,.4],[x0,z0+d-.4,w,.4],[x0,z0,.4,d],[x0+w-.4,z0,.4,d]);
 /* franja de luz de alarma arriba de los muros: ámbar en el descanso y roja durante la oleada */
 const sm=AR24.strip=new THREE.MeshBasicMaterial({color:0xffa040,fog:false});box(w-1,.12,.06,sm,cx,h-.35,z0+.43);box(w-1,.12,.06,sm,cx,h-.35,z0+d-.43);box(.06,.12,d-1,sm,x0+.43,h-.35,cz);box(.06,.12,d-1,sm,x0+w-.43,h-.35,cz);
 /* portones (uno por muro): marco de metal, hueco oscuro con luz roja y una cortina que sube cuando sale alguien */
 const mm=new THREE.MeshStandardMaterial({color:0x4a4c50,metalness:.7,roughness:.45,emissive:0x15161a}),dm=new THREE.MeshStandardMaterial({color:0x2a2a2e,metalness:.6,roughness:.6,emissive:0x0c0c0e}),hm=new THREE.MeshBasicMaterial({color:0x120202});
 for(const[gx,gz,ry]of[[cx,z0+.41,0],[cx,z0+d-.41,Math.PI],[x0+.41,cz,Math.PI/2],[x0+w-.41,cz,-Math.PI/2]]){const G=new THREE.Group();G.position.set(gx,0,gz);G.rotation.y=ry;g.add(G);
  const hole=new THREE.Mesh(new THREE.PlaneGeometry(2.6,3),hm);hole.position.set(0,1.5,.005);G.add(hole);
  for(const s of[-1,1]){const p=new THREE.Mesh(new THREE.BoxGeometry(.3,3.3,.3),mm);p.position.set(s*1.45,1.65,.1);G.add(p)}const top=new THREE.Mesh(new THREE.BoxGeometry(3.2,.35,.3),mm);top.position.set(0,3.3,.1);G.add(top);
  const door=new THREE.Mesh(new THREE.BoxGeometry(2.6,3,.08),dm);door.position.set(0,1.5,.06);G.add(door);
  for(let i=0;i<5;i++){const r=new THREE.Mesh(new THREE.BoxGeometry(2.6,.05,.1),mm);r.position.set(0,.35+i*.6,0);door.add(r)}
  const lm=new THREE.MeshBasicMaterial({color:0x401010,fog:false}),lamp=new THREE.Mesh(new THREE.SphereGeometry(.13,10,8),lm);lamp.position.set(0,3.75,.18);G.add(lamp);
  const nx=Math.sin(ry),nz=Math.cos(ry);AR24.gates.push({x:gx+nx*1.3,z:gz+nz*1.3,door,lm,t:0,open:0})}
 /* cobertura: 4 pilares, pilas de cajas y barriles */
 const pm=new THREE.MeshStandardMaterial({color:0x6a6058,roughness:.9,emissive:0x2a241e}),crm=new THREE.MeshStandardMaterial({map:WOODTX,roughness:.85,emissive:0x2a1c10}),brm=new THREE.MeshStandardMaterial({color:0x7a1a12,roughness:.55,metalness:.3,emissive:0x220604});
 for(const[px,pz]of[[9,9],[27,9],[9,27],[27,27]]){box(2.2,h,2.2,pm,x0+px,h/2,z0+pz);box(2.45,.25,2.45,pm,x0+px,.12,z0+pz);solid(x0+px,z0+pz,2.2,2.2,'p')}
 for(const[px,pz,n]of[[13,15,2],[23,21,2],[15,26,1],[22,11,1],[5,13,1],[31,24,1]]){for(let i=0;i<n;i++){const ox=i*1.15;arCrate25(g,x0+px+ox,0,z0+pz,1.1,(Math.random()-.5)*.08);if(i==0)arCrate25(g,x0+px+ox+.05,1.1,z0+pz+.04,.95,.3)}solid(x0+px+(n-1)*.575,z0+pz,1.1*n+.05,1.15,'c')}
 for(const[px,pz]of[[11,22],[26,15],[18,31],[17,5],[31,7],[5,31]]){arBarrel25(g,x0+px,z0+pz);solid(x0+px,z0+pz,.8,.8,'b')}
 /* rieles con ganchos y carne colgando (no chocan: están arriba) */
 const rm=new THREE.MeshStandardMaterial({color:0x3a3a3e,metalness:.8,roughness:.4}),mt=new THREE.MeshStandardMaterial({map:MEATTX,roughness:.45,emissive:0x2a0808});
 for(const rz of[z0+12.5,z0+23.5]){arRail25(g,cx,h-.5,rz,w-3,h);for(let i=0;i<8;i++){const hx=x0+4+i*4+(rz>cz?2:0),hk=new THREE.Group();hk.position.set(hx,h-.5,rz);g.add(hk);
  arMeat25(hk)   /* quietos: así los 16 canales se unen en 3 mallas en vez de 48 */}}
 /* lámparas del techo y una rejilla en el centro */
 const lm2=new THREE.MeshBasicMaterial({color:0xfff0d0,fog:false});for(let i=0;i<9;i++){const lx=x0+6+(i%3)*12,lz=z0+6+((i/3)|0)*12;arLamp25(g,lx,h,lz,lm2)}
  arBlood25(g);arExtra25(g,solid);   /* modelos de la historia: arena25.js */
 arMerge24(g);scene.add(g);g.updateMatrixWorld(true)}
/* une las piezas fijas de la arena que comparten material en una sola malla por material (de ~100 a ~15 dibujos por cuadro).
   Quedan aparte las cortinas de los portones y los ganchos con carne, que se mueven */
function arMerge24(g){g.updateMatrixWorld(true);const skip=new Set([...AR24.gates.map(G=>G.door),...AR24.hooks]);
 const pass=(root,M0)=>{const by=new Map();
  root.traverse(c=>{if(!c.isMesh||c===root||Array.isArray(c.material))return;for(let q=c;q&&q!==root;q=q.parent)if(skip.has(q)&&q!==root)return;let L=by.get(c.material);if(!L)by.set(c.material,L=[]);L.push(c)});
  for(const[m,L]of by){if(L.length<2)continue;let nv=0,ni=0;const gs=L.map(c=>{const q=c.geometry.clone().applyMatrix4(M0?_m24.multiplyMatrices(M0,c.matrixWorld):c.matrixWorld);if(!q.index){const n=q.attributes.position.count,I=new Uint32Array(n);for(let i=0;i<n;i++)I[i]=i;q.setIndex(new THREE.BufferAttribute(I,1))}nv+=q.attributes.position.count;ni+=q.index.count;return q});
   const P=new Float32Array(nv*3),N=new Float32Array(nv*3),U=new Float32Array(nv*2),I=nv>65535?new Uint32Array(ni):new Uint16Array(ni);let v=0,k=0;
   for(const q of gs){const n=q.attributes.position.count;P.set(q.attributes.position.array,v*3);N.set(q.attributes.normal.array,v*3);if(q.attributes.uv)U.set(q.attributes.uv.array,v*2);const ix=q.index.array;for(let i=0;i<ix.length;i++)I[k+i]=ix[i]+v;k+=ix.length;v+=n;q.dispose()}
   const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.BufferAttribute(P,3));G.setAttribute('normal',new THREE.BufferAttribute(N,3));G.setAttribute('uv',new THREE.BufferAttribute(U,2));G.setIndex(new THREE.BufferAttribute(I,1));G.computeBoundingSphere();
   for(const c of L){c.parent.remove(c);c.geometry.dispose()}const M=new THREE.Mesh(G,m);M.name='ar24m';root.add(M)}};
 pass(g,null);for(const r of skip)pass(r,new THREE.Matrix4().copy(r.matrixWorld).invert())}
const _m24=new THREE.Matrix4();
function enGateAt24(x,z){let b=null,bd=1e9;for(const G of AR24.gates){const d=Math.hypot(G.x-x,G.z-z);if(d<bd){bd=d;b=G}}return bd<4?b:null}
function enGateOpen24(G){if(!G)return;G.t=90;G.open=Math.max(G.open,.01);G.lm.color.setHex(0xff2010)}
/* ---------- enemigos ---------- */
/* aro y rombo de las élites: una geometría y un material para todas (antes uno nuevo por enemigo) */
const ELG24={r:new THREE.RingGeometry(.42,.55,24),rm:new THREE.MeshBasicMaterial({color:0xff2a10,transparent:true,opacity:.75,side:THREE.DoubleSide,depthWrite:false}),g:new THREE.OctahedronGeometry(.07),gm:new THREE.MeshBasicMaterial({color:0xff3020})};
const EL24={corredor:['navaja',.92],tanque:['mazo',1.42],explosivo:['basic',1.02],rafaga:['pistola',1]};
/* crea el cuerpo (anfitrión, solo y clientes); en red el número lo pone el anfitrión */
function enMake24(x,z,t,nid,el){const L=EL24[t];let e;
 if(t=='skibidi')e=mkSk24(x,z);else{e=mkEn(x,z,L?L[0]:t);e.t=t;e.m.scale.setScalar((L?L[1]:1)*(el?1.12:1));
  /* la ropa de corredor, tanque, explosivo y ráfaga (y la luz del explosivo) la pone ropa25.js */
  if(el){e.el=1;const r=new THREE.Mesh(ELG24.r,ELG24.rm);r.rotation.x=-Math.PI/2;r.position.y=.04;e.m.add(r);e.aura=r;
   const cr=new THREE.Mesh(ELG24.g,ELG24.gm);cr.position.y=2.15;e.m.add(cr);e.gem=cr}}
 e.en24=1;e.nid=nid;e.al=9999;e.m.position.set(x,0,z);S.en.push(e);NET.enMap.set(nid,e);objs.push(e.m);try{FX15.puff(x,z,8)}catch(er){}enGateOpen24(enGateAt24(x,z));
 if(t=='skibidi'){EN24.boss=e;$('e24bos').classList.add('on')}return e}
function mk24(x,z,t,hpM,el){const e=enMake24(x,z,t,NET.nidN++,el);e.hp=WP[t].hp*(hpM||1)*(el?2.5:1);e.mhp=e.hp;
 if(NET.role=='host')netSend({t:'e',k:'sp24',i:e.nid,y:TY24.indexOf(t),x:nr2(x),z:nr2(z),l:el?1:0});return e}
/* oleadas especiales cada 5 (antes del jefe) */
const TH24=[['ESTAMPIDA',[['corredor',6],['navaja',2]]],['LLUVIA DE PLOMO',[['pistola',3],['rafaga',3],['escopeta',2],['basic',1]]],['FUEGOS ARTIFICIALES',[['explosivo',5],['corredor',2],['basic',1]]],['CARNICEROS PESADOS',[['mazo',4],['tanque',2],['club',2]]]];
function enTheme24(n){return n%5==0&&!(n>=100&&n%10==0)?TH24[(n/5-1)%4]:null}
function enPick24(n,th){let w;if(th)w=th[1];else{w=[['basic',5],['club',3],['navaja',3]];if(n>=3)w.push(['corredor',3+n/6],['cuchillo',2]);if(n>=5)w.push(['pistola',2]);if(n>=6)w.push(['explosivo',2]);if(n>=8)w.push(['mazo',2],['escopeta',2]);if(n>=10)w.push(['tanque',1+(n-10)/12],['rafaga',2])}
 let s=0;w.forEach(q=>s+=q[1]);let r=Math.random()*s;for(const q of w){r-=q[1];if(r<=0)return q[0]}return w[0][0]}
function enPlayers24(){const L=[];if(S.st=='play')L.push(S);if(NET.role=='host'){const now=performance.now();for(const p of NET.P.values())if(now-p.seen<4000&&p.x!=null)L.push(p)}return L}
/* sale por el portón más lejos de los jugadores (uno de los dos más lejanos, al azar) */
function enGateSpot24(){const P=enPlayers24(),gs=AR24.gates.map(G=>{let m=1e9;for(const p of P)m=Math.min(m,Math.hypot(p.x-G.x,p.z-G.z));return[m,G]}).sort((a,b)=>b[0]-a[0]);const G=gs[Math.random()<.65?0:1][1];
 for(let i=0;i<12;i++){const x=G.x+(Math.random()-.5)*2,z=G.z+(Math.random()-.5)*2;if(!hit(x,z,.45))return[x,z]}return[G.x,G.z]}
function enSpawn24(t){const A=EN24,n=A.w,np=1+NET.P.size,hm=Math.min(12,1+.07*(n-1))*(1+.25*(np-1)),[x,z]=enGateSpot24();
 if(t=='skibidi'){const e=mk24(x,z,t,1);e.mhp=e.hp=WP.skibidi.hp*(1+.6*A.bossN)*Math.min(12,1+.04*(n-100))*(1+.5*(np-1));A.bossN++;e.fc=300;e.sm=420;return e}
 const el=n>=12&&t!='explosivo'&&Math.random()<Math.min(.25,(n-10)*.012);return mk24(x,z,t,hm,el)}
/* ---------- el jefe: Skibidi Inodoro (inodoro con una cabeza cantando; diseño propio) ---------- */
function skFace24(){const[c,k]=cv(1024,512);k.fillStyle='#e3b996';k.fillRect(0,0,1024,512);
 const g=k.createLinearGradient(0,0,0,512);g.addColorStop(0,'rgba(0,0,0,.18)');g.addColorStop(.5,'rgba(0,0,0,0)');g.addColorStop(1,'rgba(0,0,0,.25)');k.fillStyle=g;k.fillRect(0,0,1024,512);
 k.fillStyle='#2a1a10';k.fillRect(0,0,1024,120);k.beginPath();k.ellipse(256,120,150,38,0,0,7);k.fill();
 for(const s of[-1,1]){const ex=256+s*52;k.fillStyle='#fff';k.beginPath();k.ellipse(ex,215,27,22,0,0,7);k.fill();k.fillStyle='#1a1a1a';k.beginPath();k.arc(ex+s*2,217,10,0,7);k.fill();k.fillStyle='#fff';k.beginPath();k.arc(ex+s*2-3,213,3,0,7);k.fill();
  k.strokeStyle='#2a1a10';k.lineWidth=9;k.lineCap='round';k.beginPath();k.moveTo(ex-s*30,172+s*6);k.lineTo(ex+s*28,168-s*6);k.stroke()}
 k.fillStyle='#d09878';k.beginPath();k.ellipse(256,268,13,20,0,0,7);k.fill();
 k.fillStyle='#4a0a0a';k.beginPath();k.ellipse(256,345,56,48,0,0,7);k.fill();k.fillStyle='#fff';k.fillRect(212,308,88,17);k.fillStyle='#d06070';k.beginPath();k.ellipse(256,372,34,20,0,0,7);k.fill();
 k.fillStyle='rgba(210,90,80,.35)';for(const s of[-1,1]){k.beginPath();k.ellipse(256+s*92,290,24,15,0,0,7);k.fill()}
 const t=new THREE.CanvasTexture(c);t.anisotropy=4;return t}
function mkSk24(x,z){const g=new THREE.Group(),body=new THREE.Group();g.add(body);g.body=body;
 const E=()=>new THREE.Group();g.aL=E();g.aR=E();g.aLf=E();g.aRf=E();g.lL=E();g.lR=E();g.lLs=E();g.lRs=E();g.ph=Math.random()*6;
 const por=new THREE.MeshStandardMaterial({color:0xf4f4ee,roughness:.22,metalness:.08,emissive:0x22221e}),chr=new THREE.MeshStandardMaterial({color:0xc8ccd0,metalness:.9,roughness:.25}),wat=new THREE.MeshStandardMaterial({color:0x2a6a8a,roughness:.1,emissive:0x0a2a3a});
 const add=(geo,m,px,py,pz)=>{const o=new THREE.Mesh(geo,m);o.position.set(px,py,pz);body.add(o);return o};
 add(new THREE.CylinderGeometry(.5,.62,.5,18),por,0,.25,0);add(new THREE.CylinderGeometry(.74,.5,.62,22),por,0,.8,.05);add(new THREE.TorusGeometry(.72,.09,8,24).rotateX(Math.PI/2),por,0,1.12,.05);
 add(new THREE.CylinderGeometry(.66,.66,.04,22),wat,0,1.0,.05);add(new THREE.BoxGeometry(1.0,1.0,.42),por,0,1.35,-.66);add(new THREE.BoxGeometry(1.08,.1,.5),por,0,1.9,-.66);add(new THREE.BoxGeometry(.16,.1,.1),chr,.4,1.78,-.4);
 const hd=new THREE.Group();hd.position.set(0,1.5,.08);body.add(hd);g.head=hd;const sk=new THREE.Mesh(new THREE.SphereGeometry(.46,24,18),new THREE.MeshStandardMaterial({map:skFace24(),roughness:.75}));hd.add(sk);g.sk=sk;
 for(const s of[-1,1]){const ea=new THREE.Mesh(new THREE.SphereGeometry(.1,8,6),new THREE.MeshStandardMaterial({color:0xe3b996,roughness:.8}));ea.position.set(s*.45,0,0);ea.scale.set(.5,1,.8);hd.add(ea)}
 g.scale.setScalar(1.55);scene.add(g);
 return{x:x,z:z,t:'skibidi',hp:WP.skibidi.hp,cd:60,atk:0,w:0,m:g}}
const SKN24=[392,440,523,440,392,330,392,440,523,659,523,440,392,330,294,330];
/* aro de la descarga: lo dibujan todos; el daño lo decide el anfitrión */
/* aro de aviso del jefe: se crea una sola vez y se reutiliza (antes cada descarga creaba otro y el viejo quedaba en memoria) */
let RG24=null;function enRing24(b){const A=EN24;b.fl=70;if(A.ring){scene.remove(A.ring);A.ring=null}const R=5.5;
 if(!RG24){const gr=new THREE.Group(),D=THREE.DoubleSide,m1=new THREE.MeshBasicMaterial({color:0xff3010,transparent:true,opacity:.9,side:D,depthWrite:false}),m2=new THREE.MeshBasicMaterial({color:0xff4a20,transparent:true,opacity:.4,side:D,depthWrite:false});
  const o=new THREE.Mesh(new THREE.RingGeometry(R-.3,R,48),m1),f=new THREE.Mesh(new THREE.CircleGeometry(R,40),m2);o.rotation.x=f.rotation.x=-Math.PI/2;o.position.y=.06;f.position.y=.055;gr.add(o,f);gr.userData.f=f;RG24=gr}
 RG24.userData.f.scale.setScalar(.02);RG24.position.set(b.x,0,b.z);scene.add(RG24);A.ring=RG24;
 say('¡SKIBIDI va a tirar la cadena! ¡Sal del círculo!',90);snd(110,.3,.1)}
function enBoom24(x,z,big){try{FX15.puff(x,z,big?14:16)}catch(er){}const d=Math.hypot(S.x-x,S.z-z);snd(big?60:55,.4,Math.max(.03,.16-d*.006));if(d<10)S.shk=Math.max(S.shk||0,big?18:14)}
/* parte visual del jefe (todos) */
function enSkVis24(b){const t=S.t,m=b.m;if(m.head){m.head.position.y=1.5+Math.sin(t*.16)*.05;m.head.rotation.z=Math.sin(t*.12)*.22;m.head.rotation.x=Math.sin(t*.3)*.08}
 if(t%12==0&&Math.hypot(S.x-b.x,S.z-b.z)<30)snd(SKN24[(t/12|0)%SKN24.length]*.5,.1,.04);
 const A=EN24;if(b.fl>0&&A.ring){b.fl--;A.ring.position.set(b.x,0,b.z);A.ring.userData.f.scale.setScalar(Math.max(.02,1-b.fl/70));if(b.fl==0){scene.remove(A.ring);A.ring=null;enBoom24(b.x,b.z,1)}}}
/* lógica del jefe (anfitrión o solo) */
function enSkTick24(b){const A=EN24,P=enPlayers24().filter(p=>!p.down);let d=1e9;for(const p of P)d=Math.min(d,Math.hypot(p.x-b.x,p.z-b.z));
 if(!b.rage&&b.hp<b.mhp*.5){b.rage=1;WP.skibidi.spd=A.base.skibidi.spd*1.4;enBanner24('SKIBIDI SE ENFURECE','corre y llama a más ayuda');snd(80,.5,.12);if(NET.role=='host')netSend({t:'e',k:'b24',m:'r'})}
 if(b.fl==1){for(const p of P)if(Math.hypot(p.x-b.x,p.z-b.z)<5.5){FX22.nolos=1;try{hurtP(p,WP.skibidi.dmg*1.3,b)}finally{FX22.nolos=0}}}
 if(!(b.fl>0)&&--b.fc<=0&&d<17){b.fc=b.rage?300:430;enRing24(b);if(NET.role=='host')netSend({t:'e',k:'r24',i:b.nid})}
 if(--b.sm<=0&&A.st=='fight'){b.sm=b.rage?380:560;for(let i=0;i<(b.rage?5:3);i++){const a=Math.random()*6.28,x=b.x+Math.cos(a)*2.4,z=b.z+Math.sin(a)*2.4;if(!hit(x,z,.5))mk24(x,z,'corredor',Math.min(12,1+.07*(A.w-1)))}}}
/* ---------- botiquines y munición entre oleadas ---------- */
/* botiquines y cajas de munición: piezas y materiales compartidos (antes cada uno creaba los suyos y nunca se liberaban) */
let PKG24=null;function pkG24(){if(PKG24)return PKG24;const D=THREE.DoubleSide,ex=(w,h,r,dp,bv)=>{const g=new THREE.ExtrudeGeometry(roundRect(w,h,r),{depth:dp,bevelEnabled:!!bv,bevelThickness:bv||0,bevelSize:bv||0,bevelSegments:2,curveSegments:4});g.translate(0,0,-dp/2);return g};
 /* botiquín: maletín metálico esmaltado con cruz en relieve, asa y cierres */
 const kb=ex(.46,.3,.05,.26,.012);kb.translate(0,.17,0);
 const cr=[];for(const z of[.142,-.142]){cr.push(new THREE.BoxGeometry(.17,.05,.012).translate(0,.17,z),new THREE.BoxGeometry(.05,.17,.012).translate(0,.17,z))}
 const km=[tube([[-.1,.33,0],[-.09,.4,0],[0,.42,0],[.09,.4,0],[.1,.33,0]],.012,PERF?8:14),new THREE.BoxGeometry(.04,.05,.02).translate(-.14,.3,.14),new THREE.BoxGeometry(.04,.05,.02).translate(.14,.3,.14),new THREE.BoxGeometry(.47,.012,.27).translate(0,.24,0)];
 /* caja de munición: cajón de tablas con esquinas de metal (el de la historia) y balas de latón encima */
 const ab=crateMesh(.4),aw=[],ar=[];ab.children.forEach((m,i)=>(i?ar:aw).push(m.geometry.clone()));
 const bu=[],tip=[];for(let i=0;i<5;i++){const x=(i-2)*.065,b=lathe([[0,0],[.018,0],[.018,.005],[.016,.008],[.016,.09],[0,.09]],PERF?6:10);b.translate(x,.4,0);bu.push(b);tip.push(lathe([[.016,0],[.014,.02],[.008,.04],[0,.05]],PERF?6:10).translate(x,.49,0))}
 return PKG24={kb,cr:mergeGeos(cr),km:mergeGeos(km),aw:mergeGeos(aw),ar:mergeGeos(ar),bu:mergeGeos(bu),tip:mergeGeos(tip),ri:new THREE.RingGeometry(.35,.45,24),
  mv:new THREE.MeshStandardMaterial({color:0xf2f2ee,roughness:.35,metalness:.15,emissive:0x3a3a3a}),cv:new THREE.MeshStandardMaterial({color:0xd01010,roughness:.5,emissive:0x400404}),
  mk:arM25(M15('steel'),0x3a3c40,1),mw:arM25(WOODM,0x56483a,1),mr:arM25(RUSTM,0x4a3a30,1),
  br:new THREE.MeshStandardMaterial({color:0xd8a840,metalness:.85,roughness:.3,emissive:0x3a2808}),tp:new THREE.MeshStandardMaterial({color:0xc06a3a,metalness:.8,roughness:.35,emissive:0x2a1004}),
  rv:new THREE.MeshBasicMaterial({color:0x40ff60,transparent:true,opacity:.6,side:D,depthWrite:false}),rb:new THREE.MeshBasicMaterial({color:0xffd040,transparent:true,opacity:.6,side:D,depthWrite:false})}}
function enPkMake24(id,x,z,k){const A=EN24;if(A.pk.has(id))return;const P=pkG24(),g=new THREE.Group();g.position.set(x,0,z);
 const bx=new THREE.Group();bx.position.y=.04;g.add(bx);const M=(geo,m)=>{const o=new THREE.Mesh(geo,m);bx.add(o);return o};
 if(k=='v'){M(P.kb,P.mv);M(P.cr,P.cv);M(P.km,P.mk)}else{M(P.aw,P.mw);M(P.ar,P.mr);M(P.bu,P.br);M(P.tip,P.tp)}
 const ring=new THREE.Mesh(P.ri,k=='v'?P.rv:P.rb);ring.rotation.x=-Math.PI/2;ring.position.y=.03;g.add(ring);
 g.userData.dyn=1;scene.add(g);A.pk.set(id,{id,x,z,k,m:g,bx})}
function enPkDel24(id){const A=EN24,p=A.pk.get(id);if(!p)return;scene.remove(p.m);A.pk.delete(id)}
function enPkUse24(k){if(k=='v'){S.hp=Math.min(S.mhp,S.hp+S.mhp*.4);say('+40 % de vida.',120);snd(700,.12,.06)}
 else{let any=0;if(S.owned&&S.owned.pistola){S.ammo.pistola+=12;any=1}if(S.owned&&S.owned.escopeta){S.ammo.escopeta+=6;any=1}say(any?'Munición recogida.':'Munición: compra una pistola o escopeta en la tienda (B).',150);snd(900,.08,.05)}}
function enPkSpawn24(){const A=EN24,np=1+NET.P.size;for(let i=0;i<1+np;i++){const k=i==0?'b':'v';for(let j=0;j<30;j++){const x=AR24.x0+3+Math.random()*(AR24.w-6),z=AR24.z0+3+Math.random()*(AR24.d-6);if(hit(x,z,.6))continue;const id=A.pkN++;enPkMake24(id,x,z,k);
  if(NET.role=='host')netSend({t:'e',k:'pk24',i:id,x:nr2(x),z:nr2(z),o:k});break}}
 while(A.pk.size>8){const f=A.pk.keys().next().value;enPkDel24(f);if(NET.role=='host')netSend({t:'e',k:'pg24',i:f,w:-1})}}
/* ---------- oleadas ---------- */
function enScale24(n){const A=EN24,B=A.base;if(!B)return;const dm=Math.min(4,1+.035*(n-1)),sm=Math.min(1.35,1+.004*(n-1));for(const t in WP){if(!B[t])continue;WP[t].dmg=B[t].dmg*dm;if(t!='skibidi'||!(A.boss&&A.boss.rage))WP[t].spd=B[t].spd*sm}}
function enWaveFx24(n,tot,th,boss){const A=EN24;A.w=n;A.st='fight';A.th=th||'';enBanner24('OLEADA '+n,boss?'¡SKIBIDI INODORO!':th?'Oleada especial: '+th:tot+' enemigos');
 snd(boss?70:140,.7,.1);setTimeout(()=>snd(boss?60:120,.8,.09),350);AR24.strip&&AR24.strip.color.setHex(0xff2010)}
function enWave24(n){const A=EN24,d=enD24(),np=1+NET.P.size,th=enTheme24(n);if(n>d.best){d.best=n;enSave24()}enScale24(n);
 const total=Math.min(150,Math.round((5+Math.floor(n*1.3))*(1+.5*(np-1))));A.q=[];for(let i=0;i<total;i++)A.q.push(enPick24(n,th));
 A.cap=Math.min(10+(n>>1)+4*(np-1),cfg.touch?22:34);A.si=Math.max(16,50-n);A.sc=30;
 const boss=n>=100&&n%10==0;if(boss)A.q.unshift('skibidi');
 enWaveFx24(n,total,th&&th[0],boss);if(NET.role=='host')netSend({t:'e',k:'w24',n,c:total,h:th?th[0]:'',b:boss?1:0})}
/* al borrar un cadáver también se libera su malla (cada enemigo tiene la suya) y su esqueleto: antes quedaban en la memoria
   de la tarjeta y en una partida larga se acumulaban miles. Las geometrías compartidas llevan userData.sh24 y no se tocan */
function enDisp24(q){try{q.m.traverse(o=>{if(o.isSkinnedMesh&&o.skeleton&&o.skeleton.dispose)o.skeleton.dispose();const g=o.geometry;if(g&&!(g.userData&&g.userData.sh24))g.dispose()})}catch(e){}}
function enCleanDead24(all){const L=S.dead||[];while(L.length>(all?0:10)){const q=L.shift();try{scene.remove(q.m);enDisp24(q);if(q.bl){scene.remove(q.bl);const i=objs.indexOf(q.bl);if(i>=0)objs.splice(i,1)}const j=objs.indexOf(q.m);if(j>=0)objs.splice(j,1)}catch(e){}}}
/* oleada superada: lo que le pasa a cada jugador (anfitrión, solo y clientes) */
function enClearFx24(n){const A=EN24,d=enD24();A.st='rest';A.tm=600;A.earn++;d.coins++;d.tot++;if(n>d.best)d.best=n;enSave24();
 if(S.down){S.down=false;S.hp=Math.max(30,Math.round(S.mhp*.35));S.inv=90;say('Sobreviviste a la oleada: vuelves a levantarte.',200)}else S.hp=Math.min(S.mhp,S.hp+S.mhp*.35);
 enCleanDead24(1);AR24.strip&&AR24.strip.color.setHex(0xffa040);
 enBanner24('OLEADA '+n+' SUPERADA','+1 🪙 · siguiente en 10 s · tienda abierta (B)');snd(660,.15,.06);setTimeout(()=>snd(880,.2,.06),130)}
function enClear24(){const A=EN24;enClearFx24(A.w);enPkSpawn24();if(NET.role=='host')netSend({t:'e',k:'c24',n:A.w})}
/* ---------- HUD y minimapa ---------- */
function enHud24(){const A=EN24,h=$('e24h'),rest=A.st=='rest',cd=rest?Math.ceil(A.tm/60):0,left=NET.role=='client'?A.left:S.en.length+A.q.length,k=[A.st,A.w,A.kills,left,cd,enD24().coins,S.coins,A.th,NET.P.size].join('|');
 if(A.boss)$('e24bos').querySelector('u').style.width=Math.max(0,NET.role=='client'?A.bpct:A.boss.hp/A.boss.mhp*100)+'%';
 if(NET.role!='off'){let t='';const me='<span style="color:'+PCOL[NET.idx%4]+'">■ Tú'+(S.down?' (caído)':'')+'</span>';t=me;for(const p of NET.P.values())t+='<span style="color:'+PCOL[p.idx%4]+'">■ '+esc(p.n)+(p.down?' (caído)':'')+'</span>';const tm=$('e24tm');if(tm.innerHTML!=t)tm.innerHTML=t;tm.classList.add('on')}else $('e24tm').classList.remove('on');
 $('e24sh').classList.toggle('off',!rest);
 if(A.hudk==k)return;A.hudk=k;
 h.children[0].textContent=rest&&A.w==0?'PREPÁRATE':'OLEADA '+A.w;h.children[1].textContent=!rest&&A.th?'★ '+A.th+' ★':'';
 h.children[2].textContent=(rest?'Descanso':'Enemigos: '+left)+' · Bajas: '+A.kills+' · Lobby: '+enD24().coins+' 🪙';
 h.children[3].textContent=rest&&cd<=5?cd:''}
const _dmo24=drawMapOn;drawMapOn=function(c,x0,z0,sc,full){if(!(EN24.on&&S.x>AR24.x0-5))return _dmo24(c,x0,z0,sc,full);const g=c.getContext('2d'),W=c.width,H=c.height,X=v=>(v-x0)*sc,Z=v=>(v-z0)*sc;
 g.fillStyle='#0b0707';g.fillRect(0,0,W,H);g.fillStyle='#2a2422';g.fillRect(X(AR24.x0),Z(AR24.z0),AR24.w*sc,AR24.d*sc);g.strokeStyle='#8a7a6a';g.lineWidth=2;g.strokeRect(X(AR24.x0),Z(AR24.z0),AR24.w*sc,AR24.d*sc);
 for(const[r,k]of AR24.rects){g.fillStyle=k=='p'?'#6a6058':k=='c'?'#7a5a30':k=='t'?'#8a8e94':'#7a2a20';g.fillRect(X(r[0]),Z(r[1]),r[2]*sc,r[3]*sc)}
 for(const G of AR24.gates){g.fillStyle=G.t>0?'#ff3020':'#6a2020';g.beginPath();g.arc(X(G.x),Z(G.z),Math.max(3,sc*.35),0,7);g.fill()}
 for(const p of EN24.pk.values()){g.fillStyle=p.k=='v'?'#40ff60':'#ffd040';g.fillRect(X(p.x)-3,Z(p.z)-3,6,6)}
 for(const e of S.en){g.fillStyle=e.t=='skibidi'?'#ffffff':e.el?'#ff8040':'#e02020';g.beginPath();g.arc(X(e.x),Z(e.z),e.t=='skibidi'?5:Math.max(2,sc*.18),0,7);g.fill()}
 for(const p of NET.P.values()){g.fillStyle=p.down?'#999':PCOL[p.idx%4];g.beginPath();g.arc(X(p.x),Z(p.z),Math.max(3.5,sc*.3),0,7);g.fill()}
 g.save();g.translate(X(S.x),Z(S.z));g.rotate(-yaw);g.fillStyle='#fff';g.beginPath();g.moveTo(0,-6);g.lineTo(4,4);g.lineTo(-4,4);g.fill();g.restore()};
const _v8f24=v8frame;v8frame=function(){_v8f24();if(!EN24.on)return;const el=$('inv');if(el&&el.dataset.e24!==el.innerHTML){el.innerHTML=el.innerHTML.replace(/ · 📜 .*$/,' · ♾ Endless');el.dataset.e24=el.innerHTML}};
const _om24=openMap;openMap=function(){if(EN24.on){say('En la arena no hay mapa grande: mira el minimapa.',120);return}return _om24()};
/* ---------- tick: lógica (anfitrión o solo) y parte visual (todos) ---------- */
function enTick24(){const A=EN24;
 if(S.en.some(e=>!e.en24)){S.en.filter(e=>!e.en24).forEach(e=>{try{scene.remove(e.m)}catch(er){}NET.enMap.delete(e.nid)});S.en=S.en.filter(e=>e.en24)}
 for(const e of S.en)e.al=150;
 if(A.st=='rest'){if(--A.tm<=0)enWave24(A.w+1);else if(A.tm<=180&&A.tm%60==0)snd(500,.1,.05)}
 else if(A.st=='fight'){if(A.q.length&&S.en.length<A.cap){if(--A.sc<=0){enSpawn24(A.q.shift());A.sc=A.si}}else if(A.sc<1)A.sc=1;if(!A.q.length&&!S.en.length)enClear24()}
 const P=enPlayers24().filter(p=>!p.down);
 for(const e of S.en){if(e.t=='explosivo'&&!e.boom){let near=null,nd=1e9;for(const p of P){const d=Math.hypot(p.x-e.x,p.z-e.z);if(d<nd){nd=d;near=p}}e.bd=nd;
   if(nd<1.5){e.boom=1;e.hp=0;FX22.nolos=1;try{for(const p of P)if(Math.hypot(p.x-e.x,p.z-e.z)<3.2)hurtP(p,WP.explosivo.dmg,e)}finally{FX22.nolos=0}enBoom24(e.x,e.z,0);if(NET.role=='host')netSend({t:'e',k:'x24e',x:nr2(e.x),z:nr2(e.z)})}}}
 if(A.boss)enSkTick24(A.boss)}
function enVis24(){const A=EN24,t=S.t;
 for(const e of S.en){if(e.lamp){const d=e.bd!=null?e.bd:Math.hypot(S.x-e.x,S.z-e.z);e.lamp.visible=((t>>(d<4?2:4))&1)==0}if(e.aura){e.aura.material.opacity=.45+.3*Math.sin(t*.2);if(e.gem)e.gem.rotation.y+=.08}}
 if(A.boss&&A.boss.hp>0)enSkVis24(A.boss);
 for(const G of AR24.gates){if(G.t>0){G.t--;G.open=Math.min(1,G.open+.06)}else if(G.open>0){G.open=Math.max(0,G.open-.03);if(G.open==0)G.lm.color.setHex(0x401010)}G.door.position.y=1.5+G.open*2.6;if(G.t>0)G.lm.color.setHex((t>>3)&1?0xff2010:0x601010)}
 if(AR24.strip&&A.st=='fight'){const k=.55+.45*Math.sin(t*.12);AR24.strip.color.setRGB(k,.08*k,.04*k)}
 for(const hk of AR24.hooks)hk.rotation.z=Math.sin(t*.02+hk.position.x)*.05;
 for(const p of A.pk.values()){p.bx.rotation.y+=.03;p.m.visible=Math.hypot(p.x-S.x,p.z-S.z)<20;
  if(!S.down&&!p.req&&Math.hypot(p.x-S.x,p.z-S.z)<1.1){if(NET.role=='client'){p.req=1;netSend({t:'a',k:'pk24',id:p.id,x:nr2(S.x),z:nr2(S.z)});setTimeout(()=>{p.req=0},1500)}else{enPkUse24(p.k);enPkDel24(p.id);if(NET.role=='host')netSend({t:'e',k:'pg24',i:p.id,w:NET.id})}}}
 if(t%60==0)enApply24();
 if(t%30==0)enCleanDead24(0);
 if(t%6==0)enHud24()}
const _upd24=upd;upd=function(){if(EN24.on&&S.st=='play'&&(!paused||NET.role!='off')){try{if(NET.role!='client')enTick24();enVis24()}catch(e){console.warn(e)}}_upd24()};
/* ---------- red ---------- */
const _nsx24=netSnapX;netSnapX=function(W){_nsx24(W);if(!EN24.on)return;const A=EN24,b=A.boss;
 W.x24=[A.w,A.st=='rest'?0:1,Math.max(0,A.tm|0),S.en.length+A.q.length,A.kills,b?Math.round(Math.max(0,b.hp)/b.mhp*100):-1];
 if(NET.kf===12){const d=[];for(const e of S.en)if(e.en24)d.push(e.nid,TY24.indexOf(e.t),Math.round(e.x*100),Math.round(e.z*100),e.el?1:0);W.d24=d;const pk=[];for(const p of A.pk.values())pk.push(p.id,p.k=='v'?0:1,Math.round(p.x*100),Math.round(p.z*100));W.p24=pk}};
const _naw24=netApplyW;netApplyW=function(m){_naw24(m);if(!EN24.on)return;const A=EN24;
 if(m.x24){const x=m.x24;A.w=x[0];A.st=x[1]?'fight':'rest';A.tm=x[2];A.left=x[3];A.kills=x[4];A.bpct=x[5];if(x[5]<0&&A.boss){A.boss=null;$('e24bos').classList.remove('on')}}
 if(m.d24)for(let i=0;i<m.d24.length;i+=5)if(!NET.enMap.get(m.d24[i])){const e=enMake24(m.d24[i+2]/100,m.d24[i+3]/100,TY24[m.d24[i+1]]||'basic',m.d24[i],m.d24[i+4]);e.tx=e.x;e.tz=e.z}
 if(m.p24){const keep=new Set();for(let i=0;i<m.p24.length;i+=4){keep.add(m.p24[i]);enPkMake24(m.p24[i],m.p24[i+2]/100,m.p24[i+3]/100,m.p24[i+1]?'b':'v')}for(const id of[...A.pk.keys()])if(!keep.has(id))enPkDel24(id)}};
const _nev24=netEvent;netEvent=function(m){if(m.k=='m24'){if(NET.role=='client'){NET.diff=m.d=='endless'?'endless':'normal';if(!NET.started&&$('ov').querySelector('.cw2'))lobby()}return}
 if(!EN24.on||NET.role!='client')return _nev24(m);const A=EN24;
 switch(m.k){
  case 'sp24':if(!NET.enMap.get(m.i)){const e=enMake24(+m.x,+m.z,TY24[m.y]||'basic',m.i,m.l);e.tx=e.x;e.tz=e.z}return;
  case 'w24':enWaveFx24(m.n,m.c,m.h,m.b);return;
  case 'c24':A.w=m.n;enClearFx24(m.n);return;
  case 'r24':{const b=NET.enMap.get(m.i);if(b)enRing24(b);return}
  case 'b24':if(m.m=='r')enBanner24('SKIBIDI SE ENFURECE','corre y llama a más ayuda');return;
  case 'x24e':enBoom24(+m.x,+m.z,0);return;
  case 'pk24':enPkMake24(m.i,+m.x,+m.z,m.o=='v'?'v':'b');return;
  case 'pg24':{const p=A.pk.get(m.i);if(p&&m.w==NET.id)enPkUse24(p.k);enPkDel24(m.i);return}}
 return _nev24(m)};
const _nac24=netAction;netAction=function(m){if(EN24.on&&m.k=='pk24'){const p=NET.P.get(m.i),q=EN24.pk.get(+m.id);if(p&&q&&Math.hypot(p.tx-q.x,p.tz-q.z)<2.2){enPkDel24(q.id);netSend({t:'e',k:'pg24',i:q.id,w:m.i})}return}return _nac24(m)};
/* bajas y recompensas dentro de la partida (las monedas de la tienda de armas son del equipo y las lleva el anfitrión) */
const _die24=die;die=function(e){_die24(e);if(!EN24.on)return;const A=EN24;if(e.aura){e.m.remove(e.aura);e.aura=null}if(e.gem){e.m.remove(e.gem);e.gem=null}if(e.lamp)e.lamp.visible=false;if(NET.role!='client'){A.kills++;S.coins+=(e.t=='tanque'?8:e.t=='skibidi'?100:e.t=='explosivo'?1:2)*(e.el?3:1)}
 if(e.t=='skibidi'){const d=enD24();d.boss++;enSave24();A.boss=null;$('e24bos').classList.remove('on');if(A.ring){scene.remove(A.ring);A.ring=null}enBanner24('SKIBIDI INODORO DERROTADO','Ganaste el título «Rey del Inodoro»');snd(880,.3,.08);try{scene.remove(e.m)}catch(er){}}};
const _say24=say;say=function(m,t){if(EN24.on&&/^(Uno menos|Tu aliado)/.test(String(m)))return;_say24(m,t)};
const _hp24=hurtP;hurtP=function(T,d,e){if(e&&e.el)d*=1.3;return _hp24(T,d,e)};
/* el escritor y el líder del ático no aparecen en la arena aunque no queden humanos */
const _b2c24=b2Check;b2Check=function(){if(EN24.on)return;return _b2c24()};
/* ---------- empezar y terminar ---------- */
function enSetup24(co){const A=EN24;try{if(typeof CN21!='undefined'&&CN21.on)cnStop21(true)}catch(e){}
 A.on=1;A.co=co?1:0;S.endless=1;G=1e9;enBuild24();S.en.forEach(e=>{try{scene.remove(e.m)}catch(er){}NET.enMap.delete(e.nid)});S.en=[];S.cap.forEach(c=>{c.m.visible=false});S.cap=[];
 for(const id of[...A.pk.keys()])enPkDel24(id);A.pkN=1;
 const sp=[[0,0],[1.4,0],[-1.4,0],[0,1.4]],cx=AR24.x0+AR24.w/2,cz=AR24.z0+AR24.d/2+3,mi=sp[NET.role=='off'?0:NET.idx%4];S.x=cx+mi[0];S.z=cz+mi[1];
 for(const p of NET.P.values()){const s=sp[p.idx%4];p.x=p.tx=cx+s[0];p.z=p.tz=cz+s[1]}
 S.hp=S.mhp;if(NET.role!='client')S.coins=0;S.inv=60;yaw=0;pitch=0;
 A.base={};for(const t in WP)A.base[t]={dmg:WP[t].dmg,spd:WP[t].spd};
 A.w=0;A.q=[];A.st='rest';A.tm=360;A.kills=0;A.earn=0;A.boss=null;A.bossN=0;if(A.ring){scene.remove(A.ring);A.ring=null}A.over=0;A.hudk='';A.th='';A.left=0;A.res=null;$('e24bos').classList.remove('on');
 for(const G of AR24.gates){G.t=0;G.open=0;G.door.position.y=1.5;G.lm.color.setHex(0x401010)}AR24.strip.color.setHex(0xffa040);
 document.body.classList.add('en24','en24on');enApply24();say(co?'Endless cooperativo: la primera oleada empieza en unos segundos. Si caes, un compañero te revive (E) o te levantas al terminar la oleada.':'Modo Endless: la primera oleada empieza en unos segundos. Los enemigos entran por los portones.',300)}
function enPlay24(){const d=EN24.d0||cfg.diff;init();EN24.d0=d;setDiff('normal');applyGfx();start();enSetup24(0)}
function enOff24(){if(!EN24.on)return;EN24.on=0;EN24.co=0;S.endless=0;document.body.classList.remove('en24','en24on');if(EN24.ring){try{scene.remove(EN24.ring)}catch(e){}EN24.ring=null}for(const id of[...EN24.pk.keys()])enPkDel24(id);
 $('e24bos').classList.remove('on');$('e24tm').classList.remove('on');$('e24b').style.animation='none';try{setDiff(cfg.diff)}catch(e){}}   /* deshace la escala de las oleadas */
const _init24=init;init=function(){enOff24();if(EN24.d0){const d=EN24.d0;EN24.d0=null;setDiff(d)}_init24();enApply24()};
/* co-op: el modo viaja como dificultad 'endless' (el servidor la guarda para los que entran tarde) */
const _nst24=netStart;netStart=function(diff,late){if(diff!='endless')return _nst24(diff,late);_nst24('normal',late);NET.diff='endless';enSetup24(1);if(late)say('Te uniste a una partida Endless en curso.',240)};
const _lob24=lobby;lobby=function(){_lob24();if(NET.role=='host')netSend({t:'e',k:'m24',d:NET.diff=='endless'?'endless':'story'});try{const box=$('ov').querySelector('.cw2');if(!box)return;const H=NET.role=='host',en=NET.diff=='endless';
  const row=document.createElement('div');row.innerHTML=H?'<p class="hint2">Modo</p><div class="mm2"><button data-co24="story"'+(en?'':' class="go"')+'>Historia</button><button data-co24="endless"'+(en?' class="go"':'')+'>♾ Endless</button></div>':'<p class="hint2">Modo: <b>'+(en?'♾ Endless':'Historia')+'</b></p>';
  const first=box.querySelector('.hint2');if(H&&first)box.insertBefore(row,first);else{const pl=box.querySelector('.pl');pl&&pl.after(row)}
  if(H&&en){const hs=[...box.querySelectorAll('.hint2')].find(q=>q.textContent=='Dificultad');if(hs){const n=hs.nextElementSibling;hs.remove();n&&n.remove()}}}catch(e){console.warn(e)}};
$('ov').addEventListener('click',e=>{const b=e.target.closest&&e.target.closest('[data-co24]');if(!b||NET.role!='host')return;NET.diff=b.dataset.co24=='endless'?'endless':(NET.d24||'normal');lobby()});
{const _lb=$('ov');_lb.addEventListener('click',e=>{const b=e.target.closest&&e.target.closest('[data-co^="diff:"]');if(b&&NET.role=='host')NET.d24=b.dataset.co.slice(5)},true)}
/* en co-op caer no termina la partida (el anfitrión decide cuando caen todos) */
const _end24=end;end=function(k){if(!EN24.on)return _end24(k);if(k=='win')return;if(NET.role!='off'&&!NET.ending){if(k=='over'){netDown();return}return}if(S.st!='play')return;enOver24()};
function enOverHTML24(extra){const A=EN24,d=enD24(),r=A.res,co=NET.role!='off';
 const btn=co?(NET.role=='host'?'<button data-co="restart" class="go">Jugar de nuevo (todos)</button><button data-e24="board">🏆 Clasificación</button><button data-co="leave">Salir de la sala</button>':'<button data-e24="board">🏆 Clasificación</button><button data-co="leave">Salir de la sala</button><p class="hint2">Esperando a que el anfitrión empiece otra partida…</p>')
  :'<button data-e24="play" class="go">Jugar otra vez (R)</button><button data-e24="board">🏆 Clasificación</button><button data-e24="lobby">🛒 Lobby y tienda</button><button data-mm="menu">Menú principal</button>';
 return'<h1>'+(co?'CAYÓ TODO EL EQUIPO':'TE DEVORARON')+'</h1><p>'+(co?'Llegaron':'Llegaste')+' a la <b>oleada '+r.n+'</b> · <b>'+r.k+'</b> enemigos derribados'+(co?' entre '+r.c+' jugadores':'')+'.</p><p>Ganaste <b>'+A.earn+' 🪙</b> en esta partida · total <b>'+d.coins+' 🪙</b> · récord: oleada <b>'+d.best+'</b>'+(r.nr?' <b>(¡nuevo récord!)</b>':'')+'</p>'+(extra?'<p class="e24ms">'+extra+'</p>':'')+'<div class="mm">'+btn+'</div>'}
async function enOver24(){const A=EN24,d=enD24();if(A.over)return;A.over=1;S.st='over';setTimeout(squeal,100);try{document.exitPointerLock&&document.exitPointerLock()}catch(e){}
 document.body.classList.remove('en24on');try{closeUI()}catch(e){}try{if(menuOn20())closeMenu()}catch(e){}$('e24bos').classList.remove('on');$('e24tm').classList.remove('on');$('hurt').style.opacity=0;
 const n=A.w,k=A.kills,c=1+NET.P.size,nr=n>d.best;if(n>d.best)d.best=n;if(k>d.bk)d.bk=k;
 if(n>0){d.loc.push({ola:n,k:k,ts:Date.now(),ti:enTitle24(),c:c});d.loc.sort((a,b)=>b.ola-a.ola||b.k-a.k);d.loc=d.loc.slice(0,10)}enSave24();A.res={n,k,nr,c,net:''};
 const me=enMe24();A.res.net=me&&n>0?'Subiendo tu puntaje a la tabla en línea…':n>0?'Inicia sesión en Opciones → Cuenta para subir tu puntaje a la tabla en línea.':'';
 EN24.from='';enOv24(enOverHTML24(A.res.net));
 if(me&&n>0){let x;try{const j=await cuFetch22('puntaje','POST',{ola:n,k:k,ti:enTitle24(),c:c},CU22.s.srv,CU22.s.tk,70000);x=j.ok?(j.mejor?'Tabla en línea: eres el puesto <b>#'+j.pos+'</b>.':'Tu mejor marca en línea sigue siendo más alta (puesto #'+j.pos+').'):'No se pudo subir el puntaje: '+esc(j.mensaje||'error')}catch(e){x='No se pudo subir el puntaje: '+esc((e&&e.mensaje)||'sin conexión')}
  A.res.net=x;if(S.st=='over'&&EN24.on&&!EN24.from&&$('ov').querySelector('.e24ms'))enOv24(enOverHTML24(x))}}
/* rendirse desde el menú de pausa (solo): cuenta como partida terminada */
const _bm24=buildMenu;buildMenu=function(){_bm24();try{if(!EN24.on||NET.role!='off'||S.st!='play')return;const box=$('menu').querySelector('.box');if(!box||box.querySelector('[data-e24q]'))return;const b=document.createElement('button');b.dataset.e24q='1';b.textContent='🏳 Rendirse (termina la partida y guarda el puntaje)';b.style.cssText='display:block;margin:10px auto 0;padding:8px 14px;font:15px Georgia,serif;background:#4a1410;color:#ffd0c0;border:1px solid #a04030;border-radius:6px;cursor:pointer';
 b.onclick=()=>{closeMenu();S.inv=0;S.hp=0;enOver24()};box.appendChild(b)}catch(e){console.warn(e)}};
/* ---------- entradas: botón del menú principal, clics del lobby y teclas ---------- */
const _mm24=mainMenu;mainMenu=function(){if(EN24.on&&(S.st!='play'||NET.role=='off'))enOff24();_mm24();try{const mm=$('ov').querySelector('.mm');if(mm&&NET.role=='off'&&!mm.querySelector('[data-mm="endless"]')){const b=document.createElement('button');b.dataset.mm='endless';b.textContent='♾ ENDLESS';const p=mm.querySelector('[data-mm="coop"]');mm.insertBefore(b,p||null)}}catch(e){console.warn(e)}};
$('ov').addEventListener('click',e=>{const t=e.target.closest&&e.target.closest('[data-mm="endless"],[data-e24]');if(!t)return;
 if(t.dataset.mm=='endless'){EN24.from='';enLobby24();return}
 const a=t.dataset.e24,d=enD24();
 if(a=='play'){EN24.from='';enPlay24()}else if(a=='lobby'){EN24.from='';enLobby24()}else if(a=='shop')enShop24(EN24.stab)
 else if(a=='board'){EN24.from=S.st=='over'&&EN24.on?'over':'';enBoard24('loc')}else if(a=='over'){EN24.from='';enOv24(enOverHTML24(EN24.res&&EN24.res.net))}
 else if(a.indexOf('tab:')==0)enShop24(a.slice(4));else if(a.indexOf('btab:')==0)enBoard24(a.slice(5));
 else if(a.indexOf('buy:')==0||a.indexOf('eq:')==0){const[op,tab,id]=a.split(':'),it=enFind24(tab,id);if(!it)return;
  if(op=='buy'){if(it[2]<0||d.coins<it[2]||d.own[tab+':'+id])return;d.coins-=it[2];d.own[tab+':'+id]=1;snd(900,.1,.06)}else if(!enOwns24(tab,id))return;
  d[tab]=id;enSave24();enApply24();enShop24(tab)}});
addEventListener('keydown',e=>{if(!EN24.on)return;const k=(e.key||'').toLowerCase();
 if(S.st=='over'&&k=='r'&&NET.role=='off'&&$('ov').style.display!='none'){e.preventDefault();e.stopImmediatePropagation();EN24.from='';enPlay24();return}
 if(S.st=='play'&&!paused&&k=='b'){e.preventDefault();e.stopImmediatePropagation();enShopRun24()}},true);
try{enApply24()}catch(e){}
