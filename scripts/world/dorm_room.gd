class_name DormRoom
extends RefCounted
## The night-duty room behind the office's south wall, after the user's photo of a bunker dormitory (2026-12-02:
## "숙직실 내부는 이렇게 해줘. 텍스처랑 아주 작은 부분까지 구현해줘"), halved 2026-12-11 ("숙직실 공간 절반으로
## 줄여줘 침대 양옆으로 4개 해서 총 8개"): a room of cast concrete — walls and ceiling in form panels with tie holes,
## conduit along the ceiling's edges and down its middle — a smooth grey concrete floor, and down both sides steel bunk
## beds, two a side (four beds a side, eight in all), made up with white sheets, olive wool blankets and pillows, their
## heads to the far end; a grey double locker with louvres against the far wall, cases on top; footlockers, ammo boxes and boots under the bunks, bags hung on their posts; two white tube lights down
## the middle, each with a yellow caged lamp under it.
##
## It is built south of the office in the terminal's own space. That overlaps where the corridors' S runs round the
## office, but the corridors are built far away (ServiceHall.ORIGIN) and the office has no window on its south side, so
## nothing ever shows both (it used to be squeezed into the 1.8 m between the two). On Geo.VIS_SEALED with its own
## lights. The manager sleeps on the near right lower bunk (Terminal.dorm_bed: its local y 0.54 = the blanket's top,
## its head at +X).

const X0 := -23.15
const X1 := -19.55
const Z0 := -14.85          # the office wall's back face
const Z1 := -9.9            # the far wall: half the length it had (user, 2026-12-11: "숙직실 공간 절반으로 줄여줘"; was -4.95)
const HT := 3.0
const BUNK_L := 1.95
const BUNK_W := 0.9
const BUNK_ZS := [-13.6, -11.45]     # the bunks' middles down the left row, from the door (two a side: 4 beds a side, 8 in all —
                                    # "침대 양옆으로 4개 해서 총 8개"; the near-left locker that stood before them is gone)
const BUNK_ZS_R := [-13.6, -11.45]  # ... and down the right
const LIGHT_ZS := [-13.6, -11.3]     # the two tube lights down the middle (each with its yellow lamp 0.75 m on)
const LAMP := Color(0.92, 0.96, 0.94)
const AMBER := Color(1.0, 0.82, 0.32)

static var _m := {}


## Builds the room under `t` and returns the bed the manager sleeps on.
static func build(t: Node3D, door_x: float) -> Node3D:
	_mats()
	var r := Node3D.new()
	r.name = "NightDutyRoom"
	t.add_child(r)
	_shell(r, door_x)
	_ceiling(r)
	var bed: Node3D = null
	var rng := RandomNumberGenerator.new()
	rng.seed = 1953
	for i in BUNK_ZS.size():
		_bunk(r, Vector3(X0 + BUNK_W * 0.5 + 0.06, 0, BUNK_ZS[i]), rng, i == 1, false)
	for i in BUNK_ZS_R.size():
		var b := _bunk(r, Vector3(X1 - BUNK_W * 0.5 - 0.06, 0, BUNK_ZS_R[i]), rng, i == 0, i == 0)
		if i == 0:
			bed = b
	_lockers(r)
	_lights(r)
	Lift._reverb(r, Vector3((X0 + X1) * 0.5, HT * 0.5, (Z0 + Z1) * 0.5), Vector3(X1 - X0, HT, Z1 - Z0), "RevRoom", 0.3)
	Geo.seal(r)
	return bed


