class_name BhsLine
extends Node3D
## One baggage line of the B1 hall (BaggageHall; 2026-12-03, user: "컨베이어 벨트가 뚝뚝 끊어져 있는 느낌이야. 적어도
## 3갈래의 컨베이어 밸트로 처음부터 끝까지 각각 연결되게 해줘. 그리고 각각의 컨베이어 벨트를 작동시킬수 있는 장치도"):
## one long run from a rubber-curtained hole in one wall, where bags come in, to a hole in another wall, where they go
## (user, the same day: "그냥 빙글빙글 도는 라인이 아니라 길게 처음부터 끝까지 나오고 들어가는 컨베이어 벨트가 3개";
## nothing goes round in a loop), its moving belt and bags, the motors' sound and its local control station (LCS): [E]
## on the station starts it — the horn sounds and the beacons flash for WARN seconds, then the drives wind up — or stops
## it (the belt runs down).
## BaggageHall builds the steel (it is batched with the hall's); this node owns what moves. Built under the hall at
## identity, so its local coordinates are the hall's.

signal toggled(on: bool)
signal refused                    # [E] on the station while the line has no power (set_powered)
signal power_changed(on: bool)

const STEP := 0.1           # a track is resampled every STEP metres
const WARN := 3.0           # the start-up warning (horn, beacons) before the belts move
const RAMP_UP := 2.2        # seconds to full speed
const RAMP_DOWN := 1.6
const TRAY := Vector3(0.66, 0.15, 0.92)      # a tray's size (width, wall height, length)
const BAG := Vector3(0.46, 0.26, 0.66)      # the bag meshes' own size (width, height, length); scaled per bag

var number := 1
var main: Dictionary                        # {p: PackedVector3Array, b: Array[Basis], len: float}
var speed := 0.9                            # m/s at full run
var running := false                        # switched on (and past the warning)
var starting := false                       # in the warning
var run := 0.0                              # 0..1, the drives' speed
var travel := 0.0
var belts: Array[ShaderMaterial] = []
var bags: Array = []                        # on the track, front (largest s) first
var bag_mats: Array = []
var trim_mat: Material
var across_max := 0.12                      # how far off the middle a random bag may sit (narrow belts: less)
var yaw_max := 0.35                         # and how far turned
var gap := 0.95                             # bags never closer than this (centre to centre)
var trays := false                          # its bags ride in trays (LINE 2)
var tray_mat: Material
var use: Interactable                       # the station's [E]
var rng := RandomNumberGenerator.new()
var powered := true                         # off (set_powered): the station is dead — [E] only beeps, NO PWR
var jammed := false                         # a bag has stopped on the belt (a "hold" bag): JAM, the amber light on
var fault := false                          # tripped (set_fault): it will not start — [E] beeps, FAULT, `refused`
var spawning := true                        # new bags come in at the start while it runs (a story can stop them)

var _emit: Array[AudioStreamPlayer3D] = []
var _emit_db: Array[float] = []
var _drives: Array[Vector3] = []
var _beacons: Array = []                    # [material, light]
var _lamp := {}                             # the station's stack light: green / amber / red materials
var _lamp_light: OmniLight3D
var _lcd: Label3D
var _leds: Array[StandardMaterial3D] = []
var _since := 0.0
var _gap := 2.0
var _token := 0
var _t := 0.0

static var _meshes := {}


# --------------------------------------------------------------------------------------------
# tracks
## A path (BaggageHall._path frames) resampled every STEP: positions and the belt's frame there (x = left across it,
## y = up off it, z = along it).
static func sample(path: Array) -> Dictionary:
	var total: float = (path.back() as Dictionary).s
	var n := int(ceil(total / STEP)) + 1
	var ps := PackedVector3Array()
	var bs: Array[Basis] = []
	var i := 0
	for k in n:
		var s := minf(k * STEP, total)
		while i < path.size() - 2 and float((path[i + 1] as Dictionary).s) < s:
			i += 1
		var a: Dictionary = path[i]
		var b: Dictionary = path[i + 1]
		var f := clampf((s - float(a.s)) / maxf(float(b.s) - float(a.s), 0.0001), 0.0, 1.0)
		var t := (a.t as Vector3).lerp(b.t, f).normalized()
		var l := (a.l as Vector3).lerp(b.l, f).normalized()
		ps.append((a.p as Vector3).lerp(b.p, f))
		bs.append(Basis(l, t.cross(l), t))
	return {"p": ps, "b": bs, "len": total}


