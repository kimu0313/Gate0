class_name ArchiveRoom
extends RefCounted
## The records room (자료실) behind the corridors' farthest door from the lift — the one at the north end of E, the dead
## end past the office's east wall (user, 2026-11-05: "복도에 문들 많잖아. 엘리베이터와 가장 멀리있는 문에 자료실을
## 만들어줘").
##
## Its look follows the user's two photos of 2026-12-11 ("4층 문서실 이런 느낌으로 바꿔줘. 책상이랑 의자도 놔주고"):
## a dark storage room of bare grey concrete, tall dark steel pallet racking down both sides of a wide middle aisle,
## cardboard cartons stacked on wooden pallets, a stained wet concrete floor, pipes and conduit under the slab, a grey
## steel double door with yellow warning triangles and a keypad at the aisle's far end, a work table with black cables
## in the aisle and open cartons on the floor (the first photo). Past the pallet racks, lighter steel shelving of
## archive boxes and file bundles in two more aisles. Rectangular surface panel lights, a few of them dead; a little
## haze.
##
## 2026-12-13 (user: "자료실 책장에 자료 꽂이들 입구에 들어올때 보이는 상자 에셋들로 다 바꿔주고, 책장별로 간격 똑같이 해줘"):
## every shelf holds the pallets' plain kraft shipping cartons (no file bundles, ledgers or archive boxes any more), and
## the shelving east of the pallet racks is five single runs evenly spaced, each aisle the same (the last against the
## east wall, where the work corner and a short run stood). The desk is now two of the user's photo desk facing each
## other, flush against the run beside them (see _desk_bay); the older desk below is gone.
##
## (Before:) The desk (user, the same day, with a photo of a vintage office corner: "4층 자료실 책상자리 이런 디자인으로 해줘",
## and with a photo of a records office: "구석탱이 말고 이렇게 자료선반들 사이에 자연스럽게 넣어줘"): not in a corner
## but in a bay among the shelving — the middle pair of runs stops short (CLEAR_FROM) and the desk stands in the
## clearing between the files either side, a wall of files behind it (_desk_bay). The desk is the photo's: worn brown
## wood with a pedestal of drawers on cup pulls (the bottom one left pulled out), a typewriter with a sheet in it, a
## Bakelite radio on a little drawer box, a wire tray of magazines, a tin, a mug on its saucer, pencils, an ashtray, a
## black lamp; a bentwood chair; behind it a screen of wood dado and cream board covered in pinned notices with papers
## hanging from a wire on bulldog clips (the photo's wall); a tall grey filing cabinet with a fan, a teapot and a tray
## on it; a round side table with a wire basket of papers; an open green box under the desk; a wooden crate. The
## guidelines lie in the desk's top drawer (guide_drawer; Shift1 puts them there — user: "지침서 책상 서랍에 넣어줘").
##
## Built by ServiceHall in its own space (local = the terminal's coordinates, like the corridors) north of E's end
## wall, where nothing else stands. Its door is the corridor's steel door there, which opens ([E] 문 열기 / 문 닫기)
## into the room; everything inside is on Geo.VIS_SEALED with its own lights (the corridors' lights do not reach in,
## and its lights do not leak out; nothing here casts shadows but its own aisle lights). Every world-space shader here
## is measured from ServiceHall.ORIGIN (their hashes show blocks that far from the world's origin, see _far_space).
## The file bundles' faces are crops of the earlier archive photo (tools/make_archive_tex.gd: archive_bundles.png).

const ROOM := Rect2(-12.25, -35.4, 11.25, 13.7)    # x, z: from E's end wall (z -21.7) north
const HT := 3.3                                     # its ceiling (the slab; pipes under it)
const DOOR_X := -11.15                              # the door, in E's end wall (ServiceHall builds it)
const DOOR_Z := -21.6
const BAY := 1.0                                    # a shelf run's bay
const DEPTH := 0.42                                 # a shelf run's depth (light boltless steel)
const BAYS := 10
const ROW_Z := -23.1                                # where the runs start (a cross aisle by the door before them)
const LEVELS := [0.1, 0.44, 0.78, 1.12, 1.46, 1.8, 2.14]
const TOP := 2.42                                   # a shelf run's top board (cartons on it, up toward the slab)
## Pallet racking (the first photo): frames every PBAY, two pallets to a level, the floor and two beam levels.
const PDEPTH := 0.9
const PBAY := 2.5
const PLEVELS := [0.0, 1.18, 2.3]                   # where the pallets stand: the floor, then the beams' tops
const PTOP := 2.95                                  # the frames' tops
## The runs, west to east: [front x, facing (+1: the front toward +X), kind]. The wide middle aisle between the two
## pallet racks (the first photo's view from the door), then three aisles of shelving.
## The shelf runs east of the pallets are single and evenly spaced (user: "책장별로 간격 똑같이 해줘"): run 2 backs onto
## the pallet rack, then every SHELF_PITCH another, the last against the east wall — each aisle SHELF_AISLE wide.
const RUNS := [[-11.35, 1.0, "pallet"], [-8.75, -1.0, "pallet"], [-7.41, 1.0, "shelf"], [-6.2275, -1.0, "shelf"],
	[-4.625, -1.0, "shelf"], [-3.0225, -1.0, "shelf"], [-1.42, -1.0, "shelf"]]
const SHELF_AISLE := 1.1825
## Where you walk down them: the middle aisle (west of the work table in it), then the two between the shelving.
const AISLES := [-10.2, -6.81875, -5.21625, -3.61375, -2.01125]
const FAR_DOOR_X := -10.05                          # the steel double door at the middle aisle's far end (north wall)
## The desks' bay: runs 3 and 4 (CLEAR_RUNS) have only their first CLEAR_FROM bays; north of them (z -29.1 to the back
## aisle) the clearing between run 2's front and run 5's, x -7.41..-3.02, where the two desks stand.
const CLEAR_RUNS := [3, 4]
const CLEAR_FROM := 6
## Runs taken out altogether: run 3, the short one whose end stood right at the south desk (user, 2026-12-13, a shot
## of it over the desk: "이 책장 치워"). Its aisle and run 2's front stay where they were.
const GONE_RUNS := [3]
## The peeking face (Peeker) at the back: its straight edge PEEK_OFF out from pallet rack 1's front (so the fingers
## over the edge stay in the aisle, clear of the cartons, and show from the door), its head's middle at PEEK_HEAD_Y.
const PEEK_OFF := 0.07
const PEEK_HEAD_Y := 1.45
## The two desks (the user's photo desk), back to back: the south one's sitter faces north, the north one's south; the
## pair's west end flush against run 2's front (x -7.41).
const DESK_W := 1.5
const DESK_D := 0.8
const DESK_S := Vector3(-6.655, 0.0, -30.7)          # the south desk's middle (floor): its top-right drawer holds the guidelines
const DESK_N := Vector3(-6.655, 0.0, -31.5)          # the north desk, turned to face it
const GUIDE_STAND := Vector3(-5.95, 0.05, -29.5)    # where you stand to open that drawer (east of its chair)
const SCREEN_AT := Vector3(-6.655, 0.0, -33.05)      # the notice screen behind the north desk's sitter
const WALL_RUN_X := [-7.0, -1.0]                    # the shelving along the north wall (facing south)
const CABINET := Vector3(-3.33, 0.0, -32.4)         # the tall filing cabinet against run 5, facing the desks
const LAMP := Color(0.86, 0.92, 1.0)                # cold fluorescent
## The ceiling panels. OFF (user, 2026-12-13: "자료실 어둡게 … 책상에 있는 불만 들어오게"): every panel hangs dead, the room
## is lit only by the two desks' banker's lamps and a faint cold fill; true brings the panels back.
const PANELS_LIT := false
## …but not pitch dark (user, 2026-12-13: "자료실 아주 좀만 밝게해줘. 완전 불 꺼진거 말고"): with the panels off, three of
## them still glow at DIM_GAIN of their light — one down the middle of the main aisle, one in a shelving aisle, one
## in the east aisle (indexes into _lights' list) — the way in and the far end stay dark; the fill is a little up.
const DIM_PANELS := [1, 6, 9]
const DIM_GAIN := 0.3
const HAZE := 0.03
## Cardboard (sRGB): kraft browns, a greyer old one.
const CARD := [Color(0.56, 0.41, 0.26), Color(0.5, 0.37, 0.24), Color(0.6, 0.46, 0.31), Color(0.47, 0.36, 0.25),
	Color(0.53, 0.45, 0.35), Color(0.44, 0.33, 0.22)]
const ARCHIVE_PALE := [Color(0.7, 0.68, 0.62), Color(0.62, 0.62, 0.6)]


## The desk's top drawer (the pedestal's, on the sitter's right): the guidelines lie in it (Shift1._place_guide puts
## them under its `inside`).
static var guide_drawer: Drawer
static var desk_drawers: Array[Drawer] = []

static var _m := {}
static var _frame := Transform3D.IDENTITY           # what a shelf run is built in (_shelf_run's `frame`)
static var _cartons: Array = []                     # [Transform3D, Color (sRGB), Color (kind, seed)]
static var _slats: Array = []                       # [Transform3D, Color]: pallet boards
static var _wraps: Array = []                       # Transform3D: stretch film round a pallet's load
static var _steel: Array = []                       # Transform3D: every rack and shelf part (unit boxes)


## Builds the room into `hall` (ServiceHall) and makes its door open. Returns the room's root.
static func build(hall: ServiceHall) -> Node3D:
	var room := Node3D.new()
	room.name = "ArchiveRoom"
	hall.add_child(room)
	_cartons = []
	_slats = []
	_wraps = []
	_steel = []
	_frame = Transform3D.IDENTITY
	_mats()
	_shell(room)
	_shelving(room)
	_far_door(room)
	_pipes(room)
	_work_table(room)
	_desk_bay(room)
	_floor_things(room)
	_posters(room)
	# the face peeking out from behind the far end of the pallet rack on the shelving's side, turned to the door
	# (Peeker: it whips in behind the rack once you come near)
	# (its bare feet then run off behind the rack, east along the back aisle and down the last aisle by the east wall)
	Peeker.create(room, Vector3(RUNS[1][0] - PEEK_OFF, 0.0, ROW_Z - BAYS * BAY + 0.05), Vector3(DOOR_X, 0.0, DOOR_Z), PEEK_HEAD_Y,
			PackedVector3Array([Vector3(-8.3, 0.3, -33.6), Vector3(-7.6, 0.3, -34.3), Vector3(AISLES[4], 0.3, -34.3),
			Vector3(AISLES[4], 0.3, ROW_Z - 0.4)]))
	_flush(room)
	_lights(room)
	_haze(room)
	_reverb(room)
	_far_space(room)
	Geo.seal(room)
	_door(hall)
	return room


static func contains_local(l: Vector3) -> bool:
	return ROOM.grow(0.05).has_point(Vector2(l.x, l.z)) and l.y > -1.0 and l.y < HT + 1.0


