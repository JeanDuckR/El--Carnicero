# El Carnicero — guía rápida para Claude Code

Juego de terror en primera persona hecho con three.js r128, en un solo HTML. El jugador es el cerdo **Operario 47 (Javier Simpape)** dentro de "Carnicería La Matanza S.A.". El dueño del proyecto es **JeanDuckR** (habla español, no es programador: explicarle en palabras simples).

Historia completa del proyecto, decisiones y pendientes: `docs/HISTORIAL.md` (leerlo solo si hace falta, es largo).

## Cómo se arma
- `python tools/build.py` genera en `dist/`:
  - `game_standalone.html`: three.js incrustado. Es el `index.html` del repo de GitHub (JeanDuckR/el--carnicero) y lo que usan el APK y el .exe (GitHub Actions los compila al subirlo).
  - `matadero3d.html`: three.js desde CDN. Es la versión web (artefacto público de claude.ai).
  - `game.js`: todo el JavaScript junto, para revisar o buscar.
- `python tools/world18.py` regenera `src/v18/world18.json` (posiciones del mapa nuevo) y valida que todo sea alcanzable. Correrlo después de mover paredes, muebles, notas u objetos.
- El script parte de `src/v12_final.html` (juego base: mapa, enemigos, voces en base64), le aplica reemplazos de texto (`rep(...)`, deben coincidir exactamente una vez) y le agrega los módulos en este orden: v13 → v14 → v15 → v16 (chars, main, ai, boss) → v17 (retratos) → v18 (tex, furn, world, items, missions, boss, ending, tweaks) → v19 (portraits19, voices19), justo antes de `init();applyGfx();buildMenu();tcOn();loop();`.
- Se arma en Windows (Python 3.12, Node, ffmpeg instalados con winget). Todo `open()` de texto debe llevar `encoding='utf-8'`: sin eso Windows lee los JSON en cp1252 y los acentos de las notas salen rotos.

## Voces y retratos de las cintas (v19)
- Grabaciones originales en `audio/v19/originales/` (nombres cortos g1…g10; `LEEME.txt` dice qué archivo era cada uno). Qué grabación va en qué nota: `audio/v19/voces19.json`.
- `python tools/voces19.py` las procesa (quita silencios y pausas, empareja volumen, efecto de cinta VHS igual al de las voces viejas, MP3 22 kHz 32 kbps), deja copias para escuchar en `audio/v19/salida/` y genera `src/v19/voices19.js`. Después correr `build.py`.
- Las notas de la v18 se nombran "N1"… en `voces19.json`; el índice real sale de `NI18` en el juego.
- Retratos de fondo: `src/v19/portraits19.js` (mismo sistema de relieve de la v17): `javier`, `capataz`, `menz`, `dante`, `julio`. Para uno nuevo: función que dibuja con `pr2PigHead`/`pr2PigBody`, agregarla a `PR2F` y a `PORT_EYES` (lista de ojos que brillan, puede ir vacía).
- Para transcribir audio: faster-whisper con el modelo en `C:\Users\Notebook\.cache\whisper-small` (la descarga desde Hugging Face es lenta aquí).

## Reglas del código (importantes)
- Todo es un solo script global. Las funciones declaradas con `function` se pueden reemplazar; el patrón es envolver: `const _x=fn; fn=function(){ ...; _x(); ... }`. Las envolturas nuevas van por fuera de las viejas.
- three.js **r128**: no existe `CapsuleGeometry` ni `geometry.applyQuaternion` (usar `applyMatrix4`). Rotar y escalar geometrías ANTES de `translate`.
- El mapa es un plano 2D: cada piso es una región aparte y las escaleras son teletransportes (`tp`). Planta baja x0–30 z0–20, patio z20–37, sótano x40–56 z0–35, gerencia x70–100 z0–20, ático x116–146 z0–20.
- Colisiones: arreglo `walls` de rectángulos `[x,z,w,d]` (`'L'` en la 5.ª posición = pasaje bajo, hay que agacharse). `hit()` usa una grilla espacial: agregar o quitar paredes SOLO con `push`/`splice`/`setRect`.
- Alturas de muebles para la física de objetos: `V18.surf` (Map rectángulo → altura).
- Lógica a 60 ticks fijos (`upd`); dibujo en `v15frame` (envuelto por varios módulos). Un error dentro de `v15frame` solo sale como `console.warn`.
- Notas nuevas: agregarlas a `NOTES` **y** a `NT` (si no, `castRoles` falla). Los nombres van con marcas `{P}{C}{L}{D}{S}{M}{K}{G}` que reemplaza `castTxt`.
- Luces nuevas: agregarlas a `LAMPS` **y** a `GLC`.
- Enemigos/prisioneros/comida/monedas nuevos: `push` a `ENEMIES`, `CAPS`, `FOODS`, `COINSPOTS` antes de `init()`.
- Co-op: el anfitrión manda todo (`netSnapX`/`netApplyW`/`netAction`/`netEvent`). Los clientes piden acciones y el anfitrión valida. Si se cambia lo que viaja por la red, subir `NETV` en el juego y `VER` en `server/server.js` (hoy ambos en 4) y avisar que hay que actualizar el servidor en Render (https://el-carnicero.onrender.com).
- Textos del juego en español neutro con "tú" (no "vos").
- No usar fotos de bancos de imágenes con marca de agua que mande el usuario.

## Probar
- `pruebas/solo18.py` (recorre toda la progresión) y `pruebas/coop18.py` (dos jugadores; necesita `cd server && npm install`). Usan Playwright + Chromium con SwiftShader.
- En SwiftShader conviene: un solo navegador, `R.render=function(){}` si no hacen falta imágenes, AudioContext apagado, y esperar con `page.wait_for_timeout` (el juego corre a unos 30 ticks/s ahí, no 60).
- Las expresiones de `page.evaluate` que terminan en una función se ejecutan: agregar `;0` al final.

## Pendiente
- Voces integradas en la v19: Zahir (notas 0, 6, 9 y las frases del jefe al aparecer y al morir), Menz (1, 13, 14) y Javier (10, 11, 12). Faltan grabaciones de Dante Pérez (8, 17, 18, N14, N16) y Julio Pezuña (5, 15, 16, N11); sus retratos (`dante`, `julio`) ya están hechos. Menz también firma N1, N5, N7, N8 y N13, sin grabar todavía. Al llegar audios nuevos: copiarlos a `audio/v19/originales`, transcribirlos para saber qué nota es, agregarlos a `voces19.json` y correr `voces19.py` + `build.py`.
- Reemplazar los créditos provisorios (`CREDITS18` en `src/v18/ending18.js`) por los finales que mande el usuario.
