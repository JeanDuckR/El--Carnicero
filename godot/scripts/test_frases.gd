extends Node
## Autoprueba de las voces de los jefes:  -- --frases [--shot=carpeta/nombre]
## Deja correr las escenas del capataz y del ático a su ritmo y provoca las demás frases. De cada una mira que suene entera, que mueva la
## boca quien la dice y que tenga su subtítulo. Con --write-movie salida.avi --fixed-fps 30 antes del -- queda grabado cómo se oye.

const LARGO := {"jefe_nadie": 2.55, "jefe_intro": 4.85, "jefe_muchachos": 3.2, "jefe_muere": 5.8, "lider_llega": 4.2, "lider_50": 3.6, "lider_kimey": 2.95, "lider_muere": 2.35}

var main: Node
var fails: int = 0
var reloj: float = 0.0
var oidas: Dictionary = {}                 # frase: {desde, hasta, boca, rig, texto}
var orden: Array = []
var _antes: String = ""

func _check(ok: bool, que: String) -> void:
	print("%s %s" % ["OK   " if ok else "FALLA", que])
	if not ok:
		fails += 1

func _process(delta: float) -> void:
	if main == null:
		return
	reloj += delta
	var f: Frases = main.frases
	if f.cual != "":
		if f.cual != _antes:
			orden.append(f.cual)
			oidas[f.cual] = {"desde": reloj, "hasta": reloj, "boca": 0.0, "rig": is_instance_valid(f.rig), "texto": "", "escena": main.cine.active, "corta": false}
			print("[voz] %.2f %s" % [reloj, f.cual])
		var o: Dictionary = oidas[f.cual]
		o.hasta = reloj
		if is_instance_valid(f.rig):
			o.boca = maxf(o.boca, f.rig.boca)
		var c: Node = main.cine
		if reloj - o.desde > LARGO[f.cual]:           # lo que queda del archivo es silencio
			_antes = f.cual
			return
		o.corta = o.corta or o.escena and not c.active
		o.texto = (c.quien_lbl.text + c.sub_lbl.text) if c.active else (main.hud.msg_quien.text + main.hud.msg_lbl.text)
	_antes = f.cual

func _espera(s: float) -> void:
	var fin: float = reloj + s
	while reloj < fin:
		await get_tree().process_frame

func _hasta(cond: Callable, s: float) -> bool:
	var fin: float = reloj + s
	while reloj < fin and not cond.call():
		await get_tree().process_frame
	return cond.call()

func _foto(n: String) -> void:
	if main.shot_path != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%s.png" % [main.shot_path.trim_suffix(".png"), n])

func _oida(k: String) -> void:
	await _hasta(func(): return main.frases.cual != k, 8.0)
	if not oidas.has(k):
		_check(false, k + ": no sonó")
		return
	var o: Dictionary = oidas[k]
	var dura: float = o.hasta - o.desde
	_check(dura >= LARGO[k] - 0.15, "%s suena entera (%.2f s de %.2f)" % [k, dura, LARGO[k]])
	_check(o.rig and o.boca > 0.3, "%s mueve la boca (%.2f)" % [k, o.boca])
	_check(not o.corta, k + ": la escena no la corta")
	_check(Frases.VOCES.find_key(k).trim_prefix("¿").trim_prefix("¡").left(8) in o.texto, "%s con su subtítulo: %s" % [k, o.texto])

