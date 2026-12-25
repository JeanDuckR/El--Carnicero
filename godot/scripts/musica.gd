class_name Musica
extends Node
## Música de fondo: portada, explorar y persecución. Se pasa de una a otra fundiéndolas, y baja sola cuando hay algo que escuchar.
## La del menú es "Balefire", de Scott Buckley (CC BY 4.0): hay que nombrarlo, y se lo nombra en la portada y en los créditos.

const PISTAS := ["menu", "explorar", "persecucion"]
const VUELTA := 12.0              # al repetirse, la del menú sigue desde aquí: su comienzo ya suena sobre el final (herramientas/musica/menu.py)
const TOPE := 0.5                 # volumen de una pista entera
var main: Node
var pista: Dictionary = {}        # nombre -> reproductor
var peso: Dictionary = {}         # cuánto suena cada una, de 0 a 1
var baja: float = 1.0
var persigue: float = 0.0         # segundos que le quedan a la persecución: no se corta apenas el enemigo se aleja
var mira_t: float = 0.0

## La grabación de una pista, lista para repetirse.
static func pide(k: String) -> AudioStream:
	var s: AudioStream = load("res://audio/musica/%s" % ("menu.ogg" if k == "menu" else k + ".mp3"))
	s.loop = true
	s.loop_offset = VUELTA if k == "menu" else 0.0
	return s

func setup(m: Node) -> void:
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	for k in PISTAS:
		var s: AudioStream = pide(k)
		var p := AudioStreamPlayer.new()
		p.stream = s
		p.bus = "Musica"
		p.volume_db = -80.0
		add_child(p)
		pista[k] = p
		peso[k] = 0.0

## Qué pista toca ahora ("" = silencio: los finales y el rincón traen su propio sonido).
func cual() -> String:
	if main.menus.en_vista() or (main.player.dead and (main.coop == null or main.coop.perdida)):
		return "menu"
	if main.won or main.gallery.in_room or (main.cine.active and main.cine.kind == "inicio"):      # esa escena trae la suya
		return ""
	return "persecucion" if persigue > 0.0 else "explorar"

func _process(delta: float) -> void:
	if main.selftest:
		return
	mira_t -= delta
	persigue -= delta
	if mira_t <= 0.0:
		mira_t = 0.25
		var at: Vector3 = main.player.global_position
		for e in main.enemies:
			if not e.dead and e.alert and e.global_position.distance_squared_to(at) < 256.0:
				persigue = 2.0
				break
	var toca: String = cual()
	# en pausa, con una nota leída en voz alta o en un minijuego, la música se corre a un lado
	var quiere: float = 1.0
	if main.voice.playing or main.frases.voz.playing:
		quiere = 0.30
	elif main.gallery.scare.active:
		quiere = 0.0
	elif main.hud.paused_menu or main.minigame.active:
		quiere = 0.45
	baja = move_toward(baja, quiere, delta * (1.6 if quiere > 0.0 else 12.0))
	for k in pista:
		peso[k] = move_toward(peso[k], 1.0 if k == toca else 0.0, delta * 0.5)
		var p: AudioStreamPlayer = pista[k]
		if peso[k] > 0.005:
			p.volume_db = linear_to_db(maxf(0.0001, peso[k] * TOPE * baja))
			if not p.playing:
				p.play()
		elif p.playing:
			p.stop()
