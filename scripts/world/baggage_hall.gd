class_name BaggageHall
extends Node3D
## B1: the baggage handling hall (수하물 분류장) under the terminal. Built far below everything else (ORIGIN) in its own
## coordinates (north = -Z); its lights are its own (Terminal strips the sealed lift car out of them).
## RE-LAID ROUND THE CONTROL ROOM (2026-12-14, user: "지금 지하1층 루프는 좋은데 공간도 너무 넓고 공간 분리가 안되어있는거
## 같아. 동선도 복잡하고"; the user chose the plan "관제실을 가운데 두고 공간을 방으로 나눕니다"): 32 x 32 m, the same
## story loop in rooms you can tell apart, the lines never in your way.
##   South band (z SOUTH..0), entered from the lift and the stairs' door in the south wall:
##     - 입구 로비 (LOBBY): low (LOBBY_H) under the 2F deck (DECK); a wide opening in its north wall onto the sorting
##       floor; the stair up to the deck along its east side.
##     - 2층 라인 데스크: on the deck's north edge, the four lines' control panels (STATIONS), looking out over the
##       sorting floor.
##     - 수하물 관제실 (BhsZones.CONTROL) west of the lobby: a door into the lobby and one north onto the sorting floor.
##     - 동력반실 (MCC_ROOM) east of the lobby: the MCC lineup on its east wall, its door from the lobby.
##     - the storage room (BagStore) behind the west wall, its door at BagStore.DOOR_Z.
##   The sorting floor (z Z0..SOUTH): the four lines come in high through the far (north) wall, come down (FALL) to
##   working height, the east pair through the screening machine (EDS-2), the west pair through the tag reader (ATR),
##   turn (TURN_Z) and run out through the side walls past their scan stations. You walk along the strip between the
##   south band and the side runs, and up the aisle (WALK) between the pairs to the far door; behind the side runs are
##   the problem-bag area (north-west) and the handlers' corner (north-east), reached under the lines' high run.
## The look: rust, wet concrete, smoke, a dim factory's fluorescent light (_hall_env, _mats, _factory_light).

const ORIGIN := Vector3(-160, -360, 120)
const X0 := -14.0          # the west wall's inner face (the storage room is behind it)
const X1 := 18.0           # the east wall's (2026-12-14: was 26)
const Z0 := -32.0          # the far (north) wall's inner face (2026-12-14: was -45.725)
const Z1 := 0.0            # the south wall's inner face (the lift)
const SOUTH := -10.6       # the south band's north face: the control room, the lobby and the MCC room south of it
## The stairs' door in the south wall, east of the lift: the hall's side of the stairwell's B1 door
## (StairCore.doorway) — the way down from 4F by the stairs comes in here, straight off the stairs.
const STAIR_DOOR_X := 4.6
const VENT_X := -7.45        # the control room's vent, low in the south wall (its middle; 2026-12-12: B1 is left by it)
const VENT_W := 1.0
const VENT_H := 1.25         # (too low to stand in: you go through crouched, Player.CROUCH_HEIGHT 1.1)
const DUCT_LEN := 7.0        # the duct from the wall's outer face south to the shaft
const SHAFT := 1.5           # the shaft at its end (square), going up into the dark
const SHAFT_H := 11.0
const HT := 7.8            # the slab's underside
const WALL_T := 0.3
const EYE := Vector3(0, 1.65, -3.6)     # just out of the lift
const DECK_Y := 3.2                     # the 2F deck's floor
## The entrance lobby between the control room and the MCC room, low under the deck; its north wall has a wide
## opening (LOBBY_OPEN) onto the sorting floor.
const LOBBY := Rect2(-4.2, SOUTH, 13.2, -SOUTH)          # x -4.2..9.0
const LOBBY_H := DECK_Y - 0.25                          # its ceiling (the deck's underside)
const LOBBY_OPEN := Vector2(1.5, 7.5)                   # the opening in its north wall (x)
const DECK := LOBBY                                     # the deck over it (its floor at DECK_Y)
const MCC_ROOM := Rect2(9.0, SOUTH, X1 - 9.0, -SOUTH)   # the MCC room east of the lobby (x 9..18)
const MCC_H := DECK_Y + 1.1                              # its walls (the one by the deck is the deck's parapet)
const MCC_DOOR_Z := -8.8                                 # its door, in its west wall from the lobby
const STAIR_X := Vector2(7.75, 8.85)                     # the stair up to the deck, along the MCC room's west wall
const STAIR_Z := Vector2(-1.6, -6.3)                     # its foot, its top (rising north)
const STAIR_HOLE := Rect2(7.6, -6.3, 9.0 - 7.6, 5.0)     # the deck's hole over it
const LINES := [2.6, 6.7]               # the aisle's two yellow lines (their middles)
const PHOTO_EYE := Vector3(4.6, 1.6, -0.9)              # just in from the stairs' door, looking north through the opening
const COLUMNS := [                                       # the building's concrete columns (0.85 square)
	Vector2(-13.575, -9.3), Vector2(-13.575, -24.5),      # (against the west wall; the first in the control room's corner)
	Vector2(-2.25, -9.3),                                 # (the BHS column, in the lobby)
	Vector2(-2.25, -24.5), Vector2(11.6, -24.5),          # (behind the side runs)
	Vector2(17.575, -24.5),                               # (against the east wall)
]
const COL_ROWS := [-9.3, -24.5]
const COL_COLS := [-13.575, -2.25, 11.6, 17.575]
const COL := 0.85
const RED_X := -1.65                    # the red pipe, along the west of the aisle
const FIT_X := [-10.75, -6.5, 12.0, 15.5]                   # the fittings' grid (none over the lines)
const FIT_Z := [-6.0, -14.0, -21.0, -28.0]
const FIT_Y := 6.0
const DEAD := [Vector2i(0, 3), Vector2i(3, 2)]              # [column, row] of the dead fittings
const SHADOWED := [Vector2i(1, 1), Vector2i(2, 1)]
const LIGHT := Color(0.8, 0.97, 0.93)   # the photo's tubes: cold, a little green
const FIT_ENERGY := 5.5
const FIT_RANGE := 13.0
const BEACON := Color(1.0, 0.38, 0.06)
## B1 AS A DIM FACTORY (2026-12-14, user: "빨간 불빛이 아니라 그냥 좀 어두운 공장 분위기 였으면 좋겠어"; replaces the red of
## 2026-12-11): once the hall is built, _factory_light turns every white light in it — the zones' and the bag store's
## too, not the lift car's (it must match the 4F car you are carried from) nor what only a lens sees — the colour of
## old fluorescent tubes (FACTORY) at FACTORY_GAIN of its energy, and every white-glowing tube with it; coloured lamps
## (beacons, status lamps, screens) keep their colours. The grade is drained and neutral, the shadows nearly black.
const FACTORY := Color(0.93, 0.92, 0.86)         # old fluorescent tubes: a dull, faintly warm white
const FACTORY_GAIN := 0.95
const COLOUR_GAIN := 0.35           # coloured lamps (beacons, status lamps, screens) light only round themselves: no red wash
const AMBIENT := Color(0.045, 0.046, 0.048)       # the hall's ambient: a dark neutral grey, not quite black
const FOG := 0.026                               # the hall's haze
const EXPOSURE := 1.0
const FLOOR_GLOSS := 1.0                          # B1's floor: 1 the picture's sheen, 0 matte
## Smoke rising here and there off the floor (_smoke), besides the steam plumes; and a drifting smoke layer through
## the whole hall (_smoke_layer). (Spots on open floor: the strip, the aisle, behind the side runs.)
const SMOKE := [Vector3(-12.5, 0.05, -20.6), Vector3(4.6, 0.05, -25.0), Vector3(-6.0, 0.05, -14.0), Vector3(-9.5, 0.05, -26.5),
	Vector3(14.5, 0.05, -14.0), Vector3(15.0, 0.05, -28.0), Vector3(-1.4, 0.05, -30.0), Vector3(12.8, 0.05, -21.5)]
## The two big pipes high along the aisle's sides (x, y); they turn up into the slab at PIPE_UP_Z, short of the upper walk
## along the far wall (BhsGantry.U2).
const BIG_PIPES := [Vector2(0.4, 5.8), Vector2(9.75, 5.8)]
const PIPE_UP_Z := -28.9
## The steam out of the drain near the far door.
const FAR_STEAM := Vector3(4.2, 0, -30.0)
## The DANGER / CAUTION notices on the walls (2026-12-15, the user's picture: "지하1층 벽면곳곳에 4장정도 이 포스터 붙여줘.
## 흰 배경은 지우고"): [its middle on the wall's face, the way it faces, how far it hangs askew, how it has aged].
const DANGER_SIZE := Vector2(0.686, 0.76)              # (poster_danger.png's proportions, tools/make_danger_tex.gd)
const DANGER := [
	[Vector3(-2.3, 1.62, Z1), PI, 0.012, Color(0.95, 0.94, 0.9)],              # the lobby, between the lift and the control room
	[Vector3(X0, 1.66, -14.7), PI / 2, -0.02, Color(0.86, 0.85, 0.8)],         # the strip's west end, by the storage room's door
	[Vector3(15.9, 1.64, Z1), PI, -0.01, Color(0.92, 0.91, 0.87)],             # the MCC room's south wall, by the lineup
	[Vector3(6.75, 1.62, Z0), 0.0, 0.025, Color(0.8, 0.78, 0.73)],             # the far wall, by the dark double door
]

var lift_car: Dictionary
var lines: Array[BhsLine] = []          # 1, 2, 3, 4
var _feet: Array = []                   # every conveyor's [centre line points, half width + margin]: where legs can't go
var _m := {}
var _ubox: BoxMesh
var _ucyl: CylinderMesh
var _batches := {}
var _no_shadow := {}
var gantry: BhsGantry                   # the walks in the air, the crossovers, the transfer conveyors
var zones: BhsZones                     # the working areas (keeps the mimic panel's handlers alive)
var store: BagStore                     # the baggage storage room behind the west wall (and its passage)
var stair_door: Dictionary              # the hall's side of the stairwell's B1 door (StairCore.doorway; Terminal links it)
var vent: Dictionary = {}               # the control room's vent (_vent): root, grille, use, block, open, shaft (hall coordinates)
var _rng := RandomNumberGenerator.new()


static func build(parent: Node3D) -> BaggageHall:
	var h := BaggageHall.new()
	h.name = "BaggageHall"
	parent.add_child(h)
	h.position = ORIGIN
	h._build()
	return h


## The hall in hall coordinates (from the world).
static func local_of(p: Vector3) -> Vector3:
	return p - ORIGIN


static func contains(p: Vector3) -> bool:
	var q := p - ORIGIN
	return q.x > X0 - 0.2 and q.x < X1 + 0.2 and q.z > Z0 - 0.2 and q.z < Z1 + 0.05 and q.y > -1.0 and q.y < HT + 1.0


func _build() -> void:
	_rng.seed = 20261203
	_ubox = BoxMesh.new()
	_ucyl = CylinderMesh.new()
	_ucyl.top_radius = 0.5
	_ucyl.bottom_radius = 0.5
	_ucyl.height = 1.0
	_ucyl.radial_segments = 24
	_ucyl.rings = 1
	_mats()
	_shell()
	lift_car = Lift.car(self, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, Z1)), WALL_T, -1, 4)
	stair_door = StairCore.doorway(self, Transform3D(Basis(Vector3.UP, PI), Vector3(STAIR_DOOR_X, 0, Z1)), WALL_T,
			StairCore.DOOR_W + 0.04, StairCore.DOOR_H + 0.06, -1.0)
	_floor_paint()
	_lobby()
	_left_side()
	_lines()
	_plant()
	_ceiling()
	gantry = BhsGantry.new()
	gantry.build(self)
	zones = BhsZones.new()
	zones.build(self)
	store = BagStore.build(self)
	_vent()
	_wall_dressing()
	_danger_notices()
	_air()
	_smoke_layer()
	for i in SMOKE.size():
		_smoke(SMOKE[i], 0.8 + 0.4 * float(i % 3) / 2.0)
	_flush()
	_factory_light()


# --------------------------------------------------------------------------------------------
# materials
func _w(color: Color, extra := {}) -> ShaderMaterial:
	var p := {"base_color": color, "rust_color": Color(0.32, 0.2, 0.11), "grime_color": color * Color(0.4, 0.38, 0.34),
		"metallic": 0.25, "roughness": 0.58, "rust": 0.3, "grime": 0.55, "scale": 4.0, "scratches": 0.7, "runs": 0.6,
		"scratch_color": Color(0.62, 0.63, 0.62), "world_offset": ORIGIN}
	p.merge(extra, true)
	return Mats.shader_mat("res://shaders/weathered.gdshader", p)


## B1's floor: the paint of the user's picture (shaders/gloss_floor.gdshader), its pattern counted from `from`.
static func gloss_floor(from: Vector3) -> ShaderMaterial:
	return Mats.shader_mat("res://shaders/gloss_floor.gdshader", {"origin": from, "gloss": FLOOR_GLOSS,
		"relief_tex": load("res://assets/textures/level/floor_gloss_relief.png")})


func _mats() -> void:
	var plaster := load("res://assets/textures/level/wall_office_plaster.png")
	# (2026-12-15: the user's picture — thick dark grey paint, wrinkled and shining; before it matte concrete. FLOOR_GLOSS 0
	# takes the sheen away again)
	_m.floor = gloss_floor(ORIGIN)
	_m.paint = Mats.shader_mat("res://shaders/floor_paint.gdshader", {"origin": ORIGIN, "wear": 0.42, "shine": 0.0})
	_m.hatch = Mats.shader_mat("res://shaders/floor_paint.gdshader", {"origin": ORIGIN, "wear": 0.5, "hatch": true, "shine": 0.0})
	_m.wall = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.22, 0.24, 0.235),
		"dark": Color(0.14, 0.155, 0.15), "panel_w": 3.0, "panel_h": 1.5, "joint": 0.006, "tie": 0.0, "roughness": 0.9,
		"base_height": ORIGIN.y, "use_detail": true, "detail_tex": plaster, "detail_size": Vector2(3.0, 5.0)})
	# (2026-12-15, user: "지하1층 관제실 벽이랑 계단쪽 벽, 4층 복도 벽이랑 똑같은걸로": the control room, the lobby with its two
	# stairs, the MCC room beside the deck's stair: the 4F corridors' concrete over its pale blue band)
	_m.hallway = Mats.shader_mat("res://shaders/corridor_wall.gdshader", {
		"albedo_tex": load("res://assets/textures/level/wall_corridor_concrete.png"), "base_height": ORIGIN.y,
		"wall_h": ServiceHall.H, "tile_w": ServiceHall.H})
	_m.column = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.34, 0.36, 0.35),
		"dark": Color(0.24, 0.26, 0.25), "joint": 0.0, "tie": 0.0, "roughness": 0.88, "base_height": ORIGIN.y,
		"use_detail": true, "detail_tex": plaster, "detail_size": Vector2(1.7, 4.0), "detail_strength": 1.2})
	_m.ceiling = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.17, 0.18, 0.18),
		"dark": Color(0.09, 0.1, 0.1), "panel_w": 2.4, "panel_h": 1.2, "joint": 0.0, "tie": 0.0, "roughness": 0.92,
		"base_height": ORIGIN.y, "use_detail": true, "detail_tex": plaster, "detail_size": Vector2(3.0, 5.0),
		"detail_horiz": true})
	_m.beam = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.2, 0.21, 0.21),
		"dark": Color(0.14, 0.15, 0.15), "joint": 0.0, "tie": 0.0, "roughness": 0.9, "base_height": ORIGIN.y,
		"use_detail": true, "detail_tex": plaster, "detail_size": Vector2(3.0, 5.0)})
	# (the photo's plant: everything steel is rusting)
	_m.steel = _w(Color(0.25, 0.25, 0.24), {"rust": 0.6, "rust_color": Color(0.33, 0.16, 0.07), "runs": 0.8})
	_m.steel_dark = _w(Color(0.11, 0.11, 0.11), {"rust": 0.4, "rust_color": Color(0.26, 0.12, 0.05)})
	_m.rust = _w(Color(0.2, 0.16, 0.13), {"rust": 1.0, "rust_color": Color(0.36, 0.16, 0.06), "grime": 0.7,
		"grime_color": Color(0.05, 0.045, 0.04), "metallic": 0.35, "roughness": 0.7, "scale": 2.6, "runs": 0.9, "scratches": 0.3,
		"scratch_color": Color(0.5, 0.48, 0.45)})
	_m.rust_dark = _w(Color(0.11, 0.095, 0.085), {"rust": 0.8, "rust_color": Color(0.3, 0.13, 0.05), "grime": 0.7,
		"metallic": 0.3, "roughness": 0.72, "scale": 4.0, "runs": 0.8})
	_m.rust_rail = _w(Color(0.24, 0.2, 0.16), {"rust": 0.95, "rust_color": Color(0.38, 0.17, 0.06), "scale": 6.0, "runs": 0.5,
		"grime": 0.5})
	_m.conv = _w(Color(0.4, 0.41, 0.41), {"metallic": 0.25, "roughness": 0.5, "rust": 0.5, "grime": 0.8,
		"scratches": 1.0, "scale": 3.0})
	_m.blue = _w(Color(0.07, 0.13, 0.27), {"metallic": 0.3, "rust": 0.28, "scratches": 0.8,
		"scratch_color": Color(0.5, 0.52, 0.52)})
	_m.yellow = _w(Color(0.6, 0.43, 0.04), {"metallic": 0.08, "roughness": 0.6, "rust": 0.6, "grime": 0.7,
		"scratches": 0.9, "rust_color": Color(0.26, 0.16, 0.08), "scratch_color": Color(0.45, 0.45, 0.43)})
	_m.cabinet = _w(Color(0.47, 0.48, 0.47), {"metallic": 0.12, "roughness": 0.52, "rust": 0.18, "grime": 0.6,
		"scratches": 0.8})
	_m.red_pipe = _w(Color(0.46, 0.05, 0.04), {"metallic": 0.1, "rust": 0.25})
	_m.pipe = _w(Color(0.28, 0.27, 0.25), {"metallic": 0.45, "rust": 0.55, "runs": 0.8})
	_m.galv = _w(Color(0.42, 0.43, 0.42), {"metallic": 0.6, "roughness": 0.5, "rust": 0.35, "scratches": 0.2})
	_m.hazard = Mats.shader_mat("res://shaders/hazard.gdshader", {"origin": ORIGIN})
	_m.fence = Mats.shader_mat("res://shaders/chain_link.gdshader", {})
	_m.wood = Mats.shader_mat("res://shaders/old_wood.gdshader", {"wood": Color(0.45, 0.32, 0.19)})
	_m.belt = Mats.shader_mat("res://shaders/belt.gdshader", {})
	_m.grating = Mats.shader_mat("res://shaders/grating.gdshader", {"steel": Color(0.19, 0.16, 0.13), "worn": Color(0.34, 0.25, 0.17),
		"grime": Color(0.07, 0.055, 0.045), "metallic": 0.35, "roughness": 0.68})
	_m.deck_plate = _w(Color(0.2, 0.2, 0.19), {"metallic": 0.45, "roughness": 0.62, "rust": 0.4, "grime": 0.75, "scratches": 0.8})
	_m.rubber = Mats.std(Color(0.02, 0.02, 0.022), 0.6)
	_m.black = Mats.std(Color(0.03, 0.03, 0.032), 0.45)
	_m.white = Mats.std(Color(0.74, 0.74, 0.71), 0.6)
	_m.paper = Mats.std(Color(0.78, 0.77, 0.72), 0.85)
	_m.label = Mats.std(Color(0.84, 0.83, 0.78), 0.7)
	_m.sticker = Mats.std(Color(0.72, 0.56, 0.08), 0.6)
	_m.void = Mats.get_mat("void")
	_m.tube = Mats.emissive(Color(0.82, 1.0, 0.94), 11.0, Color(0.86, 0.95, 0.92))
	_m.tube_dead = Mats.std(Color(0.46, 0.47, 0.48), 0.3)
	_m.fit_body = _w(Color(0.6, 0.61, 0.6), {"metallic": 0.3, "rust": 0.12})
	_m.green = Mats.emissive(Color(0.1, 1.0, 0.5), 5.0, Color(0.05, 0.3, 0.12))
	_m.cyan = Mats.emissive(Color(0.1, 0.9, 1.0), 4.0, Color(0.05, 0.25, 0.3))
	_m.red_lamp = Mats.emissive(Color(1.0, 0.07, 0.04), 6.0, Color(0.4, 0.02, 0.01))
	_m.orange = Mats.emissive(Color(1.0, 0.33, 0.05), 3.5, Color(0.3, 0.08, 0.01))
	_m.btn_green = Mats.std(Color(0.05, 0.42, 0.14), 0.35)
	_m.btn_red = Mats.std(Color(0.55, 0.04, 0.03), 0.35)
	_m.btn_yellow = Mats.std(Color(0.75, 0.6, 0.05), 0.35)
	_m.case_red = Mats.std(Color(0.3, 0.035, 0.045), 0.38, 0.1)
	_m.case_red2 = Mats.std(Color(0.22, 0.03, 0.04), 0.42, 0.1)
	_m.case_silver = Mats.std(Color(0.66, 0.67, 0.66), 0.32, 0.3)
	_m.case_dark = Mats.std(Color(0.05, 0.055, 0.06), 0.4, 0.1)
	_m.case_navy = Mats.std(Color(0.05, 0.07, 0.15), 0.45)
	_m.case_green = Mats.std(Color(0.08, 0.16, 0.12), 0.45)
	_m.case_grey = Mats.std(Color(0.2, 0.21, 0.22), 0.42, 0.1)
	_m.case_blue = Mats.std(Color(0.09, 0.22, 0.42), 0.4, 0.1)
	_m.case_purple = Mats.std(Color(0.2, 0.08, 0.24), 0.42, 0.1)
	_m.case_orange = Mats.std(Color(0.62, 0.2, 0.04), 0.45, 0.05)
	_m.motor_blue = _w(Color(0.08, 0.17, 0.36), {"metallic": 0.35, "rust": 0.1})
	# the lines (the rusting plant's, 2026-12-10): weathered grey sheet steel gone to rust in runs, rusting green-
	# painted frames, dull rollers, grey gearmotors, trays
	_m.alu = _w(Color(0.34, 0.34, 0.32), {"metallic": 0.4, "roughness": 0.58, "rust": 0.72, "grime": 0.85,
		"rust_color": Color(0.35, 0.16, 0.06), "scratches": 0.6, "scale": 2.5, "runs": 0.9, "scratch_color": Color(0.6, 0.6, 0.58)})
	_m.green_frame = _w(Color(0.12, 0.2, 0.16), {"metallic": 0.15, "roughness": 0.66, "rust": 0.86, "grime": 0.85,
		"rust_color": Color(0.32, 0.15, 0.06), "scratches": 0.7, "scale": 3.0, "runs": 0.85, "scratch_color": Color(0.5, 0.5, 0.48)})
	_m.roller = Mats.shader_mat("res://shaders/roller.gdshader", {"color": Color(0.33, 0.32, 0.3), "roughness": 0.6, "metallic": 0.45})
	_m.motor_grey = _w(Color(0.5, 0.52, 0.52), {"metallic": 0.3, "roughness": 0.5, "rust": 0.12, "grime": 0.6,
		"scratches": 0.5})
	_m.motor_dark = _w(Color(0.27, 0.28, 0.29), {"metallic": 0.3, "rust": 0.1})
	_m.tray = Mats.std(Color(0.4, 0.42, 0.43), 0.62)
	_m.walk = _m.floor
	_m.paint_w = Mats.shader_mat("res://shaders/floor_paint.gdshader", {"origin": ORIGIN, "wear": 0.5, "color": Color(0.7, 0.7, 0.66), "shine": 0.0})
	_m.exit_face = Mats.emissive(Color(0.03, 0.46, 0.38), 1.0, Color(0.02, 0.16, 0.13))
	_m.tub = Mats.std(Color(0.3, 0.32, 0.33), 0.55)
	_m.uld = _w(Color(0.58, 0.6, 0.6), {"metallic": 0.6, "roughness": 0.4, "rust": 0.08, "scratches": 0.6})
	_m.wrap = Mats.std(Color(0.55, 0.56, 0.56), 0.25)
	_m.carton = Mats.std(Color(0.42, 0.3, 0.18), 0.85)
	# steam (billboarded wisps: torn noise under a soft round falloff, so no puff reads as a solid blot)
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.045
	noise.fractal_octaves = 4
	noise.seed = 217
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for py in 128:
		for px in 128:
			var d := Vector2(px - 63.5, py - 63.5).length() / 63.5
			var fall := clampf(1.0 - d, 0.0, 1.0)
			var nv := clampf(noise.get_noise_2d(px, py) * 0.5 + 0.5, 0.0, 1.0)
			img.set_pixel(px, py, Color(1, 1, 1, pow(fall, 1.6) * smoothstep(0.32, 0.85, nv)))
	var st := StandardMaterial3D.new()
	st.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	st.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	st.vertex_color_use_as_albedo = true
	st.albedo_texture = ImageTexture.create_from_image(img)
	st.roughness = 1.0
	st.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.proximity_fade_enabled = true
	st.proximity_fade_distance = 0.8
	st.emission_enabled = true                      # (a faint glow of its own: it catches the tubes' light even in the dark)
	st.emission = Color(0.06, 0.06, 0.058)
	st.emission_energy_multiplier = 0.6
	st.disable_receive_shadows = true
	_m.steam = st
	for k in ["paint", "hatch", "label", "sticker", "paper", "walk", "paint_w"]:
		_no_shadow[_m[k].get_instance_id()] = true


