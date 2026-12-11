# El Carnicero — guía rápida para Claude Code

Juego de terror en primera persona hecho con three.js r128, en un solo HTML. El jugador es el cerdo **Operario 47 (Javier Simpape)** dentro de "Carnicería La Matanza S.A.". El dueño del proyecto es **JeanDuckR** (habla español, no es programador: explicarle en palabras simples).

Historia completa del proyecto, decisiones y pendientes: `docs/HISTORIAL.md` (leerlo solo si hace falta, es largo).

## Cómo se arma
- `python tools/build.py` genera en `dist/`:
  - `game_standalone.html`: three.js incrustado. Es el `index.html` del repo de GitHub (JeanDuckR/el--carnicero) y lo que usan el APK y el .exe (GitHub Actions los compila al subirlo).
  - `matadero3d.html`: three.js desde CDN. Es la versión web (artefacto público de claude.ai).
  - `game.js`: todo el JavaScript junto, para revisar o buscar.
- `python tools/world18.py` regenera `src/v18/world18.json` (posiciones del mapa nuevo) y valida que todo sea alcanzable. Correrlo después de mover paredes, muebles, notas u objetos.
- El script parte de `src/v12_final.html` (juego base: mapa, enemigos, voces en base64), le aplica reemplazos de texto (`rep(...)`, deben coincidir exactamente una vez) y le agrega los módulos en este orden: v13 → v14 → v15 → v16 (chars, main, ai, boss) → v17 (retratos) → v18 (tex, furn, world, items, missions, boss, ending, tweaks) → v19 (portraits19, voices19) → v20 (movil20: celular, pausa por capas, cinemática) → v21 (anim21, luz21, espada21, mini21, segura21, jefes21, cine21, cuadros21), justo antes de `init();applyGfx();buildMenu();tcOn();loop();`.
- Se arma en Windows (Python 3.12, Node, ffmpeg instalados con winget). Todo `open()` de texto debe llevar `encoding='utf-8'`: sin eso Windows lee los JSON en cp1252 y los acentos de las notas salen rotos.

## Voces y retratos de las cintas (v19)
- Grabaciones originales en `audio/v19/originales/` (no van a GitHub; si falta una, `voces19.py` usa el MP3 ya procesado de `audio/v19/salida`; nombres cortos g1…g12; `LEEME.txt` dice qué archivo era cada uno). Qué grabación va en qué nota: `audio/v19/voces19.json`.
- `python tools/voces19.py` las procesa (quita silencios y pausas, empareja volumen, efecto de cinta VHS igual al de las voces viejas, MP3 22 kHz 32 kbps), deja copias para escuchar en `audio/v19/salida/` y genera `src/v19/voices19.js`. Después correr `build.py`.
- Las notas de la v18 se nombran "N1"… en `voces19.json`; el índice real sale de `NI18` en el juego.
- Retratos de fondo: `src/v19/portraits19.js` (mismo sistema de relieve de la v17): `javier`, `capataz`, `menz`, `dante` (Benjamín Pérez), `julio` (Alonso Pezuña). Para uno nuevo: función que dibuja con `pr2PigHead`/`pr2PigBody`, agregarla a `PR2F` y a `PORT_EYES` (lista de ojos que brillan, puede ir vacía).
- Para transcribir audio: faster-whisper con el modelo en `C:\Users\Notebook\.cache\whisper-small` (la descarga desde Hugging Face es lenta aquí).
- Guion para quienes graban: `python tools/guion_voces.py` (después de `build.py`) genera `docs/GUION_VOCES.pdf` con los textos sacados del juego. Ahí las notas van con el número que muestra el juego (índice + 1): una grabación que empieza "Nota nueve, Registro de cámaras" es el índice 8 (cortar esa parte con `keep`). Las frases sueltas llegan juntas en un audio, separadas por silencios. Al cambiar notas o frases, actualizar `PERSONAJES`/`FRASES` del script (avisa si falta algo) y volver a generarlo.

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
- Co-op: el anfitrión manda todo (`netSnapX`/`netApplyW`/`netAction`/`netEvent`). Los clientes piden acciones y el anfitrión valida. Si se cambia lo que viaja por la red, subir `NETV` en el juego y `VER` en `server/server.js` (hoy ambos en 5). Render vuelve a desplegar `server/` solo al subir a `main`; `https://el-carnicero.onrender.com/estado` muestra la versión activa (las APK/.exe viejas dejan de conectarse al co-op).
- Pausa por capas (v20): el menú se abre ENCIMA de la nota, la tienda o el mapa, y `closeMenu` vuelve a esa ventana sin despausar. Para saber si el menú está abierto usar `menuOn20()`, nunca `paused` (también está en pausa con una nota). `hud()` corrige la pausa en cada cuadro: jugando, con `uiOpen`/`mapOpen`/menú siempre hay pausa y sin ellos nunca; una pausa nueva sin ventana propia va en `pauseX20` (hoy la define `mini21.js`: minijuegos y sustos de los cuadros).
- Celular (v20): estilos, dibujos de los botones y su ubicación están en `movil20.js`. Calidad: `DEF.res` = densidad de pantalla con tope 1,25 y MSAA si hay 4 GB o más de RAM. Con menú, mapa, nota o título encima se dibuja 1 de cada 4 cuadros (`F20.skip`).
- Elenco: {S} = Benjamín Pérez (seguridad), {K} = Alonso Pezuña (contador), y Damián Quiroz es el secretario (nombre fijo en las notas, sin marca). Ya no existen Dante ni Julio.
- Textos del juego en español neutro con "tú" (no "vos").
- No usar fotos de bancos de imágenes con marca de agua que mande el usuario.

