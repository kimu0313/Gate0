extends Node
## Debug: `godot --path . res://scenes/game.tscn -- --skip-boot --level-shots <dir> [--shots a,b] [--settle s] [--bench]`
## captures the Terminal's SKETCH_SHOTS (fixed views; render at the shot's aspect, e.g. --resolution 1920x1258) and quits.

var level: Node3D          # the Terminal: provides SKETCH_SHOTS
var player: Player


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.5).timeout
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[args.find("--level-shots") + 1] if args.find("--level-shots") + 1 < args.size() else OS.get_user_data_dir() + "/level_shots"
	DirAccess.make_dir_recursive_absolute(out_dir)
	var only := PackedStringArray()
	if args.find("--shots") >= 0 and args.find("--shots") + 1 < args.size():
		only = args[args.find("--shots") + 1].split(",")
	var wait := float(args[args.find("--settle") + 1]) if args.find("--settle") >= 0 else 0.9
	if player == null:
		player = level.get("player")
	# the player's own body stands wherever the story left you: out of the free cameras' views. `--from-player`: each
	# view is taken through the player's own eye instead (you stand there, looking that way), body and all
	var from_player := args.has("--from-player")
	if args.has("--torch") and player:             # (the flashlight on; with --from-player)
		player.toggle_flashlight(1)
	if args.has("--uniform"):                     # (in the duty uniform, as after the office’s locker)
		Game.set_flag("uniform")
	if player and player.has_node("Body") and not from_player:
		player.get_node("Body").queue_free()
	if level is Terminal:
		# the terminal's zones start switched off: light the office the way the story does
		for zn in level.zones:
			level.set_zone_light(zn, true, true)
			level.zones[zn].night_dim = 1.0
		if level.lift:                                   # (the story leaves it dead: its displays and rings lit for the views)
			level.lift.set_powered(true)
			if args.has("--shut-lift"):                  # (the landing doors shut, for a look at them)
				level.lift.shut()
		# `--open-doors 청소도구함실,자료실`: swing those corridor doors open first (rooms seen from their doorways)
		if args.find("--open-doors") >= 0 and args.find("--open-doors") + 1 < args.size() and level.service_hall:
			for plate in args[args.find("--open-doors") + 1].split(","):
				var d: Dictionary = level.service_hall.doors_by.get(plate, {})
				if d.has("open"):
					ArchiveRoom.set_open(d, true)
		# `--manager`: the manager where the story puts him — at the CCTV room's console (the story's own, when it has
		# seated him already) and asleep on the duty-room bed
		if args.has("--manager"):
			var seated: OfficeNpc = null
			for n in level.sec_root.get_children():
				if n is OfficeNpc and not n.standing and not n.asleep:
					seated = n
			if seated == null:
				seated = OfficeNpc.create(level.sec_root, Shift1.BOSS_AT, Shift1.BOSS_YAW)
				Terminal.office_layers(seated)
				seated.set_chair(level.sec_cctv_chair)
			if args.has("--turned"):                     # (turned round to talk, as if you stood at the CCTV room's doorway)
				seated._look = 1.0
				seated._look_want = 1.0
				player.teleport(Transform3D(Basis(), level.to_global(Vector3(-16.4, 0.05, -26.95))))
			var asleep := OfficeNpc.create_asleep(level.dorm_bed, Vector3(-0.04, 0.54, 0.0), 0.0)
			Geo.seal(asleep)
		await get_tree().create_timer(1.0).timeout
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(n as CanvasLayer).visible = false
	for s in level.SKETCH_SHOTS:
		if not only.is_empty() and not (s[0] in only):
			continue
		if from_player:
			var eye: Vector3 = level.to_global(s[1])
			var yaw := deg_to_rad(float(s[2]))
			player.teleport(Transform3D(Basis(Vector3.UP, yaw), eye - Vector3(0, Player.EYE_HEIGHT, 0)))
			player.set_look(yaw, deg_to_rad(float(s[5]) if s.size() > 5 else 0.0))
			player.camera.make_current()
			await get_tree().create_timer(wait).timeout
			await _capture(out_dir, s[0])
			continue
		var cam := _sketch_camera(s[1], s[2], s[3], s[4], s[5] if s.size() > 5 else 0.0)
		await get_tree().create_timer(wait).timeout
		await _capture(out_dir, s[0])
		cam.queue_free()
	player.camera.make_current()
	get_tree().quit()


## Level camera looking along -Z turned by `yaw`, with the frustum shifted so the vanishing point of its axis
## lands at `vp` (fractions of the image) and the vertical field of view is `vfov`; `pitch` (deg, up +) tilts it.
func _sketch_camera(eye: Vector3, yaw: float, vp: Vector2, vfov: float, pitch := 0.0) -> Camera3D:
	var cam := Camera3D.new()
	level.add_child(cam)
	cam.position = eye
	cam.rotation = Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0)
	var aspect := get_viewport().get_visible_rect().size.aspect()
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.05
	cam.far = 600.0              # the player's far plane: the skyline past the airfield shows
	cam.size = 2.0 * cam.near * tan(deg_to_rad(vfov) * 0.5)
	cam.frustum_offset = Vector2((0.5 - vp.x) * cam.size * aspect, (vp.y - 0.5) * cam.size)
	cam.make_current()
	return cam


func _capture(out_dir: String, shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, shot_name])
	print("level shot: ", shot_name)
	if OS.get_cmdline_user_args().has("--bench"):
		await _bench(shot_name)


func _bench(shot_name: String) -> void:
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var gpu := 0.0
	var cpu := 0.0
	for i in 60:
		await RenderingServer.frame_post_draw
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	print("bench %s gpu=%.2fms cpu=%.2fms" % [shot_name, gpu / 60.0, cpu / 60.0])
