/* ===================== v21: minijuegos al arreglar cosas o cumplir misiones (el juego queda en pausa mientras tanto) ===================== */
/* tm = presionar en la zona verde · lk = cerradura (igual, con dientes de llave) · ms = presionar rápido · hd = mantener en la zona */
const MG21={on:false},SCR21={on:false};
pauseX20=()=>MG21.on||performance.now()<(MG21.until||0)||SCR21.on;
{const st=document.createElement('style');st.textContent='#mg21{position:fixed;inset:0;z-index:40;display:none;align-items:center;justify-content:center;background:radial-gradient(ellipse at center,rgba(0,0,0,.4),rgba(0,0,0,.85));touch-action:none;user-select:none;-webkit-user-select:none;-webkit-tap-highlight-color:transparent}'
 +'#mg21 .bx{position:relative;width:min(560px,92vw,calc((100vh - 110px) * 1.87));text-align:center;font-family:Georgia,serif;color:#e8d8c8}#mg21 h3{margin:0 0 8px;font-size:20px;letter-spacing:3px;color:#f0c8a8;text-shadow:0 0 10px #000}'
 +'#mg21 canvas{width:100%;height:auto;display:block;border:1px solid #5a2a1a;border-radius:6px;background:#0c0908;box-shadow:0 0 40px rgba(0,0,0,.9)}#mg21 p{margin:9px 0 0;font-size:13px;color:#c8b8a8;line-height:1.4}'
 +'#mg21 .x{position:absolute;right:-8px;top:-10px;width:38px;height:38px;border-radius:50%;border:1px solid #7a3a2a;background:#2a0e0a;color:#e8c8b0;font-size:18px;cursor:pointer}';document.head.appendChild(st);
 const d=document.createElement('div');d.id='mg21';d.innerHTML='<div class="bx"><h3></h3><canvas width="560" height="300"></canvas><p></p><button class="x" title="Cancelar">✕</button></div>';document.body.appendChild(d)}
function mgStart21(kind,title,help,onWin,o){if(MG21.on||SCR21.on)return;o=o||{};
 /* pruebas automáticas: MG21.auto=1 gana el minijuego al instante */
 if(MG21.auto){try{if(onWin)onWin()}catch(e){console.warn(e)}return}
 Object.assign(MG21,{on:true,k:kind,t:0,p:0,n:0,need:o.need||3,x:0,dir:1,v:o.v||1.1,z:.5,zw:o.zw||.2,zw0:o.zw||.2,hold:false,win:onWin,lt:performance.now(),shake:0,res:0,ok:0,art:o.art||'',flash:0,inz:false});
 mgZone21();const d=$('mg21');d.querySelector('h3').textContent=title;d.querySelector('p').textContent=help+'  ·  '+(cfg.touch?'Toca la pantalla · ✕ cancela':'Espacio / E / clic · Esc cancela');d.style.display='flex';
 snd(420,.08,.04);requestAnimationFrame(mgLoop21)}
function mgClose21(win){if(!MG21.on)return;MG21.on=false;MG21.hold=false;$('mg21').style.display='none';MG21.until=performance.now()+(win?60:300);
 if(win&&MG21.win){const f=MG21.win;MG21.win=null;try{f()}catch(e){console.error(e)}}}
function mgZone21(){const M=MG21;M.z=.18+Math.random()*.64;M.zw=Math.max(.09,M.zw0*(1-M.n*.12))}
function mgOk21(){const M=MG21;M.res=.6;M.ok=1;snd(700,.1,.06);setTimeout(()=>snd(1050,.14,.05),90)}
function mgPress21(){const M=MG21;if(!M.on||M.res>0)return;
 if(M.k=='hd'){M.hold=true;return}
 if(M.k=='ms'){M.p=Math.min(1,M.p+.075);M.shake=.09;snd(150+Math.random()*90,.05,.04);if(M.p>=1)mgOk21();return}
 if(Math.abs(M.x-M.z)<=M.zw/2){M.n++;M.flash=.3;snd(880+M.n*170,.08,.05);if(M.n>=M.need)mgOk21();else{M.v*=1.12;mgZone21()}}
 else{M.shake=.32;M.n=Math.max(0,M.n-1);snd(90,.18,.08);burst(220,.8,.15,.4,'sfx');mgZone21()}}
