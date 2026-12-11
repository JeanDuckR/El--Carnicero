/* ===================== v20: celular (menús, botones y calidad), pausa con notas y cinemática sin enemigos ===================== */
/* ---- 1. pausa por capas: el menú se abre ENCIMA de la nota, la tienda o el mapa, y al cerrarlo se vuelve a esa ventana.
   Antes el botón ☰ hacía "paused?closeMenu():openMenu()": con una nota abierta el juego ya estaba en pausa, así que el botón
   "cerraba" un menú que no estaba abierto: despausaba con la nota encima, el sonido seguía apagado por la cinta y los toques
   sobre la nota se iban al control de la cámara (no se podía cerrar). ---- */
function menuOn20(){return $('menu').style.display=='flex'}
closeMenu=function(){$('menu').style.display='none';if(uiOpen||mapOpen){paused=true;return}paused=false;if(S.st=='play'&&!cfg.touch)try{R.domElement.requestPointerLock()}catch(e){}};
$('mb').onclick=()=>menuOn20()?closeMenu():openMenu();
/* cierra la nota/tienda sin pedir el puntero (para ir al mapa o al menú principal desde el menú) */
function uiQuiet20(){if(!uiOpen)return;try{vcrStop()}catch(e){}try{KP18.on=false}catch(e){}uiOpen=false;UI.style.display='none'}
$('menu').addEventListener('click',e=>{const a=e.target&&e.target.dataset&&e.target.dataset.a;if(a=='map'||a=='main')uiQuiet20()},true);

/* ---- 2. cinemática del capataz: los demás enemigos no aparecen en cámara ---- */
const CUTH20=[];
function cutHide20(){if(!S||!S.en)return;for(const e of S.en){if(e.t=='jefe'||!e.m||!e.m.visible)continue;e.m.visible=false;if(e.ico)e.ico.visible=false;CUTH20.push(e)}}
function cutShow20(){for(const e of CUTH20)if(e.m)e.m.visible=true;CUTH20.length=0}
const _ce20=cutEnd;cutEnd=function(){const on=CUT.on;_ce20();if(on)cutShow20()};
const _cs20=cutStart;cutStart=function(){_cs20();if(CUT.on)cutHide20()};
const _init20=init;init=function(){uiQuiet20();if(mapOpen){mapOpen=false;$('mapov').style.display='none'}cutShow20();_init20()};

/* ---- 3. calidad en celular: antes dibujaba a 0,75 píxeles por punto de pantalla (en un teléfono, menos de la mitad
   de la resolución real) y sin suavizado de bordes. Ahora parte de 1,25 (o la densidad de la pantalla si es menor);
   la resolución automática la baja sola si el teléfono no da abasto. Una sola vez se sube la opción guardada vieja. ---- */
if(TOUCH){const r=Math.round(Math.min(devicePixelRatio||1,1.25)*100)/100;DEF.res=r;if(!cfg.q20){if((cfg.res||0)<=.76)cfg.res=r;cfg.q20=1;save()}}
/* con un menú, el mapa, una nota o una pantalla de título encima, la escena casi no se ve: se dibuja 1 de cada 4 cuadros,
   y el espejo igual (libera al teléfono y los botones responden al instante). F20.skip se decide en hud(), al inicio del cuadro. */
const F20={k:0,skip:false};
{const _rr=R.render.bind(R);R.render=function(sc,c){if(F20.skip&&c===cam&&!R.getRenderTarget()&&!uiOpen)return;_rr(sc,c)}}
const _mp20=mirrorPass;mirrorPass=function(){if(F20.skip)return;_mp20()};
/* minimapa: se redibuja cuando pasaron 3 pasos de juego. Antes usaba "S.t%3" y solo se llamaba cada 2 cuadros: a unos
   20 cuadros por segundo (celular lento) el resto podía no dar nunca 0 y el minimapa quedaba negro o congelado. */
{let t0=-99;drawMini=function(){const m=$('mini');if(!(cfg.mini&&S.st=='play'&&!paused)){m.style.display='none';return}m.style.display='block';if(S.t>=t0&&S.t-t0<3)return;t0=S.t;drawMapOn($('mc'),S.x-10,S.z-10,7.5,false)}}

