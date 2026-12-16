class_name StairCore
extends Node
## The stair hall off the service corridors (user: "엘리베이터로 이동할 수도 있지만 계단으로 이동하는 공간도 필요해"),
## built far below the terminal with the corridors (ServiceHall's space), open to the corridor at 4F: landings at 4F,
## 3F, 2F, 1F and B1 with a half landing between each, two flights a floor round an open well with pipe railings, painted floor numbers,
## caged lamps. 3F, 2F and 1F each have a locked door. Only 4F is barred, the staff floor (user, 2026-12-04: "4층에만
## 철창 있는거야. 직원용 공간이라"): iron bars with a padlocked gate across the way down (_gate; a hammer breaks its padlock —
## hit_gate, break_gate). The stairs go on down to B1 (user: "지하1층은 계단으로 쭉 내려가는거야"), where a door opens
## straight onto the baggage sorting hall (BaggageHall, its own space far away), by its south wall — no stair lobby
## (전실) between two doors any more (user, 2026-12-11: "문 열면 바로 그 공간 나오게 해줘 문이랑 문 사이에 공간 두지말고").
##
## That door is built on both sides (doorway(): in the stairwell's wall and in the hall's), the two leaves one where
## the sides meet; they open and shut together, the side you are on shows the other through the doorway (PortalView),
## and stepping through carries you across (carried tells the story). It shuts behind you by itself. link() makes the
## node that runs it (Terminal.stairs).
##
## The stair hall is built in its own frame — its inside x X0..X1, z ZN..ZS, the 4F landing at y 0 against the wall
## the corridor comes through (ZS), the flights running toward -Z — and XF sets that frame into ServiceHall's
## coordinates (the terminal's, less ServiceHall.ORIGIN): turned round onto the south end of W, the corridor past the
## office's west door (user, a screenshot of that dead end: "계단 여기다가 넓이 두세배로 늘려서 크게 해줘. 원래 위치는
## 그냥 벽으로 막아주고" — it stood behind the last run's north end, 2.6 m wide; now 6.3 m, flights 3.0 m wide).
## hall_of / local_of convert; contains_hall tells whether a point is in it.

## Each flight as wide as the corridor (ServiceHall.WIDTH, 2.6 m since 2026-12-03; 3.0 before): it was 3.15 m, then 3.95 when the corridors were
## widened (user, 2026-12-02: "복도가 좀 넓었으면 좋겠어 폭이. 계단도"), which was too wide (user: "계단 폭 너무 넓은거
## 같아 줄여줘"). The hall is set back with the corridors' far wall (ServiceHall.GROW) and over by half of it, so W
## opens onto the landing over exactly the east flight's half — the hall's east wall carries on W's east wall line —
## to the wall between the flights.
const FLIGHT := ServiceHall.WIDTH
const XF := Transform3D(Basis(Vector3.UP, PI), Vector3(-25.3 - ServiceHall.HG, 0, -10.45 + ServiceHall.GROW))
const DOOR_X := 1.6 + ServiceHall.HG   # the doors at 3F, 2F, 1F in the ZS wall
const FLOOR_NO_X := 0.35 + ServiceHall.HG   # the painted floor numbers on the ZS wall (between the 4F opening and the doors)
const X0 := -0.15 - FLIGHT
const X1 := 0.15 + FLIGHT
const WELL := [-0.15, 0.15]       # the wall between the flights
const ZS := 0.0                   # the inside's corridor-side face (the corridor wall's back face at 4F)
const OPEN := [-2.75 - ServiceHall.HG, -0.55 + ServiceHall.HG]   # where the corridor (W, its full width) comes through that wall at 4F
## The floor landings and the half landings as deep as a flight is wide, the corridors' width (user, 2026-12-07, a
## screenshot of the 3F landing: "여기 계단쪽 복도 폭 너무 좁은거 같아" — both were 2.0 m, narrower than the corridor
## that leads onto them).
const LAND := FLIGHT
const TREAD := 0.28
const RISE := 0.175
const MIDL := FLIGHT
const FLOOR_H := 4.2
const TOP := 3.25                 # the stairwell's ceiling over 4F (the corridors')
const LAND_N := ZS - LAND         # where the floor landings end and the flights begin
const MID_S := LAND_N - 11 * TREAD   # where the half landings begin
const ZN := MID_S - MIDL          # the far wall's face
const FLOORS := 4                 # storeys of flights below 4F: 3F, 2F, 1F, B1
const BOTTOM := -FLOORS * FLOOR_H # B1, -16.8
const DOOR_W := 0.92
const DOOR_H := 2.1
const LIGHT := Color(0.85, 0.95, 0.9)
# the B1 door's join (doorway(), link()): the dark box behind each side's doorway, and how far through it you are
# carried across
const BOX_W := 1.6
const BOX_D := 1.6
const BOX_H := 2.4
const CROSS := 0.45
const AUTO_CLOSE := 2.2           # s clear of it before the door shuts by itself

signal carried(to: int)             # through the B1 door: 0 into the stairs, 1 into the baggage hall

var sides: Array[Dictionary] = []   # [the stairs' side, the hall's side] of the B1 door (doorway())
var side := 0                       # where the player is: 0 the stairs, 1 the hall
var is_open := false
var _bhs: Node                       # the hall's side: anything with environment() (BaggageHall, ArrivalHall)
var _view: Array = []               # PortalView: [from the stairs (the hall through it), from the hall (the stairs)]
var _clear_t := 0.0


## A point in the stair hall's own frame → ServiceHall's space, and back.
static func hall_of(p: Vector3) -> Vector3:
	return XF * p


static func local_of(hall_p: Vector3) -> Vector3:
	return XF.affine_inverse() * hall_p


## Inside the stair hall (any floor) — `hall_p` in ServiceHall's space.
static func contains_hall(hall_p: Vector3) -> bool:
	var l := local_of(hall_p)
	if l.y < BOTTOM - 1.0 or l.y > 4.0:
		return false
	return l.x > X0 - 0.3 and l.x < X1 + 0.3 and l.z > ZN - 0.3 and l.z < ZS + 0.3


