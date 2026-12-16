class_name ServiceHall
extends Node3D
## The service corridors round the security office (user: "보안실을 나서면 상가 1층마냥 문이 많은 복도, 1줄로 쭉 된
## 복도가 아니라 약간 미로처럼", with a dark office-corridor reference; this replaced the long straight locker
## corridor): narrow corridors that turn and branch with doors all down them — numbered rooms, a store, the plant
## room — under a dropped ceiling of square lights in a grey-green haze; dark wood doors, chairs along a wall, framed
## pictures; dead ends (one at a door that is no way out). These corridors and the office are on 4F: the lift
## at the end of the last long run (Lift; the steel double doors under an EXIT sign that stood there went — user:
## "출구 문을 엘리베이터로 바꿔줘") and the open stair hall off W's south end (StairCore), barred on every floor. (The
## lounge on 1F they led down to was removed with every other space, 2026-12-01.) The walls are the user's concrete-over-blue-band tile (shaders/corridor_wall.gdshader). Nothing happens in here (the red ball and the dark figure that did were removed — user:
## "복도에서 공 나오고 … 이런거 다 빼, 완전히 다른 게임 로직을 넣을거야").
##
## Built far below the terminal (ORIGIN) like the jet bridge, and laid out in the terminal's own coordinates round
## the office's footprint (local = Terminal coordinates; nothing of the office itself is built here, only its outside
## faces): the office's big windows look out on it (Terminal.sec_view) and from here you look in at the office through
## the same windows (office_panes, Terminal.sec_inview). The story joins it to the office's west door — the key card
## door (entry_frame; it and the 관계자 외 출입금지 door swapped places, and that one was then removed) —
## with a PortalView.
##
## The way through: out of the office's west door into W, north up W past the office's windows, west along N past the
## north arm's windows, then the T with V — north the stairs, south the long run to the lift. Off the way: W south to
## S (east along the rooms south of the office, round into E along the office's east wall, a dead
## end north), S2 south off S, B west off W turning south into B2 to that door.

const ORIGIN := Vector3(-160, -320, 0)
const H := 3.25               # the dropped ceiling (over the office windows' heads, 3.05)
const T := 0.2                # its own walls (the office's outside faces are the office's 0.3)
const FAR_W := 1.7            # double_door's width (the lounge's 2F staff doors and the story's doors)
const FAR_H := 2.3
const LIGHT := Color(0.76, 0.92, 0.84)
const HAZE := 0.065           # the corridors' haze (was 0.05; a little more so the battens' light spreads in it)
const HALO_ENERGY := 0.42     # each lit batten's halo omni: its light on the ceiling round it and in the haze
const HALO_RANGE := 1.9
const HALO_FOG := 8.0
## Every corridor's width (user, 2026-12-02: "복도가 좀 넓었으면 좋겠어 폭이"; was 2.2). The office's outside faces stay
## where they are: each corridor grows away from the office (and the branches the same way), its far wall, the doors
## in it and the rooms behind (the power room, the stair hall, the lift) moving out by GROW, its lights to its new
## middle (HG). Change WIDTH alone to make them wider or narrower.
const WIDTH := 2.6          # (3.0 until 2026-12-03 — user: "복도 폭도 조금만 줄여줘")
const GROW := WIDTH - 2.2
const HG := GROW * 0.5
## The corridors, in the terminal's coordinates (x, z): the office's outside faces are x -12.25 (east), z -14.85
## (south), x -22.55 (the south arm's west), z -25.85 (the north arm's south), x -30.55 (its west end).
const HALLS := {
	"e": Rect2(-12.25, -21.5, WIDTH, 10.85 + GROW),
	"s": Rect2(-22.55, -12.85, 10.3, WIDTH),
	"w": Rect2(-24.75 - GROW, -25.85, WIDTH, 15.2 + GROW),
	"n": Rect2(-35.0, -25.85, 10.25 - GROW, WIDTH),
	"v": Rect2(-37.2 - GROW, -29.5, WIDTH, 23.5),
	"s2": Rect2(-20.9, -10.65 + GROW, WIDTH, 6.15),
	"b": Rect2(-30.5, -20.5, 5.75 - GROW, WIDTH),
	"b2": Rect2(-32.7 - GROW, -20.5, WIDTH, 8.0),
}
const ENTRY := Vector3(-22.4, 0, Terminal.SEC_ENTRY_Z)   # the office's west door (the key card door), through = -X
const FAR := Vector3(-36.1 - HG, 0, -6.0)     # the lift's doorway in V's south end wall (its corridor face; the car lies +Z)
## Square fittings down the middle of every corridor: [x, z, lit].
const FITTINGS := [
	[-11.15 + HG, -19.8, true], [-11.15 + HG, -16.0, true], [-11.15 + HG, -11.75 + HG, true],
	[-15.0, -11.75 + HG, true], [-19.8, -11.75 + HG, true], [-23.65 - HG, -11.75 + HG, true],
	[-23.65 - HG, -15.9, true], [-23.65 - HG, -20.0, true], [-23.65 - HG, -24.75 + HG, true],
	[-28.4, -24.75 + HG, true], [-32.2, -24.75 + HG, true],
	[-36.1 - HG, -28.2, true], [-36.1 - HG, -24.75 + HG, true], [-36.1 - HG, -20.6, true], [-36.1 - HG, -16.4, false],
	[-36.1 - HG, -12.2, true], [-36.1 - HG, -8.4, true],
	[-19.8 + HG, -7.4 + GROW, true], [-27.6, -19.4 + HG, true], [-31.6 - HG, -19.4 + HG, true], [-31.6 - HG, -14.4, true],
]   # (B2's end lit like the rest — user, 2026-12-08: "불도 다른복도처럼 켜줘"; it was dead under the EXIT sign)

