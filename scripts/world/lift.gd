class_name Lift
extends Node
## The lift at the end of the service corridors (user: "출구 문을 엘리베이터로 바꿔줘" — the far steel doors were the
## way out to the lounge; "보안실은 4층이고 공항 라운지는 1층"). Call it at a landing ([E] on the call button), the
## doors slide open, step in and press the other floor on the panel: the doors shut, the car runs (a jolt, the motor,
## the floor display counting 4 3 2 1), and they open on the other landing. Both ways; an empty car can be called.
##
## Two landings in different places would each get their own copy of the car, the same to the millimetre (car()),
## and the ride would carry you from one copy to the other while every door is shut (carry()). Since the lounge was
## removed (2026-12-01) there is one landing, the 4F's, and one car (link with an empty `b`). The car stands on
## Geo.VIS_SEALED and lights only itself; the landing side (frame, landing doors, hall lantern, call button) is
## ordinary world.
##
## car() frame: the doorway's middle on the landing-side face of its wall, floor level, local +Z out to the landing.
## The car stands behind the wall (-Z), its door plane GAP behind the wall's back face.

signal carried(to: int)          # the player was moved into car `to` (a ride arrived with them in it)
signal refused(i: int)           # a call button at landing `i` was pressed while the lift is locked (no power)

## The doorway: a wide centre-opening door (user, 2026-12-02: "엘리베이터 문이 너무 작아 벽 크기만큼 키워주고 문이
## 양쪽으로 열리게" — it was 1.1 x 2.3 m; then 2.6 m was too wide, 1.8 x 2.7 with a 2.6 x 2.3 x 3.1 car: "엘리베이터
## 높이랑 크기 너무 큰거같아"), so a large passenger lift's: 1.4 x 2.3 m, a car 2.2 x 1.9 x 2.7. The car is wide enough
## for the button panel and the phone on the returns either side of the door, and keeps 0.4 m over the door for its
## floor screen under the cornice. (Where the call button has no room beside the frame it goes on the corridor's side
## wall — car(…, side_w).)
const OPEN_W := 1.4
const OPEN_H := 2.3
const CAR_W := OPEN_W + 0.8      # inside
const CAR_D := 1.9
const CAR_H := OPEN_H + 0.4
const FRONT := 0.08              # the front returns: the inside starts this far behind the car's door plane
const GAP := 0.09                # car door plane to the landing wall's back face
## Centre-opening doors (_leaf_x): two leaves meeting in the middle, each sliding away to its own side behind the
## frame (into the wall at the landing, past the returns in the car). Both of a pair in one plane: the car's in the
## car frame, the landing's behind its wall's back face (-wall_t, landing frame).
const LEAF_W := OPEN_W * 0.5 + 0.02
const CAR_LEAF_Z := [0.025, 0.025]
const LAND_LEAF_Z := [-0.02, -0.02]
const DOOR_TIME := 1.6
## The doors opening (user, 2026-12-13: "엘베 문 열릴때 소리 이 음원 3초만 써줘" — freesound_community-elevator-34696.mp3):
## its first 3 s, faded out over the last 0.45 s (assets/audio/sfx/lift_door_open.wav): a latch clunk at 0.7 s, then the
## doors rolling from 1.7 s. The leaves start moving OPEN_LEAD into it, so they slide under the rolling.
const OPEN_SOUND := "lift_door_open"
const OPEN_SOUND_DB := 4.0
const OPEN_LEAD := 0.9
## The car running, up or down (user, 2026-12-13: "엘베 올라가고 내려가고 작동하는 그런 소리 이걸로 해줘" —
## freesound_community-elevator-stairs-57637.mp3, a steady recording of a running lift): 40 s of it from 2.5 s, its end
## cross-faded into its start (assets/audio/sfx/lift_run_loop.wav), started at a random point each time. It is quiet
## for its peaks (rms -30 dB, clunks to -4 dB), so every level given to the motor gets RUN_GAIN on top.
const RUN_SOUND := "lift_run_loop"
const FLOOR_PHOTO := "res://assets/textures/level/lift_floor_stone.png"
const FLOOR_TILE := 1.3
const PHOTO_STEEL := "res://assets/textures/level/lift_steel_brushed.png"   # (_plate)
const RUN_GAIN := 11.0
const RUN_LEN := 40.0
const RUN_MAX_DB := 3.0           # (its clunks would clip past this: the breakdown asks for the motor at -4 + RUN_GAIN)
const FLOOR_TIME := 1.6          # a floor's run on the ride
const IDLE_CLOSE := 9.0          # the doors shut by themselves after standing open this long
const LED := Color(1.0, 0.16, 0.13)    # the displays' and the light rings' red (the photo's)
const RING_OFF := 0.35                 # an unlit light ring's faint glow (0 with no power)
const BUTTONS := [4, 3, 2, 1, -1]  # the car's floor buttons, top to bottom (-1 = B1)
const LIGHT := Color(0.78, 1.0, 0.88)  # the car's light: the photo's cool green-white


static func floor_name(f: int) -> String:
	return "B%d" % -f if f < 0 else str(f)

var cars: Array[Dictionary] = []
var floors: Array[int] = []
var at := 0                      # the landing the car stands at
var doors_open := false
var busy := false
var _shown := 0                  # the floor on the displays
var _idle := 0.0
var _inside := -1                # the car copy the player stands in (-1: neither)
var _motor: AudioStreamPlayer
var _door_tw: Array[Tween] = []
var locked := false              # the story keeps it shut: the call buttons only click
var powered := true              # off (set_powered): locked, and the lanterns and the car display are dark
## A story's ride (Shift1: the lift breaks down): when set, a floor button other than this floor's shuts the doors
## and calls it with the floor pressed instead of running to the other landing — the lift stays busy until release().
var ride_hook: Callable


## Joins two car() builds (each landing's) into one lift: [floor of a, floor of b], the car standing at `start`. With
## `b` empty it is a lift with the one landing (the 4F's, since the lounge was removed): its other floors' buttons
## only light a moment, unless a story's ride_hook takes them.
static func link(parent: Node, a: Dictionary, b: Dictionary, floor_a: int, floor_b: int, start := 0) -> Lift:
	var l := Lift.new()
	l.name = "Lift"
	parent.add_child(l)
	l.cars.append(a)
	l.floors.append(floor_a)
	if not b.is_empty():
		l.cars.append(b)
		l.floors.append(floor_b)
	l.at = mini(start, l.cars.size() - 1)
	l._shown = l.floors[l.at]
	for i in l.cars.size():
		l._wire(i)
	l._motor = AudioStreamPlayer.new()
	l._motor.bus = "SFX"
	l._motor.stream = Snd.stream(RUN_SOUND)
	l._motor.volume_db = -60.0
	l.add_child(l._motor)
	l._display()
	return l


## Another landing for the same car (the airport's 2F and 1F, ArrivalHall): `c` from car(), on floor `f`.
func add_landing(c: Dictionary, f: int) -> void:
	cars.append(c)
	floors.append(f)
	_wire(cars.size() - 1)
	_display()


func _wire(i: int) -> void:
	(cars[i].call as Interactable).callback = func(): _call(i)
	(cars[i].open as Interactable).callback = func(): _open_pressed()
	for f: int in cars[i].buttons:
		var btn := cars[i].buttons[f] as Interactable
		btn.callback = func(): _press_floor(f)
		btn.prompt = "지하 1층 누르기" if f < 0 else "%d층 누르기" % f


