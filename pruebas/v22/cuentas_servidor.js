// Prueba del servidor de cuentas (server/cuentas.js) sin navegador.
// Uso:  node pruebas/v22/cuentas_servidor.js        (levanta el servidor en el puerto 8097 con una carpeta temporal y la borra al final)
const fs = require('fs'), os = require('os'), path = require('path');
const startServer = require('../../server/server.js');
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'cuentas-'));
let fallos = 0;
const chk = (n, ok, d) => { console.log((ok ? 'OK   ' : 'FALLA') + ' ' + n + (d !== undefined ? ' ' + JSON.stringify(d) : '')); if (!ok) fallos++; };
const esperar = ms => new Promise(r => setTimeout(r, ms));

(async () => {
  const MAILS = [];
  const srv = await startServer({ port: 8097, quiet: true, cuentasDir: dir, correo: async (a, asunto, texto) => { MAILS.push({ a, asunto, texto }); } });
  const cod = () => { const m = MAILS[MAILS.length - 1]; const x = m && /: (\d{6})/.exec(m.texto); return x ? x[1] : ''; };
  const B = 'http://localhost:8097/api/cuenta/';
  const q = async (ruta, metodo, cuerpo, tk, crudo) => {
    const r = await fetch(B + ruta, { method: metodo, headers: Object.assign({ 'Content-Type': 'application/json' }, tk ? { Authorization: 'Bearer ' + tk } : {}), body: crudo || (cuerpo ? JSON.stringify(cuerpo) : undefined) });
    let j = null; try { j = await r.json(); } catch (e) { /* sin cuerpo */ }
    return { s: r.status, j, h: r.headers };
  };
  let r;
  r = await q('estado', 'GET'); chk('estado: cuentas con archivo y duradero', r.s === 200 && r.j.ok && r.j.cuentas && r.j.almacen === 'archivo' && r.j.duradero === true, r.j);
  r = await q('registro', 'OPTIONS'); chk('OPTIONS responde 204 con CORS', r.s === 204 && r.h.get('access-control-allow-origin') === '*');
  r = await q('registro', 'POST', { u: 'a b', p: 'clave123' }); chk('nombre con espacio: 400', r.s === 400 && r.j.error === 'nombre', r.j);
  r = await q('registro', 'POST', { u: 'Javi_Test', p: '123' }); chk('contraseña corta: 400', r.s === 400 && r.j.error === 'clave', r.j);
  r = await q('registro', 'POST', { u: 'Javi_Test', p: 'clave123' }); const t1 = r.j && r.j.token;
  chk('registro ok con sesión iniciada', r.s === 200 && r.j.ok && t1 && r.j.rev === 0 && r.j.datos === null, { s: r.s, u: r.j.u, rev: r.j.rev });
  r = await q('registro', 'POST', { u: 'javi_test', p: 'otraClave' }); chk('nombre repetido (otras mayúsculas): 409', r.s === 409 && r.j.error === 'existe', r.j);
  r = await q('entrar', 'POST', { u: 'Javi_Test', p: 'mala' }); const m1 = r.j && r.j.mensaje; chk('contraseña mala: 401', r.s === 401 && r.j.error === 'clave', r.j);
  r = await q('entrar', 'POST', { u: 'noexiste', p: 'clave123' }); chk('usuario inexistente: mismo 401 y mismo mensaje', r.s === 401 && r.j.mensaje === m1, r.j);
  r = await q('entrar', 'POST', { u: 'JAVI_TEST', p: 'clave123' }); const t2 = r.j && r.j.token; chk('entrar ok (mayúsculas distintas) con otro token', r.s === 200 && t2 && t2 !== t1 && r.j.u === 'Javi_Test', { s: r.s, u: r.j.u });
  r = await q('datos', 'GET'); chk('datos sin sesión: 401', r.s === 401, r.j);
  r = await q('datos', 'GET', null, 'javi_test.' + 'x'.repeat(43)); chk('datos con token falso: 401', r.s === 401, r.j);
  r = await q('datos', 'GET', null, t1); chk('datos vacíos al inicio (rev 0)', r.s === 200 && r.j.rev === 0 && r.j.datos === null, r.j);
  r = await q('datos', 'PUT', { rev: 0, datos: { v: 1, era: 0, logros: { u: { x: 1 } } } }, t1); chk('guardar con rev 0: ok y rev 1', r.s === 200 && r.j.ok && r.j.rev === 1, r.j);
  r = await q('datos', 'PUT', { rev: 0, datos: { v: 1, otro: 1 } }, t2); chk('guardar con rev viejo desde otro aparato: 409 con lo guardado', r.s === 409 && r.j.rev === 1 && r.j.datos && r.j.datos.v === 1 && r.j.datos.logros, { s: r.s, rev: r.j.rev });
  r = await q('datos', 'PUT', { rev: 1, datos: 'texto' }, t1); chk('datos que no son un objeto: rechazados', r.s === 413 || r.s === 400, r.s);
  r = await q('datos', 'PUT', { rev: 1, datos: { v: 1, relleno: 'x'.repeat(61000) } }, t1); chk('datos demasiado grandes: 413', r.s === 413, r.s);
  r = await q('datos', 'GET', null, t2); chk('el otro aparato ve lo guardado (rev 1)', r.s === 200 && r.j.rev === 1 && r.j.datos.logros.u.x === 1, r.j);
  r = await q('clave', 'POST', { p: 'equivocada', nueva: 'clave456' }, t2); chk('cambiar contraseña con la actual mala: 401', r.s === 401, r.j);
  r = await q('clave', 'POST', { p: 'clave123', nueva: 'clave456' }, t2); chk('cambiar contraseña ok', r.s === 200 && r.j.ok, r.j);
  r = await q('datos', 'GET', null, t1); chk('la otra sesión se cierra al cambiar la contraseña', r.s === 401, r.s);
  r = await q('datos', 'GET', null, t2); chk('la sesión que cambió la contraseña sigue', r.s === 200, r.s);
  r = await q('entrar', 'POST', { u: 'javi_test', p: 'clave123' }); chk('la contraseña vieja ya no sirve', r.s === 401, r.s);
  r = await q('entrar', 'POST', { u: 'javi_test', p: 'clave456' }); const t3 = r.j && r.j.token; chk('la nueva sí, y trae lo guardado', r.s === 200 && r.j.rev === 1 && r.j.datos && r.j.datos.logros.u.x === 1, { s: r.s, rev: r.j.rev });
  r = await q('salir', 'POST', null, t3); chk('salir ok', r.s === 200, r.j);
  r = await q('datos', 'GET', null, t3); chk('después de salir el token ya no sirve', r.s === 401, r.s);
  await esperar(700);
  const crudoArchivo = fs.readFileSync(path.join(dir, 'cuentas.json'), 'utf8');
  chk('el archivo existe y no guarda contraseñas ni tokens en claro', crudoArchivo.includes('javi_test') && !/clave123|clave456/.test(crudoArchivo) && !crudoArchivo.includes(t1.split('.')[1]) && !crudoArchivo.includes(t2.split('.')[1]), { bytes: crudoArchivo.length });
  // límite de intentos por cuenta: 8 fallos y la siguiente se bloquea aunque la contraseña sea buena
  r = await q('registro', 'POST', { u: 'Otro_User', p: 'clave789' }); chk('segunda cuenta', r.s === 200, r.j);
  for (let i = 0; i < 8; i++) await q('entrar', 'POST', { u: 'otro_user', p: 'mala' + i });
  r = await q('entrar', 'POST', { u: 'otro_user', p: 'clave789' }); chk('tras 8 fallos se bloquea (429)', r.s === 429 && r.j.error === 'limite', r.j);
  // cuerpo enorme
  r = await q('registro', 'POST', null, null, JSON.stringify({ u: 'Grande_1', p: 'clave123', relleno: 'x'.repeat(100000) })); chk('cuerpo de 100 KB: 413', r.s === 413, r.s);
  // borrar cuenta
  r = await q('entrar', 'POST', { u: 'javi_test', p: 'clave456' }); const t4 = r.j && r.j.token;
  r = await q('borrar', 'POST', { p: 'mala' }, t4); chk('borrar con contraseña mala: 401', r.s === 401, r.j);
  r = await q('borrar', 'POST', { p: 'clave456' }, t4); chk('borrar ok', r.s === 200, r.j);
  r = await q('entrar', 'POST', { u: 'javi_test', p: 'clave456' }); chk('la cuenta borrada ya no entra', r.s === 401, r.s);
  // --- correo: confirmar y recuperar la contraseña
  r = await q('estado', 'GET'); chk('estado dice que hay correo', r.j.correo === true, r.j);
  r = await q('registro', 'POST', { u: 'Mail_One', p: 'clave111', e: 'no es correo' }); chk('correo mal escrito: 400', r.s === 400 && r.j.error === 'correo', r.j);
  const n0 = MAILS.length;
  r = await q('registro', 'POST', { u: 'Mail_One', p: 'clave111', e: 'Uno@Ejemplo.com' }); const tm = r.j && r.j.token;
  chk('registro con correo: sesión, pendiente y un correo con código', r.s === 200 && r.j.pend === true && r.j.correo === '' && MAILS.length === n0 + 1 && MAILS[n0].a === 'uno@ejemplo.com' && /^\d{6}$/.test(cod()), { pend: r.j.pend, n: MAILS.length - n0 });
  const n1 = MAILS.length;
  r = await q('olvide', 'POST', { e: 'uno@ejemplo.com' }); chk('olvidé con el correo SIN confirmar: responde ok pero no manda nada', r.s === 200 && MAILS.length === n1, r.j);
  r = await q('correo/confirmar', 'POST', { c: '000000' }, tm); chk('confirmar con código malo: 401', r.s === 401 && r.j.error === 'codigo', r.j);
  const buenoCod = cod();
  r = await q('correo/confirmar', 'POST', { c: buenoCod }, tm); chk('confirmar con el código: correo verificado', r.s === 200 && r.j.correo === 'uno@ejemplo.com' && r.j.pend === false, r.j);
  r = await q('datos', 'GET', null, tm); chk('datos muestra el correo confirmado', r.j.correo === 'uno@ejemplo.com', r.j);
  r = await q('registro', 'POST', { u: 'Mail_Two', p: 'clave222' }); const tm2 = r.j && r.j.token;
  r = await q('correo', 'POST', { p: 'clave222', e: 'uno@ejemplo.com' }, tm2); chk('poner un correo que ya es de otra cuenta: 409', r.s === 409, r.j);
  r = await q('correo', 'POST', { p: 'mala', e: 'dos@ejemplo.com' }, tm2); chk('poner correo con contraseña mala: 401', r.s === 401, r.j);
  r = await q('correo', 'POST', { p: 'clave222', e: 'dos@ejemplo.com' }, tm2); chk('poner correo: manda el código', r.s === 200 && MAILS[MAILS.length - 1].a === 'dos@ejemplo.com', r.j);
  r = await q('correo/confirmar', 'POST', { c: cod() }, tm2); chk('cuenta 2 confirma su correo', r.s === 200 && r.j.correo === 'dos@ejemplo.com', r.j);
  const n2 = MAILS.length;
  r = await q('olvide', 'POST', { e: 'nadie@ejemplo.com' }); chk('olvidé con un correo desconocido: mismo ok y nada se manda', r.s === 200 && r.j.ok && MAILS.length === n2, r.j);
  r = await q('olvide', 'POST', { e: 'uno@ejemplo.com' }); chk('olvidé con correo confirmado: manda código', r.s === 200 && MAILS.length === n2 + 1 && MAILS[n2].a === 'uno@ejemplo.com', r.j);
  const cr = cod();
  r = await q('restablecer', 'POST', { e: 'uno@ejemplo.com', c: '111111', nueva: 'nuevaClave1' }); chk('restablecer con código malo: 401', r.s === 401 && r.j.error === 'codigo', r.j);
  r = await q('restablecer', 'POST', { e: 'uno@ejemplo.com', c: cr, nueva: '123' }); chk('restablecer con contraseña corta: 400', r.s === 400, r.j);
  r = await q('restablecer', 'POST', { e: 'uno@ejemplo.com', c: cr, nueva: 'nuevaClave1' }); const tr = r.j && r.j.token;
  chk('restablecer ok: deja la sesión iniciada', r.s === 200 && r.j.ok && tr && r.j.u === 'Mail_One', r.j);
  r = await q('datos', 'GET', null, tm); chk('la sesión vieja se cerró', r.s === 401, r.s);
  r = await q('entrar', 'POST', { u: 'mail_one', p: 'clave111' }); chk('la contraseña vieja ya no sirve', r.s === 401, r.s);
  r = await q('entrar', 'POST', { u: 'mail_one', p: 'nuevaClave1' }); chk('la nueva sí', r.s === 200, r.s);
  r = await q('restablecer', 'POST', { e: 'uno@ejemplo.com', c: cr, nueva: 'otraMas123' }); chk('el código no se puede usar dos veces', r.s === 401, r.s);
  // --- tabla de clasificacion del modo Endless ---
  r = await q('tabla', 'GET'); chk('tabla vacía al inicio (sin sesión se puede ver)', r.s === 200 && r.j.ok && Array.isArray(r.j.tabla) && r.j.tabla.length === 0, r.j);
  r = await q('puntaje', 'POST', { ola: 12, k: 80, ti: 'Novato' }); chk('puntaje sin sesión: 401', r.s === 401, r.j);
  r = await q('puntaje', 'POST', { ola: '12', k: 80 }, tr); chk('puntaje mal formado: 400', r.s === 400, r.j);
  r = await q('puntaje', 'POST', { ola: 0, k: 5 }, tr); chk('oleada 0: 400', r.s === 400, r.j);
  r = await q('puntaje', 'POST', { ola: 12, k: 80, ti: 'Novato' }, tr); chk('puntaje ok: queda en el puesto 1', r.s === 200 && r.j.ok && r.j.mejor === true && r.j.pos === 1, r.j);
  r = await q('puntaje', 'POST', { ola: 7, k: 50, ti: 'Rebelde' }, tr); chk('un puntaje peor no reemplaza al mejor', r.s === 200 && r.j.mejor === false && r.j.pos === 1, r.j);
  r = await q('tabla', 'GET'); chk('la tabla tiene una fila por cuenta con la mejor oleada', r.s === 200 && r.j.tabla.length === 1 && r.j.tabla[0].u === 'Mail_One' && r.j.tabla[0].ola === 12 && r.j.tabla[0].k === 80 && r.j.tabla[0].ti === 'Rebelde', r.j);
  r = await q('puntaje', 'POST', { ola: 30, k: 400, ti: 'Rebelde' }, tr); chk('una oleada mayor sí reemplaza', r.s === 200 && r.j.mejor === true && r.j.pos === 1, r.j);
  r = await q('registro', 'POST', { u: 'Top_B', p: 'clave123' }); const tb = r.j && r.j.token;
  if (tb) {
    r = await q('puntaje', 'POST', { ola: 30, k: 500, ti: 'Cerdo valiente', c: 3 }, tb); chk('misma oleada con más bajas: puesto 1', r.s === 200 && r.j.mejor === true && r.j.pos === 1, r.j);
    r = await q('tabla', 'GET'); chk('tabla ordenada: Top_B y luego Mail_One', r.j.tabla.length === 2 && r.j.tabla[0].u === 'Top_B' && r.j.tabla[1].u === 'Mail_One' && !('id' in r.j.tabla[0]) && r.j.tabla[0].c === 3 && r.j.tabla[1].c === 1, r.j);
  } else console.log('(se omitió la segunda cuenta: límite de registros)');
  srv.close(); await esperar(300);
  const despues = fs.readFileSync(path.join(dir, 'cuentas.json'), 'utf8');
  chk('el archivo ya no tiene la cuenta borrada pero sí la otra', !despues.includes('"javi_test"') && despues.includes('otro_user'));
  fs.rmSync(dir, { recursive: true, force: true });
  console.log('\nFALLAS: ' + (fallos || 'ninguna'));
  process.exit(fallos ? 1 : 0);
})().catch(e => { console.error('ERROR en la prueba:', e); try { fs.rmSync(dir, { recursive: true, force: true }); } catch (x) { /* nada */ } process.exit(2); });
