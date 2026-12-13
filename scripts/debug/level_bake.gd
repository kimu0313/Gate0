extends Node
## Debug: `godot --headless --path . res://scenes/game.tscn -- --skip-boot --bake-level [res://path.tscn]` saves the
## level the game builds in code — the office (Terminal) and everything round it (ServiceHall: the corridors, the
## records room, the power room, the lift, the stair hall), with the night atmosphere — as a scene the Godot editor
## can open (default res://scenes/levels/level_4f.tscn; user: "고도엔진에서 열고싶어 게임 레벨디자인").
## It is a SNAPSHOT for looking at and laying out in the editor: the game still builds the level from code, so changes
## made to the saved scene do not reach the game. Re-run this after changing the level code.
## What differs from the running game:
## - the corridors stand round the office where they belong (in the game they are built ServiceHall.ORIGIN away and
##   joined to the office through portals; their layout is in the office's own coordinates);
## - what only the portals need is gone or hidden: the portal views and the mirror's camera are dropped (they work
##   only with the game's code; the mirror's glass is dark), the geometry behind doorways (Geo.VIS_PORTAL_HIDDEN: the
##   dark boxes, the window backings) is hidden, and the corridors' lights no longer light the office's layer
##   (nothing casts shadows: they would shine through the office's walls now that it stands beside them);
## - every light zone is on, the lift has power;
## - the 4th floor's ceilings are gathered under one node, "Ceilings" (hide it to look down on the layout);
## - the night grade's colour LUT is left out (a 3D texture made in code does not save);
## - no scripts: every node keeps its type, transform, mesh, material and light but not the game's code (it needs the
##   build's state and would only spam errors if the scene were run on its own);
## - auto-generated node names ("@MeshInstance3D@123") get plain ones.

var world: Node3D
var level: Terminal

const DEFAULT_PATH := "res://scenes/levels/level_4f.tscn"


func _ready() -> void:
	# let the build settle (deferred builders, zone fades, probes)
	for i in 3:
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	var path := DEFAULT_PATH
	var args := OS.get_cmdline_user_args()
	var k := args.find("--bake-level")
	if k >= 0 and k + 1 < args.size() and args[k + 1].begins_with("res://"):
		path = args[k + 1]
	var t := level
	for zn in t.zones:
		t.set_zone_light(zn, true, true)
	(t.zones.secoffice as LightZone).night_dim = 1.0
	for n in t.find_children("*", "", true, false):
		if n is Lift:
			(n as Lift).set_powered(true)
	await get_tree().process_frame
	var root := Node3D.new()
	root.name = "Level4F"
	world.add_child(root)
	world.atmosphere.reparent(root)
	world.atmosphere.name = "Atmosphere"
	t.reparent(root)
	var hall := t.service_hall
	hall.position = Vector3.ZERO             # the corridors back round the office
	var stats := {"portals": 0, "viewports": 0, "hidden": 0, "lights": 0, "scripts": 0, "renamed": 0}
	# the portal views and the mirror's camera: only the game's code drives them
	var portal_mats: Array = []
	for n in root.find_children("*", "", true, false):
		if not is_instance_valid(n):
			continue
		if n is PortalView:
			var m: ShaderMaterial = n.get("_mat")
			if m:
				m.set_shader_parameter("view", null)
				m.set_shader_parameter("live", false)
				portal_mats.append(m)
			n.get_parent().remove_child(n)
			n.free()
			stats.portals += 1
		elif n is Mirror:
			var mm: ShaderMaterial = n.get("_mat")
			if mm:
				mm.set_shader_parameter("view", null)
				mm.set_shader_parameter("live", false)
			var vp: SubViewport = n.get("_vp")
			if vp:
				vp.get_parent().remove_child(vp)
				vp.free()
				stats.viewports += 1
	for n in root.find_children("*", "SubViewport", true, false):
		n.get_parent().remove_child(n)
		n.free()
		stats.viewports += 1
	for n in root.find_children("*", "", true, false):
		if n is GeometryInstance3D:
			var g := n as GeometryInstance3D
			var portal_surface := portal_mats.has(g.material_override)
			if g is MeshInstance3D and not portal_surface:
				var mi := g as MeshInstance3D
				for s in mi.get_surface_override_material_count():
					if portal_mats.has(mi.get_surface_override_material(s)):
						portal_surface = true
			if g.layers & Geo.VIS_PORTAL_HIDDEN or portal_surface:
				g.visible = false
				stats.hidden += 1
	for l in hall.find_children("*", "Light3D", true, false):
		var light := l as Light3D
		if light.light_cull_mask & Terminal.VIS_OFFICE:
			light.light_cull_mask &= ~Terminal.VIS_OFFICE
			stats.lights += 1
	# the night grade's 3D LUT (Atmosphere.grade_lut, an ImageTexture3D) does not save — an empty one would spoil the
	# editor's view, so the snapshot goes without it (the rest of the environment: fog, exposure, contrast, stays)
	var env := (world.atmosphere.world_env as WorldEnvironment).environment
	if env and env.adjustment_color_correction is ImageTexture3D:
		env.adjustment_color_correction = null
	# the ceilings of the 4th floor (thin, wide, flat meshes between 2.4 and 4.5 m up) gathered under one node, so the
	# editor can hide them all at once and look down on the layout
	var ceilings := Node3D.new()
	ceilings.name = "Ceilings"
	root.add_child(ceilings)
	stats["ceilings"] = 0
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.visible or mi.get_parent() == ceilings:
			continue
		var box := mi.global_transform * mi.get_aabb()
		var c := box.get_center()
		if box.size.y < 0.35 and box.size.x > 0.8 and box.size.z > 0.8 and c.y > 2.4 and c.y < 4.5:
			mi.reparent(ceilings, true)
			stats.ceilings += 1
	# no scripts, plain names, everything owned by the saved root
	_own(root, root, stats)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err != OK:
		print("[bake] FAIL pack: %s" % error_string(err))
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var flags := ResourceSaver.FLAG_COMPRESS if path.ends_with(".scn") else 0
	err = ResourceSaver.save(ps, path, flags)
	if err != OK:
		print("[bake] FAIL save %s: %s" % [path, error_string(err)])
		get_tree().quit(1)
		return
	var size := FileAccess.open(path, FileAccess.READ).get_length()
	print("[bake] saved %s (%.1f MB, %d nodes): %d portals and %d viewports dropped, %d portal-only meshes hidden, %d corridor lights kept off the office's layer, %d ceilings gathered, %d scripts removed, %d nodes renamed"
			% [path, size / 1048576.0, _count(root), stats.portals, stats.viewports, stats.hidden, stats.lights, stats.ceilings, stats.scripts, stats.renamed])
	print("[bake] PASS")
	get_tree().quit(0)


## Strips scripts, names auto-named nodes, and sets the owner of everything under `n` to `root` (an instanced scene
## keeps its own insides).
func _own(n: Node, root: Node, stats: Dictionary) -> void:
	var names := {}
	for c in n.get_children():
		if c.get_script() != null:
			c.set_script(null)
			stats.scripts += 1
		var nm := String(c.name)
		if nm.contains("@"):
			var base := c.get_class()
			var i: int = names.get(base, 0) + 1
			names[base] = i
			c.name = "%s_%d" % [base, i]
			stats.renamed += 1
		c.owner = root
		if c.scene_file_path == "":
			_own(c, root, stats)


func _count(n: Node) -> int:
	var total := 1
	for c in n.get_children():
		total += _count(c)
	return total