# --------------------------------------------------------------------------------------------
## The car and its landing, built into `parent` at `face_xf` (see the class notes) in a wall `wall_t` thick on floor
## `floor_no`. Returns {land, root (the car's frame node), leaves (car), land_leaves, block, call, go, open,
## lantern [digit, arrow], display [digit, arrow], call_lamp, go_lamps {floor: lamp}, floor_no, wall_t}. `side_w`: how
## far the landing's side walls stand from the doorway's middle (a corridor's end wall: half its width); when the call
## button has no room beside the frame it goes on the side wall to the right of the door, facing across.
static func car(parent: Node3D, face_xf: Transform3D, wall_t: float, floor_no: int, other_floor: int, side_w := 0.0) -> Dictionary:
	var out := {"floor_no": floor_no, "wall_t": wall_t}
	var dark := Mats.std(Color(0.06, 0.06, 0.065), 0.25)
	# --- the landing: a stainless frame lining the opening, the landing doors behind the wall, sill, lantern, call
	var land := Node3D.new()
	land.name = "LiftLanding"
	parent.add_child(land)
	land.transform = face_xf
	# the brushed sheet (_plate) with little metalness: nothing near either landing gives it reflections to show (fully
	# metallic it read black); its pattern runs in the landing's own space
	var steel := plate_outside(land, 31.0 + floor_no)
	var steel_v := plate_outside(land, 33.0 + floor_no, 1)       # (the frame's uprights: grain along them)
	var door_m := plate_outside(land, 37.0 + floor_no)
	out.land = land
	var hw := OPEN_W * 0.5
	# (the frame stands 4 mm proud of the cut in the wall: flush with it, the wall's reveal and the steel fought)
	for sx in [-1.0, 1.0]:
		Geo.box(land, Vector3(sx * (hw + 0.046), OPEN_H * 0.5 + 0.036, -wall_t * 0.5 + 0.01), Vector3(0.1, OPEN_H + 0.08, wall_t + 0.04), steel_v, false)
	Geo.box(land, Vector3(0, OPEN_H + 0.071, -wall_t * 0.5 + 0.01), Vector3(OPEN_W + 0.2, 0.15, wall_t + 0.04), steel, false)
	var sill := Geo.box(land, Vector3(0, -0.022, -(wall_t + GAP) * 0.5 + 0.03), Vector3(OPEN_W + 0.1, 0.05, wall_t + GAP + 0.06), Mats.std(Color(0.45, 0.46, 0.46), 0.4, 0.7))
	sill.position.y = -0.0225
	Geo.box(land, Vector3(0, 0.004, 0.0), Vector3(OPEN_W, 0.004, 0.012), dark, false)     # the sill's groove
	var land_leaves: Array[Node3D] = []
	for k in 2:                                       # centre-opening, like the car's
		var lf := Node3D.new()
		land.add_child(lf)
		lf.position = Vector3(_leaf_x(k, false), 0, -wall_t + LAND_LEAF_Z[k])
		Geo.box(lf, Vector3(0, OPEN_H * 0.5 + 0.01, 0), Vector3(LEAF_W, OPEN_H + 0.02, 0.016), _leaf_plate(door_m, k + 2, OPEN_H * 0.5 + 0.01), false)
		# a dark line where the two meet (their inner edges)
		var s := -1.0 if k == 0 else 1.0
		Geo.box(lf, Vector3(-s * (LEAF_W * 0.5 - 0.002), OPEN_H * 0.5 + 0.01, 0.0085), Vector3(0.004, OPEN_H + 0.02, 0.002), dark, false)
		land_leaves.append(lf)
	out.land_leaves = land_leaves
	# hoistway dark behind the opening's edges (never lit)
	for sx in [-1.0, 1.0]:
		Geo.box(land, Vector3(sx * (hw + 0.6), OPEN_H * 0.5, -wall_t - GAP * 0.5), Vector3(0.9, OPEN_H + 0.4, GAP), Mats.get_mat("void"), false)
	# hall lantern: the floor the car is at, an arrow while it runs
	var lan := Node3D.new()
	land.add_child(lan)
	lan.position = Vector3(0, OPEN_H + 0.36, 0.012)
	Geo.box(lan, Vector3.ZERO, Vector3(0.36, 0.16, 0.024), steel, false)
	Geo.box(lan, Vector3(0, 0, 0.013), Vector3(0.3, 0.12, 0.004), dark, false)
	var dl := Geo.label(lan, floor_name(floor_no), Vector3(0.05, 0, 0.016), 0.0, 64, LED, 0.0016, true, "led")
	var al := Geo.label(lan, "", Vector3(-0.07, 0, 0.016), 0.0, 48, LED, 0.0016, false, "sign")
	for l: Label3D in [dl, al]:
		l.set_meta("no_fit", true)
	out.lantern = [dl, al]
	# call button, right of the door (on the side wall there when the frame leaves no room on the end wall)
	var cp := Node3D.new()
	land.add_child(cp)
	cp.position = Vector3(hw + 0.36, 1.1, 0.008)
	if side_w > 0.0 and hw + 0.43 > side_w:
		cp.position = Vector3(side_w - 0.008, 1.1, 0.45)
		cp.rotation.y = -PI / 2
	Geo.box(cp, Vector3.ZERO, Vector3(0.11, 0.2, 0.016), steel, false)
	var ring := Geo.cyl(cp, Vector3(0, 0, 0.012), 0.032, 0.012, dark)
	ring.rotation.x = PI / 2
	var lamp_m := Mats.emissive(LED, 0.0, Color(0.8, 0.8, 0.77))
	var lamp := Geo.cyl(cp, Vector3(0, 0, 0.02), 0.024, 0.008, lamp_m)
	lamp.rotation.x = PI / 2
	var arrow := Geo.label(cp, "▲" if other_floor > floor_no else "▼", Vector3(0, 0, 0.0255), 0.0, 40, Color(0.12, 0.12, 0.12), 0.0011, false, "sign")
	arrow.set_meta("no_fit", true)
	out.call_lamp = lamp_m
	out.call = Interactable.create(cp, Vector3(0, 0, 0.06), Vector3(0.28, 0.36, 0.14), "엘리베이터 부르기", Callable())
	(out.call as Interactable).press_sound = ""
	# --- the car (sealed)
	var root := Node3D.new()
	root.name = "LiftCar"
	parent.add_child(root)
	root.transform = face_xf * Transform3D(Basis(), Vector3(0, 0, -(wall_t + GAP)))
	out.root = root
	_build_car(root, out, floor_no, other_floor)
	Geo.seal(root)
	# the mirror's wall and frame stay out of its own view (Mirror.VIS_BEHIND), still lit by the car's lights and seen
	# by its reflection probe; the glass is out of the probe's view too (VIS_PORTAL_HIDDEN)
	for n: Node in out.glass_list:
		(n as VisualInstance3D).layers = Mirror.VIS_BEHIND
	(out.mirror as Mirror).glass.layers = Geo.VIS_PORTAL_HIDDEN
	for l: Light3D in root.find_children("*", "Light3D", true, false):
		l.light_cull_mask = Geo.VIS_SEALED | Mirror.VIS_BEHIND
		l.layers = Geo.VIS_SEALED                          # (seen by the mirror's and the probe's views, which cull by layer)
	(out.probe as ReflectionProbe).cull_mask = Geo.VIS_SEALED | Mirror.VIS_BEHIND
	var rings: Array[StandardMaterial3D] = []
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi.material_override
		if m is StandardMaterial3D and m.has_meta("off_energy"):
			rings.append(m)
	out.rings = rings
	return out


