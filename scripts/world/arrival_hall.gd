class_name ArrivalHall
extends Node3D
## The airport's arrivals floors, 1F and 2F. First built (2026-12-12) after four photos of a dead mall, then (2026-12-13)
## as an ordinary airport at night with a glass wall onto the apron; then, at half that size, laid out like a real
## arrivals building and with the power out (user: "1,2층 공항 너무 커 규모 절반으로 줄여줘. 그리고 이거 공포게임인데
## 분위기가 전혀 공포가 아니잖아. 배치도 공항 같지도 않아." — asked, they chose the real arrival flow and a blacked-out
## airport); since 2026-12-15 the lobby after their pictures of a dark two-storey hall: thick square concrete columns, the
## two floors joined round an open well with a pair of escalators coming up through it.
##
## Built far off at ORIGIN like BaggageHall, in its own coordinates: x along the building (X0 west .. X1 east), z across
## (north -ZW .. south +ZW), the 1F floor at y 0, the 2F floor at F2. The whole south side is one glass curtain wall,
## both storeys high, onto the apron in fog. The way a passenger comes: off the airliner by the jet bridge through the
## gate door in the glass (2F, the gate lounge over the west block x X0 .. WEST_X), along the lounge to the escalators
## at its north-west corner (or round the well to the lobby's own pair, LOBBY_ESC_X), down into immigration (입국 심사장, 1F, north side of the west block), south through the
## booths into the baggage claim (수하물 수취장, two carousels), east through customs (세관 검사구역), open between the
## columns to the arrivals lobby (도착 로비, x WEST_X .. X1: the escalators, the information desk, the arrivals board and the
## world clocks on the east wall, the services under the 2F walkway along its north wall — 분실물 센터, 환전, the 택시 · 버스
## exit, 편의점 — and the lift and the stairs' doors in its east wall). The 2F is a gallery all round the well, glass
## balustrades along it, the gate lounge west of it.
##
## Half the power is out: long pendants over the well, a few ceiling lamps and the light line along the 2F's edge still
## burn, some flicker, the rest are dead; emergency lights, green exit signs, a vending machine, one row of the arrivals
## board; fog on the floors and thick fog outside, the airliner at the gate a shape with its red beacon turning. The hall has its own look (environment()), put on the camera while it is in the hall.

const ORIGIN := Vector3(160, -400, 0)
const X0 := -25.0                 # the west wall's inner face
const X1 := 25.0                  # the east wall's inner face (the lift and the stairs)
const ZW := 12.0                  # the north wall's inner face at z -ZW; the glass curtain wall's line at z +ZW
const WALL_T := 0.3
const F2 := 5.5                   # the 2F floor
const SLAB := 0.5
const UNDER := F2 - SLAB          # the 2F slab's underside: the 1F ceiling under it
const HALL_H := 10.5              # the ceiling over the lobby and the 2F
const WEST_X := -3.0              # the west block (1F: immigration, claim, customs; 2F: the gate lounge) is x X0 .. WEST_X
const WALK_Z := -6.0              # the 2F walkway over the lobby's north side: x WEST_X .. X1, z -ZW .. WALK_Z
## The 2F runs all the way round the open middle of the lobby (the well: x WEST_X .. WELL_E, z WALK_Z .. WELL_S), the
## escalators coming up through it (user, 2026-12-15, two pictures from the 2F: "1,2층이 이렇게 이어져 있는거지").
const WELL_E := 19.4
const WELL_S := 7.2
const GALLERY_X := -7.4           # the west gallery's back edge: past it the gate lounge's carpet
const GAL_H := 9.5                # the galleries' low dark ceiling
const SKY_H := 13.4               # the ceiling over the well: a black grid of beams, pale walls up to it
const CLAIM_H := UNDER
const RAIL_H := 1.1               # the 2F's glass balustrades
## The square columns of rough concrete (user, 2026-12-15, a picture of a dark hall with thick square columns under a low
## ceiling, open to a two-storey space with an escalator pair: "공항 1층 이런 형태로 해줘 에스컬레이터 이렇게 있고"): a
## grid in the low west hall, the rest round the well just behind its edge. All but the two by the glass in the west go on
## up through the 2F to its ceiling.
const COL := 1.0
const COL_LEDGE := 2.72           # the ledge round each, the narrower shaft over it
const COLUMNS := [Vector2(-18.2, -3.0), Vector2(-11.3, -3.0), Vector2(-18.2, 3.75), Vector2(-11.3, 3.75),
	Vector2(-18.2, 10.55), Vector2(-11.3, 10.55),
	Vector2(-3.9, -6.9), Vector2(-3.9, 0.6), Vector2(-3.9, 8.1),
	Vector2(2.2, -6.9), Vector2(12.4, -6.9), Vector2(20.3, -6.9), Vector2(20.3, 0.6),
	Vector2(3.2, 8.1), Vector2(12.0, 8.1), Vector2(20.3, 8.1)]
const MULLION := 2.5              # the curtain wall's bays
const GLASS_TIERS := [0.15, 2.6, UNDER, F2, 8.0, HALL_H]   # its transoms; UNDER .. F2 is an opaque band (the 2F's edge)
const APRON_Y := -0.6             # the apron outside, a little below the floor

# the escalator pair from the gate lounge (2F) down into immigration, along the north wall; rising east
const ESC_Z := [-10.95, -9.15]
const ESC_FOOT_X := -20.5
const ESC_TOP_X := ESC_FOOT_X + F2 * 1.7320508          # where the incline meets the 2F (F2 / tan 30°)
const ESC_HALF := 0.82
const WELL_Z1 := -8.1                                    # the 2F's opening over them: x X0 .. ESC_TOP_X, z -ZW .. WELL_Z1
# the lobby's own pair, in the open (the picture's): rising north to the 2F walkway
const LOBBY_ESC_X := [4.4, 6.8]        # (a wide stone divider between them)
const LOBBY_ESC_FOOT_Z := WALK_Z + F2 * 1.7320508        # where the incline starts; it meets the 2F at WALK_Z
# the gate (2F): its door in the glass wall to the jet bridge
const GATE_X := -8.75
# immigration (1F, the west block's north side): the booths in a row across it, passengers go south between them
const BOOTHS_X := [-18.0, -15.4, -12.8, -10.2, -7.6]
const BOOTH_Z := -5.5
const OFFICE_DOOR_X := -6.0       # the immigration office's door in the north wall (locked)
# the baggage claim (1F, the west block's south side): carousels along x, fed through the west wall
const CAROUSELS := [0.5, 7.0]     # z of each
const CAROUSEL_X := -15.0
const CAROUSEL_HL := 5.5
const CAROUSEL_R := 1.6
# customs (1F, the west block's east end): x CUSTOMS_X0 .. WEST_X; its exit into the lobby (sliding doors jammed)
const CUSTOMS_X0 := -7.8
const CUSTOMS_EXIT_Z := 4.0
const EXIT_W := 2.6
# the lobby's services under the 2F walkway, along the north wall (fronts at z -FRONT_Z)
const FRONT_Z := 9.0
const SHOP_Z := FRONT_Z - 0.2
const BAY := 5.0
const BAY1_X0 := WEST_X + 0.1
const BAYS1 := 4
const PIER := 0.5
const FRONT_H := 3.3
const FASCIA_H := 0.8
const SHOP_CEIL := 3.6
## The 1F bays: [kind, sign ("Korean|English")].
const BAYS_1F := [["lostfound", "분실물 센터|Lost & Found"], ["shutter", "환전|Currency Exchange"],
	["exit", "택시 · 버스|Taxi · Bus"], ["glass", "편의점|Convenience Store"]]
# the east end: the lift and the stairs' door on each floor, in the east wall facing west (under / on the walkway)
const LIFT_Z := -10.3
const STAIR_Z := -7.3
const INFO_DESK := Vector3(15.8, 0, -1.2)

const LIGHT := Color(0.86, 0.95, 0.93)       # what is still lit: a cold white, a little green
const PENDANT := Color(1.0, 0.97, 0.78)      # the long lamps hanging in the well
const EMERGENCY := Color(1.0, 0.9, 0.72)     # the emergency lights on their batteries
const FOG_LIGHT := Color(0.66, 0.74, 0.82)    # the fog's glow through the glass
const AMBIENT := Color(0.1, 0.116, 0.118)
const FOG := 0.012
const EXPOSURE := 1.2

var lift_cars := {}               # floor (2, 1) -> Lift.car's landing dictionary
var stair_doors := {}             # floor (2, 1) -> StairCore.doorway's hall side
var _m := {}
var _bags: Array[Material] = []
var _bottles: Array[Material] = []
var _rng := RandomNumberGenerator.new()
var _batch := {}                  # material -> [Transform3D] of unit boxes, merged at the end (_flush)
var _flick: Array = []            # what flickers: {light, base, mat, emi, level, next}
var _frng := RandomNumberGenerator.new()
var _beacons: Array = []          # the airliners' red beacons: {light, mat, phase}
var _board_row: Array[Label3D] = []


static func build(parent: Node3D) -> ArrivalHall:
	var h := ArrivalHall.new()
	h.name = "ArrivalHall"
	parent.add_child(h)
	h.position = ORIGIN
	h._build()
	return h


static func local_of(p: Vector3) -> Vector3:
	return p - ORIGIN


static func contains(p: Vector3) -> bool:
	var q := p - ORIGIN
	return q.x > X0 - 0.5 and q.x < X1 + 0.5 and absf(q.z) < ZW + 0.5 and q.y > -1.0 and q.y < HALL_H + 1.0


## Where `--arrivals` puts you: on the 2F walkway by the lift, or in the lobby by the lift on 1F (facing west).
static func start_spot(first_floor: bool) -> Vector3:
	return Vector3(22.0, 0.05, -2.0) if first_floor else Vector3(22.0, F2 + 0.05, -9.0)


# --------------------------------------------------------------------------------------------
# the hall's own look: blacked out, cold, fog
var _env: Environment
var _cam: Camera3D


## Is `p` (global) in the hall, a lift car behind its east wall or a stairs' doorway box there?
static func in_hall(p: Vector3) -> bool:
	var q := p - ORIGIN
	if q.y < -1.0 or q.y > HALL_H + 1.0:
		return false
	if q.x > X0 - 0.2 and q.x < X1 and absf(q.z) < ZW:
		return true
	if q.x >= X1 and q.x < X1 + WALL_T + Lift.CAR_D + 0.4 and absf(q.z - LIFT_Z) < Lift.CAR_W * 0.5 + 0.3:
		return true
	return q.x >= X1 and q.x < X1 + WALL_T + StairCore.BOX_D + 0.1 and absf(q.z - STAIR_Z) < StairCore.BOX_W * 0.5 + 0.1


func environment() -> Environment:
	return _hall_env()


func _hall_env() -> Environment:
	var world := get_world_3d().environment
	if world == null:
		return null
	if _env == null:
		_env = world.duplicate()
		# no sky to speak of: the fog's dull grey low down, black overhead
		var sky := Sky.new()
		var sm := ProceduralSkyMaterial.new()
		sm.sky_top_color = Color(0.004, 0.0045, 0.005)
		sm.sky_horizon_color = Color(0.09, 0.1, 0.11)
		sm.sky_curve = 0.09
		sm.ground_horizon_color = Color(0.025, 0.027, 0.028)
		sm.ground_bottom_color = Color(0.0, 0.0, 0.0)
		sm.sun_angle_max = 1.0
		sky.sky_material = sm
		_env.sky = sky
		_env.background_mode = Environment.BG_SKY
		# cold and drained, the darks a little green
		_env.adjustment_color_correction = Atmosphere.grade_lut(Vector3(-0.012, 0.004, 0.006), Vector3(-0.01, 0.0, 0.012))
		_env.adjustment_saturation = 0.62
		_env.adjustment_contrast = 1.06
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_env.ambient_light_color = AMBIENT
		_env.ambient_light_energy = 1.0
		_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		_env.volumetric_fog_density = FOG
		_env.volumetric_fog_albedo = Color(0.55, 0.58, 0.6)
		_env.volumetric_fog_anisotropy = 0.45
		_env.volumetric_fog_length = 80.0
		_env.volumetric_fog_sky_affect = 1.0
		# (low settings have no volumetric fog: a little depth fog then keeps the far end murky)
		_env.fog_enabled = true
		_env.fog_light_color = Color(0.07, 0.078, 0.088)
		_env.fog_density = 0.01
		_env.fog_sky_affect = 0.6
		_env.tonemap_exposure = EXPOSURE
		_env.glow_intensity = maxf(world.glow_intensity, 0.8)
		_env.ssr_enabled = true
		_env.ssr_max_steps = 48
		_env.ssr_fade_in = 0.1
		_env.ssr_fade_out = 2.0
		_env.ssr_depth_tolerance = 0.3
	_env.adjustment_brightness = world.adjustment_brightness
	_env.volumetric_fog_enabled = world.volumetric_fog_enabled
	return _env


func _process(dt: float) -> void:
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
	_animate(dt)


## Flickering fittings, the beacons, the board's one row.
func _animate(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	for f: Dictionary in _flick:
		if t >= f.next:
			var r := _frng.randf()
			if r < 0.5:
				f.level = _frng.randf_range(0.0, 0.3)
				f.next = t + _frng.randf_range(0.03, 0.12)
			elif r < 0.62:
				f.level = 0.0
				f.next = t + _frng.randf_range(0.6, 3.0)
			else:
				f.level = _frng.randf_range(0.8, 1.0)
				f.next = t + _frng.randf_range(0.15, 2.4)
			(f.light as Light3D).light_energy = f.base * f.level
			if f.light.has_meta("bounce"):
				var o: OmniLight3D = f.light.get_meta("bounce")
				if not f.has("base_o"):
					f.base_o = o.light_energy
				o.light_energy = f.base_o * f.level
			if f.mat:
				(f.mat as StandardMaterial3D).emission_energy_multiplier = f.emi * maxf(f.level, 0.02)
	for b: Dictionary in _beacons:
		var ph := fmod(t + b.phase, 1.6)
		var on := 1.0 if ph < 0.14 else (0.35 if ph < 0.22 else 0.0)
		(b.light as Light3D).light_energy = 2.6 * on
		(b.mat as StandardMaterial3D).emission_energy_multiplier = 0.2 + 7.0 * on
	if not _board_row.is_empty():
		var a := 1.0 if fmod(t * 0.9, 3.7) < 3.1 else (0.15 if fmod(t * 23.0, 1.0) < 0.5 else 0.9)
		for l in _board_row:
			l.modulate.a = a


func _build() -> void:
	_rng.seed = 20261213
	_frng.seed = 217
	BevelBox._learn()
	_mats()
	_floors()
	_slabs()
	_ceilings()
	_walls()
	_glass_wall()
	_columns()
	_pendants()
	for f: int in [2, 1]:
		var yb := F2 if f == 2 else 0.0
		lift_cars[f] = Lift.car(self, Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(X1, yb, LIFT_Z)), WALL_T, f, 4)
		stair_doors[f] = StairCore.doorway(self, Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(X1, yb, STAIR_Z)), WALL_T,
				StairCore.DOOR_W + 0.04, StairCore.DOOR_H + 0.06, -1.0)
	_escalators()
	_bays()
	_immigration()
	_claim()
	_customs()
	_info_desk()
	_lobby()
	_board()
	_clocks()
	_gate_lounge()
	_walkway()
	_apron()
	_lights()
	_fog()
	_probe()
	_air()
	_flush()


