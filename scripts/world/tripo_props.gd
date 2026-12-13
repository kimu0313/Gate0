class_name TripoProps
extends RefCounted
## Tripo P2.0 prop meshes: assets/models/<zone>/<id>.glb (front = +Z, pivot = floor centre, mesh only) sharing one
## atlas material per zone (<zone>_albedo / _normal / _orm: AO, roughness, metallic). Built by blender_zone.py in
## the GATE0_Tripo_References folder; see assets/models/<zone>/<zone>_report.json for budgets.

const MODELS := "res://assets/models/"

static var _atlas := {}


## The shared atlas material of a zone.
static func atlas(zone: String) -> StandardMaterial3D:
	if _atlas.has(zone):
		return _atlas[zone]
	var dir := MODELS + zone + "/" + zone
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(dir + "_albedo.png")
	m.normal_enabled = true
	m.normal_texture = load(dir + "_normal.png")
	var orm: Texture2D = load(dir + "_orm.png")
	m.ao_enabled = true
	m.ao_texture = orm
	m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness_texture = orm
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.metallic = 1.0
	m.metallic_texture = orm
	m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	_atlas[zone] = m
	return m


## False with `-- --no-tripo` (every prop falls back to its code-built version, for before/after captures).
static func exists(zone: String, id: String) -> bool:
	if OS.get_cmdline_user_args().has("--no-tripo"):
		return false
	return ResourceLoader.exists(MODELS + zone + "/" + id + ".glb")


## Instances a prop under `parent` at `pos` turned `rot_y` (radians), every mesh using the zone atlas
## (or `material` when given, e.g. a tinted copy). `size` stretches it to those bounds (see fit), `collide`
## then adds a box blocker around it.
static func spawn(parent: Node, zone: String, id: String, pos := Vector3.ZERO, rot_y := 0.0, collide := false,
		material: Material = null, size := Vector3.ZERO) -> Node3D:
	var n: Node3D = (load(MODELS + zone + "/" + id + ".glb") as PackedScene).instantiate()
	parent.add_child(n)
	n.position = pos
	n.rotation.y = rot_y
	var mat: Material = material if material else atlas(zone)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = mat
	if size != Vector3.ZERO:
		fit(n, size)
	if collide:
		var bb := bounds(n)
		Geo.blocker(parent, n.position + n.basis * bb.get_center(), bb.size * n.scale, rot_y)
	return n


## Local bounds of a prop's meshes (its own space, before the node's transform).
static func bounds(n: Node3D) -> AABB:
	var bb := AABB()
	var first := true
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var b := mi.transform * mi.get_aabb()
		bb = b if first else bb.merge(b)
		first = false
	return bb


## Stretches a placed prop so its bounds become `size` (metres; 0 keeps that axis).
static func fit(n: Node3D, size: Vector3) -> void:
	var bb := bounds(n)
	n.scale = Vector3(size.x / bb.size.x if size.x > 0.0 else 1.0, size.y / bb.size.y if size.y > 0.0 else 1.0,
			size.z / bb.size.z if size.z > 0.0 else 1.0)


## Moves a placed (and fitted) prop so the centre of its bounds lands on `centre` (parent space).
static func centre_on(n: Node3D, centre: Vector3) -> void:
	n.position = centre - n.basis * bounds(n).get_center()


## Frontmost local z of the prop's vertices above local height `min_y` (e.g. a monitor's screen face, not its
## foot), for putting screens and labels flush on a Tripo body.
static func face_z(n: Node3D, min_y := -INF) -> float:
	var best := -INF
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			for v: Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var p := mi.transform * v
				if p.y >= min_y and p.z > best:
					best = p.z
	return best


## Splits a placed prop's meshes at local height `cut_y` (by each triangle's middle) and returns a pivot Node3D
## holding what is above it, on the vertical axis through the prop's own origin: an office chair's seat and back
## swivel on it while its base and casters stay put (user: "의자랑 몸 전체가 돌아가게"). Cut through the gas
## column, which runs up the origin, so turning the top leaves the column whole. The meshes are this prop's own
## copies (the GLB's mesh is shared by every copy of it).
static func swivel(n: Node3D, cut_y: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = "Swivel"
	n.add_child(pivot)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.get_parent() == pivot:
			continue
		var xf := Transform3D()
		var p: Node = mi
		while p != n:
			xf = (p as Node3D).transform * xf
			p = p.get_parent()
		var low := ArrayMesh.new()
		var high := ArrayMesh.new()
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
			var lo := PackedInt32Array()
			var hi := PackedInt32Array()
			for t in range(0, idx.size(), 3):
				var mid := (xf * v[idx[t]] + xf * v[idx[t + 1]] + xf * v[idx[t + 2]]) / 3.0
				var into := hi if mid.y > cut_y else lo
				into.append_array([idx[t], idx[t + 1], idx[t + 2]])
			for pair: Array in [[low, lo], [high, hi]]:
				if (pair[1] as PackedInt32Array).is_empty():
					continue
				var b := a.duplicate()
				b[Mesh.ARRAY_INDEX] = pair[1]
				(pair[0] as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
				var m := mi.mesh.surface_get_material(s)
				if m:
					(pair[0] as ArrayMesh).surface_set_material((pair[0] as ArrayMesh).get_surface_count() - 1, m)
		mi.mesh = low
		var top := MeshInstance3D.new()
		top.mesh = high
		top.material_override = mi.material_override
		top.layers = mi.layers
		top.cast_shadow = mi.cast_shadow
		pivot.add_child(top)
		top.transform = xf
	return pivot
