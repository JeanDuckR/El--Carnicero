class_name Acomoda
extends Control
## Ajustes > Controles, en el celular: cada botón se arrastra a donde quede cómodo y se agranda o se achica. Se abre desde menus.gd.
## Lo elegido queda en Ajustes, separado para cada diseño (toques.gd); touch.gd lo usa apenas se cierra esta pantalla.

const PASO := 5                       # % que cambia el tamaño cada vez
const DE_MAS := 1.15                  # el dedo le acierta un poco por fuera

var main: Node
var cual: String = "atacar"           # el botón elegido
var agarra: bool = false
var corrido := Vector2.ZERO           # del dedo al centro del botón
var barra: PanelContainer
var tamano: Ui.Perilla
var nombre: Label
var nota: Label
var sitios: Dictionary = {}           # botón -> [centro, radio]
var tapados: Array = []               # los que quedaron encima de otro

func setup(m: Node) -> void:
	main = m
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	barra = Ui.panel(self, Ui.placa())
	var v: VBoxContainer = Ui.pila(barra, 7)
	v.custom_minimum_size = Vector2(456, 0)
	nota = Ui.texto(v, "", 16, Ui.HUESO, "fuerte", HORIZONTAL_ALIGNMENT_CENTER)
	var a: HBoxContainer = Ui.fila(v, 10, BoxContainer.ALIGNMENT_CENTER)
	for q in [["comodo", "Cómodo"], ["clasico", "Clásico"]]:
		var b: Button = _boton(a, q[1], main.menus.acomoda_botones.bind(q[0]))
		b.set_meta("pestana", true)
		if q[0] == Ajustes.v.diseno:
			b.add_theme_stylebox_override("normal", Ui.caja("boton_hundido", Vector2(16, 14), Vector2(16, 6)))
	_boton(a, "Para zurdos", func():
		Toques.espejo(Ajustes.v.diseno, _pantalla(), _borde())
		_mide())
	var h: HBoxContainer = Ui.fila(v, 12, BoxContainer.ALIGNMENT_CENTER)
	nombre = Ui.texto(h, "", 18, Ui.ORO, "titulo", HORIZONTAL_ALIGNMENT_RIGHT)
	nombre.custom_minimum_size = Vector2(136, 0)
	tamano = Ui.Perilla.new(["", "", "n", Toques.CHICO, Toques.GRANDE, PASO, " %"], 100, 308.0)
	tamano.cambio.connect(_agranda)
	h.add_child(tamano)
	var p: HBoxContainer = Ui.fila(v, 10, BoxContainer.ALIGNMENT_CENTER)
	_boton(p, "Este a su lugar", _olvida.bind(true))
	_boton(p, "Todos a su lugar", _olvida.bind(false))
	_boton(p, "Listo", main.menus.atras).set_meta("primero", true)
	resized.connect(_mide)
	_mide.call_deferred()

func _boton(padre: Node, t: String, f: Callable) -> Button:
	var b: Button = main.menus._button(padre, t, f)
	b.custom_minimum_size.x = 145.0
	return b

func _pantalla() -> Vector2:
	return get_viewport_rect().size

func _borde() -> float:
	return main.touch.borde

func _mide() -> void:
	main.touch.acomoda()
	sitios.clear()
	tapados.clear()
	for k in Toques.DISENOS[Ajustes.v.diseno]:
		sitios[k] = Toques.donde(Ajustes.v.diseno, k, _pantalla(), _borde())
	for a in sitios:
		for b in sitios:
			if a != b and sitios[a][0].distance_to(sitios[b][0]) < float(sitios[a][1]) + float(sitios[b][1]) - 3.0:
				tapados.append(a)
				break
	nombre.text = Toques.NOMBRES[cual]
	tamano.valor = Toques.tamano(Ajustes.v.diseno, cual)
	tamano.queue_redraw()
	nota.text = "Arrastra cada botón a donde te quede cómodo" if tapados.is_empty() else "Los que se ven en rojo se tapan: sepáralos un poco"
	nota.add_theme_color_override("font_color", Ui.HUESO if tapados.is_empty() else Color(1.0, 0.55, 0.45))
	barra.reset_size()
	var s: Vector2 = _pantalla()
	barra.position = Vector2((s.x - barra.size.x) / 2.0, 6.0)          # arriba y al medio: es donde no hay botones en ningún diseño
	queue_redraw()