var zone: LightZone
var batten_tubes: Array = []  # each FITTINGS batten's tubes (by its index): a story can light one by itself (Wake)
var entry: Dictionary        # the door you come in by (Terminal.steel_door: {root, leaf, block, use}), open out of it
var entry_closet: Array[MeshInstance3D] = []   # the dark box behind it (in the office's footprint): a view of the office
var lift_car: Dictionary      # Lift.car at the far end (4F); Terminal makes it a Lift (Lift.link)
var side_doors: Array[Dictionary] = []          # every locked door (they rattle)
var doors_by := {}            # plate -> door
var office_panes: Array[MeshInstance3D] = []    # the maze's side of the office's big windows (Terminal.sec_inview)
var janitor_closet: JanitorCloset   # the cleaning closet (청소도구함실) on V's west wall, the first door past the lift
var power_room: PowerRoom     # behind E's 전력실 door: the lift's power panel
var stair_gates: Array[Dictionary] = []         # the iron bar gate across the stairs at 4F (StairCore._gate)
var stair_door: Dictionary                      # the stairs' side of the B1 door onto the baggage hall (StairCore.doorway; Terminal links it)
var stair_doors := {}                            # the stairs' side of the 2F and 1F doors onto the airport's arrivals floors {2: , 1: } (ArrivalHall)
## Every wall run _build_walls built, by its corridor face (CorridorDressing hangs things on them): {axis ("z": the wall
## runs along Z, its face at x = face; "x": along X, face at z), face, a0..a1 (along it), n (±1: into the corridor),
## doors [along…], cuts [[from, to, head, sill]…]}.
var wall_runs: Array[Dictionary] = []
var wall_m: Material
var _frame_m: Material


func build() -> void:
	name = "ServiceHall"
	position = ORIGIN
	# the walls: the user's tile (concrete panels over a pale blue band with a dark foot), world space, one tile up
	# the wall's height (user: "복도 벽 텍스처 이걸로 해줘"; the floor and ceiling as they were)
	wall_m = Mats.shader_mat("res://shaders/corridor_wall.gdshader", {
		"albedo_tex": load("res://assets/textures/level/wall_corridor_concrete.png"), "base_height": ORIGIN.y,
		"wall_h": H, "tile_w": H})
	_frame_m = Mats.std(Color(0.07, 0.065, 0.06), 0.45, 0.2)
	# the floor: the user's grey concrete picture, darkened (Mats "floor_corridor_concrete"; the stairs share it)
	var floor_m := Mats.get_mat("floor_corridor_concrete")
	var ceil_m := Mats.get_mat("ceiling_corridor_tile")       # the user's tile photo (was a plain grey grid)
	# the floor and the dropped ceiling over the whole maze (and over the rooms between, shut away behind their doors)
	# (not over the stair hall at W's south end: it has its own floors and ceiling) — x0..x1 from V's far wall to E's,
	# zs = S's far wall's back face (where the stair hall begins), the stair hall's outer faces sw / se, S2 running on
	# (not into the rooms off E either: they are taller than the corridors now — the records room 3.3 m, the power room
	# 3.9 m — and this ceiling's slab showed in them as a black lid; it stops inside E's east wall and E's end wall)
	var x0: float = (HALLS.v as Rect2).position.x - 0.3
	var x1: float = (HALLS.e as Rect2).end.x + 0.15
	var zs: float = (HALLS.s as Rect2).end.y + 0.2
	var sw := StairCore.XF.origin.x - StairCore.X1 - 0.2
	var se := StairCore.XF.origin.x - StairCore.X0 + 0.2
	var s2: Rect2 = HALLS.s2
	var ax := ArchiveRoom.ROOM.position.x - 0.1                  # (inside the records room's west wall)
	var az := (HALLS.e as Rect2).position.y - 0.2                 # (to E's end wall's back face)
	for r: Rect2 in [Rect2(x0, -29.8, ax - x0, zs + 29.8), Rect2(ax, az, x1 - ax, zs - az),
			Rect2(x0, zs, sw - x0, -5.8 - zs), Rect2(se, zs, x1 - se, -5.8 - zs),
			Rect2(s2.position.x - 0.3, -5.8, s2.size.x + 0.6, s2.end.y + 0.3 + 5.8)]:
		var c := Vector3(r.get_center().x, 0, r.get_center().y)
		Geo.box(self, c + Vector3(0, -0.05, 0), Vector3(r.size.x, 0.1, r.size.y), floor_m)
		Geo.box(self, c + Vector3(0, H + 0.1, 0), Vector3(r.size.x, 0.2, r.size.y), ceil_m, false)
	_build_walls()
	ArchiveRoom.build(self)        # the records room behind the door farthest from the lift (E's end)
	power_room = PowerRoom.build(self)   # the power room behind E's 전력실 door (the lift's power panel)
	janitor_closet = JanitorCloset.build(self)   # the cleaning closet behind V's 청소도구함실 door
	_build_entry()
	_build_lift_end()
	_build_office_side()
	_build_lights()
	_build_stairs()                # (after the lights: its lamps are on the corridors' zone)
	_build_details()
	CorridorDressing.build(self)   # handrails, signs and the rest on the walls
	_build_reverb()