# --------------------------------------------------------------------------------------------
## The stairwell, into ServiceHall `hall` (its own coordinates). Returns the stairs' side of the B1 door (doorway());
## link() joins it to the hall's.
static func build(hall: ServiceHall) -> Dictionary:
	var root := Node3D.new()
	root.name = "StairCore"
	hall.add_child(root)
	root.transform = XF
	# (user, a photo of an old school stair hall: "난 비상구 계단이 아니라 이런 계단이 필요해 열려있는 공간. 벽 뚫려있는
	# 공간"): a painted dado with a rail line, no windows (user: "계단 공간에 창문
	# 없애고"), a floor number painted on every floor; no door at 4F — the corridor runs straight onto the landing. Its walls are the corridors' wall texture (user: "복도
	# 벽 텍스처를 계단 내려가는 곳 벽 텍스처로 넣어줘"): the concrete part repeating up all four floors (the band
	# belongs to one storey; the dado plays it, in its colour), lined up with the corridors' panels at 4F; its floors
	# and steps the corridors' concrete (user: "복도 바닥 텍스처를 계단에 넣어줘").
	var wall_m := Mats.shader_mat("res://shaders/corridor_wall.gdshader", {
		"albedo_tex": load("res://assets/textures/level/wall_corridor_concrete.png"), "with_band": false,
		"base_height": ServiceHall.ORIGIN.y, "wall_h": ServiceHall.H, "tile_w": ServiceHall.H})
	var conc := Mats.get_mat("floor_corridor_concrete")
	var soffit := Mats.std(Color(0.7, 0.7, 0.68), 0.9)
	var nosing := Mats.std(Color(0.07, 0.07, 0.07), 0.7)
	var rail := Mats.std(Color(0.1, 0.17, 0.14), 0.45, 0.3)
	var top_y := TOP + 0.15
	var low := BOTTOM - 0.3
	var cx := (X0 + X1) * 0.5
	var cz := (ZN + ZS) * 0.5
	# the shaft: west, east and north walls the whole height, its pit floor at 1F, its ceiling over 4F
	# (the west one ends half way into the corridor's wall at 4F: to its far face it fought it, a 0.2 m strip in S;
	# the east one, in line with W's east wall since the flights are the corridor's width, stops at that wall's back
	# face: running into it, its inside face shared the face of the corridor wall's end at the opening)
	var sz := (ZN - 0.2 + ZS + 0.1) * 0.5
	Geo.box(root, Vector3(X0 - 0.1, (top_y + low) * 0.5, (ZN - 0.2 + ZS) * 0.5), Vector3(0.2, top_y - low, ZS - ZN + 0.2), wall_m)
	Geo.box(root, Vector3(X1 + 0.1, (top_y + low) * 0.5, sz), Vector3(0.2, top_y - low, ZS - ZN + 0.3), wall_m)
	Geo.box(root, Vector3(cx, (top_y + low) * 0.5, ZN - 0.1), Vector3(X1 - X0, top_y - low, 0.2), wall_m)
	Geo.box(root, Vector3(cx, BOTTOM - 0.1, cz), Vector3(X1 - X0, 0.2, ZS - ZN), conc)
	# (its ceiling a centimetre under the corridors' dropped ceiling, which runs on over it: no shared face)
	Geo.box(root, Vector3(cx, TOP + 0.065, (ZN + ZS) * 0.5), Vector3(X1 - X0, 0.15, ZS - ZN), soffit, false)
	# at 4F the wall the corridor comes through: the corridor's own wall round its opening (ServiceHall), this hall's
	# own beyond it
	Geo.box(root, Vector3((OPEN[1] + 0.2 + X1 + 0.2) * 0.5, top_y * 0.5, ZS + 0.1), Vector3(X1 - OPEN[1], top_y, 0.2), wall_m)
	# the south wall under 4F, a door in it at every floor below
	for k in range(1, FLOORS + 1):
		var y0: float = -k * FLOOR_H
		var y1: float = y0 + FLOOR_H - (0.1 if k == 1 else 0.0)   # (3F's top: under the corridors' floor, not in its face)
		var dl := DOOR_X - DOOR_W * 0.5 - 0.05
		var dr := DOOR_X + DOOR_W * 0.5 + 0.05
		var wz := ZS + 0.1
		var yb := y0 - (0.3 if k == FLOORS else 0.0)
		Geo.box(root, Vector3((X0 - 0.2 + dl) * 0.5, (yb + y1) * 0.5, wz), Vector3(dl - X0 + 0.2, y1 - yb, 0.2), wall_m)
		Geo.box(root, Vector3((dr + X1 + 0.2) * 0.5, (yb + y1) * 0.5, wz), Vector3(X1 + 0.2 - dr, y1 - yb, 0.2), wall_m)
		Geo.box(root, Vector3(DOOR_X, (y0 + DOOR_H + 0.05 + y1) * 0.5, wz), Vector3(dr - dl, y1 - y0 - DOOR_H - 0.05, 0.2), wall_m)
	# landings and flights, floor by floor
	for k in FLOORS:
		var yf: float = -k * FLOOR_H
		var ym := yf - FLOOR_H * 0.5
		# (at 4F the corridors' floor runs up to ZS: the landing meets it)
		var ze := ZS
		Geo.box(root, Vector3(cx, yf - 0.1, (LAND_N + ze) * 0.5), Vector3(X1 - X0, 0.2, ze - LAND_N), conc)
		Geo.box(root, Vector3(cx, ym - 0.1, (ZN + MID_S) * 0.5), Vector3(X1 - X0, 0.2, MID_S - ZN), conc)
		Geo.box(root, Vector3(cx, yf - 0.2 - 0.004, (LAND_N + ze) * 0.5), Vector3(X1 - X0 - 0.01, 0.006, ze - LAND_N - 0.01), soffit, false)
		Geo.box(root, Vector3(cx, ym - 0.2 - 0.004, (ZN + MID_S) * 0.5), Vector3(X1 - X0 - 0.01, 0.006, MID_S - ZN - 0.01), soffit, false)
		_flight(root, (X0 + WELL[0]) * 0.5, WELL[0] - X0, LAND_N, yf, -1.0, conc, soffit, nosing)
		_flight(root, (WELL[1] + X1) * 0.5, X1 - WELL[1], MID_S, ym, 1.0, conc, soffit, nosing)
		# handrails on the outer walls, a painted dado along every wall the flights and landings pass
		_wall_rail(root, X0 + 0.065, LAND_N, yf, -1.0, rail)
		_wall_rail(root, X1 - 0.065, MID_S, ym, 1.0, rail)
		for f: Array in [[X0, 1.0, LAND_N, yf, -1.0], [X1, -1.0, MID_S, ym, 1.0]]:
			_dado_slope(root, f[0], f[1], f[2], f[3], f[4])
		_dado_x(root, X0, 1.0, ZN, MID_S, ym)
		_dado_x(root, X1, -1.0, ZN, MID_S, ym)
		_dado_z(root, ZN, 1.0, X0, X1, ym)
	for k in FLOORS + 1:
		var yf: float = -k * FLOOR_H
		_dado_x(root, X0, 1.0, LAND_N, ZS, yf)
		_dado_x(root, X1, -1.0, LAND_N, ZS, yf)
	# no wall between the flights any more (user, a photo of a stairwell's pipe railing: "계단 벽 말고 이렇게 철봉? 난간으로
	# 해줘"): an open well with steel pipe railings down its sides, turning across its ends, and across the east half at
	# 4F the east half is walled off (build)
	_well_rails(root)
	# 4F: the landing's right half walled off floor to ceiling, from the gate's frame to the east wall (user, 2026-12-13:
	# "4층 계단 오른쪽은 벽으로 막아줘"; a railing ran across it over the drop to the next flight), a dado on its landing side
	Geo.box(root, Vector3((WELL[0] + X1 + 0.1) * 0.5, TOP * 0.5, GATE_Z), Vector3(X1 + 0.1 - WELL[0], TOP, 0.2), wall_m)
	_dado_z(root, GATE_Z + 0.1, 1.0, WELL[0], X1, 0.0)
	# 1F: the space under the stairs walled off
	var under_top := BOTTOM + FLOOR_H - 0.45
	Geo.box(root, Vector3((X0 + WELL[1] - 0.005) * 0.5, (BOTTOM + under_top) * 0.5, LAND_N - 0.1), Vector3(WELL[1] - 0.005 - X0, under_top - BOTTOM, 0.2), wall_m)
	# a floor number on every floor (no windows in the hall any more)
	for k in FLOORS + 1:
		_floor_number(root, -k * FLOOR_H, 4 - k)
	# iron bars at 4F only, the staff floor (user: "4층에만 철창 있는거야. 직원용 공간이라"; there were bars on every
	# floor before): across the way down, floor to ceiling, a padlocked gate in it (4F's east half has its railing).
	hall.stair_gates.append(_gate(root, X0, WELL[0], 0.0, TOP - 0.012))
	# the lamps
	var zone := hall.zone
	# (the hall is wide: a lamp on each side wall of every landing and half landing; one half landing's west lamp dead)
	for k in FLOORS + 1:
		var yf: float = -k * FLOOR_H
		var lz := (LAND_N + ZS) * 0.5
		_lamp(root, zone, Vector3(X0 + 0.07, yf + 2.45, lz), -PI / 2, true)
		_lamp(root, zone, Vector3(X1 - 0.07, yf + 2.45, lz), PI / 2, true)
		if k < FLOORS:
			var ym := yf - FLOOR_H * 0.5
			var mz := (ZN + MID_S) * 0.5
			_lamp(root, zone, Vector3(X0 + 0.07, ym + 2.45, mz), -PI / 2, k != 1)
			_lamp(root, zone, Vector3(X1 - 0.07, ym + 2.45, mz), PI / 2, true)
	# the door at 3F, locked (dark behind it); 2F's and 1F's open onto the airport's arrivals floors (ArrivalHall; user,
	# 2026-12-12: stairs and lift both lead there) and B1's onto the baggage hall (below): each a doorway() Terminal links
	for k in range(1, FLOORS):
		var yf: float = -k * FLOOR_H
		if k >= 2:
			var dw := doorway(root, Transform3D(Basis(), Vector3(DOOR_X, yf, ZS + 0.2)), 0.2, DOOR_W + 0.1, DOOR_H + 0.05, 1.0)
			(dw.root as Node3D).name = "Door%dF" % (4 - k)
			hall.stair_doors[4 - k] = dw
			continue
		var d := door(root, Transform3D(Basis(Vector3.UP, PI), Vector3(DOOR_X, yf, ZS + 0.1)), 0.2, false)
		d.use.callback = func(): Terminal.current.rattle(d)
		d.use.set_meta("floor_y", (d.root as Node3D).global_position.y)   # (nothing under its doorway: dark behind it)
		Geo.box(root, Vector3(DOOR_X, yf + 1.2, ZS + 0.9), Vector3(1.4, 2.6, 1.2), Mats.get_mat("void"), false)
	# haze and reverb
	var fm := FogMaterial.new()
	fm.density = 0.035
	fm.albedo = Color(0.5, 0.56, 0.53)
	fm.edge_fade = 0.1
	var fog := FogVolume.new()
	fog.size = Vector3(X1 - X0, TOP - BOTTOM, ZS - ZN)
	fog.material = fm
	root.add_child(fog)
	fog.position = Vector3(cx, (TOP + BOTTOM) * 0.5, cz)
	Lift._reverb(root, Vector3(cx, (TOP + BOTTOM) * 0.5, cz), Vector3(X1 - X0, TOP - BOTTOM, ZS - ZN), "RevLong", 0.36)
	# B1's door in the south wall: straight onto the baggage hall (doorway(), link())
	return doorway(root, Transform3D(Basis(), Vector3(DOOR_X, BOTTOM, ZS + 0.2)), 0.2, DOOR_W + 0.1, DOOR_H + 0.05, 1.0)


