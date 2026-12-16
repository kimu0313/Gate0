class_name BhsGantry
extends RefCounted
## B1's walkways in the air and the extra conveyors (2026-12-14, user: "공간 크기랑 배치자체는 마음에 드는데 전 공간처럼
## 복잡한 레일이랑 위로 올라갈 수 있는 계단? 길 같은거 많은 그런 복잡한 배치가 없는데 마음에 들지 않아. 복잡하게 해줘"):
## the room layout stays (BaggageHall's 2026-12-14 plan); over it, all of it walkable:
##   - the gantry (L1, the lobby deck's level): W1 north from the deck's north-west corner, the bridge N1 across the hall
##     over the aisle and the turns, E1 back south to the deck's north-east corner — a ring over the strip; S1 down from
##     N1's west end into the problem bags.
##   - the upper walk (L2): a short stair SU up from N1 over the aisle, U1 along the aisle's west side to the far wall, U2
##     along the far wall over where the four lines come in, S3 down from its east end into the handlers' corner.
##   - two step-over crossovers (X1, X2) over the side runs, so the strip and the north corners join on foot.
##   - two transfer conveyors (T1, T2) high along the hall, wall to wall, always running (2026-12-15).
## Everything hangs from the slab on rods (none through the pipes, trays, ducts or fittings) or stands clear of the lines.
## Built by BaggageHall._build after its ceiling, before the zones; BaggageHall._hang_top reads WALKS (lines under a walk
## hang from it), b1_plan draws it.

const L1 := BaggageHall.DECK_Y        # the gantry: the lobby deck's level (3.2)
const L2 := 4.6                       # the upper walk (over the lines' high run at 3.1)
const XO := 1.9                       # a crossover's platform (over the bags on a low run)
const W1 := Rect2(-4.2, -20.6, 1.2, 10.0)        # x -4.2..-3.0, z -20.6..-10.6
const N1 := Rect2(-4.2, -20.6, 13.15, 1.2)       # x -4.2..8.95, z -20.6..-19.4
const E1 := Rect2(7.75, -19.4, 1.2, 8.8)         # x 7.75..8.95, z -19.4..-10.6
const U1 := Rect2(2.45, -30.65, 1.1, 8.05)       # x 2.45..3.55, z -30.65..-22.6
const U2 := Rect2(0.0, -31.85, 11.1, 1.2)        # x 0..11.1, z -31.85..-30.65 (along the far wall)
## The walks and their floors (BaggageHall._hang_top: a line under one hangs from it).
const WALKS := [[W1, L1], [N1, L1], [E1, L1], [U1, L2], [U2, L2]]
## The stairs: [x0, x1, z at the foot, y at the foot, z at the top, y at the top].
const S1 := [-4.15, -3.05, -25.4, 0.0, -20.6, L1]           # N1's west end down (north) into the problem bags
const SU := [2.5, 3.5, -20.6, L1, -22.6, L2]                 # N1 up (north) to U1
const S3 := [10.1, 11.1, -24.2, 0.0, -30.65, L2]            # U2's east end down (south) into the handlers' corner
## The crossovers over the side runs: x span; the platform over the lines, its flights to the strip and the north.
const X1 := Vector2(-11.3, -10.2)
const X2 := Vector2(15.2, 16.3)
const XO_Z := Vector2(-19.65, -16.55)         # the platform (north edge, south edge)
const XO_FOOT := Vector2(-22.2, -14.0)        # the flights' feet (north, south)
## The transfer conveyors: x, belt top, kind, width.
const T1 := [16.4, 5.0, "alu", 0.9]
const T2 := [-9.5, 5.0, "roller", 0.8]
const T_SPEED := 0.55                     # they never stop (m/s; the four lines run at 1.05-1.1)
const T_IN := 0.6                         # how far inside the walls their bags come and go
const T_DB := -19.0                       # their running, under the four lines' (-9): always there, never in the way
const STAIRS := [S1, SU, S3]

var h: BaggageHall
var m: Dictionary
var transfers: Array[BhsLine] = []        # T1, T2


