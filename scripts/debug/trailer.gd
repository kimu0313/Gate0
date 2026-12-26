extends Node
## Debug: films the trailers' raw shots in the game's own places (windowed, on screen, no story, no UI):
## `godot --path . --audio-driver Dummy --fixed-fps 30 --disable-vsync --position 1920,0 --resolution 1920x1080
## res://scenes/game.tscn -- --skip-boot --trailer <dir> [--shots a,b] [--preview]`
## Each shot goes to <dir>/<shot>/00000.jpg … at 30 fps. `--preview`: four frames of each, on one sheet.
## Sound, text, the tape looks and the cut are made after (tools/trailer).

const FPS := 30.0

var world: Node3D
var level: Terminal
var player: Player

var bh: BaggageHall
var sh: ServiceHall
var cam: Camera3D
var torch: SpotLight3D
var hand := 0.0                 # hand-held sway
var shake := 0.0                # violent shake
var at := Transform3D()         # where the shot puts the camera (before sway)
var fov := 60.0
var _noise := FastNoiseLite.new()
var _shots := {}
var _out := ""
var _things: Array[Node] = []   # made by the current shot: gone after it
var _undo: Array[Callable] = []
var _dark := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	_out = args[args.find("--trailer") + 1]
	var preview := args.has("--preview")
	bh = level.baggage_hall
	sh = level.service_hall
	_noise.seed = 7
	_noise.frequency = 1.0
	seed(1987)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(n as CanvasLayer).visible = false
	if player.has_node("Body"):
		player.get_node("Body").queue_free()
	player.controls_enabled = false
	player.set_physics_process(false)
	cam = Camera3D.new()
	cam.near = 0.04
	cam.far = 90.0
	cam.cull_mask = 0xFFFFF & ~Geo.VIS_LENS
	level.add_child(cam)
	torch = SpotLight3D.new()
	torch.light_color = Color(1.0, 0.94, 0.82)
	torch.light_energy = 2.8
	torch.spot_range = 30.0
	torch.spot_angle = 28.0
	torch.spot_angle_attenuation = 0.7
	torch.shadow_enabled = true
	torch.light_volumetric_fog_energy = 0.9
	torch.visible = false
	cam.add_child(torch)
	torch.position = Vector3(0.18, -0.2, 0.0)
	cam.make_current()
	level.set_zone_light("secoffice", true, true)
	level.zones["secoffice"].night_dim = 1.0
	sh.zone.set_on(true, true)
	level.lift.set_powered(true)
	world.atmosphere.sun.visible = false
	_list()
	var want: PackedStringArray = args[args.find("--shots") + 1].split(",") if args.has("--shots") else PackedStringArray(_shots.keys())
	await get_tree().create_timer(1.0).timeout
	for shot_name in want:
		await _film(shot_name, preview)
	print("[trailer] done")
	get_tree().quit()


func _film(shot_name: String, preview: bool) -> void:
	var s: Dictionary = _shots[shot_name]
	hand = 0.0
	shake = 0.0
	fov = 60.0
	torch.visible = false
	torch.light_energy = 2.8
	torch.spot_angle = 28.0
	cam.environment = null
	if s.get("dark", false) and not _dark:
		_go_dark()
	(s.setup as Callable).call()
	var n: int = s.n
	var pre: int = s.get("pre", 24)
	var dir := _out.path_join(shot_name)
	var sheet: Image = null
	if preview:
		sheet = Image.create(960 * 2, 540 * 2, false, Image.FORMAT_RGB8)
	else:
		DirAccess.make_dir_recursive_absolute(dir)
	var tasks: Array[int] = []
	for i in range(-pre, n):
		(s.step as Callable).call(i / FPS, clampf(float(i) / (n - 1), 0.0, 1.0))
		_aim(i / FPS + 40.0)
		await RenderingServer.frame_post_draw
		if i < 0:
			continue
		if preview:
			var k := [0, int(n * 0.34), int(n * 0.67), n - 1].find(i)
			if k >= 0:
				var small := get_viewport().get_texture().get_image()
				small.convert(Image.FORMAT_RGB8)
				small.resize(960, 540, Image.INTERPOLATE_BILINEAR)
				sheet.blit_rect(small, Rect2i(0, 0, 960, 540), Vector2i((k % 2) * 960, (k / 2) * 540))
			continue
		var img := get_viewport().get_texture().get_image()
		var file := "%s/%05d.jpg" % [dir, i]
		tasks.append(WorkerThreadPool.add_task(func() -> void:
			img.convert(Image.FORMAT_RGB8)
			img.save_jpg(file, 0.95)))
	for id in tasks:
		WorkerThreadPool.wait_for_task_completion(id)
	if preview:
		sheet.save_jpg(_out.path_join("preview_%s.jpg" % shot_name), 0.85)
	print("[trailer] %s %d frames %s" % [shot_name, n, str(get_viewport().get_visible_rect().size)])
	for u in _undo:
		u.call()
	_undo.clear()
	for t in _things:
		if is_instance_valid(t):
			t.queue_free()
	_things.clear()


