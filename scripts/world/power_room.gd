class_name PowerRoom
extends Node3D
## The power room (전력실) off the east corridor E, behind what was its 전기실 door (user, 2026-11-08: "플레이어가 엘베
## 버튼을 누르면 … 엘리베이터 전력이 꺼진 듯 하다. 전력실에서 확인을 해 봐야겠다 … '전력실 찾기' '엘리베이터 전력
## 작동 시키기'"). Built after the user's photo of a plant room (2026-12-02: "전력실 이렇게 만들어줘. 똑같이. 세부적인
## 부분이랑 텍스처까지 모두 참고해줘"): seen from its door — a steel bar grating floor over a dark void, a dark lay-in
## ceiling with four fluorescent boxes and smoke detectors, grey concrete walls; across the room four pale grey control
## cabinets in a row — a button panel under a warning triangle, an open rack with gauges and coiled cables, the lift's
## panel (승강기 동력반 EL-1) straight ahead of the door with its operating handle, and a box with a display on a stand —
## in front of a big stainless tank with a manway porthole, its pipe arching up and over to the left wall; red sprinkler
## drops and black cables hanging from the ceiling, the cables run over the floor to a coil and a plug; a pipe manifold
## with red handwheels and gauges on the right wall, yellow warning signs, a spill of white powder round a rust stain.
##
## Built by ServiceHall in its own space (the terminal's coordinates) east of E's east wall, where nothing else stands:
## it reaches over the two dummy doors either side of its own (관리사무소, 회의실), which a lining on this side hides. The
## door opens ([E] 문 열기 / 문 닫기) into the room and stays as left (ArchiveRoom.set_open); a plate over it on the
## corridor side reads 전력실. Everything inside is on Geo.VIS_SEALED with its own lights, like the records room.
## The lift panel: on by default (the handle up, 운전 lit, its display RUN, the cabinets humming); a story turns it off
## (set_on(false)) and [E] 승강기 전원 올리기 on the handle throws it back up — switched_on, which the Terminal passes to
## the lift (Lift.set_powered).
## A story may hold the handle back (`can_throw`: () -> bool): [E] on it then does nothing but emit `refused`, and the
## story says why (Shift1: not before the handover is done and you hold the file, the radio, the flashlight and the
## guidelines).

signal door_opened                # its door opened (first or any time)
signal switched_on                # the lift panel's handle thrown up
signal refused                    # [E] on the handle while `can_throw` holds it back (it stays down)

const ROOM := Rect2(-9.85 + ServiceHall.GROW, -20.7, 6.8, 9.4)   # x, z: east of E's east wall (its corridor face WALL_X)
const HT := 3.9
const DOOR_Z := -16.0                          # the door, in E's east wall (ServiceHall builds it; one door nearer the
                                               # records room than it was, swapped with 회의실 — user, 2026-12-01: "전력실 장소를
                                               # 자료실쪽으로 한칸 자리 바꿔줘")
const WALL_X := -10.05 + ServiceHall.GROW     # that wall's corridor face (E grew wider — ServiceHall.WIDTH)
const CAB_FRONT := -5.55                       # the cabinets' fronts (x): 3.5 m in from the door
const TANK := Vector3(-3.65, 0.0, -14.75)      # the tank's foot (its axis)
const TANK_R := 1.15
const LAMP := Color(0.9, 0.97, 0.95)            # the fluorescent boxes' cold light
const SPARK := Color(1.0, 0.62, 0.22)           # the sparks off the lift panel (and their flash)
const ON_ANGLE := 0.5                          # the handle: up (on) / down (off), about its pivot's X
const OFF_ANGLE := PI - 0.5

var on := true
var can_throw := Callable()       # () -> bool, the story's own condition for throwing the handle (unset: always)
var door: Dictionary
var lever_use: Interactable
var _lever: Node3D
var _lamp_red: StandardMaterial3D
var _lamp_green: StandardMaterial3D
var _lcd_text: Label3D              # the lift panel's display: EL-1 RUN / OFF
var _hum: AudioStreamPlayer3D
var _room_lights: Array[Light3D] = []   # the fluorescent boxes' lights (they sag when the handle goes up: _spark_burst)
var _m := {}                        # materials


static func build(hall: ServiceHall) -> PowerRoom:
	var r := PowerRoom.new()
	r.name = "PowerRoom"
	hall.add_child(r)
	r._mats()
	r._shell()
	r._ceiling()
	r._tank()
	r._pipes()
	r._cabinets()
	r._cables()
	r._signs()
	r._lights()
	Geo.seal(r)
	r._door(hall)
	r.set_on(true, true)
	return r


static func contains_local(l: Vector3) -> bool:
	return ROOM.grow(0.05).has_point(Vector2(l.x, l.z)) and l.y > -1.0 and l.y < HT + 1.0


## The lift panel on or off; `quiet`: at once, no sound (the story's starting state).
func set_on(value: bool, quiet := false) -> void:
	on = value
	if lever_use:
		lever_use.enabled = not value
	var want := ON_ANGLE if value else OFF_ANGLE
	if quiet or not is_inside_tree():
		_lever.rotation.x = want
	else:
		var tw := _lever.create_tween()
		tw.tween_property(_lever, "rotation:x", want, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_lamp(_lamp_green, value)
	_lamp(_lamp_red, not value)
	if _lcd_text:
		Geo.set_text(_lcd_text, "EL-1  RUN" if value else "EL-1  OFF")
	if _hum:
		if value and is_inside_tree():
			if not _hum.playing:
				_hum.play()
		else:
			_hum.autoplay = value
			_hum.stop()


func _throw() -> void:
	if on:
		return
	if can_throw.is_valid() and not can_throw.call():
		refused.emit()
		return
	var at := _lever.global_position
	Snd.play_at("switch_heavy", at, -4.0, 0.95, 4.0)
	set_on(true)
	_spark_burst(at)
	await get_tree().create_timer(0.35).timeout
	Snd.play_at("power_up", at + Vector3(0, 0.6, 0), -10.0, 1.0, 5.0)
	switched_on.emit()


## The panel takes the load badly (user, 2026-12-01: "전력실에서 승강기 전원 킬 때 불꽃 튀기면서 전력이 불안정 하다는
## 설명 아래 띄워주고 사라지게 해줘"): sparks spit out of the handle's slot — a burst, then a smaller one — with a
## crackle and a flash, and the room's lights sag and stutter a moment. All of it sealed like the room (its own
## light only reaches what is sealed).
func _spark_burst(at: Vector3) -> void:
	var out := (_lever.get_parent() as Node3D).global_basis.z.normalized()      # (the cabinet's front)
	var mouth := at + out * 0.03
	_sparks(mouth, 46, out)
	Snd.play_at("flicker_zap", mouth, -2.0, randf_range(0.85, 0.95), 5.0)
	var flash := Geo.omni(self, to_local(mouth + out * 0.25), SPARK, 0.0, 4.5)
	flash.light_volumetric_fog_energy = 1.2
	flash.shadow_enabled = false
	Geo.seal(flash)
	var tw := flash.create_tween()
	for e: float in [3.2, 0.4, 2.4, 0.0, 1.6, 0.2, 0.9, 0.0]:
		tw.tween_property(flash, "light_energy", e, 0.035)
	tw.tween_callback(flash.queue_free)
	for l: Light3D in _room_lights:
		var base := l.light_energy
		var dip := l.create_tween()
		for k: float in [0.15, 1.0, 0.35, 0.8, 0.05, 1.0, 0.5, 1.0]:
			dip.tween_property(l, "light_energy", base * k, 0.06)
		dip.tween_property(l, "light_energy", base, 0.1)
	await get_tree().create_timer(0.32).timeout
	_sparks(mouth, 18, (out + Vector3(0, 0.4, 0)).normalized())
	Snd.play_at("flicker_zap", mouth, -7.0, 1.1, 5.0)


## A one-shot spray of `n` sparks from `at` toward `dir`: thin hot streaks along their flight, falling, shrinking out.
func _sparks(at: Vector3, n: int, dir: Vector3) -> void:
	var p := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.005, 0.06, 0.005)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.5, 0.15)
	m.emission_enabled = true
	m.emission = SPARK
	m.emission_energy_multiplier = 9.0                  # (well over the glow threshold: they bloom)
	mesh.material = m
	p.mesh = mesh
	p.amount = n
	p.lifetime = 0.75
	p.one_shot = true
	p.explosiveness = 0.92
	p.randomness = 0.5
	p.local_coords = false
	p.direction = dir
	p.spread = 48.0
	p.initial_velocity_min = 1.6
	p.initial_velocity_max = 4.2
	p.gravity = Vector3(0, -9.8, 0)
	p.damping_min = 0.4
	p.damping_max = 1.2
	p.particle_flag_align_y = true
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(0.7, 0.6))
	shrink.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = shrink
	add_child(p)
	p.global_position = at
	Geo.seal(p)
	p.emitting = true
	get_tree().create_timer(1.6).timeout.connect(p.queue_free)