# --------------------------------------------------------------------------------------------
# batched geometry: unit boxes and cylinders scaled per instance, one MultiMesh per material
func _add(mesh: Mesh, mat: Material, xf: Transform3D) -> void:
	var key := "%d:%d" % [mesh.get_instance_id(), mat.get_instance_id()]
	if not _batches.has(key):
		_batches[key] = {"mesh": mesh, "mat": mat, "xf": []}
	(_batches[key].xf as Array).append(xf)


func _box(mat: Material, c: Vector3, s: Vector3, b := Basis.IDENTITY) -> void:
	_add(_ubox, mat, Transform3D(b * Basis.from_scale(s), c))


func _boxy(mat: Material, c: Vector3, s: Vector3, yaw: float) -> void:
	_box(mat, c, s, Basis(Vector3.UP, yaw))


## A box from `a` to `b` (its length), `w` wide and `h` high across it.
func _bar(mat: Material, a: Vector3, b: Vector3, w: float, h: float) -> void:
	var d := b - a
	var ln := d.length()
	if ln < 0.001:
		return
	var z := d / ln
	var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	var x := up.cross(z).normalized()
	var y := z.cross(x)
	_add(_ubox, mat, Transform3D(Basis(x * w, y * h, z * ln), (a + b) * 0.5))


## A round rod from `a` to `b`.
func _rod(mat: Material, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	var ln := d.length()
	if ln < 0.001:
		return
	var y := d / ln
	var ref := Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT
	var x := y.cross(ref).normalized()
	var z := x.cross(y)
	_add(_ucyl, mat, Transform3D(Basis(x * r * 2.0, y * ln, z * r * 2.0), (a + b) * 0.5))


## A box as its own mesh at its real size (for shaders that pattern in mesh space: the wood, the grating).
func _real(mat: Material, c: Vector3, s: Vector3, b := Basis.IDENTITY) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Geo.box_mesh(s)
	mi.material_override = mat
	add_child(mi)
	mi.transform = Transform3D(b, c)
	return mi


## Starts a looping player now if the hall is already in the tree, else as it enters.
static func _start(p: AudioStreamPlayer3D) -> void:
	if p.is_inside_tree():
		p.play()
	else:
		p.autoplay = true


## A solid box (batched) with its collider.
func _solid(mat: Material, c: Vector3, s: Vector3, yaw := 0.0) -> void:
	_boxy(mat, c, s, yaw)
	Geo.blocker(self, c, s, yaw)


func _flush() -> void:
	for k in _batches:
		var b: Dictionary = _batches[k]
		# unit boxes become real-size rounded boxes merged per material (Geo.merge_boxes); cylinders stay a MultiMesh
		var mi: GeometryInstance3D = Geo.merge_boxes(self, b.mat, b.xf) if b.mesh == _ubox and Geo.bevel_on else OfficeKit._multi(self, b.mesh, b.mat, b.xf)
		if mi == null:
			continue
		if _no_shadow.has((b.mat as Material).get_instance_id()):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_batches.clear()


func _label(text: String, pos: Vector3, rot_y: float, size: int, color: Color, px: float, style := "print",
		align := HORIZONTAL_ALIGNMENT_CENTER) -> Label3D:
	var l := Geo.label(self, text, pos, rot_y, size, color, px, false, style)
	l.horizontal_alignment = align
	return l


# --------------------------------------------------------------------------------------------
# paths and swept profiles (the conveyors)
static func _hdir(deg: float) -> Vector3:
	var r := deg_to_rad(deg)
	return Vector3(sin(r), 0, -cos(r))


static func _hright(deg: float) -> Vector3:
	var r := deg_to_rad(deg)
	return Vector3(cos(r), 0, sin(r))


static func _frame(p: Vector3, dir: Vector3, slope: float, s: float) -> Dictionary:
	var t := (dir + Vector3.UP * slope).normalized()
	var l := Vector3.UP.cross(dir).normalized()
	var u := t.cross(l)
	return {"p": p, "t": t, "l": l, "u": u, "s": s, "slope": slope, "d": dir}


## A run's centre line (the belt's top): from `start` heading `deg` (0 = north, 90 = east), through ["s", length,
## rise] straights and ["a", radius, turn degrees (+ right), rise] arcs; frames every `step` metres.
static func _path(start: Vector3, deg: float, segs: Array, step := 0.3) -> Array:
	var out: Array = []
	var p := start
	var hd := deg
	var s := 0.0
	for seg: Array in segs:
		if seg[0] == "s":
			var ln: float = seg[1]
			var rise: float = seg[2] if seg.size() > 2 else 0.0
			var dir := _hdir(hd)
			var n := maxi(1, ceili(ln / step))
			var l3 := sqrt(ln * ln + rise * rise)
			for i in n + 1:
				var f := float(i) / n
				_push(out, _frame(p + dir * ln * f + Vector3(0, rise * f, 0), dir, rise / ln, s + l3 * f))
			p += dir * ln + Vector3(0, rise, 0)
			s += l3
		else:
			var r: float = seg[1]
			var turn: float = seg[2]
			var rise: float = seg[3] if seg.size() > 3 else 0.0
			var sg := signf(turn)
			var c := p + _hright(hd) * r * sg
			var arc := r * deg_to_rad(absf(turn))
			var n := maxi(3, ceili(arc / step))
			var l3 := sqrt(arc * arc + rise * rise)
			for i in n + 1:
				var f := float(i) / n
				var h2 := hd + turn * f
				_push(out, _frame(c - _hright(h2) * r * sg + Vector3(0, rise * f, 0), _hdir(h2), rise / arc, s + l3 * f))
			p = c - _hright(hd + turn) * r * sg + Vector3(0, rise, 0)
			hd += turn
			s += l3
	return out


static func _push(out: Array, f: Dictionary) -> void:
	if not out.is_empty():
		var last: Dictionary = out.back()
		if (last.p as Vector3).distance_to(f.p) < 0.001 and absf(float(last.slope) - float(f.slope)) < 0.0001:
			return
	out.append(f)


## The frame at distance `s` along a path (between its samples).
static func _at_s(path: Array, s: float) -> Dictionary:
	for i in path.size() - 1:
		var a: Dictionary = path[i]
		var b: Dictionary = path[i + 1]
		if s <= float(b.s) or i == path.size() - 2:
			var span: float = maxf(float(b.s) - float(a.s), 0.0001)
			var f := clampf((s - float(a.s)) / span, 0.0, 1.0)
			var t := (a.t as Vector3).lerp(b.t, f).normalized()
			var l := (a.l as Vector3).lerp(b.l, f).normalized()
			return {"p": (a.p as Vector3).lerp(b.p, f), "t": t, "l": l, "u": t.cross(l), "s": s, "d": (a.d as Vector3).lerp(b.d, f).normalized()}
	return path.back()


static func _path_len(path: Array) -> float:
	return float((path.back() as Dictionary).s)


static func _rect(a0: float, a1: float, b0: float, b1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(a0, b0), Vector2(a1, b0), Vector2(a1, b1), Vector2(a0, b1)])


static func _on(f: Dictionary, q: Vector2) -> Vector3:
	return (f.p as Vector3) + (f.l as Vector3) * q.x + (f.u as Vector3) * q.y


## Sweeps a closed profile (counter-clockwise in the across (left +) / up plane) along a path: one mesh, smooth along
## the path, flat across the profile's edges; UV x = the distance along it, y = across.
func _sweep(path: Array, prof: PackedVector2Array, mat: Material, caps := true) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := prof.size()
	for e in n:
		var q0 := prof[e]
		var q1 := prof[(e + 1) % n]
		var d := q1 - q0
		var n2 := Vector2(d.y, -d.x).normalized()
		for i in path.size() - 1:
			var a: Dictionary = path[i]
			var b: Dictionary = path[i + 1]
			var na := ((a.l as Vector3) * n2.x + (a.u as Vector3) * n2.y).normalized()
			var nb := ((b.l as Vector3) * n2.x + (b.u as Vector3) * n2.y).normalized()
			var vs := [_on(a, q0), _on(b, q0), _on(b, q1), _on(a, q1)]
			var ns := [na, nb, nb, na]
			var uvs := [Vector2(a.s, q0.x), Vector2(b.s, q0.x), Vector2(b.s, q1.x), Vector2(a.s, q1.x)]
			_tri(st, vs, ns, uvs, 0, 1, 2)
			_tri(st, vs, ns, uvs, 0, 2, 3)
	if caps:
		var idx := Geometry2D.triangulate_polygon(prof)
		for end in 2:
			var f: Dictionary = path[0] if end == 0 else path.back()
			var nrm: Vector3 = -(f.t as Vector3) if end == 0 else f.t
			for k in range(0, idx.size(), 3):
				var vs := [_on(f, prof[idx[k]]), _on(f, prof[idx[k + 1]]), _on(f, prof[idx[k + 2]])]
				var uvs := [prof[idx[k]], prof[idx[k + 1]], prof[idx[k + 2]]]
				_tri(st, vs, [nrm, nrm, nrm], uvs, 0, 1, 2)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	add_child(mi)
	return mi


## One triangle, wound clockwise as seen from the side its normals face (Godot's front faces).
static func _tri(st: SurfaceTool, vs: Array, ns: Array, uvs: Array, i0: int, i1: int, i2: int) -> void:
	var v0: Vector3 = vs[i0]
	var v1: Vector3 = vs[i1]
	var v2: Vector3 = vs[i2]
	var order := [i0, i1, i2]
	if (v1 - v0).cross(v2 - v0).dot((ns[i0] as Vector3) + ns[i1] + ns[i2]) > 0.0:
		order = [i0, i2, i1]
	for k: int in order:
		st.set_normal(ns[k])
		st.set_uv(uvs[k])
		st.add_vertex(vs[k])


## The floor under (x, y, z): a deck's (when y is above it), else the hall's (0).
static func _ground(x: float, z: float, y: float) -> float:
	if DECK.has_point(Vector2(x, z)) and y > DECK_Y:
		return DECK_Y
	return 0.0


# --------------------------------------------------------------------------------------------
# the hall: floor, walls, slab, beams, columns
func _shell() -> void:
	var w := X1 - X0
	var d := Z1 - Z0
	var cx := (X0 + X1) * 0.5
	var cz := (Z0 + Z1) * 0.5
	Geo.box(self, Vector3(cx, -0.15, cz), Vector3(w + 2 * WALL_T, 0.3, d + 2 * WALL_T), _m.floor)
	Geo.box(self, Vector3(cx, HT + 0.25, cz), Vector3(w + 2 * WALL_T, 0.5, d + 2 * WALL_T), _m.ceiling, false)
	var y := (HT - 0.02) * 0.5
	# (the west wall: the storage room's door cut in it, BagStore.DOOR_Z)
	Geo.wall(self, Vector2(X0 - WALL_T * 0.5, Z0), Vector2(X0 - WALL_T * 0.5, Z1), HT + 0.02, _m.wall, WALL_T,
		[[BagStore.DOOR_Z - Z0 - 0.475, BagStore.DOOR_Z - Z0 + 0.475, 2.13]], -0.01)
	Geo.box(self, Vector3(X1 + WALL_T * 0.5, y, cz), Vector3(WALL_T, HT + 0.02, d), _m.wall)
	Geo.box(self, Vector3(cx, y, Z0 - WALL_T * 0.5), Vector3(w + 2 * WALL_T, HT + 0.02, WALL_T), _m.wall)
	# the south wall round the lift's doorway
	var hw := Lift.OPEN_W * 0.5
	var zs := Z1 + WALL_T * 0.5
	# (the control room's vent low in it: VENT_X, VENT_W x VENT_H; _vent)
	var v0 := VENT_X - VENT_W * 0.5 - (X0 - WALL_T)
	Geo.wall(self, Vector2(X0 - WALL_T, zs), Vector2(-hw, zs), HT + 0.02, _m.hallway, WALL_T, [[v0, v0 + VENT_W, VENT_H]], -0.01)
	# (east of the lift, the stairs' doorway, DOOR_W + 0.04 wide, DOOR_H + 0.06 high: StairCore.doorway's hall side)
	var sl := STAIR_DOOR_X - StairCore.DOOR_W * 0.5 - 0.02
	var sr := STAIR_DOOR_X + StairCore.DOOR_W * 0.5 + 0.02
	var sh := StairCore.DOOR_H + 0.06
	Geo.box(self, Vector3((hw + sl) * 0.5, y, zs), Vector3(sl - hw, HT + 0.02, WALL_T), _m.hallway)
	Geo.box(self, Vector3((sr + X1 + WALL_T) * 0.5, y, zs), Vector3(X1 + WALL_T - sr, HT + 0.02, WALL_T), _m.hallway)
	Geo.box(self, Vector3(STAIR_DOOR_X, (sh + HT) * 0.5, zs), Vector3(sr - sl, HT - sh, WALL_T), _m.hallway)
	# a steel frame round it on the hall's face
	for sx: float in [-1.0, 1.0]:
		_box(_m.steel_dark, Vector3(STAIR_DOOR_X + sx * (sr - sl + 0.06) * 0.5, sh * 0.5 + 0.015, Z1 - 0.012), Vector3(0.06, sh + 0.03, 0.024))
	_box(_m.steel_dark, Vector3(STAIR_DOOR_X, sh + 0.03, Z1 - 0.012), Vector3(sr - sl + 0.18, 0.06, 0.024))
	Geo.box(self, Vector3(0, (Lift.OPEN_H + HT) * 0.5, zs), Vector3(2 * hw, HT - Lift.OPEN_H, WALL_T), _m.hallway)
	# a skirting of dirt and wet along every wall's foot
	var dz0 := BagStore.DOOR_Z - 0.55             # (the west one broken at the storage room's door)
	var dz1 := BagStore.DOOR_Z + 0.55
	for r in [[Vector3(cx, 0.15, Z0 + 0.012), Vector3(w, 0.3, 0.02)], [Vector3(X0 + 0.012, 0.15, (Z0 + dz0) * 0.5), Vector3(0.02, 0.3, dz0 - Z0)],
			[Vector3(X0 + 0.012, 0.15, (dz1 + Z1) * 0.5), Vector3(0.02, 0.3, Z1 - dz1)],
			[Vector3(X1 - 0.012, 0.15, cz), Vector3(0.02, 0.3, d)]]:
		_box(_m.steel_dark, r[0], r[1])
	# columns: concrete, chamfer strips at the corners, hazard paint round the foot of the ones out on the floor
	for c: Vector2 in COLUMNS:
		Geo.box(self, Vector3(c.x, HT * 0.5, c.y), Vector3(COL, HT, COL), _m.column)
		if c.y < SOUTH and absf(c.x) < 12.0:
			_box(_m.hazard, Vector3(c.x, 0.6, c.y), Vector3(COL + 0.03, 1.2, COL + 0.03))
		_box(_m.beam, Vector3(c.x, HT - 0.35, c.y), Vector3(COL + 0.5, 0.7, COL + 0.5))
	# main beams across (along x) on the column rows, and lighter beams along z
	for z: float in COL_ROWS:
		_box(_m.beam, Vector3(cx, HT - 0.45, z), Vector3(w, 0.9, 0.55))
	for x: float in COL_COLS:
		_box(_m.beam, Vector3(x, HT - 0.35, cz), Vector3(0.45, 0.7, d))
	var z := Z0 + 4.0
	while z < Z1:
		_box(_m.beam, Vector3(cx, HT - 0.2, z), Vector3(w, 0.4, 0.25))
		z += 4.0
	# a service door in the east wall behind the side runs (shut, dark steel)
	for dd in [[Vector3(X1 - 0.02, 0, -27.5), PI / 2]]:
		var at: Vector3 = dd[0]
		var yaw: float = dd[1]
		var bs := Basis(Vector3.UP, yaw)
		_box(_m.steel_dark, at + bs * Vector3(0, 1.1, 0.0), Vector3(1.3, 2.25, 0.04), bs)
		_box(_m.steel, at + bs * Vector3(0, 1.075, 0.01), Vector3(1.1, 2.15, 0.04), bs)
		_box(_m.black, at + bs * Vector3(0.42, 1.05, 0.04), Vector3(0.12, 0.03, 0.04), bs)


func _floor_paint() -> void:
	# the aisle's yellow lines, from the lobby's opening up to the far door
	var za := SOUTH - 0.4
	var zb := Z0 + 2.5
	for x: float in LINES:
		_box(_m.paint, Vector3(x, 0.0015, (za + zb) * 0.5), Vector3(0.1, 0.004, za - zb))
	_box(_m.paint, Vector3((LINES[0] + LINES[1]) * 0.5, 0.0015, za), Vector3(LINES[1] - LINES[0], 0.004, 0.12))     # (a stop line across it)
	# keep-out hatching in front of the lift's door, the cabinets by the BHS column and the stair's foot
	_box(_m.hatch, Vector3(0, 0.0015, -0.8), Vector3(2.4, 0.004, 1.4))
	_box(_m.paint, Vector3(0, 0.0015, -1.5), Vector3(2.4, 0.004, 0.08))
	_box(_m.hatch, Vector3(-0.4, 0.0015, -9.1), Vector3(2.8, 0.004, 0.6))
	_box(_m.hatch, Vector3((STAIR_X.x + STAIR_X.y) * 0.5, 0.0015, STAIR_Z.x + 0.55), Vector3(STAIR_X.y - STAIR_X.x, 0.004, 0.9))


# --------------------------------------------------------------------------------------------
# in the lobby: the BHS column with its stencil, the cabinets either side of it, the workbench, the yellow stand
func _left_side() -> void:
	# the BHS column (built alone so the stencil has its face to sit on): its south face, under the lobby's ceiling
	var col := Vector3(-2.25, 0, -9.3)
	var face := col.z + COL * 0.5 + 0.002
	var l1 := _label("BHS", Vector3(col.x - 0.31, 2.46, face), 0.0, 200, Color(0.09, 0.09, 0.09), 0.0016, "print", HORIZONTAL_ALIGNMENT_LEFT)
	l1.outline_size = 0
	var l2 := _label("Baggage\nHandling\nSystem", Vector3(col.x - 0.31, 1.95, face), 0.0, 64, Color(0.11, 0.11, 0.11), 0.0019, "print", HORIZONTAL_ALIGNMENT_LEFT)
	l2.outline_size = 0
	l2.line_spacing = -6
	# the control cabinets side by side along the north wall, no gaps, both sides of the column (2026-12-15, user: "이런거 좀
	# 다닥다닥 붙여줘"; they stood apart before): [where the row starts, its cabinets: width, height, front]
	var dp := 0.8
	for run: Array in [[-4.16, [[0.64, 2.1, "c"], [0.82, 2.35, "a"]]],
			[-1.81, [[0.7, 2.1, "b"], [0.62, 2.0, "d"], [0.84, 2.35, "a"], [0.62, 2.1, "c"], [0.2, 0.0, ""]]]]:
		var x: float = run[0]
		for u: Array in run[1]:
			if u[2] == "":
				_box(_m.motor_blue, Vector3(x + 0.09, 0.95, SOUTH + WALL_T + 0.45), Vector3(0.18, 0.75, 0.2))      # (a box on the last one's side)
				break
			_cabinet(Vector3(x + u[0] * 0.5, 0, SOUTH + WALL_T + dp + 0.02), Vector3(u[0] - 0.006, u[1], dp), u[2])
			# conduits out of its top into the slab
			for k in 2:
				var cx := x + float(u[0]) * (0.3 + 0.4 * k)
				_rod(_m.steel, Vector3(cx, 0.08 + float(u[1]), SOUTH + WALL_T + 0.2), Vector3(cx, LOBBY_H, SOUTH + WALL_T + 0.2), 0.018 + 0.008 * k)
			x += u[0]
	# the workbench (wooden top, steel frame, a drawer pedestal) up against the cabinets west of the column, the yellow
	# stand beside it against the column
	_workbench(Vector3(-3.55, 0, -9.15))
	_stand(Vector3(-2.6, 0, -8.6))