## The walks, stairs and crossovers as floor rectangles (for the plan): [rect, kind] with kind "walk" / "stair".
static func outlines() -> Array:
	var out: Array = []
	for w: Array in WALKS:
		out.append([w[0], "walk"])
	for s: Array in STAIRS:
		out.append([Rect2(s[0], minf(s[2], s[4]), s[1] - s[0], absf(s[4] - s[2])), "stair"])
	for xs: Vector2 in [X1, X2]:
		out.append([Rect2(xs.x, XO_Z.x, xs.y - xs.x, XO_Z.y - XO_Z.x), "walk"])
		out.append([Rect2(xs.x, XO_FOOT.x, xs.y - xs.x, XO_Z.x - XO_FOOT.x), "stair"])
		out.append([Rect2(xs.x, XO_Z.y, xs.y - xs.x, XO_FOOT.y - XO_Z.y), "stair"])
	return out


func build(hall: BaggageHall) -> void:
	h = hall
	m = h._m
	# L1: the ring over the strip
	_walk(W1, L1, true)
	_walk(N1, L1, false)
	_walk(E1, L1, true)
	h._railing(Vector3(W1.position.x + 0.03, L1, W1.end.y), Vector3(W1.position.x + 0.03, L1, N1.position.y + 0.03))
	h._railing(Vector3(W1.end.x - 0.03, L1, W1.end.y), Vector3(W1.end.x - 0.03, L1, N1.end.y - 0.03))
	h._railing(Vector3(W1.end.x, L1, N1.end.y - 0.03), Vector3(E1.position.x, L1, N1.end.y - 0.03))
	h._railing(Vector3(S1[1], L1, N1.position.y + 0.03), Vector3(SU[0] - 0.02, L1, N1.position.y + 0.03))
	h._railing(Vector3(SU[1] + 0.02, L1, N1.position.y + 0.03), Vector3(N1.end.x - 0.03, L1, N1.position.y + 0.03))
	h._railing(Vector3(N1.end.x - 0.03, L1, N1.position.y + 0.03), Vector3(N1.end.x - 0.03, L1, E1.end.y))
	h._railing(Vector3(E1.position.x + 0.03, L1, N1.end.y - 0.03), Vector3(E1.position.x + 0.03, L1, E1.end.y))
	_flight(S1)
	# L2: up over the aisle, along it and the far wall, down into the north-east corner
	_flight(SU)
	_walk(U1, L2, true)
	_walk(U2, L2, false, true)
	h._railing(Vector3(U1.position.x + 0.03, L2, U1.end.y), Vector3(U1.position.x + 0.03, L2, U2.end.y - 0.03))
	h._railing(Vector3(U1.end.x - 0.03, L2, U1.end.y), Vector3(U1.end.x - 0.03, L2, U2.end.y - 0.03))
	h._railing(Vector3(U2.position.x + 0.03, L2, U2.end.y - 0.03), Vector3(U1.position.x, L2, U2.end.y - 0.03))
	h._railing(Vector3(U1.end.x, L2, U2.end.y - 0.03), Vector3(S3[0] - 0.02, L2, U2.end.y - 0.03))
	h._railing(Vector3(U2.position.x + 0.03, L2, U2.end.y - 0.03), Vector3(U2.position.x + 0.03, L2, U2.position.y + 0.05))
	h._railing(Vector3(U2.end.x - 0.03, L2, U2.end.y - 0.03), Vector3(U2.end.x - 0.03, L2, U2.position.y + 0.05))
	_flight(S3)
	_ladder(Vector3(6.4, L2, Z0w() + 0.18))
	# the crossovers
	for xs: Vector2 in [X1, X2]:
		_crossover(xs)
	# the transfer conveyors
	for t: Array in [T1, T2]:
		_transfer(t, 5 + [T1, T2].find(t))
	# lamps on the walks: caged bulkheads on the railings, two under the gantry for the strip below
	for p: Vector3 in [Vector3(W1.end.x - 0.03, L1, -15.6), Vector3(-1.0, L1, N1.end.y - 0.03), Vector3(5.6, L1, N1.end.y - 0.03),
			Vector3(E1.position.x + 0.03, L1, -14.4), Vector3(U1.end.x - 0.03, L2, -26.8), Vector3(7.2, L2, U2.end.y - 0.03)]:
		_post_lamp(p)
	_under_lamp(Vector3((W1.position.x + W1.end.x) * 0.5, L1, -13.4))
	_under_lamp(Vector3((E1.position.x + E1.end.x) * 0.5, L1, -16.8))


