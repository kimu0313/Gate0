extends Node
## Debug: `godot --path . --audio-driver Dummy --position -3000,0 res://scenes/game.tscn -- --skip-boot --chapter wake
## --walk-shots <dir>` (windowed): the creature's walk (Zombie) on a plain floor, twelve frames of one stride seen from
## the side and from ahead, each as one sheet (walk_side.png, walk_front.png), then up close reaching (walk_near.png);
## prints how far each planted foot slips (its drawn ankle against where it was set down) and how evenly the hips ride.

const W := 400
const H := 520
const N := 12

var world: Node3D


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[args.find("--walk-shots") + 1]
	DirAccess.make_dir_recursive_absolute(out)
	await get_tree().create_timer(0.6).timeout
	var vp := SubViewport.new()
	vp.size = Vector2i(W, H)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	add_child(vp)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.44, 0.46)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.82, 0.85)
	env.ambient_light_energy = 0.7
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.7, 0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	vp.add_child(sun)
	for i in 40:                       # (a ruled floor: 25 cm)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(4, 0.02, 0.25)
		mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.3, 0.3, 0.31) if i % 2 == 0 else Color(0.36, 0.36, 0.37)
		mi.material_override = mat
		mi.position = Vector3(0, -0.01, i * 0.25 - 1.0)
		vp.add_child(mi)
	var cam := Camera3D.new()
	cam.fov = 30
	vp.add_child(cam)
	for view: String in ["side", "front", "near"]:
		var root := Node3D.new()
		vp.add_child(root)
		var n := Zombie.create(root)
		n.place(Vector3.ZERO, 0.0)
		n.moving = true
		var dt := 1.0 / 60.0
		var cell := 0
		var sheet := Image.create(W * 6, H * 2, false, Image.FORMAT_RGB8)
		var slip := [0.0, 0.0]
		var low := 9.0
		var high := -9.0
		while cell < N:
			var k := (1.0 + Zombie.LURCH * cos(TAU * (n._travel / Zombie.STRIDE - 0.24))) / sqrt(1.0 - Zombie.LURCH * Zombie.LURCH)
			var step := Zombie.SPEED * k * dt
			n._travel += step
			n.position.z += step
			n._at0 = n.global_position
			n._travel0 = n._travel
			if view == "near":
				n._near_k = move_toward(n._near_k, 1.0, dt)
			n._animate(dt)
			for i in 2:
				var ft: Dictionary = n._feet[i]
				var bone: Transform3D = n.model.global_transform * n.model.bone_global("foot_l" if i == 0 else "foot_r")
				if float(ft.t) < 0.0 and n._travel > 1.0:
					# (the point it stands on: heel or ball, whichever is lower)
					var flat := Vector3(0, -Zombie.ANKLE, 0)
					var off := INF
					for q: Vector3 in [Zombie.BALL, Zombie.HEEL]:
						var now := bone * q
						var yw: float = float(ft.yaw) + PI + float(Zombie.GAIT[i].turn)
						var want: Vector3 = (ft.at as Vector3) + Basis(Vector3.UP, yw) * ((q - flat) * Zombie.TALL)
						off = minf(off, now.distance_to(want))
					slip[i] = maxf(slip[i], off)
			if n._travel > 1.0:
				low = minf(low, n._hips_y)
				high = maxf(high, n._hips_y)
			if n._travel >= Zombie.STRIDE * (2.0 + float(cell) / N):
				var at := n.global_position + Vector3(0, 0.92, 0)
				cam.position = at + (Vector3(4.4, 0.1, 0) if view == "side" else Vector3(0.35, 0.15, 4.4 if view == "front" else 3.4))
				cam.look_at(at)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := vp.get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(img, Rect2i(0, 0, W, H), Vector2i((cell % 6) * W, (cell / 6) * H))
				cell += 1
		sheet.save_png(out.path_join("walk_%s.png" % view))
		print("[walk] %s: planted feet slip at most %.1f / %.1f cm; hips ride %.1f cm" % [view, slip[0] * 100.0, slip[1] * 100.0, (high - low) * 100.0])
		n.queue_free()
		await get_tree().process_frame
	get_tree().quit()