## The car's inside, after the user's photo of a dim green lift ("엘리베이터 내부 이거 참고해줘. 디테일한 부분까지 다.
## 벽, 바닥, 천장 텍스처까지 모두 다"): brushed stainless steel everywhere (lift_steel.gdshader: grain, smudges, hand
## marks, scratches, grime at the foot; metallic, with the car's own reflection probe), panel joints, a kick plate, a
## reveal under the cornice; a deep steel portal round the door; the doors two-speed, sliding aside to the left;
## a red dot-matrix display over them; the button panel right of the door (a black screen, the floor buttons with
## their light rings, door buttons, alarm); a wall phone with its coiled cord left of the door; a big mirror on the
## left wall (Mirror: a real reflection) in a steel frame; round handrails on brackets on both sides and the back;
## a framed notice on the right wall and the floor lamps' column by the front corner; a suspended ceiling of square
## tiles on a T-bar grid with one lit panel at the back left (lift_ceiling.gdshader); a wet dark stone floor with a pale
## sheet across it (lift_floor.gdshader); the cool green-white light of the photo.
static func _build_car(root: Node3D, out: Dictionary, floor_no: int, other_floor: int) -> void:
	var inv := root.global_transform.affine_inverse()
	var hw := CAR_W * 0.5
	var back := -FRONT - CAR_D
	var mid_z := (back - FRONT) * 0.5
	var ow := OPEN_W * 0.5
	var wall_v := _plate(inv, 3, 0.0)                                 # walls: the brushed sheet, hairlines sideways
	var wall_v2 := _plate(inv, 3, 2.3, 0.86, 0.34)
	var kick := _plate(inv, 3, 5.1, 0.42, 0.42, 0.9)                  # kick plates: darker, a little grime
	var trim := _plate(inv, 3, 7.7, 0.7, 0.26)                        # cornice, portal, frames
	var trim_v := _plate(inv, 1, 8.2, 0.7, 0.26)                     # the same, on the uprights (grain along them)
	var rail_m := _plate(inv, 2, 3.3, 0.78, 0.16, 0.0, 0.75)          # handrails: polished, grain along
	var leaf_m := _plate(inv, 3, 9.4, 0.7, 0.28)                     # the car's doors
	var seam := Mats.std(Color(0.035, 0.037, 0.037), 0.5, 0.3)
	var dark := Mats.std(Color(0.03, 0.03, 0.033), 0.3)
	var glass_list: Array[Node] = []
	# --- the floor: the user's dark mottled stone photo (2026-12-13: "엘베 바닥 텍스처 이걸로 해줘";
	# assets/textures/level/lift_floor_stone.png, seamless, FLOOR_TILE m a repeat), a steel sill at the door
	var fl := _cached_floor()
	Geo.box(root, Vector3(0, -0.05, (back - 0.02) * 0.5), Vector3(CAR_W + 0.12, 0.1, -back + 0.02), fl)
	Geo.box(root, Vector3(0, -0.0475, -0.0465), Vector3(OPEN_W + 0.12, 0.1, 0.087), trim, false)          # sill, 2.5 mm proud, 3 mm short of the door line
	Geo.box(root, Vector3(0, 0.0035, -0.045), Vector3(OPEN_W + 0.02, 0.002, 0.012), dark, false)        # its groove
	# --- the side walls (the left one, +X, is the mirror's: VIS_GLASS), kick plates, joints, reveal, cornice
	for sx: float in [-1.0, 1.0]:
		var w := Geo.box(root, Vector3(sx * (hw + 0.03), CAR_H * 0.5, mid_z), Vector3(0.06, CAR_H, CAR_D), wall_v if sx < 0.0 else wall_v2)
		if sx > 0.0:
			glass_list.append(w)
		Geo.box(root, Vector3(sx * (hw - 0.004), 0.075, mid_z), Vector3(0.008, 0.15, CAR_D - 0.002), kick, false)
		Geo.box(root, Vector3(sx * (hw - 0.0015), 2.28, mid_z), Vector3(0.003, 0.012, CAR_D - 0.002), seam, false)
		Geo.box(root, Vector3(sx * (hw - 0.007), CAR_H - 0.06, mid_z), Vector3(0.014, 0.05, CAR_D - 0.002), trim, false)
		for jz: float in ([-0.34, back + 0.06] if sx > 0.0 else [-0.34, -0.98, back + 0.06]):
			Geo.box(root, Vector3(sx * (hw - 0.0015), 1.21, jz), Vector3(0.003, 2.12, 0.006), seam, false)
	# --- the back wall
	Geo.box(root, Vector3(0, CAR_H * 0.5, back - 0.03), Vector3(CAR_W, CAR_H, 0.06), _plate(inv, 3, 4.4))
	Geo.box(root, Vector3(0, 0.075, back + 0.004), Vector3(CAR_W - 0.016, 0.15, 0.008), kick, false)
	Geo.box(root, Vector3(0, 2.28, back + 0.0015), Vector3(CAR_W - 0.016, 0.012, 0.003), seam, false)
	Geo.box(root, Vector3(0, CAR_H - 0.06, back + 0.007), Vector3(CAR_W - 0.028, 0.05, 0.014), trim, false)
	for jx: float in [-0.34, 0.34]:
		Geo.box(root, Vector3(jx, 1.21, back + 0.0015), Vector3(0.006, 2.12, 0.003), seam, false)
	# --- the front: returns either side of the door, the header over it, a deep steel portal lining the opening
	for sx: float in [-1.0, 1.0]:
		Geo.box(root, Vector3(sx * (ow + (hw + 0.06 - ow) * 0.5), CAR_H * 0.5, -0.045), Vector3(hw + 0.06 - ow, CAR_H, 0.07), wall_v)
		Geo.box(root, Vector3(sx * (ow + 0.08 + (hw - ow - 0.08) * 0.5), 0.075, -0.0845), Vector3(hw - ow - 0.08 - 0.004, 0.15, 0.009), kick, false)
		Geo.box(root, Vector3(sx * (ow + 0.08 + (hw - ow - 0.08) * 0.5), 2.28, -0.0815), Vector3(hw - ow - 0.084, 0.012, 0.003), seam, false)
		Geo.box(root, Vector3(sx * (ow + 0.045), (OPEN_H + 0.085) * 0.5, -0.0585), Vector3(0.096, OPEN_H + 0.085, 0.113), trim_v, false)   # jamb (3 mm into the opening past the return)
	Geo.box(root, Vector3(0, (OPEN_H + CAR_H) * 0.5, -0.045), Vector3(OPEN_W, CAR_H - OPEN_H, 0.07), wall_v, false)
	Geo.box(root, Vector3(0, OPEN_H + 0.042, -0.0595), Vector3(OPEN_W + 0.2, 0.09, 0.119), trim, false)            # head (its faces clear of the jambs and the header)
	Geo.box(root, Vector3(0, CAR_H - 0.06, -0.087), Vector3(CAR_W - 0.028, 0.05, 0.014), trim, false)
	# --- the ceiling: T-bar grid of square tiles, one of them lit (the back left, as in the photo)
	var cols := maxi(3, roundi(CAR_W / 0.8))           # tiles about 0.8 m, 3 x 3 at least (the photo's)
	var rows := maxi(3, roundi(CAR_D / 0.8))
	var tile := Vector2(CAR_W / cols, CAR_D / rows)
	var cm := ShaderMaterial.new()
	cm.shader = load("res://shaders/lift_ceiling.gdshader")
	cm.set_shader_parameter("car_inv", inv)
	cm.set_shader_parameter("tile", tile)
	cm.set_shader_parameter("grid_origin", Vector2(-hw, back))
	var glow := Mats.emissive(LIGHT, 1.7, Color(0.9, 0.95, 0.92))
	var lit := Vector2i(cols - 1, 0)
	for c in cols:
		for r in rows:
			var cx := -hw + tile.x * (c + 0.5)
			var cz := back + tile.y * (r + 0.5)
			var on := Vector2i(c, r) == lit
			Geo.box(root, Vector3(cx, CAR_H - 0.009, cz), Vector3(tile.x - 0.004, 0.018, tile.y - 0.004), glow if on else cm, false)
			if on:                                                          # the diffuser's frame and a faint prism grid
				for k in 4:
					Geo.box(root, Vector3(cx - tile.x * 0.3 + k * tile.x * 0.2, CAR_H - 0.0195, cz), Vector3(0.004, 0.002, tile.y - 0.06), trim, false)
	var tbar := Mats.std(Color(0.72, 0.74, 0.72), 0.45, 0.2)
	for c in range(1, cols):
		Geo.box(root, Vector3(-hw + tile.x * c, CAR_H - 0.025, mid_z), Vector3(0.024, 0.014, CAR_D), tbar, false)
	for r in range(1, rows):
		Geo.box(root, Vector3(0, CAR_H - 0.0245, back + tile.y * r), Vector3(CAR_W, 0.013, 0.024), tbar, false)
	for sx: float in [-1.0, 1.0]:                                           # the grid's edge angle on the walls
		Geo.box(root, Vector3(sx * (hw - 0.012), CAR_H - 0.0245, mid_z), Vector3(0.024, 0.013, CAR_D), tbar, false)
	for z: float in [back + 0.012, -FRONT - 0.012]:
		Geo.box(root, Vector3(0, CAR_H - 0.0245, z), Vector3(CAR_W, 0.013, 0.024), tbar, false)
	Geo.box(root, Vector3(0, CAR_H + 0.04, (back - 0.02) * 0.5), Vector3(CAR_W + 0.12, 0.06, -back + 0.02), dark, false)   # the car's roof
	var dome := Geo.sphere(root, Vector3(-hw + 0.16, CAR_H - 0.03, -0.3), 0.05, Mats.std(Color(0.05, 0.05, 0.055), 0.15))
	dome.scale = Vector3(1, 0.6, 1)
	Geo.cyl(root, Vector3(-hw + 0.16, CAR_H - 0.022, -0.3), 0.062, 0.012, Mats.std(Color(0.78, 0.78, 0.76), 0.4))
	var lit_at := Vector3(-hw + tile.x * (lit.x + 0.5), CAR_H, back + tile.y * (lit.y + 0.5))
	var lamp := Geo.omni(root, lit_at + Vector3(0, -0.3, 0), LIGHT, 1.3, 4.6)
	lamp.light_volumetric_fog_energy = 0.0
	lamp.light_specular = 0.55
	var low := Geo.omni(root, Vector3(0, 0.9, mid_z + 0.3), LIGHT, 0.3, 3.0)
	low.light_volumetric_fog_energy = 0.0
	low.light_specular = 0.0
	out.lights = [lamp, low]
	out.glow = glow
	# the car's own reflections for its steel and its floor (Lift turns it on while you are in or near)
	var probe := ReflectionProbe.new()
	probe.size = Vector3(CAR_W, CAR_H, CAR_D)
	probe.box_projection = true
	probe.interior = true
	probe.update_mode = ReflectionProbe.UPDATE_ALWAYS
	probe.max_distance = 5.0
	probe.intensity = 1.0
	probe.visible = false
	root.add_child(probe)
	probe.position = Vector3(0, CAR_H * 0.5, mid_z)
	out.probe = probe
	# --- the display over the door: red dots on black in a steel frame (Led)
	var scr := Node3D.new()
	root.add_child(scr)
	scr.position = Vector3(0, OPEN_H + 0.2, -0.08)
	scr.rotation.y = PI
	Geo.box(scr, Vector3(0, 0, 0.011), Vector3(0.48, 0.15, 0.022), trim, false)
	Geo.box(scr, Vector3(0, 0, 0.0225), Vector3(0.44, 0.115, 0.002), dark, false)
	out.screen = _led(scr, Vector3(0, 0, 0.0237), 32, 9, 0.0127)
	out.screen.set_text(floor_name(floor_no), "")
	# --- the button panel right of the door (-X; it faces into the car): black screen, floor buttons with light rings
	var cop := Node3D.new()
	root.add_child(cop)
	cop.position = Vector3(-(ow + 0.24), 1.32, -0.08)
	cop.rotation.y = PI
	Geo.box(cop, Vector3(0, 0, 0.006), Vector3(0.17, 1.02, 0.012), trim_v, false)
	Geo.box(cop, Vector3(0, 0.42, 0.0125), Vector3(0.13, 0.085, 0.002), dark, false)
	out.display = _led(cop, Vector3(0, 0.42, 0.0137), 26, 9, 0.0046)
	out.display.set_text(floor_name(floor_no), "")
	var lamps := {}
	var buttons := {}
	var btn_m := _plate(inv, 3, 11.0, 1.05, 0.24, 0.0)
	btn_m.set_shader_parameter("metallic_v", 0.35)
	btn_m.set_shader_parameter("scratch", 0.0)
	for k in BUTTONS.size():
		var f: int = BUTTONS[k]
		var y := 0.27 - k * 0.1
		var lm := _ring(cop, Vector3(0, y, 0.0125), 0.034)
		var c := Geo.cyl(cop, Vector3(0, y, 0.016), 0.025, 0.008, btn_m)
		c.rotation.x = PI / 2
		var lb := Geo.label(cop, floor_name(f), Vector3(0, y, 0.0203), 0.0, 40 if f > 0 else 34, Color(0.08, 0.08, 0.08), 0.0011, false, "sign")
		lb.set_meta("no_fit", true)
		lamps[f] = lm
		var b := Interactable.create(cop, Vector3(0, y, 0.06), Vector3(0.17, 0.09, 0.12), "", Callable())
		b.press_sound = ""
		buttons[f] = b
	out.go_lamps = lamps
	out.buttons = buttons
	for b: Array in [[-0.045, -0.26, "◀▶"], [0.045, -0.26, "▶◀"]]:
		_ring(cop, Vector3(b[0], b[1], 0.0125), 0.03)
		var r := Geo.cyl(cop, Vector3(b[0], b[1], 0.016), 0.022, 0.008, btn_m)
		r.rotation.x = PI / 2
		var lb := Geo.label(cop, b[2], Vector3(b[0], b[1], 0.0203), 0.0, 32, Color(0.08, 0.08, 0.08), 0.0009, false, "sign")
		lb.set_meta("no_fit", true)
	var bell := Geo.cyl(cop, Vector3(0, -0.37, 0.016), 0.024, 0.01, Mats.std(Color(0.85, 0.65, 0.1), 0.4))
	bell.rotation.x = PI / 2
	_ring(cop, Vector3(0, -0.37, 0.0125), 0.033)
	var key := Geo.cyl(cop, Vector3(0, -0.45, 0.0135), 0.012, 0.004, dark)         # the fireman's key switch
	key.rotation.x = PI / 2
	out.open = Interactable.create(cop, Vector3(0, -0.3, 0.06), Vector3(0.17, 0.16, 0.12), "문 열기", Callable())
	(out.open as Interactable).press_sound = ""
	out.go = buttons[other_floor] if buttons.has(other_floor) else buttons[1]      # the other landing's floor
	var plate := Geo.label(root, "정원 15인  1000kg", Vector3(-(ow + 0.24), 1.92, -0.0935), PI, 28, Color(0.12, 0.12, 0.12), 0.0011, false, "print")
	plate.set_meta("no_fit", true)
	# --- the wall phone left of the door (+X), its cord coiled down
	var ph := Node3D.new()
	root.add_child(ph)
	ph.position = Vector3(ow + 0.32, 1.33, -0.08)
	ph.rotation.y = PI
	var phone_m := Mats.std(Color(0.035, 0.037, 0.04), 0.4)
	Geo.box(ph, Vector3(0, 0, 0.025), Vector3(0.105, 0.21, 0.05), phone_m, false)
	Geo.box(ph, Vector3(0, 0, 0.0505), Vector3(0.095, 0.2, 0.002), Mats.std(Color(0.06, 0.062, 0.066), 0.25), false)
	for i in 3:
		Geo.box(ph, Vector3(0, -0.02 - i * 0.016, 0.052), Vector3(0.018, 0.009, 0.004), Mats.std(Color(0.5, 0.52, 0.52), 0.35), false)
	for gx in 4:
		for gy in 3:
			Geo.box(ph, Vector3(-0.024 + gx * 0.016, 0.06 + gy * 0.014, 0.052), Vector3(0.006, 0.006, 0.002), Mats.std(Color(0.01, 0.01, 0.01), 0.8), false)
	var cord := Mats.std(Color(0.02, 0.02, 0.022), 0.5)
	for i in 34:
		var a := i * 1.1
		Geo.sphere(ph, Vector3(cos(a) * 0.011, -0.115 - i * 0.0125, 0.03 + sin(a) * 0.011), 0.0045, cord)
	# --- the mirror on the left wall (+X): a real reflection, in a brushed steel frame
	var mz0 := -0.42
	var mz1 := back + 0.14
	var my0 := 0.98
	var my1 := 2.2
	var mc := Vector3(hw - 0.006, (my0 + my1) * 0.5, (mz0 + mz1) * 0.5)
	var msize := Vector2(mz0 - mz1, my1 - my0)
	var mirror := Mirror.create(root, Transform3D(Basis(Vector3.UP, -PI / 2), mc), msize, Geo.VIS_SEALED)
	out.mirror = mirror
	glass_list.append(mirror.glass)
	glass_list.append(Geo.box(root, Vector3(hw - 0.003, mc.y, mc.z), Vector3(0.004, msize.y + 0.01, msize.x + 0.01), Mats.std(Color(0.02, 0.02, 0.02), 0.6), false))  # backing
	var fw := 0.05
	for e: Array in [[Vector3(hw - 0.012, my1 + fw * 0.5, mc.z), Vector3(0.024, fw, msize.x + fw * 2.0), trim],
			[Vector3(hw - 0.012, my0 - fw * 0.5, mc.z), Vector3(0.024, fw, msize.x + fw * 2.0), trim],
			[Vector3(hw - 0.012, mc.y, mz0 + fw * 0.5), Vector3(0.024, msize.y, fw), trim_v],
			[Vector3(hw - 0.012, mc.y, mz1 - fw * 0.5), Vector3(0.024, msize.y, fw), trim_v]]:
		glass_list.append(Geo.box(root, e[0], e[1], e[2], false))
	# --- handrails: round tubes on brackets, their ends turned into the wall
	for sx: float in [-1.0, 1.0]:
		_rail(root, Vector3(sx * (hw - 0.06), 0.9, -0.36), Vector3(sx * (hw - 0.06), 0.9, back + 0.24), Vector3(sx, 0, 0), rail_m)
	_rail(root, Vector3(-hw + 0.24, 0.9, back + 0.06), Vector3(hw - 0.24, 0.9, back + 0.06), Vector3(0, 0, -1), rail_m)
	# --- the right wall (-X): the floor lamps' column by the front corner, the escape box, a framed notice
	var col := Node3D.new()
	root.add_child(col)
	col.position = Vector3(-hw, 1.45, -0.22)
	col.rotation.y = PI / 2
	Geo.box(col, Vector3(0, 0, 0.005), Vector3(0.07, 0.62, 0.01), trim_v, false)
	var pos_lamps := {}
	for k in BUTTONS.size():
		var f: int = BUTTONS[k]
		var y := 0.22 - k * 0.11
		pos_lamps[f] = _ring(col, Vector3(0, y, 0.0105), 0.016)
		var lb := Geo.label(col, floor_name(f), Vector3(0, y - 0.033, 0.0105), 0.0, 22, Color(0.2, 0.2, 0.2), 0.0009, false, "sign")
		lb.set_meta("no_fit", true)
	out.pos_lamps = pos_lamps
	out.escape = _build_escape(root, Vector3(-hw, 1.42, -0.66), PI / 2)
	var nb := Node3D.new()
	root.add_child(nb)
	nb.position = Vector3(-hw, 1.5, -1.38)
	nb.rotation.y = PI / 2
	var white := Mats.std(Color(0.86, 0.88, 0.86), 0.35)
	var fr := Vector2(0.66, 0.92)
	for e: Array in [[Vector3(0, fr.y * 0.5 - 0.03, 0.012), Vector3(fr.x, 0.06, 0.024)], [Vector3(0, -fr.y * 0.5 + 0.03, 0.012), Vector3(fr.x, 0.06, 0.024)],
			[Vector3(fr.x * 0.5 - 0.03, 0, 0.012), Vector3(0.06, fr.y - 0.12, 0.024)], [Vector3(-fr.x * 0.5 + 0.03, 0, 0.012), Vector3(0.06, fr.y - 0.12, 0.024)]]:
		Geo.box(nb, e[0], e[1], white, false)
	Geo.box(nb, Vector3(0, 0, 0.006), Vector3(fr.x - 0.12, fr.y - 0.12, 0.012), Mats.std(Color(0.035, 0.045, 0.085), 0.6), false)
	var blocks := [[0.0, 0.2, Color(0.2, 0.3, 0.8)], [0.02, 0.17, Color(0.85, 0.2, 0.5)], [-0.01, 0.14, Color(0.9, 0.85, 0.2)],
			[0.01, 0.11, Color(0.2, 0.7, 0.3)], [-0.012, 0.08, Color(0.25, 0.55, 0.2)], [0.012, 0.05, Color(0.9, 0.25, 0.15)],
			[0.0, 0.02, Color(0.15, 0.3, 0.85)], [0.02, -0.01, Color(0.2, 0.35, 0.9)]]
	for bl: Array in blocks:
		Geo.box(nb, Vector3(bl[0], bl[1], 0.013), Vector3(0.026, 0.022, 0.002), Mats.emissive(bl[2], 0.25, bl[2]), false)
	var cover := Mats.std(Color(0.1, 0.12, 0.12, 0.12), 0.05)
	cover.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Geo.box(nb, Vector3(0, 0, 0.0245), Vector3(fr.x - 0.12, fr.y - 0.12, 0.002), cover, false)   # its glass
	# --- haze clear of the car (it would be lit by whatever stands round it), its own small room's reverb
	var clear := FogVolume.new()
	clear.size = Vector3(CAR_W, CAR_H, CAR_D)
	var fm := FogMaterial.new()
	fm.density = -1.0
	clear.material = fm
	root.add_child(clear)
	clear.position = Vector3(0, CAR_H * 0.5, mid_z)
	_reverb(root, Vector3(0, CAR_H * 0.5, mid_z), Vector3(CAR_W, CAR_H, CAR_D), "RevTight", 0.22)
	# --- the car's door: centre-opening, the two leaves sliding apart behind the returns
	var leaves: Array[Node3D] = []
	for k in 2:
		var lf := Node3D.new()
		root.add_child(lf)
		lf.position = Vector3(_leaf_x(k, false), 0, CAR_LEAF_Z[k])
		Geo.box(lf, Vector3(0, OPEN_H * 0.5, 0), Vector3(LEAF_W, OPEN_H, 0.02), _leaf_plate(leaf_m, k, OPEN_H * 0.5), false)
		var s := -1.0 if k == 0 else 1.0
		Geo.box(lf, Vector3(-s * (LEAF_W * 0.5 - 0.004), OPEN_H * 0.5, -0.0115), Vector3(0.008, OPEN_H - 0.1, 0.003), Mats.std(Color(0.12, 0.12, 0.12), 0.8), false)   # its rubber edge, where they meet
		leaves.append(lf)
	out.leaves = leaves
	out.block = Geo.blocker(root, Vector3(0, OPEN_H * 0.5, 0.04), Vector3(OPEN_W, OPEN_H, 0.12))
	out.glass_list = glass_list


