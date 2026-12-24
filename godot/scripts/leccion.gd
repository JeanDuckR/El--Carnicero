class_name Leccion
extends Control
## Enseña a jugar en la primera partida: una tarjeta a la vez, solo cuando hace falta, y se va en cuanto se hace lo que pide.
## Lo aprendido queda en Ajustes (lecciones, un bit por cada una) y no se repite. En Ajustes > Controles se vuelve a encender.

## nombre: qué dice con teclado (t: las teclas), con mando (b: los botones) y en el celular. "" en el celular = ahí no existe ese botón;
## "clasico" es lo mismo en el diseño con todos los botones, si cambia. Lo que lleva @ es lo que haya elegido el jugador (controles.gd).
const LECCIONES := {
	"mira": {"t": [], "i": "ojo", "txt": "Mueve el ratón para mirar", "b": ["@mira"], "mando": "Mira a tu alrededor", "dedo": "Arrastra por la derecha para mirar"},
	"camina": {"t": ["@adelante", "@izquierda", "@atras", "@derecha"], "i": "persona", "txt": "Camina", "b": ["@camina"], "mando": "Camina", "dedo": "Arrastra por la izquierda para caminar"},
	"usa": {"t": ["@usar"], "i": "mano", "txt": "Acércate a lo que brilla para leerlo o tomarlo", "b": ["@usar"], "mando": "Acércate a lo que brilla para leerlo o tomarlo", "dedo": "Acércate a lo que brilla: sale un botón para leer o tomar",
		"clasico": "Acércate a lo que brilla y toca USAR"},
	"corre": {"t": ["@correr"], "i": "persona", "txt": "Mantenlo mientras caminas y corres", "b": ["@camina"], "mando": "Púlsala mientras caminas y corres", "dedo": "Empuja el joystick a fondo para correr"},
	"pega": {"t": ["@atacar"], "i": "cuchilla", "txt": "Golpéalo cuando esté cerca", "b": ["@atacar"], "mando": "Golpéalo cuando esté cerca", "dedo": "Golpéalo. Sin soltar el botón también apuntas"},
	"bloquea": {"t": ["@bloquear"], "i": "escudo", "txt": "Su arma brilla antes del golpe: mantenlo para bloquear.\nSi lo aprietas justo en el choque, es un PARRY", "b": ["@bloquear"], "mando": "Su arma brilla antes del golpe: mantenlo para bloquear.\nSi lo aprietas justo en el choque, es un PARRY",
		"dedo": "Su arma brilla antes del golpe: mantenlo para bloquear.\nSi lo tocas justo en el choque, es un PARRY"},
	"come": {"t": ["@comer"], "i": "comer", "txt": "La comida te cura: acércate y come", "b": ["@comer"], "mando": "La comida te cura: acércate y come", "dedo": "La comida te cura: acércate y mantén el botón",
		"clasico": "La comida te cura: acércate y toca COMER"},
	"arma": {"t": ["@arma1", "@arma6"], "i": "cambiar", "txt": "Cambia de arma", "b": ["@arma_ant", "@arma_sig"], "mando": "Cambia de arma", "dedo": "Toca para cambiar de arma, mantén para elegirla"},
	"mision": {"t": ["@misiones"], "i": "lista", "txt": "Muestra y esconde lo que te falta por hacer", "b": ["@misiones"], "mando": "Muestra y esconde lo que te falta por hacer", "dedo": "Toca MISIONES para ver qué te falta"},
	"linterna": {"t": ["@linterna"], "i": "linterna", "txt": "Prende y apaga la linterna", "b": ["@linterna"], "mando": "Prende y apaga la linterna", "dedo": "", "clasico": "Toca LUZ para prender y apagar la linterna"},
	"sigilo": {"t": ["@agachar"], "i": "agachar", "txt": "Todavía no te ve. Agáchate y llega por la espalda:\nel golpe por sorpresa hace el doble de daño", "b": ["@agachar"], "mando": "Todavía no te ve. Agáchate y llega por la espalda:\nel golpe por sorpresa hace el doble de daño",
		"dedo": "Todavía no te ve. Mantén SALTAR para agacharte\ny llega por la espalda: hace el doble de daño", "clasico": "Todavía no te ve. Toca AGACHAR y llega\npor la espalda: hace el doble de daño"},
}
const ORDEN := ["bloquea", "pega", "come", "mira", "camina", "sigilo", "usa", "corre", "arma", "mision", "linterna"]      # si hacen falta varias, cuál va primero
const PELEA := ["bloquea", "pega"]
const AGUANTA := {"mira": 14.0, "camina": 14.0, "bloquea": 11.0, "pega": 11.0, "sigilo": 12.0}      # segundos en pantalla si no se hace; las demás, 9
const Y := 122.0

