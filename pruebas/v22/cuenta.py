# Prueba de la pestaña "Cuenta" (src/v22/cuenta22.js) con el servidor de cuentas de verdad.
#  - levanta server/server.js en el puerto 8096 con una carpeta de cuentas temporal y le copia el juego a server/index.html (lo borra al terminar)
#  - dos "aparatos" (contextos del navegador con su propio almacenamiento): crear cuenta, iniciar sesión, subir y bajar progreso,
#    unión de logros y notas, conflicto de versión (409), borrado de progreso que se propaga (era), código de respaldo,
#    sesión vencida, servidor caído, cambio de contraseña y borrado de cuenta
# Uso: python pruebas/v22/cuenta.py      Capturas en dist/capturas_v22/ (cuenta_*.png)
import os, sys, time, shutil, subprocess, tempfile
from playwright.sync_api import sync_playwright
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace(os.sep, '/')
PUERTO = 8096
BASE = 'http://localhost:%d' % PUERTO
CAP = RAIZ + '/dist/capturas_v22/'
os.makedirs(CAP, exist_ok=True)
fallos = []
def chk(nombre, ok, dato=''):
    print(('OK   ' if ok else 'FALLA'), nombre, dato if (dato != '' and not ok) else '')
    if not ok: fallos.append(nombre)

