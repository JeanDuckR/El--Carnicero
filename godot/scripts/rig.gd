class_name Rig
extends Node3D
## Cuerpo animado: una malla con esqueleto y las animaciones hechas en Blender (carpeta blender/).
## Cada personaje es un archivo de modelos/gente/ y todos comparten esqueleto (52 huesos) y animaciones (anim_personajes.glb).
## Piernas y torso van en reproductores separados: así un personaje camina y pega a la vez.
## El dueño solo dice a qué velocidad se mueve (vel) y qué está haciendo (act, loop, die).
## Las duraciones van en pasos de 1/60 s, como todo el juego.

# personaje: [familia de animaciones, espera tranquila, otras que usa]      ("civil_*" = todas las que empiezan así)
const KINDS := {
	"basic": ["punos", "reposo"], "navaja": ["cuchillo", "reposo_arma"], "cuchillo": ["cuchillo", "reposo_arma"], "corredor": ["cuchillo", "reposo_arma"],
	"club": ["garrote", "reposo_arma"], "traje": ["garrote", "reposo_arma"], "mazo": ["mazo", "reposo_mazo"], "tanque": ["tanque", "tanque_guardia"],
	"pistola": ["pistola", "reposo_pistola"], "rafaga": ["pistola", "reposo_pistola", "rafaga_ataque1"], "trajep": ["trajep", "reposo_pistola"],
	"escopeta": ["escopeta", "reposo_escopeta"], "explosivo": ["explosivo", "explosivo_reposo"],
	"brujo_f": ["brujo", "reposo_brujo"], "brujo_h": ["brujo", "reposo_brujo"], "brujo_t": ["brujo", "reposo_brujo"], "brujo_a": ["brujo", "reposo_brujo"],
	"jefe": ["jefe", "jefe_reposo", "cerdo_empujar", "cerdo_alzar"], "lider": ["lider", "lider_guardia"], "escritor": ["escritor", "escritor_guardia"],
	"preso": ["preso", "preso_encerrado"], "cerdo": ["cerdo", "reposo", "armado_*", "reposo_arma", "civil_pica"], "playa": ["playa", "playa_descansa"], "skibidi": ["skibidi", "skibidi_reposo"],
	# los de la escena poscréditos (noticias.gd)
	"conductora": ["conductora", "conductora_espera"], "vendedor": ["cerdo", "reposo", "civil_*", "turba_*", "mazo_guardia", "mazo_caminar", "mazo_ataque1", "mazo_ataque2"],
	"dona": ["cerdo", "reposo", "civil_*", "turba_*", "garrote_guardia", "garrote_caminar", "garrote_ataque1", "garrote_ataque2"],
	"oficinista": ["cerdo", "reposo", "civil_*", "turba_*", "cuchillo_guardia", "cuchillo_caminar", "cuchillo_ataque1", "cuchillo_ataque2"],
	"bandolero": ["escopeta", "bandido_parado", "bandido_*"], "viuda": ["cuchillo", "reposo_arma", "bandido_*", "garrote_ataque1", "garrote_ataque2"], "martillo": ["mazo", "bandido_parado", "bandido_*"],
	"flaco": ["pistola", "reposo_pistola", "bandido_*"], "miliciano": ["escopeta", "reposo_escopeta", "milicia_*"], "capitan": ["pistola", "reposo_pistola", "capitan_orden"],
	"soldado": ["escopeta", "reposo_escopeta", "milicia_*", "soldado_*"], "conserje": ["cerdo", "reposo", "conserje_*"], "javier": ["cerdo", "reposo", "javier_*"],
	"saqueador": ["garrote", "reposo_arma", "turba_*", "pistola_guardia", "pistola_ataque1"], "saqueadora": ["cuchillo", "reposo_arma", "turba_*", "garrote_ataque1", "garrote_ataque2"], "grandote": ["mazo", "reposo_mazo", "turba_*"],
	# otro jugador del cooperativo: cambia de familia según el arma que lleve (ver usa)
	"amigo": ["cerdo", "reposo", "escritor_acecho", "escritor_guardia", "reposo_*", "cuchillo_*", "garrote_*", "mazo_*", "pistola_*", "escopeta_*", "brujo_*"],
	"cocinero": ["garrote", "reposo_arma", "turba_*"], "vecino": ["garrote", "reposo_arma", "civil_*", "turba_*"], "panadera": ["garrote", "reposo_arma", "civil_*", "turba_*"]}
