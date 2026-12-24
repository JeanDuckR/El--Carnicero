extends Node
## En las pruebas: un hilo aparte avisa por consola si el juego deja de avanzar, y qué se estaba haciendo.

var dice: Callable              # devuelve en qué paso va la prueba
var _hilo: Thread = Thread.new()
var _cuadros: int = 0
var _sigue: bool = true
var _tipos: Dictionary = {}     # con --tipos=<archivo>: todos los tipos de material que se vieron
var _archivo: String = ""
var _espera: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hilo.start(_mira)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tipos="):
			_archivo = a.substr(8)

func _process(d: float) -> void:
	_cuadros += 1
	_espera -= d
	if _archivo != "" and _espera < 0.0:
		_espera = 0.25
		Tipos.mira(get_tree().root, _tipos)

func _mira() -> void:
	var antes: int = -1
	var quieto: int = 0
	while _sigue:
		OS.delay_msec(500)
		quieto = quieto + 1 if _cuadros == antes else 0
		antes = _cuadros
		if quieto == 20 or (quieto > 20 and quieto % 60 == 0):
			print("[vigía] sin avanzar hace %d s. Último paso: %s" % [quieto / 2, dice.call() if dice.is_valid() else "?"])

func _exit_tree() -> void:
	_sigue = false
	_hilo.wait_to_finish()
	if _archivo != "":
		var f := FileAccess.open(_archivo, FileAccess.WRITE)
		f.store_string(JSON.stringify(_tipos, " "))
