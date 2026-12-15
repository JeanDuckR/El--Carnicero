/* ===================== v22: tienda (máquina expendedora) rediseñada y precios según la dificultad =====================
   Precios: el precio base de cada artículo (SHOPI[i][3], guardado en .b22) se multiplica al cambiar la dificultad
   (envoltorio de setDiff) y se redondea a 5: Fácil ×1, Normal ×1,2, Difícil ×1,45, Pesadilla ×1,75. Como cambia
   SHOPI mismo, la compra, la validación del anfitrión en co-op y los botones usan el mismo precio (anfitrión y
   cliente tienen la misma dificultad). Diseño: tarjetas por categoría con ícono, nivel, lo que tienes ahora y
   el precio; se ajusta al celular (una columna en pantallas angostas). */
const TD22={m:{facil:1,normal:1.2,dificil:1.45,pesadilla:1.75}};
function tdMul22(){return TD22.m[cfg.diff]||1}
function tdPrices22(){const m=tdMul22();for(const it of SHOPI){if(it.b22==null)it.b22=it[3];it[3]=Math.max(5,Math.round(it.b22*m/5)*5)}}
const _sd22t=setDiff;setDiff=function(k){_sd22t.apply(this,arguments);try{tdPrices22()}catch(e){console.warn(e)}};
tdPrices22();
{const st=document.createElement('style');st.textContent=
 '.td22{max-width:660px!important}.td22 .tdh{display:flex;align-items:center;justify-content:flex-start;gap:14px;flex-wrap:wrap;padding-right:110px}.td22 h2{margin:0!important}'+
 '.td22 .tdc{display:flex;align-items:center;gap:6px;background:linear-gradient(180deg,#3a2408,#241404);border:1px solid #8a6020;border-radius:999px;padding:3px 13px 3px 5px;color:#ffd66a;font:bold 19px Georgia,serif;box-shadow:inset 0 1px 0 rgba(255,220,140,.15)}'+
 '.td22 .tdc svg{width:24px;height:24px}.td22 .tdd{margin:6px 0 2px;font-size:12px;opacity:.72}'+
 '.td22 .tdk{margin:12px 0 6px;font-size:11.5px;letter-spacing:.22em;color:#e3382c;border-bottom:1px solid #3a1a1a;padding-bottom:3px}'+
 '.td22 .tdg{display:grid;grid-template-columns:repeat(auto-fill,minmax(270px,1fr));gap:7px}'+
 '.td22 .tdi{display:grid;grid-template-columns:42px 1fr auto;align-items:center;gap:10px;background:linear-gradient(180deg,#25130f,#170b09);border:1px solid #4a1d18;border-radius:12px;padding:8px 9px}'+
 '.td22 .tdi.own{border-color:#3f6a2c;background:linear-gradient(180deg,#18200f,#0f1509)}.td22 .tdi.no .tdm,.td22 .tdi.no svg{opacity:.55}'+
 '.td22 .tdi>svg{width:42px;height:42px;filter:drop-shadow(0 2px 2px #000)}.td22 .tdm{min-width:0}'+
 '.td22 .tdn{font-weight:bold;font-size:14px;line-height:1.15}.td22 .tdx{font-size:11.5px;opacity:.75;line-height:1.3;margin-top:2px}'+
 '.td22 .tdp{font-size:11px;color:#e3382c;letter-spacing:3px;margin-top:2px}.td22 .tdf{font-size:11px;color:#ff8a7a;margin-top:2px}'+
 '.td22 .tdb{display:inline-block;margin-left:6px;font-size:9.5px;letter-spacing:.08em;background:#2c4a1e;color:#d4ecbe;border-radius:6px;padding:1px 6px;vertical-align:2px}'+
 '.td22 .tdi button{margin:0;min-width:78px;padding:9px 10px;border-radius:10px;font:bold 15px Georgia,serif;display:flex;align-items:center;justify-content:center;gap:5px;letter-spacing:0}'+
 '.td22 .tdi button:not([disabled]){background:linear-gradient(180deg,#8a2a1c,#5a140e);border-color:#c0503a;color:#ffe6c8}'+
 '.td22 .tdi button[disabled]{opacity:.5;cursor:default}.td22 .tdi button *{pointer-events:none}.td22 .tdi button svg{width:17px;height:17px}'+
 '.touch .td22 .tdg{grid-template-columns:repeat(auto-fill,minmax(250px,1fr))}.touch .td22 .tdi{padding:6px 8px}';document.head.appendChild(st)}
