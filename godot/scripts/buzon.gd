class_name Buzon
extends RefCounted
## Sugerencias (Ajustes): errores, ideas y reseñas para quien hizo el juego. Llegan a server/buzon.js.

const TOPE := 800
const TIPOS := [["error", "Un error"], ["idea", "Una idea"], ["resena", "Una reseña"]]
const PISTAS := {
	"error": "¿Qué pasó y dónde estabas? Por ejemplo: «En la sala fría se trabó la puerta».",
	"idea": "¿Qué te gustaría que tuviera el juego?",
	"resena": "¿Qué te pareció el juego? ¿Qué fue lo mejor y lo peor?",
}

var menus
var tipo: String = "error"
var nota: int = 5
var firma: bool = true
var borrador: String = ""          # lo escrito no se pierde al salir de la pantalla
var dice: String = ""
var salio: bool = false
var enviando: bool = false
var cuenta: Label
var aviso: Label
var boton: Button

func _init(m) -> void:
	menus = m

func abre() -> void:
	if not enviando:
		dice = ""
	menus.fields = {}
	var vb: VBoxContainer = menus._open("buzon", 760, 0.94)
	Ui.cabeza(vb, "SUGERENCIAS", "nota")
	var ac = menus.main.account
	_elige(vb, "Quiero contar", TIPOS, tipo, func(x):
		tipo = x
		abre.call_deferred())
	if tipo == "resena":
		_elige(vb, "Estrellas", range(1, 6).map(func(i): return [i, "%d de 5" % i]), nota, func(x): nota = x)
	var e := TextEdit.new()
	e.placeholder_text = PISTAS[tipo]
	e.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	e.custom_minimum_size = Vector2(0, 150)
	e.context_menu_enabled = false
	borrador = borrador.left(TOPE)
	e.text = borrador
	vb.add_child(e)
	menus.fields["buzon"] = e
	cuenta = menus._label(vb, "", 13, Ui.APAGADO)
	e.text_changed.connect(_escribe)
	if ac.logged():
		_elige(vb, "Mandar con mi usuario", [[true, "Sí, como %s" % ac.s.u], [false, "No, sin nombre"]], firma, func(x): firma = x)
	menus._label(vb, "Se envía lo que escribes, la versión del juego y si es PC o celular. No pongas contraseñas ni datos personales.", 13, Ui.APAGADO)
	aviso = menus._label(vb, dice, 15)
	var pie: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	boton = menus._button(pie, "Enviar", manda, enviando)
	boton.custom_minimum_size.x = 220.0
	menus._button(pie, "Volver", menus.atras).custom_minimum_size.x = 220.0
	_cuenta()

func _elige(vb: Node, t: String, opciones: Array, valor: Variant, f: Callable) -> void:
	var r: HBoxContainer = Ui.fila(vb, 16)
	Ui.texto(r, t, 18, Ui.HUESO, "fuerte").size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var p := Ui.Perilla.new(["", "", "o", opciones], valor)
	p.cambio.connect(f)
	r.add_child(p)

func _escribe() -> void:
	var e: TextEdit = menus.fields["buzon"]
	if e.text.length() > TOPE:
		var l: int = e.get_caret_line()
		var c: int = e.get_caret_column()
		e.text = e.text.left(TOPE)
		e.set_caret_line(l)
		e.set_caret_column(c)
	borrador = e.text
	_cuenta()

func _cuenta() -> void:
	cuenta.text = "%d de %d letras" % [borrador.length(), TOPE]

func _di(t: String, bien: bool) -> void:
	dice = t
	if menus.kind == "buzon" and is_instance_valid(aviso):
		aviso.text = t
		aviso.add_theme_color_override("font_color", Color(0.56, 0.83, 0.56) if bien else Color(1.0, 0.6, 0.55))
		boton.disabled = enviando

func manda() -> void:
	if enviando:
		return
	salio = false
	var x: String = borrador.strip_edges()
	if x.length() < 5:
		_di("Escribe un poco más para poder entenderlo.", false)
		return
	var ac = menus.main.account
	var con: bool = ac.logged() and firma
	enviando = true
	_di("Enviando… si el servidor estaba dormido puede tardar hasta un minuto.", true)
	menus.fields["buzon"].release_focus()
	menus.fields["buzon"].editable = false
	var j: Dictionary = await ac.fetch("buzon", HTTPClient.METHOD_POST, {
		"t": tipo, "x": x, "n": nota if tipo == "resena" else 0,
		"v": "%s.%d" % [menus.main.VERSION, Parche.Arranque.puesto],
		"so": "Celular" if OS.has_feature("mobile") else "PC",
	}, ac.s.get("srv", "") if ac.logged() else "", ac.s.tk if con else "")
	enviando = false
	salio = j.get("ok", false)
	if salio:
		borrador = ""
	elif con:
		ac._expired(j)
	if menus.kind == "buzon":
		var e: TextEdit = menus.fields["buzon"]
		e.editable = true
		e.text = borrador
		_cuenta()
	if salio:
		_di("¡Gracias! Tu mensaje llegó.", true)
	elif j.get("http") == 404:
		_di("El buzón todavía no está activado en el servidor. Tu texto queda guardado mientras el juego siga abierto.", false)
	else:
		_di(ac._fail_text(j), false)