static func _lamp(m: StandardMaterial3D, lit: bool) -> void:
	m.emission_energy_multiplier = 2.6 if lit else 0.0


# --------------------------------------------------------------------------------------------
## The photo's surfaces: pale grey cabinet enamel and brushed stainless (weathered.gdshader in each mesh's own space —
## its world noise shows blocks at the corridors' far-off coordinates), grey concrete walls (the office plaster photo
## for their stains), the grating, the dark ceiling tiles, red valve paint, black rubber.
func _mats() -> void:
	_m.paint = Mats.shader_mat("res://shaders/weathered.gdshader", {
		"base_color": Color(0.66, 0.68, 0.67), "rust_color": Color(0.35, 0.25, 0.16), "grime_color": Color(0.36, 0.37, 0.36),
		"metallic": 0.1, "roughness": 0.5, "rust": 0.03, "grime": 0.35, "scale": 4.0, "scratches": 0.4, "runs": 0.6,
		"scratch_color": Color(0.78, 0.79, 0.78), "local_space": true})
	_m.steel = Mats.shader_mat("res://shaders/weathered.gdshader", {
		"base_color": Color(0.55, 0.56, 0.56), "rust_color": Color(0.3, 0.22, 0.14), "grime_color": Color(0.2, 0.2, 0.19),
		"metallic": 0.85, "roughness": 0.34, "rust": 0.03, "grime": 0.35, "scale": 3.0, "brushed": 0.7, "scratches": 0.25,
		"runs": 0.7, "scratch_color": Color(0.8, 0.8, 0.78), "local_space": true})
	_m.wall = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.4, 0.42, 0.42), "dark": Color(0.3, 0.32, 0.32),
		"joint": 0.0, "tie": 0.0, "roughness": 0.86, "use_detail": true,
		"detail_tex": load("res://assets/textures/level/wall_office_plaster.png"), "detail_size": Vector2(2.4, 4.0)})
	_m.grating = Mats.shader_mat("res://shaders/grating.gdshader", {})
	_m.ceiling = Mats.shader_mat("res://shaders/ceiling_tiles.gdshader", {})
	_m.dark = Mats.std(Color(0.06, 0.065, 0.07), 0.55)
	_m.plinth = Mats.std(Color(0.1, 0.105, 0.11), 0.7)
	_m.chrome = Mats.std(Color(0.72, 0.73, 0.72), 0.25, 0.8)
	_m.red = Mats.std(Color(0.6, 0.05, 0.04), 0.42, 0.15)
	_m.rubber = Mats.std(Color(0.025, 0.025, 0.027), 0.62)
	_m.grey_cable = Mats.std(Color(0.42, 0.44, 0.45), 0.55)
	_m.orange = Mats.std(Color(0.75, 0.33, 0.06), 0.5)
	_m.blue = Mats.std(Color(0.06, 0.16, 0.38), 0.5)
	_m.face = Mats.std(Color(0.9, 0.9, 0.87), 0.4)
	_m.white = Mats.std(Color(0.88, 0.89, 0.88), 0.5)
	_m.yellow = Mats.std(Color(0.95, 0.72, 0.05), 0.5)
	_m.yellow.cull_mode = BaseMaterial3D.CULL_DISABLED
	_m.black = Mats.std(Color(0.02, 0.02, 0.02), 0.5)
	_m.black.cull_mode = BaseMaterial3D.CULL_DISABLED


# --------------------------------------------------------------------------------------------
## Grating floor (4 mm over the corridors' floor where they meet), grey concrete walls, the corridor's wall lined on
## this side (over the two dummy doors' backs too) round its own door.
func _shell() -> void:
	var x0 := ROOM.position.x
	var x1 := ROOM.end.x
	var z0 := ROOM.position.y
	var z1 := ROOM.end.y
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	Geo.box(self, Vector3(cx, -0.046, cz), Vector3(x1 - x0, 0.1, z1 - z0), _m.grating)
	var hy := (HT + 0.1) * 0.5 - 0.05
	Geo.box(self, Vector3(x1 + 0.1, hy, cz), Vector3(0.2, HT + 0.1, z1 - z0 + 0.4), _m.wall)
	Geo.box(self, Vector3(cx, hy, z0 - 0.1), Vector3(x1 - x0, HT + 0.1, 0.2), _m.wall)
	Geo.box(self, Vector3(cx, hy, z1 + 0.1), Vector3(x1 - x0, HT + 0.1, 0.2), _m.wall)
	# the corridor's wall (WALL_X, 0.2 thick; up to the corridors' ceiling only) lined on this side, 4 cm, round the
	# door with room for its leaf
	var dl := DOOR_Z - 0.56
	var dr := DOOR_Z + 0.56
	var lx := x0 + 0.02
	Geo.box(self, Vector3(lx, hy, (z0 + dl) * 0.5), Vector3(0.04, HT + 0.1, dl - z0), _m.wall)
	Geo.box(self, Vector3(lx, hy, (dr + z1) * 0.5), Vector3(0.04, HT + 0.1, z1 - dr), _m.wall)
	Geo.box(self, Vector3(lx, (2.2 + HT) * 0.5, DOOR_Z), Vector3(0.04, HT - 2.2, dr - dl), _m.wall)
	# a steel angle round the door's opening on this side
	for z: float in [dl + 0.02, dr - 0.02]:
		Geo.box(self, Vector3(x0 + 0.045, 1.1, z), Vector3(0.012, 2.2, 0.04), _m.dark, false)
	Geo.box(self, Vector3(x0 + 0.045, 2.2, DOOR_Z), Vector3(0.012, 0.04, dr - dl), _m.dark, false)
	# a dark skirting round the walls
	for e: Array in [[Vector3(x1 - 0.006, 0.07, cz), Vector3(0.012, 0.14, z1 - z0)], [Vector3(cx, 0.07, z0 + 0.006), Vector3(x1 - x0, 0.14, 0.012)],
			[Vector3(cx, 0.07, z1 - 0.006), Vector3(x1 - x0, 0.14, 0.012)]]:
		Geo.box(self, e[0], e[1], _m.plinth, false)
	# a white spill on the grating, a rust stain in it, in front of the cabinets
	var spill := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1.9, 1.3)
	spill.mesh = pm
	var sm := Mats.shader_mat("res://shaders/floor_spill.gdshader", {"extent": Vector2(0.95, 0.65), "seed": 2.0})
	spill.material_override = sm
	add_child(spill)
	spill.position = Vector3(-6.75, 0.008, -15.55)
	spill.rotation.y = 0.25