# --------------------------------------------------------------------------------------------
static func _mats() -> void:
	var o := ServiceHall.ORIGIN
	_m.steel = Mats.shader_mat("res://shaders/weathered.gdshader", {"base_color": Color(0.085, 0.092, 0.1),
		"rust_color": Color(0.26, 0.17, 0.1), "grime_color": Color(0.04, 0.04, 0.04), "metallic": 0.45, "roughness": 0.5,
		"rust": 0.12, "grime": 0.45, "scale": 6.0, "scratches": 0.55, "runs": 0.6, "scratch_color": Color(0.46, 0.48, 0.48),
		"world_offset": o})
	_m.pipe = Mats.shader_mat("res://shaders/weathered.gdshader", {"base_color": Color(0.4, 0.41, 0.41),
		"rust_color": Color(0.33, 0.22, 0.13), "grime_color": Color(0.18, 0.18, 0.17), "metallic": 0.35, "roughness": 0.5,
		"rust": 0.14, "grime": 0.4, "scale": 5.0, "scratches": 0.2, "runs": 0.8, "world_offset": o})
	_m.conduit = Mats.std(Color(0.47, 0.48, 0.47), 0.5, 0.4)
	var plaster: Texture2D = load("res://assets/textures/level/wall_office_plaster.png")
	_m.wall = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.5, 0.505, 0.5), "dark": Color(0.37, 0.375, 0.37),
		"panel_w": 2.4, "panel_h": 1.2, "joint": 0.007, "tie": 0.011, "roughness": 0.9, "base_height": o.y,
		"use_detail": true, "detail_tex": plaster, "detail_size": Vector2(2.4, 4.0), "detail_strength": 0.5})
	_m.ceil = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.4, 0.405, 0.4), "dark": Color(0.29, 0.295, 0.29),
		"panel_w": 2.4, "panel_h": 1.2, "joint": 0.006, "tie": 0.01, "roughness": 0.92, "base_height": o.y,
		"use_detail": true, "detail_tex": plaster, "detail_size": Vector2(2.4, 4.0), "detail_strength": 0.45, "detail_horiz": true})
	_m.floor = Mats.shader_mat("res://shaders/bhs_floor.gdshader", {
		"albedo_tex": load("res://assets/textures/level/floor_corridor_concrete.png"), "origin": o,
		"tint": Color(0.52, 0.53, 0.53), "wet": 0.32, "wet_scale": 0.32, "joint": 3.75})
	_m.card = Mats.shader_mat("res://shaders/cardboard.gdshader", {"origin": o})
	_m.notice = Mats.shader_mat("res://shaders/notice_paper.gdshader", {})
	var slat := StandardMaterial3D.new()
	slat.vertex_color_use_as_albedo = true
	slat.vertex_color_is_srgb = true
	slat.roughness = 0.88
	_m.slat = slat
	var wrap := StandardMaterial3D.new()
	wrap.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wrap.albedo_color = Color(0.8, 0.84, 0.86, 0.09)
	wrap.roughness = 0.16
	wrap.metallic_specular = 0.7
	_m.wrap = wrap
	# the desk's worn brown wood (the photo's): the grain up the board, and along x for drawer fronts and rails
	var wood := {"wood": Color(0.37, 0.22, 0.12), "weather": Color(0.46, 0.33, 0.21), "dark": Color(0.12, 0.07, 0.04), "roughness": 0.5}
	_m.wood = Mats.shader_mat("res://shaders/old_wood.gdshader", wood)
	wood["along_x"] = true
	_m.wood_x = Mats.shader_mat("res://shaders/old_wood.gdshader", wood)
	_m.bent = Mats.std(Color(0.1, 0.055, 0.03), 0.36)                  # the bentwood chair's dark stain
	_m.wire = Mats.std(Color(0.07, 0.07, 0.075), 0.4, 0.6)
	_m.brass = Mats.std(Color(0.55, 0.42, 0.2), 0.35, 0.7)
	_m.rubber = Mats.std(Color(0.025, 0.025, 0.028), 0.55)
	_m.alu = Mats.std(Color(0.6, 0.61, 0.61), 0.4, 0.5)
	_m.dark = Mats.std(Color(0.06, 0.065, 0.07), 0.5, 0.3)
	_m.paper = Mats.std(Color(0.8, 0.79, 0.74), 0.85)


# --------------------------------------------------------------------------------------------
## Floor (stained concrete, wet in patches), concrete walls and slab; the north wall opened for the far door; the
## corridor's end wall lined on this side round the room's door.
static func _shell(room: Node3D) -> void:
	var x0 := ROOM.position.x
	var x1 := ROOM.end.x
	var z0 := ROOM.position.y
	var z1 := ROOM.end.y
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	Geo.box(room, Vector3(cx, -0.046, cz), Vector3(x1 - x0, 0.1, z1 - z0), _m.floor)       # 4 mm over the corridors' floor
	# (its slab runs into the walls round it, but only half into E's end wall: in its corridor face it showed as a
	# dark band over the door — user: "건물이나 사물 벽 끼리 겹치는거 없게 해")
	Geo.box(room, Vector3(cx, HT + 0.05, (z0 - 0.2 + z1 + 0.1) * 0.5), Vector3(x1 - x0 + 0.4, 0.1, z1 - z0 + 0.3), _m.ceil, false)
	Geo.box(room, Vector3(x0 - 0.1, HT * 0.5, cz), Vector3(0.2, HT, z1 - z0), _m.wall)
	Geo.box(room, Vector3(x1 + 0.1, HT * 0.5, cz), Vector3(0.2, HT, z1 - z0), _m.wall)
	# the north wall, round the far door's opening
	var fa := FAR_DOOR_X - 0.95
	var fb := FAR_DOOR_X + 0.95
	Geo.box(room, Vector3((x0 - 0.2 + fa) * 0.5, HT * 0.5, z0 - 0.1), Vector3(fa - x0 + 0.2, HT, 0.2), _m.wall)
	Geo.box(room, Vector3((fb + x1 + 0.2) * 0.5, HT * 0.5, z0 - 0.1), Vector3(x1 + 0.2 - fb, HT, 0.2), _m.wall)
	Geo.box(room, Vector3(FAR_DOOR_X, (2.22 + HT) * 0.5, z0 - 0.1), Vector3(fb - fa, HT - 2.22, 0.2), _m.wall)
	# the south wall: E's end wall (the corridors') up to E's far wall with the door in it, then its own
	var ee := (ServiceHall.HALLS.e as Rect2).end.x + 0.2
	Geo.box(room, Vector3((ee + x1 + 0.2) * 0.5, HT * 0.5, z1 + 0.1), Vector3(x1 + 0.2 - ee, HT, 0.2), _m.wall)
	var dl := DOOR_X - 0.475 - 0.025
	var dr := DOOR_X + 0.475 + 0.025
	Geo.box(room, Vector3((x0 + dl) * 0.5, HT * 0.5, z1 - 0.006), Vector3(dl - x0, HT, 0.012), _m.wall, false)
	Geo.box(room, Vector3((dr + x1) * 0.5, HT * 0.5, z1 - 0.006), Vector3(x1 - dr, HT, 0.012), _m.wall, false)
	Geo.box(room, Vector3(DOOR_X, (2.155 + HT) * 0.5, z1 - 0.006), Vector3(dr - dl, HT - 2.155, 0.012), _m.wall, false)


# --------------------------------------------------------------------------------------------
## The runs (RUNS): pallet racking either side of the middle aisle, light steel shelving past it (the middle pair
## stopping short of the desk's bay); a wall of files along the north wall behind the desk, more shelving along the east
## wall past the work corner.
static func _shelving(room: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19871103
	for r in RUNS.size():
		if r in GONE_RUNS:
			continue
		var front: float = RUNS[r][0]
		var facing: float = RUNS[r][1]
		if RUNS[r][2] == "pallet":
			_pallet_run(room, front, facing, rng)
		else:
			_shelf_run(room, front, facing, ROW_Z, CLEAR_FROM if r in CLEAR_RUNS else BAYS, rng)
	# the north wall's: built as a run along local z turned to run east along the wall, its front toward the south
	var nf := Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(WALL_RUN_X[0], 0.0, ROOM.position.y + DEPTH))
	_shelf_run(room, 0.0, 1.0, 0.0, int(roundf(WALL_RUN_X[1] - WALL_RUN_X[0])), rng, nf)


## A run of pallet racking: upright frames (front and back posts, braced) at every PBAY, beams at PLEVELS with
## pallet supports across them, two pallets to a level, each loaded with cartons (now and then an empty place, an
## empty pallet, a load taken down to its last layer or still in its stretch film).
static func _pallet_run(room: Node3D, front: float, facing: float, rng: RandomNumberGenerator) -> void:
	var cx := front - facing * PDEPTH * 0.5
	var nb := int(roundf(BAYS * BAY / PBAY))
	var fx := front - facing * 0.04
	var bx := front - facing * (PDEPTH - 0.04)
	for i in nb + 1:
		var z := ROW_Z - i * PBAY
		for x: float in [fx, bx]:
			_steel.append(_xf(Vector3(x, PTOP * 0.5, z), Vector3(0.08, PTOP, 0.07)))
			_steel.append(_xf(Vector3(x, 0.006, z), Vector3(0.14, 0.012, 0.13)))
		var span := absf(bx - fx) - 0.08
		for y: float in [0.2, PTOP - 0.15]:
			_steel.append(_xf(Vector3(cx, y, z), Vector3(span, 0.03, 0.025)))
		var ys := [0.2, 0.86, 1.52, 2.18, PTOP - 0.15]
		for k in ys.size() - 1:
			var a := Vector3(fx if k % 2 == 0 else bx, ys[k], z)
			var b := Vector3(bx if k % 2 == 0 else fx, ys[k + 1], z)
			a.x -= signf(a.x - cx) * 0.04
			b.x -= signf(b.x - cx) * 0.04
			_steel.append(_strut(a, b, Vector2(0.025, 0.02)))
	for i in nb:
		var zc := ROW_Z - (i + 0.5) * PBAY
		for l in range(1, PLEVELS.size()):
			var y: float = PLEVELS[l]
			for x: float in [front - facing * 0.03, front - facing * (PDEPTH - 0.03)]:
				_steel.append(_xf(Vector3(x, y - 0.055, zc), Vector3(0.05, 0.11, PBAY - 0.08)))
			for s: float in [-0.6, 0.6]:
				_steel.append(_xf(Vector3(cx, y - 0.016, zc + s), Vector3(PDEPTH - 0.1, 0.03, 0.04)))
		for l in PLEVELS.size():
			var y0: float = PLEVELS[l]
			var lim: float = (PLEVELS[l + 1] - 0.11 - 0.06) if l + 1 < PLEVELS.size() else HT - 0.28
			for s: float in [-0.6, 0.6]:
				if rng.randf() < 0.07:
					continue                                     # an empty place
				var pc := Vector3(cx + rng.randf_range(-0.012, 0.012), y0, zc + s + rng.randf_range(-0.025, 0.025))
				_pallet(pc, rng.randf_range(-0.012, 0.012), rng)
				if rng.randf() < 0.06:
					continue                                     # an empty pallet
				_load(pc + Vector3(0, 0.144, 0), facing, lim - y0 - 0.144, rng)
	Geo.blocker(room, Vector3(cx, PTOP * 0.5, ROW_Z - nb * PBAY * 0.5), Vector3(PDEPTH, PTOP, nb * PBAY + 0.1))


## A wooden pallet (1.1 m along z, 0.86 across) standing at `pc` (its foot): bottom boards, nine blocks, three
## stringer boards across, five top boards; every board its own shade of old pine.
static func _pallet(pc: Vector3, yaw: float, rng: RandomNumberGenerator) -> void:
	var b := Basis(Vector3.UP, yaw)
	var base: Color = [Color(0.56, 0.47, 0.34), Color(0.5, 0.42, 0.3), Color(0.6, 0.52, 0.38), Color(0.46, 0.39, 0.29)][rng.randi() % 4]
	var parts: Array = []
	for v: float in [-0.37, 0.0, 0.37]:
		parts.append([Vector3(v, 0.011, 0), Vector3(0.1, 0.022, 1.1), 0.08])
	for u: float in [-0.5, 0.0, 0.5]:
		for v: float in [-0.37, 0.0, 0.37]:
			parts.append([Vector3(v, 0.061, u), Vector3(0.1, 0.078, 0.1), 0.22])
		parts.append([Vector3(0, 0.111, u), Vector3(0.86, 0.022, 0.1), 0.05])
	for v: float in [-0.37, -0.185, 0.0, 0.185, 0.37]:
		parts.append([Vector3(v, 0.133, 0), Vector3(0.1 if absf(v) > 0.3 else 0.13, 0.022, 1.1), 0.0])
	for p: Array in parts:
		var col: Color = base.darkened(float(p[2]) + rng.randf_range(0.0, 0.14))
		_slats.append([Transform3D(b * Basis.from_scale(p[1]), pc + b * (p[0] as Vector3)), col])


## Cartons on a pallet whose top is at `p`, at most `max_h` high: one kind of carton to a load (two by two, two by
## three, long ones, or one big one), up to three layers; the top layer partly taken, or the whole load still wrapped.
static func _load(p: Vector3, facing: float, max_h: float, rng: RandomNumberGenerator) -> void:
	if max_h < 0.22:
		return
	var k := rng.randf()
	var grid := Vector2i(2, 2)
	var size := Vector3(0.42, rng.randf_range(0.3, 0.4), 0.54)          # across (toward the aisle), high, along
	if k < 0.3:
		grid = Vector2i(2, 3)
		size = Vector3(0.42, rng.randf_range(0.25, 0.32), 0.36)
	elif k < 0.45:
		grid = Vector2i(1, 2)
		size = Vector3(0.84, rng.randf_range(0.36, 0.48), 0.54)
	elif k < 0.55:
		grid = Vector2i(1, 1)
		size = Vector3(0.82, rng.randf_range(0.55, 0.8), 1.06)
	size.y = minf(size.y, max_h - 0.02)
	var layers := clampi(int((max_h - 0.02) / size.y), 1, 3)
	var col: Color = CARD[rng.randi() % CARD.size()]
	var wrapped := layers > 1 and rng.randf() < 0.14
	for l in layers:
		for gx in grid.x:
			for gz in grid.y:
				if l == layers - 1 and layers > 1 and not wrapped and rng.randf() < 0.3:
					continue                                     # taken from the top
				var a := (gx - (grid.x - 1) * 0.5) * (size.x + 0.008)
				var bz := (gz - (grid.y - 1) * 0.5) * (size.z + 0.008)
				var c := p + Vector3(facing * a + rng.randf_range(-0.01, 0.01), l * size.y + size.y * 0.5, bz + rng.randf_range(-0.01, 0.01))
				_carton(c, Vector3(size.x - 0.006, size.y - 0.004, size.z - 0.006), facing, rng.randf_range(-0.03, 0.03),
					col.darkened(rng.randf_range(0.0, 0.1)), 0.0, rng)
	if wrapped:
		var ext := Vector3(grid.x * (size.x + 0.008) + 0.02, layers * size.y + 0.012, grid.y * (size.z + 0.008) + 0.02)
		_wraps.append(Transform3D(Basis.from_scale(ext), p + Vector3(0, ext.y * 0.5, 0)))


