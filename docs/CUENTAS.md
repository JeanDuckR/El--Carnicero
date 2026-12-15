# Cuentas de El Carnicero

## Para jugar

- Ve a **Opciones → pestaña "👤 Cuenta"** (desde el menú principal, o con Esc dentro del juego).
- **Crear cuenta**: escribe un usuario (de 3 a 20 letras, números, punto, guion o guion bajo, sin espacios ni tildes) y una contraseña (de 6 a 64 caracteres) y toca "Crear cuenta". Desde ese momento tu progreso se sube solo.
- **Qué se guarda**: tus logros (con sus contadores: muertes, minijuegos, armas compradas) y las notas que has leído. No se guardan los ajustes de sonido o gráficos ni lo que tienes dentro de una partida (monedas, armas, vida).
- **Cuándo se guarda**: unos segundos después de cada cambio, al abrir el juego, al volver a la pestaña después de un rato y cuando tocas "Guardar ahora". Hace falta internet; si no hay, el juego sigue normal y lo intenta otra vez solo.
- **Otro aparato**: inicia sesión con el mismo usuario y se juntan los dos progresos. Se queda el logro más antiguo, los contadores más altos y las notas de los dos.
- **Cuando se borra el progreso** (el susto del cuadro del gerente o terminar el modo pajero), ese borrado también llega a tus otros aparatos. No se puede esquivar entrando desde uno que no se enteró.
- **Correo (opcional)**: al crear la cuenta puedes poner un correo (o ponerlo después en la pestaña). Te llega un código de 6 números que vale 15 minutos; al escribirlo queda confirmado. Con el correo confirmado, "Olvidé mi contraseña" te manda otro código y puedes crear una contraseña nueva (se cierran las otras sesiones; el progreso no se toca). Sin correo confirmado no hay forma de recuperar la contraseña (tu progreso sigue en el aparato donde jugabas, y el código de respaldo lo guarda). Un correo solo puede estar en una cuenta.
- **El servidor gratis se duerme**: la primera vez después de un rato sin uso puede tardar hasta un minuto en contestar. El juego espera.

## Código de respaldo

Es un texto que empieza con `CARN1-` y lleva tu progreso. No necesita internet ni cuenta.

- "Copiar mi código" lo escribe en la caja y lo copia.
- En otro aparato, pégalo en la caja y toca "Usar código": se suma a lo que ya tengas (igual que al iniciar sesión).
- Si el texto está incompleto o cambiado, el juego lo rechaza.

## Para dejar las cuentas permanentes (Render + Upstash)

El servidor de En línea corre en Render gratis, y ahí **el disco se borra cada vez que el servicio se reinicia o se vuelve a publicar**. Por eso, mientras no se haga lo de abajo, las cuentas se pueden perder (el juego lo avisa con una línea naranja en la pestaña Cuenta y recomienda guardar el código de respaldo).

Para que no se pierdan hace falta una base de datos gratis en Upstash:

1. Crea una cuenta en upstash.com (plan gratis).
2. Crea una base de datos **Redis** (cualquier nombre; una región cercana; plan "Free").
3. En la página de esa base busca la sección **REST API** (o "Connect") y copia dos datos: la **URL** y el **Token** (los nombres exactos pueden cambiar un poco, pero son esos dos).
4. En Render abre tu servicio `el-carnicero` → **Environment** → agrega dos variables con estos nombres exactos:
   - `UPSTASH_REDIS_REST_URL` = la URL
   - `UPSTASH_REDIS_REST_TOKEN` = el token
5. Guarda. Render reinicia el servicio solo.
6. Revisa abriendo `https://el-carnicero-1.onrender.com/api/cuenta/estado`: debe decir `"almacen":"upstash"` y `"duradero":true`. Entonces la pestaña Cuenta deja de mostrar el aviso naranja.

El token es como una contraseña: va solo en Render, nunca en el código ni en GitHub.

Las cuentas que se hayan creado antes de este paso (en el disco temporal) no pasan solas a Upstash: cada jugador vuelve a crear su cuenta (o inicia sesión si todavía existe) y su progreso se sube desde su aparato.

## Cuándo funciona

El servidor nuevo (`server/cuentas.js`) y el juego nuevo (pestaña Cuenta) tienen que estar subidos. El servidor se actualiza solo cuando se sube el código a `main`. Mientras Render tenga la versión vieja, la pestaña dirá "Este servidor todavía no tiene cuentas: falta actualizarlo" (el código de respaldo funciona igual).

En un PC propio (servidor local con `node server.js`) las cuentas se guardan en `server/data/cuentas.json` y ahí sí son permanentes.

## Para quien programa

- Servidor: `server/cuentas.js`, rutas `/api/cuenta/*` (`estado`, `registro`, `entrar`, `datos` GET y PUT con `rev`, `clave`, `salir`, `borrar`). Contraseñas con scrypt y sal propia, sesiones de 90 días (solo se guarda el hash del secreto), límite de intentos (8 fallos por cuenta y 25 por IP cada 10 minutos, 6 cuentas nuevas por IP por hora), máximo 60 000 caracteres de progreso por cuenta. El servidor **no entiende el progreso**: guarda el paquete y un número `rev`; si alguien guarda con un `rev` viejo responde 409 con lo que hay.
- Almacén: Upstash (REST, sin dependencias nuevas) si existen las dos variables; si no, un archivo JSON (`CUENTAS_DIR` cambia la carpeta). `/api/cuenta/estado` dice cuál usa y si es permanente.
- Juego: `src/v22/cuenta22.js`. El paquete es `{v:1, era, t, logros:{u, st, pj, tg, pjOn}, notas}`. Unión en `cuMerge22`: gana la `era` más alta entera y con la misma `era` se suma todo. `lgWipe22` sube la `era`. Un paquete con `v` mayor que 1 (de un juego más nuevo) nunca se pisa: el juego viejo pide actualizar. Para guardar algo nuevo en la cuenta, hay que agregarlo a `cuNorm22`, `cuBlob22`, `cuMerge22` y `cuApply22` (y subir `v` si el cambio no es compatible).
- Pruebas: `node pruebas/v22/cuentas_servidor.js` (solo el servidor) y `python pruebas/v22/cuenta.py` (juego + servidor reales).

## Activar el correo en el servidor (Resend)

Sin esto la pestaña funciona igual, pero no muestra los campos de correo (el servidor avisa en `/api/cuenta/estado` con `correo:false`).

1. Crea una cuenta gratis en https://resend.com y genera una API key (Sending access).
2. En Render, en el servicio del juego, pestaña Environment, agrega `RESEND_API_KEY` con esa clave y, cuando tengas un dominio verificado en Resend, `MAIL_FROM` (por ejemplo `El Carnicero <no-responder@tudominio.com>`). Sin `MAIL_FROM` se usa `onboarding@resend.dev`, que Resend solo deja enviar al correo con el que te registraste: sirve para probar, no para jugadores.
3. La clave va solo en Render, nunca en el código ni en GitHub.

Notas para desarrollo: rutas nuevas `correo` (con sesión: `{p, e}` manda el código), `correo/confirmar` (`{c}`), `olvide` (`{e}`, responde siempre igual para no revelar qué correos existen) y `restablecer` (`{e, c, nueva}`, deja la sesión iniciada). Los códigos se guardan con hash, vencen a los 15 minutos y se anulan tras 5 intentos. Para probar sin enviar nada: `CORREO_PRUEBA=<archivo>` anota cada correo en ese archivo (no funciona en Render).
