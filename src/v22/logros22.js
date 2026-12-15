/* ===================== v22: logros =====================
   Se guardan en localStorage ('carnicero_logros22'): {u:{id:fecha}, st:{muertes,mg,armas}, pj, tg, pjOn, nuevo}.
   - pj=1: modo pajero obligatorio (después del susto de los carteles): etiqueta en línea y dificultad extra.
   - Con pj=1, al completar todos los logros se gana "Eres un pajero y un tryhard": se borra todo menos los
     2 logros del modo pajero, se apaga el modo (tg=1: desde ahí se puede activar o desactivar con un botón).
   lgUnlock22(id) desbloquea; lgOpen22() abre la pantalla; pjOn22() dice si el modo pajero está activo. */
const LG22={key:'carnicero_logros22',d:null,q:[],shown:0,open:0};
const HUM22={basic:1,navaja:1,club:1,cuchillo:1,mazo:1,pistola:1,escopeta:1,escritor:1,lider:1};
function lgData22(){if(LG22.d)return LG22.d;let d=null;try{d=JSON.parse(localStorage.getItem(LG22.key)||'null')}catch(e){}
 d=d&&typeof d=='object'?d:{};d.u=d.u&&typeof d.u=='object'?d.u:{};d.st=Object.assign({muertes:0,mg:0,armas:{}},d.st||{});
 d.pj=d.pj?1:0;d.tg=d.tg?1:0;d.pjOn=d.pjOn?1:0;return LG22.d=d}
function lgSave22(){try{localStorage.setItem(LG22.key,JSON.stringify(LG22.d))}catch(e){}}
function pjOn22(){const d=lgData22();return !!(d.pj||d.tg&&d.pjOn)}
function lgWeps22(){return SHOPI.filter(i=>PW[i[0]]).map(i=>i[0])}
function lgList22(){const L=[],D=Object.keys(DIF);
 const fin=[['fuga','La fuga','🚪','Escapa sin liberar a 4 humanos y sin matarlos a todos'],['rev','La revolución','✊','Libera a 4 o más humanos y escapa con ellos'],['car','El carnicero','🔪','Mata a los humanos y a sus líderes antes de escapar']];
 for(const f of fin)for(const k of D)L.push({id:'fin_'+f[0]+'_'+k,n:f[1]+' · '+DIF[k].n,ic:f[2],d:f[3]+' (dificultad '+DIF[k].n+').',g:'Finales'});
 L.push({id:'playa',n:'Vacaciones',ic:'🏖',d:'Escapa sin liberar a nadie y llega a la playa.',g:'Finales'});
 L.push({id:'notas',n:'Archivista',ic:'📜',d:'Lee todas las notas de la fábrica (se suman entre partidas).',g:'Exploración',pr:()=>[Math.min(NOTES.length,Object.keys(READ).length),NOTES.length]});
 L.push({id:'speed',n:'Speedrun',ic:'⏱',d:'Termina el juego en menos de 12 minutos de juego.',g:'Desafíos'});
 L.push({id:'manos',n:'Manos limpias',ic:'🕊',d:'Escapa sin matar a ningún humano (el capataz y los trajeados no cuentan).',g:'Desafíos'});
 L.push({id:'libre',n:'Libertador',ic:'🔓',d:'Libera a todos los prisioneros en una sola partida.',g:'Desafíos'});
 L.push({id:'coop',n:'Somos dos',ic:'👥',d:'Termina el juego en cooperativo.',g:'Desafíos'});
 L.push({id:'capataz',n:'Fin del turno',ic:'🐗',d:'Derrota al capataz Zahir Robinson.',g:'Jefes'});
 L.push({id:'escritor',n:'Fin del diario',ic:'📖',d:'Rompe todas las páginas del escritor y derrótalo.',g:'Jefes'});
 L.push({id:'lider',n:'Sin nombre',ic:'💀',d:'Derrota a Gaspar Kerrol, el líder humano.',g:'Jefes'});
 L.push({id:'arsenal',n:'Arsenal',ic:'🗡',d:'Compra todas las armas de la tienda (se suman entre partidas).',g:'Colección',pr:()=>{const w=lgWeps22(),a=lgData22().st.armas;return[w.filter(k=>a[k]).length,w.length]}});
 L.push({id:'mini',n:'Manos firmes',ic:'🔧',d:'Completa 15 minijuegos.',g:'Colección',pr:()=>[Math.min(15,lgData22().st.mg),15]});
 L.push({id:'muertes',n:'Plato del día',ic:'🍖',d:'Muere 10 veces.',g:'Colección',pr:()=>[Math.min(10,lgData22().st.muertes),10]});
 L.push({id:'cuadro',n:'No debiste mirar',ic:'🖼',d:'Mira fijamente un cuadro grotesco hasta que te mire de vuelta.',g:'Secretos',sec:1});
 L.push({id:'pajero',n:'Eres un pajero',ic:'🫣',d:'Quédate 5 minutos mirando a las monas chinas.',g:'Secretos',sec:1,keep:1});
 L.push({id:'tryhard',n:'Eres un pajero y un tryhard',ic:'👑',d:'Pásate el modo pajero en todas las dificultades y completa todos los logros en ese modo.',g:'Secretos',sec:1,keep:1});
 return L}
