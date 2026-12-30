extends Node3D
## Carne de Corral (port a Godot). Construye el mapa desde data/world.json (exportado del juego JS).

const WALL_H := 3.2
const EnemyScript := preload("res://scripts/enemy.gd")
const BossScript := preload("res://scripts/boss.gd")
const HazardsScript := preload("res://scripts/hazards.gd")
const AtticScript := preload("res://scripts/attic.gd")
const PlayerScript := preload("res://scripts/player.gd")
const HudScript := preload("res://scripts/hud.gd")
const StoryScript := preload("res://scripts/story.gd")
const MenusScript := preload("res://scripts/menus.gd")
const GalleryScript := preload("res://scripts/gallery.gd")
const CineScript := preload("res://scripts/cine.gd")
const ProgressScript := preload("res://scripts/progress.gd")
const AccountScript := preload("res://scripts/account.gd")
const EndlessScript := preload("res://scripts/endless.gd")
const VERSION := "2.2"
static var boot: String = ""     # qué abrir al recargar la escena: "endless", "lobby", "dif", "historia:normal"... Vacío: la portada
const MinigameScript := preload("res://scripts/minigame.gd")
# cómo empieza el aviso de cada cosa que se arregla con un minijuego
const MINIGAMES := {"Arrancar el generador": "gen", "Abrir el candado": "candado", "Cortar las cadenas": "cadenas", "Accionar el mecanismo": "mecanismo",
	"Forzar el baúl": "baul", "Pasar la tarjeta": "tarjeta", "Destruir las muestras": "muestras", "Girar la válvula": "valvula", "Usar el panel del portón": "panel"}
const ENDINGS := {"fuga": "La fuga", "revolucion": "La revolución", "carnicero": "El carnicero"}
const HUMANOS := ["basic", "club", "navaja", "cuchillo", "mazo", "pistola", "escopeta"]
const CERDOS := ["jefe", "traje", "trajep"]

var W: Dictionary = {}
var walls_data: Array = []
var floors: Array = []
var rumbo := Rumbo.new()       # por dónde caminan los que te persiguen
var _grito: int = -9000        # cuándo gritó el último que te vio
const CALMA := 45.0
const BAJO := 32               # capa de lo que tapa solo a quien está agachado: cajas, mesas, barriles
var calma: float = 0.0         # segundos que quedan del comienzo tranquilo; se acaba antes si alguien se aleja o dispara
var calma_de: Vector3
const SALA_INICIO := Rect2(0.25, 12.25, 7.0, 5.0)      # la Cámara de Carga, hasta la mitad de sus dos puertas
var _adentro: Dictionary = {}  # jugador: todavía no sale de la sala donde empieza; mientras tanto nadie lo descubre
var vaiven: Vaiven             # las puertas de esa sala
var floor_rect: Dictionary = {}
var floor_name: String = ""
var player: CharacterBody3D
var hud: CanvasLayer
var enemies: Array = []
var prisoners: Array = []
var note_nodes: Array = []
var food_nodes: Array = []
var coin_nodes: Array = []
var stair_list: Array = []
var lamps: Array = []
var kills: int = 0
var freed: int = 0
var tip_t: float = 0.0
var lamp_t: float = 0.0
var cur_tip: Dictionary = {}
var cur_food: Node3D = null     # la comida que se puede comer ahora
var cur_note: int = -1
var musica: Musica
var vigila_foco: bool = true        # al pasar a otra ventana, el juego se pone en pausa (al filmar, no)
var quieto: bool = false         # hay un menú, una nota o un minijuego encima
var voice: AudioStreamPlayer
var frases: Frases            # lo que dicen los jefes en voz alta
var sfx_cache: Dictionary = {}
var boss_dead: bool = false
var boss: Node = null
var hazards: Node3D
var huellas: Huellas              # lo que dejan en el piso las pieles de la tienda
var pasos: Pasos                  # cómo suenan los pasos, el corazón y la fábrica
var _trazas: Array = []           # rayas de los disparos que ya se apagaron, para volver a usarlas
var _traza: BoxMesh
var attic: Node
var dif_d: Dictionary = {}     # dificultad en uso, para los que aparecen después
var story: Node3D
var gallery: Node3D
var cine: Node3D
var endless: Node3D
var started: bool = false
var touch_on: bool = false      # celular (o  -- --tactil  en PC)
var touch: CanvasLayer
var mando: Mando
var calidad: Calidad
var only_mando: bool = false
var only_controles: bool = false
var only_notas: bool = false
var only_frases: bool = false
var only_guardado: bool = false
var only_touch: bool = false
var only_speed: bool = false
var only_memoria: bool = false
var progress: CanvasLayer
var account: Node
var guardado: Guardado           # la partida de la historia, para seguirla después
var minigame: CanvasLayer
var play_time: float = 0.0
var human_kills: int = 0
var test_server: String = ""
var env: Environment
var patio_roof: Node3D
var map_node: Node3D           # escenario (modelos/mapa.glb)
var salas: Salas               # decide qué salas se dibujan
var cull_t: float = 0.0
var tope_3d: float = 1.0        # resolución máxima del 3D respecto de la pantalla
var luces_max: int = 5          # lámparas encendidas a la vez
var gente_oculta: bool = false  # solo para medir
var amb_k: float = 0.0         # 0 adentro, 1 al aire libre
var ending: String = ""
var menus: CanvasLayer
var dif: String = "normal"
var won: bool = false
var lamp_mul: float = 1.0
var group_nodes: Dictionary = {}
var doors: Dictionary = {}     # hojas que se mueven al abrir un grupo
var shot_path: String = ""
var anim_dir: String = ""
var views_dir: String = ""
var selftest: bool = false
var only_bosses: bool = false
var only_endless: bool = false
var only_ui: bool = false
var only_coop: String = ""       # "anfitrion" o "invitado": la prueba del cooperativo, en dos procesos
var coop: Coop = null            # la partida entre varios; null si se juega solo

func _ready() -> void:
	var f := FileAccess.open("res://data/world.json", FileAccess.READ)
	W = JSON.parse_string(f.get_as_text())
	walls_data = W.walls
	floors = W.floors
	var args: PackedStringArray = OS.get_cmdline_user_args()
	touch_on = OS.has_feature("mobile") or args.has("--tactil") or args.has("--movil")
	if touch_on:
		_mobile_screen()
		luces_max = 4
	elif anim_dir == "" and not Array(args).any(func(a): return a.begins_with("--animaciones")):
		_ui_scale(1.0)
	Ajustes.prepara(Carga.en_prueba())
	Controles.celular = touch_on
	Ui.vestir()
	_limitador()
	_cantores()
	# los personajes se van leyendo en otros hilos mientras se arma el mapa
	var kinds: Dictionary = {}
	for e in W.en:
		kinds[e.t] = true
	Rig.warm(kinds.keys())
	_environment()
	salas = Salas.new()
	add_child(salas)
	salas.setup()
	_build_floors()
	_build_walls()
	rehace_rumbo()
	_build_lamps()
	_dress()
	player = CharacterBody3D.new()
	player.set_script(PlayerScript)
	player.main = self
	add_child(player)
	var sp: Array = W.spwn[0]
	player.position = Vector3(sp[0], 0.05, sp[1])
	player.yaw = -PI / 2.0
	hud = CanvasLayer.new()
	hud.set_script(HudScript)
	add_child(hud)
	hud.build(self)
	voice = AudioStreamPlayer.new()
	voice.process_mode = Node.PROCESS_MODE_ALWAYS
	voice.bus = "Voces"
	hud.add_child(voice)
	frases = Frases.new()
	add_child(frases)
	frases.setup(self)
	hazards = Node3D.new()
	hazards.set_script(HazardsScript)
	add_child(hazards)
	hazards.setup(self)
	vaiven = Vaiven.new()
	add_child(vaiven)
	vaiven.setup(self)
	huellas = Huellas.new()
	add_child(huellas)
	_spawn_things()
	attic = Node.new()
	attic.set_script(AtticScript)
	add_child(attic)
	attic.setup(self)
	story = Node3D.new()
	story.set_script(StoryScript)
	add_child(story)
	story.setup(self)
	story.gate_visual = group_nodes["porton"][0]
	gallery = Node3D.new()
	gallery.set_script(GalleryScript)
	add_child(gallery)
	gallery.setup(self)
	cine = Node3D.new()
	cine.set_script(CineScript)
	add_child(cine)
	cine.setup(self)
	menus = CanvasLayer.new()
	menus.set_script(MenusScript)
	menus.main = self
	add_child(menus)
	minigame = CanvasLayer.new()
	minigame.set_script(MinigameScript)
	add_child(minigame)
	minigame.setup(self)
	musica = Musica.new()
	add_child(musica)
	musica.setup(self)
	pasos = Pasos.new()
	add_child(pasos)
	pasos.setup(self)
	if args.has("--tiempos"):
		print("arranque: %d ms" % Time.get_ticks_msec())
	for a in OS.get_cmdline_user_args():
		if a == "--selftest":
			selftest = true
		elif a == "--movil":
			only_touch = true
			selftest = true
		elif a == "--guardado":
			only_guardado = true
			selftest = true
		elif a == "--mando":
			only_mando = true
			selftest = true
		elif a == "--controles":
			only_controles = true
			selftest = true
		elif a == "--frases":
			only_frases = true
			selftest = true
		elif a == "--notas":
			only_notas = true
			selftest = true
		elif a == "--endless":
			only_endless = true
			selftest = true
		elif a == "--ritmo":
			only_speed = true
			selftest = true
		elif a == "--memoria":
			only_memoria = true
			selftest = true
		elif a.begins_with("--pantallas="):
			only_ui = true
			selftest = true
		elif a.begins_with("--coop="):
			only_coop = a.substr(7)
			selftest = true
		elif a == "--jefes":
			only_bosses = true
			selftest = true
		elif a.begins_with("--animaciones="):
			anim_dir = a.substr(14)
			selftest = true    # no toca el progreso real
		elif a.begins_with("--vistas="):
			views_dir = a.substr(9)
			selftest = true    # no toca el progreso real
		elif a.begins_with("--shot="):
			shot_path = a.substr(7)
		elif a.begins_with("--srv="):
			test_server = a.substr(6)
	_saves()
	if not selftest or (only_speed and not args.has("--fija")):      # en las pruebas, siempre a resolución completa
		calidad = Calidad.new()
		add_child(calidad)
		calidad.setup(self, tope_3d, 0.45 if touch_on else 0.62)
	endless = Node3D.new()
	endless.set_script(EndlessScript)
	add_child(endless)
	endless.setup(self, ("user://prueba_" if selftest else "user://") + "endless.json")
	endless.apply_looks()
	if touch_on:
		touch = CanvasLayer.new()
		touch.set_script(load("res://scripts/touch.gd"))
		add_child(touch)
		touch.setup(self)
		hud.touch_layout()
		if args.has("--tactil"):
			Input.set_emulate_touch_from_mouse(true)
	mando = Mando.new()
	add_child(mando)
	mando.setup(self)
	var b: String = boot
	boot = ""
	if Red.uno != null:
		oye_red()
	if Red.hay() and Red.uno.por_empezar:
		_empieza_coop()
	elif not selftest:
		if b == "endless":
			endless.start()
		elif b == "lobby":
			endless.ui.lobby()
		elif b == "dif":
			menus.difficulty()
		elif b == "sala" and Red.hay():
			menus.coop.sala()
		elif b == "continuar" and guardado.hay():
			menus.close()
			guardado.carga()
		elif b.begins_with("historia:"):
			menus.close()
			guardado.borra()
			start_game(b.trim_prefix("historia:"))
		else:
			menus.inicio()
	if selftest:
		var vigia: Node = load("res://scripts/test_vigia.gd").new()
		vigia.dice = func(): return _paso + " | " + (_out[-1] if not _out.is_empty() else "")
		add_child(vigia)
		if anim_dir != "":
			var ta := Node3D.new()
			ta.set_script(load("res://scripts/test_rig.gd"))
			add_child(ta)
			ta.run.call_deferred(self, anim_dir)
		elif only_endless or only_touch or only_speed or only_memoria or only_ui or only_mando or only_controles or only_notas or only_frases or only_guardado or only_coop != "":
			var cual: String = "endless"
			for q in [[only_ui, "ui"], [only_speed, "ritmo"], [only_memoria, "memoria"], [only_touch, "touch"], [only_notas, "notas"], [only_frases, "frases"], [only_mando, "mando"], [only_controles, "controles"], [only_guardado, "guardado"], [only_coop != "", "coop"]]:
				if q[0]:
					cual = q[1]
			var t: Node = load("res://scripts/test_%s.gd" % cual).new()
			add_child(t)
			t.run.call_deferred(self)
		else:
			call_deferred("_views" if views_dir != "" else "_run_selftest")

# progreso y cuenta. La autoprueba usa archivos aparte para no tocar los del jugador.
func _saves() -> void:
	var pre: String = "user://prueba_" if selftest else "user://"
	if selftest:
		DirAccess.remove_absolute(pre + "endless.json")
		DirAccess.remove_absolute(pre + "progreso.json")
		DirAccess.remove_absolute(pre + "cuenta.json")
		if boot != "continuar":
			DirAccess.remove_absolute(pre + "partida.json")
	guardado = Guardado.new()
	add_child(guardado)
	guardado.setup(self, pre + "partida.json")
	progress = CanvasLayer.new()
	progress.set_script(ProgressScript)
	add_child(progress)
	progress.setup(self, pre + "progreso.json")
	account = Node.new()
	account.set_script(AccountScript)
	add_child(account)
	account.setup(self, pre + "cuenta.json")
	if selftest:
		account.server = test_server
	account.changed.connect(func(): menus.account_status())
	account.rebuild.connect(func():
		if menus.kind == "cuenta":
			menus.account())

# La interfaz está dibujada para 1280x720 y se agranda con la ventana (el 3D no cambia).
func _ui_scale(k: float) -> void:
	Ui.escala(get_window(), k)

# En celular: la interfaz se escala a la pantalla y el 3D se dibuja a menor resolución.
func _mobile_screen() -> void:
	_ui_scale(1.25)                   # letra más grande: la pantalla es chica
	var w: Window = get_window()
	if OS.has_feature("mobile"):
		tope_3d = clampf(720.0 / maxf(1.0, float(w.size.y)), 0.5, 1.0)
		w.scaling_3d_scale = tope_3d
		w.msaa_3d = Viewport.MSAA_DISABLED
		Engine.max_fps = 60

func set_boot(mode: String) -> void:
	boot = mode

## Ya hay una partida en la escena: para empezar otra hay que recargarla.
func player_started() -> bool:
	return started or endless.on

## Detiene el juego mientras hay algo encima. Entre varios la partida sigue: solo se queda quieto el que abrió algo.
func pausa(si: bool) -> void:
	quieto = si
	get_tree().paused = si and (coop == null or won)
	if si and coop != null:
		player.guard(false)

## Se está jugando, sin nada encima.
func jugando() -> bool:
	return not quieto and not get_tree().paused and not menus.is_open() and not hud.note_open and not minigame.active \
		and not cine.active and not gallery.scare.active and not player.dead and not won and (coop == null or coop.listo)

## El jugador movió algo en Ajustes: lo que no se lee solo en cada cuadro se acomoda aquí.
func ajuste_cambio(k: String) -> void:
	match k:
		"vision":
			player.cam.fov = float(Ajustes.v.vision)
		"calidad":
			if calidad != null:
				calidad.modo(Ajustes.v.calidad)
		"letra":
			hud.letra()
			cine.letra()
		"diseno", "botones", "palancas", "fijar":
			controles_nuevos()

## Cambió con qué se hace algo: lo que dibuja o nombra teclas y botones se vuelve a armar.
func controles_nuevos() -> void:
	mando.refresca()
	if touch != null:
		touch.acomoda()

func start_game(k: String) -> void:
	started = true
	var d: Dictionary = W.dif[k].duplicate()
	if progress.pj_on() and manda():
		# modo pajero: enemigos más fuertes y menos vida
		d.dmg = float(d.dmg) * 1.4
		d.hp = float(d.hp) * 1.3
		d.spd = float(d.spd) * 1.12
		d.php = round(float(d.php) * 0.8)
	pon_dificultad(k, d)
	for e in enemies:
		e.apply_diff(d)
	gallery.start(k)
	hud.say("Hoy eres Javier Simpape, operario 47. Sobrevive. Lee las notas. Rescata a los prisioneros.", 6.0)

