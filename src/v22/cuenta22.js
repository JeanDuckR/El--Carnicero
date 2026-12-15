/* ===== v24: cuenta (iniciar sesión y guardar el progreso en el servidor) =====
   Pestaña "👤 Cuenta" de Opciones. Lo que el juego guarda entre partidas (logros, contadores y notas leídas) se sube al servidor de
   "En línea" (server/cuentas.js) para no perderlo al cambiar de aparato, reinstalar o actualizar el juego.
   El servidor solo guarda un paquete y un número de versión (rev); aquí se decide cómo se unen los paquetes:
   - era: sube cada vez que se borra el progreso (susto del cuadro del gerente o modo pajero completo). Gana la era más alta, entera,
     para que el castigo no se esquive entrando desde otro aparato.
   - misma era: se suma todo (logro más antiguo, contadores más altos, notas de los dos).
   También hay un código de respaldo (un texto) que sirve sin internet. Pruebas: pruebas/v22/cuenta.py */
const CU22={k:'carnicero_cuenta22',s:null,busy:0,ok:1,again:0,tmr:0,msg:'',mk:'',err:'',nota:'',info:null,infoBusy:0,form:0};
try{const j=JSON.parse(localStorage.getItem(CU22.k)||'null');if(j&&typeof j.u=='string'&&typeof j.tk=='string')CU22.s=j}catch(e){}
function cuSaveS22(){try{if(CU22.s)localStorage.setItem(CU22.k,JSON.stringify(CU22.s));else localStorage.removeItem(CU22.k)}catch(e){}}
/* dirección HTTP del servidor de En línea (o el mismo servidor si el juego se abrió desde él) */
function cuBase22(){if(SERVED)return location.origin;let u='';try{u=netURL('online',cfg.naddrO)}catch(e){}return u?u.replace(/^ws/i,'http').replace(/\/ws$/,''):''}
/* pide algo al servidor; devuelve el JSON (con .http) también si fue 401/409/etc. y lanza {mensaje} si no hubo respuesta útil */
async function cuFetch22(ruta,metodo,cuerpo,srv,tk,ms){
 const base=srv||cuBase22();if(!base)throw{mensaje:'No hay dirección de servidor. Escríbela en el menú En línea.'};
 const ac=new AbortController(),to=setTimeout(()=>ac.abort(),ms||70000);
 try{const r=await fetch(base+'/api/cuenta/'+ruta,{method:metodo,headers:Object.assign({'Content-Type':'application/json'},tk?{Authorization:'Bearer '+tk}:{}),body:cuerpo?JSON.stringify(cuerpo):undefined,signal:ac.signal,cache:'no-store'});
  let j=null;try{j=await r.json()}catch(e){}
  if(!j||typeof j!='object')throw{http:r.status,mensaje:r.status==404?'Este servidor todavía no tiene cuentas: falta actualizarlo.':'El servidor respondió algo raro.'};
  j.http=r.status;return j}
 catch(e){if(e&&e.mensaje)throw e;throw{mensaje:e&&e.name=='AbortError'?'El servidor tardó demasiado. Si estaba dormido, inténtalo otra vez en un minuto.':'No se pudo conectar con el servidor. Revisa tu internet.'}}
 finally{clearTimeout(to)}}
function cuOk22(j){if(!j||!j.ok)throw j||{mensaje:'No se pudo.'};return j}
function cuMail22(j){const s=CU22.s;if(s&&j&&typeof j.correo=='string'){s.mail=j.correo;s.pend=j.pend?1:0;cuSaveS22()}}

/* ---- el paquete: forma, unión y aplicación ---- */
function cuObj22(o,num){const r={};if(o&&typeof o=='object')for(const k in o){const v=o[k];if(num){if(typeof v=='number'&&isFinite(v)&&v>0)r[k]=v}else if(v)r[k]=1}return r}
function cuNorm22(b){b=b&&typeof b=='object'?b:{};const l=b.logros&&typeof b.logros=='object'?b.logros:{},st=l.st&&typeof l.st=='object'?l.st:{};
 return{v:1,era:Math.max(0,b.era|0),t:+b.t>0?+b.t:0,logros:{u:cuObj22(l.u,1),st:{muertes:Math.max(0,st.muertes|0),mg:Math.max(0,st.mg|0),armas:cuObj22(st.armas)},pj:l.pj?1:0,tg:l.tg?1:0,pjOn:l.pjOn?1:0},notas:cuObj22(b.notas)}}