/* --- desbloquear --- */
function lgUnlock22(id,extra){const d=lgData22();if(d.u[id])return false;const a=lgList22().find(x=>x.id==id);if(!a)return false;
 d.u[id]=Date.now();lgSave22();lgToast22(a,extra);setTimeout(lgCheckAll22,50);return true}
function lgCheckAll22(){const d=lgData22();if(!d.pj)return;const L=lgList22();if(!L.every(a=>a.keep||d.u[a.id]))return;
 /* modo pajero completo: tryhard, se reinicia todo menos los 2 logros del modo pajero y se apaga */
 d.u.tryhard=d.u.tryhard||Date.now();lgWipe22(true);d.pj=0;d.tg=1;d.pjOn=0;lgSave22();try{setDiff(cfg.diff)}catch(e){}
 lgToast22(L.find(a=>a.id=='tryhard'),'Se apagó el modo pajero. Desde Logros puedes activarlo o desactivarlo.')}
/* borra el progreso (logros, notas leídas, contadores); keep2: deja los 2 logros del modo pajero */
function lgWipe22(keep2){const d=lgData22(),u={};if(keep2)for(const k of['pajero','tryhard'])if(d.u[k])u[k]=d.u[k];d.u=u;d.st={muertes:0,mg:0,armas:{}};
 for(const k in READ)delete READ[k];try{localStorage.setItem('notas47','{}')}catch(e){}lgSave22()}
/* --- avisos --- */
function lgChime22(a){if(!ac())return;const t=AC.currentTime,out=AC.createGain();out.gain.value=.9;out.connect(bs.sfx);
 if(a.id=='pajero'){[[58,.0],[57,.42],[56,.84],[55,1.26]].forEach(([m,dt],i)=>{const o=AC.createOscillator(),f=AC.createBiquadFilter(),g=AC.createGain(),l=AC.createOscillator(),lg=AC.createGain();
   o.type='sawtooth';o.frequency.value=mzF22(m);f.type='lowpass';f.frequency.value=900;l.frequency.value=6;lg.gain.value=i==3?7:2;l.connect(lg);lg.connect(o.frequency);
   if(i==3)o.frequency.exponentialRampToValueAtTime(mzF22(m)*.86,t+dt+1.1);g.gain.setValueAtTime(0,t+dt);g.gain.linearRampToValueAtTime(.16,t+dt+.05);g.gain.setValueAtTime(.16,t+dt+(i==3?.9:.32));g.gain.exponentialRampToValueAtTime(.0001,t+dt+(i==3?1.3:.4));
   o.connect(f);f.connect(g);g.connect(out);o.start(t+dt);l.start(t+dt);o.stop(t+dt+1.4);l.stop(t+dt+1.4)});return}
 (a.sec?[62,69,74,78,81]:[67,71,74,79]).forEach((m,i)=>{const o=AC.createOscillator(),g=AC.createGain(),s=t+i*.085;o.frequency.value=mzF22(m);g.gain.setValueAtTime(0,s);g.gain.linearRampToValueAtTime(.11,s+.008);g.gain.exponentialRampToValueAtTime(.0001,s+1.3);o.connect(g);g.connect(out);o.start(s);o.stop(s+1.4)})}