## Partida nueva desde el menú: primero la escena que cuenta la historia.
func empieza_historia(k: String) -> void:
	start_game(k)
	cine.play("inicio", _ya_empieza)

func _ya_empieza() -> void:
	calma = CALMA
	calma_de = player.global_position
	if coop != null:
		entro()
	else:
		hud.say("Hoy eres Javier Simpape, operario 47. Lee las notas y rescata a los prisioneros. En esta sala nadie te ve: mira por las puertas antes de salir.", 8.0)

func pon_dificultad(k: String, d: Dictionary) -> void:
	dif = k
	dif_d = d
	player.mhp = float(d.php)
	player.hp = player.mhp
	hud.ghost = player.hp

# ---------------------------------------------------------------- jugar entre varios (coop.gd y red.gd)
# Jugando solo, todo esto pasa derecho: "manda" es siempre verdad y no hay a quién contarle nada.

## Esta pantalla decide lo que pasa en el mundo.
func manda() -> bool:
	return coop == null or coop.host

## Todos los que juegan; el de esta pantalla va primero.
func jugadores() -> Array:
	return [player] if coop == null else [player] + coop.presentes()

## Cada jugador tiene una clave que no cambia aunque se corte y vuelva. Jugando solo es 0.
func clave_de(p: Node) -> int:
	return 0 if coop == null else (coop.yo if p == player else p.clave)

func jugador(clave: int) -> Node3D:
	return player if coop == null else coop.de_clave(clave)

## A quién persigue un enemigo.
func presa(e: Node) -> CharacterBody3D:
	if coop == null:
		e.presa = player
	else:
		coop.elige_presa(e)
	return e.presa

## Algo que se ve o se oye en todas las pantallas: "tracer", "disparo", "play3d"... (los nombres de Coop.ECOS).
func eco(que: String, a: Array) -> void:
	callv(que, a)
	if coop != null and coop.host:
		coop.eco(que, a)

## Algo que hace este jugador y que los demás ven.
func cuento(q: Array) -> void:
	if coop != null:
		coop.cuenta(q)

## Cambia el mundo para todos: abrir una puerta, tomar algo, comer. Los invitados se lo piden al anfitrión.
func hace(que: String, a: Array = []) -> void:
	if manda():
		haz(que, a, clave_de(player))
	else:
		coop.pide(["haz", que, Coop.cod(a)])

func haz(que: String, a: Array, quien: int) -> void:
	if won or endless.on:
		return
	guardado.pronto()
	if not story.haz(que, a, quien):
		match que:
			"preso":
				var i: int = clampi(int(a[0]), 0, prisoners.size() - 1)
				if not prisoners[i].freed:
					player.coins += 3
					libera(i, jugador(quien))
			"come":
				var i: int = clampi(int(a[0]), 0, food_nodes.size() - 1)
				if food_nodes[i].visible:
					food_nodes[i].visible = false
					if quien == clave_de(player):
						comio(i)
					else:
						coop.red.avisa(["comiste", i], jugador(quien).red_id)
	if coop != null:
		coop.cuenta_ya()

## Una cinemática que ven todos.
func escena(k: String, despues: Callable = Callable()) -> void:
	if cine.active:                  # antes de avisar: su final no puede cortar la nueva en las otras pantallas
		cine.stop()
	if coop != null:
		coop.escena(k)
		cierra_todo()
	cine.play(k, despues)

## Cierra lo que haya encima: empieza una cinemática, o te bajaron.
func cierra_todo() -> void:
	if minigame.active:
		minigame.close(false)
	if hud.note_open:
		hud.close_note()
	if hud.paused_menu:
		hud.toggle_pause()
	if menus.is_open():
		menus.close()
	if touch != null:
		touch.release_all()

## Compra. Las monedas son del equipo, así que entre varios lo aprueba el anfitrión. hecho() corre si alcanzaron.
func paga(precio: int, hecho: Callable) -> void:
	if coop != null:
		coop.paga(precio, hecho)
	elif player.coins >= precio:
		player.coins -= precio
		hecho.call()

func oye_red() -> void:
	Red.pide()
	if not Red.uno.cambio.is_connected(_red_cambio):
		Red.uno.cambio.connect(_red_cambio, CONNECT_DEFERRED)      # llega en medio de la lectura de un mensaje

var _saliendo: bool = false
func _red_cambio() -> void:
	var r: Red = Red.uno
	if _saliendo or r == null:
		return
	if r.por_empezar:
		if player_started():             # ya hay una partida en la escena
			_saliendo = true
			set_boot("coop")
			restart()
		else:
			_empieza_coop()
		return
	if coop != null:
		if r.fase == "":
			_sin_sala(r.error)
		elif not r.empezada:
			_saliendo = true
			set_boot("sala")
			restart()
	else:
		menus.coop.cambio()

func _empieza_coop() -> void:
	var r: Red = Red.uno
	r.por_empezar = false
	menus.close()
	coop = Coop.new()
	add_child(coop)
	coop.setup(self, r)
	if r.modo == "endless":
		endless.start()
	else:
		start_game(r.modo if W.dif.has(r.modo) else "normal")
	player.position = coop.lugar(coop.puesto)
	coop.empieza()
	if r.escena and not r.tarde:                # empiezan todos juntos: la escena espera a oscuras al que todavía está cargando
		cine.play("inicio", _ya_empieza)
	elif coop.host:
		entro()

## Ya se está adentro, con el mundo igual al del anfitrión.
func entro() -> void:
	var n: int = 1 + coop.companeros.size()
	var t: String = ("Sala %s · " % Red.uno.codigo if not Red.uno.en_wifi else "") + ("%d jugadores." % n if n > 1 else "todavía no hay nadie más.")
	if Red.uno.tarde and not coop.host:
		t = "Entraste a una partida que ya había empezado. " + t
	hud.say(t + (" Las monedas son del equipo. Si caes, un compañero puede levantarte." if not endless.on else " Si caes, un compañero te levanta, o te levantas solo al terminar la oleada."), 7.0)

## Se cerró la sala o se cortó la conexión. El anfitrión sigue jugando solo; a los demás se les termina.
func _sin_sala(por: String) -> void:
	var era_mia: bool = coop.host
	if era_mia and not coop.perdida and not won:
		coop.sigue_solo()
		if quieto:
			pausa(true)
		hud.say("Se cortó la conexión: sigues tú solo.", 5.0)
		if player.dead:
			on_player_dead()
		return
	if won and cine.active:              # que termine de ver el final
		return
	cierra_todo()
	menus.coop.fin(por if por != "" else "Se cerró la sala.")
	get_tree().paused = true

# ---------------------------------------------------------------- mundo
func _environment() -> void:
	var we := WorldEnvironment.new()
	env = Est.ambiente()
	RenderingServer.frame_pre_draw.connect(_match_background)
	we.environment = env
	add_child(we)

## Donde no hay paredes se ve la niebla.
func _match_background() -> void:
	var k: float = 1.0 / env.background_energy_multiplier
	env.background_color = Color(env.fog_light_color.r * k, env.fog_light_color.g * k, env.fog_light_color.b * k)

func _body_box(parent: Node, pos: Vector3, size: Vector3, m: Material, layer: int) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.collision_layer = layer
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	if m != null:                    # sin material es solo para chocar: no se dibuja
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.material_override = m
		sb.add_child(mi)
	parent.add_child(sb)
	return sb

func _build_floors() -> void:
	var cols := [Color(0.2, 0.19, 0.18), Color(0.17, 0.2, 0.15), Color(0.12, 0.11, 0.12), Color(0.24, 0.12, 0.12), Color(0.2, 0.15, 0.1)]
	var node := Node3D.new()
	node.name = "Pisos"
	add_child(node)
	for i in range(floors.size()):
		var fl: Dictionary = floors[i]
		var c: Color = cols[i % cols.size()]
		var m := Figure.mat(c, 0.95)
		_body_box(node, Vector3(fl.x + fl.w / 2.0, -0.2, fl.z + fl.d / 2.0), Vector3(fl.w + 2.0, 0.4, fl.d + 2.0), m, 1)
		var cm := Figure.mat(c.darkened(0.35), 1.0)
		var roof := _body_box(node, Vector3(fl.x + fl.w / 2.0, WALL_H + 0.2, fl.z + fl.d / 2.0), Vector3(fl.w + 2.0, 0.4, fl.d + 2.0), cm, 1)
		if fl.n == "Patio":
			patio_roof = roof

func _build_walls() -> void:
	var node := Node3D.new()
	node.name = "Paredes"
	add_child(node)
	var wall_m := Figure.mat(Color(0.5, 0.52, 0.46), 0.85)
	var wall_m2 := Figure.mat(Color(0.45, 0.42, 0.38), 0.85)
	var low_m := Figure.mat(Color(0.36, 0.25, 0.17), 0.8)
	var lin_m := Figure.mat(Color(0.3, 0.3, 0.3), 0.7)
	var metal_m := Figure.mat(Color(0.34, 0.37, 0.4), 0.35)
	for i in range(walls_data.size()):
		var w: Dictionary = walls_data[i]
		var r: Array = w.r
		var h: float = WALL_H
		var y0: float = 0.0
		var m: Material = wall_m if (i % 2 == 0) else wall_m2
		var layer: int = 1
		if w.l == 1:
			y0 = 1.15
			m = lin_m
		elif w.h != null:
			h = float(w.h)
			m = low_m
			layer = 8 | BAJO if h <= 1.15 else 1
		var size := Vector3(r[2], h - y0, r[3])
		var g: String = w.g
		if g == "lab" or g == "porton" or g == "casetapuerta":
			m = metal_m
		var sb := _body_box(node, Vector3(r[0] + r[2] / 2.0, y0 + (h - y0) / 2.0, r[1] + r[3] / 2.0), size, m, layer)
		if g == "":
			continue
		if not group_nodes.has(g):
			group_nodes[g] = []
		group_nodes[g].append(sb)
		if g == "reja" or g == "porton":
			# reja: barrotes en vez de bloque sólido (se ve y se dispara a través)
			sb.collision_layer = 8 if g == "reja" else 1
			sb.get_child(1).visible = false
			var along_x: bool = r[2] >= r[3]
			var length: float = r[2] if along_x else r[3]
			var n: int = int(length / 0.2)
			for b in range(n + 1):
				var off: float = -length / 2.0 + b * length / maxf(1.0, n)
				Figure.box(sb, Vector3(0.04, h, 0.04), Vector3(off, 0, 0) if along_x else Vector3(0, 0, off), metal_m)
			for yy in [-0.8, 0.8]:
				Figure.box(sb, Vector3(r[2] if along_x else 0.05, 0.06, 0.05 if along_x else r[3]), Vector3(0, yy, 0), metal_m)
		elif g == "agua":
			# el agua se dibuja en story.gd; esto solo bloquea el paso
			sb.collision_layer = 8
			sb.get_child(1).visible = false

# texturas y modelos del original encima de las cajas de colisión
func _dress() -> void:
	map_node = Est.vestir(load("res://modelos/mapa.glb").instantiate())
	map_node.name = "Mapa"
	(Est.mat("s_cielo") as StandardMaterial3D).albedo_color = Color.WHITE      # los finales lo tiñen
	add_child(map_node)
	salas.mapa = map_node
	for body in get_node("Pisos").get_children():
		Art.hide_visuals(body)
	for body in get_node("Paredes").get_children():
		Art.hide_visuals(body)
	for body in group_nodes["reja"]:
		var w: Array = _wall_size(body)
		_hang_door(body, Est.pieza("reja"), 0.0 if w[0] >= w[1] else 90.0, Vector3(maxf(w[0], w[1]) / 2.0, 1, 1))
	_hang_door(group_nodes["porton"][0], Est.pieza("porton"), 0.0)
	var hut: Node3D = Est.pieza("caseta_puerta")
	for c in hut.get_children():
		c.position.x += 0.80          # bisagra a un lado
	_hang_door(group_nodes["casetapuerta"][0], hut, -90.0)
	hut.position.z -= 0.80
	doors["casetapuerta"] = hut
	var lab: Node3D = Est.pieza("lab_puerta")
	doors["lab"] = Est.bisagra(lab, "hoja")
	doors["lector"] = Est.bisagra(lab, "lector")
	doors.lector.position.z = 0.25     # en la cara de la pared, no en el medio
	_hang_door(group_nodes["lab"][0], lab, 0.0)

func _wall_size(body: Node3D) -> Array:
	var s: Vector3 = (body.get_child(0) as CollisionShape3D).shape.size
	return [s.x, s.z]

## Cuelga una puerta (hecha con el piso en y=0 y mirando al sur) en su caja de choque.
func _hang_door(body: Node3D, model: Node3D, deg: float, esc: Vector3 = Vector3.ONE) -> void:
	model.rotation_degrees.y = deg
	model.scale = esc
	model.position = Vector3(0, -body.position.y, 0)
	body.add_child(model)