static func Z0w() -> float:
	return BaggageHall.Z0


# --------------------------------------------------------------------------------------------
# walks
## A walk over `r` at floor `y`: a grating deck on edge channels with cross joists, a toe board where it has a railing,
## trapezes every 2.4 m on rods to the slab (where nothing is in the way; against the far wall, brackets into it);
## its floor collider. `along_z`: its long axis. `wall_n`: its north edge on the far wall.
func _walk(r: Rect2, y: float, along_z: bool, wall_n := false) -> void:
	var c := r.get_center()
	h._real(m.grating, Vector3(c.x, y - 0.02, c.y), Vector3(r.size.x, 0.035, r.size.y))
	Geo.blocker(h, Vector3(c.x, y - 0.06, c.y), Vector3(r.size.x, 0.1, r.size.y))
	# edge channels along both long sides, joists across every 1.2 m
	if along_z:
		for x: float in [r.position.x + 0.03, r.end.x - 0.03]:
			h._bar(m.steel_dark, Vector3(x, y - 0.12, r.position.y), Vector3(x, y - 0.12, r.end.y), 0.06, 0.18)
		var z := r.position.y + 0.3
		while z < r.end.y:
			h._bar(m.steel, Vector3(r.position.x + 0.06, y - 0.1, z), Vector3(r.end.x - 0.06, y - 0.1, z), 0.05, 0.12)
			z += 1.2
	else:
		for z: float in [r.position.y + 0.03, r.end.y - 0.03]:
			h._bar(m.steel_dark, Vector3(r.position.x, y - 0.12, z), Vector3(r.end.x, y - 0.12, z), 0.06, 0.18)
		var x := r.position.x + 0.3
		while x < r.end.x:
			h._bar(m.steel, Vector3(x, y - 0.1, r.position.y + 0.06), Vector3(x, y - 0.1, r.end.y - 0.06), 0.05, 0.12)
			x += 1.2
	# hangers: a trapeze under it, a rod up from each end (both or neither)
	var ln := r.size.y if along_z else r.size.x
	var k := 0.7
	while k < ln - 0.3:
		var at := k
		for nudge: float in [0.0, 0.35, -0.35, 0.7, -0.7]:
			at = clampf(k + nudge, 0.2, ln - 0.2)
			var ends := _ends(r, along_z, at)
			if wall_n:
				if _clear((ends[0] as Vector3).x, (ends[0] as Vector3).z):
					break
			elif _clear((ends[0] as Vector3).x, (ends[0] as Vector3).z) and _clear((ends[1] as Vector3).x, (ends[1] as Vector3).z):
				break
			at = -1.0
		if at >= 0.0:
			var ends := _ends(r, along_z, at)
			var a: Vector3 = ends[0]
			var b: Vector3 = ends[1]
			h._bar(m.steel, Vector3(a.x, y - 0.24, a.z), Vector3(b.x, y - 0.24, b.z), 0.08, 0.06)
			for e: Vector3 in ([a] if wall_n else [a, b]):
				h._rod(m.steel, Vector3(e.x, y - 0.27, e.z), Vector3(e.x, BaggageHall.HT, e.z), 0.012)
				h._rod(m.steel_dark, Vector3(e.x, y - 0.2, e.z), Vector3(e.x, y - 0.13, e.z), 0.024)
			if wall_n:
				# a bracket into the far wall: a plate on it, an angle down to the trapeze
				var w := Vector3(b.x, y - 0.55, BaggageHall.Z0 + 0.008)
				h._box(m.steel_dark, w, Vector3(0.16, 0.6, 0.016))
				h._bar(m.steel, w + Vector3(0, -0.22, 0.02), Vector3(b.x, y - 0.27, BaggageHall.Z0 + 0.7), 0.05, 0.05)
		k += 2.4


## The two ends of a trapeze `at` metres along `r` (just outside its long edges).
static func _ends(r: Rect2, along_z: bool, at: float) -> Array:
	if along_z:
		var z := r.position.y + at
		return [Vector3(r.position.x - 0.07, 0, z), Vector3(r.end.x + 0.07, 0, z)]
	var x := r.position.x + at
	return [Vector3(x, 0, r.end.y + 0.07), Vector3(x, 0, r.position.y - 0.07)]


