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
| {S} | Dante Pérez | jefe de seguridad |
| {M} | Valentino Torres | jefe de mantenimiento |
| {K} | Julio Pezuña | contador |
| {G} | Alonso Menz | gerente general |

Son personas reales del entorno del usuario que graban las voces. Voces ya integradas: Kimey Pinto, Gaspar Kerrol, Valentino Torres (efecto VHS/radio fuerte, `VOICE_SRC` por nota). Faltan: Zahir, Menz, Dante, Javier y Julio.

## 3. Historia de versiones
- **v1–v12** (sesiones anteriores): juego base. Mapa de planta baja y sótano, enemigos con armas (basic, club, navaja, cuchillo, mazo, pistola, escopeta), prisioneros en jaulas, monedas y tienda de armas, comida, notas con diario, terminales, generador, rejas eléctricas, ventilaciones (pasajes bajos), espejo, finales (fuga, revolución si liberas suficientes prisioneros, carnicería si matas a todos), menú, opciones gráficas, controles táctiles, mapa (M) y minimapa.
- **v13**: patio exterior con lluvia, capataz como jefe, torre de vigilancia con panel del portón, salida por el portón. Primer co-op.
- **v14**: grabadoras con voces reales, efecto VHS, diario de notas leídas.
- **v15**: efectos (chispas, vapor, partículas), materiales nuevos (`M15`), sombras de la luna.
- **v16**: personajes rehechos con mallas orgánicas y huesos (`person16`, sin cilindros); barra rápida de 3 casillas (1 llave + 2 herramientas); puerta del patio con cadenas, 3 candados (rojo, azul, dorado) y un mecanismo eléctrico; cortacadenas y llave inglesa (generador); cinemática del capataz llegando en camioneta y cerrando las rejas; ataques nuevos del jefe (golpe al piso, llama a cerdos de traje que te persiguen); sigilo: visión de 120°, oyen si corres, agacharse casi no hace ruido. Protocolo de red NETV 3.
- **v17**: retratos realistas y grotescos en relieve de los personajes cuando suena una grabación (`portraits_v17.js`).
- **v18** (esta): ver sección 4.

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

## 7. Pendiente
1. Grabaciones de Dante (8, 17, 18, N14, N16) y Julio (5, 15, 16, N11); Menz además firma N1, N5, N7, N8, N13. Los retratos ya están.
2. Créditos finales (reemplazar `CREDITS18`).
3. Subir `dist/game_standalone.html` como `index.html` al repo y `server/server.js` a Render.