## ya = sin el movimiento: la partida se está cargando.
func open_group(g: String, ya: bool = false) -> void:
	for sb in group_nodes.get(g, []):
		sb.collision_layer = 0
		var tw: Tween = null
		match g:
			"reja":          # sube y se guarda en el techo
				tw = create_tween()
				tw.tween_property(sb, "position:y", sb.position.y + 2.72, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
				tw.tween_callback(sb.hide)
			"lab":           # corredera: entra en la pared
				tw = create_tween()
				tw.tween_property(doors.lab, "position:x", 1.96, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
				for mi in Art.meshes(doors.lector):
					if String(mi.name).contains("luz_roja"):
						mi.material_override = Est.mat("luz_verde")
			"casetapuerta":
				tw = create_tween()
				tw.tween_property(doors.casetapuerta, "rotation:y", doors.casetapuerta.rotation.y - PI / 2.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				hoja_abierta([19.62, 22.15, 1.5, 0.09], 2.5)
			"porton":
				pass
			_:
				sb.visible = false
		if ya and tw != null:
			tw.custom_step(60.0)
	walls_data = walls_data.filter(func(w): return w.get("g", "") != g)
	rehace_rumbo()

## La hoja de una puerta que giró sobre su bisagra tampoco se atraviesa: queda como una pared más. r = [x, z, ancho, fondo].
func hoja_abierta(r: Array, alto: float) -> void:
	walls_data = walls_data + [{"r": r, "h": null, "g": ""}]
	_body_box(self, Vector3(r[0] + r[2] / 2.0, alto / 2.0, r[1] + r[3] / 2.0), Vector3(r[2], alto, r[3]), null, 1)

## Por dónde se puede caminar ahora: se vuelve a calcular al abrir una puerta.
func rehace_rumbo() -> void:
	var w: Array = walls_data.duplicate()
	if story == null or not story.mech:
		w.append({"r": W.door})              # la puerta del patio no está entre las paredes
	if cine != null and cine.van_body != null:
		w.append({"r": cine.CAMION})
	rumbo.rehace(floors, w)

func set_power(on: bool) -> void:
	lamp_mul = 1.45 if on else 1.0

func _point_in_wall(x: float, z: float) -> bool:
	for w in walls_data:
		var r: Array = w.r
		if x > r[0] - 0.4 and x < r[0] + r[2] + 0.4 and z > r[1] - 0.4 and z < r[1] + r[3] + 0.4:
			return true
	return false

## Las lámparas se ven en mapa.glb; aquí van solo las luces, en el mismo lugar (herramientas/estructuras/mapa.py).
func _build_lamps() -> void:
	var node := Node3D.new()
	node.name = "Lamparas"
	add_child(node)
	var f := FileAccess.open("res://data/lamparas.json", FileAccess.READ)
	for d in JSON.parse_string(f.get_as_text()):
		var l := OmniLight3D.new()
		l.position = Vector3(d.x, d.y, d.z)
		l.omni_range = d.r
		l.light_energy = d.e
		l.light_color = Color(d.c[0], d.c[1], d.c[2])
		l.visible = false
		node.add_child(l)
		lamps.append({"l": l, "x": d.x, "z": d.z, "e": d.e, "c": l.light_color, "ph": randf() * 10.0, "s": salas.de(d.x, d.z)})

func _spawn_things() -> void:
	var node := Node3D.new()
	node.name = "Cosas"
	add_child(node)
	for e in W.en:
		var st: Dictionary = W.wp.get(e.t, W.wp["basic"])
		var en := CharacterBody3D.new()
		en.set_script(BossScript if e.t == "jefe" else EnemyScript)
		add_child(en)
		en.setup(self, e.t, st, Vector3(e.x, 0.05, e.z))
		enemies.append(en)
		if e.t == "jefe":
			boss = en
			en.visible = false
			en.collision_layer = 0
			en.process_mode = Node.PROCESS_MODE_DISABLED
	# las notas descansan en el mueble que tengan debajo o en el piso (alturas calculadas por interior.py)
	var tops: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/apoyos.json")).notas
	for i in range(W.notes.size()):
		var n: Dictionary = W.notes[i]
		var mi: Node3D = Est.pieza("nota")
		mi.scale = Vector3.ONE * 1.35
		mi.position = Vector3(n.x, float(tops[i]) + 0.012, n.z)
		mi.rotation.y = float(i) * 1.3
		var glow := Est.halo(Color(0.42, 0.36, 0.20), 0.62)
		glow.position.y = 0.06
		mi.add_child(glow)
		mi.set_meta("idx", i)
		node.add_child(mi)
		note_nodes.append(mi)
		salas.cuelga(mi, true)
	for fo in W.foods:
		var n3 := Node3D.new()
		var copy: Node3D = Est.trozo("comida", {"lettuce": "lechuga", "apple": "manzana", "orange": "naranja", "banana": "platano"}[fo.k])
		copy.position = Vector3(0, -0.158, 0)
		copy.scale = Vector3.ONE * 1.25
		n3.add_child(copy)
		n3.rotation.y = randf() * TAU
		n3.position = Vector3(fo.x, 0.16, fo.z)
		n3.set_meta("kind", fo.k)
		node.add_child(n3)
		food_nodes.append(n3)
		salas.cuelga(n3, true)
	for c in W.coins:
		_coin(Vector3(c.x, 0.5, c.z))
	for c in W.caps:
		var fig := Figure.build("preso")
		fig.look = player
		fig.position = Vector3(c.x, 0.0, c.z)
		fig.rotation.y = randf() * TAU
		node.add_child(fig)
		salas.cuelga(fig)
		var cage: Node3D = Est.pieza("jaula")
		var gate: Node3D = Est.bisagra(cage, "puerta", Vector3(-0.635, 0, 0.72))
		cage.position = Vector3(c.x, 0.0, c.z)
		cage.rotation_degrees.y = _open_side(c.x, c.z)
		node.add_child(cage)
		salas.cuelga(cage)
		prisoners.append({"node": fig, "freed": false, "cage": gate})
	# pintura en el piso al pie de cada escalera
	for s in W.stairs:
		stair_list.append(s)
		var up: bool = s.id == "up" or s.id == "attic" or String(s.get("l", "")).begins_with("Subir")
		var pad := Est.calca("s_flecha", 1.15, 1.15, Rect2(0.0 if up else 0.5, 0, 0.5, 1))
		pad.position = Vector3(s.x, 0.016, s.z)
		pad.rotation_degrees.y = _open_side(s.x, s.z)
		node.add_child(pad)

## Hacia qué lado hay más espacio libre (0 sur, 90 este, 180 norte, -90 oeste).
func _open_side(x: float, z: float) -> float:
	var best: float = -1.0
	var out: float = 0.0
	for o in [[0.0, 0, 1], [90.0, 1, 0], [180.0, 0, -1], [-90.0, -1, 0]]:
		var d: float = 0.8
		while d < 3.0 and not _point_in_wall(x + o[1] * d, z + o[2] * d):
			d += 0.2
		if d > best + 0.01:
			best = d
			out = o[0]
	return out

# ---------------------------------------------------------------- enemigos que aparecen durante la partida
func spawn_enemy(kind: String, pos: Vector3, minion: bool = false) -> CharacterBody3D:
	var en: CharacterBody3D = pone_enemigo(kind, pos)
	en.minion = minion
	if coop != null:
		coop.nacio(en)
	return en

## Lo pone en el mapa y nada más. En la pantalla de un invitado lo mueve después el anfitrión.
func pone_enemigo(kind: String, pos: Vector3, elite: bool = false, callado: bool = false) -> CharacterBody3D:
	if endless.on:
		return endless.pone(kind, pos, endless.stats(kind), elite, callado)
	var en := CharacterBody3D.new()
	en.set_script(BossScript if kind == "lider" or kind == "escritor" else EnemyScript)
	add_child(en)
	en.setup(self, kind, W.wp.get(kind, W.wp["basic"]), pos)
	if not dif_d.is_empty():
		en.apply_diff(dif_d)
	enemies.append(en)
	if kind == "escritor":
		attic.writer = en
	elif kind == "lider":
		attic.leader = en
	if not callado:
		hazards.puff(pos + Vector3(0, 0.5, 0), 8)
	return en

## Uno que murió antes de que este jugador entrara: queda contado, pero no se ve.
func borra_enemigo(e: Node, pos: Vector3) -> void:
	if coop != null:
		coop.en.erase(e.id)
	e.position = pos
	e.dead = true
	e.collision_layer = 0
	e.visible = false
	e.model.set_process(false)
	if e.has_method("sin_paginas"):
		e.sin_paginas()

## Un jefe que se va sin pelear.
func quita(e: Node) -> void:
	enemies.erase(e)
	if coop != null:
		coop.quita(e)
	e.leave()

## Cuántos refuerzos de estos tipos siguen vivos.
func minions(kinds: Array) -> int:
	var n := 0
	for e in enemies:
		if e.minion and not e.dead and kinds.has(e.kind):
			n += 1
	return n

# los dos cerdos de traje del capataz
func call_suits() -> void:
	if minions(["traje", "trajep"]) >= 4:
		return
	boss._todos("_dice", ["Capataz Zahir Robinson: \"¡Muchachos! Encárguense del cuarenta y siete.\"", 5.0])
	for s in [[13.1, 34.7, "trajep"], [16.6, 34.7, "traje"]]:
		spawn_enemy(s[2], Vector3(s[0], 0.05, s[1]), true).alert = true

# refuerzos de los jefes del ático, alrededor de quien los llama
func call_rebels(who: Node3D, kinds: Array) -> int:
	var made := 0
	var from: Vector3 = who.global_position + Vector3(0, 0.9, 0)
	for k in kinds:
		for tries in range(14):
			var a: float = randf() * TAU
			var r: float = 2.6 + randf() * 2.6
			var p: Vector3 = who.global_position + Vector3(sin(a) * r, 0, cos(a) * r)
			if p.x < attic.AX + 0.8 or p.x > attic.AX + 29.2 or p.z < 0.8 or p.z > 19.2:
				continue
			# que no quede dentro de una pared ni al otro lado
			var far: Vector3 = from + (p - who.global_position) * (1.0 + 0.5 / r)
			var q := PhysicsRayQueryParameters3D.create(from, far, 1 | 8)
			if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
				continue
			var e := spawn_enemy(k, Vector3(p.x, 0.05, p.z), true)
			e.alert = true
			hazards.steam(Vector3(p.x, 0.3, p.z), 6, Color(0.06, 0.02, 0.02))
			made += 1
			break
	return made

# ---------------------------------------------------------------- sonido
## Varios disparos o golpes juntos se pasan del máximo y suenan rotos: esto baja solo esos picos.
func _limitador() -> void:
	if AudioServer.get_bus_effect_count(0) == 0:      # la escena se vuelve a cargar en cada partida y el efecto queda puesto
		var l := AudioEffectHardLimiter.new()
		l.ceiling_db = -0.5
		AudioServer.add_bus_effect(0, l)

func _stream(path: String) -> AudioStream:
	if not sfx_cache.has(path):
		sfx_cache[path] = load(path)
	return sfx_cache[path]

# Reproductores que se turnan. Antes se creaba y se borraba uno por cada sonido, y en las peleas grandes son decenas por segundo.
const TURNOS := {"juego": 12, "menu": 6, "lugar": 20}      # se callan con la pausa · suenan siempre · tienen un lugar en el mundo
var _coro: Dictionary = {}
var _turno: Dictionary = {}

func _cantores() -> void:
	for k in TURNOS:
		_coro[k] = []
		_turno[k] = 0
		for i in range(TURNOS[k]):
			var p: Node = AudioStreamPlayer3D.new() if k == "lugar" else AudioStreamPlayer.new()
			p.bus = "Efectos" if k == "menu" else "Sala"
			if k == "menu":
				p.process_mode = Node.PROCESS_MODE_ALWAYS
			if k == "lugar":
				p.max_distance = 30.0
			add_child(p)
			_coro[k].append(p)

# el que esté callado; si todos cantan, el que empezó primero
func _libre(k: String) -> Node:
	var l: Array = _coro[k]
	for i in range(l.size()):
		var j: int = (_turno[k] + i) % l.size()
		if not l[j].playing:
			_turno[k] = (j + 1) % l.size()
			return l[j]
	var q: int = _turno[k]
	_turno[k] = (q + 1) % l.size()
	return l[q]

func _canta(s: AudioStream, db: float = 0.0, tono: float = 1.0, coro: String = "juego") -> void:
	var p: AudioStreamPlayer = _libre(coro)
	p.stream = s
	p.volume_db = db
	p.pitch_scale = tono
	p.play()

func _canta3d(s: AudioStream, pos: Vector3, db: float = 0.0, unidad: float = 4.0, tono: float = 1.0) -> void:
	var p: AudioStreamPlayer3D = _libre("lugar")
	p.stream = s
	p.global_position = pos
	p.volume_db = db
	p.unit_size = unidad
	p.pitch_scale = tono
	p.play()

func play3d(path: String, pos: Vector3, db: float = 0.0, tono: float = 1.0) -> void:
	_canta3d(_stream(path), pos, db, 4.0, tono)

## Un sonido de audio/sfx que suena igual en los dos oídos.
func sfx(nombre: String, db: float = 0.0, tono: float = 1.0) -> void:
	_canta(_stream("res://audio/sfx/%s.wav" % nombre), db, tono)

## Un sonido de sonidos.gd que se oye igual en los dos oídos. coro = "menu": suena también con el juego en pausa.
func suena(n: String, db: float = 0.0, tono: float = 1.0, coro: String = "juego") -> void:
	var q: Array = Sonidos.TABLA[n]
	_canta(_stream(Sonidos.ruta(n)), q[1] + db, tono * randf_range(1.0 - q[2], 1.0 + q[2]), coro)

## El mismo, pero desde un lugar del mundo.
func suena_en(n: String, pos: Vector3, db: float = 0.0, tono: float = 1.0) -> void:
	var q: Array = Sonidos.TABLA[n]
	_canta3d(_stream(Sonidos.ruta(n)), pos, q[1] + db, q[3], tono * randf_range(1.0 - q[2], 1.0 + q[2]))

## El de algo que suena mientras dura (el generador, una hoguera, un torbellino): va colgado de ese algo.
func suena_siempre(quien: Node3D, ruta: String, db: float, unidad: float, hasta: float = 34.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = _stream(ruta)
	p.bus = "Sala"
	p.volume_db = db
	p.unit_size = unidad
	p.max_distance = hasta
	quien.add_child(p)
	p.play()
	return p

## Lo que hace otro jugador, en el lugar donde está.
func sfx_lejos(nombre: String, pos: Vector3) -> void:
	_canta3d(_stream("res://audio/sfx/%s.wav" % nombre), pos, -4.0)

func sfx_ui(n: String) -> void:
	suena(n, 0.0, 1.0, "menu")

## Tu golpe llegó. como = el arma; nada si fue una magia, que ya hizo su propio ruido.
func sfx_hit(e: Node3D, como: String = "") -> void:
	hud.acierto()
	Mando.vibra(0.25, 0.10, 0.09)
	if como != "":
		suena_en("porrazo" if Sonidos.romo(como) else "carne", e.global_position)
	se_queja(e)

## Se queja el que recibió el golpe: los humanos gritan y los cerdos gruñen.
func se_queja(e: Node3D, db: float = -5.0) -> void:
	var k: String = str(e.get("kind"))
	if k in CERDOS:
		suena_en("me_duele", e.global_position, db + 10.0, 0.72 if k == "jefe" else 0.88)
	else:
		play3d("res://audio/sfx/dolor.mp3", e.global_position, db, randf_range(0.92, 1.08))

func sfx_shot(pos: Vector3, escopeta: bool = false) -> void:
	suena_en("tiro_escopeta" if escopeta else "tiro_pistola", pos)

# ---------------------------------------------------------------- consultas
func has_los(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | Vaiven.VISTA)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

## ¿Desde esos ojos se ve a ese jugador? Agachado, también lo tapan las cajas, las mesas y los barriles.
func a_la_vista(ojos: Vector3, pl: Node3D) -> bool:
	if pl.get("crouching") != true:
		return has_los(ojos, pl.global_position + Vector3(0, 1.2, 0))
	var q := PhysicsRayQueryParameters3D.create(ojos, pl.global_position + Vector3(0, 0.75, 0), 1 | Vaiven.VISTA | BAJO)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func head_blocked(pos: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 0.9, 0), pos + Vector3(0, 1.8, 0), 1)
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func tracer(a: Vector3, b: Vector3) -> void:
	var d: Vector3 = b - a
	if d.length_squared() < 0.0001:
		return
	var mi: MeshInstance3D = _trazas.pop_back() if not _trazas.is_empty() else null
	if mi == null:
		mi = MeshInstance3D.new()
		if _traza == null:
			_traza = BoxMesh.new()
			_traza.size = Vector3(0.025, 0.025, 1.0)
			_traza.material = Figure.mat(Color(1, 0.9, 0.5), 0.5, Color(1, 0.8, 0.3))
		mi.mesh = _traza
		add_child(mi)
	mi.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.normalized().y) < 0.99 else Vector3.RIGHT).scaled_local(Vector3(1, 1, d.length())), (a + b) / 2.0)
	mi.show()
	get_tree().create_timer(0.07).timeout.connect(func() -> void:
		mi.hide()
		_trazas.append(mi))

## Un disparo de otro: el fogonazo en la punta del arma, por dónde va cada bala y el sonido.
func disparo(punta: Vector3, balas: Array, de: Vector3) -> void:
	hazards.flash(punta)
	for b in balas:
		tracer(punta, b)
	sfx_shot(de, balas.size() > 1)

## Desde cuántos metros se fija en ti uno que está tranquilo, de frente y por la espalda. Agachado te acercas mucho más,
## y recién empezada la partida casi nadie mira: da tiempo de leer la primera nota.
func se_nota(pl: Node) -> Vector2:
	if calma > 0.0:
		return Vector2(4.5, 2.0)
	return Vector2(6.0, 1.6) if pl.get("crouching") == true else Vector2(11.0, 5.0)

## Todavía no sale de la sala donde empieza la historia: ahí adentro nadie lo ve ni lo oye.
func a_salvo(pl: Node) -> bool:
	return not endless.on and _adentro.get(pl.get_instance_id(), false)

func _mira_quien_sale() -> void:
	for p in jugadores():
		var k: int = p.get_instance_id()
		var esta: bool = SALA_INICIO.has_point(Vector2(p.global_position.x, p.global_position.z))
		if not _adentro.has(k):
			_adentro[k] = esta
		elif _adentro[k] and not esta:
			_adentro[k] = false
			calma_de = p.global_position

## Quien ataca desde ahí se descubre solo. p = desde dónde.
func se_descubre(p: Vector3) -> void:
	for j in jugadores():
		if a_salvo(j) and j.global_position.distance_to(p) < 1.0:
			_adentro[j.get_instance_id()] = false

## Uno te vio y lo dice: así se sabe de dónde viene. Cada uno tiene su voz y no gritan todos a la vez.
func grita(e: Node) -> void:
	var ya: int = Time.get_ticks_msec()
	if ya < _grito + 900:
		return
	_grito = ya
	var n: int = absi(e.id)
	eco("play3d", ["res://audio/sfx/%s.wav" % ("alerta%d" % (1 + n % 3) if HUMANOS.has(e.kind) else "alerta_cerdo"), e.global_position, -1.0, 0.90 + 0.05 * (n % 5)])

## Un tiro se oye: los que están cerca van a ver.
func ruido(p: Vector3) -> void:
	calma = 0.0
	se_descubre(p)
	for e in enemies:
		if not e.dead and e.visible and e.global_position.distance_to(p) < 11.0:
			e.oye(p)

## ¿Ya hay suficientes buscando a la misma presa, y más cerca?
func sobran(e: Node) -> bool:
	var at: Vector3 = e.presa.global_position
	var d: float = e.global_position.distance_squared_to(at)
	var n: int = 0
	for o in enemies:
		if o != e and o.alert and not o.dead and not o.lo_ve and not o.espera and o.presa == e.presa and o.global_position.distance_squared_to(at) < d:
			n += 1
	return n >= int(Rumbo.BUSCAN.get(dif, 3))