const CUERPO := {"amigo": "cerdo"}               # quiénes usan la malla de otro
const ESPEJO := ["cerdo", "amigo"]               # los modelos llevan el arma en la izquierda; el jugador la lleva en la derecha, como en primera persona
const COMMON := ["aturdido", "muerte_atras", "muerte_frente", "muerte_giro"]
const LEGS := ["cadera", "musloR", "piernaR", "pieR", "puntaR", "musloL", "piernaL", "pieL", "puntaL", "taza",
	"faldaF1", "faldaF2", "faldaB1", "faldaB2", "faldaR1", "faldaR2", "faldaL1", "faldaL2"]
const SPINE := ["cadera", "torso", "columna", "pecho", "cuello", "cabeza", "parpados", "mandibula"]
const EXTRAS := ["falda", "oreja", "panza"]      # huesos que solo se animan en quien los usa
const FAR := 38.0

static var clips: Dictionary = {}       # nombre: {d: pasos, v: velocidad de los pies, g: paso del golpe, c: se repite}
static var _sizes: Dictionary = {}
static var _protos: Dictionary = {}
static var _halves: Dictionary = {}     # nombre: [mitad de las piernas, mitad del torso]
static var _libs: Dictionary = {}
static var _asked: Dictionary = {}     # archivos que se están leyendo en otro hilo
static var _info: Dictionary = {}       # personaje: {sin: huesos que no usa, punta: del arma respecto de armaR, alto, tri}
static var _eye_mats: Dictionary = {}   # personaje: [naturales, te vio, encendidos]

var kind: String
var fam: String
var idle: String                        # espera tranquila
var guard: String                       # espera en guardia
var hits: Array = []                    # sus ataques
var alert: bool = false
var vel: Vector3 = Vector3.ZERO         # velocidad real, la pone el dueño
var auto: bool = false                  # o la calcula sola mirando cuánto se movió (cinemáticas)
var gait: String = ""                   # obliga a usar esta marcha hacia adelante
var frozen: bool = false
var look: Node3D                        # a quién mira
var habla: bool = false                 # está diciendo algo: aunque haya caído, la boca sigue
var boca: float = 0.0                   # cuánto abre la boca al hablar (0 a 1), encima de la animación
var doing: String = ""                  # acción en curso
var doing_t: float = 0.0
var turn: Node3D                        # los modelos miran a +Z y el juego a -Z
var skel: Skeleton3D
var mesh: MeshInstance3D
var eco: Callable                       # en cooperativo, el anfitrión repite cada orden en las otras pantallas

var _low: AnimationPlayer
var _up: AnimationPlayer
var _low_clip: String = ""
var _up_clip: String = ""
var _all: bool = false                  # la acción ocupa también las piernas aunque se mueva
var _loops: bool = false
var _holds: bool = false
var _atras: bool = false                # la acción va para atrás (ver levanta)
var _loco: String = ""                  # marcha o espera
var _loco_t: float = 0.0
var _rate: float = 1.0
var _blend: float = 5.0                 # pasos que tarda en pasar a la acción
var _fwd: Array = []
var _dirs: Array = []                   # [ángulo, animación]
var _dir: float = 0.0
var _moving: bool = false
var _v: Vector2 = Vector2.ZERO
var _last: Vector3
var _yaw: float = 0.0
var _spin: float = 0.0
var _warp: float = 0.0                  # cuánto giran las caderas hacia donde camina
var _bones: PackedInt32Array = []
var _flinch: Vector3 = Vector3.ZERO     # eje e intensidad del último golpe recibido
var _flinch_t: float = 99.0
var _blink: float = randf() * 4.0       # segundos hasta el próximo parpadeo
var _gaze: Vector2 = Vector2.ZERO
var _eyes: int = -1
var _eye_ids: Array = []
var _skip: int = 0
var _acc: float = 0.0
var _sleep: bool = false

# ---------------------------------------------------------------- carga (una sola vez para todos)
static func load_data() -> void:
	if not clips.is_empty():
		return
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/animaciones.json"))
	for m in j:
		clips.merge(j[m])
	_sizes = JSON.parse_string(FileAccess.get_file_as_string("res://data/tallas.json"))
	_info = JSON.parse_string(FileAccess.get_file_as_string("res://data/gente.json"))