## One carton (or archive box) centred on `c`, `s` = (across toward the aisle, high, along), its front (local +X)
## toward the aisle `facing` looks down.
static func _carton(c: Vector3, s: Vector3, facing: float, yaw: float, col: Color, kind: float, rng: RandomNumberGenerator) -> void:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3(facing * s.x, 0, 0), Vector3(0, s.y, 0), Vector3(0, 0, facing * s.z))
	_cartons.append([_frame * Transform3D(b, c), col, Color(kind, rng.randf(), 0, 0)])


## A run of light boltless steel shelving (DEPTH deep), `n` bays from `z0` north: uprights of angle at every bay
## line front and back, boards with a turned-down lip; every board a row of shipping cartons (_carton_row), more on top. Built
## in `frame`: a run along local z with its front at local x `front`, like the room's own runs (identity for those).
static func _shelf_run(room: Node3D, front: float, facing: float, z0: float, n: int, rng: RandomNumberGenerator,
		frame := Transform3D.IDENTITY) -> void:
	_frame = frame
	var holder := Node3D.new()
	room.add_child(holder)
	holder.transform = frame
	var cx := front - facing * DEPTH * 0.5
	var z_end := z0 - n * BAY
	var mid_z := (z0 + z_end) * 0.5
	for i in n + 1:
		var z := z0 - i * BAY
		for x: float in [front - facing * 0.018, front - facing * (DEPTH - 0.018)]:
			_steel.append(frame * _xf(Vector3(x, (TOP + 0.04) * 0.5, z), Vector3(0.036, TOP + 0.04, 0.004)))
			_steel.append(frame * _xf(Vector3(x, (TOP + 0.04) * 0.5, z), Vector3(0.004, TOP + 0.04, 0.036)))
	for y: float in LEVELS + [TOP]:
		_steel.append(frame * _xf(Vector3(cx, y - 0.008, mid_z), Vector3(DEPTH, 0.016, n * BAY)))
		_steel.append(frame * _xf(Vector3(front - facing * 0.005, y - 0.02, mid_z), Vector3(0.01, 0.04, n * BAY)))
	Geo.blocker(holder, Vector3(cx, TOP * 0.5 + 0.1, mid_z), Vector3(DEPTH, TOP + 0.2, n * BAY + 0.04))
	for i in n:
		var zc := z0 - (i + 0.5) * BAY
		for l in LEVELS.size():
			var y: float = LEVELS[l]
			var clear: float = (LEVELS[l + 1] if l + 1 < LEVELS.size() else TOP) - y - 0.03
			if rng.randf() < 0.07:
				continue                                     # an empty shelf
			_carton_row(front, facing, y, zc, clear, rng)
		if rng.randf() < 0.75:
			_top_cartons(front, facing, zc, rng)
	_frame = Transform3D.IDENTITY


## One bay's board at `y` filled across with shipping cartons — the pallets' kind, the boxes you see as you come in
## (user: "자료실 책장에 자료 꽂이들 입구에 들어올때 보이는 상자 에셋들로 다 바꿔주고"): as deep as the board, as high as the
## shelf allows, a little uneven, one pushed back or gone now and then.
static func _carton_row(front: float, facing: float, y: float, zc: float, clear: float, rng: RandomNumberGenerator) -> void:
	var u := -BAY * 0.5 + 0.02 + rng.randf_range(0.0, 0.03)
	while u < BAY * 0.5 - 0.2:
		var w := minf(rng.randf_range(0.26, 0.46), BAY * 0.5 - 0.02 - u)
		if w < 0.18:
			break
		if rng.randf() < 0.07:
			u += w + 0.01                                    # one gone
			continue
		var h := minf(clear - 0.012, rng.randf_range(0.2, 0.3))
		var d := rng.randf_range(0.34, 0.4)
		var back := rng.randf_range(0.0, 0.015) if rng.randf() < 0.8 else rng.randf_range(0.03, 0.07)
		_carton(Vector3(front - facing * (d * 0.5 + 0.008 + back), y + h * 0.5 + 0.001, zc + _along(facing, u + w * 0.5)),
			Vector3(d, h, w - 0.004), facing, rng.randf_range(-0.03, 0.03), (CARD[rng.randi() % CARD.size()] as Color).darkened(rng.randf_range(0.0, 0.1)), 0.0, rng)
		u += w + rng.randf_range(0.004, 0.02)


## Shipping cartons on a shelf run's top board, one or two high, up toward the slab.
static func _top_cartons(front: float, facing: float, zc: float, rng: RandomNumberGenerator) -> void:
	var y := TOP
	for k in rng.randi_range(1, 2):
		var s := Vector3(rng.randf_range(0.36, 0.41), rng.randf_range(0.22, 0.32), rng.randf_range(0.4, 0.62))
		if y + s.y > HT - 0.2:
			break
		_carton(Vector3(front - facing * (s.x * 0.5 + 0.01), y + s.y * 0.5 + 0.001, zc + rng.randf_range(-0.15, 0.15)), s, facing,
			rng.randf_range(-0.08, 0.08), CARD[rng.randi() % CARD.size()], 0.0, rng)
		y += s.y


## Position along the run (u from the bay's middle) in z: the runs go north, and a run facing -X sees them mirrored.
static func _along(facing: float, u: float) -> float:
	return -u * facing


static func _xf(c: Vector3, s: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(s), c)


## A unit box stretched from `a` to `b` (both at one z), `t` thick: a brace in a rack's frame.
static func _strut(a: Vector3, b: Vector3, t: Vector2) -> Transform3D:
	var d := b - a
	var len := d.length()
	var y := d / len
	var x := y.cross(Vector3(0, 0, 1)).normalized()
	return Transform3D(Basis(x * t.x, y * len, Vector3(0, 0, t.y)), (a + b) * 0.5)