## Inside the maze (or in the doorways at its ends, the lift's car, the stairwell and its lobby)?
func contains(p: Vector3) -> bool:
	var l := to_local(p)
	if l.x > -37.8 - GROW and l.x < -9.4 + GROW and l.z > -30.0 and l.z < -2.2 and absf(l.y) < 6.0:
		return true
	if ArchiveRoom.contains_local(l) or PowerRoom.contains_local(l) or JanitorCloset.contains_local(l):
		return true
	return StairCore.contains_hall(l)


## Standing where the office's big windows can be seen (W, N, B and the corners into them): the view in through them
## (Terminal.sec_inview) is live only here.
func sees_office(p: Vector3) -> bool:
	var l := to_local(p)
	return l.x > -35.0 and l.x < -22.4 and l.z > -26.0 and l.z < -10.6 + GROW and absf(l.y) < 6.0


## The door frame the story joins with a portal, global: on (-X) out of the office's west door, the key card door.
func entry_frame() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -PI / 2), to_global(ENTRY))


# --------------------------------------------------------------------------------------------
## Every wall, by its corridor face: the office's outside faces (0.3, holed for its doors and big windows) and the
## maze's own (T), with the locked doors in them.
func _build_walls() -> void:
	var big := 0.3
	var hw := Terminal.SEC_VIEW_SIZE.x * 0.5
	var head := Terminal.SEC_VIEW_Y + Terminal.SEC_VIEW_SIZE.y * 0.5
	var sill := Terminal.SEC_VIEW_Y - Terminal.SEC_VIEW_SIZE.y * 0.5
	# (every far wall below at its old place moved out by GROW — the corridors' width, WIDTH)
	var e: Rect2 = HALLS.e
	var s: Rect2 = HALLS.s
	var w: Rect2 = HALLS.w
	var n: Rect2 = HALLS.n
	var v: Rect2 = HALLS.v
	var s2: Rect2 = HALLS.s2
	var b: Rect2 = HALLS.b
	var b2: Rect2 = HALLS.b2
	# E, out of the passage door: the office's east wall (and the rooms' south of it), a dead end north
	_wall_z(-12.25, -21.7, -12.85, -1.0, [], [], big)      # the office's east wall: no door (removed — user)
	_wall_z(e.end.x, -21.7, s.end.y + 0.2, 1.0, [[-19.9, "관리사무소"], [PowerRoom.DOOR_Z, "전력실"], [-12.6, "회의실"]])   # (PowerRoom)
	_wall_x(-21.5, -12.55, e.end.x + 0.2, -1.0, [[ArchiveRoom.DOOR_X, "자료실"]])   # the records room (ArchiveRoom)
	# S, west along the rooms south of the office; S2 off it
	# (W's south end, its whole width, is open onto the stair hall — StairCore; its door 103 went with it)
	_wall_x(s.end.y, w.position.x - 0.2, e.end.x + 0.2, 1.0, [[-12.9, "101"], [-16.2, "102"]],
			[[s2.position.x, s2.end.x, H], [w.position.x, w.end.x, H]])
	_wall_x(-12.85, -22.55, -12.55, -1.0, [[-21.2, "110"], [-16.8, "창고"]])
	# W, north past the office's west door and its windows; B off it
	var cuts_w := []
	for z: float in Terminal.SEC_VIEW_W:
		cuts_w.append([z - hw, z + hw, head, sill])
	_wall_z(-22.55, -25.85, -12.85, 1.0, [], cuts_w + [[ENTRY.z - 0.55, ENTRY.z + 0.55, 2.2]], big)   # the way in
	_wall_z(w.position.x, n.end.y, s.end.y + 0.2, -1.0, [[-21.6, "104"], [-15.0, "105"], [s.get_center().y, "106"]],
			[[b.position.y, b.end.y, H]])
	# N, west along the north arm's windows
	var cuts_n := []
	for x: float in Terminal.SEC_VIEW_N:
		cuts_n.append([x - hw, x + hw, head, sill])
	_wall_x(-25.85, -35.0, -22.25, -1.0, [[-33.2, "207"]], cuts_n, big)
	_wall_x(n.end.y, -35.0, w.position.x, 1.0, [[-27.2, "201"], [-30.6, "202"], [-33.4, "203"]])
	# V: north a dead end, south the long run to the far doors
	_wall_z(v.position.x, -29.7, -5.8, -1.0, [[-27.0, "방재센터"], [-18.0, "205"], [JanitorCloset.DOOR_Z, "청소도구함실", true]])   # (JanitorCloset: gone for two days, back — user, 2026-12-15: "복도에 청소도구함 있던자리 문이랑 공간 다시 만들어줘")
	_wall_z(-35.0, -29.7, -25.85, 1.0)
	_wall_z(-35.0, n.end.y, -5.8, 1.0, [[-21.4, "204"], [-15.5, "미화원 대기실"], [-9.6, "탈의실"]])
	# V's north end walled up again (the stairs moved to W's south end — user: "원래 위치는 그냥 벽으로 막아주고")
	_wall_x(-29.5, v.position.x - 0.2, -34.8, -1.0)
	_wall_x(-6.0, v.position.x - 0.2, -34.8, 1.0, [], [[FAR.x - Lift.OPEN_W * 0.5, FAR.x + Lift.OPEN_W * 0.5, Lift.OPEN_H]])
	# S2
	_wall_z(s2.position.x, s2.position.y + 0.2, s2.end.y + 0.2, -1.0, [[-8.0 + GROW, "107"]])
	_wall_z(s2.end.x, s2.position.y + 0.2, s2.end.y + 0.2, 1.0, [[-6.8 + GROW, "108"]])
	_wall_x(s2.end.y, s2.position.x - 0.2, s2.end.x + 0.2, 1.0, [[s2.get_center().x, "109"]])
	# B and B2, to the door at B2's end (its EXIT sign is gone)
	_wall_x(b.position.y, b2.position.x - 0.2, w.position.x, -1.0, [[-28.0, "111"]])
	_wall_x(b.end.y, b2.end.x, w.position.x, 1.0, [[-27.6, "112"]])
	_wall_z(b2.position.x, b.position.y - 0.2, b2.end.y + 0.2, -1.0, [[-16.0, "113"]])
	_wall_z(b2.end.x, b.end.y, b2.end.y + 0.2, 1.0, [[-14.6, "114"]])
	_wall_x(b2.end.y, b2.position.x - 0.2, b2.end.x + 0.2, 1.0, [[b2.get_center().x, "출구"]])