static func _mats() -> void:
	if not _m.is_empty():
		return
	_m.concrete = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.64, 0.65, 0.63), "dark": Color(0.53, 0.54, 0.52),
		"panel_w": 1.2, "panel_h": 0.6, "joint": 0.006, "tie": 0.012, "roughness": 0.86, "use_detail": true,
		"detail_tex": load("res://assets/textures/level/wall_office_plaster.png"), "detail_size": Vector2(2.4, 4.0), "detail_strength": 0.55,
		"detail_horiz": true})
	var fl := StandardMaterial3D.new()
	fl.albedo_texture = load("res://assets/textures/level/floor_corridor_concrete.png")
	fl.albedo_color = Color(0.78, 0.78, 0.76)
	fl.uv1_triplanar = true
	fl.uv1_world_triplanar = true
	fl.uv1_scale = Vector3(1.0 / 1.6, 1.0 / 3.2, 1.0 / 3.2)
	fl.roughness = 0.5
	fl.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_m.floor = fl
	_m.frame = Mats.std(Color(0.25, 0.27, 0.27), 0.42, 0.55)
	_m.sheet = Mats.std(Color(0.86, 0.86, 0.83), 0.9)
	_m.olive = Mats.std(Color(0.26, 0.29, 0.18), 0.95)
	_m.olive_dark = Mats.std(Color(0.2, 0.22, 0.14), 0.95)
	_m.pillow = Mats.std(Color(0.88, 0.87, 0.82), 0.9)
	_m.drab = Mats.std(Color(0.24, 0.27, 0.18), 0.6, 0.1)
	_m.drab_dark = Mats.std(Color(0.16, 0.18, 0.12), 0.55, 0.15)
	_m.black = Mats.std(Color(0.035, 0.035, 0.038), 0.5)
	_m.conduit = Mats.std(Color(0.5, 0.51, 0.5), 0.45, 0.5)
	_m.steel = Mats.std(Color(0.6, 0.61, 0.6), 0.35, 0.7)
	_m.yellow = Mats.std(Color(0.92, 0.75, 0.08), 0.45)


# --------------------------------------------------------------------------------------------
## Floor (a saw-cut joint across it every 2.4 m), the cast walls and ceiling, the office wall's back face lined round
## the door.
static func _shell(r: Node3D, door_x: float) -> void:
	var cx := (X0 + X1) * 0.5
	var cz := (Z0 + Z1) * 0.5
	Geo.box(r, Vector3(cx, -0.05, cz), Vector3(X1 - X0, 0.1, Z1 - Z0), _m.floor)
	var joint := Mats.std(Color(0.2, 0.2, 0.2), 0.8)
	var z := Z0 + 2.4
	while z < Z1:
		Geo.box(r, Vector3(cx, 0.0005, z), Vector3(X1 - X0, 0.001, 0.008), joint, false)
		z += 2.4
	Geo.box(r, Vector3(cx, HT + 0.1, cz), Vector3(X1 - X0 + 0.4, 0.2, Z1 - Z0 + 0.4), _m.concrete)
	Geo.box(r, Vector3(X0 - 0.15, HT * 0.5, cz), Vector3(0.3, HT, Z1 - Z0), _m.concrete)
	Geo.box(r, Vector3(X1 + 0.15, HT * 0.5, cz), Vector3(0.3, HT, Z1 - Z0), _m.concrete)
	Geo.box(r, Vector3(cx, HT * 0.5, Z1 + 0.15), Vector3(X1 - X0 + 0.6, HT, 0.3), _m.concrete)
	# the office wall's back face, lined round the door (concrete like the rest)
	var dl := door_x - 0.475 - 0.03
	var dr := door_x + 0.475 + 0.03
	Geo.box(r, Vector3((X0 + dl) * 0.5, HT * 0.5, Z0 + 0.02), Vector3(dl - X0, HT, 0.04), _m.concrete)
	Geo.box(r, Vector3((dr + X1) * 0.5, HT * 0.5, Z0 + 0.02), Vector3(X1 - dr, HT, 0.04), _m.concrete)
	Geo.box(r, Vector3(door_x, (2.19 + HT) * 0.5, Z0 + 0.02), Vector3(dr - dl, HT - 2.19, 0.04), _m.concrete)
	# the walls' feet: a dark damp line where they meet the floor
	var foot := Mats.std(Color(0.3, 0.3, 0.29), 0.8)
	for e: Array in [[Vector3(X0 + 0.004, 0.04, cz), Vector3(0.008, 0.08, Z1 - Z0)], [Vector3(X1 - 0.004, 0.04, cz), Vector3(0.008, 0.08, Z1 - Z0)],
			[Vector3(cx, 0.04, Z1 - 0.004), Vector3(X1 - X0, 0.08, 0.008)]]:
		Geo.box(r, e[0], e[1], foot, false)