var main: Node
var cual: String = ""
var t: float = 0.0                 # segundos con esta tarjeta
var falta: float = 0.0             # pausa antes de la próxima
var hecho: float = 0.0             # 0 a 1: cuánto se lleva hecho
var lista: float = -1.0            # segundos desde que se hizo
var vistas: Dictionary = {}
var aviso_t: float = 0.0           # hay un golpe en camino
var caja: PanelContainer
var barra: ColorRect
var _paso: float = 0.0
var _antes: Dictionary = {}
var _anda: float = 0.0             # metros caminados en la partida
var _leyo: int = 0
var _leia: bool = false
var _yaw: float = 0.0
var _pitch: float = 0.0
var _pos := Vector3.ZERO
var _reloj: float = 0.0

func setup(m: Node) -> void:
	main = m
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	falta = 0.9

static func bit(k: String) -> int:
	return 1 << LECCIONES.keys().find(k)

static func sabe(k: String) -> bool:
	return Ajustes.v.lecciones & bit(k) != 0

## ¿Todavía falta enseñar esto?
func queda(k: String) -> bool:
	return Ajustes.v.ensena and not sabe(k) and not (main.hud.con_dedos() and dedo(k) == "")

## Lo que dice en el celular, según el diseño de los botones y de qué lado está el joystick.
func dedo(k: String) -> String:
	var q: Dictionary = LECCIONES[k]
	return main.touch.al_lado(q.clasico if Ajustes.v.diseno == "clasico" and q.has("clasico") else q.dedo)

## Con teclado o con mando: [qué se dibuja, qué dice]. Cambia un poco según con qué se haga.
func _pide(k: String) -> Array:
	var q: Dictionary = LECCIONES[k]
	if Mando.activo:
		if k == "corre" and not Controles.corre_con_palanca():
			return [["@correr"], "Apriétalo mientras caminas y corres"]
		return [q.b, q.mando]
	if k == "corre" and Ajustes.v.fijar:
		return [q.t, "Apriétalo mientras caminas y corres"]
	if k == "arma":
		if not Controles.numeros():
			return [["@arma_sig"], q.txt]
		if Controles.teclas.arma_sig[0] == -5:
			return [q.t, "Cambia de arma, también con la rueda del ratón"]
	return [q.t, q.txt]

func _aprende(k: String) -> void:
	Ajustes.v.lecciones |= bit(k)
	Ajustes.guarda()

# ---------------------------------------------------------------- cuándo sale cada una y cuándo está hecha
func _toca(k: String) -> bool:
	var p = main.player
	match k:
		"mira", "camina":
			return true
		"corre":
			return sabe("camina") and _anda > 9.0 and not _hay_pelea(12.0)
		"usa":
			return not main.endless.on and main.note_nodes.any(func(n): return n.visible and n.global_position.distance_to(p.global_position) < 5.5)
		"mision":
			return not main.endless.on and _leyo > 0 and not _hay_pelea(12.0)
		"pega":
			return p.atk_cd <= 0.0 and _hay_pelea(6.5)
		"bloquea":
			return aviso_t > 0.0
		"come":
			return not main.endless.on and p.hp < p.mhp * 0.75 and main.food_nodes.any(func(n): return n.visible and n.global_position.distance_to(p.global_position) < 7.0)
		"arma":
			return p.owned.size() > 1 and not _hay_pelea(8.0)
		"linterna":
			return _reloj > 60.0 and not _hay_pelea(12.0)
		"sigilo":
			return not main.endless.on and sabe("camina") and not _hay_pelea(14.0) and main.enemies.any(_tranquilo)
	return false