/* ---- 4. iconos (dibujos vectoriales: se ven nítidos en cualquier pantalla) ---- */
document.body.insertAdjacentHTML('afterbegin','<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>'
 +'<symbol id="i20-atk" viewBox="0 0 24 24"><path d="M3.5 5.5h11.5a2 2 0 0 1 2 2V13H8.5l-5-4z"/><circle cx="7" cy="8.3" r="1.1"/><path d="M17 10.2l3.6 3.6a1.4 1.4 0 0 1-2 2l-3.6-3.6"/></symbol>'
 +'<symbol id="i20-use" viewBox="0 0 24 24"><path d="M18 11V6a2 2 0 0 0-4 0v5"/><path d="M14 10V4a2 2 0 0 0-4 0v6"/><path d="M10 10.5V6a2 2 0 0 0-4 0v8"/><path d="M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.9-6-2.3l-3.6-3.6a2 2 0 0 1 2.8-2.8L7 15"/></symbol>'
 +'<symbol id="i20-eat" viewBox="0 0 24 24"><path d="M12 6.5c-1.6-1.3-5.2-1.3-6.6 1.5-1.5 3 .2 8.3 2.6 11 1.2 1.3 2.6 1.5 4 .7 1.4.8 2.8.6 4-.7 2.4-2.7 4.1-8 2.6-11-1.4-2.8-5-2.8-6.6-1.5z"/><path d="M12 6.5c.2-1.9 1.2-3.3 3-4"/></symbol>'
 +'<symbol id="i20-crouch" viewBox="0 0 24 24"><path d="M12 4v10"/><path d="M7.5 9.5L12 14l4.5-4.5"/><path d="M5 19.5h14"/></symbol>'
 +'<symbol id="i20-map" viewBox="0 0 24 24"><path d="M3 6.5l6-2.5 6 2.5 6-2.5v13.5l-6 2.5-6-2.5-6 2.5z"/><path d="M9 4v13.5"/><path d="M15 6.5V20"/></symbol>'
 +'<symbol id="i20-wep" viewBox="0 0 24 24"><path d="M4 8.5h14"/><path d="M14.5 5L18 8.5 14.5 12"/><path d="M20 15.5H6"/><path d="M9.5 12L6 15.5 9.5 19"/></symbol>'
 +'<symbol id="i20-throw" viewBox="0 0 24 24"><path d="M4.5 18.5c1.5-7 7-11 14-11"/><path d="M14.5 4L18.5 7.5 14.5 11"/><circle cx="4.5" cy="18.5" r="1.4"/></symbol>'
 +'<symbol id="i20-menu" viewBox="0 0 24 24"><path d="M4 7h16"/><path d="M4 12h16"/><path d="M4 17h16"/></symbol>'
 +'</defs></svg>');
const I20=n=>'<svg class="i20"><use href="#i20-'+n+'"/></svg>';
/* botones táctiles: dibujo + palabra en vez de letras de teclado ("E", "F") */
for(const[id,ic,t]of[['bA','atk','ATACAR'],['bE','use','USAR'],['bF','eat','COMER'],['bC','crouch','AGACHAR'],['bM','map','MAPA'],['bW','wep','ARMA'],['bG','throw','LANZAR']]){const el=$(id);if(el)el.innerHTML=I20(ic)+'<b>'+t+'</b>'}
/* avisos "[E] Leer nota" / "[F] Comer": en el celular muestran el mismo dibujo que el botón */
function K20(k){return cfg.touch?'<svg class="k20"><use href="#i20-'+(k=='E'?'use':'eat')+'"/></svg>':'['+k+'] '}
/* en el celular, tocar el minimapa abre el mapa grande (el botón MAPA tapaba el minimapa en pantallas bajas) */
$('mini').addEventListener('pointerdown',e=>{if(!cfg.touch||S.st!='play'||paused)return;e.preventDefault();e.stopPropagation();openMap()});

