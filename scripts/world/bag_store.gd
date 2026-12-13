class_name BagStore
extends Node3D
## 수하물 보관실 — the baggage storage room behind the B1 hall's west wall (built by BaggageHall in its own space, so its
## coordinates are the hall's). In from the hall by a steel door at z DOOR_Z; it has no other way out (2026-12-12: the
## staff door, its reader, the 관리 통로 beyond it and the C-13 locker are gone — user: "c-13같은거 없어 공항에", and the
## new B1 flow leaves by a vent in the control room). Along the north wall the coin-locker banks (twelve each, no
## plates), a gap where one more stood; three rows of luggage racks fill the middle (aisles along x between them), the
## counter with the 보관실 관리 단말기 by the way in, the previous worker's desk in the far (south-west) corner under a desk
## lamp, loose unclaimed bags and a heap of them along the south wall. Its own lights (sealed: nothing from the hall
## lights it, Geo.seal) — a few battens, one dead, one flickering.
##
## For the story (BaggageStory) it keeps: the hall door (an OfficeKit.steel_door dictionary), the terminal, the log and
## the camera on the desk, the heap where the luggage figure (Ntt) first lies, the bags that creep, the locker that
## moves, a nav grid over the floor (AStarGrid2D, `grid`) and the spots the old camera's photos were taken from.

const RX0 := -26.0               # the room inside (hall coordinates): x RX0..RX1, z RZ0..RZ1 (2026-12-12: 12 m east with
                                 # the hall's west wall, which came in to x -14 when the empty west strip was cut away)
const RX1 := BaggageHall.X0 - BaggageHall.WALL_T   # (the hall's west wall's outer face)
const RZ0 := -15.6
const RZ1 := -1.2
const RH := 3.4
const T := 0.25                  # its own walls
const DOOR_Z := -12.0            # the way in from the hall (in the hall's west wall)
const LOCKER_D := 0.55
const LOCKER_FRONT := RZ0 + LOCKER_D
const BANKS := [["A", -24.9], ["B", -23.4], ["C", -21.9], ["D", -19.7]]   # each 3 x 4 compartments, 1.2 m wide
const GAP_X := -20.875           # between banks C and D: where one more locker stood (a paler patch on the wall)
const RACK_Z := [-10.6, -7.8, -5.0]                 # the luggage racks' middles (rows along x)
const RACK_X := Vector2(-24.6, -17.6)
const RACK_D := 0.9
const COUNTER := Rect2(-15.4, -10.4, 0.7, 3.0)      # the counter by the way in (x, z, depth, length)
const DESK_AT := Vector3(-24.9, 0, -1.6)            # the previous worker's desk (its middle, back to the south wall)
const HEAP_AT := Vector3(-19.2, 0, -2.5)            # the heap of bags along the south wall (the figure lies in it)
const CELL := 0.4                                   # the nav grid's cells
const LAMP := Color(0.86, 0.93, 1.0)

var h: BaggageHall
var _m: Dictionary
var hall_door: Dictionary
var terminal_use: Interactable
var terminal_screen: Label3D
var log_use: Interactable
var log_mesh: Node3D
var camera_use: Interactable
var camera_mesh: Node3D
var creep_bags: Array = []              # {node, steps: Array[Vector3], at: int}
var moving_locker: Node3D
var moving_spots: Array = []             # [Transform3D, Transform3D]
var grid: AStarGrid2D
var blocks: Array[Rect2] = []            # the floor taken by what stands on it (x, z), for the nav grid
var lights: Array[Light3D] = []
var flicker: OmniLight3D
var flicker_tube: MeshInstance3D
var _batches := {}
var _ubox: BoxMesh
var _rng := RandomNumberGenerator.new()
var _t := 0.0


static func build(hall: BaggageHall) -> BagStore:
	var s := BagStore.new()
	s.name = "BagStore"
	hall.add_child(s)
	s.h = hall
	s._m = hall._m
	s._build()
	return s


## The room in hall coordinates.
static func contains_local(q: Vector3) -> bool:
	if q.y < -1.0 or q.y > RH + 1.0:
		return false
	return q.x > RX0 - 0.05 and q.x < RX1 + 0.05 and q.z > RZ0 - 0.05 and q.z < RZ1 + 0.05


static func in_room(q: Vector3) -> bool:
	return q.x > RX0 and q.x < RX1 and q.z > RZ0 and q.z < RZ1 and q.y > -1.0 and q.y < RH + 1.0



func _build() -> void:
	_rng.seed = 20261204
	_ubox = BoxMesh.new()
	_shell()
	_lockers()
	_gap()
	_racks()
	_counter()
	_desk()
	_south_band()
	_lights()
	_flush()
	_nav()
	Geo.seal(self)
	# the hall's door into it is the hall's (its dressed face to the hall): sealed too, it would go dark from the hall
	for n in (hall_door.root as Node).find_children("*", "VisualInstance3D", true, false):
		(n as VisualInstance3D).layers = 1 | Geo.VIS_SEALED


# --------------------------------------------------------------------------------------------
# batching (like the hall's: unit boxes per material in a MultiMesh each)
func _box(mat: Material, c: Vector3, s: Vector3, b := Basis.IDENTITY) -> void:
	_add(_ubox, mat, Transform3D(b * Basis.from_scale(s), c))