## A brushed steel for the car (lift_steel.gdshader in its space `inv`): grain along `axis` (0 x, 1 y, 2 z).
static func _steel(inv: Transform3D, axis: int, seed_v: float, shade := 0.8, rough := 0.3, grime_v := 0.5) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/lift_steel.gdshader")
	m.set_shader_parameter("car_inv", inv)
	m.set_shader_parameter("brush_axis", axis)
	m.set_shader_parameter("seed", seed_v)
	m.set_shader_parameter("base_color", Color(0.6, 0.62, 0.62) * shade / 0.8)
	m.set_shader_parameter("roughness_v", rough)
	m.set_shader_parameter("grime", grime_v)
	return m


## The user's brushed-steel sheet (2026-12-10, a photo: "엘베 텍스처 이걸로 해줘", then "철창 텍스처도 엘베랑 똑같이해줘.
## 아 엘베문 텍스처도"): neutral mid grey, fine hairlines running sideways (`axis` 3) with longer brighter ones among
## them, broad soft light and dark bands across them like the light on the sheet, hardly any smudges or grime. The car,
## its doors and the landings' frames and doors, and the stairs' iron gate (StairCore) all use it. `metal`: how
## metallic (the car has its own reflection probe; outside there is nothing for it to reflect, so the landing and the
## gate keep the pattern in the colour, `metal` low). `inv`: the space the pattern runs in (the car's, the landing's).
static func _plate(inv: Transform3D, axis: int, seed_v: float, shade := 0.8, rough := 0.3, grime_v := 0.5, metal := 0.6) -> ShaderMaterial:
	var m := _steel(inv, axis, seed_v, shade, rough, grime_v * 0.35)
	m.set_shader_parameter("base_color", Color(0.6, 0.6, 0.6) * shade / 0.8)
	m.set_shader_parameter("metallic_v", metal)
	m.set_shader_parameter("hair", 0.5)
	m.set_shader_parameter("streaks", 1.0)
	m.set_shader_parameter("bands", 0.58)
	m.set_shader_parameter("band_size", 0.5)
	m.set_shader_parameter("smudge", 0.15)
	m.set_shader_parameter("scratch", 0.12)
	# then the user's photo of brushed stainless lift doors over all of it (2026-12-13: "엘베 텍스처 이걸로 해줘 좋다")
	m.set_shader_parameter("photo_tex", load(PHOTO_STEEL))
	m.set_shader_parameter("photo", 1.0)
	m.set_shader_parameter("hair", 0.0)
	m.set_shader_parameter("streaks", 0.0)
	m.set_shader_parameter("bands", 0.0)
	m.set_shader_parameter("scratch", 0.0)
	return m