## v21 (animaciones, luces, minijuegos, jefes, cinemáticas, cuadros)
- Minijuegos: tabla `MGL21` en `mini21.js` (expresión de la etiqueta de `nearInter` → tipo `tm`/`lk`/`ms`/`hd`, título, ayuda, opciones). Una interacción nueva con minijuego es una fila nueva. Etiquetas con "falta"/"necesita" no abren minijuego. En pruebas automáticas poner `MG21.auto=1` (gana al instante; `MG21` es `const`: no está en `window`).
- Cinemáticas nuevas: `cnPlay21({kind,dur,start,frame(t),cam(t)→{p,l,fov,roll},sub(t),fade(t),light(t),end(abort)})` en `cine21.js`. Mientras corre, el jugador no se mueve ni ataca y los enemigos quedan aturdidos (en el anfitrión).
- `v7frame` oculta todo lo que está a más de 14 m del jugador; en cinemáticas v21 se mide desde la cámara (`CN21.cp`). Para ocultar un enemigo a propósito usar `e.hid21=1` (si no, `v7frame` lo vuelve a mostrar).
- Escritor del ático: mientras le quedan páginas su `hp` es 1e6 (centinela) y la vida real está en `e.rhp`.
- Cuadros (`PNT21`): se ubican en el primer `init()` (`place21`), no al cargar: `S` todavía no existe y `hit()` lo usa.
- Zona segura: el cuarto `INICIO` (`SAFE21`). Los enemigos no entran ni detectan al jugador ahí.
- Espada carmesí: diseño propio. El usuario pidió "la espada roja de DOOM": no copiar armas ni personajes de otros juegos.

## Probar
- `pruebas/solo18.py` (recorre toda la progresión) y `pruebas/coop18.py` (dos jugadores; necesita `cd server && npm install` y una copia del juego en `server/index.html`, que no va al repo: borrarla después). Usan Playwright + Chromium con SwiftShader. En este PC no está el Chromium de Playwright: correrlas con Edge (`channel='msedge'` en `launch`) o instalarlo con `python -m playwright install chromium`.
- `pruebas/v21.py [secciones]` (humo cuadros mini espada segura muerte jefes finales capataz shaders): capturas en `dist/capturas_v21/`. `solo18.py` y `coop18.py` ponen `MG21.auto=1`.
- `pruebas/movil20.py`: celular emulado (740×360, táctil) con Microsoft Edge. Revisa calidad, nota + menú, menú principal desde una nota y la cinemática sin enemigos; deja capturas en `dist/capturas_movil20/`.
- En SwiftShader conviene: un solo navegador, `R.render=function(){}` si no hacen falta imágenes, AudioContext apagado, y esperar con `page.wait_for_timeout` (el juego corre a unos 30 ticks/s ahí, no 60).
- Las expresiones de `page.evaluate` que terminan en una función se ejecutan: agregar `;0` al final.

## Pendiente
- Voces integradas en la v19/v20: Zahir (notas 0, 6, 9 y las frases del jefe al aparecer y al morir), Menz (1, 13, 14), Javier (10, 11, 12), Benjamín Pérez (8) y Alonso Pezuña (16). Faltan (índices internos; el guion `docs/GUION_VOCES.pdf` las numera +1): Benjamín Pérez (17, 18, 29, 36, 38), Alonso Pezuña (5, 15, 33), Menz (24, 28, 30, 31, 35), Valentino (26, 27, 34), Kimey (32), Damián Quiroz, el secretario (25, 37) y la 10 de Javier completa (le falta la primera frase). Frases sin grabar: capataz "Nadie sale de aquí..." (cinemática) y "¡Muchachos!..." (`bossSummon`), y las 4 de Gaspar en `boss18.js`; para que suenen hay que conectarlas en el código (`voces19.py` solo conecta `jefe_intro` y `jefe_muere`). Al llegar audios nuevos: copiarlos a `audio/v19/originales`, transcribirlos para saber qué nota es, agregarlos a `voces19.json` y correr `voces19.py` + `build.py`.
- Reemplazar los créditos provisorios (`CREDITS18` en `src/v18/ending18.js`) por los finales que mande el usuario.