## Can a rod go up to the slab at (x, z)? Not through the pipes, trays and ducts along or across the hall, the
## fittings, nor the transfer conveyors.
static func _clear(x: float, z: float) -> bool:
	var q := Vector2(x, z)
	if BaggageHall.CROSS_DUCT.grow(0.2).has_point(q) or BaggageHall.DUCT.grow(0.15).has_point(q):
		return false
	for tr: Rect2 in BaggageHall.CROSS_TRAYS:
		if tr.grow(0.15).has_point(q):
			return false
	for p: Vector2 in [Vector2(-5.4, 0.15), Vector2(-3.85, 0.12), Vector2(-3.5, 0.12), Vector2(-1.65, 0.2), Vector2(-0.5, 0.4),
			Vector2(5.75, 0.35), Vector2(14.5, 0.2), Vector2(-8.5, 0.35), Vector2(T1[0], 0.6), Vector2(T2[0], 0.6)]:
		if absf(x - p.x) < p.y:
			return false
	for p: Vector2 in BaggageHall.BIG_PIPES:
		if absf(x - p.x) < 0.48 and z > BaggageHall.PIPE_UP_Z - 0.4:
			return false
	for fx: float in BaggageHall.FIT_X:
		for fz: float in BaggageHall.FIT_Z:
			if Rect2(fx - 0.2, fz - 0.85, 0.4, 1.7).has_point(q):
				return false
	var cx := (BaggageHall.WALK.x + BaggageHall.WALK.y) * 0.5
	for fz: float in BaggageHall.FIT_Z:
		if Rect2(cx - 0.2, fz - 1.85, 0.4, 1.7).has_point(q):
			return false
	return true


# --------------------------------------------------------------------------------------------
# stairs
## A flight `s` ([x0, x1, z foot, y foot, z top, y top]): grating treads of ~0.2 m rise on two deep stringers, a
## handrail each side (posts, a top and a mid rail along the pitch), a ramp collider and a sloped guard above each side
## (you can walk under its high end).
func _flight(s: Array) -> void:
	var x0: float = s[0]
	var x1: float = s[1]
	var za: float = s[2]
	var ya: float = s[3]
	var zb: float = s[4]
	var yb: float = s[5]
	var dz := signf(zb - za)
	var run := absf(zb - za)
	var rise := yb - ya
	var n := maxi(2, roundi(rise / 0.2))
	var sr := rise / n
	var tread := run / n
	var cx := (x0 + x1) * 0.5
	for i in n:
		var z := za + dz * (i + 0.5) * tread
		h._real(m.grating, Vector3(cx, ya + (i + 1) * sr - 0.02, z), Vector3(x1 - x0 - 0.04, 0.035, tread + 0.03))
		h._bar(m.steel_dark, Vector3(x0 + 0.04, ya + (i + 1) * sr - 0.045, z + dz * tread * 0.5), Vector3(x1 - 0.04, ya + (i + 1) * sr - 0.045, z + dz * tread * 0.5), 0.012, 0.035)
	for x: float in [x0, x1]:
		h._bar(m.steel, Vector3(x, ya - 0.05, za - dz * 0.05), Vector3(x, yb - 0.1, zb), 0.04, 0.26)
		var p0 := Vector3(x, ya, za)
		var p1 := Vector3(x, yb, zb)
		var posts := maxi(2, ceili(run / 1.6))
		for k in posts + 1:
			var p := p0.lerp(p1, float(k) / posts)
			h._bar(m.rust_rail, p, p + Vector3(0, 1.0, 0), 0.045, 0.045)
		h._bar(m.rust_rail, p0 + Vector3(0, 1.0, 0), p1 + Vector3(0, 1.0, 0), 0.045, 0.045)
		h._bar(m.rust_rail, p0 + Vector3(0, 0.5, 0), p1 + Vector3(0, 0.5, 0), 0.035, 0.035)
	var ang := atan2(rise, run)
	var rot := -ang * dz
	var nrm := Basis(Vector3.RIGHT, rot) * Vector3.UP
	var ln := sqrt(run * run + rise * rise)
	var mid := Vector3(cx, (ya + yb) * 0.5, (za + zb) * 0.5)
	_tilted(mid - nrm * 0.05, Vector3(x1 - x0, 0.1, ln), rot)
	# the guards start a little up the flight, so their tops don't stand out over the floor before its foot
	var tg := Basis(Vector3.RIGHT, rot) * Vector3(0, 0, dz)          # (up the flight)
	var cut := minf(1.2 * tan(ang), ln * 0.5)
	for x: float in [x0, x1]:
		_tilted(Vector3(x, mid.y, mid.z) + nrm * 0.6 + tg * cut * 0.5, Vector3(0.08, 1.1, ln - cut), rot)