func run(m: Node) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	main = m
	await _espera(0.3)
	for k in Frases.VOCES.values() + ["b2"]:
		_check(ResourceLoader.exists("res://audio/voces/%s.mp3" % k) and Retrato.bocas().voces.has(k), k + ": grabación y boca")
	main.start_game("normal")
	await _espera(0.5)
	main.cine.skip()
	await _espera(0.5)
	var p: Node3D = main.player
	p.mhp = 90000.0
	p.hp = p.mhp
	# ---- la llegada del capataz, sin tocar nada
	main.story.gen = true
	p.global_position = Vector3(15.0, 0.05, 24.0)
	if not await _hasta(func(): return main.cine.active and main.cine.kind == "llegada", 2.0):
		main.escena("llegada", main._boss_ready)
	await _hasta(func(): return main.frases.cual == "jefe_nadie", 14.0)
	await _espera(1.6)
	await _foto("nadie")
	await _oida("jefe_nadie")
	await _hasta(func(): return main.frases.cual == "jefe_intro", 3.0)
	await _espera(2.6)
	await _foto("intro")
	await _oida("jefe_intro")
	await _hasta(func(): return not main.cine.active, 5.0)
	# ---- llama a los suyos
	var b: Node = main.boss
	p.global_position = Vector3(6.0, 0.05, 33.0)
	b.hp = b.max_hp * 0.6
	await _hasta(func(): return main.frases.cual == "jefe_muchachos", 5.0)
	await _oida("jefe_muchachos")
	var n: int = orden.size()
	for e in main.enemies:
		if e.minion and not e.dead:
			e.take_damage(9999.0, p.global_position)
	main.call_suits()
	await _espera(0.4)
	_check(orden.size() == n and main.hud.msg_lbl.text.contains("Muchachos"), "si los llama otra vez enseguida, solo el texto")
	b.take_damage(9999.0, p.global_position)
	await _hasta(func(): return main.frases.cual == "jefe_muere", 3.0)
	await _espera(2.4)
	await _foto("muere")
	await _oida("jefe_muere")
	await _hasta(func(): return not main.cine.active, 5.0)
	await _espera(0.3)
	_check(main.hud.msg_lbl.text.contains("tarjeta") and main.hud.msg_caja.visible, "al volver se lee el aviso de la tarjeta")
	# ---- el ático
	for e in main.enemies.duplicate():
		if not e.dead:
			e.take_damage(9999.0, p.global_position)
	p.global_position = Vector3(5.0, 0.05, 5.0)
	_check(await _hasta(func(): return main.hud.note_open, 6.0), "aparece la hoja clavada")
	await _espera(1.5)
	_check(main.voice.playing and main.hud.retrato._habla and not main.hud.retrato._voz.is_empty(), "la hoja se lee en voz alta, con la caricatura")
	await _foto("hoja")
	await _espera(2.0)
	main.hud.close_note()
	_check(not main.voice.playing, "y se calla al cerrarla")
	p.global_position = Vector3(122.0, 0.05, 6.0)
	await _hasta(func(): return main.frases.cual == "lider_llega", 8.0)
	await _espera(2.6)
	await _foto("llega")
	await _oida("lider_llega")
	await _hasta(func(): return not main.cine.active, 5.0)
	await _espera(1.0)
	_check(orden.count("lider_llega") == 1 and main.frases.cual == "", "al empezar la pelea no la repite")
	var l: Node = main.attic.leader
	l.hp = l.max_hp * 0.45
	await _hasta(func(): return main.frases.cual == "lider_50", 12.0)
	await _oida("lider_50")
	var w: Node = main.attic.writer
	w.sin_paginas()
	w.vuln = true
	w.take_damage(9999.0, p.global_position)
	await _espera(0.2)
	get_tree().paused = true
	await _espera(0.2)
	var donde: float = main.frases.voz.get_playback_position()
	await _espera(0.6)
	_check(main.frases.cual == "lider_kimey" and absf(main.frases.voz.get_playback_position() - donde) < 0.05, "en pausa la frase espera")
	get_tree().paused = false
	await _oida("lider_kimey")
	l.take_damage(9999.0, p.global_position)
	await _hasta(func(): return main.frases.cual == "lider_muere", 3.0)
	await _espera(1.0)
	await _foto("morimos")
	await _oida("lider_muere")
	_check(orden == Frases.VOCES.values(), "las ocho frases, cada una una vez y en orden: %s" % str(orden))
	print("FRASES FALLAS: ", fails)
	get_tree().quit(1 if fails > 0 else 0)