function lgToast22(a,extra){if(!a)return;LG22.q.push([a,extra]);if(!LG22.shown)lgNext22()}
function lgNext22(){const x=LG22.q.shift();if(!x){LG22.shown=0;return}LG22.shown=1;const[a,extra]=x;let el=$('lg22t');
 if(!el){el=document.createElement('div');el.id='lg22t';document.body.appendChild(el)}
 el.innerHTML='<div class="i">'+a.ic+'</div><div><small>'+(a.sec?'LOGRO SECRETO DESBLOQUEADO':'LOGRO DESBLOQUEADO')+'</small><b>'+a.n+'</b><span>'+(extra||a.d)+'</span></div>';
 el.className=a.sec?'sec':'';void el.offsetWidth;el.classList.add('on');try{lgChime22(a)}catch(e){}
 setTimeout(()=>{el.classList.remove('on');setTimeout(lgNext22,550)},a.keep?7000:4300)}
/* --- pantalla de logros --- */
function lgOpen22(){const d=lgData22(),L=lgList22();let el=$('lg22');
 if(!el){el=document.createElement('div');el.id='lg22';document.body.appendChild(el);el.addEventListener('click',lgClick22)}
 const got=L.filter(a=>d.u[a.id]).length;let h='<div class="bx"><h2>🏆 LOGROS <small>'+got+' / '+L.length+'</small></h2>';
 if(d.pj)h+='<div class="pj">🫣 MODO PAJERO ACTIVO: tienes la etiqueta "PAJERO" en el modo en línea y más dificultad en todos los modos. Para quitártelo, completa todos los logros.</div>';
 else if(d.tg)h+='<div class="pj ok">Modo pajero (etiqueta y dificultad extra): <button data-lg="tg" class="'+(d.pjOn?'go':'')+'">'+(d.pjOn?'ACTIVADO':'DESACTIVADO')+'</button></div>';
 let g='';for(const a of L){if(a.g!=g){g=a.g;h+='<h3>'+g+'</h3>'}const u=d.u[a.id],hid=a.sec&&!u,p=a.pr&&!u?a.pr():null;
  h+='<div class="lg'+(u?' u':'')+(a.sec?' s':'')+'"><div class="i">'+(hid?'❔':a.ic)+'</div><div class="t"><b>'+(hid?'???':a.n)+'</b><span>'+(hid?'Logro secreto.':a.d)+'</span>'+
   (p?'<i><u style="width:'+Math.round(100*p[0]/Math.max(1,p[1]))+'%"></u><em>'+p[0]+' / '+p[1]+'</em></i>':'')+(u?'<em class="f">✔ '+new Date(u).toLocaleDateString()+'</em>':'')+'</div></div>'}
 h+='<div class="ft"><button data-lg="x" class="go">Cerrar</button></div></div>';el.innerHTML=h;el.style.display='flex';LG22.open=1}
function lgClose22(){const el=$('lg22');if(el)el.style.display='none';LG22.open=0}
function lgClick22(e){const b=e.target.closest&&e.target.closest('[data-lg]');if(e.target.id=='lg22'){lgClose22();return}if(!b)return;e.stopPropagation();const k=b.dataset.lg;
 if(k=='x')lgClose22();else if(k=='tg'){const d=lgData22();d.pjOn=d.pjOn?0:1;lgSave22();try{setDiff(cfg.diff)}catch(er){}lgOpen22()}}