## The dark lay-in ceiling, the fluorescent boxes, smoke detectors, a dark pipe across it each side.
func _ceiling() -> void:
	var x0 := ROOM.position.x
	var x1 := ROOM.end.x
	var z0 := ROOM.position.y
	var z1 := ROOM.end.y
	Geo.box(self, Vector3((x0 - 0.1 + x1 + 0.2) * 0.5, HT + 0.05, (z0 + z1) * 0.5), Vector3(x1 - x0 + 0.3, 0.1, z1 - z0 + 0.4), _m.ceiling, false)
	var housing := Mats.std(Color(0.78, 0.79, 0.78), 0.45)
	var diffuser := Mats.emissive(LAMP, 3.2, Color(0.92, 0.94, 0.93))
	for f: Vector3 in [Vector3(-7.55, 0, -18.55), Vector3(-7.55, 0, -13.45), Vector3(-4.95, 0, -17.75), Vector3(-4.95, 0, -14.25)]:
		var at := Vector3(f.x, HT, f.z)
		Geo.box(self, at + Vector3(0, -0.045, 0), Vector3(0.34, 0.09, 1.42), housing, false)
		Geo.box(self, at + Vector3(0, -0.092, 0), Vector3(0.28, 0.008, 1.34), diffuser, false)
		for s: float in [-1.0, 1.0]:
			Geo.box(self, at + Vector3(s * 0.155, -0.08, 0), Vector3(0.025, 0.03, 1.42), housing, false)
	for d: Vector3 in [Vector3(-6.65, 0, -18.95), Vector3(-6.65, 0, -18.15), Vector3(-6.65, 0, -13.85), Vector3(-6.65, 0, -13.05)]:
		var at := Vector3(d.x, HT, d.z)
		Geo.cyl(self, at + Vector3(0, -0.02, 0), 0.075, 0.04, _m.white)
		Geo.cyl(self, at + Vector3(0, -0.05, 0), 0.055, 0.03, _m.white)
		Geo.cyl(self, at + Vector3(0, -0.067, 0), 0.012, 0.006, Mats.emissive(Color(1.0, 0.2, 0.1), 1.5, Color(0.3, 0.05, 0.05)))
	for z: float in [-20.3, -11.7]:
		_tube(Vector3(x0 + 0.1, HT - 0.16, z), Vector3(x1 - 0.1, HT - 0.16, z), 0.045, _m.dark)
		for x: float in [x0 + 1.2, (x0 + x1) * 0.5, x1 - 1.2]:
			Geo.box(self, Vector3(x, HT - 0.08, z), Vector3(0.03, 0.16, 0.03), _m.dark, false)


# --------------------------------------------------------------------------------------------
## The big stainless tank behind the cabinets: a welded shell on a dark skirt, a dished top with nozzles and a gauge,
## a bolted manway porthole facing the door and a smaller flange under it.
func _tank() -> void:
	var t := Node3D.new()
	t.name = "Tank"
	add_child(t)
	t.position = TANK
	var body_h := 2.7
	Geo.cyl(t, Vector3(0, 0.12, 0), TANK_R + 0.04, 0.24, _m.plinth, false, 32)                 # the skirt
	Geo.cyl(t, Vector3(0, 0.24 + body_h * 0.5, 0), TANK_R, body_h, _m.steel, false, 40)
	var dome := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = TANK_R
	sm.height = 1.0
	sm.is_hemisphere = true
	sm.radial_segments = 40
	sm.rings = 10
	dome.mesh = sm
	dome.material_override = _m.steel
	t.add_child(dome)
	dome.position = Vector3(0, 0.24 + body_h, 0)
	var seam := Mats.std(Color(0.3, 0.31, 0.3), 0.45, 0.6)
	for y: float in [0.95, 1.95, 0.24 + body_h]:
		Geo.cyl(t, Vector3(0, y, 0), TANK_R + 0.006, 0.014, seam, false, 40)
	Geo.box(t, Vector3(TANK_R * 0.7, 1.6, TANK_R * 0.71), Vector3(0.012, 2.6, 0.012), seam, false)
	var top := 0.24 + body_h + 0.5
	# nozzles on the dished top: a manhole, two pipes with red valves, a gauge
	Geo.cyl(t, Vector3(0, top - 0.02, 0), 0.26, 0.12, _m.steel, false, 24)
	Geo.cyl(t, Vector3(0, top + 0.05, 0), 0.3, 0.04, _m.steel, false, 24)
	for k in 10:
		var a := TAU * k / 10.0
		Geo.cyl(t, Vector3(cos(a) * 0.27, top + 0.08, sin(a) * 0.27), 0.012, 0.03, _m.dark)
	for n: Array in [[Vector3(-0.55, 0, 0.35), 0.45], [Vector3(-0.6, 0, -0.15), 0.35], [Vector3(0.5, 0, -0.45), 0.3]]:
		var p: Vector3 = n[0]
		var y0 := 0.24 + body_h + sqrt(maxf(0.0, 1.0 - (p.x * p.x + p.z * p.z) / (TANK_R * TANK_R))) * 0.5 - 0.05
		var h: float = n[1]
		Geo.cyl(t, Vector3(p.x, y0 + h * 0.5, p.z), 0.045, h, _m.steel)
		Geo.cyl(t, Vector3(p.x, y0 + h * 0.55, p.z), 0.075, 0.035, _m.steel)
		_handwheel(t, Vector3(p.x, y0 + h + 0.06, p.z), Vector3.UP, 0.09)
	_gauge(t, Vector3(0.75, 2.3, -0.75), 0.07, Vector3(-0.6, 0.0, -0.8).normalized())
	# the manway porthole and the flange under it, facing the door (-X)
	var face := Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(-1, 0, 0))       # local +Z → -X
	var mw := Node3D.new()
	t.add_child(mw)
	mw.transform = Transform3D(face, Vector3(-TANK_R * 0.985, 1.85, -0.15))
	_ring(mw, Vector3(0, 0, 0.07), 0.3, 0.05, _m.steel).rotation.x = PI / 2     # (a torus lies flat: stood up to face out)
	Geo.cyl(mw, Vector3(0, 0, 0.0), 0.33, 0.14, _m.steel, false, 28).rotation.x = PI / 2
	Geo.cyl(mw, Vector3(0, 0, 0.065), 0.25, 0.01, Mats.std(Color(0.03, 0.035, 0.04), 0.1, 0.4), false, 28).rotation.x = PI / 2
	for k in 12:
		var a := TAU * k / 12.0
		Geo.cyl(mw, Vector3(cos(a) * 0.3, sin(a) * 0.3, 0.12), 0.014, 0.03, _m.dark).rotation.x = PI / 2
	var fl := Node3D.new()
	t.add_child(fl)
	fl.transform = Transform3D(face, Vector3(-TANK_R * 0.99, 1.08, -0.15))
	Geo.cyl(fl, Vector3(0, 0, 0.04), 0.13, 0.1, _m.steel, false, 20).rotation.x = PI / 2
	Geo.cyl(fl, Vector3(0, 0, 0.1), 0.17, 0.03, _m.steel, false, 20).rotation.x = PI / 2
	for k in 8:
		var a := TAU * k / 8.0
		Geo.cyl(fl, Vector3(cos(a) * 0.14, sin(a) * 0.14, 0.12), 0.01, 0.02, _m.dark).rotation.x = PI / 2
	Geo.blocker(t, Vector3(0, 1.7, 0), Vector3(TANK_R * 1.9, 3.4, TANK_R * 1.9))