## Where a bag `across` the belt and turned `yaw` on it sits at `s` along `track` (its bottom on the belt).
static func xf_at(track: Dictionary, s: float, across := 0.0, yaw := 0.0) -> Transform3D:
	var ps: PackedVector3Array = track.p
	var bs: Array = track.b
	var x := clampf(s / STEP, 0.0, ps.size() - 1.001)
	var i := int(x)
	var b: Basis = bs[i]
	return Transform3D(b * Basis(Vector3.UP, yaw), ps[i].lerp(ps[i + 1], x - i) + b.x * across)


# --------------------------------------------------------------------------------------------
# bags
## The two suitcase meshes (plain / ribbed), BAG-sized, lying on their backs: surface 0 the shell (its colour per bag),
## surface 1 the black parts (the zip's seam, corner caps, the handle, the wheels).
static func bag_mesh(ribbed: bool) -> ArrayMesh:
	if _meshes.has(ribbed):
		return _meshes[ribbed]
	var unit := BoxMesh.new()
	var s := BAG
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trim := SurfaceTool.new()
	trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	var put := func(st: SurfaceTool, c: Vector3, size: Vector3) -> void:
		st.append_from(unit, 0, Transform3D(Basis.from_scale(size), c))
	put.call(shell, Vector3(0, s.y * 0.5, 0), s - Vector3(0.02, 0.02, 0.02))
	put.call(shell, Vector3(0, s.y * 0.5, 0), Vector3(s.x, s.y - 0.06, s.z - 0.04))
	if ribbed:
		for i in 5:
			put.call(shell, Vector3(-s.x * 0.32 + i * s.x * 0.16, s.y - 0.004, 0), Vector3(0.03, 0.018, s.z * 0.82))
	put.call(trim, Vector3(0, s.y * 0.5, 0), Vector3(s.x + 0.006, 0.012, s.z + 0.006))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		put.call(trim, Vector3(c.x * (s.x * 0.5 - 0.03), s.y * 0.5, c.y * (s.z * 0.5 - 0.03)), Vector3(0.07, s.y + 0.004, 0.07))
	put.call(trim, Vector3(s.x * 0.5 + 0.015, s.y * 0.5, 0), Vector3(0.03, 0.04, 0.16))
	for sx in [-1.0, 1.0]:
		put.call(trim, Vector3(sx * s.x * 0.36, s.y * 0.5, s.z * 0.5 + 0.02), Vector3(0.05, 0.05, 0.04))
	var m := shell.commit()
	trim.commit(m)
	_meshes[ribbed] = m
	return m


