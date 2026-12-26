extends Node
## Debug: `godot --path . --resolution 1920x1080 --audio-driver Dummy --position 5000,100 res://scenes/game.tscn --
## --skip-boot --perf-probe [--views a,b] [--ablate | --variants]` (windowed: it needs the GPU) — where a frame's time goes.
## Lights the level as the prologue does (the office and the corridors), prints a census of what the Terminal built
## (per area: meshes, materials, lights, fog volumes, probes, sub-viewports, particles, bodies, processing nodes), then
## stands a camera like the player's (fov 75, its far plane) at the views below and for each measures 120 frames with vsync off:
## frame / GPU / CPU ms (avg, worst), draw calls, objects, primitives, live sub-viewports and pipeline compilations —
## once as built, once with the areas that cannot be seen from there hidden (nothing culls what stands behind a wall:
## with a far plane past the next space it would be drawn). `--ablate` also turns the environment's effects off one
## at a time at each view (volumetric fog, SSAO, SSIL, SSR, glow, MSAA, positional shadows). `--variants` instead
## compares the far plane at 600 m (as it was until 2026-12-26) and what keeps moving casting no shadow.

var level: Terminal
var player: Player
var _vp: RID

## [name, eye (world), yaw deg, pitch deg]
const VIEWS := [
	["office_start", Vector3(-17.4, 1.6, -15.9), 0.0, 0.0],
	["office_back", Vector3(-17.4, 1.55, -15.6), 4.0, 4.0],
	["office_cctv", Vector3(-19.0, 1.6, -27.45), -84.0, 0.0],
	["dorm", Vector3(-21.35, 1.55, -14.6), 180.0, -4.0],
	["maze_e", Vector3(-171.4, -318.4, -16.6), 180.0, 0.0],
	["maze_w", Vector3(-183.65, -318.4, -11.2), 0.0, 0.0],
	["maze_n", Vector3(-183.4, -318.4, -24.9), 90.0, 0.0],
	["maze_v", Vector3(-196.5, -318.4, -24.75), 180.0, 0.0],
	["maze_v_back", Vector3(-196.5, -318.4, -8.0), 0.0, 0.0],
	["records", Vector3(-170.2, -318.45, -22.35), 0.0, 3.0],
	["power", Vector3(-168.75, -318.45, -16.05), -90.0, 6.0],
	["stairs", Vector3(-185.5, -320.5, -3.6), 0.0, -18.0],
	["b1_aisle", Vector3(-155.4, -358.4, 119.1), 0.0, 0.0],
	["b1_lobby", Vector3(-157.0, -358.35, 117.0), 90.0, 2.0],
	["b1_gantry", Vector3(-163.6, -355.2, 111.0), 0.0, -6.0],
]
const FRAMES := 120


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.5).timeout
	var args := OS.get_cmdline_user_args()
	var only := PackedStringArray()
	if args.find("--views") >= 0 and args.find("--views") + 1 < args.size():
		only = args[args.find("--views") + 1].split(",")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_vp = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp, true)
	# the prologue's lighting: the office and the corridors on
	for zn in level.zones:
		level.set_zone_light(zn, zn == "secoffice", true)
	(level.zones.secoffice as LightZone).night_dim = 1.0
	level.service_hall.zone.set_on(true, true)
	if player and player.has_node("Body"):
		player.get_node("Body").queue_free()
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(n as CanvasLayer).visible = false
	await get_tree().create_timer(0.5).timeout
	_census()
	var cam := Camera3D.new()
	cam.fov = 75.0
	cam.near = 0.05
	cam.far = player.camera.far if player else 70.0
	add_child(cam)
	cam.make_current()
	print("[perf] screen %s, quality %s, msaa %s" % [get_viewport().get_visible_rect().size, Game.settings.quality,
			get_viewport().msaa_3d])
	print("[perf] view            | frame avg/max ms | gpu avg/max | cpu avg | draws | objects | prims k | subvp | compiles")
	for v in VIEWS:
		if not only.is_empty() and not (v[0] in only):
			continue
		cam.global_position = v[1]
		cam.rotation = Vector3(deg_to_rad(v[3]), deg_to_rad(v[2]), 0.0)
		await get_tree().create_timer(1.2).timeout
		_row(v[0], await _measure())
		if not args.has("--variants"):
			var hidden := _hide_far(v[1])
			await get_tree().create_timer(0.6).timeout
			_row(v[0] + " (far hidden)", await _measure())
			for n: Node3D in hidden:
				n.visible = true
		if args.has("--ablate"):
			await _ablate(v[0])
		if args.has("--variants"):
			await _variants(v[0], cam)
	get_tree().quit()


