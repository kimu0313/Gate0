class_name CorridorDressing
extends RefCounted
## What hangs on the service corridors' walls (user, 2026-12-02: "복도에 안내 표지판이나 잡는 봉 등등 여러 요소들이 벽에
## 있었으면 좋겠어", and "엘베 고장 난 이후에도" — so it is part of the corridors, built with them, there before the lift
## breaks down and after you wake): an ivory handrail on steel brackets along every wall (broken at the doors and the
## openings, passing under the office's windows), steel corner guards on the outside corners, green exit-way lights
## low on the walls pointing to the stairs, extinguishers on floor stands under their red 소화기 signs, emergency light
## units and CCTV cameras up by the ceiling, light switches beside some doors. No direction signs or room directory
## (user, 2026-12-07, a shot of the blade sign "↑ 관리실 · 자료실 · 전력실 / ↑ 비상계단" and the 안내 GUIDE board by
## the lift: "이런 표지판 지워줘" — the flat ones where the way turns went with them). None of it is solid: all of it stays closer to the wall than you can
## get. Everything is placed on ServiceHall.wall_runs (each wall by its corridor face) from the HALLS rects, so it
## follows the corridors' width.

const RAIL_Y := 0.88              # the handrail's centre
const RAIL_OFF := 0.065           # ... out from the wall
const RAIL_R := 0.019
const INK := Color(0.93, 0.93, 0.9)

var hall: ServiceHall
var root: Node3D
var runs: Array[Dictionary]
var taken := {}                   # run index -> [[t0, t1], …]: stretches of wall something already hangs on
var _m := {}


static func build(h: ServiceHall) -> void:
	var c := CorridorDressing.new()
	c.hall = h
	c.runs = h.wall_runs
	c.root = Node3D.new()
	c.root.name = "CorridorDressing"
	h.add_child(c.root)
	c._mats()
	c._safety()
	c._rails()
	c._corner_guards()
	c._switches()


func _mats() -> void:
	_m.rail = Mats.std(Color(0.74, 0.7, 0.6), 0.42)                      # ivory PVC over the tube
	_m.bracket = Mats.std(Color(0.27, 0.28, 0.28), 0.45, 0.4)
	_m.guard = Mats.std(Color(0.56, 0.58, 0.57), 0.38, 0.35)
	_m.red = Mats.std(Color(0.7, 0.07, 0.05), 0.4)
	_m.white = Mats.std(Color(0.86, 0.86, 0.82), 0.5)
	_m.black = Mats.std(Color(0.04, 0.04, 0.045), 0.35)
	_m.glass = Mats.std(Color(0.02, 0.025, 0.03), 0.1, 0.2)


# --------------------------------------------------------------------------------------------
## Run lookup and frames: a wall by its axis, face, the side the corridor is on (n) and a point along it.
func _run(axis: String, face: float, n: float, t: float) -> int:
	for i in runs.size():
		var r: Dictionary = runs[i]
		if r.axis == axis and absf(float(r.face) - face) < 0.02 and signf(float(r.n)) == signf(n) and t >= float(r.a0) and t <= float(r.a1):
			return i
	push_warning("CorridorDressing: no wall %s %.2f (n %d) at %.2f" % [axis, face, int(n), t])
	return -1


static func _along(r: Dictionary) -> Vector3:
	return Vector3(0, 0, 1) if r.axis == "z" else Vector3(1, 0, 0)


static func _normal(r: Dictionary) -> Vector3:
	return Vector3(float(r.n), 0, 0) if r.axis == "z" else Vector3(0, 0, float(r.n))


## A point on run `r`'s corridor face: `t` along it, `y` up, `off` out into the corridor.
static func _pt(r: Dictionary, t: float, y: float, off: float) -> Vector3:
	if r.axis == "z":
		return Vector3(float(r.face) + float(r.n) * off, y, t)
	return Vector3(t, y, float(r.face) + float(r.n) * off)


## A frame on the wall: local +Z out into the corridor, +Y up.
func _holder(i: int, t: float, y: float) -> Node3D:
	var r: Dictionary = runs[i]
	var h := Node3D.new()
	root.add_child(h)
	h.position = _pt(r, t, y, 0.0)
	if r.axis == "z":
		h.rotation.y = PI / 2 if float(r.n) > 0.0 else -PI / 2
	else:
		h.rotation.y = 0.0 if float(r.n) > 0.0 else PI
	return h