## Conduit along both top edges and down the middle to the lights, with junction boxes and saddles.
static func _ceiling(r: Node3D) -> void:
	var cx := (X0 + X1) * 0.5
	for x: float in [X0 + 0.12, X1 - 0.12]:
		PowerRoom._tube_in(r, Vector3(x, HT - 0.08, Z0 + 0.05), Vector3(x, HT - 0.08, Z1 - 0.05), 0.013, _m.conduit)
		var z := Z0 + 0.6
		while z < Z1:
			Geo.box(r, Vector3(x, HT - 0.08, z), Vector3(0.035, 0.03, 0.02), _m.conduit, false)
			z += 1.2
	PowerRoom._tube_in(r, Vector3(X0 + 0.12, HT - 0.12, Z1 - 0.3), Vector3(X1 - 0.12, HT - 0.12, Z1 - 0.3), 0.013, _m.conduit)
	PowerRoom._tube_in(r, Vector3(cx + 0.15, HT - 0.03, Z0 + 0.05), Vector3(cx + 0.15, HT - 0.03, Z1 - 0.3), 0.016, _m.conduit)
	PowerRoom._tube_in(r, Vector3(cx + 0.15, HT - 0.03, Z1 - 0.3), Vector3(cx + 0.15, HT - 0.12, Z1 - 0.3), 0.016, _m.conduit)
	for z: float in LIGHT_ZS:
		Geo.box(r, Vector3(cx + 0.15, HT - 0.06, z + 0.75), Vector3(0.11, 0.07, 0.11), _m.conduit, false)


# --------------------------------------------------------------------------------------------
## A steel bunk bed whose middle is `c` (floor), its length along z with its head to the far end: square-tube posts,
## end frames with bars (a ladder's rungs at the near end), two decks — each a thin mattress in a white sheet, an olive
## blanket over its foot half folded back, a pillow at the head — a short guard rail on the upper deck, a footlocker or
## ammo box and boots under it, a bag on a post. `upper_bare`: the upper deck stripped to a rolled blanket. Returns the
## lower deck's frame for a sleeper (`sleeper`: its blanket turned down further).
static func _bunk(r: Node3D, c: Vector3, rng: RandomNumberGenerator, upper_bare: bool, sleeper: bool) -> Node3D:
	var b := Node3D.new()
	r.add_child(b)
	b.position = c
	b.rotation.y = -PI / 2                    # local +X (its head) toward the far end (+Z)
	var hl := BUNK_L * 0.5
	var hw := BUNK_W * 0.5
	var top := 1.92
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Geo.box(b, Vector3(sx * hl, top * 0.5, sz * hw), Vector3(0.04, top, 0.04), _m.frame, false)
		# the end frames: bars across at each deck and the top, a rail between
		for y: float in [0.3, 0.5, 1.36, 1.6, top - 0.02]:
			Geo.box(b, Vector3(sx * hl, y, 0), Vector3(0.03, 0.03, BUNK_W), _m.frame, false)
	for sz: float in [-1.0, 1.0]:
		for y: float in [0.3, 1.36]:
			Geo.box(b, Vector3(0, y, sz * hw), Vector3(BUNK_L, 0.05, 0.03), _m.frame, false)
	# a ladder up the near end (its rungs between the end posts)
	for y: float in [0.78, 1.05]:
		Geo.box(b, Vector3(-hl, y, 0), Vector3(0.025, 0.025, BUNK_W), _m.frame, false)
	# the upper deck's guard rail along its open side, its head half
	var gs := 1.0 if c.x > (X0 + X1) * 0.5 else -1.0          # (its aisle side in the bunk's frame: local +z is world -x)
	for x: float in [0.0, hl * 0.95]:
		Geo.box(b, Vector3(x, 1.6, gs * hw), Vector3(0.03, 0.26, 0.03), _m.frame, false)
	Geo.box(b, Vector3(hl * 0.48, 1.72, gs * hw), Vector3(hl * 0.98, 0.03, 0.03), _m.frame, false)
	var lower := Node3D.new()
	b.add_child(lower)
	_deck(lower, 0.32, rng, false, sleeper, gs)
	_deck(b, 1.38, rng, upper_bare, false, gs)
	# under it: a footlocker or an ammo box, boots
	if rng.randf() < 0.75:
		var lk := Node3D.new()
		b.add_child(lk)
		lk.position = Vector3(rng.randf_range(-0.45, 0.2), 0.0, -gs * 0.08)
		lk.rotation.y = rng.randf_range(-0.08, 0.08)
		if rng.randf() < 0.6:
			Geo.box(lk, Vector3(0, 0.16, 0), Vector3(0.78, 0.32, 0.42), _m.drab, false)
			Geo.box(lk, Vector3(0, 0.325, 0), Vector3(0.8, 0.02, 0.44), _m.drab_dark, false)
			for s: float in [-1.0, 1.0]:
				Geo.box(lk, Vector3(s * 0.25, 0.26, gs * 0.213), Vector3(0.05, 0.06, 0.008), _m.steel, false)
				Geo.box(lk, Vector3(s * 0.405, 0.2, 0), Vector3(0.012, 0.03, 0.12), _m.black, false)
		else:
			Geo.box(lk, Vector3(0, 0.12, 0), Vector3(0.3, 0.24, 0.16), _m.drab_dark, false)
			Geo.box(lk, Vector3(0, 0.255, 0), Vector3(0.32, 0.03, 0.17), _m.drab, false)
			Geo.box(lk, Vector3(0, 0.29, 0), Vector3(0.12, 0.012, 0.03), _m.black, false)
	if rng.randf() < 0.6:
		for k in 2:
			var boot := Node3D.new()
			b.add_child(boot)
			boot.position = Vector3(-hl - 0.1, 0.0, gs * (0.2 + k * 0.13))
			boot.rotation.y = rng.randf_range(-0.2, 0.2)
			Geo.box(boot, Vector3(0.05, 0.05, 0), Vector3(0.3, 0.1, 0.11), _m.black, false)
			Geo.box(boot, Vector3(-0.05, 0.17, 0), Vector3(0.12, 0.24, 0.1), _m.black, false)
	# a bag hung on the head post on its aisle side
	if rng.randf() < 0.55:
		var bag := Node3D.new()
		b.add_child(bag)
		bag.position = Vector3(hl + 0.03, 1.15, gs * (hw + 0.04))
		var bm: Material = _m.olive_dark if rng.randf() < 0.6 else _m.black
		Geo.capsule(bag, Vector3(0, -0.22, 0), 0.12, 0.5, bm).scale = Vector3(1.0, 1.0, 0.7)
		Geo.box(bag, Vector3(0, 0.08, 0), Vector3(0.02, 0.18, 0.02), bm, false)
	# solid low and high (the [E] ray reaches a sleeper through the gap between)
	Geo.blocker(b, Vector3(0, 0.3, 0), Vector3(BUNK_L + 0.05, 0.6, BUNK_W + 0.05))
	Geo.blocker(b, Vector3(0, 1.64, 0), Vector3(BUNK_L + 0.05, 0.56, BUNK_W + 0.05))
	lower.position = Vector3.ZERO
	return lower