func _add(mesh: Mesh, mat: Material, xf: Transform3D) -> void:
	var key := "%d:%d" % [mesh.get_instance_id(), mat.get_instance_id() if mat else 0]
	if not _batches.has(key):
		_batches[key] = {"mesh": mesh, "mat": mat, "xf": []}
	(_batches[key].xf as Array).append(xf)


func _flush() -> void:
	for k in _batches:
		var b: Dictionary = _batches[k]
		# unit boxes become real-size rounded boxes merged per material (Geo.merge_boxes); cylinders stay a MultiMesh
		var mi: GeometryInstance3D = Geo.merge_boxes(self, b.mat, b.xf) if b.mesh == _ubox and Geo.bevel_on else OfficeKit._multi(self, b.mesh, b.mat, b.xf)
		if mi == null:
			continue
		if b.mat == null:
			mi.material_override = null
	_batches.clear()


func _solid(mat: Material, c: Vector3, s: Vector3, yaw := 0.0) -> void:
	_box(mat, c, s, Basis(Vector3.UP, yaw))
	Geo.blocker(self, c, s, yaw)


func _block(x0: float, z0: float, x1: float, z1: float) -> void:
	blocks.append(Rect2(minf(x0, x1), minf(z0, z1), absf(x1 - x0), absf(z1 - z0)))


# --------------------------------------------------------------------------------------------
# the shell: floor, ceiling, walls (the hall's west wall is the east one: its doorway is cut by BaggageHall), the doors
func _shell() -> void:
	var cx := (RX0 + RX1) * 0.5
	var cz := (RZ0 + RZ1) * 0.5
	var w := RX1 - RX0
	var d := RZ1 - RZ0
	var floor_m := Mats.shader_mat("res://shaders/bhs_floor.gdshader", {
		"albedo_tex": load("res://assets/textures/level/floor_corridor_concrete.png"), "origin": BaggageHall.ORIGIN + Vector3(7.0, 0, 3.0), "shine": 0.0})
	Geo.box(self, Vector3(cx - T * 0.5, -0.15, cz), Vector3(w + T, 0.3, d + 2 * T), floor_m)
	# (the ceiling's edges stop halfway into the walls, not flush with their outer faces)
	var c0 := RX0 - T * 0.5
	var c1 := RX1 + BaggageHall.WALL_T * 0.5
	Geo.box(self, Vector3((c0 + c1) * 0.5, RH + 0.15, cz), Vector3(c1 - c0, 0.3, d + T), _m.ceiling, false)
	var wall_m := Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.5, 0.52, 0.48),
		"dark": Color(0.22, 0.27, 0.25), "panel_w": 0.4, "panel_h": 0.2, "joint": 0.004, "tie": 0.0, "roughness": 0.85,
		"base_height": BaggageHall.ORIGIN.y, "use_detail": true,
		"detail_tex": load("res://assets/textures/level/wall_office_plaster.png"), "detail_size": Vector2(2.4, 4.0)})
	var y := (RH + 0.02) * 0.5
	Geo.box(self, Vector3(cx - T * 0.5, y, RZ0 - T * 0.5), Vector3(w + T, RH + 0.02, T), wall_m)
	Geo.box(self, Vector3(cx - T * 0.5, y, RZ1 + T * 0.5), Vector3(w + T, RH + 0.02, T), wall_m)
	# the west wall: plain (no way out but the way in)
	Geo.box(self, Vector3(RX0 - T * 0.5, y, (RZ0 + RZ1) * 0.5), Vector3(T, RH + 0.02, d), wall_m)
	# a lining on the hall wall's back (the room's paint), the doorway through it
	Geo.wall(self, Vector2(RX1 - 0.015, RZ0), Vector2(RX1 - 0.015, RZ1), RH + 0.02, wall_m, 0.03,
		[[DOOR_Z - RZ0 - 0.475, DOOR_Z - RZ0 + 0.475, 2.13]])
	# a dark painted band along the walls' foot
	var band := Mats.std(Color(0.16, 0.19, 0.18), 0.7)
	_box(band, Vector3(cx, 0.06, RZ0 + 0.006), Vector3(w, 0.12, 0.012))
	_box(band, Vector3(cx, 0.06, RZ1 - 0.006), Vector3(w, 0.12, 0.012))
	# the door in from the hall (dressed face to the hall, swings into the room)
	hall_door = OfficeKit.steel_door(self, Vector3(BaggageHall.X0 - BaggageHall.WALL_T * 0.5, 0, DOOR_Z), 0.0, BaggageHall.WALL_T, 1.0)
	# by default (a free walk) it opens and shuts
	hall_door["open"] = false
	(hall_door.use as Interactable).callback = func(): ArchiveRoom.set_open(hall_door, not hall_door.open)
	# a plate over it
	_plate("수하물 보관실 · BAGGAGE STORAGE", Vector3(BaggageHall.X0 + 0.003, 2.55, DOOR_Z), PI / 2, 0.0026,
		_m.plate_dark, Color(0.92, 0.93, 0.9), "sign")
	_plate("보관실 내 촬영 금지", Vector3(RX1 - 0.034, 1.7, DOOR_Z - 1.4), -PI / 2, 0.0018, _m.plate_white, Color(0.1, 0.1, 0.1))
	# conduit and a pipe along the ceiling
	_rod(_m.galv, Vector3(RX1 - 0.3, RH - 0.25, RZ0 + 0.2), Vector3(RX0 + 0.2, RH - 0.25, RZ0 + 0.2), 0.03)
	_rod(_m.pipe, Vector3(RX1 - 0.1, RH - 0.45, RZ1 - 0.4), Vector3(RX0 + 0.1, RH - 0.45, RZ1 - 0.4), 0.06)
	for x in [-24.0, -21.0, -18.0, -15.5]:
		_box(_m.steel_dark, Vector3(x, RH - 0.32, RZ1 - 0.4), Vector3(0.05, 0.14, 0.16))


