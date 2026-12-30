'use strict';
// EL CARNICERO - cuentas: crear una cuenta, iniciar sesion y guardar el progreso del jugador en el servidor.
//
// El servidor NO entiende el progreso: guarda un paquete JSON por cuenta y un numero de version ("rev") para que un aparato no
// pise lo que subio otro. Asi el juego puede cambiar el formato del progreso en versiones futuras sin tocar este archivo.
//
// Donde se guardan las cuentas:
//  - Si existen las variables UPSTASH_REDIS_REST_URL y UPSTASH_REDIS_REST_TOKEN: en Upstash (base de datos gratis que no se borra).
//  - Si no: en el archivo data/cuentas.json junto a este archivo. En Render gratis el disco se borra cada vez que el servicio se
//    reinicia o se vuelve a publicar, asi que ahi las cuentas NO son permanentes ("duradero: false" en /api/cuenta/estado y el
//    juego lo avisa y ofrece un codigo de respaldo). En un PC propio el archivo si es permanente.
//
// Rutas (todas devuelven JSON; las contrasenas nunca se guardan ni se escriben en el registro, solo su hash scrypt):
//   GET  /api/cuenta/estado                       { ok, cuentas, almacen, duradero }
//   POST /api/cuenta/registro  { u, p }           crea la cuenta y deja la sesion iniciada
//   POST /api/cuenta/entrar    { u, p }           inicia sesion
//   GET  /api/cuenta/datos                        (con sesion) { rev, datos }
//   PUT  /api/cuenta/datos     { rev, datos }     (con sesion) guarda si "rev" es la ultima; si no responde 409 con lo que hay
//   POST /api/cuenta/clave     { p, nueva }       (con sesion) cambia la contrasena y cierra las otras sesiones
//   POST /api/cuenta/salir                        (con sesion) cierra esta sesion
//   POST /api/cuenta/borrar    { p }              (con sesion) borra la cuenta
//   POST /api/cuenta/correo    { p, e }           (con sesion) pone o cambia el correo y manda un codigo de confirmacion
//   POST /api/cuenta/correo/confirmar { c }       (con sesion) confirma el correo con el codigo
//   POST /api/cuenta/olvide    { e }              manda un codigo para crear contrasena nueva (si el correo esta confirmado)
//   POST /api/cuenta/restablecer { e, c, nueva }  cambia la contrasena con ese codigo y deja la sesion iniciada
//   POST /api/cuenta/buzon     { t, x, n, v, so } manda una sugerencia (con sesion, va firmada); lo demas esta en buzon.js
// "u" en /entrar puede ser el nombre o el correo confirmado.
// El correo es opcional: hace falta BREVO_API_KEY o RESEND_API_KEY, y MAIL_FROM, en el servidor; sin eso responden 503.
// La sesion va en la cabecera  Authorization: Bearer <token>.
const crypto = require('crypto'), fs = require('fs'), path = require('path');
const crearBuzon = require('./buzon.js');

const MAX_CUERPO = 80 * 1024;        // bytes que se aceptan en una peticion
const MAX_DATOS = 60000;             // caracteres del progreso (JSON) por cuenta
const MAX_CUENTAS = 20000;           // tope de cuentas por servidor (protege el espacio gratis)
const MAX_SESIONES = 8;              // aparatos con sesion abierta a la vez
const SESION_MS = 90 * 864e5;        // una sesion dura 90 dias desde el ultimo uso
const VENTANA_MS = 10 * 60e3;        // ventana de los limites de intentos
const REG_NOMBRE = /^[a-z0-9_.-]{3,20}$/;
const REG_CORREO = /^[^\s@]{1,64}@[^\s@]{1,190}\.[^\s@]{2,}$/;
const CODIGO_MS = 15 * 60e3;         // un codigo de correo vale 15 minutos

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, OPTIONS',
  'Access-Control-Max-Age': '86400'
};
const fail = (http, cod, mensaje) => Object.assign(new Error(mensaje), { http, cod });
const sha = s => crypto.createHash('sha256').update(String(s)).digest('hex');