# --------------------------------------------------------------------------------------------
## The well's railings (user, a photo of an old stairwell: "계단 벽 말고 이렇게 철봉? 난간으로 해줘" — the wall between the
## flights is gone): along the well side of every flight a pipe handrail with three rails under it, all parallel to the
## pitch, on round posts (one at each end of the flight and one in its middle) with clamp rings where the rails meet
## them; where two flights meet on a landing or half landing the rails turn across the well's end from post to post; at
## 4F, where the next flight drops away under the east half, a railing across to the east wall. Each run has a blocker.
const RAIL_H := [0.9, 0.66, 0.42, 0.18]    # over the pitch line (or the floor): the handrail, then the three rails
const POST_IN := 0.045                      # the posts' axis in from the flight's well edge
const POST_R := 0.021

static func _well_rails(root: Node3D) -> void:
	# dark grey-green paint, rubbed and rusting (the noise in the corridors' own coordinates: small numbers)
	var m := Mats.shader_mat("res://shaders/weathered.gdshader", {"base_color": Color(0.16, 0.19, 0.18),
		"rust_color": Color(0.36, 0.24, 0.13), "grime_color": Color(0.09, 0.1, 0.09), "metallic": 0.35, "roughness": 0.48,
		"rust": 0.22, "grime": 0.4, "scale": 7.0, "scratches": 0.9, "runs": 0.4, "scratch_color": Color(0.55, 0.56, 0.55),
		"world_offset": ServiceHall.ORIGIN})
	var xw: float = WELL[0] - POST_IN
	var xe: float = WELL[1] + POST_IN
	var zl := LAND_N + 0.03                 # (on the landing, at the flight's top / foot)
	var zm := MID_S - 0.03                  # (on the half landing)
	for k in FLOORS:
		var yf := -k * FLOOR_H
		var ym := yf - FLOOR_H * 0.5
		var yn := yf - FLOOR_H
		_flight_rail(root, Vector3(xw, yf, zl), Vector3(xw, ym, zm), -1.0, m)
		_flight_rail(root, Vector3(xe, ym, zm), Vector3(xe, yn, zl), 1.0, m)
		_turn_rail(root, Vector3(xw, ym, zm), Vector3(xe, ym, zm), m)
		if k + 1 < FLOORS:                  # (B1: no flight goes on down; the space under the stairs is walled off)
			_turn_rail(root, Vector3(xe, yn, zl), Vector3(xw, yn, zl), m)
	# (4F: no railing across the east half any more — a wall stands there, see build)


## The railing down one flight's well side from its top post at `a` (on the floor there) to its foot post at `b`.
static func _flight_rail(root: Node3D, a: Vector3, b: Vector3, dir: float, m: Material) -> void:
	var z_top := a.z + dir * 0.03
	var mid := Vector3(a.x, a.y - 6 * RISE, z_top + dir * 5.5 * TREAD)   # (on the sixth step's tread)
	var line := func(z: float) -> float: return lerpf(a.y, b.y, (z - a.z) / (b.z - a.z))
	for p: Vector3 in [a, mid, b]:
		_post(root, p, line.call(p.z) - p.y + RAIL_H[0] + 0.03, m)
		for h: float in RAIL_H:
			_ring(root, Vector3(p.x, line.call(p.z) + h, p.z), m)
	for h: float in RAIL_H:
		_pipe(root, a + Vector3(0, h, 0), b + Vector3(0, h, 0), 0.021 if h == RAIL_H[0] else 0.016, m)
	_rail_block(root, a, b)


## Where two flights meet: the rails turn across the well's end between their posts (both already standing).
static func _turn_rail(root: Node3D, a: Vector3, b: Vector3, m: Material) -> void:
	for h: float in RAIL_H:
		_pipe(root, a + Vector3(0, h, 0), b + Vector3(0, h, 0), 0.021 if h == RAIL_H[0] else 0.016, m)
	_rail_block(root, a, b)


## A post standing on the floor at `base`, `h` tall, on a flange, with a domed cap.
static func _post(root: Node3D, base: Vector3, h: float, m: Material) -> void:
	Geo.cyl(root, base + Vector3(0, h * 0.5, 0), POST_R, h, m)
	Geo.cyl(root, base + Vector3(0, 0.005, 0), 0.042, 0.01, m)
	Geo.sphere(root, base + Vector3(0, h, 0), POST_R + 0.002, m)


