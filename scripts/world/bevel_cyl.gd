@tool
class_name BevelCyl
extends CylinderMesh
## A cylinder whose rims are rounded (`bevel`, in `bevel_steps` steps, smooth normals) instead of cut square: pipes,
## knobs, buttons, rivets and legs catch a highlight round their ends like turned or pressed metal (user 2026-12-12:
## "곡선도 섞여있고. 면 갯수도 많고"). Still a CylinderMesh (radius, height, radial_segments); UVs: the side wraps
## u round and v 0..0.5 top to bottom, the caps sit at (0.25, 0.75) top and (0.75, 0.75) bottom, radius 0.25 — as
## CylinderMesh lays them out. Made by Geo.cyl (shared per size).

@export var bevel := 0.004:
	set(v):
		bevel = v
		request_update()
@export var bevel_steps := 3:
	set(v):
		bevel_steps = v
		request_update()

static var _wind := 0.0


static func _learn() -> void:
	if _wind != 0.0:
		return
	var c := CylinderMesh.new()
	c.radial_segments = 8
	c.rings = 1
	var a: Array = c.get_mesh_arrays()
	var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	_wind = signf((pts[idx[1]] - pts[idx[0]]).cross(pts[idx[2]] - pts[idx[0]]).dot(nrm[idx[0]] + nrm[idx[1]] + nrm[idx[2]]))
	if _wind == 0.0:
		_wind = 1.0


func _create_mesh_array() -> Array:
	_learn()
	var R := maxf(top_radius, bottom_radius)
	var hh := height * 0.5
	var rb := clampf(bevel, 0.0, minf(R * 0.45, hh * 0.9))
	var n := maxi(3, radial_segments)
	var st := maxi(1, bevel_steps) if rb > 1e-5 else 0
	# the profile from the top rim's start round to the bottom rim's end: [radius, y, normal (r, y)]
	var prof: Array = []
	for k in st + 1:
		var a := PI * 0.5 * (1.0 - float(k) / maxf(1.0, st)) if st > 0 else 0.0
		prof.append([R - rb + rb * cos(a), hh - rb + rb * sin(a), Vector2(cos(a), sin(a))])
	for k in st + 1:
		var a := -PI * 0.5 * float(k) / maxf(1.0, st) if st > 0 else 0.0
		prof.append([R - rb + rb * cos(a), -hh + rb + rb * sin(a), Vector2(cos(a), sin(a))])
	if st == 0:
		prof = [[R, hh, Vector2(1, 0)], [R, -hh, Vector2(1, 0)]]
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	var pts := PackedVector3Array()
	var nrm := PackedVector3Array()
	var uvs := PackedVector2Array()
	var tns := PackedFloat32Array()
	var idx := PackedInt32Array()
	var total := 0.0
	var lens: Array[float] = [0.0]
	for k in range(1, prof.size()):
		total += Vector2(prof[k][0] - prof[k - 1][0], prof[k][1] - prof[k - 1][1]).length()
		lens.append(total)
	# the side band with its rounded rims
	for k in prof.size():
		for i in n + 1:
			var th := TAU * float(i) / n
			var cs := Vector2(sin(th), cos(th))
			var pr: Array = prof[k]
			var pn: Vector2 = pr[2]
			pts.append(Vector3(cs.x * pr[0], pr[1], cs.y * pr[0]))
			nrm.append(Vector3(cs.x * pn.x, pn.y, cs.y * pn.x).normalized())
			uvs.append(Vector2(float(i) / n, 0.5 * lens[k] / maxf(total, 1e-6)))
			tns.append_array([cs.y, 0.0, -cs.x, 1.0])
	var w := n + 1
	for k in prof.size() - 1:
		for i in n:
			_quad(idx, pts, nrm, k * w + i, k * w + i + 1, (k + 1) * w + i, (k + 1) * w + i + 1)
	# the caps, flat inside the rounds
	for top: bool in [true, false]:
		var y := hh if top else -hh
		var cr := R - rb
		var ny := 1.0 if top else -1.0
		var ctr := Vector2(0.25, 0.75) if top else Vector2(0.75, 0.75)
		var c0 := pts.size()
		pts.append(Vector3(0, y, 0))
		nrm.append(Vector3(0, ny, 0))
		uvs.append(ctr)
		tns.append_array([1.0, 0.0, 0.0, 1.0])
		for i in n + 1:
			var th := TAU * float(i) / n
			var cs := Vector2(sin(th), cos(th))
			pts.append(Vector3(cs.x * cr, y, cs.y * cr))
			nrm.append(Vector3(0, ny, 0))
			uvs.append(ctr + Vector2(cs.x, cs.y) * 0.25 * cr / maxf(R, 1e-6))
			tns.append_array([1.0, 0.0, 0.0, 1.0])
		for i in n:
			_tri(idx, pts, nrm, c0, c0 + 1 + i, c0 + 2 + i)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_TANGENT] = tns
	arr[Mesh.ARRAY_INDEX] = idx
	return arr


static func _tri(idx: PackedInt32Array, pts: PackedVector3Array, nrm: PackedVector3Array, a: int, b: int, c: int) -> void:
	var tn := (pts[b] - pts[a]).cross(pts[c] - pts[a])
	if signf(tn.dot(nrm[a] + nrm[b] + nrm[c])) == _wind or tn.length_squared() < 1e-16:
		idx.append_array([a, b, c])
	else:
		idx.append_array([a, c, b])


static func _quad(idx: PackedInt32Array, pts: PackedVector3Array, nrm: PackedVector3Array, a: int, b: int, c: int, d: int) -> void:
	_tri(idx, pts, nrm, a, b, c)
	_tri(idx, pts, nrm, b, d, c)