func _fence(a: Vector3, b: Vector3, h: float) -> void:
	var d := b - a
	var ln := d.length()
	var dir := d / ln
	var yaw := atan2(dir.x, dir.z)
	var q := QuadMesh.new()
	q.size = Vector2(ln, h - 0.1)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = _m.fence
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = (a + b) * 0.5 + Vector3(0, 0.05 + (h - 0.1) * 0.5, 0)
	mi.rotation.y = yaw + PI / 2
	var n := maxi(1, ceili(ln / 2.4))
	for i in n + 1:
		var p := a + dir * ln * float(i) / n
		_rod(_m.galv, p, p + Vector3(0, h, 0), 0.03)
	for y in [0.05, h * 0.5, h]:
		_rod(_m.galv, a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.02)
	Geo.blocker(self, (a + b) * 0.5 + Vector3(0, h * 0.5, 0), Vector3(0.06, h, ln), yaw)


func _roll_cage(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	for c in [Vector2(-0.35, -0.4), Vector2(0.35, -0.4), Vector2(-0.35, 0.4), Vector2(0.35, 0.4)]:
		var p := at + bs * Vector3(c.x, 0, c.y)
		_rod(_m.galv, p + Vector3(0, 0.12, 0), p + Vector3(0, 1.75, 0), 0.015)
		_rod(_m.black, p + Vector3(0, 0.0, 0), p + Vector3(0, 0.12, 0), 0.05)
	_box(_m.galv, at + Vector3(0, 0.15, 0), Vector3(0.72, 0.04, 0.82), bs)
	for y in [0.6, 1.1, 1.7]:
		for s in [-1.0, 1.0]:
			_box(_m.galv, at + bs * Vector3(s * 0.35, y, 0), Vector3(0.02, 0.02, 0.82), bs)
	for i in _rng.randi_range(1, 3):
		_boxy(_m.carton, at + Vector3(0, 0.35 + i * 0.32, 0), Vector3(0.55, 0.3, 0.6), yaw + _rng.randf_range(-0.2, 0.2))
	Geo.blocker(self, at + Vector3(0, 0.9, 0), Vector3(0.76, 1.8, 0.86), yaw)


## A grey control cabinet, its front at `front` facing south (+Z): door seams, a hinge side, a handle, displays, button
## rows and labels; `kind` a / b / c / d lays the front out differently.
func _cabinet(front: Vector3, size: Vector3, kind: String) -> void:
	var c := front + Vector3(0, size.y * 0.5 + 0.08, -size.z * 0.5)
	_solid(_m.cabinet, c, size)
	_box(_m.steel_dark, front + Vector3(0, 0.04, -size.z * 0.5), Vector3(size.x + 0.04, 0.08, size.z + 0.04))
	var fz := front.z + 0.004
	var top := 0.08 + size.y
	_box(_m.steel_dark, Vector3(front.x, top - 0.08, fz), Vector3(size.x - 0.04, 0.008, 0.006))
	_box(_m.steel_dark, Vector3(front.x - size.x * 0.5 + 0.03, 0.08 + size.y * 0.5, fz), Vector3(0.006, size.y - 0.1, 0.006))
	_box(_m.steel_dark, Vector3(front.x + size.x * 0.5 - 0.03, 0.08 + size.y * 0.5, fz), Vector3(0.006, size.y - 0.1, 0.006))
	_box(_m.black, Vector3(front.x + size.x * 0.5 - 0.09, 1.1, fz + 0.02), Vector3(0.03, 0.18, 0.04))
	match kind:
		"a":
			# two orange displays, labels over the button rows, green / red / yellow buttons
			for i in 2:
				var x := front.x - 0.08 + i * 0.15
				_box(_m.black, Vector3(x, 1.86, fz + 0.004), Vector3(0.12, 0.06, 0.01))
				_box(_m.orange, Vector3(x, 1.86, fz + 0.01), Vector3(0.1, 0.04, 0.004))
				_box(_m.label, Vector3(x, 1.96, fz + 0.002), Vector3(0.1, 0.03, 0.004))
			_box(_m.label, Vector3(front.x - 0.26, 1.88, fz + 0.002), Vector3(0.22, 0.16, 0.004))
			var rows := [[1.62, [_m.btn_green, _m.btn_green]], [1.46, [_m.btn_green, _m.btn_red]],
				[1.3, [_m.btn_red, _m.btn_yellow]], [1.14, [_m.btn_yellow, _m.btn_green]]]
			for r: Array in rows:
				for i in 2:
					var x := front.x - 0.08 + i * 0.16
					var b := Geo.cyl(self, Vector3(x, r[0], fz + 0.012), 0.028, 0.024, r[1][i])
					b.rotation.x = PI / 2
					_box(_m.steel_dark, Vector3(x, r[0], fz + 0.002), Vector3(0.075, 0.075, 0.004))
					_box(_m.label, Vector3(x, float(r[0]) + 0.055, fz + 0.002), Vector3(0.06, 0.018, 0.004))
			var g := Geo.cyl(self, Vector3(front.x - 0.08, 1.62, fz + 0.03), 0.02, 0.012, _m.green)
			g.rotation.x = PI / 2
			_box(_m.sticker, Vector3(front.x - 0.28, 1.4, fz + 0.002), Vector3(0.12, 0.12, 0.004))
			_box(_m.label, Vector3(front.x - 0.28, 1.08, fz + 0.002), Vector3(0.18, 0.24, 0.004))
			_box(_m.steel_dark, Vector3(front.x, 0.5, fz + 0.002), Vector3(size.x - 0.2, 0.25, 0.004))
		"b":
			var lamps := [_m.green, _m.cyan]
			for i in 2:
				var lp := Geo.cyl(self, Vector3(front.x - 0.15 + i * 0.12, 1.7, fz + 0.015), 0.025, 0.025, lamps[i])
				lp.rotation.x = PI / 2
			for i in 3:
				_box(_m.label, Vector3(front.x - 0.08 + i * 0.1, 1.45, fz + 0.002), Vector3(0.07, 0.1, 0.004))
			_box(_m.label, Vector3(front.x, 1.15, fz + 0.002), Vector3(0.3, 0.2, 0.004))
			for i in 8:
				_box(_m.steel_dark, Vector3(front.x, 0.4 + i * 0.03, fz + 0.002), Vector3(0.36, 0.012, 0.006))
		"d":
			# two dial gauges over a rotary isolator on its yellow plate, a louvre low down
			for i in 2:
				var gx := front.x - 0.12 + i * 0.24
				var rim := Geo.cyl(self, Vector3(gx, 1.66, fz + 0.012), 0.075, 0.024, _m.black)
				rim.rotation.x = PI / 2
				var dial := Geo.cyl(self, Vector3(gx, 1.66, fz + 0.022), 0.064, 0.008, _m.label)
				dial.rotation.x = PI / 2
				_bar(_m.black, Vector3(gx, 1.64, fz + 0.029), Vector3(gx - 0.035 + i * 0.05, 1.7, fz + 0.029), 0.004, 0.005)
				_box(_m.label, Vector3(gx, 1.54, fz + 0.002), Vector3(0.1, 0.025, 0.004))
			_box(_m.sticker, Vector3(front.x - 0.04, 1.28, fz + 0.002), Vector3(0.2, 0.2, 0.004))
			var hub := Geo.cyl(self, Vector3(front.x - 0.04, 1.28, fz + 0.02), 0.045, 0.036, _m.black)
			hub.rotation.x = PI / 2
			_box(_m.btn_red, Vector3(front.x - 0.04, 1.28, fz + 0.048), Vector3(0.035, 0.15, 0.02))
			for i in 6:
				_box(_m.steel_dark, Vector3(front.x, 0.4 + i * 0.03, fz + 0.002), Vector3(0.32, 0.012, 0.006))
		_:
			_box(_m.black, Vector3(front.x, 1.6, fz + 0.004), Vector3(0.3, 0.2, 0.01))
			_box(_m.green, Vector3(front.x - 0.08, 1.62, fz + 0.01), Vector3(0.05, 0.02, 0.004))
			_box(_m.label, Vector3(front.x, 1.25, fz + 0.002), Vector3(0.3, 0.3, 0.004))


func _machine(front: Vector3, size: Vector3) -> void:
	var c := front + Vector3(0, size.y * 0.5, -size.z * 0.5)
	_solid(_m.cabinet, c, size)
	_box(_m.steel_dark, front + Vector3(0, size.y + 0.15, -size.z * 0.5), Vector3(size.x * 0.6, 0.3, size.z * 0.6))
	_box(_m.label, front + Vector3(-size.x * 0.2, size.y * 0.7, 0.002), Vector3(0.3, 0.4, 0.004))
	_box(_m.steel_dark, front + Vector3(size.x * 0.15, size.y * 0.4, 0.002), Vector3(0.4, 0.5, 0.006))
	var lp := Geo.cyl(self, front + Vector3(size.x * 0.3, size.y * 0.8, 0.015), 0.025, 0.025, _m.green)
	lp.rotation.x = PI / 2


func _workbench(at: Vector3) -> void:
	var w := 1.2
	var dz := 0.62
	var top := 0.88
	Geo.blocker(self, at + Vector3(0, top * 0.5, 0), Vector3(w, top, dz))
	var wood: Material = _m.wood
	_real(wood, at + Vector3(0, top - 0.025, 0), Vector3(w, 0.05, dz))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1)]:
		var p := at + Vector3(c.x * (w * 0.5 - 0.03), 0, c.y * (dz * 0.5 - 0.03))
		_bar(_m.cabinet, p, p + Vector3(0, top - 0.05, 0), 0.05, 0.05)
	_box(_m.cabinet, at + Vector3(0, 0.12, 0), Vector3(w - 0.06, 0.03, dz - 0.06))
	# the drawer pedestal on the right, three drawers facing the aisle
	var px := at.x + w * 0.5 - 0.25
	_box(_m.cabinet, Vector3(px, (top - 0.05) * 0.5, at.z), Vector3(0.46, top - 0.05, dz - 0.02))
	for i in 3:
		var y := 0.2 + i * 0.25
		_box(_m.cabinet, Vector3(px, y, at.z + dz * 0.5 - 0.005), Vector3(0.42, 0.22, 0.02))
		_box(_m.steel_dark, Vector3(px, y + 0.06, at.z + dz * 0.5 + 0.01), Vector3(0.14, 0.018, 0.02))
	# on top: the mug, papers, a clipboard
	OfficeKit.mug(self, at + Vector3(0.2, top, -0.08), Color(0.82, 0.79, 0.72))
	_boxy(_m.paper, at + Vector3(-0.12, top + 0.003, 0.1), Vector3(0.21, 0.004, 0.297), 1.62)
	_boxy(_m.paper, at + Vector3(0.05, top + 0.006, 0.14), Vector3(0.21, 0.004, 0.297), 1.45)
	_boxy(_m.paper, at + Vector3(-0.4, top + 0.004, 0.08), Vector3(0.21, 0.004, 0.297), 1.3)
	_boxy(_m.steel_dark, at + Vector3(0.35, top + 0.005, -0.1), Vector3(0.24, 0.008, 0.32), 0.15)
	_boxy(_m.paper, at + Vector3(0.35, top + 0.011, -0.09), Vector3(0.21, 0.004, 0.27), 0.15)


func _stand(at: Vector3) -> void:
	var w := 0.6
	var dz := 0.5
	var h := 1.05
	Geo.blocker(self, at + Vector3(0, h * 0.5, 0), Vector3(w, h, dz))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var p := at + Vector3(c.x * (w * 0.5 - 0.025), 0.08, c.y * (dz * 0.5 - 0.025))
		_bar(_m.yellow, p, p + Vector3(0, h - 0.12, 0), 0.045, 0.045)
		var cw := Geo.cyl(self, p + Vector3(0, -0.045, 0), 0.035, 0.03, _m.black)
		cw.rotation.z = PI / 2
	for y in [0.3, h - 0.06]:
		for s in [-1.0, 1.0]:
			_box(_m.yellow, at + Vector3(0, y, s * (dz * 0.5 - 0.025)), Vector3(w, 0.04, 0.04))
			_box(_m.yellow, at + Vector3(s * (w * 0.5 - 0.025), y, 0), Vector3(0.04, 0.04, dz))
	_real(_m.wood, at + Vector3(0, h - 0.015, 0), Vector3(w + 0.04, 0.03, dz + 0.04))
	_box(_m.steel, at + Vector3(0, 0.32, 0), Vector3(w - 0.05, 0.02, dz - 0.05))
	_boxy(_m.tub, at + Vector3(0.05, 0.41, 0), Vector3(0.4, 0.16, 0.3), 0.1)


# --------------------------------------------------------------------------------------------
# the four lines (BhsLine). RE-LAID 2026-12-14 (B1 round the control room): each line comes in high through the far
# (north) wall, from check-in, and runs south:
#   east of the aisle LINE 2 (a belt carrying trays, beside the aisle) and LINE 1 (a deep-sided belt) come down
#   (FALL_E) to working height, run through the screening machine (EDS-2, the rusting hopper), turn east (TURN_Z) and
#   run past their scan stations out through the east wall;
#   west of it LINE 3 (a deep-sided belt) and LINE 4 (live rollers, gearmotors on its far side where it runs high) come
#   down (FALL_W), through the tag reader (ATR), turn west and run past their scan stations out through the west wall.
# Nothing goes round in a loop. The side runs are the edge of the strip you walk along (the outer lines' stations face
# it: LINE 2 and LINE 3); the inner lines' stations (LINE 1, LINE 4) face the areas behind them, reached under the
# lines' high run at the far end. The four local control panels are on the line desk on the 2F deck over the lobby,
# looking out north over the floor; every scan station has an emergency stop.
const LINE_X := [8.8, 7.6, 1.7, 0.5]            # the lines' middles where they come in: LINE 1 and 2 east of the aisle, 3 and 4 west of it
const LINE_W := [0.9, 0.8, 0.9, 0.9]            # their belts' / rollers' width
const LINE_KIND := ["alu", "green", "alu", "roller"]
const LINE_HI := 3.1                            # the belts' top where they come in through the far wall (you walk under them there)
const SCAN_Y := 0.85                            # every belt's top once down (working height)
const FALL_E := Vector2(-29.0, -24.6)           # the east pair comes down from z .x to z .y (going south)
const FALL_W := Vector2(-28.4, -24.0)           # the west pair
const TURN_Z := -20.3                           # where both pairs turn out to the side walls (the inner line at R_IN)
const R_IN := 1.6
const BEND := 1.5                               # the vertical curves at either end of a fall (their length)
const SCAN_X := [13.6, 13.6, -6.9, -6.9]        # where each line's bags stop at its scan station (x along its side run)
const ATR_LEN := 1.4                            # the tag reader on the west pair's low run
const WALK := Vector2(2.3, 7.0)                 # the aisle between LINE 3 and LINE 2 (x)
const ROLL_PITCH := 0.11                        # a roller every ...
const MOTOR_GAP := 3.0                          # LINE 4's zone motors
const EDS_AT := Vector3(8.2, 0.0, -22.25)       # the screening machine (the hopper) over LINE 1 and 2 (its middle, on the floor)
const EDS_LEN := 2.8                            # along the lines
const EDS_X := Vector2(6.95, 9.45)              # its body (x)
const EDS_LOW := 0.45                           # its body's underside (it stands on short legs, the belts through it)
const EDS_H := 3.9                              # its top
const EDS_SCREEN := Vector3(6.55, 1.62, -21.55) # its monitor's face, on an arm out over the aisle
const EDS_SCREEN_YAW := -PI / 2                 # (facing -X, the aisle)
const DUCT := Rect2(-12.55, Z0 + 0.95, 1.1, -Z0 - 1.9)   # the duct along the west half
const CROSS_DUCT := Rect2(X0, -26.0, X1 - X0, 1.3)       # the duct across the floor (no hanger goes through it)
const CROSS_TRAYS := [Rect2(X0, -14.35, X1 - X0, 0.7), Rect2(X0, -29.85, X1 - X0, 0.7)]
const DESK := Rect2(3.0, SOUTH + 0.12, 4.1, 0.8)  # the line control desk on the deck against its north railing (x 3.0..7.1)
const STATIONS := [                              # each line's control panel on that desk: its foot (on the deck), its yaw
	[Vector3(6.55, DECK_Y, SOUTH + 0.52), 0.0],  # (the panel faces south, at the operator, who looks north over it
	[Vector3(5.55, DECK_Y, SOUTH + 0.52), 0.0],  # onto the floor); LINE 1 at the east end, as the lines lie
	[Vector3(4.55, DECK_Y, SOUTH + 0.52), 0.0],
	[Vector3(3.55, DECK_Y, SOUTH + 0.52), 0.0]]
const FAR_DOOR := Vector3(4.65, 0.0, Z0)         # the dark double door at the aisle's far end

var _keep_out: Array[Rect2] = []        # floor no leg may stand on (the stair, machines...)
var _no_support: Array[Rect2] = []      # where a line needs no support of its own (the screening machine carries it)
var _holes: Array = []                  # line holes in the long walls: {x, z, w, y0, y1} (the wall dressing keeps clear)
var scan_points: Array = []             # per line: {s, side, pos, label, lamp, stop} (its scan station; the story's hold)


## The lines' centre lines (the belts' tops), each from inside the far wall to inside the west or east wall.
static func line_paths() -> Dictionary:
	var out := {}
	for i in LINE_X.size():
		out["l%d" % (i + 1)] = _line_path(i)
	return out


## Line `n`'s turn radius (the pair turns as one: the inner line at R_IN, the other one line spacing further out).
static func _radius(n: int) -> float:
	return R_IN + (float(LINE_X[0]) - float(LINE_X[n]) if n < 2 else float(LINE_X[n]) - float(LINE_X[3]))


## Line `n`'s path: level at LINE_HI in through the far wall going south, down (FALL_E / FALL_W, a vertical curve at
## either end) to SCAN_Y, level to TURN_Z, a quarter turn (east: left; west: right) and straight on into the side wall.
static func _line_path(n: int) -> Array:
	var east := n < 2
	var fall: Vector2 = FALL_E if east else FALL_W
	var r := _radius(n)
	var x: float = LINE_X[n]
	var z0 := Z0 - 0.25
	var m := (SCAN_Y - LINE_HI) / (fall.y - fall.x)
	var segs: Array = [["s", fall.x - BEND * 0.5 - z0]]
	_bend(segs, 0.0, m)
	segs.append(["s", fall.y - fall.x - BEND, m * (fall.y - fall.x - BEND)])
	_bend(segs, m, 0.0)
	segs.append(["s", TURN_Z - (fall.y + BEND * 0.5)])
	if east:
		segs.append(["a", r, -90.0])
		segs.append(["s", X1 + 0.25 - (x + r)])
	else:
		segs.append(["a", r, 90.0])
		segs.append(["s", (x - r) - (X0 - 0.25)])
	return _path(Vector3(x, LINE_HI, z0), 180.0, segs)


## Where line `n`'s side run starts (just out of its turn), its z there, and how far along its path that is.
static func run_start(n: int) -> Dictionary:
	var east := n < 2
	var r := _radius(n)
	var path := _line_path(n)
	var s_turn := _s_at_z(path, TURN_Z)
	var x: float = float(LINE_X[n]) + (r if east else -r)
	return {"s": s_turn + r * PI * 0.5, "x": x, "z": TURN_Z + r, "dir": 1.0 if east else -1.0}


## How far along line `n` its scan station's hold point is (where the story's bags stop).
static func scan_s(n: int) -> float:
	var rs := run_start(n)
	return float(rs.s) + absf(float(SCAN_X[n]) - float(rs.x))


## A vertical curve: BEND metres of short straights whose slope goes from `s0` to `s1`.
static func _bend(segs: Array, s0: float, s1: float, n := 6) -> void:
	for k in n:
		var sl := lerpf(s0, s1, (k + 0.5) / n)
		segs.append(["s", BEND / n, sl * BEND / n])


## How far along `path` it first reaches `z` (going south).
static func _s_at_z(path: Array, z: float) -> float:
	for f: Dictionary in path:
		if (f.p as Vector3).z >= z:
			return f.s
	return _path_len(path)