const FILES := {"manos": "primera/manos", "skibidi": "skibidi/skibidi"}       # modelos que no están en modelos/<familia>.glb

static func source(m: String) -> Node:
	return load("res://modelos/anim_%s.glb" % m).instantiate()

## Esqueleto y animaciones de una familia de modelos: personajes, skibidi o manos. En "mesh" quedan sus mallas ya cargadas.
static func proto(m: String) -> Dictionary:
	if not _protos.has(m):
		load_data()
		var from: Node = source(m)
		var ap: AnimationPlayer = from.get_node("AnimationPlayer")
		var p := {"bones": [], "mesh": {}, "anims": ap.get_animation_library(ap.get_animation_library_list()[0])}
		var root: Node3D = from if m == "personajes" else Art.scene(FILES.get(m, m))
		var sk: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
		for i in range(sk.get_bone_count()):
			p.bones.append([sk.get_bone_name(i), sk.get_bone_parent(i), sk.get_bone_rest(i)])
		if root != from:
			_meshes(root, p)
			root.free()
		from.free()
		_protos[m] = p
	return _protos[m]

static func _meshes(root: Node, p: Dictionary) -> void:
	for c in root.find_children("*", "MeshInstance3D", true, false):
		for i in range(c.mesh.get_surface_count()):
			c.mesh.surface_set_material(i, Tipos.propio(c.mesh.surface_get_material(i)))
		p.mesh[String(c.name)] = [c.mesh, c.skin]

## Malla de un personaje (la carga la primera vez que hace falta).
static func body(k: String) -> Dictionary:
	k = CUERPO.get(k, k)
	var p: Dictionary = proto("personajes")
	if not p.mesh.has(k):
		var root: Node = _fetch(path_of(k)).instantiate()
		_meshes(root, p)
		root.free()
	return p

static func path_of(k: String) -> String:
	return "res://modelos/gente/%s.glb" % CUERPO.get(k, k)

## Va cargando personajes en segundo plano, para que el juego no se trabe cuando aparezca el primero de cada uno.
static func warm(kinds: Array) -> void:
	for k in kinds:
		if k == "skibidi":
			if not _protos.has(k):
				_ask("res://modelos/%s.glb" % FILES[k])
				_ask("res://modelos/anim_%s.glb" % k)
		elif KINDS.has(k) and not proto("personajes").mesh.has(CUERPO.get(k, k)):
			_ask(path_of(k))

static func _ask(file: String) -> void:
	if not _asked.has(file) and ResourceLoader.load_threaded_request(file, "PackedScene") == OK:
		_asked[file] = true

static func _fetch(file: String) -> PackedScene:
	if _asked.erase(file):
		return ResourceLoader.load_threaded_get(file)
	return load(file)

## ¿Ya se terminaron de leer los pedidos con `warm`?
static func leidos() -> bool:
	for f in _asked:
		if ResourceLoader.load_threaded_get_status(f) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
	return true

## Suelta de la memoria a personajes que solo salen en una escena.
static func olvida(kinds: Array) -> void:
	for k in kinds:
		proto("personajes").mesh.erase(k)
		_libs.erase(k)
		_eye_mats.erase(k)

static func skeleton(p: Dictionary) -> Skeleton3D:
	var sk := Skeleton3D.new()
	sk.name = "Skeleton3D"
	for b in p.bones:
		var i: int = sk.add_bone(b[0])
		sk.set_bone_parent(i, b[1])
		sk.set_bone_rest(i, b[2])
	sk.reset_bone_poses()
	return sk