# --------------------------------------------------------------------------------------------
## The pipework: the tank's big pipe up over the cabinets and down behind the left ones into the floor, a line along
## the back wall, a valve stand behind the rack, red sprinkler drops in the middle, and the right wall's manifold —
## stainless verticals and headers with flanges, red handwheels and gauges.
func _pipes() -> void:
	_pipe([Vector3(TANK.x, 3.3, TANK.z - 0.55), Vector3(TANK.x, 3.62, TANK.z - 0.55), Vector3(TANK.x, 3.62, -19.75), Vector3(TANK.x, 0.0, -19.75)], 0.11, _m.steel, 0.35)
	_flange(Vector3(TANK.x, 0.05, -19.75), Vector3.UP, 0.11)
	_flange(Vector3(TANK.x, 1.4, -19.75), Vector3.UP, 0.11)
	_flange(Vector3(TANK.x, 3.62, -17.5), Vector3(0, 0, 1), 0.11)
	# along the back wall on brackets, out of the left wall, ending blind short of the tank
	var bx := ROOM.end.x - 0.3
	_tube(Vector3(bx, 2.65, ROOM.position.y), Vector3(bx, 2.65, -16.55), 0.06, _m.steel)
	_flange(Vector3(bx, 2.65, -16.55), Vector3(0, 0, 1), 0.06)
	Geo.cyl(self, Vector3(bx, 2.65, -16.52), 0.075, 0.03, _m.steel).rotation.x = PI / 2
	for z: float in [-19.8, -17.6]:
		Geo.box(self, Vector3(bx + 0.15, 2.65, z), Vector3(0.3, 0.03, 0.05), _m.dark, false)
	# the valve stand behind the rack
	_tube(Vector3(-4.55, 1.6, -17.3), Vector3(-4.55, 2.75, -17.3), 0.045, _m.steel)
	_flange(Vector3(-4.55, 2.2, -17.3), Vector3.UP, 0.045)
	_handwheel(self, Vector3(-4.55, 2.82, -17.3), Vector3.UP, 0.13)
	_gauge(self, Vector3(-4.62, 2.45, -17.12), 0.06, Vector3(-0.5, 0, 0.4).normalized())
	_tube(Vector3(-4.55, 2.45, -17.3), Vector3(-4.55, 2.45, -16.95), 0.025, _m.steel)
	# red sprinkler drops from a line under the ceiling, in front of the cabinets
	_tube(Vector3(-6.05, HT - 0.12, ROOM.position.y + 0.6), Vector3(-6.05, HT - 0.12, ROOM.end.y - 0.6), 0.04, _m.red)
	for d: Array in [[Vector3(-6.05, 0, -16.85), 2.35], [Vector3(-6.05, 0, -16.35), 2.7], [Vector3(-6.05, 0, -15.8), 3.15]]:
		var p: Vector3 = d[0]
		var low: float = d[1]
		_tube(Vector3(p.x, HT - 0.12, p.z), Vector3(p.x, low, p.z), 0.028, _m.red)
		var y := low + 0.12
		while y < HT - 0.35:
			Geo.cyl(self, Vector3(p.x, y, p.z), 0.05, 0.035, _m.red)
			y += 0.42
		Geo.box(self, Vector3(p.x, low + 0.3, p.z), Vector3(0.11, 0.09, 0.07), _m.red, false)      # a valve body
		_handwheel(self, Vector3(p.x - 0.07, low + 0.3, p.z), Vector3(-1, 0, 0), 0.05)
		Geo.cyl(self, Vector3(p.x, low - 0.02, p.z), 0.035, 0.04, _m.chrome)                     # the head
	_gauge(self, Vector3(-6.1, 2.95, -16.35), 0.045, Vector3(-1, 0, 0))
	# the right wall's manifold (+Z wall): verticals into the wall at the top, two headers, valves and gauges
	var wz := ROOM.end.y - 0.18
	for x: float in [-6.75, -6.15, -4.75, -3.85, -2.95]:
		_pipe([Vector3(x, 0.0, wz), Vector3(x, 3.05, wz), Vector3(x, 3.05, ROOM.end.y)], 0.055, _m.steel, 0.18)
		_flange(Vector3(x, 0.05, wz), Vector3.UP, 0.055)
		_flange(Vector3(x, 0.9, wz), Vector3.UP, 0.055)
		_flange(Vector3(x, 2.3, wz), Vector3.UP, 0.055)
	_pipe([Vector3(-7.3, 2.6, wz - 0.16), Vector3(-2.6, 2.6, wz - 0.16)], 0.07, _m.steel, 0.2)
	_pipe([Vector3(-7.3, 0.55, wz - 0.16), Vector3(-2.6, 0.55, wz - 0.16)], 0.07, _m.steel, 0.2)
	for x: float in [-6.75, -6.15, -4.75, -3.85, -2.95]:
		for y: float in [2.6, 0.55]:
			_tube(Vector3(x, y, wz - 0.16), Vector3(x, y, wz), 0.04, _m.steel)
	for v: Array in [[-6.45, 1.55], [-5.45, 1.25], [-4.3, 1.6], [-3.4, 1.3]]:
		var vx: float = v[0]
		var vy: float = v[1]
		_tube(Vector3(vx, 0.55, wz - 0.16), Vector3(vx, 2.6, wz - 0.16), 0.045, _m.steel)
		Geo.box(self, Vector3(vx, vy, wz - 0.16), Vector3(0.12, 0.16, 0.12), _m.red, false)
		_handwheel(self, Vector3(vx, vy, wz - 0.3), Vector3(0, 0, -1), 0.1)
	for g: Array in [[-6.15, 1.9, wz - 0.09], [-5.45, 2.05, wz - 0.23], [-4.75, 1.85, wz - 0.09], [-3.85, 2.0, wz - 0.09], [-3.4, 1.85, wz - 0.23]]:
		_gauge(self, Vector3(g[0], g[1], g[2]), 0.065, Vector3(0, 0, -1))
	# the tank's side branch into the manifold
	_pipe([TANK + Vector3(0.4, 1.3, TANK_R - 0.05), Vector3(TANK.x + 0.4, 1.3, wz - 0.16)], 0.05, _m.steel, 0.15)
	_flange(Vector3(TANK.x + 0.4, 1.3, -12.9), Vector3(0, 0, 1), 0.05)
	Geo.blocker(self, Vector3(-5.0, 1.6, ROOM.end.y - 0.22), Vector3(5.2, 3.2, 0.44))