func _lines() -> void:
	var p := line_paths()
	# what stands on the floor where no leg may go, and where a line rests on a machine
	_keep_out.append(Rect2(STAIR_X.x - 0.15, STAIR_Z.y - 0.35, STAIR_X.y - STAIR_X.x + 0.3, STAIR_Z.x - STAIR_Z.y + 0.45))
	_no_support.append(Rect2(EDS_X.x, EDS_AT.z - EDS_LEN * 0.5 - 0.15, EDS_X.y - EDS_X.x, EDS_LEN + 0.3))
	var ax := atr_x(1)
	_no_support.append(Rect2(ax.x, atr_z(1) - ATR_LEN * 0.5 - 0.1, ax.y - ax.x, ATR_LEN + 0.2))
	for i in LINE_X.size():
		_register(p["l%d" % (i + 1)], float(LINE_W[i]) * 0.5 + 0.15, i + 1)
	var mats := [_m.case_dark, _m.case_dark, _m.case_navy, _m.case_red, _m.case_red2, _m.case_silver, _m.case_green,
		_m.case_grey, _m.case_grey, _m.case_blue, _m.case_purple, _m.case_orange, _m.case_dark]
	for n in LINE_X.size():
		var ln := BhsLine.new()
		ln.name = "Line%d" % (n + 1)
		ln.number = n + 1
		ln.rng.seed = 7100 + n * 31
		ln.bag_mats = mats
		ln.trim_mat = _m.black
		add_child(ln)
		lines.append(ln)
	for n in LINE_X.size():
		_line(n, p["l%d" % (n + 1)])
	_line_desk()
	for n in LINE_X.size():
		var st: Array = STATIONS[n]
		lines[n].build_station(Transform3D(Basis(Vector3.UP, st[1]), st[0]), _m, true)
	_eds()
	_tag_reader(1)
	for n in LINE_X.size():
		_scan_station(n, p["l%d" % (n + 1)])
	# the holes: a pair of lines through each, high in the far wall (from check-in), and in the west and east walls
	# where the side runs leave (to airside)
	for pair: Array in [[1, 0], [3, 2]]:
		var a: int = pair[0]            # (the pair's west line first)
		var b: int = pair[1]
		var x0: float = float(LINE_X[a]) - float(LINE_W[a]) * 0.5 - 0.17
		var x1: float = float(LINE_X[b]) + float(LINE_W[b]) * 0.5 + 0.17
		_wall_hole(Vector3((x0 + x1) * 0.5, LINE_HI, Z0), x1 - x0, 1.05, 0.0)
		_line_sign(Vector3((x0 + x1) * 0.5, LINE_HI + 1.12, Z0 + 0.02), 0.0, "FROM CHECK-IN")
	for pair: int in 2:
		var na: int = 0 if pair == 0 else 2         # (its lines)
		var nb: int = 1 if pair == 0 else 3
		var za: float = run_start(na).z
		var zb: float = run_start(nb).z
		var z_lo := minf(za, zb) - 0.72
		var z_hi := maxf(za, zb) + 0.72
		var wx: float = X1 if pair == 0 else X0
		var yaw := -PI / 2 if pair == 0 else PI / 2
		var inn := -1.0 if pair == 0 else 1.0       # (into the hall)
		_wall_hole(Vector3(wx, SCAN_Y, (z_lo + z_hi) * 0.5), z_hi - z_lo, 1.05, yaw)
		_line_sign(Vector3(wx + inn * 0.02, SCAN_Y + 1.12, (z_lo + z_hi) * 0.5), yaw, "TO AIRSIDE")
		for n in [na, nb]:
			_line_sign(Vector3(wx + inn * 0.02, SCAN_Y + 0.84, run_start(n).z), yaw, "LINE %d" % (n + 1))
	for n in LINE_X.size():
		_line_sign(Vector3(LINE_X[n], LINE_HI + 0.84, Z0 + 0.02), 0.0, "LINE %d" % (n + 1))
	_walkway()


## One line: its conveyor, the bags on it, its drives, pull cord, photo-eyes, beacons and sound.
func _line(n: int, path: Array) -> void:
	var ln := lines[n]
	var kind: String = LINE_KIND[n]
	var bw: float = LINE_W[n]
	var hw := bw * 0.5
	var east := n < 2
	ln.main = BhsLine.sample(path)
	ln.speed = 1.05 if kind == "roller" else 1.1
	ln.across_max = 0.04 if n == 1 else (0.08 if n == 2 else 0.12)
	ln.yaw_max = 0.06 if n == 1 else 0.3
	if n == 1:
		ln.trays = true
		ln.tray_mat = _m.tray
		ln.gap = 1.15
	ln.belts.append(_conveyor(path, kind, bw, n + 1))
	var total := _path_len(path)
	var sz := func(z: float) -> float: return _s_at_z(path, z)
	var fall: Vector2 = FALL_E if east else FALL_W
	var down := sz.call(fall.x) as float        # where it starts down
	var low := sz.call(fall.y) as float         # down at working height again
	var rs := run_start(n)
	var run: float = rs.s                       # out of the turn: the side run to the wall
	var scan := scan_s(n)
	var turn := sz.call(TURN_Z) as float
	# the side its fittings go on (+1 its left): the aisle's (LINE 2 and 3), the far one (1 and 4) going south; out of
	# the turn that is the side of each line's scan station
	var out_side: float = [1.0, -1.0, 1.0, -1.0][n]
	var drives: Array[float] = []
	var beacons: Array[float] = []
	# a pull cord down the side run on the station's side, and along the low run before the turn
	_pull_cord(path, run + 0.4, total - 0.8, out_side, hw + (0.05 if n == 1 else 0.08))
	var avoid := EDS_AT.z if east else atr_z(1)
	var avoid_len := EDS_LEN if east else ATR_LEN
	match n:
		0, 1:
			ln.populate()
			drives.assign([down * 0.5, turn + 0.2, total - 3.0])
			for ds in drives:
				_drive_under(_at_s(path, ds), -0.4 if n == 0 else -0.3)
			beacons.assign([down * 0.4 + n * 0.8, sz.call(EDS_AT.z - EDS_LEN * 0.5 - 0.9), total - 2.2 - n * 0.6])
		2:
			ln.populate()
			_pull_cord(path, low + 0.3, sz.call(atr_z(1) - ATR_LEN * 0.5 - 0.5), out_side, hw + 0.08)
			drives.assign([down * 0.5, turn + 0.4, total - 2.5])
			for ds in drives:
				_drive_under(_at_s(path, ds), -0.4)
			beacons.assign([down * 0.6, low + 0.5, total - 2.0])
		_:
			ln.populate()
			# a gearmotor every zone on its far side along the high run and down the fall (it reaches 0.5 m back along
			# the line from `s`): the beacons go between them
			var s: float = 1.2
			var k := 0
			while s < low - 0.6:
				_side_motor(_at_s(path, s), out_side, hw)
				if k % 3 == 0:
					drives.append(s)
				k += 1
				s += MOTOR_GAP
			beacons.assign([1.2 + MOTOR_GAP * 0.5, low + 0.6, total - 2.6])
	if kind != "roller":
		# warning stickers along its outer face (not on the machines, the turn or the scan spot)
		var k := 0
		var s: float = 1.4
		while s < total - 3.0:
			var z := (_at_s(path, s).p as Vector3).z
			if absf(z - avoid) > avoid_len * 0.5 + 0.4 and absf(s - scan) > 1.6 and (s < turn - 0.3 or s > run + 0.3):
				_sticker(_at_s(path, s), out_side, -0.15, k % 2 == 0, bw - 0.01)
			s += 6.5
			k += 1
	_photo_eyes(path, [1.5, low + 0.4, scan + 0.45, total - 1.4], hw + 0.04, 0.12)
	# beacons on that side, emitters along it
	for bsv in beacons:
		ln.add_beacon(_on(_at_s(path, bsv), Vector2(out_side * (hw + 0.14), 0.12)), _m)
	ln.add_emitter((_at_s(path, 1.2).p as Vector3) + Vector3(0, 0.1, 0), -12.0)
	var e: float = 4.0
	while e < total - 2.0:
		ln.add_emitter((_at_s(path, e).p as Vector3) + Vector3(0, 0.1, 0))
		e += 9.0
	for ds in drives:
		ln.add_drive((_at_s(path, ds).p as Vector3) + Vector3(0, -0.4, 0))


## The tag reader on the west pair's low run (pair 1): where it stands (z, its middle) and its body (x). The east pair
## (pair 0) has none: the screening machine reads its tags (atr_z(0) is the machine's middle).
static func atr_z(pair: int) -> float:
	if pair == 0:
		return EDS_AT.z
	return (FALL_W.y + BEND * 0.5 + TURN_Z) * 0.5


static func atr_x(pair: int) -> Vector2:
	var a: int = 1 if pair == 0 else 3          # (the pair's west line)
	var b: int = 0 if pair == 0 else 2
	return Vector2(float(LINE_X[a]) - float(LINE_W[a]) * 0.5 - 0.36, float(LINE_X[b]) + float(LINE_W[b]) * 0.5 + 0.36)


## The automatic tag reader (ATR) over a pair where it runs level just before its turn: a dark steel tunnel on the floor
## the belts run through, rubber curtains in both mouths, red laser windows inside (the bags' tags are read here; the
## ones it cannot read are scanned by hand at the stations past the turn), a status lamp and its plate. Solid at its
## sides. Bags a story adds unseen start inside it.
func _tag_reader(pair: int) -> void:
	var ax := atr_x(pair)
	var cz := atr_z(pair)
	var x0 := ax.x
	var x1 := ax.y
	var z0 := cz - ATR_LEN * 0.5
	var z1 := cz + ATR_LEN * 0.5
	var cx := (x0 + x1) * 0.5
	var w := x1 - x0
	var top := SCAN_Y + 0.78
	var body := _w(Color(0.2, 0.22, 0.22), {"metallic": 0.55, "roughness": 0.55, "rust": 0.35, "grime": 0.7})
	var red := Mats.emissive(Color(1.0, 0.08, 0.05), 2.4, Color(0.1, 0.01, 0.01))
	# the two side cabinets (on the floor) and the hood over the belts, a divider between the two lines
	for sx: float in [x0 + 0.13, x1 - 0.13]:
		_box(body, Vector3(sx, top * 0.5, cz), Vector3(0.26, top, ATR_LEN))
		Geo.blocker(self, Vector3(sx, top * 0.5, cz), Vector3(0.26, top, ATR_LEN))
	_box(body, Vector3(cx, top + 0.14, cz), Vector3(w, 0.28, ATR_LEN))
	_box(_m.void, Vector3(cx, top - 0.01, cz), Vector3(w - 0.54, 0.02, ATR_LEN - 0.04))
	var a: int = 1 if pair == 0 else 3
	var b: int = 0 if pair == 0 else 2
	var mid := (float(LINE_X[a]) + float(LINE_W[a]) * 0.5 + float(LINE_X[b]) - float(LINE_W[b]) * 0.5) * 0.5
	_box(body, Vector3(mid, top - 0.14, cz), Vector3(0.05, 0.28, ATR_LEN))
	# the mouths: a collar, rubber strips hanging over each line; the laser windows inside, both sides of each belt
	for zz: float in [z0, z1]:
		_box(_m.rust_dark, Vector3(cx, top + 0.02, zz), Vector3(w + 0.04, 0.06, 0.05))
		for n: int in [a, b]:
			var lx: float = LINE_X[n]
			var lw: float = LINE_W[n]
			for i in 6:
				var sx := lx - lw * 0.5 + 0.07 + i * (lw - 0.14) / 5.0
				_box(_m.rubber, Vector3(sx, top - 0.3, zz), Vector3(lw / 6.0 - 0.01, 0.56, 0.008))
	for n: int in [a, b]:
		var lx: float = LINE_X[n]
		var lw: float = LINE_W[n]
		for sd: float in [-1.0, 1.0]:
			var px := lx + sd * (lw * 0.5 + 0.09)
			var bx := Geo.box(self, Vector3(px, SCAN_Y + 0.32, cz), Vector3(0.012, 0.24, 0.5), red, false)
			bx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var hood := Geo.box(self, Vector3(lx, top - 0.025, cz), Vector3(0.5, 0.012, 0.03), red, false)
		hood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow := Geo.omni(self, Vector3(cx, SCAN_Y + 0.45, cz), Color(1.0, 0.1, 0.05), 0.5, 2.0)
	glow.light_specular = 0.0
	# the plate and a status lamp on the hood's south face
	_box(_m.label, Vector3(cx, top + 0.14, z1 + 0.003), Vector3(0.7, 0.14, 0.004))
	var l := _label("ATR · 태그 판독기", Vector3(cx, top + 0.14, z1 + 0.006), 0.0, 40, Color(0.06, 0.06, 0.06), 0.0018, "print")
	l.outline_size = 0
	Geo.fit(l, 0.62, 0.11)
	var lamp := Geo.cyl(self, Vector3(x1 - 0.13, top + 0.32, cz), 0.05, 0.09, Mats.emissive(Color(0.15, 1.0, 0.3), 1.6))
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Line `n`'s scan station beside its scan run (on the side out of its turn): the bags stop at a photo-eye (scan_s) in
## front of the operator's spot; a stand just upstream with a sloped terminal (its screen's text the story can set), a
## hand-scanner holster, a tag printer, an emergency stop on a yellow box ([E] 비상 정지 while the line runs: stops it),
## a stack lamp; a yellow box painted round the operator's spot; a lamp hung over it.
func _scan_station(n: int, path: Array) -> void:
	var ln := lines[n]
	var hw: float = float(LINE_W[n]) * 0.5
	var s := scan_s(n)
	var side: float = [1.0, -1.0, 1.0, -1.0][n]
	var f := _at_s(path, s)
	var fu := _at_s(path, s - 1.05)
	var lside := Vector3((f.l as Vector3).x, 0, (f.l as Vector3).z).normalized() * side     # (out from the line)
	var along := Vector3((f.t as Vector3).x, 0, (f.t as Vector3).z).normalized()
	var root := Node3D.new()
	root.name = "ScanStation%d" % (n + 1)
	add_child(root)
	var at: Vector3 = (fu.p as Vector3) + lside * (hw + 0.42)
	at.y = 0.0
	root.position = at
	root.basis = Basis(Vector3.UP, atan2(lside.x, lside.z))         # (+Z out from the line, to the walkway)
	var rb := root.basis
	# the stand: a base plate, a post, the sloped desk with the terminal, a shelf with the printer
	Geo.box(root, Vector3(0, 0.01, 0), Vector3(0.5, 0.02, 0.42), _m.steel_dark, false)
	Geo.box(root, Vector3(0, 0.5, -0.05), Vector3(0.1, 1.0, 0.1), _m.cabinet, false)
	var top := Node3D.new()
	top.transform = Transform3D(Basis(Vector3.RIGHT, -0.32), Vector3(0, 1.04, 0.0))
	root.add_child(top)
	Geo.box(top, Vector3(0, 0, 0), Vector3(0.56, 0.04, 0.42), _m.cabinet, false)
	Geo.box(top, Vector3(0, 0.16, -0.14), Vector3(0.44, 0.3, 0.05), _m.black, false)
	Geo.box(top, Vector3(0, 0.16, -0.112), Vector3(0.38, 0.24, 0.004), Mats.emissive(Color(0.05, 0.12, 0.14), 0.7), false)
	var lab := Geo.label(top, "LINE %d\nSCAN READY" % (n + 1), Vector3(0, 0.16, -0.108), 0.0, 44, Color(1, 1, 1), 0.0013, false, "lcd")
	lab.modulate = Color(0.55, 0.95, 1.0)
	Geo.fit(lab, 0.34, 0.2)
	# the hand scanner in its holster on the desk's right, a keypad on its left
	Geo.box(top, Vector3(0.2, 0.05, 0.08), Vector3(0.1, 0.06, 0.14), _m.black, false)
	Geo.box(top, Vector3(0.2, 0.1, 0.06), Vector3(0.06, 0.08, 0.1), _m.case_dark, false)
	var win := Geo.box(top, Vector3(0.2, 0.12, 0.112), Vector3(0.04, 0.02, 0.004), Mats.emissive(Color(1.0, 0.1, 0.05), 1.4), false)
	win.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Geo.box(top, Vector3(-0.17, 0.028, 0.08), Vector3(0.16, 0.016, 0.12), _m.steel_dark, false)
	Geo.box(root, Vector3(0, 0.62, -0.02), Vector3(0.42, 0.03, 0.34), _m.steel, false)
	Geo.box(root, Vector3(0.02, 0.73, -0.04), Vector3(0.24, 0.18, 0.22), _m.label, false)
	Geo.box(root, Vector3(0.02, 0.68, 0.075), Vector3(0.18, 0.02, 0.01), _m.black, false)
	Geo.blocker(root, Vector3(0, 0.62, -0.02), Vector3(0.56, 1.24, 0.42))
	# the emergency stop: a yellow box on the post's walkway face, the red mushroom
	Geo.box(root, Vector3(-0.17, 0.86, 0.25), Vector3(0.14, 0.14, 0.1), _m.btn_yellow, false)
	Geo.box(root, Vector3(-0.17, 0.95, 0.12), Vector3(0.04, 0.04, 0.2), _m.steel_dark, false)
	var es := Geo.cyl(root, Vector3(-0.17, 0.86, 0.32), 0.042, 0.035, _m.btn_red)
	es.rotation.x = PI / 2
	var stop := Interactable.create(root, Vector3(-0.17, 0.86, 0.33), Vector3(0.2, 0.2, 0.08), "비상 정지", func() -> void:
		Snd.play_at("button_press", root.to_global(Vector3(-0.17, 0.86, 0.32)), -4.0, 0.8, 3.0)
		ln.stop())
	stop.press_sound = ""
	stop.name = "ScanStop%d" % (n + 1)
	# (always live, like a real E-stop: pressed with the line standing it only clicks)
	# the stack lamp on the stand's back corner
	Geo.cyl(root, Vector3(0.24, 1.3, -0.16), 0.012, 0.5, _m.galv)
	var lamp_m := Mats.emissive(Color(0.15, 1.0, 0.3), 0.6, Color(0.02, 0.08, 0.03))
	var lamp := Geo.cyl(root, Vector3(0.24, 1.6, -0.16), 0.045, 0.1, lamp_m)
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Geo.cyl(root, Vector3(0.24, 1.66, -0.16), 0.047, 0.02, _m.black)
	# the operator's spot: a yellow box on the floor beside the hold point, a lamp hung over it
	var spot: Vector3 = (f.p as Vector3) + lside * (hw + 0.62)
	spot.y = 0.0
	for e: Array in [[Vector3(0, 0, 0.5), Vector3(1.0, 0, 0)], [Vector3(0, 0, -0.5), Vector3(1.0, 0, 0)],
			[Vector3(0.5, 0, 0), Vector3(0, 0, 1.0)], [Vector3(-0.5, 0, 0), Vector3(0, 0, 1.0)]]:
		var c: Vector3 = spot + rb * (e[0] as Vector3) * 1.0
		var sz3: Vector3 = rb * (e[1] as Vector3)
		_box(_m.yellow, c + Vector3(0, 0.003, 0), Vector3(maxf(absf(sz3.x), 0.06), 0.006, maxf(absf(sz3.z), 0.06)))
	var hang := spot + Vector3(0, HT, 0) - along * 0.2
	_rod(_m.steel, hang, hang - Vector3(0, HT - 3.0, 0), 0.008)
	Geo.cyl(self, hang - Vector3(0, HT - 2.95, 0), 0.22, 0.1, _m.steel_dark)
	var bulb := Geo.cyl(self, hang - Vector3(0, HT - 2.89, 0), 0.08, 0.04, _m.tube)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sp := Geo.spot(self, hang - Vector3(0, HT - 2.86, 0), to_global(spot), LIGHT, 2.6, 6.0, 38.0)
	sp.shadow_enabled = false
	sp.light_volumetric_fog_energy = 0.6
	scan_points.append({"s": s, "side": side, "pos": spot, "label": lab, "lamp": lamp_m, "lamp_mesh": lamp, "stop": stop, "root": root})


## The line control desk on the deck's north edge: a long steel console against the railing (the four panels stand on
## it, built by each BhsLine), a monitor, a phone, a binder, a mug, a chair, the desk's plate hung over it.
func _line_desk() -> void:
	var y := DECK_Y
	var cx := DESK.get_center().x
	var cz := DESK.get_center().y
	var w := DESK.size.x
	var d := DESK.size.y
	var top := 0.92
	_solid(_m.cabinet, Vector3(cx, y + top * 0.5, cz), Vector3(w, top, d))
	_box(_m.steel_dark, Vector3(cx, y + top + 0.015, cz), Vector3(w + 0.06, 0.03, d + 0.06))
	_box(_m.black, Vector3(cx, y + 0.06, DESK.end.y + 0.002), Vector3(w - 0.04, 0.1, 0.004))
	for k in 5:
		_box(_m.steel_dark, Vector3(DESK.end.x - 0.05 - k * (w - 0.1) / 4.0, y + top * 0.5, DESK.end.y + 0.003), Vector3(0.012, top - 0.12, 0.004))
	# the monitor at the west end showing the four lines, a phone, a binder, a mug
	var mx := DESK.position.x + 0.3
	_box(_m.black, Vector3(mx, y + top + 0.29, cz - 0.05), Vector3(0.52, 0.36, 0.06))
	_box(Mats.emissive(Color(0.05, 0.12, 0.14), 0.7), Vector3(mx, y + top + 0.29, cz - 0.015), Vector3(0.46, 0.31, 0.004))
	_rod(_m.steel, Vector3(mx, y + top + 0.03, cz - 0.08), Vector3(mx, y + top + 0.12, cz - 0.08), 0.02)
	var ml := _label("BHS LINE CONTROL\nL1  L2  L3  L4", Vector3(mx, y + top + 0.29, cz - 0.012), 0.0, 40, Color(1, 1, 1), 0.0013, "lcd")
	ml.modulate = Color(0.55, 0.95, 1.0)
	Geo.fit(ml, 0.4, 0.26)
	_box(_m.black, Vector3(DESK.end.x - 0.22, y + top + 0.06, cz + 0.18), Vector3(0.22, 0.06, 0.2))
	_box(_m.case_blue, Vector3(DESK.position.x + 0.95, y + top + 0.05, cz + 0.05), Vector3(0.24, 0.07, 0.3))
	OfficeKit.mug(self, Vector3(DESK.position.x + 0.75, y + top + 0.01, cz + 0.25))
	OfficeKit.steel_chair(self, Vector3(DESK.position.x - 0.6, y, cz + 0.9), PI + 0.5)      # (pushed off to the west end, clear of the operators' spots)