func _take(i: int, t0: float, t1: float) -> void:
	if not taken.has(i):
		taken[i] = []
	taken[i].append([t0, t1])


## A transform for a unit mesh whose local Y runs along `y_dir` (scaled by `s.y`), X along `x_dir` (s.x).
static func _frame(y_dir: Vector3, x_dir: Vector3, s: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis(x_dir * s.x, y_dir * s.y, x_dir.cross(y_dir) * s.z), at)


# --------------------------------------------------------------------------------------------
## The handrail: along every wall at RAIL_Y, broken at doors and openings down to the floor (not under the office's
## windows, whose sills are over it), its ends turned back into the wall, on a bracket every 1.3 m or so.
func _rails() -> void:
	var tubes := []
	var stubs := []
	var bends := []
	var arms := []
	var roses := []
	for i in runs.size():
		var r: Dictionary = runs[i]
		var gaps := []
		for t: float in r.doors:
			gaps.append([t - 0.6, t + 0.6])
		for c: Array in r.cuts:
			if float(c[3]) < 1.0:
				gaps.append([float(c[0]) - 0.12, float(c[1]) + 0.12])
		var a_dir := _along(r)
		var n_dir := _normal(r)
		for seg: Array in _subtract(float(r.a0) + 0.32, float(r.a1) - 0.32, gaps):
			var a: float = seg[0]
			var b: float = seg[1]
			if b - a < 0.6:
				continue
			tubes.append(_frame(a_dir, n_dir, Vector3(1, b - a, 1), _pt(r, (a + b) * 0.5, RAIL_Y, RAIL_OFF)))
			for t: float in [a, b]:
				stubs.append(_frame(n_dir, a_dir, Vector3(1, RAIL_OFF, 1), _pt(r, t, RAIL_Y, RAIL_OFF * 0.5)))
				bends.append(Transform3D(Basis(), _pt(r, t, RAIL_Y, RAIL_OFF)))
				roses.append(_frame(n_dir, a_dir, Vector3(1.6, 0.008, 1.6), _pt(r, t, RAIL_Y, 0.0045)))
			var k := maxi(2, ceili((b - a - 0.5) / 1.3) + 1)
			for j in k:
				var t := a + 0.25 + (b - a - 0.5) * j / float(k - 1)
				roses.append(_frame(n_dir, a_dir, Vector3(1.6, 0.01, 1.6), _pt(r, t, RAIL_Y - 0.055, 0.0055)))
				arms.append(_frame(Vector3.UP, a_dir, Vector3(0.014, 0.014, RAIL_OFF), _pt(r, t, RAIL_Y - 0.055, RAIL_OFF * 0.5)))
				arms.append(_frame(Vector3.UP, a_dir, Vector3(0.012, 0.05, 0.012), _pt(r, t, RAIL_Y - 0.03, RAIL_OFF)))
	var tube := CylinderMesh.new()
	tube.top_radius = RAIL_R
	tube.bottom_radius = RAIL_R
	tube.height = 1.0
	tube.radial_segments = 12
	tube.rings = 1
	OfficeKit._multi(root, tube, _m.rail, tubes)
	OfficeKit._multi(root, tube, _m.rail, stubs)
	var ball := SphereMesh.new()
	ball.radius = RAIL_R
	ball.height = RAIL_R * 2.0
	ball.radial_segments = 12
	ball.rings = 6
	OfficeKit._multi(root, ball, _m.rail, bends)
	var disc := CylinderMesh.new()
	disc.top_radius = 0.02
	disc.bottom_radius = 0.02
	disc.height = 1.0
	disc.radial_segments = 12
	disc.rings = 1
	OfficeKit._multi(root, disc, _m.bracket, roses)
	var bar := BoxMesh.new()
	bar.size = Vector3.ONE
	OfficeKit._multi(root, bar, _m.bracket, arms)