static func _multi(parent: Node3D, mesh: Mesh, mat: Material, xf: Array, colors := [], custom := []) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not colors.is_empty()
	mm.use_custom_data = not custom.is_empty()
	mm.mesh = mesh
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
		if mm.use_colors:
			mm.set_instance_color(i, colors[i])
		if mm.use_custom_data:
			mm.set_instance_custom_data(i, custom[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	parent.add_child(mi)
	return mi


## Everything collected while building, as one MultiMesh each: steel, pallet boards, cartons, film, file bundles.
static func _flush(room: Node3D) -> void:
	_multi(room, BoxMesh.new(), _m.steel, _steel)
	var xf: Array = []
	var cols: Array = []
	for s: Array in _slats:
		xf.append(s[0])
		cols.append(s[1])
	_multi(room, BoxMesh.new(), _m.slat, xf, cols)
	xf = []
	cols = []
	var cus: Array = []
	for c: Array in _cartons:
		xf.append(c[0])
		cols.append(c[1])
		cus.append(c[2])
	_multi(room, BoxMesh.new(), _m.card, xf, cols, cus)
	if not _wraps.is_empty():
		var wm := _multi(room, BoxMesh.new(), _m.wrap, _wraps)
		wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# --------------------------------------------------------------------------------------------
## The grey steel double door at the middle aisle's far end (the first photo): two fire-door leaves in a steel frame,
## push bars toward the room, a yellow warning triangle on each, a keypad on the wall beside it. Locked: [E] only
## rattles it (nothing behind it but the dark).
static func _far_door(room: Node3D) -> void:
	var z0 := ROOM.position.y
	var root := Node3D.new()
	room.add_child(root)
	root.name = "FarDoor"
	root.position = Vector3(FAR_DOOR_X, 0, z0 - 0.1)
	Geo.box(root, Vector3(0, 1.11, -0.11), Vector3(1.9, 2.22, 0.02), Mats.get_mat("void"), false)
	var fm := Mats.std(Color(0.2, 0.21, 0.22), 0.45, 0.5)
	for s: float in [-1.0, 1.0]:
		Geo.box(root, Vector3(s * 0.935, 1.11, 0.0), Vector3(0.03, 2.22, 0.2), fm, false)          # jamb linings
		Geo.box(root, Vector3(s * 0.975, 1.135, 0.11), Vector3(0.05, 2.27, 0.02), fm, false)       # face trims
	Geo.box(root, Vector3(0, 2.205, 0.0), Vector3(1.84, 0.03, 0.2), fm, false)
	Geo.box(root, Vector3(0, 2.245, 0.11), Vector3(2.0, 0.05, 0.02), fm, false)
	var lv := Node3D.new()
	root.add_child(lv)
	lv.position = Vector3(0, 0, 0.045)
	var leaves: Array = []
	for side: float in [-1.0, 1.0]:
		var hinge := FireDoor.leaf(lv, side, 1.0, side * 0.92, 0.905, 2.15)
		leaves.append(hinge)
		var c := -side * 0.905 * 0.5
		_triangle(hinge, Vector3(c, 1.43, 0.0262), 0.27, Color(0.02, 0.02, 0.02))
		_triangle(hinge, Vector3(c, 1.445, 0.0268), 0.215, Color(0.95, 0.72, 0.05))
		var ex := Geo.label(hinge, "!", Vector3(c, 1.462, 0.0275), 0.0, 150, Color(0.02, 0.02, 0.02), 0.0011, false, "sign")
		ex.set_meta("no_fit", true)
	# the keypad on the wall beside it, its LED red, conduit from it up to the slab
	var kp := Node3D.new()
	room.add_child(kp)
	kp.position = Vector3(FAR_DOOR_X + 1.28, 1.32, z0)
	Geo.box(kp, Vector3(0, 0, 0.018), Vector3(0.1, 0.16, 0.036), Mats.std(Color(0.34, 0.35, 0.36), 0.4, 0.5), false)
	Geo.box(kp, Vector3(0, 0.05, 0.0365), Vector3(0.07, 0.025, 0.002), Mats.std(Color(0.06, 0.1, 0.08), 0.2), false)
	var key := Mats.std(Color(0.12, 0.12, 0.13), 0.5, 0.3)
	for r in 4:
		for col in 3:
			Geo.box(kp, Vector3(-0.024 + col * 0.024, 0.016 - r * 0.02, 0.038), Vector3(0.018, 0.014, 0.006), key, false)
	OfficeKit.led(kp, Vector3(0.035, 0.068, 0.037), Color(1.0, 0.08, 0.05), 0.0)
	PowerRoom._tube_in(room, Vector3(FAR_DOOR_X + 1.28, 1.4, z0 + 0.014), Vector3(FAR_DOOR_X + 1.28, HT, z0 + 0.014), 0.011, _m.conduit)
	var rattle := func():
		if root.has_meta("rattling"):
			return
		root.set_meta("rattling", true)
		Terminal.locked_sound(root.global_position + Vector3(0, 1.0, 0.2))
		FireDoor.jiggle(leaves, 1.0)
		root.get_tree().create_timer(0.7).timeout.connect(root.remove_meta.bind("rattling"))
	var use := Interactable.create(root, Vector3(0, 1.05, 0.2), Vector3(1.8, 2.0, 0.2), "문 열기", rattle)
	use.name = "FarDoorUse"
	Geo.blocker(root, Vector3(0, 1.11, 0.0), Vector3(1.9, 2.22, 0.2))


## A flat triangle facing +Z, point up, `h` tall, its middle at `c`.
static func _triangle(parent: Node3D, c: Vector3, h: float, col: Color) -> void:
	var w := h * 1.155
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3(0, 0, 1))
	for p: Vector3 in [Vector3(0, h * 2.0 / 3.0, 0), Vector3(w * 0.5, -h / 3.0, 0), Vector3(-w * 0.5, -h / 3.0, 0)]:
		st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Mats.std(col, 0.5)
	parent.add_child(mi)
	mi.position = c
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# --------------------------------------------------------------------------------------------
## Pipes and conduit (the first photo): a big pipe and a small one down the middle aisle under the slab on hangers,
## flanges along them; sprinkler lines down the shelving aisles with their heads; conduit along the south wall from the
## light switch by the door, and down the east wall to the work corner's sockets.
static func _pipes(room: Node3D) -> void:
	var z0 := ROOM.position.y
	var z1 := ROOM.end.y
	PowerRoom._tube_in(room, Vector3(-9.08, 3.06, z1 - 0.02), Vector3(-9.08, 3.06, z0 + 0.02), 0.07, _m.pipe)
	PowerRoom._tube_in(room, Vector3(-9.32, 3.17, z1 - 0.02), Vector3(-9.32, 3.17, z0 + 0.02), 0.03, _m.pipe)
	var z := z1 - 1.2
	while z > z0 + 0.6:
		PowerRoom._tube_in(room, Vector3(-9.08, 3.06, z - 0.02), Vector3(-9.08, 3.06, z + 0.02), 0.088, _m.pipe)   # a flange
		Geo.box(room, Vector3(-9.08, 3.2, z + 0.4), Vector3(0.012, 0.2, 0.012), _m.pipe, false)                  # its hanger rod
		Geo.box(room, Vector3(-9.08, 3.135, z + 0.4), Vector3(0.17, 0.02, 0.03), _m.pipe, false)
		Geo.box(room, Vector3(-9.32, 3.24, z + 0.4), Vector3(0.012, 0.12, 0.012), _m.pipe, false)
		z -= 2.6
	var red := Mats.std(Color(0.42, 0.07, 0.05), 0.5, 0.2)
	for x: float in [AISLES[1], AISLES[2]]:
		PowerRoom._tube_in(room, Vector3(x + 0.32, 3.19, z1 - 0.02), Vector3(x + 0.32, 3.19, z0 + 0.02), 0.024, red)
		var hz := z1 - 1.6
		while hz > z0 + 0.8:
			Geo.cyl(room, Vector3(x + 0.32, 3.12, hz), 0.012, 0.12, _m.brass)
			Geo.cyl(room, Vector3(x + 0.32, 3.055, hz), 0.026, 0.008, _m.brass)
			hz -= 2.5
	# the light switch by the door, and its conduit up and along the south wall
	var sw := Vector3(DOOR_X - 0.78, 1.3, z1 - 0.012)
	Geo.box(room, sw + Vector3(0, 0, -0.018), Vector3(0.08, 0.12, 0.036), Mats.std(Color(0.7, 0.7, 0.68), 0.5), false)
	Geo.box(room, sw + Vector3(0, 0, -0.038), Vector3(0.02, 0.04, 0.012), Mats.std(Color(0.2, 0.2, 0.2), 0.5), false)
	PowerRoom._tube_in(room, sw + Vector3(0, 0.06, -0.018), Vector3(sw.x, 3.0, z1 - 0.03), 0.011, _m.conduit)
	PowerRoom._tube_in(room, Vector3(sw.x, 3.0, z1 - 0.03), Vector3(ROOM.end.x - 0.03, 3.0, z1 - 0.03), 0.013, _m.conduit)
	PowerRoom._tube_in(room, Vector3(ROOM.end.x - 0.03, 3.0, z1 - 0.03), Vector3(ROOM.end.x - 0.03, 3.0, -23.1), 0.013, _m.conduit)
	PowerRoom._tube_in(room, Vector3(ROOM.end.x - 0.03, 3.0, -23.1), Vector3(ROOM.end.x - 0.03, 0.52, -23.1), 0.013, _m.conduit)
	for jx: float in [-8.0, -3.8]:
		Geo.box(room, Vector3(jx, 3.0, z1 - 0.04), Vector3(0.12, 0.12, 0.05), _m.conduit, false)
	# the work corner's double socket
	Geo.box(room, Vector3(ROOM.end.x - 0.03, 0.42, -23.1), Vector3(0.05, 0.12, 0.2), Mats.std(Color(0.72, 0.72, 0.7), 0.5), false)


# --------------------------------------------------------------------------------------------
## The work table in the middle aisle against the east rack (the first photo): a steel bench with a worn top and a
## shelf under it, black cables coiled on it and run off its edge to the floor, a power strip, a toolbox, a tester,
## a reel under it.
static func _work_table(room: Node3D) -> void:
	var h := Node3D.new()
	room.add_child(h)
	h.position = Vector3(-9.11, 0, -29.25)
	var len := 1.8
	var dep := 0.64
	var top := 0.9
	var ply := Mats.std(Color(0.3, 0.26, 0.2), 0.75)
	Geo.box(h, Vector3(0, top - 0.02, 0), Vector3(dep, 0.04, len), ply, false)
	Geo.box(h, Vector3(0, top - 0.06, 0), Vector3(dep - 0.02, 0.04, len - 0.02), _m.steel, false)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Geo.box(h, Vector3(sx * (dep * 0.5 - 0.04), (top - 0.08) * 0.5, sz * (len * 0.5 - 0.04)), Vector3(0.05, top - 0.08, 0.05), _m.steel, false)
	Geo.box(h, Vector3(0, 0.2, 0), Vector3(dep - 0.06, 0.03, len - 0.06), _m.steel, false)
	Geo.blocker(h, Vector3(0, top * 0.5, 0), Vector3(dep, top, len))
	# on it: two coils of cable, a power strip and its plugs, a toolbox, a tester, a roll of tape, papers
	_coil(h, Vector3(0.05, top, -0.45), 0.07, 0.17, 4.2, 0.009, _m.rubber)
	_coil(h, Vector3(-0.08, top + 0.02, 0.18), 0.06, 0.13, 3.0, 0.007, _m.rubber)
	var strip := Geo.box(h, Vector3(0.16, top + 0.02, 0.55), Vector3(0.06, 0.04, 0.32), Mats.std(Color(0.78, 0.78, 0.76), 0.5), false)
	strip.rotation.y = 0.15
	for k in 3:
		Geo.box(strip, Vector3(0, 0.03, -0.1 + k * 0.1), Vector3(0.04, 0.04, 0.035), _m.rubber, false)
	var tb := Geo.box(h, Vector3(-0.12, top + 0.09, 0.66), Vector3(0.22, 0.18, 0.42), Mats.std(Color(0.18, 0.2, 0.22), 0.5, 0.4), false)
	tb.rotation.y = -0.08
	Geo.box(tb, Vector3(0, 0.1, 0), Vector3(0.03, 0.025, 0.22), _m.dark, false)
	var tester := Geo.box(h, Vector3(0.15, top + 0.02, -0.05), Vector3(0.09, 0.04, 0.17), Mats.std(Color(0.9, 0.62, 0.08), 0.5), false)
	tester.rotation.y = 0.5
	Geo.box(tester, Vector3(0, 0.021, 0.03), Vector3(0.06, 0.002, 0.05), Mats.std(Color(0.12, 0.16, 0.12), 0.2), false)
	Geo.cyl(h, Vector3(-0.2, top + 0.025, -0.05), 0.045, 0.05, _m.dark)
	for k in 3:
		var sh := Geo.box(h, Vector3(-0.14 + k * 0.03, top + 0.002 + k * 0.001, 0.32 + k * 0.04), Vector3(0.21, 0.001, 0.297), _m.paper, false)
		sh.rotation.y = 0.3 - k * 0.25
	# a cable off its front edge, down to the floor and away toward the door
	_cable(h, [Vector3(0.05, top + 0.01, -0.3), Vector3(-0.25, top + 0.012, -0.28), Vector3(-0.34, top - 0.05, -0.26),
		Vector3(-0.37, 0.4, -0.22), Vector3(-0.42, 0.012, -0.1), Vector3(-0.6, 0.012, 0.4), Vector3(-0.66, 0.012, 1.4),
		Vector3(-0.5, 0.012, 2.4), Vector3(-0.36, 0.012, 3.2)], 0.011, _m.rubber)
	_cable(h, [Vector3(0.16, top + 0.02, 0.4), Vector3(0.3, top + 0.01, 0.35), Vector3(0.33, top - 0.1, 0.33),
		Vector3(0.32, 0.5, 0.36), Vector3(0.3, 0.23, 0.4)], 0.008, _m.rubber)
	# a reel of cable on the shelf under it
	var reel := Node3D.new()
	h.add_child(reel)
	reel.position = Vector3(0.0, 0.215 + 0.17, -0.4)
	reel.rotation.z = PI / 2
	for s: float in [-1.0, 1.0]:
		Geo.cyl(reel, Vector3(0, s * 0.1, 0), 0.17, 0.012, Mats.std(Color(0.2, 0.23, 0.27), 0.45, 0.3))
	Geo.cyl(reel, Vector3.ZERO, 0.13, 0.19, _m.rubber)


## A cable through `pts` (catmull-rom through them), a smooth tube of radius `r`.
static func _cable(parent: Node3D, pts: Array, r: float, mat: Material) -> void:
	var s: Array[Vector3] = []
	for i in pts.size() - 1:
		var p0: Vector3 = pts[maxi(i - 1, 0)]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i + 1]
		var p3: Vector3 = pts[mini(i + 2, pts.size() - 1)]
		var n := maxi(2, int(p1.distance_to(p2) / 0.04))
		for k in n:
			var t := float(k) / n
			var t2 := t * t
			var t3 := t2 * t
			s.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	s.append(pts[pts.size() - 1])
	var sides := 7
	var rings: Array = []
	var prev := Vector3.UP
	for i in s.size():
		var t: Vector3 = (s[mini(i + 1, s.size() - 1)] - s[maxi(i - 1, 0)]).normalized()
		var nn := prev - t * prev.dot(t)
		if nn.length() < 0.01:
			nn = t.cross(Vector3.RIGHT) if absf(t.x) < 0.9 else t.cross(Vector3.FORWARD)
		nn = nn.normalized()
		prev = nn
		var bb := t.cross(nn)
		var ring: Array = []
		for k in sides:
			var a := TAU * k / sides
			var o := nn * cos(a) + bb * sin(a)
			ring.append([s[i] + o * r, o])
		rings.append(ring)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings.size() - 1:
		for k in sides:
			var k2 := (k + 1) % sides
			for v: Array in [rings[i + 1][k], rings[i + 1][k2], rings[i][k2], rings[i + 1][k], rings[i][k2], rings[i][k]]:
				st.set_normal(v[1])
				st.add_vertex(v[0])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)


## A coil of cable lying on a surface at `c`: a flat spiral from `r0` out to `r1`, `turns` round.
static func _coil(parent: Node3D, c: Vector3, r0: float, r1: float, turns: float, r: float, mat: Material) -> void:
	var pts: Array = []
	var n := int(turns * 14.0)
	for k in n + 1:
		var t := float(k) / n
		var a := t * turns * TAU
		var rad := lerpf(r0, r1, t) + sin(a * 2.3) * 0.01
		pts.append(c + Vector3(cos(a) * rad, r + 0.002 + (sin(a * 0.5) * 0.5 + 0.5) * r * 1.6, sin(a) * rad))
	_cable(parent, pts, r, mat)


# --------------------------------------------------------------------------------------------
# --------------------------------------------------------------------------------------------
## The desks (user, 2026-12-13, with a photo of a worn wooden executive desk — a green banker's lamp, a beige phone, a
## three-tier wire letter tray, a photo frame, a glass, papers and sticky notes, the bottom drawer left open, a brown
## leather swivel chair on chrome arms: "자료실 책상 이렇게 똑같이 생긴게 마주보고 있게 2개 만들어주고, 옆에 책장 난간이랑 딱
## 붙여줘"): two of that desk pushed back to back in the clearing where runs 3 and 4 stop, their sitters facing each
## other across them (south and north), the pair's west end flush against run 2's front. The guidelines lie in the
## south desk's top drawer on its sitter's right (guide_drawer); the north desk's drawers are fronts only. Behind the
## north sitter the notice screen; the tall filing cabinet east of them.
static func _desk_bay(room: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1103
	for k in 2:
		var h := Node3D.new()
		room.add_child(h)
		h.name = "Desk%d" % k
		h.position = DESK_S if k == 0 else DESK_N
		h.rotation.y = 0.0 if k == 0 else PI
		var drs := _photo_desk(h, k == 0, k)
		if k == 0:
			desk_drawers = drs
		_photo_desk_things(h, rng, k)
		# its chair pulled back a little and turned off square (the photo's)
		var cp: Vector3 = h.position + h.basis * Vector3(-0.2 if k == 0 else 0.1, 0.0, DESK_D * 0.5 + 0.5)
		_leather_chair(room, cp, h.rotation.y + PI + (0.32 if k == 0 else -0.22))
	guide_drawer = desk_drawers[0]
	_drawer_things(rng)
	_notice_screen(room, SCREEN_AT, 1.36, rng)
	# the tall grey filing cabinet east of them, a fan, a tray and a teapot on it
	OfficeKit.filing_cabinet(room, CABINET, -PI / 2, 4, Color(0.45, 0.46, 0.45), false)
	var ct := CABINET + Vector3(0, 1.32, 0)
	_old_fan(room, ct + Vector3(0.04, 0, -0.14), -0.55)
	var tin_m := Mats.std(Color(0.5, 0.5, 0.48), 0.35, 0.7)
	var tray := Geo.box(room, ct + Vector3(-0.02, 0.005, 0.14), Vector3(0.32, 0.01, 0.24), tin_m, false, 0.12)
	for s: float in [-1.0, 1.0]:
		Geo.box(tray, Vector3(s * 0.157, 0.011, 0), Vector3(0.01, 0.018, 0.244), tin_m, false)
		Geo.box(tray, Vector3(0, 0.011, s * 0.117), Vector3(0.324, 0.018, 0.01), tin_m, false)
	_teapot(room, ct + Vector3(-0.06, 0.01, 0.13), 2.2)
	OfficeKit.mug(room, ct + Vector3(0.11, 0.0, 0.06), Color(0.74, 0.72, 0.66))
	# a bottle under the south desk (the photo's), old sheets dropped round them
	_bottle(room, DESK_S + Vector3(0.12, 0.0, 0.12), 0.4)
	var floor_sheets: Array = []
	for k in 4:
		var sp := DESK_S + Vector3(rng.randf_range(0.1, 1.2), 0.0058 + k * 0.0013, rng.randf_range(0.5, 1.2))
		var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, -PI / 2)
		floor_sheets.append([Transform3D(b * Basis.from_scale(Vector3(0.21, 0.297, 0.0012)), sp), Color(0.66, 0.62, 0.52).darkened(rng.randf_range(0.0, 0.15)),
			Color(float([0, 3, 2][k % 3]), rng.randf(), 0, 0)])
	_sheets(room, floor_sheets)