func _plate(text: String, at: Vector3, yaw: float, px: float, plate: Material, ink: Color, style := "print") -> void:
	var bs := Basis(Vector3.UP, yaw)
	var n := bs * Vector3(0, 0, 1)
	var l := Geo.label(self, text, at + n * 0.0015, yaw, 64, ink, px, false, style)
	var sz := l.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 64) * px
	var w := sz.x + maxf(0.14, sz.y * 1.2)
	var ht := sz.y * 1.6 + 0.04
	var mg := Geo.label_margin(w, ht)
	Geo.fit(l, w - mg * 2.0 - 0.004, ht - mg * 2.0 - 0.004)
	Geo.box(self, at - n * 0.015, Vector3(w, ht, 0.03), plate, false, yaw)


func _rod(mat: Material, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	var ln := d.length()
	if ln < 0.001:
		return
	var y := d / ln
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	_add(_cyl_mesh(), mat, Transform3D(Basis(x * r * 2.0, y * ln, z * r * 2.0), (a + b) * 0.5))


var _cyl: CylinderMesh
func _cyl_mesh() -> CylinderMesh:
	if _cyl == null:
		_cyl = CylinderMesh.new()
		_cyl.top_radius = 0.5
		_cyl.bottom_radius = 0.5
		_cyl.height = 1.0
		_cyl.radial_segments = 10
		_cyl.rings = 1
	return _cyl


# --------------------------------------------------------------------------------------------
# the coin-locker banks on the north wall: A–D, three columns of four (01–12 left to right, top down, in the records
# only: no plate on a bank or a door — user, 2026-12-11 and 2026-12-12: "사물함이나 칸이나 번호마다 영어랑 숫자로 분리해놓은
# 표지판 다 지워줘")
func _lockers() -> void:
	var body := Mats.weathered_steel(Color(0.52, 0.56, 0.55))
	var door := Mats.weathered_steel(Color(0.6, 0.64, 0.62))
	var dark := Mats.std(Color(0.05, 0.05, 0.055), 0.8)
	var key_m := Mats.std(Color(0.7, 0.68, 0.6), 0.35, 0.7)
	for bank: Array in BANKS:
		var bx: float = bank[1]
		var w := 1.2
		var ht := 2.04
		_solid(body, Vector3(bx, ht * 0.5, RZ0 + LOCKER_D * 0.5), Vector3(w, ht, LOCKER_D))
		_block(bx - w * 0.5, RZ0, bx + w * 0.5, LOCKER_FRONT)
		_box(dark, Vector3(bx, 0.06, LOCKER_FRONT + 0.004), Vector3(w, 0.12, 0.01))          # the plinth
		_box(body, Vector3(bx, ht + 0.03, RZ0 + LOCKER_D * 0.5 + 0.02), Vector3(w + 0.03, 0.06, LOCKER_D + 0.04))
		for row in 4:
			for col in 3:
				var c := Vector3(bx - w * 0.5 + 0.2 + col * 0.4, 0.12 + (3 - row) * 0.47 + 0.235, LOCKER_FRONT)
				_box(door, c + Vector3(0, 0, 0.008), Vector3(0.385, 0.455, 0.016))
				_box(dark, c + Vector3(0, 0, 0.001), Vector3(0.4, 0.47, 0.004))
				_box(key_m, c + Vector3(0.13, -0.02, 0.02), Vector3(0.05, 0.08, 0.014))        # the key lock
				_box(dark, c + Vector3(0.13, -0.02, 0.028), Vector3(0.012, 0.03, 0.004))
				for k in 4:
					_box(dark, c + Vector3(-0.08, 0.12 - k * 0.025, 0.0175), Vector3(0.14, 0.008, 0.002))  # vents


## The gap between banks C and D where one more locker stood: a paler patch on the wall, four dents in the floor.
func _gap() -> void:
	var pale := Mats.std(Color(0.6, 0.62, 0.58), 0.9)
	_box(pale, Vector3(GAP_X, 1.04, RZ0 + 0.004), Vector3(0.52, 2.0, 0.006))
	var dent := Mats.std(Color(0.12, 0.12, 0.11), 0.8)
	for c in [Vector2(-0.22, 0.08), Vector2(0.22, 0.08), Vector2(-0.22, 0.47), Vector2(0.22, 0.47)]:
		_box(dent, Vector3(GAP_X + c.x, 0.001, RZ0 + c.y), Vector3(0.05, 0.002, 0.05))


# --------------------------------------------------------------------------------------------
# luggage racks: grey steel uprights, three levels of boards, bags on every level and under it
func _racks() -> void:
	var up := Mats.weathered_steel(Color(0.36, 0.4, 0.42))
	var beam := Mats.weathered_steel(Color(0.68, 0.42, 0.12))
	var board := Mats.std(Color(0.4, 0.37, 0.32), 0.85)
	var x0: float = RACK_X.x
	var x1: float = RACK_X.y
	for z: float in RACK_Z:
		var half := RACK_D * 0.5
		var n := 5
		for i in n:
			var x := x0 + (x1 - x0) * i / float(n - 1)
			for s in [-1.0, 1.0]:
				_box(up, Vector3(x, 1.06, z + s * (half - 0.03)), Vector3(0.07, 2.12, 0.06))
		for y in [0.12, 0.86, 1.6]:
			_box(board, Vector3((x0 + x1) * 0.5, y, z), Vector3(x1 - x0, 0.03, RACK_D - 0.04))
			for s in [-1.0, 1.0]:
				_box(beam, Vector3((x0 + x1) * 0.5, y - 0.05, z + s * (half - 0.03)), Vector3(x1 - x0, 0.09, 0.05))
		_box(beam, Vector3((x0 + x1) * 0.5, 2.1, z), Vector3(x1 - x0, 0.05, 0.05))
		Geo.blocker(self, Vector3((x0 + x1) * 0.5, 1.06, z), Vector3(x1 - x0 + 0.07, 2.12, RACK_D))
		_block(x0 - 0.05, z - half, x1 + 0.05, z + half)
		# bags on the levels
		for y in [0.135, 0.875, 1.615]:
			var x := x0 + 0.12
			while x < x1 - 0.4:
				var kind := _rng.randf()
				if kind < 0.12:
					x += _rng.randf_range(0.3, 0.7)        # a gap
					continue
				var wdt := _bag_on(Vector3(x, y, z), y > 1.5)
				x += wdt + _rng.randf_range(0.03, 0.12)


## One bag on a rack board at `at` (its left edge x, the board's top y, the rack's middle z); returns the width it took.
func _bag_on(at: Vector3, top: bool) -> float:
	var kind := _rng.randf()
	if kind < 0.55:
		# a hard case lying on its back, length across the rack (it shows its end both sides)
		var sz := Vector3(_rng.randf_range(0.32, 0.5), _rng.randf_range(0.22, 0.32), _rng.randf_range(0.6, 0.78))
		if top:
			sz.y = minf(sz.y, 0.28)
		var mat := _case_mat()
		var b := Basis(Vector3.UP, _rng.randf_range(-0.12, 0.12))
		_add(_bag_mesh(mat, _rng.randf() < 0.4), null, Transform3D(b * Basis.from_scale(sz / BhsLine.BAG), Vector3(at.x + sz.x * 0.5, at.y, at.z)))
		if _rng.randf() < 0.45:
			_tag(Vector3(at.x + sz.x * 0.5, at.y + sz.y * 0.5, at.z + sz.z * 0.5 * (1 if _rng.randf() < 0.5 else -1)))
		return sz.x
	elif kind < 0.8:
		# a soft duffel: a squashed capsule along the rack
		var ln := _rng.randf_range(0.5, 0.8)
		var r := _rng.randf_range(0.14, 0.19)
		var mat := _soft_mat()
		_add(_caps_mesh(), mat, Transform3D(Basis(Vector3(0, 0, 1), PI / 2) * Basis.from_scale(Vector3(r * 2.0, ln, r * 1.6)),
			Vector3(at.x + ln * 0.5, at.y + r * 0.8, at.z + _rng.randf_range(-0.15, 0.15))))
		return ln
	else:
		# a backpack standing up
		var sz := Vector3(_rng.randf_range(0.28, 0.36), _rng.randf_range(0.4, 0.5), _rng.randf_range(0.18, 0.24))
		if top:
			sz.y = 0.36
		var mat := _soft_mat()
		_box(mat, Vector3(at.x + sz.x * 0.5, at.y + sz.y * 0.5, at.z), sz, Basis(Vector3.UP, _rng.randf_range(-0.3, 0.3)))
		_box(mat, Vector3(at.x + sz.x * 0.5, at.y + sz.y * 0.3, at.z + sz.z * 0.5 + 0.04), Vector3(sz.x * 0.8, sz.y * 0.4, 0.08))
		return sz.x


func _case_mat() -> Material:
	var keys := ["case_red", "case_red2", "case_silver", "case_dark", "case_navy", "case_green", "case_grey", "case_blue",
		"case_purple", "case_orange", "case_dark", "case_grey", "case_navy"]
	return _m[keys[_rng.randi() % keys.size()]]


var _soft: Array[Material] = []
func _soft_mat() -> Material:
	if _soft.is_empty():
		for c in [Color(0.07, 0.07, 0.08), Color(0.12, 0.15, 0.2), Color(0.25, 0.2, 0.14), Color(0.2, 0.08, 0.07),
				Color(0.14, 0.17, 0.12), Color(0.32, 0.3, 0.27)]:
			_soft.append(Mats.std(c, 0.92))
	return _soft[_rng.randi() % _soft.size()]


var _bag_meshes := {}
## The hall's suitcase mesh with its shell in `mat` and the black trim (as surface materials, so one MultiMesh per
## colour draws both).
func _bag_mesh(mat: Material, ribbed: bool) -> ArrayMesh:
	var key := "%d:%s" % [mat.get_instance_id(), ribbed]
	if _bag_meshes.has(key):
		return _bag_meshes[key]
	var m := BhsLine.bag_mesh(ribbed).duplicate() as ArrayMesh
	m.surface_set_material(0, mat)
	m.surface_set_material(1, _m.black)
	_bag_meshes[key] = m
	return m


var _caps: CapsuleMesh
func _caps_mesh() -> CapsuleMesh:
	if _caps == null:
		_caps = CapsuleMesh.new()
		_caps.radius = 0.5
		_caps.height = 1.0
		_caps.radial_segments = 10
		_caps.rings = 3
	return _caps


## A paper tag hanging off a bag (a short string, the tag turned a little).
func _tag(at: Vector3) -> void:
	var b := Basis(Vector3.UP, _rng.randf_range(0, TAU)) * Basis(Vector3.RIGHT, _rng.randf_range(-0.2, 0.2))
	_box(_m.paper, at + Vector3(0, -0.06, 0), Vector3(0.05, 0.1, 0.002), b)
	_box(_m.black, at + Vector3(0, -0.005, 0), Vector3(0.002, 0.03, 0.002), b)


# --------------------------------------------------------------------------------------------
# the counter by the way in and the 보관실 관리 단말기 on it
func _counter() -> void:
	var r := COUNTER
	var top := Mats.std(Color(0.55, 0.53, 0.48), 0.5)
	var body := Mats.weathered_steel(Color(0.45, 0.47, 0.46))
	var cx := r.position.x + r.size.x * 0.5
	var cz := r.position.y + r.size.y * 0.5
	_solid(body, Vector3(cx, 0.5, cz), Vector3(r.size.x - 0.04, 1.0, r.size.y))
	_box(top, Vector3(cx, 1.02, cz), Vector3(r.size.x + 0.06, 0.04, r.size.y + 0.04))
	_block(r.position.x, r.position.y, r.end.x, r.end.y)
	# the terminal: a beige box with a green screen, a keyboard, at its north end, facing the room (-X)
	var tr := Node3D.new()
	add_child(tr)
	tr.position = Vector3(cx - 0.05, 1.04, r.position.y + 0.55)
	tr.rotation.y = -PI / 2
	var beige := Mats.get_mat("plastic_aged")
	Geo.box(tr, Vector3(0, 0.2, -0.05), Vector3(0.38, 0.34, 0.34), beige, false)
	Geo.box(tr, Vector3(0, 0.22, 0.125), Vector3(0.3, 0.22, 0.012), Mats.std(Color(0.03, 0.05, 0.03), 0.3), false)
	var glow := Mats.emissive(Color(0.25, 0.85, 0.35), 0.5, Color(0.02, 0.06, 0.03))
	Geo.box(tr, Vector3(0, 0.22, 0.132), Vector3(0.27, 0.19, 0.002), glow, false)
	terminal_screen = Geo.label(tr, "보관실 관리 단말기\nSTORAGE MGMT v2.1\n\n> 조회 대기_", Vector3(-0.12, 0.22, 0.1345), 0.0, 32,
		Color(0.55, 1.0, 0.6), 0.0012, false, "sign")
	terminal_screen.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	Geo.fit(terminal_screen, 0.24, 0.16)
	Geo.box(tr, Vector3(0, 0.015, 0.27), Vector3(0.4, 0.03, 0.15), beige, false)
	for k in 3:
		Geo.box(tr, Vector3(0, 0.032, 0.235 + k * 0.035), Vector3(0.36, 0.006, 0.025), Mats.std(Color(0.55, 0.52, 0.45), 0.6), false)
	terminal_use = Interactable.create(tr, Vector3(0, 0.22, 0.2), Vector3(0.42, 0.42, 0.3), "보관 기록 조회", Callable())
	terminal_use.press_sound = "ui_click"
	# a tag printer, a roll of tags, a tray, a phone
	_box(Mats.std(Color(0.2, 0.2, 0.22), 0.5), Vector3(cx, 1.12, r.position.y + 1.4), Vector3(0.25, 0.16, 0.3))
	_box(_m.paper, Vector3(cx - 0.02, 1.21, r.position.y + 1.4), Vector3(0.2, 0.012, 0.12))
	_box(_m.paper, Vector3(cx + 0.05, 1.06, r.position.y + 2.1), Vector3(0.24, 0.05, 0.32))
	_box(Mats.std(Color(0.12, 0.12, 0.12), 0.5), Vector3(cx + 0.1, 1.08, r.position.y + 2.6), Vector3(0.2, 0.08, 0.22))
	# a roll cage of claimed bags behind it, against the wall
	for k in 3:
		var p := Vector3(-14.95, 0, -6.2 + k * 0.95)
		_add(_bag_mesh(_case_mat(), _rng.randf() < 0.5), null, Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(0.44, 0.26, 0.68) / BhsLine.BAG), p + Vector3(0, 0.34, 0.13)))
		Geo.blocker(self, p + Vector3(0, 0.36, 0), Vector3(0.5, 0.72, 0.3))
		_block(p.x - 0.25, p.z - 0.15, p.x + 0.25, p.z + 0.15)