## A new bag node: `size` (width, height, length), `mat` its shell, ribbed or plain.
func make_bag(size: Vector3, mat: Material, ribbed: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = bag_mesh(ribbed)
	mi.set_surface_override_material(0, mat)
	mi.set_surface_override_material(1, trim_mat)
	add_child(mi)
	return mi


## The tray mesh (TRAY: width, wall height, length): an open grey tub with a flat floor, sloped walls and a rolled
## lip, its bottom at y 0, its length along +Z (the photo's tray line).
static func tray_mesh() -> ArrayMesh:
	if _meshes.has("tray"):
		return _meshes["tray"]
	var unit := BoxMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := TRAY.x
	var h := TRAY.y
	var l := TRAY.z
	var t := 0.014
	var put := func(c: Vector3, size: Vector3, b := Basis()) -> void:
		st.append_from(unit, 0, Transform3D(b * Basis.from_scale(size), c))
	put.call(Vector3(0, t * 0.5, 0), Vector3(w - 0.06, t, l - 0.06))
	var lean := 0.1
	for sd in [-1.0, 1.0]:
		put.call(Vector3(sd * (w * 0.5 - 0.03 - t * 0.5), h * 0.5, 0), Vector3(t, h, l - 0.04), Basis(Vector3(0, 0, 1), -sd * lean))
		put.call(Vector3(0, h * 0.5, sd * (l * 0.5 - 0.03 - t * 0.5)), Vector3(w - 0.04, h, t), Basis(Vector3(1, 0, 0), sd * lean))
		put.call(Vector3(sd * (w * 0.5 - 0.012), h - 0.01, 0), Vector3(0.026, 0.022, l))
		put.call(Vector3(0, h - 0.01, sd * (l * 0.5 - 0.012)), Vector3(w, 0.022, 0.026))
		# a hand hold in each end
		put.call(Vector3(0, h - 0.045, sd * (l * 0.5 - 0.02)), Vector3(0.16, 0.012, 0.03))
	# runners under it
	for sx in [-0.2, 0.2]:
		put.call(Vector3(sx * w, 0.004, 0), Vector3(0.04, 0.008, l - 0.12))
	st.generate_normals()
	var m := st.commit()
	_meshes["tray"] = m
	return m


## A tray with (most of the time) a bag lying in it: a node of its own on the line ("custom").
func _random_tray() -> Dictionary:
	var root := Node3D.new()
	add_child(root)
	var tm := MeshInstance3D.new()
	tm.mesh = tray_mesh()
	tm.material_override = tray_mat
	root.add_child(tm)
	if rng.randf() < 0.82:
		var size := Vector3(rng.randf_range(0.34, 0.5), rng.randf_range(0.18, 0.28), rng.randf_range(0.5, 0.74))
		var bag := make_bag(size, bag_mats[rng.randi() % bag_mats.size()], rng.randf() < 0.4)
		bag.reparent(root, false)
		bag.transform = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)) * Basis.from_scale(size / BAG), Vector3(0, 0.016, 0))
	return {"n": root, "sz": BAG, "a": rng.randf_range(-across_max, across_max), "y": rng.randf_range(-yaw_max, yaw_max),
		"s": 0.0, "custom": true}


func _random_bag() -> Dictionary:
	if trays:
		return _random_tray()
	var size := Vector3(rng.randf_range(0.36, 0.52), rng.randf_range(0.2, 0.3), rng.randf_range(0.52, 0.78))
	var n := make_bag(size, bag_mats[rng.randi() % bag_mats.size()], rng.randf() < 0.4)
	return {"n": n, "sz": size, "a": rng.randf_range(-across_max, across_max), "y": rng.randf_range(-yaw_max, yaw_max), "s": 0.0}


## Puts a bag on the main track at `s` (kept in order, front first); `preset` = {sz, mat, ribbed, a, y} for the
## picture's own cases, else a random one.
func add_bag(s: float, preset := {}) -> void:
	var b: Dictionary
	if preset.is_empty():
		b = _random_bag()
	else:
		b = {"n": make_bag(preset.sz, preset.mat, preset.ribbed), "sz": preset.sz, "a": preset.a, "y": preset.y}
	b.s = s
	var i := 0
	while i < bags.size() and float(bags[i].s) > s:
		i += 1
	bags.insert(i, b)
	_place(b, main, s)


func _place(b: Dictionary, track: Dictionary, s: float) -> void:
	var xf := xf_at(track, s, b.a, b.y)
	if b.get("custom", false):
		(b.n as Node3D).transform = xf                       # (a node of its own, built to size)
		return
	(b.n as Node3D).transform = Transform3D(xf.basis * Basis.from_scale(b.sz / BAG), xf.origin)


## A bag that is not one of the line's own: `node` (built to size, its bottom at its origin, its length along +Z) is
## put on the belt at `s`; with `hold` >= 0 it rides only as far as there and then stays put while the belt runs on
## under it (the bags behind it stop at their gap: a jam — `jammed`, the station reads JAM). The line keeps the node
## (it is reparented under the line).
func add_custom(node: Node3D, s: float, hold := -1.0, across := 0.0, yaw := 0.0) -> Dictionary:
	if node.get_parent():
		node.reparent(self, false)
	else:
		add_child(node)
	var b := {"n": node, "sz": BAG, "a": across, "y": yaw, "s": s, "custom": true, "hold": hold}
	var i := 0
	while i < bags.size() and float(bags[i].s) > s:
		i += 1
	bags.insert(i, b)
	_place(b, main, s)
	return b


