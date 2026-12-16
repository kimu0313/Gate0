extends SceneTree
## Makes a person's in-game model (ManagerModel) from a Tripo FBX (one A-posed mesh of millions of triangles, 8K
## textures in its .fbm folder, no rig): the manager (관리자: the user's second scan, 15b2e784….zip) and the player's own
## body (PlayerBody: "security guard 3d model.zip").
##   godot --headless --path . --script res://tools/make_manager_model.gd -- <fbx> [triangles, 80000] [name, manager] [bones]
##   godot --headless --path . --import      (then set the .jpg imports to VRAM + mipmaps, the normal map as one)
## `bones` = whose joint table it is skinned to: manager (ManagerModel.BONES, the default) guard (ManagerModel.PLAYER.bones, the
## player's body) or zombie (ManagerModel.ZOMBIE.bones, the thing on B1);
## `measure` prints, per 2 cm of height, the runs of vertices across x (with their depth) instead — read the joints off
## that (the crotch where the legs part, the knees and ankles where a leg narrows, the shoulders where the arms leave the
## chest, the fingertips at the arms' lowest point) into a new table: a mesh only fits the joints it was skinned to.
## It turns the mesh Y-up facing -Z, scales it to ManagerModel.HEIGHT with its feet at y 0, decimates it (the engine's
## own LOD generator, the level nearest the target), adds tangents, skins it and saves assets/models/npc/<name>_mesh.res;
## the textures go to assets/models/npc/<name>_{albedo,normal,roughness,metallic}.jpg.
##
## Weights: each vertex goes to the bone it is nearest (distance to the bone's segment less its radius), blended with
## that bone's parent and children only (so a thigh never pulls on the other leg); below the crotch, off the middle, only
## the leg on its side.