func _hay_pelea(d: float) -> bool:
	return main.enemies.any(func(e): return e.alert and e.lo_ve and not e.dead and e.visible and e.global_position.distance_to(main.player.global_position) < d)

## Uno que se ve desde aquí y que no se dio cuenta.
func _tranquilo(e: Node) -> bool:
	return not e.alert and not e.dead and e.visible and e.process_mode != Node.PROCESS_MODE_DISABLED and e.global_position.distance_to(main.player.global_position) < 9.0 \
		and main.has_los(main.player.global_position + Vector3(0, 1.4, 0), e.global_position + Vector3(0, 1.3, 0))

## De 0 a 1.
func _avance(k: String) -> float:
	var p = main.player
	match k:
		"mira": return _antes.giro / 1.6
		"camina": return (_anda - _antes.anda) / 2.5
		"corre": return _antes.corrio / 1.0
		"usa": return 1.0 if _leyo > _antes.leyo else 0.0
		"mision": return 1.0 if main.hud.mis_folded != _antes.plegada else 0.0
		"pega": return 1.0 if p.atk_cd > 0.05 else 0.0
		"bloquea": return _antes.guardia / 0.25
		"come": return 1.0 if p.hp > _antes.hp + 5.0 else 0.0
		"arma": return 1.0 if p.weapon != _antes.arma else 0.0
		"linterna": return 1.0 if p.flash.visible != _antes.luz else 0.0
		"sigilo": return _antes.agacha / 0.6
	return 0.0

func avanza(delta: float) -> void:
	aviso_t = maxf(0.0, aviso_t - delta)
	var p = main.player
	if main.cine.active or p.dead or main.won or not main.player_started() or not Ajustes.v.ensena:
		_pos = p.global_position
		if cual != "":
			_quita()
		return
	if main.hud.note_open != _leia:
		_leia = main.hud.note_open
		_leyo += 0 if _leia else 1
	if not is_visible_in_tree() or get_tree().paused:
		return
	_reloj += delta
	var d: float = Vector2(p.global_position.x - _pos.x, p.global_position.z - _pos.z).length()
	_pos = p.global_position
	if d < 0.5:                       # más que eso es un traslado, no un paso
		_anda += d
	if cual != "":
		_antes.giro += absf(angle_difference(_yaw, p.yaw)) + absf(p.pitch - _pitch)
		_antes.corrio += delta if d / maxf(delta, 0.001) > 4.2 else 0.0
		_antes.guardia += delta if p.guard_up else 0.0
		_antes.agacha += delta if p.crouching else 0.0
	_yaw = p.yaw
	_pitch = p.pitch
	falta -= delta
	if cual == "":
		_paso -= delta
		if _paso <= 0.0:
			_paso = 0.15
			_busca()
		return
	t += delta
	if lista >= 0.0:
		lista += delta
		if lista > 0.85:
			_quita()
		elif lista > 0.35:
			_urgente()
		return
	hecho = clampf(_avance(cual), 0.0, 1.0)
	barra.scale.x = lerpf(barra.scale.x, hecho, minf(1.0, delta * 12.0))
	if hecho >= 1.0:
		_logrado()
	elif t > AGUANTA.get(cual, 9.0):              # no lo hizo: vuelve a salir una vez más y después se da por sabida
		vistas[cual] = vistas.get(cual, 0) + 1
		if vistas[cual] >= 2:
			_aprende(cual)
		_quita()
	elif not cual in PELEA:
		_urgente()

## Lo de pelear no espera a que se vaya la otra tarjeta.
func _urgente() -> void:
	for k in PELEA:
		if queda(k) and _toca(k):
			_muestra(k)
			return