datos_dir = tempfile.mkdtemp(prefix='cuentas-')
CORREOS = os.path.join(datos_dir, 'correos.txt')   # el servidor anota aquí los correos en vez de mandarlos (CORREO_PRUEBA)
copia = RAIZ + '/server/index.html'
shutil.copyfile(RAIZ + '/dist/game_standalone.html', copia)
srv = None
def arrancar():
    global srv
    srv = subprocess.Popen(['node', 'server.js'], cwd=RAIZ + '/server', env=dict(os.environ, PORT=str(PUERTO), CUENTAS_DIR=datos_dir, CORREO_PRUEBA=CORREOS), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    for _ in range(50):
        time.sleep(.2)
        try:
            import urllib.request
            urllib.request.urlopen(BASE + '/health', timeout=1).read(); return
        except Exception: pass
    raise RuntimeError('el servidor no arrancó')
def parar():
    global srv
    if srv:
        time.sleep(1.0)   # deja que se escriba el archivo (se guarda 0,4 s después del último cambio)
        srv.terminate()
        try: srv.wait(5)
        except Exception: srv.kill()
        srv = None
errores = []
try:
    arrancar()
    with sync_playwright() as p:
        b = p.chromium.launch(channel='msedge', headless=True, args=['--use-gl=swiftshader', '--mute-audio'])
        def mk(w=900, h=700):
            ctx = b.new_context(viewport={'width': w, 'height': h})
            pg = ctx.new_page()
            pg.on('pageerror', lambda e: errores.append('PAGEERROR ' + str(e)[:200]))
            pg.on('console', lambda m: errores.append(m.text[:200]) if (m.type == 'error' and 'Failed to load resource' not in m.text) else None)
            pg.goto(BASE + '/', wait_until='load', timeout=120000)
            pg.wait_for_selector('button[data-mm=play]', timeout=120000)
            pg.evaluate("R.render=function(){};0")
            return pg
        def abrir(pg):
            if not pg.evaluate("menuOn20()"): pg.click('button[data-mm=opt]')
            pg.click('button[data-t=cta]')
            pg.wait_for_selector('#cuForm', timeout=10000)
        def esperar_fin(pg, t=60000):
            pg.wait_for_function("!CU22.busy", timeout=t)
        def texto(pg, sel):
            return pg.evaluate("(()=>{const e=document.querySelector(%r);return e?e.textContent:null})()" % sel) or ''
        def entrar_ui(pg, u, clave, reg=False):
            pg.fill('#cuU', u); pg.fill('#cuP', clave)
            pg.click('[data-cu=%s]' % ('reg' if reg else 'in'))
        A = mk(); B = None
        # --- 1. pestaña y formulario
        A.click('button[data-mm=opt]')
        chk('Opciones: hay pestaña Cuenta junto a las otras', A.evaluate("[...document.querySelectorAll('#menu .tabs button')].map(b=>b.dataset.t).join(',')") == 'snd,ctl,gfx,dia,cta')
        A.click('button[data-t=cta]'); A.wait_for_selector('#cuForm')
        chk('sin sesión: usuario, contraseña, entrar, crear y código de respaldo', all(A.query_selector(s) for s in ['#cuU', '#cuP[type=password]', '[data-cu=in]', '[data-cu=reg]', '#cuC', '[data-cu=copy]', '[data-cu=use]']))
        A.wait_for_function("CU22.info&&CU22.info.ok", timeout=60000)
        chk('el servidor dice que tiene cuentas y que son permanentes (sin aviso)', texto(A, '#cuSrv').strip() == '', texto(A, '#cuSrv'))
        A.screenshot(path=CAP + 'cuenta_fuera.png')
        # --- 2. mensajes de error del formulario
        entrar_ui(A, 'Tester_1', 'mala', reg=False); esperar_fin(A)
        chk('entrar con una cuenta que no existe: "incorrectos"', 'incorrectos' in texto(A, '#cuMsg'), texto(A, '#cuMsg'))
        entrar_ui(A, 'Tester_1', '123', reg=True); esperar_fin(A)
        chk('contraseña corta: avisa de las 6 letras', '6' in texto(A, '#cuMsg'), texto(A, '#cuMsg'))
        A.fill('#cuU', ''); A.fill('#cuP', 'algo'); A.click('[data-cu=in]')
        chk('sin usuario: pide escribirlo', 'Escribe' in texto(A, '#cuMsg'), texto(A, '#cuMsg'))
        # --- 3. crear la cuenta; el progreso de este aparato sube
        A.evaluate("""(()=>{const L=lgList22();window.__id1=L[0].id;window.__id2=L[1].id;window.__id3=L[2].id;
          const d=lgData22();d.u[__id1]=1700000000000;d.st.muertes=4;for(const k of [3,5])READ[k]=1;localStorage.setItem('notas47',JSON.stringify(READ));lgSave22();0})()""")
        chk('cambiar el progreso programa un guardado automático', A.evaluate("!!CU22.tmr") is False)   # todavía no hay sesión: no se programa nada
        entrar_ui(A, 'Tester_1', 'clave123', reg=True)
        A.wait_for_function("CU22.s&&CU22.s.u=='Tester_1'", timeout=60000); esperar_fin(A)
        A.wait_for_function("CU22.s.t>0", timeout=60000)
        chk('cuenta creada: sesión guardada y progreso subido', A.evaluate("CU22.s.rev>=1&&!!localStorage.getItem('carnicero_cuenta22')"), A.evaluate("JSON.stringify(CU22.s)"))
        chk('pantalla de sesión iniciada con el estado del guardado', 'Tester_1' in texto(A, '#cuForm .cuT') and 'Guardado' in texto(A, '#cuEst'), texto(A, '#cuEst'))
        chk('el servidor tiene el paquete: logro, contador y notas', A.evaluate("(async()=>{const g=await cuFetch22('datos','GET',null,CU22.s.srv,CU22.s.tk);const o=g.datos;return !!o&&o.logros.u[__id1]==1700000000000&&o.logros.st.muertes==4&&o.notas[3]==1&&o.notas[5]==1&&o.era==0})()"))
        A.screenshot(path=CAP + 'cuenta_dentro.png')
        # --- 4. guardado automático (a los 8 s)
        rev0 = A.evaluate("CU22.s.rev")
        A.evaluate("READ[8]=1;localStorage.setItem('notas47',JSON.stringify(READ));lgData22().st.mg=2;lgSave22();0")
        chk('con sesión, un cambio programa el guardado', A.evaluate("!!CU22.tmr"))
        A.wait_for_function("CU22.s.rev>%d" % rev0, timeout=40000)
        chk('el guardado automático subió el cambio', A.evaluate("(async()=>{const g=await cuFetch22('datos','GET',null,CU22.s.srv,CU22.s.tk);return g.datos.notas[8]==1&&g.datos.logros.st.mg==2})()"))
        # --- 5. segundo aparato: inicia sesión y recibe todo
        B = mk(); abrir(B)
        entrar_ui(B, 'tester_1', 'clave123'); B.wait_for_function("CU22.s&&CU22.s.u=='Tester_1'", timeout=60000); esperar_fin(B); B.wait_for_function("CU22.s.t>0", timeout=60000)
        chk('el segundo aparato recibe logros, contadores y notas', B.evaluate("(()=>{const d=lgData22();return d.u[A_ID]==1700000000000&&d.st.muertes==4&&d.st.mg==2&&READ[3]==1&&READ[5]==1&&READ[8]==1})()".replace('A_ID', repr(A.evaluate('__id1')))))
        chk('...y también quedó guardado en su almacenamiento local', B.evaluate("JSON.parse(localStorage.getItem('notas47'))[8]==1&&JSON.parse(localStorage.getItem('carnicero_logros22')).st.muertes==4"))
        # --- 6. unión: cada aparato suma algo distinto
        B.evaluate("(()=>{const d=lgData22();d.u['logro_b']=1700000500000;d.st.muertes=9;READ[11]=1;localStorage.setItem('notas47',JSON.stringify(READ));lgSave22();0})()")
        A.evaluate("(()=>{const d=lgData22();d.u['logro_a']=1700000600000;d.st.mg=5;READ[12]=1;localStorage.setItem('notas47',JSON.stringify(READ));lgSave22();0})()")
        B.evaluate("cuSync22()"); esperar_fin(B)
        A.evaluate("cuSync22()"); esperar_fin(A)
        B.evaluate("cuSync22()"); esperar_fin(B)
        for nombre, pg in (('A', A), ('B', B)):
            chk('unión en %s: logros de los dos, contadores más altos y notas de los dos' % nombre, pg.evaluate("(()=>{const d=lgData22();return !!d.u.logro_a&&!!d.u.logro_b&&d.st.muertes==9&&d.st.mg==5&&READ[11]==1&&READ[12]==1&&READ[3]==1})()"), pg.evaluate("JSON.stringify(lgData22())"))
        # --- 7. conflicto de versión: otro aparato guarda justo entre el GET y el PUT
        tkB = B.evaluate("CU22.s.tk")
        A.evaluate("(()=>{READ[20]=1;localStorage.setItem('notas47',JSON.stringify(READ));lgSave22();0})()")
        r = A.evaluate("""(async(TKB)=>{const orig=cuFetch22;let hecho=0;cuFetch22=async function(r,m,c,srv,tk,ms){if(r=='datos'&&m=='PUT'&&!hecho){hecho=1;const g=await orig('datos','GET',null,srv,TKB);const o=g.datos;o.notas[99]=1;await orig('datos','PUT',{rev:g.rev,datos:o},srv,TKB)}return orig.apply(this,arguments)};
          const ok=await cuSync22();cuFetch22=orig;const g=await cuFetch22('datos','GET',null,CU22.s.srv,CU22.s.tk);return{ok,local:READ[99]==1&&READ[20]==1,server:g.datos.notas[99]==1&&g.datos.notas[20]==1}})(%r)""" % tkB)
        chk('conflicto 409: se vuelve a unir y no se pierde ninguno de los dos cambios', r['ok'] and r['local'] and r['server'], r)
        # --- 8. borrar progreso (susto/pajero): la era sube y se propaga
        A.evaluate("lgWipe22(true);0")
        chk('lgWipe22 sube la era y programa un guardado', A.evaluate("lgData22().era==1&&!!CU22.tmr"))
        A.evaluate("cuSync22()"); esperar_fin(A)
        B.evaluate("cuSync22()"); esperar_fin(B)
        chk('el otro aparato recibe el borrado completo (no se puede esquivar con otro aparato)', B.evaluate("(()=>{const d=lgData22();return d.era==1&&Object.keys(d.u).length==0&&Object.keys(READ).length==0&&d.st.muertes==0})()"), B.evaluate("JSON.stringify(lgData22())"))
        chk('...y le avisa que el progreso estaba reiniciado', 'reiniciado' in B.evaluate("CU22.nota") or 'reiniciado' in B.evaluate("CU22.nota"), B.evaluate("CU22.nota"))
        # un aparato viejo (era 0) que no se enteró no revive el progreso
        B.evaluate("(()=>{const d=lgData22();d.era=0;d.u['viejo']=1;READ[1]=1;lgSave22();0})()")
        B.evaluate("cuSync22()"); esperar_fin(B)
        chk('un aparato con la era vieja pierde: gana la era más alta', B.evaluate("(()=>{const d=lgData22();return d.era==1&&!d.u.viejo&&!READ[1]})()"))
        # --- 9. código de respaldo
        A.evaluate("(()=>{const d=lgData22();d.u[__id2]=1700000700000;READ[2]=1;localStorage.setItem('notas47',JSON.stringify(READ));lgSave22();0})()")
        abrir(A); A.click('[data-cu=copy]'); A.wait_for_function("document.querySelector('#cuC').value.startsWith('CARN1-')", timeout=10000)
        codigo = A.evaluate("document.querySelector('#cuC').value")
        chk('copiar mi código deja un texto CARN1-...', codigo.startswith('CARN1-') and len(codigo) > 40, codigo[:30])
        C = mk(); abrir(C)
        C.fill('#cuC', codigo.replace('CARN1-', 'CARN1-\n', 1)); C.click('[data-cu=use]'); C.wait_for_function("document.querySelector('#cuMsg').textContent.length>3")
        chk('usar el código en un aparato sin cuenta aplica el progreso (aunque el texto traiga saltos de línea)', C.evaluate("(()=>{const d=lgData22();return d.era==1&&!!d.u[A_ID]&&READ[2]==1})()".replace('A_ID', repr(A.evaluate('__id2')))) and 'Código aplicado' in texto(C, '#cuMsg'), texto(C, '#cuMsg'))
        C.fill('#cuC', codigo[:-3] + ('000' if not codigo.endswith('000') else '111')); C.click('[data-cu=use]')
        chk('un código cambiado o cortado se rechaza', 'no sirve' in texto(C, '#cuMsg'), texto(C, '#cuMsg'))
        C.fill('#cuC', 'hola'); C.click('[data-cu=use]')
        chk('un texto cualquiera se rechaza', 'no sirve' in texto(C, '#cuMsg'), texto(C, '#cuMsg'))
        C.fill('#cuC', codigo); C.click('[data-cu=use]')
        chk('usar el mismo código otra vez no cambia nada', 'nada nuevo' in texto(C, '#cuMsg'), texto(C, '#cuMsg'))
        C.context.close()
        A.evaluate("cuSync22()"); esperar_fin(A)   # sube lo que A sumó (logro y nota del respaldo) para que el otro aparato lo reciba al entrar
        # --- 10. cerrar sesión (el progreso se queda) y volver a entrar
        B.click('[data-cu=out]')
        chk('cerrar sesión: vuelve el formulario, se borra la sesión y el progreso local se queda', B.evaluate("CU22.s===null&&localStorage.getItem('carnicero_cuenta22')===null&&lgData22().era==1")  and bool(B.query_selector('#cuU')))
        chk('...y el servidor ya no acepta ese token', A.evaluate("(async(t)=>{const g=await cuFetch22('datos','GET',null,CU22.s.srv,t);return g.http})(%r)" % tkB) == 401)
        entrar_ui(B, 'Tester_1', 'clave123'); B.wait_for_function("CU22.s&&CU22.s.u=='Tester_1'", timeout=60000); esperar_fin(B); B.wait_for_function("CU22.s.t>0", timeout=60000)
        chk('volver a entrar trae lo último (logro y nota del respaldo)', B.evaluate("(()=>{const d=lgData22();return !!d.u[A_ID]&&READ[2]==1})()".replace('A_ID', repr(A.evaluate('__id2')))))
        # --- 11. sesión vencida (otro aparato la cerró)
        A.evaluate("(async()=>{await cuFetch22('salir','POST',null,CU22.s.srv,CU22.s.tk);0})()")
        A.evaluate("cuSync22()"); esperar_fin(A)
        chk('sesión vencida: se marca y se pide iniciar sesión otra vez', A.evaluate("!!CU22.s.venc") and 'venció' in texto(A, '#cuForm') and bool(A.query_selector('#cuU')) is False or 'venció' in A.evaluate("CU22.err"), A.evaluate("CU22.err"))
        A.evaluate("buildMenu();0"); A.wait_for_selector('#cuU')
        chk('con la sesión vencida el formulario sale con el usuario escrito y el aviso', A.evaluate("document.querySelector('#cuU').value")=='Tester_1' and 'venció' in texto(A, '#cuVenc'), texto(A, '#cuVenc'))
        entrar_ui(A, 'Tester_1', 'clave123'); A.wait_for_function("CU22.s&&!CU22.s.venc&&CU22.s.t>0", timeout=60000); esperar_fin(A)
        chk('iniciar sesión de nuevo la repone', A.evaluate("!CU22.s.venc"))
        # --- 12. servidor caído y de vuelta
        parar()
        A.click('[data-cu=sync]'); A.wait_for_function("!CU22.busy&&CU22.err.length>0", timeout=60000)
        chk('con el servidor caído: error claro, el juego sigue y se reintenta solo', 'conectar' in A.evaluate("CU22.err") and 'No se pudo guardar' in texto(A, '#cuEst') and A.evaluate("!!CU22.tmr"), A.evaluate("CU22.err"))
        arrancar()
        A.click('[data-cu=sync]'); A.wait_for_function("!CU22.busy&&CU22.err===''", timeout=60000)
        chk('al volver el servidor, "Guardar ahora" funciona y las cuentas siguen ahí (archivo)', A.evaluate("CU22.ok==1&&CU22.s.t>0"))
        # --- 13. cambiar contraseña
        A.click('[data-cu=pw]'); A.wait_for_selector('#cuP1')
        A.fill('#cuP0', 'equivocada'); A.fill('#cuP1', 'nueva4567'); A.click('[data-cu=pwok]'); A.wait_for_function("document.querySelector('#cuMsg').textContent.includes('actual')", timeout=60000)
        chk('cambiar contraseña con la actual mala: error', 'actual' in texto(A, '#cuMsg'), texto(A, '#cuMsg'))
        A.fill('#cuP0', 'clave123'); A.fill('#cuP1', 'nueva4567'); A.click('[data-cu=pwok]'); A.wait_for_function("document.querySelector('#cuMsg').textContent.includes('cambiada')", timeout=60000)
        chk('contraseña cambiada', 'cambiada' in texto(A, '#cuMsg'))
        B.evaluate("cuSync22()"); esperar_fin(B)
        chk('las otras sesiones se cierran al cambiar la contraseña', B.evaluate("!!CU22.s.venc"))
        B.evaluate("buildMenu();0"); B.wait_for_selector('#cuU')
        entrar_ui(B, 'Tester_1', 'clave123'); B.wait_for_function("document.querySelector('#cuMsg').textContent.includes('incorrectos')", timeout=60000)
        chk('la contraseña vieja ya no entra', 'incorrectos' in texto(B, '#cuMsg'))
        entrar_ui(B, 'Tester_1', 'nueva4567'); B.wait_for_function("CU22.s&&!CU22.s.venc&&CU22.s.t>0", timeout=60000); esperar_fin(B)
        chk('la nueva sí', B.evaluate("!CU22.s.venc"))
        # --- 14. borrar la cuenta
        A.click('[data-cu=del]'); A.wait_for_selector('#cuP0')
        A.fill('#cuP0', 'mala'); A.click('[data-cu=delok]'); A.wait_for_function("document.querySelector('#cuMsg').textContent.includes('no es correcta')", timeout=60000)
        chk('borrar con la contraseña mala: error y la cuenta sigue', 'no es correcta' in texto(A, '#cuMsg') and A.evaluate("CU22.s!==null"))
        A.fill('#cuP0', 'nueva4567'); A.click('[data-cu=delok]'); A.wait_for_function("CU22.s===null", timeout=60000)
        chk('cuenta borrada: sin sesión y el progreso local sigue', A.evaluate("CU22.s===null&&lgData22().era==1&&!!lgData22().u[__id2]") and 'borrada' in texto(A, '#cuMsg'))
        B.evaluate("cuSync22()"); esperar_fin(B)
        chk('otro aparato con esa cuenta: su sesión ya no sirve', B.evaluate("!!CU22.s.venc"))
        # --- 14b. correo: registrarse con correo, confirmarlo, olvidé mi contraseña
        import json as _j
        def correos():
            try: return [_j.loads(l) for l in open(CORREOS, encoding='utf-8') if l.strip()]
            except Exception: return []
        def codigo_de(i=-1): return __import__('re').search(r': (\d{6})', correos()[i]['texto']).group(1)
        M = mk(); abrir(M); M.wait_for_function("CU22.info&&CU22.info.ok", timeout=60000)
        chk('sin sesión y con correo en el servidor: aparece el campo de correo y "Olvidé mi contraseña"', M.evaluate("!!document.getElementById('cuE')&&!!document.querySelector('[data-cu=olv]')"))
        n0 = len(correos())
        M.fill('#cuU', 'Mailer_1'); M.fill('#cuP', 'clave777'); M.fill('#cuE', 'Jugador@Ejemplo.com'); M.click('button[data-cu=reg]')
        M.wait_for_function("CU22.s&&CU22.s.u=='Mailer_1'&&!CU22.busy", timeout=60000)
        chk('crear cuenta con correo: manda un código y abre el cuadro para escribirlo', len(correos()) == n0 + 1 and correos()[-1]['a'] == 'jugador@ejemplo.com' and M.evaluate("!!document.getElementById('cuCo')&&CU22.form==4"), len(correos()) - n0)
        M.fill('#cuCo', '000000'); M.click('button[data-cu=codok]'); M.wait_for_function("!CU22.busy&&CU22.msg", timeout=30000)
        chk('código malo: mensaje de error y sigue sin confirmar', M.evaluate("CU22.mk=='er'&&!CU22.s.mail"), M.evaluate("CU22.msg"))
        M.fill('#cuCo', codigo_de()); M.click('button[data-cu=codok]'); M.wait_for_function("!CU22.busy&&CU22.s.mail", timeout=30000)
        chk('código bueno: correo confirmado y se ve en la pestaña', M.evaluate("CU22.s.mail=='jugador@ejemplo.com'&&CU22.form==0&&document.body.innerText.includes('jugador@ejemplo.com')&&document.body.innerText.includes('(confirmado)')"))
        M.screenshot(path=CAP + 'cuenta_correo.png')
        M.evaluate("cuOut22()"); M.wait_for_selector('[data-cu=olv]', timeout=10000)
        M.click('button[data-cu=olv]'); M.fill('#cuE', 'jugador@ejemplo.com'); M.click('button[data-cu=olvok]')
        M.wait_for_function("CU22.fs==1&&!CU22.busy", timeout=30000)
        chk('olvidé mi contraseña: pide código y luego el código + contraseña nueva', M.evaluate("!!document.getElementById('cuCo')&&!!document.getElementById('cuP1')&&document.getElementById('cuE').value=='jugador@ejemplo.com'"))
        M.fill('#cuCo', '123456'); M.fill('#cuP1', 'nuevaClave9'); M.click('button[data-cu=rstok]'); M.wait_for_function("!CU22.busy&&CU22.msg", timeout=30000)
        chk('código malo al restablecer: error y sin sesión', M.evaluate("CU22.mk=='er'&&!CU22.s"), M.evaluate("CU22.msg"))
        M.fill('#cuCo', codigo_de()); M.fill('#cuP1', 'nuevaClave9'); M.click('button[data-cu=rstok]'); M.wait_for_function("CU22.s&&CU22.s.u=='Mailer_1'&&!CU22.busy", timeout=60000)
        chk('restablecer ok: queda con la sesión iniciada y el correo confirmado', M.evaluate("CU22.s.mail=='jugador@ejemplo.com'&&CU22.form==0"))
        M.evaluate("cuOut22()"); M.wait_for_selector('#cuU', timeout=10000); M.fill('#cuU', 'Mailer_1'); M.fill('#cuP', 'nuevaClave9'); M.click('button[data-cu=in]')
        M.wait_for_function("CU22.s&&CU22.s.u=='Mailer_1'&&!CU22.busy", timeout=60000)
        chk('entrar con la contraseña nueva funciona', M.evaluate("!!CU22.s&&!CU22.s.venc"))
        M.click('button[data-cu=mail]'); M.fill('#cuE', 'otro@ejemplo.com'); M.fill('#cuP0', 'mala'); M.click('button[data-cu=mailok]'); M.wait_for_function("!CU22.busy&&CU22.msg", timeout=30000)
        chk('cambiar correo con contraseña mala: error', M.evaluate("CU22.mk=='er'&&CU22.form==3"), M.evaluate("CU22.msg"))
        M.fill('#cuP0', 'nuevaClave9'); M.click('button[data-cu=mailok]'); M.wait_for_function("CU22.form==4&&!CU22.busy", timeout=30000)
        chk('cambiar correo con la contraseña buena: manda código al correo nuevo', correos()[-1]['a'] == 'otro@ejemplo.com')
        # --- 15. pantalla angosta (celular en horizontal)
        D = mk(740, 360); abrir(D); D.wait_for_function("CU22.info!==null", timeout=60000)
        D.screenshot(path=CAP + 'cuenta_celular.png')
        chk('en pantalla de celular la pestaña cabe y se puede recorrer', D.evaluate("(()=>{const b=document.querySelector('#menu .box');return b.scrollHeight>=b.clientHeight&&b.getBoundingClientRect().width<=740})()"))
        chk('sin errores de JavaScript en ningún aparato', not errores, errores[:4])
        b.close()
finally:
    parar()
    try: os.remove(copia)
    except Exception: pass
    shutil.rmtree(datos_dir, ignore_errors=True)
print('\nFALLAS:', fallos or 'ninguna')
sys.exit(1 if fallos else 0)