# --------------------------------------------------------------------------------------------
## The four control cabinets in a row in front of the tank, each in its own frame (+Z out toward the door, +X to the
## right as you face them): a button panel under a warning triangle, the open rack, the lift's panel, the box on a stand.
func _cabinets() -> void:
	_button_cabinet(_holder(Vector3(CAB_FRONT + 0.5, 0, -18.6)))
	_rack(_holder(Vector3(CAB_FRONT + 0.5, 0, -17.35)))
	_lift_cabinet(_holder(Vector3(CAB_FRONT + 0.55, 0, -16.0)))
	_stand_box(_holder(Vector3(-4.75, 0, -13.85)))


## A frame at `back` (the cabinet's back at floor height), facing the door (-X).
func _holder(back: Vector3) -> Node3D:
	var h := Node3D.new()
	add_child(h)
	h.position = back
	h.rotation.y = -PI / 2
	return h


## The left cabinet: a pale grey case on a dark plinth, a warning triangle at its top, a display, a grid of buttons
## and lamps, a red mushroom stop.
func _button_cabinet(h: Node3D) -> void:
	var w := 0.82
	var d := 0.5
	Geo.box(h, Vector3(0, 0.15, d * 0.5 - 0.03), Vector3(w - 0.04, 0.3, d - 0.06), _m.plinth, false)
	Geo.box(h, Vector3(0, 0.3 + 0.82, d * 0.5), Vector3(w, 1.64, d), _m.paint, false)
	_door_seams(h, w, 0.3, 1.94, d)
	_warning(h, Vector3(0, 1.72, d + 0.004), 0.17)
	_buttons(h, Vector3(0, 1.32, d), 4, 3, Vector2(0.1, 0.09), 1)
	_buttons(h, Vector3(0, 0.98, d), 4, 2, Vector2(0.1, 0.09), 2)
	var stop := Geo.cyl(h, Vector3(0.0, 0.7, d + 0.03), 0.04, 0.03, _m.red)
	stop.rotation.x = PI / 2
	Geo.box(h, Vector3(0, 0.7, d + 0.006), Vector3(0.12, 0.12, 0.012), _m.yellow, false)
	Geo.blocker(h, Vector3(0, 0.97, d * 0.5), Vector3(w, 1.94, d))


## The open rack: a pale grey frame, a panel at the top with a display and buttons, a panel of gauges, an open bay of
## coiled cables over a bottom shelf, a gauge low on the left post.
func _rack(h: Node3D) -> void:
	var w := 1.0
	var d := 0.5
	for x: float in [-w * 0.5 + 0.025, w * 0.5 - 0.025]:
		for z: float in [0.025, d - 0.025]:
			Geo.box(h, Vector3(x, 1.0, z), Vector3(0.05, 2.0, 0.05), _m.paint, false)
	Geo.box(h, Vector3(0, 0.12, d * 0.5), Vector3(w, 0.04, d), _m.paint, false)              # bottom shelf
	Geo.box(h, Vector3(0, 0.96, d * 0.5), Vector3(w, 0.03, d), _m.paint, false)              # middle shelf
	Geo.box(h, Vector3(0, 0.55, 0.02), Vector3(w - 0.1, 0.85, 0.02), _m.dark, false)          # the bay's back
	Geo.box(h, Vector3(0, 1.72, d * 0.5), Vector3(w, 0.56, d), _m.paint, false)               # the top panel box
	Geo.box(h, Vector3(0, 1.22, d * 0.5 + 0.1), Vector3(w - 0.1, 0.44, d - 0.2), _m.paint, false)   # the gauge panel
	_lcd(h, Vector3(-0.22, 1.9, d), Vector2(0.26, 0.11), "380.4 V")
	_buttons(h, Vector3(0.18, 1.9, d), 4, 1, Vector2(0.075, 0.08), 3)
	_buttons(h, Vector3(0.0, 1.66, d), 7, 2, Vector2(0.11, 0.085), 4)
	_gauge(h, Vector3(-0.2, 1.22, d - 0.08), 0.085, Vector3(0, 0, 1))
	_gauge(h, Vector3(0.05, 1.22, d - 0.08), 0.085, Vector3(0, 0, 1))
	_buttons(h, Vector3(0.32, 1.22, d - 0.1), 1, 3, Vector2(0.08, 0.1), 5)
	_gauge(h, Vector3(-w * 0.5 + 0.02, 0.62, d + 0.02), 0.07, Vector3(0, 0, 1))
	# coiled cables hanging in the bay, more lying on the shelf
	for c: Array in [[Vector3(-0.22, 0.6, 0.28), 0.2, _m.rubber], [Vector3(0.0, 0.58, 0.3), 0.22, _m.rubber],
			[Vector3(0.24, 0.62, 0.26), 0.19, _m.blue], [Vector3(0.1, 0.55, 0.32), 0.17, _m.rubber]]:
		var ring := _ring(h, c[0], c[1], 0.016, c[2])
		ring.rotation = Vector3(PI / 2, 0.0, (c[0] as Vector3).x * 1.3)
	_curve(h, [Vector3(-0.4, 0.94, 0.4), Vector3(-0.3, 0.5, 0.45), Vector3(0.1, 0.25, 0.45), Vector3(0.35, 0.18, 0.35)], 0.014, _m.rubber)
	Geo.blocker(h, Vector3(0, 1.0, d * 0.5), Vector3(w, 2.0, d))