## A brushed steel for the gate and anything else outside the car: the sheet with little metalness, in `space`'s frame.
## (The landing's frame and doors as the car's own sheet, the user: "엘베 그 밖에 문틀까지 엘베 텍스처랑 같게 해줘" — a
## little brighter to make up for the reflections they cannot have.)
static func plate_outside(space: Node3D, seed_v: float, axis := 3, shade := 1.0) -> ShaderMaterial:
	return _plate(space.global_transform.affine_inverse(), axis, seed_v, shade, 0.3, 0.25, 0.3)


## The same, riding on a part that moves (the stairs' gate leaf as it swings): the pattern in each mesh's own space.
static func plate_moving(seed_v: float, axis := 3, shade := 0.86) -> ShaderMaterial:
	var m := _plate(Transform3D.IDENTITY, axis, seed_v, shade, 0.34, 0.25, 0.18)
	m.set_shader_parameter("local_space", true)
	return m


static var _floor_m: StandardMaterial3D


static func _cached_floor() -> StandardMaterial3D:
	if _floor_m == null:
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(FLOOR_PHOTO)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE / FLOOR_TILE
		m.roughness = 0.42
		m.metallic_specular = 0.55
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_floor_m = m
	return _floor_m


## A door leaf's own copy of the sheet `m`: the pattern rides on the leaf as it slides (its mesh space, raised by `up`
## so the height still counts from the floor), each leaf its own stretch of the sheet (`k`).
static func _leaf_plate(m: ShaderMaterial, k: int, up: float) -> ShaderMaterial:
	var c := m.duplicate() as ShaderMaterial
	c.set_shader_parameter("local_space", true)
	c.set_shader_parameter("local_offset", Vector3(k * 1.7, up, 0.0))
	return c


## A light ring round a button (`r` its outer radius), facing +Z in `parent`: its material, dim until lit (_lamp).
static func _ring(parent: Node3D, at: Vector3, r: float) -> StandardMaterial3D:
	var t := TorusMesh.new()
	t.inner_radius = r * 0.87
	t.outer_radius = r
	t.rings = 24
	t.ring_segments = 8
	var mi := MeshInstance3D.new()
	mi.mesh = t
	var m := Mats.emissive(LED, RING_OFF, Color(0.22, 0.06, 0.05))
	m.set_meta("off_energy", RING_OFF)
	mi.material_override = m
	parent.add_child(mi)
	mi.position = at
	mi.rotation.x = PI / 2
	mi.scale = Vector3(1, 0.35, 1)
	return m


## A round handrail from `a` to `b` (on the wall whose outward normal is `out_n`) on brackets, its ends turned back
## into the wall.
static func _rail(root: Node3D, a: Vector3, b: Vector3, out_n: Vector3, mat: Material) -> void:
	var r := 0.019
	var ln := a.distance_to(b)
	var mid := (a + b) * 0.5
	var t := Geo.cyl(root, mid, r, ln, mat, false)
	t.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
	var gap := 0.06 - 0.0
	for p: Vector3 in [a, b]:
		var s := Geo.sphere(root, p, r, mat)
		var stub := Geo.cyl(root, p + out_n * gap * 0.5, r, gap, mat, false)
		stub.basis = Basis(Quaternion(Vector3.UP, out_n))
		s.name = "RailEnd"
	for k in 3:
		var p := a.lerp(b, (k + 0.5) / 3.0)
		var br := Geo.cyl(root, p + out_n * gap * 0.5, 0.008, gap, mat, false)
		br.basis = Basis(Quaternion(Vector3.UP, out_n))
		var rose := Geo.cyl(root, p + out_n * (gap - 0.004), 0.024, 0.008, mat, false)
		rose.basis = Basis(Quaternion(Vector3.UP, out_n))


## A red dot-matrix display (the car's floor screen over the door and on its panel, as in the user's photo): a grid
## of round LEDs drawn by a shader from a tiny image, one texel a dot, each character a 5 x 7 glyph (GLYPHS).
class Led:
	var img: Image
	var tex: ImageTexture
	var mat: ShaderMaterial
	var cols := 0
	var rows := 0
	var text := ""
	var arrow := ""

	func set_text(digit: String, arr: String) -> void:
		text = digit
		arrow = arr
		img.fill(Color.BLACK)
		var glyphs: Array = []
		if arr != "":
			glyphs.append(arr)
		for ch in digit:
			glyphs.append(ch)
		var w := 0
		for i in glyphs.size():
			w += 5 + (1 if i > 0 else 0) + (1 if i == 1 and arr != "" else 0)
		var x := floori((cols - w) * 0.5)
		var y0 := floori((rows - 7) * 0.5)
		for i in glyphs.size():
			if i > 0:
				x += 1 + (1 if i == 1 and arr != "" else 0)
			var g: Array = Lift.GLYPHS.get(glyphs[i], Lift.GLYPHS[" "])
			for r in 7:
				var line: String = g[r]
				for c in 5:
					if line[c] == "#" and x + c >= 0 and x + c < cols:
						img.set_pixel(x + c, y0 + r, Color.WHITE)
			x += 5
		tex.update(img)

const LED_SHADER := """
shader_type spatial;
render_mode cull_back;
uniform sampler2D dots : filter_nearest;
uniform vec2 grid = vec2(32.0, 9.0);
uniform vec3 on_color : source_color = vec3(1.0, 0.16, 0.12);
uniform float energy = 5.0;
void fragment() {
	vec2 g = UV * grid;
	vec2 cell = floor(g);
	vec2 f = fract(g) - 0.5;
	float r = length(f);
	float dot_m = 1.0 - smoothstep(0.3, 0.42, r);
	float lit = texture(dots, (cell + 0.5) / grid).r;
	vec3 off_c = vec3(0.07, 0.012, 0.012);
	EMISSION = mix(off_c * 0.25, on_color * energy, lit) * dot_m;
	ALBEDO = mix(vec3(0.012), vec3(0.06, 0.02, 0.02), dot_m);
	ROUGHNESS = 0.12;
	SPECULAR = 0.6;
}
"""

const GLYPHS := {
	" ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
	"0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
	"1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
	"2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
	"3": ["#####", "...#.", "..#..", "...#.", "....#", "#...#", ".###."],
	"4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
	"5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
	"6": ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
	"7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
	"8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
	"9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
	"B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
	"-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
	"?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
	"▲": ["..#..", ".###.", "#####", "..#..", "..#..", "..#..", "..#.."],
	"▼": ["..#..", "..#..", "..#..", "..#..", "#####", ".###.", "..#.."],
}