// ---------- almacenes ----------
function almacenArchivo(dir, log) {
  const file = path.join(dir, 'cuentas.json');
  const db = new Map();
  let sucio = false, tmr = null, avisado = false;
  try { const j = JSON.parse(fs.readFileSync(file, 'utf8')); for (const k of Object.keys(j)) db.set(k, j[k]); }
  catch (e) { if (e.code !== 'ENOENT') log('Cuentas: no pude leer ' + file + ' (' + e.message + '); empiezo vacio.'); }
  function volcar() {
    tmr = null; if (!sucio) return; sucio = false;
    try {
      fs.mkdirSync(dir, { recursive: true });
      const tmp = file + '.tmp';
      fs.writeFileSync(tmp, JSON.stringify(Object.fromEntries(db)));
      fs.renameSync(tmp, file);
    } catch (e) { if (!avisado) { avisado = true; log('Cuentas: no pude guardar el archivo ' + file + ' (' + e.message + '); quedan solo en memoria.'); } }
  }
  const prog = () => { sucio = true; if (!tmr) { tmr = setTimeout(volcar, 400); if (tmr.unref) tmr.unref(); } };
  return {
    tipo: 'archivo',
    async get(k) { const v = db.get(k); return v ? JSON.parse(JSON.stringify(v)) : null; },
    async set(k, v) { db.set(k, JSON.parse(JSON.stringify(v))); prog(); },
    async del(k) { db.delete(k); prog(); },
    async count() { return db.size; },
    cerrar() { if (tmr) clearTimeout(tmr); volcar(); }
  };
}

function almacenUpstash(url, token) {
  async function cmd(args) {
    const r = await fetch(url, { method: 'POST', headers: { Authorization: 'Bearer ' + token, 'Content-Type': 'application/json' }, body: JSON.stringify(args), signal: AbortSignal.timeout(8000) });
    let j = null; try { j = await r.json(); } catch (e) { /* respuesta rara */ }
    if (!r.ok || !j || j.error) throw new Error((j && j.error) || ('HTTP ' + r.status));
    return j.result;
  }
  return {
    tipo: 'upstash',
    async get(k) { const v = await cmd(['GET', k]); return v ? JSON.parse(v) : null; },
    async set(k, v) { await cmd(['SET', k, JSON.stringify(v)]); },
    async del(k) { await cmd(['DEL', k]); },
    async count() { return Number(await cmd(['DBSIZE'])) || 0; },
    cerrar() {}
  };
}