## Qué número de lugar le toca entre los que atacan de cerca a la misma presa: el 0 va de frente y los demás la rodean.
func lugar_de(e: Node) -> int:
	var n: int = 0
	var at: Vector3 = e.presa.global_position
	for o in enemies:
		if o == e:
			break
		if o.alert and not o.dead and not o.ranged and o.lo_ve and o.presa == e.presa and o.global_position.distance_squared_to(at) < 81.0:
			n += 1
	return n

## Hacia qué lado se corre uno que ataca pegado a otro (1 o -1; 0 = tiene lugar). Se corre el que llegó después en la lista.
func hueco(e: Node, dir: Vector3) -> float:
	for o in enemies:
		if o == e:
			return 0.0
		if not o.dead and not o.ranged and o.presa == e.presa and o.global_position.distance_squared_to(e.global_position) < 1.7:
			return -1.0 if (o.global_position - e.global_position).dot(dir.rotated(Vector3.UP, PI / 2.0)) > 0.0 else 1.0
	return 0.0

## ¿Hay otro enemigo entre el que va a disparar y su blanco?
func en_medio(e: Node, at: Vector3) -> bool:
	var a := Vector2(e.global_position.x, e.global_position.z)
	var b := Vector2(at.x, at.z)
	for o in enemies:
		if o != e and not o.dead and o.visible:
			var p := Vector2(o.global_position.x, o.global_position.z)
			if p.distance_squared_to(a) > 0.2 and p.distance_squared_to(b) > 0.2 and Geometry2D.get_closest_point_to_segment(p, a, b).distance_squared_to(p) < 0.16:
				return true
	return false

# ---------------------------------------------------------------- eventos
func wake_boss() -> void:
	if boss == null or boss.dead:
		return
	escena("llegada", _boss_ready)

func _boss_ready(callado: bool = false) -> void:
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	boss.collision_layer = 4
	boss.wake()
	if not callado:
		hud.say("¡El capataz viene por ti! Quítale la tarjeta." if coop == null else "¡El capataz viene por ustedes! Quítenle la tarjeta.", 5.0)

func alarm_wake() -> void:
	for e in enemies:
		var p: Vector3 = e.global_position
		if not e.dead and e != boss and ((p.x > 21.0 and p.x < 30.0 and p.z < 26.0) or (p.x < 30.0 and p.z > 20.6)):
			e.alert = true
			e.sin_ver = -60.0             # con la alarma no se cansan tan pronto: van llegando de a pocos

# el final depende de lo que hiciste, como en el original
func win() -> void:
	# "carnicero": no quedó nadie en pie (los refuerzos no cuentan)
	var cual: String = "fuga"
	if not enemies.any(func(e): return not e.dead and not e.minion) and freed < 4:
		cual = "carnicero"
	elif freed >= 4:
		cual = "revolucion"
	if coop != null:
		coop.gano(cual)
	gana(cual)

func gana(cual: String) -> void:
	won = true
	ending = cual
	if coop != null:
		cierra_todo()
		player.dead = false
	player.in_menu = true
	if coop == null:
		guardado.borra()
	_win_achievements()
	cine.play(ending, _after_ending)

func _win_achievements() -> void:
	if coop != null and not coop.companeros.is_empty():
		progress.unlock("coop")
	progress.unlock("fin_%s_%s" % [{"carnicero": "car", "revolucion": "rev", "fuga": "fuga"}[ending], dif])
	if ending == "fuga" and freed == 0:
		progress.unlock("playa")
	if play_time < 12.0 * 60.0:
		progress.unlock("speed")
	if human_kills == 0:
		progress.unlock("manos")
	if freed == prisoners.size() and not prisoners.is_empty():
		progress.unlock("libre")

func _after_ending() -> void:
	# los créditos salen en todos los finales; al escapar sin rescatar a nadie se ven en la playa y después hay otra escena
	if ENDINGS.has(cine.kind):
		cine.play("playa" if freed == 0 and ending == "fuga" else "creditos", _after_ending)
	elif cine.kind == "playa":
		cine.play("noticias", _after_ending)
	else:
		_finish()

func _finish() -> void:
	cine.clear_ui()
	player.in_menu = true
	hud.show_over(true, ENDINGS[ending])
	pausa(true)

## Botones de la pantalla final: [texto, ícono, qué hace]. El primero también responde a la R.
func botones_final(gano: bool) -> Array:
	if coop != null:
		return botones_sala()
	if gano:
		return [["Jugar de nuevo [R]", "jugar", _otra.bind("dif")], ["Menú principal", "casa", _otra.bind("")]]
	if guardado.hay():
		return [["Seguir desde lo guardado [R]", "jugar", _otra.bind("continuar")], ["Empezar de nuevo", "otra", _otra.bind("historia:" + dif)], ["Menú principal", "casa", _otra.bind("")]]
	return [["Reintentar [R]", "jugar", _otra.bind("historia:" + dif)], ["Menú principal", "casa", _otra.bind("")]]

## Entre varios, otra partida la decide el anfitrión.
func botones_sala() -> Array:
	if coop.host:
		return [["Jugar otra vez [R]", "jugar", func(): Red.uno.empieza(Red.uno.modo)], ["Volver a la sala", "persona", func(): Red.uno.a_la_sala()], ["Salir", "casa", _otra.bind("")]]
	return [["Salir de la sala", "casa", _otra.bind("")]]

func _otra(modo: String) -> void:
	_saliendo = true
	if Red.uno != null:
		Red.uno.sal()
	set_boot(modo)
	restart()

func al_menu() -> void:
	_otra("")

func salir() -> void:
	Ajustes.guarda()
	guardado.guarda()
	if Red.hay():                    # que la despedida alcance a salir
		_saliendo = true
		Red.uno.sal()
		await get_tree().create_timer(0.35).timeout
	get_tree().quit()

# en PC, al cambiar de ventana el juego se detiene solo (en celular lo hace touch.gd)
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and guardado != null:
		guardado.guarda()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and vigila_foco and mando != null and not selftest and not touch_on and jugando():
		hud.toggle_pause()

func _drop_coins(e: Node) -> void:
	var v: int = {"basic": 3, "club": 5, "navaja": 5, "cuchillo": 6, "mazo": 10, "pistola": 8, "escopeta": 12, "jefe": 30}.get(e.kind, 4)
	var n: int = maxi(1, int(round(v * float(W.dif[dif].coin) / 2.0)))
	for i in range(n):
		var p: Vector3 = e.global_position + Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5))
		if not has_los(e.global_position + Vector3(0, 0.5, 0), p + Vector3(0, 0.5, 0)):
			p = e.global_position
		_coin(Vector3(p.x, 0.5, p.z))

var _coin_mesh: Mesh
var _moneda_t: int = 0           # cuándo sonó la última que recogiste
var _coin_n: int = 0             # cada moneda tiene su número, el mismo en todas las pantallas

func _coin(pos: Vector3, numero: int = -1) -> void:
	if _coin_mesh == null:
		_coin_mesh = Est.malla("moneda")
		var m: ORMMaterial3D = _coin_mesh.surface_get_material(0)
		m.emission_enabled = true          # brilla un poco para que se vea en lo oscuro
		m.emission_texture = m.albedo_texture
		m.emission_energy_multiplier = 0.55
	var mi := MeshInstance3D.new()
	mi.mesh = _coin_mesh
	mi.position = pos
	mi.scale = Vector3.ONE * 1.5
	mi.set_meta("id", numero if numero >= 0 else _coin_n)
	_coin_n = maxi(_coin_n, numero) + 1 if numero >= 0 else _coin_n + 1
	add_child(mi)
	coin_nodes.append(mi)
	if endless == null or not endless.on:
		salas.cuelga(mi, true)
	else:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # en una oleada hay más de cien
	if numero < 0 and coop != null:
		coop.moneda(mi)

## En la pantalla de un invitado también se llama, cuando avisa el anfitrión: lo que cambia el mundo lo hace solo el anfitrión.
func on_kill(e: Node) -> void:
	kills += 1
	if coop != null and coop.host:
		coop.murio(e)
	if e.golpeo == 0:
		hud.acierto(true)
	if manda():
		_drop_coins(e)
	play3d("res://audio/sfx/%s.mp3" % ("grito" if e.kind in CERDOS else "muerte"), e.global_position, -2.0, randf_range(0.90, 1.12) * (0.84 if e.kind in Pasos.PESADOS or e.kind == "tanque" else 1.0))
	if endless.on:
		endless.on_kill(e)
		return
	if e.kind in HUMANOS:
		human_kills += 1
	attic.on_death(e)
	if e.kind == "jefe":
		boss_dead = true
		progress.unlock("capataz")
		if manda():
			story.drop_card(e.global_position)
			escena("muerte")
		hud.say("¡El capataz cayó! Soltó su tarjeta.", 5.0)

var _quejido: int = 0
func on_player_hurt(a: float, _from: Vector3) -> void:
	hud.hurt_flash(a)
	if Time.get_ticks_msec() > _quejido:          # lo que quema de a poco no hace gritar en cada paso
		_quejido = Time.get_ticks_msec() + 340
		suena("me_duele", lerpf(-6.0, 1.0, clampf(a / 18.0, 0.0, 1.0)))
	if coop != null:                 # la partida no se detuvo: hay que soltar lo que se estaba haciendo
		coop.cuenta(["dolor"])
		if minigame.active:
			minigame.close(false)
	Mando.vibra(0.55, clampf(0.35 + a * 0.02, 0.4, 1.0), 0.26)

## Un enemigo está por golpear o disparar: su arma brilla, y en el celular también avisa el botón de bloquear.
func on_aviso(e: Node, seg: float, para: Node = null) -> void:
	hazards.brillo(e.model)
	if seg > 0.0 and not e.ranged:
		_silba(e, seg - 0.12)
	if coop != null:
		if coop.host:
			coop.aviso(e, seg, para)
		if para != player:
			return
	var d: float = e.global_position.distance_to(player.global_position)
	if touch != null and d < 26.0:
		touch.aviso(seg)
	if d < 4.5:
		hud.leccion.aviso_t = 0.6

## El arma de un enemigo corta el aire justo antes de llegar.
func _silba(e: Node, en: float) -> void:
	await get_tree().create_timer(maxf(0.02, en), false).timeout
	if is_instance_valid(e) and not e.dead and e.stun <= 0.0:
		var pesado: bool = e.kind in Pasos.PESADOS or e.kind == "tanque"
		suena_en("tajo" if e.model.fam in Sonidos.FILOS else "aire", e.global_position + Vector3(0, 1.2, 0), 2.0 if pesado else 0.0, 0.78 if pesado else 1.0)

## La guardia frenó un golpe: suena según de qué es el arma.
func on_block(pos: Vector3, el: String) -> void:
	cuento(["para", false])
	Mando.vibra(0.45, 0.25, 0.14)
	hazards.choque(pos, Color(1.0, 0.8, 0.45) if el == "" else endless.armory.EL_COLOR[el], 12, 0.6)
	sfx("guardia_madera" if player.weapon.begins_with("b_") or player.weapon.begins_with("v_") or player.weapon in ["mazo", "ballesta"] else "guardia_metal", -5.0, randf_range(0.93, 1.07))
	hud.mira.para()

func on_parry(pos: Vector3, melee: bool) -> void:
	cuento(["para", true])
	Mando.vibra(0.3, 1.0, 0.20)
	hazards.choque(pos, Color(1.0, 0.86, 0.5), 34, 1.15)
	sfx("parry", -3.0, randf_range(0.97, 1.03))
	if not melee:
		sfx("desvio", -6.0, randf_range(0.95, 1.1))
	hud.mira.parry()

func on_player_dead() -> void:
	if coop != null:
		coop.cai()
		return
	perdio()

## Se terminó: caíste, o cayeron todos.
func perdio() -> void:
	cierra_todo()
	progress.add_death()
	if endless.on:
		endless.game_over()
		return
	if coop == null and dif == "pesadilla":
		guardado.borra()
	hud.show_over(false)

## Una nota leída en voz alta.
func lee(v: String) -> void:
	if ResourceLoader.exists("res://audio/voces/%s.mp3" % v):
		frases.calla()
		voice.stream = load("res://audio/voces/%s.mp3" % v)
		voice.play()

func on_note_closed() -> void:
	voice.stop()

func restart() -> void:
	pausa(false)
	Carga.recarga(get_tree())

# ---------------------------------------------------------------- bucle
func _coins_tick(t: float) -> void:
	var p: Vector3 = player.global_position + Vector3(0, 0.6, 0)
	var vuelan: bool = endless.on and endless.state == "rest"
	for c in coin_nodes:
		if not c.visible:
			continue
		var llego: bool = vuelan and _vuela(c)
		var d: float = c.position.distance_squared_to(p)
		if d < 900.0:                    # las de otra ala no se ven girar
			c.rotation.y = t * 3.0
			if d < 1.21 and not player.dead:
				_tintinea()
				if manda():
					toma_moneda(c.get_meta("id"))
				else:
					c.visible = false
					coop.pide(["c", c.get_meta("id")])
				continue
		if llego and manda():                # llegó hasta un compañero
			toma_moneda(c.get_meta("id"))

## Al superar una oleada, las monedas que quedaron en el piso vuelan hasta el jugador más cercano: por encima de las cajas y cada vez más rápido.
## Avisa si ya lo alcanzó.
func _vuela(c: Node3D) -> bool:
	var a: Node3D = player
	if coop != null:
		for q in jugadores():
			if q.global_position.distance_squared_to(c.position) < a.global_position.distance_squared_to(c.position):
				a = q
	var va: Vector3 = a.global_position - c.position
	var v: float = minf(float(c.get_meta("v", 0.0)) + 0.008, 0.42)
	c.set_meta("v", v)
	c.position = c.position.move_toward(a.global_position + Vector3(0, 2.2 if va.x * va.x + va.z * va.z > 6.0 else 0.6, 0), v)
	return c.position.distance_squared_to(a.global_position + Vector3(0, 0.6, 0)) < 1.0

## La toma uno del equipo (el primero que la pida).
func toma_moneda(numero: int) -> void:
	if sin_moneda(numero):
		player.coins += 2
		if coop != null:
			coop.red.avisa(["c-", numero])

## Si llegan muchas juntas, no todas suenan.
func _tintinea() -> void:
	var ya: int = Time.get_ticks_msec()
	if ya - _moneda_t > 55:
		_moneda_t = ya
		suena("moneda")

## Avisa el anfitrión que alguien la tomó. Si venía volando hacia este jugador, suena igual.
func tomaron_moneda(numero: int) -> void:
	for c in coin_nodes:
		if c.get_meta("id") == numero and c.visible and c.position.distance_squared_to(player.global_position) < 9.0 and endless.on and endless.state == "rest":
			_tintinea()
	sin_moneda(numero)

func sin_moneda(numero: int) -> bool:
	for c in coin_nodes:
		if c.get_meta("id") == numero:
			var estaba: bool = c.visible
			c.visible = false
			return estaba
	return false

func _physics_process(delta: float) -> void:
	if not won and (not player.dead or (coop != null and not coop.perdida)):
		play_time += delta
	_update_floor()
	_update_view(delta)
	var t: float = Time.get_ticks_msec() / 1000.0
	_coins_tick(t)
	if endless.on:
		endless.tick()
		if coop != null:
			tip_t -= delta
			if tip_t <= 0.0:
				tip_t = 0.08
				cur_tip = {}
				if not player.dead:
					_tip_caido()
				hud.tip_lbl.text = String(cur_tip.get("t", ""))
			_teclas()
		return
	_mira_quien_sale()
	if calma > 0.0 and not jugadores().any(a_salvo):       # empieza a correr cuando ya salieron todos
		calma = calma - delta if jugadores().all(func(p): return p.global_position.distance_to(calma_de) < 6.0) else 0.0
	story.tick(delta)
	gallery.tick(delta)
	lamp_t -= delta
	if lamp_t <= 0.0:
		lamp_t = 0.25
		_update_lamps()
	for l in lamps:
		if l.l.visible:
			l.l.light_energy = l.e * lamp_mul * cine.light_k * (0.85 + 0.15 * sin(t * 9.0 + l.ph) * sin(t * 3.7 + l.ph))
	tip_t -= delta
	if tip_t <= 0.0:
		tip_t = 0.08
		_update_tip()
	_teclas()

# usar y comer con el teclado
func _teclas() -> void:
	if not player.dead and not player.in_menu and not quieto and not cine.active:
		var usa: bool = Controles.aprieta("usar")
		if usa and not _e_down:
			_interact()
		_e_down = usa
		var come: bool = Controles.aprieta("comer")
		if come and not _f_down:
			_eat()
		_f_down = come