## A dot-matrix display `cols` x `rows` dots `pitch` apart, its face at `at` in `parent` facing +Z.
static func _led(parent: Node3D, at: Vector3, cols: int, rows: int, pitch: float) -> Led:
	var led := Led.new()
	led.cols = cols
	led.rows = rows
	led.img = Image.create(cols, rows, false, Image.FORMAT_L8)
	led.tex = ImageTexture.create_from_image(led.img)
	var sh := Shader.new()
	sh.code = LED_SHADER
	led.mat = ShaderMaterial.new()
	led.mat.shader = sh
	led.mat.set_shader_parameter("dots", led.tex)
	led.mat.set_shader_parameter("grid", Vector2(cols, rows))
	led.mat.set_shader_parameter("on_color", LED)
	var q := QuadMesh.new()
	q.size = Vector2(cols * pitch, rows * pitch)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = led.mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.position = at
	return led


## Where door leaf `k` (0 on the -X side, 1 on +X) stands shut or open: shut the two meet in the middle, their outer
## edges 2 cm behind the jambs; open each has slid away to its own side, its inner edge just behind the jamb.
static func _leaf_x(k: int, open: bool) -> float:
	var s := -1.0 if k == 0 else 1.0
	if open:
		return s * (OPEN_W * 0.5 + 0.01 + LEAF_W * 0.5)
	return s * LEAF_W * 0.5


## The emergency escape device (user: "비상탈출장치(상자안에 레버)"; then, 2026-12-08: "엘베 고장나면 플레이어가
## 비상탈출용 망치 집어서 비상레버 상자 부순다음에 레버 내리는걸로"): a red steel box on one of the car's walls (`at`,
## turned `rot_y`: -PI/2 faces -X, PI/2 faces +X; the car has it on its right-hand wall by the front corner) with a
## glass front in its frame — break it, then pull the lever inside down — and beside it the escape hammer in its clip
## (Hammer). Its [E]s are off until a story wants them. Returns {root, glass (the pane, with its sticker), crack (the
## web of cracks over it, hidden: escape_crack), teeth (what is left in the frame once it is broken, hidden), lever
## (pulled to +rotation.x), lever_use, glass_use, hammer (the one in the clip), hammer_use}.
const ESC_W := 0.34
const ESC_H := 0.44
const ESC_D := 0.1
const ESC_PANE := Rect2(-0.14, -0.185, 0.28, 0.295)     # the glass in the box's face (x, y)
const ESC_LEVER_DOWN := 1.75                            # the lever pulled down: out and down through the broken front (rotation.x)


static func _build_escape(root: Node3D, at: Vector3, rot_y := -PI / 2) -> Dictionary:
	var h := Node3D.new()
	h.name = "EscapeBox"
	root.add_child(h)
	h.position = at
	h.rotation.y = rot_y
	var red := Mats.std(Color(0.62, 0.07, 0.05), 0.45)
	var inside := Mats.std(Color(0.16, 0.16, 0.17), 0.6)
	var chrome := Mats.std(Color(0.72, 0.72, 0.7), 0.3)
	var w := ESC_W
	var ht := ESC_H
	var d := ESC_D
	var pane := ESC_PANE
	# the box: a back and four sides
	Geo.box(h, Vector3(0, 0, 0.005), Vector3(w - 0.004, ht - 0.004, 0.01), inside, false)
	for sx: float in [-1.0, 1.0]:
		Geo.box(h, Vector3(sx * (w * 0.5 - 0.006), 0, d * 0.5), Vector3(0.012, ht, d), red, false)
	for sy: float in [-1.0, 1.0]:
		Geo.box(h, Vector3(0, sy * (ht * 0.5 - 0.006), d * 0.5 + 0.001), Vector3(w - 0.024, 0.012, d - 0.002), red, false)
	# its face: a frame round the glass, deep at the top for the name
	var top := ht * 0.5 - pane.end.y
	var fz := d + 0.006
	Geo.box(h, Vector3(0, pane.end.y + top * 0.5, fz), Vector3(w, top, 0.012), red, false)
	Geo.box(h, Vector3(0, (-ht * 0.5 + pane.position.y) * 0.5, fz), Vector3(w, pane.position.y + ht * 0.5, 0.012), red, false)
	for sx: float in [-1.0, 1.0]:
		Geo.box(h, Vector3(sx * (pane.end.x + (w * 0.5 - pane.end.x) * 0.5), pane.get_center().y, fz), Vector3(w * 0.5 - pane.end.x, pane.size.y, 0.012), red, false)
	Equipment._plate(h, "비상탈출장치\nEMERGENCY", Vector3(0, pane.end.y + top * 0.5, fz + 0.006 + 0.013), Vector2(0.28, top - 0.024), "plate_white", Color(0.6, 0.05, 0.04), 30)
	# inside: the lever on its pivot right of the middle (it stands up; pulled, it swings out and down), a yellow
	# sticker left of it
	Equipment._plate(h, "레버를\n내리십시오", Vector3(-0.075, 0.0, 0.011 + 0.013), Vector2(0.11, 0.075), "sticker_yellow", Color(0.08, 0.07, 0.05), 26)
	Geo.box(h, Vector3(0.05, -0.12, 0.03), Vector3(0.07, 0.05, 0.04), chrome, false)
	var lever := Node3D.new()
	lever.name = "Lever"
	h.add_child(lever)
	lever.position = Vector3(0.05, -0.12, 0.05)
	Geo.box(lever, Vector3(0, 0.085, 0), Vector3(0.022, 0.17, 0.022), chrome, false)
	var grip := Geo.cyl(lever, Vector3(0, 0.17, 0), 0.019, 0.12, Mats.std(Color(0.85, 0.12, 0.08), 0.4))
	grip.rotation.z = PI / 2
	# the glass in the frame, a white sticker on it; the cracks over it, and what stays in the frame, both hidden
	var glass_m := Mats.std(Color(0.72, 0.84, 0.84, 0.16), 0.04)
	glass_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_m.metallic_specular = 0.85
	var glass := Geo.box(h, Vector3(pane.get_center().x, pane.get_center().y, d + 0.003), Vector3(pane.size.x + 0.004, pane.size.y + 0.004, 0.003), glass_m, false)
	glass.name = "Glass"
	var stk := Geo.label(glass, "비상시 망치로\n유리를 깨십시오", Vector3(0, -pane.size.y * 0.5 + 0.055, 0.0018), 0.0, 22, Color(0.96, 0.96, 0.94), 0.0011, false, "print")
	Geo.fit(stk, pane.size.x - 0.06, 0.05)
	var crack := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = pane.size
	crack.mesh = q
	var cm := ShaderMaterial.new()
	cm.shader = load("res://shaders/glass_crack.gdshader")
	cm.set_shader_parameter("size", pane.size)
	cm.set_shader_parameter("seed", 3.0 + at.z)
	crack.material_override = cm
	crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glass.add_child(crack)
	crack.position = Vector3(0, 0, 0.0022)
	crack.visible = false
	var teeth := _glass_teeth(h, pane, d + 0.003, glass_m)
	teeth.visible = false
	# the hammer in its clip on the wall beside the box (toward the car's back)
	var clip := Node3D.new()
	clip.name = "HammerClip"
	h.add_child(clip)
	clip.position = Vector3(w * 0.5 + 0.1, 0.0, 0.0)
	var white := Mats.std(Color(0.9, 0.9, 0.88), 0.5)
	var dark := Mats.std(Color(0.12, 0.12, 0.13), 0.5)
	Geo.box(clip, Vector3(0, -0.01, 0.006), Vector3(0.07, 0.34, 0.012), white, false)
	for cy: float in [-0.07, 0.04]:
		Geo.box(clip, Vector3(0, cy, 0.026), Vector3(0.046, 0.018, 0.03), dark, false)
	var cl := Geo.label(clip, "비상망치", Vector3(0, -0.15, 0.0125), 0.0, 22, Color(0.75, 0.06, 0.04), 0.0011, false, "print")
	Geo.fit(cl, 0.058, 0.022)
	var hammer := Hammer.model(clip)
	hammer.position = Vector3(0, -0.125, 0.03)
	hammer.rotation.y = PI / 2                          # (its points along the wall)
	var glass_use := Interactable.create(h, Vector3(pane.get_center().x, pane.get_center().y, d + 0.05), Vector3(pane.size.x, pane.size.y, 0.1), "유리 깨기", Callable())
	glass_use.press_sound = ""
	glass_use.enabled = false
	glass_use.collision_layer = 0
	var lever_use := Interactable.create(h, Vector3(0.03, -0.04, 0.09), Vector3(0.2, 0.28, 0.12), "레버 내리기", Callable())
	lever_use.press_sound = ""
	lever_use.enabled = false
	lever_use.collision_layer = 0
	var hammer_use := Interactable.create(clip, Vector3(0, 0.0, 0.05), Vector3(0.12, 0.32, 0.1), "비상 망치 집기", Callable())
	hammer_use.press_sound = ""
	hammer_use.enabled = false
	hammer_use.collision_layer = 0
	return {"root": h, "glass": glass, "crack": crack, "teeth": teeth, "lever": lever, "lever_use": lever_use,
		"glass_use": glass_use, "hammer": hammer, "hammer_use": hammer_use, "broken": false}