## The camera where the shot wants it, with its sway and shake.
func _aim(t: float) -> void:
	var r := Vector3(_noise.get_noise_2d(t * 0.7, 0.0), _noise.get_noise_2d(t * 0.6, 30.0), _noise.get_noise_2d(t * 0.5, 60.0)) * 0.045 * hand
	var p := Vector3(_noise.get_noise_2d(t * 0.8, 90.0), _noise.get_noise_2d(t * 0.9, 120.0), 0.0) * 0.05 * hand
	r += Vector3(_noise.get_noise_2d(t * 11.0, 200.0), _noise.get_noise_2d(t * 10.0, 230.0), _noise.get_noise_2d(t * 9.0, 260.0)) * 0.12 * shake
	p += Vector3(_noise.get_noise_2d(t * 9.0, 290.0), _noise.get_noise_2d(t * 12.0, 320.0), 0.0) * 0.09 * shake
	cam.global_transform = at * Transform3D(Basis.from_euler(r), p)
	cam.fov = fov


func _view(p: Vector3, yaw: float, pitch := 0.0, roll := 0.0) -> void:
	at = Transform3D(Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), deg_to_rad(roll))), p)


static func _ease(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


func _add(shot_name: String, n: int, setup: Callable, step: Callable, extra := {}) -> void:
	var s := {"n": n, "setup": setup, "step": step}
	s.merge(extra)
	_shots[shot_name] = s


## Running: the head's bounce (from distance walked) as an offset, and its roll.
static func _bounce(d: float, amount := 1.0) -> Vector3:
	return Vector3(sin(d * 2.4) * 0.05, -absf(sin(d * 2.4)) * 0.09, 0.0) * amount


# --------------------------------------------------------------------------------------------
# states and players
## The corridors after the breakdown (Wake's own look: a few lights left, fog, the office's red spilling out). For good.
func _go_dark() -> void:
	_dark = true
	var w := Wake.new()
	w.d = world.director
	w.hall = sh
	sh.zone.set_on(false, true)
	w._dark_corridors()
	w._stairs_fog()
	w._red_office()
	w._red_spill()
	set_meta("wake", w)


func _zombie(p: Vector3, yaw: float) -> Zombie:
	var z := Zombie.create(level)
	_things.append(z)
	z.player = player
	z.set_physics_process(false)
	z.set_process(false)
	z.place(p, yaw)
	z.moving = false
	return z


## Walks him `d` m on the way he faces and draws one frame.
func _stalk(z: Zombie, d: float, near := 0.0, roar := 0.0) -> void:
	z.moving = d > 0.0
	z.global_position += z.global_basis.z * d
	z._travel += d
	z._travel0 = z._travel
	z._at0 = z.global_position
	z._yaw0 = z.global_rotation.y
	z._near_k = near
	z._animate(1.0 / FPS)
	z._roar_k = roar


## Moves him so that his face is at `p`.
func _face_at(z: Zombie, p: Vector3) -> void:
	var h := z.model.global_transform * (z.model.bone_global("head") * Vector3(0, 0.1, -0.06))
	z.model.global_position += p - h


## The lit tubes under `root` out for this shot.
func _tubes_out(root: Node) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi.material_override as StandardMaterial3D
		if m and m.emission_enabled and m.emission_energy_multiplier > 0.8 and m.emission.v > 0.6 and m.emission.s < 0.35:
			mi.visible = false
			_undo.append(func() -> void: mi.visible = true)


func _luggage(p: Vector3, yaw: float, kind: String, sealed := false) -> Ntt:
	var n := Ntt.create(bh, bh.store)
	_things.append(n)
	n.set_physics_process(false)
	n.set_process(false)
	n.global_position = p
	n.global_rotation = Vector3(0, yaw, 0)
	n.pose(kind)
	if sealed:
		n._set_layers(Geo.VIS_SEALED | 1)
	return n


## A bright, saturated look for the 1987 commercial: `cam.environment` of its own, plus a sun.
func _commercial(sun_yaw: float, sun_energy: float, ambient: float) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.45, 0.72, 1.0)
	env.background_energy_multiplier = 1.4
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.95, 0.86)
	env.ambient_light_energy = ambient
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.0
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.12
	env.ssao_enabled = true
	env.ssao_radius = 1.6
	env.ssao_intensity = 2.2
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.45
	env.adjustment_contrast = 1.05
	cam.environment = env
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.93, 0.78)
	sun.light_energy = sun_energy
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	sun.rotation = Vector3(deg_to_rad(-32.0), deg_to_rad(sun_yaw), 0)
	level.add_child(sun)
	_things.append(sun)


