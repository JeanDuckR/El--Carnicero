class_name ControlesUi
extends RefCounted
## Ajustes > Controles: las pantallas para elegir teclas y botones del mando. Lo que se elige lo guarda controles.gd.
## Se toca un cuadro y el juego espera: lo próximo que se apriete queda puesto ahí. mando.gd lo escucha antes que nadie y avisa a _oye().

const MAL := Color(1.0, 0.55, 0.45)

var menus: CanvasLayer
var main: Node
var mando: bool = false                 # se están eligiendo los botones del mando y no las teclas
var espera: Array = []                  # [acción, lugar] del cuadro que está esperando
var cuadros: Dictionary = {}            # acción -> [su nombre, primer cuadro, segundo cuadro]
var aviso: Label
var _late: Tween

func setup(m: CanvasLayer) -> void:
	menus = m
	main = m.main

## Las acciones de un grupo que existen en lo que se está eligiendo.
func _de(grupo: Array) -> Array:
	return grupo.filter(func(k): return not mando or Controles.BOTONES.has(k))

func abre(con_mando: bool) -> void:
	mando = con_mando
	espera = []
	cuadros = {}
	var vb: VBoxContainer = menus._open("mandos" if mando else "teclas", 1120, 0.94)
	Ui.cabeza(vb, "BOTONES DEL MANDO" if mando else "TECLAS Y RATÓN", "engrane")
	var h: HBoxContainer = Ui.fila(vb, 18)
	for g in Controles.GRUPOS:
		var v: VBoxContainer = Ui.pila(h, 4)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Ui.texto(v, g[0], 17, Color(0.90, 0.58, 0.36), "titulo")
		for k in _de(g[1]):
			_renglon(v, k)
	aviso = menus._label(vb, "", 16)
	aviso.custom_minimum_size = Vector2(0, 26)
	_reposo()
	var pie: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	menus._button(pie, "Valores de fábrica", func():
		_calla()
		Controles.de_fabrica(mando)
		main.controles_nuevos()
		_llena()
		_dice("Todo volvió a como venía.")).custom_minimum_size.x = 220.0
	menus._button(pie, "Listo", menus.atras).custom_minimum_size.x = 220.0

func _renglon(padre: Node, k: String) -> void:
	var f: HBoxContainer = Ui.fila(Ui.panel(padre, Ui.lisa(Color(0.04, 0.03, 0.028, 0.55), Color(0.30, 0.25, 0.22, 0.45), 1, Vector2(12, 1), 5)), 6)
	var l: Label = Ui.texto(f, Controles.NOMBRES_MANDO.get(k, Controles.NOMBRES[k]) if mando else Controles.NOMBRES[k], 16, Ui.HUESO, "fuerte")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	cuadros[k] = [l]
	for i in range(2):
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(74, 38)
		b.add_theme_stylebox_override("normal", Ui.lisa(Color(0.02, 0.014, 0.012, 0.75), Color(0.46, 0.38, 0.31, 0.55), 1, Vector2(4, 2), 4))
		b.add_theme_stylebox_override("hover", Ui.lisa(Color(0.20, 0.09, 0.06, 0.85), Color(0.95, 0.66, 0.36, 0.8), 1, Vector2(4, 2), 4))
		b.add_theme_stylebox_override("pressed", Ui.lisa(Color(0.42, 0.10, 0.07, 0.9), Ui.ORO, 2, Vector2(4, 2), 4))
		b.pressed.connect(_pide.bind(k, i))
		f.add_child(b)
		cuadros[k].append(b)
	_pinta(k)

## Dibuja lo que tiene puesto una acción.
func _pinta(k: String) -> void:
	var t: Array = (Controles.botones if mando else Controles.teclas)[k]
	var fab: Array = (Controles.BOTONES if mando else Controles.TECLAS)[k]
	for i in range(2):
		var b: Button = cuadros[k][i + 1]
		b.modulate = Color.WHITE
		for c in b.get_children():
			b.remove_child(c)
			c.queue_free()
		if t[i]:
			var q: Control = Ui.tecla(b, "" if mando else "#%d" % t[i], 32.0, t[i] if mando else "")
			q.remove_from_group("teclas")              # aquí se ven siempre los de esta pantalla
			b.custom_minimum_size.x = maxf(74.0, q.custom_minimum_size.x + 10.0)
			q.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
		else:
			b.custom_minimum_size.x = 74.0
			_letra(b, "+" if i == 1 else "—", 20, Color(Ui.APAGADO, 0.6))
	var falta: bool = not t[0] and not t[1]
	(cuadros[k][0] as Label).add_theme_color_override("font_color", MAL if falta else (Ui.ORO if t != fab else Ui.HUESO))