## The lift's panel (승강기 동력반 EL-1), straight ahead of the door: a tall case on a plinth, a warning triangle, its
## display (RUN / OFF), buttons, its name plate, the 정지 / 운전 lamps and the operating handle in its escutcheon.
func _lift_cabinet(h: Node3D) -> void:
	var w := 0.9
	var d := 0.55
	Geo.box(h, Vector3(0, 0.125, d * 0.5 - 0.03), Vector3(w - 0.04, 0.25, d - 0.06), _m.plinth, false)
	Geo.box(h, Vector3(0, 0.25 + 0.9, d * 0.5), Vector3(w, 1.8, d), _m.paint, false)
	_door_seams(h, w, 0.25, 2.05, d)
	_warning(h, Vector3(0, 1.9, d + 0.004), 0.17)
	_lcd_label(h, Vector3(-0.17, 1.66, d))
	_buttons(h, Vector3(0.2, 1.66, d), 3, 2, Vector2(0.075, 0.075), 6)
	_buttons(h, Vector3(-0.17, 1.37, d), 4, 3, Vector2(0.075, 0.075), 7)
	Equipment._plate(h, "승강기 동력반\nELEV. POWER  EL-1", Vector3(-0.2, 1.08, d + 0.014), Vector2(0.32, 0.1), "plate_white", Color(0.1, 0.11, 0.13), 30)
	Equipment._plate(h, "4F–1F 승강기 #1", Vector3(-0.2, 0.93, d + 0.014), Vector2(0.3, 0.05), "sticker_yellow", Color(0.08, 0.07, 0.05), 26)
	_lamp_red = Mats.emissive(Color(1.0, 0.18, 0.12), 0.0, Color(0.45, 0.1, 0.08))
	_lamp_green = Mats.emissive(Color(0.25, 1.0, 0.4), 0.0, Color(0.12, 0.38, 0.16))
	for k in 2:
		var x := 0.15 + k * 0.11
		var lamp := Geo.cyl(h, Vector3(x, 1.45, d + 0.014), 0.02, 0.016, _lamp_red if k == 0 else _lamp_green)
		lamp.rotation.x = PI / 2
		var bezel := Geo.cyl(h, Vector3(x, 1.45, d + 0.006), 0.028, 0.008, _m.dark)
		bezel.rotation.x = PI / 2
		Equipment._plate(h, "정지" if k == 0 else "운전", Vector3(x, 1.385, d + 0.014), Vector2(0.075, 0.032), "plate_white", Color(0.1, 0.11, 0.13), 22)
	var esc := Vector3(0.2, 1.0, d)
	Equipment._plate(h, "ON", esc + Vector3(0, 0.24, 0.014), Vector2(0.08, 0.04), "plate_white", Color(0.1, 0.11, 0.13), 22)
	Equipment._plate(h, "OFF", esc + Vector3(0, -0.24, 0.014), Vector2(0.08, 0.04), "plate_white", Color(0.1, 0.11, 0.13), 22)
	Geo.box(h, esc + Vector3(0, 0, 0.01), Vector3(0.1, 0.38, 0.02), _m.dark, false)
	Geo.box(h, esc + Vector3(0, 0, 0.021), Vector3(0.016, 0.3, 0.003), Mats.std(Color(0.02, 0.02, 0.02), 0.5), false)   # slot
	var hub := Geo.cyl(h, esc + Vector3(0, 0, 0.035), 0.032, 0.03, _m.chrome)
	hub.rotation.x = PI / 2
	_lever = Node3D.new()
	_lever.name = "Lever"
	h.add_child(_lever)
	_lever.position = esc + Vector3(0, 0, 0.05)
	Geo.box(_lever, Vector3(0, 0.1, 0), Vector3(0.026, 0.2, 0.026), _m.chrome, false)
	Geo.box(_lever, Vector3(0, 0.22, 0), Vector3(0.042, 0.09, 0.05), Mats.std(Color(0.72, 0.07, 0.05), 0.45), false)
	lever_use = Interactable.create(h, esc + Vector3(0, 0, 0.16), Vector3(0.36, 0.6, 0.28), "승강기 전원 올리기", Callable())
	lever_use.press_sound = ""
	lever_use.callback = _throw
	_hum = Snd.make_loop("machine_hum_loop", h, -24.0, 2.0, 12.0)
	_hum.position = Vector3(0, 1.4, d)
	Geo.blocker(h, Vector3(0, 1.025, d * 0.5), Vector3(w, 2.05, d))


## The box on a stand at the tank's front: a display, buttons, a gauge on its top, little placards down its side;
## an orange cable looping under it.
func _stand_box(h: Node3D) -> void:
	var w := 0.76
	var d := 0.28
	for x: float in [-0.25, 0.25]:
		Geo.box(h, Vector3(x, 0.5, d * 0.5), Vector3(0.05, 1.0, 0.05), _m.dark, false)
	Geo.box(h, Vector3(0, 0.03, d * 0.5), Vector3(0.62, 0.06, 0.3), _m.dark, false)
	Geo.box(h, Vector3(0, 1.0 + 0.55, d * 0.5), Vector3(w, 1.1, d), _m.paint, false)
	_door_seams(h, w, 1.0, 2.1, d)
	_lcd(h, Vector3(-0.12, 1.92, d), Vector2(0.24, 0.1), "P 2.4 bar")
	_buttons(h, Vector3(-0.12, 1.62, d), 4, 3, Vector2(0.075, 0.075), 8)
	_buttons(h, Vector3(-0.12, 1.28, d), 3, 2, Vector2(0.09, 0.08), 9)
	for k in 3:
		Geo.box(h, Vector3(0.24, 1.85 - k * 0.2, d + 0.006), Vector3(0.13, 0.15, 0.012), _m.white, false)
		Geo.box(h, Vector3(0.24, 1.85 - k * 0.2, d + 0.013), Vector3(0.09, 0.008, 0.002), _m.dark, false)
	_gauge(h, Vector3(0.15, 2.2, d * 0.5), 0.06, Vector3(0, 0, 1))
	_tube(Vector3(0.15, 2.1, d * 0.5), Vector3(0.15, 2.14, d * 0.5), 0.012, _m.chrome)
	_curve(h, [Vector3(-0.2, 1.0, d * 0.5), Vector3(-0.25, 0.4, d * 0.5 + 0.1), Vector3(0.1, 0.22, d * 0.5 + 0.15),
			Vector3(0.35, 0.5, -0.05), Vector3(0.4, 0.75, -0.25)], 0.012, _m.orange)
	Geo.blocker(h, Vector3(0, 1.05, d * 0.5), Vector3(w, 2.1, d))


## Door seams on a cabinet's front (two doors), its top and foot lines, a handle on each door.
func _door_seams(h: Node3D, w: float, y0: float, y1: float, d: float) -> void:
	var ym := (y0 + y1) * 0.5
	Geo.box(h, Vector3(0, ym, d + 0.002), Vector3(0.004, y1 - y0 - 0.06, 0.004), _m.dark, false)
	for s: float in [-1.0, 1.0]:
		Geo.box(h, Vector3(s * (w * 0.5 - 0.025), ym, d + 0.002), Vector3(0.004, y1 - y0 - 0.06, 0.004), _m.dark, false)
		Geo.box(h, Vector3(s * 0.045, ym - 0.15, d + 0.02), Vector3(0.02, 0.12, 0.025), _m.chrome, false)
	for y: float in [y0 + 0.03, y1 - 0.03]:
		Geo.box(h, Vector3(0, y, d + 0.002), Vector3(w - 0.05, 0.004, 0.004), _m.dark, false)