## The photo's desk (DESK_W x DESK_D, its sitter at +Z): a thick top with a soft rounded edge overhanging the carcass,
## two pedestals of three drawers on dark bar pulls (shallow, middle, deep), a shallow middle drawer with a keyhole
## over the knee space, a modesty panel at the back, dark recessed plinths. `live`: the sitter's right pedestal's
## drawers are real Drawers (returned top to bottom, the bottom one left pulled out — the photo's); otherwise fronts.
static func _photo_desk(h: Node3D, live: bool, k: int) -> Array[Drawer]:
	var w := DESK_W
	var d := DESK_D
	var top := OfficeKit.DESK_H
	var t := 0.045
	var cw := w - 0.06                                  # the carcass under the top's overhang
	var cd := d - 0.06
	var slab := Geo.box(h, Vector3(0, top - t * 0.5, 0), Vector3(w, t, d), _m.wood_x, false, 0.0, 0.02)
	slab.set_instance_shader_parameter("seed", 3.1 + k)
	var under := top - t
	var plinth := 0.06
	var pw := 0.44                                      # a pedestal's width
	var face := cd * 0.5                                # the drawer fronts' plane
	var pull_m := Mats.std(Color(0.13, 0.12, 0.11), 0.35, 0.75)
	var inner := Mats.std(Color(0.32, 0.22, 0.13), 0.8)
	var drawers: Array[Drawer] = []
	for side: float in [1.0, -1.0]:                     # the sitter's right (+X), then the left
		var px := side * (cw * 0.5 - pw * 0.5)
		for sx: float in [-1.0, 1.0]:
			_wood(h, Vector3(px + sx * (pw * 0.5 - 0.01), (under + plinth) * 0.5, 0.0), Vector3(0.02, under - plinth, cd), false, 40 + k * 4 + int(sx + side * 2.0))
		_wood(h, Vector3(px, (under + plinth) * 0.5, -cd * 0.5 + 0.01), Vector3(pw, under - plinth, 0.02), false, 47 + k)
		Geo.box(h, Vector3(px, plinth * 0.5, -0.02), Vector3(pw - 0.04, plinth, cd - 0.06), _m.dark, false)
		var y := under - 0.008
		for i in 3:
			var fh: float = [0.17, 0.19, 0.27][i]
			var c := Vector3(px, y - fh * 0.5, face)
			if live and side > 0.0:
				var dr := Drawer.create(h, c, 0.0, Vector3(pw - 0.03, fh - 0.008, cd - 0.08), _m.wood_x, 0.0, inner, "bar", pull_m)
				dr.name = "DeskDrawer%d" % drawers.size()
				drawers.append(dr)
			else:
				_wood(h, c + Vector3(0, 0, -0.008), Vector3(pw - 0.03, fh - 0.008, 0.022), true, 50 + i + k * 3 + int(side))
				_bar_pull(h, c + Vector3(0, fh * 0.2 if i < 2 else fh * 0.28, 0.003), pull_m)
			y -= fh + 0.008
	if live:
		drawers[2].set_open_now(true)                   # (the photo: the bottom drawer left pulled out)
	# the middle drawer over the knee space, its keyhole; two sticky notes on it (the photo's)
	var kx := cw * 0.5 - pw
	_wood(h, Vector3(0, under - 0.05, face - 0.008), Vector3(2.0 * kx - 0.01, 0.09, 0.022), true, 60 + k)
	var key := Geo.cyl(h, Vector3(0, under - 0.05, face + 0.004), 0.007, 0.004, _m.brass)
	key.rotation.x = PI / 2
	for n: Array in [[0.16, -0.07], [0.29, 0.05]]:
		var note := Geo.box(h, Vector3(n[0], under - 0.075, face + 0.004), Vector3(0.075, 0.075, 0.002), Mats.std(Color(0.86, 0.8, 0.5), 0.9), false)
		note.rotation.z = n[1]
	# the modesty panel at the back, and the top's underside rail
	_wood(h, Vector3(0, under - 0.27, -cd * 0.5 + 0.03), Vector3(2.0 * kx, 0.44, 0.02), true, 62 + k)
	Geo.blocker(h, Vector3(0, top * 0.5, -0.04), Vector3(w, top, d - 0.1))
	return drawers


## What lies in the desk's drawers: pencils and an eraser at the front of the top one (the guidelines go behind them —
## Shift1), odds and ends in the middle one, papers and a folder in the bottom one (left open).
static func _drawer_things(rng: RandomNumberGenerator) -> void:
	var top := desk_drawers[0].inside
	var dz := desk_drawers[0].size.z
	for k in 2:
		var pen := Geo.cyl(top, Vector3(-0.08 + k * 0.05, 0.006, dz * 0.5 - 0.05), 0.0035, 0.17,
			Mats.std([Color(0.78, 0.6, 0.12), Color(0.5, 0.1, 0.08)][k], 0.55))
		pen.rotation = Vector3(PI / 2, 0, 0)
		pen.rotation.y = PI / 2 + rng.randf_range(-0.15, 0.15)
	Geo.box(top, Vector3(0.11, 0.008, dz * 0.5 - 0.06), Vector3(0.05, 0.016, 0.025), Mats.std(Color(0.8, 0.55, 0.5), 0.7), false, 0.3)
	OfficeKit.clutter(desk_drawers[1].inside, rng, desk_drawers[1].size.x, desk_drawers[1].size.z)
	var low := desk_drawers[2].inside
	OfficeKit.paper_stack(low, Vector3(-0.02, 0.0, 0.08), 9, 0.08)
	Geo.box(low, Vector3(0.0, 0.082, 0.06), Vector3(0.23, 0.01, 0.31), Mats.std(Color(0.62, 0.48, 0.28), 0.8), false, 0.25)


## A dark bar pull (two posts and the bar) on a drawer front, `c` = the front's face.
static func _bar_pull(h: Node3D, c: Vector3, m: Material) -> void:
	Geo.box(h, c + Vector3(0, 0, 0.022), Vector3(0.12, 0.012, 0.012), m, false)
	for sx: float in [-1.0, 1.0]:
		Geo.box(h, c + Vector3(sx * 0.052, 0, 0.011), Vector3(0.01, 0.01, 0.022), m, false)


## On the photo desk: the green banker's lamp at the back (its warm light), the beige phone on the left, the three-tier
## wire letter tray on the right with a framed photo before it, a glass with a little whisky, a notepad and a pen, a
## spread of typed papers on the right, a tape dispenser and a cigarette pack.
static func _photo_desk_things(h: Node3D, rng: RandomNumberGenerator, k: int) -> void:
	var top := OfficeKit.DESK_H
	_bankers_lamp(h, Vector3(0.02 if k == 0 else -0.12, top, -0.22), rng.randf_range(-0.08, 0.08))
	OfficeKit.phone(h, Vector3(-0.42, top, -0.2), 0.3 + rng.randf_range(-0.1, 0.1), false)
	if OfficeKit.prop_model(h, "doc_tray", Vector3(0.56, top, -0.2), -0.05, OfficeKit.DOC_TRAY_S) == null:   # the user's tray model
		for tier in 3:
			_wire_tray(h, Vector3(0.56, top + tier * 0.075, -0.2 + tier * 0.02), -0.05, Vector3(0.26, 0.06, 0.32), rng)
		var wire := Mats.std(Color(0.06, 0.06, 0.06), 0.45, 0.6)
		for p: Vector2 in [Vector2(0.44, -0.35), Vector2(0.68, -0.35), Vector2(0.44, -0.05), Vector2(0.68, -0.05)]:
			Geo.box(h, Vector3(p.x, top + 0.12, p.y), Vector3(0.006, 0.24, 0.006), wire, false)
	# the framed photo, leaning back, facing the sitter
	var fr := Node3D.new()
	h.add_child(fr)
	fr.position = Vector3(0.34, top, -0.3)
	fr.rotation = Vector3(-0.18, -0.35, 0)
	Geo.box(fr, Vector3(0, 0.085, 0), Vector3(0.13, 0.17, 0.014), Mats.std(Color(0.12, 0.09, 0.07), 0.5), false)
	Geo.box(fr, Vector3(0, 0.085, 0.0075), Vector3(0.1, 0.14, 0.002), Mats.std(Color(0.42, 0.4, 0.36), 0.3), false)
	# a glass with a little whisky, a notepad with a pen, papers, a tape dispenser, a cigarette pack
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.8, 0.84, 0.82, 0.35)
	glass.roughness = 0.05
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Geo.cyl(h, Vector3(0.1, top + 0.045, -0.12), 0.032, 0.09, glass)
	Geo.cyl(h, Vector3(0.1, top + 0.016, -0.12), 0.028, 0.03, Mats.std(Color(0.45, 0.22, 0.05), 0.1))
	Geo.box(h, Vector3(-0.02, top + 0.006, 0.12), Vector3(0.2, 0.012, 0.28), Mats.std(Color(0.84, 0.8, 0.62), 0.85), false, 0.12)
	var pen := Geo.cyl(h, Vector3(0.12, top + 0.016, 0.1), 0.004, 0.14, Mats.std(Color(0.08, 0.08, 0.1), 0.4))
	pen.rotation = Vector3(PI / 2, 0.5, 0)
	OfficeKit.paper_stack(h, Vector3(0.48, top, 0.16), rng.randi_range(3, 6), -0.2 + rng.randf_range(-0.1, 0.1))
	var sheets: Array = []
	for s: Array in [[Vector3(0.36, top + 0.0006, 0.08), 0.4, 0.0], [Vector3(0.6, top + 0.0012, 0.05), -0.25, 2.0]]:
		var b := Basis(Vector3.UP, float(s[1])) * Basis(Vector3.RIGHT, -PI / 2)
		sheets.append([Transform3D(b * Basis.from_scale(Vector3(0.21, 0.297, 0.0012)), s[0]), Color(0.86, 0.84, 0.76), Color(float(s[2]), rng.randf(), 0, 0)])
	_sheets(h, sheets)
	Geo.box(h, Vector3(-0.5, top + 0.025, 0.02), Vector3(0.12, 0.05, 0.06), Mats.std(Color(0.1, 0.1, 0.12), 0.4), false, 0.3)
	Geo.box(h, Vector3(-0.32, top + 0.012, 0.06), Vector3(0.09, 0.024, 0.055), Mats.std(Color(0.78, 0.36, 0.12), 0.55), false, -0.2)


## A banker's lamp: a round brass foot, a stem, a bar yoke and a green glass shade along X, warm light down out of it.
static func _bankers_lamp(parent: Node3D, pos: Vector3, rot: float) -> void:
	var h := Node3D.new()
	parent.add_child(h)
	h.position = pos
	h.rotation.y = rot
	# the user's desk lamp model in its place (2026-12-13: "책상에 있는 전등? 조명들 이 에셋으로 바꿔줘"), the same warm
	# light out of its shade
	var mouth := OfficeKit.lamp_model(h)
	if mouth != Vector3.ZERO:
		Geo.sphere(h, mouth + Vector3(0, 0.012, -0.012), 0.022, Mats.emissive(Color(1.0, 0.85, 0.6), 2.4))
		_bankers_light(h, mouth + Vector3(0, -0.01, 0.0), mouth + Vector3(0, -0.04, 0.03))
		return
	var brass: Material = _m.brass
	Geo.cyl(h, Vector3(0, 0.012, 0), 0.075, 0.024, brass)
	Geo.cyl(h, Vector3(0, 0.032, 0), 0.035, 0.018, brass)
	Geo.cyl(h, Vector3(0, 0.19, 0), 0.007, 0.32, brass)
	Geo.box(h, Vector3(0, 0.35, 0.02), Vector3(0.012, 0.012, 0.05), brass, false)
	var green := Mats.std(Color(0.04, 0.22, 0.12), 0.12, 0.05)
	var shade := Geo.cyl(h, Vector3(0, 0.33, 0.05), 0.062, 0.29, green, false, 24)
	shade.rotation.z = PI / 2
	shade.scale = Vector3(1.0, 1.0, 0.72)
	for sx: float in [-1.0, 1.0]:
		var cap := Geo.cyl(h, Vector3(sx * 0.147, 0.33, 0.05), 0.064, 0.008, brass, false, 24)
		cap.rotation.z = PI / 2
		cap.scale = Vector3(1.0, 1.0, 0.72)
	Geo.box(h, Vector3(0, 0.29, 0.05), Vector3(0.26, 0.004, 0.07), Mats.emissive(Color(1.0, 0.85, 0.6), 2.4), false)
	_bankers_light(h, Vector3(0, 0.28, 0.06), Vector3(0, 0.26, 0.08))