addEventListener('keydown',e=>{if(LG22.open&&(e.key=='Escape'||e.key=='Esc')){lgClose22();e.preventDefault();e.stopImmediatePropagation()}},true);
{const st=document.createElement('style');st.textContent=
 '#lg22t{position:fixed;top:12px;left:50%;transform:translate(-50%,-160%);transition:transform .5s cubic-bezier(.2,1.3,.4,1);z-index:10050;display:flex;gap:12px;align-items:center;background:linear-gradient(#2c0d0d,#130505);border:2px solid #a83232;border-radius:10px;padding:10px 18px 10px 12px;color:#f3e3d0;font:15px Georgia,serif;box-shadow:0 8px 30px rgba(0,0,0,.75);max-width:min(560px,92vw);pointer-events:none}'+
 '#lg22t.on{transform:translate(-50%,0)}#lg22t .i{font-size:36px;line-height:1}#lg22t small{display:block;color:#e8a35a;letter-spacing:2px;font-size:10px}#lg22t b{display:block;font-size:17px;margin:1px 0}#lg22t span{display:block;font-size:12px;opacity:.85}'+
 '#lg22t.sec{border-color:#d4af37;background:linear-gradient(#2e2106,#120c02)}#lg22t.sec small{color:#ffd76a}'+
 '#lg22{position:fixed;inset:0;z-index:10040;display:none;align-items:center;justify-content:center;background:rgba(5,2,2,.82);font-family:Georgia,serif;color:#eadbc8}'+
 '#lg22 .bx{width:min(860px,94vw);max-height:90vh;overflow:auto;background:linear-gradient(#1b0b0b,#0d0505);border:2px solid #6e1d1d;border-radius:12px;padding:14px 18px;box-shadow:0 10px 50px #000;-webkit-overflow-scrolling:touch}'+
 '#lg22 h2{margin:2px 0 8px;color:#e04848;letter-spacing:3px;font-size:24px}#lg22 h2 small{color:#d9b48a;font-size:15px;letter-spacing:1px;margin-left:8px}'+
 '#lg22 h3{grid-column:1/-1;margin:12px 0 2px;color:#d9a06a;font-size:14px;letter-spacing:2px;text-transform:uppercase;border-bottom:1px solid #4a1a1a}'+
 '#lg22 .bx{display:grid;grid-template-columns:1fr 1fr;column-gap:12px;row-gap:6px;align-content:start}#lg22 h2,#lg22 .pj,#lg22 .ft{grid-column:1/-1}'+
 '#lg22 .lg{display:flex;gap:10px;align-items:center;background:#170909;border:1px solid #3a1515;border-radius:8px;padding:7px 9px;opacity:.55;filter:grayscale(.85)}'+
 '#lg22 .lg.u{opacity:1;filter:none;border-color:#8a2a2a;background:#260c0c}#lg22 .lg.s.u{border-color:#b8912b;background:#261c07}'+
 '#lg22 .lg .i{font-size:28px;width:36px;text-align:center}#lg22 .lg b{display:block;font-size:14px}#lg22 .lg span{display:block;font-size:12px;opacity:.8}'+
 '#lg22 .lg i{display:block;position:relative;height:13px;margin-top:4px;background:#2a1010;border-radius:7px;overflow:hidden;font-style:normal}#lg22 .lg i u{position:absolute;left:0;top:0;bottom:0;background:#8a2a2a}#lg22 .lg i em{position:relative;font-size:10px;padding-left:6px}'+
 '#lg22 em.f{display:block;font-size:11px;color:#9fd18a;font-style:normal;margin-top:2px}'+
 '#lg22 .pj{background:#3a0d24;border:1px solid #ff4fa3;color:#ffd0e8;border-radius:8px;padding:8px 10px;font-size:13px}#lg22 .pj.ok{background:#1d1a0a;border-color:#d4af37;color:#f5e6b0}'+
 '#lg22 button{font:14px Georgia,serif;background:#2a1010;color:#f1dcc4;border:1px solid #7a2a2a;border-radius:6px;padding:8px 16px;cursor:pointer;touch-action:manipulation}#lg22 button.go{background:#8a1f1f;border-color:#d04a4a}'+
 '#lg22 .ft{text-align:center;margin-top:10px}@media (max-width:640px){#lg22 .bx{grid-template-columns:1fr}}'+
 '#pj22b{position:fixed;left:10px;bottom:10px;z-index:30;font:bold 13px Georgia,serif;color:#ff4fa3;text-shadow:0 0 6px #000,0 0 2px #000;letter-spacing:2px;pointer-events:none;display:none}';
 document.head.appendChild(st)}
/* botón en el menú principal y en la pausa */
const _mm22=mainMenu;mainMenu=function(){_mm22();try{const mm=$('ov').querySelector('.mm');if(mm&&!mm.querySelector('[data-mm="logros"]')){const b=document.createElement('button');b.dataset.mm='logros';b.textContent='🏆 LOGROS';const o=mm.querySelector('[data-mm="opt"]');mm.insertBefore(b,o||null)}
 const d=lgData22();if(d.nuevo){d.nuevo=0;lgSave22();setTimeout(()=>{lgToast22(lgList22().find(a=>a.id=='pajero'),'Perdiste todo tu progreso. Ahora tienes la etiqueta "PAJERO" en línea y más dificultad. Completa todos los logros para quitártela.')},900)}}catch(e){console.warn(e)}};