var _e_down: bool = false
var _f_down: bool = false

func _update_floor() -> void:
	var p: Vector3 = player.global_position
	for fl in floors:
		if p.x >= fl.x - 1.0 and p.x <= fl.x + fl.w + 1.0 and p.z >= fl.z - 1.0 and p.z <= fl.z + fl.d + 1.0:
			floor_rect = fl
			if floor_name != fl.n:
				floor_name = fl.n
				guardado.pronto()
			return

## Solo se dibujan las salas que se ven desde la cámara, y en el patio la luz ambiente es la de la luna.
func _update_view(delta: float) -> void:
	var c: Camera3D = get_viewport().get_camera_3d()
	if c == null:
		return
	var at: Vector3 = c.global_position
	var cambio: bool = salas.mira(at, "-" if endless.on else Salas.piso_de(at.x), story.mech)
	cull_t -= delta
	if cambio or cull_t <= 0.0:
		cull_t = 0.12
		if cambio:
			lamp_t = 0.0
		if not endless.on:
			for e in enemies:          # los que están en salas que no se ven no se dibujan
				if e.model != null:
					var q: Vector3 = e.global_position
					e.model.visible = salas.se_ve(salas.de(q.x, q.z)) and not gente_oculta
			if coop != null:
				for c2 in coop.companeros.values():
					c2.model.visible = salas.se_ve(salas.de(c2.position.x, c2.position.z))
	if cine.active or won or endless.on:
		return
	var out: float = 1.0 if floor_name == "Patio" and player.global_position.z > 20.3 else 0.0
	if amb_k != out:
		amb_k = move_toward(amb_k, out, delta * 0.9)
		env.ambient_light_color = Color(0.5, 0.45, 0.45).lerp(Color(0.40, 0.47, 0.62), amb_k)
		env.ambient_light_energy = lerpf(0.32, 0.48, amb_k)
		env.fog_light_color = Color(0.05, 0.04, 0.04).lerp(Color(0.044, 0.05, 0.064), amb_k)

## La cámara de la portada mira el patio con el juego en pausa: se acomoda una vez lo que se ve y lo que alumbra.
func ver_patio() -> void:
	amb_k = 1.0
	_update_view(0.0)
	_update_lamps()
	for e in enemies:                # nadie pegado a la cámara
		if e.model != null and e.global_position.distance_to(menus.cam.global_position) < 7.0:
			e.model.visible = false

func _update_lamps() -> void:
	var p: Vector3 = cine.cam.global_position if cine.active else (menus.cam.global_position if menus.en_vista() else player.global_position)
	var near: Array = []
	var aqui: int = salas.de(p.x, p.z)
	for l in lamps:
		if not salas.se_ve(l.s):          # detrás de una pared: no alumbra nada que se vea
			l.l.visible = false
			continue
		var d: float = Vector2(l.x - p.x, l.z - p.z).length() + (0.0 if l.s == aqui else 2.5)
		near.append([d, l])
	near.sort_custom(func(a, b): return a[0] < b[0])
	for i in range(near.size()):
		near[i][1].l.visible = i < luces_max and near[i][0] < 18.0

func _facing_dot(pos: Vector3) -> float:
	var d: Vector3 = pos - player.global_position
	d.y = 0.0
	if d.length() < 0.5:
		return 1.0
	return d.normalized().dot(Vector3(-sin(player.yaw), 0, -cos(player.yaw)))

# un compañero caído gana a todo lo demás
func _tip_caido() -> bool:
	var c: Companero = coop.caido_cerca() if coop != null else null
	if c == null:
		return false
	cur_tip = {"t": "[E] Levantar a " + c.nombre, "f": coop.levanta.bind(c)}
	return true

func _update_tip() -> void:
	cur_tip = {}
	if coop != null and (player.dead or _tip_caido()):
		cur_food = null
		hud.tip_lbl.text = String(cur_tip.get("t", ""))
		return
	var pp: Vector3 = player.global_position
	var c: Array = []
	for n in note_nodes:
		if n.visible and absf(n.global_position.x - pp.x) < 1.9 and absf(n.global_position.z - pp.z) < 1.9 and absf(n.global_position.y - pp.y - 0.9) < 1.2:
			var i: int = n.get_meta("idx")
			c.append({"x": n.position.x, "z": n.position.z, "r": 1.9, "k": "note", "i": i, "t": "[E] Leer nota: " + W.notes[i].t})
	for i in range(prisoners.size()):
		if not prisoners[i].freed:
			var at: Vector3 = prisoners[i].node.position
			c.append({"x": at.x, "z": at.z, "r": 2.0, "k": "cap", "i": i, "t": "[E] Liberar al prisionero"})
	for s in stair_list:
		var lbl: String = s.get("l", "Usar la escalera")
		c.append({"x": s.x, "z": s.z, "r": float(s.r) + 0.6, "k": "stair", "s": s, "t": "[E] " + lbl})
	for s in W.shops:
		c.append({"x": s[0], "z": s[1], "r": 1.5, "t": "[E] Usar la tienda", "f": menus.shop})
	story.candidates(c)
	gallery.candidates(c)
	var best: float = 99.0
	for o in c:
		var at := Vector3(o.x, pp.y, o.z)
		var d: float = Vector2(o.x - pp.x, o.z - pp.z).length()
		if d >= o.r:
			continue
		var score: float = d + (1.0 - _facing_dot(at)) * 0.6
		if score < best:
			best = score
			cur_tip = o
	# mirando fijo un cuadro, el cuadro gana a lo que haya al lado
	if not gallery.target.is_empty():
		cur_tip = {"t": "[E] Observar el cuadro de cerca", "f": gallery.observe.bind(gallery.target)}
	var food_t: String = ""
	cur_food = null
	for f in food_nodes:
		if f.visible and f.global_position.distance_to(pp + Vector3(0, 0.6, 0)) < 1.7:
			cur_food = f
			food_t = "[F] Comer " + str({"apple": "manzana", "lettuce": "lechuga", "banana": "plátano", "orange": "naranja"}.get(f.get_meta("kind"), "comida"))
			break
	hud.tip_lbl.text = String(cur_tip.get("t", "")) + (("\n" + food_t) if food_t != "" else "")

func _interact() -> void:
	if cur_tip.is_empty():
		return
	var mg: String = _minigame_for(cur_tip)
	if mg != "":
		minigame.start(mg, _act.bind(cur_tip.duplicate()), String(cur_tip.get("t", "")))
	else:
		_act(cur_tip)

# qué minijuego abre cada cosa (ninguno si todavía no se puede usar)
func _minigame_for(tip: Dictionary) -> String:
	var k: String = tip.get("k", "")
	if k == "cap":
		return "jaula"
	if k == "stair":
		return "tablas" if tip.s.id == "attic" and not story.boards and story.has_tool("crowbar") else ""
	var t: String = String(tip.get("t", "")).trim_prefix("[E] ")
	for start in MINIGAMES:
		if t.begins_with(start):
			var id: String = MINIGAMES[start]
			if id == "mecanismo" and (not story.gen or story._missing_door() != ""):
				return ""
			if id == "panel" and story.alarm:
				return ""
			return id
	return ""

func _act(tip: Dictionary) -> void:
	if tip.has("f"):
		tip.f.call()
		return
	match tip.k:
		"note":
			story.note_read(tip.i)
			progress.read_note(tip.i)
			var n: Dictionary = W.notes[tip.i]
			hud.show_note(n.t, n.s, Autores.DE_NOTA[tip.i], str(n.v) if n.v != null else "")
			if n.v != null:
				lee(str(n.v))
		"cap":
			hace("preso", [tip.i])
		"stair":
			var s: Dictionary = tip.s
			if s.id == "up" and not story.gen:
				hud.say("Una reja electrificada cierra la escalera. Enciende el generador.", 3.5)
				return
			if s.id == "attic" and not story.boards:
				story.remove_boards()
				return
			player.global_position = Vector3(s.tx, 0.1, s.tz)
			player.velocity = Vector3.ZERO
			if float(s.get("yaw", 0.0)) != 0.0 or s.id != "hatch":
				player.yaw = float(s.get("yaw", 0.0))
			hud.say(String(s.get("m", "Cambias de piso.")), 3.0)