function cuBlob22(){const d=lgData22();return cuNorm22({era:d.era,t:d.mt,logros:{u:d.u,st:d.st,pj:d.pj,tg:d.tg,pjOn:d.pjOn},notas:READ})}
function cuMerge22(a,b){if(!a)return cuNorm22(b);if(!b)return cuNorm22(a);a=cuNorm22(a);b=cuNorm22(b);
 if(a.era!=b.era)return a.era>b.era?a:b;
 const o={v:1,era:a.era,t:Math.max(a.t,b.t),logros:{u:{},st:{armas:{}},pj:0,tg:0,pjOn:0},notas:{}},L=o.logros;
 for(const x of[a,b]){for(const id in x.logros.u){const t=x.logros.u[id];if(!(id in L.u)||t<L.u[id])L.u[id]=t}
  for(const k in x.logros.st.armas)L.st.armas[k]=1;for(const k in x.notas)o.notas[k]=1;L.pj|=x.logros.pj;L.tg|=x.logros.tg}
 L.st.muertes=Math.max(a.logros.st.muertes,b.logros.st.muertes);L.st.mg=Math.max(a.logros.st.mg,b.logros.st.mg);
 L.pjOn=a.t==b.t?(a.logros.pjOn|b.logros.pjOn):(a.t>b.t?a:b).logros.pjOn;return o}
function cuCanon22(o){if(Array.isArray(o))return o.map(cuCanon22);if(o&&typeof o=='object'){const r={};for(const k of Object.keys(o).sort())r[k]=cuCanon22(o[k]);return r}return o}
function cuSame22(a,b){return JSON.stringify(cuCanon22(cuNorm22(a)))==JSON.stringify(cuCanon22(cuNorm22(b)))}
const _cuSave22=lgSave22;   /* el guardado de verdad (sin marcar cambios) */
/* deja el paquete unido en el aparato; true si cambió algo */
function cuApply22(m){if(cuSame22(cuBlob22(),m))return false;const d=lgData22(),l=m.logros,pj0=pjOn22();
 d.era=m.era;d.u=Object.assign({},l.u);d.st={muertes:l.st.muertes,mg:l.st.mg,armas:Object.assign({},l.st.armas)};d.pj=l.pj;d.tg=l.tg;d.pjOn=l.pjOn;d.mt=m.t;
 for(const k in READ)delete READ[k];for(const k in m.notas)READ[k]=1;
 _cuSave22();try{localStorage.setItem('notas47',JSON.stringify(READ))}catch(e){}
 if(pjOn22()!=pj0){try{setDiff(cfg.diff)}catch(e){}}return true}

