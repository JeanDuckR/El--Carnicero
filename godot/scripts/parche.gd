class_name Parche
extends Node
## Busca en GitHub si hay una actualización chica para esta versión y la baja mientras se juega. Se usa la próxima vez que se abre
## (arranque.gd). Si no hay internet o no hay nada nuevo, no molesta. Se apaga en Ajustes, Imagen.
## Se publican con herramientas/publicar/parche.py.

const Arranque := preload("res://scripts/arranque.gd")
const SITIO := "https://github.com/JeanDuckR/El--Carnicero/releases/download/parches-" + Arranque.BASE + "/"
const TOPE := 80 * 1024 * 1024            # más grande que esto ya es para un instalador

signal listo(n: int)

static var nuevo: int = 0                 # número del que ya se bajó y espera a que se abra de nuevo
static var _miro: bool = false            # una vez por cada vez que se abre

static func version(v: String) -> String:
	return v if Arranque.puesto == 0 else "%s.%d" % [v, Arranque.puesto]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _miro or not Arranque.usa() or not Ajustes.v.actualiza:
		queue_free()
		return
	_miro = true
	await _busca()
	queue_free()

func _busca() -> void:
	var sitio: String = Arranque.prueba() if Arranque.prueba() != "" else SITIO
	var texto: PackedByteArray = await _pide(sitio + "parches.json", "", 65536, 20.0)
	if texto.is_empty():
		return
	var t: String = texto.get_string_from_utf8()
	var d: Dictionary = Arranque.lee(t)
	var q: Dictionary = Arranque.mio(d)
	if q.is_empty() or int(d.n) <= Arranque.puesto or Arranque.malos().has(str(int(d.n))) or int(q.get("bytes", 0)) > TOPE:
		return
	DirAccess.make_dir_recursive_absolute(Arranque.CARPETA)
	var ruta: String = Arranque.CARPETA.path_join(q.archivo)
	if not (FileAccess.file_exists(ruta) and FileAccess.get_sha256(ruta) == q.sha256):
		var tmp: String = ruta + ".baja"
		await _pide(sitio + str(q.archivo), tmp, TOPE, 0.0)
		if not FileAccess.file_exists(tmp):
			return
		if FileAccess.get_sha256(tmp) != q.sha256 or DirAccess.rename_absolute(tmp, ruta) != OK:
			DirAccess.remove_absolute(tmp)
			return
	# la ficha se cambia de una vez: si se corta la luz a la mitad, queda la de antes
	var f := FileAccess.open(Arranque.FICHA + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(t)
	f.close()
	if DirAccess.rename_absolute(Arranque.FICHA + ".tmp", Arranque.FICHA) != OK:
		return
	Arranque.llego()                      # el nuevo empieza con la cuenta en cero
	nuevo = int(d.n)
	print("parche %d bajado" % nuevo)
	listo.emit(nuevo)

func _pide(url: String, a_archivo: String, tope: int, limite: float) -> PackedByteArray:
	var h := HTTPRequest.new()
	h.timeout = limite
	h.body_size_limit = tope
	h.download_file = a_archivo
	h.use_threads = true
	add_child(h)
	var r: Array = [HTTPRequest.RESULT_CANT_CONNECT, 0, [], PackedByteArray()]
	if h.request(url) == OK:
		r = await h.request_completed
	h.queue_free()
	if r[0] != HTTPRequest.RESULT_SUCCESS or r[1] != 200:
		if a_archivo != "" and FileAccess.file_exists(a_archivo):
			DirAccess.remove_absolute(a_archivo)
		return PackedByteArray()
	return r[3]