## A wall along Z with its corridor face at x = `x` from z0 to z1 (z0 < z1), its body `t` thick on the `side` (+1:
## toward +X); `doors` = [[z, plate], …] (locked OfficeKit doors, plate on the corridor side) and `cuts` = more
## openings, [from z, to z, head(, sill)].
func _wall_z(x: float, z0: float, z1: float, side: float, doors := [], cuts := [], t := T) -> void:
	var cx := x + side * t * 0.5
	var offs := []
	for c: Array in cuts:
		offs.append([c[0] - z0, c[1] - z0, c[2], c[3] if c.size() > 3 else 0.0])
	for dd: Array in doors:
		var z: float = dd[0]
		offs.append([z - 0.475 - z0, z + 0.475 - z0, 2.13])
		_door(Vector3(cx, 0, z), PI if side > 0.0 else 0.0, dd[1], t, dd.size() > 2 and dd[2])
	Geo.wall(self, Vector2(cx, z0), Vector2(cx, z1), H, wall_m, t, offs)
	_record("z", x, z0, z1, side, doors, cuts)


## Notes a wall run for CorridorDressing (wall_runs).
func _record(axis: String, face: float, a0: float, a1: float, side: float, doors: Array, cuts: Array) -> void:
	var ds: Array[float] = []
	for dd: Array in doors:
		ds.append(float(dd[0]))
	var cs := []
	for c: Array in cuts:
		cs.append([float(c[0]), float(c[1]), float(c[2]), float(c[3]) if c.size() > 3 else 0.0])
	wall_runs.append({"axis": axis, "face": face, "a0": a0, "a1": a1, "n": -side, "doors": ds, "cuts": cs})


