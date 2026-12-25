class_name Sonidos
## Los sonidos de las armas, las magias, los jefes, las puertas y los menús. Los hace herramientas/sonidos_pelea.py, todos igual de fuertes:
## acá se decide cuánto suena cada uno. Se usan con main.suena (en los dos oídos) y main.suena_en (desde un lugar del mundo).

## nombre: [versiones, volumen en dB, cuánto cambia el tono de una vez a otra, a cuántos metros se oye entero (solo para suena_en)]
const TABLA := {
	# armas
	"tajo": [3, -9.0, 0.07, 3.0], "aire": [2, -8.0, 0.07, 3.0], "carne": [3, -4.0, 0.08, 6.0], "porrazo": [2, -4.0, 0.07, 6.0],
	"tiro_pistola": [2, 1.0, 0.03, 8.0], "tiro_escopeta": [2, 3.0, 0.03, 9.0], "vacio": [1, -11.0, 0.03, 3.0], "tiro_ballesta": [1, -5.0, 0.04, 5.0],
	"clava": [1, -6.0, 0.06, 5.0], "esquiva": [1, -9.0, 0.05, 3.0], "me_duele": [3, -7.0, 0.06, 4.0], "escudo": [1, -7.0, 0.05, 4.0], "escudo_magia": [1, -7.0, 0.05, 4.0],
	# magias
	"magia_f": [1, -6.0, 0.06, 5.0], "magia_h": [1, -6.0, 0.06, 5.0], "magia_t": [1, -5.0, 0.06, 5.0], "magia_a": [1, -6.0, 0.06, 5.0],
	"impacto_f": [2, -5.0, 0.07, 5.0], "impacto_h": [2, -6.0, 0.07, 5.0], "impacto_t": [2, -5.0, 0.07, 5.0], "impacto_a": [1, -7.0, 0.07, 5.0],
	"explosion": [2, 2.0, 0.05, 9.0], "helada": [1, 0.0, 0.04, 7.0], "descongela": [1, -4.0, 0.07, 5.0], "puas": [1, 1.0, 0.04, 8.0], "torbellino": [1, -1.0, 0.04, 6.0],
	"sin_mana": [1, -9.0, 0.03, 3.0],
	# jefes
	"golpe_suelo": [2, 2.0, 0.05, 9.0], "lanza": [1, -6.0, 0.06, 5.0], "lanza_tinta": [1, -6.0, 0.06, 5.0], "tinta": [1, -4.0, 0.07, 5.0], "botella": [1, 0.0, 0.05, 7.0],
	"drena": [1, -3.0, 0.03, 6.0], "papel": [3, -6.0, 0.07, 5.0], "protegido": [1, -5.0, 0.05, 5.0], "furia": [1, 1.0, 0.02, 11.0], "aterriza": [1, 2.0, 0.02, 10.0],
	"cisterna": [1, 0.0, 0.03, 9.0], "gorgoteo": [1, -1.0, 0.03, 9.0], "corneta": [1, -13.0, 0.0, 7.0], "tension": [1, -3.0, 0.0, 5.0],
	# Endless
	"oleada": [1, -5.0, 0.0, 5.0], "oleada_jefe": [1, -2.0, 0.0, 5.0], "oleada_fin": [1, -8.0, 0.0, 5.0], "armeria": [1, -6.0, 0.0, 5.0], "cuenta": [1, -11.0, 0.0, 5.0],
	"cura": [1, -9.0, 0.0, 4.0], "municion": [1, -9.0, 0.03, 4.0],
	# cosas, puertas y menús
	"toma": [2, -11.0, 0.05, 4.0], "moneda": [3, -14.0, 0.04, 4.0], "compra": [1, -10.0, 0.0, 4.0], "tecla": [1, -15.0, 0.02, 4.0], "mueve": [1, -21.0, 0.03, 4.0], "niega": [1, -13.0, 0.0, 4.0],
	"electrico": [1, -3.0, 0.05, 5.0], "cuadro_cae": [1, -3.0, 0.0, 5.0], "candado_cae": [1, -5.0, 0.03, 6.0], "generador": [1, -2.0, 0.0, 8.0], "gen_anda": [1, -11.0, 0.0, 3.5],
	"engranajes": [1, -4.0, 0.0, 8.0], "caja_fuerte": [1, -6.0, 0.0, 6.0], "escalera": [1, -5.0, 0.0, 6.0], "puerta_lab": [1, -6.0, 0.0, 6.0], "jeringa": [1, -7.0, 0.0, 4.0],
	"agua_corre": [1, -7.0, 0.03, 6.0], "alarma": [1, -6.0, 0.0, 11.0],
	# escenas
	"pitido_control": [1, -17.0, 0.0, 4.0], "porton_corre": [1, -8.0, 0.0, 6.0], "porton_empuja": [1, -7.0, 0.0, 6.0], "porton_cierra": [1, -3.0, 0.0, 6.0], "furgon": [1, -7.0, 0.0, 6.0],
	"frena": [1, -10.0, 0.0, 6.0], "puerta_abre": [1, -9.0, 0.0, 5.0], "puerta_cierra": [1, -5.0, 0.0, 5.0], "vaiven_abre": [2, -9.0, 0.05, 4.0], "vaiven_bate": [2, -10.0, 0.05, 4.0], "apagon": [1, -5.0, 0.0, 6.0], "lampara_muere": [1, -9.0, 0.05, 6.0],
	# minijuegos y lecciones
	"mini_acierto": [1, -13.0, 0.0, 4.0], "mini_bien": [1, -10.0, 0.0, 4.0],
}
const FILOS := ["cuchillo", "jefe", "escritor", "lider"]        # familias de animación (rig.gd) que pegan con algo que corta

static var _ultima: Dictionary = {}

## El archivo que toca: con varias versiones, nunca la misma dos veces seguidas.
static func ruta(n: String) -> String:
	var v: int = TABLA[n][0]
	if v == 1:
		return "res://audio/sfx/%s.wav" % n
	var i: int = (int(_ultima.get(n, 0)) + randi_range(1, v - 1)) % v
	_ultima[n] = i
	return "res://audio/sfx/%s%d.wav" % [n, i + 1]

static func todos() -> Array:
	var l: Array = []
	for n in TABLA:
		for i in range(TABLA[n][0]):
			l.append("res://audio/sfx/%s%s.wav" % [n, "" if TABLA[n][0] == 1 else str(i + 1)])
	return l

## Un arma del jugador que aplasta en vez de cortar.
static func romo(arma: String) -> bool:
	return arma == "mazo" or arma.begins_with("v_") or arma.begins_with("b_")

## Cómo suena esa arma al pasar por el aire.
static func golpe(arma: String) -> String:
	return "aire" if romo(arma) or arma == "hacha" else "tajo"