/* ---- sincronizar: bajar, unir, aplicar y subir (si otro aparato guardó en medio, se repite) ---- */
function cuSoon22(ms){if(!CU22.s||CU22.s.venc||CU22.tmr)return;CU22.tmr=setTimeout(()=>{CU22.tmr=0;cuSync22()},ms||8000)}
async function cuSync22(){const s=CU22.s;if(!s||s.venc)return false;if(CU22.busy){CU22.again=1;return false}
 CU22.busy=1;CU22.err='';CU22.nota='';cuRefresh22();let reintento=0;
 try{for(let i=0;i<5;i++){
   const g=cuOk22(await cuFetch22('datos','GET',null,s.srv,s.tk));
   if(g.datos&&g.datos.v>1)throw{mensaje:'Tu cuenta tiene datos de una versión más nueva del juego. Actualiza el juego para sincronizar.'};
   const era0=lgData22().era|0,m=cuMerge22(cuBlob22(),g.datos);
   if(cuApply22(m)&&m.era>era0){CU22.nota='Tu cuenta tenía el progreso reiniciado (modo pajero) y se aplicó aquí.';try{say(CU22.nota,420)}catch(e){}}
   s.rev=g.rev;cuMail22(g);if(g.datos&&cuSame22(m,g.datos))break;
   const p=await cuFetch22('datos','PUT',{rev:g.rev,datos:m},s.srv,s.tk);
   if(p.ok){s.rev=p.rev;break}if(p.http!=409)throw p}
  s.t=Date.now();CU22.ok=1;cuSaveS22()}
 catch(e){CU22.ok=0;CU22.err=e&&e.mensaje||'No se pudo sincronizar.';if(e&&e.http==401){s.venc=1;cuSaveS22()}else reintento=1}
 finally{CU22.busy=0}
 if(CU22.again){CU22.again=0;cuSoon22(1500)}else if(reintento)cuSoon22(60000);
 cuRefresh22();return CU22.ok}
/* cualquier cambio de logros, el borrado de progreso y las notas nuevas piden guardar en unos segundos */
lgSave22=function(){try{LG22.d.mt=Date.now()}catch(e){}_cuSave22.apply(this,arguments);cuSoon22(8000)};
const _cuWipe22=lgWipe22;lgWipe22=function(){_cuWipe22.apply(this,arguments);const d=lgData22();d.era=(d.era|0)+1;lgSave22();cuSoon22(2000)};
const _cuNote22=showNote;showNote=function(i){const had=READ[i],r=_cuNote22.apply(this,arguments);if(!had&&READ[i])cuSoon22(8000);return r};
setTimeout(()=>{if(CU22.s&&!CU22.s.venc)cuSync22()},5000);
document.addEventListener('visibilitychange',()=>{if(document.hidden){if(CU22.tmr){clearTimeout(CU22.tmr);CU22.tmr=0;cuSync22()}}else if(CU22.s&&!CU22.s.venc&&Date.now()-(CU22.s.t||0)>300000)cuSync22()});

/* ---- código de respaldo (sirve sin internet) ---- */
function cuHash22(s){let h=2166136261;for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,16777619)}return(h>>>0).toString(16).padStart(8,'0')}
function cuCode22(b){const j=btoa(unescape(encodeURIComponent(JSON.stringify(b))));return'CARN1-'+j+'-'+cuHash22(j)}
function cuDecode22(t){t=String(t||'').replace(/\s+/g,'');const m=/^CARN1-([A-Za-z0-9+/=]+)-([0-9a-f]{8})$/.exec(t);if(!m||cuHash22(m[1])!=m[2])return null;
 try{const b=JSON.parse(decodeURIComponent(escape(atob(m[1]))));return b&&typeof b=='object'?b:null}catch(e){return null}}

/* ---- pantalla ---- */
OPT.cta=[];
function cuMsg22(t,k){CU22.msg=t||'';CU22.mk=k==1?'ok':k==0?'er':'';cuRefresh22()}
function cuAgo22(t){const m=Math.round((Date.now()-t)/60000);return m<1?'hace unos segundos':m<60?'hace '+m+' min':m<1440?'hace '+Math.round(m/60)+' h':'hace '+Math.round(m/1440)+' días'}
function cuEstado22(){const s=CU22.s;if(!s)return'';if(CU22.busy)return'Guardando…';if(CU22.err)return'No se pudo guardar ('+CU22.err+') '+(s.venc?'':'Se vuelve a intentar solo.');
 return(s.t?'Guardado '+cuAgo22(s.t)+'.':'Todavía no se guardó.')+(CU22.nota?' '+CU22.nota:'')}
function cuSrv22(){const i=CU22.info;if(!i)return'Conectando con el servidor…';if(!i.ok)return i.http==404?'Este servidor todavía no tiene cuentas: falta actualizarlo.':'No se pudo hablar con el servidor'+(i.err?' ('+i.err+')':'')+'.';
 return i.dur?'':'Aviso: este servidor guarda las cuentas en un disco temporal y pueden borrarse. Guarda también un código de respaldo.'}