## The same along X (x0 < x1; `side` +1: the body toward +Z).
func _wall_x(z: float, x0: float, x1: float, side: float, doors := [], cuts := [], t := T) -> void:
	var cz := z + side * t * 0.5
	var offs := []
	for c: Array in cuts:
		offs.append([c[0] - x0, c[1] - x0, c[2], c[3] if c.size() > 3 else 0.0])
	for dd: Array in doors:
		var x: float = dd[0]
		offs.append([x - 0.475 - x0, x + 0.475 - x0, 2.13])
		_door(Vector3(x, 0, cz), PI / 2 if side > 0.0 else -PI / 2, dd[1], t)
	Geo.wall(self, Vector2(x0, cz), Vector2(x1, cz), H, wall_m, t, offs)
	_record("x", z, x0, x1, side, doors, cuts)


## A locked door (it rattles): the worn steel door of the user's photo (OfficeKit.steel_door), no plate on it (user:
## "문마다 무슨실 무슨 실 설명이랑 팻말 되어있는거 다 삭제해줘"): `plate` is only its name in doors_by (the office plan
## labels it). No number on it either, nor in the plan (user, 2026-12-11: "문에 a하고 숫자 써있는거 없애줘"; 2026-12-12:
## "4층 문앞에도 a어쩌구 숫자 다 지워줘" — the A01–A30 numbering is gone altogether).
## `flip`: hinged on the other jamb (the door turned round with its dressed face kept on the corridor: the cleaning
## closet's, which opens to the left as in the user's photo); door["open_deg"] then says which way it swings in.
func _door(at: Vector3, rot: float, plate: String, t: float, flip := false) -> void:
	var door := OfficeKit.steel_door(self, at, rot + (PI if flip else 0.0), t, -1.0 if flip else 1.0)
	(door.use as Interactable).callback = func(): Terminal.current.rattle(door)
	side_doors.append(door)
	doors_by[plate] = door
	if flip:
		door["open_deg"] = 130.0         # back toward the wall beside it, out of the way, as the photo's stands


# --------------------------------------------------------------------------------------------
## The way in: the office's own passage door seen from outside (Terminal.steel_door, on the same spot), hung open into
## a dark closet in the office's footprint (out of every portal's view); its leaf only shows once you are through
## (the office's real leaf stands in front of it until then). Its name over it and on a sign out from the wall
## (_office_signs).
func _build_entry() -> void:
	_office_signs()
	entry = Terminal.steel_door(self, ENTRY, PI)
	(entry.leaf as Node3D).rotation.y = deg_to_rad(84.0)
	(entry.leaf as Node3D).visible = false
	(entry.block as StaticBody3D).collision_layer = 0
	(entry.use as Interactable).enabled = false
	var black := Mats.get_mat("void")
	var cx := ENTRY.x + 0.95                # (in the office's footprint, east of its west door)
	for b: Array in [[Vector3(cx, 0.002, ENTRY.z), Vector3(1.6, 0.004, 1.6), false],
			[Vector3(cx, 2.25, ENTRY.z), Vector3(1.6, 0.05, 1.6), false],
			[Vector3(cx, 1.15, ENTRY.z - 0.82), Vector3(1.6, 2.3, 0.04), true],
			[Vector3(cx, 1.15, ENTRY.z + 0.82), Vector3(1.6, 2.3, 0.04), true],
			[Vector3(cx + 0.8, 1.15, ENTRY.z), Vector3(0.04, 2.3, 1.6), true]]:
		var m := Geo.box(self, b[0], b[1], black, b[2])
		m.layers = Geo.VIS_PORTAL_HIDDEN
		entry_closet.append(m)