## What stays in the frame of a broken pane: jagged teeth along its four edges, pointing in (one mesh, in the plane z).
static func _glass_teeth(parent: Node3D, pane: Rect2, z: float, mat: Material) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 417
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3(0, 0, 1))
	var edges := [[pane.position, Vector2(1, 0), Vector2(0, 1), pane.size.x], [Vector2(pane.end.x, pane.position.y), Vector2(0, 1), Vector2(-1, 0), pane.size.y],
		[pane.end, Vector2(-1, 0), Vector2(0, -1), pane.size.x], [Vector2(pane.position.x, pane.end.y), Vector2(0, -1), Vector2(1, 0), pane.size.y]]
	for e: Array in edges:
		var o: Vector2 = e[0]
		var along: Vector2 = e[1]
		var inward: Vector2 = e[2]
		var ln: float = e[3]
		var s := rng.randf_range(0.0, 0.04)
		while s < ln - 0.02:
			var wd := rng.randf_range(0.025, 0.07)
			var s1 := minf(s + wd, ln)
			var peak := lerpf(s, s1, rng.randf_range(0.25, 0.75))
			var depth := rng.randf_range(0.012, 0.05) if rng.randf() < 0.75 else rng.randf_range(0.06, 0.09)
			var a := o + along * s
			var b := o + along * s1
			var c := o + along * peak + inward * depth
			for v: Vector2 in [a, b, c]:
				st.add_vertex(Vector3(v.x, v.y, z))
			s = s1 + (rng.randf_range(0.0, 0.03) if rng.randf() < 0.35 else 0.0)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
	m.albedo_color.a = 0.3
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## The pane struck once: the web of cracks shows (the glass stays).
static func escape_crack(esc: Dictionary) -> void:
	(esc.crack as Node3D).visible = true