function cuRefresh22(){try{if(!menuOn20()||tab!='cta')return;const m=$('cuMsg'),e=$('cuEst'),v=$('cuSrv');
 if(m){m.className='cm '+(CU22.mk||'');m.textContent=CU22.msg||''}if(e)e.textContent=cuEstado22();if(v)v.textContent=cuSrv22();
 document.querySelectorAll('.cu22 [data-cu]').forEach(b=>{b.disabled=!!CU22.busy&&b.dataset.cu!='out'&&b.dataset.cu!='no'})}catch(e){}}
async function cuInfo22(){const ahora=Date.now();if(CU22.info&&ahora-CU22.info.t<60000){cuRefresh22();return}if(CU22.infoBusy)return;CU22.infoBusy=1;cuRefresh22();
 try{const j=await cuFetch22('estado','GET',null,CU22.s&&CU22.s.srv||'',null,70000);CU22.info={t:ahora,ok:!!j.ok&&!!j.cuentas,dur:j.duradero!==false,mail:!!j.correo,http:j.http}}
 catch(e){CU22.info={t:ahora,ok:0,err:e.mensaje||'',http:e.http}}CU22.infoBusy=0;
 if(!!(CU22.info&&CU22.info.mail)!==!!CU22.mailShown&&menuOn20()&&tab=='cta'&&!CU22.busy){const keep={};document.querySelectorAll('#cuForm input[id],#cuForm textarea[id]').forEach(x=>{keep[x.id]=x.value});buildMenu();for(const id in keep){const x=$(id);if(x&&keep[id])x.value=keep[id]}}   /* no pierde lo que el jugador ya escribió */
 CU22.mailShown=!!(CU22.info&&CU22.info.mail);cuRefresh22()}
function cuMailHTML22(s){if(!(CU22.info&&CU22.info.mail)&&!s.mail&&!s.pend)return '';
 return '<p class="cm">Correo: '+(s.mail?'<b>'+esc(s.mail)+'</b> (confirmado)':s.pend?'sin confirmar':'ninguno')+(CU22.form==0?' <button type="button" data-cu="mail" class="cuL">'+(s.mail?'Cambiar':'Poner correo')+'</button>'+(s.pend?' <button type="button" data-cu="cod" class="cuL">Escribir código</button>':''):'')+'</p>'}
function cuForgotHTML22(){const r=CU22.fs==1;
 return '<p class="cm">'+(r?'Escribe el código de 6 números que llegó a tu correo y una contraseña nueva.':'Escribe el correo de tu cuenta (tiene que estar confirmado). Te mandamos un código.')+'</p>'
 +'<label class="cuF"><span>Correo</span><input id="cuE" type="email" maxlength="120" autocomplete="email" autocapitalize="off" spellcheck="false" value="'+esc(CU22.fe||'')+'"></label>'
 +(r?'<label class="cuF"><span>Código</span><input id="cuCo" type="text" inputmode="numeric" maxlength="8" autocomplete="one-time-code"></label><label class="cuF"><span>Contraseña nueva</span><input id="cuP1" type="password" maxlength="64" autocomplete="new-password"></label>':'')
 +'<div class="pre"><button type="submit" data-cu="'+(r?'rstok':'olvok')+'" class="go">'+(r?'Cambiar contraseña':'Enviar código')+'</button><button type="button" data-cu="no">Cancelar</button></div>'}