# --------------------------------------------------------------------------------------------
# the previous worker's desk in the far corner: the log on a clipboard, the camera, a desk lamp
func _desk() -> void:
	OfficeKit.desk(self, DESK_AT, PI, Vector3(1.4, OfficeKit.DESK_H, 0.7), 1.0, false, "steel")
	Geo.blocker(self, DESK_AT + Vector3(0, 0.38, 0), Vector3(1.4, 0.76, 0.7))
	_block(DESK_AT.x - 0.7, DESK_AT.z - 0.35, DESK_AT.x + 0.7, DESK_AT.z + 0.35)
	OfficeKit.steel_chair(self, DESK_AT + Vector3(0.15, 0, -0.75), PI + 0.4, Color(0.18, 0.2, 0.22))
	var top := DESK_AT.y + OfficeKit.DESK_H
	OfficeKit.desk_lamp(self, DESK_AT + Vector3(0.52, top, 0.15), PI + 0.6)
	# the log: a clipboard with sheets, a pen
	log_mesh = Node3D.new()
	add_child(log_mesh)
	log_mesh.position = DESK_AT + Vector3(-0.25, top, -0.05)
	log_mesh.rotation.y = 0.18
	Geo.box(log_mesh, Vector3(0, 0.004, 0), Vector3(0.23, 0.008, 0.32), Mats.std(Color(0.42, 0.3, 0.18), 0.6), false)
	Geo.box(log_mesh, Vector3(0, 0.01, 0.01), Vector3(0.21, 0.004, 0.28), _m.paper, false)
	Geo.box(log_mesh, Vector3(0, 0.016, -0.14), Vector3(0.09, 0.012, 0.03), Mats.std(Color(0.7, 0.7, 0.68), 0.3, 0.8), false)
	for k in 9:
		Geo.box(log_mesh, Vector3(-0.01 + (k % 2) * 0.01, 0.0125, -0.1 + k * 0.026), Vector3(0.16 - (k % 3) * 0.03, 0.001, 0.004),
			Mats.std(Color(0.15, 0.17, 0.35), 0.6), false)
	Geo.box(log_mesh, Vector3(0.13, 0.014, 0.05), Vector3(0.008, 0.008, 0.14), Mats.std(Color(0.1, 0.1, 0.12), 0.4), false)
	log_use = Interactable.create(log_mesh, Vector3(0, 0.05, 0), Vector3(0.3, 0.12, 0.36), "근무 일지 읽기", Callable())
	log_use.press_sound = ""
	# the camera: a compact film camera, black with a silver top, its strap
	camera_mesh = Node3D.new()
	add_child(camera_mesh)
	camera_mesh.position = DESK_AT + Vector3(0.12, top, 0.1)
	camera_mesh.rotation.y = -0.5
	var black := Mats.std(Color(0.05, 0.05, 0.055), 0.45)
	Geo.box(camera_mesh, Vector3(0, 0.035, 0), Vector3(0.12, 0.07, 0.045), black, false)
	Geo.box(camera_mesh, Vector3(0, 0.065, 0), Vector3(0.12, 0.012, 0.045), Mats.std(Color(0.6, 0.6, 0.58), 0.3, 0.8), false)
	var lens := Geo.cyl(camera_mesh, Vector3(0.015, 0.035, -0.035), 0.022, 0.03, black)
	lens.rotation.x = PI / 2
	Geo.box(camera_mesh, Vector3(-0.035, 0.05, -0.0235), Vector3(0.025, 0.015, 0.002), Mats.std(Color(0.8, 0.85, 0.9), 0.1, 0.3), false)
	Geo.box(camera_mesh, Vector3(0.1, 0.004, 0.02), Vector3(0.12, 0.006, 0.014), Mats.std(Color(0.12, 0.08, 0.06), 0.8), false)
	camera_use = Interactable.create(camera_mesh, Vector3(0, 0.05, 0), Vector3(0.22, 0.12, 0.2), "카메라 챙기기", Callable())
	camera_use.press_sound = ""
	# papers, a mug, a box of tags under the desk
	OfficeKit.dress(self, DESK_AT, PI, Vector2(1.4, 0.7), [["mug", 0.45, -0.2]], 41)
	_box(_m.carton, DESK_AT + Vector3(-0.45, 0.17, -0.05), Vector3(0.4, 0.34, 0.32))
	# a cork board over it: a few notes and a torn tag
	var board := Mats.get_mat("cork_board")
	Geo.box(self, DESK_AT + Vector3(0, 1.55, 0.36 - 0.01), Vector3(1.0, 0.65, 0.02), board, false)
	for k in 5:
		var p := DESK_AT + Vector3(-0.35 + k * 0.17, 1.55 + (0.12 if k % 2 == 0 else -0.1), 0.335)
		_box(_m.paper, p, Vector3(0.12, 0.15, 0.002), Basis(Vector3.BACK, _rng.randf_range(-0.12, 0.12)))