## The areas that cannot be seen from `eye` hidden (returned, to show again): from 4F (the office, its corridors, the
## stairs) B1 and the arrivals floors; from B1 the office, the corridors and the arrivals floors.
func _hide_far(eye: Vector3) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var roots: Array[Node3D] = [level.baggage_hall, level.arrival_hall]
	if eye.y < -340.0:
		roots = [level.arrival_hall, level.sec_root, level.service_hall]
	for r in roots:
		if r and r.visible:
			r.visible = false
			out.append(r)
	return out


func _measure() -> Dictionary:
	var rs := RenderingServer
	var comp0 := _compiles()
	var frame := PackedFloat32Array()
	var gpu := PackedFloat32Array()
	var cpu := 0.0
	var setup := 0.0
	var proc := 0.0
	var draws := 0.0
	var objs := 0.0
	var prims := 0.0
	var t := Time.get_ticks_usec()
	for i in FRAMES:
		await rs.frame_post_draw
		var now := Time.get_ticks_usec()
		frame.append((now - t) / 1000.0)
		t = now
		gpu.append(rs.viewport_get_measured_render_time_gpu(_vp))
		cpu += rs.viewport_get_measured_render_time_cpu(_vp)
		setup += rs.get_frame_setup_time_cpu()
		proc += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		objs += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		prims += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var live := 0
	for sv in get_tree().root.find_children("*", "SubViewport", true, false):
		if (sv as SubViewport).render_target_update_mode != SubViewport.UPDATE_DISABLED:
			live += 1
	return {"frame": frame, "gpu": gpu, "cpu": cpu / FRAMES, "draws": draws / FRAMES, "objs": objs / FRAMES,
			"setup": setup / FRAMES, "proc": proc / FRAMES, "prims": prims / FRAMES, "subvp": live, "compiles": _compiles() - comp0}


func _compiles() -> int:
	var n := 0.0
	for m in [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH,
			Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW,
			Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]:
		n += Performance.get_monitor(m)
	return int(n)


func _row(name: String, r: Dictionary) -> void:
	var f: PackedFloat32Array = r.frame
	var g: PackedFloat32Array = r.gpu
	print("[perf] %-28s | %6.2f / %6.2f (median %5.2f) | gpu %5.2f | cpu %5.2f setup %5.2f process %5.2f | %5d | %6d | %6.0f | %d | %d" % [name, _avg(f), _max(f), _median(f),
			_avg(g), r.cpu, r.setup, r.proc, int(r.draws), int(r.objs), r.prims / 1000.0, r.subvp, r.compiles])


func _ablate(view: String) -> void:
	var env: Environment = get_viewport().get_camera_3d().environment
	if env == null:
		env = get_viewport().world_3d.environment
		if env == null:
			for we in get_tree().root.find_children("*", "WorldEnvironment", true, false):
				env = (we as WorldEnvironment).environment
	for feat in ["volumetric_fog_enabled", "ssao_enabled", "ssil_enabled", "ssr_enabled", "glow_enabled"]:
		if not env.get(feat):
			continue
		env.set(feat, false)
		await get_tree().create_timer(0.4).timeout
		_row(view + " -" + feat.trim_suffix("_enabled"), await _measure())
		env.set(feat, true)
	var vp := get_viewport()
	var msaa := vp.msaa_3d
	if msaa != Viewport.MSAA_DISABLED:
		vp.msaa_3d = Viewport.MSAA_DISABLED
		await get_tree().create_timer(0.4).timeout
		_row(view + " -msaa", await _measure())
		vp.msaa_3d = msaa
	var shadowed: Array[Light3D] = []
	for l in level.find_children("*", "Light3D", true, false):
		if (l as Light3D).shadow_enabled and not (l is DirectionalLight3D):
			shadowed.append(l)
			(l as Light3D).shadow_enabled = false
	await get_tree().create_timer(0.4).timeout
	_row(view + " -shadows(%d)" % shadowed.size(), await _measure())
	for l in shadowed:
		l.shadow_enabled = true


static func _avg(a: PackedFloat32Array) -> float:
	var s := 0.0
	for x in a:
		s += x
	return s / maxf(1.0, a.size())


static func _median(a: PackedFloat32Array) -> float:
	var b := a.duplicate()
	b.sort()
	return b[b.size() / 2] if b.size() > 0 else 0.0


static func _max(a: PackedFloat32Array) -> float:
	var m := 0.0
	for x in a:
		m = maxf(m, x)
	return m