func _mats() -> void:
	_m.floor = Mats.shader_mat("res://shaders/granite_floor.gdshader", {"origin": ORIGIN, "tone": 0.46, "accent": 0.22, "roughness_base": 0.2})
	_m.carpet = Mats.shader_mat("res://shaders/carpet_streak.gdshader", {"origin": ORIGIN})
	_m.wall = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.46, 0.465, 0.47), "dark": Color(0.42, 0.425, 0.43),
		"panel_w": 1.2, "panel_h": 3.0, "joint": 0.004, "tie": 0.0, "roughness": 0.6})
	_m.pier = Mats.std(Color(0.5, 0.505, 0.51), 0.4, 0.35)
	_m.ceiling = Mats.std(Color(0.1, 0.102, 0.108), 0.7)
	_m.soffit = Mats.std(Color(0.055, 0.057, 0.06), 0.7)
	_m.tiles = Mats.shader_mat("res://shaders/ceiling_tiles.gdshader", {"tile_color": Color(0.46, 0.465, 0.46), "bar_color": Color(0.56, 0.56, 0.56)})
	_m.fascia = Mats.std(Color(0.4, 0.405, 0.41), 0.35, 0.45)
	_m.fascia_dark = Mats.std(Color(0.045, 0.047, 0.05), 0.45)
	_m.blank = Mats.std(Color(0.62, 0.63, 0.62), 0.5)
	_m.rail = Mats.std(Color(0.72, 0.73, 0.74), 0.22, 0.9)
	_m.chrome = Mats.std(Color(0.78, 0.79, 0.8), 0.14, 1.0)
	_m.leather = Mats.std(Color(0.028, 0.03, 0.032), 0.38)
	_m.column = Mats.shader_mat("res://shaders/rough_concrete.gdshader", {"base_height": ORIGIN.y})
	_m.column_up = Mats.shader_mat("res://shaders/rough_concrete.gdshader", {"base_height": ORIGIN.y, "color": Color(0.34, 0.342, 0.335),
		"dark": Color(0.2, 0.203, 0.2), "relief": 0.7, "foot": 0.0})
	_m.esc_stone = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.5, 0.495, 0.47), "dark": Color(0.3, 0.3, 0.285),
		"panel_w": 1.4, "panel_h": 1.4, "joint": 0.006, "tie": 0.0, "base_height": ORIGIN.y, "roughness": 0.7})
	_m.upper_wall = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.52, 0.51, 0.47), "dark": Color(0.45, 0.442, 0.408),
		"panel_w": 3.2, "panel_h": 1.45, "joint": 0.016, "tie": 0.0, "base_height": ORIGIN.y + GAL_H - 0.3, "roughness": 0.85})
	_m.sky_panel = Mats.std(Color(0.3, 0.305, 0.3), 0.8)
	_m.paving = Mats.shader_mat("res://shaders/granite_floor.gdshader", {"origin": ORIGIN, "base": Color(0.5, 0.495, 0.46), "dark_grain": Color(0.3, 0.295, 0.27),
		"pale_grain": Color(0.62, 0.61, 0.57), "joint_color": Color(0.16, 0.16, 0.15), "tile": 0.9, "tone": 0.72, "accent": 0.18, "roughness_base": 0.42})
	_m.tube_lit = Mats.emissive(PENDANT, 3.4, PENDANT)
	_m.tube_dead = Mats.std(Color(0.3, 0.3, 0.26), 0.35)
	_m.banner = Mats.std(Color(0.3, 0.028, 0.026), 0.9)
	_m.bench_wood = Mats.std(Color(0.31, 0.235, 0.15), 0.7)
	_m.led = Mats.emissive(Color(0.93, 0.98, 1.0), 2.6, Color(0.8, 0.82, 0.84))
	_m.mullion = Mats.std(Color(0.05, 0.055, 0.06), 0.35, 0.6)
	_m.glass = Mats.get_mat("glass")
	_m.frosted = _frosted()
	_m.void = Mats.get_mat("void")
	_m.frame = Mats.std(Color(0.1, 0.105, 0.11), 0.4, 0.5)
	_m.steel = Mats.std(Color(0.58, 0.6, 0.6), 0.3, 0.75)
	_m.steel_dark = Mats.std(Color(0.22, 0.225, 0.23), 0.4, 0.6)
	_m.rubber = Mats.std(Color(0.045, 0.045, 0.045), 0.75)
	_m.black = Mats.std(Color(0.04, 0.04, 0.042), 0.5)
	_m.desk = Mats.std(Color(0.56, 0.56, 0.54), 0.4)
	_m.desk_top = Mats.std(Color(0.12, 0.125, 0.13), 0.2)
	_m.wood = Mats.std(Color(0.42, 0.3, 0.2), 0.6)
	_m.belt_blue = Mats.std(Color(0.08, 0.16, 0.38), 0.7)
	_m.shutter = Mats.shader_mat("res://shaders/roll_shutter.gdshader", {"color": Color(0.46, 0.48, 0.48), "grime": 0.35})
	_m.shutter_dark = Mats.shader_mat("res://shaders/roll_shutter.gdshader", {"color": Color(0.34, 0.35, 0.36), "seed": 3.0, "grime": 0.4})
	# the power is out: the signs' and the screens' faces are dead
	_m.sign_lit = Mats.std(Color(0.5, 0.52, 0.52), 0.4)
	_m.board = Mats.std(Color(0.012, 0.012, 0.015), 0.3)
	_m.fixture = Mats.emissive(Color(0.9, 0.98, 0.96), 3.0, Color(0.9, 0.96, 0.94))
	_m.dead = Mats.std(Color(0.5, 0.5, 0.48), 0.4)          # a dead fitting's diffuser
	_m.slot = Mats.std(Color(0.16, 0.16, 0.16), 0.5)
	_m.screen = Mats.std(Color(0.02, 0.025, 0.03), 0.15, 0.2)
	_m.green_sign = Mats.std(Color(0.08, 0.3, 0.16), 0.5)
	_m.red_sign = Mats.std(Color(0.34, 0.06, 0.05), 0.5)
	_m.blue_sign = Mats.std(Color(0.06, 0.13, 0.32), 0.5)
	_m.exit_green = Mats.emissive(Color(0.1, 0.85, 0.35), 2.2, Color(0.08, 0.6, 0.25))
	_m.wayfind = Mats.std(Color(0.12, 0.125, 0.13), 0.4, 0.3)
	_m.yellow = Mats.std(Color(0.7, 0.55, 0.08), 0.5)
	_m.clock_face = Mats.std(Color(0.78, 0.78, 0.74), 0.4)
	_m.emergency = Mats.emissive(Color(1.0, 0.93, 0.8), 4.0, Color(1.0, 0.93, 0.8))
	# outside
	_m.asphalt = Mats.shader_mat("res://shaders/apron.gdshader", {"origin": ORIGIN})
	_m.paint_y = Mats.std(Color(0.62, 0.48, 0.08), 0.6)
	_m.paint_w = Mats.std(Color(0.6, 0.6, 0.58), 0.6)
	_m.concrete = Mats.std(Color(0.28, 0.28, 0.28), 0.85)
	_m.bridge = Mats.std(Color(0.42, 0.44, 0.46), 0.45, 0.5)
	_m.bridge_glass = Mats.std(Color(0.05, 0.055, 0.06), 0.1)
	_m.white_paint = Mats.std(Color(0.7, 0.71, 0.7), 0.4)
	_m.flood = Mats.emissive(Color(0.95, 0.98, 1.0), 10.0, Color(0.95, 0.98, 1.0))
	_m.amber = Mats.std(Color(0.5, 0.3, 0.06), 0.4)
	_m.red_light = Mats.emissive(Color(1.0, 0.08, 0.05), 5.0, Color(0.8, 0.05, 0.03))
	_m.green_light = Mats.emissive(Color(0.1, 1.0, 0.4), 4.0, Color(0.1, 0.8, 0.3))
	Escalator.mats = {"clad": Mats.std(Color(0.6, 0.61, 0.62), 0.25, 0.85), "steel": Mats.std(Color(0.6, 0.61, 0.62), 0.25, 0.85),
		"steel_top": Mats.std(Color(0.5, 0.51, 0.51), 0.3, 0.7), "kick": Mats.std(Color(0.04, 0.04, 0.045), 0.5),
		"seam": Mats.std(Color(0.2, 0.2, 0.2), 0.6)}
	_bag_mats()
	for c: Color in [Color(0.75, 0.12, 0.1), Color(0.12, 0.3, 0.7), Color(0.2, 0.6, 0.25), Color(0.9, 0.55, 0.1), Color(0.85, 0.85, 0.82)]:
		_bottles.append(Mats.std(c, 0.35))


# --------------------------------------------------------------------------------------------
# the shell
func _floors() -> void:
	_box(_m.floor, Vector3((X0 + X1) * 0.5, -0.15, 0), Vector3(X1 - X0 + 0.6, 0.3, 2.0 * ZW + 0.6), 0.0, true)


## The 2F: the gate lounge over the west block (but the escalators' opening at its north-west corner), carpeted, and the
## galleries round the well, paved; the well's edges a pale stone fascia with a line of white light along its top (some
## lengths of it dead), black-framed glass balustrades behind it.
func _slabs() -> void:
	var stone := [Rect2(ESC_TOP_X, -ZW, X1 - ESC_TOP_X, WELL_Z1 + ZW), Rect2(GALLERY_X, WELL_Z1, X1 - GALLERY_X, WALK_Z - WELL_Z1),
		Rect2(GALLERY_X, WALK_Z, WEST_X - GALLERY_X, ZW - WALK_Z), Rect2(WEST_X, WELL_S, X1 - WEST_X, ZW - WELL_S),
		Rect2(WELL_E, WALK_Z, X1 - WELL_E, WELL_S - WALK_Z)]
	for r: Rect2 in stone + [Rect2(X0, WELL_Z1, GALLERY_X - X0, ZW - WELL_Z1)]:
		var c := r.get_center()
		_box(_m.soffit, Vector3(c.x, UNDER + (SLAB - 0.03) * 0.5, c.y), Vector3(r.size.x, SLAB - 0.03, r.size.y), 0.0, true)
		_box(_m.paving if stone.has(r) else _m.carpet, Vector3(c.x, F2 - 0.015, c.y), Vector3(r.size.x, 0.03, r.size.y), 0.0, true)
	var fy := (UNDER - 0.4 + F2 + 0.04) * 0.5
	var fh := F2 + 0.04 - UNDER + 0.4
	# (the north edge is open where the lobby's escalators come up)
	var e0: float = LOBBY_ESC_X[0] - ESC_HALF - 0.04
	var e1: float = LOBBY_ESC_X[1] + ESC_HALF + 0.04
	# each edge: a -> b, out into the well; [a, b, out, dead lengths of its light]
	for e: Array in [[Vector2(WEST_X, WALK_Z), Vector2(e0, WALK_Z), Vector2(0, 1), [1]], [Vector2(e1, WALK_Z), Vector2(WELL_E, WALK_Z), Vector2(0, 1), [2, 3]],
			[Vector2(WEST_X, WALK_Z), Vector2(WEST_X, WELL_S), Vector2(1, 0), [2, 5]], [Vector2(WELL_E, WALK_Z), Vector2(WELL_E, WELL_S), Vector2(-1, 0), [4]],
			[Vector2(WEST_X, WELL_S), Vector2(WELL_E, WELL_S), Vector2(0, -1), [0, 5, 6, 10]]]:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var out: Vector2 = e[2]
		_seg(_m.esc_stone, a + out * 0.04, b + out * 0.04, fy, 0.08, fh)
		var n := maxi(2, roundi(a.distance_to(b) / 2.0))
		for k in n:
			var p := a.lerp(b, float(k) / n) + (b - a).normalized() * 0.01 + out * 0.092
			var q := a.lerp(b, (k + 1.0) / n) - (b - a).normalized() * 0.01 + out * 0.092
			_seg(_m.dead if (e[3] as Array).has(k) else _m.led, p, q, F2 + 0.012, 0.024, 0.03, 0.0, false, true)
	var w := WEST_X - 0.16
	var nz := WALK_Z - 0.16
	var ea := WELL_E + 0.16
	var so := WELL_S + 0.16
	_balustrade(Vector2(w, nz), Vector2(w, so))
	_balustrade(Vector2(w, so), Vector2(ea, so))
	_balustrade(Vector2(ea, nz), Vector2(ea, so))
	_balustrade(Vector2(w, nz), Vector2(e0, nz))
	_balustrade(Vector2(e1, nz), Vector2(ea, nz))
	# round the escalators' opening (its east end is where they come up)
	_balustrade(Vector2(X0 + 0.05, WELL_Z1 + 0.16), Vector2(ESC_TOP_X - 0.25, WELL_Z1 + 0.16))
	_bbox(_m.fascia_dark, Vector3((X0 + ESC_TOP_X) * 0.5, UNDER + SLAB * 0.5, WELL_Z1 - 0.004), Vector3(ESC_TOP_X - X0, SLAB, 0.008))


## The ceilings: the gate lounge's, dark, with long light slots (dead); the galleries', lower and black; over the well
## pale walls going on up to a black grid of beams.
func _ceilings() -> void:
	_box(_m.ceiling, Vector3((X0 + GALLERY_X) * 0.5, HALL_H + 0.15, 0.0), Vector3(GALLERY_X - X0, 0.3, 2.0 * ZW))
	var z := -10.5
	while z < ZW - 1.0:
		_bbox(_m.slot, Vector3((X0 + GALLERY_X) * 0.5, HALL_H - 0.004, z), Vector3(GALLERY_X - X0 - 2.0, 0.008, 0.08))
		_bbox(_m.frame, Vector3((X0 + GALLERY_X) * 0.5, HALL_H - 0.002, z), Vector3(GALLERY_X - X0 - 1.9, 0.004, 0.14))
		z += 3.0
	var in_ := 0.1         # (they end inside the well's walls)
	for r: Rect2 in [Rect2(GALLERY_X, -ZW, X1 - GALLERY_X, WALK_Z - in_ + ZW), Rect2(GALLERY_X, WALK_Z - in_, WEST_X - in_ - GALLERY_X, ZW - WALK_Z + in_),
			Rect2(WEST_X - in_, WELL_S + in_, X1 - WEST_X + in_, ZW - WELL_S - in_), Rect2(WELL_E + in_, WALK_Z - in_, X1 - WELL_E - in_, WELL_S - WALK_Z + in_ * 2.0)]:
		var c := r.get_center()
		_box(_m.soffit, Vector3(c.x, (GAL_H + HALL_H + 0.3) * 0.5, c.y), Vector3(r.size.x, HALL_H + 0.3 - GAL_H, r.size.y))
	# the well's walls, from a lip under the galleries' ceiling up
	var y0 := GAL_H - 0.3
	var t := 0.2
	var cx := (WEST_X + WELL_E) * 0.5
	var cz := (WALK_Z + WELL_S) * 0.5
	var lx := WELL_E - WEST_X
	var lz := WELL_S - WALK_Z
	for sgn: float in [-1.0, 1.0]:
		_box(_m.upper_wall, Vector3(cx, (y0 + SKY_H) * 0.5, cz + sgn * (lz + t) * 0.5), Vector3(lx + t * 2.0, SKY_H - y0, t))
		_box(_m.upper_wall, Vector3(cx + sgn * (lx + t) * 0.5, (y0 + SKY_H) * 0.5, cz), Vector3(t, SKY_H - y0, lz))
		# a moulding along their foot
		_bbox(_m.column_up, Vector3(cx, y0 + 0.07, cz + sgn * (lz * 0.5 - 0.02)), Vector3(lx, 0.14, 0.04))
		_bbox(_m.column_up, Vector3(cx + sgn * (lx * 0.5 - 0.02), y0 + 0.07, cz), Vector3(0.04, 0.14, lz - 0.08))
	_box(_m.sky_panel, Vector3(cx, SKY_H + 0.1, cz), Vector3(lx + t * 2.0, 0.2, lz + t * 2.0))
	var nx := 14
	for k in range(1, nx):
		var big := k % 3 == 0
		_bbox(_m.black, Vector3(WEST_X + lx * k / nx, SKY_H - (0.3 if big else 0.11), cz), Vector3(0.16 if big else 0.08, 0.6 if big else 0.22, lz))
	for k in range(1, 8):
		_bbox(_m.black, Vector3(cx, SKY_H - 0.1, WALK_Z + lz * k / 8.0), Vector3(lx, 0.2, 0.07))


func _walls() -> void:
	var h := HALL_H + 0.3
	var ax := X0 - WALL_T
	var zn := -ZW - WALL_T * 0.5
	var ex := BAY1_X0 + 2.5 * BAY                                # the taxi / bus exit's doors
	Geo.wall(self, Vector2(ax, zn), Vector2(X1 + WALL_T, zn), h, _m.wall, WALL_T,
		[[OFFICE_DOOR_X - 0.47 - ax, OFFICE_DOOR_X + 0.47 - ax, 2.16], [ex - 2.0 - ax, ex + 2.0 - ax, 2.8]])
	# west: a hole for each carousel's feed belt
	var xw := X0 - WALL_T * 0.5
	var az := -ZW - WALL_T
	var holes: Array = []
	for cz: float in CAROUSELS:
		holes.append([cz - 0.75 - az, cz + 0.75 - az, 1.3, 0.3])
	Geo.wall(self, Vector2(xw, az), Vector2(xw, -az), h, _m.wall, WALL_T, holes)
	# (no wall between the low west hall and the lobby since 2026-12-15: columns; only the first service's side wall)
	Geo.wall(self, Vector2(WEST_X, -ZW), Vector2(WEST_X, -SHOP_Z - PIER * 0.5), UNDER, _m.wall, WALL_T)
	# east: the lift's doorway and the stairs' on each floor (under / on the walkway), plain past it
	var xe := X1 + WALL_T * 0.5
	var lw := Lift.OPEN_W * 0.5
	var sw := (StairCore.DOOR_W + 0.04) * 0.5
	var eo := [[LIFT_Z - lw - az, LIFT_Z + lw - az, Lift.OPEN_H], [STAIR_Z - sw - az, STAIR_Z + sw - az, StairCore.DOOR_H + 0.06]]
	Geo.wall(self, Vector2(xe, az), Vector2(xe, WALK_Z), UNDER, _m.wall, WALL_T, eo)
	Geo.wall(self, Vector2(xe, az), Vector2(xe, WALK_Z), h - F2, _m.wall, WALL_T, eo, F2)
	_box(_m.wall, Vector3(xe, (UNDER + F2) * 0.5, (az + WALK_Z) * 0.5), Vector3(WALL_T, SLAB, WALK_Z - az))
	Geo.wall(self, Vector2(xe, WALK_Z), Vector2(xe, -az), h, _m.wall, WALL_T)
	# the services' partitions under the walkway, piers at their fronts' corners
	for k in range(1, BAYS1 + 1):
		var x := BAY1_X0 + k * BAY
		_box(_m.wall, Vector3(x, UNDER * 0.5, -(FRONT_Z + ZW) * 0.5), Vector3(0.2, UNDER, ZW - FRONT_Z), 0.0, true)
	for k in BAYS1 + 1:
		var px := BAY1_X0 + k * BAY
		_box(_m.pier, Vector3(px, UNDER * 0.5, -SHOP_Z), Vector3(PIER, UNDER, PIER))
	# a dark skirting along the walls the public sees
	_bbox(_m.fascia_dark, Vector3(X1 - 0.006, 0.06, (WALK_Z + ZW) * 0.5), Vector3(0.012, 0.12, ZW - WALK_Z))


## The glass curtain wall along the south side, both storeys: deep dark mullions every MULLION, transoms, an opaque
## band where the 2F meets it; the gate door in it (2F); outside, the plinth and the roof's edge.
func _glass_wall() -> void:
	var ln := X1 - X0
	var cx := (X0 + X1) * 0.5
	var zg := ZW + 0.05
	_box(_m.fascia_dark, Vector3(cx, 0.075, ZW - 0.06), Vector3(ln, 0.15, 0.3), 0.0, true)
	var n := roundi(ln / MULLION)
	var step := ln / n
	var gate_bay := floori((GATE_X - X0) / step)
	for k in n:
		var a := X0 + k * step
		for t in GLASS_TIERS.size() - 1:
			var y0: float = GLASS_TIERS[t]
			var y1: float = GLASS_TIERS[t + 1]
			if y0 == UNDER:
				_bbox(_m.fascia_dark, Vector3(a + step * 0.5, (y0 + y1) * 0.5, zg), Vector3(step, y1 - y0, 0.04))
				continue
			if k == gate_bay and y0 == F2:
				_gate_door(a, a + step)
				continue
			_box(_m.glass, Vector3(a + step * 0.5, (y0 + y1) * 0.5, zg), Vector3(step - 0.06, y1 - y0 - 0.06, 0.024))
	for k in n + 1:
		var a := X0 + k * step
		_bbox(_m.mullion, Vector3(a, HALL_H * 0.5, ZW - 0.06), Vector3(0.07, HALL_H, 0.36))
		_bbox(_m.mullion, Vector3(a, HALL_H * 0.5, zg + 0.03), Vector3(0.1, HALL_H, 0.05))
	for t in range(1, GLASS_TIERS.size() - 1):
		_bbox(_m.mullion, Vector3(cx, GLASS_TIERS[t], zg), Vector3(ln, 0.08, 0.14))
	_bbox(_m.mullion, Vector3(cx, HALL_H - 0.05, zg), Vector3(ln, 0.1, 0.16))
	Geo.blocker(self, Vector3(cx, 1.2, ZW + 0.05), Vector3(ln, 2.4, 0.2))
	Geo.blocker(self, Vector3(cx, F2 + 1.2, ZW + 0.05), Vector3(ln, 2.4, 0.2))
	# outside: the plinth down to the apron, the roof's edge
	_box(_m.concrete, Vector3(cx, (APRON_Y - 0.01) * 0.5, ZW + 0.35), Vector3(ln + 0.6, -APRON_Y - 0.01, 0.5))   # (its top 1 cm under the floor slab it runs into)
	_box(_m.mullion, Vector3(cx, HALL_H + 0.7, ZW + 1.8), Vector3(ln + 0.6, 1.0, 3.5))


## The gate's door in the glass wall (2F, the bay x a .. b): a steel door to the jet bridge with glass either side of it,
## locked; its number over it inside.
func _gate_door(a: float, b: float) -> void:
	var zg := ZW + 0.05
	var dw := StairCore.DOOR_W
	var d0 := GATE_X - dw * 0.5 - 0.06
	var d1 := GATE_X + dw * 0.5 + 0.06
	var top := F2 + StairCore.DOOR_H + 0.08
	for s: Vector2 in [Vector2(a, d0), Vector2(d1, b)]:
		_box(_m.glass, Vector3((s.x + s.y) * 0.5, (F2 + 8.0) * 0.5, zg), Vector3(s.y - s.x - 0.06, 8.0 - F2 - 0.06, 0.024))
		_bbox(_m.mullion, Vector3(s.y if s.x == a else s.x, (F2 + 8.0) * 0.5, zg), Vector3(0.08, 8.0 - F2, 0.14))
	_box(_m.glass, Vector3(GATE_X, (top + 8.0) * 0.5, zg), Vector3(d1 - d0 - 0.06, 8.0 - top - 0.06, 0.024))
	_bbox(_m.mullion, Vector3(GATE_X, top, zg), Vector3(d1 - d0, 0.1, 0.14))
	var d := StairCore.door(self, Transform3D(Basis(Vector3.UP, PI), Vector3(GATE_X, F2, zg)), 0.14, false)
	d.use.callback = func(): Terminal.current.rattle(d)
	d.use.set_meta("floor_y", ORIGIN.y + F2)       # (reach audit: it stands in the glass line, past the 2F slab's edge)
	_plate("탑승구 3  GATE 3", Vector3(GATE_X, F2 + 3.1, ZW - 0.6), PI, 0.0055, _m.fascia_dark, Color(0.72, 0.74, 0.72), "print", true, 0.06)
	for sx: float in [-1.0, 1.0]:
		_member(_m.steel_dark, Vector3(GATE_X + sx * 0.6, F2 + 3.25, ZW - 0.6), Vector3(GATE_X + sx * 0.6, HALL_H, ZW - 0.6), 0.012, 0.012, Vector3.FORWARD)