const TD22C='<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10" fill="#e8b23a" stroke="#8a5a10" stroke-width="2"/><circle cx="12" cy="12" r="6" fill="none" stroke="#a87418" stroke-width="1.6"/><path d="M12 8v8" stroke="#a87418" stroke-width="1.8"/></svg>';
const TD22I={
 machete:'<path d="M8 40 L34 9 Q41 5 42 11 L17 41 Z" fill="#c8cdd4" stroke="#6a7078" stroke-width="1.2"/><path d="M5 43 l7-8 4 3-7 8z" fill="#6b4226"/>',
 espada:'<path d="M24 3 L28 9 L26 34 H22 L20 9 Z" fill="#c8160c" stroke="#ff6a40" stroke-width="1.2"/><rect x="14" y="33" width="20" height="4" rx="1.5" fill="#2a1a1a"/><rect x="22" y="37" width="4" height="8" fill="#4a1810"/>',
 mazo:'<rect x="21" y="16" width="5" height="29" rx="2" fill="#7a5030" transform="rotate(-30 24 30)"/><rect x="8" y="5" width="24" height="13" rx="2" fill="#3a3a40" stroke="#777" stroke-width="1.2" transform="rotate(-30 20 11)"/>',
 pistola:'<path d="M6 14 H40 V22 H22 L19 38 H11 L13 22 H6 Z" fill="#2c2c32" stroke="#888" stroke-width="1.2"/><rect x="40" y="15" width="3" height="4" fill="#888"/>',
 escopeta:'<path d="M3 26 L12 20 H45 V25 H18 L11 32 Z" fill="#2c2c32" stroke="#888" stroke-width="1.1"/><path d="M3 26 L12 20 L15 24 L8 33 Z" fill="#6b4226"/>',
 am_p:'<g fill="#d8a83a" stroke="#7a5a18" stroke-width="1"><path d="M10 40 V20 Q13 12 16 20 V40 Z"/><path d="M21 40 V18 Q24 10 27 18 V40 Z"/><path d="M32 40 V20 Q35 12 38 20 V40 Z"/></g>',
 am_e:'<g stroke="#5a0a0a" stroke-width="1"><rect x="11" y="12" width="10" height="26" rx="2" fill="#c0281c"/><rect x="27" y="12" width="10" height="26" rx="2" fill="#c0281c"/><rect x="11" y="32" width="10" height="7" fill="#d8a83a"/><rect x="27" y="32" width="10" height="7" fill="#d8a83a"/></g>',
 vida:'<path d="M24 42 C8 30 4 22 9 14 C14 7 21 9 24 15 C27 9 34 7 39 14 C44 22 40 30 24 42 Z" fill="#c8202a" stroke="#ff6a6a" stroke-width="1.2"/><path d="M24 19v12M18 25h12" stroke="#fff" stroke-width="3"/>',
 fuerza:'<rect x="9" y="22" width="30" height="4" fill="#888"/><rect x="5" y="15" width="6" height="18" rx="1.5" fill="#3a3a40" stroke="#999"/><rect x="37" y="15" width="6" height="18" rx="1.5" fill="#3a3a40" stroke="#999"/><rect x="11" y="18" width="4" height="12" fill="#55555c"/><rect x="33" y="18" width="4" height="12" fill="#55555c"/>',
 vel:'<path d="M8 12 L20 24 L8 36 M20 12 L32 24 L20 36 M32 12 L44 24 L32 36" fill="none" stroke="#7ad0ff" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
 botiquin:'<rect x="6" y="13" width="36" height="27" rx="4" fill="#eeeae0" stroke="#999" stroke-width="1.2"/><path d="M18 13 V9 H30 V13" fill="none" stroke="#999" stroke-width="2"/><path d="M24 19v15M16.5 26.5h15" stroke="#c8202a" stroke-width="4.5"/>'};