## One deck at `y` (its slats' top) in the bunk's frame: a mattress in its sheet, the olive blanket over the foot half
## and folded back, a pillow at the head (+X). `bare`: a rolled blanket on the mattress, no sheet. `sleeper`: the
## blanket turned down to the foot so someone lies on the sheet under it (the blanket's top then at y 0.54).
static func _deck(p: Node3D, y: float, rng: RandomNumberGenerator, bare: bool, sleeper: bool, side: float) -> void:
	var hw := BUNK_W * 0.5 - 0.03
	Geo.box(p, Vector3(0, y + 0.02, 0), Vector3(BUNK_L - 0.08, 0.04, BUNK_W - 0.06), _m.frame, false)    # the spring base
	Geo.box(p, Vector3(0, y + 0.1, 0), Vector3(BUNK_L - 0.1, 0.12, hw * 2.0), _m.olive_dark if bare else _m.sheet, false)
	if bare:
		Geo.capsule(p, Vector3(-0.55, y + 0.24, 0), 0.08, hw * 2.0 - 0.05, _m.olive).rotation.x = PI / 2
		return
	var foot := -0.2 if not sleeper else -0.45
	var len := BUNK_L * 0.5 + foot + 0.45
	var blanket := Geo.box(p, Vector3(foot - len * 0.5 + 0.45 - 0.05, y + 0.18, 0), Vector3(len, 0.04, hw * 2.0 + 0.06), _m.olive, false)
	blanket.rotation.y = rng.randf_range(-0.04, 0.04)
	var fold := Geo.box(p, Vector3(foot + 0.34, y + 0.2, 0), Vector3(0.24, 0.05, hw * 2.0 + 0.04), _m.olive, false)
	fold.rotation.z = 0.08
	# the blanket's hang down the aisle side
	Geo.box(p, Vector3(foot - len * 0.5 + 0.4, y + 0.1, side * (hw + 0.035)), Vector3(len - 0.1, 0.16, 0.012), _m.olive, false)
	# a soft pillow: an oblong body with a puffed top, propped a little
	var pillow := Node3D.new()
	p.add_child(pillow)
	pillow.position = Vector3(BUNK_L * 0.5 - 0.27, y + 0.19, rng.randf_range(-0.03, 0.03))
	pillow.rotation = Vector3(0.0, rng.randf_range(-0.1, 0.1), 0.1)
	Geo.box(pillow, Vector3.ZERO, Vector3(0.32, 0.05, 0.54), _m.pillow, false)
	Geo.sphere(pillow, Vector3(0, 0.012, 0), 0.5, _m.pillow).scale = Vector3(0.34, 0.1, 0.57)


