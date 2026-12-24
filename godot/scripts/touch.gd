extends CanvasLayer
## Controles de celular. Con un dedo se camina (joystick: empujándolo poco se va más lento; a fondo corre) y arrastrando el otro se mira.
## Hay dos diseños (Ajustes > Controles) y en los dos se puede mover y agrandar cada botón (toques.gd y acomoda.gd):
##  - cómodo: fijos solo hay cuatro, ATACAR, BLOQUEAR, SALTAR y pausa. Los otros dos salen cuando sirven de algo:
##    el de usar dice qué hace (LEER, TOMAR, ABRIR...) y ARMA aparece al tener más de una.
##    Lo que se usa poco está en el mismo botón, manteniéndolo apretado; el dibujo chico de la esquina lo recuerda:
##      usar -> comer  ·  SALTAR -> agacharse  ·  ARMA -> elegir de la lista  ·  una cosa que llevas -> soltarla
##    La linterna está en la pausa.
##  - clásico: un botón para cada cosa, siempre a la vista; el que ahora no sirve se apaga.
## Las misiones se despliegan tocando su título.
## Solo se crea en celular, o en PC con  -- --tactil  (el mouse hace de dedo).

const SENS := 0.0031          # giro por píxel arrastrado
const MANTENER := 0.36        # segundos para que un toque pase a ser "mantener"
const CASA := 64.0            # lado de cada arma en la lista
const COLS := 6
const APRENDIDO := 6          # después de usarlo tantas veces, el botón ya no necesita el nombre (en el diseño clásico se ve siempre)
const ALCANZA := 1.12         # el dedo le acierta un poco por fuera del dibujo
const NO_APUNTAN := ["joy", "misiones", "arma", "pausa"]      # en los demás, con el dedo puesto también se gira la vista

var main: Node
var pad: Control
var sitios: Dictionary = {}      # botón -> [centro, radio], del diseño puesto y de esta pantalla
var clasico: bool = false
var corre_on: bool = false       # CORRER, del diseño clásico: vale hasta soltar el joystick
var fingers: Dictionary = {}     # dedo -> "joy" | "mirar" | "misiones" | "cosa0".. | nombre del botón
var espera: Dictionary = {}      # dedo -> {t, at, hecho}: los que pueden pasar a ser "mantener"
var joy_at: Vector2 = Vector2.ZERO
var joy_v: Vector2 = Vector2.ZERO
var crouch_on: bool:
	get:
		return main.player.agacha
var was_playing: bool = false
var lista: Array = []            # armas para elegir, mientras se mantiene ARMA
var elegida: int = -1
var usos: Dictionary = {}
var aros: Array = []             # segundos que faltan para cada golpe que viene
var alerta: float = 0.0
var placa: StyleBox
var borde: float = 0.0           # la cámara de adelante o las esquinas redondas: nada queda debajo
var b_close: Button
var b_pause: HBoxContainer
var b_resume: Button
var b_luz: Button
var b_give: Button
var b_menu: Button

func setup(m: Node) -> void:
	main = m
	layer = 7
	process_mode = Node.PROCESS_MODE_ALWAYS
	pad = Control.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.draw.connect(_draw_pad)
	add_child(pad)
	placa = Ui.caja("placa_chica", Vector2(14, 14))
	b_close = _button(self, "CERRAR", "hecho", func(): main.hud.close_note())
	b_pause = HBoxContainer.new()
	b_pause.alignment = BoxContainer.ALIGNMENT_CENTER
	b_pause.add_theme_constant_override("separation", 16)
	add_child(b_pause)
	b_resume = _button(b_pause, "SEGUIR", "jugar", func(): main.hud.toggle_pause())
	b_luz = _button(b_pause, "LINTERNA", "linterna", func(): main.player.linterna())
	_button(b_pause, "LOGROS", "trofeo", func(): main.menus.achievements())
	_button(b_pause, "AJUSTES", "engrane", func(): main.menus.ajustes())
	b_menu = _button(b_pause, "MENÚ", "casa", func(): main.menus.al_menu())
	b_give = _button(b_pause, "RENDIRSE", "craneo", func():
		main.hud.toggle_pause()
		main.endless.give_up())
	for b in b_pause.get_children():
		b.custom_minimum_size.x = 214.0 if b == b_luz else 158.0
	get_viewport().size_changed.connect(_mide_borde)
	_mide_borde.call_deferred()