## The desk lamp's warm light: a spot down out of its shade at `at`, a little glow round `glow_at`.
static func _bankers_light(h: Node3D, at: Vector3, glow_at: Vector3) -> void:
	var s := SpotLight3D.new()
	h.add_child(s)
	s.position = at
	s.rotation.x = -PI / 2 - 0.25                        # down and a little toward the sitter
	s.light_color = Color(1.0, 0.8, 0.55)
	s.light_energy = 2.6 if PANELS_LIT else 3.6
	s.spot_range = 2.2 if PANELS_LIT else 3.0
	s.spot_angle = 62.0
	s.spot_attenuation = 0.9
	s.spot_angle_attenuation = 1.3
	s.light_specular = 0.35
	s.light_volumetric_fog_energy = 0.2
	var o := OmniLight3D.new()
	h.add_child(o)
	o.position = glow_at
	o.light_color = Color(1.0, 0.8, 0.55)
	o.light_energy = 0.3 if PANELS_LIT else 0.5
	o.omni_range = 1.8 if PANELS_LIT else 2.8
	o.light_volumetric_fog_energy = 0.15


## The photo's chair (its sitter faces +Z, turned `yaw`): a brown leather swivel chair on a chrome four-star base with
## glides, a column, a slung seat and tall back held in chrome side rails, chrome arms with black pads.
static func _leather_chair(room: Node3D, at: Vector3, yaw: float) -> void:
	var h := Node3D.new()
	room.add_child(h)
	h.position = at
	h.rotation.y = yaw
	var chrome := Mats.std(Color(0.66, 0.66, 0.64), 0.2, 0.95)
	var black := Mats.std(Color(0.05, 0.05, 0.05), 0.5, 0.2)
	var leather := Mats.std(Color(0.28, 0.14, 0.07), 0.48)
	for i in 4:
		var a := i * TAU / 4.0 + PI / 4.0
		Geo.box(h, Vector3(cos(a) * 0.17, 0.04, sin(a) * 0.17), Vector3(0.34, 0.025, 0.04), chrome, false, -a)
		Geo.cyl(h, Vector3(cos(a) * 0.33, 0.014, sin(a) * 0.33), 0.022, 0.028, black)
	Geo.cyl(h, Vector3(0, 0.2, 0), 0.024, 0.32, chrome)
	Geo.box(h, Vector3(0, 0.37, 0), Vector3(0.18, 0.04, 0.2), black, false)
	# the seat, the back (leaning back), the chrome side rails that hold them, the arms
	Geo.box(h, Vector3(0, 0.44, 0.02), Vector3(0.46, 0.07, 0.46), leather, false, 0.0, 0.03)
	var back := Geo.box(h, Vector3(0, 0.76, -0.22), Vector3(0.44, 0.52, 0.06), leather, false, 0.0, 0.03)
	back.rotation.x = -0.16
	for sx: float in [-1.0, 1.0]:
		Geo.box(h, Vector3(sx * 0.245, 0.43, 0.02), Vector3(0.02, 0.03, 0.48), chrome, false)
		var rail := Geo.box(h, Vector3(sx * 0.235, 0.76, -0.24), Vector3(0.02, 0.56, 0.025), chrome, false)
		rail.rotation.x = -0.16
		Geo.box(h, Vector3(sx * 0.27, 0.65, 0.02), Vector3(0.04, 0.025, 0.3), black, false, 0.0, 0.01)
		Geo.box(h, Vector3(sx * 0.27, 0.55, 0.14), Vector3(0.016, 0.2, 0.016), chrome, false)
		Geo.box(h, Vector3(sx * 0.27, 0.55, -0.1), Vector3(0.016, 0.2, 0.016), chrome, false)
	Geo.blocker(h, Vector3(0, 0.45, 0), Vector3(0.6, 0.9, 0.6))


## A square bottle of dark glass with a black cap and a pale label, standing at `p`.
static func _bottle(parent: Node3D, p: Vector3, rot: float) -> void:
	var b := Geo.box(parent, p + Vector3(0, 0.08, 0), Vector3(0.075, 0.16, 0.075), Mats.std(Color(0.1, 0.07, 0.03), 0.08, 0.0), false, rot)
	Geo.box(b, Vector3(0, 0.0, 0.0385), Vector3(0.06, 0.07, 0.002), Mats.std(Color(0.12, 0.12, 0.12), 0.6), false)
	Geo.cyl(b, Vector3(0, 0.1, 0), 0.016, 0.04, Mats.std(Color(0.1, 0.07, 0.03), 0.08, 0.0))
	Geo.cyl(b, Vector3(0, 0.13, 0), 0.017, 0.025, Mats.std(Color(0.04, 0.04, 0.04), 0.5))


## A wire tray (black wire, `s` = width, height, depth) facing +Z turned `rot`, a pile of magazines and a newspaper in it.
static func _wire_tray(parent: Node3D, pos: Vector3, rot: float, s: Vector3, rng: RandomNumberGenerator) -> void:
	var h := Node3D.new()
	parent.add_child(h)
	h.position = pos
	h.rotation.y = rot
	var t := 0.004
	var xf: Array = []
	for y: float in [t * 0.5, s.y * 0.5, s.y - t * 0.5]:
		for sz: float in [-1.0, 1.0]:
			xf.append(_xf(Vector3(0, y, sz * (s.z * 0.5)), Vector3(s.x, t, t)))
		for sx: float in [-1.0, 1.0]:
			xf.append(_xf(Vector3(sx * (s.x * 0.5), y, 0), Vector3(t, t, s.z)))
	var n := int(s.z / 0.035)
	for i in n + 1:
		var z := -s.z * 0.5 + s.z * i / n
		xf.append(_xf(Vector3(0, t * 0.5, z), Vector3(s.x, t * 0.7, t * 0.7)))
		for sx: float in [-1.0, 1.0]:
			xf.append(_xf(Vector3(sx * (s.x * 0.5), s.y * 0.5, z), Vector3(t * 0.7, s.y, t * 0.7)))
	var m := int(s.x / 0.035)
	for i in m + 1:
		var x := -s.x * 0.5 + s.x * i / m
		for sz: float in [-1.0, 1.0]:
			xf.append(_xf(Vector3(x, s.y * 0.5, sz * (s.z * 0.5)), Vector3(t * 0.7, s.y, t * 0.7)))
	_multi(h, BoxMesh.new(), _m.wire, xf)
	# magazines and a folded newspaper on top
	var sheets: Array = []
	var y := t + 0.002
	for k in rng.randi_range(4, 6):
		var th := rng.randf_range(0.004, 0.009)
		var sz := Vector2(minf(s.x - 0.025, 0.21), minf(s.z - 0.03, 0.29))
		var b := Basis(Vector3.UP, rng.randf_range(-0.08, 0.08)) * Basis(Vector3.RIGHT, -PI / 2)
		var col: Color = [Color(0.72, 0.7, 0.64), Color(0.55, 0.35, 0.28), Color(0.3, 0.38, 0.5), Color(0.78, 0.74, 0.62)][rng.randi() % 4]
		sheets.append([Transform3D(b * Basis.from_scale(Vector3(sz.x, sz.y, th)), Vector3(rng.randf_range(-0.01, 0.01), y + th * 0.5, rng.randf_range(-0.01, 0.01))),
			col, Color(1.0, rng.randf(), 0, 0)])
		y += th + 0.0004
	_sheets(h, sheets)


## Sheets drawn with the notice paper (a unit box each, its print on its local +Z face): [Transform3D, Color (sRGB),
## Color (kind, seed)] — kind 0 a typed notice, 1 a poster or cutting, 2 a handwritten slip, 3 a ticket or form.
static func _sheets(parent: Node3D, sheets: Array) -> void:
	var xf: Array = []
	var cols: Array = []
	var cus: Array = []
	for s: Array in sheets:
		xf.append(s[0])
		cols.append(s[1])
		cus.append(s[2])
	var mm := _multi(parent, BoxMesh.new(), _m.notice, xf, cols, cus)
	mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The screen behind the desk standing in for the photo's wall: posts on feet, a wood dado of raised panels to desk
## height, cream board above it covered in pinned notices, cuttings, slips and tickets, a wire across its top with
## papers hanging from it on bulldog clips. `w` wide, its face toward +Z, its middle at `c` (floor).
static func _notice_screen(room: Node3D, c: Vector3, w: float, rng: RandomNumberGenerator) -> void:
	var h := Node3D.new()
	room.add_child(h)
	h.name = "NoticeScreen"
	h.position = c
	var ht := 1.56
	var iw := w - 0.09
	for sx: float in [-1.0, 1.0]:
		_wood(h, Vector3(sx * (w * 0.5 - 0.0225), (ht - 0.03) * 0.5, 0), Vector3(0.045, ht - 0.03, 0.045), false, 40 + int(sx))   # (up to the cap)
		_wood(h, Vector3(sx * (w * 0.5 - 0.0225), 0.0175, -0.005), Vector3(0.06, 0.035, 0.15), false, 43 + int(sx))
	_wood(h, Vector3(0, 0.43, 0), Vector3(iw, 0.7, 0.02), true, 45)
	for k in 3:
		var px := -iw * 0.5 + iw * (k + 0.5) / 3.0
		for f: float in [1.0, -1.0]:
			var pn := Geo.box(h, Vector3(px, 0.43, f * 0.0125), Vector3(iw / 3.0 - 0.07, 0.52, 0.005), _m.wood_x, false)
			pn.set_instance_shader_parameter("seed", float(k) * 1.7 + f)
	var rail := Geo.box(h, Vector3(0, 0.795, 0), Vector3(iw, 0.03, 0.034), _m.wood_x, false)
	rail.set_instance_shader_parameter("seed", 4.4)
	var skirt := Geo.box(h, Vector3(0, 0.085, 0), Vector3(iw, 0.05, 0.03), _m.wood_x, false)
	skirt.set_instance_shader_parameter("seed", 5.1)
	Geo.box(h, Vector3(0, 1.16, 0), Vector3(iw, 0.7, 0.015), Mats.std(Color(0.72, 0.67, 0.54), 0.9), false)
	var cap := Geo.box(h, Vector3(0, ht - 0.015, 0), Vector3(w, 0.03, 0.06), _m.wood_x, false)
	cap.set_instance_shader_parameter("seed", 6.3)
	Geo.blocker(h, Vector3(0, ht * 0.5, 0), Vector3(w, ht, 0.06))
	# pinned up on the board: notices, cuttings, slips and tickets, a little overlapping, a pin or two in each
	var sheets: Array = []
	var pins: Array = []
	var cols := [Color(0.86, 0.83, 0.72), Color(0.8, 0.74, 0.6), Color(0.88, 0.86, 0.8), Color(0.76, 0.7, 0.55), Color(0.84, 0.76, 0.62)]
	var placed := 0
	var x := -iw * 0.5 + 0.03
	var k := 0
	while x < iw * 0.5 - 0.1 and placed < 14:
		var kind := rng.randi() % 4
		var sw := rng.randf_range(0.1, 0.16) if kind >= 2 else rng.randf_range(0.15, 0.24)
		var sh := rng.randf_range(0.1, 0.16) if kind >= 2 else rng.randf_range(0.2, 0.33)
		sw = minf(sw, iw * 0.5 - 0.02 - x)
		for row in 2:
			var top := 1.36 - row * rng.randf_range(0.24, 0.3) - rng.randf_range(0.0, 0.04)
			if top - sh < 0.84 or rng.randf() < 0.2:
				continue
			var a := rng.randf_range(-0.05, 0.05)
			var cxy := Vector3(x + sw * 0.5, top - sh * 0.5, 0.0081 + k * 0.0013)
			sheets.append([Transform3D(Basis(Vector3.BACK, a) * Basis.from_scale(Vector3(sw, sh, 0.0012)), cxy), cols[rng.randi() % cols.size()],
				Color(float(kind), rng.randf(), 0, 0)])
			pins.append(cxy + Basis(Vector3.BACK, a) * Vector3(0, sh * 0.5 - 0.015, 0))
			if sw > 0.17:
				pins.append(cxy + Basis(Vector3.BACK, a) * Vector3(0, -sh * 0.5 + 0.015, 0))
			k += 1
			placed += 1
		x += sw * rng.randf_range(0.7, 0.95)
	# the wire across the top and the papers hanging from it on bulldog clips
	var wy := ht - 0.075
	var wz := 0.035
	var wire := Geo.cyl(h, Vector3(0, wy, wz), 0.0016, w - 0.06, _m.wire, false, 6)
	wire.rotation.z = PI / 2
	var clip := Mats.std(Color(0.05, 0.05, 0.055), 0.35, 0.6)
	var hx := -iw * 0.5 + 0.06
	while hx < iw * 0.5 - 0.08:
		var sw := rng.randf_range(0.13, 0.2)
		var sh := rng.randf_range(0.18, 0.28)
		var a := rng.randf_range(-0.04, 0.04)
		var cxy := Vector3(hx + sw * 0.5, wy - 0.012 - sh * 0.5, wz + 0.004 + rng.randf_range(0.0, 0.004))
		sheets.append([Transform3D(Basis(Vector3.BACK, a) * Basis(Vector3.RIGHT, 0.05) * Basis.from_scale(Vector3(sw, sh, 0.0012)), cxy),
			cols[rng.randi() % cols.size()], Color(float([0, 1, 3][rng.randi() % 3]), rng.randf(), 0, 0)])
		var bc := Vector3(hx + sw * 0.5, wy - 0.008, wz + 0.007)
		Geo.box(h, bc, Vector3(0.042, 0.032, 0.012), clip, false)
		Geo.box(h, bc + Vector3(0, 0.022, 0.0), Vector3(0.03, 0.002, 0.014), Mats.get_mat("metal"), false)
		hx += sw + rng.randf_range(0.015, 0.05)
	_sheets(h, sheets)
	var pin_m := [Mats.std(Color(0.7, 0.06, 0.05), 0.3), Mats.std(Color(0.85, 0.84, 0.8), 0.3), Mats.std(Color(0.1, 0.2, 0.55), 0.3)]
	for p: Vector3 in pins:
		var pn := Geo.cyl(h, p + Vector3(0, 0, 0.004 + 0.004), 0.0055, 0.008, pin_m[rng.randi() % pin_m.size()], false, 8)
		pn.rotation.x = PI / 2