## Abre la jaula de un prisionero. quien = el que lo sacó (null: el que esté más cerca).
func libera(i: int, quien: Node3D, ya: bool = false) -> void:
	var pr: Dictionary = prisoners[i]
	pr.freed = true
	freed += 1
	pr.node.idle = "preso_libre"      # festeja mirando a quien lo sacó
	if ya:
		pr.cage.rotation.y = -1.9
		return
	create_tween().tween_property(pr.cage, "rotation:y", -1.9, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var at: Vector3 = pr.node.global_position
	if quien == null:
		quien = player
		for o in jugadores():
			if o.global_position.distance_to(at) < quien.global_position.distance_to(at):
				quien = o
	var tp: Vector3 = quien.global_position - at
	create_tween().tween_property(pr.node, "rotation:y", pr.node.rotation.y + angle_difference(pr.node.rotation.y, atan2(-tp.x, -tp.z)), 0.6)
	suena_en("candado_cae", at)
	if freed == 4:
		hud.say("Los rebeldes bajan las armas. %s como aliado%s." % ["Te ven" if coop == null else "Los ven", "" if coop == null else "s"], 3.5)
	elif coop == null:
		hud.say("Liberaste a un prisionero (%d). +3 monedas." % freed, 3.5)
	else:
		hud.say("Un prisionero más está libre (%d). +3 monedas para el equipo." % freed, 3.5)

func _eat() -> void:
	var pp: Vector3 = player.global_position
	for i in range(food_nodes.size()):
		var f: Node3D = food_nodes[i]
		if f.visible and f.global_position.distance_to(pp + Vector3(0, 0.6, 0)) < 1.7:
			if player.hp >= player.mhp:
				hud.say("Tienes toda la vida. Mejor la dejas para después.", 2.5)
			else:
				hace("come", [i])
			return

func comio(i: int) -> void:
	var heal: float = 20.0 if food_nodes[i].get_meta("kind") != "lettuce" else 12.0
	player.heal(heal)
	hud.say("Comes. +%d de vida." % int(heal), 2.0)

# ---------------------------------------------------------------- autoprueba
var _out: Array = []
var _fail: int = 0

var _paso: String = ""         # para el vigía de las pruebas
func _check(name_: String, ok: bool, extra: String = "") -> void:
	_out.append("%s %s %s" % ["OK   " if ok else "FALLA", name_, extra])
	if not ok:
		_fail += 1
		print("[ya] FALLA %s %s" % [name_, extra])      # apenas pasa: el resumen sale recién al final

# se para junto a un punto, comprueba el aviso y pulsa E
func _use(x: float, z: float, expect: String) -> bool:
	player.global_position = Vector3(x, 0.05, z)
	_update_tip()
	var t: String = String(cur_tip.get("t", ""))
	if not t.contains(expect):
		_out.append("      aviso esperado '%s', salió '%s'" % [expect, t])
		return false
	_interact()
	return true

func _take(i: int, expect: String) -> bool:
	var p: Vector3 = story.items[i].node.position
	_use(p.x, p.z, expect)
	return story.items[i].where == "held"

func _wait(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await get_tree().process_frame

func _key(k: int, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = down
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	await _wait(4)

func _shot(suffix: String) -> void:
	if shot_path != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot_path.replace(".png", "_%s.png" % suffix))

# bloqueo y parry: los tiempos se ponen a mano para que no dependan de la velocidad de la prueba
func _test_guard() -> void:
	_paso = "guardia"
	var p = player
	var pega: Node = null
	var tira: Node = null
	for e in enemies:
		if not e.dead and e.kind == "club" and pega == null:
			pega = e
		elif not e.dead and e.kind == "pistola" and tira == null:
			tira = e
	var yaw0: float = p.yaw
	var hp0: float = p.hp
	var arma0: String = p.weapon
	var ada: Vector3 = p.global_position + Vector3(0, 0, -1.0)      # con yaw 0 se mira hacia -Z
	p.yaw = 0.0
	p.atk_cd = 0.0
	var b := {}
	for k in p.ARMAS:
		b[k] = p.block_of(k)
	_check("cada arma bloquea según tamaño y daño", b.pistola < b.cuchilla and b.cuchilla < b.machete and b.machete < b.hacha and b.hacha < b.mazo and b.values().min() >= 0.15 and b.values().max() <= 0.8, str(b))
	await _key(KEY_R, true)
	var sube: bool = p.guard_up and p.cleaver.doing.ends_with("_guardia")
	await _key(KEY_R, false)
	_check("R sube y baja la guardia", sube and not p.guard_up and not p.guard_held)
	# golpe de 20 con la guardia ya puesta: 60 ms, fuera de la ventana
	var prueba := func(ms: float, from: Vector3, src: Node, melee: bool, para: int) -> float:
		p.guard(false)
		p.guard(true)
		p.guard_at = Time.get_ticks_usec() - int(ms * 1000.0)
		p.inv = 0.0
		p.hp = 90.0
		p.hurt(20.0, from, src, "", melee, para)
		var perdio: float = 90.0 - p.hp
		p.guard(false)
		return perdio
	var normal: float = prueba.call(60.0, ada, null, true, p.TODO)
	_check("bloqueo normal", is_equal_approx(normal, 20.0 * (1.0 - b[p.weapon])), "pasan %.1f de 20" % normal)
	_check("por la espalda no bloquea", is_equal_approx(prueba.call(5.0, p.global_position + Vector3(0, 0, 1.0), null, true, p.TODO), 20.0))
	_check("el fuego del piso no se bloquea", is_equal_approx(prueba.call(5.0, ada, null, false, p.NADA), 20.0))
	var n0: int = p.parries
	_check("parry a los 30 ms: sin daño y lo aturde", prueba.call(30.0, ada, pega, true, p.TODO) == 0.0 and p.parries == n0 + 1 and pega.stun >= 1.39, "aturdido %.1f s" % pega.stun)
	_check("a los 42 ms ya es solo un bloqueo", prueba.call(42.0, ada, null, true, p.TODO) > 0.0 and p.parries == n0 + 1)
	var vida: float = tira.hp
	_check("un parry devuelve la bala", prueba.call(10.0, ada, tira, false, p.TODO) == 0.0 and tira.hp < vida, "%.1f->%.1f" % [vida, tira.hp])
	# apretar muchas veces seguidas no abre más ventanas
	p.guard(false)
	p._press_at = -10_000_000
	p.guard(true)
	var a1: int = p.guard_at
	p.guard(false)
	await _wait(3)
	p.guard(true)
	_check("apretar seguido no regala parrys", p.guard_at == a1)
	p.attack()
	var baja: bool = not p.guard_up and p.guard_held
	await _wait(int(W.pw[p.weapon].cd) + 12)
	_check("al golpear baja la guardia y después vuelve", baja and p.guard_up)
	p.guard(false)
	p.yaw = yaw0
	p.hp = hp0
	p.inv = 0.0
	p.set_weapon(arma0)
	pega.stun = 0.0
	pega.model.stop("aturdido")

# recorre los tres finales sin ganar la partida
func _test_endings() -> void:
	var g0: float = story.gate_visual.position.x
	var fog0: Color = env.fog_light_color
	var bg0: Color = env.background_color
	var amb0: Color = env.ambient_light_color
	var ambe0: float = env.ambient_light_energy
	var dens0: float = env.fog_density
	var freed0: int = freed
	freed = 4
	for e in [["fuga", [1.5, 5.0, 7.5]], ["revolucion", [2.0, 7.0, 10.0]], ["carnicero", [2.0, 5.5, 7.8]]]:
		cine.play(e[0])
		for mark in e[1]:
			cine.t = mark
			await _wait(8)
			await _shot("%s_%d" % [e[0], int(mark)])
		cine.skip()
		await _frames(3)
		_check("final %s termina" % e[0], not cine.active)
		cine.play("creditos")
		for mark in [9.0, 26.0, 43.4]:
			cine.t = mark
			await _wait(8)
			await _shot("cred_%s_%d" % [e[0], int(mark)])
		_check("créditos del final %s" % e[0], cine.roll.visible and cine.roll.size.y > 700.0 and cine.roll.position.x > 300.0, "alto %d" % int(cine.roll.size.y))
		cine.skip()
		await _frames(3)
		_check("los créditos de %s terminan" % e[0], not cine.active)
		cine.reset_world()
	freed = freed0
	story.gate_visual.position.x = g0
	env.fog_light_color = fog0
	env.background_color = bg0
	env.ambient_light_color = amb0
	env.ambient_light_energy = ambe0
	env.fog_density = dens0

## Escena poscréditos de la playa: se arma mientras pasan los créditos, se ve cada parte y al terminar no deja nada cargado.
func _test_news() -> void:
	for i in range(1200):
		if cine.noti != null and not cine.noti.falta():
			break
		await get_tree().process_frame
	_check("la escena poscréditos se arma durante los créditos", cine.kind == "playa" and cine.noti != null and not cine.noti.falta(), "en el segundo %.1f" % cine.t)
	cine.skip()
	await _frames(3)
	_check("después de los créditos vienen las noticias", cine.active and cine.kind == "noticias")
	var n: Noticias = cine.noti
	_check("noticias: está toda la gente", n.gente.size() == Noticias.GENTE.size() + Noticias.REPITEN.size() and n.armas.size() == Noticias.ARMAS.size(), str(n.gente.size()))
	var marcas: Array = [3.0, 8.4]
	for q in [[Noticias.ESTUDIO, [2.1, 6.1, 11.0]], [Noticias.CALLE, [1.8, 5.6, 8.7, 10.4]], [Noticias.BANDIDOS, [2.4, 5.2, 7.2, 9.0]], [Noticias.COCINA, [1.3, 3.8, 6.4, 8.6, 10.3, 11.8]], [Noticias.PELEA, [1.2, 3.9, 6.2, 7.5, 8.8, 11.4]],
			[Noticias.TANQUES, [1.7, 5.0, 8.55, 11.8]], [Noticias.MENSAJE, [1.5, 5.6]], [Noticias.HOTEL, [2.5, 7.0, 11.5, 14.5, 22.5]]]:
		for u in q[1]:
			marcas.append(q[0] + u)
	for mark in marcas:
		cine.t = mark
		await _wait(10)
		await _shot("noti_%03d" % int(mark))
	cine.t = Noticias.BANDIDOS + 11.5
	await _frames(6)               # cuadros dibujados: con el PC ocupado, varios pasos de física caben en uno solo
	_check("noticias: se presenta al Matarife", n.tv.ficha.get("n", "") == "EL MATARIFE", str(n.tv.ficha))
	cine.t = Noticias.MENSAJE + 7.7
	cine.fx.erase("v_cuatro")
	await _frames(3)
	await _wait(14)
	_check("los cuatro le hablan al operario 47: subtítulo y bocas", "te estamos buscando" in cine.sub_lbl.text and n.gente["bandolero"].boca > 0.05 and n.gente["flaco"].boca > 0.05, "%.2f" % n.gente["bandolero"].boca)
	cine.t = Noticias.HOTEL + Noticias.CARA + 3.0
	await _frames(6)
	_check("Javier lo ve en el hotel y decide volver", "volver a la ciudad" in cine.sub_lbl.text and n.lugar == "lobby" and n.gente["javier"].is_visible_in_tree(), cine.sub_lbl.text)
	cine.skip()
	await _frames(4)
	_check("noticias: al terminar se guarda todo", cine.noti == null and not is_instance_valid(n) and cine.beach.visible and cine.fade_rect.color.a == 0.0)

func _test_progress() -> void:
	for i in range(10):
		progress.add_death()
	_check("logro Plato del día", progress.has("muertes"))
	progress.add_weapon("machete")
	_check("Arsenal aún no", not progress.has("arsenal"))
	for k in progress.weapons_for_sale():
		progress.add_weapon(k)
	_check("logro Arsenal", progress.has("arsenal"), str(progress.weapons_for_sale()))
	var saved: Dictionary = progress.norm(JSON.parse_string(FileAccess.get_file_as_string(progress.path)))
	_check("el progreso queda en disco", progress.same(saved, progress.blob()))
	_check("código de respaldo ida y vuelta", progress.same(progress.decode(progress.code()), progress.blob()))
	_check("código roto se rechaza", progress.decode(progress.code().left(-3)) == null)
	# código generado por el juego JS (cuenta22.js)
	var js: String = "CARN1-eyJ2IjoxLCJlcmEiOjAsInQiOjUsImxvZ3JvcyI6eyJ1Ijp7InBsYXlhIjoxMDAwLCJzcGVlZCI6MjAwMH0sInN0Ijp7Im11ZXJ0ZXMiOjMsIm1nIjoyLCJhcm1hcyI6eyJtYXpvIjoxfX0sInBqIjowLCJ0ZyI6MCwicGpPbiI6MH0sIm5vdGFzIjp7IjAiOjEsIjciOjF9fQ==-451fa9a1"
	var b = progress.decode(js)
	_check("entiende un código del juego JS", b != null and progress.norm(b).logros.u.playa == 1000 and progress.norm(b).notas.has("7"))
	var m: Dictionary = progress.merge(progress.blob(), b)
	_check("unir suma y guarda el logro más antiguo", m.logros.u.playa == 1000 and m.logros.st.muertes == 10 and m.notas.has("7"))
	var wiped: Dictionary = progress.norm({"era": 3})
	_check("la era más alta gana", progress.same(progress.merge(progress.blob(), wiped), wiped))
	menus.achievements()
	await _frames(4)
	await _shot("logros")
	menus.close()
	# modo pajero: más dificultad, y se quita al terminar el juego en Pesadilla
	progress.d.logros.pj = 1
	var mhp: float = float(W.dif.normal.php)
	start_game("normal")
	_check("modo pajero quita vida", player.mhp == round(mhp * 0.8), str(player.mhp))
	var nube: Dictionary = progress.blob()
	progress.unlock("fin_rev_dificil")
	_check("terminar en Difícil no lo quita", progress.pj_on() and not progress.has("tryhard"))
	progress.unlock("fin_fuga_pesadilla")
	_check("terminar en Pesadilla sí, y los logros se quedan", progress.has("tryhard") and progress.d.logros.tg == 1 and not progress.pj_on() and progress.has("fin_rev_dificil") and progress.has("fin_fuga_pesadilla"))
	_check("y la cuenta no lo vuelve a prender", ProgressScript.merge(nube, progress.blob()).logros.pj == 0 and ProgressScript.merge(progress.blob(), nube).logros.pj == 0)
	_check("los finales sin ver no se cuentan", progress.list().all(func(a): return a.g != "Finales" or progress.has(a.id) or a.has("pista") or a.id.begins_with("fin_rev") or a.id.begins_with("fin_fuga")))
	progress.toggle_pj()
	_check("modo pajero activable después", progress.pj_on())
	progress.queue.clear()
	progress.d = progress.norm({})
	progress.save()

# fotos de distintos puntos del mapa para revisar texturas y modelos:  -- --vistas=<carpeta>
func _views() -> void:
	DirAccess.make_dir_recursive_absolute(views_dir)
	await _wait(2)
	start_game("normal")
	var keep_boss = boss
	boss = null    # sin la cinemática del capataz
	for e in enemies:
		e.process_mode = Node.PROCESS_MODE_DISABLED
	var list := {
		"inicio": [W.spwn[0][0], W.spwn[0][1], -PI / 2.0], "taller": [8.0, 5.0, -PI / 2.0], "planta": [15.0, 10.0, PI],
		"puerta": [14.5, 17.4, PI], "patio": [15.0, 22.0, PI], "porton": [15.0, 30.0, PI], "sotano": [44.0, 2.0, PI],
		"agua": [44.0, 14.5, PI], "gerencia": [73.0, 10.0, -PI / 2.0], "atico": [119.0, 10.0, -PI / 2.0], "rejas": [25.5, 5.5, PI], "caja": [W.safe.x, W.safe.z + 1.8, 0.0]}
	for k in list:
		await _view(k, list[k])
	# estado final: puerta abierta, caja, baúl y válvulas
	var spots := {"caja": [W.safe.x, W.safe.z + 1.8, 0.0], "baul": [W.chest.x, W.chest.z - 2.0, PI], "valvula": [W.valves[0][0], W.valves[0][1] + 1.6, 0.0], "puerta": [14.5, 17.4, PI]}
	for k in ["baul", "valvula"]:
		await _view(k, spots[k])
	story.gen = true
	story.pads = [true, true, true]
	story.chain_cut = true
	for p in story.pad_nodes:
		p.hide()
	story.chain_node.hide()
	story.mechanism()
	story.safe_try(story.code)
	story.tools = [items_of("crowbar")]
	story.open_chest()
	story.tools = [items_of("wrench")]
	story.valve(0)
	await get_tree().create_timer(2.0).timeout
	for k in spots:
		await _view(k + "_abierto", spots[k])
	var cam := Camera3D.new()
	add_child(cam)
	var who: Array = []
	for e in enemies:
		if e != keep_boss and who.size() < 4 and not who.any(func(o): return o.kind == e.kind):
			who.append(e)
	for i in range(who.size()):
		who[i].global_position = Vector3(12.6 + i * 1.0, 0.05, 27.0)
		who[i].rotation.y = 0.0
		who[i].model.rotation.y = 0.0
	player.global_position = Vector3(14.0, 0.05, 23.0)
	player.yaw = PI
	cam.position = Vector3(14.0, 1.4, 24.3)
	cam.look_at(Vector3(14.0, 1.0, 27.0))
	cam.current = true
	var l := OmniLight3D.new()
	l.position = Vector3(14.0, 2.6, 25.3)
	add_child(l)
	await _wait(20)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/gente.png" % views_dir)
	get_tree().quit()

func _view(k: String, at: Array) -> void:
	player.global_position = Vector3(at[0], 0.05, at[1])
	player.yaw = at[2]
	await _wait(20)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [views_dir, k])

func items_of(k: String) -> int:
	for i in range(story.items.size()):
		if story.items[i].k == k:
			return i
	return 0

func _key_event(code: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)

# juega el minijuego abierto como lo haría una persona (sin atajos)
func _play_minigame() -> float:
	var secs: float = 0.0
	while minigame.active and secs < 40.0:
		if minigame.res <= 0.0:
			match minigame.kind:
				"ms":
					if int(secs * 60.0) % 7 == 0:
						minigame.press()
				"hd":
					if minigame.x < minigame.z:
						minigame.press()
					else:
						minigame.release()
				_:
					if absf(minigame.x - minigame.z) < minigame.zw * 0.3:
						minigame.press()
		minigame.update(1.0 / 60.0)
		secs += 1.0 / 60.0
	return secs

func _test_minigames() -> void:
	var seen: Array = minigame.seen.keys()
	seen.sort()
	_out.append("minijuegos vistos en el recorrido: %s" % str(seen))
	for id in ["gen", "candado", "cadenas", "mecanismo", "baul", "tarjeta", "muestras", "valvula", "panel"]:
		_check("el recorrido pide el minijuego " + id, minigame.seen.has(id))
	_check("minijuego de la jaula", _minigame_for({"k": "cap", "i": 0}) == "jaula")
	var had: bool = story.boards
	story.boards = false
	var tip := {"k": "stair", "s": {"id": "attic"}, "t": "[E] Subir"}
	_check("tablas solo con palanca", _minigame_for(tip) == ("tablas" if story.has_tool("crowbar") else ""))
	story.boards = had
	minigame.auto = false
	var wins := {"n": 0}
	var done := func(): wins.n += 1
	for id in minigame.GAMES:
		progress.d.logros.st.mg = 0
		_paso = "abrir " + id
		minigame.start(id, done)
		_check("%s pausa el juego" % id, minigame.active and get_tree().paused)
		if minigame.kind == "hd":
			for i in range(70):
				if minigame.x < minigame.z:
					minigame.press()
				else:
					minigame.release()
				minigame.update(1.0 / 60.0)
		elif minigame.kind == "ms":
			for i in range(7):
				minigame.press()
		elif minigame.need > 1:
			minigame.x = minigame.z
			minigame.press()
		var limite: int = Time.get_ticks_msec() + 5000
		while minigame.escena == null and Time.get_ticks_msec() < limite:
			await _frames(1)
		_check("%s arma su escena" % id, minigame.escena != null)
		_paso = "dibujar " + id
		await _frames(2)
		_paso = "foto " + id
		await _shot("mg_" + id)
		_paso = "jugar " + id
		var before: int = wins.n
		var secs: float = _play_minigame()
		_check("%s se puede ganar" % id, wins.n == before + 1 and not minigame.active and not get_tree().paused, "%.1f s" % secs)
	# fallar resta un acierto
	minigame.start("gen", done)
	minigame.x = minigame.z
	minigame.press()
	minigame.x = fmod(minigame.z + 0.5, 1.0)
	minigame.press()
	_check("fallar resta un acierto", minigame.n == 0)
	# teclas de verdad
	minigame.x = minigame.z
	minigame.v = 0.0
	_key_event(KEY_SPACE, true)
	await _frames(2)
	_key_event(KEY_SPACE, false)
	_check("Espacio acierta", minigame.n == 1, str(minigame.n))
	minigame.x = minigame.z
	await _click(minigame.root)
	_check("el clic acierta", minigame.n == 2, str(minigame.n))
	var before_esc: int = wins.n
	_key_event(KEY_ESCAPE, true)
	await _frames(3)
	_key_event(KEY_ESCAPE, false)
	_check("Esc cancela sin ganar ni abrir la pausa", not minigame.active and wins.n == before_esc and not get_tree().paused and not hud.paused_menu)
	progress.d = progress.norm({})
	for i in range(15):
		progress.add_minigame()
	_check("logro Manos firmes", progress.has("mini"))
	progress.queue.clear()
	minigame.auto = true

func _mail_code(file: String) -> String:
	var lines: PackedStringArray = FileAccess.get_file_as_string(file).strip_edges().split("\n")
	var j: Dictionary = JSON.parse_string(lines[lines.size() - 1])
	var re := RegEx.create_from_string("\\b\\d{6}\\b")
	return re.search(j.texto).get_string()

# contra el servidor de cuentas del juego original, en este PC (herramientas/servidor_prueba.js)
func _test_accounts() -> void:
	var mail_file: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mail="):
			mail_file = a.substr(7)
	var user: String = "prueba_godot"
	var pass1: String = "clave-de-prueba-1"
	var pass2: String = "clave-de-prueba-2"
	var pass3: String = "clave-de-prueba-3"
	progress.unlock("playa")
	progress.read_note(3)
	menus.open_account()
	await _wait(40)
	_check("el servidor responde", account.info.get("ok", false), str(account.info))
	await _shot("cuenta")
	await account.auth(true, user, pass1)
	_check("crear cuenta", account.logged() and account.last_ok, account.msg + " " + account.err)
	var g: Dictionary = await account.fetch("datos", HTTPClient.METHOD_GET, null, "", account.s.tk)
	_check("el progreso se sube", g.ok and progress.same(g.datos, progress.blob()))
	await _frames(3)
	await _shot("sesion")
	var copy: Dictionary = progress.blob()
	account.logout()
	await _wait(30)
	progress.d = progress.norm({})
	progress.save()
	await account.auth(false, user, "mala-clave-x")
	_check("contraseña mala", not account.logged() and account.msg_kind == 0, account.msg)
	await account.auth(false, user, pass1)
	_check("otro aparato recupera el progreso", account.logged() and progress.has("playa") and progress.d.notas.has("3") and progress.d.logros.u.playa == copy.logros.u.playa)
	# el castigo se propaga: la era nueva gana a lo guardado
	progress.secret_punish()
	await account.sync()
	progress.d = copy.duplicate(true)
	progress.save()
	await account.sync()
	_check("no se esquiva el castigo desde otro aparato", progress.d.era == 1 and progress.pj_on() and not progress.has("playa"))
	await account.change_password(pass1, pass2)
	_check("cambiar contraseña", account.msg_kind == 1, account.msg)
	account.logout()
	await _wait(30)
	await account.auth(false, user, pass2)
	_check("entrar con la nueva", account.logged())
	menus.ajustes()
	var bz = menus.buzon
	bz.tipo = "resena"
	bz.abre()
	await bz.manda()
	_check("sugerencia vacía no sale", bz.salio == false and menus.fields.has("buzon"))
	menus.fields["buzon"].text = "Me gustó mucho, ñandú <b>5</b>"
	menus.fields["buzon"].text_changed.emit()
	await _frames(3)
	await _shot("buzon")
	await bz.manda()
	_check("enviar reseña firmada", bz.salio, bz.dice)
	bz.tipo = "error"
	bz.firma = false
	bz.borrador = "x".repeat(900)
	bz.abre()
	_check("el texto se corta en el tope", bz.borrador.length() == bz.TOPE, str(bz.borrador.length()))
	await bz.manda()
	_check("enviar error sin nombre", bz.salio, bz.dice)
	await _shot("buzon2")
	var srv0: String = account.s.srv
	account.s["srv"] = "http://127.0.0.1:9"
	bz.borrador = "esto no se pierde"
	bz.abre()
	await bz.manda()
	_check("sin internet el texto queda escrito", not bz.salio and menus.fields["buzon"].text == "esto no se pierde", bz.dice)
	account.s["srv"] = srv0
	bz.borrador = ""
	menus.open_account()
	await _wait(30)
	if mail_file != "":
		var email: String = "prueba@example.com"
		await account.send_mail(email, pass2)
		_check("enviar código al correo", account.form == 4, account.msg)
		await account.confirm_mail(_mail_code(mail_file))
		_check("confirmar correo", account.s.get("mail", "") == email, account.msg)
		account.logout()
		await _wait(30)
		await account.forgot(email)
		_check("olvidé mi contraseña", account.forgot_step == 1, account.msg)
		await account.reset_password(email, _mail_code(mail_file), pass3)
		_check("contraseña nueva por correo", account.logged(), account.msg)
		pass2 = pass3
		account.logout()
		await _wait(30)
		await account.auth(false, email, pass2)
		_check("entrar con el correo", account.logged() and account.s.u == user, account.msg)
	await account.delete_account(pass2)
	_check("borrar cuenta", not account.logged(), account.msg)
	await account.auth(false, user, pass2)
	_check("la cuenta ya no existe", not account.logged())
	menus.close()
	get_tree().paused = false

# mira un cuadro de frente y dice si aparece la opción de observarlo
func _stare(p: Dictionary) -> bool:
	for dist in [1.3, 0.9, 2.2]:
		var at: Vector3 = p.p + p.n * dist
		player.global_position = Vector3(at.x, 0.05, at.z)
		player.velocity = Vector3.ZERO
		player.yaw = atan2(p.n.x, p.n.z)
		player.pitch = 0.0
		await _wait(45)
		if gallery.target == p:
			return true
	return false

func _test_gallery() -> void:
	var seen: Array = []
	for i in range(gallery.G.cuadros.size()):
		if not await _stare(gallery.paints[i]):
			seen.append(i)
	_check("los 10 cuadros se pueden observar", seen.is_empty(), "sin aviso: %s" % str(seen))
	_check("en Difícil el retrato del gerente está maldito", gallery.paints.has(gallery.boss_paint))
	var p0: Dictionary = gallery.paints[0]
	await _stare(p0)
	await _shot("cuadro")
	_update_tip()
	_check("aviso de observar", String(cur_tip.get("t", "")).contains("Observar"))
	_interact()
	await get_tree().create_timer(0.6).timeout
	await _shot("susto")
	_check("susto en marcha", gallery.scare.active and get_tree().paused)
	await get_tree().create_timer(1.6).timeout
	_check("cuadro queda maldito", not gallery.scare.active and not get_tree().paused and p0.used and p0.mat.albedo_texture == p0.cursed)
	_check("logro No debiste mirar", progress.has("cuadro"))
	var bp: Dictionary = gallery.boss_paint
	_check("cuadro del gerente se puede observar", await _stare(bp))
	_update_tip()
	_interact()
	await get_tree().create_timer(3.0).timeout
	_check("cae y abre el hueco", gallery.open and gallery.fallen and gallery.room != null)
	player.global_position = Vector3(gallery.G.gerente.x, 0.05, 2.6)
	player.yaw = 0.0
	player.pitch = -0.22
	await _wait(30)
	await _shot("hueco")
	player.pitch = 0.0
	_use(gallery.G.gerente.x, float(gallery.G.gerente.z) + 0.9, "Trepar")
	await _wait(20)
	_check("entra al rincón", gallery.in_room and player.global_position.y > -0.2 and gallery.radio.playing)
	gallery.quit_enabled = false
	player.global_position = Vector3(107.0, 0.05, 5.6)
	player.yaw = 0.0
	await _wait(30)
	await _shot("rincon")
	_check("mirar carteles suma tiempo", gallery.looked > 0.2, "%.2f s" % gallery.looked)
	_use(107.0, 7.0, "rejilla")
	_check("vuelve a la oficina", player.global_position.x < 100.0)
	_use(gallery.G.gerente.x, float(gallery.G.gerente.z) + 0.9, "Trepar")
	player.yaw = 0.0
	gallery.need = 1.0
	await _wait(90)
	_check("susto del rincón", gallery.over and gallery.scare.active and gallery.scare.mode == "rincon")
	await get_tree().create_timer(0.8).timeout
	await _shot("rincon_susto")
	await get_tree().create_timer(5.4).timeout
	await _shot("rincon_fin")
	await get_tree().create_timer(3.5).timeout
	_check("susto del rincón termina", not gallery.scare.active)
	_use(107.0, 7.0, "rejilla")

## Las tarjetas de la primera partida: salen de a una, se van al hacerlo y no se repiten.
func _test_lecciones() -> void:
	var l: Leccion = hud.leccion
	_check("en las pruebas no salen lecciones", l.cual == "" and not Ajustes.v.ensena)
	for e in enemies:                 # quietos: con uno encima, lo primero que enseña es a pegar
		e.process_mode = Node.PROCESS_MODE_DISABLED
		e.alert = false
	Ajustes.pon("ensena", true)
	_check("primero enseña a mirar", await _until(func(): return l.cual == "mira", 300), l.cual)
	for i in range(40):
		player.yaw += 0.06
		await get_tree().physics_frame
	_check("al mirar, se aprende", await _until(func(): return Leccion.sabe("mira"), 60))
	_check("después, a caminar", await _until(func(): return l.cual == "camina", 400), l.cual)
	var at: Vector3 = player.global_position
	player.palanca = Vector2(0, -1)
	_check("al caminar, se aprende", await _until(func(): return Leccion.sabe("camina"), 240))
	player.palanca = Vector2.ZERO
	player.global_position = at
	on_aviso(enemies[0], 0.4)
	enemies[0].global_position = at + Vector3(2.0, 0, 0)
	on_aviso(enemies[0], 0.4)
	_check("si le van a pegar, enseña a bloquear", await _until(func(): return l.cual == "bloquea", 60), l.cual)
	player.guard(true)
	_check("al bloquear, se aprende", await _until(func(): return Leccion.sabe("bloquea"), 120))
	player.guard(false)
	Ajustes.pon("ensena", false)
	_check("apagadas, no quedan pendientes", await _until(func(): return l.cual == "", 120) and Ajustes.v.lecciones == 0)
	for e in enemies:
		e.process_mode = Node.PROCESS_MODE_INHERIT

## De espaldas no te oye si vas agachado; el golpe a quien no te vio hace el doble. Y al empezar la partida casi no miran.
func _test_sigilo() -> void:
	_check("la partida empieza en calma", calma_de != Vector3.ZERO and CALMA > 0.0)
	_adentro.clear()
	player.global_position = Vector3(3.0, 0.05, 14.7)
	await _wait(3)
	_check("en la sala del comienzo nadie te descubre", a_salvo(player) and se_ve_la_sala())
	player.global_position = Vector3(5.0, 0.05, 11.0)
	await _wait(3)
	_check("al salir por primera vez, ya pueden", not a_salvo(player))
	for q in enemies:
		q.process_mode = Node.PROCESS_MODE_DISABLED
	var e = enemies[3]
	var de: Transform3D = e.transform
	calma = 0.0
	e.alert = false
	e.global_position = Vector3(3.75, 0.05, 13.4)
	e.rotation.y = 0.0
	player.yaw = 0.0
	player.agacha = true
	player.global_position = Vector3(3.75, 0.05, 16.2)
	await _wait(20)
	e.process_mode = Node.PROCESS_MODE_INHERIT
	await _wait(40)
	_check("agachado, por la espalda no te oye", player.crouching and not e.alert, "agachado=%s alerta=%s" % [player.crouching, e.alert])
	player.global_position = e.global_position + Vector3(0, 0, 1.0)
	player.set_weapon("cuchilla")
	player.atk_cd = 0.0
	var antes: float = e.hp
	var golpe: float = float(W.pw.cuchilla.dmg) * player.str_mul * player.dmg_mul
	e.process_mode = Node.PROCESS_MODE_DISABLED
	player.attack()
	_check("el golpe por sorpresa hace el doble", is_equal_approx(antes - e.hp, golpe * player.SORPRESA) and e.alert, "%.2f, normal %.2f" % [antes - e.hp, golpe])
	e.hp = antes
	e.alert = false
	player.agacha = false
	await _wait(20)
	player.global_position = Vector3(3.75, 0.05, 16.2)
	e.global_position = Vector3(3.75, 0.05, 13.4)
	e.kb = Vector3.ZERO
	e.stun = 0.0
	e.process_mode = Node.PROCESS_MODE_INHERIT
	_check("de pie, sí te oye", await _until(func(): return e.alert, 60))
	e.alert = false
	e.transform = de
	for q in enemies:
		q.process_mode = Node.PROCESS_MODE_INHERIT

func se_ve_la_sala() -> bool:
	return vaiven.visible and vaiven.hojas.size() == 4

## La escena que abre la historia: que empiece, que pase por todos sus momentos y que deje el mapa como estaba.
func _test_inicio() -> void:
	_check("la partida nueva empieza con su escena", cine.active and cine.kind == "inicio" and player.in_menu)
	var presos: Array = prisoners.map(func(q): return q.node.transform)
	for i in range(900):
		if cine.t > 0.05:
			break
		await get_tree().process_frame
	_check("la escena inicial se lee y arranca", cine.t > 0.05 and cine.ini != null and cine.ini.pistas.size() == 3)
	if cine.ini == null:
		return
	var vidrio: Color = cine.ini.vidrios[0][1]
	var pasos: Array = []
	for k in Inicio.ORDEN.slice(1):
		cine.t = Inicio.MARCAS[k] + 0.35
		await _frames(3)
		if cine.active and cine.ini.momento == k:
			pasos.append(k)
		await _shot("inicio_" + k)
	_check("la escena inicial pasa por todos sus momentos", pasos.size() == Inicio.ORDEN.size() - 1, str(pasos))
	_check("el corte de luz deja todo a oscuras", cine.light_k == 0.0)
	cine.skip()
	await _frames(4)
	_check("después de la escena se juega", not cine.active and cine.ini == null and not player.in_menu and player.cam.current and hud.visible and player.cleaver.visible)
	_check("vuelve la luz", cine.light_k == 1.0 and Est.mat("luz_blanca").albedo_color == vidrio and not gente_oculta)
	var iguales: bool = true
	for i in range(prisoners.size()):
		iguales = iguales and prisoners[i].node.visible and prisoners[i].node.transform.is_equal_approx(presos[i])
	_check("cada preso vuelve a su lugar", iguales)
	_check("se vuelve a ver lo que se recoge", not salas.sin_tomar)

func _run_selftest() -> void:
	if only_bosses:
		await _test_bosses()
		_report()
		return
	minigame.auto = true    # el recorrido gana los minijuegos al instante; se prueban aparte
	await _wait(2)
	_out.append("paredes=%d enemigos=%d notas=%d prisioneros=%d comida=%d monedas=%d luces=%d" % [walls_data.size(), enemies.size(), note_nodes.size(), prisoners.size(), food_nodes.size(), coin_nodes.size(), lamps.size()])
	menus.difficulty()
	_check("menu de dificultad", menus.is_open() and get_tree().paused)
	await _frames(4)
	if shot_path != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot_path.replace(".png", "_menu.png"))
	var btn: Button = menus.box.find_children("*", "Button", true, false)[1]
	await _click(btn)
	_check("clic en 'Normal'", not menus.is_open() and dif == "normal" and not get_tree().paused, "menú=%s pausa=%s botón=%s" % [menus.kind, get_tree().paused, btn.get_global_rect() if is_instance_valid(btn) else "ya no está"])
	await _test_inicio()
	_check("en Normal el retrato del gerente no está maldito", not gallery.paints.has(gallery.boss_paint))
	var e = enemies[0]
	var hp_base: float = e.hp
	start_game("dificil")
	_check("dificultad dificil", is_equal_approx(e.hp, hp_base * float(W.dif.dificil.hp)) and player.mhp == 100.0, "vida enemigo %.2f->%.2f" % [hp_base, e.hp])
	var x0: float = player.global_position.x
	for i in range(60):
		player.velocity.x = 3.0
		await get_tree().physics_frame
	_check("caminar", player.global_position.x - x0 > 1.0, "piso=%s" % floor_name)
	await _test_lecciones()
	await _test_sigilo()
	# combate
	player.global_position = e.global_position + Vector3(3.5, 0.05, 0)
	player.yaw = PI / 2.0
	e.wake()
	for i in range(400):
		await get_tree().physics_frame
		if e.global_position.distance_to(player.global_position) < 1.8 and not e.dead:
			var to: Vector3 = e.global_position - player.global_position
			player.yaw = atan2(-to.x, -to.z)
			player.attack()
		if e.dead:
			break
	_check("combate", e.dead, "bajas=%d vida=%d" % [kills, int(player.hp)])
	# recorrido de la historia sin enemigos moviéndose
	for en in enemies:
		en.process_mode = Node.PROCESS_MODE_DISABLED
	player.hp = player.mhp
	var p0: int = player.coins
	player.coins = 1000
	var s: Array = W.shops[0]
	_check("tienda abre", _use(s[0], float(s[1]) - 0.9, "tienda") and menus.kind == "shop")
	for it in W.shopi:
		if it.k in ["pistola", "vida", "vel", "espada"]:
			menus.buy(it)
	await _wait(2)
	_check("compras", player.owned.has("pistola") and player.ammo.pistola == 12 and player.mhp == 125.0 and player.owned.has("espada"), "monedas %d->%d" % [1000, player.coins])
	await _click(menus.box.find_children("*", "Button", true, false)[-1])
	_check("clic en 'Cerrar'", not menus.is_open())
	# tecla E real: abre la tienda, la cierra y no la vuelve a abrir
	player.global_position = Vector3(s[0], 0.05, float(s[1]) - 0.9)
	await _wait(8)
	await _key(KEY_E, true)
	_check("E abre tienda", menus.kind == "shop")
	await _key(KEY_E, false)
	await _key(KEY_E, true)
	_check("E cierra tienda", not menus.is_open())
	await _key(KEY_E, false)
	_check("tienda no se reabre", not menus.is_open())
	# pistola
	var e2 = enemies[1]
	player.set_weapon("pistola")
	e2.global_position = Vector3(3.75, 0.05, 13.4)      # donde empieza la partida: ahí no hay nada en medio
	player.global_position = e2.global_position + Vector3(0, 0, 2.5)
	player.yaw = 0.0
	await _wait(2)
	var hp2: float = e2.hp
	player.atk_cd = 0.0
	player.attack()
	_check("disparo", e2.hp < hp2 and player.ammo.pistola == 11, "vida %.1f->%.1f" % [hp2, e2.hp])
	await _test_guard()
	# llaves y misiones
	_use(note_nodes[0].position.x, note_nodes[0].position.z, "nota")
	var rev0: int = story.revealed.size()
	hud.close_note()
	_check("nota revela mision", rev0 > 0, str(story.revealed))
	_use(1.5, 4.1, "escalera")
	_check("escalera cerrada sin generador", player.global_position.x < 30.0)
	_use(11.2, 10.9, "Generador (falta")
	_check("generador pide llave", not story.gen)
	_check("tomar llave inglesa", _take(3, "llave inglesa"))
	_use(11.2, 10.9, "Arrancar")
	_check("generador", story.gen and not walls_data.any(func(w): return w.g == "reja"))
	_use(1.5, 4.1, "escalera")
	_check("subir a gerencia", player.global_position.x > 60.0)
	_check("caja fuerte", _use(W.safe.x, float(W.safe.z) + 0.55, "caja fuerte") and menus.kind == "keypad")
	menus.pad_key("0")
	menus.pad_key("0")
	menus.pad_key("0")
	menus.pad_key("0")
	_check("codigo malo no abre", not story.safe_open)
	for ch in story.code:
		menus.pad_key(ch)
	_check("codigo bueno abre", story.safe_open and not menus.is_open(), story.code)
	_check("llave roja", _take(0, "llave roja"))
	_use(14.5, 18.6, "candado rojo")
	_check("candado rojo", story.pads[0] and story.key_slot < 0)
	story.drop()
	_check("soltar palanca/llave", story.tools.is_empty())
	_check("tomar llave inglesa otra vez", _take(3, "llave inglesa"))
	_check("tomar palanca", _take(5, "palanca"))
	_use(76.6, 10.9, "escalera")
	_check("tablas del atico", story.boards)
	_use(76.6, 10.9, "escalera")
	_check("subir al atico", player.global_position.x > 115.0)
	_check("leer pared", _use(W.writing[0], float(W.writing[1]) + 0.9, "pared") and menus.kind == "wall")
	menus.close()
	_use(W.chest.x, float(W.chest.z) - 0.75, "baúl")
	_check("baul", story.chest_open)
	_check("llave dorada", _take(2, "llave dorada"))
	_use(14.5, 18.6, "candado dorado")
	_check("candado dorado", story.pads[2])
	story.drain_secs = 0.3
	for i in range(3):
		_use(W.valves[i][0], W.valves[i][1], "válvula")
	await _wait(40)
	_check("drenaje", story.drain >= 1.0 and not walls_data.any(func(w): return w.g == "agua"))
	_check("llave azul", _take(1, "llave azul"))
	_use(14.5, 18.6, "candado azul")
	_check("candado azul", story.pads[1])
	_check("tomar tarjeta lab", _take(6, "laboratorio"))
	_use(W.lab.x, W.lab.z, "tarjeta")
	_check("laboratorio", story.lab_open)
	var mhp0: float = player.mhp
	_use(W.vials.x - 0.9, W.vials.z, "muestras")
	_check("proyecto fiebre", story.fiebre and player.mhp == mhp0 + 20.0)
	_check("tomar cortacadenas", _take(4, "cortacadenas"))
	_use(14.5, 18.6, "cadenas")
	_check("cadenas", story.chain_cut)
	_use(17.05, 18.8, "mecanismo")
	_check("puerta del patio", story.mech)
	await _wait(110)
	_use(27.8, 34.0, "Panel")
	_check("panel pide tarjeta", not story.alarm)
	await _wait(10)
	_check("la puerta del patio abierta deja pasar por el medio, no por las hojas", has_los(Vector3(14.5, 1.2, 18.8), Vector3(14.5, 1.2, 22.0))
		and not has_los(Vector3(12.2, 1.2, 20.8), Vector3(14.5, 1.2, 20.8)) and not has_los(Vector3(16.8, 1.2, 20.8), Vector3(14.5, 1.2, 20.8)))
	player.global_position = Vector3(15.0, 0.05, 24.0)
	await _wait(3)
	_check("cinemática de llegada", story.yard and cine.active and cine.kind == "llegada" and player.in_menu)
	var hp0: float = player.hp
	player.hurt(50.0, boss.position)
	_check("invulnerable en cinemática", player.hp == hp0)
	for mark in [[2.5, "camioneta"], [7.0, "capataz"], [9.2, "porton"], [13.4, "amenaza"]]:
		cine.t = mark[0]
		await _wait(8)
		await _shot(mark[1])
	cine.t = 0.5
	_click(hud.over_lbl)
	await _wait(2)
	_check("clic salta al final de la llegada", cine.t >= 12.9)
	cine.skip()
	await _frames(3)
	_check("aparece el capataz", boss.visible and not cine.active and not player.in_menu and player.cam.current)
	_check("capataz en su puesto", Vector2(boss.position.x, boss.position.z).distance_to(Vector2(13.3, 28.8)) < 0.8, str(boss.position))
	boss.process_mode = Node.PROCESS_MODE_DISABLED
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	boss.take_damage(9999.0, player.global_position)
	_check("cinemática de muerte", cine.active and cine.kind == "muerte")
	await _wait(45)
	cine.t = 3.6
	await _wait(60)
	await _shot("muerte")
	cine.skip()
	await _frames(3)
	_check("muerte termina y sigue el juego", not cine.active and not player.in_menu and hud.visible)
	_check("capataz suelta tarjeta", boss.dead and story.card_drop != null)
	_use(story.card_drop.position.x, story.card_drop.position.z, "tarjeta del capataz")
	_check("tarjeta del capataz", story.card_taken)
	story.gate_secs = 0.3
	_use(27.8, 34.0, "Usar el panel")
	_check("alarma", story.alarm)
	await _wait(30)
	_check("porton abierto", story.gate_p >= 1.0)
	_check("la puerta del barracón, lo mismo", has_los(Vector3(20.0, 1.2, 23.0), Vector3(22.5, 1.2, 23.0)) and not has_los(Vector3(20.3, 1.2, 21.6), Vector3(20.3, 1.2, 22.8)))
	_out.append("misiones completadas: %s" % str(story.done))
	_out.append(story.panel_text(false))
	_check("logro Fin del turno", progress.has("capataz"))
	_check("notas leídas se guardan", progress.d.notas.size() >= 1, str(progress.d.notas.size()))
	await _test_gallery()
	_check("el susto borra el progreso y pone modo pajero", progress.pj_on() and progress.has("pajero") and progress.d.era == 1 and progress.d.notas.is_empty() and not progress.has("cuadro"))
	progress.d = progress.norm({})
	progress.save()
	# captura
	if shot_path != "":
		player.set_weapon("cuchilla")
		player.global_position = Vector3(8.0, 0.05, 15.0)
		player.yaw = -PI / 2.0 + 0.55
		for i in range(40):
			await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot_path)
		menus.shop()
		await _wait(6)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot_path.replace(".png", "_tienda.png"))
		menus.close()
		_out.append("captura: " + shot_path)
	await _test_endings()
	freed = 0
	kills = 0
	player.global_position = Vector3(15.0, 0.05, 36.8)
	await _wait(3)
	_check("escape = victoria", won)
	_check("final La fuga", cine.active and cine.kind == "fuga")
	await _wait(30)
	cine.skip()
	await _frames(3)
	_check("sin rescatar a nadie va a la playa", cine.active and cine.kind == "playa")
	for mark in [[3.0, "playa"], [19.0, "cerdo"], [45.0, "creditos"]]:
		cine.t = mark[0]
		await _wait(8)
		await _shot(mark[1])
	await _test_news()
	_check("pantalla final", not cine.active and hud.over_lbl.visible and "La fuga" in hud.over_lbl.text)
	get_tree().paused = false
	_check("logros al ganar", progress.has("fin_fuga_" + dif) and progress.has("playa") and progress.has("speed"), str(progress.d.logros.u.keys()))
	_check("Manos limpias no si mataste", human_kills == 0 or not progress.has("manos"), "humanos=%d" % human_kills)
	await _test_progress()
	await _test_minigames()
	if test_server != "":
		await _test_accounts()
	_report()