func _button(parent: Node, t: String, ico: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.icon = Ui.icono(ico)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(190, 58)
	b.size = b.custom_minimum_size
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(f)
	b.visible = false
	parent.add_child(b)
	return b

func playing() -> bool:
	return main.jugando()

func screen() -> Vector2:
	return get_viewport().get_visible_rect().size

# el mismo margen a los dos lados, para que la mira siga en el centro
func _mide_borde() -> void:
	borde = 0.0
	if OS.has_feature("mobile"):
		var w: Vector2 = Vector2(get_window().size)
		var libre: Rect2 = Rect2(DisplayServer.get_display_safe_area())
		if w.x > 0.0 and libre.size.x > w.x * 0.5:
			borde = clampf(maxf(libre.position.x, w.x - libre.end.x), 0.0, w.x * 0.08) * screen().x / w.x
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--borde="):
			borde = float(a.substr(8))
	main.hud.juego.offset_left = borde
	main.hud.juego.offset_right = -borde
	acomoda()

## Calcula dónde va cada botón: al cambiar la pantalla, al elegir el otro diseño y al moverlos.
func acomoda() -> void:
	clasico = Ajustes.v.diseno == "clasico"
	var s: Vector2 = screen()
	sitios.clear()
	for k in Toques.DISENOS[Ajustes.v.diseno]:
		sitios[k] = Toques.donde(Ajustes.v.diseno, k, s, borde)
	var izq: float = borde + 20.0            # los mensajes van abajo, en el hueco que quede entre los dedos
	var der: float = borde + 20.0
	for k in sitios:
		var c: Vector2 = sitios[k][0]
		var r: float = sitios[k][1]
		if c.y + r > s.y - 100.0:
			if c.x < s.x / 2.0:
				izq = maxf(izq, c.x + r + 10.0)
			else:
				der = maxf(der, s.x - c.x + r + 10.0)
	if s.x - izq - der < 320.0:              # los pusieron en el medio: el mensaje queda encima
		izq = s.x / 2.0 - 160.0
		der = izq
	main.hud.msg_pila.offset_left = izq - borde
	main.hud.msg_pila.offset_right = borde - der

## "la derecha" y "la izquierda" de los textos, al revés si el joystick está del otro lado.
func al_lado(t: String) -> String:
	return Toques.al_lado(t, sitios.joy[0].x > screen().x / 2.0)

## Qué hay cerca: [algo que usar, algo que comer]
func _cerca() -> Array:
	return [false, false] if main.endless.on else [not main.cur_tip.is_empty(), main.cur_food != null]

## Botones que se ven ahora: nombre -> [texto, centro, radio, sirve de algo ahora]
func buttons() -> Dictionary:
	var out: Dictionary = {}
	var ed: Node = main.endless
	var hay: Array = _cerca()
	for k in sitios:
		var t: String = Toques.DISENOS[Ajustes.v.diseno][k][0]
		var sirve: bool = true
		match k:
			"joy":
				continue
			"usar":
				if ed.on:
					sirve = ed.state == "rest"
					t = "ARMERÍA" if ed.armory_open() else "TIENDA"
				elif hay[0]:          # el primer verbo del aviso: "[E] Leer nota: ..." -> LEER
					t = String(main.cur_tip.get("t", "")).trim_prefix("[E] ").get_slice(" ", 0).to_upper()
				elif hay[1] and not clasico:
					t = "COMER"
				else:
					sirve = false
			"arma":
				sirve = main.player.owned.size() > 1
			"comer", "soltar":
				if ed.on:
					continue
				sirve = hay[1] if k == "comer" else not main.hud.cinto.cosas.is_empty()
			"saltar", "agachar":
				if crouch_on and (k == "agachar" or not clasico):
					t = "PARARSE"
		if sirve or clasico:
			out[k] = [t, sitios[k][0], sitios[k][1], sirve]
	return out

# ---------------------------------------------------------------- dedos
func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			if playing():
				_down(ev.index, ev.position)
		else:
			_up(ev.index)
	elif ev is InputEventScreenDrag and fingers.has(ev.index):
		_drag(ev.index, ev.position, ev.relative)

func _down(i: int, at: Vector2) -> void:
	var bs: Dictionary = buttons()
	var cual: String = ""
	var menos: float = ALCANZA
	for k in bs:                        # si dos se tocan, el que esté más centrado bajo el dedo
		var lejos: float = at.distance_to(bs[k][1]) / float(bs[k][2])
		if lejos <= menos:
			menos = lejos
			cual = k
	if cual != "":
		fingers[i] = cual
		usos[cual] = int(usos.get(cual, 0)) + 1
		_press(cual, i, at)
		return
	var cosa: int = _cosa_en(at)
	if cosa >= 0:
		fingers[i] = "cosa%d" % cosa
		espera[i] = {"t": 0.0, "at": at, "hecho": false}
	elif main.hud.toca_misiones(at):
		fingers[i] = "misiones"
		main.hud.mis_folded = not main.hud.mis_folded
	else:
		_libre(i, at)

## Un dedo que no tocó ningún botón: camina o mira, según de qué lado esté.
func _libre(i: int, at: Vector2) -> void:
	if _es_joy(at) and not fingers.values().has("joy"):
		fingers[i] = "joy"
		joy_at = sitios.joy[0] if Ajustes.v.joystick == "fijo" else at
		_joy(at)
	else:
		fingers[i] = "mirar"

## ¿Ese toque agarra el joystick? Suelto aparece donde se ponga el dedo, en su lado; fijo hay que tocarlo a él.
func _es_joy(at: Vector2) -> bool:
	var j: Array = sitios.joy
	var x: float = screen().x
	if Ajustes.v.joystick == "fijo":
		return at.distance_to(j[0]) < j[1] * 1.5
	return at.x < x * 0.45 if j[0].x <= x / 2.0 else at.x > x * 0.55

func _drag(i: int, at: Vector2, rel: Vector2) -> void:
	var role: String = fingers[i]
	var h: Dictionary = espera.get(i, {})
	if role == "joy":
		_joy(at)
	elif role == "arma":
		if not lista.is_empty():
			elegida = _arma_en(at)
	elif not role in NO_APUNTAN and not role.begins_with("cosa"):
		var p = main.player
		var gs: float = SENS * Ajustes.parte("dedo")
		p.gira(rel.x * gs, rel.y * gs)
		if not h.is_empty() and at.distance_to(h.at) > 34.0:      # está mirando, no manteniendo
			h.t = -99.0
	elif role.begins_with("cosa") and not h.is_empty() and not h.hecho and at.distance_to(h.at) > 26.0:
		espera.erase(i)                 # empezó sobre una cosa, pero era para caminar
		_libre(i, h.at)
		if fingers[i] == "joy":
			_joy(at)

func _press(k: String, i: int, at: Vector2) -> void:
	var p = main.player
	match k:
		"atacar":
			p.attack()
		"bloquear":
			p.guard(true)
		"usar":
			var hay: Array = _cerca()
			if main.endless.on:
				if main.endless.state == "rest":
					release_all()
				main.endless.open_shop()
			elif clasico:
				main._interact()
			elif hay[0] and hay[1]:
				espera[i] = {"t": 0.0, "at": at, "hecho": false}
			elif hay[1]:
				main._eat()
			else:
				main._interact()
		"comer":
			main._eat()
		"soltar":
			main.story.drop()
		"luz":
			p.linterna()
		"correr":
			corre_on = not corre_on
			if corre_on:
				_agacha(false)
			_anda()
		"agachar":
			_agacha(not crouch_on)
		"saltar":
			if crouch_on:
				_agacha(false)
			elif clasico:
				p.salta()
			else:
				espera[i] = {"t": 0.0, "at": at, "hecho": false}
		"arma":
			espera[i] = {"t": 0.0, "at": at, "hecho": false}
		"pausa":
			release_all()
			main.hud.toggle_pause()

func _up(i: int) -> void:
	if not fingers.has(i):
		return
	var role: String = fingers[i]
	var h: Dictionary = espera.get(i, {})
	var toque: bool = not h.is_empty() and not h.hecho
	fingers.erase(i)
	espera.erase(i)
	var p = main.player
	match role:
		"joy":
			joy_v = Vector2.ZERO
			corre_on = false
			_anda()
		"bloquear":
			p.guard(false)
		"usar":
			if toque:
				main._interact()
		"saltar":
			if toque:
				p.salta()
		"arma":
			if toque:
				p.cycle_weapon(1)
			elif elegida >= 0:
				p.set_weapon(lista[elegida])
			lista = []
			elegida = -1

# el dedo lleva un rato quieto en el botón: hace lo segundo
func _mantiene(delta: float) -> void:
	for i in espera.keys():
		var h: Dictionary = espera[i]
		if h.hecho:
			continue
		h.t += delta
		if h.t < MANTENER:
			continue
		h.hecho = true
		var role: String = fingers[i]
		match role:
			"usar":
				main._eat()
			"saltar":
				_agacha(true)
			"arma":
				lista = main.player.ARMAS.filter(func(k): return main.player.owned.has(k))
			_:
				main.story.drop(int(role.trim_prefix("cosa")))

func _agacha(si: bool) -> void:
	main.player.agacha = si
	if si:
		corre_on = false

func _joy(at: Vector2) -> void:
	joy_v = ((at - joy_at) / float(sitios.joy[1])).limit_length(1.0)
	_anda()

# a partir del 60 % del recorrido ya se camina a paso normal; en el borde se corre
func _anda() -> void:
	var l: float = joy_v.length()
	var k: float = clampf((l - 0.12) / 0.48, 0.0, 1.0)
	main.player.palanca = joy_v / l * k if k > 0.0 else Vector2.ZERO
	main.player.palanca_corre = corre()

func corre() -> bool:
	return joy_v.length() > 0.95 or (corre_on and joy_v != Vector2.ZERO)

func release_all() -> void:
	fingers.clear()
	espera.clear()
	lista = []
	elegida = -1
	aros.clear()
	joy_v = Vector2.ZERO
	corre_on = false
	_anda()
	main.player.guard(false)

# las cosas que llevas (llave, herramientas) se tocan en su dibujo de la esquina
func _cosa_en(at: Vector2) -> int:
	if main.endless.on:
		return -1
	var c = main.hud.cinto
	for i in range(c.cosas.size()):
		if Rect2(c.global_position + Vector2(c.PASO * i, 0), c.CASA).grow(5.0).has_point(at):
			return i
	return -1

# ---------------------------------------------------------------- lista de armas
func _cuadro_lista() -> Rect2:
	var a: Array = buttons().get("arma", ["", Vector2.ZERO, 0.0])
	var cols: int = mini(COLS, lista.size())
	var filas: int = int(ceil(lista.size() / float(COLS)))
	var t := Vector2(cols, filas) * CASA
	var y: float = a[1].y - float(a[2]) - 34.0 - t.y
	if y < 44.0:                        # movieron el botón muy arriba: la lista sale por debajo
		y = minf(a[1].y + float(a[2]) + 48.0, screen().y - t.y - 14.0)
	return Rect2(Vector2(clampf(a[1].x - t.x / 2.0, 12.0, screen().x - t.x - 12.0), y), t)

func _arma_en(at: Vector2) -> int:
	var r: Rect2 = _cuadro_lista()
	if not r.grow(10.0).has_point(at):
		return -1
	var q: Vector2 = ((at - r.position) / CASA).floor()
	var i: int = clampi(int(q.x), 0, COLS - 1) + COLS * clampi(int(q.y), 0, 9)
	return i if i < lista.size() else -1

# ---------------------------------------------------------------- por cuadro
## Viene un golpe en seg segundos: un aro se cierra sobre BLOQUEAR y lo toca justo cuando llega. Con 0 solo se enciende.
func aviso(seg: float) -> void:
	alerta = 0.3
	if seg > 0.0 and aros.size() < 4:
		aros.append(seg)

func _process(delta: float) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE and not Mando.activo:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var now: bool = playing()
	if now:
		if fingers.values().has("atacar"):
			main.player.attack()
		_mantiene(delta)
		alerta = maxf(0.0, alerta - delta)
		for i in range(aros.size()):
			aros[i] -= delta
		aros = aros.filter(func(t): return t > -0.08)
	elif was_playing or not fingers.is_empty():
		release_all()
	was_playing = now
	pad.visible = now and not Mando.activo             # con un mando conectado los botones no hacen falta
	pad.modulate.a = Ajustes.parte("opacidad")
	main.hud.avisos.visible = lista.is_empty()
	if now:
		pad.queue_redraw()
		_marca_cosa()
	_overlays()

func _marca_cosa() -> void:
	var c = main.hud.cinto
	var cual: int = -1
	var k: float = 0.0
	for i in espera:
		if String(fingers[i]).begins_with("cosa") and not espera[i].hecho:
			cual = int(String(fingers[i]).trim_prefix("cosa"))
			k = espera[i].t / MANTENER
	c.suelta(cual, k)

# nota, pausa y final: botones de verdad en lugar de las teclas
func _overlays() -> void:
	var s: Vector2 = screen()
	var hud: Node = main.hud
	var free: bool = not main.menus.is_open()
	b_close.visible = hud.note_open and free
	b_close.position = s - Vector2(210 + borde, 78)
	var paused_now: bool = hud.paused_menu and free
	b_pause.visible = paused_now
	for b in b_pause.get_children():
		b.visible = paused_now and (b != b_give or (main.endless.on and main.coop == null)) and (b != b_menu or not main.endless.on or main.coop != null) and (b != b_luz or not clasico)
	b_luz.text = "LINTERNA: " + ("SÍ" if main.player.flash.visible else "NO")
	b_pause.position = Vector2(0, s.y - 78.0)
	b_pause.size = Vector2(s.x, 56)
	if hud.note_open:
		Ui.encoge(hud.note_panel)
	if main.menus.is_open() and main.menus.kind != "acomoda" and main.menus.box != null and main.menus.box.get_child_count() > 0:
		Ui.encoge(main.menus.box.get_child(0).get_child(0))

# ---------------------------------------------------------------- dibujo
func _icono(k: String, hay: Array) -> String:
	match k:
		"atacar":
			return main.player.weapon
		"bloquear":
			return "escudo"
		"saltar":
			return "agachar" if crouch_on and not clasico else "salto"
		"arma":
			return "cambiar"
		"luz":
			return "linterna"
		"correr":
			return "bota"
		"agachar", "comer", "soltar":
			return k
		"usar":
			if main.endless.on:
				return "escudo" if main.endless.armory_open() else "carrito"
			return "mano" if hay[0] or clasico else "comer"
	return "pausa"

# lo que hace el botón al mantenerlo ("" si nada)
func _segundo(k: String, hay: Array) -> String:
	if k == "arma" and main.player.owned.size() > 2:
		return "lista"
	if clasico:
		return ""
	if k == "usar" and hay[0] and hay[1]:
		return "comer"
	return "agachar" if k == "saltar" and not crouch_on else ""

func _chapa(at: Vector2, r: float) -> void:
	pad.draw_circle(at, r, Color(0.05, 0.03, 0.03, 0.88))
	pad.draw_arc(at, r, 0.0, TAU, 28, Color(0.70, 0.58, 0.48, 0.8), 2.0, true)

const LADO := {"atacar": 1.62, "pausa": 1.02}      # tamaño del dibujo respecto del radio, si no es el de siempre

func _draw_pad() -> void:
	if sitios.is_empty():          # el primer cuadro, antes de medir la pantalla
		return
	var p = main.player
	var f: Font = Ui.letra("fuerte")
	var ft: Font = Ui.letra("titulo")
	var hay: Array = _cerca()
	var bs: Dictionary = buttons()
	var tapa: float = 0.28 if not lista.is_empty() else 1.0         # eligiendo arma, lo demás se apaga
	for k in bs:
		var at: Vector2 = bs[k][1]
		var r: float = bs[k][2]
		var sirve: bool = bs[k][3]
		var a: float = (1.0 if k == "arma" else tapa) * (1.0 if sirve else 0.42)
		var lit: bool = fingers.values().has(k) or (crouch_on and k == ("agachar" if clasico else "saltar")) or (k == "correr" and corre_on)
		var hint: bool = (sirve and (k == "usar" or k == "comer")) or (k == "bloquear" and alerta > 0.0) or (k == "luz" and p.flash.visible)
		var t: String = bs[k][0]
		var nombre: float = 1.0 if clasico or k == "usar" or t == "PARARSE" else clampf((APRENDIDO + 2.0 - float(usos.get(k, 0))) / 2.0, 0.0, 1.0)
		Toques.pinta(pad, at, r, _icono(k, hay), t, nombre, a, lit, hint, LADO.get(k, 1.18))
		var dos: String = _segundo(k, hay)
		if dos != "":
			var q: Vector2 = at + Vector2(-r, -r) * 0.72
			_chapa(q, 14.0)
			pad.draw_texture_rect(Ui.icono(dos), Rect2(q - Vector2(10, 10), Vector2(20, 20)), false, Color(1, 1, 1, 0.95 * a))
		if k == "atacar":
			var cd: float = maxf(0.05, float(main.W.pw[p.weapon].cd) / 60.0)
			if p.atk_cd > 0.0:              # el arma se está recuperando
				pad.draw_arc(at, r + 5.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - clampf(p.atk_cd / cd, 0.0, 1.0)), 40, Color(1.0, 0.62, 0.30, 0.8 * a), 3.0, true)
			if main.W.pw[p.weapon].has("gun"):
				var n: int = int(p.ammo[p.weapon])
				var q: Vector2 = at + Vector2(r * 0.62, -r * 0.66)
				_chapa(q, 21.0)
				pad.draw_string(ft, q + Vector2(-22, 7), str(n), HORIZONTAL_ALIGNMENT_CENTER, 44.0, 20, Ui.ORO if n > 0 else Ui.ROJO)
		elif k == "bloquear":
			_draw_guardia(at, r, a, f)
	_draw_mantiene()
	if not lista.is_empty():
		_draw_lista(f, ft)
	_draw_joy()

