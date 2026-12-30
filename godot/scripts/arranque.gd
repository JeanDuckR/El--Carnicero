extends Node
## Lo primero que corre: si hay una actualización chica ya bajada (parche.gd), la pone encima del juego y recién entonces lo abre.
## Este archivo no se puede cambiar con un parche, así que hace lo mínimo y no nombra a ningún otro: lo que ya se leyó queda viejo.
##
## Un parche se usa solo si está firmado con la clave de este juego (herramientas/clave_parches), si es para esta versión y si el
## archivo está entero. Si con él el juego no llega a la portada tres veces seguidas, se descarta y se vuelve al juego como vino.
## Desde el proyecto (JUGAR.bat, pruebas) no se usan, salvo con  -- --parches=<dirección o carpeta de prueba>

const BASE := "2.2"                       # la versión instalada: subirla junto con VERSION (main.gd) en cada instalador
const CARPETA := "user://parches"
const FICHA := CARPETA + "/activo.json"
const CUENTA := CARPETA + "/intentos"
const MALOS := CARPETA + "/malos"
const TRIES := 3
const CLAVE := """-----BEGIN PUBLIC KEY-----
MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEApV1qOCbvdhSeuWBnI+dV
997+G3U1fw3c7ee3xly2RbFM0gAPnHAH/HIxswUcIqmFU5v46F85n0pi+zaIrhTm
64a8U2HuMMAy1y4w0AfZv7cBFy+LWdqdCcyxHkzEeWGLv+cS00TLC5H5dAwZQVqJ
Li+TJfocmW7d0Cl6XJIxg8xe40cS9PriUgQiS2K36lSbcYzotnWatUUJ2b0s5mTZ
4lLxa5lw0fD6bpnbM3/ga05s2nrVnbMFi+oobgoynrW/AtoqOiKA4JehFZnsDPMD
bBybMXsNUIb3rLKu+LvJj95xS/VLgE1ziSA6w9kXXqY+vuzMYZqZiYOYzA/gCW4i
AXdehG9VuUNvUm4R0WAz1mnd4s8O7J/6dSaJvVBjcEtTW7LFMbxxUn08vqH6S75J
QQeQd7dfS+1+4G0NgnKsIY1W+wLyi9RCkaeHXrOuczy+3QsEpvOT+tEQvKU9Bd4j
x+9y3bbSISbRpIuK+fdcy3q71MyKsQGW7yzfOsb1FYrnAgMBAAE=
-----END PUBLIC KEY-----
"""

static var puesto: int = 0                # número del parche en uso; 0 = ninguno

func _ready() -> void:
	if usa():
		_pone()
	get_tree().change_scene_to_file.call_deferred("res://carga.tscn")

static func usa() -> bool:
	return prueba() != "" or (not OS.has_feature("editor") and OS.get_cmdline_user_args().is_empty())

static func prueba() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--parches="):
			return a.substr(10)
	return ""

## Lee una lista firmada: {"datos": "<texto json>", "firma": "<base64>"}. Vacío si no es de confiar o no es para esta versión.
static func lee(texto: String) -> Dictionary:
	var j := JSON.new()
	if j.parse(texto) != OK or not j.data is Dictionary or not j.data.get("datos") is String or not j.data.get("firma") is String:
		return {}
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update((j.data.datos as String).to_utf8_buffer())
	var firma: PackedByteArray = Marshalls.base64_to_raw(j.data.firma)
	var k := CryptoKey.new()
	if firma.is_empty() or k.load_from_string(CLAVE, true) != OK or not Crypto.new().verify(HashingContext.HASH_SHA256, h.finish(), firma, k):
		return {}
	var d := JSON.new()
	if d.parse(j.data.datos) != OK or not d.data is Dictionary or d.data.get("base") != BASE or int(d.data.get("n", 0)) < 1:
		return {}
	return d.data

## Lo que le toca a este aparato: {archivo, bytes, sha256}
static func mio(d: Dictionary) -> Dictionary:
	var q: Variant = d.get("android" if OS.has_feature("android") else "windows")
	return q if q is Dictionary and str(q.get("archivo", "")).is_valid_filename() else {}

static func malos() -> PackedStringArray:
	return FileAccess.get_file_as_string(MALOS).split(",", false) if FileAccess.file_exists(MALOS) else PackedStringArray()

## El juego llegó a la portada: el parche sirve.
static func llego() -> void:
	if FileAccess.file_exists(CUENTA):
		DirAccess.remove_absolute(CUENTA)

func _pone() -> void:
	if not DirAccess.dir_exists_absolute(CARPETA):
		return
	var d: Dictionary = lee(FileAccess.get_file_as_string(FICHA)) if FileAccess.file_exists(FICHA) else {}
	var q: Dictionary = mio(d)
	var ruta: String = CARPETA.path_join(str(q.get("archivo", "nada")))
	var bien: bool = not q.is_empty() and not malos().has(str(int(d.n))) and FileAccess.file_exists(ruta) and FileAccess.get_sha256(ruta) == str(q.get("sha256", "-"))
	if bien:
		var van: int = int(FileAccess.get_file_as_string(CUENTA)) if FileAccess.file_exists(CUENTA) else 0
		if van >= TRIES:
			_anota(MALOS, ",".join(malos() + PackedStringArray([str(int(d.n))])))
			llego()
			bien = false
		else:
			_anota(CUENTA, str(van + 1))
			bien = ProjectSettings.load_resource_pack(ruta, true)
			if bien:
				puesto = int(d.n)
				print("parche %d puesto" % puesto)
	_limpia(ruta.get_file() if bien else "")
	if not bien and FileAccess.file_exists(FICHA):
		DirAccess.remove_absolute(FICHA)

func _anota(ruta: String, t: String) -> void:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f != null:
		f.store_string(t)
		f.close()

## Borra los parches que ya no se usan.
func _limpia(queda: String) -> void:
	for f in DirAccess.get_files_at(CARPETA):
		if (f.ends_with(".pck") or f.ends_with(".baja")) and f != queda:
			DirAccess.remove_absolute(CARPETA.path_join(f))