## A line's conveyor along `path` (the belt's or the rollers' top), its frame by `kind`:
##   "alu"    deep aluminium side panels with their joints and bolt rows, the return belt under it, steel legs
##   "green"  a belt between green channels, its return belt under it, green legs
##   "roller" green channels with a roller every ROLL_PITCH, a drive band under them and a return tier below, green
##            legs
## Supports every `leg_every` (_support: legs on the floor, rods to the slab where it is 1.95 m up or more), none where
## a machine carries it (_no_support); colliders where it is low enough to walk into. `id` = its footprint's
## (_register). Returns the material BhsLine moves (the belt's pattern, the rollers' turn).
func _conveyor(path: Array, kind: String, bw: float, id: int, leg_every := 2.0) -> ShaderMaterial:
	var hw := bw * 0.5
	var o := hw + 0.02
	var frame: Material = _m.alu if kind == "alu" else _m.green_frame
	var lo := -0.4 if kind == "alu" else (-0.3 if kind == "green" else -0.46)
	var hi := 0.12 if kind == "alu" else (0.07 if kind == "green" else 0.045)
	var gt := 0.04 if kind == "alu" else 0.05
	var moving: ShaderMaterial
	var total := _path_len(path)
	if kind == "roller":
		moving = (_m.roller as ShaderMaterial).duplicate() as ShaderMaterial
		var r := 0.042
		moving.set_shader_parameter("radius", r)
		# the channels (C sections, open outward), the rollers between them, the drive band under them
		for sd in [-1.0, 1.0]:
			var a: float = sd * o
			var b: float = sd * (o + 0.012)
			var c: float = sd * (o + 0.065)
			_sweep(path, _rect(minf(a, b), maxf(a, b), -0.2, hi), frame)
			_sweep(path, _rect(minf(a, c), maxf(a, c), hi - 0.014, hi), frame)
			_sweep(path, _rect(minf(a, c), maxf(a, c), -0.2, -0.186), frame)
			# the return tier: an angle rail each side lower down
			_sweep(path, _rect(minf(sd * (o - 0.03), c), maxf(sd * (o - 0.03), c), lo, lo + 0.035), frame)
		_sweep(path, _rect(-0.04, 0.04, -0.12, -0.105), _m.rubber)
		var s := ROLL_PITCH * 0.5
		while s < total:
			var f := _at_s(path, s)
			_rod(moving, _on(f, Vector2(-hw - 0.01, -r)), _on(f, Vector2(hw + 0.01, -r)), r)
			s += ROLL_PITCH
		s = 0.6
		while s < total:
			var f := _at_s(path, s)
			_rod(moving, _on(f, Vector2(-o + 0.02, lo + 0.07)), _on(f, Vector2(o - 0.02, lo + 0.07)), 0.03)
			_bar(frame, _on(f, Vector2(-o, -0.2)), _on(f, Vector2(o, -0.2)), 0.04, 0.03)
			s += 1.2
	else:
		moving = (_m.belt as ShaderMaterial).duplicate() as ShaderMaterial
		moving.set_shader_parameter("half_w", hw)
		_sweep(path, _rect(-hw, hw, -0.035, 0.0), moving)
		_sweep(path, _rect(-o, o, -0.11, -0.045), _m.steel_dark)
		_sweep(path, _rect(-hw + 0.03, hw - 0.03, lo + 0.07, lo + 0.085), _m.rubber)
		for sd in [-1.0, 1.0]:
			var a: float = sd * o
			var b: float = sd * (o + gt)
			_sweep(path, _rect(minf(a, b), maxf(a, b), lo, hi), frame)
			var c0: float = sd * (o - 0.015)
			var c1: float = sd * (o + gt + 0.02)
			_sweep(path, _rect(minf(c0, c1), maxf(c0, c1), hi, hi + 0.03), frame)
			var d0: float = sd * (o + gt)
			var d1: float = sd * (o + gt + 0.05)
			_sweep(path, _rect(minf(d0, d1), maxf(d0, d1), lo, lo + 0.03), frame)
		# return rollers under the belt
		var s := 1.0
		while s < total:
			var f := _at_s(path, s)
			_rod(_m.galv, _on(f, Vector2(-hw + 0.02, lo + 0.1)), _on(f, Vector2(hw - 0.02, lo + 0.1)), 0.03)
			s += 2.5
	# panel joints on both outer faces, bolt rows on the aluminium
	var s2 := 0.6
	var face := o + (0.012 if kind == "roller" else gt) + 0.002
	while s2 < total - 0.2:
		var f := _at_s(path, s2)
		for sd in [-1.0, 1.0]:
			_box(_m.steel_dark, _on(f, Vector2(sd * face, (maxf(lo, -0.2) + hi) * 0.5)), Vector3(1, 1, 1),
				Basis(f.l, f.u, f.t) * Basis.from_scale(Vector3(0.006, hi - maxf(lo, -0.2) - 0.02, 0.014)))
		s2 += 1.25 if kind == "alu" else 1.6
	if kind == "alu":
		s2 = 0.15
		while s2 < total - 0.1:
			var f := _at_s(path, s2)
			for sd in [-1.0, 1.0]:
				for b in [hi - 0.05, lo + 0.07]:
					var p0 := _on(f, Vector2(sd * (o + gt), b))
					_rod(_m.galv, p0, p0 + (f.l as Vector3) * sd * 0.008, 0.008)
			s2 += 0.3
	# supports
	var lm: Material = _m.steel if kind == "alu" else _m.green_frame
	s2 = 0.4
	while s2 < total - 0.2:
		var f := _at_s(path, s2)
		var c: Vector3 = f.p
		var skip := false
		for r: Rect2 in _no_support:
			if r.has_point(Vector2(c.x, c.z)):
				skip = true
		if not skip:
			_support(f, lm, lo, hi, o + gt * 0.5, id, true)
		s2 += leg_every
	# colliders
	var step := 0.9
	s2 = 0.0
	while s2 < total - 0.05:
		var s1 := minf(s2 + step, total)
		var fa := _at_s(path, s2)
		var fb := _at_s(path, s1)
		var mid := ((fa.p as Vector3) + (fb.p as Vector3)) * 0.5
		var low := minf((fa.p as Vector3).y, (fb.p as Vector3).y) + lo
		var gy := _ground(mid.x, mid.z, low)
		if low - gy < 1.95:
			var top := maxf((fa.p as Vector3).y, (fb.p as Vector3).y) + hi + 0.03
			var dh := Vector3((fb.p as Vector3).x - (fa.p as Vector3).x, 0, (fb.p as Vector3).z - (fa.p as Vector3).z)
			var ln := maxf(dh.length(), 0.05)
			Geo.blocker(self, Vector3(mid.x, (gy + top) * 0.5, mid.z), Vector3(bw + 0.2, top - gy, ln + 0.06), atan2(dh.x, dh.z))
		s2 = s1
	return moving


## One support at frame `f`, `half` out each side: a pair of legs (in `lm`) with a foot plate each, a tie low down (and
## a brace and a middle tie when tall), standing on the floor or a deck; or a pair of rods to the slab with a trapeze
## bar under the belt, where it is too high for legs, crosses the aisle, stands over another conveyor (or `hang` and
## 1.95 m up). Nothing where neither fits (rods would go through something above). Legs under a belt too high to have
## its own collider get one each.
func _support(f: Dictionary, lm: Material, lo: float, hi: float, half: float, id: int, hang: bool) -> void:
	var c: Vector3 = f.p
	var bottom := c.y + lo
	var gy := _ground(c.x, c.z, bottom)
	var h := bottom - gy
	if h <= 0.1:
		return
	var tops: Array[Vector3] = [_on(f, Vector2(-half, lo)), _on(f, Vector2(half, lo))]
	var aisle := c.x > LINES[0] - 0.3 and c.x < LINES[1] + 0.3
	var up := h > 3.3 or (gy > 0.0 and h > 1.95) or (aisle and bottom > 2.0) or (hang and h > 1.95)
	if not up:
		for t in tops:
			if _foot_taken(t.x, t.z, bottom, id):
				up = true
	if up:
		for t in tops:
			if _above_taken(t.x, t.z, c.y + hi, id):
				return
		for t in tops:
			_rod(_m.steel, t, Vector3(t.x, _hang_top(t.x, t.z, c.y + hi), t.z), 0.012)
			_rod(_m.steel_dark, t + Vector3(0, 0.03, 0), t + Vector3(0, 0.11, 0), 0.022)
		_bar(_m.steel, tops[0] - Vector3(0, 0.03, 0), tops[1] - Vector3(0, 0.03, 0), 0.05, 0.05)
		return
	for t in tops:
		_bar(lm, Vector3(t.x, gy, t.z), t, 0.06, 0.06)
		_boxy(_m.steel_dark, Vector3(t.x, gy + 0.006, t.z), Vector3(0.16, 0.012, 0.16), atan2((f.d as Vector3).x, (f.d as Vector3).z))
		if h >= 1.95:
			Geo.blocker(self, Vector3(t.x, gy + h * 0.5, t.z), Vector3(0.1, h, 0.1))
	var b0 := Vector3(tops[0].x, gy + minf(0.18, h * 0.3), tops[0].z)
	var b1 := Vector3(tops[1].x, gy + minf(0.18, h * 0.3), tops[1].z)
	_bar(lm, b0, b1, 0.05, 0.05)
	if h > 1.2:
		_bar(lm, b0, tops[1] - Vector3(0, 0.1, 0), 0.04, 0.04)
		_bar(lm, Vector3(tops[0].x, gy + h * 0.55, tops[0].z), Vector3(tops[1].x, gy + h * 0.55, tops[1].z), 0.05, 0.05)


## A gearmotor bolted to a roller line's side channel at frame `f` (`sgn` +1 its left, -1 its right), as in the photo:
## a plate on the channel, the right-angle gearbox just under the rollers, the finned motor along the line with its
## fan cowl upstream, a terminal box and its cable down to the frame. Solid.
func _side_motor(f: Dictionary, sgn: float, hw: float) -> void:
	var side := Vector3((f.l as Vector3).x, 0, (f.l as Vector3).z).normalized() * sgn
	var d := Vector3((f.t as Vector3).x, 0, (f.t as Vector3).z).normalized()
	var yaw := atan2(side.x, side.z)
	var by := Basis(Vector3.UP, yaw)                 # local x along the line, z out from it
	var face := _on(f, Vector2(sgn * (hw + 0.02 + 0.065), -0.09))
	_box(_m.steel_dark, face + side * 0.006, Vector3(0.28, 0.2, 0.012), by)
	var gb := face + side * 0.125 + Vector3(0, -0.03, 0)
	_box(_m.motor_grey, gb, Vector3(0.2, 0.24, 0.23), by)
	_box(_m.motor_grey, gb + Vector3(0, 0.13, 0), Vector3(0.16, 0.03, 0.19), by)
	_rod(_m.steel_dark, gb - side * 0.12, gb - side * 0.13 + Vector3(0, 0.0, 0), 0.05)
	var m0 := gb - d * 0.1 + side * 0.01
	var m1 := m0 - d * 0.3
	_rod(_m.motor_grey, m0, m1, 0.075)
	for i in 10:
		var a := TAU * i / 10.0
		var q := (side * cos(a) + Vector3.UP * sin(a)) * 0.078
		_bar(_m.motor_grey, m0 + q - d * 0.02, m1 + q + d * 0.02, 0.01, 0.022)
	_rod(_m.motor_dark, m1, m1 - d * 0.085, 0.082)
	_rod(_m.black, m1 - d * 0.085, m1 - d * 0.09, 0.064)
	var tb := m0 - d * 0.1 + Vector3(0, 0.095, 0)
	_box(_m.motor_grey, tb, Vector3(0.12, 0.06, 0.1), by)
	# the cable out of the terminal box and down into the frame
	var pts := [tb + side * 0.05, tb + side * 0.09 - Vector3(0, 0.08, 0), face + side * 0.05 - d * 0.32 + Vector3(0, -0.2, 0),
		face + side * 0.01 - d * 0.42 + Vector3(0, -0.12, 0)]
	for i in pts.size() - 1:
		_rod(_m.black, pts[i], pts[i + 1], 0.012)
	Geo.blocker(self, face + side * 0.15 - d * 0.18 + Vector3(0, -0.04, 0), Vector3(0.62, 0.3, 0.3), yaw)


## The screening machine (EDS-2) as the photo's rusting hopper: a big steel box on four legs over LINE 1 and LINE 2
## where they run level, the lines going in through lead-curtained mouths in its north face and out of its south
## face (2026-12-14: they run south now); stiffener ribs, a bolted hatch, a ladder up its east end, a chute and pipes on top, an orange beacon on top
## at its west end ("EdsLamp", the story's alarm) and a red one on its south face, its plate, and the operator's
## monitor on an arm out over the aisle (EDS_SCREEN).
func _eds() -> void:
	var c := EDS_AT
	var x0 := EDS_X.x
	var x1 := EDS_X.y
	var z0 := c.z - EDS_LEN * 0.5         # (north face)
	var z1 := c.z + EDS_LEN * 0.5         # (south face)
	var y0 := EDS_LOW
	var y1 := EDS_H
	var cx := (x0 + x1) * 0.5
	var w := x1 - x0
	_solid(_m.rust, Vector3(cx, (y0 + y1) * 0.5, c.z), Vector3(w, y1 - y0, EDS_LEN))
	# its bottom lip and the top's rim
	_box(_m.rust_dark, Vector3(cx, y0 + 0.04, c.z), Vector3(w + 0.08, 0.08, EDS_LEN + 0.08))
	_box(_m.rust_dark, Vector3(cx, y1 - 0.05, c.z), Vector3(w + 0.1, 0.1, EDS_LEN + 0.1))
	# legs (H sections) at the corners with knee braces, a plate under each
	for lx: float in [x0 + 0.08, x1 - 0.08]:
		for lz: float in [z0 + 0.08, z1 - 0.08]:
			_solid(_m.rust_dark, Vector3(lx, y0 * 0.5, lz), Vector3(0.16, y0, 0.16))
			_box(_m.rust_dark, Vector3(lx, 0.01, lz), Vector3(0.3, 0.02, 0.3))
			var inx := signf(cx - lx)
			_bar(_m.rust_dark, Vector3(lx, y0 - 0.45, lz), Vector3(lx + inx * 0.4, y0, lz), 0.06, 0.06)
	# stiffener ribs round it (vertical on the long sides, across the ends) and a band at mid height
	for k in 5:
		var z := z0 + 0.25 + k * (EDS_LEN - 0.5) / 4.0
		for sx: float in [x0 - 0.025, x1 + 0.025]:
			_box(_m.rust_dark, Vector3(sx, (y0 + y1) * 0.5, z), Vector3(0.05, y1 - y0 - 0.1, 0.08))
	for sz: float in [z0 - 0.025, z1 + 0.025]:
		for k in 4:
			var x := x0 + 0.2 + k * (w - 0.4) / 3.0
			if absf(x - LINE_X[0]) < 0.62 or absf(x - LINE_X[1]) < 0.58:
				continue                        # (not across the mouths)
			_box(_m.rust_dark, Vector3(x, (y0 + y1) * 0.5, sz), Vector3(0.08, y1 - y0 - 0.1, 0.05))
		_box(_m.rust_dark, Vector3(cx, 2.55, sz), Vector3(w, 0.1, 0.06))
	for sx: float in [x0 - 0.03, x1 + 0.03]:
		_box(_m.rust_dark, Vector3(sx, 2.55, c.z), Vector3(0.06, 0.1, EDS_LEN))
	# the mouths: dark openings over each line, a collar round them, lead curtain strips hanging in them
	for n in 2:
		var lx: float = LINE_X[n]
		var mw: float = float(LINE_W[n]) + 0.24
		var my0 := SCAN_Y - 0.08
		var my1 := SCAN_Y + 0.72
		for sz: float in [z0, z1]:
			var nn := 1.0 if sz > c.z else -1.0
			_box(_m.void, Vector3(lx, (my0 + my1) * 0.5, sz + nn * 0.004), Vector3(mw, my1 - my0, 0.01))
			_box(_m.rust_dark, Vector3(lx, my1 + 0.04, sz + nn * 0.03), Vector3(mw + 0.12, 0.08, 0.06))
			for sd: float in [-1.0, 1.0]:
				_box(_m.rust_dark, Vector3(lx + sd * (mw * 0.5 + 0.03), (my0 + my1) * 0.5, sz + nn * 0.03), Vector3(0.06, my1 - my0, 0.06))
			for i in 6:
				_box(_m.rubber, Vector3(lx - mw * 0.5 + 0.08 + i * (mw - 0.16) / 5.0, (my0 + 0.06 + my1) * 0.5, sz + nn * 0.012),
					Vector3(0.12, my1 - my0 - 0.06, 0.006))
	# a bolted inspection hatch on the aisle side, a hinge, a handle; a rust run under it
	var hx := x0 - 0.052
	_box(_m.rust_dark, Vector3(hx, 1.9, c.z + 0.35), Vector3(0.012, 0.9, 0.8))
	for k in 8:
		var a := TAU * k / 8.0
		_box(_m.galv, Vector3(hx - 0.01, 1.9 + sin(a) * 0.4, c.z + 0.35 + cos(a) * 0.35), Vector3(0.02, 0.03, 0.03))
	_bar(_m.galv, Vector3(hx - 0.04, 1.75, c.z + 0.05), Vector3(hx - 0.04, 2.05, c.z + 0.05), 0.025, 0.025)
	# the plate and a radiation label
	var pl := Geo.box(self, Vector3(x0 - 0.056, 3.2, c.z + 0.35), Vector3(0.012, 0.16, 0.6), _m.label, false)
	pl.name = "EdsPlate"
	var pt := _label("EDS-2", Vector3(x0 - 0.0625, 3.2, c.z + 0.35), -PI / 2, 64, Color(0.08, 0.08, 0.08), 0.0028, "print")
	pt.outline_size = 0
	Geo.fit(pt, 0.5, 0.13)
	_box(_m.sticker, Vector3(x0 - 0.056, 3.2, c.z - 0.55), Vector3(0.006, 0.3, 0.3))
	# a ladder up its east end, a chute and pipes on top, a vent stack
	for sz: float in [z0 + 0.6, z0 + 1.05]:
		_bar(_m.rust_dark, Vector3(x1 + 0.2, 0.0, sz), Vector3(x1 + 0.2, y1 + 0.95, sz), 0.05, 0.05)
	var r := 0.3
	while r < y1 + 0.9:
		_bar(_m.rust_dark, Vector3(x1 + 0.2, r, z0 + 0.6), Vector3(x1 + 0.2, r, z0 + 1.05), 0.025, 0.025)
		r += 0.3
	for sz: float in [z0 + 0.6, z0 + 1.05]:
		_bar(_m.rust_dark, Vector3(x1 + 0.03, 1.2, sz), Vector3(x1 + 0.2, 1.2, sz), 0.04, 0.04)
		_bar(_m.rust_dark, Vector3(x1 + 0.03, 3.4, sz), Vector3(x1 + 0.2, 3.4, sz), 0.04, 0.04)
	Geo.blocker(self, Vector3(x1 + 0.2, 1.0, z0 + 0.825), Vector3(0.1, 2.0, 0.55))
	_box(_m.rust, Vector3(cx + 0.3, y1 + 0.35, c.z - 0.3), Vector3(1.1, 0.7, 1.0))
	_box(_m.rust_dark, Vector3(cx + 0.3, y1 + 0.72, c.z - 0.3), Vector3(1.2, 0.06, 1.1))
	_rod(_m.rust, Vector3(cx - 0.6, y1, c.z + 0.7), Vector3(cx - 0.6, y1 + 0.9, c.z + 0.7), 0.12)
	_rod(_m.rust_dark, Vector3(cx - 0.6, y1 + 0.9, c.z + 0.7), Vector3(cx - 0.6, y1 + 0.95, c.z + 0.7), 0.16)
	_rod(_m.pipe, Vector3(cx + 0.9, y1 + 0.2, c.z - 0.9), Vector3(cx + 0.9, y1 + 0.2, Z0 + 0.2), 0.07)
	_rod(_m.pipe, Vector3(cx + 0.9, y1 + 0.2, c.z - 0.9), Vector3(cx + 0.9, y1, c.z - 0.9), 0.07)
	# the beacons: orange on top at its west end (the status lamp, the story's alarm), red on its south face
	var lp := _beacon(Vector3(x0 + 0.25, y1, z1 - 0.3), _m.orange, BEACON, 1.3)
	lp.name = "EdsLamp"
	_beacon_side(Vector3(x0 + 0.35, 2.3, z1 + 0.05), 0.0, _m.red_lamp, Color(1.0, 0.1, 0.05), 0.9)
	# the operator's monitor on its arm out over the aisle (its face at EDS_SCREEN, facing -X)
	var sc := EDS_SCREEN
	_rod(_m.rust_dark, Vector3(x0, 1.3, sc.z), Vector3(sc.x + 0.05, 1.3, sc.z), 0.025)
	_rod(_m.rust_dark, Vector3(sc.x + 0.05, 1.3, sc.z), Vector3(sc.x + 0.05, sc.y - 0.1, sc.z), 0.022)
	_box(_m.black, Vector3(sc.x + 0.027, sc.y, sc.z), Vector3(0.05, 0.32, 0.48))
	_box(_m.cyan, Vector3(sc.x + 0.0015, sc.y, sc.z), Vector3(0.004, 0.26, 0.42))
	Geo.blocker(self, Vector3(sc.x + 0.15, 1.3, sc.z), Vector3(0.3, 0.6, 0.5))
	var h := Snd.make_loop("machine_hum_loop", self, -24.0, 3.0, 14.0)
	h.position = c + Vector3(0, 1.8, 0)
	_start(h)


## A beacon standing on a surface at `at`: a dark base, a lens of `mat` in a wire cage, its light (`col`, `energy`).
## Returns the lens.
func _beacon(at: Vector3, mat: Material, col: Color, energy: float) -> MeshInstance3D:
	Geo.cyl(self, at + Vector3(0, 0.04, 0), 0.07, 0.08, _m.steel_dark)
	var lens := Geo.cyl(self, at + Vector3(0, 0.16, 0), 0.06, 0.16, mat)
	lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		var q := Vector3(cos(a), 0, sin(a)) * 0.072
		_bar(_m.steel_dark, at + q + Vector3(0, 0.08, 0), at + q + Vector3(0, 0.25, 0), 0.008, 0.008)
	Geo.cyl(self, at + Vector3(0, 0.255, 0), 0.075, 0.012, _m.steel_dark)
	var l := Geo.omni(self, at + Vector3(0, 0.2, 0), col, energy, 5.5)
	l.light_volumetric_fog_energy = 2.0
	l.light_specular = 0.3
	return lens


## A beacon on a bracket out from a face (its normal turned by `yaw` from +Z).
func _beacon_side(at: Vector3, yaw: float, mat: Material, col: Color, energy: float) -> void:
	var n := Basis(Vector3.UP, yaw) * Vector3(0, 0, 1)
	_box(_m.steel_dark, at + n * 0.04, Vector3(0.1, 0.1, 0.08), Basis(Vector3.UP, yaw))
	_bar(_m.steel_dark, at + n * 0.08, at + n * 0.16, 0.04, 0.04)
	_beacon(at + n * 0.16 + Vector3(0, -0.06, 0), mat, col, energy)