func _report() -> void:
	for l in _out:
		print("[selftest] ", l)
	print("[selftest] FALLAS: ", _fail)
	get_tree().quit(1 if _fail > 0 else 0)

# ---------------------------------------------------------------- prueba de los jefes:  -- --selftest --jefes
func _until(cond: Callable, max_ticks: int) -> bool:
	for i in range(max_ticks):
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()

# pone al jefe en un sitio y al jugador a "d" metros hacia un lado, mirándolo
func _face_off(b: CharacterBody3D, at: Vector3, d: Vector3) -> void:
	b.global_position = at
	b.velocity = Vector3.ZERO
	b.kb = Vector3.ZERO
	player.global_position = at + d
	player.velocity = Vector3.ZERO
	player.yaw = atan2(d.x, d.z)
	player.pitch = 0.0
	player.hp = player.mhp
	player.inv = 0.0

# desplazamiento de "d" metros sin paredes de por medio
func _clear(at: Vector3, d: float) -> Vector3:
	for i in range(16):
		var v := Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0)) * d
		var ok := true
		for y in [0.4, 1.3]:
			ok = ok and has_los(at + Vector3(0, y, 0), at + v * ((d + 0.5) / d) + Vector3(0, y, 0))
		if ok:
			return v
	_out.append("      sin hueco de %.0f m en %s" % [d, at])
	return Vector3(d, 0, 0)

