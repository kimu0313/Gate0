extends Node
## TEMPORARY debug: `res://scenes/game.tscn -- --skip-boot --maze --perf-probe` (windowed, on screen, about a minute).
## Stands a camera at a few spots, switches one thing off at a time and prints the frame time and the draw calls with
## and without it (vsync off), so what a slow spot spends its time on can be read off. Started by fps_monitor.gd.

const SETTLE := 0.3
const MEASURE := 0.6
const O := Vector3(-160, -320, 0)            # ServiceHall.ORIGIN

## name, eye, look at
var spots := [
	["lift, facing it S", Vector3(-196.3, -318.4, -9.5), Vector3(-196.3, -318.4, -2.0)],
	["corridor W, S", Vector3(-183.9, -318.4, -24.0), Vector3(-183.9, -318.4, -10.0)],
	["corridor E, S", Vector3(-171.1, -318.4, -28.0), Vector3(-171.1, -318.4, -14.0)],
	["corridor S, E", Vector3(-183.0, -318.4, -12.5), Vector3(-171.0, -318.4, -12.5)],
	["office, S", Vector3(-20.7, 1.6, -28.0), Vector3(-20.7, 1.6, -16.0)],
]
var cam: Camera3D
var t: Terminal
var lit: Array[Light3D] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run()


func _run() -> void:
	await get_tree().create_timer(2.0, true).timeout
	t = Terminal.current
	var p: Player = get_tree().current_scene.get("player")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for z in t.zones:
		t.set_zone_light(z, true, true)
	for l: Light3D in get_tree().root.find_children("*", "Light3D", true, false):
		if l.shadow_enabled:
			lit.append(l)
	cam = Camera3D.new()
	cam.fov = p.camera.fov
	cam.near = p.camera.near
	cam.far = p.camera.far
	cam.cull_mask = p.camera.cull_mask
	get_tree().current_scene.add_child(cam)
	cam.make_current()
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	print("[probe] shadowed lights in the world: %d; nodes %d" % [lit.size(), get_tree().get_node_count()])
	var t0 := Time.get_ticks_msec()
	for s in spots:
		cam.look_at_from_position(s[1], s[2])
		await _case(s[0], "warm up", Callable(), Callable(), false)
		await _case(s[0], "BASE", Callable(), Callable())
		await _case(s[0], "sun shadow off", _sun.bind(false), _sun.bind(true))
		await _case(s[0], "lamp shadows off", _lamps.bind(false), _lamps.bind(true))
		await _case(s[0], "B1 + sun sh off", _b1_sun.bind(false), _b1_sun.bind(true))
		await _case(s[0], "BASE again", Callable(), Callable())
	print("[probe] done in %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	get_tree().quit()


## the other floors, the shadows and the window portals together
func _all(on: bool) -> void:
	t.baggage_hall.visible = on
	t.arrival_hall.visible = on
	_shadows(on)
	_portals(on)


func _sun(on: bool) -> void:
	for l in lit:
		if l is DirectionalLight3D:
			l.shadow_enabled = on


func _lamps(on: bool) -> void:
	for l in lit:
		if not l is DirectionalLight3D:
			l.shadow_enabled = on


func _b1_sun(on: bool) -> void:
	t.baggage_hall.visible = on
	_sun(on)


func _shadows(on: bool) -> void:
	for l in lit:
		l.shadow_enabled = on


func _portals(on: bool) -> void:
	for pv in [t.sec_view, t.sec_inview]:
		if pv and pv.is_processing():
			pv._vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED


func _case(spot: String, what: String, off: Callable, back: Callable, show := true) -> void:
	if off.is_valid():
		off.call()
	await get_tree().create_timer(SETTLE, true).timeout
	var ms: Array[float] = []
	var cpu := 0.0
	var rid := get_viewport().get_viewport_rid()
	var start := Time.get_ticks_usec()
	var last := start
	while last - start < MEASURE * 1_000_000.0 or ms.size() < 8:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		ms.append((now - last) / 1000.0)
		last = now
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
	if show:
		ms.sort()
		var vis := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE
		var sh := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW
		var dc := RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
		var ob := RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME
		print("[probe] %-16s %-15s median %6.1f ms (%5.1f fps)  render cpu %5.1f ms  main: seen %5d obj %5d draws, shadows %5d obj %5d draws  | all views %5d draws" % [
			spot, what, ms[ms.size() / 2], 1000.0 / ms[ms.size() / 2], cpu / ms.size(),
			RenderingServer.viewport_get_render_info(rid, vis, ob), RenderingServer.viewport_get_render_info(rid, vis, dc),
			RenderingServer.viewport_get_render_info(rid, sh, ob), RenderingServer.viewport_get_render_info(rid, sh, dc),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	if back.is_valid():
		back.call()