## The aisle down the middle of the lines (the photo's): the hall's own wet concrete, a few fittings over it (most
## dead), the dark double door at its far end with two bare tubes over it.
func _walkway() -> void:
	var cx := (WALK.x + WALK.y) * 0.5
	for j in FIT_Z.size():
		_fitting(Vector3(cx, 6.1, FIT_Z[j] - 1.0), j != 2, false)      # (the first over the deck)
	_far_door()


## The control room's vent (2026-12-12, user: "환풍구로 나가게 하고싶어" — B1 is left through it): a louvred grille low in
## the room's south wall (the hall's), a galvanised duct VENT_W x VENT_H behind it running DUCT_LEN south (too low to
## stand in: you go through crouched) to a square shaft going up, a ladder up its far wall into the dark, a faint cold
## light far up. The duct and shaft are sealed (no hall light reaches in: the flashlight, a faint glow at the mouth, the
## light up the shaft). The grille is shut and solid until a story opens it (open_vent); its [E] is off till then.
func _vent() -> void:
	var root := Node3D.new()
	root.name = "Vent"
	add_child(root)
	var x := VENT_X
	var hw := VENT_W * 0.5
	var z0 := Z1 + WALL_T
	var z1 := z0 + DUCT_LEN
	var sh := SHAFT * 0.5
	var sheet := _w(Color(0.5, 0.52, 0.5), {"metallic": 0.55, "roughness": 0.5, "rust": 0.4, "grime": 0.8, "scratches": 0.3})
	var dark := Mats.std(Color(0.07, 0.07, 0.07), 0.8)
	var t := 0.04
	# the duct: floor (its top at the hall's floor), walls, roof; a seam band round it every 1.2 m
	Geo.box(root, Vector3(x, -0.03, (z0 + z1 + SHAFT) * 0.5), Vector3(SHAFT + 2 * t, 0.06, z1 + SHAFT - z0), sheet)
	for sx: float in [-1.0, 1.0]:
		Geo.box(root, Vector3(x + sx * (hw + t * 0.5), VENT_H * 0.5, (z0 + z1) * 0.5), Vector3(t, VENT_H, DUCT_LEN), sheet)
	Geo.box(root, Vector3(x, VENT_H + t * 0.5, (z0 + z1) * 0.5), Vector3(VENT_W + 2 * t, t, DUCT_LEN), sheet)
	var z := z0 + 1.2
	while z < z1 - 0.3:
		Geo.box(root, Vector3(x, 0.004, z), Vector3(VENT_W, 0.008, 0.05), dark, false)
		for sx: float in [-1.0, 1.0]:
			Geo.box(root, Vector3(x + sx * (hw - 0.006), VENT_H * 0.5, z), Vector3(0.012, VENT_H, 0.05), dark, false)
		Geo.box(root, Vector3(x, VENT_H - 0.006, z), Vector3(VENT_W, 0.012, 0.05), dark, false)
		z += 1.2
	# dust and what has been dropped in it: a torn paper tag, a few bolts, grey fluff along the corners
	var dust := Mats.std(Color(0.3, 0.29, 0.27), 1.0)
	for sx: float in [-1.0, 1.0]:
		Geo.box(root, Vector3(x + sx * (hw - 0.06), 0.006, (z0 + z1) * 0.5), Vector3(0.12, 0.012, DUCT_LEN - 0.2), dust, false)
	var tag := Node3D.new()
	root.add_child(tag)
	tag.position = Vector3(x + 0.18, 0.004, z1 - 1.6)
	tag.rotation.y = 0.7
	Geo.box(tag, Vector3.ZERO, Vector3(0.06, 0.002, 0.13), Mats.std(Color(0.78, 0.75, 0.66), 0.85), false)
	Geo.box(tag, Vector3(0, 0.0015, 0.035), Vector3(0.045, 0.001, 0.012), Mats.std(Color(0.55, 0.08, 0.06), 0.6), false)
	for b: Vector3 in [Vector3(-0.3, 0, 2.1), Vector3(0.25, 0, 3.4), Vector3(-0.12, 0, 4.9)]:
		Geo.box(root, Vector3(x + b.x, 0.012, z0 + b.z), Vector3(0.03, 0.024, 0.03), _m.steel_dark, false)
	# the shaft: three full walls, the wall over the duct's mouth, a lid; the ladder up its far wall
	var sy := SHAFT_H * 0.5
	Geo.box(root, Vector3(x - sh - t * 0.5, sy, z1 + sh), Vector3(t, SHAFT_H, SHAFT + 2 * t), sheet)
	Geo.box(root, Vector3(x + sh + t * 0.5, sy, z1 + sh), Vector3(t, SHAFT_H, SHAFT + 2 * t), sheet)
	Geo.box(root, Vector3(x, sy, z1 + SHAFT + t * 0.5), Vector3(SHAFT, SHAFT_H, t), sheet)
	for sx: float in [-1.0, 1.0]:
		var w := sh - hw - t
		Geo.box(root, Vector3(x + sx * (hw + t + w * 0.5), sy, z1 - t * 0.5), Vector3(w, SHAFT_H, t), sheet)
	Geo.box(root, Vector3(x, (VENT_H + t + SHAFT_H) * 0.5, z1 - t * 0.5), Vector3(VENT_W + 2 * t, SHAFT_H - VENT_H - t, t), sheet)
	Geo.box(root, Vector3(x, SHAFT_H + 0.03, z1 + sh), Vector3(SHAFT + 2 * t, 0.06, SHAFT + 2 * t), dark, false)
	var rail := _w(Color(0.3, 0.31, 0.3), {"metallic": 0.5, "rust": 0.7, "scratches": 0.5})
	var lz := z1 + SHAFT - 0.17
	for sx: float in [-1.0, 1.0]:
		Geo.box(root, Vector3(x + sx * 0.22, SHAFT_H * 0.5, lz), Vector3(0.05, SHAFT_H, 0.05), rail, false)
		var yb := 0.6
		while yb < SHAFT_H:
			Geo.box(root, Vector3(x + sx * 0.22, yb, lz + 0.09), Vector3(0.04, 0.04, 0.14), rail, false)
			yb += 1.8
	var ry := 0.3
	while ry < SHAFT_H - 0.3:
		Geo.box(root, Vector3(x, ry, lz), Vector3(0.44, 0.028, 0.028), rail, false)
		ry += 0.3
	Geo.blocker(root, Vector3(x, SHAFT_H * 0.5, lz + 0.02), Vector3(0.52, SHAFT_H, 0.12))
	# far up: a grate with a faint cold light behind it (the only light in there)
	var glow := Mats.emissive(Color(0.6, 0.7, 0.8), 0.6, Color(0.3, 0.34, 0.38))
	Geo.box(root, Vector3(x, SHAFT_H - 0.02, z1 + sh), Vector3(SHAFT - 0.2, 0.01, SHAFT - 0.2), glow, false)
	for k in 6:
		Geo.box(root, Vector3(x - sh + 0.25 + k * 0.2, SHAFT_H - 0.05, z1 + sh), Vector3(0.03, 0.04, SHAFT - 0.1), dark, false)
	var up := Geo.omni(root, Vector3(x, SHAFT_H - 0.8, z1 + sh), Color(0.6, 0.7, 0.8), 0.5, 9.0)
	up.light_specular = 0.2
	up.light_volumetric_fog_energy = 0.0
	var mouth := Geo.omni(root, Vector3(x, 0.7, z0 + 0.4), FACTORY, 0.2, 2.6)
	mouth.light_specular = 0.0
	mouth.light_volumetric_fog_energy = 0.0
	Lift._reverb(root, Vector3(x, VENT_H * 0.5, (z0 + z1) * 0.5), Vector3(VENT_W, VENT_H, DUCT_LEN), "RevTight", 0.7)
	Geo.seal(root)
	# the grille: on the control room's side (the room's light on it), louvres, four screws; solid till it is opened
	var grille := Node3D.new()
	grille.name = "VentGrille"
	add_child(grille)
	grille.position = Vector3(x, 0.0, Z1 - 0.014)
	var gm := _w(Color(0.62, 0.64, 0.62), {"metallic": 0.4, "roughness": 0.55, "rust": 0.3, "grime": 0.7, "scratches": 0.4})
	var gw := VENT_W + 0.08
	var gh := VENT_H + 0.06
	Geo.box(grille, Vector3(0, gh - 0.025, 0), Vector3(gw, 0.05, 0.024), gm, false)
	Geo.box(grille, Vector3(0, 0.025, 0), Vector3(gw, 0.05, 0.024), gm, false)
	for sx: float in [-1.0, 1.0]:
		Geo.box(grille, Vector3(sx * (gw * 0.5 - 0.025), gh * 0.5, 0), Vector3(0.05, gh, 0.024), gm, false)
	var n := 11
	for k in n:
		var yy := 0.1 + (gh - 0.2) * (k + 0.5) / n
		var slat := Geo.box(grille, Vector3(0, yy, 0.0), Vector3(gw - 0.1, 0.075, 0.008), gm, false)
		slat.rotation.x = 0.7
	Geo.box(grille, Vector3(0, gh * 0.5, 0.012), Vector3(gw - 0.1, gh - 0.1, 0.002), _m.void, false)
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		Geo.box(grille, Vector3(c.x * (gw * 0.5 - 0.025), gh * 0.5 + c.y * (gh * 0.5 - 0.025), -0.014), Vector3(0.018, 0.018, 0.006), _m.steel_dark, false)
	var block := Geo.blocker(self, Vector3(x, VENT_H * 0.5, Z1 + WALL_T * 0.5), Vector3(VENT_W, VENT_H, WALL_T))
	var use := Interactable.create(grille, Vector3(0, gh * 0.5, -0.05), Vector3(gw, gh, 0.12), "환기구 덮개 열기", Callable())
	use.press_sound = ""
	use.enabled = false
	vent = {"root": root, "grille": grille, "use": use, "block": block, "open": false,
		"mouth": Vector3(x, 0.0, Z1), "shaft": Vector3(x, 0.0, z1 + sh)}