## The tall filing cabinet's fan (an old desk fan in dark green enamel): a round foot, a neck, the motor, a wire cage
## round brass blades; facing +Z turned `rot`.
static func _old_fan(parent: Node3D, pos: Vector3, rot: float) -> void:
	var h := Node3D.new()
	parent.add_child(h)
	h.position = pos
	h.rotation.y = rot
	var enamel := Mats.std(Color(0.1, 0.14, 0.11), 0.3, 0.35)
	Geo.cyl(h, Vector3(0, 0.015, 0), 0.085, 0.03, enamel, false, 20)
	Geo.cyl(h, Vector3(0, 0.1, -0.01), 0.013, 0.16, enamel)
	var head := Node3D.new()
	h.add_child(head)
	head.position = Vector3(0, 0.22, 0)
	head.rotation.x = 0.08
	var motor := Geo.cyl(head, Vector3(0, 0, -0.065), 0.055, 0.1, enamel, false, 20)
	motor.rotation.x = PI / 2
	var cage: Array = []
	for k in 2:
		var tm := TorusMesh.new()
		tm.inner_radius = 0.128
		tm.outer_radius = 0.136
		var r := MeshInstance3D.new()
		r.mesh = tm
		r.material_override = _m.wire
		head.add_child(r)
		r.rotation.x = PI / 2
		r.position.z = 0.03 - k * 0.06
		cage.append(r)
	for i in 8:
		var sp := Geo.box(head, Vector3(0, 0, 0.03), Vector3(0.264, 0.003, 0.003), _m.wire, false)
		sp.rotation.z = i * PI / 8
	var brass := Mats.std(Color(0.62, 0.47, 0.22), 0.3, 0.75)
	for i in 4:
		var b := Node3D.new()
		head.add_child(b)
		b.rotation.z = i * TAU / 4 + 0.3
		Geo.box(b, Vector3(0, 0.065, 0.0), Vector3(0.07, 0.1, 0.003), brass, false).rotation.y = 0.3
	Geo.cyl(head, Vector3(0, 0, 0.004), 0.018, 0.02, brass).rotation.x = PI / 2


## A teapot in brown glaze on its base at `pos`, its spout toward local +X turned `rot`.
static func _teapot(parent: Node3D, pos: Vector3, rot: float) -> void:
	var h := Node3D.new()
	parent.add_child(h)
	h.position = pos
	h.rotation.y = rot
	var glaze := Mats.std(Color(0.26, 0.12, 0.06), 0.16, 0.0)
	var body := Geo.sphere(h, Vector3(0, 0.065, 0), 0.075, glaze)
	body.scale = Vector3(1.0, 0.82, 1.0)
	Geo.cyl(h, Vector3(0, 0.008, 0), 0.05, 0.016, glaze)
	Geo.cyl(h, Vector3(0, 0.124, 0), 0.042, 0.012, glaze)
	Geo.sphere(h, Vector3(0, 0.138, 0), 0.013, glaze)
	_cable(h, [Vector3(0.06, 0.05, 0), Vector3(0.1, 0.075, 0), Vector3(0.125, 0.11, 0), Vector3(0.135, 0.125, 0)], 0.011, glaze)
	_cable(h, [Vector3(-0.06, 0.1, 0), Vector3(-0.105, 0.105, 0), Vector3(-0.118, 0.07, 0), Vector3(-0.1, 0.04, 0), Vector3(-0.065, 0.035, 0)], 0.008, glaze)


## A box of the desk's wood (old_wood.gdshader, real size): its grain up its local y, or along x when `along_x`.
static func _wood(parent: Node3D, c: Vector3, s: Vector3, along_x: bool, seed_n: int) -> MeshInstance3D:
	var mi := Geo.box(parent, c, s, _m.wood_x if along_x else _m.wood, false)
	mi.set_instance_shader_parameter("seed", float(seed_n) * 0.137)
	return mi


# --------------------------------------------------------------------------------------------
## On the floor (the first photo): open cartons at the west rack's foot (papers in them), a closed one before the east
## rack, archive boxes and cartons against the north wall east of the files, loose sheets.
static func _floor_things(room: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2468
	_open_carton(Vector3(-11.09, 0, -26.5), Vector3(0.42, 0.36, 0.52), 0.06, CARD[0], rng)
	_open_carton(Vector3(-11.06, 0, -31.8), Vector3(0.4, 0.32, 0.48), -0.1, CARD[3], rng)
	Geo.blocker(room, Vector3(-11.09, 0.18, -26.5), Vector3(0.44, 0.36, 0.54))
	Geo.blocker(room, Vector3(-11.06, 0.16, -31.8), Vector3(0.42, 0.32, 0.5))
	var s := Vector3(0.42, 0.34, 0.5)
	_carton(Vector3(-9.0, s.y * 0.5, -31.35), s, -1.0, 0.18, CARD[2], 0.0, rng)
	Geo.blocker(room, Vector3(-9.0, s.y * 0.5, -31.35), s + Vector3(0.1, 0, 0.1))
	for p: Vector3 in [Vector3(-10.7, 0, -26.9), Vector3(-10.6, 0, -32.3), Vector3(-9.6, 0, -30.6)]:
		for k in 3:
			var sh := Geo.box(room, p + Vector3(rng.randf_range(-0.15, 0.15), 0.0058 + k * 0.0006, rng.randf_range(-0.2, 0.2)),
				Vector3(0.21, 0.001, 0.297), _m.paper, false)
			sh.rotation.y = rng.randf() * TAU


## An open carton standing at `c` (its foot), `s` (x, high, z): four walls and a bottom of board, its four flaps
## folded out and hanging, papers and folders inside.
static func _open_carton(c: Vector3, s: Vector3, yaw: float, col: Color, rng: RandomNumberGenerator) -> void:
	var b := Basis(Vector3.UP, yaw)
	var t := 0.006
	var parts: Array = []                                   # [centre, basis (scaled)]
	for sx: float in [-1.0, 1.0]:
		parts.append([Vector3(sx * (s.x * 0.5 - t * 0.5), s.y * 0.5, 0), Basis.from_scale(Vector3(t, s.y, s.z))])
	for sz: float in [-1.0, 1.0]:
		parts.append([Vector3(0, s.y * 0.5, sz * (s.z * 0.5 - t * 0.5)), Basis.from_scale(Vector3(s.x - 2.0 * t, s.y, t))])
	parts.append([Vector3(0, t * 0.5, 0), Basis.from_scale(Vector3(s.x - 2.0 * t, t, s.z - 2.0 * t))])
	# the flaps: hinged on the top edges, swung out past upright (θ from closed)
	for sx: float in [-1.0, 1.0]:
		var th := rng.randf_range(1.9, 2.6)
		var l := s.x * 0.5
		var rot := Basis(Vector3(0, 0, 1), -sx * th)
		parts.append([Vector3(sx * s.x * 0.5, s.y, 0) + rot * Vector3(-sx * l * 0.5, 0, 0), rot * Basis.from_scale(Vector3(l, t, s.z - 0.01))])
	for sz: float in [-1.0, 1.0]:
		var th := rng.randf_range(1.8, 2.5)
		var l := s.z * 0.5
		var rot := Basis(Vector3(1, 0, 0), sz * th)
		parts.append([Vector3(0, s.y, sz * s.z * 0.5) + rot * Vector3(0, 0, -sz * l * 0.5), rot * Basis.from_scale(Vector3(s.x - 0.01, t, l))])
	for p: Array in parts:
		_cartons.append([Transform3D(b * (p[1] as Basis), c + b * (p[0] as Vector3)), col.darkened(rng.randf_range(0.0, 0.08)), Color(2.0, rng.randf(), 0, 0)])
	# inside: bundles of paper and a folder, below the rim
	for k in 3:
		var ps := Vector3(s.x * 0.36, rng.randf_range(0.04, 0.07), s.z * 0.28)
		var pc := Vector3(rng.randf_range(-0.04, 0.04), s.y - 0.09 - k * 0.07, -s.z * 0.25 + k * s.z * 0.25)
		var pal: Color = [Color(0.76, 0.74, 0.68), Color(0.7, 0.58, 0.36), Color(0.72, 0.7, 0.64)][k]
		_cartons.append([Transform3D(b * Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)) * Basis.from_scale(ps), c + b * pc), pal, Color(2.0, rng.randf(), 0, 0)])


# --------------------------------------------------------------------------------------------
## Rectangular surface panels on the slab (the first photo's one light): down the middle aisle, the shelving aisles,
## across the aisle by the door, over the work corner, over the desk's bay; a few dead. Each lit one throws a light
## down (most of them shadowed); the desk lamp warms the desk (_desk_bay). A faint cold fill for the dark between.
static func _lights(room: Node3D) -> void:
	var lit := Mats.emissive(LAMP, 2.0, Color(0.9, 0.94, 1.0))
	var dim_m := Mats.emissive(LAMP, 0.9, Color(0.9, 0.94, 1.0))
	var i := -1
	var dead := Mats.std(Color(0.5, 0.51, 0.52), 0.3)
	var zb := (ROW_Z - BAYS * BAY + ROOM.position.y) * 0.5
	# [x, z, along x?, lit, shadowed]
	for f: Array in [[FAR_DOOR_X, -24.3, false, true, true], [FAR_DOOR_X, -28.6, false, true, true], [FAR_DOOR_X, -32.9, false, true, true],
			[AISLES[1], -25.6, false, true, true], [AISLES[2], -24.6, false, true, false], [AISLES[2], -28.0, false, false, false],
			[AISLES[3], -26.4, false, true, true], [AISLES[3], -31.4, false, false, false], [AISLES[4], -24.2, false, false, false],
			[AISLES[4], -29.0, false, true, true], [DESK_S.x, (DESK_S.z + DESK_N.z) * 0.5, true, true, true],
			[-7.0, -22.4, true, true, false], [-3.2, -22.4, true, true, false], [-6.4, zb, true, true, false], [-2.6, zb, true, false, false]]:
		i += 1
		var dim: bool = not PANELS_LIT and f[3] and i in DIM_PANELS
		var g := DIM_GAIN if dim else 1.0
		var at := Vector3(f[0], HT, f[1])
		var p := Node3D.new()
		room.add_child(p)
		p.position = at
		p.rotation.y = PI / 2 if f[2] else 0.0
		Geo.box(p, Vector3(0, -0.03, 0), Vector3(0.62, 0.06, 1.22), _m.alu, false)
		Geo.box(p, Vector3(0, -0.062, 0), Vector3(0.56, 0.006, 1.16), dim_m if dim else (lit if f[3] and PANELS_LIT else dead), false)
		if not f[3] or not (PANELS_LIT or dim):
			continue
		if f[4]:
			var s := SpotLight3D.new()
			room.add_child(s)
			s.position = at - Vector3(0, 0.1, 0)
			s.rotation.x = -PI / 2
			s.light_color = LAMP
			s.light_energy = 4.6 * g
			s.spot_range = 7.0
			s.spot_angle = 64.0
			s.spot_angle_attenuation = 0.95
			s.shadow_enabled = true
			s.shadow_blur = 1.5
			s.light_volumetric_fog_energy = 0.45
		var o := OmniLight3D.new()
		room.add_child(o)
		o.position = at - Vector3(0, 0.3, 0)
		o.light_color = LAMP
		o.light_energy = (0.75 if f[4] else 0.9) * g
		o.omni_range = 3.6 if f[4] else 4.4
		o.light_specular = 0.0
		o.light_volumetric_fog_energy = 0.0
	# the far door, washed from the panel near it (the first photo: the door at the end stands in the light)
	if PANELS_LIT:
		var wash := OmniLight3D.new()
		room.add_child(wash)
		wash.position = Vector3(FAR_DOOR_X, 2.7, ROOM.position.y + 1.1)
		wash.light_color = LAMP
		wash.light_energy = 0.7
		wash.omni_range = 3.4
		wash.light_specular = 0.2
		wash.light_volumetric_fog_energy = 0.0
	var fill := OmniLight3D.new()
	room.add_child(fill)
	fill.position = Vector3(ROOM.get_center().x, HT - 0.4, ROOM.get_center().y)
	fill.light_color = Color(0.6, 0.68, 0.76)
	fill.light_energy = 0.6 if PANELS_LIT else 0.9
	fill.omni_range = 11.0 if PANELS_LIT else 12.0
	if not PANELS_LIT:
		fill.omni_attenuation = 0.3                      # (flat: just enough to make out the shelves in the dark)
	fill.light_specular = 0.0
	fill.light_volumetric_fog_energy = 0.0