# cuánto frena el arma que llevas, y los aros que se cierran cuando viene un golpe
func _draw_guardia(at: Vector2, r: float, a: float, f: Font) -> void:
	var q: Vector2 = at + Vector2(-r, -r) * 0.68
	_chapa(q, 19.0)
	pad.draw_string(f, q + Vector2(-20, 5), "%d%%" % int(round(main.player.block_of(main.player.weapon) * 100.0)), HORIZONTAL_ALIGNMENT_CENTER, 40.0, 14, Color(Ui.HUESO, a))
	for t in aros:
		if t > 0.0:
			var k: float = t / 0.3
			pad.draw_arc(at, r + 58.0 * k, 0.0, TAU, 48, Color(1.0, 0.86, 0.45, a * (1.0 - 0.55 * k)), 4.0, true)
		else:
			pad.draw_circle(at, r, Color(1.0, 0.9, 0.6, 0.55 * a))

func _draw_mantiene() -> void:
	var bs: Dictionary = buttons()
	for i in espera:
		var h: Dictionary = espera[i]
		var k: String = fingers[i]
		if not h.hecho and h.t > 0.08 and bs.has(k) and _segundo(k, _cerca()) != "":
			pad.draw_arc(bs[k][1], float(bs[k][2]) + 6.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(h.t / MANTENER, 0.0, 1.0), 44, Color(1.0, 0.82, 0.42), 5.0, true)