## The square columns: on each floor a dark plinth, the rough shaft up to a ledge, a narrower darker shaft over it to the
## ceiling; on the 1F along the lobby's west edge a black band round them with the floor's name, lit.
func _columns() -> void:
	for c: Vector2 in COLUMNS:
		_column(c, 0.0, UNDER)
		if c.y < 10.0:
			_column(c, F2, HALL_H if c.x < GALLERY_X else GAL_H)
		if is_equal_approx(c.x, -3.9):
			var y := 3.62
			_box(_m.board, Vector3(c.x, y, c.y), Vector3(COL + 0.04, 0.46, COL + 0.04))
			for k in 4:
				var yaw := k * PI / 2
				var l := Geo.label(self, "도착  LEVEL 1", Vector3(c.x, y, c.y) + Basis(Vector3.UP, yaw) * Vector3(0, 0, COL * 0.5 + 0.0215), yaw, 64,
					Color(0.82, 0.86, 0.86), 0.004, false, "sign")
				Geo.fit(l, COL - 0.16, 0.2)


func _column(c: Vector2, y0: float, y1: float) -> void:
	_box(_m.fascia_dark, Vector3(c.x, y0 + 0.21, c.y), Vector3(COL + 0.2, 0.42, COL + 0.2), 0.0)
	_box(_m.column, Vector3(c.x, y0 + (0.4 + COL_LEDGE) * 0.5, c.y), Vector3(COL, COL_LEDGE - 0.4, COL))
	_box(_m.column, Vector3(c.x, y0 + COL_LEDGE + 0.05, c.y), Vector3(COL + 0.12, 0.1, COL + 0.12))
	_box(_m.column_up, Vector3(c.x, (y0 + COL_LEDGE + 0.1 + y1) * 0.5, c.y), Vector3(COL - 0.08, y1 - y0 - COL_LEDGE - 0.1, COL - 0.08))
	Geo.blocker(self, Vector3(c.x, (y0 + y1) * 0.5, c.y), Vector3(COL + 0.12, y1 - y0, COL + 0.12))


## Long lamps on cables at different heights down the well, and the airport's red banners between them.
const PENDANTS := [[0.2, -2.6, 8.7, 1], [2.0, 3.8, 9.9, 0], [8.9, -3.9, 8.5, 1], [9.4, 1.6, 10.2, 1], [11.4, 5.2, 9.0, 0],
	[13.2, -1.2, 9.2, 2], [15.0, 3.4, 8.6, 1], [17.3, -3.6, 9.8, 1], [17.8, 1.4, 8.9, 0], [-1.2, 1.6, 10.0, 1]]


func _pendants() -> void:
	for p: Array in PENDANTS:
		var lit: int = p[3]
		var mat: Material = _m.tube_dead if lit == 0 else ((_m.tube_lit as StandardMaterial3D).duplicate() if lit == 2 else _m.tube_lit)
		var at := Vector3(p[0], p[2], p[1])
		Geo.cyl(self, at + Vector3(0, 0.65, 0), 0.15, 1.3, mat, false, 24)
		for y: float in [-0.02, 1.33]:
			Geo.cyl(self, at + Vector3(0, y, 0), 0.16, 0.06, _m.black, false, 24)
		_member(_m.black, at + Vector3(0, 1.34, 0), Vector3(at.x, SKY_H, at.z), 0.014, 0.014, Vector3.FORWARD)
		if lit == 0:
			continue
		var o := Geo.omni(self, at + Vector3(0, 0.65, 0), PENDANT, 3.2, 9.5)
		o.light_specular = 0.3
		o.light_volumetric_fog_energy = 1.2
		# (its light down the well: what reaches the 1F's floor)
		var l := SpotLight3D.new()
		l.light_color = PENDANT
		l.light_energy = 9.0
		l.spot_range = at.y + 5.0
		l.spot_angle = 42.0
		l.spot_attenuation = 0.8
		l.spot_angle_attenuation = 1.2
		l.light_specular = 0.4
		l.light_volumetric_fog_energy = 0.35
		add_child(l)
		l.position = at + Vector3(0, -0.1, 0)
		l.rotation.x = -PI / 2
		if lit == 2:
			l.set_meta("bounce", o)
			_flick.append({"light": l, "base": 9.0, "mat": mat, "emi": 3.4, "level": 1.0, "next": 0.0})
	for b: Array in [[-0.6, -4.7, 8.3], [10.4, -4.6, 8.8], [16.2, 5.4, 8.4]]:
		_banner(Vector3(b[0], b[2], b[1]))


## A red cloth banner, faded, hung from the well's ceiling (its foot at `at`), lettered both sides.
func _banner(at: Vector3) -> void:
	var w := 1.15
	var h := 3.1
	_box(_m.banner, at + Vector3(0, h * 0.5, 0), Vector3(w, h, 0.012))
	for y: float in [0.0, h]:
		_bbox(_m.black, at + Vector3(0, y, 0), Vector3(w + 0.08, 0.035, 0.035))
	for sx: float in [-1.0, 1.0]:
		_member(_m.black, at + Vector3(sx * 0.5, h, 0), Vector3(at.x + sx * 0.5, SKY_H, at.z), 0.01, 0.01, Vector3.FORWARD)
	for k in 2:
		var yaw := k * PI
		var n := Vector3(0, 0, 0.0075 if k == 0 else -0.0075)
		for txt: Array in [["A", 2.45, 0.6, 0.011], ["A국제공항", 1.75, 0.2, 0.0055], ["환영합니다\nWELCOME", 0.75, 0.42, 0.0045]]:
			var l := Geo.label(self, txt[0], at + Vector3(0, txt[1], 0) + n, yaw, 64, Color(0.72, 0.66, 0.6), txt[3], false, "print")
			Geo.fit(l, w - 0.26, txt[2])


## The escalator pair from the gate lounge down into immigration, rising east along the north wall; stopped.
func _escalators() -> void:
	for i in 2:
		var foot := Vector3(ESC_FOOT_X, 0, ESC_Z[i])
		Escalator.build(self, foot, F2, 0.0, i == 1)
		_under_escalator(foot, 0.0)
	# (the lobby's: clad in pale dirty stone, their decks too, as in the picture)
	var was: Dictionary = Escalator.mats
	Escalator.mats = was.merged({"clad": _m.esc_stone, "steel_top": Mats.std(Color(0.47, 0.465, 0.44), 0.62), "tread": Color(0.42, 0.43, 0.44)}, true)
	for i in 2:
		var foot := Vector3(LOBBY_ESC_X[i], 0, LOBBY_ESC_FOOT_Z)
		Escalator.build(self, foot, F2, PI / 2, i == 1)
		_under_escalator(foot, PI / 2)
	Escalator.mats = was
	# the wide stone divider between them, black studs down it
	var gap: float = LOBBY_ESC_X[1] - LOBBY_ESC_X[0] - ESC_HALF * 2.0
	var mid := Vector3((LOBBY_ESC_X[0] + LOBBY_ESC_X[1]) * 0.5, 0, LOBBY_ESC_FOOT_Z)
	Escalator.divider(self, mid, F2, PI / 2, gap * 0.5 - 0.002, _m.esc_stone, _m.black)
	_under_escalator(mid, PI / 2)
	_hang("입국 심사 · 수하물\nImmigration · Baggage Claim", Vector3(ESC_TOP_X + 2.6, F2 + 2.7, (ESC_Z[0] + ESC_Z[1]) * 0.5), PI / 2, HALL_H)


func _bays() -> void:
	for k in BAYS1:
		var b: Array = BAYS_1F[k]
		_bay_front(BAY1_X0 + k * BAY, 0.0, b[0], b[1], false)


# --------------------------------------------------------------------------------------------
# immigration (입국 심사장): the west block's north side, under the gate lounge. Off the escalators at the west end,
# along the queue belts, south between the booths into the claim. The immigration office's door is locked.
func _immigration() -> void:
	for i in BOOTHS_X.size():
		_booth(Vector3(BOOTHS_X[i], 0, BOOTH_Z), i + 1)
	_hang("입국 심사\nImmigration", Vector3(-12.8, 3.3, -7.9), 0.0, UNDER)
	_hang("내국인  Korean Nationals", Vector3(-16.7, 3.0, BOOTH_Z - 1.0), 0.0, UNDER, _m.blue_sign, 0.004)
	_hang("외국인  Foreign Passports", Vector3(-8.9, 3.0, BOOTH_Z - 1.0), 0.0, UNDER, _m.red_sign, 0.004)
	# the queue: belts along it, the lanes' ends
	_stanchions(Vector2(-19.5, -7.3), Vector2(-7.0, -7.3))
	for x: float in [-15.4, -10.2]:
		_stanchions(Vector2(x, -7.3), Vector2(x, BOOTH_Z - 0.75))
	# the office (locked), its door in the north wall
	var d := StairCore.door(self, Transform3D(Basis(), Vector3(OFFICE_DOOR_X, 0, -ZW - WALL_T * 0.5)), WALL_T, false)
	d.use.callback = func(): Terminal.current.rattle(d)
	_box(_m.void, Vector3(OFFICE_DOOR_X, 1.2, -ZW - WALL_T - 0.7), Vector3(1.3, 2.6, 1.2))
	_plate("출입국 사무소\nImmigration Office", Vector3(OFFICE_DOOR_X + 1.15, 1.75, -ZW + 0.002), 0.0, 0.0035, _m.fascia_dark, Color(0.78, 0.8, 0.8))
	# a passport someone dropped, a wheelchair left by the booths
	_bbox(Mats.std(Color(0.14, 0.12, 0.3), 0.6), Vector3(-14.1, 0.006, -6.4), Vector3(0.09, 0.012, 0.125), Basis(Vector3.UP, 0.7))
	_wheelchair(Vector3(-20.0, 0, -6.1), 2.3)


## A wheelchair (folded open, empty) at `at`, facing `yaw`.
func _wheelchair(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	for sx: float in [-1.0, 1.0]:
		var w := Geo.cyl(self, at + bs * Vector3(sx * 0.31, 0.3, 0.05), 0.3, 0.03, _m.black, false, 28)
		w.basis = bs * Basis(Vector3.BACK, PI / 2)
		var c := Geo.cyl(self, at + bs * Vector3(sx * 0.22, 0.08, -0.42), 0.08, 0.03, _m.black, false, 16)
		c.basis = bs * Basis(Vector3.BACK, PI / 2)
		_member(_m.chrome, at + bs * Vector3(sx * 0.24, 0.16, -0.42), at + bs * Vector3(sx * 0.24, 0.52, -0.38), 0.02, 0.02)
		_member(_m.chrome, at + bs * Vector3(sx * 0.24, 0.52, -0.4), at + bs * Vector3(sx * 0.24, 0.52, 0.12), 0.02, 0.02)
		_member(_m.chrome, at + bs * Vector3(sx * 0.24, 0.52, 0.12), at + bs * Vector3(sx * 0.24, 0.95, 0.2), 0.02, 0.02)
		_member(_m.black, at + bs * Vector3(sx * 0.24, 0.95, 0.2), at + bs * Vector3(sx * 0.24, 0.98, 0.32), 0.03, 0.03)
	_bbox(_m.black, at + bs * Vector3(0, 0.52, -0.14), Vector3(0.44, 0.04, 0.44), bs)
	_bbox(_m.black, at + bs * Vector3(0, 0.75, 0.15), Vector3(0.44, 0.42, 0.03), bs * Basis(Vector3.RIGHT, -0.15))
	Geo.blocker(self, at + Vector3(0, 0.45, 0), Vector3(0.7, 0.9, 0.8), yaw)


# --------------------------------------------------------------------------------------------
# the baggage claim (수하물 수취장): the west block's south side, two carousels fed through the west wall, the bags
# nobody came for still going round no more
func _claim() -> void:
	for i in CAROUSELS.size():
		var cz: float = CAROUSELS[i]
		_carousel(Vector2(CAROUSEL_X, cz), i)
		var at := Vector3(CAROUSEL_X + CAROUSEL_HL + 0.9, 3.3, cz)
		var ps := _plate("%d" % (i + 1), at, PI / 2, 0.008, _m.fascia_dark, Color(0.8, 0.82, 0.8), "print", true, 0.12, 0.8)
		for dz: float in [-0.25, 0.25]:
			_member(_m.steel_dark, Vector3(at.x - 0.06, at.y + ps.y * 0.5, cz + dz), Vector3(at.x - 0.06, UNDER, cz + dz), 0.012, 0.012, Vector3.FORWARD)
	_hang("수하물 수취장\nBaggage Claim", Vector3(-15.0, 3.6, 3.75), 0.0, UNDER)
	# carts: a nested row along the west wall, a few left about
	for i in 6:
		_cart(Vector3(X0 + 1.0, 0, 9.2 + i * 0.32), 0.0)
	for p: Vector3 in [Vector3(-9.4, 0, 4.3), Vector3(-21.6, 0, 4.1)]:
		_cart(p, _rng.randf() * TAU)
	# bags on the belts and on the floor beside them
	for i in CAROUSELS.size():
		var cz: float = CAROUSELS[i]
		for j in 3:
			var t := _rng.randf_range(-3.8, 3.8)
			_bag(Vector3(CAROUSEL_X + t, 0.4, cz + (1.2 if j % 2 == 0 else -1.2)), _rng.randf_range(-0.3, 0.3) + PI / 2, true)
	for p: Vector3 in [Vector3(-14.6, 0, 3.6), Vector3(-19.8, 0, 9.9), Vector3(-7.9, 0, 10.6), Vector3(-17.2, 0, -1.6),
			Vector3(-12.6, 0, 9.4)]:
		_bag(p, _rng.randf() * TAU, _rng.randf() < 0.5)


# --------------------------------------------------------------------------------------------
# customs (세관 검사구역): the west block's east end; the green channel straight to the exit, the red one past the
# inspection table and the X-ray; the exit's sliding doors jammed, one leaf stuck a little open
func _customs() -> void:
	# (its wall and jammed doors are gone since 2026-12-15: the west hall opens straight onto the lobby)
	# inside: the channels, the table, the X-ray
	_stanchions(Vector2(CUSTOMS_X0, CUSTOMS_EXIT_Z + 1.6), Vector2(WEST_X - 1.4, CUSTOMS_EXIT_Z + 1.6))
	_table(Vector3(-6.1, 0, 7.6))
	_xray(Vector3(-6.0, 0, 10.2))
	_hang("신고 물품 없음\nNothing to Declare", Vector3(CUSTOMS_X0 + 0.3, 3.0, CUSTOMS_EXIT_Z), -PI / 2, UNDER, _m.green_sign)
	_hang("신고 물품 있음\nGoods to Declare", Vector3(CUSTOMS_X0 + 0.3, 3.0, 8.4), -PI / 2, UNDER, _m.red_sign)
	_hang("세관\nCustoms", Vector3(-5.4, 3.2, -0.4), -PI / 2, UNDER)
	# an opened case on the table, its things spilt
	_bag(Vector3(-6.3, 0.84, 7.6), 0.2, true)
	for i in 5:
		_bbox(_m.wood if i % 2 == 0 else _m.blank, Vector3(-5.5 + _rng.randf_range(-0.35, 0.35), 0.86, 7.6 + _rng.randf_range(-0.3, 0.3)),
			Vector3(0.28, 0.04, 0.2), Basis(Vector3.UP, _rng.randf() * TAU))


# --------------------------------------------------------------------------------------------
# the arrivals lobby (도착 로비): the meeting rail round customs' doors, the information desk, seats for those who
# waited, vending machines and a payphone by the glass, wayfinding boxes under the walkway, things left behind
func _lobby() -> void:
	for x: float in [7.7, 16.2]:
		_seat_row(Vector3(x, 0, 8.4), 0.0, 7)
		_seat_row(Vector3(x, 0, 7.6), PI, 7)
	_seat_row(Vector3(5.2, 0, 10.9), 0.0, 5)
	_seat_row(Vector3(-0.3, 0, -4.9), 0.0, 5)
	# round the escalators' foot: a planter gone dry, a black bin, the cleaner's sign
	_planter(Vector3(2.5, 0, 4.7), Vector3(1.0, 0.62, 2.6))
	_box(_m.black, Vector3(2.3, 0.5, 2.2), Vector3(0.52, 1.0, 0.52), 0.0, true)
	_box(_m.steel_dark, Vector3(2.3, 1.03, 2.2), Vector3(0.56, 0.06, 0.56))
	_wet_sign(Vector3(-2.2, 0, 5.4), 1.15)
	_vending(Vector3(20.6, 0, ZW - 0.55), PI, 0)
	_vending(Vector3(21.8, 0, ZW - 0.55), PI, 1)
	_payphone(Vector3(23.4, 0, ZW - 0.42), PI)
	_wayfinding("택시 · 버스  Taxi · Bus", "↑", 10.0)
	_wayfinding("엘리베이터 · 계단  Elevator · Stairs", "→", 18.0)
	_wayfinding("분실물 센터  Lost & Found", "↑", BAY1_X0 + 0.5 * BAY)
	# the airport's name high on the east wall
	_box(_m.fascia_dark, Vector3(X1 - 0.05, 8.3, 3.0), Vector3(0.1, 1.5, 11.0))
	var l := Geo.label(self, "A국제공항", Vector3(X1 - 0.102, 8.6, 3.0), -PI / 2, 64, Color(0.62, 0.63, 0.65), 0.024, false, "print")
	Geo.fit(l, 10.0, 0.7)
	var l2 := Geo.label(self, "A  INTERNATIONAL  AIRPORT", Vector3(X1 - 0.102, 7.95, 3.0), -PI / 2, 64, Color(0.2, 0.72, 0.86), 0.01, false, "sign")
	Geo.fit(l2, 10.0, 0.3)
	var cy := Geo.omni(self, Vector3(X1 - 0.8, 7.7, 3.0), Color(0.2, 0.75, 0.9), 0.4, 5.0)
	cy.light_specular = 0.2
	# bins, bags left where people stood, a trolley on its own, the cleaner's cart
	for p: Vector3 in [Vector3(8.6, 0, -4.9), Vector3(19.4, 0, 10.9), Vector3(-2.2, 0, 10.8), Vector3(16.6, 0, -4.6)]:
		_bin(p)
	for p: Vector3 in [Vector3(10.6, 0, 6.2), Vector3(0.4, 0, 9.4), Vector3(11.0, 0, -4.0), Vector3(19.6, 0, 6.4), Vector3(0.2, 0, -0.8)]:
		_bag(p, _rng.randf() * TAU, _rng.randf() < 0.3)
	_cart(Vector3(2.6, 0, 9.9), 2.2)
	_cleaning_cart(Vector3(22.9, 0, 5.4), PI * 0.5)


## A wayfinding box hung under the walkway's edge at `x`, facing the lobby: dark grey, its arrow on the left.
func _wayfinding(text: String, arrow: String, x: float) -> void:
	var w := 3.5
	var h := 0.46
	var c := Vector3(x, UNDER - 0.4 - 0.12 - h * 0.5, WALK_Z - 0.25)
	_box(_m.wayfind, c, Vector3(w, h, 0.14))
	for sx: float in [-1.0, 1.0]:
		_member(_m.steel_dark, Vector3(c.x + sx * (w * 0.5 - 0.3), c.y + h * 0.5, c.z), Vector3(c.x + sx * (w * 0.5 - 0.3), UNDER, c.z), 0.025, 0.025, Vector3.FORWARD)
	var face := c.z + 0.071
	var a := Geo.label(self, arrow, Vector3(c.x - w * 0.5 + 0.3, c.y, face), 0.0, 64, Color(0.62, 0.5, 0.18), 0.006, false, "print")
	Geo.fit(a, 0.32, 0.32)
	var l := Geo.label(self, text, Vector3(c.x + 0.25, c.y, face), 0.0, 64, Color(0.7, 0.71, 0.72), 0.0042, false, "print")
	Geo.fit(l, w - 0.9, 0.3)


## The arrivals board on the lobby's east wall, under the 2F gallery: dead, but for one row still lit.
const BOARD_ROW := ["02:17", "서해  SEOHAE", "SH 000", "0", "도착  ARRIVED"]


func _board() -> void:
	var T := Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(X1, 0, 3.0))
	var yaw := -PI / 2
	var w := 5.6
	var h := 1.45
	var top := UNDER - 0.22
	var yc := top - h * 0.5
	_box(_m.fascia_dark, T * Vector3(0, yc, 0.1), Vector3(w + 0.16, h + 0.12, 0.2), yaw)
	var face := 0.206
	_box(_m.board, T * Vector3(0, yc, face - 0.004), Vector3(w, h, 0.003), yaw)
	var x0 := -w * 0.5 + 0.16
	var cols := [[0.0, 0.55], [0.62, 1.9], [2.6, 0.8], [3.5, 0.45], [4.05, 1.2]]
	var heads := ["시간 TIME", "출발지 FROM", "편명 FLIGHT", "수취대 BELT", "비고 REMARKS"]
	var y := top - 0.18
	var hdr := Geo.label(self, "도착  ARRIVALS", T * Vector3(x0 + 1.0, y, face), yaw, 64, Color(0.2, 0.21, 0.22), 0.005, false, "print")
	Geo.fit(hdr, 2.0, 0.2)
	y -= 0.24
	for k in cols.size():
		var col: Array = cols[k]
		var l := Geo.label(self, heads[k], T * Vector3(x0 + col[0] + col[1] * 0.5, y, face), yaw, 64, Color(0.16, 0.17, 0.18), 0.0024, false, "print")
		Geo.fit(l, col[1] - 0.06, 0.09)
	y -= 0.42
	for k in cols.size():
		var col: Array = cols[k]
		var ink := Color(1.0, 0.72, 0.18) if k < 4 else Color(1.0, 0.3, 0.22)
		var l := Geo.label(self, BOARD_ROW[k], T * Vector3(x0 + col[0] + col[1] * 0.5, y, face), yaw, 64, ink, 0.0034, false, "sign")
		Geo.fit(l, col[1] - 0.06, 0.12)
		_board_row.append(l)
	var glow := Geo.omni(self, T * Vector3(0, y, 0.6), Color(1.0, 0.62, 0.2), 0.25, 2.5)
	glow.light_specular = 0.0