func _busca() -> void:
	if not Ajustes.v.ensena:
		return
	for k in ORDEN:
		if (falta <= 0.0 or k in PELEA) and queda(k) and _toca(k):
			if vistas.get(k, 0) > 0 and _reloj < _antes.get("no_" + k, 0.0):
				continue
			_muestra(k)
			return

# ---------------------------------------------------------------- la tarjeta
func _muestra(k: String) -> void:
	if caja != null:
		caja.queue_free()
	var p = main.player
	cual = k
	t = 0.0
	hecho = 0.0
	lista = -1.0
	var guarda: Dictionary = {}
	for q in _antes:
		if String(q).begins_with("no_"):
			guarda[q] = _antes[q]
	_antes = guarda
	_antes.merge({"giro": 0.0, "corrio": 0.0, "guardia": 0.0, "agacha": 0.0, "anda": _anda, "leyo": _leyo, "hp": p.hp, "arma": p.weapon, "luz": p.flash.visible, "plegada": main.hud.mis_folded})
	_arma()
	caja.modulate.a = 0.0
	var tw: Tween = caja.create_tween().set_parallel()
	tw.tween_property(caja, "modulate:a", 1.0, 0.22)
	tw.tween_property(caja, "position:y", caja.position.y, 0.30).from(caja.position.y - 18.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _arma() -> void:
	var q: Dictionary = LECCIONES[cual]
	var dedos: bool = main.hud.con_dedos()
	var pide: Array = _pide(cual)
	caja = Ui.panel(self, Ui.cinta(false, Vector2(50, 8), Color(1, 1, 1, 0.95)))
	var v: VBoxContainer = Ui.pila(caja, 5)
	var h: HBoxContainer = Ui.fila(v, 8, BoxContainer.ALIGNMENT_CENTER)
	h.name = "fila"
	if dedos or (q.t.is_empty() and not Mando.activo):
		Ui.ver_icono(h, q.i, 36)
	elif Mando.activo:
		for b in pide[0]:
			Ui.tecla(h, "", 36, b)
	else:
		for x in pide[0]:
			if x == "@arma6":
				Ui.texto(h, "a", 17, Ui.APAGADO, "fuerte")
			Ui.tecla(h, x, 34)
	var l: Label = Ui.texto(h, dedo(cual) if dedos else pide[1], int(19 * Ajustes.parte("letra")), Ui.HUESO, "fuerte")
	l.name = "texto"
	var fondo := ColorRect.new()                      # cuánto falta
	fondo.color = Color(1, 1, 1, 0.10)
	fondo.custom_minimum_size = Vector2(0, 3)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(fondo)
	barra = ColorRect.new()
	barra.color = Ui.ORO
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.set_anchors_preset(Control.PRESET_FULL_RECT)
	barra.scale.x = hecho
	fondo.add_child(barra)
	caja.reset_size()
	caja.position = Vector2(((size.x if size.x > 10.0 else get_viewport_rect().size.x) - caja.size.x) / 2.0, Y)

func _logrado() -> void:
	lista = 0.0
	falta = 1.6
	_aprende(cual)
	barra.scale.x = 1.0
	barra.color = Color(0.45, 0.85, 0.35)
	var ic: TextureRect = Ui.ver_icono(caja.find_child("fila", true, false), "hecho", 32, Color(0.55, 0.95, 0.45))
	ic.pivot_offset = Vector2(16, 16)
	ic.scale = Vector2(0.2, 0.2)
	ic.create_tween().tween_property(ic, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	main.sfx_ui("mini_acierto")

func _quita() -> void:
	if lista < 0.0:
		_antes["no_" + cual] = _reloj + 25.0
	cual = ""
	lista = -1.0
	falta = maxf(falta, 1.2)
	if caja != null:
		var c: PanelContainer = caja
		caja = null
		var tw: Tween = c.create_tween()
		tw.tween_property(c, "modulate:a", 0.0, 0.22)
		tw.tween_callback(c.queue_free)

## Se pasó del teclado al mando, o al revés: la tarjeta cambia de dibujo.
func cambia_control() -> void:
	if cual == "" or lista >= 0.0 or caja == null:
		return
	caja.queue_free()
	_arma()