func _draw_lista(f: Font, ft: Font) -> void:
	var p = main.player
	var r: Rect2 = _cuadro_lista()
	pad.draw_style_box(placa, r.grow(12.0))
	for i in range(lista.size()):
		var c := Rect2(r.position + Vector2(i % COLS, int(i / float(COLS))) * CASA, Vector2(CASA, CASA)).grow(-3.0)
		pad.draw_rect(c, Color(0.55, 0.09, 0.06, 0.8) if i == elegida else Color(0.03, 0.02, 0.018, 0.62))
		pad.draw_rect(c, Color(1.0, 0.62, 0.30) if i == elegida or lista[i] == p.weapon else Color(0.46, 0.38, 0.31, 0.6), false, 2.0)
		var l: float = 62.0 if i == elegida else 50.0
		pad.draw_texture_rect(Ui.icono(lista[i]), Rect2(c.get_center() - Vector2(l, l) / 2.0, Vector2(l, l)), false)
	var ver: String = lista[elegida] if elegida >= 0 else p.weapon
	var w: Dictionary = main.W.pw[ver]
	var t: String = "%s  ·  bloquea %d %%%s" % [String(w.n).to_upper(), int(round(p.block_of(ver) * 100.0)), "  ·  %d balas" % int(p.ammo[ver]) if w.has("gun") else ""]
	Toques.letras(pad, ft, Vector2(r.get_center().x - 240.0, r.position.y - 20.0), t, 480.0, 18, Ui.HUESO)

func _draw_joy() -> void:
	var active: bool = fingers.values().has("joy")
	Toques.pinta_joy(pad, joy_at if active else sitios.joy[0], sitios.joy[1], joy_v, active, corre())

# ---------------------------------------------------------------- Android
func _notification(what: int) -> void:
	if main == null:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED and main.guardado != null:
		main.guardado.guarda()                       # el celular puede cerrar el juego sin avisar más
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if OS.has_feature("mobile") and playing():
			release_all()
			main.hud.toggle_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:     # botón "atrás" del celular = Esc
		if main.menus.kind == "inicio":
			main.salir()
			return
		for down in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = KEY_ESCAPE
			ev.physical_keycode = KEY_ESCAPE
			ev.pressed = down
			Input.parse_input_event(ev)