function mgRelease21(){MG21.hold=false}
function mgUpd21(dt){const M=MG21;if(M.shake>0)M.shake-=dt;if(M.flash>0)M.flash-=dt;
 if(M.res>0){M.res-=dt;if(M.res<=0)mgClose21(true);return}
 if(M.k=='tm'||M.k=='lk'){M.x+=M.v*dt*M.dir;if(M.x>1){M.x=1;M.dir=-1}if(M.x<0){M.x=0;M.dir=1}}
 else if(M.k=='ms')M.p=Math.max(0,M.p-dt*.2);
 else if(M.k=='hd'){M.x=Math.max(0,Math.min(1,M.x+(M.hold?.95:-.75)*dt));M.z=.55+Math.sin(M.t*1.3)*.2+Math.sin(M.t*.53)*.08;M.inz=Math.abs(M.x-M.z)<M.zw/2;
  M.p=Math.max(0,Math.min(1,M.p+(M.inz?dt/2.4:-dt*.3)));if(M.hold&&(M.tk=(M.tk||0)-dt)<=0){M.tk=.09;snd(M.inz?240:120,.05,.02)}if(M.p>=1)mgOk21()}}
function mgLoop21(now){if(!MG21.on)return;requestAnimationFrame(mgLoop21);const dt=Math.min(.1,(now-MG21.lt)/1000);MG21.lt=now;MG21.t+=dt;
 if(!S||S.st!='play'||S.down){mgClose21(false);return}
 if(NET.role!='off')S.inv=Math.max(S.inv||0,20);   /* en cooperativo el mundo sigue: mientras tanto no te lastiman */
 mgUpd21(dt);try{mgDraw21()}catch(e){console.warn(e)}}
/* ---- dibujo ---- */
function mgBar21(k,M,W,y){const x0=60,x1=W-60,w=x1-x0;k.fillStyle='#1a1210';k.fillRect(x0-4,y-4,w+8,34);k.strokeStyle='#6a3a2a';k.lineWidth=2;k.strokeRect(x0-4,y-4,w+8,34);
 const g=k.createLinearGradient(0,y,0,y+26);g.addColorStop(0,'#3cff7a');g.addColorStop(1,'#119a3a');k.fillStyle=g;k.globalAlpha=M.flash>0?1:.8;k.fillRect(x0+(M.z-M.zw/2)*w,y,M.zw*w,26);k.globalAlpha=1;
 const nx=x0+M.x*w;k.fillStyle='#fff3d8';k.shadowColor='#ffb070';k.shadowBlur=12;k.fillRect(nx-3,y-10,6,46);k.shadowBlur=0;
 for(let i=0;i<M.need;i++){k.beginPath();k.arc(W/2-(M.need-1)*16+i*32,y+52,9,0,7);k.fillStyle=i<M.n?'#3cff7a':'#2a1c18';k.fill();k.strokeStyle='#8a5a4a';k.stroke()}}