## A grid of push buttons and pilot lamps centred on `c` (on a face at z = c.z): black, grey, red, green, yellow, a
## few lit. `seed` keeps each panel's mix the same every run.
func _buttons(h: Node3D, c: Vector3, cols: int, rows: int, step: Vector2, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 * seed + 17
	var kinds := [[Color(0.04, 0.04, 0.045), 0.0], [Color(0.04, 0.04, 0.045), 0.0], [Color(0.45, 0.46, 0.46), 0.0],
		[Color(0.75, 0.08, 0.06), 0.0], [Color(0.85, 0.1, 0.06), 1.8], [Color(0.1, 0.6, 0.2), 0.0], [Color(0.2, 0.95, 0.35), 1.6],
		[Color(0.9, 0.7, 0.08), 0.0], [Color(1.0, 0.75, 0.15), 1.4], [Color(0.9, 0.9, 0.88), 0.0]]
	for r in rows:
		for k in cols:
			var p := c + Vector3((k - (cols - 1) * 0.5) * step.x, ((rows - 1) * 0.5 - r) * step.y, 0)
			var kind: Array = kinds[rng.randi_range(0, kinds.size() - 1)]
			var col: Color = kind[0]
			var key := "button_%d" % kinds.find(kind)
			if not _m.has(key):
				_m[key] = Mats.emissive(col, kind[1], col * 0.6) if kind[1] > 0.0 else Mats.std(col, 0.4)
			var mat: Material = _m[key]
			var bez := Geo.cyl(h, p + Vector3(0, 0, 0.006), 0.024, 0.012, _m.dark, false, 12)
			bez.rotation.x = PI / 2
			var b := Geo.cyl(h, p + Vector3(0, 0, 0.016), 0.017, 0.014, mat, false, 12)
			b.rotation.x = PI / 2


## A round gauge at `p` facing `dir`: a chrome bezel, a white dial with ticks, a needle.
func _gauge(parent: Node3D, p: Vector3, r: float, dir: Vector3) -> void:
	var g := Node3D.new()
	parent.add_child(g)
	g.position = p
	var z := dir.normalized()
	var x := Vector3.UP.cross(z).normalized() if absf(z.y) < 0.95 else Vector3.RIGHT
	g.basis = Basis(x, z.cross(x), z)
	Geo.cyl(g, Vector3(0, 0, 0.0), r + 0.012, 0.035, _m.chrome, false, 20).rotation.x = PI / 2
	Geo.cyl(g, Vector3(0, 0, 0.019), r, 0.004, _m.face, false, 20).rotation.x = PI / 2
	for k in 9:
		var a := lerpf(-2.3, 2.3, k / 8.0)
		var t := Geo.box(g, Vector3(sin(a) * r * 0.8, cos(a) * r * 0.8, 0.022), Vector3(0.003, r * 0.18, 0.001), _m.dark, false)
		t.rotation.z = -a
	var needle := Geo.box(g, Vector3(0, 0, 0.024), Vector3(0.004, r * 1.4, 0.002), Mats.std(Color(0.7, 0.05, 0.04), 0.5), false)
	needle.rotation.z = fposmod(p.x * 13.1 + p.y * 7.7 + p.z * 5.3, 2.6) - 1.2    # (a fixed reading per gauge)
	Geo.cyl(g, Vector3(0, 0, 0.025), 0.008, 0.004, _m.dark).rotation.x = PI / 2


## A small display at `c` on a face: dark glass in a black bezel, its reading in green.
func _lcd(h: Node3D, c: Vector3, size: Vector2, text: String) -> Label3D:
	Geo.box(h, c + Vector3(0, 0, 0.008), Vector3(size.x + 0.03, size.y + 0.03, 0.016), _m.dark, false)
	Geo.box(h, c + Vector3(0, 0, 0.0165), Vector3(size.x, size.y, 0.002), Mats.emissive(Color(0.02, 0.09, 0.07), 1.0, Color(0.01, 0.02, 0.02)), false)
	var l := Geo.label(h, text, c + Vector3(0, 0, 0.019), 0.0, 40, Color(0.45, 1.0, 0.75), 0.0012, true, "led")
	Geo.fit(l, size.x * 0.84, size.y * 0.7)
	return l


func _lcd_label(h: Node3D, c: Vector3) -> void:
	_lcd_text = _lcd(h, c, Vector2(0.3, 0.11), "EL-1  RUN")


## A warning triangle sticker: yellow in a black edge, a black "!".
func _warning(h: Node3D, c: Vector3, side: float) -> void:
	_tri(h, c, side, _m.black)
	_tri(h, c + Vector3(0, -side * 0.02, 0.0015), side * 0.8, _m.yellow)
	var l := Geo.label(h, "!", c + Vector3(0, -side * 0.08, 0.003), 0.0, 64, Color(0.02, 0.02, 0.02), side * 0.006, false, "print")
	l.set_meta("no_fit", true)


## A flat triangle (point up) `side` across, centred on `c`, facing +Z.
func _tri(h: Node3D, c: Vector3, side: float, mat: Material) -> void:
	var ht := side * 0.866
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3(0, 0, 1))
	for v: Vector3 in [Vector3(0, ht * 2.0 / 3.0, 0), Vector3(side * 0.5, -ht / 3.0, 0), Vector3(-side * 0.5, -ht / 3.0, 0)]:
		st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	h.add_child(mi)
	mi.position = c


# --------------------------------------------------------------------------------------------
## Black cables hanging from the ceiling in front of the cabinets: one falls and runs over the grating to a coil by the
## left cabinet, one to a plug lying in front of the tank; a thin grey one loops down to the box on its stand.
func _cables() -> void:
	_curve(self, [Vector3(-6.2, HT - 0.1, -16.75), Vector3(-6.22, 2.0, -16.78), Vector3(-6.26, 0.5, -16.82),
			Vector3(-6.4, 0.03, -16.95), Vector3(-6.8, 0.03, -17.65), Vector3(-7.05, 0.03, -18.15)], 0.018, _m.rubber)
	_coil(Vector3(-7.3, 0.0, -18.45), 0.16, 0.36, 3.2, 0.018)
	_curve(self, [Vector3(-6.3, HT - 0.1, -16.5), Vector3(-6.32, 2.2, -16.48), Vector3(-6.36, 0.6, -16.4),
			Vector3(-6.45, 0.03, -16.1), Vector3(-6.75, 0.03, -14.8), Vector3(-6.95, 0.03, -14.0)], 0.015, _m.rubber)
	Geo.box(self, Vector3(-6.97, 0.03, -13.92), Vector3(0.06, 0.05, 0.11), _m.dark, false)        # the plug
	_curve(self, [Vector3(-5.75, HT - 0.1, -15.3), Vector3(-5.6, 1.7, -14.95), Vector3(-5.25, 1.1, -14.45),
			Vector3(-5.05, 1.02, -14.1)], 0.009, _m.grey_cable)


## A cable through `pts` (a Catmull-Rom curve), `r` thick, as short tube segments.
func _curve(parent: Node3D, pts: Array, r: float, mat: Material) -> void:
	var samples: Array[Vector3] = []
	for i in pts.size() - 1:
		var p0: Vector3 = pts[maxi(i - 1, 0)]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i + 1]
		var p3: Vector3 = pts[mini(i + 2, pts.size() - 1)]
		var n := maxi(2, int(p1.distance_to(p2) / 0.07))
		for k in n:
			var t := float(k) / n
			var t2 := t * t
			var t3 := t2 * t
			samples.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	samples.append(pts[pts.size() - 1])
	for i in samples.size() - 1:
		_tube_in(parent, samples[i], samples[i + 1], r, mat)
		if i > 0:
			Geo.sphere(parent, samples[i], r, mat)


## A coil of cable lying on the floor: a flat spiral from `r0` to `r1`, `turns` round.
func _coil(c: Vector3, r0: float, r1: float, turns: float, r: float) -> void:
	var pts: Array = []
	var n := int(turns * 28.0)
	for k in n + 1:
		var t := float(k) / n
		var a := t * turns * TAU
		var rad := lerpf(r0, r1, t) + sin(a * 3.1) * 0.012
		pts.append(c + Vector3(cos(a) * rad, r + 0.004 + sin(a * 0.5) * 0.006, sin(a) * rad))
	for i in pts.size() - 1:
		_tube_in(self, pts[i], pts[i + 1], r, _m.rubber)