## Against the view as it is: the far plane back at 600 m (as it was), and what keeps moving (the office's ceiling
## fans: meta "spins"; the manager) casting no shadow, so the lights over it need not draw their shadows again every
## frame.
func _variants(view: String, cam: Camera3D) -> void:
	var movers: Array[GeometryInstance3D] = []
	for n in level.find_children("*", "", true, false):
		if n.has_meta("spins") or n is OfficeNpc:
			for g in n.find_children("*", "GeometryInstance3D", true, false):
				if (g as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					movers.append(g)
	var base_far := cam.far
	cam.far = 600.0
	await get_tree().create_timer(0.6).timeout
	_row(view + " far600 (as before)", await _measure())
	cam.far = base_far
	for g in movers:
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	await get_tree().create_timer(0.6).timeout
	_row(view + " movers-no-shadow(%d)" % movers.size(), await _measure())
	for g in movers:
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# --------------------------------------------------------------------------------------------
## Which area a node stands in, by where it is (the areas are built far apart).
func _area(n: Node) -> String:
	var p := (n as Node3D).global_position if n is Node3D else Vector3.ZERO
	if p.x > 60.0:
		return "arrivals"
	if p.y > -100.0:
		return "office"
	if p.y > -345.0:
		return "4F corridors+rooms+stairs"
	return "B1"


func _census() -> void:
	var c := {}
	var mats := {}
	var meshes := {}
	var procs := {}
	var total := 0
	for n in level.find_children("*", "", true, false):
		total += 1
		var a := _area(n)
		if not c.has(a):
			c[a] = {"mesh": 0, "mesh_vis": 0, "surf": 0, "mm": 0, "mm_inst": 0, "omni": 0, "spot": 0, "area": 0,
					"shadow": 0, "fog": 0, "probe": 0, "probe_always": 0, "subvp": 0, "part": 0, "label": 0, "body": 0,
					"shape": 0, "audio3d": 0, "nodes": 0}
			mats[a] = {}
			meshes[a] = {}
		var e: Dictionary = c[a]
		e.nodes += 1
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			e.mesh += 1
			if mi.is_visible_in_tree():
				e.mesh_vis += 1
			if mi.mesh:
				meshes[a][mi.mesh.get_rid()] = true
				e.surf += mi.mesh.get_surface_count()
				for s in mi.mesh.get_surface_count():
					var m := mi.get_active_material(s)
					if m:
						mats[a][m.get_rid()] = true
		elif n is MultiMeshInstance3D:
			e.mm += 1
			var mm := (n as MultiMeshInstance3D).multimesh
			if mm:
				e.mm_inst += mm.instance_count
		elif n is OmniLight3D:
			e.omni += 1
		elif n is SpotLight3D:
			e.spot += 1
		elif n.get_class() == "AreaLight3D":
			e.area += 1
		elif n is FogVolume:
			e.fog += 1
		elif n is ReflectionProbe:
			e.probe += 1
			if (n as ReflectionProbe).update_mode == ReflectionProbe.UPDATE_ALWAYS:
				e.probe_always += 1
		elif n is SubViewport:
			e.subvp += 1
		elif n is GPUParticles3D or n is CPUParticles3D:
			e.part += 1
		elif n is Label3D:
			e.label += 1
		elif n is StaticBody3D:
			e.body += 1
		elif n is CollisionShape3D:
			e.shape += 1
		elif n is AudioStreamPlayer3D:
			e.audio3d += 1
		if n is Light3D and (n as Light3D).shadow_enabled:
			e.shadow += 1
		if (n.is_processing() or n.is_physics_processing()) and n.get_script():
			var k: String = (n.get_script() as Script).resource_path.get_file()
			procs[k] = int(procs.get(k, 0)) + 1
	print("[census] nodes under the Terminal: %d" % total)
	for a in c:
		var e: Dictionary = c[a]
		print("[census] %s: nodes %d | MeshInstance3D %d (visible %d), surfaces %d, unique meshes %d, unique materials %d | MultiMesh %d (%d instances) | lights omni %d spot %d area %d, shadowed %d | fog volumes %d | probes %d (always %d) | sub-viewports %d | particles %d | Label3D %d | static bodies %d, shapes %d | 3D sounds %d" % [
				a, e.nodes, e.mesh, e.mesh_vis, e.surf, meshes[a].size(), mats[a].size(), e.mm, e.mm_inst, e.omni, e.spot,
				e.area, e.shadow, e.fog, e.probe, e.probe_always, e.subvp, e.part, e.label, e.body, e.shape, e.audio3d])
	var keys := procs.keys()
	keys.sort_custom(func(x, y): return procs[x] > procs[y])
	var line := ""
	for k in keys.slice(0, 14):
		line += "%s %d, " % [k, procs[k]]
	print("[census] processing scripts: %s" % line)