## The world clocks under the board: five faces, every one stopped at 2:17.
func _clocks() -> void:
	var T := Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(X1, 0, 3.0))
	var yaw := -PI / 2
	var w := 4.6
	var h := 0.62
	var yc := 2.88
	_box(_m.fascia_dark, T * Vector3(0, yc, 0.05), Vector3(w + 0.16, h, 0.1), yaw)
	var face := 0.101
	var cities := ["서울 SEOUL", "도쿄 TOKYO", "방콕 BANGKOK", "런던 LONDON", "뉴욕 NEW YORK"]
	for i in cities.size():
		var cx := -w * 0.5 + w * (i + 0.5) / cities.size()
		var dial := Geo.cyl(self, T * Vector3(cx, yc + 0.08, face + 0.004), 0.19, 0.008, _m.clock_face, false, 40)
		dial.basis = T.basis * Basis(Vector3.RIGHT, PI / 2)
		var rim := Geo.cyl(self, T * Vector3(cx, yc + 0.08, face + 0.002), 0.205, 0.006, _m.chrome, false, 40)
		rim.basis = T.basis * Basis(Vector3.RIGHT, PI / 2)
		for k in 12:
			var a := TAU * k / 12.0
			_bbox(_m.black, T * Vector3(cx + sin(a) * 0.16, yc + 0.08 + cos(a) * 0.16, face + 0.0095), Vector3(0.008, 0.03 if k % 3 == 0 else 0.018, 0.002), T.basis * Basis(Vector3.BACK, -a))
		var am := TAU * 17.0 / 60.0
		var ah := TAU * (2.0 + 17.0 / 60.0) / 12.0
		for hand: Array in [[ah, 0.1, 0.014], [am, 0.15, 0.009]]:
			var a: float = hand[0]
			var ln: float = hand[1]
			_bbox(_m.black, T * Vector3(cx + sin(a) * ln * 0.4, yc + 0.08 + cos(a) * ln * 0.4, face + 0.011), Vector3(hand[2], ln, 0.003), T.basis * Basis(Vector3.BACK, -a))
		var l := Geo.label(self, cities[i], T * Vector3(cx, yc - 0.19, face), yaw, 64, Color(0.6, 0.62, 0.63), 0.0022, false, "print")
		Geo.fit(l, w / cities.size() - 0.2, 0.09)


# --------------------------------------------------------------------------------------------
# the gate lounge (2F, over the west block): the gate desk by the door to the jet bridge, rows of seats facing the
# glass, the way to the escalators down to immigration
func _gate_lounge() -> void:
	var dk := Vector3(GATE_X - 3.4, F2, ZW - 2.4)
	_box(_m.desk, dk + Vector3(0, 0.52, 0), Vector3(2.2, 1.04, 0.7), 0.0, true)
	_box(_m.desk_top, dk + Vector3(0, 1.055, 0), Vector3(2.26, 0.03, 0.76))
	_box(_m.fascia_dark, dk + Vector3(0, 0.55, -0.356), Vector3(2.0, 0.6, 0.01))
	_box(_m.screen, dk + Vector3(-0.4, 1.3, 0.1), Vector3(0.48, 0.32, 0.03), 0.0)
	_bbox(_m.black, dk + Vector3(-0.4, 1.1, 0.12), Vector3(0.04, 0.1, 0.04))
	_bbox(_m.black, dk + Vector3(0.5, 1.1, 0.0), Vector3(0.3, 0.06, 0.24))
	_plate("탑승구 3  GATE 3", dk + Vector3(0, 0.55, -0.362), PI, 0.004, _m.fascia_dark, Color(0.62, 0.64, 0.64), "print", false, 0.006)
	for x: float in [-21.2, -9.2]:
		var n := 6 if x < -15.0 else 4
		_seat_row(Vector3(x, F2, 7.2), 0.0, n)
		_seat_row(Vector3(x, F2, 3.6), 0.0, n)
		_seat_row(Vector3(x, F2, 2.8), PI, n)
	_hang("도착  Arrivals\n입국 심사  Immigration  ↑", Vector3(-12.0, F2 + 2.7, -4.0), 0.0, HALL_H)
	for p: Vector3 in [Vector3(-14.6, F2, 3.2), Vector3(-5.6, F2, 10.9)]:
		_bin(p)
	for p: Vector3 in [Vector3(-19.0, F2, 5.4), Vector3(-6.8, F2, 1.6), Vector3(-15.8, F2, -6.4), Vector3(-10.4, F2, 9.6)]:
		_bag(p, _rng.randf() * TAU, _rng.randf() < 0.3)
	# a child's coat over a seat's back, a paper cup on the floor
	_bbox(Mats.std(Color(0.55, 0.12, 0.12), 0.8), Vector3(-20.0, F2 + 0.86, 6.95), Vector3(0.36, 0.42, 0.06), Basis(Vector3.RIGHT, 0.16))
	Geo.cyl(self, Vector3(-9.2, F2 + 0.05, 5.3), 0.035, 0.1, _m.blank, false, 14)


## The 2F walkway along the lobby's north side: seats against the wall, the lift and the stairs' doors at its east end.
func _walkway() -> void:
	# the two signs still lit high on its wall
	for e: Array in [["출발 · 탑승구   Departures · Gates", 0.6, Color(0.84, 0.9, 0.9), _m.board], ["탑승 마감   BOARDING CLOSED", 10.6, Color(1.0, 0.2, 0.14), _m.board]]:
		_box(e[3], Vector3(e[1], F2 + 2.9, -ZW + 0.06), Vector3(4.6, 0.5, 0.12))
		var l := Geo.label(self, e[0], Vector3(e[1], F2 + 2.9, -ZW + 0.1215), 0.0, 64, e[2], 0.0055, false, "sign")
		Geo.fit(l, 4.2, 0.3)
	var red := Geo.omni(self, Vector3(10.6, F2 + 2.7, -ZW + 0.9), Color(1.0, 0.16, 0.1), 0.35, 3.5)
	red.light_specular = 0.1
	for x: float in [4.0, 12.0]:
		_seat_row(Vector3(x, F2, -11.0), 0.0, 6)
	_bin(Vector3(8.0, F2, -11.4))
	_bag(Vector3(16.5, F2, -11.2), 0.6)
	# the galleries: wooden benches, planters, a bin
	for b: Array in [[Vector3(-6.2, F2, 3.4), PI / 2], [Vector3(8.0, F2, 10.2), PI], [Vector3(15.8, F2, 10.2), PI], [Vector3(23.4, F2, 4.4), -PI / 2]]:
		_wood_bench(b[0], b[1])
	for p: Vector3 in [Vector3(-6.4, F2, -1.6), Vector3(0.0, F2, 10.9), Vector3(23.9, F2, -2.4)]:
		_planter(p, Vector3(1.1, 0.6, 1.1), true)
	_bin(Vector3(11.9, F2, 11.2))


## A concrete planter (`size`) on the floor at `at`, its earth dry, what grew in it dead.
func _planter(at: Vector3, size: Vector3, bush := false) -> void:
	var t := 0.09
	for s: float in [-1.0, 1.0]:
		_box(_m.column_up, at + Vector3(s * (size.x - t) * 0.5, size.y * 0.5, 0), Vector3(t, size.y, size.z))
		_box(_m.column_up, at + Vector3(0, size.y * 0.5, s * (size.z - t) * 0.5), Vector3(size.x - t * 2.0, size.y, t))
	_box(Mats.std(Color(0.07, 0.055, 0.042), 0.95), at + Vector3(0, size.y - 0.1, 0), Vector3(size.x - t * 2.0, 0.04, size.z - t * 2.0))
	Geo.blocker(self, at + Vector3(0, size.y * 0.5, 0), size)
	if bush:
		_bush(at + Vector3(0, size.y + 0.42, 0), 0.5)
		_bush(at + Vector3(0.05, size.y + 1.05, -0.04), 0.3)
		_member(_m.bench_wood, at + Vector3(0, size.y - 0.1, 0), at + Vector3(0.05, size.y + 1.0, -0.04), 0.05, 0.05, Vector3.FORWARD)
		return
	var stalk := Mats.std(Color(0.13, 0.1, 0.06), 0.9)
	var leaf := Mats.std(Color(0.2, 0.17, 0.09), 0.85)
	for k in 18:
		var p := at + Vector3(_rng.randf_range(-0.3, 0.3), size.y - 0.08, _rng.randf_range(-0.5, 0.5) * (size.z - 0.4))
		var lean := Vector3(_rng.randf_range(-0.35, 0.35), _rng.randf_range(0.45, 1.0), _rng.randf_range(-0.35, 0.35))
		_member(stalk, p, p + lean, 0.014, 0.014, Vector3.FORWARD)
		# what leaves are left hang from it, narrow and curled
		for j in 7:
			var q := p + lean * _rng.randf_range(0.3, 1.0)
			var lb := Basis(Vector3.UP, _rng.randf() * TAU) * Basis(Vector3.RIGHT, _rng.randf_range(0.7, 1.45))
			var ll := _rng.randf_range(0.12, 0.26)
			_bbox(leaf, q + lb * Vector3(0, 0, ll * 0.5), Vector3(_rng.randf_range(0.015, 0.035), 0.003, ll), lb)