func _letra(b: Button, t: String, lado: int, col: Color) -> void:
	var l: Label = Ui.texto(b, t, lado, col, "titulo", HORIZONTAL_ALIGNMENT_CENTER)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _llena() -> void:
	for k in cuadros:
		_pinta(k)

func _dice(t: String, col: Color = Ui.HUESO) -> void:
	aviso.text = t
	aviso.add_theme_color_override("font_color", col)

func _reposo() -> void:
	var sin: Array = Controles.sin_nada(mando)
	if not sin.is_empty():
		_dice("Se quedó sin %s: %s." % ["botón" if mando else "tecla", ", ".join(sin.map(func(k): return Controles.NOMBRES[k]))], MAL)
	elif mando:
		_dice("Elige un cuadro y aprieta el botón que quieras. El de pausa y los de los menús no cambian.", Ui.APAGADO)
	else:
		_dice("Elige un cuadro y aprieta la tecla o el botón del ratón que quieras. Esc, los menús y la pausa no cambian.", Ui.APAGADO)

# ---------------------------------------------------------------- esperar algo
func _pide(k: String, i: int) -> void:
	_calla()
	espera = [k, i]
	var b: Button = cuadros[k][i + 1]
	for c in b.get_children():
		b.remove_child(c)
		c.queue_free()
	_letra(b, "…", 24, Ui.ORO)
	_late = b.create_tween().set_loops()
	_late.tween_property(b, "modulate", Color(1.0, 0.72, 0.42), 0.35)
	_late.tween_property(b, "modulate", Color(1.5, 1.35, 1.1), 0.35)
	if mando:
		_dice("%s: aprieta un botón del mando.     START o Esc: dejarlo como estaba     Supr: vacío" % Controles.NOMBRES[k].to_upper(), Ui.ORO)
	else:
		_dice("%s: aprieta una tecla o un botón del ratón.     Esc: dejarlo como estaba     Supr: vacío" % Controles.NOMBRES[k].to_upper(), Ui.ORO)
	main.mando.escucha = _oye

## Deja de esperar, sin cambiar nada.
func _calla() -> void:
	main.mando.escucha = Callable()
	if _late != null:
		_late.kill()
		_late = null
	if not espera.is_empty():
		var k: String = espera[0]
		espera = []
		if is_instance_valid(cuadros[k][0]):
			_pinta(k)

## Se cerró la pantalla.
func cierra() -> void:
	espera = []
	_calla()

## Lo que se apretó: un número si es una tecla o el ratón, un texto si es el mando.
func _oye(que: Variant) -> void:
	var k: String = espera[0]
	var i: int = espera[1]
	var tecla: bool = que is int
	if (tecla and que == KEY_ESCAPE) or (not tecla and (que == "START" or not mando)):
		_calla()
		_reposo()
		return
	var nuevo: Variant = que
	if tecla and que == KEY_DELETE:
		nuevo = "" if mando else 0
	elif tecla and mando:
		if que < 0:                       # un clic, o un dedo en la pantalla: se arrepintió
			_calla()
			_reposo()
		else:
			_dice("Eso es del teclado: aprieta un botón del mando. Esc para dejarlo.", MAL)
		return
	elif tecla:
		var no: String = Controles.sirve(k, que) if que != 0 else "Esa tecla no se reconoce: prueba con otra."
		if no != "":
			_dice(no, MAL)
			main.sfx_ui("niega")
			return
	espera = []
	_calla()
	var otra: String = Controles.pon(k, i, nuevo)
	main.sfx_ui("tecla")
	main.controles_nuevos()
	_llena()
	_reposo()
	if Controles.sin_nada(mando).is_empty():
		if otra != "":
			_dice("Listo. Eso lo usaba «%s»: ahora quedó con %s." % [Controles.NOMBRES[otra], _nombra(otra)], Ui.ORO)
		elif nuevo:
			_dice("Listo: %s." % Controles.NOMBRES[k], Ui.ORO)

func _nombra(k: String) -> String:
	var t: Array = (Controles.botones if mando else Controles.teclas)[k]
	return Mando.nombre(t[0]) if mando else Controles.dicha(t[0])
