@tool
class_name BevelBox
extends BoxMesh
## A box with rounded edges and corners (user 2026-12-12: "모든 에셋들이 전체적으로 리얼리스틱했으면 좋겠어 곡선도
## 섞여있고. 면 갯수도 많고 지금 너무 도형느낌 나"): every edge is a quarter round of `radius` in `segments` steps with
## smooth normals, so edges catch the light the way real sheet metal, wood and plastic do instead of meeting at a
## knife edge. Still a BoxMesh (size, and everything that reads it — Geo.fit_labels, the audits — works unchanged);
## its UVs follow BoxMesh's own layout (the round squeezed into each face's border), and its tangents follow each
## face's, bent with the normal. Made by Geo.box (shared per size, see Geo.box_mesh).

@export var radius := 0.01:
	set(v):
		radius = v
		request_update()
@export var segments := 2:
	set(v):
		segments = v
		request_update()

# BoxMesh's own face layout, read once from the engine: per face [axis, sign, u axis, v axis, uv origin, uv basis
# (Transform2D from face coords in -1..1), tangent (Vector4)], and the winding the engine treats as the front.
static var _faces: Array = []
static var _wind := 1.0


static func _learn() -> void:
	if not _faces.is_empty():
		return
	var arr := BoxMesh.new()
	arr.size = Vector3(2, 2, 2)
	var a: Array = arr.get_mesh_arrays()
	var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var tan: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	# the engine's front winding: the sign of the first triangle's cross product against its normal
	var t0 := pts[idx[0]]
	var t1 := pts[idx[1]]
	var t2 := pts[idx[2]]
	_wind = signf((t1 - t0).cross(t2 - t0).dot(nrm[idx[0]]))
	for ax in 3:
		for sg: float in [1.0, -1.0]:
			var want := Vector3.ZERO
			want[ax] = sg
			var ua := (ax + 1) % 3
			var va := (ax + 2) % 3
			var vs: Array[int] = []
			for i in pts.size():
				if nrm[i].dot(want) > 0.99:
					vs.append(i)
			# an affine map from the face's (u, v) in -1..1 to its UVs, from three of its corners
			var p0 := Vector2(pts[vs[0]][ua], pts[vs[0]][va])
			var p1 := Vector2(pts[vs[1]][ua], pts[vs[1]][va])
			var p2 := Vector2(pts[vs[2]][ua], pts[vs[2]][va])
			var k := 2
			while absf((p1 - p0).cross(p2 - p0)) < 0.5 and k + 1 < vs.size():
				k += 1
				p2 = Vector2(pts[vs[k]][ua], pts[vs[k]][va])
			var e := Transform2D(p1 - p0, p2 - p0, Vector2.ZERO).affine_inverse()
			var f := Transform2D(uvs[vs[1]] - uvs[vs[0]], uvs[vs[k]] - uvs[vs[0]], Vector2.ZERO)
			var m := f * e
			var o := uvs[vs[0]] - m.basis_xform(p0)
			var ti := vs[0] * 4
			_faces.append([ax, sg, ua, va, o, m, Vector4(tan[ti], tan[ti + 1], tan[ti + 2], tan[ti + 3])])


## The coordinates along one axis of a face's grid: the flat part between the rounds, and `s` steps into each round
## spaced so the round's angle grows evenly (the projection below turns tan into angle).
static func _ticks(h: float, inner: float, r: float, s: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for k in range(s, 0, -1):
		out.append(-(inner + r * tan(PI * 0.25 * k / s)))
	out.append(-inner)
	if inner > 1e-5:
		out.append(inner)
	for k in range(1, s + 1):
		out.append(inner + r * tan(PI * 0.25 * k / s))
	out[0] = -h
	out[out.size() - 1] = h
	return out


func _create_mesh_array() -> Array:
	_learn()
	var h := size * 0.5
	var r := minf(radius, minf(h.x, minf(h.y, h.z)) * 0.9)
	var s := maxi(1, segments)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	var pts := PackedVector3Array()
	var nrm := PackedVector3Array()
	var uvs := PackedVector2Array()
	var tns := PackedFloat32Array()
	var idx := PackedInt32Array()
	var inner := h - Vector3.ONE * r
	for f: Array in _faces:
		var ax: int = f[0]
		var sg: float = f[1]
		var ua: int = f[2]
		var va: int = f[3]
		var uo: Vector2 = f[4]
		var um: Transform2D = f[5]
		var ft: Vector4 = f[6]
		var tu := _ticks(h[ua], inner[ua], r, s)
		var tv := _ticks(h[va], inner[va], r, s)
		var base := pts.size()
		var face_t := Vector3(ft.x, ft.y, ft.z)
		for j in tv.size():
			for i in tu.size():
				var p := Vector3.ZERO
				p[ax] = sg * h[ax]
				p[ua] = tu[i]
				p[va] = tv[j]
				var c := p.clamp(-inner, inner)
				var d := p - c
				var n := d.normalized() if d.length_squared() > 1e-12 else Vector3.ZERO
				if n == Vector3.ZERO:
					n[ax] = sg
				pts.append(c + n * r)
				nrm.append(n)
				var q := Vector2(p[ua] / maxf(h[ua], 1e-6), p[va] / maxf(h[va], 1e-6))
				uvs.append(uo + um.basis_xform(q))
				var t := (face_t - n * n.dot(face_t))
				t = t.normalized() if t.length_squared() > 1e-8 else face_t
				tns.append_array([t.x, t.y, t.z, ft.w])
		var w := tu.size()
		for j in tv.size() - 1:
			for i in w - 1:
				var a := base + j * w + i
				var b := a + 1
				var c := a + w
				var d := c + 1
				# wind each quad as the engine's front faces wind
				var tri_n := (pts[b] - pts[a]).cross(pts[c] - pts[a])
				var o := nrm[a] + nrm[d]
				if signf(tri_n.dot(o)) == _wind or tri_n.length_squared() < 1e-14:
					idx.append_array([a, b, c, b, d, c])
				else:
					idx.append_array([a, c, b, b, c, d])
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_TANGENT] = tns
	arr[Mesh.ARRAY_INDEX] = idx
	return arr