func _calm(b: CharacterBody3D) -> void:
	b.sl = 0
	b.slcd = 9999
	b.chg = 0
	b.chw = 0
	b.ccd = 9999
	b.th = 9999
	b.tw = 0
	b.combo = 0
	b.atk = 0
	b.hit_at = 0
	b.cdt = 9999
	hazards.clear()

func _test_bosses() -> void:
	minigame.auto = true
	await _wait(2)
	start_game("normal")
	player.mhp = 5000.0
	player.hp = 5000.0
	story.yard = true    # sin la cinemática de llegada
	_check("el capataz usa la IA de jefe", boss.kind == "jefe" and boss.has_method("_ai_brute") and boss.max_hp == 72.0, str(boss.max_hp))
	boss.visible = true
	_boss_ready()
	var yard_at := Vector3(13.3, 0.05, 28.8)
	_face_off(boss, yard_at, _clear(yard_at, 7.0))
	_calm(boss)
	boss.ccd = 0
	_check("embestida con aviso", await _until(func(): return boss.chw > 0, 30) and boss.chg == 38)
	await _frames(3)
	await _shot("j_embestida")
	var p0: Vector3 = boss.global_position
	await _wait(55)
	_check("la embestida avanza", boss.global_position.distance_to(p0) > 2.8, "%.2f" % boss.global_position.distance_to(p0))
	_face_off(boss, yard_at, _clear(yard_at, 3.0))
	_calm(boss)
	boss.slcd = 0
	_check("golpe al suelo", await _until(func(): return boss.sl > 20, 30))
	await _wait(12)
	await _shot("j_salto")
	_check("el golpe al suelo daña", await _until(func(): return player.hp < player.mhp, 60), "%.0f" % (player.mhp - player.hp))
	await _wait(6)
	await _shot("j_onda")
	_face_off(boss, yard_at, _clear(yard_at, 1.3))
	_calm(boss)
	boss.cdt = 0
	_check("garrotazo", await _until(func(): return player.hp < player.mhp, 60))
	_face_off(boss, yard_at, _clear(yard_at, 8.0))
	_calm(boss)
	boss.th = 0
	_check("lanza la cuchilla", await _until(func(): return hazards.shots.size() > 0, 60))
	await _wait(8)
	await _shot("j_cuchilla")
	_check("la cuchilla pega", await _until(func(): return player.hp < player.mhp, 90), "%.0f" % (player.mhp - player.hp))
	_face_off(boss, yard_at, _clear(yard_at, 8.0))
	_calm(boss)
	boss.hp = boss.max_hp * 0.6
	await _wait(4)
	_check("llama a los cerdos de traje", minions(["traje", "trajep"]) == 2)
	await _frames(3)
	await _shot("j_trajes")
	boss.hp = boss.max_hp * 0.3
	_check("furia", await _until(func(): return boss.rage, 10))
	await _wait(30)
	await _shot("j_furia")
	boss.take_damage(9999.0, player.global_position)
	await _wait(40)
	cine.skip()
	await _frames(3)
	_check("muere el capataz", boss.dead and not cine.active and progress.has("capataz"))

	# ---- el ático
	_check("todavía no hay jefes del ático", not attic.started)
	for e in enemies.duplicate():
		if not e.dead and not e.minion:
			e.take_damage(9999.0, e.global_position + Vector3(1, 0, 0))
	player.global_position = Vector3(5.0, 0.05, 5.0)
	_check("sin humanos ni rescatados, aparecen", await _until(func(): return attic.started, 90))
	var w: CharacterBody3D = attic.writer
	var l: CharacterBody3D = attic.leader
	_check("escritor y líder en el ático", w.kind == "escritor" and l.kind == "lider" and w.position.x > 116.0 and l.position.x > 116.0, "%s %s" % [w.position, l.position])
	_check("vida de los jefes", w.max_hp == 40.0 and l.max_hp == 72.0, "%.0f %.0f" % [w.max_hp, l.max_hp])
	_check("misión de los últimos humanos", story.revealed.has("ult") and story.panel_text(false).contains("Derrota al escritor"))
	_check("hoja clavada", await _until(func(): return hud.note_open or get_tree().paused, 90))
	await get_tree().process_frame
	await _shot("j_hoja")
	hud.close_note()
	player.global_position = Vector3(122.0, 0.05, 6.0)
	_check("cinemática del ático", await _until(func(): return cine.active and cine.kind == "jefes", 60))
	for mark in [[1.6, "j_cine_escritor"], [3.6, "j_cine_caida"], [4.8, "j_cine_lider"]]:
		cine.t = mark[0]
		await _wait(14)
		await _shot(mark[1])
	cine.skip()
	await _frames(3)
	_check("empieza la pelea", not cine.active and w.alert and l.alert and not player.in_menu and player.cam.current)
	l.process_mode = Node.PROCESS_MODE_DISABLED
	var attic_at := Vector3(122.0, 0.05, 6.0)
	_face_off(w, attic_at, Vector3(4.0, 0, 0))
	hazards.clear()
	w.cdt = 9999
	var hp0: float = w.hp
	w.take_damage(999.0, player.global_position)
	_check("con páginas no se le puede herir", not w.dead and w.hp == hp0 and w.pages_left() == 6)
	# lo intenta cada 80 pasos y solo si ve al jugador: a veces justo pasa detrás de un pilar
	_check("drena a distancia", await _until(func(): return player.hp < player.mhp, 500), "%.0f" % (player.mhp - player.hp))
	await _frames(2)
	await _shot("j_drenaje")
	# romper páginas con el arma, como el jugador
	var page: Node3D = w.pages[0].node
	var u: Vector3 = page.global_position - w.global_position
	u.y = 0.0
	player.global_position = Vector3(page.global_position.x, 0.05, page.global_position.z) + u.normalized() * 0.7
	player.yaw = atan2(u.x, u.z)
	player.atk_cd = 0.0
	player.attack()
	_check("el golpe rompe una página", w.pages_left() < 6, str(w.pages_left()))
	_check("cada página le quita vida", w.shown_hp < w.max_hp)
	for p in w.pages:
		if p.on:
			var at: Vector3 = p.node.global_position
			w.hit_pages(at - Vector3(0.8, 0, 0), Vector3(1, 0, 0), 1.5, 0.0, false)
	_check("sin páginas queda vulnerable", w.vuln and w.pages_left() == 0 and w.hp == 30.0, str(w.hp))
	await _wait(20)
	await _shot("j_rodillas")
	_face_off(w, attic_at, Vector3(6.0, 0, 0))
	_check("furia del escritor", await _until(func(): return w.rage, 200))
	_check("ráfaga de tinta", await _until(func(): return hazards.shots.size() >= 3, 400))
	await _wait(6)
	await _shot("j_tinta")
	w.process_mode = Node.PROCESS_MODE_DISABLED
	w.global_position = Vector3(144.0, 0.05, 18.0)
	l.process_mode = Node.PROCESS_MODE_INHERIT
	_face_off(l, attic_at, Vector3(8.0, 0, 0))
	_calm(l)
	l.th = 0
	_check("molotov", await _until(func(): return hazards.fires.size() > 0, 140))
	_check("el fuego quema", await _until(func(): return player.hp < player.mhp, 90))
	await _wait(5)
	await _shot("j_fuego")
	_face_off(l, attic_at, Vector3(7.0, 0, 0))
	_calm(l)
	l.hp = l.max_hp * 0.6
	await _wait(6)
	_check("llama a los rebeldes", minions(["club", "navaja"]) >= 1, str(minions(["club", "navaja"])))
	await _frames(3)
	await _shot("j_rebeldes")
	_face_off(l, attic_at, Vector3(3.0, 0, 0))
	_calm(l)
	l.slcd = 0
	_check("golpe al suelo del líder", await _until(func(): return player.hp < player.mhp, 90))
	l.take_damage(9999.0, player.global_position)
	w.process_mode = Node.PROCESS_MODE_INHERIT
	w.take_damage(9999.0, player.global_position)
	_check("los dos caen", l.dead and w.dead and attic.writer_dead and attic.leader_dead)
	_check("logros del ático", progress.has("escritor") and progress.has("lider"))
	await _wait(70)
	_check("misión completada", story.done.has("ult"), str(story.done))
	var standing: Array = enemies.filter(func(e): return not e.dead and not e.minion)
	_check("para el final carnicero no cuentan los refuerzos", standing.is_empty(), str(standing.size()))
	# ---- con 4 rescatados se van
	attic.started = false
	attic.trigger()
	attic.note_t = -1.0
	var w2: CharacterBody3D = attic.writer
	var count: int = enemies.size()
	freed = 4
	_check("con 4 rescatados se van sin pelear", await _until(func(): return attic.left, 90) and enemies.size() == count - 2)
	await _wait(3)
	_check("desaparecen", not is_instance_valid(w2))
