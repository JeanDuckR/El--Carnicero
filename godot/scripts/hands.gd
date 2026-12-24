class_name Hands
extends Node3D
## Brazos del jugador y su arma en primera persona (modelos/primera/manos.glb, animaciones "fp_...").
## El esqueleto está en el espacio de la cámara; este nodo solo agrega el vaivén al andar, girar y saltar.

var weapon: String = ""
var fam: String = ""
var doing: String = ""
var t: float = 0.0                 # pasos de 1/60 s de la animación en curso
var skel: Skeleton3D
var guns: Dictionary = {}
var brazos: MeshInstance3D
var piel: Material                 # la de siempre; las de la tienda las pone pieles.gd
var _ap: AnimationPlayer
var _n: int = 0
var _rest: float = 0.0             # pasos desde el último ataque
var _tips: Dictionary = {}
var _paint: Array = []             # de las hojas: [material, color de siempre]
var _walk: float = 0.0
var _run: float = 0.0
var _drop: float = 0.0
var _sway: Vector2 = Vector2.ZERO
var _look: Vector2 = Vector2.ZERO
var up: bool = false               # en guardia
var _choca: float = 0.0            # retroceso al parar un golpe, de 1 a 0

func _init() -> void:
	var p: Dictionary = Rig.proto("manos")
	skel = Rig.skeleton(p)
	add_child(skel)
	for k in p.mesh:
		var mi: MeshInstance3D = Rig.skinned(skel, p, k)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2, -2, -3), Vector3(4, 4, 4))
		Art.dim(mi, 0.6 if k == "brazos" else 1.0)              # tan cerca de la linterna se quemaba
		in_front(mi)
		if k.begins_with("arma_"):
			guns[k.substr(5)] = mi
			mi.visible = false
		for i in range(mi.mesh.get_surface_count()):
			var m: Material = mi.get_surface_override_material(i)
			if mi.mesh.surface_get_material(i).resource_name.contains("_blade"):
				_paint.append([m, Tipos.su_tinte(m)])
			if k == "brazos":
				brazos = mi
				piel = m
	var lib := AnimationLibrary.new()
	for n in Rig.clips:
		if n.begins_with("fp_"):
			lib.add_animation(n, Rig.part(p.anims.get_animation("AN_" + n), n, func(_b): return true))
	_ap = AnimationPlayer.new()
	_ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_ap.add_animation_library("", lib)
	add_child(_ap)

## Se dibuja más cerca de la cámara de lo que está, para que no se meta en las paredes.
static func in_front(n: Node) -> void:
	for mi in Art.meshes(n):
		for i in range(mi.mesh.get_surface_count()):
			Tipos.acerca(mi.get_surface_override_material(i), 0.3)

func equip(k: String) -> void:
	if guns.has(weapon):
		guns[weapon].visible = false
	weapon = k
	guns[k].visible = true
	fam = "fp_varita" if k.begins_with("v_") else ("fp_baston" if k.begins_with("b_") else "fp_" + k)
	_n = 0
	_play(fam + "_sacar", 0.0)

## Golpe o disparo. Los de dos ataques alternan ida y vuelta mientras se siga golpeando.
func attack() -> void:
	var a: String = fam + "_ataque1"
	if fam == "fp_baston":
		if weapon == "b_tierra":      # este golpea el piso
			a = "fp_baston_ataque2"
	elif Rig.clips.has(fam + "_ataque2"):
		_n = _n + 1 if _rest < 70.0 else 0
		if _n % 2 == 1:
			a = fam + "_ataque2"
	_rest = 0.0
	_play(a, 2.5)

## Aspecto comprado en el Endless: color de la hoja (blanco = el de siempre) y piel.
func paint(blade: Color, skin: String) -> void:
	for p in _paint:
		_tine(p[0], p, blade)
	Pieles.brazos(self, skin)

func _tine(m: Material, p: Array, blade: Color) -> void:
	Tipos.tinte(m, p[1] if blade == Color.WHITE else blade)
	Tipos.alumbra(m, Color.BLACK if blade == Color.WHITE else blade * 0.06)

## Pinta la hoja de una copia del arma (la del cerdo de la vitrina) de un color que puede no ser el puesto.
func hoja(copia: MeshInstance3D, k: String, blade: Color) -> void:
	for i in range(copia.mesh.get_surface_count()):
		for p in _paint:
			if p[0] == guns[k].get_surface_override_material(i):
				_tine(copia.get_surface_override_material(i), p, blade)

func busy() -> bool:
	return doing.contains("_ataque")

func drawing() -> bool:
	return doing.ends_with("_sacar")

## Sube o baja la guardia. Al bajarla no corta un golpe que esté a medias.
func guard(on: bool) -> void:
	up = on
	if on or doing.ends_with("_guardia") or doing.ends_with("_parry"):
		_play(_base(), 4.0 if on else 8.0)

func parry() -> void:
	_play(fam + "_parry", 1.0)

## Un golpe chocó contra la guardia.
func bump() -> void:
	_choca = 1.0

func _base() -> String:
	return fam + ("_guardia" if up else "_reposo")

## Medidas del arma `k`, en metros.
func size_of(k: String) -> Vector3:
	return (guns[k] as MeshInstance3D).mesh.get_aabb().size

## Punta del arma en el mundo.
func tip() -> Vector3:
	if not _tips.has(weapon):
		_tips[weapon] = Rig.find_tip(guns[weapon], skel)
	return skel.global_transform * skel.get_bone_global_pose(skel.find_bone("armaR")) * _tips[weapon]

func _play(n: String, blend: float) -> void:
	doing = n
	t = 0.0
	_ap.play(n, blend / 60.0)
	_ap.seek(0.0)
	_ap.advance(0.0)

func _process(delta: float) -> void:
	t += delta * 60.0
	_rest += delta * 60.0
	_choca = move_toward(_choca, 0.0, delta * 5.0)
	if not doing.ends_with("_reposo") and not doing.ends_with("_guardia") and t >= Rig.dur(doing) - 1.0:
		_play(_base(), 8.0)
	else:
		_ap.advance(delta)

## Vaivén: al paso de los pies, y los brazos llegan un poco tarde cuando la cámara gira o el cuerpo cae.
func sway(dt: float, bob: float, walk: float, run: float, yaw: float, pitch: float, fall: float) -> void:
	_walk = lerpf(_walk, walk, 1.0 - exp(-dt * 8.0))
	_run = lerpf(_run, run, 1.0 - exp(-dt * 7.0))
	_drop = lerpf(_drop, clampf(fall, -9.0, 7.0), 1.0 - exp(-dt * 10.0))
	var turn := Vector2(angle_difference(_look.x, yaw), pitch - _look.y) / maxf(dt, 0.001)
	_look = Vector2(yaw, pitch)
	_sway = _sway.lerp(turn.limit_length(7.0) * 0.011, 1.0 - exp(-dt * 11.0))
	var s: float = sin(bob * 0.5)
	var k: float = _walk * (1.0 + 0.7 * _run)
	var c: float = _choca * _choca
	position = Vector3(s * 0.013 * k, -absf(cos(bob * 0.5)) * 0.012 * k - 0.02 * _run - _drop * 0.005 - 0.02 * c, 0.012 * _run + 0.06 * c)
	rotation = Vector3(-_sway.y - 0.05 * _run - _drop * 0.004 + 0.07 * c, -_sway.x, s * 0.014 * k + 0.05 * c)

## Muerto: los brazos se caen.
func fall_down(dt: float) -> void:
	position.y = lerpf(position.y, -0.5, dt * 2.0)
	rotation.x = lerpf(rotation.x, -0.5, dt * 2.0)