## [a, b] less the gaps: the stretches left, [[from, to], …].
static func _subtract(a: float, b: float, gaps: Array) -> Array:
	var out := [[a, b]]
	for g: Array in gaps:
		var next := []
		for s: Array in out:
			if g[1] <= s[0] or g[0] >= s[1]:
				next.append(s)
				continue
			if g[0] > s[0]:
				next.append([s[0], g[0]])
			if g[1] < s[1]:
				next.append([g[1], s[1]])
		out = next
	return out


# --------------------------------------------------------------------------------------------
## Steel corner guards on the outside corners where the corridors meet and branch: (x, z) of the corner and the two
## faces' normals (out into the corridor).
func _corner_guards() -> void:
	var s: Rect2 = ServiceHall.HALLS.s
	var w: Rect2 = ServiceHall.HALLS.w
	var n: Rect2 = ServiceHall.HALLS.n
	var b: Rect2 = ServiceHall.HALLS.b
	var b2: Rect2 = ServiceHall.HALLS.b2
	var s2: Rect2 = ServiceHall.HALLS.s2
	for k: Array in [
			[-35.0, n.position.y, Vector3(-1, 0, 0), Vector3(0, 0, 1)],          # V meets N
			[-35.0, n.end.y, Vector3(-1, 0, 0), Vector3(0, 0, -1)],
			[w.position.x, n.end.y, Vector3(1, 0, 0), Vector3(0, 0, -1)],        # N meets W
			[w.position.x, b.position.y, Vector3(1, 0, 0), Vector3(0, 0, 1)],    # B off W
			[w.position.x, b.end.y, Vector3(1, 0, 0), Vector3(0, 0, -1)],
			[b2.end.x, b.end.y, Vector3(-1, 0, 0), Vector3(0, 0, -1)],           # B into B2
			[w.end.x, s.position.y, Vector3(-1, 0, 0), Vector3(0, 0, 1)],        # the office's corners on S
			[-12.25, s.position.y, Vector3(1, 0, 0), Vector3(0, 0, 1)],
			[s2.position.x, s.end.y, Vector3(1, 0, 0), Vector3(0, 0, -1)],       # S2 off S
			[s2.end.x, s.end.y, Vector3(-1, 0, 0), Vector3(0, 0, -1)],
			[w.end.x, s.end.y, Vector3(-1, 0, 0), Vector3(0, 0, -1)]]:           # S's wall beside the stairs' opening
		var c := Vector3(k[0], 0.76, k[1])
		var n1: Vector3 = k[2]
		var n2: Vector3 = k[3]
		for pair: Array in [[n1, n2], [n2, n1]]:
			var face: Vector3 = pair[0]
			var other: Vector3 = pair[1]
			# a leg on this face, from just past the edge back along the face (away from the other face's normal)
			var mid := c + face * 0.0025 + other * (0.004 - 0.027)
			var size := Vector3(0.054, 1.44, 0.004)
			var leg := Geo.box(root, mid, size if absf(face.z) > 0.5 else Vector3(0.004, 1.44, 0.054), _m.guard, false)
			leg.position = mid