static func skinned(sk: Skeleton3D, p: Dictionary, k: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = p.mesh[k][0]
	mi.skin = p.mesh[k][1]
	sk.add_child(mi)
	mi.skeleton = NodePath("..")
	return mi

## Una animación sin las pistas que no estén (o sí estén) en `only`.
static func part(src: Animation, clip: String, only: Callable) -> Animation:
	var a := Animation.new()
	a.length = float(clips[clip].d) / 60.0
	a.step = src.step
	a.loop_mode = Animation.LOOP_LINEAR if int(clips[clip].c) == 1 else Animation.LOOP_NONE
	for i in range(src.get_track_count()):
		var bone: String = src.track_get_path(i).get_subname(0)
		if only.call(bone):
			src.copy_track(i, a)
			a.track_set_path(a.get_track_count() - 1, NodePath("Skeleton3D:" + bone))
	return a

## El giro del torso se guarda completo, con el de la cadera incluido (_layers se lo descuenta después).
## Si no, al pegar caminando se perdería lo que la cadera pone en el golpe y el brazo quedaría corto.
static func _upright(src: Animation, up: Animation) -> void:
	var hip: int = _turns(src, "cadera")
	var from: int = _turns(src, "torso")
	var to: int = _turns(up, "torso")
	while up.track_get_key_count(to) > 0:
		up.track_remove_key(to, 0)
	var n: int = roundi(up.length / src.step)
	for i in range(n + 1):
		var t: float = minf(i * src.step, up.length)
		up.rotation_track_insert_key(to, t, src.rotation_track_interpolate(hip, t) * src.rotation_track_interpolate(from, t))

static func _turns(a: Animation, bone: String) -> int:
	for i in range(a.get_track_count()):
		if a.track_get_type(i) == Animation.TYPE_ROTATION_3D and a.track_get_path(i).get_subname(0) == bone:
			return i
	return -1

## Los movimientos que usa un personaje y los huesos sueltos que no tiene.
static func _repertorio(m: String, k: String) -> Array:
	var use: Array = KINDS[k].slice(1).filter(func(n): return not n.ends_with("*")) + ([] if m == "skibidi" else COMMON)
	var skip: Array = _info.get(CUERPO.get(k, k), {}).get("sin", []).filter(func(b): return EXTRAS.any(func(e): return b.begins_with(e)))
	var grupos: Array = [KINDS[k][0] + "_"] + KINDS[k].slice(2).filter(func(n): return n.ends_with("*")).map(func(n): return n.trim_suffix("*"))
	for n in clips:
		if grupos.any(func(g): return n.begins_with(g)):
			use.append(n)
	return [use, skip]

## Un movimiento partido en piernas y resto del cuerpo.
static func _mitades(m: String, n: String, skip: Array) -> Array:
	var key: String = n + "|" + "|".join(skip)
	if not _halves.has(key):
		var src: Animation = proto(m).anims.get_animation("AN_" + n)
		_halves[key] = [part(src, n, func(b): return LEGS.has(b) and not skip.has(b)), part(src, n, func(b): return not LEGS.has(b) and not skip.has(b))]
		if m == "personajes":
			_upright(src, _halves[key][1])
	return _halves[key]

static func _library(m: String, k: String) -> Array:
	if not _libs.has(k):
		var q: Array = _repertorio(m, k)
		var out := [AnimationLibrary.new(), AnimationLibrary.new()]
		for n in q[0]:
			var h: Array = _mitades(m, n, q[1])
			for i in range(2):
				if not out[i].has_animation(n):
					out[i].add_animation(n, h[i])
		_libs[k] = out
	return _libs[k]

## Lo que cuesta armar el primer personaje de un tipo, en pasos cortos: su malla y sus movimientos de a uno.
## Haciéndolos de a poco antes de crearlo, el juego no se traba.
static func pasos(k: String) -> Array:
	var q: Array = _repertorio("personajes", k)
	return [body.bind(k)] + q[0].map(func(n): return _mitades.bind("personajes", n, q[1]))

# ---------------------------------------------------------------- armado
func _init(k: String = "cerdo") -> void:
	kind = k if KINDS.has(k) else "cerdo"
	fam = KINDS[kind][0]
	var m: String = "skibidi" if kind == "skibidi" else "personajes"
	var p: Dictionary = proto(m) if m == "skibidi" else body(kind)
	turn = Node3D.new()
	turn.rotation.y = PI
	var s: Array = _sizes.get(CUERPO.get(kind, kind), [1.0, 1.0, 1.0])
	turn.scale = Vector3(s[0], s[1], s[2]) if m == "personajes" else Vector3.ONE * 1.55
	if ESPEJO.has(kind):
		turn.scale.x *= -1.0
	add_child(turn)
	skel = skeleton(p)
	turn.add_child(skel)
	mesh = skinned(skel, p, CUERPO.get(kind, kind))
	mesh.visibility_range_end = 36.0
	mesh.custom_aabb = AABB(Vector3(-1.5, -0.3, -1.5), Vector3(3.0, 5.6 if kind == "lider" else 3.4, 3.0))
	for i in range(mesh.mesh.get_surface_count()):
		var mt: Material = mesh.mesh.surface_get_material(i)
		if mt != null and mt.resource_name.ends_with("_ojos"):
			_eye_ids.append(i)
	eyes(0)
	if m == "personajes":
		for b in SPINE:
			_bones.append(skel.find_bone(b))
	var libs: Array = _library(m, kind)
	_low = _player(libs[0])
	_up = _player(libs[1])
	usa(fam, KINDS[kind][1])
	if kind == "rafaga":
		hits = ["rafaga_ataque1"]
	_loco_t = randf() * 60.0     # que no se muevan todos a la vez
	_skip = randi() % 3

## Pasa a moverse como otra familia: el que juega contigo cambia de arma.
func usa(familia: String, reposo: String) -> void:
	fam = familia
	idle = reposo
	guard = fam + "_guardia" if clips.has(fam + "_guardia") else idle
	hits = [fam + "_ataque1", fam + "_ataque2"].filter(func(n): return clips.has(n))
	_fwd = ["andar", "caminar", "acecho", "correr"].map(func(n): return fam + "_" + n).filter(func(n): return clips.has(n))
	_dirs = []
	for d in [[PI, "atras"], [PI / 2.0, "ladoR"], [-PI / 2.0, "ladoL"]]:
		if clips.has(fam + "_" + d[1]):
			_dirs.append([d[0], fam + "_" + d[1]])

func _player(lib: AnimationLibrary) -> AnimationPlayer:
	var ap := AnimationPlayer.new()
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ap.add_animation_library("", lib)
	turn.add_child(ap)
	return ap

func _ready() -> void:
	_last = global_position
	_yaw = global_rotation.y
	_step(0.0)

# ---------------------------------------------------------------- órdenes
static func dur(n: String) -> float:
	return float(clips[n].d)

## Hace una vez la animación `n` desde el paso `from`. Con `all`, también las piernas aunque se esté moviendo.
func act(n: String, from: float = 0.0, all: bool = false, blend: float = 5.0) -> void:
	_start(n, from, all, blend)
	if eco.is_valid():
		eco.call("act", [n, from, all, blend])

## La repite hasta que se llame a stop.
func loop(n: String, all: bool = true, blend: float = 9.0) -> void:
	if doing != n or not _loops:
		_start(n, 0.0, all, blend)
		_loops = true
		if eco.is_valid():
			eco.call("loop", [n, all, blend])

## Se queda en la última pose.
func hold(n: String, all: bool = true, blend: float = 7.0) -> void:
	if doing != n:
		_start(n, 0.0, all, blend)
		_holds = true
		if eco.is_valid():
			eco.call("hold", [n, all, blend])

func stop(n: String = "") -> void:
	if n == "" or doing == n:
		if eco.is_valid() and doing != "":
			eco.call("stop", [n])
		doing = ""
		_loops = false
		_holds = false

func _start(n: String, from: float, all: bool, blend: float) -> void:
	doing = n
	doing_t = from
	_atras = false
	_all = all
	_loops = false
	_holds = false
	_blend = blend
	_up_clip = "*"               # que _advance la ponga aunque ya estuviera
	if all or not _moving:
		_low_clip = "*"

## Golpe recibido: el cuerpo se dobla hacia donde lo empujan.
func hit(push: Vector3, k: float = 1.0) -> void:
	var p: Vector3 = (turn.global_basis.inverse() * Vector3(push.x, 0.0, push.z)).normalized()
	_flinch = Vector3(p.z, 0.0, -p.x) * k
	_flinch_t = 0.0
	if eco.is_valid():
		eco.call("hit", [push, k])

## Cae según de dónde vino el golpe y se queda en el suelo.
func die(push: Vector3, n: String = "") -> void:
	if n == "":
		var p: Vector3 = turn.global_basis.inverse() * Vector3(push.x, 0.0, push.z)
		n = "muerte_atras" if p.z < 0.0 else "muerte_frente"
		if absf(p.x) > absf(p.z) or randf() < 0.25:
			n = "muerte_giro"
	frozen = false
	look = null
	vel = Vector3.ZERO
	eco = Callable()             # la caída viaja con el aviso de la muerte
	eyes(0)
	hold(n, true, 4.0)

## Se vuelve a parar: la caída, de atrás para adelante.
func levanta() -> void:
	if not _holds:
		return
	doing_t = minf(doing_t, dur(doing))
	_atras = true
	_holds = false
	set_process(true)

func dead() -> bool:
	return _holds and doing_t >= dur(doing)

## 0 naturales, 1 el iris se enciende en rojo (te vio), 2 brillan con furia
func eyes(n: int) -> void:
	if n == _eyes or _eye_ids.is_empty():
		return
	_eyes = n
	if not _eye_mats.has(kind):
		var own: BaseMaterial3D = mesh.mesh.surface_get_material(_eye_ids[0])
		_eye_mats[kind] = [null]
		for e in [[Color(1.0, 0.10, 0.04), 1.1], [Color(1.0, 0.07, 0.02), 3.6]]:
			var m: BaseMaterial3D = own.duplicate()
			m.emission_enabled = true
			m.emission_texture = load("res://modelos/gente/iris.png")
			m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			m.emission = e[0]
			m.emission_energy_multiplier = e[1]
			_eye_mats[kind].append(m)
	for i in _eye_ids:
		mesh.set_surface_override_material(i, _eye_mats[kind][n])

func bone(n: String) -> Transform3D:
	return skel.global_transform * skel.get_bone_global_pose(skel.find_bone(n))

func head() -> Vector3:
	return bone("cabeza") * Vector3(0, 0.05, 0.03)

## Punta del arma en el mundo.
func tip() -> Vector3:
	var p: Array = _info.get(kind, {}).get("punta", [0.0, 0.0, 0.0])
	return bone("armaR") * Vector3(p[0], p[1], p[2])

## Vértice del arma más alejado de la mano, respecto del hueso armaR.
static func find_tip(mi: MeshInstance3D, sk: Skeleton3D) -> Vector3:
	var o: Vector3 = sk.get_bone_global_rest(sk.find_bone("armaR")).origin
	var id: int = -1
	for i in range(mi.skin.get_bind_count()):
		if mi.skin.get_bind_name(i) == "armaR":
			id = i
	var best := Vector3.ZERO
	for s in range(mi.mesh.get_surface_count()):
		var a: Array = mi.mesh.surface_get_arrays(s)
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bs = a[Mesh.ARRAY_BONES]
		var ws = a[Mesh.ARRAY_WEIGHTS]
		var n: int = bs.size() / vs.size()
		for i in range(vs.size()):
			if bs[i * n] == id and ws[i * n] > 0.9 and vs[i].distance_squared_to(o) > best.length_squared():
				best = vs[i] - o
	return best

# ---------------------------------------------------------------- cada cuadro
func _process(delta: float) -> void:
	_acc += delta
	_skip -= 1
	if _skip > 0:
		return
	var dt: float = minf(_acc, 0.2)
	_acc = 0.0
	var d: float = 0.0
	var cam := get_viewport().get_camera_3d()
	var fuera: bool = false                      # detrás o a un costado de la cámara
	if cam != null:
		var l: Vector3 = (global_position - cam.global_position) * cam.global_basis
		d = l.length()
		fuera = not auto and (l.z > 1.5 or absf(l.x) > maxf(0.0, -l.z) * 1.9 + 2.0)
	if d > FAR or not is_visible_in_tree():      # no se ve: solo corre el reloj
		_skip = 6
		_sleep = true
		_last = global_position
		doing_t += dt * 60.0
		if doing != "" and not _loops and not _holds and doing_t >= dur(doing):
			doing = ""
		return
	if _sleep:
		_sleep = false
		_low_clip = ""
		_up_clip = ""
	_skip = 4 if fuera else (1 if d < 12.0 else (2 if d < 22.0 else 3))
	if frozen:
		return
	_step(dt, d < 12.0 and not fuera)

func _step(dt: float, near: bool = true) -> void:
	# velocidad vista desde el modelo: "y" adelante, "x" hacia el lado del arma, con la escala ya descontada
	var v: Vector3 = vel
	if dt > 0.0:
		if auto:
			v = (global_position - _last) / dt
			if v.length() > 14.0:                # lo cambiaron de sitio
				v = Vector3.ZERO
		_last = global_position
		var ry: float = global_rotation.y
		_spin = lerpf(_spin, absf(angle_difference(_yaw, ry)) / dt, 1.0 - exp(-dt * 10.0))
		_yaw = ry
	v = turn.global_basis.inverse() * v
	_v = _v.lerp(Vector2(v.x, v.z), 1.0 - exp(-dt * 12.0))
	var sp: float = _v.length()
	_moving = sp > (0.2 if _moving else 0.35)
	var want: String = guard if alert else idle
	var rate: float = 1.0
	var warp: float = 0.0
	if _moving and not _fwd.is_empty():
		var ang: float = atan2(_v.x, _v.y)
		want = _choose(ang, sp)
		rate = clampf(sp / absf(float(clips[want].v)), 0.4, 2.1)
		warp = clampf(angle_difference(_dir, ang), -1.5, 1.5)
		if _dir > 3.0 and float(clips[want].v) > 0.0:
			rate = -rate                         # no tiene marcha hacia atrás: la de adelante al revés
	elif _spin > 1.7 and doing == "" and not _fwd.is_empty():
		want = _fwd[0]                           # gira en el sitio dando pasitos
		rate = clampf(_spin * 0.3, 0.6, 1.2)
	_warp = lerpf(_warp, warp, 1.0 - exp(-dt * 9.0))
	if want != _loco:
		var was: float = float(clips[_loco].v) if _loco != "" else 0.0
		if float(clips[want].v) != 0.0 and was != 0.0:
			_loco_t = _loco_t / dur(_loco) * dur(want)      # sigue con el mismo pie
		else:
			_loco_t = fposmod(_loco_t, dur(want))
		_loco = want
	_loco_t = fposmod(_loco_t + dt * 60.0 * rate, dur(_loco))
	_rate = rate
	if _atras:
		doing_t -= dt * 85.0
		if doing_t <= 6.0 or doing == "":
			doing = ""
			_atras = false
	elif doing != "":
		doing_t += dt * 60.0
		if not _loops and not _holds and doing_t >= dur(doing) - 7.0:
			doing = ""
	var up: String = doing if doing != "" else _loco
	var low: String = doing if doing != "" and (_all or not _moving) else _loco
	_advance(_low, low, _low_clip, dt)
	_low_clip = low
	_advance(_up, up, _up_clip, dt)
	_up_clip = up
	if _holds and doing_t >= dur(doing) and _flinch_t > 40.0 and doing.contains("muerte") and not habla:
		set_process(false)                       # ya está en el suelo
	if not _bones.is_empty():
		_layers(dt, near)

func _advance(ap: AnimationPlayer, n: String, was: String, dt: float) -> void:
	var r: float = _rate if n == _loco and n != doing else (-1.42 if _atras else 1.0)
	if n == was:
		ap.advance(dt * r)
		return
	var at: float = doing_t if n == doing else _loco_t
	at = fposmod(at, dur(n)) if int(clips[n].c) == 1 else minf(at, dur(n))
	ap.play(n, 0.0 if was == "" else (_blend if n == doing else 10.0 * absf(r)) / 60.0)
	ap.seek(at / 60.0)
	ap.advance(0.0)

# marcha según hacia dónde va: la más parecida, con preferencia por la que ya lleva
func _choose(ang: float, sp: float) -> String:
	var best: String = _fwd[0]
	var forced: bool = gait != ""
	if forced:
		best = gait
	else:
		for i in range(1, _fwd.size()):
			var a: float = float(clips[_fwd[i - 1]].v)
			var b: float = float(clips[_fwd[i]].v)
			if sp > sqrt(a * b) * (0.92 if _fwd.find(_loco) >= i else 1.08):
				best = _fwd[i]
	var dir: float = 0.0
	var off: float = absf(ang) - (0.25 if _dir == 0.0 else 0.0)
	for d in _dirs:
		var o: float = absf(angle_difference(d[0], ang)) - (0.25 if _dir == d[0] else 0.0)
		if o < off:
			off = o
			dir = d[0]
			best = d[1]
	if dir == 0.0 and absf(ang) > (1.7 if _dir > 3.0 else 2.1):
		dir = PI
	_dir = dir
	return best

# encima de la animación: caderas hacia donde camina, golpe recibido, mirada y parpadeo
func _layers(dt: float, near: bool) -> void:
	_flinch_t += dt * 60.0
	var f: float = 0.0
	if _flinch_t < 40.0:
		f = (1.0 - exp(-_flinch_t * 0.6)) * exp(-_flinch_t * 0.13) * 0.5
	var g := Vector2.ZERO
	if look != null and (doing == "" or not _all):
		var to: Vector3 = turn.global_transform.affine_inverse() * (look.global_position + Vector3(0, 1.45, 0)) - Vector3(0, 1.65, 0)
		var y: float = atan2(to.x, to.z)
		if absf(y) < 1.7 and to.length() < 12.0:
			g = Vector2(clampf(y, -1.0, 1.0), clampf(-atan2(to.y, Vector2(to.x, to.z).length()), -0.5, 0.6)) * 0.8
	_gaze = _gaze.lerp(g, 1.0 - exp(-dt * 7.0))
	if near:
		_lids(dt)
		if boca > 0.0:
			skel.set_bone_pose_rotation(_bones[7], skel.get_bone_pose_rotation(_bones[7]) * Quaternion(Vector3.RIGHT, boca * 0.36))
	var c: Quaternion = skel.get_bone_pose_rotation(_bones[0])
	var t: Quaternion = skel.get_bone_pose_rotation(_bones[1])      # completo: ver _upright
	if not near or (absf(_warp) < 0.02 and f < 0.005 and _gaze.length_squared() < 0.0004):
		skel.set_bone_pose_rotation(_bones[1], c.inverse() * t)
		return
	# cada hueso pone su parte y el siguiente parte de lo que ya giró el anterior: la espalda y el cuello se curvan en arco
	var m: Quaternion = t * skel.get_bone_pose_rotation(_bones[2])
	var p: Quaternion = m * skel.get_bone_pose_rotation(_bones[3])
	var n: Quaternion = p * skel.get_bone_pose_rotation(_bones[4])
	var h: Quaternion = n * skel.get_bone_pose_rotation(_bones[5])
	var ax: Vector3 = _flinch.normalized() if f > 0.005 else Vector3.RIGHT
	var k: float = f * _flinch.length()
	c = Quaternion(Vector3.UP, _warp) * c
	t = Quaternion(ax, k * 0.4) * Quaternion(Vector3.UP, _warp * 0.6) * t
	m = Quaternion(ax, k * 0.7) * Quaternion(Vector3.UP, _warp * 0.25) * m
	p = Quaternion(ax, k) * p
	n = Quaternion(Vector3.UP, _gaze.x * 0.45) * Quaternion(Vector3.RIGHT, _gaze.y * 0.4) * Quaternion(ax, k * 1.2) * n
	h = Quaternion(Vector3.UP, _gaze.x) * Quaternion(Vector3.RIGHT, _gaze.y) * Quaternion(ax, k * 1.5) * h
	skel.set_bone_pose_rotation(_bones[0], c)
	skel.set_bone_pose_rotation(_bones[1], c.inverse() * t)
	skel.set_bone_pose_rotation(_bones[2], t.inverse() * m)
	skel.set_bone_pose_rotation(_bones[3], m.inverse() * p)
	skel.set_bone_pose_rotation(_bones[4], p.inverse() * n)
	skel.set_bone_pose_rotation(_bones[5], n.inverse() * h)

# parpadea cada pocos segundos; aturdido entrecierra los ojos y al morir le quedan a medio cerrar
func _lids(dt: float) -> void:
	_blink -= dt
	var shut: float = 0.0
	if doing.contains("muerte"):
		shut = 0.62 * smoothstep(10.0, 45.0, doing_t)
	else:
		if _blink < 0.0:
			shut = sin(clampf(-_blink / 0.17, 0.0, 1.0) * PI)
			if _blink < -0.17:
				_blink = randf_range(1.6, 5.5) if randf() > 0.15 else 0.1
		if doing == "aturdido":
			shut = maxf(shut, 0.45)
	skel.set_bone_pose_rotation(_bones[6], Quaternion(Vector3.RIGHT, shut * 0.5))