/* ---- 5. estilo: sin el azul al tocar, botones con relieve y respuesta al toque, menús que caben en un celular acostado ---- */
{const st=document.createElement('style');st.textContent=
/* sin resaltado azul al tocar, sin selección de texto, controles nativos en rojo (antes azules) */
'*{-webkit-tap-highlight-color:transparent}button,[data-mm],[data-a],[data-t],[data-co],[data-x]{touch-action:manipulation;-webkit-user-select:none;user-select:none}'
+'button:focus{outline:none}button:focus-visible{outline:2px solid rgba(255,150,120,.75);outline-offset:2px}'
+'input[type=range],input[type=checkbox],input[type=radio]{accent-color:#c0392b}::selection{background:rgba(192,57,43,.45)}'
/* pantallas de título, dificultad, cooperativo y finales */
+'#ov{background:radial-gradient(120% 95% at 50% 38%,rgba(30,6,5,.8) 0%,rgba(8,2,2,.93) 58%,rgba(0,0,0,.97) 100%);justify-content:flex-start;overflow-y:auto;overflow-x:hidden;-webkit-overflow-scrolling:touch;touch-action:pan-y;cursor:default;box-sizing:border-box;padding:max(14px,env(safe-area-inset-top,0px)) max(16px,env(safe-area-inset-right,0px)) max(14px,env(safe-area-inset-bottom,0px)) max(16px,env(safe-area-inset-left,0px))}'
+'#ov>:first-child{margin-top:auto}#ov>:last-child{margin-bottom:auto}'
+'#ov h1{font-size:clamp(30px,min(8.5vw,14vh),72px);letter-spacing:.07em;line-height:1.05;margin:0 0 .18em;background:linear-gradient(180deg,#ff6a52 0%,#cf2219 46%,#6c0906 100%);-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent;filter:drop-shadow(0 3px 0 rgba(0,0,0,.9)) drop-shadow(0 0 16px rgba(200,25,20,.35))}'
+'#ov p{font-size:clamp(13px,min(2.3vw,4.3vh),17px);line-height:1.45;color:#dccabf}'
+'#ov .mm{gap:10px;margin:clamp(10px,3vh,20px) auto 0;width:min(340px,86vw);min-width:0}'
+'#ov button{border-radius:12px;padding:13px 18px;font:700 clamp(15px,min(2.3vw,4.6vh),18px)/1.1 Georgia,"Times New Roman",serif;letter-spacing:.13em;color:#f0e2da;background:linear-gradient(180deg,#2d1613 0%,#1b0c0b 100%);border:1px solid #5d1e1a;box-shadow:inset 0 1px 0 rgba(255,255,255,.07),inset 0 -2px 0 rgba(0,0,0,.35),0 3px 10px rgba(0,0,0,.55);transition:transform .08s ease,filter .12s ease,border-color .12s ease}'
+'#ov button.go,.box button.go,.box button.on,#ui8 button.go,#mapov button{background:linear-gradient(180deg,#b9291f 0%,#7e140e 55%,#5c0d0a 100%);border-color:#d3473a;box-shadow:inset 0 1px 0 rgba(255,255,255,.22),inset 0 -2px 0 rgba(0,0,0,.3),0 0 18px rgba(200,35,25,.35),0 3px 10px rgba(0,0,0,.6)}'
+'#ov button:active,.box button:active,#ui8 button:active,#mapov button:active,#mb:active{transform:scale(.96);filter:brightness(1.3)}'
+'@media (hover:hover){#ov button:hover,.box button:hover,#ui8 button:hover{filter:brightness(1.15);border-color:#a8382d}}'
/* celular acostado (pantalla baja): botones en dos columnas para que todo quepa sin cortarse */
+'@media (orientation:landscape) and (max-height:540px){#ov .mm{display:grid;grid-template-columns:1fr 1fr;width:min(600px,92vw);gap:8px}#ov .mm>button.go:first-child,#ov .mm>button:only-child{grid-column:1/-1}#ov button{padding:10px 12px}}'
/* menú de opciones */
+'#menu{z-index:27;background:radial-gradient(120% 100% at 50% 40%,rgba(22,5,4,.84),rgba(0,0,0,.95))}'
+'.box{border-radius:16px;border:1px solid #4f1b17;background:linear-gradient(180deg,#1e110f 0%,#120908 100%);box-shadow:0 24px 70px rgba(0,0,0,.85),inset 0 1px 0 rgba(255,255,255,.05);padding:18px 18px 14px;-webkit-overflow-scrolling:touch;touch-action:pan-y}'
+'.box h2{font-size:22px;letter-spacing:.24em;color:#e3382c;text-shadow:0 2px 0 #000;margin:0 0 12px}'
+'.box button,#ui8 button,#mapov button{border-radius:9px;padding:9px 13px;background:linear-gradient(180deg,#2d1613,#1b0c0b);border:1px solid #5d1e1a;color:#f0e2da;box-shadow:inset 0 1px 0 rgba(255,255,255,.06),0 2px 6px rgba(0,0,0,.5);font:600 14px Georgia,serif;letter-spacing:.03em;transition:transform .08s ease,filter .12s ease}'
+'.tabs{padding-bottom:10px;border-bottom:1px solid rgba(130,40,34,.35)}.tabs button{border-radius:999px;padding:8px 13px}'
+'.r{padding:5px 0;margin:5px 0;border-bottom:1px solid rgba(255,255,255,.04)}.r input[type=range]{width:48%;height:28px}.r input[type=checkbox]{width:22px;height:22px}'
/* botón de menú: en el celular, un círculo con el dibujo de tres rayas */
+'#mb{border-radius:10px;padding:7px 12px;background:linear-gradient(180deg,rgba(45,22,19,.94),rgba(27,12,11,.94));border:1px solid #5d1e1a;box-shadow:0 2px 8px rgba(0,0,0,.6);font:600 13px Georgia,serif;letter-spacing:.04em;transition:transform .08s ease,filter .12s ease}'
+'.touch #mb{width:44px;height:44px;padding:0;border-radius:50%;display:flex;align-items:center;justify-content:center;color:#f0e2da}.touch #mb .i20{width:22px;height:22px}'
+'body:not(.v20play) #mb,body.cut16 #mb,body.cut16 #cross{visibility:hidden}'
/* lo del juego no se ve detrás del menú principal ni de las pantallas finales */
+'body:not(.v20play) #hud,body:not(.v20play) #tc,body:not(.v20play) #hb16,body:not(.v20play) #cross,body:not(.v20play) #tip{visibility:hidden!important}'
/* dibujos */
+'.i20,.k20{fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round;pointer-events:none}'
+'.k20{width:1.35em;height:1.35em;vertical-align:-.34em;margin-right:.35em;padding:.2em;box-sizing:border-box;border-radius:50%;background:rgba(115,22,18,.92);border:1px solid rgba(255,150,130,.6);color:#fff;stroke-width:2.3}'
/* HUD más legible */
+'#hud{font-family:system-ui,-apple-system,Roboto,"Segoe UI",sans-serif}#hbar{border-radius:8px;overflow:hidden;border:1px solid rgba(0,0,0,.85);background:linear-gradient(180deg,#220606,#3a0b0b);box-shadow:0 2px 6px rgba(0,0,0,.6)}#hfill{box-shadow:inset 0 1px 0 rgba(255,255,255,.35),inset 0 -3px 6px rgba(0,0,0,.25)}#hbar span{font-weight:700;letter-spacing:.04em}'
+'#tip{font-family:system-ui,-apple-system,Roboto,"Segoe UI",sans-serif;font-weight:600;text-shadow:0 1px 3px #000,0 0 10px #000}'
+'.touch .mh18 i{display:none}'
/* celular: los mensajes van entre el joystick y los botones, encima de la barra de objetos (antes quedaban debajo de los botones) */
+'.touch #msg{left:calc(168px + env(safe-area-inset-left,0px));right:calc(252px + env(safe-area-inset-right,0px));bottom:calc(70px + env(safe-area-inset-bottom,0px));width:fit-content;margin:0 auto;font-size:13px;line-height:1.28}'
+'.touch #msg:not(:empty){background:rgba(10,4,3,.6);padding:4px 11px;border-radius:10px}'
/* celular: el aviso de acción ("Leer nota") justo debajo de la mira, más compacto, para no chocar con el mensaje */
+'.touch #tip{top:calc(50% + 8px);font-size:14px;line-height:1.3}'
/* minimapa */
+'#mini{border:2px solid rgba(125,32,26,.9);box-shadow:0 3px 12px rgba(0,0,0,.65),inset 0 0 12px rgba(0,0,0,.8)}'
+'.touch #mini{top:calc(62px + env(safe-area-inset-top,0px));pointer-events:auto}'
+'.touch #mini::after{content:"MAPA";position:absolute;left:50%;bottom:7px;transform:translateX(-50%);font:700 8px/1 system-ui,Roboto,sans-serif;letter-spacing:.12em;color:#f3e4dc;background:rgba(110,20,16,.85);padding:3px 6px;border-radius:99px;pointer-events:none}'
+'.touch:not(.nomini) #bM{display:none}'
/* controles táctiles: botones de vidrio oscuro con borde rojo, dibujo y palabra; se hunden al tocarlos */
+'.tb{flex-direction:column;gap:1px;color:#f5e8e1;background:radial-gradient(circle at 50% 32%,rgba(78,20,17,.66),rgba(16,5,5,.74) 72%);border:1.5px solid rgba(255,125,105,.32);box-shadow:0 4px 14px rgba(0,0,0,.55),inset 0 1px 0 rgba(255,255,255,.13);transition:transform .07s ease,background .1s ease}'
+'.tb *{pointer-events:none}.tb .i20{width:44%;height:44%}.tb b{font:700 8.5px/1 system-ui,-apple-system,Roboto,sans-serif;letter-spacing:.08em;opacity:.92}'
+'.tb.on{transform:scale(.93);background:radial-gradient(circle at 50% 32%,rgba(215,58,44,.92),rgba(120,20,15,.92) 72%);border-color:rgba(255,175,155,.75)}'
+'#bA .i20{width:40%;height:40%}#bA b{font-size:10px}'
+'#bA{width:84px;height:84px;right:calc(22px + env(safe-area-inset-right,0px));bottom:calc(26px + env(safe-area-inset-bottom,0px));border-color:rgba(255,125,105,.5);background:radial-gradient(circle at 50% 32%,rgba(140,30,24,.72),rgba(40,8,7,.8) 72%)}'
+'#bE,#bF,#bC,#bM,#bW,#bG{width:56px;height:56px}'
+'#bE{right:calc(118px + env(safe-area-inset-right,0px));bottom:calc(24px + env(safe-area-inset-bottom,0px))}'
+'#bF{right:calc(100px + env(safe-area-inset-right,0px));bottom:calc(96px + env(safe-area-inset-bottom,0px))}'
+'#bC{right:calc(36px + env(safe-area-inset-right,0px));bottom:calc(124px + env(safe-area-inset-bottom,0px))}'
+'#bW{right:calc(176px + env(safe-area-inset-right,0px));bottom:calc(92px + env(safe-area-inset-bottom,0px))}'
+'#bG{right:calc(190px + env(safe-area-inset-right,0px));bottom:calc(24px + env(safe-area-inset-bottom,0px))}'
+'#bM{right:calc(36px + env(safe-area-inset-right,0px));bottom:calc(190px + env(safe-area-inset-bottom,0px))}'
/* celulares angostos (16:9, 640 puntos): botones un poco más chicos para no tapar la barra de objetos */
+'@media (max-width:700px){#bE,#bF,#bC,#bM,#bW,#bG{width:50px;height:50px}#bA{width:76px;height:76px;right:calc(20px + env(safe-area-inset-right,0px))}'
+'#bE{right:calc(108px + env(safe-area-inset-right,0px))}#bG{right:calc(170px + env(safe-area-inset-right,0px))}#bW{right:calc(150px + env(safe-area-inset-right,0px))}'
+'#bF{right:calc(88px + env(safe-area-inset-right,0px))}#bC,#bM{right:calc(30px + env(safe-area-inset-right,0px))}.touch #msg{right:calc(230px + env(safe-area-inset-right,0px))}}'
+'#jb{background:radial-gradient(circle,rgba(255,255,255,.05) 0 62%,rgba(255,255,255,.015) 63%);border:1.5px solid rgba(255,140,120,.28);box-shadow:inset 0 0 22px rgba(0,0,0,.5),0 4px 14px rgba(0,0,0,.35)}'
+'#jk{background:radial-gradient(circle at 40% 35%,rgba(255,225,215,.6),rgba(150,42,36,.62));border:1px solid rgba(255,190,175,.45);box-shadow:0 3px 10px rgba(0,0,0,.6)}';
document.head.appendChild(st)}