## Every light under `root` scaled by `gain(light)`, put back after the shot.
func _dim(root: Node, gain: Callable) -> Array:
	var ls := []
	for l: Light3D in root.find_children("*", "Light3D", true, false):
		ls.append([l, l.light_energy])
		l.light_energy *= float(gain.call(l))
	_undo.append(func() -> void:
		for e: Array in ls:
			if is_instance_valid(e[0]):
				(e[0] as Light3D).light_energy = e[1])
	return ls


# --------------------------------------------------------------------------------------------
func _list() -> void:
	var o := BaggageHall.ORIGIN
	var so := ServiceHall.ORIGIN
	var wx := -23.65 - ServiceHall.HG            # W's middle
	var vx := -36.1 - ServiceHall.HG             # V's middle
	var st := {}                                 # what a shot keeps between its frames

	# ---- the 1987 commercial
	_add("ad_hall", 66, func() -> void:
		_commercial(200.0, 2.2, 0.85), func(_t: float, k: float) -> void:
		_view(Vector3(157.3 + 1.6 * k, -398.1 + 0.5 * k, 8.4 - 3.0 * k), -26.0 + 8.0 * k, 5.0)
		fov = 62.0)
	_add("ad_belt", 96, func() -> void:
		_commercial(150.0, 0.0, 1.15)
		var ln := bh.lines[1]
		ln.running = true
		ln.run = 1.0
		_undo.append(func() -> void: ln.running = false), func(_t: float, k: float) -> void:
		var rs := BaggageHall.run_start(1)
		_view(o + Vector3(15.05 - 0.55 * k, 1.72, float(rs.z) + 1.45), 60.0 - 3.0 * k, -20.0)
		fov = 52.0, {"pre": 60})

	# ---- the hall wakes up: its lights come on a row at a time, away from you
	_add("a_lights", 72, func() -> void:
		st.ls = _dim(bh, func(_l: Light3D) -> float: return 1.0)
		st.tube = bh._m.tube
		_undo.append(func() -> void: (st.tube as StandardMaterial3D).emission_energy_multiplier = 11.0), func(t: float, k: float) -> void:
		for e: Array in st.ls:
			var l := e[0] as Light3D
			var z := l.global_position.z - o.z
			var row := 0 if z > -11.5 else (1 if z > -18.0 else (2 if z > -25.0 else 3))
			var due: float = [0.2, 0.67, 1.13, 1.6][row]
			var lit := t >= due and not (t > due + 0.07 and t < due + 0.13)
			l.light_energy = float(e[1]) * 2.0 * ((1.0 if l is SpotLight3D or l is OmniLight3D or l is AreaLight3D else 0.0) if lit else 0.0)
		(st.tube as StandardMaterial3D).emission_energy_multiplier = 11.0 * clampf((t - 0.2) / 1.4, 0.0, 1.0)
		_view(o + Vector3(4.65, 1.75, -11.0 - 1.2 * k), 0.0, 2.0)
		fov = 66.0
		hand = 0.4)
	# low by a belt, cases coming at you
	_add("a_belt", 60, func() -> void:
		var ln := bh.lines[1]
		ln.running = true
		ln.run = 1.0
		_undo.append(func() -> void: ln.running = false)
		_dim(bh, func(_l: Light3D) -> float: return 1.5), func(_t: float, k: float) -> void:
		var rs := BaggageHall.run_start(1)
		_view(o + Vector3(16.9 - 0.5 * k, 1.62, float(rs.z) + 0.12), 88.0, -15.0, 7.0)
		fov = 58.0
		hand = 0.6, {"pre": 60})
	# the camera over the storage room's door: somebody stands there
	_add("a_cctv", 54, func() -> void:
		st.n = _luggage(o + Vector3(-13.1, 0, -12.15), PI * 0.5 + 0.2, "stand"), func(t: float, _k: float) -> void:
		var eye := o + Vector3(-7.4, 4.3, -13.9)
		at = Transform3D(Basis(), eye).looking_at(o + Vector3(-13.7, 1.15, -12.0))
		fov = 50.0
		var n := st.n as Ntt
		if t >= 0.0 and t < 0.03:
			n.pose("stand")
		if t > 1.05 and t < 1.09:                    # it looks up at you
			(n._parts.neck as Node3D).rotation = Vector3(-0.7, 0.35, 0.0)
			(n._parts.head as Node3D).rotation = Vector3(-0.2, 0.1, 0.5))
	# the storage room, your torch cutting out: every time it is back, the thing is nearer
	_add("a_blink", 120, func() -> void:
		_dim(bh.store, func(_l: Light3D) -> float: return 0.1)
		_tubes_out(bh.store)
		st.n = _luggage(o + Vector3(-25.0, 0, -9.2), PI * 0.5, "crouch", true), func(t: float, _k: float) -> void:
		var f := int(round(t * FPS))
		# [from frame, lit, x, pose]
		var beats := [[-99, true, -25.0, "crouch"], [36, false, 0.0, ""], [42, true, -21.8, "crooked"], [62, false, 0.0, ""],
			[67, true, -19.3, "lean"], [84, false, 0.0, ""], [88, true, -18.1, "crooked"], [100, false, 0.0, ""], [103, true, -17.05, "reach"], [113, false, 0.0, ""]]
		var now: Array = beats[0]
		for b: Array in beats:
			if f >= int(b[0]):
				now = b
				if f == int(b[0]) and b[1]:
					(st.n as Ntt).global_position = o + Vector3(float(b[2]), 0, -9.2 + (0.15 if f == 42 else 0.0))
					(st.n as Ntt).pose(b[3], 0.05)
		var lit: bool = now[1]
		var since := f - int(now[0])
		torch.visible = lit and not (f > 0 and since in [1, 2] and f < 100)
		_view(o + Vector3(-15.75 + 0.15 * clampf(t / 4.0, 0, 1), 1.58, -9.2), 90.0, -3.0)
		fov = 52.0
		torch.light_energy = 7.0
		hand = 1.0 + 0.7 * clampf(t / 3.5, 0.0, 1.0), {"pre": 40})
	# a steel door thrown shut on it
	_add("a_door", 24, func() -> void:
		st.n = _luggage(o + Vector3(-16.1, 0, -12.0), PI * 0.5, "reach", true)
		st.leaf = bh.store.hall_door.leaf
		(st.leaf as Node3D).rotation.y = deg_to_rad(float(bh.store.hall_door.get("open_deg", -88.0)))
		_undo.append(func() -> void: (st.leaf as Node3D).rotation.y = 0.0), func(t: float, _k: float) -> void:
		var open := deg_to_rad(float(bh.store.hall_door.get("open_deg", -88.0)))
		(st.leaf as Node3D).rotation.y = open * (1.0 - _ease((t - 0.1) / 0.24))
		if t > 0.0 and t < 0.32:
			(st.n as Ntt).global_position.x += 0.06
		torch.visible = true
		shake = 1.6 * clampf(1.0 - (t - 0.34) / 0.3, 0.0, 1.0) if t > 0.33 else 0.25
		_view(o + Vector3(-12.0 + 0.5 * _ease(t / 0.4), 1.6, -12.0), 90.0, -2.0)
		fov = 62.0)
	# running along the bridge over the lines
	_add("a_bridge", 30, func() -> void:
		pass, func(t: float, _k: float) -> void:
		var d := maxf(t, 0.0) * 5.2
		_view(o + Vector3(-3.4 + d, 3.2 + 1.62, -20.0) + _bounce(d, 1.3), -90.0 + 5.0 * sin(d), -9.0, 3.0 * sin(d * 2.4))
		torch.visible = true
		fov = 78.0
		shake = 0.5)
	# it is on you
	_add("a_lunge", 24, func() -> void:
		_dim(bh.store, func(_l: Light3D) -> float: return 0.0)
		_tubes_out(bh.store)
		st.n = _luggage(o + Vector3(-20.0, 0, -9.2), PI * 0.5, "reach", true), func(t: float, _k: float) -> void:
		var n := st.n as Ntt
		var k := clampf(t / 0.2, 0.0, 1.0)
		var head: Node3D = n._parts.head
		var eye := o + Vector3(-15.9, 1.6, -9.2)
		var want := eye + Vector3(-lerpf(2.8, 0.36, k * k), lerpf(-0.15, -0.08, k), 0.02 * sin(t * 70.0))
		n.global_position += want - (head.global_position + Vector3(0, 0.1, 0))
		head.rotation = Vector3(-0.35, 0.05 * sin(t * 50.0), 0.35 + 0.25 * sin(t * 43.0))
		torch.visible = true
		torch.light_energy = 2.0
		_view(eye, 90.0, 0.0, 6.0 * k)
		fov = lerpf(62.0, 56.0, k)
		shake = 1.8 * k)

	# ---- the lift breaking down
	_add("a_lift", 40, func() -> void:
		level.lift.open_now(0)
		var c0: Dictionary = level.lift.cars[0]
		for g: Array in [c0.leaves, c0.land_leaves]:
			for j in g.size():
				(g[j] as Node3D).position.x = Lift._leaf_x(j, false)
		level.lift.doors_open = false, func(t: float, _k: float) -> void:
		var f := int(round(t * FPS))
		level.lift.car_light(Shift1.RED, 0.15 if f % 7 in [2, 3] else 1.25)
		if f % 2 == 0:
			level.lift.show_text(Shift1.SCRAMBLE[absi(f * 7) % Shift1.SCRAMBLE.size()], "")
		_view(so + Vector3(vx, 1.6, -3.95), 0.0 + 2.0 * sin(t * 5.0), 6.0, 3.0 * sin(t * 9.0))
		fov = 78.0
		shake = 1.5)
	_add("a_glass", 26, func() -> void:
		st.esc = level.lift.cars[0].escape, func(t: float, _k: float) -> void:
		var f := int(round(t * FPS))
		if f == 3:
			Lift.escape_crack(st.esc)
		if f == 12:
			Lift.escape_shatter(st.esc)
		level.lift.car_light(Shift1.RED, 0.3 if f % 6 == 2 else 1.4)
		var gl: Vector3 = (st.esc.glass as Node3D).global_position
		var out: Vector3 = (st.esc.root as Node3D).global_basis.z
		at = Transform3D(Basis(), gl + out * 0.95 + Vector3(0, 0.12, 0)).looking_at(gl)
		fov = 56.0
		shake = 2.0 if f in [3, 4, 5, 12, 13, 14, 15] else 0.6)

	# ---- 4F after the breakdown
	# he comes down the red corridor after you, you backing off
	_add("a_run", 60, func() -> void:
		st.z = _zombie(so + Vector3(wx + 0.05, 0, -25.4), 0.0)
		for i in 40:
			_stalk(st.z, 0.03), func(t: float, _k: float) -> void:
		var d := maxf(t, 0.0)
		_stalk(st.z, 0.115 if t >= 0.0 else 0.0001, clampf(d * 1.2, 0.0, 1.0), 0.8 if t > 0.2 else 0.0)
		_view(so + Vector3(wx, 1.6, -20.7 + 2.5 * d) + _bounce(d * 3.0), 4.0 * sin(d * 5.0), -3.0, 3.0 * sin(d * 7.0))
		torch.visible = true
		torch.light_energy = 2.0
		fov = 56.0
		shake = 0.7, {"dark": true, "pre": 30})
	# down the stairs
	_add("a_stairs", 34, func() -> void:
		StairCore.unlock_gate(sh.stair_gates[0], true), func(t: float, _k: float) -> void:
		var d := maxf(t, 0.0) * 3.9
		var z := -2.2 - d
		var y := -clampf((-z - 2.6) / (11.0 * StairCore.TREAD), 0.0, 1.0) * StairCore.FLOOR_H * 0.5
		var q := sh.to_global(StairCore.hall_of(Vector3(-1.35, y + 1.6, z)))
		_view(q + _bounce(d, 1.4), 180.0 + 6.0 * sin(d * 1.3), -37.0, 4.0 * sin(d * 2.4))
		torch.visible = true
		torch.light_energy = 9.0
		torch.spot_angle = 44.0
		fov = 76.0
		shake = 0.6, {"dark": true, "pre": 30})
	# his face, in your torch
	_add("a_zface", 26, func() -> void:
		st.z = _zombie(so + Vector3(wx, 0, -17.6), 0.0), func(t: float, _k: float) -> void:
		_stalk(st.z, 0.05 if t >= 0.0 else 0.0001, 1.0, 1.0)
		var eye := so + Vector3(wx + 0.05, 1.56, -15.6)
		var k := clampf(t / 0.34, 0.0, 1.0)
		_face_at(st.z, eye + Vector3(0.0, -0.03, -lerpf(1.8, 0.62, k * k)))
		_view(eye, 0.0, 0.0, -8.0 * k)
		torch.visible = true
		torch.light_energy = 1.7
		torch.spot_angle = 46.0
		fov = 56.0
		shake = 1.2, {"dark": true})

	# ---- a quiet night shift (the second trailer), the lights still on
	_add("b_corr", 96, func() -> void:
		pass, func(t: float, _k: float) -> void:
		var d := maxf(t, 0.0) * 1.25
		_view(so + Vector3(vx, 1.6, -7.4 - d) + _bounce(d * 0.95, 0.35), 0.0, -2.0)
		fov = 66.0
		hand = 0.5)
	_add("b_boss", 90, func() -> void:
		var b := OfficeNpc.create(level.sec_root, Shift1.BOSS_AT, Shift1.BOSS_YAW)
		Terminal.office_layers(b)
		b.set_chair(level.sec_cctv_chair)
		_things.append(b), func(_t: float, k: float) -> void:
		_view(Vector3(-17.9 + 0.35 * k, 1.5, -26.3 - 0.1 * k), -66.0, -5.0)
		fov = 50.0
		hand = 0.25)
	_add("b_tap", 78, func() -> void:
		if not sh.janitor_closet.water_on:
			sh.janitor_closet._tap(), func(_t: float, _k: float) -> void:
		_view(Vector3(-198.75 + JanitorCloset.SHIFT, -318.5, -12.95), 90.0, -13.0)
		fov = 31.0, {"pre": 40})
	_add("b_bed", 78, func() -> void:
		var b := OfficeNpc.create_asleep(level.dorm_bed, Vector3(-0.04, 0.54, 0.0), 0.0)
		Geo.seal(b)
		_things.append(b), func(_t: float, k: float) -> void:
		_view(Vector3(-21.3, 1.5, -13.6 + 0.12 * k), -78.0, -26.0)
		fov = 50.0
		hand = 0.2)
	_add("b_peek", 84, func() -> void:
		pass, func(t: float, k: float) -> void:
		var d: Dictionary = sh.doors_by["자료실"]
		if t >= 0.25 and not d.get("open", false):
			ArchiveRoom.set_open(d, true)
		var pk := sh.find_child("Peeker", true, false) as Node3D
		var eye := Vector3(-171.1, -318.4, -20.6 - 0.45 * _ease(k))
		var face := (pk.global_position + pk.global_basis * Vector3(-0.22, 1.42, 0.0)) if pk else eye + Vector3(1, 0, -10)
		var z := _ease((t - 0.95) / 1.25)
		var on := Transform3D(Basis(), eye).looking_at(face).basis.get_euler()
		_view(eye, lerpf(-4.0, rad_to_deg(on.y), z), lerpf(0.0, rad_to_deg(on.x), z))
		fov = lerpf(54.0, 9.0, z)
		hand = lerpf(0.7, 0.12, z))
	# one ceiling camera on the same corridor, four times that night
	var watch := func() -> void:
		_view(so + Vector3(wx - 0.55, 2.95, -11.1), -3.0, -17.0)
		fov = 74.0
	_add("b_cctv1", 48, func() -> void:
		pass, func(_t: float, _k: float) -> void:
		watch.call())
	for spec: Array in [["b_cctv2", 48, -20.4, 0.6], ["b_cctv3", 48, -15.6, 0.5]]:
		_add(spec[0], spec[1], func() -> void:
			sh.zone.intensity = spec[3]
			st.z = _zombie(so + Vector3(wx + 0.2, 0, float(spec[2])), 0.05)
			var l := Geo.omni(level, so + Vector3(wx + 0.1, 1.9, float(spec[2]) - 1.7), Color(0.8, 1.0, 0.92), 4.5, 4.2)
			_things.append(l)
			_stalk(st.z, 0.0), func(_t: float, _k: float) -> void:
			_stalk(st.z, 0.0)
			watch.call())
	_add("b_cctv4", 62, func() -> void:
		st.z = _zombie(so + Vector3(wx - 0.35, 0, -12.95), 0.05)
		_stalk(st.z, 0.0)
		_undo.append(func() -> void: sh.zone.intensity = 1.0), func(t: float, _k: float) -> void:
		var z := st.z as Zombie
		var f := int(round(t * FPS))
		sh.zone.intensity = 0.12 if f in [9, 10, 11, 12, 20, 21, 33, 34, 40, 41, 42, 43, 44, 45, 46, 47] else 1.05
		_stalk(z, 0.0)
		var m: Dictionary = z.model.rot
		var up := clampf((t - 0.45) / 0.8, 0.0, 1.0)      # (his face comes up to the lens)
		m.head = Basis.from_euler(Vector3(lerpf(-0.3, 0.95, up) if f < 48 else 0.12, 0.1, 0.2 + 0.02 * sin(t * 40.0)))
		m.chest = Basis.from_euler(Vector3(0.25 * up, 0.0, 0.0))
		z.model.apply()
		watch.call()
		if f >= 48:                                     # (dark, and then it is right at the lens)
			_face_at(z, at.origin - at.basis.z * (0.62 - 0.012 * (f - 48)) + Vector3(0.0, -0.04, 0.0))
			if not is_instance_valid(st.get("ir")):
				st.ir = Geo.omni(level, at.origin + Vector3(0.0, 0.08, 0.0), Color(0.85, 1.0, 0.95), 0.5, 2.2)
				_things.append(st.ir))
	# the dark corridor: you look behind you, nothing; you look back
	_add("b_turn", 126, func() -> void:
		st.z = null, func(t: float, _k: float) -> void:
		var yaw := 0.0
		if t > 1.15:
			yaw = 168.0 * _ease((t - 1.15) / 0.95)
		if t > 2.75:
			yaw = 168.0 * (1.0 - _ease((t - 2.75) / 0.55))
		var eye := so + Vector3(vx, 1.6, -15.2 - 0.45 * _ease((t + 0.3) / 1.4))
		if t > 2.2 and st.z == null:
			st.z = _zombie(eye + Vector3(0.02, -1.6, -1.0), 0.0)
			_stalk(st.z, 0.0)
		if st.z:
			var k := clampf((t - 3.62) / 0.16, 0.0, 1.0)
			_stalk(st.z, 0.0, 0.15 + 0.85 * k, k)
			_face_at(st.z, eye + Vector3(0.03, -0.06, -lerpf(1.0, 0.56, k * k)))
		_view(eye, yaw, -1.0)
		torch.visible = true
		torch.light_energy = 1.7 if t < 3.4 else 2.2
		torch.spot_angle = 28.0 if t < 3.4 else 46.0
		fov = 58.0
		hand = 1.1
		shake = 1.6 if t > 3.62 else 0.0, {"dark": true, "pre": 36})