function cuHTML22(){const s=CU22.s,on=s&&!s.venc;CU22.mailShown=!!(CU22.info&&CU22.info.mail);let nl=0,tl=0,nn=0;try{nl=Object.keys(lgData22().u).length;tl=lgList22().length;nn=Object.keys(READ).length}catch(e){}
 let h='<form class="cu22" id="cuForm" autocomplete="on">';
 if(on){h+='<p class="cuT">Sesión iniciada: <b>'+esc(s.u)+'</b></p><p class="cm" id="cuEst"></p>'+cuMailHTML22(s)+'<p class="cm">Se guardan tus logros ('+nl+' de '+tl+') y tus notas leídas ('+nn+' de '+NOTES.length+').</p>';
  if(CU22.form==1)h+='<label class="cuF"><span>Actual</span><input id="cuP0" type="password" maxlength="64" autocomplete="current-password"></label><label class="cuF"><span>Nueva</span><input id="cuP1" type="password" maxlength="64" autocomplete="new-password"></label><div class="pre"><button type="submit" data-cu="pwok" class="go">Cambiar contraseña</button><button type="button" data-cu="no">Cancelar</button></div>';
  else if(CU22.form==2)h+='<p class="cm er">Esto borra tu cuenta del servidor. Tu progreso en este aparato se queda. Escribe tu contraseña para confirmar.</p><label class="cuF"><span>Contraseña</span><input id="cuP0" type="password" maxlength="64" autocomplete="current-password"></label><div class="pre"><button type="submit" data-cu="delok" class="go">Borrar cuenta</button><button type="button" data-cu="no">Cancelar</button></div>';
  else if(CU22.form==3)h+='<p class="cm">Escribe tu correo y tu contraseña. Te mandamos un código para confirmarlo.</p><label class="cuF"><span>Correo</span><input id="cuE" type="email" maxlength="120" autocomplete="email" autocapitalize="off" spellcheck="false" value="'+esc(s.mail||'')+'"></label><label class="cuF"><span>Contraseña</span><input id="cuP0" type="password" maxlength="64" autocomplete="current-password"></label><div class="pre"><button type="submit" data-cu="mailok" class="go">Enviar código</button><button type="button" data-cu="no">Cancelar</button></div>';
  else if(CU22.form==4)h+='<p class="cm">Escribe el código de 6 números que llegó a <b>'+esc(s.pm||s.mail||'tu correo')+'</b> (revisa también spam). Vale 15 minutos.</p><label class="cuF"><span>Código</span><input id="cuCo" type="text" inputmode="numeric" maxlength="8" autocomplete="one-time-code"></label><div class="pre"><button type="submit" data-cu="codok" class="go">Confirmar correo</button><button type="button" data-cu="mail">Pedir otro código</button><button type="button" data-cu="no">Cancelar</button></div>';
  else h+='<div class="pre"><button type="submit" data-cu="sync" class="go">Guardar ahora</button><button type="button" data-cu="out">Cerrar sesión</button></div><div class="pre"><button type="button" data-cu="pw">Cambiar contraseña</button><button type="button" data-cu="del">Borrar cuenta</button></div>'}
 else h+='<p class="cuT">Cuenta</p>'+(s&&s.venc?'<p class="cm er" id="cuVenc">Tu sesión venció. Inicia sesión otra vez.</p>':'')+'<p class="cm">Con una cuenta tus logros y notas se guardan en el servidor: no se pierden si cambias de aparato, reinstalas el juego o sale una versión nueva. '+(CU22.info&&CU22.info.mail?'Si pones un correo (opcional) podrás recuperar la contraseña si la olvidas.':'Este servidor no tiene correo: si olvidas la contraseña no se puede recuperar.')+'</p>'
  +'<label class="cuF"><span>Usuario</span><input id="cuU" type="text" maxlength="20" autocomplete="username" autocapitalize="off" autocorrect="off" spellcheck="false" value="'+esc(s?s.u:'')+'"></label>'
  +'<label class="cuF"><span>Contraseña</span><input id="cuP" type="password" maxlength="64" autocomplete="current-password"></label>'
  +(CU22.form==5?cuForgotHTML22():(CU22.info&&CU22.info.mail?'<label class="cuF"><span>Correo (opcional, para registrarte)</span><input id="cuE" type="email" maxlength="120" autocomplete="email" autocapitalize="off" spellcheck="false"></label>':'')
  +'<div class="pre"><button type="submit" data-cu="in" class="go">Iniciar sesión</button><button type="button" data-cu="reg">Crear cuenta</button>'+(CU22.info&&CU22.info.mail?'<button type="button" data-cu="olv">Olvidé mi contraseña</button>':'')+'</div>');
 h+='<p class="cm" id="cuMsg"></p><p class="cm" id="cuSrv"></p>'
  +'<p class="cuT">Código de respaldo</p><p class="cm">Un texto con tu progreso que no necesita internet. Cópialo y pégalo en otro aparato con "Usar código".</p>'
  +'<textarea id="cuC" rows="3" placeholder="Pega aquí un código de respaldo" spellcheck="false" autocomplete="off"></textarea>'
  +'<div class="pre"><button type="button" data-cu="copy">Copiar mi código</button><button type="button" data-cu="use">Usar código</button></div></form>';return h}