# --------------------------------------------------------------------------------------------
# along the south wall: loose unclaimed bags, the heap (where the figure lies), the old locker that moves
func _south_band() -> void:
	# the heap: cases and bags piled in a mound against the wall (the figure lies in it until it gets up)
	for k in 14:
		var a := _rng.randf_range(0, TAU)
		var r := _rng.randf_range(0.0, 0.75)
		var p := HEAP_AT + Vector3(cos(a) * r * 1.3, 0, sin(a) * r * 0.6 + 0.2)
		var lift := (0.75 - r) * 0.55
		var sz := Vector3(_rng.randf_range(0.34, 0.5), _rng.randf_range(0.22, 0.3), _rng.randf_range(0.55, 0.75))
		var b := Basis(Vector3.UP, _rng.randf_range(0, TAU)) * Basis(Vector3.RIGHT, _rng.randf_range(-0.5, 0.5))
		if _rng.randf() < 0.6:
			_add(_bag_mesh(_case_mat(), _rng.randf() < 0.4), null, Transform3D(b * Basis.from_scale(sz / BhsLine.BAG), p + Vector3(0, lift, 0)))
		else:
			_add(_caps_mesh(), _soft_mat(), Transform3D(b * Basis(Vector3(0, 0, 1), PI / 2) * Basis.from_scale(Vector3(0.36, 0.7, 0.3)),
				p + Vector3(0, lift + 0.15, 0)))
		if _rng.randf() < 0.5:
			_tag(p + Vector3(0, lift + 0.3, 0))
	Geo.blocker(self, HEAP_AT + Vector3(0, 0.35, 0.25), Vector3(2.0, 0.7, 1.0))
	_block(HEAP_AT.x - 1.0, HEAP_AT.z - 0.25, HEAP_AT.x + 1.0, RZ1)
	# loose bags along the wall
	for p: Vector3 in [Vector3(-22.6, 0, -1.7), Vector3(-21.9, 0, -1.6), Vector3(-16.9, 0, -1.65), Vector3(-17.6, 0, -1.6)]:
		var sz := Vector3(0.44, 0.68, 0.26)
		_add(_bag_mesh(_case_mat(), _rng.randf() < 0.4), null,
			Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.3, 0.3)) * Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(sz.x, sz.z, sz.y) / BhsLine.BAG), p + Vector3(0, 0.34, 0.13)))
		Geo.blocker(self, p + Vector3(0, 0.34, 0), Vector3(0.48, 0.68, 0.3))
		_block(p.x - 0.25, p.z - 0.2, p.x + 0.25, p.z + 0.2)
	# the bags that creep: two cases in the aisle between R2 and R3, each with the steps it may take toward the door
	for spec: Array in [[Vector3(-23.2, 0, -6.45), 0.4], [Vector3(-21.4, 0, -6.2), -0.3]]:
		var n := Node3D.new()
		add_child(n)
		n.position = spec[0]
		n.rotation.y = spec[1]
		var mi := MeshInstance3D.new()
		mi.mesh = _bag_mesh(_case_mat(), true)
		n.add_child(mi)
		mi.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(0.46, 0.27, 0.7) / BhsLine.BAG), Vector3(0, 0.35, 0.135))
		var steps: Array[Vector3] = []
		for k in 5:
			steps.append((spec[0] as Vector3) + Vector3(0.55 * (k + 1), 0, _rng.randf_range(-0.12, 0.12)))
		creep_bags.append({"node": n, "steps": steps, "at": -1})
	# the old locker that moves: a single grey column (E-01–E-04) by the south wall; its other spot out in the band
	moving_locker = Node3D.new()
	moving_locker.name = "MovingLocker"
	add_child(moving_locker)
	var body := Mats.weathered_steel(Color(0.45, 0.47, 0.46))
	var dark := Mats.std(Color(0.05, 0.05, 0.055), 0.8)
	Geo.box(moving_locker, Vector3(0, 0.95, 0), Vector3(0.45, 1.9, 0.5), body, false)
	for k in 4:
		Geo.box(moving_locker, Vector3(0, 0.14 + 0.235 + k * 0.44, 0.251), Vector3(0.42, 0.42, 0.004), dark, false)
		Geo.box(moving_locker, Vector3(0, 0.14 + 0.235 + k * 0.44, 0.255), Vector3(0.4, 0.4, 0.006), body, false)
	Geo.blocker(moving_locker, Vector3(0, 0.95, 0), Vector3(0.45, 1.9, 0.5))
	moving_spots = [Transform3D(Basis(Vector3.UP, PI), Vector3(-15.4, 0, RZ1 - 0.28)),
		Transform3D(Basis(Vector3.UP, PI + 0.55), Vector3(-16.3, 0, -3.3))]
	moving_locker.transform = moving_spots[0]


