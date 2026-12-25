class_name Frases
extends Node
## Lo que dicen los jefes en voz alta (audio/voces). Se busca por el texto del subtítulo, así que en cooperativo cada pantalla la hace sonar
## sola con el mismo aviso. Mientras suena mueve la boca de quien habla y la música baja (musica.gd).
## Cuánto se abre la boca sale de data/bocas_notas.json: si se cambia o se agrega una voz, hay que correr herramientas/bocas.py.

## cómo empieza el subtítulo: archivo de voz
const VOCES := {"Nadie sale de aquí": "jefe_nadie", "¿Creíste que te ibas": "jefe_intro", "¡Muchachos!": "jefe_muchachos", "La fábrica... nunca": "jefe_muere",
	"Llegaste, cerdo": "lider_llega", "Te abrimos la puerta": "lider_50", "¡Kimey Pinto! No": "lider_kimey", "Al menos... nosotros": "lider_muere"}
const ESPERA := 20000                      # la misma frase no se repite en voz alta antes de estos milisegundos

var main: Node
var voz: AudioStreamPlayer                 # se detiene con la pausa; la de las notas (main.voice) no
var cual: String = ""
var rig: Rig
var _dicha: Dictionary = {}                # frase: cuándo sonó
var _abre: String = ""

func setup(m: Node) -> void:
	main = m
	process_mode = Node.PROCESS_MODE_PAUSABLE
	voz = AudioStreamPlayer.new()
	voz.bus = "Voces"
	add_child(voz)

static func archivo(texto: String) -> String:
	for k in VOCES:
		if texto.contains("\"" + k):
			return VOCES[k]
	return ""

func hace_poco(k: String) -> bool:
	return _dicha.has(k) and Time.get_ticks_msec() - int(_dicha[k]) < ESPERA

## Subtítulo durante el juego, con su voz si la tiene.
func di(texto: String, seg: float = 6.0, quien: Rig = null) -> void:
	main.hud.say(texto, seg)
	var k: String = archivo(texto)
	if k != "" and not hace_poco(k):
		suena(k, quien)

func suena(k: String, quien: Rig = null) -> void:
	_dicha[k] = Time.get_ticks_msec()
	if main.hud.note_open:                 # en cooperativo se puede estar leyendo una nota en voz alta
		return
	calla()
	cual = k
	rig = quien
	if rig != null:
		rig.habla = true
	_abre = Retrato.bocas().voces[k][0]
	voz.volume_db = 0.0
	voz.stream = main._stream("res://audio/voces/%s.mp3" % k)
	voz.play()

func calla() -> void:
	voz.stop()
	if is_instance_valid(rig):
		rig.boca = 0.0
		rig.habla = false
	rig = null
	cual = ""

func _process(delta: float) -> void:
	if cual == "":
		return
	if not voz.playing:
		calla()
		return
	if is_instance_valid(rig):
		var i: int = int((voz.get_playback_position() + AudioServer.get_time_since_last_mix()) / float(Retrato.bocas().paso))
		var a: float = (_abre.unicode_at(i) - 97.0) / 25.0 if i < _abre.length() else 0.0
		rig.boca = lerpf(rig.boca, a, 1.0 - exp(-delta * 30.0))