## Opens the control room's vent: the grille comes away and falls flat into the room (animate) — or lies there already.
func open_vent(animate := true) -> void:
	if vent.open:
		return
	vent.open = true
	(vent.block as StaticBody3D).collision_layer = 0
	(vent.use as Interactable).enabled = false
	(vent.use as Interactable).collision_layer = 0
	var g: Node3D = vent.grille
	if not animate:
		g.rotation.x = -PI / 2 + 0.02
		g.position.y = 0.012
		return
	var at := g.global_position + Vector3(0, 0.6, 0)
	Snd.play_at("padlock_hit_1", at, -6.0, 0.7, 4.0, 25.0)
	var tw := g.create_tween()
	tw.tween_property(g, "rotation:x", -0.12, 0.08)
	tw.tween_interval(0.25)
	tw.tween_property(g, "rotation:x", -PI / 2 + 0.02, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(g, "position:y", 0.012, 0.38)
	tw.tween_callback(func() -> void:
		Snd.play_at("door_slam", at + Vector3(0, -0.5, -0.5), -4.0, 1.45, 5.0, 40.0)
		Snd.play_at("chain_drop", at + Vector3(0, -0.5, -0.5), -10.0, 1.3, 4.0, 25.0))
	tw.tween_property(g, "rotation:x", -PI / 2 + 0.07, 0.07)
	tw.tween_property(g, "rotation:x", -PI / 2 + 0.02, 0.09)


## The dark double door at the aisle's far end (FAR_DOOR, in the north wall): a steel frame, two rusting leaves with
## wired-glass lights and push plates, a step; two bare tubes on brackets over it light it and the floor before it.
func _far_door() -> void:
	var at := FAR_DOOR
	var w := 1.9
	var h := 2.4
	var f := at.z + 0.02
	_box(_m.rust_dark, Vector3(at.x, h * 0.5 + 0.03, f + 0.03), Vector3(w + 0.24, h + 0.06, 0.06))
	_box(_m.void, Vector3(at.x, h * 0.5, f + 0.062), Vector3(w, h, 0.004))
	for sd: float in [-1.0, 1.0]:
		var lc := Vector3(at.x + sd * w * 0.25, h * 0.5, f + 0.075)
		_box(_m.rust, lc, Vector3(w * 0.5 - 0.02, h - 0.02, 0.03))
		_box(_m.black, lc + Vector3(0, 0.5, 0.017), Vector3(0.26, 0.34, 0.004))
		_box(_m.steel_dark, lc + Vector3(-sd * 0.3, 0.02, 0.022), Vector3(0.1, 0.3, 0.012))
		_box(_m.rust_dark, lc + Vector3(0, -h * 0.5 + 0.18, 0.017), Vector3(w * 0.5 - 0.06, 0.3, 0.004))
	_box(_m.black, Vector3(at.x, h * 0.5, f + 0.091), Vector3(0.012, h - 0.04, 0.004))
	_box(_m.rust_dark, Vector3(at.x, 0.03, f + 0.25), Vector3(w + 0.3, 0.06, 0.4))
	Geo.blocker(self, Vector3(at.x, h * 0.5, f + 0.06), Vector3(w + 0.24, h, 0.12))
	for sd: float in [-1.0, 1.0]:
		var p := Vector3(at.x + sd * 0.55, h + 0.55, f + 0.16)
		_bar(_m.steel_dark, Vector3(p.x, p.y + 0.04, f), Vector3(p.x, p.y + 0.04, p.z), 0.03, 0.03)
		_rod(_m.tube, p + Vector3(-0.6, 0, 0), p + Vector3(0.6, 0, 0), 0.019)
		_box(_m.steel_dark, p + Vector3(-0.62, 0.0, 0), Vector3(0.04, 0.07, 0.07))
		_box(_m.steel_dark, p + Vector3(0.62, 0.0, 0), Vector3(0.04, 0.07, 0.07))
	var l := Geo.area_light(self, Vector3(at.x, h + 0.5, f + 0.2), Vector2(2.3, 0.1), LIGHT, 3.2, 10.0, true)
	l.light_volumetric_fog_energy = 0.9
	l.rotation.x = -PI / 2 - 0.5        # (down and out from the wall)


# --------------------------------------------------------------------------------------------
# the plant round the lines: big rusting pipes along the hall, beacons, steam
func _plant() -> void:
	# the big pipes high along both sides of the aisle (over the deck too: clear of heads there)
	for bp: Vector2 in BIG_PIPES:
		_big_pipe(bp.x, bp.y, 0.3, PIPE_UP_Z)
	# beacons: one on the BHS column's side over the deck, one on the column behind the west lines
	_beacon_side(Vector3(-2.25 + COL * 0.5, 4.4, -9.3), PI / 2, _m.orange, BEACON, 0.9)
	_beacon_side(Vector3(-2.25 + COL * 0.5, 2.7, -24.5), PI / 2, _m.orange, BEACON, 1.0)
	# steam: out of a floor drain in the aisle by the lobby's opening, by a pipe stub behind the east lines, near the
	# far door
	_drain(Vector3(4.3, 0, -15.6))
	_steam(Vector3(4.3, 0.05, -15.6), 1.0)
	_rod(_m.rust, Vector3(13.3, 0, -23.4), Vector3(13.3, 0.55, -23.4), 0.09)
	_rod(_m.rust_dark, Vector3(13.3, 0.55, -23.4), Vector3(13.3, 0.6, -23.4), 0.12)
	Geo.blocker(self, Vector3(13.3, 0.3, -23.4), Vector3(0.24, 0.6, 0.24))
	_steam(Vector3(13.3, 0.6, -23.4), 0.7)
	_drain(FAR_STEAM)
	_steam(FAR_STEAM + Vector3(0, 0.05, 0), 0.8)


# --------------------------------------------------------------------------------------------
# the lobby (LOBBY): its north wall with the wide opening onto the floor, the deck over it (a concrete slab, its
# underside the lobby's ceiling) with its railings and the line desk, the stair up to it, the lobby's own lights
func _lobby() -> void:
	var r := LOBBY
	var x0 := r.position.x
	var x1 := r.end.x
	var zn := r.position.y
	var wt := WALL_T
	var wz := zn + wt * 0.5              # (the wall's north face on SOUTH)
	# the north wall up to the deck's underside, the opening in it
	for seg: Vector2 in [Vector2(x0, LOBBY_OPEN.x), Vector2(LOBBY_OPEN.y, x1)]:
		Geo.box(self, Vector3((seg.x + seg.y) * 0.5, LOBBY_H * 0.5, wz), Vector3(seg.y - seg.x, LOBBY_H, wt), _m.hallway)
	# a steel frame round the opening, hazard stripes on its posts
	for sx: float in [LOBBY_OPEN.x, LOBBY_OPEN.y]:
		_box(_m.steel_dark, Vector3(sx, LOBBY_H * 0.5, wz), Vector3(0.12, LOBBY_H, wt + 0.04))
		_box(_m.hazard, Vector3(sx, 0.5, wz), Vector3(0.14, 1.0, wt + 0.06))
	_box(_m.steel_dark, Vector3((LOBBY_OPEN.x + LOBBY_OPEN.y) * 0.5, LOBBY_H - 0.1, wz), Vector3(LOBBY_OPEN.y - LOBBY_OPEN.x + 0.12, 0.2, wt + 0.04))
	_box(_m.hazard, Vector3((LOBBY_OPEN.x + LOBBY_OPEN.y) * 0.5, LOBBY_H - 0.26, zn - 0.005), Vector3(LOBBY_OPEN.y - LOBBY_OPEN.x - 0.1, 0.12, 0.012))
	# the deck: a concrete slab (its underside the lobby's ceiling) with a steel plate floor, the hole over the stair
	var slab := DECK_Y - LOBBY_H
	var hole := STAIR_HOLE
	for rr: Rect2 in [Rect2(x0, zn, hole.position.x - x0, -zn), Rect2(hole.position.x, zn, x1 - hole.position.x, hole.position.y - zn),
			Rect2(hole.position.x, hole.end.y, x1 - hole.position.x, -hole.end.y)]:
		if rr.size.x <= 0.01 or rr.size.y <= 0.01:
			continue
		var c := Vector3(rr.get_center().x, LOBBY_H + slab * 0.5, rr.get_center().y)
		Geo.box(self, c, Vector3(rr.size.x, slab, rr.size.y), _m.ceiling)
		_box(_m.deck_plate, Vector3(c.x, DECK_Y + 0.004, c.z), Vector3(rr.size.x, 0.008, rr.size.y))
	# its edge: a steel band along the north face, the railings (none across where the stair arrives)
	_box(_m.steel_dark, Vector3((x0 + x1) * 0.5, LOBBY_H + slab * 0.5, zn - 0.01), Vector3(x1 - x0, slab + 0.04, 0.02))
	var y := DECK_Y
	# (open where the gantry's walks W1 and E1 leave it north)
	_railing(Vector3(BhsGantry.W1.end.x + 0.02, y, zn + 0.05), Vector3(BhsGantry.E1.position.x - 0.02, y, zn + 0.05))
	_railing(Vector3(x0 + 0.05, y, zn + 0.05), Vector3(x0 + 0.05, y, -0.05))
	_railing(Vector3(hole.position.x - 0.04, y, hole.position.y), Vector3(hole.position.x - 0.04, y, hole.end.y))
	_railing(Vector3(hole.position.x - 0.04, y, hole.end.y + 0.04), Vector3(x1 - 0.05, y, hole.end.y + 0.04))
	_stair()
	# the lobby's lights: twin-tube fittings close under the slab (one dead), a fill
	for f: Array in [[Vector3(0.3, LOBBY_H - 0.2, -3.0), true], [Vector3(4.6, LOBBY_H - 0.2, -3.2), true],
			[Vector3(-2.3, LOBBY_H - 0.2, -7.0), false], [Vector3(4.2, LOBBY_H - 0.2, -8.0), true]]:
		_fitting(f[0], f[1], false, LOBBY_H, 2.6, 7.0)
	var fill := Geo.omni(self, Vector3(2.4, 1.8, -5.0), Color(0.6, 0.7, 0.7), 0.35, 9.0)
	fill.light_specular = 0.0
	fill.light_volumetric_fog_energy = 0.0
	# the deck: a light over its west half (the aisle.s first fitting is over the desk)
	_fitting(Vector3(-1.0, FIT_Y, -4.5), true, false)
	# what stands on the deck: tub stacks, a roll cage, two cases (BhsZones puts a rack along its south wall)
	for p in [Vector3(-3.3, y, -0.6), Vector3(-2.7, y, -0.6), Vector3(-3.0, y, -1.2)]:
		for k in 7:
			_box(_m.tub, p + Vector3(0, 0.11 + k * 0.085, 0), Vector3(0.55, 0.2, 0.4))
		Geo.blocker(self, p + Vector3(0, 0.35, 0), Vector3(0.58, 0.7, 0.42))
	_roll_cage(Vector3(4.6, y, -1.0), 0.06)
	_case(Transform3D(Basis(Vector3.UP, 0.3), Vector3(-1.6, y, -3.2)), Vector3(0.46, 0.27, 0.7), _m.case_navy, true)
	_case(Transform3D(Basis(Vector3.UP, -0.2), Vector3(-1.1, y, -3.4)), Vector3(0.42, 0.25, 0.62), _m.case_orange, false)
	Geo.blocker(self, Vector3(-1.35, y + 0.15, -3.3), Vector3(1.1, 0.3, 0.9))


## The stair up to the deck (STAIR_X, rising north from STAIR_Z.x to STAIR_Z.y): steel stringers, grating treads,
## rusting handrails both sides, a ramp collider.
func _stair() -> void:
	var x0 := STAIR_X.x
	var x1 := STAIR_X.y
	var zf := STAIR_Z.x
	var zt := STAIR_Z.y
	var dz := signf(zt - zf)                     # (-1: it rises north)
	var run := absf(zt - zf)
	var n := 16
	var rise := DECK_Y / n
	var tread := run / n
	for i in n:
		var z := zf + dz * (i + 0.5) * tread
		_real(_m.grating, Vector3((x0 + x1) * 0.5, (i + 1) * rise - 0.02, z), Vector3(x1 - x0 - 0.04, 0.035, tread + 0.03))
	for x in [x0, x1]:
		_bar(_m.steel, Vector3(x, -0.05, zf - dz * 0.05), Vector3(x, DECK_Y - 0.1, zt), 0.04, 0.26)
		# handrail: posts and two rails parallel to the pitch line (on the east side the MCC room's wall is beside it)
		var p0 := Vector3(x, 0.0, zf)
		var p1 := Vector3(x, DECK_Y, zt)
		for k in 4:
			var f := (k + 0.5) / 4.0
			var p := p0.lerp(p1, f)
			_bar(_m.rust_rail, p, p + Vector3(0, 1.0, 0), 0.045, 0.045)
		_bar(_m.rust_rail, p0 + Vector3(0, 1.0, -dz * 0.3), p1 + Vector3(0, 1.0, 0), 0.045, 0.045)
		_bar(_m.rust_rail, p0 + Vector3(0, 0.5, -dz * 0.3), p1 + Vector3(0, 0.5, 0), 0.035, 0.035)
		_bar(_m.rust_rail, p0 + Vector3(0, 0.0, -dz * 0.3), p0 + Vector3(0, 1.0, -dz * 0.3), 0.045, 0.045)
		Geo.blocker(self, (p0 + p1) * 0.5 + Vector3(0, 0.6, 0), Vector3(0.08, 1.2 + DECK_Y * 0.8, run * 0.95))
	var body := StaticBody3D.new()
	body.collision_layer = Geo.LAYER_WORLD
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	var ln := sqrt(run * run + DECK_Y * DECK_Y)
	sh.size = Vector3(x1 - x0, 0.1, ln)
	cs.shape = sh
	body.add_child(cs)
	add_child(body)
	var ang := atan2(DECK_Y, run)
	body.rotation.x = -ang * dz                   # (its top end up: toward -Z here)
	var nrm := Basis(Vector3.RIGHT, body.rotation.x) * Vector3.UP
	body.position = Vector3((x0 + x1) * 0.5, DECK_Y * 0.5, (zf + zt) * 0.5) - nrm * 0.05


## A big rusting pipe along the hall at `x`, `y` (radius `r`): flanges every 6 m, saddles on hanger rods every 4.5 m
## (none through the ducts or trays across), a valve on it near the south.
func _big_pipe(x: float, y: float, r: float, z_end := Z0 + 0.15) -> void:
	_rod(_m.rust, Vector3(x, y, Z1 - 0.15), Vector3(x, y, z_end), r)
	if z_end > Z0 + 0.5:
		# the bend up and the riser into the slab, a collar where it goes through
		_rod(_m.rust_dark, Vector3(x, y - r * 0.3, z_end), Vector3(x, y + r * 0.3, z_end), r + 0.04)
		_rod(_m.rust, Vector3(x, y, z_end), Vector3(x, HT, z_end), r)
		_rod(_m.rust_dark, Vector3(x, HT - 0.12, z_end), Vector3(x, HT, z_end), r + 0.08)
		_rod(_m.rust_dark, Vector3(x, y + 0.9, z_end), Vector3(x, y + 0.96, z_end), r + 0.05)
	var z := -3.0
	while z > z_end + 0.6:
		_rod(_m.rust_dark, Vector3(x, y, z + 0.03), Vector3(x, y, z - 0.03), r + 0.05)
		for k in 8:
			var a := TAU * k / 8.0
			var q := Vector3(cos(a), sin(a), 0) * (r + 0.03)
			_rod(_m.galv, Vector3(x, y, z) + q + Vector3(0, 0, 0.05), Vector3(x, y, z) + q - Vector3(0, 0, 0.05), 0.012)
		z -= 6.0
	z = -1.5
	while z > z_end + 0.5:
		var q := Vector2(x, z)
		var clear := not CROSS_DUCT.grow(0.2).has_point(q)
		for tr: Rect2 in CROSS_TRAYS:
			if tr.grow(0.15).has_point(q):
				clear = false
		if clear:
			_box(_m.rust_dark, Vector3(x, y - r - 0.04, z), Vector3(r * 2.0 + 0.2, 0.06, 0.12))
			for sd: float in [-1.0, 1.0]:
				_rod(_m.steel, Vector3(x + sd * (r + 0.07), y - r - 0.04, z), Vector3(x + sd * (r + 0.07), HT - 0.3, z), 0.014)
		z -= 4.5
	var v := Vector3(x, y + r, -5.0)
	_rod(_m.rust_dark, v, v + Vector3(0, 0.22, 0), 0.06)
	_rod(_m.btn_red, v + Vector3(-0.2, 0.25, 0), v + Vector3(0.2, 0.25, 0), 0.02)
	_rod(_m.btn_red, v + Vector3(0, 0.25, -0.2), v + Vector3(0, 0.25, 0.2), 0.02)


## A square floor drain: a dark grate in a steel frame, flush with the floor.
func _drain(at: Vector3) -> void:
	_box(_m.rust_dark, at + Vector3(0, 0.004, 0), Vector3(0.5, 0.008, 0.5))
	for k in 7:
		_box(_m.black, at + Vector3(-0.18 + k * 0.06, 0.0085, 0), Vector3(0.028, 0.002, 0.42))


## Steam rising at `at`: soft billboarded puffs that swell and fade as they climb (lit by the hall's lights).
func _steam(at: Vector3, amount: float) -> void:
	var p := CPUParticles3D.new()
	p.amount = int(46 * amount)
	p.lifetime = 6.5
	p.preprocess = 6.5
	p.randomness = 0.7
	p.local_coords = false
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	qm.material = _m.steam
	p.mesh = qm
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.22
	p.direction = Vector3(0, 1, 0)
	p.spread = 24.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.05
	p.gravity = Vector3(0.12, 0.04, -0.16)          # (a draught along the hall, toward airside)
	p.damping_min = 0.08
	p.damping_max = 0.16
	p.angular_velocity_min = -18.0
	p.angular_velocity_max = 18.0
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.scale_amount_min = 0.55 * amount
	p.scale_amount_max = 1.0 * amount
	var sc := Curve.new()
	sc.max_value = 5.0
	sc.add_point(Vector2(0.0, 0.35))
	sc.add_point(Vector2(0.35, 1.6))
	sc.add_point(Vector2(1.0, 4.2))
	p.scale_amount_curve = sc
	var col := Color(0.8, 0.76, 0.75)
	var g := Gradient.new()
	g.set_color(0, Color(col, 0.0))
	g.set_color(1, Color(col, 0.0))
	g.add_point(0.08, Color(col, 0.16))
	g.add_point(0.3, Color(col, 0.11))
	g.add_point(0.7, Color(col, 0.04))
	p.color_ramp = g
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	p.position = at
	var hiss := Snd.make_loop("steam_hiss_loop", self, -26.0, 2.0, 10.0)
	hiss.position = at + Vector3(0, 0.3, 0)
	_start(hiss)


## Smoke rising off the floor at `at` (2026-12-11): slower, darker and wider than the steam, it climbs a few metres,
## spreads and hangs, catching the light.
func _smoke(at: Vector3, amount: float) -> void:
	if not _m.has("smoke"):
		var sm := (_m.steam as StandardMaterial3D).duplicate() as StandardMaterial3D
		# a softer puff than the steam's torn wisps (those read as grain at a distance): broad noise over a round falloff
		var nz := FastNoiseLite.new()
		nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		nz.frequency = 0.022
		nz.fractal_octaves = 3
		nz.seed = 1103
		var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for py in 128:
			for px in 128:
				var fall := clampf(1.0 - Vector2(px - 63.5, py - 63.5).length() / 63.5, 0.0, 1.0)
				var nv := clampf(nz.get_noise_2d(px, py) * 0.5 + 0.5, 0.0, 1.0)
				img.set_pixel(px, py, Color(1, 1, 1, pow(fall, 1.4) * (0.3 + 0.7 * smoothstep(0.25, 0.8, nv))))
		sm.albedo_texture = ImageTexture.create_from_image(img)
		sm.emission = Color(0.05, 0.05, 0.048)          # (a faint glow of its own, so it reads in the dark)
		sm.emission_energy_multiplier = 1.0
		sm.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP      # (lit from above and behind, not only face on)
		sm.backlight_enabled = true
		sm.backlight = Color(0.7, 0.7, 0.7)
		sm.proximity_fade_distance = 1.2
		_m.smoke = sm
	var p := CPUParticles3D.new()
	p.amount = int(30 * amount)
	p.lifetime = 13.0
	p.preprocess = 13.0
	p.randomness = 0.8
	p.local_coords = false
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	qm.material = _m.smoke
	p.mesh = qm
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.4
	p.direction = Vector3(0, 1, 0)
	p.spread = 16.0
	p.initial_velocity_min = 0.3
	p.initial_velocity_max = 0.6
	p.gravity = Vector3(0.05, 0.015, -0.08)
	p.damping_min = 0.02
	p.damping_max = 0.05
	p.angular_velocity_min = -8.0
	p.angular_velocity_max = 8.0
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.scale_amount_min = 0.8 * amount
	p.scale_amount_max = 1.3 * amount
	var sc := Curve.new()
	sc.max_value = 8.0
	sc.add_point(Vector2(0.0, 0.5))
	sc.add_point(Vector2(0.3, 2.2))
	sc.add_point(Vector2(1.0, 6.5))
	p.scale_amount_curve = sc
	var col := Color(0.62, 0.58, 0.57)
	var g := Gradient.new()
	g.set_color(0, Color(col, 0.0))
	g.set_color(1, Color(col, 0.0))
	g.add_point(0.1, Color(col, 0.5))
	g.add_point(0.4, Color(col, 0.34))
	g.add_point(0.8, Color(col, 0.1))
	p.color_ramp = g
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	p.position = at


## A layer of smoke drifting through the whole hall (2026-12-11): a FogVolume of shaders/drift_smoke.gdshader, thick at
## the floor, thinner up under the slab.
func _smoke_layer() -> void:
	var nz := FastNoiseLite.new()
	nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	nz.frequency = 0.06
	nz.fractal_octaves = 3
	nz.seed = 2026
	var tex := NoiseTexture3D.new()
	tex.width = 64
	tex.height = 64
	tex.depth = 64
	tex.seamless = true
	tex.noise = nz
	var fm := ShaderMaterial.new()
	fm.shader = load("res://shaders/drift_smoke.gdshader")
	fm.set_shader_parameter("noise", tex)
	fm.set_shader_parameter("density", 0.11)
	fm.set_shader_parameter("albedo", Color(0.6, 0.6, 0.58))
	fm.set_shader_parameter("emission", Color(0.003, 0.003, 0.003))
	fm.set_shader_parameter("scale", 0.06)
	fm.set_shader_parameter("floor_y", ORIGIN.y)
	fm.set_shader_parameter("top", 3.5)
	fm.set_shader_parameter("cover", 0.5)
	for r: AABB in [AABB(Vector3(X0, 0, Z0), Vector3(X1 - X0, HT, Z1 - Z0)),
			AABB(Vector3(BagStore.RX0, 0, BagStore.RZ0), Vector3(BagStore.RX1 - BagStore.RX0, BagStore.RH, BagStore.RZ1 - BagStore.RZ0))]:
		var v := FogVolume.new()
		v.name = "Smoke"
		v.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
		v.size = r.size
		v.material = fm
		add_child(v)
		v.position = r.get_center()


## Every white light in the hall the dim factory's (see FACTORY): lights and white-glowing tubes, bulbs and panels under
## the hall — the zones and the bag store included — except the lift car and its landing (they must match the 4F's), the
## stairs' doorway and what lights only lens views (Geo.VIS_LENS). Coloured lights and glows (beacons, status lamps,
## screens, signs) keep their colours. Every light keeps its energy as meta "base_energy" (BagStore's flicker).
func _factory_light() -> void:
	var skip: Array[Node] = []
	for d: Dictionary in [lift_car, stair_door, vent]:
		for k in ["root", "land"]:
			if d.has(k) and d[k] is Node:
				skip.append(d[k])
	var mats := {}
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n in skip:
			continue
		stack.append_array(n.get_children())
		if n is Light3D:
			var l := n as Light3D
			if l.layers & Geo.VIS_LENS:
				continue
			if l.light_color.s < 0.4:
				l.light_color = FACTORY
				l.light_energy *= FACTORY_GAIN
			else:
				l.light_energy *= COLOUR_GAIN
				l.light_volumetric_fog_energy *= 0.3
			l.set_meta("base_energy", l.light_energy)
		elif n is GeometryInstance3D and not (n is Label3D or n is CPUParticles3D or n is GPUParticles3D):
			var gi := n as GeometryInstance3D
			if gi.material_override:
				gi.material_override = _factory_mat(gi.material_override, mats)
			elif n is MeshInstance3D and (n as MeshInstance3D).mesh:
				var mi := n as MeshInstance3D
				for s in mi.mesh.get_surface_count():
					var m := mi.get_surface_override_material(s)
					if m == null:
						m = mi.mesh.surface_get_material(s)
					var r := _factory_mat(m, mats)
					if r != m:
						mi.set_surface_override_material(s, r)
			elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh and (n as MultiMeshInstance3D).multimesh.mesh:
				var mesh := (n as MultiMeshInstance3D).multimesh.mesh
				if mesh.get_surface_count() == 1:
					var m := mesh.surface_get_material(0)
					var r := _factory_mat(m, mats)
					if r != m:
						gi.material_override = r


## `m` in the factory's tube colour if it glows white (a light source), else `m`; one copy per material (`mats`).
static func _factory_mat(m: Material, mats: Dictionary) -> Material:
	if not (m is StandardMaterial3D):
		return m
	var sm := m as StandardMaterial3D
	if not sm.emission_enabled or sm.emission.s > 0.35 or sm.emission.v < 0.6:
		return m
	if mats.has(sm):
		return mats[sm]
	var r := sm.duplicate() as StandardMaterial3D
	r.emission = FACTORY
	r.emission_energy_multiplier = sm.emission_energy_multiplier * 0.8
	mats[sm] = r
	return r


## Notes a conveyor's footprint (`id` its own: its legs may stand anywhere under itself).
func _register(path: Array, r: float, id: int) -> void:
	var pts := PackedVector2Array()
	var ys := PackedFloat32Array()
	var box := Rect2((path[0].p as Vector3).x, (path[0].p as Vector3).z, 0, 0)
	for f: Dictionary in path:
		var q := Vector2((f.p as Vector3).x, (f.p as Vector3).z)
		pts.append(q)
		ys.append((f.p as Vector3).y)
		box = box.expand(q)
	_feet.append({"id": id, "pts": pts, "ys": ys, "r": r, "box": box.grow(r)})


## Is (x, z) under another conveyor lower than `y` (a leg can't stand there), or on kept-out floor?
func _foot_taken(x: float, z: float, y: float, id: int) -> bool:
	var q := Vector2(x, z)
	for r: Rect2 in _keep_out:
		if r.has_point(q):
			return true
	return _covered(q, id, -INF, y)


## Is there anything above (x, z) from `y` up (another conveyor, a duct, a cable tray across) a hanger would go
## through?
func _above_taken(x: float, z: float, y: float, id: int) -> bool:
	var q := Vector2(x, z)
	if DUCT.grow(0.1).has_point(q) or CROSS_DUCT.grow(0.1).has_point(q):
		return true
	for r: Rect2 in CROSS_TRAYS:
		if r.grow(0.08).has_point(q):
			return true
	return _covered(q, id, y, INF)


## Where a hanger at (x, z) going up from `y` ends: under a walk over it (BhsGantry.WALKS), else at the slab.
func _hang_top(x: float, z: float, y := -INF) -> float:
	var top := HT - 0.4
	for w: Array in BhsGantry.WALKS:
		var wy: float = float(w[1]) - 0.27
		if wy > y and (w[0] as Rect2).grow(0.12).has_point(Vector2(x, z)):
			top = minf(top, wy)
	return top


func _covered(q: Vector2, id: int, y0: float, y1: float) -> bool:
	for e: Dictionary in _feet:
		if e.id == id or not (e.box as Rect2).has_point(q):
			continue
		var pts: PackedVector2Array = e.pts
		var ys: PackedFloat32Array = e.ys
		var r2: float = float(e.r) * float(e.r)
		for i in pts.size():
			if ys[i] > y0 and ys[i] < y1 and pts[i].distance_squared_to(q) < r2:
				return true
	return false


## A dark stencil plate on a wall or a hood: the line's name (white on dark grey).
func _line_sign(at: Vector3, yaw: float, text: String) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var w := 0.16 + text.length() * 0.085
	_box(_m.steel_dark, at + bs * Vector3(0, 0, 0.006), Vector3(w, 0.22, 0.012), bs)
	var l := _label(text, at + bs * Vector3(0, 0, 0.0135), yaw, 64, Color(0.86, 0.86, 0.82), 0.0024, "print")
	l.outline_size = 0


## A pull cord along a floor conveyor's side (`sgn` +1 left, -1 right) from `s0` to `s1`: a yellow cable through eyes
## on short arms every 3 m, a yellow pull switch with a red handle every 12 m.
func _pull_cord(path: Array, s0: float, s1: float, sgn: float, hw: float) -> void:
	var off := sgn * (hw + 0.2)
	var a := _on(_at_s(path, s0), Vector2(off, 0.18))
	var b := _on(_at_s(path, s1), Vector2(off, 0.18))
	_rod(_m.yellow, a, b, 0.006)
	var s := s0
	var k := 0
	while s <= s1:
		var f := _at_s(path, s)
		var e := _on(f, Vector2(off, 0.18))
		_rod(_m.steel, _on(f, Vector2(sgn * (hw + 0.09), 0.18)), e, 0.008)
		if k % 4 == 0:
			var sw := _on(f, Vector2(off, 0.18)) + Vector3(0, 0.0, 0)
			var bs := Basis(f.l, Vector3.UP, (f.l as Vector3).cross(Vector3.UP))
			_box(_m.btn_yellow, sw + Vector3(0, 0.06, 0), Vector3(1, 1, 1), bs * Basis.from_scale(Vector3(0.1, 0.16, 0.12)))
			_box(_m.btn_red, sw + Vector3(0, 0.16, 0), Vector3(1, 1, 1), bs * Basis.from_scale(Vector3(0.03, 0.06, 0.03)))
		s += 3.0
		k += 1


## Photo-eyes across a belt at each `s`: a small dark sensor on one side, its reflector on the other, on stalks.
func _photo_eyes(path: Array, at: Array, hw: float, hi: float) -> void:
	for s: float in at:
		var f := _at_s(path, s)
		var b := Basis(f.l, f.u, f.t)
		for sd in [-1.0, 1.0]:
			var p := _on(f, Vector2(sd * (hw + 0.08), hi + 0.08))
			_box(_m.black if sd < 0 else _m.steel_dark, p, Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.04, 0.07, 0.05)))
			_rod(_m.galv, p - (f.u as Vector3) * 0.035, p - (f.u as Vector3) * 0.12, 0.008)


## A drive hung under a belt: the gearbox under the frame, the motor along the belt, its fan cowl.
func _drive_under(f: Dictionary, lo: float) -> void:
	var b := Basis(f.l, f.u, f.t)
	var c := _on(f, Vector2(0.0, lo - 0.13))
	_box(_m.motor_grey, c, Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.28, 0.2, 0.3)))
	var m0 := c + (f.l as Vector3) * 0.02 - (f.t as Vector3) * 0.15
	var m1 := m0 - (f.t as Vector3) * 0.36
	_rod(_m.motor_grey, m0, m1, 0.085)
	_rod(_m.motor_dark, m1, m1 - (f.t as Vector3) * 0.09, 0.09)
	_box(_m.motor_grey, m0 - (f.t as Vector3) * 0.18 + (f.u as Vector3) * 0.1, Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.12, 0.06, 0.14)))


func _case(xf: Transform3D, size: Vector3, mat: Material, ribbed: bool) -> void:
	var b := xf.basis
	var o := xf.origin
	_box(mat, o + b * Vector3(0, size.y * 0.5, 0), Vector3(1, 1, 1), b * Basis.from_scale(size - Vector3(0.02, 0.02, 0.02)))
	_box(mat, o + b * Vector3(0, size.y * 0.5, 0), Vector3(1, 1, 1), b * Basis.from_scale(Vector3(size.x, size.y - 0.06, size.z - 0.04)))
	_box(_m.black, o + b * Vector3(0, size.y * 0.5, 0), Vector3(1, 1, 1), b * Basis.from_scale(Vector3(size.x + 0.006, 0.012, size.z + 0.006)))
	if ribbed:
		for i in 5:
			var x := -size.x * 0.32 + i * size.x * 0.16
			_box(mat, o + b * Vector3(x, size.y - 0.004, 0), Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.03, 0.018, size.z * 0.82)))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		_box(_m.black, o + b * Vector3(c.x * (size.x * 0.5 - 0.03), size.y * 0.5, c.y * (size.z * 0.5 - 0.03)), Vector3(1, 1, 1),
			b * Basis.from_scale(Vector3(0.07, size.y + 0.004, 0.07)))
	_box(_m.black, o + b * Vector3(size.x * 0.5 + 0.015, size.y * 0.5, 0), Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.03, 0.04, 0.16)))
	for sx in [-1.0, 1.0]:
		_box(_m.black, o + b * Vector3(sx * size.x * 0.36, size.y * 0.5, size.z * 0.5 + 0.02), Vector3(1, 1, 1),
			b * Basis.from_scale(Vector3(0.05, 0.05, 0.04)))


## A warning sticker on a conveyor's outer face (`sgn` +1 = its left side, -1 = its right) at frame `f`: white with a
## red-ringed triangle and text lines, or yellow with text lines.
func _sticker(f: Dictionary, sgn: float, up: float, white: bool, bw: float) -> void:
	var n: Vector3 = (f.l as Vector3) * sgn
	var t: Vector3 = (f.t as Vector3) * sgn
	var b := Basis(-t, f.u, n)
	var p := _on(f, Vector2(sgn * (bw * 0.5 + 0.065 + 0.004), up))
	if white:
		_box(_m.white, p, Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.16, 0.22, 0.003)))
		var l := Geo.label(self, "▲", p + n * 0.003 + (f.u as Vector3) * 0.03, 0.0, 40, Color(0.75, 0.05, 0.03), 0.0018, false, "print")
		l.basis = b
		l.set_meta("no_fit", true)
		_box(_m.black, p + (f.u as Vector3) * -0.06 + n * 0.002, Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.11, 0.012, 0.003)))
		_box(_m.black, p + (f.u as Vector3) * -0.085 + n * 0.002, Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.09, 0.01, 0.003)))
	else:
		_box(_m.sticker, p, Vector3(1, 1, 1), b * Basis.from_scale(Vector3(0.14, 0.2, 0.003)))
		for i in 4:
			_box(_m.black, p + (f.u as Vector3) * (0.05 - i * 0.035) + n * 0.002, Vector3(1, 1, 1),
				b * Basis.from_scale(Vector3(0.1, 0.01, 0.003)))