const _cuBM22=buildMenu;
buildMenu=function(){_cuBM22();try{const m=$('menu'),t=m.querySelector('.tabs');if(!t)return;t.insertAdjacentHTML('beforeend','<button data-t="cta" class="'+(tab=='cta'?'on':'')+'">👤 Cuenta</button>');
 if(tab=='cta'){const pre=m.querySelector('.box>.pre'),h=cuHTML22();if(pre)pre.insertAdjacentHTML('beforebegin',h);else m.querySelector('.box').insertAdjacentHTML('beforeend',h);cuRefresh22();cuInfo22()}}catch(e){console.warn(e)}};
{const st=document.createElement('style');st.textContent=
 '.cu22{margin:10px 0;text-align:left}.cu22 .cuT{margin:14px 0 4px;font-size:15px;color:#e8a35a;letter-spacing:1px}.cu22 .cm{font-size:12px;opacity:.85;margin:6px 0;min-height:1.1em;line-height:1.35}.cu22 .cm.ok{color:#8fd48f;opacity:1}.cu22 .cm.er{color:#ff9a8a;opacity:1}'+
 '.cu22 .cuF{display:flex;gap:10px;align-items:center;margin:8px 0;font-size:14px}.cu22 .cuF span{flex:0 0 88px}'+
 '.cu22 input[type=text],.cu22 input[type=password],.cu22 textarea{-webkit-user-select:text;user-select:text;touch-action:auto;background:#1a0e0e;color:#fff;border:1px solid #6a2020;border-radius:8px;padding:9px 10px;font:16px Georgia,serif;flex:1;min-width:0;box-sizing:border-box}'+
 '.cu22 textarea{display:block;width:100%;margin:6px 0;resize:vertical;font:12px monospace}.cu22 button:disabled{opacity:.45}.cu22 .cuL{padding:2px 8px;font-size:11px;margin-left:4px}';
 document.head.appendChild(st)}
$('menu').addEventListener('submit',e=>e.preventDefault());
$('menu').addEventListener('click',e=>{const b=e.target.closest&&e.target.closest('[data-cu]');if(!b)return;const k=b.dataset.cu;
 if(k=='in')cuAuth22(0);else if(k=='reg')cuAuth22(1);else if(k=='sync'){CU22.msg='';cuSync22().then(ok=>{if(ok)cuMsg22('Listo: tu progreso está al día.',1)})}
 else if(k=='out')cuOut22();else if(k=='pw'){CU22.form=1;CU22.msg='';buildMenu()}else if(k=='del'){CU22.form=2;CU22.msg='';buildMenu()}else if(k=='no'){CU22.form=0;CU22.fs=0;CU22.msg='';buildMenu()}
 else if(k=='pwok')cuPass22();else if(k=='delok')cuDel22();else if(k=='mail'){CU22.form=3;CU22.msg='';buildMenu()}else if(k=='cod'){CU22.form=4;CU22.msg='';buildMenu()}else if(k=='mailok')cuMailSend22();else if(k=='codok')cuMailCode22();else if(k=='olv'){CU22.form=5;CU22.fs=0;CU22.msg='';buildMenu()}else if(k=='olvok')cuForgot22();else if(k=='rstok')cuReset22();else if(k=='copy')cuCopy22();else if(k=='use')cuUse22()});