## Takes a bag off the line (it is not freed: the caller has it).
func take_off(node: Node3D) -> void:
	for i in bags.size():
		if bags[i].n == node:
			bags.remove_at(i)
			break
	if jammed:
		var still := false
		for b: Dictionary in bags:
			if b.get("held", false):
				still = true
		if not still:
			jammed = false
			_show_state()


## Lets a held bag (add_custom's `hold`) ride on; the line is no longer jammed once nothing else is held.
func release(rec: Dictionary) -> void:
	rec.hold = -1.0
	rec.held = false
	var still := false
	for b: Dictionary in bags:
		if b.get("held", false) and not b.get("quiet", false):
			still = true
	if jammed != still:
		jammed = still
		_show_state()


## Trips the line (a story's breakdown) or clears it: tripped, a running line runs down and [E] only beeps (FAULT).
func set_fault(on: bool) -> void:
	if fault == on:
		return
	fault = on
	if on and (running or starting):
		stop()
	_show_state()


## Where `node` is along the line (-1: not on it).
func s_of(node: Node3D) -> float:
	for b: Dictionary in bags:
		if b.n == node:
			return float(b.s)
	return -1.0


## The line's power (fed from the control room — the story's): off, the station is dark and [E] only beeps (NO PWR);
## a running line runs down.
func set_powered(on: bool) -> void:
	if powered == on:
		return
	powered = on
	if not on and (running or starting):
		stop()
	_show_state()
	power_changed.emit(on)


## Fills the line as it stands when you first come down: bags spaced along it (not in its first or last metres, by
## the holes). `keep` = [from, to] ranges of s with bags already placed.
func populate(keep: Array = []) -> void:
	var s := 1.5
	var end: float = main.len - 2.0
	while s < end:
		var free := true
		for r: Vector2 in keep:
			if s > r.x - gap and s < r.y + gap:
				free = false
		if free:
			add_bag(s)
		s += rng.randf_range(1.6, 4.6)


# --------------------------------------------------------------------------------------------
# sound, beacons, the station
## A looping emitter on the line at `pos` (the belt running over its rollers).
func add_emitter(pos: Vector3, db := -9.0) -> void:
	var p := Snd.make_loop("bhs_conveyor_loop", self, db, 4.0, 32.0)
	p.position = pos
	_emit.append(p)
	_emit_db.append(db)


## Where a drive is (its start / stop sounds come from there).
func add_drive(pos: Vector3) -> void:
	_drives.append(pos)


## An amber beacon on a short post at `pos` (its foot): flashes through the start-up warning.
func add_beacon(pos: Vector3, mats: Dictionary) -> void:
	Geo.cyl(self, pos + Vector3(0, 0.05, 0), 0.05, 0.1, mats.steel_dark)
	var m := Mats.emissive(Color(1.0, 0.55, 0.05), 0.0, Color(0.5, 0.3, 0.02))
	var lamp := Geo.cyl(self, pos + Vector3(0, 0.17, 0), 0.055, 0.14, m)
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Geo.cyl(self, pos + Vector3(0, 0.25, 0), 0.04, 0.02, mats.black)
	var l := Geo.omni(self, pos + Vector3(0, 0.2, 0), Color(1.0, 0.5, 0.08), 0.0, 5.0)
	l.light_volumetric_fog_energy = 1.2
	l.visible = false
	l.light_specular = 0.2
	_beacons.append([m, l])


const DESK_TOP := 0.92                 # the line control desk's top (build_station on a desk)