# --------------------------------------------------------------------------------------------
## The yellow warning signs: one on the left wall by the first cabinet, one on the back wall right of the tank.
func _signs() -> void:
	var left := Node3D.new()
	add_child(left)
	left.position = Vector3(-6.9, 1.6, ROOM.position.y)
	Geo.box(left, Vector3(0, 0, 0.008), Vector3(0.5, 0.36, 0.016), _m.black, false)
	Equipment._plate(left, "주 전원반\nMAIN POWER\nPANEL", Vector3(0, 0, 0.03), Vector2(0.46, 0.32), "sticker_yellow", Color(0.08, 0.07, 0.05), 34)
	var back := Node3D.new()
	add_child(back)
	back.position = Vector3(ROOM.end.x, 1.95, -12.35)
	back.rotation.y = -PI / 2
	Geo.box(back, Vector3(0, 0, 0.008), Vector3(0.56, 0.4, 0.016), _m.black, false)
	Equipment._plate(back, "고압 주의\nHIGH VOLTAGE\n관계자 외 출입금지", Vector3(0, 0, 0.03), Vector2(0.52, 0.36), "sticker_yellow", Color(0.08, 0.07, 0.05), 34)


# --------------------------------------------------------------------------------------------
## The four fluorescent boxes' light (an area light each, the two near the door casting shadows), a faint cold fill,
## a little haze; a small room's sound.
func _lights() -> void:
	var cx := ROOM.get_center().x
	var cz := ROOM.get_center().y
	for f: Array in [[Vector3(-7.55, 0, -18.55), true], [Vector3(-7.55, 0, -13.45), true], [Vector3(-4.95, 0, -17.75), false],
			[Vector3(-4.95, 0, -14.25), false]]:
		var p: Vector3 = f[0]
		var a := Geo.area_light(self, Vector3(p.x, HT - 0.1, p.z), Vector2(0.28, 1.34), LAMP, 2.2, 8.0, f[1])
		a.light_volumetric_fog_energy = 0.6
		_room_lights.append(a)
	var fill := Geo.omni(self, Vector3(cx, 1.4, cz), Color(0.62, 0.78, 0.76), 0.45, 9.0)
	fill.light_specular = 0.0
	fill.light_volumetric_fog_energy = 0.0
	var fm := FogMaterial.new()
	fm.density = 0.03
	fm.albedo = Color(0.58, 0.62, 0.61)
	fm.edge_fade = 0.1
	var fog := FogVolume.new()
	fog.size = Vector3(ROOM.size.x, HT, ROOM.size.y)
	fog.material = fm
	add_child(fog)
	fog.position = Vector3(cx, HT * 0.5, cz)
	Lift._reverb(self, Vector3(cx, HT * 0.5, cz), Vector3(ROOM.size.x, HT, ROOM.size.y), "RevMid", 0.3)


# --------------------------------------------------------------------------------------------
## Pipes: straight tubes, runs with bends, flanges, red handwheels, rings.
func _tube(a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	_tube_in(self, a, b, r, mat)


static func _tube_in(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var len := a.distance_to(b)
	if len < 0.0005:
		return
	var c := Geo.cyl(parent, (a + b) * 0.5, r, len, mat, false, 12 if r < 0.03 else 18)
	var dir := (b - a) / len
	var axis := Vector3.UP.cross(dir)
	if axis.length() > 0.0001:
		c.basis = Basis(axis.normalized(), Vector3.UP.angle_to(dir))
	elif dir.y < 0.0:
		c.basis = Basis(Vector3.RIGHT, PI)


## A pipe through `pts` with a bend of radius `bend` at every corner (right angles), its arc in short segments.
func _pipe(pts: Array, r: float, mat: Material, bend: float) -> void:
	var cur: Vector3 = pts[0]
	for i in range(1, pts.size()):
		var p: Vector3 = pts[i]
		if i == pts.size() - 1:
			_tube(cur, p, r, mat)
			break
		var d0 := (p - (pts[i - 1] as Vector3)).normalized()
		var d1 := ((pts[i + 1] as Vector3) - p).normalized()
		var rb := minf(bend, minf(p.distance_to(pts[i - 1]), p.distance_to(pts[i + 1])) * 0.45)
		var a := p - d0 * rb
		var b := p + d1 * rb
		_tube(cur, a, r, mat)
		var c := a + d1 * rb
		var prev := a
		for k in range(1, 7):
			var phi := PI * 0.5 * k / 6.0
			var q := c + (a - c) * cos(phi) + (b - c) * sin(phi)
			_tube(prev, q, r, mat)
			Geo.sphere(self, prev, r, mat)
			prev = q
		cur = b


## A flange: a wider collar on the pipe at `at`, the pipe running along `dir`, with bolt heads.
func _flange(at: Vector3, dir: Vector3, r: float) -> void:
	_tube(at - dir * 0.02, at + dir * 0.02, r * 1.6, _m.steel)
	var x := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := dir.cross(x).normalized()
	for k in 6:
		var a := TAU * k / 6.0
		Geo.sphere(self, at + (x * cos(a) + y * sin(a)) * r * 1.35 + dir * 0.025, 0.012, _m.dark)


## A red handwheel at `at` turned about `axis`: a rim, four spokes, a hub.
func _handwheel(parent: Node3D, at: Vector3, axis: Vector3, r: float) -> void:
	var w := Node3D.new()
	parent.add_child(w)
	w.position = at
	var y := axis.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	w.basis = Basis(x, y, x.cross(y))
	var rim := _ring(w, Vector3.ZERO, r, r * 0.12, _m.red)
	rim.rotation = Vector3.ZERO
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * k
		var s := Geo.box(w, Vector3(cos(a), 0, sin(a)) * r * 0.5, Vector3(r, r * 0.12, r * 0.12), _m.red, false)
		s.rotation.y = -a
	Geo.cyl(w, Vector3(0, 0, 0), r * 0.25, r * 0.4, _m.red)


## A torus `r` across its centre line and `t` thick, lying in its parent's XZ plane (TorusMesh).
func _ring(parent: Node3D, at: Vector3, r: float, t: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r - t
	tm.outer_radius = r + t
	tm.rings = 32
	tm.ring_segments = 8
	mi.mesh = tm
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = at
	return mi


# --------------------------------------------------------------------------------------------
## Its door (the corridor's steel door in E's east wall): opens into the room and stays as you leave it; a plate over
## it on the corridor side.
func _door(hall: ServiceHall) -> void:
	door = hall.doors_by["전력실"]
	hall.side_doors.erase(door)
	for v: VisualInstance3D in (door.root as Node).find_children("*", "VisualInstance3D", true, false):
		v.layers |= Geo.VIS_SEALED
	door["open"] = false
	var use := door.use as Interactable
	use.prompt = "문 열기"
	use.callback = func():
		var opening: bool = not door.open
		ArchiveRoom.set_open(door, opening)
		if opening and door.open:
			door_opened.emit()
	# its name over the door, like the records room's (the only two named doors out there)
	var plate := Geo.box(hall, Vector3(WALL_X - 0.008, 2.44, DOOR_Z), Vector3(0.016, 0.17, 0.62), Mats.std(Color(0.13, 0.14, 0.15), 0.4, 0.3), false)
	Geo.box(hall, Vector3(WALL_X, 2.44, DOOR_Z), Vector3(0.004, 0.19, 0.64), Mats.std(Color(0.55, 0.57, 0.57), 0.35, 0.6), false)
	Geo.fit(Geo.label(plate, "전력실", Vector3(-0.0085, 0, 0), -PI / 2, 96, Color(0.93, 0.93, 0.9), 0.0016, false, "sign"), 0.5, 0.12)