## A clipped ball of leaves, gone dark: a solid dark core under a skin of leaf cards.
func _bush(at: Vector3, r: float) -> void:
	Geo.sphere(self, at, r * 0.86, Mats.std(Color(0.018, 0.024, 0.014), 0.95))
	var q := QuadMesh.new()
	q.size = Vector2(0.075, 0.05)
	var m := Mats.std(Color(0.07, 0.095, 0.045), 0.8).duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = roundi(2600.0 * r * r)
	for k in mm.instance_count:
		var n := Vector3(_rng.randfn(), _rng.randfn(), _rng.randfn()).normalized()
		var bs := Basis.looking_at(n, Vector3.UP if absf(n.y) < 0.95 else Vector3.RIGHT) * Basis.from_euler(Vector3(_rng.randf_range(-0.9, 0.9), _rng.randf_range(-0.9, 0.9), _rng.randf() * TAU))
		mm.set_instance_transform(k, Transform3D(bs, n * r * _rng.randf_range(0.84, 1.04)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	add_child(mi)
	mi.position = at


## A wooden bench on the 2F (the pictures'): slats on a black iron frame with arms; you sit facing `yaw`.
func _wood_bench(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var w := 1.8
	for sx: float in [-1.0, 1.0]:
		var x := sx * (w * 0.5 - 0.06)
		for z: float in [-0.24, 0.24]:
			_bbox(_m.black, at + bs * Vector3(x, 0.32, z), Vector3(0.06, 0.64 if z > 0.0 else 0.64, 0.06), bs)
		_bbox(_m.black, at + bs * Vector3(x, 0.4, 0), Vector3(0.05, 0.06, 0.5), bs)
		_bbox(_m.black, at + bs * Vector3(x, 0.655, 0), Vector3(0.07, 0.04, 0.6), bs)
		_member(_m.black, at + bs * Vector3(x, 0.4, -0.24), at + bs * Vector3(x, 0.92, -0.36), 0.05, 0.05, Vector3.FORWARD)
	for k in 4:
		_bbox(_m.bench_wood, at + bs * Vector3(0, 0.45, -0.19 + k * 0.135), Vector3(w, 0.04, 0.115), bs)
	for k in 3:
		_bbox(_m.bench_wood, at + bs * Vector3(0, 0.57 + k * 0.15, -0.25 - k * 0.035), Vector3(w, 0.12, 0.035), bs * Basis(Vector3.RIGHT, -0.22))
	Geo.blocker(self, at + bs * Vector3(0, 0.45, -0.04), Vector3(w, 0.9, 0.62), yaw)


## The cleaner's yellow A-board on the floor at `at`, facing `yaw`.
func _wet_sign(at: Vector3, yaw: float) -> void:
	var yel := Mats.std(Color(0.72, 0.58, 0.07), 0.55)
	for s: float in [1.0, -1.0]:
		var bs := Basis(Vector3.UP, yaw + (0.0 if s > 0.0 else PI)) * Basis(Vector3.RIGHT, -0.23)
		var c := at + Basis(Vector3.UP, yaw) * Vector3(0, 0.4, s * 0.105)
		_box(yel, c, Vector3(0.36, 0.8, 0.018)).basis = bs
		for txt: Array in [["주의\nCAUTION", 0.17, 0.2, 0.0026], ["미끄럼 주의\nWET FLOOR", -0.1, 0.17, 0.0022]]:
			var l := Geo.label(self, txt[0], c + bs * Vector3(0, txt[1], 0.0105), 0.0, 64, Color(0.07, 0.06, 0.05), txt[3], false, "print")
			l.basis = bs
			Geo.fit(l, 0.29, txt[2])
	Geo.blocker(self, at + Vector3(0, 0.4, 0), Vector3(0.4, 0.8, 0.45), yaw)


# --------------------------------------------------------------------------------------------
# outside the glass, in fog: the apron, the airliner at the gate on its jet bridge with its red beacon turning, another
# one further out, a floodlight still on, the terminal's wings either side dark
const STAND := Vector3(-2.0, APRON_Y, 24.0)     # the airliner at the gate: under its nose tip (it points at the glass)


func _apron() -> void:
	var ap := Node3D.new()
	ap.name = "Apron"
	add_child(ap)
	_box(_m.asphalt, Vector3(0, APRON_Y - 0.1, ZW + 0.5 + 250.0), Vector3(700.0, 0.2, 500.0))
	_bbox(_m.paint_y, Vector3(STAND.x, APRON_Y + 0.004, STAND.z + 30.0), Vector3(0.2, 0.008, 60.0))
	_bbox(_m.paint_w, Vector3(STAND.x, APRON_Y + 0.004, STAND.z - 1.2), Vector3(3.0, 0.008, 0.3))
	var x := -120.0
	while x < 120.0:
		_bbox(_m.paint_w, Vector3(x, APRON_Y + 0.004, ZW + 5.6), Vector3(1.2, 0.008, 0.15))
		x += 2.4
	var a := Airliner.build(ap, Transform3D(Basis(), STAND), null, false)
	_nav_lights(a.root)
	var b := Airliner.build(ap, Transform3D(Basis(Vector3.UP, PI / 2 + 0.2), Vector3(-70.0, APRON_Y, 78.0)), null, false)
	_nav_lights(b.root)
	# the terminal's wings either side of the hall, dark
	for s: float in [-1.0, 1.0]:
		var x0 := X1 + WALL_T if s > 0.0 else -160.0
		var x1 := 160.0 if s > 0.0 else X0 - WALL_T
		_box(_m.mullion, Vector3((x0 + x1) * 0.5, (APRON_Y + 12.0) * 0.5, ZW + 1.0), Vector3(x1 - x0, 12.0 - APRON_Y, 2.0))
	_jet_bridge(Vector2(GATE_X, ZW + 4.6), Vector3(STAND.x - 2.86, APRON_Y + Airliner.FLOOR_Y, STAND.z + Airliner.DOORS[0]))
	_tug(STAND + Vector3(0, 0, -3.4), 0.0)
	_gpu(STAND + Vector3(2.6, 0, 3.8))
	_mast(Vector3(-34.0, APRON_Y, 46.0), [STAND + Vector3(4.0, 0, 14.0)], true)
	_mast(Vector3(34.0, APRON_Y, 52.0), [], false)


## A red beacon on top of an airliner (`root` = its frame) and its wingtips' red and green.
func _nav_lights(root: Node3D) -> void:
	var top := root.global_transform * Vector3(0, Airliner.AXIS_Y + Airliner.R + 0.15, 24.0)
	var m: StandardMaterial3D = (_m.red_light as StandardMaterial3D).duplicate()
	var s := Geo.sphere(self, to_local(top), 0.14, m)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := Geo.omni(self, to_local(top) + Vector3(0, 0.3, 0), Color(1.0, 0.08, 0.05), 0.0, 22.0)
	l.light_volumetric_fog_energy = 3.0
	l.light_specular = 0.3
	_beacons.append({"light": l, "mat": m, "phase": _rng.randf() * 1.6})
	var wt := Airliner.WING_LE + Airliner.WING_SPAN * tan(deg_to_rad(Airliner.WING_SWEEP))
	var wy := Airliner.WING_Y + Airliner.WING_SPAN * tan(deg_to_rad(Airliner.WING_DIHEDRAL))
	for side: float in [-1.0, 1.0]:
		var p := to_local(root.global_transform * Vector3(side * Airliner.WING_SPAN, wy, wt))
		Geo.sphere(self, p, 0.09, _m.red_light if side < 0.0 else _m.green_light)
		var w := Geo.omni(self, p, Color(1.0, 0.1, 0.06) if side < 0.0 else Color(0.1, 1.0, 0.4), 0.6, 7.0)
		w.light_volumetric_fog_energy = 2.0


## The jet bridge from the gate door: a fixed link from the glass at the 2F's level to a rotunda at `root` (x, z), then
## the tunnel sloping down to the cab at the airliner's door `door` (its sill); one lamp under the cab still on.
func _jet_bridge(root: Vector2, door: Vector3) -> void:
	var fy0 := F2
	var hh := 2.8
	var lz := (ZW + 0.12 + root.y) * 0.5
	var ll := root.y - ZW - 0.12
	_box(_m.bridge, Vector3(root.x, fy0 + hh * 0.5 - 0.15, lz), Vector3(2.8, hh, ll))
	for sx: float in [-1.0, 1.0]:
		_bbox(_m.bridge_glass, Vector3(root.x + sx * 1.42, fy0 + 1.3, lz), Vector3(0.03, 0.8, ll - 0.4))
	Geo.cyl(self, Vector3(root.x, (APRON_Y + fy0 - 0.15) * 0.5, root.y), 0.45, fy0 - 0.15 - APRON_Y, _m.bridge, false, 20)
	Geo.cyl(self, Vector3(root.x, fy0 + 1.25, root.y), 2.0, hh + 0.3, _m.bridge, false, 28)
	# the tunnel: one sloping box from the rotunda to the cab, its window bands and ribs on it
	var cab := Vector3(door.x - 1.6, door.y, door.z)
	var a := Vector3(root.x, fy0, root.y)
	var d := cab - a
	var ln := d.length()
	var tun := Node3D.new()
	add_child(tun)
	tun.position = (a + cab) * 0.5
	var fwd := d / ln
	var side := Vector3.UP.cross(fwd).normalized()
	tun.basis = Basis(fwd, side.cross(fwd).normalized(), side).orthonormalized()
	var tl := ln - 3.6
	_box(_m.bridge, Vector3(0.2, hh * 0.5 - 0.15, 0), Vector3(tl, hh, 2.7), 0.0, false, tun)
	for s: float in [-1.0, 1.0]:
		_box(_m.bridge_glass, Vector3(0.2, 1.3, s * 1.36), Vector3(tl - 0.6, 0.7, 0.02), 0.0, false, tun)
	var r := -tl * 0.5 + 0.5
	while r < tl * 0.5:
		_box(_m.steel_dark, Vector3(r + 0.2, hh - 0.13, 0), Vector3(0.05, 0.04, 2.73), 0.0, false, tun)
		r += 1.2
	# the cab at the door, its canopy against the fuselage, the drive leg under it
	_box(_m.bridge, Vector3(cab.x, cab.y + 1.3, cab.z), Vector3(3.0, 2.9, 3.2))
	_box(_m.fascia_dark, Vector3(door.x - 0.12, door.y + 1.1, door.z), Vector3(0.3, 2.3, 2.2))
	var leg := Vector3(cab.x - fwd.x * 2.4, 0, cab.z - fwd.z * 2.4)
	for sz: float in [-0.9, 0.9]:
		_member(_m.steel_dark, Vector3(leg.x, APRON_Y + 0.6, leg.z + sz), Vector3(leg.x, cab.y - 0.15 + 0.4, leg.z + sz), 0.26, 0.26, Vector3.FORWARD)
	_box(_m.steel_dark, Vector3(leg.x, APRON_Y + 0.5, leg.z), Vector3(1.2, 0.45, 2.4))
	var lamp := Geo.omni(self, Vector3(cab.x, cab.y - 0.5, cab.z), Color(1.0, 0.8, 0.5), 1.1, 8.0)
	lamp.light_specular = 0.2
	lamp.light_volumetric_fog_energy = 2.0


## A ground vehicle's amber beacon, dead.
func _beacon(at: Vector3) -> void:
	_box(_m.amber, at, Vector3(0.18, 0.16, 0.18))


## A floodlight mast at `at` (its foot); a spot from its head at each of `aims` (hall-local points), none if it is out.
func _mast(at: Vector3, aims: Array, shadow: bool) -> void:
	var top := 24.0
	Geo.cyl(self, at + Vector3(0, top * 0.5, 0), 0.32, top, _m.steel_dark, false, 16)
	var head := at + Vector3(0, top, 0)
	_box(_m.steel_dark, head + Vector3(0, 0.1, 0), Vector3(3.4, 0.2, 0.6))
	for r in 2:
		for c in 4:
			var p := head + Vector3(-1.2 + c * 0.8, -0.3 - r * 0.62, -0.3)
			_box(_m.steel_dark, p + Vector3(0, 0, 0.12), Vector3(0.66, 0.52, 0.26))
			_box(_m.flood if not aims.is_empty() else _m.dead, p - Vector3(0, 0, 0.012), Vector3(0.56, 0.42, 0.02))
	for t: Vector3 in aims:
		var s := Geo.spot(self, head + Vector3(0, -0.6, -0.5), to_global(t), Color(0.86, 0.92, 1.0), 26.0, 70.0, 26.0, shadow)
		s.spot_attenuation = 0.9
		s.light_volumetric_fog_energy = 2.2
		s.light_specular = 0.1


# --------------------------------------------------------------------------------------------
# light: the power is out. Emergency lights on their batteries, the exit signs, a few fittings still flickering,
# the vending machines; nothing else
func _lights() -> void:
	# the fog outside, lit by the apron's lights, is all that comes in through the glass: a soft cold fill
	for b: Vector2 in [Vector2(0.15, UNDER), Vector2(F2, HALL_H)]:
		var fl := Geo.area_light(self, Vector3((X0 + X1) * 0.5, (b.x + b.y) * 0.5, ZW + 0.7), Vector2(X1 - X0, b.y - b.x), FOG_LIGHT, 0.7 if b.x > 1.0 else 0.55, 18.0, true)
		fl.rotation = Vector3.ZERO
		fl.light_volumetric_fog_energy = 0.0
		fl.light_specular = 0.35
	# the gate lounge's downlights (2F): dead
	var x := X0 + 3.0
	while x < GALLERY_X:
		for z: float in [-9.0, -3.0, 3.0, 9.0]:
			_downlight(Vector3(x, HALL_H, z), 0.0)
		x += 6.0
	# the 1F's rounded lamps on its low black ceiling: cold, some dead, some flickering
	for p: Array in LAMPS_1F:
		_lamp(Vector3(p[0], UNDER, p[1]), 7.0 if p[2] > 0 else 0.0, p[2] == 2)
	# the galleries' small square ones
	for p: Array in PANELS_2F:
		_panel(Vector3(p[0], GAL_H, p[1]), 6.0 if p[2] > 0 else 0.0, p[2] == 2)
	# the light lines along the 2F's edges, their wash
	for q: Vector2 in [Vector2(0.2, WALK_Z + 0.7), Vector2(14.0, WALK_Z + 0.7), Vector2(WEST_X + 0.7, 0.5), Vector2(WELL_E - 0.7, -1.0),
			Vector2(3.0, WELL_S - 0.7), Vector2(12.5, WELL_S - 0.7)]:
		var o := Geo.omni(self, Vector3(q.x, F2 - 0.2, q.y), LIGHT, 0.45, 4.5)
		o.light_specular = 0.1
		o.light_volumetric_fog_energy = 0.4
	# the emergency lights
	for e: Array in [[Vector3(X1 - 0.15, 4.0, -3.4), -PI / 2], [Vector3(14.6, UNDER - 0.2, WALK_Z + 0.09), 0.0],
			[Vector3(X0 + 0.15, 3.9, 4.0), PI / 2], [Vector3(WEST_X - 0.16, 3.9, -9.6), -PI / 2],
			[Vector3(-8.0, F2 + 3.3, -ZW + 0.15), 0.0], [Vector3(X0 + 0.15, F2 + 3.3, 4.0), PI / 2],
			[Vector3(16.0, F2 + 3.1, -ZW + 0.15), 0.0], [Vector3(-15.0, 3.6, -ZW + 0.15), 0.0],
			[Vector3(-20.0, F2 + 3.3, -ZW + 0.15), 0.0],
			[Vector3(X0 + 0.15, 3.9, -4.0), PI / 2], [Vector3(X1 - 0.15, F2 + 3.1, -9.0), -PI / 2]]:
		_emergency(e[0], e[1])
	# the exit signs: over the taxi / bus exit, the stairs' doors, customs' way out, the escalators down
	_exit_sign(Vector3(BAY1_X0 + 2.5 * BAY, 4.45, -FRONT_Z + 0.04), 0.0)
	for yb: float in [0.0, F2]:
		_exit_sign(Vector3(X1 - 0.08, yb + StairCore.DOOR_H + 0.4, STAIR_Z), -PI / 2)


## A downlight in a ceiling at `at`: dead (energy 0) or still on and flickering.
func _downlight(at: Vector3, energy: float) -> void:
	var mat: Material = _m.dead
	if energy > 0.0:
		mat = (_m.fixture as StandardMaterial3D).duplicate()
	Geo.cyl(self, at + Vector3(0, -0.008, 0), 0.12, 0.016, mat, false, 24)
	Geo.cyl(self, at + Vector3(0, -0.006, 0), 0.16, 0.012, _m.frame, false, 24)
	if energy <= 0.0:
		return
	var l := SpotLight3D.new()
	l.light_color = LIGHT
	l.light_energy = energy
	l.spot_range = at.y + 3.0
	l.spot_angle = 38.0
	l.spot_attenuation = 0.85
	l.light_specular = 0.6
	l.light_volumetric_fog_energy = 1.2
	add_child(l)
	l.position = at + Vector3(0, -0.05, 0)
	l.rotation.x = -PI / 2
	_flick.append({"light": l, "base": energy, "mat": mat, "emi": 3.0, "level": 1.0, "next": 0.0})


## The 1F's lamps: [x, z, 0 dead / 1 lit / 2 flickering]; the last row is under the 2F walkway.
const LAMPS_1F := [[-22.0, -6.4, 0], [-14.8, -6.4, 1], [-7.6, -6.4, 0], [-22.0, -0.6, 1], [-14.8, -0.6, 0], [-7.6, -0.6, 1],
	[-22.0, 4.6, 0], [-14.8, 4.6, 2], [-7.6, 4.6, 1], [-22.0, 9.6, 1], [-14.8, 9.6, 1], [-7.6, 9.6, 0],
	[-0.4, -7.9, 1], [5.6, -7.9, 0], [9.6, -7.9, 1], [15.8, -7.9, 2], [22.6, -8.6, 1],
	[-0.6, 9.9, 1], [7.6, 9.9, 0], [15.8, 9.9, 1], [22.6, 9.4, 0], [22.6, 3.4, 1], [22.6, -2.6, 0]]
## The 2F galleries' square ones: [x, z, 0 / 1 / 2].
const PANELS_2F := [[0.0, -9.4, 1], [5.6, -9.4, 1], [11.2, -9.4, 0], [16.8, -9.4, 1], [22.4, -9.4, 1],
	[-5.4, -9.4, 0], [-5.4, -3.2, 1], [-5.4, 3.4, 0], [-5.4, 9.6, 1], [1.2, 9.9, 0], [7.6, 9.9, 1], [14.0, 9.9, 0], [20.4, 9.9, 2],
	[22.4, 4.6, 0], [22.4, -1.6, 1]]


## The pool a lit ceiling lamp throws: a wide soft spot straight down.
func _pool(at: Vector3, energy: float, angle: float) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = LIGHT
	l.light_energy = energy
	l.spot_range = (at.y if at.y < F2 else at.y - F2) + 2.5
	l.spot_angle = angle
	l.spot_attenuation = 0.9
	l.spot_angle_attenuation = 1.4
	l.light_specular = 0.5
	l.light_volumetric_fog_energy = 1.1
	add_child(l)
	l.position = at + Vector3(0, -0.12, 0)
	l.rotation.x = -PI / 2
	# what the floor throws back: the columns' faces, the ceiling round the lamp
	var o := Geo.omni(self, at + Vector3(0, -1.6, 0), LIGHT, 0.75 if at.y < F2 else 0.6, 7.5 if at.y < F2 else 6.0)
	o.light_specular = 0.0
	o.light_volumetric_fog_energy = 0.9
	l.set_meta("bounce", o)
	return l


## A long rounded lamp on the low black ceiling at `at` (the picture's): a white casing, its diffuser lit or dead.
func _lamp(at: Vector3, energy: float, flicker := false) -> void:
	var mat: Material = _m.dead if energy <= 0.0 else ((_m.fixture as StandardMaterial3D).duplicate() if flicker else _m.fixture)
	var c := Vector2(at.x, at.z)
	_prism(_stadium(c, 0.72, 0.3, 8), at.y - 0.09, at.y, null, _m.frame, _m.frame)
	_prism(_stadium(c, 0.66, 0.24, 8), at.y - 0.11, at.y - 0.085, null, mat, mat)
	if energy <= 0.0:
		return
	var l := _pool(at, energy, 68.0)
	if flicker:
		_flick.append({"light": l, "base": energy, "mat": mat, "emi": 3.0, "level": 1.0, "next": 0.0})


## A square panel in the high ceiling at `at`: lit, flickering or dead.
func _panel(at: Vector3, energy: float, flicker := false) -> void:
	var mat: Material = _m.dead if energy <= 0.0 else ((_m.fixture as StandardMaterial3D).duplicate() if flicker else _m.fixture)
	_box(_m.frame, at + Vector3(0, -0.012, 0), Vector3(0.94, 0.024, 0.94))
	_box(mat, at + Vector3(0, -0.02, 0), Vector3(0.86, 0.024, 0.86))
	if energy <= 0.0:
		return
	var l := _pool(at, energy, 52.0)
	if flicker:
		_flick.append({"light": l, "base": energy, "mat": mat, "emi": 3.0, "level": 1.0, "next": 0.0})


## An emergency light on a wall at `at`, facing `yaw` (0 = +Z): a white box with two lamp heads, its pool of light.
func _emergency(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_box(_m.blank, at + bs * Vector3(0, 0, 0.06), Vector3(0.34, 0.16, 0.12), yaw)
	for sx: float in [-1.0, 1.0]:
		var h := at + bs * Vector3(sx * 0.12, -0.12, 0.13)
		_bbox(_m.blank, h, Vector3(0.1, 0.08, 0.1), bs * Basis(Vector3.RIGHT, 0.6))
		_bbox(_m.emergency, h + bs * Vector3(0, -0.03, 0.04), Vector3(0.07, 0.02, 0.06), bs * Basis(Vector3.RIGHT, 0.6))
	_bbox(Mats.emissive(Color(0.2, 1.0, 0.3), 3.0), at + bs * Vector3(0.12, 0.04, 0.121), Vector3(0.015, 0.015, 0.004), bs)
	var aim := at + bs * Vector3(0, 0, 6.5)
	aim.y = F2 if at.y > F2 + 0.5 else 0.0
	var s := Geo.spot(self, at + bs * Vector3(0, -0.15, 0.25), to_global(aim), EMERGENCY, 3.2, 14.0, 56.0, false)
	s.light_volumetric_fog_energy = 1.6
	s.spot_attenuation = 1.1


## A lit green exit sign (비상구) at `at`, facing `yaw`, its faint glow round it.
func _exit_sign(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_box(_m.fascia_dark, at, Vector3(0.62, 0.26, 0.08), yaw)
	_box(_m.exit_green, at + bs * Vector3(0, 0, 0.041), Vector3(0.58, 0.22, 0.004), yaw)
	var l := Geo.label(self, "비상구  EXIT", at + bs * Vector3(0, 0, 0.045), yaw, 64, Color(0.92, 1.0, 0.94), 0.003, false, "sign")
	Geo.fit(l, 0.5, 0.16)
	var g := Geo.omni(self, at + bs * Vector3(0, -0.1, 0.4), Color(0.2, 1.0, 0.45), 0.22, 4.0)
	g.light_specular = 0.1
	g.light_volumetric_fog_energy = 1.5


## Fog: lying on both floors inside, thick outside the glass.
func _fog() -> void:
	for r: Array in [[Rect2(X0, -ZW, X1 - X0, 2.0 * ZW), 0.0, 0.16], [Rect2(X0, -ZW, WEST_X - X0, 2.0 * ZW), F2, 0.11],
			[Rect2(WEST_X, -ZW, X1 - WEST_X, WALK_Z + ZW), F2, 0.11], [Rect2(WEST_X, WELL_S, X1 - WEST_X, ZW - WELL_S), F2, 0.08],
			[Rect2(WELL_E, WALK_Z, X1 - WELL_E, WELL_S - WALK_Z), F2, 0.08]]:
		var rect: Rect2 = r[0]
		var fv := FogVolume.new()
		fv.size = Vector3(rect.size.x, 2.6, rect.size.y)
		fv.position = Vector3(rect.get_center().x, r[1], rect.get_center().y)
		var fm := FogMaterial.new()
		fm.density = r[2]
		fm.albedo = Color(0.62, 0.65, 0.66)
		fm.emission = Color(0.005, 0.0055, 0.006)
		fm.height_falloff = 1.6
		fm.edge_fade = 0.2
		fv.material = fm
		add_child(fv)
	var out := FogVolume.new()
	out.size = Vector3(400.0, 70.0, 300.0)
	out.position = Vector3(0, 30.0, ZW + 0.3 + 150.0)
	var om := FogMaterial.new()
	om.density = 0.09
	om.albedo = Color(0.6, 0.62, 0.64)
	om.emission = Color(0.26, 0.29, 0.33)
	om.edge_fade = 0.05
	out.material = om
	add_child(out)


## A reflection probe over the lobby so the polished floor shows the few lights.
func _probe() -> void:
	var p := ReflectionProbe.new()
	p.box_projection = true
	p.interior = true
	p.size = Vector3(X1 - WEST_X + 0.6, HALL_H + 0.4, 2.0 * ZW + 0.6)
	p.update_mode = ReflectionProbe.UPDATE_ONCE
	p.intensity = 0.8
	add_child(p)
	p.position = Vector3((WEST_X + X1) * 0.5, HALL_H * 0.5 + 0.1, 0)


# --------------------------------------------------------------------------------------------
# the air: the hall's reverb, the wind at the glass, the building's empty tone; no lights humming
func _air() -> void:
	Lift._reverb(self, Vector3((X0 + X1) * 0.5, HALL_H * 0.5, 0), Vector3(X1 - X0, HALL_H, 2.0 * ZW), "RevHall", 0.9)
	for p: Vector3 in [Vector3(-12.0, 3.0, ZW - 0.5), Vector3(14.0, 3.0, ZW - 0.5), Vector3(-12.0, F2 + 3.0, ZW - 0.5)]:
		var h := Snd.make_loop("amb_night_loop", self, -22.0, 6.0, 26.0)
		h.position = p
		h.play()
	for p: Vector3 in [Vector3(10.0, 4.0, 0.0), Vector3(-14.0, 2.5, 0.0), Vector3(-12.0, F2 + 2.5, 2.0)]:
		var h := Snd.make_loop("amb_gates_loop", self, -26.0, 8.0, 30.0)
		h.position = p
		h.play()
	for p: Vector3 in [Vector3(21.2, 1.2, ZW - 0.6)]:
		var h := Snd.make_loop("machine_hum_loop", self, -30.0, 2.0, 9.0)
		h.position = p
		h.play()


# --------------------------------------------------------------------------------------------
# helpers
func _frosted() -> StandardMaterial3D:
	var g := StandardMaterial3D.new()
	g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.albedo_color = Color(0.72, 0.8, 0.76, 0.88)
	g.roughness = 0.35
	g.emission_enabled = true
	g.emission = Color(0.62, 0.74, 0.66)
	g.emission_energy_multiplier = 0.04
	g.cull_mode = BaseMaterial3D.CULL_DISABLED
	return g


func _bag_mats() -> void:
	for c: Color in [Color(0.06, 0.06, 0.065), Color(0.16, 0.2, 0.3), Color(0.38, 0.08, 0.07), Color(0.42, 0.42, 0.4),
			Color(0.2, 0.26, 0.2), Color(0.5, 0.36, 0.2), Color(0.1, 0.1, 0.12)]:
		_bags.append(Mats.std(c, 0.45, 0.1))


## A box (Geo.box) `size` at `pos`, turned by `rot_y`; `collide` makes it solid.
func _box(mat: Material, pos: Vector3, size: Vector3, rot_y := 0.0, collide := false, parent: Node = null) -> MeshInstance3D:
	return Geo.box(self if parent == null else parent, pos, size, mat, collide, rot_y)


## A unit box batched into one mesh per material (many small parts): `xf` scales it to its size.
func _bbox(mat: Material, pos: Vector3, size: Vector3, bs := Basis()) -> void:
	if not _batch.has(mat):
		_batch[mat] = []
	(_batch[mat] as Array).append(Transform3D(bs.orthonormalized() * Basis.from_scale(size), pos))


func _flush() -> void:
	for mat: Material in _batch:
		Geo.merge_boxes(self, mat, _batch[mat])
	_batch.clear()


## A box lying along the 2D segment a -> b (x, z) at height `y` (its middle), `w` wide across, `h` tall, `ext` longer
## at each end.
func _seg(mat: Material, a: Vector2, b: Vector2, y: float, w: float, h: float, ext := 0.0, collide := false, batch := false) -> void:
	var d := b - a
	var ln := d.length()
	if ln < 0.01:
		return
	var c := (a + b) * 0.5
	var ry := atan2(-d.y, d.x)
	if batch:
		_bbox(mat, Vector3(c.x, y, c.y), Vector3(ln + ext * 2.0, h, w), Basis(Vector3.UP, ry))
	else:
		_box(mat, Vector3(c.x, y, c.y), Vector3(ln + ext * 2.0, h, w), ry, collide)


## A beam between two points: `w` wide, `h` deep, its depth along `up` (made square to the beam).
func _member(mat: Material, a: Vector3, b: Vector3, w: float, h: float, up := Vector3.UP, batch := true) -> void:
	var x := (b - a)
	var ln := x.length()
	if ln < 0.01:
		return
	x /= ln
	var y := (up - x * up.dot(x)).normalized()
	var z := x.cross(y)
	var bs := Basis(x, y, z)
	if batch:
		_bbox(mat, (a + b) * 0.5, Vector3(ln, h, w), bs)
	else:
		var mi := MeshInstance3D.new()
		mi.mesh = Geo.box_mesh(Vector3(ln, h, w))
		mi.material_override = mat
		add_child(mi)
		mi.transform = Transform3D(bs, (a + b) * 0.5)


## Adds triangle a b c facing `n` (wound as the engine's front faces).
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	if signf((b - a).cross(c - a).dot(n)) != BevelBox._wind:
		var t := b
		b = c
		c = t
	st.set_normal(n)
	st.set_uv(Vector2(a.x + a.y, a.z))
	st.add_vertex(a)
	st.set_uv(Vector2(b.x + b.y, b.z))
	st.add_vertex(b)
	st.set_uv(Vector2(c.x + c.y, c.z))
	st.add_vertex(c)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	_tri(st, a, b, c, n)
	_tri(st, a, c, d, n)


## A solid prism over the 2D polygon `poly` (x, z) from y0 to y1: its top, bottom and sides in their own materials
## (null leaves that face out); `collide` gives it a trimesh body.
func _prism(poly: PackedVector2Array, y0: float, y1: float, top: Material, bottom: Material, side: Material,
		collide := false, parent: Node = null) -> MeshInstance3D:
	var tris := Geometry2D.triangulate_polygon(poly)
	var area := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		area += a.x * b.y - b.x * a.y
	var sg := 1.0 if area > 0.0 else -1.0
	var mesh := ArrayMesh.new()
	var mats: Array[Material] = []
	for k in 3:
		var mat: Material = [top, bottom, side][k]
		if mat == null:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		if k < 2:
			var y := y1 if k == 0 else y0
			var n := Vector3.UP if k == 0 else Vector3.DOWN
			for t in range(0, tris.size(), 3):
				var p0 := poly[tris[t]]
				var p1 := poly[tris[t + 1]]
				var p2 := poly[tris[t + 2]]
				_tri(st, Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(p2.x, y, p2.y), n)
		else:
			for i in poly.size():
				var a := poly[i]
				var b := poly[(i + 1) % poly.size()]
				var d := (b - a).normalized()
				# outward: for a polygon wound counter-clockwise in (x, z) as (x, y), (d.y, -d.x)
				var o := Vector2(d.y, -d.x) * sg
				_quad(st, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(o.x, 0, o.y))
		st.commit(mesh)
		mats.append(mat)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	for i in mats.size():
		mi.set_surface_override_material(i, mats[i])
	(self if parent == null else parent).add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		body.collision_layer = Geo.LAYER_WORLD
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		cs.shape = mesh.create_trimesh_shape()
		body.add_child(cs)
		mi.add_child(body)
	return mi


## A regular polygon of `n` sides, radius `r` (to its corners), turned by `rot`.
static func _ngon(c: Vector2, r: float, n: int, rot := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := rot + TAU * float(i) / float(n)
		p.append(c + Vector2(cos(a), sin(a)) * r)
	return p


## Text on a plate sized to it: `at` the plate's face middle, `yaw` turns the face (0 = facing +Z), the plate `depth`
## deep behind it. `both` prints the back too. Returns the plate's size.
func _plate(text: String, at: Vector3, yaw: float, px: float, plate: Material, ink: Color, style := "print",
		both := false, depth := 0.04, min_w := 0.0) -> Vector2:
	var bs := Basis(Vector3.UP, yaw)
	var n := bs * Vector3(0, 0, 1)
	var l := Geo.label(self, text, at + n * 0.0015, yaw, 64, ink, px, false, style)
	var sz := l.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 64) * px
	var w := maxf(sz.x + maxf(0.16, sz.y * 1.4), min_w)
	var ht := sz.y * 1.7 + 0.05
	var mg := Geo.label_margin(w, ht)
	Geo.fit(l, w - mg * 2.0 - 0.004, ht - mg * 2.0 - 0.004)
	_box(plate, at - n * depth * 0.5, Vector3(w, ht, depth), yaw)
	if both:
		Geo.fit(Geo.label(self, text, at - n * (depth + 0.0015), yaw + PI, 64, ink, px, false, style), w - mg * 2.0 - 0.004, ht - mg * 2.0 - 0.004)
	return Vector2(w, ht)


## A lit sign fascia `w` x `h` with `text` on its face (at its face middle `at`, facing `yaw`): lit or dark.
## A shop's sign fascia over its front (`at` = the middle of its face, facing `yaw`): a plain plaster band (the photos'
## fascias are mostly bare). With `text`: a dark sign band across it, the name in pale letters; else with `lit`: the
## blank white panel of a sign taken down.
func _fascia(at: Vector3, yaw: float, w: float, h: float, text: String, lit := true, depth := 0.4) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var n := bs * Vector3(0, 0, 1)
	_box(_m.fascia, at - n * depth * 0.5, Vector3(w, h, depth), yaw)
	if text != "":
		var bw := minf(w - 0.8, 4.6)
		var bh := minf(h * 0.66, 0.66)
		_box(_m.fascia_dark, at + n * 0.02, Vector3(bw, bh, 0.04), yaw)
		var l := Geo.label(self, text, at + n * 0.0415, yaw, 64, Color(0.86, 0.88, 0.84), 0.012, false, "print")
		var mg := Geo.label_margin(bw, bh)
		Geo.fit(l, bw - mg * 2.0 - 0.01, bh - mg * 2.0 - 0.01)
	elif lit:
		var pw := minf(w * 0.55, 3.8)
		_box(_m.blank, at + n * 0.03, Vector3(pw, h * 0.62, 0.06), yaw)


## A rolled-down steel shutter `w` x `h` standing at `foot` (its middle on the floor), facing `yaw`: slats, guide
## channels, the bottom bar with its lock; `dark`: an older, darker one.
func _shutter(foot: Vector3, yaw: float, w: float, h: float, dark := false) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_box(_m.shutter if not dark else _m.shutter_dark, foot + Vector3(0, h * 0.5, 0), Vector3(w, h, 0.04), yaw, true)
	for sx: float in [-1.0, 1.0]:
		_bbox(_m.steel_dark, foot + bs * Vector3(sx * (w * 0.5 - 0.02), h * 0.5, 0), Vector3(0.06, h, 0.09), bs)
	_bbox(_m.steel_dark, foot + bs * Vector3(0, 0.04, 0.0), Vector3(w - 0.08, 0.08, 0.07), bs)
	_bbox(_m.frame, foot + bs * Vector3(0, 0.07, 0.04), Vector3(0.12, 0.08, 0.03), bs)
	_bbox(_m.steel_dark, foot + bs * Vector3(0, h - 0.06, 0.02), Vector3(w, 0.12, 0.08), bs)


## A shut glass shop front between the piers: a dark frame, five bays of glass, a pair of glass doors in the middle.
func _glass_front(cx: float, yb: float, s: float, w: float, open_door: bool) -> void:
	var zf := s * FRONT_Z
	var bs := Basis()
	var h := FRONT_H
	for i in 6:
		var x := cx - w * 0.5 + w * i / 5.0
		_bbox(_m.frame, Vector3(x, yb + h * 0.5, zf), Vector3(0.07, h, 0.12), bs)
	_bbox(_m.frame, Vector3(cx, yb + 0.06, zf), Vector3(w, 0.12, 0.12), bs)
	_bbox(_m.frame, Vector3(cx, yb + h - 0.05, zf), Vector3(w, 0.1, 0.12), bs)
	_bbox(_m.frame, Vector3(cx, yb + 2.45, zf), Vector3(w, 0.06, 0.1), bs)
	for i in 5:
		var x := cx - w * 0.5 + w * (i + 0.5) / 5.0
		var pw := w / 5.0 - 0.07
		_box(_m.glass, Vector3(x, yb + (0.12 + 2.42) * 0.5, zf), Vector3(pw, 2.3, 0.012))
		_box(_m.glass, Vector3(x, yb + (2.48 + h - 0.1) * 0.5, zf), Vector3(pw, h - 0.1 - 2.48, 0.012))
		if i == 2:
			# the doors: two leaves meeting in the middle, pull bars
			for sx: float in [-1.0, 1.0]:
				_bbox(_m.steel, Vector3(x + sx * 0.12, yb + 1.05, zf - s * 0.03), Vector3(0.025, 0.7, 0.025), bs)
				_bbox(_m.steel, Vector3(x + sx * 0.12, yb + 1.05, zf + s * 0.03), Vector3(0.025, 0.7, 0.025), bs)
			_bbox(_m.frame, Vector3(x, yb + 1.2, zf), Vector3(0.025, 2.3, 0.05), bs)
	Geo.blocker(self, Vector3(cx, yb + h * 0.5, zf), Vector3(w, h, 0.12))


## An empty shop behind a front: its ceiling of tiles, a dark threshold, what was left in it (an empty shelf unit, a
## counter, cartons, a stepladder), a dim lamp left on in some.
func _shop_room(xa: float, xb: float, s: float, yb: float) -> void:
	var zf := s * FRONT_Z
	var zb := s * ZW
	var cz := (zf + zb) * 0.5
	var d := absf(zb - zf)
	# (the ceiling starts inside the bulkhead over the front: its edge flush with the bulkhead's face would flicker)
	_box(_m.tiles, Vector3((xa + xb) * 0.5, yb + SHOP_CEIL + 0.025, s * (FRONT_Z + 0.1 + ZW) * 0.5), Vector3(xb - xa - 0.2, 0.05, d - 0.1))
	var r := _rng.randi() % 4
	var cx := (xa + xb) * 0.5
	if r == 0 or r == 2:
		_shelf_unit(Vector3(cx - 1.2, yb, zb - s * 0.45), 0.0 if s < 0.0 else PI, 2.4)
	if r == 1 or r == 2:
		_box(_m.desk, Vector3(cx + 1.5, yb + 0.5, cz + s * 1.6), Vector3(2.2, 1.0, 0.6), 0.0, true)
		_box(_m.desk_top, Vector3(cx + 1.5, yb + 1.015, cz + s * 1.6), Vector3(2.26, 0.03, 0.66))
	for i in 2 + _rng.randi() % 3:
		var sz := Vector3(_rng.randf_range(0.35, 0.6), _rng.randf_range(0.25, 0.45), _rng.randf_range(0.3, 0.5))
		var p := Vector3(cx + _rng.randf_range(-3.0, 3.0), yb + sz.y * 0.5, zb - s * _rng.randf_range(0.6, 3.5))
		_bbox(_m.wood, p, sz, Basis(Vector3.UP, _rng.randf() * TAU))
	if r == 3:
		var at := Vector3(cx + _rng.randf_range(-2.0, 2.0), yb, cz)
		var bs := Basis(Vector3.UP, _rng.randf() * TAU)
		for sx: float in [-1.0, 1.0]:
			_member(_m.steel, at + bs * Vector3(sx * 0.22, 0, -0.35), at + bs * Vector3(sx * 0.2, 1.6, 0), 0.04, 0.025)
			_member(_m.steel, at + bs * Vector3(sx * 0.22, 0, 0.35), at + bs * Vector3(sx * 0.2, 1.6, 0), 0.04, 0.025)
		for j in 4:
			var y := 0.35 + j * 0.38
			var zz := -0.35 * (1.0 - y / 1.6)
			_bbox(_m.steel, at + bs * Vector3(0, y, zz), Vector3(0.44, 0.025, 0.1), bs)
	if (int(cx) + int(yb)) % 5 == 0:
		var l := Geo.omni(self, Vector3(cx, yb + SHOP_CEIL - 0.3, cz), LIGHT, 0.6, 5.0)
		l.light_specular = 0.2


## An empty steel shelf unit `ln` long against a wall: uprights, five shelves, a back panel.
func _shelf_unit(at: Vector3, yaw: float, ln: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_bbox(_m.steel_dark, at + bs * Vector3(sx * (ln * 0.5 - 0.02), 1.0, sz * 0.2), Vector3(0.035, 2.0, 0.035), bs)
	for j in 5:
		_bbox(_m.steel, at + bs * Vector3(0, 0.12 + j * 0.44, 0), Vector3(ln, 0.025, 0.42), bs)
	_bbox(_m.steel_dark, at + bs * Vector3(0, 1.0, -0.2), Vector3(ln, 2.0, 0.01), bs)
	Geo.blocker(self, at + Vector3(0, 1.0, 0), Vector3(ln, 2.0, 0.44), yaw)


## The taxi / bus exit: a short vestibule behind its glass front, the outer glass doors in the north wall shut on the
## black night outside.
func _exit_vestibule(xa: float, xb: float, s: float) -> void:
	var cx := (xa + xb) * 0.5
	var zb := s * ZW
	_box(_m.tiles, Vector3(cx, SHOP_CEIL + 0.025, s * (FRONT_Z + 0.1 + ZW) * 0.5), Vector3(BAY - 0.2, 0.05, ZW - FRONT_Z - 0.1))
	_box(_m.rubber, Vector3(cx, 0.006, s * (FRONT_Z + ZW) * 0.5), Vector3(4.6, 0.012, ZW - FRONT_Z - 0.4))
	# the outer doors: four glass leaves in a frame, the dark beyond
	var bs := Basis()
	for i in 5:
		_bbox(_m.frame, Vector3(cx - 2.0 + i, 1.4, zb - s * 0.02), Vector3(0.06, 2.8, 0.1), bs)
	_bbox(_m.frame, Vector3(cx, 2.76, zb - s * 0.02), Vector3(4.06, 0.08, 0.12), bs)
	for i in 4:
		_box(_m.glass, Vector3(cx - 1.5 + i, 1.38, zb - s * 0.02), Vector3(0.94, 2.72, 0.012))
	_box(_m.void, Vector3(cx, 1.5, zb + s * 1.2), Vector3(5.0, 3.2, 2.0))
	Geo.blocker(self, Vector3(cx, 1.4, zb - s * 0.02), Vector3(4.0, 2.8, 0.1))
	_plate("택시 · 버스 승강장\nTaxi · Bus", Vector3(cx, 3.25, zb - s * 0.17), PI if s > 0.0 else 0.0, 0.006, _m.fascia_dark, Color(0.86, 0.9, 0.86), "print", false, 0.04)


## A two-sided sign hung on two rods from the ceiling at `top`.
func _hang(text: String, at: Vector3, yaw: float, top: float, plate: Material = null, px := 0.0045) -> void:
	var sz := _plate(text, at, yaw, px, _m.fascia_dark if plate == null else plate, Color(0.9, 0.93, 0.9), "print", true, 0.08)
	var bs := Basis(Vector3.UP, yaw)
	for sx: float in [-1.0, 1.0]:
		var p := at + bs * Vector3(sx * (sz.x * 0.5 - 0.15), sz.y * 0.5, -0.04)
		_member(_m.steel_dark, p, Vector3(p.x, top, p.z), 0.012, 0.012, Vector3.FORWARD)


## The points round a stadium (two half circles joined by straights) along x, centred on `c`, `hl` its half length,
## `r` the ends' radius; counter-clockwise in (x, z).
static func _stadium(c: Vector2, hl: float, r: float, seg := 14) -> PackedVector2Array:
	var p := PackedVector2Array()
	var e := hl - r
	for i in seg + 1:
		var a := -PI / 2 + PI * i / seg
		p.append(Vector2(c.x + e + cos(a) * r, c.y + sin(a) * r))
	for i in seg + 1:
		var a := PI / 2 + PI * i / seg
		p.append(Vector2(c.x - e + cos(a) * r, c.y + sin(a) * r))
	return p


## A ring between two stadiums (radii r0 < r1) from y0 to y1: its top, its outer face and its inner face.
func _stadium_ring(c: Vector2, hl: float, r0: float, r1: float, y0: float, y1: float, mat: Material, inner := true) -> void:
	var a := _stadium(c, hl - (r1 - r0), r0)
	var b := _stadium(c, hl, r1)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := a.size()
	for i in n:
		var j := (i + 1) % n
		_quad(st, Vector3(a[i].x, y1, a[i].y), Vector3(a[j].x, y1, a[j].y), Vector3(b[j].x, y1, b[j].y), Vector3(b[i].x, y1, b[i].y), Vector3.UP)
		var mo := (b[i] + b[j]) * 0.5
		var no := _out_of(c, hl, r1, mo)
		_quad(st, Vector3(b[i].x, y0, b[i].y), Vector3(b[j].x, y0, b[j].y), Vector3(b[j].x, y1, b[j].y), Vector3(b[i].x, y1, b[i].y), no)
		if inner:
			var mi := (a[i] + a[j]) * 0.5
			var ni := -_out_of(c, hl - (r1 - r0), r0, mi)
			_quad(st, Vector3(a[i].x, y0, a[i].y), Vector3(a[j].x, y0, a[j].y), Vector3(a[j].x, y1, a[j].y), Vector3(a[i].x, y1, a[i].y), ni)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = mat
	add_child(m)


## The outward normal of a stadium at (near) its edge point `p`.
static func _out_of(c: Vector2, hl: float, r: float, p: Vector2) -> Vector3:
	var e := hl - r
	var q := Vector2(clampf(p.x, c.x - e, c.x + e), c.y)
	var d := (p - q).normalized()
	return Vector3(d.x, 0, d.y)


## A carousel: a stainless skirt over a black toe kick, the flat rubber plates going round it, a guard rim, the raised
## island in the middle; its feed belt runs in from the west wall through a rubber-curtained hole.
func _carousel(c: Vector2, idx: int) -> void:
	var hl := CAROUSEL_HL
	var r := CAROUSEL_R
	_stadium_ring(c, hl - 0.06, r - 0.3, r - 0.06, 0.0, 0.1, _m.black, false)
	_stadium_ring(c, hl, r - 0.3, r, 0.1, 0.38, _m.steel, false)
	_stadium_ring(c, hl - 0.04, 1.0, r - 0.04, 0.34, 0.4, _m.rubber, false)
	_stadium_ring(c, hl + 0.04, r - 0.08, r + 0.04, 0.38, 0.46, _m.steel)
	_prism(_stadium(c, hl - (r - 1.0), 1.0), 0.34, 0.6, _m.steel_dark, null, _m.steel)
	_prism(_stadium(c, hl - (r - 1.04), 1.04), 0.6, 0.63, _m.steel, null, _m.steel)
	# plate joints across the belt
	var e := hl - r
	var x := c.x - e
	while x <= c.x + e:
		for s: float in [-1.0, 1.0]:
			_bbox(_m.black, Vector3(x, 0.401, c.y + s * (1.0 + r - 0.04) * 0.5), Vector3(0.012, 0.004, r - 1.06))
		x += 0.42
	# solid to walk into (it is convex)
	var body := StaticBody3D.new()
	body.collision_layer = Geo.LAYER_WORLD
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for p: Vector2 in _stadium(c, hl + 0.04, r + 0.04, 8):
		pts.append(Vector3(p.x, 0.0, p.y))
		pts.append(Vector3(p.x, 0.75, p.y))
	shape.points = pts
	cs.shape = shape
	body.add_child(cs)
	add_child(body)
	# the feed: a straight belt from the wall's hole onto the carousel's west end
	var x0 := X0 + 0.02
	var x1 := c.x - hl + 0.3
	var mx := (x0 + x1) * 0.5
	var ln := x1 - x0
	for s: float in [-1.0, 1.0]:
		_box(_m.steel, Vector3(mx, 0.3, c.y + s * 0.5), Vector3(ln, 0.6, 0.06))
		_bbox(_m.steel, Vector3(mx, 0.62, c.y + s * 0.5), Vector3(ln, 0.04, 0.12))
	_box(_m.rubber, Vector3(mx, 0.5, c.y), Vector3(ln, 0.04, 0.94))
	_box(_m.black, Vector3(mx, 0.24, c.y), Vector3(ln, 0.48, 0.9))
	Geo.blocker(self, Vector3(mx, 0.5, c.y), Vector3(ln, 1.0, 1.1))
	for j in 8:
		var z := c.y - 0.66 + j * 0.19
		_bbox(_m.rubber, Vector3(X0 + 0.05, 0.3 + 0.5, z), Vector3(0.012, 0.98, 0.18), Basis(Vector3.UP, 0.04 * (j - 4)))
	_box(_m.void, Vector3(X0 - 1.2, 0.8, c.y), Vector3(2.0, 1.4, 1.8))
	_bbox(_m.steel_dark, Vector3(X0 + 0.03, 1.36, c.y), Vector3(0.06, 0.12, 1.7))
	if idx == 1:
		_hang("수하물 수취대\nBaggage Belts", Vector3(c.x - 3.0, 3.6, c.y + 2.8), 0.0, CLAIM_H)


## A luggage trolley at `at` (its middle on the floor), facing `yaw`.
func _cart(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_bbox(_m.black, at + bs * Vector3(sx * 0.4, 0.06, sz * 0.22), Vector3(0.12, 0.12, 0.05), bs)
		_member(_m.steel, at + bs * Vector3(-0.42, 0.16, sx * 0.24), at + bs * Vector3(0.42, 0.16, sx * 0.24), 0.03, 0.03)
		_member(_m.steel, at + bs * Vector3(-0.42, 0.16, sx * 0.24), at + bs * Vector3(-0.5, 1.05, sx * 0.24), 0.03, 0.03)
		_member(_m.steel, at + bs * Vector3(0.42, 0.16, sx * 0.24), at + bs * Vector3(0.36, 0.36, sx * 0.22), 0.025, 0.025)
	_bbox(_m.steel_dark, at + bs * Vector3(0.0, 0.18, 0.0), Vector3(0.82, 0.02, 0.48), bs)
	_member(_m.black, at + bs * Vector3(-0.52, 1.06, -0.28), at + bs * Vector3(-0.52, 1.06, 0.28), 0.04, 0.04)
	_bbox(_m.steel, at + bs * Vector3(-0.46, 0.75, 0.0), Vector3(0.02, 0.5, 0.46), bs)
	Geo.blocker(self, at + Vector3(0, 0.5, 0), Vector3(0.9, 1.0, 0.55), yaw)


## A suitcase at `at` (on what it lies on): standing on its wheels, or lying on its back.
func _bag(at: Vector3, yaw: float, lying := false) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var mat: Material = _bags[_rng.randi() % _bags.size()]
	var s := Vector3(_rng.randf_range(0.38, 0.5), _rng.randf_range(0.55, 0.75), _rng.randf_range(0.22, 0.28))
	if lying:
		bs = bs * Basis(Vector3.RIGHT, -PI / 2)
		at += Vector3(0, s.z * 0.5, 0)
	else:
		at += Vector3(0, s.y * 0.5 + 0.05, 0)
	_bbox(mat, at, s, bs)
	_bbox(mat, at, Vector3(s.x + 0.01, s.y - 0.04, s.z - 0.03), bs)
	_bbox(_m.black, at, Vector3(s.x + 0.014, s.y - 0.02, 0.012), bs)
	_bbox(_m.black, at + bs * Vector3(0, s.y * 0.5 + 0.02, 0), Vector3(0.16, 0.03, 0.035), bs)
	for sx: float in [-1.0, 1.0]:
		_bbox(_m.black, at + bs * Vector3(sx * (s.x * 0.5 - 0.05), -s.y * 0.5 - 0.025, s.z * 0.3), Vector3(0.045, 0.05, 0.045), bs)
		_bbox(_m.black, at + bs * Vector3(sx * (s.x * 0.5 - 0.05), -s.y * 0.5 - 0.025, -s.z * 0.3), Vector3(0.045, 0.05, 0.045), bs)
	if not lying:
		Geo.blocker(self, at, s + Vector3(0.02, 0.1, 0.02), yaw)


## An immigration booth: a closed cabin, glass on both lanes' sides over its counters, its number lit on the roof.
func _booth(at: Vector3, num: int) -> void:
	var w := 1.25          # along z
	var ln := 1.7          # along x
	_box(_m.desk, at + Vector3(0, 0.52, 0), Vector3(ln, 1.04, w), 0.0, true)
	_box(_m.desk_top, at + Vector3(0, 1.055, 0), Vector3(ln + 0.06, 0.03, w + 0.12))
	for sz: float in [-1.0, 1.0]:
		_box(_m.glass, at + Vector3(0, 1.6, sz * (w * 0.5 - 0.02)), Vector3(ln - 0.1, 1.05, 0.012))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_bbox(_m.frame, at + Vector3(sx * (ln * 0.5 - 0.03), 1.6, sz * (w * 0.5 - 0.03)), Vector3(0.05, 1.1, 0.05))
	_box(_m.desk, at + Vector3(-ln * 0.5 + 0.03, 1.6, 0), Vector3(0.06, 1.1, w - 0.06))
	_box(_m.fascia_dark, at + Vector3(0, 2.32, 0), Vector3(ln + 0.04, 0.42, w + 0.04))
	_plate("%d" % num, at + Vector3(ln * 0.5 + 0.022, 2.32, 0), PI / 2, 0.0016, _m.sign_lit, Color(0.1, 0.12, 0.11), "print", false, 0.02, 0.3)
	# inside: a stool, a screen, a passport reader on the counter
	_bbox(_m.black, at + Vector3(-0.3, 0.36, 0), Vector3(0.36, 0.06, 0.36))
	_box(_m.screen, at + Vector3(0.25, 1.25, -0.25), Vector3(0.03, 0.26, 0.38), PI / 2 - 0.4)
	_bbox(_m.black, at + Vector3(0.62, 1.1, 0.42), Vector3(0.16, 0.06, 0.12))
	_bbox(_m.black, at + Vector3(0.62, 1.1, -0.42), Vector3(0.16, 0.06, 0.12))


## A line of belt barriers from a to b: posts every 1.6 m, a blue belt between each.
func _stanchions(a: Vector2, b: Vector2, y := 0.0) -> void:
	var ln := a.distance_to(b)
	var n := maxi(1, ceili(ln / 1.6))
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		_bbox(_m.steel, Vector3(p.x, y + 0.46, p.y), Vector3(0.05, 0.92, 0.05))
		_bbox(_m.black, Vector3(p.x, y + 0.02, p.y), Vector3(0.3, 0.04, 0.3))
		_bbox(_m.steel, Vector3(p.x, y + 0.93, p.y), Vector3(0.07, 0.03, 0.07))
	_seg(_m.belt_blue, a, b, y + 0.86, 0.008, 0.05, 0.0, false, true)
	var c := (a + b) * 0.5
	var d := b - a
	Geo.blocker(self, Vector3(c.x, y + 0.5, c.y), Vector3(ln, 1.0, 0.08), atan2(-d.y, d.x))


## A stainless meeting rail: posts every 1.5 m, a round top rail and a lower one.
func _rail(a: Vector2, b: Vector2) -> void:
	var ln := a.distance_to(b)
	var n := maxi(1, ceili(ln / 1.5))
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		_bbox(_m.steel, Vector3(p.x, 0.5, p.y), Vector3(0.05, 1.0, 0.05))
	_seg(_m.steel, a, b, 1.0, 0.05, 0.05, 0.03, false, true)
	_seg(_m.steel, a, b, 0.5, 0.03, 0.03, 0.0, false, true)
	var c := (a + b) * 0.5
	var d := b - a
	Geo.blocker(self, Vector3(c.x, 0.55, c.y), Vector3(ln, 1.1, 0.08), atan2(-d.y, d.x))


## A stainless inspection table.
func _table(at: Vector3) -> void:
	_box(_m.steel, at + Vector3(0, 0.82, 0), Vector3(2.4, 0.04, 0.9), 0.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_bbox(_m.steel_dark, at + Vector3(sx * 1.12, 0.4, sz * 0.38), Vector3(0.04, 0.8, 0.04))
	_bbox(_m.steel_dark, at + Vector3(0, 0.2, 0), Vector3(2.3, 0.02, 0.8))
	Geo.blocker(self, at + Vector3(0, 0.45, 0), Vector3(2.4, 0.9, 0.9))


## An X-ray baggage scanner along x: its housing with the tunnel's curtains, roller tables in and out, a screen.
func _xray(at: Vector3) -> void:
	_box(_m.desk, at + Vector3(0, 0.75, 0), Vector3(2.0, 1.5, 1.1), 0.0, true)
	for sx: float in [-1.0, 1.0]:
		_box(_m.black, at + Vector3(sx * 1.005, 0.95, 0), Vector3(0.01, 0.6, 0.8))
		for j in 6:
			_bbox(_m.rubber, at + Vector3(sx * 1.012, 0.95, -0.35 + j * 0.14), Vector3(0.006, 0.58, 0.12))
		var t := at + Vector3(sx * 1.85, 0, 0)
		_bbox(_m.steel, t + Vector3(0, 0.72, 0), Vector3(1.7, 0.04, 0.8))
		for j in 12:
			_bbox(_m.steel_dark, t + Vector3(-0.8 + j * 0.145, 0.75, 0), Vector3(0.05, 0.03, 0.76))
		for sz: float in [-1.0, 1.0]:
			_bbox(_m.steel_dark, t + Vector3(0, 0.36, sz * 0.36), Vector3(1.6, 0.04, 0.04))
			_bbox(_m.steel_dark, t + Vector3(sx * 0.78, 0.36, sz * 0.36), Vector3(0.04, 0.72, 0.04))
		Geo.blocker(self, t + Vector3(0, 0.4, 0), Vector3(1.7, 0.8, 0.8))
	_box(_m.yellow, at + Vector3(0, 1.38, 0.56), Vector3(0.5, 0.1, 0.004))
	_bbox(_m.steel_dark, at + Vector3(0.6, 1.8, -0.75), Vector3(0.05, 0.6, 0.05))
	_box(_m.screen, at + Vector3(0.6, 2.15, -0.75), Vector3(0.5, 0.34, 0.04))


func _lost_found(xa: float, xb: float, s: float) -> void:
	var cx := (xa + xb) * 0.5
	var zf := s * FRONT_Z
	var x0 := xa + PIER * 0.5
	var x1 := xb - PIER * 0.5
	var dx0 := x0 + 0.4
	var dx1 := dx0 + 1.0
	# the front: glass with a door at its west end, its leaf open into the office
	var bs := Basis()
	for x: float in [x0, dx0, dx1, dx1 + (x1 - dx1) / 3.0, dx1 + 2.0 * (x1 - dx1) / 3.0, x1]:
		_bbox(_m.frame, Vector3(x, FRONT_H * 0.5, zf), Vector3(0.07, FRONT_H, 0.12), bs)
	_bbox(_m.frame, Vector3(cx, FRONT_H - 0.05, zf), Vector3(x1 - x0, 0.1, 0.12), bs)
	_bbox(_m.frame, Vector3((dx0 + dx1) * 0.5, 2.25, zf), Vector3(1.0, 0.08, 0.12), bs)
	_bbox(_m.frame, Vector3((x0 + dx0) * 0.5, 0.06, zf), Vector3(dx0 - x0, 0.12, 0.12), bs)
	_bbox(_m.frame, Vector3((dx1 + x1) * 0.5, 0.06, zf), Vector3(x1 - dx1, 0.12, 0.12), bs)
	_box(_m.glass, Vector3((x0 + dx0) * 0.5, 1.65, zf), Vector3(dx0 - x0 - 0.07, 3.06, 0.012))
	_box(_m.glass, Vector3((dx0 + dx1) * 0.5, (2.29 + FRONT_H - 0.1) * 0.5, zf), Vector3(0.93, FRONT_H - 0.1 - 2.29, 0.012))
	for i in 3:
		var a := dx1 + (x1 - dx1) * i / 3.0
		var b := dx1 + (x1 - dx1) * (i + 1) / 3.0
		_box(_m.glass, Vector3((a + b) * 0.5, 1.65, zf), Vector3(b - a - 0.07, 3.06, 0.012))
	Geo.blocker(self, Vector3((x0 + dx0) * 0.5, 1.6, zf), Vector3(dx0 - x0, 3.2, 0.12))
	Geo.blocker(self, Vector3((dx1 + x1) * 0.5, 1.6, zf), Vector3(x1 - dx1, 3.2, 0.12))
	var hinge := Node3D.new()
	add_child(hinge)
	hinge.position = Vector3(dx0 + 0.02, 0, zf)
	hinge.rotation.y = -1.25 * s         # (into the office)
	_box(_m.frame, Vector3(0.48, 1.12, 0), Vector3(0.96, 2.2, 0.05), 0.0, false, hinge)
	_box(_m.glass, Vector3(0.48, 1.15, 0), Vector3(0.84, 2.0, 0.06), 0.0, false, hinge)
	_box(_m.steel, Vector3(0.86, 1.05, 0.05 * -s), Vector3(0.03, 0.5, 0.03), 0.0, false, hinge)
	# inside
	var zc := s * (FRONT_Z + ZW) * 0.5
	_box(_m.tiles, Vector3(cx, SHOP_CEIL + 0.025, s * (FRONT_Z + 0.1 + ZW) * 0.5), Vector3(BAY - 0.2, 0.05, ZW - FRONT_Z - 0.1))
	var zcounter := s * (FRONT_Z + 3.2)
	_box(_m.desk, Vector3((x0 + x1 - 1.0) * 0.5, 0.52, zcounter), Vector3(x1 - x0 - 1.0, 1.04, 0.6), 0.0, true)
	_box(_m.desk_top, Vector3((x0 + x1 - 1.0) * 0.5, 1.06, zcounter), Vector3(x1 - x0 - 0.94, 0.04, 0.7))
	_box(_m.screen, Vector3(cx + 0.6, 1.3, zcounter + s * 0.12), Vector3(0.44, 0.3, 0.03), 0.0 if s > 0.0 else PI)
	_bbox(_m.black, Vector3(cx - 1.2, 1.12, zcounter), Vector3(0.24, 0.08, 0.2))
	_plate("분실물 센터\nLOST & FOUND", Vector3(cx, 2.7, s * (ZW - 0.002)), PI if s > 0.0 else 0.0, 0.007, _m.fascia_dark, Color(0.9, 0.93, 0.9))
	# shelves along the back and the side, full of what was left
	for k in 3:
		var sx := x0 + 1.25 + k * 2.4
		_shelf_unit(Vector3(sx, 0, s * (ZW - 0.3)), 0.0 if s < 0.0 else PI, 2.3)
		for j in 4:
			var y := 0.12 + j * 0.44 + 0.015
			var x := sx - 0.9
			while x < sx + 0.95:
				var r := _rng.randf()
				if r < 0.45:
					var sz := Vector3(_rng.randf_range(0.25, 0.42), _rng.randf_range(0.16, 0.34), _rng.randf_range(0.2, 0.34))
					_bbox(_m.wood if _rng.randf() < 0.6 else _bags[_rng.randi() % _bags.size()], Vector3(x + sz.x * 0.5, y + sz.y * 0.5, s * (ZW - 0.3)), sz)
					x += sz.x + 0.04
				elif r < 0.7:
					var sz := Vector3(_rng.randf_range(0.3, 0.42), 0.3, 0.16)
					_bbox(_bags[_rng.randi() % _bags.size()], Vector3(x + sz.x * 0.5, y + sz.y * 0.5, s * (ZW - 0.3)), sz)
					x += sz.x + 0.05
				else:
					x += 0.2
	# umbrellas in a bin by the counter, a suitcase on the floor
	var ub := Vector3(x1 - 0.5, 0, s * (FRONT_Z + 4.4))
	Geo.cyl(self, ub + Vector3(0, 0.3, 0), 0.2, 0.6, _m.steel_dark)
	for i in 7:
		var a := TAU * i / 7.0
		var top := ub + Vector3(cos(a) * 0.12, 0.98, sin(a) * 0.12)
		_member(_bags[i % _bags.size()], ub + Vector3(cos(a) * 0.05, 0.1, sin(a) * 0.05), top, 0.05, 0.05, Vector3.FORWARD)
	_bag(Vector3(x0 + 0.9, 0, s * (FRONT_Z + 4.8)), 0.6)
	_bag(Vector3(x0 + 1.5, 0, s * (FRONT_Z + 5.3)), 1.9, true)
	var l := Geo.omni(self, Vector3(cx, SHOP_CEIL - 0.4, zc), LIGHT, 0.9, 6.0)
	l.light_specular = 0.2
	_box(_m.fixture, Vector3(cx, SHOP_CEIL - 0.01, zc), Vector3(1.2, 0.02, 0.6))


func _info_desk() -> void:
	var c := Vector2(INFO_DESK.x, INFO_DESK.z)
	var poly := _stadium(c, 2.6, 0.75, 10)
	_prism(poly, 0.0, 1.02, null, null, _m.desk, true)
	_prism(_stadium(c, 2.66, 0.81, 10), 1.02, 1.07, _m.desk_top, _m.desk_top, _m.desk_top)
	_prism(_stadium(c, 2.55, 0.7, 10), 0.0, 0.1, null, null, _m.black)
	var bs := Basis(Vector3.UP, PI)
	for dx: float in [-1.1, 0.4]:
		var p := Vector3(c.x + dx, 1.07, c.y - 0.25)
		_bbox(_m.black, p + Vector3(0, 0.02, 0), Vector3(0.22, 0.03, 0.16))
		_bbox(_m.black, p + Vector3(0, 0.15, 0), Vector3(0.04, 0.24, 0.04))
		_box(_m.screen, p + Vector3(0, 0.38, 0.02), Vector3(0.52, 0.32, 0.03), PI)
	_bbox(_m.black, Vector3(c.x + 1.3, 1.11, c.y - 0.2), Vector3(0.22, 0.07, 0.18), bs)
	_bbox(_m.wood, Vector3(c.x - 1.9, 1.15, c.y + 0.35), Vector3(0.3, 0.16, 0.12))
	_bbox(_m.black, Vector3(c.x - 0.4, 0.46, c.y - 1.15), Vector3(0.48, 0.07, 0.46))
	_bbox(_m.black, Vector3(c.x - 0.4, 0.22, c.y - 1.15), Vector3(0.05, 0.44, 0.05))
	# the pylon
	var py := Vector3(c.x - 3.7, 0, c.y + 2.2)
	_box(_m.steel_dark, py + Vector3(0, 1.4, 0), Vector3(0.36, 2.8, 0.36), 0.0, true)
	_box(_m.blue_sign, py + Vector3(0, 3.1, 0), Vector3(0.62, 0.62, 0.62))
	for i in 4:
		var yaw := i * PI / 2
		var n := Basis(Vector3.UP, yaw) * Vector3(0, 0, 1)
		var l := Geo.label(self, "i", py + Vector3(0, 3.1, 0) + n * 0.3115, yaw, 64, Color(0.95, 0.97, 1.0), 0.008, false, "print")
		Geo.fit(l, 0.5, 0.5)
	_plate("안내\nInformation", Vector3(c.x, 0.72, c.y + 0.762), 0.0, 0.0045, _m.blue_sign, Color(0.95, 0.97, 1.0), "print", false, 0.012)


## Solid under the low end of a unit's incline (its truss comes down below head height there): a slab laid along the
## incline right under its walking ramp (Escalator's 0.3 m ramp under the steps). A box standing on the floor there
## stood proud of the low steps and stopped anyone walking up.
func _under_escalator(foot: Vector3, yaw: float) -> void:
	var a := deg_to_rad(Escalator.ANGLE)
	var ln := 6.0 / cos(a)          # (to 6 m along: past it the truss is over head height)
	var t := 1.6
	var d := 0.3 + t * 0.5
	var c := Vector3(ln * 0.5 * cos(a) + d * sin(a), Escalator.LIFT + ln * 0.5 * sin(a) - d * cos(a), 0)
	var b := Geo.blocker(self, foot + Basis(Vector3.UP, yaw) * c, Vector3(ln, t, ESC_HALF * 2.0))
	b.rotation = Vector3(0, yaw, a)


## A glass balustrade on the 2F from a to b, black-framed (the pictures'): posts every 1.5 m, a flat rail along the top
## and a thinner one at the foot, panes between; solid to walk into.
func _balustrade(a: Vector2, b: Vector2) -> void:
	var ln := a.distance_to(b)
	var c := (a + b) * 0.5
	var d := b - a
	var ry := atan2(-d.y, d.x)
	var bs := Basis(Vector3.UP, ry)
	_bbox(_m.black, Vector3(c.x, F2 + RAIL_H - 0.03, c.y), Vector3(ln + 0.07, 0.06, 0.07), bs)
	_bbox(_m.black, Vector3(c.x, F2 + 0.09, c.y), Vector3(ln, 0.05, 0.045), bs)
	var n := maxi(1, roundi(ln / 1.5))
	for k in n + 1:
		var q := a.lerp(b, float(k) / n)
		_bbox(_m.black, Vector3(q.x, F2 + (RAIL_H - 0.06) * 0.5, q.y), Vector3(0.05, RAIL_H - 0.06, 0.05), bs)
	for k in n:
		var p := a.lerp(b, (k + 0.5) / n)
		_box(_m.glass, Vector3(p.x, F2 + (0.115 + RAIL_H - 0.06) * 0.5, p.y), Vector3(ln / n - 0.05, RAIL_H - 0.175, 0.014), ry)
	Geo.blocker(self, Vector3(c.x, F2 + 0.7, c.y), Vector3(ln, 1.4, 0.1), ry)


## A round pipe from a to b (radius r), smooth.
func _pipe(mat: Material, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	var ln := d.length()
	if ln < 0.001:
		return
	var y := d / ln
	var x := Vector3.UP.cross(y) if absf(y.y) < 0.99 else Vector3.RIGHT
	x = x.normalized()
	var mi := Geo.cyl(self, (a + b) * 0.5, r, ln, mat, false, 16, 0.0)
	mi.basis = Basis(x, y, x.cross(y))


## A row of `n` beam seats (the photo's: black leather on a chrome frame) at `at` (its middle on the floor), facing
## `yaw` (0 = facing +Z).
func _seat_row(at: Vector3, yaw: float, n: int) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var pitch := 0.62
	var ln := n * pitch
	_bbox(_m.chrome, at + bs * Vector3(0, 0.3, -0.06), Vector3(ln + 0.04, 0.07, 0.09), bs)
	for sx: float in [-1.0, 1.0]:
		var lx := sx * (ln * 0.5 - 0.42)
		_bbox(_m.chrome, at + bs * Vector3(lx, 0.15, -0.06), Vector3(0.06, 0.3, 0.06), bs)
		_bbox(_m.chrome, at + bs * Vector3(lx, 0.02, -0.06), Vector3(0.07, 0.035, 0.66), bs)
		for fz: float in [-0.36, 0.24]:
			_bbox(_m.black, at + bs * Vector3(lx, 0.008, fz), Vector3(0.08, 0.016, 0.06), bs)
	for i in n:
		var x := -ln * 0.5 + pitch * 0.5 + i * pitch
		# the seat: a cushion on a pan, the back leaning back on its two struts
		_bbox(_m.chrome, at + bs * Vector3(x, 0.37, 0.02), Vector3(pitch - 0.1, 0.02, 0.46), bs * Basis(Vector3.RIGHT, -0.05))
		_bbox(_m.leather, at + bs * Vector3(x, 0.42, 0.03), Vector3(pitch - 0.08, 0.08, 0.5), bs * Basis(Vector3.RIGHT, -0.05))
		_bbox(_m.leather, at + bs * Vector3(x, 0.47, 0.27), Vector3(pitch - 0.08, 0.06, 0.06), bs)
		_bbox(_m.leather, at + bs * Vector3(x, 0.8, -0.22), Vector3(pitch - 0.08, 0.58, 0.07), bs * Basis(Vector3.RIGHT, 0.16))
		_bbox(_m.chrome, at + bs * Vector3(x, 0.78, -0.27), Vector3(pitch - 0.14, 0.5, 0.012), bs * Basis(Vector3.RIGHT, 0.16))
	# arms between the seats and at the ends: a chrome loop with a black pad
	for i in n + 1:
		var x := -ln * 0.5 + i * pitch
		x = clampf(x, -ln * 0.5 + 0.02, ln * 0.5 - 0.02)
		_bbox(_m.chrome, at + bs * Vector3(x, 0.5, 0.18), Vector3(0.025, 0.36, 0.025), bs * Basis(Vector3.RIGHT, -0.12))
		_bbox(_m.chrome, at + bs * Vector3(x, 0.5, -0.12), Vector3(0.025, 0.36, 0.025), bs)
		_bbox(_m.black, at + bs * Vector3(x, 0.665, 0.04), Vector3(0.05, 0.035, 0.42), bs)
	Geo.blocker(self, at + bs * Vector3(0, 0.45, 0.0), Vector3(ln, 0.9, 0.62), yaw)


## A round steel bin with a black top.
func _bin(at: Vector3) -> void:
	Geo.cyl(self, at + Vector3(0, 0.42, 0), 0.22, 0.84, _m.steel, true, 28)
	Geo.cyl(self, at + Vector3(0, 0.86, 0), 0.23, 0.04, _m.black, false, 28)


## The arrivals board hung under the mezzanine's edge (BOARD): a black housing, the header, columns of flights in
## amber with the remarks in red / white / green.
const FLIGHTS := [
	["23:10", "홍콩  HONG KONG", "SH 238", "2", "도착  LANDED"],
	["23:35", "나리타  TOKYO", "SH 102", "1", "도착  LANDED"],
	["23:50", "방콕  BANGKOK", "YQ 451", "3", "지연  DELAYED"],
	["00:20", "싱가포르  SINGAPORE", "VR 702", "2", "지연  DELAYED"],
	["00:45", "프랑크푸르트  FRANKFURT", "LM 088", "-", "지연  DELAYED"],
	["01:05", "시드니  SYDNEY", "SH 401", "-", "결항  CANCELLED"],
	["01:30", "마닐라  MANILA", "YQ 318", "1", "지연  DELAYED"],
	["02:17", "서해  SEOHAE", "SH 000", "0", "도착  ARRIVED"],
]


## A drinks machine against the glass, facing `yaw`: its lit front of bottles behind glass, the coin panel, the slot.
func _vending(at: Vector3, yaw: float, kind: int) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var body: Material = Mats.std(Color(0.55, 0.06, 0.06) if kind == 0 else Color(0.08, 0.2, 0.42), 0.35, 0.3)
	_box(body, at + Vector3(0, 0.95, 0), Vector3(1.05, 1.9, 0.78), yaw, true)
	var lit := Mats.emissive(Color(0.95, 0.96, 1.0), 1.6, Color(0.6, 0.6, 0.6))
	_box(lit, at + bs * Vector3(-0.12, 1.22, 0.392), Vector3(0.7, 1.1, 0.01), yaw)
	_box(_m.glass, at + bs * Vector3(-0.12, 1.22, 0.4), Vector3(0.72, 1.12, 0.01), yaw)
	for r in 4:
		for c in 6:
			var col: Material = _bottles[(r * 7 + c * 3 + kind) % _bottles.size()]
			_bbox(col, at + bs * Vector3(-0.42 + c * 0.12, 0.8 + r * 0.27, 0.36), Vector3(0.07, 0.16, 0.07), bs)
	_box(_m.black, at + bs * Vector3(0.36, 1.2, 0.392), Vector3(0.2, 0.7, 0.01), yaw)
	_box(_m.screen, at + bs * Vector3(0.36, 1.45, 0.396), Vector3(0.12, 0.08, 0.005), yaw)
	_box(_m.black, at + bs * Vector3(-0.1, 0.35, 0.4), Vector3(0.6, 0.2, 0.02), yaw)
	var l := Geo.omni(self, at + bs * Vector3(0, 1.2, 0.9), Color(0.9, 0.93, 1.0), 0.4, 3.0)
	l.light_specular = 0.2


## A payphone on its stand with a hood, facing `yaw` (the photo's).
func _payphone(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_box(_m.steel_dark, at + Vector3(0, 0.55, 0), Vector3(0.5, 1.1, 0.3), yaw, true)
	_box(_m.steel, at + bs * Vector3(0, 1.45, -0.05), Vector3(0.62, 0.9, 0.22), yaw)
	_box(_m.steel_dark, at + bs * Vector3(0, 2.0, 0.06), Vector3(0.7, 0.18, 0.44), yaw)
	_box(_m.blue_sign, at + bs * Vector3(0, 2.0, 0.282), Vector3(0.3, 0.12, 0.004), yaw)
	_box(_m.black, at + bs * Vector3(-0.1, 1.45, 0.065), Vector3(0.24, 0.5, 0.02), yaw)
	_box(_m.screen, at + bs * Vector3(0.14, 1.6, 0.066), Vector3(0.14, 0.08, 0.01), yaw)
	_bbox(_m.black, at + bs * Vector3(0.18, 1.35, 0.09), Vector3(0.07, 0.24, 0.06), bs)


## A cleaning trolley left by the glass: a frame with a bin bag, a bucket, bottles, a mop.
func _cleaning_cart(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_bbox(_m.black, at + bs * Vector3(0, 0.12, 0), Vector3(1.1, 0.06, 0.5), bs)
	_bbox(_m.steel_dark, at + bs * Vector3(0, 0.85, -0.2), Vector3(1.1, 0.04, 0.1), bs)
	for sx: float in [-1.0, 1.0]:
		_bbox(_m.steel_dark, at + bs * Vector3(sx * 0.53, 0.5, -0.2), Vector3(0.03, 0.8, 0.03), bs)
		for sz: float in [-1.0, 1.0]:
			Geo.cyl(self, at + bs * Vector3(sx * 0.48, 0.05, sz * 0.2), 0.05, 0.04, _m.black, false, 12)
	_bbox(Mats.std(Color(0.02, 0.02, 0.02), 0.3), at + bs * Vector3(0.28, 0.55, 0.0), Vector3(0.45, 0.8, 0.42), bs)
	Geo.cyl(self, at + bs * Vector3(-0.3, 0.32, 0.02), 0.18, 0.34, Mats.std(Color(0.8, 0.62, 0.1), 0.5), false, 20)
	for i in 3:
		Geo.cyl(self, at + bs * Vector3(-0.42 + i * 0.12, 0.98, -0.2), 0.04, 0.22, Mats.std(Color.from_hsv(0.55 + i * 0.1, 0.5, 0.7), 0.4), false, 12)
	_member(_m.wood, at + bs * Vector3(-0.3, 0.3, 0.0), at + bs * Vector3(-0.45, 1.5, -0.1), 0.03, 0.03)
	Geo.blocker(self, at + Vector3(0, 0.5, 0), Vector3(1.2, 1.0, 0.6), yaw)


## A pushback tug, low and white, its amber beacon on.
func _tug(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_box(_m.white_paint, at + bs * Vector3(0, 0.6, 0), Vector3(2.4, 0.8, 4.2), yaw)
	_box(_m.black, at + bs * Vector3(0, 1.25, 1.0), Vector3(1.6, 0.6, 1.2), yaw)
	_box(_m.glass, at + bs * Vector3(0, 1.3, 0.38), Vector3(1.5, 0.5, 0.02), yaw)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.4, 1.4]:
			var w := Geo.cyl(self, at + bs * Vector3(sx * 1.15, 0.45, sz), 0.45, 0.4, _m.black, false, 20)
			w.basis = bs * Basis(Vector3.BACK, PI / 2)
	_beacon(at + bs * Vector3(0, 1.62, 1.0))


## A train of covered baggage carts behind a tug, along `yaw`.
func _cart_train(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	_tug(at + bs * Vector3(0, 0, -6.0), yaw + PI)
	for k in 3:
		var c := at + bs * Vector3(0, 0, k * 3.6)
		_box(_m.steel_dark, c + Vector3(0, 0.55, 0), Vector3(1.5, 0.12, 3.0), yaw)
		_box(_m.white_paint, c + bs * Vector3(0, 1.35, 0), Vector3(1.5, 1.5, 3.0), yaw)
		_box(_m.black, c + bs * Vector3(0.76, 1.2, 0), Vector3(0.02, 1.1, 2.6), yaw)
		for sz: float in [-1.1, 1.1]:
			for sx: float in [-0.6, 0.6]:
				var w := Geo.cyl(self, c + bs * Vector3(sx, 0.22, sz), 0.22, 0.14, _m.black, false, 14)
				w.basis = bs * Basis(Vector3.BACK, PI / 2)


## A ground power unit by the nose, its cable to the airliner.
func _gpu(at: Vector3) -> void:
	_box(_m.yellow, at + Vector3(0, 0.75, 0), Vector3(1.4, 1.1, 2.4))
	_box(_m.black, at + Vector3(0, 0.12, 0), Vector3(1.2, 0.24, 2.0))
	_member(_m.black, at + Vector3(0.7, 0.9, 0.5), at + Vector3(3.6, 2.4, -2.0), 0.06, 0.06)
	_beacon(at + Vector3(0, 1.4, -0.8))


## Small lit boxes at `pts` (hall-local), one MultiMesh.
func _dots(mat: Material, pts: PackedVector3Array, size: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = Vector3(size, size, size)
	mm.mesh = bm
	mm.instance_count = pts.size()
	for i in pts.size():
		mm.set_instance_transform(i, Transform3D(Basis(), pts[i]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _bay_front(xa: float, yb: float, kind: String, text: String, lit: bool) -> void:
	var s := -1.0
	var xb := xa + BAY
	var cx := (xa + xb) * 0.5
	var w := BAY - PIER
	var yt := UNDER if yb == 0.0 else HALL_H
	var yaw := 0.0
	var zf := s * FRONT_Z
	var lines := text.replace("|", "\n")          # (Korean over English)
	_fascia(Vector3(cx, yb + FRONT_H + FASCIA_H * 0.5, s * (SHOP_Z - 0.2)), yaw, w, FASCIA_H, lines, lit)
	# the bulkhead from the front's head up to the ceiling, behind the fascia
	_box(_m.wall, Vector3(cx, (yb + FRONT_H + yt) * 0.5, s * (FRONT_Z + 0.1)), Vector3(BAY, yt - yb - FRONT_H, 0.2))
	var x0 := xa + PIER * 0.5
	var x1 := xb - PIER * 0.5
	match kind:
		"shutter":
			_shutter(Vector3(cx, yb, zf + s * 0.06), yaw, w, FRONT_H, roundi(xa) % 3 == 0)
		"glass":
			_glass_front(cx, yb, s, w, false)
			_shop_room(xa, xb, s, yb)
		"open":
			_bbox(_m.frame, Vector3(cx, yb + 0.004, zf), Vector3(w, 0.008, 0.12))
			_shop_room(xa, xb, s, yb)
		"exit":
			_glass_front(cx, yb, s, w, false)
			_exit_vestibule(xa, xb, s)
		"lostfound":
			_lost_found(xa, xb, s)
		"door":
			_box(_m.wall, Vector3((x0 + cx - 0.51) * 0.5, yb + FRONT_H * 0.5, s * (FRONT_Z + 0.1)), Vector3(cx - 0.51 - x0, FRONT_H, 0.2), 0.0, true)
			_box(_m.wall, Vector3((cx + 0.51 + x1) * 0.5, yb + FRONT_H * 0.5, s * (FRONT_Z + 0.1)), Vector3(x1 - cx - 0.51, FRONT_H, 0.2), 0.0, true)
			_box(_m.wall, Vector3(cx, yb + (StairCore.DOOR_H + 0.05 + FRONT_H) * 0.5, s * (FRONT_Z + 0.1)), Vector3(1.02, FRONT_H - StairCore.DOOR_H - 0.05, 0.2))
			var d := StairCore.door(self, Transform3D(Basis(Vector3.UP, yaw), Vector3(cx, yb, s * (FRONT_Z + 0.1))), 0.2, false)
			d.use.callback = func(): Terminal.current.rattle(d)
			_box(_m.void, Vector3(cx, yb + 1.2, s * (FRONT_Z + 0.9)), Vector3(1.3, 2.4, 1.2))
			_plate("화장실\nRestrooms", Vector3(cx + 1.4, yb + 1.7, s * FRONT_Z + 0.002), yaw, 0.0045, _m.fascia_dark, Color(0.9, 0.92, 0.94))


