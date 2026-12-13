extends SceneTree
## Makes a small prop's in-game mesh from a Tripo FBX (one mesh, its textures in the .fbm folder beside it): the desk
## lamp ("desk lamp 3d model.zip") and the desk telephone ("office telephone 3d model.zip"), user 2026-12-13.
##   godot --headless --path . --script res://tools/make_prop_model.gd -- <fbx> <name> <height m> [triangles, 6000] [yaw deg]
##   godot --headless --path . --import      (then set the .jpg imports to VRAM + mipmaps, the normal map as one)
## It turns the mesh Y-up (the FBX node lays it with its height along z, as tools/make_manager_model.gd notes), turns it
## `yaw` about Y, scales it to `height` with its foot at y 0 and its footprint centred on x/z 0, decimates it (the
## engine's own LOD generator, the level nearest `triangles`), adds tangents and saves assets/models/props/<name>_mesh.res;
## the textures go to assets/models/props/<name>_{albedo,normal,roughness,metallic}.jpg (load them with
## ManagerModel.material_for(PROPS + "<name>_%s.jpg")). It prints the size it came out at.

const OUT_DIR := "res://assets/models/props/"


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var fbx: String = args[0]
	var nm: String = args[1]
	var height := float(args[2])
	var target := int(args[3]) if args.size() > 3 else 6000
	var yaw := deg_to_rad(float(args[4])) if args.size() > 4 else 0.0
	var doc := FBXDocument.new()
	var st := FBXState.new()
	if doc.append_from_file(fbx, st) != OK:
		push_error("cannot read " + fbx)
		quit(1)
		return
	var root := doc.generate_scene(st)
	var mis := []
	_meshes(root, Transform3D(), mis)
	print("%d mesh(es)" % mis.size())
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for e: Array in mis:
		var mi: MeshInstance3D = e[0]
		var xf: Transform3D = e[1]
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var base := pos.size()
			var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			for k in p.size():
				pos.append(xf * p[k])
				nrm.append((xf.basis * n[k]).normalized())
				uv.append(u[k] if k < u.size() else Vector2.ZERO)
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			if ix.is_empty():
				for k in p.size():
					idx.append(base + k)
			else:
				for k in ix:
					idx.append(base + k)
	# Y-up: the node transform is baked in above; if its height still runs along z, lay it up
	var aabb := AABB(pos[0], Vector3.ZERO)
	for p in pos:
		aabb = aabb.expand(p)
	print("raw aabb ", aabb)
	var lay := aabb.size.z > aabb.size.y * 1.6 and not args.has("--keep-up")
	var turn := Basis(Vector3.UP, yaw)
	for k in pos.size():
		var p := pos[k]
		var n := nrm[k]
		if lay:
			p = Vector3(-p.x, p.z, p.y)
			n = Vector3(-n.x, n.z, n.y)
		pos[k] = turn * p
		nrm[k] = turn * n
	aabb = AABB(pos[0], Vector3.ZERO)
	for p in pos:
		aabb = aabb.expand(p)
	var s := height / aabb.size.y
	var c := Vector3(aabb.position.x + aabb.size.x * 0.5, aabb.position.y, aabb.position.z + aabb.size.z * 0.5)
	for k in pos.size():
		pos[k] = (pos[k] - c) * s
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = pos
	a[Mesh.ARRAY_NORMAL] = nrm
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = idx
	print("in: %d vertices, %d triangles" % [pos.size(), idx.size() / 3])
	var out_idx := idx
	if idx.size() / 3 > target:
		var im := ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
		im.generate_lods(25.0, 60.0, [])
		var best := -1
		for l in im.get_surface_lod_count(0):
			var n := im.get_surface_lod_indices(0, l).size()
			if best < 0 or absi(n - target * 3) < absi(im.get_surface_lod_indices(0, best).size() - target * 3):
				best = l
		if best >= 0:
			out_idx = im.get_surface_lod_indices(0, best)
	var remap := {}
	var np := PackedVector3Array()
	var nn := PackedVector3Array()
	var nu := PackedVector2Array()
	var ni := PackedInt32Array()
	ni.resize(out_idx.size())
	for k in out_idx.size():
		var v := out_idx[k]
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
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	print("out: %d vertices, %d triangles, size %s" % [(arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, am.get_aabb().size])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	print("mesh -> ", ResourceSaver.save(am, OUT_DIR + nm + "_mesh.res"))
	var fbm := fbx.get_base_dir().path_join(fbx.get_file().get_basename() + ".fbm")
	for t: Array in [["basecolor", "albedo", 1024], ["normal", "normal", 1024], ["roughness", "roughness", 512], ["metallic", "metallic", 512]]:
		var src := _find_tex(fbm, t[0])
		var img := Image.load_from_file(src)
		if img == null or img.is_empty():
			push_error("no texture " + src)
			continue
		img.resize(t[2], t[2], Image.INTERPOLATE_LANCZOS)
		var dst := ProjectSettings.globalize_path(OUT_DIR + nm + "_%s.jpg" % t[1])
		print("%s -> %s %d" % [t[0], t[1], img.save_jpg(dst, 0.92)])
	quit()


static func _meshes(n: Node, xf: Transform3D, out: Array) -> void:
	var here := xf
	if n is Node3D:
		here = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		out.append([n, here])
	for c in n.get_children():
		_meshes(c, here, out)


static func _find_tex(dir: String, kind: String) -> String:
	for f in DirAccess.get_files_at(dir):
		if f.to_lower().contains("_" + kind + "."):
			return dir.path_join(f)
	return ""
