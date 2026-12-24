class_name Guardado
extends Node
## La partida de la historia se guarda sola, para seguirla otro día o después de caer. Hay una, en un archivo aparte del progreso.
## No se guarda en medio de una pelea, de una escena ni jugando entre varios. Terminarla la borra; en Pesadilla, caer también.

const VERSION := 1
const CADA := 45.0           # segundos jugados entre una y otra

var main: Node
var ruta: String = ""
var falta: float = CADA
var hecha: int = -1          # cuándo se guardó la última vez en esta partida, en milisegundos

func setup(m: Node, archivo: String) -> void:
	main = m
	ruta = archivo
	for i in range(m.enemies.size()):        # los que vienen con el mapa: siempre los mismos y en el mismo orden
		m.enemies[i].set_meta("fijo", i)

func _process(delta: float) -> void:
	if not main.started or main.coop != null or not main.jugando():
		return
	falta -= delta
	if falta <= 0.0:
		falta = CADA if guarda() else 1.5

## Pasó algo que sería una pena repetir: se guarda apenas haya calma.
func pronto() -> void:
	falta = minf(falta, 0.6)

func puede() -> bool:
	return main.started and main.coop == null and not main.endless.on and not main.won and not main.player.dead and not main.cine.active \
		and not main.minigame.active and not main.gallery.in_room and not main.gallery.scare.active and main.player.is_on_floor() \
		and (not main.story.alarm or main.story.gate_p >= 1.0) and not main.enemies.any(func(e): return e.alert and not e.dead)

func guarda() -> bool:
	if not puede():
		return false
	var f := FileAccess.open(ruta + ".nueva", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(foto()))
	f.close()                                # recién cuando está entera reemplaza a la anterior
	if DirAccess.rename_absolute(ruta + ".nueva", ruta) != OK:
		return false
	hecha = Time.get_ticks_msec()
	main.hud.guardada()
	return true

func borra() -> void:
	DirAccess.remove_absolute(ruta)

func lee() -> Dictionary:
	if not FileAccess.file_exists(ruta):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return d if d is Dictionary and int(d.get("v", 0)) == VERSION and main.W.dif.has(d.get("dif", "")) else {}

func hay() -> bool:
	return not lee().is_empty()

## "Normal · Planta baja · 23 min"
func resumen() -> String:
	var d: Dictionary = lee()
	if d.is_empty():
		return ""
	return "%s · %s · %s" % [main.W.dif[d.dif].n, d.piso, "%d min" % int(d.t / 60.0) if d.t >= 60.0 else "recién empezada"]

## Cuánto hace que se guardó esta partida, para avisar qué se pierde al salir.
func hace() -> String:
	if hecha < 0:
		return ""
	var s: int = (Time.get_ticks_msec() - hecha) / 1000
	return "hace un momento" if s < 60 else ("hace 1 minuto" if s < 120 else "hace %d minutos" % (s / 60))

func foto() -> Dictionary:
	var p = main.player
	var caidos: Array = []
	for e in main.enemies:
		if e.dead and e.has_meta("fijo"):
			caidos.append([e.get_meta("fijo"), snappedf(e.position.x, 0.01), snappedf(e.position.z, 0.01)])
	return {"v": VERSION, "dif": main.dif, "dif_d": main.dif_d, "t": snappedf(main.play_time, 0.1), "piso": main.floor_name, "bajas": main.kills, "humanos": main.human_kills,
		"caidos": caidos, "llego": main.boss != null and main.boss.process_mode != Node.PROCESS_MODE_DISABLED, "cayo": main.boss_dead,
		"foto": Partida.comun(main), "lenta": main.story.foto_lenta(), "mon": Partida.monedas(main),
		"yo": {"x": snappedf(p.position.x, 0.01), "z": snappedf(p.position.z, 0.01), "giro": snappedf(wrapf(p.yaw, -PI, PI), 0.01), "vida": snappedf(p.hp, 0.1), "tope": p.mhp,
			"mon": p.coins, "arma": p.weapon, "armas": p.owned.keys(), "balas": p.ammo, "mejoras": p.ups, "fuerza": p.str_mul, "vel": p.speed_mul}}

## Deja la escena recién armada como estaba al guardar. Los enemigos que quedaban en pie vuelven a su sitio, tranquilos.
func carga() -> bool:
	var d: Dictionary = lee()
	if d.is_empty():
		return false
	var m: Node = main
	m.started = true
	m.pon_dificultad(str(d.dif), d.dif_d)
	for e in m.enemies:
		e.apply_diff(d.dif_d)
	m.gallery.start(m.dif)
	m.play_time = float(d.t)
	m.kills = int(d.bajas)
	m.human_kills = int(d.humanos)
	Partida.pon(m, d.foto, true)
	m.story.pon(d.lenta, true)
	Partida.pon_monedas(m, d.mon)
	if d.llego and m.boss != null:
		m.cine.ya_llego()
		m.boss_dead = d.cayo == true
		if m.boss_dead:
			m.boss.process_mode = Node.PROCESS_MODE_INHERIT
		else:
			m._boss_ready(true)
	for q in d.caidos:
		if int(q[0]) < m.enemies.size():
			m.borra_enemigo(m.enemies[int(q[0])], Vector3(q[1], 0.0, q[2]))
	m.attic.vuelve()
	var p = m.player
	var y: Dictionary = d.yo
	p.position = Vector3(y.x, 0.05, y.z)
	p.yaw = float(y.giro)
	p.pitch = 0.0
	p.mhp = float(y.tope)
	p.hp = clampf(float(y.vida), p.mhp * 0.5, p.mhp)      # con menos de media vida, seguir sería caer otra vez
	m.hud.ghost = p.hp
	p.coins = int(y.mon)
	for k in y.armas:
		p.owned[k] = true
	for k in y.balas:
		p.ammo[k] = int(y.balas[k])
	for k in y.mejoras:
		p.ups[k] = int(y.mejoras[k])
	p.str_mul = float(y.fuerza)
	p.speed_mul = float(y.vel)
	p.set_weapon(str(y.arma))
	hecha = Time.get_ticks_msec()
	m.hud.say("Sigues donde lo dejaste.", 4.0)
	return true
