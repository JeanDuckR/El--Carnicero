'use strict';
// CARNE DE CORRAL - buzon de sugerencias: errores, ideas y reseñas que mandan los jugadores desde Ajustes.
// Se guardan en el mismo almacen que las cuentas, bajo la clave "bz". Leerlos y borrarlos pide BUZON_CLAVE (12 letras o mas),
// que se pone en el servidor; sin ella el buzon recibe mensajes pero nadie los puede leer desde la pagina /buzon.
const crypto = require('crypto');
const TIPOS = ['error', 'idea', 'resena'];
const MAX_TEXTO = 800, MIN_TEXTO = 5, MAX_MENSAJES = 300, MAX_HORA = 80;

module.exports = function crearBuzon({ leer, guardar, bloquear, contar, bloqueado, conSesion, leerCuerpo, resp, fail, limite, clave }) {
  const abierta = typeof clave === 'string' && clave.length >= 12;
  const sha = s => crypto.createHash('sha256').update(String(s)).digest();
  let hora = 0, enHora = 0;           // tope de todo el servidor, por si alguien cambia de direccion para llenarlo

  function permiso(req, ip) {
    if (!abierta) throw fail(503, 'clave', 'Falta poner BUZON_CLAVE en el servidor (12 letras o más).');
    if (bloqueado('bzc:' + ip, 10) || bloqueado('bzc', 100)) throw limite();
    if (!crypto.timingSafeEqual(sha(req.headers['x-buzon'] || ''), sha(clave))) { contar('bzc:' + ip); contar('bzc'); throw fail(401, 'clave', 'Esa clave no es.'); }
  }
  const corto = (x, n) => String(x == null ? '' : x).replace(/[\u0000-\u001f\u007f]/g, ' ').trim().slice(0, n);

  return {
    async manda(req, res, ip) {
      const b = await leerCuerpo(req);
      const x = String(b.x == null ? '' : b.x).replace(/\r/g, '').replace(/[\u0000-\u0009\u000b-\u001f\u007f]/g, ' ').trim();
      if (!TIPOS.includes(b.t)) throw fail(400, 'tipo', 'La petición no se entendió.');
      if (x.length < MIN_TEXTO) throw fail(400, 'corto', 'Escribe un poco más para poder entenderlo.');
      if (x.length > MAX_TEXTO) throw fail(400, 'largo', 'El mensaje es demasiado largo.');
      const n = b.t === 'resena' ? b.n : 0;
      if (b.t === 'resena' && !(Number.isInteger(n) && n >= 1 && n <= 5)) throw fail(400, 'nota', 'Elige de 1 a 5 estrellas.');
      const u = req.headers.authorization ? await conSesion(req, async reg => reg.u) : '';
      const h = Math.floor(Date.now() / 36e5); if (h !== hora) { hora = h; enHora = 0; }
      if (bloqueado('bz:' + ip, 5) || enHora >= MAX_HORA) throw fail(429, 'limite', 'Ya llegaron varios mensajes seguidos. Espera unos minutos.');
      await bloquear('bz', async () => {
        const l = (await leer('bz')) || [];
        if (l.length >= MAX_MENSAJES) throw fail(503, 'lleno', 'El buzón está lleno. Inténtalo otro día.');
        l.push({ id: crypto.randomBytes(6).toString('hex'), t: b.t, x, n, u, v: corto(b.v, 12), so: corto(b.so, 20), ts: Date.now() });
        await guardar('bz', l);
      });
      contar('bz:' + ip); enHora++;
      resp(res, 200, { ok: true });
    },
    async lista(req, res, ip) {
      permiso(req, ip);
      resp(res, 200, { ok: true, mensajes: ((await leer('bz')) || []).reverse(), tope: MAX_MENSAJES });
    },
    async borra(req, res, ip) {
      permiso(req, ip);
      const b = await leerCuerpo(req);
      await bloquear('bz', async () => { await guardar('bz', ((await leer('bz')) || []).filter(m => m.id !== b.id)); });
      resp(res, 200, { ok: true });
    },
    // al borrar una cuenta, sus mensajes quedan sin nombre
    async olvida(u) {
      await bloquear('bz', async () => {
        const l = (await leer('bz')) || []; let toco = false;
        for (const m of l) if (m.u === u) { m.u = ''; toco = true; }
        if (toco) await guardar('bz', l);
      });
    }
  };
};