# --------------------------------------------------------------------------------------------
## The safety fittings: exit-way lights low on the walls pointing toward the stairs, extinguishers, emergency lights,
## CCTV cameras.
func _safety() -> void:
	var v: Rect2 = ServiceHall.HALLS.v
	var n: Rect2 = ServiceHall.HALLS.n
	var w: Rect2 = ServiceHall.HALLS.w
	var s: Rect2 = ServiceHall.HALLS.s
	var e: Rect2 = ServiceHall.HALLS.e
	# the way out is the stair hall at W's south end: north up V, east along N, south down W; from E, west along S
	for g: Array in [["z", -35.0, -1.0, -14.0, Vector3(0, 0, -1)], ["z", -35.0, -1.0, -19.9, Vector3(0, 0, -1)],
			["x", n.end.y, -1.0, -31.9, Vector3(1, 0, 0)], ["z", w.position.x, 1.0, -16.6, Vector3(0, 0, 1)],
			["z", w.end.x, -1.0, -13.6, Vector3(0, 0, 1)], ["x", s.position.y, 1.0, -14.4, Vector3(-1, 0, 0)],
			["z", -12.25, 1.0, -16.0, Vector3(0, 0, 1)]]:
		_exit_light(g[0], g[1], g[2], g[3], g[4])
	for x: Array in [["z", v.position.x, 1.0, -14.6], ["x", n.position.y, 1.0, -29.6], ["z", -12.25, 1.0, -18.6],
			["x", s.position.y, 1.0, -19.3]]:
		_extinguisher(x[0], x[1], x[2], x[3])
	for el: Array in [["z", -35.0, -1.0, -7.0], ["z", v.position.x, 1.0, -25.9], ["z", w.end.x, -1.0, -21.72],
			["x", s.end.y, -1.0, -14.6], ["z", e.end.x, -1.0, -18.0]]:
		_emergency_light(el[0], el[1], el[2], el[3])
	_camera("z", v.position.x, 1.0, -7.6, Vector3(ServiceHall.FAR.x, 1.0, ServiceHall.FAR.z - 1.2))       # the lift
	_camera("x", n.end.y, -1.0, w.position.x - 0.35, Vector3(w.get_center().x, 1.0, -18.0))             # down W
	_camera("z", e.end.x, -1.0, -10.4, Vector3(-17.0, 1.0, s.get_center().y))                          # along S
	_camera("z", -12.25, 1.0, -21.1, Vector3(e.get_center().x, 1.0, -13.0))                            # down E


## A green exit-way light (통로유도등) low on a wall, its arrow toward `toward`.
func _exit_light(axis: String, face: float, n: float, t: float, toward: Vector3) -> void:
	var i := _run(axis, face, n, t)
	if i < 0:
		return
	var h := _holder(i, t, 0.42)
	Geo.box(h, Vector3(0, 0, 0.0255), Vector3(0.4, 0.15, 0.05), _m.white, false)
	var lit := Geo.box(h, Vector3(0, 0, 0.0515), Vector3(0.36, 0.11, 0.003), Mats.get_mat("exit_green"), false)
	var right := h.basis * Vector3(1, 0, 0)
	var text := "비상구  →" if toward.dot(right) > 0.0 else "←  비상구"
	Geo.fit(Geo.label(lit, text, Vector3(0, 0, 0.0018), 0.0, 48, Color(0.02, 0.15, 0.04), 0.0016), 0.3, 0.08)
	_take(i, t - 0.25, t + 0.25)


## An extinguisher on a red floor stand against a wall, its red 소화기 sign on the wall over it.
func _extinguisher(axis: String, face: float, n: float, t: float) -> void:
	var i := _run(axis, face, n, t)
	if i < 0:
		return
	var h := _holder(i, t, 0.0)
	Geo.box(h, Vector3(0, 0.031, 0.12), Vector3(0.24, 0.06, 0.2), _m.red, false)                   # the stand's tray
	Geo.box(h, Vector3(0, 0.2, 0.0125), Vector3(0.2, 0.3, 0.024), _m.red, false)                    # its back
	Geo.cyl(h, Vector3(0, 0.26, 0.12), 0.075, 0.4, _m.red)                                          # the cylinder
	Geo.sphere(h, Vector3(0, 0.46, 0.12), 0.074, _m.red).scale = Vector3(1, 0.35, 1)
	Geo.cyl(h, Vector3(0, 0.5, 0.12), 0.022, 0.06, _m.black)                                        # valve
	Geo.box(h, Vector3(0, 0.54, 0.105), Vector3(0.025, 0.014, 0.12), _m.black, false)              # lever
	var g := Geo.cyl(h, Vector3(0.03, 0.5, 0.15), 0.014, 0.008, _m.white)                          # gauge
	g.rotation.x = PI / 2
	var hose := Geo.cyl(h, Vector3(-0.06, 0.36, 0.16), 0.009, 0.28, _m.black)
	hose.rotation.z = 0.12
	Geo.box(h, Vector3(0, 0.25, 0.196), Vector3(0.08, 0.12, 0.002), _m.white, false)               # its label
	var sign := Geo.box(h, Vector3(0, 1.42, 0.0065), Vector3(0.3, 0.13, 0.012), _m.red, false)
	Geo.fit(Geo.label(sign, "소화기", Vector3(0, 0, 0.0065), 0.0, 72, INK, 0.0016, false, "print"), 0.22, 0.08)
	_take(i, t - 0.2, t + 0.2)