## The local control station: a grey box on a post facing +Z in `xf` (its foot): the line's name plate, an amber
## readout (STOP / START / RUN), a strip of LEDs that chase while it runs, green start / red stop buttons, a red
## emergency stop on a yellow plate, a key switch, a warning sticker, a stack light on top (green / amber / red).
func build_station(xf: Transform3D, mats: Dictionary, desk := false) -> void:
	var root := Node3D.new()
	root.name = "Station%d" % number
	add_child(root)
	root.transform = xf
	# (on a desk, 2026-12-12: the same panel without its pedestal, its cabinet's foot (y 1.0) set on the desk top and
	# leant back toward the hall; its stack light stands upright behind it)
	var st := root
	if desk:
		st = Node3D.new()
		st.name = "Face"
		root.add_child(st)
		st.transform = Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0, DESK_TOP + 0.02, 0.06)) * Transform3D(Basis(), Vector3(0, -1.0, 0))
	else:
		Geo.box(st, Vector3(0, 0.01, 0), Vector3(0.4, 0.02, 0.34), mats.steel_dark, false)
		Geo.box(st, Vector3(0, 0.52, -0.02), Vector3(0.1, 1.0, 0.1), mats.cabinet, false)
	Geo.box(st, Vector3(0, 1.32, 0), Vector3(0.54, 0.64, 0.24), mats.cabinet, false)
	Geo.box(st, Vector3(0, 1.645, 0), Vector3(0.56, 0.02, 0.26), mats.steel_dark, false)
	Geo.box(st, Vector3(0, 1.31, 0.121), Vector3(0.48, 0.58, 0.004), mats.steel_dark, false)
	if not desk:
		Geo.blocker(st, Vector3(0, 0.82, -0.02), Vector3(0.54, 1.64, 0.24))
	# the name plate (white, black stencil) and the amber readout
	Geo.box(st, Vector3(0, 1.54, 0.125), Vector3(0.38, 0.1, 0.004), mats.label, false)
	var name_l := Geo.label(st, "LINE %d · %d번 라인" % [number, number], Vector3(0, 1.54, 0.128), 0.0, 40,
		Color(0.06, 0.06, 0.06), 0.0016, false, "print")
	name_l.outline_size = 0
	Geo.box(st, Vector3(0, 1.445, 0.125), Vector3(0.22, 0.07, 0.006), mats.black, false)
	_lcd = Geo.label(st, "STOP", Vector3(0, 1.445, 0.129), 0.0, 40, Color(1.0, 0.55, 0.1), 0.0014, false, "led")
	_lcd.modulate = Color(1.0, 0.5, 0.08)
	# the mimic strip: the line drawn as a bar, LEDs along it
	Geo.box(st, Vector3(0, 1.37, 0.125), Vector3(0.4, 0.05, 0.004), mats.black, false)
	Geo.box(st, Vector3(0, 1.37, 0.1295), Vector3(0.34, 0.006, 0.002), mats.label, false)
	for i in 7:
		var m := Mats.emissive(Color(0.15, 1.0, 0.35), 0.0, Color(0.02, 0.08, 0.03))
		var led := Geo.box(st, Vector3(-0.15 + i * 0.05, 1.37, 0.1305), Vector3(0.014, 0.014, 0.006), m, false)
		led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_leds.append(m)
	# buttons: start (green), stop (red), the key switch; the emergency stop on its yellow plate
	for b in [[-0.14, mats.btn_green], [-0.04, mats.btn_red]]:
		Geo.box(st, Vector3(b[0], 1.22, 0.125), Vector3(0.075, 0.075, 0.006), mats.steel_dark, false)
		var c := Geo.cyl(st, Vector3(b[0], 1.22, 0.136), 0.027, 0.022, b[1])
		c.rotation.x = PI / 2
		Geo.box(st, Vector3(b[0], 1.165, 0.125), Vector3(0.06, 0.016, 0.004), mats.label, false)
	var key := Geo.cyl(st, Vector3(-0.14, 1.1, 0.13), 0.022, 0.012, mats.galv)
	key.rotation.x = PI / 2
	Geo.box(st, Vector3(-0.14, 1.1, 0.138), Vector3(0.006, 0.026, 0.006), mats.black, false)
	Geo.box(st, Vector3(0.13, 1.18, 0.125), Vector3(0.13, 0.13, 0.006), mats.sticker, false)
	var es := Geo.cyl(st, Vector3(0.13, 1.18, 0.145), 0.045, 0.03, mats.btn_red)
	es.rotation.x = PI / 2
	var es2 := Geo.cyl(st, Vector3(0.13, 1.18, 0.128), 0.022, 0.03, mats.black)
	es2.rotation.x = PI / 2
	Geo.box(st, Vector3(-0.02, 1.07, 0.125), Vector3(0.16, 0.06, 0.004), mats.sticker, false)
	# the stack light (on a desk: upright on the desk top behind the panel's corner)
	var sp: Node3D = root if desk else st
	var sl := Vector3(0.33, DESK_TOP + 0.03 - 1.69, -0.22) if desk else Vector3.ZERO
	Geo.cyl(sp, sl + Vector3(0, 1.69, 0), 0.014, 0.08, mats.galv)
	var y := 1.73
	for c in [["green", Color(0.1, 1.0, 0.3)], ["amber", Color(1.0, 0.55, 0.05)], ["red", Color(1.0, 0.07, 0.04)]]:
		var m := Mats.emissive(c[1], 0.0, (c[1] as Color) * 0.32)
		var seg := Geo.cyl(sp, sl + Vector3(0, y + 0.04, 0), 0.042, 0.075, m)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Geo.cyl(sp, sl + Vector3(0, y + 0.0805, 0), 0.044, 0.006, mats.black)
		_lamp[c[0]] = m
		y += 0.083
	Geo.cyl(sp, sl + Vector3(0, y + 0.012, 0), 0.036, 0.024, mats.black)
	_lamp_light = Geo.omni(sp, sl + Vector3(0, 1.85, 0.12), Color(1.0, 0.1, 0.05), 0.25, 2.2)
	_lamp_light.light_specular = 0.1
	_lamp_light.light_volumetric_fog_energy = 0.4
	use = Interactable.create(st, Vector3(0, 1.31, 0.145), Vector3(0.5, 0.58, 0.05), "", toggle)
	use.press_sound = ""
	use.name = "LineUse%d" % number
	_show_state()