# --------------------------------------------------------------------------------------------
# its lights: battens on the ceiling (one dead, one flickering), the desk lamp, a faint fill
func _lights() -> void:
	var tube := Mats.emissive(LAMP, 2.4, Color(0.85, 0.88, 0.9))
	var dead := Mats.std(Color(0.45, 0.46, 0.45), 0.4)
	for spec: Array in [[Vector3(-22.2, 0, -13.35), "lit"], [Vector3(-17.4, 0, -13.35), "flicker"], [Vector3(-22.2, 0, -9.2), "dead"],
			[Vector3(-18.4, 0, -6.4), "lit"], [Vector3(-22.0, 0, -3.2), "lit"], [Vector3(-16.2, 0, -9.0), "lit"]]:
		var p: Vector3 = spec[0]
		var kind: String = spec[1]
		var at := Vector3(p.x, RH - 0.04, p.z)
		_box(_m.fit_body, at, Vector3(1.26, 0.07, 0.16))
		var tm := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.18, 0.03, 0.06)
		tm.mesh = bm
		tm.material_override = dead if kind == "dead" else tube
		add_child(tm)
		tm.position = at + Vector3(0, -0.05, 0)
		if kind == "dead":
			continue
		var l := Geo.omni(self, at + Vector3(0, -0.35, 0), LAMP, 1.0, 7.0, kind != "flicker")
		l.light_specular = 0.35
		l.light_volumetric_fog_energy = 0.3
		lights.append(l)
		if kind == "flicker":
			flicker = l
			flicker_tube = tm
			tm.material_override = tube.duplicate()
	var fill := Geo.omni(self, Vector3(-20.0, 2.6, -8.4), Color(0.7, 0.76, 0.8), 0.16, 13.0)
	fill.light_specular = 0.0
	fill.light_volumetric_fog_energy = 0.0
	lights.append(fill)
	# the desk lamp's warm pool
	var lamp := Geo.spot(self, DESK_AT + Vector3(0.4, 1.25, 0.1), to_global(DESK_AT + Vector3(-0.1, 0.7, -0.15)),
		Color(1.0, 0.82, 0.55), 2.2, 3.2, 52.0, true)
	lamp.light_volumetric_fog_energy = 0.3
	lights.append(lamp)
	var hum := Snd.make_loop("hum_light_loop", self, -30.0, 2.5, 10.0)
	hum.position = Vector3(-19.0, RH - 0.3, -9.0)
	BaggageHall._start(hum)
	Lift._reverb(self, Vector3((RX0 + RX1) * 0.5, RH * 0.5, (RZ0 + RZ1) * 0.5), Vector3(RX1 - RX0, RH, RZ1 - RZ0), "RevRoom", 0.6)


