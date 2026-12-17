/* v25d: las 3 músicas de terror del usuario (menú, exploración y persecución/jefe) suenan encima de la música sintetizada.
   Se mezclan con un cruce suave según lo que pasa en el juego (mzState22). Van en el HTML como MP3 de 64 kbps (musdata25.js).
   Arranca con el mismo gesto que la música vieja (musPlay) y se pausa con musStop (ventana oculta, menú de pausa). */
const MP25={on:0,a:null,w:{menu:0,explorar:0,persecucion:0},t:0,iv:0};
function mp25Make(){if(MP25.a||typeof MD25=='undefined')return;MP25.a={};for(const k in MD25){const a=new Audio(MD25[k]);a.loop=true;a.preload='auto';a.volume=0;MP25.a[k]=a}}
function mp25Tick(){if(!MP25.on||!MP25.a||document.hidden)return;const now=performance.now(),dt=Math.min(.5,(now-MP25.t)/1000||0);MP25.t=now;
 let st='explore';try{st=mzState22()}catch(e){}
 const tg={menu:0,explorar:0,persecucion:0};if(st=='menu'||st=='end')tg.menu=1;else if(st=='chase'||st=='boss')tg.persecucion=1;else if(st!='mute')tg.explorar=1;
 const vol=Math.max(0,Math.min(1,(cfg.music==null?.55:cfg.music)*(cfg.master==null?.8:cfg.master)))*.9;
 for(const k in MP25.a){const w=MP25.w[k]+(tg[k]-MP25.w[k])*Math.min(1,dt*1.4);MP25.w[k]=w;const a=MP25.a[k];a.volume=Math.max(0,Math.min(1,w*vol));
  if(a.paused){const p=a.play();if(p&&p.catch)p.catch(()=>{})}}}
function mp25Start(){mp25Make();if(!MP25.a)return;MP25.on=1;if(typeof MZ22!='undefined')MZ22.lvl=.35;MP25.t=performance.now();if(!MP25.iv)MP25.iv=setInterval(mp25Tick,150);mp25Tick()}
function mp25Pause(){MP25.on=0;if(typeof MZ22!='undefined')MZ22.lvl=1;if(MP25.a)for(const k in MP25.a)try{MP25.a[k].pause()}catch(e){}}
const _mpPlay25=musPlay;musPlay=function(){_mpPlay25();try{mp25Start()}catch(e){console.warn(e)}};
const _mpStop25=musStop;musStop=function(){_mpStop25();mp25Pause()};