func _prompt() -> String:
	return (tr("%d번 라인 정지") if running or starting else tr("%d번 라인 가동")) % number


# --------------------------------------------------------------------------------------------
# running
## [E] on the station: start (warning first) or stop.
func toggle() -> void:
	if running or starting:
		stop()
	else:
		start()


func start() -> void:
	if running or starting:
		return
	if not powered or fault:
		Snd.play_at("button_press", use.global_position, -4.0, 0.9, 3.0)
		Snd.play_at("beep_error", use.global_position, -10.0, 1.0, 3.0)
		if not powered:
			_nopower_flash()
		refused.emit()
		return
	starting = true
	_token += 1
	var tok := _token
	Snd.play_at("button_press", use.global_position, -2.0, 1.0, 3.0)
	Snd.play_at("bhs_horn", use.global_position + Vector3(0, 0.5, 0), -4.0, 1.0, 9.0, 70.0)
	if not _drives.is_empty():
		Snd.play_at("bhs_horn", to_global(_drives[0]) + Vector3(0, 1.5, 0), -6.0, 0.98, 9.0, 70.0)
	_show_state()
	await get_tree().create_timer(WARN).timeout
	if tok != _token or not starting:
		return
	starting = false
	running = true
	for d in _drives:
		Snd.play_at("bhs_motor_start", to_global(d), -4.0, randf_range(0.95, 1.05), 5.0, 40.0)
	_show_state()
	toggled.emit(true)


func stop() -> void:
	if not running and not starting:
		return
	_token += 1
	var was := running
	running = false
	starting = false
	Snd.play_at("button_press", use.global_position, -2.0, 0.9, 3.0)
	if was:
		for d in _drives:
			Snd.play_at("bhs_motor_stop", to_global(d), -4.0, randf_range(0.95, 1.05), 5.0, 40.0)
	_show_state()
	toggled.emit(false)


func _show_state() -> void:
	if use:
		use.prompt = _prompt()
	if _lcd:
		var txt := "RUN" if running else ("START" if starting else "STOP")
		if not powered:
			txt = ""
		elif fault and not running and not starting:
			txt = "FAULT"
		elif jammed:
			txt = "JAM"
		Geo.set_text(_lcd, txt)
	if _lamp.is_empty():
		return
	(_lamp.green as StandardMaterial3D).emission_energy_multiplier = 4.0 if running and not jammed else 0.0
	(_lamp.red as StandardMaterial3D).emission_energy_multiplier = 0.0 if running or starting or not powered else 3.5
	if not starting and not jammed:
		(_lamp.amber as StandardMaterial3D).emission_energy_multiplier = 0.0
	if fault and powered and not running and not starting:
		(_lamp.amber as StandardMaterial3D).emission_energy_multiplier = 3.0
	_lamp_light.visible = powered
	_lamp_light.light_color = Color(0.15, 1.0, 0.35) if running else (Color(1.0, 0.55, 0.05) if starting else Color(1.0, 0.1, 0.05))
	if jammed:
		_lamp_light.light_color = Color(1.0, 0.55, 0.05)
	if not running:
		for m in _leds:
			m.emission_energy_multiplier = 0.0