func _process(dt: float) -> void:
	_t += dt
	if flicker:
		var on := not (fmod(_t, 4.7) > 4.1 and fmod(_t * 13.0, 1.0) < 0.55) and not (fmod(_t, 9.3) > 8.95)
		flicker.light_energy = float(flicker.get_meta("base_energy", 1.0)) * (1.0 if on else 0.08)
		(flicker_tube.material_override as StandardMaterial3D).emission_energy_multiplier = 2.4 if on else 0.15


# --------------------------------------------------------------------------------------------
# the floor as a grid for whatever walks it (Ntt): cells taken by what stands on the floor are solid
func _nav() -> void:
	grid = AStarGrid2D.new()
	var nx := int(ceil((RX1 - RX0) / CELL))
	var nz := int(ceil((RZ1 - RZ0) / CELL))
	grid.region = Rect2i(0, 0, nx, nz)
	grid.cell_size = Vector2(CELL, CELL)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var pad := 0.28
	for i in nx:
		for k in nz:
			var p := point_of(Vector2i(i, k))
			if p.x < RX0 + pad or p.x > RX1 - pad or p.z < RZ0 + pad or p.z > RZ1 - pad:
				grid.set_point_solid(Vector2i(i, k), true)
				continue
			for b: Rect2 in blocks:
				if p.x > b.position.x - pad and p.x < b.end.x + pad and p.z > b.position.y - pad and p.z < b.end.y + pad:
					grid.set_point_solid(Vector2i(i, k), true)
					break