## A little haze in the air (the first photo's dim air): a fog volume the size of the room, cold grey; the panels'
## cones show in it.
static func _haze(room: Node3D) -> void:
	var fm := FogMaterial.new()
	fm.density = HAZE
	fm.albedo = Color(0.6, 0.66, 0.7)
	fm.height_falloff = 0.15
	fm.edge_fade = 0.06
	var fog := FogVolume.new()
	fog.name = "Haze"
	fog.size = Vector3(ROOM.size.x, HT, ROOM.size.y)
	fog.material = fm
	room.add_child(fog)
	fog.position = Vector3(ROOM.get_center().x, HT * 0.5, ROOM.get_center().y)


static func _reverb(room: Node3D) -> void:
	var a := Area3D.new()
	a.name = "Reverb_archive"
	a.collision_layer = Geo.LAYER_AUDIO
	a.collision_mask = 0
	a.monitoring = false
	a.priority = 2
	a.reverb_bus_enabled = true
	a.reverb_bus_name = "RevTight"
	a.reverb_bus_amount = 0.22
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(ROOM.size.x, HT, ROOM.size.y)
	cs.shape = box
	a.add_child(cs)
	room.add_child(a)
	a.position = Vector3(ROOM.get_center().x, HT * 0.5, ROOM.get_center().y)


## The OfficeKit pieces here (cabinets) wear weathered steel measured in world space; this far from the world's origin
## its hash shows blocks — they get copies measured from ServiceHall.ORIGIN.
static func _far_space(room: Node3D) -> void:
	var made := {}
	for mi: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		var sm := mi.material_override as ShaderMaterial
		if sm == null or sm.shader == null or not sm.shader.resource_path.ends_with("weathered.gdshader"):
			continue
		if sm.get_shader_parameter("local_space") == true:
			continue
		var wo = sm.get_shader_parameter("world_offset")
		if wo is Vector3 and wo != Vector3.ZERO:
			continue
		if not made.has(sm):
			var c := sm.duplicate() as ShaderMaterial
			c.set_shader_parameter("world_offset", ServiceHall.ORIGIN)
			made[sm] = c
		mi.material_override = made[sm]


# --------------------------------------------------------------------------------------------
## The door (the corridor's steel door in E's end wall): it opens into the room and stays as you leave it.
static func _door(hall: ServiceHall) -> void:
	var door: Dictionary = hall.doors_by["자료실"]
	hall.side_doors.erase(door)
	# lit from both sides: the corridors' lights and the room's own (its inside face was black)
	for v: VisualInstance3D in (door.root as Node).find_children("*", "VisualInstance3D", true, false):
		v.layers |= Geo.VIS_SEALED
	door["open"] = false
	var use := door.use as Interactable
	use.prompt = "문 열기"
	use.callback = func(): set_open(door, not door.open)
	# its name over the door, on the corridor side (user: "자료실은 문 위에 자료실이라고 표기해줘" — the only door out
	# here with a name: the others' plates were all taken off)
	var plate := Geo.box(hall, Vector3(DOOR_X, 2.44, DOOR_Z + 0.108), Vector3(0.62, 0.17, 0.016), Mats.std(Color(0.13, 0.14, 0.15), 0.4, 0.3), false)
	Geo.box(hall, Vector3(DOOR_X, 2.44, DOOR_Z + 0.1), Vector3(0.64, 0.19, 0.004), Mats.std(Color(0.55, 0.57, 0.57), 0.35, 0.6), false)
	Geo.fit(Geo.label(plate, "자료실", Vector3(0, 0, 0.0085), 0.0, 96, Color(0.93, 0.93, 0.9), 0.0016, false, "sign"), 0.5, 0.12)


static func set_open(door: Dictionary, open: bool) -> void:
	var root := door.root as Node3D
	if not open:
		# not on whoever stands in the doorway
		var p := root.get_tree().get_first_node_in_group("player") as Node3D
		if p:
			var q := root.global_transform.affine_inverse() * p.global_position
			if absf(q.x) < 0.55 and absf(q.z) < 0.6:
				return
	door.open = open
	(door.use as Interactable).prompt = "문 닫기" if open else "문 열기"
	(door.block as StaticBody3D).collision_layer = 0 if open else Geo.LAYER_WORLD
	var leaf: Node3D = door.leaf
	var tw := leaf.create_tween()
	tw.tween_property(leaf, "rotation:y", deg_to_rad(float(door.get("open_deg", -88.0))) if open else 0.0, 0.9 if open else 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if open else Tween.EASE_IN)
	Terminal.door_sound(open, root.global_position + Vector3(0, 1.0, 0), -8.0 if open else -13.5, 0.6)


# --------------------------------------------------------------------------------------------
## The MISSING posters (user 2026-12-12, their poster image: "이런 포스터를 자료실 곳곳에 붙여줘") taped up round the
## room: on the east wall by the cross aisle and over the work corner's pallets, on the steel cabinet's door, on the
## north wall beside the far door, on the south wall either side of the way in, and one pinned over the notices on the
## desk's screen. [where (room space, the poster's middle), facing (yaw: its front's +Z turned to face the room), roll,
## curl variant, tint].
const POSTERS := [
	[Vector3(-1.003, 1.58, -22.55), -PI / 2, 0.02, 0, 0],         # the east wall, by the cross aisle
	[Vector3(-2.05, 1.72, -21.715), PI, -0.035, 1, 1],          # the south wall, over the cross aisle
	[Vector3(-4.3, 1.5, -21.715), PI, 0.015, 2, 2],
	[Vector3(-7.42, 1.4, -35.397), 0.0, -0.05, 1, 0],          # the north wall, at the shelving's west end
	[Vector3(-8.3, 1.62, -35.397), 0.0, 0.03, 0, 1],            # beside the far door
	[Vector3(-9.55, 1.56, -21.715), PI, -0.025, 2, 2],
	[Vector3(-6.85, 1.5, -21.715), PI, 0.04, 1, 0],
]
const POSTER_SIZE := Vector2(0.4, 0.5)                    # the image's own proportions (1121 x 1403)
## [E] 자세히 보기 on any of them (user, 2026-12-13: "실종자 전단지 e누르면 자세히 보기 뜨는데 그거 누르면 플레이어가
## 혼잣말로 1987년도에 실종된 사람들에 관한 전단지 이다... 이렇게 뜨는걸로"): a thought, no more often than POSTER_GAP_MS.
const POSTER_THOUGHT := "……1987년도에 실종된 사람들에 관한 전단지이다."
const POSTER_GAP_MS := 3000
static var _poster_ms := -100000


static func poster_thought() -> void:
	var now := Time.get_ticks_msec()
	if now - _poster_ms < POSTER_GAP_MS:
		return
	_poster_ms = now
	Events.subtitle.emit("self", POSTER_THOUGHT, 3.6)


static func _posters(room: Node3D) -> void:
	var tex: Texture2D = load("res://assets/textures/level/poster_missing.png")
	if tex == null:
		return
	var tints := [Color(0.97, 0.96, 0.92), Color(0.92, 0.89, 0.8), Color(0.86, 0.84, 0.78)]   # newer .. yellowed
	var mats: Array = []
	for t: Color in tints:
		var m := StandardMaterial3D.new()
		m.albedo_texture = tex
		m.albedo_color = t
		m.roughness = 0.88
		m.cull_mode = BaseMaterial3D.CULL_DISABLED             # (a curled corner shows its back)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mats.append(m)
	var tape := StandardMaterial3D.new()
	tape.albedo_color = Color(0.92, 0.88, 0.72, 0.55)
	tape.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tape.roughness = 0.3
	for p: Array in POSTERS:
		_poster(room, Transform3D(Basis(Vector3.UP, p[1]) * Basis(Vector3.BACK, p[2]), p[0]), mats[p[4]], int(p[3]), tape, false)
	# the one pinned over the notices on the desk's screen (its board's front at the screen's middle + 7.5 mm)
	var sc := SCREEN_AT
	_poster(room, Transform3D(Basis(Vector3.BACK, -0.06) * Basis.from_scale(Vector3.ONE * 0.8), sc + Vector3(0.4, 1.16, 0.0075 + 0.012)),
		mats[1], 2, tape, true)


## One poster at `xf` (its middle; it faces +Z there), a little wavy and with a corner lifting (`curl` 0 bottom right,
## 1 top left, 2 bottom left), held by tape at its corners — or by two drawing pins (`pinned`).
static func _poster(room: Node3D, xf: Transform3D, mat: Material, curl: int, tape: Material, pinned: bool) -> void:
	var h := Node3D.new()
	h.name = "Poster"
	room.add_child(h)
	h.transform = xf
	var mi := MeshInstance3D.new()
	mi.mesh = _poster_mesh(curl)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.add_child(mi)
	var hw := POSTER_SIZE.x * 0.5
	var hh := POSTER_SIZE.y * 0.5
	var look := Interactable.create(h, Vector3(0, 0, 0.025), Vector3(POSTER_SIZE.x, POSTER_SIZE.y, 0.05), "자세히 보기", poster_thought)
	look.press_sound = ""
	if pinned:
		for cx: float in [-hw + 0.025, hw - 0.025]:
			Geo.sphere(h, Vector3(cx, hh - 0.025, 0.006), 0.006, Mats.std(Color(0.7, 0.08, 0.06), 0.3))
		return
	# tape over the corners (not the curled one: it came loose there)
	var corners := [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)]
	var loose: int = [3, 0, 2][curl]
	for i in 4:
		if i == loose:
			continue
		var c: Vector2 = corners[i]
		var t := Geo.box(h, Vector3(c.x * (hw - 0.012), c.y * (hh - 0.012), 0.0035), Vector3(0.06, 0.022, 0.0008), tape, false)
		t.rotation.z = c.x * c.y * 0.75


static var _poster_meshes := {}


## The poster's sheet facing +Z, POSTER_SIZE, its middle at the origin: a grid gently waving off the wall (never into
## it) with one corner peeling up (`curl`).
static func _poster_mesh(curl: int) -> ArrayMesh:
	if _poster_meshes.has(curl):
		return _poster_meshes[curl]
	var nx := 12
	var ny := 15
	var corner: Vector2 = [Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)][curl]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array = []
	for j in ny + 1:
		for i in nx + 1:
			var u := float(i) / nx
			var v := float(j) / ny
			var x := (u - 0.5) * POSTER_SIZE.x
			var y := (0.5 - v) * POSTER_SIZE.y
			var q := Vector2((u - 0.5) * 2.0, (0.5 - v) * 2.0)
			var wave := 0.0025 * (0.5 + 0.5 * sin(q.x * 2.3 + q.y * 1.7)) * (1.0 - absf(q.y) * 0.6)
			var d := maxf(0.0, (q.dot(corner) / 2.0) - 0.45) / 0.55            # 0 across most of it, 1 at that corner
			var lift := 0.045 * d * d
			pts.append([Vector3(x, y, 0.002 + wave + lift), Vector2(u, v)])
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i
			var quad := [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]
			for k in quad:
				st.set_uv(pts[k][1])
				st.add_vertex(pts[k][0])
	st.generate_normals()
	var m := st.commit()
	# the front must face +Z: flip the winding if the first normal came out the other way
	var arr := m.surface_get_arrays(0)
	var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	if nrm.size() > 0 and nrm[0].z < 0.0:
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in ny:
			for i in nx:
				var a := j * (nx + 1) + i
				var quad := [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]
				for k in quad:
					st.set_uv(pts[k][1])
					st.add_vertex(pts[k][0])
		st.generate_normals()
		m = st.commit()
	_poster_meshes[curl] = m
	return m