// pagina para leer el buzon. Todo lo que escribio un jugador entra como texto (textContent), nunca como HTML.
const HTML = `<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Buzón - Carne de Corral</title>
<style nonce="NONCE">body{background:#150f0d;color:#e9dfd0;font:16px/1.5 system-ui;margin:0 auto;max-width:760px;padding:24px}h1{color:#e0563a}input,button,select{font:inherit;color:inherit;background:#2a1c18;border:1px solid #6b3a2c;border-radius:6px;padding:8px 14px}article{background:#211714;border-left:4px solid #a33b26;border-radius:6px;padding:12px 16px;margin:14px 0}article p{white-space:pre-wrap;overflow-wrap:anywhere;margin:8px 0}small{color:#b09c8a}</style>
<h1>Buzón de sugerencias</h1><form id="f"><input id="c" type="password" placeholder="Clave del buzón" aria-label="Clave del buzón" autocomplete="off"> <button>Ver mensajes</button>
<select id="s" aria-label="Mostrar"><option value="">Todo</option><option value="error">Errores</option><option value="idea">Ideas</option><option value="resena">Reseñas</option></select></form><p id="a" role="status"></p><main id="m"></main>
<script nonce="NONCE">
const q=i=>document.getElementById(i),N={error:'Error',idea:'Idea',resena:'Reseña'};let L=[],tope=0;
async function pide(m,b){const r=await fetch('/api/cuenta/buzon'+(b?'/borrar':''),{method:m,headers:{'X-Buzon':q('c').value,'Content-Type':'application/json'},body:b&&JSON.stringify(b)});const j=await r.json();if(!j.ok)throw new Error(j.mensaje);return j}
function pinta(){const v=L.filter(m=>!q('s').value||m.t===q('s').value),R=L.filter(m=>m.t==='resena');q('m').textContent='';
q('a').textContent=L.length+' de '+tope+' mensajes'+(R.length?'. Promedio: '+(R.reduce((a,m)=>a+m.n,0)/R.length).toFixed(1)+' de 5 en '+R.length+' reseñas':'')+'.';
for(const m of v){const e=document.createElement('article'),t=document.createElement('strong'),p=document.createElement('p'),d=document.createElement('small'),b=document.createElement('button');
t.textContent=N[m.t]+(m.n?' '+'★'.repeat(m.n)+'☆'.repeat(5-m.n):'');p.textContent=m.x;d.textContent=[m.u||'Anónimo',m.so,'versión '+m.v,new Date(m.ts).toLocaleString('es')].filter(Boolean).join(' · ')+'  ';
b.textContent='Borrar';b.onclick=async()=>{if(!confirm('¿Borrar este mensaje para siempre?'))return;try{await pide('POST',{id:m.id});L=L.filter(x=>x!==m);pinta()}catch(x){q('a').textContent=x.message}};d.append(b);e.append(t,p,d);q('m').append(e)}}
q('f').onsubmit=async e=>{e.preventDefault();q('a').textContent='Cargando…';try{const j=await pide('GET');L=j.mensajes;tope=j.tope;pinta()}catch(x){q('m').textContent='';q('a').textContent=x.message}};q('s').onchange=()=>L.length&&pinta();
</script></html>`;
module.exports.pagina = function (req, res) {
  const n = crypto.randomBytes(16).toString('base64');
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store', 'X-Frame-Options': 'DENY', 'Referrer-Policy': 'no-referrer', 'X-Robots-Tag': 'noindex',
    'Content-Security-Policy': "default-src 'none'; connect-src 'self'; form-action 'none'; base-uri 'none'; frame-ancestors 'none'; style-src 'nonce-" + n + "'; script-src 'nonce-" + n + "'" });
  res.end(HTML.replace(/NONCE/g, n));
};