function mgDraw21(){const M=MG21,c=$('mg21').querySelector('canvas'),k=c.getContext('2d'),W=560,H=300;k.save();k.clearRect(0,0,W,H);
 if(M.shake>0)k.translate((Math.random()-.5)*16*M.shake/.32,(Math.random()-.5)*6*M.shake/.32);
 const g=k.createRadialGradient(W/2,H/2,20,W/2,H/2,330);g.addColorStop(0,'#211814');g.addColorStop(1,'#060404');k.fillStyle=g;k.fillRect(-20,-10,W+40,H+20);
 if(M.k=='tm'||M.k=='lk'){mgArt21(k,M,W);mgBar21(k,M,W,196)}
 else if(M.k=='ms'){mgArt21(k,M,W);const x0=60,w=W-120;k.fillStyle='#1a1210';k.fillRect(x0-4,206,w+8,34);k.strokeStyle='#6a3a2a';k.lineWidth=2;k.strokeRect(x0-4,206,w+8,34);
  const gg=k.createLinearGradient(x0,0,x0+w,0);gg.addColorStop(0,'#8a1a10');gg.addColorStop(1,'#ff6a30');k.fillStyle=gg;k.fillRect(x0,210,w*M.p,26);k.fillStyle='#e8d8c8';k.font='15px Georgia';k.textAlign='center';k.fillText('¡Más rápido!',W/2,268)}
 else{/* manómetro: aguja, zona verde que se mueve y progreso */
  const cx=W/2-90,cy=150,r=92;k.lineWidth=16;k.strokeStyle='#2a1c18';k.beginPath();k.arc(cx,cy,r,Math.PI*.8,Math.PI*2.2);k.stroke();
  const A=v=>Math.PI*.8+v*Math.PI*1.4;k.strokeStyle=M.inz?'#3cff7a':'#1f9a46';k.beginPath();k.arc(cx,cy,r,A(M.z-M.zw/2),A(M.z+M.zw/2));k.stroke();
  k.strokeStyle='#c83020';k.beginPath();k.arc(cx,cy,r,A(.92),A(1));k.stroke();
  const a=A(M.x);k.strokeStyle='#fff3d8';k.lineWidth=5;k.beginPath();k.moveTo(cx,cy);k.lineTo(cx+Math.cos(a)*(r-8),cy+Math.sin(a)*(r-8));k.stroke();k.fillStyle='#6a3a2a';k.beginPath();k.arc(cx,cy,12,0,7);k.fill();
  const px=W/2+110;k.lineWidth=12;k.strokeStyle='#2a1c18';k.beginPath();k.arc(px,cy,58,0,7);k.stroke();k.strokeStyle='#3cff7a';k.beginPath();k.arc(px,cy,58,-Math.PI/2,-Math.PI/2+M.p*Math.PI*2);k.stroke();
  k.fillStyle='#e8d8c8';k.font='bold 22px Georgia';k.textAlign='center';k.fillText(Math.round(M.p*100)+'%',px,cy+8);k.font='14px Georgia';k.fillText(M.hold?'manteniendo…':'mantén presionado',px,cy+88);
  mgArt21(k,M,W,true)}
 if(M.ok){k.fillStyle='rgba(60,255,120,'+(Math.max(0,M.res)/.6*.32)+')';k.fillRect(-20,-10,W+40,H+20);k.fillStyle='#c8ffd2';k.font='bold 38px Georgia';k.textAlign='center';k.shadowColor='#000';k.shadowBlur=10;k.fillText('¡LISTO!',W/2,H/2+14);k.shadowBlur=0}
 k.restore()}