const OUT_DIR := "res://assets/models/npc/"
const SIGMA := 0.018

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var fbx: String = args[0]
	var target := int(args[1]) if args.size() > 1 else 80000
	var nm_out: String = args[2] if args.size() > 2 else "manager"
	var which: String = args[3] if args.size() > 3 else "manager"
	var table: Array = {"guard": ManagerModel.PLAYER.bones, "zombie": ManagerModel.ZOMBIE.bones}.get(which, ManagerModel.BONES)
	var crotch: float = table[7][2].y - 0.06            # below it (off the middle) a vertex belongs to its leg only
	var hand_x := (absf(table[4][3].x) + absf(table[7][3].x)) * 0.5      # (between the knee and the wrist)
	var hip0: Vector3 = table[0][2] + Vector3(-0.07, -0.03, 0)
	var hip1: Vector3 = table[0][2] + Vector3(0.07, -0.03, 0)
	var doc := FBXDocument.new()
	var st := FBXState.new()
	if doc.append_from_file(fbx, st) != OK:
		push_error("cannot read " + fbx)
		quit(1)
		return
	var root := doc.generate_scene(st)
	var mi: MeshInstance3D = root.get_child(0)
	var a := mi.mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var aabb := mi.mesh.get_aabb()
	print("aabb ", aabb)
	# the FBX node turns it -90° about X (its height runs along z); it faces +Y there, -Z in the game
	var s := ManagerModel.HEIGHT / aabb.size.z
	var cx := aabb.position.x + aabb.size.x * 0.5
	var cy := aabb.position.y + aabb.size.y * 0.5
	for i in pos.size():
		var p := pos[i]
		pos[i] = Vector3(-(p.x - cx), p.z - aabb.position.z, p.y - cy) * s
		var n := nrm[i]
		nrm[i] = Vector3(-n.x, n.z, n.y)
	a[Mesh.ARRAY_VERTEX] = pos
	a[Mesh.ARRAY_NORMAL] = nrm
	a[Mesh.ARRAY_TANGENT] = null
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(25.0, 60.0, [])
	var best := -1
	for l in im.get_surface_lod_count(0):
		var n := im.get_surface_lod_indices(0, l).size()
		if best < 0 or absi(n - target * 3) < absi(im.get_surface_lod_indices(0, best).size() - target * 3):
			best = l
	var idx := im.get_surface_lod_indices(0, best)
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var remap := {}
	var np := PackedVector3Array()
	var nn := PackedVector3Array()
	var nu := PackedVector2Array()
	var ni := PackedInt32Array()
	ni.resize(idx.size())
	for k in idx.size():
		var v := idx[k]
		if not remap.has(v):
			remap[v] = np.size()
			np.append(pos[v])
			nn.append(nrm[v])
			nu.append(uv[v])
		ni[k] = remap[v]
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = np
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_TEX_UV] = nu
	arr[Mesh.ARRAY_INDEX] = ni
	var stool := SurfaceTool.new()
	stool.create_from_arrays(arr)
	stool.generate_tangents()
	arr = stool.commit_to_arrays()
	np = arr[Mesh.ARRAY_VERTEX]
	print("lod %d: %d vertices, %d triangles" % [best, np.size(), (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3])
	if which == "measure":
		_slices(np)
		quit()
		return
	# weights
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	bones.resize(np.size() * 4)
	weights.resize(np.size() * 4)
	var nb := table.size()
	var kids := []
	for i in nb:
		kids.append([])
	for i in nb:
		var p: int = table[i][1]
		if p >= 0:
			kids[p].append(i)
	var count := PackedInt32Array()
	count.resize(nb)
	for vi in np.size():
		var v := np[vi]
		var d := PackedFloat32Array()
		d.resize(nb)
		# (out past the legs a hand hangs lower than the crotch: it belongs to its own arm only)
		var hand: bool = v.y < crotch and v.y > table[7][3].y and absf(v.x) > hand_x
		var leg_only: bool = v.y < crotch and absf(v.x) > 0.015 and not hand
		var near := -1
		for i in nb:
			var b: Array = table[i]
			var nm: String = b[0]
			if hand and nm != ("fore_l" if v.x < 0.0 else "fore_r"):
				d[i] = INF
				continue
			if leg_only and not (nm.begins_with("thigh") or nm.begins_with("shin") or nm.begins_with("foot")):
				d[i] = INF
				continue
			if leg_only and nm.ends_with("_l") != (v.x < 0.0):
				d[i] = INF
				continue
			var j0: Vector3 = b[2]
			var j1: Vector3 = b[3]
			if nm == "hips":
				j0 = hip0
				j1 = hip1
			d[i] = _seg_dist(v, j0, j1) - (0.13 if nm == "hips" else float(b[4]))
			if near < 0 or d[i] < d[near]:
				near = i
		var allowed: Array = [near] + kids[near]
		var par: int = table[near][1]
		if par >= 0:
			allowed.append(par)
		var ws := []
		for i: int in allowed:
			if d[i] == INF:
				continue
			ws.append([exp(-(d[i] - d[near]) / SIGMA), i])
		ws.sort_custom(func(x, y): return x[0] > y[0])
		ws = ws.slice(0, 4)
		var tot := 0.0
		for w in ws:
			tot += w[0]
		for k in 4:
			if k < ws.size():
				bones[vi * 4 + k] = ws[k][1]
				weights[vi * 4 + k] = ws[k][0] / tot
			else:
				bones[vi * 4 + k] = 0
				weights[vi * 4 + k] = 0.0
		count[near] += 1
	for i in nb:
		print("  %-8s %d" % [table[i][0], count[i]])
	arr[Mesh.ARRAY_BONES] = bones
	arr[Mesh.ARRAY_WEIGHTS] = weights
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	print("mesh -> ", ResourceSaver.save(am, OUT_DIR + nm_out + "_mesh.res"))
	# the textures, from 8K
	var fbm := fbx.get_base_dir().path_join(fbx.get_file().get_basename() + ".fbm")
	for t: Array in [["basecolor", "albedo", 2048], ["normal", "normal", 2048], ["roughness", "roughness", 1024], ["metallic", "metallic", 1024]]:
		var src := _find_tex(fbm, t[0])
		var img := Image.load_from_file(src)
		if img == null or img.is_empty():
			push_error("no texture " + src)
			continue
		img.resize(t[2], t[2], Image.INTERPOLATE_LANCZOS)
		var dst := ProjectSettings.globalize_path(OUT_DIR + nm_out + "_%s.jpg" % t[1])
		print("%s %dx%d -> %s %d" % [t[0], img.get_width(), img.get_height(), t[1], img.save_jpg(dst, 0.92)])
	quit()


## Per 2 cm of height: the runs of vertices across x (gaps over 3 cm part them), each with its depth (z).
static func _slices(pts: PackedVector3Array) -> void:
	var y := 0.01
	while y < ManagerModel.HEIGHT:
		var row := []
		for p in pts:
			if absf(p.y - y) < 0.01:
				row.append(p)
		row.sort_custom(func(a, b): return a.x < b.x)
		var out := ""
		var k := 0
		while k < row.size():
			var x0: float = row[k].x
			var z0: float = row[k].z
			var z1: float = row[k].z
			var x1 := x0
			k += 1
			while k < row.size() and row[k].x - x1 < 0.03:
				x1 = row[k].x
				z0 = minf(z0, row[k].z)
				z1 = maxf(z1, row[k].z)
				k += 1
			out += "  [%.3f %.3f | z %.3f %.3f]" % [x0, x1, z0, z1]
		print("%.2f%s" % [y, out])
		y += 0.02


static func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## The .fbm texture of that kind (Tripo names them <its id>_basecolor.jpg, _normal.jpg …).
static func _find_tex(fbm: String, kind: String) -> String:
	for f in DirAccess.get_files_at(fbm):
		if f.get_basename().ends_with("_" + kind):
			return fbm.path_join(f)
	return fbm.path_join(kind + ".jpg")
