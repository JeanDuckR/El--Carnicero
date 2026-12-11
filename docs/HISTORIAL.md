# El Carnicero — historial detallado del proyecto

Resumen de todo lo trabajado con Claude en el chat de claude.ai (diciembre 2026). No es la conversación literal (ocuparía demasiado contexto): están las decisiones, lo que pidió el usuario, cómo quedó hecho y lo pendiente.

## 1. Qué es el juego
- Terror en primera persona en el navegador (three.js r128), también como APK (Android) y .exe, compilados por GitHub Actions desde el `index.html` del repo **JeanDuckR/el--carnicero**.
- Versión web pública: artefacto de claude.ai "El Carnicero" (https://claude.ai/artifact/UFsy6UKhnyMYXY5ZfigzDD).
- Co-op de hasta 4 jugadores mediante un servidor de retransmisión en Render: https://el-carnicero.onrender.com (`server/server.js`, Node + ws). El anfitrión simula todo.
- Protagonista: el cerdo **Operario 47**, que despierta en la fábrica "Carnicería La Matanza S.A.", donde los cerdos humanoides procesan humanos. Los humanos rebeldes atacan. Se puede matar o aliarse (liberar prisioneros).

## 2. Elenco (marcas que reemplaza `castTxt`)
| Marca | Personaje | Papel |
|---|---|---|
| {P} | Javier Simpape | el jugador, Operario 47 |
| {C} | Zahir Robinson | capataz (jefe del patio) |
| {L} | Gaspar Kerrol | líder de los rebeldes humanos |
| {D} | Kimey Pinto | prisionero que escribe el diario; "el escritor" |
| {S} | Benjamín Pérez | jefe de seguridad (antes Dante Pérez) |
| {M} | Valentino Torres | jefe de mantenimiento |
| {K} | Alonso Pezuña | contador (antes Julio Pezuña) |
| {G} | Alonso Menz | gerente general |
| — | Damián Quiroz | secretario del gerente (sin marca: nombre fijo en las notas N2 y N15) |

Son personas reales del entorno del usuario que graban las voces. Voces ya integradas: Kimey Pinto, Gaspar Kerrol, Valentino Torres (v14, efecto VHS/radio fuerte, `VOICE_SRC` por nota) y Zahir, Menz y Javier (v19). Benjamín Pérez y Alonso Pezuña tienen una nota cada uno (v20). Faltan varias notas de la v18: el detalle está en `docs/GUION_VOCES.pdf` (v20).

## 3. Historia de versiones
- **v1–v12** (sesiones anteriores): juego base. Mapa de planta baja y sótano, enemigos con armas (basic, club, navaja, cuchillo, mazo, pistola, escopeta), prisioneros en jaulas, monedas y tienda de armas, comida, notas con diario, terminales, generador, rejas eléctricas, ventilaciones (pasajes bajos), espejo, finales (fuga, revolución si liberas suficientes prisioneros, carnicería si matas a todos), menú, opciones gráficas, controles táctiles, mapa (M) y minimapa.
- **v13**: patio exterior con lluvia, capataz como jefe, torre de vigilancia con panel del portón, salida por el portón. Primer co-op.
- **v14**: grabadoras con voces reales, efecto VHS, diario de notas leídas.
- **v15**: efectos (chispas, vapor, partículas), materiales nuevos (`M15`), sombras de la luna.
- **v16**: personajes rehechos con mallas orgánicas y huesos (`person16`, sin cilindros); barra rápida de 3 casillas (1 llave + 2 herramientas); puerta del patio con cadenas, 3 candados (rojo, azul, dorado) y un mecanismo eléctrico; cortacadenas y llave inglesa (generador); cinemática del capataz llegando en camioneta y cerrando las rejas; ataques nuevos del jefe (golpe al piso, llama a cerdos de traje que te persiguen); sigilo: visión de 120°, oyen si corres, agacharse casi no hace ruido. Protocolo de red NETV 3.
- **v17**: retratos realistas y grotescos en relieve de los personajes cuando suena una grabación (`portraits_v17.js`).
- **v18**: ver sección 4.
- **v19**: voces reales nuevas y retratos de las cintas (sección 6).
- **v20**: celular (menús, botones, calidad), pausa con notas, cinemática sin enemigos y guion de voces (sección 7).
- **v21** (esta): animaciones, luces y shaders, espada carmesí, minijuegos, zona segura, jefes del ático, cinemáticas y finales, cuadros con sustos (sección 8). Protocolo de red NETV 5.

## 4. Lo que pidió el usuario para la v18 y cómo quedó
Pedido: juego más largo con mapa más grande y más misiones; llaves con física "estilo Granny"; misiones que se muestren y oculten, y que aparezcan solo al leer las notas relacionadas; jefe secundario (el líder y el escritor, el escritor sin diálogos) que aparezca solo si matas a todos los humanos sin rescatar a ninguno; si escapas solo, cinemática en la playa tomando sol con créditos; menos sangre en pantalla; silencio total del fondo durante las grabaciones; revisar errores. Zonas elegidas: oficinas del gerente, sótano más grande, ático y salas nuevas (no el bosque). Final de playa: al escapar sin rescatar a nadie.

### Mapa nuevo (`world18.py` → `world18.json`, `world18.js`, `furn18.js`, `tex18.js`)
- **Gerencia** (x70–100): escalera al fondo del Pasillo oeste con reja eléctrica `esc` (abre con el generador). 12 salas: escalera, recepción, oficina del gerente (caja fuerte), sala de juntas, pasillos, archivo (trampilla al ático), baño, laboratorio (puerta con tarjeta), monitores (estática animada), comedor, dormitorio. Papel tapiz, parquet, retratos del gerente cerdo, alfombras.
- **Ático** (x116–146): techo a dos aguas, vigas, guarida del escritor (pared con "SOY KIMEY" y el código de la caja fuerte), desván con pasaje bajo, palomar con ventana de luna.
- **Sótano ampliado** (z16–35): pasillo inundado con agua electrificada (te da descargas), planta de agua (3 válvulas y bomba), cámara de pruebas, morgue. Se abrieron dos puertas en la pared sur del sótano original (`brepl.json`).
- Las zonas solo se dibujan cuando estás en ellas (`vis18`).

### Progresión nueva
- Llave inglesa (lugar al azar en planta baja) → generador → energía para la escalera y la bomba.
- **Roja**: caja fuerte del gerente. Código de 4 cifras al azar por partida, escrito en la pared de la guarida.
- **Azul**: cámara de pruebas. Abrir 3 válvulas con la llave inglesa y tener el generador → se drena el pasillo.
- **Palanca**: morgue. Arranca las tablas de la trampilla del archivo y fuerza el baúl.
- **Dorada**: baúl del escritor en el ático.
- **Cortacadenas**: sótano original.
- Opcional: **tarjeta del laboratorio** (al azar en la gerencia) → abrir el laboratorio → destruir las muestras de la Fiebre (+20 de vida máxima).
- Después lo de siempre: candados + cadenas + mecanismo → patio → capataz → tarjeta → torre → portón.

### Física de objetos (`items18.js`)
Gravedad, rebotes, roce, choque con paredes y caída sobre muebles. T lanza (o tocar la casilla), suena al caer y atrae enemigos, el golpe del arma los empuja, lugar al azar por partida, en el mapa solo los ya vistos. Herramientas: 2 casillas; llave o tarjeta: 1 casilla (al tomar otra se suelta la anterior). Red: `W.it2` (h, x, y, z, giro).

### Misiones (`missions18.js`)
11 misiones y 15 notas nuevas (N1–N16, sin N9). Panel con tecla O o tocando "MISIONES" (estado guardado en `cfg.mis18c`). Cada misión aparece al leer su nota (`rev`), con aviso de nueva y completada. La terminal 0 indica dónde están las llaves.

### Jefe secundario (`boss18.js`)
Se activa (anfitrión) si no queda ningún humano vivo y no se liberó a nadie. Sale una nota de Gaspar y aparecen en el ático: **Kimey** (escritor, sin voz, acecha en zigzag, se lanza con cuchillo, 16 de vida) y **Gaspar** (escopeta y culatazo, frases, 24 de vida). Barras de vida, misión "Los últimos humanos", sincronizado en co-op.

### Final en la playa (`ending18.js`)
Si ganas sin haber liberado a nadie: escena aparte (mar animado, sol, palmeras, gaviotas, sombrilla), el cerdo en reposera con lentes de sol y coco, "Semanas después...", melodía y olas sintetizadas sin ningún sonido del juego, créditos provisorios (`CREDITS18`) y luego la pantalla final normal. Se salta con botón, Esc o Enter.

### Ajustes (`tweaks18.js`)
Sangre en pantalla: máximo 0.5, solo en los bordes, se limpia más rápido, menos partículas frente a la cámara. Durante las grabaciones se apagan el sonido del juego y la música. Grilla espacial en `hit()` por rendimiento. Lluvia según el piso.

### Errores encontrados y arreglados en la v18
- Entrar a la parte nueva del sótano (z > 20.6) activaba "Sales al patio" → ahora también exige x < 30 (juego base y v13).
- La envoltura de `hurt` de la v18 borraba el chequeo de "caído" del co-op → se mantuvo.
- Objetos que caían dentro de la caja fuerte o del baúl → al abrirlos cambia la altura interior.
- El cerdo de la playa sin delantal: opción `noap` en `person16`.
- Protocolo de red NETV 4 y servidor VER 4: hay que subir `server.js` nuevo a Render; las APK/exe viejas no se conectan al co-op.

## 5. Pruebas hechas en la v18
Partida completa en solitario (todas las llaves, la caja fuerte, las válvulas, el ático, los candados y la puerta), patio → jefe → portón → playa, jefe secundario y co-op con dos jugadores (tomar y lanzar objetos, válvulas, caja fuerte, misiones locales, aparición de los jefes en ambos). Sin errores en consola.

## 6. v19 (primera sesión en Claude Code, Windows)
- Se instaló Python 3.12, Node.js, ffmpeg y faster-whisper (modelo small) en el PC del usuario.
- Arreglado: `build.py` y `world18.py` abrían los JSON sin `encoding='utf-8'`; en Windows los acentos de las notas salían rotos ("CÃ¡mara").
- 10 grabaciones (9 audios de WhatsApp y un video de OBS con solo audio) transcritas con Whisper y asignadas:
  - Zahir: nota 0 (g9), nota 6 (g8), nota 9 (g7); "¿Creíste que te ibas a ir, cuarenta y siete? Esta fábrica es mía." (g6) suena en `bossIntro`; "La fábrica... nunca... se detiene." (g5) suena al morir el jefe.
  - Menz: nota 1 (g4, cortada después de "gerente general": luego leyó en voz alta las indicaciones de actuación), nota 13 (g3: dijo "capataz Valentino Torres"; se reemplazó por "Zahir Robinson" de la toma g2), nota 14 (g1).
  - Javier: notas 10, 11 y 12 del video g10 (de la 12 se usó la segunda toma).
- `tools/voces19.py`: quita silencios y pausas (umbral relativo a la voz, deja 80 ms entre frases), efecto de cinta (paso de banda 330–6300 Hz, saturación suave, vaivén, soplido y zumbido de 50 Hz), volumen −18,5 dB RMS, MP3 22 kHz 32 kbps. Frases del jefe: sin soplido, con eco de patio.
- `src/v19/portraits19.js`: retratos en relieve de javier (delantal con sangre, parche 47, gorro, manzana), capataz (gorra, impermeable mojado, cicatriz, colmillos, garrote con clavos, tarjeta del portón, ojos rojos que brillan), menz (traje, gomina, monóculo, puro, diente de oro, copa), dante (gorra y placa, radio, linterna que lo alumbra desde abajo, sudor) y julio (visera verde, lentes, lápiz, libro de cuentas con "yo solo cuento").

## 7. v20 (celular, pausa con notas, cinemática y guion de voces)
Pedido: ocultar a los enemigos que aparecen en la cinemática; en el celular el juego "parece hecho en Canva", el menú y los botones tardan en reaccionar, se ponen azules al tocarlos y se ve de mala calidad; arreglar que al abrir una nota en el celular y tocar el menú el juego se despausaba, no se escuchaba nada y no se podía salir; un archivo con todas las notas para quienes graban las voces; anotar los cambios.

Todo está en `src/v20/movil20.js`, más 5 reemplazos en `build.py` (suavizado, toques sobre `#ui8`, Esc, botón Atrás de Android y avisos con dibujo).
- **Nota + menú (el error)**: el botón ☰ hacía `paused?closeMenu():openMenu()`. Con una nota abierta el juego ya estaba en pausa, así que el botón "cerraba" un menú que no estaba abierto: despausaba con la nota encima, la cinta seguía apagando el sonido (`tapeMute18`) y los toques sobre la nota iban a la cámara (el `touchstart` de la ventana no excluía `#ui8`), por eso no se podía cerrar. Ahora hay pausa por capas: `menuOn20()` dice si el menú está abierto; ☰, Esc y el botón Atrás abren el menú encima de la nota, la tienda o el mapa (z-index 27) y al cerrarlo se vuelve a esa ventana, todavía en pausa. "Mapa" y "Menú principal" desde el menú cierran antes la nota (`uiQuiet20`); `init` también limpia nota y mapa. Red de seguridad en `hud()`: jugando, con una ventana abierta siempre hay pausa y sin ventanas nunca; sin nota abierta, el sonido vuelve sí o sí.
- **Cinemática del capataz**: los enemigos que no son el jefe se ocultan mientras `CUT.on` (`cutHide20`/`cutShow20`, que envuelven `cutStart`/`cutEnd`) y vuelven al terminar. Antes solo quedaban aturdidos, pero a la vista. También se ocultan la mira y el botón de menú.
- **Calidad en celular**: antes dibujaba a 0,75 píxeles por punto (menos de la mitad de la resolución de un teléfono) y sin suavizado. Ahora `DEF.res` es la densidad de la pantalla con tope 1,25; la opción vieja guardada (≤ 0,76) se sube una sola vez (`cfg.q20`). Suavizado de bordes (MSAA) en celulares con 4 GB de RAM o más (`navigator.deviceMemory`). La resolución automática (`DYN`) la sigue bajando si el teléfono no da abasto.
- **Botones lentos**: con menú, mapa, nota o pantalla de título encima, la escena y el espejo se dibujan 1 de cada 4 cuadros (`F20.skip`, se decide en `hud()`): el teléfono queda libre y los menús responden al instante. `touch-action:manipulation` en los botones (sin la espera del doble toque).
- **Azul al tocar**: `-webkit-tap-highlight-color:transparent`, sin selección de texto en botones, deslizadores y casillas en rojo (`accent-color`).
- **Aspecto**: menú principal con degradado, título en relieve y botones con borde y brillo que se hunden al tocarlos; en un celular acostado van en dos columnas y todo cabe sin cortarse. Menú de opciones rediseñado. El HUD, los controles y la barra se ocultan detrás del menú principal y de las pantallas finales (`body.v20play`). Botones táctiles con dibujo SVG + palabra (ATACAR, USAR, COMER, AGACHAR, MAPA, ARMA, LANZAR) en vez de letras de teclado; los avisos "[E] Leer nota" muestran el mismo dibujo (`K20`). Botón de menú redondo. Minimapa más abajo con la etiqueta "MAPA": tocarlo abre el mapa grande (el botón MAPA se oculta si el minimapa está activo). Mensajes entre el joystick y los botones, con fondo; el aviso de acción va justo bajo la mira. En pantallas angostas (≤ 700 puntos, celulares 16:9) los botones son un poco más chicos para no tapar la barra de objetos.
- **Minimapa negro** (error viejo): se dibujaba solo si `S.t%3==0`, pero la función se llama cada 2 cuadros; a unos 20 cuadros por segundo podía no dibujarse nunca. Ahora se redibuja cuando pasaron 3 pasos de juego.
- **Guion de voces**: `tools/guion_voces.py` genera `docs/GUION_VOCES.pdf` con los textos sacados del juego compilado: cómo grabar (decir número y título al empezar; lo gris y en cursiva no se lee, por lo que pasó con la toma de Menz), resumen de qué le toca a cada uno y una página por personaje con lo que falta y lo que ya está grabado. Usa el número que muestra el juego ("Nota 9 de 39" = índice 8).
- **Pruebas**: `pruebas/movil20.py` (Edge en modo celular, 740×360): calidad, nota + menú + Continuar + Cerrar, menú principal desde una nota y cinemática sin enemigos. Pasa entera. En la v19, tocar ☰ con la nota abierta dejaba `paused:false`, la nota encima y el volumen en 0; durante la cinemática quedaban 13 enemigos visibles en la escena.
- No cambió nada de lo que viaja por la red (NETV sigue en 4).
- **Nombres y firmas** (pedido del usuario, mismo día): Dante Pérez pasa a **Benjamín Pérez** y Julio Pezuña a **Alonso Pezuña** (lista del elenco en `build.py`, créditos y comentarios de retratos; las claves internas de retrato siguen siendo `dante` y `julio`). La secretaria pasa a ser **secretario: Damián Quiroz** (hombre), que firma el post-it (N2, antes "— Recepción") y el acta (N15, antes "— Secretaría"). "Protocolo F-7" (N6, antes "— Seguridad") lo firma el jefe de seguridad y "Dosificación" (N12, antes "— Planta de agua") el jefe de mantenimiento, Valentino. Damián Quiroz se agregó a los créditos.
- **Voces nuevas**: nota 8 "Registro de cámaras" de Benjamín Pérez (video, `g11.mp4`) y nota 16 "Unidades especiales" de Alonso Pezuña (`g12.ogg`), con sus retratos. `voces19.py` ahora usa el MP3 ya procesado de `audio/v19/salida` cuando falta la grabación original (las originales no se suben a GitHub).

## 8. v21 (animaciones, luces, minijuegos, jefes, cinemáticas y cuadros)
Pedido: mejores animaciones al morir y al moverse; los personajes caen al piso al morir y sin brazos levantados; mejor animación de ataque moviendo brazos y muñecas; mejor iluminación y shaders opcionales; la "espada roja de DOOM" comprable, que mata de un golpe a los humanos normales; minijuegos al arreglar algo o cumplir una misión (como meter la llave en la cerradura), con el juego en pausa; mejorar la cinemática del capataz (final de rescatar a todos) y animar los otros finales: el malo (matas a todos y peleas contra el del diario y el líder humano: el del diario te quita vida a distancia y no recibe daño mientras queden sus páginas; al romperlas todas muere de un golpe con cualquier arma; el líder pega como el capataz pero con otras animaciones de ataque y de aparición) y el canon (huyes solo); cuadros grotescos que dan un susto si los miras fijo y tocas interactuar; que los enemigos no entren ni te detecten en la sala donde apareces; subirlo a GitHub.

Todo está en `src/v21/` (8 archivos, se cargan en este orden después de la v20) y un reemplazo en `build.py` (NETV 4 → 5).
- **`anim21.js` — animaciones.** Muerte en tres tiempos: se dobla, cae y rebota contra el piso; queda acostado con los brazos al costado (nunca levantados); al tocar el piso, polvo, golpe sordo y el charco de sangre debajo del torso. Al caminar, cada arma tiene su guardia. Al atacar (enemigos y el cerdo visto desde afuera): carga, golpe y seguimiento, con el arma colgada de una muñeca que gira (`wrist21`). En primera persona (`FP21`/`fp21()`, cada cuadro desde `v11frame`): la muñeca gira el arma, los tajos van en diagonal y el siguiente al revés, el mazo baja de arriba con todo el peso, y la pezuña izquierda sube a equilibrar el golpe. Las armas de fuego conservan su retroceso.
- **`luz21.js` — luces y shaders.** En PC 2 luces más en el grupo que sigue al jugador (6), una luz de ambiente suave (`HEMI21`), haces de luz bajo las lámparas (`VOL21`, se pueden apagar en Opciones) y sombras redondas bajo los personajes (`BLOB21`). Shaders opcionales en Opciones → "Shaders": Ninguno, Cine, VHS, Pesadilla y Noir, con brillo (bloom). Se dibujan envolviendo `R.render` (`PP21`) y no corren con menús encima (`F20.skip`), en la playa ni al dibujar el espejo.
- **`espada21.js` — Espada carmesí.** El usuario pidió la espada de DOOM: es un arma de otro juego, así que se hizo una propia: hoja roja que brilla, luz roja y estela al cortar. Cuesta 200 monedas, tecla 6. Mata de un golpe a los humanos normales (`HUM18`); a los jefes les hace daño normal (2,4).
- **`mini21.js` — minijuegos.** Tabla `MGL21`: la etiqueta de `nearInter` decide el minijuego. Generador, candados, cadenas, mecanismo, tablas de la trampilla, baúl, tarjeta, muestras, válvulas, jaulas de prisioneros y panel del portón. Cuatro tipos: apretar en la zona verde (`tm`, `lk`), apretar rápido (`ms`) y mantener en la zona (`hd`). El juego queda en pausa (`pauseX20`); Esc o ✕ cancelan sin gastar nada; en celular se juega tocando la pantalla. Las etiquetas con "falta…" no abren minijuego. En co-op el minijuego es local y al ganar se manda la acción de siempre. Para pruebas automáticas: `MG21.auto=1` (gana al instante).
- **`segura21.js` — zona segura.** El cuarto donde apareces (`INICIO`, `SAFE21`): los enemigos no pueden entrar, no te ven ni te oyen adentro, no te eligen como blanco y no te llega daño (golpes ni balas). Cartel "ZONA SEGURA" arriba al centro.
- **`jefes21.js` — jefes del ático.** El escritor (Kimey Pinto) tiene 6 páginas del diario girando a su alrededor: mientras quede una no recibe daño (su `hp` es 1e6 y la vida real está en `rhp`); cualquier golpe o bala rompe páginas; al romper la última queda aturdido y muere de un golpe de cualquier arma. Te quita vida a distancia con un rayo (cada 80 pasos, hasta 13 m) y llama cerdos de traje. El líder (Gaspar Kerrol) pega como el capataz (mismo daño), con ataques nuevos (golpe al piso, embestida) y llamados al 70 % y al 35 % de vida; aparece cayendo del techo. Todo viaja por la red (páginas, vida real, rayo, llamados, embestida): NETV 5 y `VER` 5 en `server/server.js`.
- **`cine21.js` — cinemáticas.** Motor `cnPlay21` (franjas negras, subtítulos, fundidos; se salta con E, espacio o tocando). La llegada del capataz se volvió a filmar con tomas suaves, relámpago y cortes a negro, con los mismos tiempos. Muerte del capataz: la cámara gira alrededor del cuerpo (4,8 s). Presentación del ático: el escritor con sus páginas, el líder cae del techo y la cámara vuelve al jugador mirando a los jefes. Finales: **bueno** (rescatas a todos: amanece y salen juntos), **canon / la fuga** (huyes solo: corre hacia la niebla por la calle, que ahora es más larga; después la playa si no liberaste a nadie) y **malo** (matas a todos: luces rojas, ojos rojos, vuelve a entrar y el portón se cierra: "La fábrica tiene un nuevo dueño"; sin playa).
- **`cuadros21.js` — cuadros con sustos.** 10 cuadros grotescos (5 dibujos hechos por código) en paredes largas, máximo uno por cuarto, ni en el patio ni en la zona segura. Si lo miras fijo un momento empieza a brillar; si tocas interactuar salta el susto (cara y grito, 1,3 s) y el cuadro queda cambiado. Se pueden apagar en Opciones ("Sustos de los cuadros"). Se ubican en el primer `init()` (`place21`).
- **Errores encontrados y arreglados en la v21**: el reemplazo de `boss2Upd` no bajaba la espera entre ataques; `walkAnim` daba NaN con el cerdo del espejo; en los finales las luces se apagaban solas (multiplicaba cada cuadro sin `upd`); los cuadros no se ubicaban (al cargar `S` todavía no existe); el shader VHS torcía toda la pantalla; el cartel de zona segura tapaba la barra de vida; la cinemática del ático cerraba las páginas del escritor; mirar un cuadro no se detectaba (el centro quedaba por encima de los ojos); el minijuego tardaba en cerrar con pocos cuadros por segundo; el escritor recibía daño antes de romper las páginas; **los jefes no se veían en la presentación del ático y algunos enemigos aparecían en los finales**: el juego oculta todo lo que está a más de 14 m del jugador (`v7frame`) y en una cinemática la cámara está lejos; ahora se mide desde la cámara y los ocultos a propósito usan `e.hid21`; la muerte del capataz podía reiniciar su cinemática; `fp21()` nunca se llamaba; el panel del minijuego no cabía en un celular acostado.
- **Pruebas**: `pruebas/v21.py [secciones]` (humo, cuadros, mini, espada, segura, muerte, jefes, finales, capataz, shaders), capturas en `dist/capturas_v21/`. Pasan todas, y también `solo18.py` (toda la progresión, con `MG21.auto=1`), `coop18.py` y `movil20.py`.

## 9. Pendiente
1. Voces (detalle en `docs/GUION_VOCES.pdf`; aquí van los índices internos): Benjamín Pérez (17, 18, 29, 36, 38), Alonso Pezuña (5, 15, 33), Menz (24, 28, 30, 31, 35), Valentino (26, 27, 34), Kimey (32), Damián Quiroz (25, 37) y Javier: repetir la 10 completa (a la grabación le falta la primera frase). Frases: el capataz "Nadie sale de aquí sin mi permiso." y "¡Muchachos! Encárguense del cuarenta y siete."; Gaspar, sus 4 frases de la pelea del ático (y, opcional, la hoja clavada con un cuchillo). Para esas frases nuevas hay que agregar en el código dónde suenan: `voces19.py` solo conecta `jefe_intro` y `jefe_muere`.
2. Créditos finales (reemplazar `CREDITS18`).
3. Actualizar el servidor de Render (https://el-carnicero.onrender.com) con el `server/server.js` nuevo (`VER` 5): el juego v21 usa NETV 5 y no se conecta a un servidor viejo.