async function cuAuth22(reg){if(CU22.busy)return;const u=(($('cuU')||{}).value||'').trim(),p=($('cuP')||{}).value||'',e=reg?(($('cuE')||{}).value||'').trim():'';
 if(!u||!p){cuMsg22('Escribe tu usuario y tu contraseña.',0);return}
 CU22.busy=1;cuMsg22('Conectando… si el servidor estaba dormido puede tardar hasta un minuto.',2);
 try{const j=cuOk22(await cuFetch22(reg?'registro':'entrar','POST',e?{u,p,e}:{u,p}));
  CU22.s={u:j.u,tk:j.token,rev:j.rev|0,t:0,srv:cuBase22()};cuMail22(j);if(j.pend&&e)CU22.s.pm=e;cuSaveS22();CU22.busy=0;CU22.form=j.pend?4:0;CU22.err='';CU22.nota='';CU22.msg='';buildMenu();
  cuMsg22(reg?'Cuenta creada. Guardando tu progreso…':'Sesión iniciada. Combinando tu progreso…',2);
  if(await cuSync22())cuMsg22(reg?'Cuenta creada y progreso guardado.':'Listo: tu progreso está al día.',1);else cuMsg22('',2)}
 catch(e){CU22.busy=0;cuMsg22(e&&e.mensaje||'No se pudo.',0);const pe=$('cuP');if(pe)pe.value=''}}
async function cuMailSend22(){const s=CU22.s,e=(($('cuE')||{}).value||'').trim(),p=($('cuP0')||{}).value||'';if(!s||CU22.busy)return;if(!e||!p){cuMsg22('Escribe tu correo y tu contraseña.',0);return}
 CU22.busy=1;cuRefresh22();try{cuOk22(await cuFetch22('correo','POST',{e,p},s.srv,s.tk));CU22.busy=0;s.pend=1;s.pm=e.toLowerCase();cuSaveS22();CU22.form=4;buildMenu();cuMsg22('Te mandamos un código a '+s.pm+'.',1)}
 catch(x){CU22.busy=0;if(x&&x.http==401&&x.error=='sesion'){s.venc=1;cuSaveS22();buildMenu()}cuMsg22(x&&x.mensaje||'No se pudo.',0);const pe=$('cuP0');if(pe)pe.value=''}}
async function cuMailCode22(){const s=CU22.s,c=(($('cuCo')||{}).value||'').trim();if(!s||CU22.busy)return;if(!/^\d{6}$/.test(c.replace(/\s+/g,''))){cuMsg22('El código tiene 6 números.',0);return}
 CU22.busy=1;cuRefresh22();try{cuMail22(cuOk22(await cuFetch22('correo/confirmar','POST',{c},s.srv,s.tk)));CU22.busy=0;delete s.pm;cuSaveS22();CU22.form=0;buildMenu();cuMsg22('Correo confirmado.',1)}
 catch(x){CU22.busy=0;if(x&&x.http==401&&x.error=='sesion'){s.venc=1;cuSaveS22();buildMenu()}cuMsg22(x&&x.mensaje||'No se pudo.',0)}}
async function cuForgot22(){const e=(($('cuE')||{}).value||'').trim();if(CU22.busy)return;if(!e){cuMsg22('Escribe el correo de tu cuenta.',0);return}
 CU22.busy=1;cuMsg22('Enviando…',2);try{cuOk22(await cuFetch22('olvide','POST',{e}));CU22.busy=0;CU22.fe=e.toLowerCase();CU22.fs=1;buildMenu();cuMsg22('Si ese correo está confirmado en una cuenta, te mandamos un código. Vale 15 minutos.',1)}
 catch(x){CU22.busy=0;cuMsg22(x&&x.mensaje||'No se pudo.',0)}}