# --------------------------------------------------------------------------------------------
# the deck's railings
## A railing from `a` to `b` on a deck (rusting unless `mat`): posts every 1.5 m or less, top and middle rails, a
## kickplate.
func _railing(a: Vector3, b: Vector3, mat: Material = null) -> void:
	if mat == null:
		mat = _m.rust_rail
	var d := b - a
	var ln := d.length()
	if ln < 0.05:
		return
	var dir := d / ln
	var n := maxi(1, ceili(ln / 1.5))
	for i in n + 1:
		var p := a + dir * ln * float(i) / n
		_bar(mat, p, p + Vector3(0, 1.1, 0), 0.05, 0.05)
	_bar(mat, a + Vector3(0, 1.1, 0), b + Vector3(0, 1.1, 0), 0.05, 0.05)
	_bar(mat, a + Vector3(0, 0.55, 0), b + Vector3(0, 0.55, 0), 0.04, 0.04)
	_bar(mat, a + Vector3(0, 0.075, 0), b + Vector3(0, 0.075, 0), 0.012, 0.15)
	Geo.blocker(self, (a + b) * 0.5 + Vector3(0, 0.6, 0), Vector3(0.08, 1.2, ln), atan2(dir.x, dir.z)).set_meta("see_through", true)      # (Ntt.is_seen)


# --------------------------------------------------------------------------------------------
# the ceiling: pipes, cable trays, ducts, twin-tube fittings on rods and their light
func _ceiling() -> void:
	# the red pipe along the left, grey pipes beside it, hangers to the slab
	_rod(_m.red_pipe, Vector3(RED_X, 6.2, Z1 - 0.2), Vector3(RED_X, 6.2, Z0 + 0.3), 0.1)
	_rod(_m.pipe, Vector3(-3.5, 6.55, Z1 - 0.2), Vector3(-3.5, 6.55, Z0 + 0.3), 0.07)
	_rod(_m.pipe, Vector3(-3.85, 6.55, Z1 - 0.2), Vector3(-3.85, 6.55, Z0 + 0.3), 0.055)
	_rod(_m.pipe, Vector3(-5.4, 5.75, Z1 - 0.2), Vector3(-5.4, 5.75, Z0 + 0.3), 0.09)
	_rod(_m.pipe, Vector3(14.5, 6.4, Z1 - 0.2), Vector3(14.5, 6.4, Z0 + 0.3), 0.12)
	var z := -1.5
	while z > Z0 + 1.0:
		_bar(_m.steel, Vector3(RED_X, 6.08, z), Vector3(RED_X, HT, z), 0.025, 0.025)
		_bar(_m.steel, Vector3(-3.95, 6.45, z), Vector3(-3.4, 6.45, z), 0.03, 0.03)
		_bar(_m.steel, Vector3(-5.4, 5.65, z), Vector3(-5.4, HT, z), 0.02, 0.02)
		z -= 3.0
	# pipe flanges every so often
	z = -4.0
	while z > Z0 + 2.0:
		_rod(_m.red_pipe, Vector3(RED_X, 6.2, z), Vector3(RED_X, 6.2, z - 0.04), 0.13)
		z -= 6.0
	# cable ladder trays along the hall and across it
	_tray(Vector3(-0.5, 6.15, Z1 - 0.3), Vector3(-0.5, 6.15, Z0 + 0.3), 0.6)
	_tray(Vector3(5.75, 6.45, Z1 - 0.3), Vector3(5.75, 6.45, Z0 + 0.3), 0.5)
	_tray(Vector3(-8.5, 6.2, Z1 - 0.3), Vector3(-8.5, 6.2, Z0 + 0.3), 0.5)
	for tr: Rect2 in CROSS_TRAYS:
		_tray(Vector3(X0 + 0.3, 7.0, tr.get_center().y), Vector3(X1 - 0.3, 7.0, tr.get_center().y), 0.6)
	# a big duct across the floor
	_box(_m.galv, Vector3((X0 + X1) * 0.5, 6.7, CROSS_DUCT.get_center().y), Vector3(X1 - X0 - 0.6, 0.6, 1.2))
	_box(_m.galv, Vector3(DUCT.get_center().x, 6.7, DUCT.get_center().y), Vector3(1.0, 0.6, DUCT.size.y - 0.1))
	# the fittings
	for i in FIT_X.size():
		for j in FIT_Z.size():
			_fitting(Vector3(FIT_X[i], FIT_Y, FIT_Z[j]), not DEAD.has(Vector2i(i, j)), SHADOWED.has(Vector2i(i, j)))
	# the red beacon on the column behind the west lines
	var bc := Vector3(-2.25, 4.75, -24.5 + COL * 0.5)
	_box(_m.steel_dark, bc + Vector3(0, 0, 0.05), Vector3(0.12, 0.04, 0.1))
	var lamp := Geo.cyl(self, bc + Vector3(0, 0.08, 0.08), 0.05, 0.12, _m.red_lamp)
	lamp.name = "Beacon"
	var bl := Geo.omni(self, bc + Vector3(0, 0.1, 0.2), Color(1.0, 0.08, 0.04), 0.9, 3.5)
	bl.light_volumetric_fog_energy = 1.5


func _tray(a: Vector3, b: Vector3, w: float) -> void:
	var d := b - a
	var ln := d.length()
	var dir := d / ln
	var side := Vector3.UP.cross(dir).normalized()
	for s in [-1.0, 1.0]:
		_bar(_m.galv, a + side * s * w * 0.5, b + side * s * w * 0.5, 0.012, 0.09)
	var k := 0.3
	while k < ln:
		var p := a + dir * k
		_bar(_m.galv, p - side * w * 0.5, p + side * w * 0.5, 0.025, 0.012)
		k += 0.3
	k = 1.5
	while k < ln:
		var p := a + dir * k
		for s in [-1.0, 1.0]:
			_bar(_m.steel, p + side * s * (w * 0.5 + 0.03), Vector3(p.x, HT, p.z) + side * s * (w * 0.5 + 0.03), 0.015, 0.015)
		_bar(_m.steel, p - side * (w * 0.5 + 0.05) - Vector3(0, 0.05, 0), p + side * (w * 0.5 + 0.05) - Vector3(0, 0.05, 0), 0.04, 0.03)
		k += 3.0
	# cables lying in it
	_bar(_m.black, a + Vector3(0, 0.03, 0) + side * 0.1, b + Vector3(0, 0.03, 0) + side * 0.1, w * 0.45, 0.04)


## A twin-tube fitting on two rods (along the hall): a pale channel, two bare tubes (lit or grey), end caps; lit ones
## throw an area light down and a faint glow up onto the slab.
func _fitting(at: Vector3, lit: bool, shadow: bool, top := HT, energy := FIT_ENERGY, rng := FIT_RANGE) -> void:
	var ln := 1.55
	_box(_m.fit_body, at + Vector3(0, 0.05, 0), Vector3(0.24, 0.06, ln))
	for s in [-1.0, 1.0]:
		_box(_m.fit_body, at + Vector3(s * 0.115, 0.0, 0), Vector3(0.012, 0.05, ln))
		_box(_m.fit_body, at + Vector3(0, -0.005, s * (ln * 0.5 - 0.025)), Vector3(0.25, 0.085, 0.05))
		_rod(_m.steel, at + Vector3(0, 0.08, s * 0.55), Vector3(at.x, top, at.z + s * 0.55), 0.006)
		_rod(_m.tube if lit else _m.tube_dead, at + Vector3(s * 0.06, -0.012, -ln * 0.5 + 0.05), at + Vector3(s * 0.06, -0.012, ln * 0.5 - 0.05), 0.019)
	if not lit:
		return
	var l := Geo.area_light(self, at + Vector3(0, -0.04, 0), Vector2(0.2, ln - 0.1), LIGHT, energy, rng, shadow)
	l.light_volumetric_fog_energy = 0.35
	if top - at.y < 0.6:
		return                  # (close under a low ceiling: no glow up)
	var up := Geo.omni(self, at + Vector3(0, 0.35, 0), LIGHT, 2.6, 6.5)
	up.light_specular = 0.0
	up.light_volumetric_fog_energy = 0.0


func _cart(at: Vector3, yaw: float, loaded: bool) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_box(_m.steel, at + Vector3(0, 0.45, 0), Vector3(1.5, 0.06, 2.4), bs)
	_box(_m.steel_dark, at + Vector3(0, 0.32, 0), Vector3(1.3, 0.2, 2.2), bs)
	for c in [Vector2(-0.6, -0.9), Vector2(0.6, -0.9), Vector2(-0.6, 0.9), Vector2(0.6, 0.9)]:
		var w := Geo.cyl(self, at + bs * Vector3(c.x, 0.16, c.y), 0.16, 0.12, _m.rubber)
		w.rotation = Vector3(0, yaw, PI / 2)
	for s in [-1.0, 1.0]:
		_box(_m.steel, at + bs * Vector3(s * 0.73, 0.9, 0), Vector3(0.04, 0.9, 2.3), bs)
	_box(_m.yellow, at + bs * Vector3(0, 0.45, -1.4), Vector3(0.06, 0.06, 0.8), bs)
	if loaded:
		var mats := [_m.case_dark, _m.case_red, _m.case_navy, _m.case_silver, _m.case_green, _m.case_red2]
		for k in _rng.randi_range(3, 6):
			var p := at + bs * Vector3(_rng.randf_range(-0.35, 0.35), 0.48, _rng.randf_range(-0.8, 0.8))
			var b := bs * Basis(Vector3.UP, _rng.randf_range(-0.6, 0.6))
			if _rng.randf() < 0.4:
				b = b * Basis(Vector3.FORWARD, PI / 2)
			_case(Transform3D(b, p + Vector3(0, k * 0.02, 0)), Vector3(0.45, 0.26, 0.65), mats[_rng.randi() % mats.size()], _rng.randf() < 0.4)
	Geo.blocker(self, at + Vector3(0, 0.6, 0), Vector3(1.5, 1.2, 2.4), yaw)


## An airline container (LD3 shape): a box with its lower side sloped in, ribbed aluminium, a dark curtain door.
func _uld(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_box(_m.uld, at + bs * Vector3(0.15, 0.85, 0), Vector3(1.25, 1.62, 1.53), bs)
	var sl := bs * Basis(Vector3.FORWARD, 0.45)
	_box(_m.uld, at + bs * Vector3(-0.58, 0.32, 0), Vector3(0.5, 0.6, 1.5), sl)
	_box(_m.case_navy, at + bs * Vector3(0.15, 0.86, 0.77), Vector3(1.1, 1.4, 0.02), bs)
	for i in 6:
		_box(_m.galv, at + bs * Vector3(-0.4 + i * 0.22, 0.85, 0.775), Vector3(0.02, 1.5, 0.02), bs)
	_box(_m.steel_dark, at + Vector3(0, 0.03, 0), Vector3(1.6, 0.06, 1.6), bs)
	Geo.blocker(self, at + Vector3(0, 0.85, 0), Vector3(1.6, 1.7, 1.6), yaw)




## A dark opening in a wall where a line goes through (`yaw` turns its face; 0 = facing +Z).
func _wall_hole(at: Vector3, w: float, h: float, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var n := bs * Vector3(0, 0, 1)
	if absf(at.x - X0) < 0.1 or absf(at.x - X1) < 0.1:
		_holes.append({"x": at.x, "z": at.z, "w": w + 0.16, "y0": at.y - 0.53, "y1": at.y - 0.45 + h + 0.08})
	_box(_m.void, at + n * 0.012 + Vector3(0, h * 0.5 - 0.45, 0), Vector3(w, h, 0.02), bs)
	for s in [-1.0, 1.0]:
		_box(_m.steel, at + n * 0.03 + bs * Vector3(s * (w * 0.5 + 0.04), h * 0.5 - 0.45, 0), Vector3(0.08, h + 0.16, 0.06), bs)
	_box(_m.steel, at + n * 0.03 + Vector3(0, h - 0.45 + 0.04, 0), Vector3(w + 0.16, 0.08, 0.06), bs)
	# rubber curtain strips hanging in it
	for i in 7:
		_box(_m.rubber, at + n * 0.035 + bs * Vector3(-w * 0.5 + 0.09 + i * (w - 0.18) / 6.0, h * 0.5 - 0.42, 0), Vector3(0.15, h - 0.08, 0.008), bs)


# --------------------------------------------------------------------------------------------
# the long walls: electrical panels, conduit runs and bulkhead lamps (each a little light of its own)
func _wall_dressing() -> void:
	for wall in [-1.0, 1.0]:
		var x: float = X0 if wall < 0 else X1
		var n: float = -wall       # the wall's face points into the hall
		var yaw := PI / 2 if wall < 0 else -PI / 2
		var bs := Basis(Vector3.UP, yaw)
		# conduit along the wall (on the east wall, above the decks' heads)
		var runs: Array = [3.6, 5.2] if wall < 0 else [5.6, 6.7]
		for y in runs:
			# broken round the holes the lines come through (it bends up over them)
			var z0 := Z1 - 0.5
			for hole: Dictionary in _holes:
				if absf(float(hole.x) - x) > 0.1 or y < float(hole.y0) - 0.1 or y > float(hole.y1) + 0.1:
					continue
				var a: float = float(hole.z) + float(hole.w) * 0.5 + 0.15
				var b: float = float(hole.z) - float(hole.w) * 0.5 - 0.15
				var over: float = float(hole.y1) + 0.18
				_rod(_m.galv, Vector3(x + n * 0.08, y, z0), Vector3(x + n * 0.08, y, a), 0.035)
				_rod(_m.galv, Vector3(x + n * 0.08, y, a), Vector3(x + n * 0.08, over, a - 0.15), 0.035)
				_rod(_m.galv, Vector3(x + n * 0.08, over, a - 0.15), Vector3(x + n * 0.08, over, b + 0.15), 0.035)
				_rod(_m.galv, Vector3(x + n * 0.08, over, b + 0.15), Vector3(x + n * 0.08, y, b), 0.035)
				z0 = b
			_rod(_m.galv, Vector3(x + n * 0.08, y, z0), Vector3(x + n * 0.08, y, Z0 + 0.5), 0.035)
		var z := -4.0
		var k := 0
		while z > Z0 + 3.0:
			k += 1
			var lamp := Vector3(x + n * 0.14, 4.4 if wall < 0 else 6.1, z)
			var near_hole := false
			for hole: Dictionary in _holes:
				if absf(float(hole.x) - x) < 0.1 and absf(float(hole.z) - z) < float(hole.w) * 0.5 + 0.9 \
						and lamp.y > float(hole.y0) - 0.6 and lamp.y < float(hole.y1) + 0.6:
					near_hole = true
			if near_hole:
				z -= 7.0
				continue
			_box(_m.steel_dark, lamp, Vector3(0.24, 0.3, 0.16), bs)
			_box(_m.tube, lamp + Vector3(n * 0.085, -0.02, 0), Vector3(0.18, 0.2, 0.01), bs)
			var l := Geo.omni(self, lamp + Vector3(n * 0.35, 0, 0), Color(0.8, 0.95, 0.9), 1.6, 9.0)
			l.light_volumetric_fog_energy = 0.4
			l.light_specular = 0.3
			if k % 2 == 0 and z + 2.1 < SOUTH:
				# a distribution board with its door, label and conduit up into the run
				var bp := Vector3(x + n * 0.13, 1.5, z + 1.6)
				_box(_m.cabinet, bp, Vector3(0.8, 1.1, 0.24), bs)
				_box(_m.steel_dark, bp + Vector3(n * 0.121, 0, 0), Vector3(0.7, 1.0, 0.004), bs)
				_box(_m.label, bp + Vector3(n * 0.124, 0.38, 0), Vector3(0.3, 0.1, 0.004), bs)
				_box(_m.sticker, bp + Vector3(n * 0.124, 0.15, 0.22), Vector3(0.12, 0.12, 0.004), bs)
				_rod(_m.galv, bp + Vector3(n * 0.02, 0.55, -0.2), Vector3(x + n * 0.08, runs[0], z + 1.4), 0.025)
				_rod(_m.galv, bp + Vector3(n * 0.02, 0.55, 0.2), Vector3(x + n * 0.08, runs[0], z + 1.8), 0.025)
			if k % 3 == 1 and z - 0.9 < SOUTH:
				# a fire alarm call point and a sign
				_box(_m.btn_red, Vector3(x + n * 0.04, 1.45, z - 1.2), Vector3(0.12, 0.12, 0.06), bs)
				_box(_m.sticker, Vector3(x + n * 0.012, 2.2, z - 1.2), Vector3(0.5, 0.3, 0.012), bs)
			z -= 7.0


## The four notices (DANGER): the decal flat on the wall, cut out along its black border.
func _danger_notices() -> void:
	var tex: Texture2D = load("res://assets/textures/level/poster_danger.png")
	if tex == null:
		return
	var q := QuadMesh.new()
	q.size = DANGER_SIZE
	for d: Array in DANGER:
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.albedo_color = d[3]
		mat.roughness = 0.72
		mat.metallic_specular = 0.3
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.5
		mat.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		var mi := MeshInstance3D.new()
		mi.name = "DangerNotice"
		mi.mesh = q
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi, true)
		var b := Basis(Vector3.UP, d[1])
		mi.transform = Transform3D(b * Basis(Vector3.BACK, d[2]), (d[0] as Vector3) + b.z * 0.004)


# --------------------------------------------------------------------------------------------
# the air: a haze, the hall's reverb, hums
func _air() -> void:
	# the air is the hall's own Environment (see _process): a thick cold haze, teal in the shadows
	# a fill so nothing is pitch black between the fittings
	for p in [Vector3(4.6, 4.5, -14.0), Vector3(4.6, 4.5, -28.0), Vector3(-8.0, 4.0, -23.0), Vector3(14.0, 5.5, -26.0),
			Vector3(13.5, 2.0, -5.5), Vector3(0.0, 5.5, -5.0)]:
		var f := Geo.omni(self, p, Color(0.5, 0.7, 0.7), 0.45, 16.0)
		f.light_specular = 0.0
		f.light_volumetric_fog_energy = 0.0
	Lift._reverb(self, Vector3((X0 + X1) * 0.5, HT * 0.5, (Z0 + Z1) * 0.5), Vector3(X1 - X0, HT, Z1 - Z0), "RevHall", 0.85)
	for p in [Vector3(-2.0, 1.5, -8.6), Vector3(5.0, 0.7, -30.5), Vector3(-11.0, 0.8, -14.0)]:
		var h := Snd.make_loop("machine_hum_loop", self, -28.0, 3.0, 18.0)
		h.position = p
		_start(h)
	for p in [Vector3(4.6, 5.5, -14.0), Vector3(-6.5, FIT_Y, -28.0)]:
		var h := Snd.make_loop("hum_light_loop", self, -26.0, 3.0, 14.0)
		h.position = p
		_start(h)


# --------------------------------------------------------------------------------------------
# the hall's own look: the rusting plant's cold teal light and haze (2026-12-10), not the night's grade. While the
# camera is in the hall (or the B1 lift car, whose doors are shut when you are carried into it) it gets this
# Environment; leaving, it gets the world's back.
var _env: Environment
var _cam: Camera3D


## Is `p` (global) in the hall, its lift car or the stairs' doorway (StairCore.doorway's box behind it: you are carried
## onto the stairs from there, and the hall's look stays till then)?
static func in_hall(p: Vector3) -> bool:
	var q := p - ORIGIN
	if q.y < -1.0 or q.y > HT + 1.0:
		return false
	if q.x > X0 and q.x < X1 and q.z > Z0 and q.z < Z1:
		return true
	if BagStore.contains_local(q):
		return true
	if absf(q.x - VENT_X) < SHAFT * 0.5 + 0.1 and q.z >= Z1 and q.z < Z1 + WALL_T + DUCT_LEN + SHAFT + 0.1 and q.y < SHAFT_H:
		return true            # (the vent's duct and shaft: the hall's look goes on in there)
	if absf(q.x - STAIR_DOOR_X) < StairCore.BOX_W * 0.5 + 0.1 and q.z >= Z1 and q.z < Z1 + WALL_T + StairCore.BOX_D + 0.1 and q.y < StairCore.BOX_H:
		return true
	return absf(q.x) < Lift.CAR_W * 0.5 + 0.3 and q.z >= Z1 and q.z < Z1 + WALL_T + Lift.CAR_D + 0.4


## The hall's look (for the stairs' view into the hall through their B1 door).
func environment() -> Environment:
	return _hall_env()


func _hall_env() -> Environment:
	var world := get_world_3d().environment
	if world == null:
		return null
	if _env == null:
		_env = world.duplicate()
		# a dim factory (2026-12-14, user: "빨간 불빛이 아니라 그냥 좀 어두운 공장 분위기"; was red, before that teal):
		# drained colour, the shadows a cold grey-black, the highs a faint dull warmth, hard contrast, a grey haze
		_env.adjustment_color_correction = Atmosphere.grade_lut(Vector3(-0.004, 0.0, 0.006), Vector3(0.008, 0.004, -0.008))
		_env.adjustment_saturation = 0.72
		_env.adjustment_contrast = 1.14
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_env.ambient_light_color = AMBIENT
		_env.ambient_light_energy = 1.0
		_env.volumetric_fog_density = FOG
		_env.volumetric_fog_albedo = Color(0.62, 0.62, 0.6)
		_env.volumetric_fog_anisotropy = 0.5
		_env.tonemap_exposure = EXPOSURE
		_env.glow_intensity = maxf(world.glow_intensity, 0.8)
	_env.adjustment_brightness = world.adjustment_brightness
	_env.volumetric_fog_enabled = world.volumetric_fog_enabled
	return _env


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	if in_hall(cam.global_position):
		if cam.environment == null or cam.environment == _env:
			cam.environment = _hall_env()
			_cam = cam
	elif _cam and is_instance_valid(_cam) and _cam.environment == _env:
		_cam.environment = null
		_cam = null