// ---------- modulo ----------
module.exports = function crearCuentas(opts = {}) {
  const log = opts.quiet ? () => {} : console.log.bind(console);
  const env = opts.env || process.env;
  const proxy = opts.proxy != null ? !!opts.proxy : !!(env.RENDER || env.TRUST_PROXY);
  let almacen;
  if (opts.almacen) almacen = opts.almacen;
  else if (env.UPSTASH_REDIS_REST_URL && env.UPSTASH_REDIS_REST_TOKEN) almacen = almacenUpstash(env.UPSTASH_REDIS_REST_URL, env.UPSTASH_REDIS_REST_TOKEN);
  else almacen = almacenArchivo(opts.dir || env.CUENTAS_DIR || path.join(__dirname, 'data'), log);
  const duradero = almacen.tipo === 'upstash' || !env.RENDER;
  // correo (recuperar contrasena): Resend por HTTP si hay RESEND_API_KEY (MAIL_FROM = remitente); opts.correo(a, asunto, texto) para pruebas
  // CORREO_PRUEBA=<archivo>: en vez de mandar, anota cada correo (una linea JSON) en ese archivo; solo para pruebas locales
  const enviar = opts.correo || (env.CORREO_PRUEBA && !env.RENDER ? async (a, asunto, texto) => { require('fs').appendFileSync(env.CORREO_PRUEBA, JSON.stringify({ a, asunto, texto }) + '\n'); } : env.BREVO_API_KEY && env.MAIL_FROM ? async (a, asunto, texto) => {
    const de = /^\s*(.*?)\s*<([^>]+)>\s*$/.exec(env.MAIL_FROM) || [0, 'Carne de Corral', env.MAIL_FROM.trim()];
    const r = await fetch('https://api.brevo.com/v3/smtp/email', { method: 'POST', headers: { 'api-key': env.BREVO_API_KEY, 'Content-Type': 'application/json' }, body: JSON.stringify({ sender: { name: de[1] || 'Carne de Corral', email: de[2] }, to: [{ email: a }], subject: asunto, textContent: texto }), signal: AbortSignal.timeout(10000) });
    if (!r.ok) throw new Error('HTTP ' + r.status);
  } : env.RESEND_API_KEY ? async (a, asunto, texto) => {
    const r = await fetch('https://api.resend.com/emails', { method: 'POST', headers: { Authorization: 'Bearer ' + env.RESEND_API_KEY, 'Content-Type': 'application/json' }, body: JSON.stringify({ from: env.MAIL_FROM || 'Carne de Corral <onboarding@resend.dev>', to: [a], subject: asunto, text: texto }), signal: AbortSignal.timeout(10000) });
    if (!r.ok) throw new Error('HTTP ' + r.status);
  } : null);
  const mandar = async (a, asunto, texto) => { try { await enviar(a, asunto, texto); return true; } catch (e) { log('Cuentas: no se pudo enviar el correo (' + e.message + ')'); return false; } };
  const codigo = () => String(crypto.randomInt(100000, 1000000));
  function correoValido(e) { e = String(e == null ? '' : e).trim().toLowerCase(); if (!REG_CORREO.test(e) || e.length > 254) throw fail(400, 'correo', 'Ese correo no parece válido.'); return e; }
  const sinCorreo = () => fail(503, 'correo', 'Este servidor todavía no puede enviar correos.');
  // deja un codigo pendiente para confirmar el correo "e" de esta cuenta y devuelve el texto del correo
  function pendiente(reg, e) { const c = codigo(); reg.pe = { e, h: sha(c + reg.k), t: Date.now() + CODIGO_MS, n: 0 }; return c; }
  const mensajeConfirmar = (c) => 'Tu código para confirmar el correo en Carne de Corral es: ' + c + '\n\nVale 15 minutos. Si no lo pediste, ignora este mensaje.';
  const estadoCorreo = reg => ({ correo: reg.ev ? reg.e : '', pend: !!(reg.pe && reg.pe.t > Date.now()) });

  // --- almacen con errores en espanol ---
  const leer = async k => { try { return await almacen.get(k); } catch (e) { log('Cuentas: error al leer (' + e.message + ')'); throw fail(503, 'almacen', 'El servidor no pudo leer las cuentas. Inténtalo en unos minutos.'); } };
  const guardar = async (k, v) => { try { await almacen.set(k, v); } catch (e) { log('Cuentas: error al guardar (' + e.message + ')'); throw fail(503, 'almacen', 'El servidor no pudo guardar. Inténtalo en unos minutos.'); } };

  // --- una operacion a la vez por cuenta ---
  const colas = new Map();
  function bloquear(k, fn) {
    const prev = colas.get(k) || Promise.resolve();
    const p = prev.then(fn, fn), q = p.catch(() => {});
    colas.set(k, q); q.then(() => { if (colas.get(k) === q) colas.delete(k); });
    return p;
  }

  // --- limites de intentos (en memoria) ---
  const lim = new Map();
  function contar(clave) { const ahora = Date.now(); let e = lim.get(clave); if (!e || ahora - e.t > VENTANA_MS) { e = { n: 0, t: ahora }; lim.set(clave, e); } e.n++; return e.n; }
  function bloqueado(clave, max) { const e = lim.get(clave); return !!e && Date.now() - e.t <= VENTANA_MS && e.n >= max; }
  const barrido = setInterval(() => { const ahora = Date.now(); for (const [k, e] of lim) if (ahora - e.t > 60 * 60e3) lim.delete(k); }, VENTANA_MS);
  if (barrido.unref) barrido.unref();
  const LIMITE = () => fail(429, 'limite', 'Demasiados intentos. Espera unos minutos e inténtalo otra vez.');

  // --- contrasenas: scrypt con sal propia, de a pocas a la vez para no llenar la memoria del servidor ---
  let activos = 0; const esperando = [];
  async function hash(p, sal) {
    if (activos >= 3) await new Promise(r => esperando.push(r));
    activos++;
    try { return await new Promise((res, rej) => crypto.scrypt(String(p), sal, 64, { N: 16384, r: 8, p: 1, maxmem: 64 * 1024 * 1024 }, (e, k) => e ? rej(e) : res(k))); }
    finally { activos--; const s = esperando.shift(); if (s) s(); }
  }
  const SAL_FALSA = crypto.randomBytes(16);
  async function claveOk(reg, p) {   // si no hay cuenta igual se gasta el mismo tiempo, para no delatar quien existe
    const h = await hash(p, reg ? Buffer.from(reg.sal, 'hex') : SAL_FALSA);
    return !!reg && crypto.timingSafeEqual(h, Buffer.from(reg.h, 'hex'));
  }

  // --- sesiones: token = <nombre>.<secreto>; solo se guarda el hash del secreto ---
  function sesionNueva() {
    const sec = crypto.randomBytes(32).toString('base64url'), ahora = Date.now();
    return { sec, ses: { h: sha(sec), t: ahora, e: ahora + SESION_MS } };
  }
  const limpiar = reg => { const ahora = Date.now(); reg.ses = (reg.ses || []).filter(s => s.e > ahora); while (reg.ses.length > MAX_SESIONES) reg.ses.shift(); };
  function tokenDe(req) { const m = /^Bearer\s+([A-Za-z0-9_.-]{3,20})\.([A-Za-z0-9_-]{20,80})$/.exec(req.headers.authorization || ''); return m ? { k: m[1].toLowerCase(), sec: m[2] } : null; }
  // ejecuta fn(reg, ses, marcar) con la cuenta del token, a solas; si marcar() se llamo (o la sesion se renovo) lo guarda
  async function conSesion(req, fn) {
    const tk = tokenDe(req);
    if (!tk) throw fail(401, 'sesion', 'Inicia sesión primero.');
    return bloquear('c:' + tk.k, async () => {
      const reg = await leer('c:' + tk.k), h = sha(tk.sec), ahora = Date.now();
      const ses = reg && (reg.ses || []).find(s => s.h === h && s.e > ahora);
      if (!ses) throw fail(401, 'sesion', 'Tu sesión venció. Inicia sesión otra vez.');
      let cambio = false;
      if (ahora - ses.t > 864e5) { ses.t = ahora; ses.e = ahora + SESION_MS; cambio = true; }
      const out = await fn(reg, ses, () => { cambio = true; });
      if (cambio) await guardar('c:' + tk.k, reg);
      return out;
    });
  }

  // --- peticiones ---
  function ipDe(req) {
    if (proxy) { const x = String(req.headers['x-forwarded-for'] || '').split(',')[0].trim(); if (x) return x; }
    return (req.socket && req.socket.remoteAddress) || '?';
  }
  function resp(res, http, obj) {
    res.writeHead(http, Object.assign({ 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' }, CORS));
    res.end(JSON.stringify(obj));
  }
  function leerCuerpo(req) {
    return new Promise((res, rej) => {
      const trozos = []; let n = 0, fin = false;
      req.on('data', c => { if (fin) return; n += c.length; if (n > MAX_CUERPO) { fin = true; rej(fail(413, 'grande', 'Los datos son demasiado grandes.')); return; } trozos.push(c); });
      req.on('end', () => { if (fin) return; fin = true; if (!trozos.length) { res({}); return; } try { const j = JSON.parse(Buffer.concat(trozos).toString('utf8')); res(j && typeof j === 'object' && !Array.isArray(j) ? j : {}); } catch (e) { rej(fail(400, 'json', 'La petición no se entendió.')); } });
      req.on('error', e => { if (!fin) { fin = true; rej(e); } });
    });
  }
  function nombreValido(u) {
    u = String(u == null ? '' : u).trim();
    if (!/^[A-Za-z0-9_.-]{3,20}$/.test(u)) throw fail(400, 'nombre', 'El nombre debe tener de 3 a 20 letras, números, punto, guion o guion bajo (sin espacios ni tildes).');
    return { u, k: u.toLowerCase() };
  }
  function claveValida(p) {
    p = String(p == null ? '' : p);
    if (p.length < 6 || p.length > 64) throw fail(400, 'clave', 'La contraseña debe tener entre 6 y 64 caracteres.');
    return p;
  }

  const buzon = crearBuzon({ leer, guardar, bloquear, contar, bloqueado, conSesion, leerCuerpo, resp, fail, limite: LIMITE, clave: opts.buzonClave || env.BUZON_CLAVE });

  async function registro(req, res, ip) {
    const b = await leerCuerpo(req), { u, k } = nombreValido(b.u), p = claveValida(b.p), e = b.e ? correoValido(b.e) : '';
    if (e && !enviar) throw sinCorreo();
    if (contar('reg:' + ip) > 6) throw LIMITE();
    let total = 0; try { total = await almacen.count(); } catch (e) { throw fail(503, 'almacen', 'El servidor no pudo leer las cuentas. Inténtalo en unos minutos.'); }
    if (total >= MAX_CUENTAS) throw fail(503, 'lleno', 'Este servidor ya no admite más cuentas.');
    const r = await bloquear('c:' + k, async () => {
      if (await leer('c:' + k)) throw fail(409, 'existe', 'Ese nombre ya está en uso. Prueba con otro.');
      const sal = crypto.randomBytes(16), h = await hash(p, sal), s = sesionNueva();
      const reg = { u, k, sal: sal.toString('hex'), h: h.toString('hex'), t0: Date.now(), rev: 0, datos: null, ts: Date.now(), ses: [s.ses] };
      const cod = e ? pendiente(reg, e) : '';
      await guardar('c:' + k, reg);
      if (e) await mandar(e, 'Confirma tu correo - Carne de Corral', mensajeConfirmar(cod));
      return { reg, token: k + '.' + s.sec };
    });
    log('Cuentas: cuenta nueva "' + u + '"');
    resp(res, 200, Object.assign({ ok: true, u: r.reg.u, token: r.token, rev: 0, datos: null }, estadoCorreo(r.reg)));
  }

  async function entrar(req, res, ip) {
    const b = await leerCuerpo(req), u = String(b.u == null ? '' : b.u).trim().slice(0, 254), p = String(b.p == null ? '' : b.p).slice(0, 200);
    let k = u.toLowerCase();
    if (bloqueado('ip:' + ip, 25) || bloqueado('u:' + k, 8)) throw LIMITE();
    if (REG_CORREO.test(k)) { const m = await leer('m:' + k); if (m && m.k) k = m.k; if (bloqueado('u:' + k, 8)) throw LIMITE(); }
    const r = await bloquear('c:' + k, async () => {
      const reg = REG_NOMBRE.test(k) ? await leer('c:' + k) : null;
      if (!(await claveOk(reg, p))) { contar('ip:' + ip); contar('u:' + k); throw fail(401, 'clave', 'Usuario o contraseña incorrectos.'); }
      const s = sesionNueva(); limpiar(reg); reg.ses.push(s.ses); limpiar(reg);
      await guardar('c:' + k, reg);
      return { reg, token: reg.k + '.' + s.sec };
    });
    resp(res, 200, Object.assign({ ok: true, u: r.reg.u, token: r.token, rev: r.reg.rev, datos: r.reg.datos }, estadoCorreo(r.reg)));
  }

  async function datosGet(req, res) {
    const r = await conSesion(req, async reg => Object.assign({ rev: reg.rev, datos: reg.datos, u: reg.u }, estadoCorreo(reg)));
    resp(res, 200, Object.assign({ ok: true }, r));
  }

  async function datosPut(req, res) {
    const b = await leerCuerpo(req);
    const rev = b.rev, datos = b.datos;
    if (!Number.isInteger(rev) || rev < 0) throw fail(400, 'rev', 'La petición no se entendió.');
    if (!datos || typeof datos !== 'object' || Array.isArray(datos) || JSON.stringify(datos).length > MAX_DATOS) throw fail(413, 'grande', 'Los datos son demasiado grandes o no son válidos.');
    const r = await conSesion(req, async (reg, ses, marcar) => {
      if (reg.rev !== rev) return { conflicto: true, rev: reg.rev, datos: reg.datos };
      reg.rev++; reg.datos = datos; reg.ts = Date.now(); marcar();
      return { rev: reg.rev };
    });
    if (r.conflicto) resp(res, 409, { ok: false, error: 'conflicto', mensaje: 'Otro aparato guardó antes. Se vuelve a combinar.', rev: r.rev, datos: r.datos });
    else resp(res, 200, { ok: true, rev: r.rev });
  }

  async function clave(req, res, ip) {
    const b = await leerCuerpo(req), nueva = claveValida(b.nueva);
    if (bloqueado('ip:' + ip, 25)) throw LIMITE();
    await conSesion(req, async (reg, ses, marcar) => {
      if (bloqueado('u:' + reg.k, 8)) throw LIMITE();
      if (!(await claveOk(reg, String(b.p == null ? '' : b.p).slice(0, 200)))) { contar('ip:' + ip); contar('u:' + reg.k); throw fail(401, 'clave', 'La contraseña actual no es correcta.'); }
      const sal = crypto.randomBytes(16), h = await hash(nueva, sal);
      reg.sal = sal.toString('hex'); reg.h = h.toString('hex'); reg.ses = reg.ses.filter(s => s === ses); marcar();
    });
    resp(res, 200, { ok: true });
  }

  async function salir(req, res) {
    await conSesion(req, async (reg, ses, marcar) => { reg.ses = reg.ses.filter(s => s !== ses); marcar(); });
    resp(res, 200, { ok: true });
  }

  async function borrar(req, res, ip) {
    const b = await leerCuerpo(req);
    if (bloqueado('ip:' + ip, 25)) throw LIMITE();
    const k = (tokenDe(req) || {}).k;
    await conSesion(req, async reg => {
      if (bloqueado('u:' + reg.k, 8)) throw LIMITE();
      if (!(await claveOk(reg, String(b.p == null ? '' : b.p).slice(0, 200)))) { contar('ip:' + ip); contar('u:' + reg.k); throw fail(401, 'clave', 'La contraseña no es correcta.'); }
      if (reg.e) { try { await almacen.del('m:' + reg.e); } catch (x) { /* nada */ } }
      try { await almacen.del('c:' + reg.k); } catch (e) { throw fail(503, 'almacen', 'El servidor no pudo borrar la cuenta. Inténtalo en unos minutos.'); }
      try { await buzon.olvida(reg.u); } catch (x) { /* nada */ }
      log('Cuentas: cuenta borrada "' + reg.u + '"');
    });
    resp(res, 200, { ok: true, k });
  }

  // poner o cambiar el correo (pide la contrasena) y mandar el codigo de confirmacion
  async function correo(req, res, ip) {
    const b = await leerCuerpo(req), e = correoValido(b.e);
    if (!enviar) throw sinCorreo();
    if (bloqueado('ip:' + ip, 25) || contar('mail:' + ip) > 8) throw LIMITE();
    await conSesion(req, async (reg, ses, marcar) => {
      if (bloqueado('u:' + reg.k, 8)) throw LIMITE();
      if (!(await claveOk(reg, String(b.p == null ? '' : b.p).slice(0, 200)))) { contar('ip:' + ip); contar('u:' + reg.k); throw fail(401, 'clave', 'La contraseña no es correcta.'); }
      const dueno = await leer('m:' + e); if (dueno && dueno.k !== reg.k) throw fail(409, 'correo', 'Ese correo ya está en otra cuenta.');
      const c = pendiente(reg, e); marcar(); await guardar('c:' + reg.k, reg);
      if (!(await mandar(e, 'Confirma tu correo - Carne de Corral', mensajeConfirmar(c)))) throw fail(503, 'correo', 'No se pudo enviar el correo. Inténtalo en unos minutos.');
    });
    resp(res, 200, { ok: true });
  }
  async function correoConfirmar(req, res, ip) {
    const b = await leerCuerpo(req), c = String(b.c == null ? '' : b.c).replace(/\s+/g, '');
    const r = await conSesion(req, async (reg, ses, marcar) => {
      const pe = reg.pe;
      if (!pe || pe.t < Date.now() || pe.n >= 5) throw fail(400, 'codigo', 'El código venció. Pide uno nuevo.');
      if (sha(c + reg.k) !== pe.h) { pe.n++; marcar(); throw fail(401, 'codigo', 'Código incorrecto.'); }
      const dueno = await leer('m:' + pe.e); if (dueno && dueno.k !== reg.k) throw fail(409, 'correo', 'Ese correo ya está en otra cuenta.');
      if (reg.e && reg.e !== pe.e) { try { await almacen.del('m:' + reg.e); } catch (x) { /* nada */ } }
      reg.e = pe.e; reg.ev = 1; delete reg.pe; marcar(); await guardar('m:' + reg.e, { k: reg.k });
      return estadoCorreo(reg);
    });
    resp(res, 200, Object.assign({ ok: true }, r));
  }
  // "olvide mi contrasena": manda un codigo al correo si existe (la respuesta es siempre la misma)
  async function olvide(req, res, ip) {
    const b = await leerCuerpo(req), e = correoValido(b.e);
    if (!enviar) throw sinCorreo();
    if (contar('mail:' + ip) > 8 || contar('olv:' + e) > 3) throw LIMITE();
    const m = await leer('m:' + e);
    if (m && m.k) await bloquear('c:' + m.k, async () => {
      const reg = await leer('c:' + m.k); if (!reg || !reg.ev || reg.e !== e) return;
      const c = codigo(); reg.rc = { h: sha(c + reg.k), t: Date.now() + CODIGO_MS, n: 0 }; await guardar('c:' + reg.k, reg);
      await mandar(e, 'Recupera tu contraseña - Carne de Corral', 'Tu código para crear una contraseña nueva en Carne de Corral es: ' + c + '\n\nVale 15 minutos. Si no lo pediste, ignora este mensaje: tu contraseña sigue igual.');
    });
    resp(res, 200, { ok: true });
  }
  async function restablecer(req, res, ip) {
    const b = await leerCuerpo(req), e = correoValido(b.e), nueva = claveValida(b.nueva), c = String(b.c == null ? '' : b.c).replace(/\s+/g, '');
    if (bloqueado('ip:' + ip, 25) || bloqueado('rc:' + e, 8)) throw LIMITE();
    const MAL = () => { contar('ip:' + ip); contar('rc:' + e); return fail(401, 'codigo', 'Código incorrecto o vencido.'); };
    const m = await leer('m:' + e); if (!m || !m.k) throw MAL();
    const r = await bloquear('c:' + m.k, async () => {
      const reg = await leer('c:' + m.k), rc = reg && reg.rc;
      if (!reg || !reg.ev || reg.e !== e || !rc || rc.t < Date.now() || rc.n >= 5) throw MAL();
      if (sha(c + reg.k) !== rc.h) { rc.n++; await guardar('c:' + reg.k, reg); throw MAL(); }
      const sal = crypto.randomBytes(16), h = await hash(nueva, sal), s = sesionNueva();
      reg.sal = sal.toString('hex'); reg.h = h.toString('hex'); delete reg.rc; reg.ses = [s.ses];
      await guardar('c:' + reg.k, reg);
      return { reg, token: reg.k + '.' + s.sec };
    });
    resp(res, 200, Object.assign({ ok: true, u: r.reg.u, token: r.token, rev: r.reg.rev, datos: r.reg.datos }, estadoCorreo(r.reg)));
  }

  // --- tabla de clasificacion del modo Endless: una sola entrada por cuenta (su mejor oleada), top 100 ---
  const TABLA_MAX = 100;
  async function tablaGet(req, res) {
    const t = (await leer('lb:endless')) || [];
    resp(res, 200, { ok: true, tabla: t.slice(0, 50).map(e => ({ u: e.u, ola: e.ola, k: e.k, ti: e.ti, c: e.c || 1, ts: e.ts })) });
  }
  async function tablaPut(req, res, ip) {
    const b = await leerCuerpo(req);
    const ola = b.ola, k = b.k;
    if (!Number.isInteger(ola) || ola < 1 || ola > 100000 || !Number.isInteger(k) || k < 0 || k > 10000000) throw fail(400, 'puntaje', 'La petición no se entendió.');
    if (bloqueado('lb:' + ip, 60)) throw LIMITE();
    contar('lb:' + ip);
    const ti = String(b.ti == null ? '' : b.ti).slice(0, 30);
    const c = Number.isInteger(b.c) && b.c >= 1 && b.c <= 6 ? b.c : 1;   // jugadores en la partida (Endless cooperativo)
    const quien = await conSesion(req, async reg => ({ k: reg.k, u: reg.u }));
    const r = await bloquear('lb', async () => {
      let t = (await leer('lb:endless')) || [];
      const i = t.findIndex(e => e.id === quien.k);
      if (i >= 0 && (t[i].ola > ola || (t[i].ola === ola && t[i].k >= k))) { t[i].ti = ti; await guardar('lb:endless', t); return { mejor: false, pos: i + 1 }; }
      const e = { id: quien.k, u: quien.u, ola, k, ti, c, ts: Date.now() };
      if (i >= 0) t[i] = e; else t.push(e);
      t.sort((x, y) => y.ola - x.ola || y.k - x.k || x.ts - y.ts);
      t = t.slice(0, TABLA_MAX);
      await guardar('lb:endless', t);
      return { mejor: true, pos: t.findIndex(q => q.id === quien.k) + 1 };
    });
    resp(res, 200, { ok: true, mejor: r.mejor, pos: r.pos });
  }

  async function atender(req, res, ruta) {
    if (req.method === 'OPTIONS') { res.writeHead(204, CORS); res.end(); return; }
    const ip = ipDe(req), m = req.method;
    try {
      if (ruta === 'estado' && m === 'GET') return resp(res, 200, { ok: true, cuentas: true, almacen: almacen.tipo, duradero, correo: !!enviar });
      if (ruta === 'registro' && m === 'POST') return await registro(req, res, ip);
      if (ruta === 'entrar' && m === 'POST') return await entrar(req, res, ip);
      if (ruta === 'datos' && m === 'GET') return await datosGet(req, res);
      if (ruta === 'datos' && m === 'PUT') return await datosPut(req, res);
      if (ruta === 'clave' && m === 'POST') return await clave(req, res, ip);
      if (ruta === 'salir' && m === 'POST') return await salir(req, res);
      if (ruta === 'tabla' && m === 'GET') return await tablaGet(req, res);
      if (ruta === 'puntaje' && m === 'POST') return await tablaPut(req, res, ip);
      if (ruta === 'borrar' && m === 'POST') return await borrar(req, res, ip);
      if (ruta === 'buzon' && m === 'POST') return await buzon.manda(req, res, ip);
      if (ruta === 'buzon' && m === 'GET') return await buzon.lista(req, res, ip);
      if (ruta === 'buzon/borrar' && m === 'POST') return await buzon.borra(req, res, ip);
      if (ruta === 'correo' && m === 'POST') return await correo(req, res, ip);
      if (ruta === 'correo/confirmar' && m === 'POST') return await correoConfirmar(req, res, ip);
      if (ruta === 'olvide' && m === 'POST') return await olvide(req, res, ip);
      if (ruta === 'restablecer' && m === 'POST') return await restablecer(req, res, ip);
      resp(res, 404, { ok: false, error: 'ruta', mensaje: 'Esa opción no existe.' });
    } catch (e) {
      if (e && e.http) { if (!res.headersSent) resp(res, e.http, { ok: false, error: e.cod || 'error', mensaje: e.message }); return; }
      log('Cuentas: error inesperado (' + (e && e.message) + ')');
      if (!res.headersSent) resp(res, 500, { ok: false, error: 'interno', mensaje: 'El servidor tuvo un problema. Inténtalo de nuevo en un momento.' });
    }
  }

  return {
    // true si la direccion era de las cuentas (y ya se atendio)
    handle(req, res, u) {
      if (u === '/buzon' && req.method === 'GET') { crearBuzon.pagina(req, res); return true; }
      if (u.indexOf('/api/cuenta/') !== 0) return false;
      atender(req, res, u.slice(12));
      return true;
    },
    estado: () => ({ cuentas: true, almacen: almacen.tipo, duradero, correo: !!enviar }),
    cerrar() { clearInterval(barrido); try { almacen.cerrar && almacen.cerrar(); } catch (e) { /* nada */ } }
  };
};