/* ---- 6. por cuadro: estado de la pantalla, cinemática y redes de seguridad de la pausa ---- */
/* pausas extra sin ventana propia (la v21 la reemplaza: minijuegos y sustos) */
let pauseX20=()=>false;
const _hud20=hud;hud=function(){_hud20();const b=document.body;
 const pl=S.st=='play';if(b._p20!==pl){b._p20=pl;b.classList.toggle('v20play',pl)}
 F20.skip=(menuOn20()||mapOpen||uiOpen||(!pl&&$('ov').style.display!='none'))&&((++F20.k)%4)!=0;
 const nm=!cfg.mini;if(b._m20!==nm){b._m20=nm;b.classList.toggle('nomini',nm)}
 if(b._t20!==!!cfg.touch){b._t20=!!cfg.touch;$('mb').innerHTML=cfg.touch?I20('menu'):'☰ Menú (Esc)'}
 if(CUT.on)cutHide20();else if(CUTH20.length)cutShow20();
 /* nunca jugar con una ventana encima, ni quedar en pausa sin ninguna ventana */
 if(pl&&!CUT.on){const ov=uiOpen||mapOpen||menuOn20()||pauseX20();if(ov&&!paused)paused=true;else if(!ov&&paused)paused=false}
 /* la cinta apaga el sonido del juego: si ya no hay nota abierta, el sonido vuelve sí o sí */
 if(TAPE18&&!uiOpen)tapeMute18(false)};
