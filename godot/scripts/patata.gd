class_name Patata
extends ResourceFormatLoader
## Modo patata, para equipos con poca memoria. Cada textura guardada trae adentro sus versiones reducidas (mitad, cuarto...): este
## lector se salta las grandes, así que ni siquiera se leen del disco. Vale para todo lo que se cargue después de prenderlo.
## Se prende en Ajustes > Imagen > Calidad gráfica, o solo, con la calidad en Automática o Baja, si el equipo tiene poca memoria.

const POCA := 5.5              # GB de memoria del equipo: con menos que esto se prende solo
const POCA_CELULAR := 3.5
## Lado mayor que queda, según qué guarda la imagen: color, relieve, sombra y aspereza, luz propia
const LADO := {"c": 512, "n": 256, "o": 128, "l": 256}
const LADO_GRANDE := {"c": 512, "n": 512, "o": 256, "l": 256}      # paredes, pisos y techos (s_...) y la ropa de los personajes
## Lo que se lee o se mira de cerca se achica menos: letreros, camiones, cielos, minijuegos, manos y cara de los personajes
const DE_CERCA := "^(s_letreros|s_carteles|s_letra|s_cielo|s_ocaso|s_tarde|s_alba|s_multitud|s_mensaje|s_tele|s_oink|s_buscados|s_rebelion|mini_|camion|camioneta|brazos|armas)"
const BLOQUE_8 := [Image.FORMAT_DXT1, Image.FORMAT_RGTC_R, Image.FORMAT_ETC, Image.FORMAT_ETC2_R11, Image.FORMAT_ETC2_RGB8]      # bytes por cuadro de 4x4
const BLOQUE_16 := [Image.FORMAT_DXT3, Image.FORMAT_DXT5, Image.FORMAT_RGTC_RG, Image.FORMAT_BPTC_RGBA, Image.FORMAT_BPTC_RGBF, Image.FORMAT_BPTC_RGBFU, Image.FORMAT_ETC2_RG11, Image.FORMAT_ETC2_RGBA8, Image.FORMAT_ASTC_4x4]

static var activo: bool = false
static var _lector: Patata
var _nombre: RegEx = RegEx.create_from_string("^(.+)_([cnol])\\.(?:png|jpg)-[0-9a-f]+\\.")
var _cerca: RegEx = RegEx.create_from_string(DE_CERCA)
var _gente: Dictionary = {}

func _init() -> void:
	for f in ResourceLoader.list_directory("res://modelos/gente"):
		_gente[f.get_basename().left(-2)] = true

## Se llama al abrir el juego, antes de leer nada pesado.
static func prepara() -> void:
	if OS.get_cmdline_user_args().has("--patata"):      # para probarlo sin tocar los ajustes guardados
		Ajustes.v.calidad = "patata"
	if _lector != null or not toca():
		return
	activo = true
	_lector = Patata.new()
	ResourceLoader.add_resource_format_loader(_lector, true)

## ¿Corresponde usarlo en este equipo, con lo elegido en Ajustes?
static func toca() -> bool:
	return Ajustes.v.calidad == "patata" or (Ajustes.v.calidad in ["auto", "baja"] and poca_memoria())

## Lo que dice Ajustes debajo de la calidad. Las texturas se eligen al abrir el juego: cambiarlas pide volver a abrirlo.
static func aviso() -> String:
	if toca() and not activo:
		return "Para gastar menos memoria, cierra el juego y vuelve a abrirlo."
	if activo and not toca():
		return "Las texturas grandes vuelven cuando cierres el juego y lo abras de nuevo."
	if activo and Ajustes.v.calidad != "patata":
		return "Este equipo tiene poca memoria: el juego está usando texturas chicas."
	return "Texturas chicas y menos resolución, para equipos con 4 GB de memoria." if activo else ""

static func poca_memoria(gb: float = OS.get_memory_info().get("physical", -1) / 1073741824.0) -> bool:
	return gb > 0.0 and gb < (POCA_CELULAR if OS.has_feature("mobile") else POCA)

func _get_recognized_extensions() -> PackedStringArray:
	return ["ctex"]

func _handles_type(t: StringName) -> bool:
	return t == &"Texture2D" or t == &"CompressedTexture2D"

func _get_resource_type(p: String) -> String:
	return "CompressedTexture2D" if p.get_extension() == "ctex" else ""

func _recognize_path(p: String, _tipo: StringName) -> bool:
	return p.get_extension() == "ctex" and _tope(p) > 0

## El lado mayor que se permite para ese archivo; 0 si no se toca.
func _tope(p: String) -> int:
	var m: RegExMatch = _nombre.search(p.get_file())
	if m == null:
		return 0
	if _cerca.search(m.get_string(1)) != null:
		return 1024
	return (LADO_GRANDE if m.get_string(1).begins_with("s_") or _gente.has(m.get_string(1)) else LADO)[m.get_string(2)]

func _load(p: String, _original: String, _hilos: bool, _cache: int) -> Variant:
	var im: Image = _chica(p, _tope(p))
	if im != null:
		return ImageTexture.create_from_image(im)
	var t := CompressedTexture2D.new()      # ya era chica, o viene en un formato que no se conoce: se lee entera
	var e: int = t.load(p)
	return t if e == OK else e

func _chica(p: String, tope: int) -> Image:
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	if f == null or f.get_buffer(4).get_string_from_ascii() != "GST2":
		return null
	f.seek(36)
	var guardado: int = f.get_32()           # 0: lista para la tarjeta gráfica; 1: PNG; 2: WebP
	var w: int = f.get_16()
	var h: int = f.get_16()
	var niveles: int = f.get_32()
	var formato: int = f.get_32()
	var salta: int = 0
	while maxi(w, h) >> salta > tope:
		salta += 1
	if salta == 0 or salta > niveles:
		return null
	if guardado == 0:
		var bloque: int = 8 if formato in BLOQUE_8 else (16 if formato in BLOQUE_16 else 0)
		if bloque == 0:
			return null
		var antes: int = 0
		var total: int = 0
		for i in range(niveles + 1):
			var b: int = maxi(1, (maxi(1, w >> i) + 3) / 4) * maxi(1, (maxi(1, h >> i) + 3) / 4) * bloque
			total += b
			if i < salta:
				antes += b
		if total != f.get_length() - f.get_position():
			return null
		f.seek(f.get_position() + antes)
		return Image.create_from_data(maxi(1, w >> salta), maxi(1, h >> salta), true, formato, f.get_buffer(total - antes))
	if guardado in [1, 2]:
		for i in range(salta):
			var n: int = f.get_32()
			f.seek(f.get_position() + n)
		var d: PackedByteArray = f.get_buffer(f.get_32())
		var im := Image.new()
		if (im.load_png_from_buffer(d) if guardado == 1 else im.load_webp_from_buffer(d)) != OK:
			return null
		im.generate_mipmaps()
		return im
	return null