# --------------------------------------------------------------------------------------------
## A grey double locker against the far wall (facing the door), cases on top. (The one at the near left went when the
## room was halved: the bunks start at the door on both sides now.)
static func _lockers(r: Node3D) -> void:
	OfficeKit.lockers(r, Vector3((X0 + X1) * 0.5, 0, Z1 - 0.26), PI, 2, ["", ""], -1, 23)     # (solid of itself)
	# cases on top
	for c: Array in [[Vector3((X0 + X1) * 0.5 - 0.18, 1.8, Z1 - 0.28), _m.drab, Vector3(0.34, 0.16, 0.28)],
			[Vector3((X0 + X1) * 0.5 + 0.2, 1.8, Z1 - 0.28), _m.drab_dark, Vector3(0.36, 0.18, 0.3)]]:
		var at: Vector3 = c[0]
		var s: Vector3 = c[2]
		Geo.box(r, at + Vector3(0, s.y * 0.5, 0), s, c[1], false)
		Geo.box(r, at + Vector3(0, s.y + 0.012, 0), Vector3(s.x * 0.3, 0.025, 0.03), _m.black, false)       # its handle
		for k: float in [-1.0, 1.0]:
			Geo.box(r, at + Vector3(k * s.x * 0.3, s.y * 0.6, s.z * 0.5 + 0.004), Vector3(0.04, 0.03, 0.008), _m.steel, false)


# --------------------------------------------------------------------------------------------
## Two lights down the middle: a white tube fitting on the ceiling and a yellow caged lamp hung just under it, each
## with its light; a dim fill.
static func _lights(r: Node3D) -> void:
	var cx := (X0 + X1) * 0.5
	var housing := Mats.std(Color(0.85, 0.86, 0.84), 0.45)
	var tube := Mats.emissive(LAMP, 3.0, Color(0.92, 0.94, 0.93))
	var amber := Mats.emissive(AMBER, 2.4, Color(0.95, 0.8, 0.3))
	for z: float in LIGHT_ZS:
		Geo.box(r, Vector3(cx, HT - 0.04, z), Vector3(0.22, 0.08, 1.0), housing, false)
		Geo.box(r, Vector3(cx, HT - 0.083, z), Vector3(0.16, 0.008, 0.94), tube, false)
		var a := Geo.area_light(r, Vector3(cx, HT - 0.1, z), Vector2(0.16, 0.94), LAMP, 2.8, 8.0, true)
		a.light_volumetric_fog_energy = 0.3
		# the yellow lamp: a box under it, its lit face down, a wire guard round it
		var lz := z + 0.75
		PowerRoom._tube_in(r, Vector3(cx + 0.15, HT - 0.1, lz), Vector3(cx + 0.15, HT - 0.2, lz), 0.012, _m.conduit)
		Geo.box(r, Vector3(cx + 0.15, HT - 0.31, lz), Vector3(0.22, 0.2, 0.2), _m.yellow, false)
		Geo.box(r, Vector3(cx + 0.15, HT - 0.415, lz), Vector3(0.17, 0.01, 0.16), amber, false)
		for k in 3:
			Geo.box(r, Vector3(cx + 0.15, HT - 0.43, lz - 0.06 + k * 0.06), Vector3(0.21, 0.008, 0.008), _m.black, false)
		var w := Geo.omni(r, Vector3(cx + 0.15, HT - 0.55, lz), AMBER, 0.45, 3.8)
		w.light_volumetric_fog_energy = 0.0
		w.light_specular = 0.2
	var fill := Geo.omni(r, Vector3(cx, 1.3, (Z0 + Z1) * 0.5), Color(0.75, 0.8, 0.78), 0.65, 9.0)
	fill.light_specular = 0.0
	fill.light_volumetric_fog_energy = 0.0