$('ov').addEventListener('click',e=>{const b=e.target.closest&&e.target.closest('[data-mm="logros"]');if(b)lgOpen22()});
const _bm22=buildMenu;buildMenu=function(){_bm22();try{const box=$('menu').querySelector('.box');if(!box)return;const rows=box.querySelectorAll('.pre'),row=rows[rows.length-2]||rows[0];
 if(row&&!row.querySelector('[data-a="logros"]')){const b=document.createElement('button');b.dataset.a='logros';b.textContent='🏆 Logros';row.appendChild(b)}}catch(e){console.warn(e)}};
$('menu').addEventListener('click',e=>{const b=e.target.closest&&e.target.closest('[data-a="logros"]');if(b){e.stopPropagation();lgOpen22()}},true);
/* --- seguimiento --- */
const _end22=end;end=function(k){const was=S&&S.st;_end22(k);try{lgEnd22(k,was)}catch(e){console.warn(e)}};
function lgEnd22(k,was){if(was!='play')return;const d=lgData22();
 if(k=='over'){if(S.st!='over')return;d.st.muertes++;lgSave22();if(d.st.muertes>=10)lgUnlock22('muertes');return}
 if(k!='win'||S.st!='win')return;const c=S.kills>=G&&S.freed<PF,r=S.freed>=PF,dk=DIF[cfg.diff]?cfg.diff:'normal';
 lgUnlock22('fin_'+(c?'car':r?'rev':'fuga')+'_'+dk);
 if(!c&&!r&&(S.freed||0)==0&&S.cap&&!S.cap.some(q=>q.free))lgUnlock22('playa');
 if(S.t<12*60*60)lgUnlock22('speed');
 if(!(S.hk22>0))lgUnlock22('manos');
 if(S.cap&&S.cap.length&&S.cap.every(q=>q.free))lgUnlock22('libre');
 if(NET.role!='off')lgUnlock22('coop')}
const _die22=die;die=function(e){try{if(e&&HUM22[e.t]&&S&&!e.hk22){e.hk22=1;S.hk22=(S.hk22||0)+1}}catch(er){}return _die22(e)};
const _mgc22=mgClose21;mgClose21=function(win){const on=MG21.on;_mgc22(win);if(win&&on){const d=lgData22();d.st.mg++;lgSave22();if(d.st.mg>=15)lgUnlock22('mini')}};
const _sc22=scare21;scare21=function(p){const was=p&&p.used;_sc22(p);if(p&&!was&&p.used&&cfg.scare21!==false)setTimeout(()=>lgUnlock22('cuadro'),1950)};
setInterval(()=>{try{if(!S||S.st!='play')return;const d=lgData22();
 if(S.bossDead)lgUnlock22('capataz');if(S.b2w)lgUnlock22('escritor');if(S.b2l)lgUnlock22('lider');
 if(S.owned){let ch=0;for(const k in S.owned)if(S.owned[k]&&PW[k]&&!d.st.armas[k]){d.st.armas[k]=1;ch=1}if(ch){lgSave22();const w=lgWeps22();if(w.every(k=>d.st.armas[k]))lgUnlock22('arsenal')}}
 if(Object.keys(READ).length>=NOTES.length)lgUnlock22('notas');
 const b=$('pj22b')||(()=>{const x=document.createElement('div');x.id='pj22b';x.textContent='🫣 PAJERO';document.body.appendChild(x);return x})();b.style.display=pjOn22()?'block':'none'}catch(e){console.warn(e)}},1000);
/* --- modo pajero: más dificultad en todos los modos --- */
const _sd22=setDiff;setDiff=function(k){_sd22(k);if(pjOn22())for(const t in WP){WP[t].dmg*=1.4;WP[t].hp*=1.3;WP[t].spd*=1.12}};
const _in22=init;init=function(){_in22();try{if(pjOn22()&&S){S.mhp=Math.round(S.mhp*.8);S.hp=Math.min(S.hp,S.mhp)}const b=$('pj22b');if(b)b.style.display='none'}catch(e){console.warn(e)}};
setDiff(cfg.diff);