func _elige(k: String) -> void:
	cual = k
	_mide()

func _agranda(v: Variant) -> void:
	Toques.pon(Ajustes.v.diseno, cual, sitios[cual][0], int(v), _pantalla(), _borde())
	_mide()

func _olvida(solo_este: bool) -> void:
	Toques.olvida(Ajustes.v.diseno, cual if solo_este else "")
	_mide()

# ---------------------------------------------------------------- dedo (o ratón)
func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			var menos: float = DE_MAS
			for k in sitios:
				var lejos: float = ev.position.distance_to(sitios[k][0]) / float(sitios[k][1])
				if lejos <= menos:
					menos = lejos
					agarra = true
					corrido = sitios[k][0] - ev.position
					cual = k
			if agarra:
				_elige(cual)
		else:
			agarra = false
		accept_event()
	elif ev is InputEventMouseMotion and agarra:
		var c: Vector2 = Toques.adentro(ev.position + corrido, sitios[cual][1], _pantalla(), _borde())
		Toques.pon(Ajustes.v.diseno, cual, c, Toques.tamano(Ajustes.v.diseno, cual), _pantalla(), _borde())
		_mide()
		accept_event()

func _process(delta: float) -> void:
	# mientras se arrastra, el cuadro del medio no estorba
	barra.modulate.a = move_toward(barra.modulate.a, 0.12 if agarra else 1.0, delta * 6.0)
	barra.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED if agarra else Control.MOUSE_BEHAVIOR_INHERITED

# ---------------------------------------------------------------- dibujo
func _draw() -> void:
	var s: Vector2 = _pantalla()
	var b: float = _borde()
	var f: Font = Ui.letra("texto")
	var h: Control = main.hud.juego
	# lo que el juego muestra en esos lugares, para no taparlo
	for q in [["VIDA", Rect2(b + 10, 6, 284, 62)], ["TUS COSAS", Rect2(b + 22, 74, 156, 48)], ["MISIONES", Rect2(s.x - b - 418, 8, 156, 34)], ["PLANO", Rect2(s.x - b - 194, 8, 185, 185)],
			["MENSAJES", Rect2(main.hud.msg_pila.offset_left + b, s.y - 74, h.size.x - main.hud.msg_pila.offset_left + main.hud.msg_pila.offset_right, 66)]]:
		draw_rect(q[1], Color(1, 1, 1, 0.025))
		draw_rect(q[1], Color(0.70, 0.58, 0.48, 0.22), false, 1.5)
		draw_string(f, q[1].position + Vector2(0, q[1].size.y / 2.0 + 5.0), q[0], HORIZONTAL_ALIGNMENT_CENTER, q[1].size.x, 13, Color(Ui.HUESO, 0.34))
	var orden: Array = sitios.keys()
	orden.erase(cual)
	for k in orden + [cual]:                   # el elegido, encima de los demás
		if not sitios.has(k):
			continue
		var at: Vector2 = sitios[k][0]
		var r: float = sitios[k][1]
		if k == "joy":
			Toques.pinta_joy(self, at, r, Vector2.ZERO, true, false)
		else:
			Toques.pinta(self, at, r, _icono(k), Toques.DISENOS[Ajustes.v.diseno][k][0], 1.0, 1.0, false, false, main.touch.LADO.get(k, 1.18))
		if tapados.has(k):
			draw_arc(at, r + 1.0, 0.0, TAU, 48, Color(1.0, 0.22, 0.15), 4.0, true)
		if k == cual:
			draw_arc(at, r + 7.0, 0.0, TAU, 56, Ui.ORO, 3.0, true)

func _icono(k: String) -> String:
	return {"atacar": "cuchilla", "bloquear": "escudo", "saltar": "salto", "usar": "mano", "arma": "cambiar", "luz": "linterna", "correr": "bota"}.get(k, k)