## A box collider turned about X by `rot`.
func _tilted(pos: Vector3, size: Vector3, rot: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = Geo.LAYER_WORLD
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	h.add_child(body)
	body.rotation.x = rot
	body.position = pos


## A step-over at `xs` over the side runs: a platform at XO on four legs clear of the lines, a flight down to the strip
## and one down to the north, railings along the platform, a yellow nosing and hazard band on the first steps.
func _crossover(xs: Vector2) -> void:
	var r := Rect2(xs.x, XO_Z.x, xs.y - xs.x, XO_Z.y - XO_Z.x)
	var c := r.get_center()
	h._real(m.grating, Vector3(c.x, XO - 0.02, c.y), Vector3(r.size.x, 0.035, r.size.y))
	Geo.blocker(h, Vector3(c.x, XO - 0.06, c.y), Vector3(r.size.x, 0.1, r.size.y))
	for x: float in [r.position.x + 0.03, r.end.x - 0.03]:
		h._bar(m.steel_dark, Vector3(x, XO - 0.12, r.position.y), Vector3(x, XO - 0.12, r.end.y), 0.06, 0.18)
		for z: float in [r.position.y + 0.05, r.end.y - 0.05]:
			h._bar(m.yellow, Vector3(x, 0.0, z), Vector3(x, XO - 0.2, z), 0.07, 0.07)
			h._box(m.steel_dark, Vector3(x, 0.006, z), Vector3(0.16, 0.012, 0.16))
			Geo.blocker(h, Vector3(x, (XO - 0.2) * 0.5, z), Vector3(0.09, XO - 0.2, 0.09))
		h._railing(Vector3(x, XO, r.position.y), Vector3(x, XO, r.end.y))
	for z: float in [r.position.y + 0.6, r.end.y - 0.6]:
		h._bar(m.steel, Vector3(r.position.x + 0.06, XO - 0.1, z), Vector3(r.end.x - 0.06, XO - 0.1, z), 0.05, 0.12)
	_flight([xs.x, xs.y, XO_FOOT.y, 0.0, XO_Z.y, XO])
	_flight([xs.x, xs.y, XO_FOOT.x, 0.0, XO_Z.x, XO])
	for zf: float in [XO_FOOT.x, XO_FOOT.y]:
		h._box(m.hazard, Vector3(c.x, 0.003, zf + signf(c.y - zf) * -0.25), Vector3(r.size.x + 0.3, 0.004, 0.3))


## A fixed ladder from the walk at `at` (its foot) up the far wall to a hatch in the slab, hoops round it: looks only.
func _ladder(at: Vector3) -> void:
	var top := BaggageHall.HT
	for sx: float in [-0.22, 0.22]:
		h._bar(m.steel, Vector3(at.x + sx, at.y, at.z), Vector3(at.x + sx, top, at.z), 0.05, 0.05)
	var y := at.y + 0.3
	while y < top - 0.1:
		h._rod(m.steel, Vector3(at.x - 0.22, y, at.z), Vector3(at.x + 0.22, y, at.z), 0.012)
		y += 0.3
	y = at.y + 2.2
	while y < top - 0.2:
		for k in 9:
			var a0 := PI * k / 9.0
			var a1 := PI * (k + 1) / 9.0
			h._bar(m.steel, Vector3(at.x + cos(a0) * 0.36, y, at.z + sin(a0) * 0.36), Vector3(at.x + cos(a1) * 0.36, y, at.z + sin(a1) * 0.36), 0.03, 0.05)
		y += 0.9
	h._box(m.steel_dark, Vector3(at.x, top - 0.03, at.z + 0.3), Vector3(0.9, 0.06, 0.9))
	h._box(m.black, Vector3(at.x, top - 0.065, at.z + 0.3), Vector3(0.7, 0.01, 0.7))
	h._box(m.hazard, Vector3(at.x, at.y + 0.003, at.z + 0.35), Vector3(0.7, 0.004, 0.3))


# --------------------------------------------------------------------------------------------
# the transfer conveyors
## A conveyor `t` ([x, y, kind, width]) high along the hall from a hole in the south wall to one in the far wall, hung
## from the slab (its supports skip what is in the way), its signs. It never stops (user, 2026-12-15: "여기 레일 그냥
## 계속 움직이게 해줘"): a BhsLine with no station, running from the start — bags come out of the south wall's hole and
## go into the far one. Not one of BaggageHall.lines (the line desk's four): kept in `transfers`.
func _transfer(t: Array, id: int) -> void:
	var x: float = t[0]
	var y: float = t[1]
	var kind: String = t[2]
	var bw: float = t[3]
	var path := BaggageHall._path(Vector3(x, y, BaggageHall.Z1 + 0.25), 0.0, [["s", BaggageHall.Z1 - BaggageHall.Z0 + 0.5]])
	h._register(path, bw * 0.5 + 0.15, id)
	var moving := h._conveyor(path, kind, bw, id, 2.4)
	h._wall_hole(Vector3(x, y, BaggageHall.Z1), bw + 0.36, 1.05, PI)
	h._wall_hole(Vector3(x, y, BaggageHall.Z0), bw + 0.36, 1.05, 0.0)
	var name := "T%d" % (id - 4)
	h._line_sign(Vector3(x, y + 1.12, BaggageHall.Z0 + 0.02), 0.0, "TRANSFER %s" % name)
	h._line_sign(Vector3(x, y + 1.12, BaggageHall.Z1 - 0.02), PI, "TRANSFER %s" % name)
	var ln := BhsLine.new()
	ln.name = "Transfer%s" % name
	ln.number = id
	ln.rng.seed = 7300 + id * 31
	ln.bag_mats = [m.case_dark, m.case_navy, m.case_red, m.case_silver, m.case_green, m.case_grey, m.case_blue, m.case_orange]
	ln.trim_mat = m.black
	ln.across_max = 0.08
	ln.yaw_max = 0.25
	ln.speed = T_SPEED
	# (the bags' track starts and ends deeper in the walls than the steel, so none shows as it comes or goes)
	ln.main = BhsLine.sample(BaggageHall._path(Vector3(x, y, BaggageHall.Z1 + T_IN), 0.0,
		[["s", BaggageHall.Z1 - BaggageHall.Z0 + T_IN * 2.0]]))
	ln.belts.append(moving)
	h.add_child(ln)
	ln.populate()
	for z: float in [BaggageHall.Z0 * 0.25, BaggageHall.Z0 * 0.75]:
		ln.add_emitter(Vector3(x, y, z), T_DB)
	ln.running = true
	ln.run = 1.0
	transfers.append(ln)


# --------------------------------------------------------------------------------------------
# lamps
## A caged bulkhead lamp on a railing post at `at` (the walk's floor at the post) and its little light.
func _post_lamp(at: Vector3) -> void:
	var p := at + Vector3(0, 1.32, 0)
	h._box(m.steel_dark, p, Vector3(0.12, 0.16, 0.12))
	var bulb := Geo.cyl(h, p + Vector3(0, 0.12, 0), 0.05, 0.1, m.tube)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		var q := Vector3(cos(a), 0, sin(a)) * 0.065
		h._bar(m.steel_dark, p + q + Vector3(0, 0.06, 0), p + q + Vector3(0, 0.19, 0), 0.008, 0.008)
	var l := Geo.omni(h, p + Vector3(0, 0.15, 0), BaggageHall.LIGHT, 1.3, 5.5)
	l.light_specular = 0.2
	l.light_volumetric_fog_energy = 0.5


## A caged lamp under a walk at `at` (the walk's floor over it) lighting the floor below.
func _under_lamp(at: Vector3) -> void:
	var p := at - Vector3(0, 0.36, 0)
	h._box(m.steel_dark, p + Vector3(0, 0.07, 0), Vector3(0.14, 0.06, 0.14))
	var bulb := Geo.cyl(h, p - Vector3(0, 0.02, 0), 0.055, 0.12, m.tube)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := Geo.spot(h, p - Vector3(0, 0.08, 0), h.to_global(Vector3(p.x, 0, p.z + 0.01)), BaggageHall.LIGHT, 2.2, 6.0, 62.0)
	l.light_volumetric_fog_energy = 0.6