## An emergency light unit (비상조명등) high on a wall: a white box, two lamp heads, a green charging lamp.
func _emergency_light(axis: String, face: float, n: float, t: float) -> void:
	var i := _run(axis, face, n, t)
	if i < 0:
		return
	var h := _holder(i, t, 2.78)
	Geo.box(h, Vector3(0, 0, 0.0355), Vector3(0.34, 0.1, 0.07), _m.white, false)
	for sx: float in [-1.0, 1.0]:
		Geo.sphere(h, Vector3(sx * 0.105, -0.055, 0.05), 0.034, Mats.std(Color(0.9, 0.9, 0.86), 0.2)).scale = Vector3(1, 0.8, 1)
	Geo.box(h, Vector3(0, -0.01, 0.0705), Vector3(0.012, 0.012, 0.002), Mats.emissive(Color(0.2, 1.0, 0.35), 1.6), false)
	_take(i, t - 0.2, t + 0.2)


## A CCTV camera on a bracket under the ceiling, looking at `aim` (ServiceHall's space): housing, sun hood, lens, a
## red lamp.
func _camera(axis: String, face: float, n: float, t: float, aim: Vector3) -> void:
	var i := _run(axis, face, n, t)
	if i < 0:
		return
	var h := _holder(i, t, 2.95)
	Geo.box(h, Vector3(0, 0, 0.0065), Vector3(0.08, 0.12, 0.012), _m.white, false)
	Geo.box(h, Vector3(0, 0, 0.09), Vector3(0.03, 0.03, 0.16), _m.white, false)
	var cam := Node3D.new()
	h.add_child(cam)
	cam.position = Vector3(0, -0.035, 0.17)
	var d := h.basis.inverse() * (aim - (h.position + h.basis * cam.position))
	cam.basis = Basis.looking_at(d.normalized(), Vector3.UP)
	Geo.box(cam, Vector3(0, 0, -0.07), Vector3(0.09, 0.085, 0.24), _m.white, false)
	Geo.box(cam, Vector3(0, 0.05, -0.09), Vector3(0.105, 0.008, 0.27), _m.white, false)
	var lens := Geo.cyl(cam, Vector3(0, 0, -0.192), 0.032, 0.006, _m.glass)
	lens.rotation.x = PI / 2
	Geo.box(cam, Vector3(0.032, -0.03, -0.191), Vector3(0.008, 0.008, 0.004), Mats.emissive(Color(1.0, 0.1, 0.06), 2.0), false)
	_take(i, t - 0.1, t + 0.1)


# --------------------------------------------------------------------------------------------
## A light switch beside every other door, on whichever side is clear.
func _switches() -> void:
	var k := 0
	for i in runs.size():
		var r: Dictionary = runs[i]
		for d: float in r.doors:
			k += 1
			if k % 2 == 1:
				continue
			for t: float in [d + 0.72, d - 0.72]:
				if _clear(i, t, 0.06):
					var h := _holder(i, t, 1.2)
					Geo.box(h, Vector3(0, 0, 0.0055), Vector3(0.075, 0.12, 0.01), _m.white, false)
					Geo.box(h, Vector3(0, 0, 0.0115), Vector3(0.032, 0.052, 0.004), Mats.std(Color(0.8, 0.8, 0.76), 0.45), false)
					_take(i, t - 0.06, t + 0.06)
					break


## Whether `t` ± `half` on run `i` is clear of its ends, doors, openings and what already hangs there.
func _clear(i: int, t: float, half: float) -> bool:
	var r: Dictionary = runs[i]
	if t - half < float(r.a0) + 0.4 or t + half > float(r.a1) - 0.4:
		return false
	for d: float in r.doors:
		if absf(t - d) < 0.5 + half:
			return false
	for c: Array in r.cuts:
		if t + half > float(c[0]) - 0.1 and t - half < float(c[1]) + 0.1:
			return false
	for g: Array in taken.get(i, []):
		if t + half > float(g[0]) and t - half < float(g[1]):
			return false
	return true