async function cuReset22(){const e=(($('cuE')||{}).value||'').trim(),c=(($('cuCo')||{}).value||'').trim(),n=($('cuP1')||{}).value||'';if(CU22.busy)return;if(!e||!c||n.length<6){cuMsg22('Escribe el correo, el código y una contraseña nueva de 6 letras o más.',0);return}
 CU22.busy=1;cuMsg22('Cambiando…',2);try{const j=cuOk22(await cuFetch22('restablecer','POST',{e,c,nueva:n}));
  CU22.s={u:j.u,tk:j.token,rev:j.rev|0,t:0,srv:cuBase22()};cuMail22(j);cuSaveS22();CU22.busy=0;CU22.form=0;CU22.fs=0;buildMenu();cuMsg22('Contraseña cambiada. Combinando tu progreso…',2);
  if(await cuSync22())cuMsg22('Contraseña cambiada y progreso al día.',1);else cuMsg22('',2)}
 catch(x){CU22.busy=0;cuMsg22(x&&x.mensaje||'No se pudo.',0)}}
function cuOut22(){const s=CU22.s;if(s)cuFetch22('salir','POST',null,s.srv,s.tk,8000).catch(()=>{});if(CU22.tmr){clearTimeout(CU22.tmr);CU22.tmr=0}
 CU22.s=null;cuSaveS22();CU22.form=0;CU22.err='';CU22.nota='';buildMenu();cuMsg22('Sesión cerrada. Tu progreso sigue en este aparato.',1)}
async function cuPass22(){const s=CU22.s,a=($('cuP0')||{}).value||'',n=($('cuP1')||{}).value||'';if(!s||CU22.busy)return;if(!a||n.length<6){cuMsg22('Escribe tu contraseña actual y una nueva de 6 letras o más.',0);return}
 CU22.busy=1;cuRefresh22();try{cuOk22(await cuFetch22('clave','POST',{p:a,nueva:n},s.srv,s.tk));CU22.busy=0;CU22.form=0;buildMenu();cuMsg22('Contraseña cambiada. Las otras sesiones se cerraron.',1)}
 catch(e){CU22.busy=0;if(e&&e.http==401&&e.error=='sesion'){s.venc=1;cuSaveS22();buildMenu()}cuMsg22(e&&e.mensaje||'No se pudo.',0)}}
async function cuDel22(){const s=CU22.s,a=($('cuP0')||{}).value||'';if(!s||CU22.busy)return;if(!a){cuMsg22('Escribe tu contraseña para confirmar.',0);return}
 CU22.busy=1;cuRefresh22();try{cuOk22(await cuFetch22('borrar','POST',{p:a},s.srv,s.tk));CU22.busy=0;CU22.s=null;cuSaveS22();CU22.form=0;buildMenu();cuMsg22('Cuenta borrada. Tu progreso sigue en este aparato.',1)}
 catch(e){CU22.busy=0;cuMsg22(e&&e.mensaje||'No se pudo.',0)}}
function cuCopy22(){const t=cuCode22(cuBlob22()),el=$('cuC');if(el){el.value=t;el.focus();el.select()}let ok=0;
 try{if(navigator.clipboard&&navigator.clipboard.writeText){navigator.clipboard.writeText(t).then(()=>cuMsg22('Código copiado. Pégalo donde lo necesites.',1),()=>cuMsg22('Selecciona el texto de la caja y cópialo.',2));ok=1}}catch(e){}
 if(!ok)cuMsg22('Selecciona el texto de la caja y cópialo.',2)}
function cuUse22(){const el=$('cuC'),b=cuDecode22(el&&el.value);if(!b){cuMsg22('Ese código no sirve. Revisa que esté completo.',0);return}
 if(b.v>1){cuMsg22('Ese código es de una versión más nueva del juego. Actualiza el juego para usarlo.',0);return}
 const era0=lgData22().era|0,m=cuMerge22(cuBlob22(),b),cambio=cuApply22(m);
 cuMsg22(!cambio?'Ese código no trae nada nuevo.':m.era>era0?'Código aplicado: tenía el progreso reiniciado (modo pajero) y se aplicó aquí.':'Código aplicado: se sumó su progreso.',cambio?1:2);
 if(cambio&&CU22.s)cuSoon22(800);if(el)el.value=''}