## The office's name at its west door (user, 2026-12-01: "관리실앞에 관리실 표지판이랑 문 앞에도 관리실이라고 팻말
## 달아줘"): a plate over the door like the records room's and the power room's, and a double-sided sign standing out
## from the wall on a bracket just north of it, so it reads from down W either way.
func _office_signs() -> void:
	var face := -22.55                                   # the office's west wall, its corridor face (W lies -X)
	var dark := Mats.std(Color(0.13, 0.14, 0.15), 0.4, 0.3)
	var rim := Mats.std(Color(0.55, 0.57, 0.57), 0.35, 0.6)
	var ink := Color(0.93, 0.93, 0.9)
	# over the door
	var plate := Geo.box(self, Vector3(face - 0.008, 2.44, ENTRY.z), Vector3(0.016, 0.17, 0.62), dark, false)
	Geo.box(self, Vector3(face, 2.44, ENTRY.z), Vector3(0.004, 0.19, 0.64), rim, false)
	Geo.fit(Geo.label(plate, "관리실", Vector3(-0.0085, 0, 0), -PI / 2, 96, ink, 0.0016, false, "sign"), 0.5, 0.12)
	# out from the wall, both faces lettered (along X, its faces toward ±Z: down W north and south)
	var z := ENTRY.z - 1.05
	var w := 0.6
	var cx := face - 0.06 - w * 0.5
	var y := 2.62
	var steel := Mats.std(Color(0.3, 0.32, 0.33), 0.45, 0.6)
	Geo.box(self, Vector3(face - 0.006, y + 0.06, z), Vector3(0.012, 0.3, 0.08), steel, false)          # wall plate
	Geo.box(self, Vector3(cx, y + 0.14, z), Vector3(w + 0.1, 0.02, 0.02), steel, false)   # arm
	for dx: float in [-w * 0.35, w * 0.35]:
		Geo.box(self, Vector3(cx + dx, y + 0.115, z), Vector3(0.008, 0.03, 0.008), steel, false)     # hangers
	Geo.box(self, Vector3(cx, y, z), Vector3(w + 0.02, 0.22, 0.05), rim, false)
	var sign := Geo.box(self, Vector3(cx, y, z), Vector3(w, 0.2, 0.054), dark, false)
	for side: float in [1.0, -1.0]:
		Geo.fit(Geo.label(sign, "관리실", Vector3(0, 0, side * 0.028), 0.0 if side > 0.0 else PI, 96, ink, 0.0016, false,
				"sign"), 0.5, 0.15)


## The far end: the lift (user: "출구 문을 엘리베이터로 바꿔줘") in the end wall of the last run (Lift: its car is
## built behind this wall). And the open stair hall off W's south end (StairCore).
func _build_lift_end() -> void:
	lift_car = Lift.car(self, Transform3D(Basis(Vector3.UP, PI), FAR), T, 4, -1, WIDTH * 0.5)


func _build_stairs() -> void:
	stair_door = StairCore.build(self)


## The maze's side of the office's big windows: a dark frame and sill on each, the pane that shows the office through
## it (office_panes: Terminal.sec_inview's surface, to your eye only), the blind half down on one.
func _build_office_side() -> void:
	for i in Terminal.SEC_VIEW_W.size():
		_office_window(Vector3(-22.55, Terminal.SEC_VIEW_Y, Terminal.SEC_VIEW_W[i]), -PI / 2, 0.4 if i == 1 else 0.0)
	for x: float in Terminal.SEC_VIEW_N:
		_office_window(Vector3(x, Terminal.SEC_VIEW_Y, -25.85), 0.0)
	# (the office's east wall's frosted window with papers taped on it was taken off this side — user: "이거 없애")


## One window at `at` on a wall face, the corridor toward its local +Z; `blinds` = how far its venetian blind is down.
func _office_window(at: Vector3, rot: float, blinds := 0.0) -> void:
	var h := Node3D.new()
	add_child(h)
	h.position = at
	h.rotation.y = rot
	var size := Terminal.SEC_VIEW_SIZE
	var t := 0.07
	for sy in [-1.0, 1.0]:
		Geo.box(h, Vector3(0, sy * (size.y * 0.5 + t * 0.5), 0.025), Vector3(size.x + t * 2.0, t, 0.05), _frame_m, false)
	for sx in [-1.0, 1.0]:
		Geo.box(h, Vector3(sx * (size.x * 0.5 + t * 0.5), 0, 0.025), Vector3(t, size.y, 0.05), _frame_m, false)
	Geo.box(h, Vector3(0, -size.y * 0.5 - t - 0.015, 0.06), Vector3(size.x + 0.24, 0.03, 0.12), _frame_m, false)
	var pane := Geo.box(h, Vector3(0, 0, 0.003), Vector3(size.x, size.y, 0.002), Mats.get_mat("black"), false)
	pane.layers = Geo.VIS_PORTAL_HIDDEN
	office_panes.append(pane)
	if blinds <= 0.0:
		return
	var slat := Mats.std(Color(0.62, 0.62, 0.58), 0.7)
	Geo.box(h, Vector3(0, size.y * 0.5 - 0.025, 0.08), Vector3(size.x - 0.04, 0.05, 0.06), slat, false)    # head rail
	var n := int(size.y * blinds / 0.045)
	for i in n:
		var s := Geo.box(h, Vector3(0, size.y * 0.5 - 0.07 - i * 0.045, 0.08), Vector3(size.x - 0.06, 0.003, 0.046), slat, false)
		s.rotation.x = 0.5
	Geo.box(h, Vector3(0, size.y * 0.5 - 0.07 - n * 0.045, 0.08), Vector3(size.x - 0.05, 0.022, 0.05), slat, false)