## [E] on a dead station: the readout shows NO PWR a moment.
func _nopower_flash() -> void:
	if _lcd == null:
		return
	_lcd.visible = true
	Geo.set_text(_lcd, "NO PWR")
	await get_tree().create_timer(1.4).timeout
	if not powered:
		Geo.set_text(_lcd, "")


func _process(dt: float) -> void:
	_t += dt
	run = move_toward(run, 1.0 if running else 0.0, dt / (RAMP_UP if running else RAMP_DOWN))
	var k := run * run * (3.0 - 2.0 * run)
	var ds := speed * k * dt
	if ds > 0.0:
		travel += ds
		for m in belts:
			m.set_shader_parameter("travel", travel)
		_move(ds)
		if running:
			_spawn(ds)
	_sound(k)
	_lights()


## Moves the bags `ds` along; the front one goes on into the hole at the end, inside the wall, and is gone.
func _move(ds: float) -> void:
	var limit := INF
	var i := 0
	while i < bags.size():
		var b: Dictionary = bags[i]
		var ns: float = b.s + ds
		if i == 0 and ns >= main.len and float(b.get("hold", -1.0)) < 0.0:
			(b.n as Node).queue_free()
			bags.remove_at(0)
			continue
		ns = minf(ns, limit)
		var hold := float(b.get("hold", -1.0))
		if hold >= 0.0 and ns >= hold:
			ns = maxf(hold, float(b.s))
			if not b.get("held", false):
				b.held = true
				if not b.get("quiet", false):
					jammed = true
					_show_state()
		if ns > b.s:
			b.s = ns
			_place(b, main, ns)
		limit = float(b.s) - gap
		i += 1


## New bags come in at the start with gaps, now and then a few close together.
func _spawn(ds: float) -> void:
	if not spawning:
		return
	_since += ds
	if _since < _gap:
		return
	if not bags.is_empty() and float(bags.back().s) < gap + 0.1:
		return
	_since = 0.0
	_gap = rng.randf_range(maxf(1.1, gap + 0.1), maxf(1.6, gap + 0.5)) if rng.randf() < 0.3 else rng.randf_range(2.2, 5.5)
	var b := _random_bag()
	b.s = 0.0
	bags.append(b)
	_place(b, main, 0.0)


func _sound(k: float) -> void:
	for i in _emit.size():
		var p := _emit[i]
		if k > 0.01:
			if not p.playing:
				p.play(randf() * 3.0)
			p.volume_db = _emit_db[i] + linear_to_db(k)
			p.pitch_scale = lerpf(0.6, 1.0, k)
		elif p.playing:
			p.stop()


func _lights() -> void:
	var flash := 0.0
	if starting:
		flash = 1.0 if fmod(_t, 0.5) < 0.28 else 0.0
		(_lamp.amber as StandardMaterial3D).emission_energy_multiplier = 4.5 * flash
		_lamp_light.light_energy = 0.15 + 0.5 * flash
	elif jammed and _lamp_light:
		var j := 1.0 if fmod(_t, 0.8) < 0.45 else 0.0          # the amber light blinks while it is jammed
		(_lamp.amber as StandardMaterial3D).emission_energy_multiplier = 4.5 * j
		_lamp_light.light_energy = 0.12 + 0.4 * j
	elif _lamp_light:
		_lamp_light.light_energy = 0.3 if running else 0.22
	for bc: Array in _beacons:
		(bc[0] as StandardMaterial3D).emission_energy_multiplier = 6.0 * flash
		(bc[1] as OmniLight3D).light_energy = 1.4 * flash
		(bc[1] as OmniLight3D).visible = flash > 0.0
	if running and not _leds.is_empty():
		var at := int(travel / 0.35) % _leds.size()
		for i in _leds.size():
			_leds[i].emission_energy_multiplier = 4.0 if i == at else 0.6