function tdIcon22(k){return'<svg viewBox="0 0 48 48">'+(TD22I[k]||'<circle cx="24" cy="24" r="14" fill="#555"/>')+'</svg>'}
function tdCard22(it){const k=it[0],own=PW[k]&&S.owned[k],max=(k=='vida'||k=='fuerza')?3:k=='vel'?2:99,lv=lvl(k),full=lv>=max,pr=it[3],falta=pr-S.coins;
 const fullHp=k=='botiquin'&&S.hp>=S.mhp,off=own||full||falta>0||fullHp;
 let inf='';if(k=='am_p')inf='Tienes '+((S.ammo&&S.ammo.pistola)||0);else if(k=='am_e')inf='Tienes '+((S.ammo&&S.ammo.escopeta)||0);else if(k=='vida')inf='Ahora: '+S.mhp;else if(k=='botiquin')inf='Vida: '+Math.round(S.hp)+'/'+S.mhp;
 const bad=own?(S.wep==k?'EQUIPADA':'TUYA'):full&&max<99?'AL MÁXIMO':'';
 return'<div class="tdi'+(own?' own':'')+(off&&!own?' no':'')+'">'+tdIcon22(k)+'<div class="tdm"><div class="tdn">'+it[1]+(bad?'<span class="tdb">'+bad+'</span>':'')+'</div><div class="tdx">'+it[2]+(inf?' · '+inf:'')+'</div>'+
  (max<99?'<div class="tdp">'+'●'.repeat(Math.min(lv,max))+'○'.repeat(Math.max(0,max-lv))+'</div>':'')+(!own&&!full&&falta>0?'<div class="tdf">Te faltan '+falta+'</div>':fullHp?'<div class="tdf">Ya tienes la vida llena</div>':'')+'</div>'+
  '<button data-buy="'+k+'"'+(off?' disabled':'')+'>'+(own?'✓':full&&max<99?'MÁX':pr+' '+TD22C)+'</button></div>'}
shopHTML=function(){const m=tdMul22(),D=DIF[cfg.diff]||{n:''},cats=[['ARMAS',['machete','espada','mazo','pistola','escopeta']],['MUNICIÓN',['am_p','am_e']],['MEJORAS',['vida','fuerza','vel']],['CURACIÓN',['botiquin']]];
 const used=new Set();let h='<div class="box td22"><div class="tdh"><h2>EXPENDEDORA</h2><div class="tdc">'+TD22C+S.coins+'</div></div><p class="tdd">Precios de '+D.n+(m>1?' (×'+String(m).replace('.',',')+')':'')+(NET.role!='off'?' · el equipo comparte las monedas':'')+'</p>';
 for(const[n,ks]of cats){const its=ks.map(k=>SHOPI.find(q=>q[0]==k)).filter(Boolean);its.forEach(i=>used.add(i[0]));if(its.length)h+='<div class="tdk">'+n+'</div><div class="tdg">'+its.map(tdCard22).join('')+'</div>'}
 const rest=SHOPI.filter(i=>!used.has(i[0]));if(rest.length)h+='<div class="tdk">OTROS</div><div class="tdg">'+rest.map(tdCard22).join('')+'</div>';
 return h+'<div class="pre"><button class="go" data-x="1">Cerrar</button></div></div>'};