## A pair of steel doors with wired-glass lights and push bars in a frame on the wall plane at `xf` (in `parent`'s
## space); they swing to local +Z (swing). Returns {root, leaf, leaves, block, use}; the use is "문 열기" with no
## callback. The lounge's staff doors are the same pair.
static func double_door(parent: Node3D, xf: Transform3D) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	root.transform = xf
	var frame := Mats.std(Color(0.3, 0.32, 0.35), 0.4, 0.6)
	var steel := Mats.std(Color(0.4, 0.43, 0.46), 0.5, 0.45)
	var wired := Mats.std(Color(0.05, 0.06, 0.07), 0.15, 0.3)
	var metal := Mats.get_mat("metal")
	var hw := FAR_W * 0.5
	for sx in [-1.0, 1.0]:
		Geo.box(root, Vector3(sx * (hw + 0.036), FAR_H * 0.5 - 0.004, 0), Vector3(0.08, FAR_H, 0.34), frame, false)
	Geo.box(root, Vector3(0, FAR_H + 0.036, 0), Vector3(FAR_W + 0.16, 0.08, 0.34), frame, false)
	var leaves: Array[Node3D] = []
	for sx in [-1.0, 1.0]:
		var hinge := Node3D.new()
		root.add_child(hinge)
		hinge.position = Vector3(sx * hw, 0, 0)
		var lw := hw - 0.008
		var cx: float = -sx * lw * 0.5                # the leaf runs from its hinge to the middle
		Geo.box(hinge, Vector3(cx, FAR_H * 0.5, 0), Vector3(lw, FAR_H - 0.03, 0.05), steel, false)
		Geo.box(hinge, Vector3(cx, 1.6, 0), Vector3(0.24, 0.62, 0.056), wired, false)
		for sz in [-1.0, 1.0]:
			Geo.box(hinge, Vector3(cx, 1.0, sz * 0.055), Vector3(lw * 0.78, 0.045, 0.045), metal, false)
		Geo.box(hinge, Vector3(cx, 0.12, 0), Vector3(lw - 0.02, 0.2, 0.056), metal, false)    # kick plates
		leaves.append(hinge)
	var block := Geo.blocker(root, Vector3(0, FAR_H * 0.5, 0), Vector3(FAR_W, FAR_H, 0.3))
	var use := Interactable.create(root, Vector3(0, 1.1, 0), Vector3(FAR_W, 2.1, 0.5), "문 열기", Callable())
	use.press_sound = ""
	return {"root": root, "leaf": leaves[0], "leaves": leaves, "block": block, "use": use}


