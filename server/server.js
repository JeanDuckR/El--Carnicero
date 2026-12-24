'use strict';
// EL CARNICERO - servidor cooperativo (en linea y local)
// Uso:  node server.js   (en Render se inicia solo). La version de PC tambien lo usa por dentro.
const http = require('http'), fs = require('fs'), path = require('path'), os = require('os'), zlib = require('zlib');
const { WebSocketServer } = require('ws');
const VER = 6, MAXP = 4, MAXP_SALA = 6, MAX_ROOMS = 300;   // MAXP: por defecto; el juego nuevo pide salas de hasta MAXP_SALA (campo "max" al crear)
const crearCuentas = require('./cuentas.js');

function lanIPs() {
  try { const out = []; for (const list of Object.values(os.networkInterfaces())) for (const a of list || []) if ((a.family === 'IPv4' || a.family === 4) && !a.internal) out.push(a.address); return out; }
  catch (e) { return []; }
}

function startServer(opts = {}) {
  const log = opts.quiet ? () => {} : console.log.bind(console);
  let page = null, pageGz = null;
  try {
    const html = fs.readFileSync(opts.page || path.join(__dirname, 'index.html'), 'utf8').replace('<head>', '<head><script>window.__CARNICERO_SRV=1</script>');
    page = Buffer.from(html); pageGz = zlib.gzipSync(page, { level: 9 });
  } catch (e) { log('Aviso: no encontre index.html junto a server.js; el juego no se podra abrir desde este servidor.'); }

  const cuentas = crearCuentas({ quiet: opts.quiet, dir: opts.cuentasDir, correo: opts.correo }); // cuentas y progreso guardado (ver cuentas.js)
  const rooms = new Map();
  let nextId = 1;
  const server = http.createServer((req, res) => {
    const u = (req.url || '/').split('?')[0];
    if (cuentas.handle(req, res, u)) return;
    if (u === '/health') { res.writeHead(200, { 'Content-Type': 'text/plain', 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-store' }); res.end('ok'); return; }
    if (u === '/estado') { res.writeHead(200, { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-store' }); res.end(JSON.stringify({ salas: rooms.size, conexiones: wss.clients.size, version: VER })); return; }
    if ((u === '/' || u === '/index.html') && page) {
      const gz = /\bgzip\b/.test(req.headers['accept-encoding'] || '');
      res.writeHead(200, Object.assign({ 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-cache' }, gz ? { 'Content-Encoding': 'gzip', 'Vary': 'Accept-Encoding' } : {}));
      res.end(gz ? pageGz : page); return;
    }
    res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' }); res.end('No encontrado');
  });

  const wss = new WebSocketServer({ server, path: '/ws', maxPayload: 64 * 1024, perMessageDeflate: false });
  wss.on('error', () => {}); // los errores del puerto se manejan abajo
  const LETTERS = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  const newCode = () => { let c; do { c = ''; for (let i = 0; i < 4; i++) c += LETTERS[Math.random() * LETTERS.length | 0]; } while (rooms.has(c)); return c; };
  const send = (ws, o) => { if (ws && ws.readyState === 1) ws.send(typeof o === 'string' ? o : JSON.stringify(o)); };
  const bcast = (r, o, except) => { const s = typeof o === 'string' ? o : JSON.stringify(o); for (const p of r.players.values()) if (p.ws !== except) send(p.ws, s); };
  const cleanName = n => String(n || '').replace(/[<>&"'`\\]/g, '').replace(/\s+/g, ' ').trim().slice(0, 16) || 'Cerdo';
  const plist = r => [...r.players.values()].map(p => ({ i: p.id, n: p.name, x: p.idx }));

  function join(r, ws, name) {
    const used = new Set([...r.players.values()].map(p => p.idx)); let idx = 0; while (used.has(idx)) idx++;
    const p = { id: ws.id, ws, name: cleanName(name), idx };
    r.players.set(ws.id, p); ws.room = r;
    send(ws, { t: 'joined', code: r.code, id: ws.id, host: ws === r.host, hostId: r.host.id, idx, players: plist(r), started: r.started, diff: r.diff, max: r.max });
    bcast(r, { t: 'peer', i: ws.id, n: p.name, x: idx }, ws);
    if (r.started && ws !== r.host) send(r.host, { t: 'late', i: ws.id });
    log('Sala ' + r.code + ': entro ' + p.name + ' (' + r.players.size + '/' + r.max + ')');
  }
  function leave(ws) {
    const r = ws.room; if (!r) return; ws.room = null; const p = r.players.get(ws.id); r.players.delete(ws.id);
    if (ws === r.host) { bcast(r, { t: 'hostleft' }, null); for (const q of r.players.values()) q.ws.room = null; rooms.delete(r.code); log('Sala ' + r.code + ' cerrada (salio el anfitrion)'); }
    else { bcast(r, { t: 'left', i: ws.id }, null); if (!r.players.size) rooms.delete(r.code); if (p) log('Sala ' + r.code + ': salio ' + p.name); }
  }

  wss.on('connection', ws => {
    ws.id = nextId++; ws.alive = true; ws.room = null; ws.n = 0; ws.t0 = Date.now();
    ws.on('pong', () => { ws.alive = true; });
    ws.on('message', data => {
      const now = Date.now(); if (now - ws.t0 > 1000) { ws.t0 = now; ws.n = 0; } if (++ws.n > 200) return; // limite de mensajes por segundo
      const txt = data.toString(); let m; try { m = JSON.parse(txt); } catch (e) { return; }
      if (!m || typeof m.t !== 'string') return;
      const r = ws.room;
      if (m.t === 'ping') { send(ws, { t: 'pong', c: m.c }); return; }
      if (m.t === 'create' || m.t === 'join') {
        if (r) return;
        if (m.v !== VER) { send(ws, { t: 'err', m: (m.v || 0) < VER ? 'Tu juego esta desactualizado. Descarga la version nueva de Carne de Corral y vuelve a intentarlo.' : 'El servidor tiene una version vieja del juego. Avisa a quien lo administra.' }); return; }
        if (m.t === 'create') {
          if (rooms.size >= MAX_ROOMS) { send(ws, { t: 'err', m: 'El servidor esta lleno, intenta mas tarde.' }); return; }
          const room = { code: newCode(), host: ws, players: new Map(), started: false, diff: 'normal', max: Number.isInteger(m.max) ? Math.min(MAXP_SALA, Math.max(2, m.max)) : MAXP };
          rooms.set(room.code, room); join(room, ws, m.name); log('Sala ' + room.code + ' creada'); return;
        }
        const room = rooms.get(String(m.code || '').toUpperCase().trim());
        if (!room) { send(ws, { t: 'err', m: 'No existe una sala con ese codigo.' }); return; }
        if (room.players.size >= room.max) { send(ws, { t: 'err', m: 'La sala esta llena (maximo ' + room.max + ' jugadores).' }); return; }
        join(room, ws, m.name); return;
      }
      if (!r) return;
      switch (m.t) {
        case 'start': if (ws === r.host) { r.started = true; r.diff = String(m.diff || 'normal').slice(0, 12); bcast(r, { t: 'start', diff: r.diff }, null); } return;
        case 'w': if (ws === r.host) bcast(r, txt, ws); return;                       // estado del mundo (anfitrion -> todos)
        case 'p': m.i = ws.id; bcast(r, JSON.stringify(m), ws); return;              // posicion de cada cerdo
        case 'a': m.i = ws.id; send(r.host, m); return;                              // acciones -> anfitrion
        case 'e': if (ws === r.host) { if (m.to) { const p = r.players.get(m.to); if (p) send(p.ws, txt); } else bcast(r, txt, ws); } return;
        case 'rv': { const p = r.players.get(m.to); if (p) send(p.ws, { t: 'rv', i: ws.id }); return; }
        case 'end': bcast(r, { t: 'end', k: m.k === 'over' ? 'over' : 'win' }, ws); return;
      }
    });
    ws.on('close', () => leave(ws));
    ws.on('error', () => {});
  });
  const iv = setInterval(() => { for (const ws of wss.clients) { if (!ws.alive) { ws.terminate(); continue; } ws.alive = false; try { ws.ping(); } catch (e) {} } }, 20000);

  return new Promise((resolve, reject) => {
    let port = Number(opts.port) || 8080, tries = 0;
    const maxTries = opts.tryPorts || 1;
    const onErr = e => { if (e.code === 'EADDRINUSE' && ++tries < maxTries) { port++; server.listen(port, '0.0.0.0'); } else { clearInterval(iv); reject(e); } };
    server.on('error', onErr);
    server.once('listening', () => { server.off('error', onErr); resolve({ port, ips: lanIPs(), close: () => { clearInterval(iv); cuentas.cerrar(); wss.close(); server.close(); } }); });
    server.listen(port, '0.0.0.0');
  });
}
module.exports = startServer;

if (require.main === module) {
  startServer({ port: Number(process.env.PORT) || 8080 }).then(({ port, ips }) => {
    console.log('\n  EL CARNICERO - servidor cooperativo listo (puerto ' + port + ')\n');
    if (process.env.RENDER) console.log('  Modo en linea: abre la direccion .onrender.com de tu servicio en el navegador.');
    else {
      console.log('  En este mismo aparato abre:   http://localhost:' + port);
      if (ips.length) ips.forEach(ip => console.log('  En los otros (misma Wi-Fi):    http://' + ip + ':' + port));
      else console.log('  Para los otros aparatos: busca la IP de este en Ajustes > Wi-Fi > tu red, y abre http://ESA-IP:' + port);
      console.log('\n  Para apagar el servidor: Ctrl + C');
    }
    console.log('');
  }).catch(e => { console.error('No se pudo iniciar el servidor: ' + e.message + (e.code === 'EADDRINUSE' ? ' (el puerto ya esta en uso)' : '')); process.exit(1); });
}