/* dibujos de cada minijuego (arriba de la barra) */
function mgArt21(k,M,W,small){const a=M.art,cx=W/2,f=M.n/M.need,t=M.t;k.save();
 if(small){k.translate(W/2+110,40);k.scale(.42,.42);k.translate(-W/2,-20)}
 if(a=='llave'||a=='jaula'){/* candado con pernos y la llave entrando */
  const by=small?40:70,bw=150,bh=110;k.fillStyle=a=='jaula'?'#5a4a3a':'#8a8a92';k.strokeStyle='#2a2a2e';k.lineWidth=10;k.beginPath();k.arc(cx,by+10,46,Math.PI,0);k.stroke();
  const gg=k.createLinearGradient(cx-bw/2,0,cx+bw/2,0);gg.addColorStop(0,'#5a5a62');gg.addColorStop(.5,'#b8b8c2');gg.addColorStop(1,'#4a4a52');k.fillStyle=gg;k.fillRect(cx-bw/2,by+10,bw,bh-20);
  for(let i=0;i<M.need;i++){const x=cx-40+i*(80/Math.max(1,M.need-1||1));const up=i<M.n;k.fillStyle=up?'#3cff7a':'#d8c070';k.fillRect(x-5,by+28-(up?14:0),10,26)}
  k.fillStyle='#1a1a1e';k.beginPath();k.arc(cx,by+70,9,0,7);k.fill();k.fillRect(cx-4,by+70,8,18);
  const kx=cx-170+f*120;k.fillStyle='#d8b040';k.beginPath();k.arc(kx-30,by+78,16,0,7);k.fill();k.fillRect(kx-16,by+74,110,8);for(let i=0;i<3;i++)k.fillRect(kx+40+i*16,by+82,7,9+(i%2)*5)}
 else if(a=='gen'){/* generador y cuerda de arranque */
  k.fillStyle='#3a4a3a';k.fillRect(cx-110,40,190,110);k.fillStyle='#222';k.fillRect(cx-90,60,70,70);for(let i=0;i<5;i++){k.fillStyle='#4a5a4a';k.fillRect(cx+5,58+i*16,60,8)}
  const pull=M.flash>0?M.flash/.3:0,hx=cx+120+pull*70;k.strokeStyle='#c8b090';k.lineWidth=3;k.beginPath();k.moveTo(cx+80,95);k.lineTo(hx,100);k.stroke();k.fillStyle='#b02a1a';k.fillRect(hx,88,14,26);
  if(M.n>0)for(let i=0;i<M.n*3;i++){k.fillStyle='rgba(200,200,200,'+(.15+Math.random()*.2)+')';k.beginPath();k.arc(cx-120-Math.random()*30,50+Math.random()*30,6+Math.random()*10,0,7);k.fill()}}
 else if(a=='panel'){/* cables del panel */
  const cols=['#e03030','#30a0ff','#f0d040'];k.fillStyle='#2a2e34';k.fillRect(cx-150,30,300,130);for(let i=0;i<3;i++){const y=60+i*36,ok=i<M.n;k.strokeStyle=cols[i];k.lineWidth=7;k.beginPath();k.moveTo(cx-130,y);k.bezierCurveTo(cx-60,y+(ok?0:20),cx+20,y-(ok?0:20),ok?cx+110:cx+40+Math.sin(t*6+i)*6,y);k.stroke();k.fillStyle=ok?'#3cff7a':'#555';k.fillRect(cx+112,y-9,22,18)}
  if(M.flash>0)for(let i=0;i<10;i++){k.fillStyle='#fff6a0';k.fillRect(cx+100+Math.random()*30,40+Math.random()*110,3,3)}}
 else if(a=='tarjeta'){k.fillStyle='#22262c';k.fillRect(cx-60,30,120,140);k.fillStyle=M.ok?'#3cff7a':'#c83020';k.beginPath();k.arc(cx,52,8,0,7);k.fill();k.fillStyle='#111';k.fillRect(cx-6,70,12,90);
  const cy=50+M.x*90;k.fillStyle='#e8e8f0';k.fillRect(cx-46,cy,40,60);k.fillStyle='#3060c0';k.fillRect(cx-42,cy+6,32,10)}
 else if(a=='baul'){k.fillStyle='#5a3a1e';k.fillRect(cx-130,60,260,100);k.fillStyle='#3a2410';k.fillRect(cx-130,60,260,18);k.fillStyle='#b8a040';k.fillRect(cx-14,90,28,30);
  const pr=f*.5;k.save();k.translate(cx+40,66);k.rotate(-.6-pr);k.fillStyle='#8a8a92';k.fillRect(0,-6,150,12);k.restore()}
 else if(a=='cadena'){const n=7;for(let i=0;i<n;i++){const x=cx-150+i*50,brk=M.p>.95&&i==3;k.strokeStyle='#9a9aa2';k.lineWidth=8;k.beginPath();k.ellipse(x+(brk?(i<3?-10:10):0),100+(M.shake>0?Math.random()*6-3:0),28,16,0,0,7);k.stroke()}
  const o=1-M.p;k.strokeStyle='#c8302a';k.lineWidth=12;k.beginPath();k.moveTo(cx-60,30);k.lineTo(cx-8*o,92);k.moveTo(cx+60,30);k.lineTo(cx+8*o,92);k.stroke()}
 else if(a=='tablas'){for(let i=0;i<3;i++){k.save();k.translate(cx,70+i*34);k.rotate((i-1)*.08+(M.shake>0?(Math.random()-.5)*.08:0)-(i==1?M.p*.4:0));k.fillStyle=['#7a5a3a','#6a4a2a','#8a6a4a'][i];k.fillRect(-150,-12,300,24);k.fillStyle='#333';k.fillRect(-140,-4,8,8);k.fillRect(132,-4,8,8);k.restore()}}
 else if(a=='frascos'){for(let i=0;i<5;i++){const x=cx-120+i*60,brk=M.p>(i+1)/6;k.fillStyle=brk?'rgba(120,200,120,.25)':'rgba(140,220,140,.65)';if(brk){k.beginPath();k.moveTo(x-14,150);k.lineTo(x-4,118);k.lineTo(x+6,140);k.lineTo(x+14,150);k.fill()}else{k.fillRect(x-14,70,28,80);k.fillStyle='#ccc';k.fillRect(x-10,60,20,12)}}}
 else if(a=='palanca'||a=='valvula'){/* palanca o válvula en el costado del manómetro */
  if(a=='valvula'){k.save();k.translate(cx+110,160);k.rotate(M.p*Math.PI*3);k.strokeStyle='#c8302a';k.lineWidth=10;k.beginPath();k.arc(0,0,46,0,7);k.stroke();for(let i=0;i<4;i++){k.rotate(Math.PI/2);k.beginPath();k.moveTo(0,0);k.lineTo(46,0);k.stroke()}k.restore()}
  else{k.fillStyle='#3a3a40';k.fillRect(cx+90,180,60,30);k.save();k.translate(cx+120,190);k.rotate(-.9+M.p*1.8);k.fillStyle='#9a9aa2';k.fillRect(-5,-90,10,90);k.fillStyle='#c8302a';k.beginPath();k.arc(0,-90,12,0,7);k.fill();k.restore()}}
 k.restore()}