## Swings a double_door's leaves to `deg` toward its +Z side (0 = shut) over `time` s; the collider goes once open.
static func swing(door: Dictionary, deg: float, time: float) -> Tween:
	var tw := (door.root as Node3D).create_tween().set_parallel(true)
	var leaves: Array[Node3D] = door.leaves
	for i in leaves.size():
		var sx := -1.0 if i == 0 else 1.0
		tw.tween_property(leaves[i], "rotation:y", sx * deg_to_rad(deg), time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	(door.block as StaticBody3D).collision_layer = 0 if deg > 1.0 else Geo.LAYER_WORLD
	return tw


# --------------------------------------------------------------------------------------------
## Twin-tube battens down the corridors (FITTINGS; one dead, in V), cold green-white, each along its corridor (user, a photo
## of a surface-mounted batten: "복도 천장 전등 이걸로 교체해줘 안개도 살짝 넣어서 빛 번지게끔"): OfficeKit.batten
## on the ceiling, an area light the shape of its tubes, the zone's bounce omni, and a short-range halo whose light
## shows in the haze round the fitting and on the ceiling beside it. The zone holds steady (no flicker); the haze they
## hang in, a volume per corridor (none over the office's footprint, where its windows' view looks from).
func _build_lights() -> void:
	zone = LightZone.new()
	zone.name = "Zone_servicehall"
	add_child(zone)
	zone.setup("servicehall", "관리동 복도", LIGHT, 3.4)
	var dead := Mats.std(Color(0.55, 0.57, 0.56), 0.3)
	for f: Array in FITTINGS:
		var at := Vector3(f[0], H, f[1])
		var ax := _along_x(f[0], f[1])
		batten_tubes.append(OfficeKit.batten(zone, at, ax, zone.panel_mat if f[2] else dead))
		if not f[2]:
			continue
		var tubes := at + Vector3(0, -0.085, 0)
		var area := Geo.area_light(zone, tubes, Vector2(1.14, 0.08) if ax else Vector2(0.08, 1.14), LIGHT,
			0.8 * LightZone.AREA_GAIN, 6.5)
		area.light_volumetric_fog_energy = 0.8
		zone.add_light(area)
		var share := LightZone.GI_DIRECT if Atmosphere.gi_enabled else LightZone.NO_GI_DIRECT
		var gi := Geo.omni(zone, at + Vector3(0, -0.6, 0), LIGHT, 0.8 * share, 6.5)
		gi.light_indirect_energy = 1.0 / share
		gi.light_specular = 0.0
		gi.light_volumetric_fog_energy = 0.0
		zone.add_light(gi)
		var halo := Geo.omni(zone, tubes + Vector3(0, -0.04, 0), LIGHT, HALO_ENERGY, HALO_RANGE)
		halo.light_specular = 0.0
		halo.light_volumetric_fog_energy = HALO_FOG
		zone.add_light(halo)
	for p: Vector3 in [Vector3(-11.15 + HG, H - 0.3, -16.0), Vector3(-23.65 - HG, H - 0.3, -18.0), Vector3(-36.1 - HG, H - 0.3, -15.0)]:
		zone.add_hum(p, -24.0)
	zone.erratic = 0.0                   # (no flicker — user, 2026-12-01: "복도 불 깜박이는거 없애 거슬려"; was 0.12)
	zone.night_dim = 0.85
	var fm := FogMaterial.new()
	fm.density = HAZE
	fm.albedo = Color(0.48, 0.56, 0.52)
	fm.edge_fade = 0.1
	for r: Rect2 in HALLS.values():
		var fog := FogVolume.new()
		fog.size = Vector3(r.size.x, H, r.size.y)
		fog.material = fm
		add_child(fog)
		fog.position = Vector3(r.get_center().x, H * 0.5, r.get_center().y)


## Whether a fitting at (x, z) runs along X: the way of the corridor it hangs in (at a corner, the one it sits
## deeper in).
static func _along_x(x: float, z: float) -> bool:
	var best := -1.0
	var ax := true
	for r: Rect2 in HALLS.values():
		if not r.has_point(Vector2(x, z)):
			continue
		var long_x := r.size.x > r.size.y
		var d := minf(x - r.position.x, r.end.x - x) if long_x else minf(z - r.position.y, r.end.y - z)
		if d > best:
			best = d
			ax = long_x
	return ax


## Air grilles in the ceiling between the lights, wet patches on the floor. (No clock, floor sign, bin, framed
## pictures, fire hose cabinet or chairs out here any more — user: "원통형 쓰레기통 다 삭제", "시계랑 ㅇㅇ층
## 이렇게 표시되어 있는 간판도 삭제해줘", "소화전이랑 액자도 삭제해줘", "복도에 의자 삭제해주고".)
func _build_details() -> void:
	for g: Array in [[-11.15 + HG, -17.9, 0.0], [-17.4, -11.75 + HG, PI / 2], [-23.65 - HG, -18.0, 0.0], [-23.65 - HG, -22.4, 0.0],
			[-30.3, -24.75 + HG, PI / 2], [-36.1 - HG, -18.5, 0.0], [-36.1 - HG, -10.3, 0.0], [-29.6, -19.4 + HG, PI / 2]]:
		OfficeKit.vent_grille(self, Vector3(g[0], H - 0.006, g[1]), g[2], Vector2(0.3, 0.9), PI / 2)
	# (no wet patches on the floor any more — user: "물 웅덩이 빼줘"; and no 비상구 EXIT lightbox over B2's dead end —
	# user, 2026-12-08: "여기 비상구 표지판 없애고")


func _build_reverb() -> void:
	var a := Area3D.new()
	a.name = "Reverb_servicehall"
	a.collision_layer = Geo.LAYER_AUDIO
	a.collision_mask = 0
	a.monitoring = false
	a.reverb_bus_enabled = true
	a.reverb_bus_name = "RevMid"
	a.reverb_bus_amount = 0.32
	a.reverb_bus_uniformity = 0.4
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(27.8 + GROW * 2.0, H, 24.0)
	cs.shape = box
	a.add_child(cs)
	add_child(a)
	a.position = Vector3(-23.6, H * 0.5, -17.8)