## A clamp ring round a post where a rail meets it.
static func _ring(root: Node3D, at: Vector3, m: Material) -> void:
	Geo.cyl(root, at, POST_R + 0.008, 0.05, m)


## A straight pipe from `a` to `b`.
static func _pipe(root: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> MeshInstance3D:
	var d := b - a
	var c := Geo.cyl(root, (a + b) * 0.5, r, d.length(), m)
	c.quaternion = Quaternion(Vector3.UP, d.normalized())
	return c


## A blocker standing along a railing from `a` to `b` (both on its foot line): a thin blade from under its foot to over
## its handrail, following its slope (a sheared box: a rotated one would lean out over the landing at its ends).
static func _rail_block(root: Node3D, a: Vector3, b: Vector3) -> void:
	var side := Vector3(b.x - a.x, 0, b.z - a.z).normalized().cross(Vector3.UP) * 0.03
	var pts := PackedVector3Array()
	for p: Vector3 in [a, b]:
		for s: Vector3 in [side, -side]:
			pts.append(p + s + Vector3(0, -0.1, 0))
			pts.append(p + s + Vector3(0, RAIL_H[0] + 0.1, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = pts
	var body := StaticBody3D.new()
	body.collision_layer = Geo.LAYER_WORLD
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	root.add_child(body)


## One flight: `w` wide on x `x`, from its top edge at (`z_top`, `y_top`) down 12 risers toward `dir` (-1: north,
## +1: south): steps with nosings, a soffit under them, a stringer on the well side, and a ramp to walk on.
static func _flight(root: Node3D, x: float, w: float, z_top: float, y_top: float, dir: float, conc: Material,
		soffit: Material, nosing: Material) -> void:
	for j in 11:
		var top := y_top - (j + 1) * RISE
		var zc := z_top + dir * (j + 0.5) * TREAD
		Geo.box(root, Vector3(x, top - 0.15, zc), Vector3(w, 0.3, TREAD), conc, false)
		Geo.box(root, Vector3(x, top + 0.002, zc + dir * (TREAD * 0.5 - 0.03)), Vector3(w - 0.02, 0.006, 0.05), nosing, false)
	var run := 12 * TREAD
	var drop := 12 * RISE
	var length := sqrt(run * run + drop * drop)
	var a := atan2(drop, run) * dir             # pitch about X (down toward `dir`)
	var n := Vector3(0, run, dir * drop) / length                # the slope's normal, up
	var mid := Vector3(x, y_top - drop * 0.5, z_top + dir * run * 0.5)
	# soffit: a slab parallel to the pitch line, its top 0.25 under it, 0.25 thick: the steps (0.3 deep) end inside it
	var s := Geo.box(root, mid - Vector3(0, 0.25, 0) - n * 0.125, Vector3(w, 0.25, length + 0.3), soffit, false)
	s.rotation.x = a
	# stringer on the well side (its face 3 mm proud of the steps' and the soffit's ends: open to the well now, the
	# shared face showed as black slivers)
	var side := 1.0 if x < (WELL[0] + WELL[1]) * 0.5 else -1.0
	# (deep enough to cover where the steps' ends meet the soffit's, which share that face)
	var st := Geo.box(root, mid + Vector3(side * (w * 0.5 - 0.0135), -0.21, 0), Vector3(0.033, 0.5, length), soffit, false)
	st.rotation.x = a
	# the ramp you actually walk on: its top through the nosings, flush with both landings
	var ramp := Geo.blocker(root, mid - n * 0.1, Vector3(w, 0.2, length))
	ramp.rotation.x = a


## A flight's pitch: [run, drop, length, angle about X for `dir`].
static func _pitch(dir: float) -> Array:
	var run := 12 * TREAD
	var drop := 12 * RISE
	return [run, drop, sqrt(run * run + drop * drop), atan2(drop, run) * dir]


## A pipe handrail on brackets along a wall at `x`, over the flight from (`z_top`, `y_top`) down toward `dir`.
static func _wall_rail(root: Node3D, x: float, z_top: float, y_top: float, dir: float, rail: Material) -> void:
	var p := _pitch(dir)
	var mid := Vector3(x, y_top - p[1] * 0.5 + 0.88, z_top + dir * p[0] * 0.5)
	var hr := Geo.cyl(root, mid, 0.022, p[2] + 0.2, rail)
	hr.rotation.x = PI / 2 + p[3]
	var wall_side := -1.0 if x < (WELL[0] + WELL[1]) * 0.5 else 1.0
	for i in 3:
		var t := (i + 0.5) / 3.0
		Geo.box(root, Vector3(x + wall_side * 0.035, y_top - p[1] * t + 0.86, z_top + dir * p[0] * t), Vector3(0.07, 0.016, 0.016), rail, false)


## The dado's band (the corridors' wall band colour, sampled from their texture: 0.496, 0.529, 0.516), its rail line
## and the skirting (the band's dark foot).
static func _dado_mats() -> Array:
	return [Mats.std(Color(0.496, 0.529, 0.516), 0.55), Mats.std(Color(0.36, 0.39, 0.38), 0.5), Mats.std(Color(0.26, 0.25, 0.23), 0.6)]


## The painted dado (lower wall, its rail line, a dark skirting) on a wall face along Z at `x`, facing `face` (±X),
## from z0 to z1 on a floor at `y`.
static func _dado_x(root: Node3D, x: float, face: float, z0: float, z1: float, y: float) -> void:
	var m := _dado_mats()
	var mz := (z0 + z1) * 0.5
	var l := z1 - z0
	Geo.box(root, Vector3(x + face * 0.003, y + 0.45, mz), Vector3(0.006, 0.9, l), m[0], false)
	Geo.box(root, Vector3(x + face * 0.007, y + 0.91, mz), Vector3(0.014, 0.026, l), m[1], false)
	Geo.box(root, Vector3(x + face * 0.008, y + 0.05, mz), Vector3(0.016, 0.1, l), m[2], false)


## The same on a wall face along X at `z`, facing `face` (±Z), from x0 to x1.
static func _dado_z(root: Node3D, z: float, face: float, x0: float, x1: float, y: float) -> void:
	var m := _dado_mats()
	var mx := (x0 + x1) * 0.5
	var l := x1 - x0
	Geo.box(root, Vector3(mx, y + 0.45, z + face * 0.003), Vector3(l, 0.9, 0.006), m[0], false)
	Geo.box(root, Vector3(mx, y + 0.91, z + face * 0.007), Vector3(l, 0.026, 0.014), m[1], false)
	Geo.box(root, Vector3(mx, y + 0.05, z + face * 0.008), Vector3(l, 0.1, 0.016), m[2], false)


## The dado up a flight on the wall face at `x` (facing `face`), from (`z_top`, `y_top`) down toward `dir`: the band
## and its rail line run with the pitch, sheared boxes with plumb ends so they meet the landings' bands square (the
## band reaches down under the treads, so no paint shows between it and the steps).
static func _dado_slope(root: Node3D, x: float, face: float, z_top: float, y_top: float, dir: float) -> void:
	var m := _dado_mats()
	var p := _pitch(dir)
	var slope := Vector3(0, -float(p[1]), dir * float(p[0]))       # along the flight, top to bottom
	var mid := Vector3(x, y_top - float(p[1]) * 0.5, z_top + dir * float(p[0]) * 0.5)
	for part: Array in [[0.006, -0.2, 0.9, m[0], 0.003], [0.014, 0.897, 0.923, m[1], 0.007]]:
		var lo: float = part[1]
		var hi: float = part[2]
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = part[3]
		root.add_child(mi)
		mi.transform = Transform3D(Basis(Vector3(float(part[0]), 0, 0), Vector3(0, hi - lo, 0), slope),
			mid + Vector3(face * float(part[4]), (lo + hi) * 0.5, 0))


## The floor's number painted big on the wall you face as you come up or down onto the landing at `yf` (the ZS wall,
## west of the doors; at 4F east of the corridor's opening): "4F" … "1F" in a dark stencil paint (user: "계단 공간에
## 창문 없애고 그냥 각 층에 층수만 표기해줘").
static func _floor_number(root: Node3D, yf: float, n: int) -> void:
	var l := Geo.label(root, "%dF" % n if n > 0 else "B%d" % (1 - n),Vector3(FLOOR_NO_X, yf + 1.62, ZS - 0.004), PI, 220, Color(0.13, 0.17, 0.16), 0.004,
		false, "print")
	Geo.fit(l, 1.25, 0.82)


## A wall of iron bars across the stairs at a landing's edge (z GATE_Z, x `x0`..`x1`, from the landing at `yf` up to
## `ytop`): a frame of square tube, round bars every BAR_STEP, a gate GATE_W wide in the middle hung on its left post
## with a chain and a padlock through it at the latch. Solid; [E] rattles the gate. Returns {root, leaf, use, block,
## frame, chain, lock, shackle, span, gate, h, open} (root = the leaf, for Terminal.rattle; unlock_gate opens it once the
## padlock's numbers are right — user, 2026-12-13: "이런 좌물쇠로 되어있어서 플레이어가 4자릿수를 맞춰야 열리는걸로").
const GATE_Z := LAND_N + 0.12      # (clear of the handrails' ends)
const GATE_W := 0.95
const BAR_STEP := 0.13
## (user, 2026-12-13: "철장 더 굵고 색 진하게 해줘"): round bars BAR_R thick (were 9 mm), square tube frames heavier, the
## lift's brushed sheet at GATE_SHADE (dark, was 0.86)
const BAR_R := 0.017
const GATE_SHADE := 0.3


static func _gate(root: Node3D, x0: float, x1: float, yf: float, ytop: float) -> Dictionary:
	var g := Node3D.new()
	g.name = "StairGate"
	root.add_child(g)
	g.position = Vector3(0, yf, GATE_Z)
	var h := ytop - yf
	# the lift's brushed sheet (user, 2026-12-10: "철창 텍스처도 엘베랑 똑같이해줘"; it was dark painted iron): the
	# fixed frame and bars in the gate's own space, the swinging leaf in its own mesh space (the pattern rides on it)
	var iron: Material = Lift.plate_outside(g, 51.0, 3, GATE_SHADE) if g.is_inside_tree() else Lift.plate_moving(51.0, 3, GATE_SHADE)
	var iron_leaf := Lift.plate_moving(53.0, 3, GATE_SHADE)
	var cx := (x0 + x1) * 0.5
	var lx0 := cx - GATE_W * 0.5
	var lx1 := cx + GATE_W * 0.5
	var transom := 2.2
	# the frame: end posts, a foot rail, a top rail, a mid rail either side of the gate, its jambs and transom
	for x: float in [x0 + 0.04, x1 - 0.04]:
		Geo.box(g, Vector3(x, h * 0.5, 0), Vector3(0.08, h, 0.07), iron, false)
	Geo.box(g, Vector3(cx, 0.04, 0), Vector3(x1 - x0, 0.08, 0.07), iron, false)
	Geo.box(g, Vector3(cx, h - 0.04, 0), Vector3(x1 - x0, 0.08, 0.07), iron, false)
	Geo.box(g, Vector3(cx, transom, 0), Vector3(x1 - x0, 0.08, 0.07), iron, false)
	for side: Array in [[x0, lx0 - 0.08], [lx1 + 0.08, x1]]:
		Geo.box(g, Vector3((side[0] + side[1]) * 0.5, 1.05, 0), Vector3(side[1] - side[0], 0.06, 0.05), iron, false)
	for x: float in [lx0 - 0.04, lx1 + 0.04]:
		Geo.box(g, Vector3(x, transom * 0.5, 0), Vector3(0.08, transom, 0.07), iron, false)
	# the fixed bars (over the gate only above its transom)
	var bar := CylinderMesh.new()
	bar.top_radius = BAR_R
	bar.bottom_radius = BAR_R
	bar.height = 1.0
	bar.radial_segments = 12
	bar.rings = 1
	var fixed: Array = []
	var x := x0 + 0.14
	while x < x1 - 0.12:
		if x > lx0 - 0.1 and x < lx1 + 0.1:
			fixed.append(Transform3D(Basis().scaled(Vector3(1, h - transom, 1)), Vector3(x, (transom + h) * 0.5, 0)))
		else:
			fixed.append(Transform3D(Basis().scaled(Vector3(1, h, 1)), Vector3(x, h * 0.5, 0)))
		x += BAR_STEP
	OfficeKit._multi(g, bar, iron, fixed)
	# the gate: its own frame and bars, hung at its left jamb
	var leaf := Node3D.new()
	g.add_child(leaf)
	leaf.position = Vector3(lx0, 0, 0)
	var gh := transom - 0.06
	for sx: float in [0.03, GATE_W - 0.03]:
		Geo.box(leaf, Vector3(sx, 0.05 + gh * 0.5, 0), Vector3(0.06, gh, 0.055), iron_leaf, false)
	for y: float in [0.08, 1.05, gh + 0.02]:
		Geo.box(leaf, Vector3(GATE_W * 0.5, y, 0), Vector3(GATE_W - 0.06, 0.055, 0.045), iron_leaf, false)
	var inner: Array = []
	var n := int((GATE_W - 0.16) / BAR_STEP)
	for k in n + 1:
		var bx := 0.08 + (GATE_W - 0.16) * k / float(n)
		inner.append(Transform3D(Basis().scaled(Vector3(1, gh - 0.06, 1)), Vector3(bx, 0.08 + (gh - 0.06) * 0.5, 0)))
	OfficeKit._multi(leaf, bar, iron_leaf, inner)
	for hy: float in [0.3, 1.8]:
		Geo.cyl(leaf, Vector3(-0.01, hy, 0.0), 0.014, 0.1, iron_leaf)               # hinge knuckles
	# a chain round the latch stile and the jamb, a padlock hanging from it (on the landing's side)
	var steel := Mats.std(Color(0.42, 0.43, 0.43), 0.4, 0.5)
	var link := TorusMesh.new()
	link.inner_radius = 0.006
	link.outer_radius = 0.014
	link.rings = 8
	link.ring_segments = 6
	var lc := Vector3(GATE_W + 0.005, 1.0, 0.0)
	var links: Array = []
	for k in 10:
		var a := TAU * k / 10.0
		var p := lc + Vector3(cos(a) * 0.055, sin(a * 2.0) * 0.006, sin(a) * 0.045)
		var b := Basis(Vector3.UP, -a) * (Basis(Vector3.RIGHT, PI / 2) if k % 2 == 0 else Basis())
		links.append(Transform3D(b, p))
	for k in 3:
		links.append(Transform3D(Basis(Vector3.RIGHT, PI / 2) if k % 2 == 0 else Basis(), lc + Vector3(0.0, -0.025 - k * 0.022, 0.05)))
	var chain := OfficeKit._multi(leaf, link, steel, links)
	var lock := Node3D.new()
	lock.name = "ComboLock"
	leaf.add_child(lock)
	lock.position = lc + Vector3(0, -0.12, 0.05)
	var shackle := _combo_lock(lock)
	var block := Geo.blocker(g, Vector3(cx, h * 0.5, 0), Vector3(x1 - x0, h, 0.08))
	var use := Interactable.create(g, Vector3(cx, 1.05, 0.13), Vector3(GATE_W + 0.2, 2.0, 0.26), "문 열기", Callable())
	use.press_sound = ""
	var d := {"root": leaf, "leaf": leaf, "use": use, "block": block, "frame": g, "chain": chain, "lock": lock,
		"shackle": shackle, "span": Vector2(x0, x1), "gate": Vector2(lx0, lx1), "h": h, "open": false}
	use.callback = func():
		Terminal.current.rattle(d)
		Terminal.current.padlock_thought()
	return d


## The gate's four-wheel combination padlock after the user's photo (2026-12-13; drawn close up by ComboLockView): a
## polished chrome body with a knurled grid panel on its left, four number wheels stacked on a column down its right
## (turning about the upright, a digit at the front of each), the round shackle over it. Faces +Z (the landing).
## Returns the shackle.
const LOCK_START := [3, 8, 2, 6]       # what its wheels read as you find it (ComboLockView starts there)


static func _combo_lock(lock: Node3D) -> MeshInstance3D:
	var chrome := Mats.std(Color(0.78, 0.79, 0.81), 0.2, 0.6)
	var dark := Mats.std(Color(0.2, 0.2, 0.21), 0.45, 0.6)
	Geo.box(lock, Vector3(0, -0.046, 0), Vector3(0.046, 0.074, 0.017), chrome, false)
	# the knurled panel: a dark inset filled with little raised squares
	Geo.box(lock, Vector3(-0.0085, -0.046, 0.0088), Vector3(0.022, 0.06, 0.001), dark, false, 0.0)
	var cell := BoxMesh.new()
	cell.size = Vector3(0.0019, 0.0019, 0.0012)
	var cells: Array = []
	for j in 22:
		for i in 8:
			cells.append(Transform3D(Basis(), Vector3(-0.0085 + (i - 3.5) * 0.0025, -0.046 + (j - 10.5) * 0.0025, 0.0094)))
	OfficeKit._multi(lock, cell, chrome, cells)
	# the column and its four wheels (a digit on the front of each)
	Geo.cyl(lock, Vector3(0.0135, -0.046, 0.0035), 0.0072, 0.074, chrome)
	for w in 4:
		var y := -0.0215 - w * 0.0162
		Geo.cyl(lock, Vector3(0.0135, y, 0.0035), 0.0108, 0.0118, chrome, false, 36)
		for e: float in [-0.0066, 0.0066]:
			Geo.cyl(lock, Vector3(0.0135, y + e, 0.0035), 0.0112, 0.0012, chrome, false, 36)
		var n := Label3D.new()
		n.text = str(LOCK_START[w])
		n.font = UiKit.font("mono", 700)
		n.font_size = 48
		n.pixel_size = 0.00018
		n.outline_size = 0
		n.modulate = Color(0.06, 0.06, 0.07)
		n.position = Vector3(0.0135, y - 0.0003, 0.0145)
		n.set_meta("no_fit", true)
		lock.add_child(n)
	var shackle := MeshInstance3D.new()
	var sm := TorusMesh.new()
	sm.inner_radius = 0.0155
	sm.outer_radius = 0.0215
	sm.rings = 32
	sm.ring_segments = 12
	shackle.mesh = sm
	shackle.material_override = chrome
	lock.add_child(shackle)
	shackle.position = Vector3(0, -0.004, 0)
	shackle.rotation.x = PI / 2
	return shackle


## The gate's opening creak is the user's (2026-12-13), in assets/audio/sfx.
const GATE_OPEN := "gate_open_creak"        # gate_open_creak.mp3 (user's "metal door creaking closing")
const GATE_OPEN_DB := 0.0
const GATE_OPEN_START := 0.7                  # s into it the creak starts
const GATE_OPEN_STOP := 4.6                   # s into it, the clunk


## The padlock's numbers right (ComboLockView, user 2026-12-13: "플레이어가 4자릿수를 맞춰야 열리는걸로"): the shackle
## springs up out of the body, the open lock comes off and the chain slides off the bars with it onto the floor, then
## the gate swings open away from you, out over the stairs (100°: swung onto the landing it would shove whoever stands
## in front of it). Its frame stays solid either side, the open leaf too; the way through is clear. [E] on it does
## nothing more.
static func unlock_gate(d: Dictionary, at_once := false) -> void:
	if d.open:
		return
	d.open = true
	var g: Node3D = d.frame
	var leaf: Node3D = d.leaf
	var lock: Node3D = d.lock
	var use := d.use as Interactable
	use.enabled = false
	use.collision_layer = 0
	var shackle: Node3D = d.shackle
	if at_once:                                       # (a game taken up again past it: as it was left)
		(d.chain as Node3D).visible = false
		lock.reparent(g)
		lock.position = Vector3(lock.position.x, 0.03, lock.position.z + 0.18)
		lock.rotation = Vector3(-PI / 2, 0.9, 0.3)
		_gate_gone(d)
		leaf.rotation.y = deg_to_rad(100.0)
		return
	var up := shackle.create_tween()
	up.tween_property(shackle, "position:y", shackle.position.y + 0.022, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tw := leaf.create_tween()
	tw.tween_interval(0.45)
	# the chain off the bars, the lock with it on the floor (gate_chain_off: the lock lands at 0.32 s)
	tw.tween_callback(func():
		(d.chain as Node3D).visible = false
		Snd.play_at("gate_chain_off", lock.global_position, -5.0, 1.0, 5.0)
		lock.reparent(g)
		var fall := lock.create_tween()
		fall.tween_property(lock, "position:y", 0.03, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall.parallel().tween_property(lock, "position:z", lock.position.z + 0.18, 0.32)
		fall.parallel().tween_property(lock, "rotation", Vector3(-PI / 2, 0.9, 0.3), 0.32))
	tw.tween_interval(0.6)
	tw.tween_callback(func():
		_gate_gone(d)
		Snd.play_at(GATE_OPEN, leaf.global_position + Vector3(0, 1.1, 0), GATE_OPEN_DB, 1.0, 6.0))
	# (the user's creak, 2026-12-13: "철창이 열릴때 … 이 소리가 나게" — it creaks from 0.7 s, loudest 2–4 s, and ends on a
	# clunk at 4.6 s: the leaf sets off with the creak and comes up against its stop on the clunk, eased in and out)
	tw.tween_interval(GATE_OPEN_START)
	tw.tween_property(leaf, "rotation:y", deg_to_rad(100.0), GATE_OPEN_STOP - GATE_OPEN_START).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## What still stands in the way at gate `d` once it is open (boxes in its frame's space): the bars either side of its
## opening, and the leaf against its stop.
static func open_gate_boxes(d: Dictionary) -> Array[AABB]:
	var span: Vector2 = d.span
	var gate: Vector2 = d.gate
	var h: float = d.h
	var leaf := Transform3D(Basis(Vector3.UP, deg_to_rad(100.0)), (d.leaf as Node3D).position) * AABB(Vector3(0, 0, -0.03), Vector3(GATE_W, 2.2, 0.06))
	return [AABB(Vector3(span.x, 0, -0.04), Vector3(gate.x - span.x, h, 0.08)), AABB(Vector3(gate.y, 0, -0.04), Vector3(span.y - gate.y, h, 0.08)), leaf]


## The gate no longer bars the way: the bars either side of its opening still do, and its leaf where it swings.
static func _gate_gone(d: Dictionary) -> void:
	var g: Node3D = d.frame
	var span: Vector2 = d.span
	var gate: Vector2 = d.gate
	var h: float = d.h
	(d.block as StaticBody3D).collision_layer = 0
	Geo.blocker(g, Vector3((span.x + gate.x) * 0.5, h * 0.5, 0), Vector3(gate.x - span.x, h, 0.08))
	Geo.blocker(g, Vector3((gate.y + span.y) * 0.5, h * 0.5, 0), Vector3(span.y - gate.y, h, 0.08))
	Geo.blocker(d.leaf, Vector3(GATE_W * 0.5, 1.1, 0), Vector3(GATE_W, 2.2, 0.05))


static func _lamp(root: Node3D, zone: LightZone, at: Vector3, rot: float, lit: bool) -> void:
	var h := Node3D.new()
	root.add_child(h)
	h.position = at
	h.rotation.y = rot
	var base := Mats.std(Color(0.2, 0.22, 0.21), 0.5, 0.3)
	Geo.box(h, Vector3(0, 0, -0.03), Vector3(0.26, 0.16, 0.06), base, false)
	var glass := Geo.capsule(h, Vector3(0, 0, -0.05), 0.055, 0.22, zone.panel_mat if lit else Mats.std(Color(0.4, 0.42, 0.4), 0.3))
	glass.rotation.z = PI / 2
	for i in 3:
		Geo.box(h, Vector3(-0.07 + i * 0.07, 0, -0.1), Vector3(0.008, 0.13, 0.008), base, false)
	if lit:
		var l := Geo.omni(h, Vector3(0, -0.05, -0.25), LIGHT, 1.05, 7.5)
		l.light_volumetric_fog_energy = 0.5
		zone.add_light(l)


# --------------------------------------------------------------------------------------------
## A steel fire door (dressed like the corridors' doors, OfficeKit.door_face) in a doorway at `xf` (in `parent`'s
## space): the doorway centred on x 0, floor y 0, the leaf's middle in the z 0 plane; it swings to -Z (positive hinge
## angle). Casings `wall_t` apart on the two faces. `seal_side` (+1 / -1, 0 none): the leaf's skin, its dressing and
## the casing on that side go on Geo.VIS_SEALED (a lobby copy's inside). Returns {root, leaf (hinge), block, use, open}.
static func door(parent: Node3D, xf: Transform3D, wall_t: float, push_from_plus := true, seal_side := 0.0) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	root.transform = xf
	# the corridors' door (OfficeKit.steel_door — the user's photo of a worn steel door): pale blue-grey scratched
	# paint, a wired-glass vision panel, a chrome push bar and a riveted kick plate on the push side, a closer, a worn
	# frame; no metalness in the paint (with nothing to reflect it would read black in the dark stairwell)
	var paint := OfficeKit.steel_door_paint()
	var casing := OfficeKit.steel_door_frame()
	var hw := DOOR_W * 0.5
	for side: float in [-1.0, 1.0]:
		var face: Array[MeshInstance3D] = []
		var z := side * (wall_t * 0.5 + 0.015)
		for sx in [-1.0, 1.0]:
			# (a thin line on the wall: 16 mm, was 80 — user: "문틀 두께가 너무 두꺼워, 5분의1 정도로")
			face.append(Geo.box(root, Vector3(sx * (hw + 0.008), DOOR_H * 0.5 + 0.008, z), Vector3(0.016, DOOR_H + 0.016, 0.03), casing, false))
		face.append(Geo.box(root, Vector3(0, DOOR_H + 0.008, z), Vector3(DOOR_W + 0.032, 0.016, 0.03), casing, false))
		if side == seal_side:
			for m in face:
				m.layers = Geo.VIS_SEALED
	var hinge := Node3D.new()
	root.add_child(hinge)
	hinge.position = Vector3(-hw, 0, 0)
	var lw := DOOR_W - 0.01
	var c := lw * 0.5 + 0.005
	for side: float in [-1.0, 1.0]:
		var skin := Geo.box(hinge, Vector3(c, DOOR_H * 0.5, side * 0.0125), Vector3(lw, DOOR_H - 0.01, 0.025), paint, false)
		var layer := Geo.VIS_SEALED if side == seal_side else 0
		if layer != 0:
			skin.layers = layer
		# the face's own frame: x along the leaf (from the hinge on +Z, from the latch on -Z), z out of it
		var fxf := Transform3D(Basis(), Vector3(0.005, 0, 0.025)) if side > 0.0 \
				else Transform3D(Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1)), Vector3(0.005 + lw, 0, -0.025))
		OfficeKit.door_face(hinge, fxf, lw, DOOR_H - 0.01, side > 0.0, (side > 0.0) == push_from_plus, layer)
	OfficeKit.seed_weathered(root, xf.origin * 0.37)       # (the lobby's two copies: the same xf in each, the same look)
	var block := Geo.blocker(root, Vector3(0, DOOR_H * 0.5, 0), Vector3(DOOR_W, DOOR_H, maxf(wall_t, 0.2)))
	var use := Interactable.create(root, Vector3(0, 1.05, 0), Vector3(DOOR_W, 2.0, wall_t + 0.5), "문 열기", Callable())
	use.press_sound = ""
	return {"root": root, "leaf": hinge, "block": block, "use": use, "open": false}




## One side of the B1 door at `frame` (in `parent`'s space): origin on the floor at the middle of the doorway, on the
## wall face toward the hall (the stairwell's outer face / the hall's inner face), +Z through it toward the hall; the
## wall `wall_t` thick on the stairs' side of that face (-Z), its opening `ap_w` x `ap_h`. The door's leaf stands
## 0.1 m into the wall and swings toward the stairs (pushed from the hall's side) — built the same on both sides so
## the two leaves are one where the sides meet. Behind it, on the side the other place lies (`box_dir`: +1 beyond the
## stairwell's wall, -1 beyond the hall's), a dark box with a floor: its faces (and the wall's face round the opening
## there) show the other place through a PortalView once link() runs it; they stay out of every portal's view
## (Geo.VIS_PORTAL_HIDDEN). Returns {root, door, box}.
static func doorway(parent: Node3D, frame: Transform3D, wall_t: float, ap_w: float, ap_h: float, box_dir: float) -> Dictionary:
	var root := Node3D.new()
	root.name = "B1Door"
	parent.add_child(root)
	root.transform = frame
	var d := door(root, Transform3D(Basis(), Vector3(0, 0, -0.1)), 0.2, true)
	# a sill through the wall (2 mm low; its ends run into the jambs)
	Geo.box(root, Vector3(0, -0.022, -wall_t * 0.5), Vector3(DOOR_W + 0.1, 0.04, wall_t), Mats.std(Color(0.3, 0.3, 0.3), 0.6))
	var z0 := 0.0 if box_dir > 0.0 else -wall_t
	var zc := z0 + box_dir * BOX_D * 0.5
	var zf := z0 + box_dir * (BOX_D + 0.005)
	var hw := BOX_W * 0.5
	var void_m := Mats.get_mat("void")
	var faces: Array[MeshInstance3D] = []
	faces.append(Geo.box(root, Vector3(0, -0.006, zc), Vector3(BOX_W, 0.01, BOX_D), void_m, false))      # floor
	faces.append(Geo.box(root, Vector3(0, BOX_H + 0.005, zc), Vector3(BOX_W, 0.01, BOX_D), void_m, false))  # ceiling
	faces.append(Geo.box(root, Vector3(0, BOX_H * 0.5, zf), Vector3(BOX_W, BOX_H, 0.01), void_m, false))  # far end
	for sx: float in [-1.0, 1.0]:
		faces.append(Geo.box(root, Vector3(sx * (hw + 0.005), BOX_H * 0.5, zc), Vector3(0.01, BOX_H, BOX_D), void_m, false))
		# the wall's face round the opening, on the box's side (turning round in the doorway: the other place's wall)
		var a := ap_w * 0.5
		faces.append(Geo.box(root, Vector3(sx * (a + hw) * 0.5, BOX_H * 0.5, z0 + box_dir * 0.004), Vector3(hw - a, BOX_H, 0.004), void_m, false))
	faces.append(Geo.box(root, Vector3(0, (ap_h + BOX_H) * 0.5, z0 + box_dir * 0.004), Vector3(ap_w, BOX_H - ap_h, 0.004), void_m, false))
	for m in faces:
		m.layers = Geo.VIS_PORTAL_HIDDEN
	# its floor and walls solid: one never stands in it long (CROSS carries you on), but never falls out of it either
	Geo.blocker(root, Vector3(0, -0.05, zc), Vector3(BOX_W, 0.1, BOX_D))
	Geo.blocker(root, Vector3(0, BOX_H * 0.5, zf + box_dir * 0.05), Vector3(BOX_W, BOX_H, 0.1))
	for sx: float in [-1.0, 1.0]:
		Geo.blocker(root, Vector3(sx * (hw + 0.05), BOX_H * 0.5, zc), Vector3(0.1, BOX_H, BOX_D))
	return {"root": root, "door": d, "box": faces}


# --------------------------------------------------------------------------------------------
## Joins the stairs' side of a door (from build(): B1's, or 2F's and 1F's in ServiceHall.stair_doors) and the far
## side's (BaggageHall.stair_door, ArrivalHall.stair_doors): the two doors open and shut together, the side you are on
## shows the other through the doorway (in `bhs`'s own look, its environment()), and stepping through carries you.
static func link(parent: Node, stairs: Dictionary, hall: Dictionary, bhs: Node) -> StairCore:
	var s := StairCore.new()
	s.name = "StairDoor"
	parent.add_child(s)
	s.sides = [stairs, hall]
	s._bhs = bhs
	for i in 2:
		var ii := i
		var use: Interactable = s.sides[i].door.use
		use.callback = func(): s._press(ii)
	return s


func _player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player


## Side `i`'s frame (global): the doorway's face toward the hall, +Z toward the hall.
func frame(i: int) -> Transform3D:
	return (sides[i].root as Node3D).global_transform


## The player's place in side `i`'s frame.
func _local(i: int) -> Vector3:
	var p := _player()
	if p == null:
		return Vector3.INF
	return frame(i).affine_inverse() * p.global_position


func _press(i: int) -> void:
	side = i
	if is_open:
		if not _in_doorway():
			_swing(false, 0.55)
	else:
		_swing(true, 0.55)


## Standing where the leaf sweeps (a quarter circle round its hinge on the stairs' side), in the doorway or in the
## box behind it (either side): it will not shut on you.
func _in_doorway() -> bool:
	for i in 2:
		var q := _local(i)
		if q.y < -0.5 or q.y > 2.5:
			continue
		if absf(q.x) < BOX_W * 0.5 + 0.3 and q.z > -0.75 and q.z < BOX_D + 0.1 and i == 0:
			return true
		if absf(q.x) < BOX_W * 0.5 + 0.3 and q.z < 0.6 and q.z > -0.3 - BOX_D - 0.1 and i == 1:
			return true
		if q.z < -0.1 and Vector2(q.x + DOOR_W * 0.5, q.z + 0.1).length() < DOOR_W + 0.35:
			return true
	return false


## Both leaves open or shut over `time` s. Shutting, they stop and swing back open if you step into them: returns
## whether they got where they were going.
func _swing(open: bool, time: float) -> bool:
	is_open = open
	_clear_t = 0.0
	for i in 2:
		(sides[i].door.use as Interactable).prompt = "문 닫기" if open else "문 열기"
	var tws: Array[Tween] = []
	for i in 2:
		var d: Dictionary = sides[i].door
		d.open = open
		var leaf: Node3D = d.leaf
		if leaf.has_meta("tw"):
			var old: Tween = leaf.get_meta("tw")
			if old and old.is_valid():
				old.kill()
		if open:
			(d.block as StaticBody3D).collision_layer = 0
		var tw := leaf.create_tween()
		leaf.set_meta("tw", tw)
		tw.tween_property(leaf, "rotation:y", deg_to_rad(88.0) if open else 0.0, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if open else Tween.EASE_IN)
		tws.append(tw)
	var pos := frame(side) * Vector3(0, 1.0, -0.1)
	if open:
		Terminal.door_sound(true, pos, -7.0)
		_views()
		await tws[0].finished
		return true
	while tws[0].is_valid() and tws[0].is_running():
		if _in_doorway():
			_swing(true, 0.35)
			return false
		await get_tree().physics_frame
	for i in 2:
		(sides[i].door.block as StaticBody3D).collision_layer = Geo.LAYER_WORLD
	_views()
	Terminal.door_sound(false, pos, -11.5)
	return true


## The portal views, made the first time the door opens (the player's camera is there by then): from the stairs the
## hall (in its own look, BaggageHall.environment), from the hall the stairs. Each renders only while the door stands
## open and you are on its side.
func _views() -> void:
	var p := _player()
	if p == null:
		return
	if _view.is_empty():
		var world := (sides[0].root as Node3D).get_world_3d().environment
		var into_hall := PortalView.create(self, frame(0), frame(1), p.camera, _bhs.call("environment") if _bhs else world)
		# (the lift's car stands sealed behind the hall's wall, beside where this view's eye can be: out of it)
		into_hall.set_cull_mask(p.camera.cull_mask & ~Geo.VIS_SEALED)
		var into_stairs := PortalView.create(self, frame(1), frame(0), p.camera, world)
		into_stairs.set_cull_mask(p.camera.cull_mask)
		_view = [into_hall, into_stairs]
		for i in 2:
			for m: MeshInstance3D in sides[i].box:
				m.material_override = (_view[i] as PortalView).surface_material()
	for i in 2:
		(_view[i] as PortalView).set_active(is_open and side == i)


func _physics_process(delta: float) -> void:
	var p := _player()
	if p == null or not is_open:
		return
	# through the doorway: carried to the same spot, heading and pace on the other side
	var q := _local(side)
	var through := q.z > CROSS if side == 0 else q.z < -CROSS
	if through and absf(q.x) < BOX_W * 0.5 + 0.2 and q.y > -0.5 and q.y < 2.5:
		var to := 1 - side
		Lift.carry(p, frame(side), frame(to))
		side = to
		p.zone_override = "" if to == 1 else "servicehall"
		_clear_t = 0.0
		_views()
		carried.emit(to)
		return
	# a fire door shuts by itself once you are clear of it
	if _in_doorway():
		_clear_t = 0.0
		return
	_clear_t += delta
	if _clear_t > AUTO_CLOSE:
		_swing(false, 0.9)