/* ---- entradas (teclado con captura, clic con el mouse bloqueado y toques) ---- */
function mgKey21(e){if(!MG21.on)return;const k=(e.key||'').toLowerCase();
 if(k=='escape'){e.preventDefault();e.stopImmediatePropagation();if(e.type=='keydown')mgClose21(false);return}
 if(k==' '||k=='e'||k=='enter'){e.preventDefault();e.stopImmediatePropagation();if(e.type=='keydown'){if(!e.repeat)mgPress21()}else mgRelease21()}}
addEventListener('keydown',mgKey21,true);addEventListener('keyup',mgKey21,true);
addEventListener('mousedown',e=>{if(!MG21.on||e.button!==0)return;if(e.target&&e.target.classList&&e.target.classList.contains('x'))return;e.preventDefault();e.stopImmediatePropagation();mgPress21()},true);
addEventListener('mouseup',()=>{if(MG21.on)mgRelease21()},true);
{const d=$('mg21'),x=d.querySelector('.x');
 d.addEventListener('touchstart',e=>{if(!MG21.on||e.target===x)return;e.preventDefault();mgPress21()},{passive:false});
 d.addEventListener('touchend',e=>{if(!MG21.on||e.target===x)return;e.preventDefault();mgRelease21()},{passive:false});
 x.addEventListener('click',e=>{e.stopPropagation();mgClose21(false)});x.addEventListener('touchend',e=>{e.preventDefault();e.stopPropagation();mgClose21(false)},{passive:false})}
/* ---- qué interacción abre qué minijuego ---- */
const MGL21=[
 [/^(Arrancar|Encender) el generador/,'tm','ARRANCA EL GENERADOR','Tira de la cuerda cuando la aguja pase por la zona verde (3 tirones).',{need:3,art:'gen',v:1.15}],
 [/^Abrir el candado/,'lk','METE LA LLAVE','Alinea cada diente con su perno: presiona en la zona verde.',{need:3,art:'llave',v:1.0}],
 [/^Cortar las cadenas/,'ms','CORTA LAS CADENAS','Presiona muy rápido para cerrar el cortacadenas.',{art:'cadena'}],
 [/^Accionar el mecanismo/,'hd','BAJA LA PALANCA','Mantén presionado para subir la presión y sostenla en la zona verde.',{art:'palanca',zw:.2}],
 [/^Arrancar las tablas/,'ms','ARRANCA LAS TABLAS','Presiona muy rápido para hacer palanca.',{art:'tablas'}],
 [/^Forzar el baúl/,'tm','FUERZA EL BAÚL','Presiona en la zona verde para meter la palanca.',{need:2,art:'baul',v:1.2}],
 [/^Pasar la tarjeta/,'tm','PASA LA TARJETA','Pásala justo cuando la luz cruce la zona verde.',{need:1,art:'tarjeta',v:1.5,zw:.17}],
 [/^Destruir las muestras/,'ms','ROMPE LAS MUESTRAS','Presiona muy rápido para romper los frascos.',{art:'frascos'}],
 [/^Girar la válvula/,'hd','GIRA LA VÁLVULA','Mantén presionado sin pasarte: quédate en la zona verde.',{art:'valvula',zw:.18}],
 [/^Liberar prisionero/,'lk','ABRE LA JAULA','Fuerza la cerradura: presiona en la zona verde.',{need:2,art:'jaula',v:1.0}],
 [/^Usar el panel del portón/,'tm','PUENTEA EL PANEL','Conecta los cables: presiona en la zona verde.',{need:3,art:'panel',v:1.25}]];
const _ni21m=nearInter;nearInter=function(){const b=_ni21m();if(!b||!b.l||!b.f||b.mg21||/falta|necesita/i.test(b.l))return b;
 const L=MGL21.find(q=>q[0].test(b.l));if(!L)return b;
 if(/mecanismo/.test(b.l)&&(!S.gen||(typeof doorMissing=='function'&&doorMissing().length)))return b;
 if(/panel del portón/.test(b.l)&&(S.alarm||!S.cardT))return b;
 if(/generador/.test(b.l)&&S.gen)return b;
 const f=b.f;return Object.assign({},b,{mg21:1,f:()=>mgStart21(L[1],L[2],L[3],f,L[4])})};