func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int((p.x - RX0) / CELL), 0, grid.region.size.x - 1), clampi(int((p.z - RZ0) / CELL), 0, grid.region.size.y - 1))


func point_of(c: Vector2i) -> Vector3:
	return Vector3(RX0 + (c.x + 0.5) * CELL, 0, RZ0 + (c.y + 0.5) * CELL)


## The free cell nearest `c` (itself if free).
func free_near(c: Vector2i) -> Vector2i:
	if not grid.is_point_solid(c):
		return c
	for r in range(1, 6):
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				var q := c + Vector2i(dx, dz)
				if grid.is_in_boundsv(q) and not grid.is_point_solid(q):
					return q
	return c


## A path over the floor from `a` to `b` (hall coordinates), as points (the first is a's cell).
func path(a: Vector3, b: Vector3) -> PackedVector3Array:
	var ca := free_near(cell_of(a))
	var cb := free_near(cell_of(b))
	var out := PackedVector3Array()
	for c: Vector2i in grid.get_id_path(ca, cb, true):
		out.append(point_of(c))
	return out


# --------------------------------------------------------------------------------------------
## The spots the previous worker's photos were taken from, with where the figure stood in each (hall coordinates):
## [eye, look at, figure at, figure facing, pose, stamp].
const PHOTOS := [
	[Vector3(-17.0, 1.5, -12.6), Vector3(-23.0, 1.2, -14.6), Vector3.INF, 0.0, "", "23:41"],
	[Vector3(-24.9, 1.45, -3.0), Vector3(-25.2, 1.0, -13.5), Vector3(-25.3, 0, -12.6), 0.0, "heap", "23:44"],
	[Vector3(-24.9, 1.45, -3.0), Vector3(-25.2, 1.0, -10.5), Vector3(-25.2, 0, -8.9), 0.0, "stand", "23:46"],
	[Vector3(-24.9, 1.45, -3.0), Vector3(-25.1, 1.35, -5.0), Vector3(-25.0, 0, -4.35), 0.0, "reach", "23:47"]]
