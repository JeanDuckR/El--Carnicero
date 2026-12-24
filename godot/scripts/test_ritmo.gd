extends Node
## Mide el rendimiento de la historia sala por sala:  -- --ritmo   (sin sincronía vertical, con los enemigos quietos en su sitio)
var main: Node

func run(m: Node) -> void:
	main = m
	await get_tree().create_timer(0.5).timeout
	main.start_game("normal")
	main.menus.close()
	main.boss = null                 # sin cinemáticas
	main.story.yard = true
	main.attic.cine_done = true
	main.story.mech = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var p = main.player
	p.set_physics_process(false)
	for e in main.enemies:
		e.set_physics_process(false)
	var vp: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	if OS.get_cmdline_user_args().has("--ab"):
		await _ab(vp)
		return
	var peor: Array = []
	var todo: Array = []
	for q in [["inicio", 2.0, 14.7, -90], ["pasillo", 1.5, 6.5, -90], ["frio", 9.0, 4.2, -60], ["linea", 15.0, 4.4, -70], ["matadero", 28.8, 1.2, 60], ["generador", 13.4, 11.4, 30], ["celdas", 21.0, 11.5, -40], ["almacen", 14.5, 13.0, 110],
			["seguridad", 29.0, 16.5, 40], ["salida", 20.5, 18.5, 90], ["patio 1", 14.5, 20.8, 180], ["patio 2", 15.0, 35.0, 0], ["patio 3", 2.0, 35.0, -30], ["barracon", 28.5, 25.0, 40], ["sotano", 42.0, 14.0, 0], ["calderas", 54.2, 6.8, 40], ["inundado", 44.0, 25.0, 0], ["bombas", 54.0, 25.0, 30], ["morgue", 41.5, 33.4, -40],
			["gerencia pasillo", 71.0, 6.8, -90], ["oficina", 90.5, 4.5, 60], ["reuniones", 92.0, 4.5, -40], ["labo", 87.6, 12.5, -80], ["cuarto", 98.8, 19.0, 60], ["vigilancia", 71.0, 19.0, -40], ["atico 1", 117.5, 9.0, -90], ["atico 2", 135.0, 18.5, 60], ["guarida", 145.0, 19.0, 50]]:
		p.global_position = Vector3(q[1], 0.05, q[2])
		p.velocity = Vector3.ZERO
		p.yaw = deg_to_rad(q[3])
		p.rotation.y = p.yaw
		p.pivot.rotation.x = 0.0
		for i in range(12 if OS.get_cmdline_user_args().has("--fija") else 150):      # que la resolución automática se asiente
			await get_tree().process_frame
		var t0: int = Time.get_ticks_usec()
		var gpu: float = 0.0
		var cpu: float = 0.0
		for i in range(40):
			await get_tree().process_frame
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		var ms: float = (Time.get_ticks_usec() - t0) / 40000.0
		todo.append(ms)
		var nv: int = 0
		for h in main.map_node.get_children():
			nv += 1 if h.visible else 0
		var ne: int = 0
		for e in main.enemies:
			ne += 1 if e.model.visible else 0
		print("%-17s %5.1f ms (%3d fps)  gpu %5.1f  cpu %4.1f  dibujos %4d  triángulos %6d   %d nodos, %d personajes, escala %.2f" % [q[0], ms, int(1000.0 / ms), gpu / 40.0, cpu / 40.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), nv, ne, get_viewport().scaling_3d_scale])
	todo.sort()
	print("mediana %.1f ms, peor %.1f ms" % [todo[todo.size() / 2], todo[-1]])
	get_tree().quit()

# qué ajuste pesa más, medido en la misma corrida
func _ab(vp: RID) -> void:
	var p = main.player
	var luces: int = 6
	var mats: Array = []
	for k in Est._mats:
		if Est._mats[k] is BaseMaterial3D:
			mats.append(Est._mats[k])
	for vuelta in range(2):
		for q in [["linea", 15.0, 4.4, -70], ["inicio", 2.0, 14.7, -90], ["patio 2", 15.0, 35.0, 0], ["morgue", 41.5, 33.4, -40]]:
			p.global_position = Vector3(q[1], 0.05, q[2])
			p.yaw = deg_to_rad(q[3])
			p.rotation.y = p.yaw
			var out: String = "%-9s" % q[0]
			for v in ["normal", "4 luces", "2 luces", "sin msaa", "sin aniso", "sin relieve", "sin brillo", "sin gente", "escala .8", "normal "]:
				main.luces_max = {"4 luces": 4, "2 luces": 2}.get(v, 6)
				get_viewport().msaa_3d = Viewport.MSAA_DISABLED if v == "sin msaa" else Viewport.MSAA_2X
				get_viewport().scaling_3d_scale = 0.8 if v == "escala .8" else 1.0
				for m in mats:
					if m.has_meta("n") == false:
						m.set_meta("n", m.normal_enabled)
						m.set_meta("f", m.texture_filter)
						m.set_meta("s", m.specular_mode)
					m.normal_enabled = m.get_meta("n") and v != "sin relieve"
					m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if v == "sin aniso" else m.get_meta("f")
					m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED if v == "sin brillo" else m.get_meta("s")
				main.gente_oculta = v == "sin gente"
				main.lamp_t = 0.0
				for i in range(20):
					await get_tree().process_frame
				var gpu: float = 0.0
				for i in range(30):
					await get_tree().process_frame
					gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
				out += "  %s %.1f" % [v, gpu / 30.0]
			print(out)
	get_tree().quit()