## The pane gone: the glass and its cracks vanish, jagged teeth stay in the frame, and the pieces fall to the car's
## floor (`animate`: tumbling down out of the frame; else already lying there — Wake, the car as it was left).
static func escape_shatter(esc: Dictionary, animate := true) -> void:
	esc.broken = true
	var h: Node3D = esc.root
	var glass: MeshInstance3D = esc.glass
	glass.visible = false
	(esc.teeth as Node3D).visible = true
	var car := h.get_parent() as Node3D
	var rng := RandomNumberGenerator.new()
	rng.seed = 92
	var m := (glass.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
	m.albedo_color.a = 0.34
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var floor_y := 0.004
	for k in 22:
		var sz := rng.randf_range(0.012, 0.045) if k > 4 else rng.randf_range(0.04, 0.07)
		var tri := ArrayMesh.new()
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		var a0 := rng.randf_range(0.0, TAU)
		var pts := PackedVector3Array()
		for j in 3:
			var aj := a0 + TAU * j / 3.0 + rng.randf_range(-0.5, 0.5)
			pts.append(Vector3(cos(aj), 0.0, sin(aj)) * sz * rng.randf_range(0.5, 1.0))
		arr[Mesh.ARRAY_VERTEX] = pts
		arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP])
		tri.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = tri
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = glass.layers
		car.add_child(mi)
		# from somewhere in the pane, out and down to the floor in front of the box (its face is +Z)
		var from := h.transform * Vector3(rng.randf_range(ESC_PANE.position.x, ESC_PANE.end.x), rng.randf_range(ESC_PANE.position.y, ESC_PANE.end.y), ESC_D)
		var land := h.transform * Vector3(rng.randf_range(-0.25, 0.25), 0.0, rng.randf_range(0.08, 0.55))
		land.y = floor_y + k * 0.0004
		var rest := Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(0.0, TAU), rng.randf_range(-0.05, 0.05))
		if not animate:
			mi.position = land
			mi.rotation = rest
			continue
		mi.position = from
		mi.rotation = Vector3(rng.randf_range(-PI, PI), rng.randf_range(-PI, PI), rng.randf_range(-PI, PI))
		var t := rng.randf_range(0.3, 0.5)
		var tw := mi.create_tween().set_parallel(true)
		tw.tween_property(mi, "position:x", land.x, t)
		tw.tween_property(mi, "position:z", land.z, t)
		tw.tween_property(mi, "position:y", land.y, t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(mi, "rotation", rest, t)


## The lever pulled down (`animate`: hard, in a fifth of a second).
static func escape_pull(esc: Dictionary, animate := true) -> void:
	var lever: Node3D = esc.lever
	if animate:
		lever.create_tween().tween_property(lever, "rotation:x", ESC_LEVER_DOWN, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	else:
		lever.rotation.x = ESC_LEVER_DOWN


## The car's escape box as the prologue left it (Wake): the glass broken and lying on the floor, the lever down, the
## hammer gone from its clip.
static func escape_as_left(esc: Dictionary) -> void:
	escape_shatter(esc, false)
	escape_pull(esc, false)
	(esc.hammer as Node3D).visible = false


static func _reverb(parent: Node3D, center: Vector3, size: Vector3, bus: String, amount: float) -> void:
	var a := Area3D.new()
	a.collision_layer = Geo.LAYER_AUDIO
	a.collision_mask = 0
	a.monitoring = false
	a.reverb_bus_enabled = true
	a.reverb_bus_name = bus
	a.reverb_bus_amount = amount
	a.reverb_bus_uniformity = 0.5
	a.priority = 5.0
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	a.add_child(cs)
	parent.add_child(a)
	a.position = center


## Moves the player from one copy of a room to the other (`from` / `to`: the same frame in each, global): the same
## spot, heading, pitch and pace relative to the room.
static func carry(p: Player, from: Transform3D, to: Transform3D) -> void:
	var m := to * from.affine_inverse()
	var fwd := m.basis * (-p.camera.global_basis.z)
	var v := p.velocity
	var mv := p.move_vel
	var fl: Basis = p._fl_target
	p.teleport(Transform3D(Basis(), m * p.global_position))
	p.set_look(atan2(-fwd.x, -fwd.z), asin(clampf(fwd.y, -1.0, 1.0)))
	p.velocity = m.basis * v
	p.move_vel = m.basis * mv
	p._fl_target = m.basis * fl
	p.flashlight.global_basis = p._fl_target


# --------------------------------------------------------------------------------------------
func _player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player


## The player in car `i`'s own space (its frame), or INF far away when there is no player.
func _local(i: int) -> Vector3:
	var p := _player()
	if p == null:
		return Vector3.INF
	return (cars[i].root as Node3D).global_transform.affine_inverse() * p.global_position


func is_inside(i: int) -> bool:
	return _in_car(_local(i))


## A point (global) inside car `i`.
func holds(i: int, p: Vector3) -> bool:
	return _in_car((cars[i].root as Node3D).global_transform.affine_inverse() * p)


func _in_car(q: Vector3) -> bool:
	return absf(q.x) < CAR_W * 0.5 and q.z < -0.3 and q.z > -FRONT - CAR_D - 0.1 and q.y > -0.5 and q.y < CAR_H


## Someone standing in car `i`'s doorway (between the car and the landing): its doors will not shut on them.
func _in_doorway(i: int) -> bool:
	var q := _local(i)
	var wt: float = cars[i].wall_t
	return absf(q.x) < OPEN_W * 0.5 + 0.3 and q.z > -0.4 and q.z < wt + GAP + 0.38 and q.y > -0.5 and q.y < 2.5


func _physics_process(delta: float) -> void:
	# inside a car the player is in neither floor's zone (the copies would differ): the lift is its own place
	var now := -1
	for i in cars.size():
		if is_inside(i):
			now = i
	if now != _inside:
		var p := _player()
		if p:
			if now >= 0:
				p.zone_override = "lift"
			elif p.zone_override == "lift":
				p.zone_override = "servicehall" if floors[_inside] == 4 else ""
		_inside = now
	_update_reflections()
	if doors_open and not busy:
		_idle += delta
		if _idle > IDLE_CLOSE and not _in_doorway(at):
			_idle = 0.0
			_close_idle()


func _close_idle() -> void:
	busy = true
	var ok := await _doors(at, false)
	busy = false
	if not ok:
		_idle = IDLE_CLOSE - 3.0


## The car standing at landing `i` with its doors open, at once (a story that starts as you step out of it).
func open_now(i: int) -> void:
	at = i
	_shown = floors[i]
	_display()
	var c := cars[i]
	for g: Array in [c.leaves, c.land_leaves]:
		for k in g.size():
			(g[k] as Node3D).position.x = _leaf_x(k, true)
	(c.block as StaticBody3D).collision_layer = 0
	doors_open = true
	_idle = 0.0


## Shuts the doors where the car stands (they reopen if someone is in the way).
func shut() -> void:
	if busy or not doors_open:
		return
	busy = true
	await _doors(at, false)
	busy = false


## The lift's power (the 4F power room's lift panel, PowerRoom): off, the call buttons only click and beep and every
## floor display is dark; on, it runs as usual.
func set_powered(on: bool) -> void:
	powered = on
	locked = not on
	for c: Dictionary in cars:
		for m: StandardMaterial3D in c.get("rings", []):
			m.set_meta("off_energy", RING_OFF if on else 0.0)
			m.emission_energy_multiplier = RING_OFF if on else 0.0
	_display()


## The call button at landing `i`.
func _call(i: int) -> void:
	if locked:
		Snd.play_at("button_press", (cars[i].call as Node3D).global_position, -6.0, 0.95, 3.0)
		Snd.play_at("beep_error", (cars[i].call as Node3D).global_position, -14.0, 1.0, 3.0)
		refused.emit(i)
		return
	_lamp(cars[i].call_lamp, true)
	Snd.play_at("button_press", (cars[i].call as Node3D).global_position, -6.0, 1.05, 3.0)
	if busy:
		return
	if at == i or cars.size() < 2:
		if not doors_open:
			busy = true
			_ding(i)
			await get_tree().create_timer(0.35).timeout
			await _doors(i, true)
			busy = false
		_lamp(cars[i].call_lamp, false)
		_idle = 0.0
		return
	busy = true
	await _run(i, false)
	busy = false


## A floor button inside: this floor opens the doors; a floor with a landing (4F, the airport's 2F and 1F, B1) rides
## there; a story's ride_hook takes any other; floors with no landing (3F) light a moment and go out.
func _press_floor(f: int) -> void:
	var btn := cars[at].buttons[f] as Node3D
	if locked:
		Snd.play_at("button_press", btn.global_position, -6.0, 0.95, 3.0)
		Snd.play_at("beep_error", btn.global_position, -14.0, 1.0, 3.0)
		refused.emit(at)
		return
	if f == floors[at]:
		_open_pressed()
		return
	if ride_hook.is_valid():
		Snd.play_at("button_press", btn.global_position, -6.0, 1.1, 3.0)
		if busy:
			return
		_go_lamps(f, true)
		busy = true
		if doors_open and not await _doors(at, false):
			busy = false
			_go_lamps(f, false)
			return
		ride_hook.call(f)
		return
	var to := floors.find(f)
	if to >= 0 and to != at:
		_go(to)
		return
	Snd.play_at("button_press", btn.global_position, -6.0, 1.1, 3.0)
	_go_lamps(f, true)
	await get_tree().create_timer(0.5).timeout
	_go_lamps(f, false)


## The story is done with the lift (ride_hook): it takes calls again.
func release() -> void:
	busy = false


## Whatever the car's displays (its floor screen over the door and the panel's) should read — a story's (the
## breakdown's scrambled numbers); _display() puts the floor back.
func show_text(digit: String, arrow := "") -> void:
	for c: Dictionary in cars:
		for led: Led in [c.display, c.screen]:
			led.set_text(digit, arrow)


## The car's light (both copies): its colour and how bright (1 = as built, 0 = out).
func car_light(color: Color, gain: float) -> void:
	for c: Dictionary in cars:
		var ls: Array = c.lights
		(ls[0] as OmniLight3D).light_color = color
		(ls[0] as OmniLight3D).light_energy = 1.3 * gain
		(ls[1] as OmniLight3D).light_color = color
		(ls[1] as OmniLight3D).light_energy = 0.25 * gain
		var g := c.glow as StandardMaterial3D
		g.emission = color
		g.emission_energy_multiplier = 1.7 * gain


## The car running (RUN_SOUND), faded to `db` (-60: off; RUN_GAIN is added to anything louder) over `time` s.
func motor_to(db: float, time: float, pitch := 1.0) -> void:
	if db > -59.0 and not _motor.playing:
		_motor.volume_db = -60.0
		_motor.play(randf_range(0.0, RUN_LEN - 1.0))
	_motor.pitch_scale = pitch
	var tw := create_tween()
	tw.tween_property(_motor, "volume_db", minf(db + RUN_GAIN, RUN_MAX_DB) if db > -59.0 else db, time)
	if db <= -59.0:
		tw.tween_callback(_motor.stop)


## The destination button inside: off to the other landing (with whoever is in the car).
func _go(to: int) -> void:
	var p := _player()
	Snd.play_at("button_press", (cars[at].buttons[floors[to]] as Node3D).global_position, -6.0, 1.1, 3.0)
	if busy:
		return
	_go_lamps(floors[to], true)
	busy = true
	if doors_open and not await _doors(at, false):
		busy = false
		_go_lamps(floors[to], false)
		return
	await _run(to, p != null and is_inside(at))
	busy = false


func _open_pressed() -> void:
	Snd.play_at("button_press", (cars[at].open as Node3D).global_position, -6.0, 1.0, 3.0)
	if busy or doors_open:
		_idle = 0.0
		return
	busy = true
	await _doors(at, true)
	busy = false


## The car runs from where it stands to landing `to`, the floor displays counting; `with_player`: they are in it
## and are carried over halfway, while every door is shut.
func _run(to: int, with_player: bool) -> void:
	var from := at
	var f0 := floors[from]
	var f1 := floors[to]
	var step := 1 if f1 > f0 else -1
	# the floors passed on the way (there is no floor 0: 1 is followed by B1)
	var seq: Array[int] = []
	var f := f0
	while f != f1:
		f += step
		if f == 0:
			f += step
		seq.append(f)
	var n := seq.size()
	var arrow := "▲" if step > 0 else "▼"
	if with_player:
		Snd.play("lift_jolt", -6.0, 1.0, "SFX")
		_player().add_shake(0.08)
		var tw := create_tween()
		_motor.pitch_scale = 1.0
		_motor.play(randf_range(0.0, RUN_LEN - 1.0))
		tw.tween_property(_motor, "volume_db", -10.0 + RUN_GAIN, 0.8)
	else:
		await get_tree().create_timer(0.6).timeout
	_display(arrow)
	for k in n:
		await get_tree().create_timer(FLOOR_TIME).timeout
		_shown = seq[k]
		_display(arrow)
		if with_player and k == 0:
			var p := _player()
			if p and is_inside(from):
				Lift.carry(p, (cars[from].root as Node3D).global_transform, (cars[to].root as Node3D).global_transform)
				_inside = to
				carried.emit(to)
	at = to
	if with_player:
		var tw := create_tween()
		tw.tween_property(_motor, "volume_db", -60.0, 0.7)
		tw.tween_callback(_motor.stop)
		await get_tree().create_timer(0.5).timeout
		Snd.play("lift_jolt", -9.0, 0.9, "SFX")
		_player().add_shake(0.05)
		await get_tree().create_timer(0.4).timeout
	_display()
	_go_lamps(f1, false)
	_lamp(cars[to].call_lamp, false)
	_ding(to)
	await get_tree().create_timer(0.35).timeout
	await _doors(to, true)


## The arrival chime over landing `i`'s doors: the lift has come (user: "엘베 오면 띵! 소리로 바꿔줘 문 열리는
## 소리말고" — it rings whenever the doors open for a call, whether the car ran there or stood there already).
func _ding(i: int) -> void:
	Snd.play_at("lift_ding", (cars[i].land as Node3D).global_transform * Vector3(0, OPEN_H + 0.3, 0.2), -2.0, 1.0, 7.0)


## Slides car `i`'s doors (its car door and its landing door together). Returns false when the doors were closing and
## someone stood in the way (they open again). Opening plays OPEN_SOUND (the user's recording) and the leaves wait
## OPEN_LEAD for its clunk before they move; `lead` false (opening again on someone in the doorway, mid-close) opens at
## once with the short slide instead. Closing plays the slide (lift_door). `slide` is kept for callers: opening always
## sounds now (Wake's broken lift included).
func _doors(i: int, open: bool, slide := not open, lead := true) -> bool:
	for tw in _door_tw:
		if tw and tw.is_valid():
			tw.kill()
	_door_tw.clear()
	var c := cars[i]
	var at_pos := (c.land as Node3D).global_transform * Vector3(0, 1.2, 0)
	if open and lead:
		Snd.play_at(OPEN_SOUND, at_pos, OPEN_SOUND_DB, 1.0, 5.0)
		await get_tree().create_timer(OPEN_LEAD).timeout
	elif open or slide:
		Snd.play_at("lift_door", at_pos, -5.0, 1.0 if open else 0.94, 5.0)
	var tw := create_tween().set_parallel(true)
	_door_tw.append(tw)
	var groups: Array = [c.leaves, c.land_leaves]
	for g: Array in groups:
		for k in g.size():
			var lf: Node3D = g[k]
			var x := _leaf_x(k, open)
			tw.tween_property(lf, "position:x", x, DOOR_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if open:
		(c.block as StaticBody3D).collision_layer = 0
		doors_open = true
		_idle = 0.0
		await tw.finished
		return true
	# closing: back open if anyone is in the doorway
	(c.block as StaticBody3D).collision_layer = 0
	var t := 0.0
	while t < DOOR_TIME:
		if _in_doorway(i):
			tw.kill()
			await _doors(i, true, true, false)            # (back open at once, the short slide)
			return false
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	(c.block as StaticBody3D).collision_layer = Geo.LAYER_WORLD
	doors_open = false
	return true


func _display(arrow := "") -> void:
	for c: Dictionary in cars:
		Geo.set_text(c.lantern[0], floor_name(_shown) if powered else "")
		Geo.set_text(c.lantern[1], arrow if powered else "")
		for led: Led in [c.display, c.screen]:
			led.set_text(floor_name(_shown) if powered else "", arrow if powered else "")
		for f: int in c.get("pos_lamps", {}):
			_lamp(c.pos_lamps[f], powered and f == _shown)


func _go_lamps(f: int, on: bool) -> void:
	for c: Dictionary in cars:
		if c.go_lamps.has(f):
			_lamp(c.go_lamps[f], on)


## A light ring (or the landing's call lamp) lit or not: a ring falls back to its faint glow (its "off_energy").
static func _lamp(m: StandardMaterial3D, on: bool) -> void:
	if m.has_meta("off_energy"):
		m.emission_energy_multiplier = 2.6 if on else float(m.get_meta("off_energy"))
		return
	m.emission_energy_multiplier = 2.2 if on else 0.0
	m.albedo_color = Color(0.9, 0.5, 0.3) if on else Color(0.8, 0.8, 0.77)


## The car's mirror and reflection probe run only while your eye is in the car or looking in at it through its open
## doors (they cost a render each).
func _update_reflections() -> void:
	var cam := get_viewport().get_camera_3d()
	for i in cars.size():
		var c := cars[i]
		var near := false
		if cam:
			var q := (c.root as Node3D).global_transform.affine_inverse() * cam.global_position
			var in_car := absf(q.x) < CAR_W * 0.5 + 0.2 and q.z < 0.1 and q.z > -FRONT - CAR_D - 0.2 and q.y > -0.5 and q.y < CAR_H + 0.5
			var looking_in := at == i and doors_open and q.z >= 0.1 and q.z < 7.0 and absf(q.x) < 3.5 and absf(q.y - 1.5) < 2.5
			near = in_car or looking_in
		if c.has("mirror"):
			(c.mirror as Mirror).set_active(near)
		if c.has("probe"):
			(c.probe as ReflectionProbe).visible = near
