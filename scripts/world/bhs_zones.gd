class_name BhsZones
extends RefCounted
## The B1 baggage hall's working areas round its four lines (user: "공간 너무 뜬금없고 허접하고 비어있는곳도 많아";
## RE-LAID 2026-12-14 round the control room, user: "공간도 너무 넓고 공간 분리가 안되어있는거 같아. 동선도 복잡하고"):
##   - 수하물 관제실 (BHS control room): a glazed room in the south-west corner, between the lobby (its east door) and
##     the walking strip north of it (its north door): two console rows facing a video wall of camera feeds with the
##     four lines' mimic panel in its middle (a line's strip turns green while it runs: BhsLine.toggled), the
##     supervisor's desk, lockers, a water cooler, the lines' power panel. Green walkways: the lift to its east door,
##     its north door to the strip along the storage room's door.
##   - 동력반실 (MCC room): a closed room east of the lobby (its door off the lobby): the lines' motor control lineup on
##     its east wall, spare parts, belt rolls, a scissor lift.
##   - 수하물 스캔: the painted bays round each line's scan station (the stations are BaggageHall._scan_station).
##   - 미분류 수하물 (problem bags) in the north-west, behind the west lines: shelves of tagged cases, roll cages, a
##     tag desk and a scale.
##   - The north-east, behind the east lines: the handlers' corner (lockers, a bench, a cooler, a vending machine, a
##     table), spare-part racking, a forklift.
##   - Extinguishers on the columns.
## Built from BaggageHall._build before its batches are flushed (it draws through the hall's batched helpers); the hall
## keeps this object (BaggageHall.zones) so the mimic panel's signal handlers stay alive.

const Y := BaggageHall.DECK_Y
const HT := BaggageHall.HT
const X0 := BaggageHall.X0
const X1 := BaggageHall.X1
const Z0 := BaggageHall.Z0
const Z1 := BaggageHall.Z1
const CONTROL := Rect2(X0 + 0.05, BaggageHall.SOUTH, -4.2 - X0 - 0.05, -BaggageHall.SOUTH - 0.05)   # the control room
                                                         # (x -13.95..-4.2, z -10.6..-0.05), in the south-west corner
const NORTH_DOOR_X := -8.0                               # the control room's north door (onto the walking strip)
const MIMIC_Y := 2.29                                   # the mimic panel's middle on the video wall
const KU := 2.75 / (Z1 - Z0)                             # hall metres to mimic metres (the hall's length, its width)
const KV := 0.68 / (X1 - X0)
const BAG_MATS := ["case_red", "case_red2", "case_silver", "case_dark", "case_navy", "case_green", "case_grey",
	"case_blue", "case_purple", "case_orange"]
const LIGHT := Color(0.9, 0.94, 1.0)

var h: BaggageHall
var m: Dictionary
var rng := RandomNumberGenerator.new()


func build(hall: BaggageHall) -> void:
	h = hall
	m = hall._m
	rng.seed = 20261204
	_mats()
	_walkways()
	_control_room()
	_problem_bags()
	_scan_zone()
	_mcc_room()
	_north_east()
	_column_ids()


# --------------------------------------------------------------------------------------------
# materials and small helpers
func _mats() -> void:
	var o := BaggageHall.ORIGIN
	m.paint_green = Mats.shader_mat("res://shaders/floor_paint.gdshader", {"origin": o, "wear": 0.45, "color": Color(0.09, 0.34, 0.16), "shine": 0.0})
	m.paint_white = Mats.shader_mat("res://shaders/floor_paint.gdshader", {"origin": o, "wear": 0.5, "color": Color(0.7, 0.7, 0.66), "shine": 0.0})
	m.rack_blue = h._w(Color(0.07, 0.18, 0.4), {"metallic": 0.25, "rust": 0.12, "scratches": 0.7, "scratch_color": Color(0.5, 0.52, 0.52)})
	m.rack_orange = h._w(Color(0.68, 0.22, 0.03), {"metallic": 0.15, "rust": 0.2, "scratches": 0.8, "scratch_color": Color(0.45, 0.45, 0.43)})
	m.chest_red = h._w(Color(0.46, 0.04, 0.03), {"metallic": 0.3, "rust": 0.08, "scratches": 0.6, "scratch_color": Color(0.55, 0.55, 0.55)})
	m.fork = h._w(Color(0.5, 0.1, 0.04), {"metallic": 0.12, "rust": 0.2, "grime": 0.7, "scratches": 0.8})
	m.room_wall = h._m.hallway          # (the rooms' walls: the 4F corridors', BaggageHall._mats)
	m.panel = h._w(Color(0.6, 0.6, 0.57), {"metallic": 0.1, "rust": 0.06, "grime": 0.5, "scratches": 0.4})
	m.stainless = h._w(Color(0.6, 0.62, 0.62), {"metallic": 0.6, "roughness": 0.35, "rust": 0.02, "scratches": 0.5})
	m.glass = Mats.get_mat("glass")
	m.plate_dark = Mats.std(Color(0.09, 0.1, 0.11), 0.6)
	m.plate_white = Mats.std(Color(0.8, 0.8, 0.77), 0.6)
	m.plate_red = Mats.std(Color(0.5, 0.03, 0.03), 0.5)
	m.mimic_bg = Mats.std(Color(0.03, 0.05, 0.08), 0.4)
	var on := Mats.emissive(Color(0.15, 1.0, 0.4), 3.2, Color(0.05, 0.3, 0.1))
	var off := Mats.emissive(Color(1.0, 0.42, 0.05), 0.7, Color(0.2, 0.08, 0.01))
	var outline := Mats.emissive(Color(0.55, 0.62, 0.7), 0.45, Color(0.1, 0.12, 0.14))
	for mat: StandardMaterial3D in [on, off, outline]:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.strip_on = on
	m.strip_off = off
	m.mimic_line = outline
	var dead := Mats.emissive(Color(0.55, 0.06, 0.05), 0.35, Color(0.12, 0.03, 0.03))
	dead.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.strip_dead = dead
	m.screen = Mats.emissive(Color(0.25, 0.45, 0.85), 1.4, Color(0.02, 0.04, 0.08))
	m.lamp_white = Mats.emissive(Color(1.0, 0.97, 0.9), 3.0, Color(0.8, 0.8, 0.78))
	m.vend = Mats.emissive(Color(0.85, 0.9, 1.0), 1.3, Color(0.6, 0.62, 0.65))
	m.gas_green = Mats.std(Color(0.06, 0.28, 0.12), 0.4, 0.3)
	m.gas_grey = Mats.std(Color(0.35, 0.36, 0.37), 0.4, 0.4)
	m.drum_blue = Mats.std(Color(0.06, 0.16, 0.38), 0.45, 0.3)
	m.ext_red = Mats.std(Color(0.55, 0.03, 0.02), 0.35, 0.2)
	m.tag = Mats.std(Color(0.85, 0.84, 0.78), 0.7)
	m.cloth_a = Mats.std(Color(0.22, 0.24, 0.3), 0.9)
	m.cloth_b = Mats.std(Color(0.55, 0.5, 0.42), 0.9)
	m.cloth_c = Mats.std(Color(0.4, 0.1, 0.1), 0.9)
	m.peg = Mats.std(Color(0.62, 0.58, 0.48), 0.8)
	for k in ["paint_green", "paint_white", "tag", "screen", "lamp_white"]:
		h._no_shadow[(m[k] as Material).get_instance_id()] = true


func _bag_mat() -> Material:
	return m[BAG_MATS[rng.randi() % BAG_MATS.size()]]


## `v` in the frame turned by `bs` at `at`.
static func _p(at: Vector3, bs: Basis, v: Vector3) -> Vector3:
	return at + bs * v


## `text` on a plate sized to it: `at` is the plate's face (its middle), `yaw` turns the face (0 = facing +Z); the
## plate is `depth` deep behind it (mount it 2 mm off what it hangs on). `both` prints the back too. Returns its size.
func _plate(text: String, at: Vector3, yaw: float, px: float, plate: Material, ink: Color, style := "print",
		both := false, depth := 0.02) -> Vector2:
	var bs := Basis(Vector3.UP, yaw)
	var n := bs * Vector3(0, 0, 1)
	var l := Geo.label(h, text, at + n * 0.0015, yaw, 64, ink, px, false, style)
	var sz := l.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 64) * px
	var w := sz.x + maxf(0.16, sz.y * 1.2)
	var ht := sz.y * 1.6 + 0.04
	var mg := Geo.label_margin(w, ht)
	Geo.fit(l, w - mg * 2.0 - 0.004, ht - mg * 2.0 - 0.004)
	Geo.box(h, at - n * depth * 0.5, Vector3(w, ht, depth), plate, false, yaw)     # (its own mesh: the label audit measures text against it)
	if both:
		Geo.fit(Geo.label(h, text, at - n * (depth + 0.0015), yaw + PI, 64, ink, px, false, style), w - mg * 2.0 - 0.004, ht - mg * 2.0 - 0.004)
	return Vector2(w, ht)


## A painted rectangle on the floor: `c` its middle, `w` along x, `d` along z.
func _bay(c: Vector3, w: float, d: float, mat: Material, t := 0.08, y := 0.0025) -> void:
	h._box(mat, Vector3(c.x, c.y + y, c.z - d * 0.5), Vector3(w, 0.004, t))
	h._box(mat, Vector3(c.x, c.y + y, c.z + d * 0.5), Vector3(w, 0.004, t))
	h._box(mat, Vector3(c.x - w * 0.5, c.y + y, c.z), Vector3(t, 0.004, d - t))
	h._box(mat, Vector3(c.x + w * 0.5, c.y + y, c.z), Vector3(t, 0.004, d - t))


## A fitting under a deck's slab (the space under the decks has no light of its own otherwise).
func _deck_light(at: Vector3, ln: float, energy := 2.2) -> void:
	h._box(m.fit_body, at + Vector3(0, 0.03, 0), Vector3(0.22, 0.06, ln))
	h._box(m.tube, at + Vector3(0, -0.012, 0), Vector3(0.14, 0.012, ln - 0.08))
	var l := Geo.area_light(h, at + Vector3(0, -0.03, 0), Vector2(0.16, ln - 0.1), LIGHT, energy, 7.5)
	l.light_volumetric_fog_energy = 0.25


## An upright suitcase standing at `at` (its foot), `s` = width (local x), height, thickness (local z).
func _bag(at: Vector3, yaw: float, s: Vector3, mat: Material) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var c := at + Vector3(0, s.y * 0.5 + 0.035, 0)
	h._box(mat, c, s - Vector3(0.012, 0.0, 0.012), bs)
	h._box(mat, c, Vector3(s.x, s.y - 0.05, s.z - 0.03), bs)
	h._box(m.black, c, Vector3(s.x + 0.004, s.y - 0.03, 0.012), bs)
	h._box(m.black, _p(at, bs, Vector3(0, s.y + 0.05, 0)), Vector3(0.16, 0.025, 0.035), bs)
	for sx in [-1.0, 1.0]:
		h._box(m.black, _p(at, bs, Vector3(sx * (s.x * 0.5 - 0.05), 0.02, s.z * 0.25)), Vector3(0.045, 0.04, 0.045), bs)
		h._box(m.black, _p(at, bs, Vector3(sx * (s.x * 0.5 - 0.05), 0.02, -s.z * 0.25)), Vector3(0.045, 0.04, 0.045), bs)
	if rng.randf() < 0.65:
		h._box(m.tag, _p(at, bs, Vector3(s.x * 0.22, s.y - 0.04, s.z * 0.5 + 0.004)), Vector3(0.05, 0.13, 0.004), bs)


# --------------------------------------------------------------------------------------------
# racking: uprights in frames with bracing, two beams a level, a deck, what stands on each level
## A run of racking `ln` long centred on `c` (its foot), turned by `yaw` (0 = running along x), `dz` deep, beams at
## `levels` (heights), uprights `top` tall, each bay filled with `fill` ("bags", "tubs", "parts", "pallets", "bins",
## "stock", "" = empty).
func _rack(c: Vector3, ln: float, yaw: float, dz: float, levels: Array, top: float, fill: String,
		up_mat: Material = null, beam_mat: Material = null, bay := 2.35) -> void:
	if up_mat == null:
		up_mat = m.rack_blue
	if beam_mat == null:
		beam_mat = m.rack_orange
	var bs := Basis(Vector3.UP, yaw)
	var bays := maxi(1, roundi(ln / bay))
	var bw := ln / bays
	var fz := dz * 0.5 - 0.04
	for i in bays + 1:
		var x := -ln * 0.5 + i * bw
		for s in [-1.0, 1.0]:
			h._bar(up_mat, _p(c, bs, Vector3(x, 0, s * fz)), _p(c, bs, Vector3(x, top, s * fz)), 0.075, 0.06)
			h._box(m.steel_dark, _p(c, bs, Vector3(x, 0.005, s * fz)), Vector3(0.14, 0.01, 0.12), bs)
		var n := maxi(2, int(top / 0.6))
		for k in n:
			var y0 := 0.15 + k * (top - 0.3) / n
			var y1 := 0.15 + (k + 1) * (top - 0.3) / n
			var sa := -1.0 if k % 2 == 0 else 1.0
			h._bar(up_mat, _p(c, bs, Vector3(x, y0, sa * fz)), _p(c, bs, Vector3(x, y1, -sa * fz)), 0.03, 0.02)
	for y: float in levels:
		for s in [-1.0, 1.0]:
			h._bar(beam_mat, _p(c, bs, Vector3(-ln * 0.5, y, s * fz)), _p(c, bs, Vector3(ln * 0.5, y, s * fz)), 0.05, 0.1)
		h._box(m.galv, _p(c, bs, Vector3(0, y + 0.055, 0)), Vector3(ln - 0.06, 0.01, dz - 0.1), bs)
	if fill != "":
		for j in levels.size():
			var y: float = levels[j]
			var room: float = (float(levels[j + 1]) if j + 1 < levels.size() else top + 0.4) - y - 0.06
			for i in bays:
				_fill(_p(c, bs, Vector3(-ln * 0.5 + (i + 0.5) * bw, y + 0.06, 0)), bw - 0.14, dz - 0.12, room, yaw, fill)
	Geo.blocker(h, c + Vector3(0, top * 0.5, 0), Vector3(ln + 0.1, top, dz), yaw)


## What stands on one rack level: `c` its middle on the deck, `w` along the run, `d` across it, `room` the height free.
func _fill(c: Vector3, w: float, d: float, room: float, yaw: float, kind: String) -> void:
	var bs := Basis(Vector3.UP, yaw)
	match kind:
		"bags":
			# cases lying flat with their length across the shelf (stacked two high now and then), here and there one
			# standing up with its front to the aisle
			var x := -w * 0.5 + 0.02
			while true:
				if rng.randf() < 0.22 and room > 0.62:
					var bw := rng.randf_range(0.36, 0.46)
					if x + bw > w * 0.5:
						break
					var bh := rng.randf_range(0.5, minf(0.68, room - 0.1))
					var side := 1.0 if rng.randf() < 0.5 else -1.0
					_bag(_p(c, bs, Vector3(x + bw * 0.5, 0, side * (d * 0.5 - 0.15))), yaw + (0.0 if side > 0.0 else PI) + rng.randf_range(-0.06, 0.06),
						Vector3(bw, bh, 0.24), _bag_mat())
					x += bw + rng.randf_range(0.04, 0.08)
					continue
				var cw := rng.randf_range(0.38, 0.5)
				if x + cw + 0.03 > w * 0.5:
					break
				if rng.randf() < 0.08:
					x += cw * 0.6
					continue
				var ch := rng.randf_range(0.2, 0.3)
				var cl := rng.randf_range(0.58, minf(0.78, d - 0.04))
				var turn := rng.randf_range(-0.06, 0.06) + (PI if rng.randf() < 0.5 else 0.0)
				var at := _p(c, bs, Vector3(x + cw * 0.5, 0, rng.randf_range(-0.03, 0.03)))
				h._case(Transform3D(bs * Basis(Vector3.UP, turn), at), Vector3(cw, ch, cl), _bag_mat(), rng.randf() < 0.5)
				if room > ch * 2.0 + 0.08 and rng.randf() < 0.4:
					var cw2 := minf(cw, rng.randf_range(0.34, 0.46))
					h._case(Transform3D(bs * Basis(Vector3.UP, turn + rng.randf_range(-0.12, 0.12)), at + Vector3(0, ch, 0)),
						Vector3(cw2, rng.randf_range(0.18, 0.26), minf(cl, rng.randf_range(0.5, 0.7))), _bag_mat(), rng.randf() < 0.5)
				x += cw + rng.randf_range(0.05, 0.1)
		"tubs", "bins":
			var x := -w * 0.5 + 0.3
			while x < w * 0.5 - 0.28:
				var k := 1 if kind == "bins" else rng.randi_range(1, maxi(1, int((room - 0.1) / 0.09)))
				for q in k:
					h._box(m.tub, _p(c, bs, Vector3(x, 0.11 + q * 0.09, 0)), Vector3(0.55, 0.2, 0.4), bs)
				if kind == "bins":
					h._box(m.tag, _p(c, bs, Vector3(x, 0.13, 0.205)), Vector3(0.16, 0.06, 0.004), bs)
					if rng.randf() < 0.7:
						h._box(_bag_mat(), _p(c, bs, Vector3(x + rng.randf_range(-0.1, 0.1), 0.2, 0)), Vector3(0.2, 0.08, 0.14),
							bs * Basis(Vector3.UP, rng.randf_range(-0.6, 0.6)))
				x += 0.6
		"parts":
			var x := -w * 0.5
			while x < w * 0.5 - 0.3:
				var r := rng.randf()
				if r < 0.35:
					var s := Vector3(rng.randf_range(0.3, 0.6), rng.randf_range(0.2, minf(0.45, room - 0.05)), rng.randf_range(0.3, d - 0.05))
					h._box(m.carton, _p(c, bs, Vector3(x + s.x * 0.5, s.y * 0.5, 0)), s, bs * Basis(Vector3.UP, rng.randf_range(-0.1, 0.1)))
					h._box(m.label, _p(c, bs, Vector3(x + s.x * 0.5, s.y * 0.6, s.z * 0.5 + 0.003)), Vector3(0.12, 0.08, 0.004), bs)
					x += s.x + 0.06
				elif r < 0.6:
					_gearmotor_spare(_p(c, bs, Vector3(x + 0.22, 0, 0)), yaw)
					x += 0.5
				elif r < 0.85:
					# a bundle of spare rollers lying across
					for q in 6:
						var oy := 0.05 + (q / 3) * 0.09
						var oz := -0.09 + (q % 3) * 0.09 + (0.045 if q >= 3 else 0.0)
						h._rod(m.galv, _p(c, bs, Vector3(x + 0.08 + oz, oy, -d * 0.45)), _p(c, bs, Vector3(x + 0.08 + oz, oy, d * 0.45)), 0.04)
					x += 0.42
				else:
					# a coil of cable on its side
					h._rod(m.black, _p(c, bs, Vector3(x + 0.25, 0.27, -0.06)), _p(c, bs, Vector3(x + 0.25, 0.27, 0.06)), 0.25)
					h._rod(m.galv, _p(c, bs, Vector3(x + 0.25, 0.27, -0.065)), _p(c, bs, Vector3(x + 0.25, 0.27, 0.065)), 0.08)
					x += 0.56
		"pallets":
			var n := maxi(1, int(w / 1.15))
			for i in n:
				var px := -w * 0.5 + (i + 0.5) * w / n
				var at := _p(c, bs, Vector3(px, 0, 0))
				h._real(m.wood, at + Vector3(0, 0.07, 0), Vector3(1.0, 0.14, minf(1.0, d)), bs)
				var load := rng.randi() % 3
				var lh := minf(room - 0.2, rng.randf_range(0.6, 1.0))
				if load == 0:
					h._box(m.wrap, at + Vector3(0, 0.15 + lh * 0.5, 0), Vector3(0.96, lh, minf(0.96, d - 0.04)), bs)
				elif load == 1:
					for q in int(lh / 0.32):
						for e in 2:
							h._box(m.carton, _p(at, bs, Vector3(-0.24 + e * 0.48, 0.3 + q * 0.32, 0)), Vector3(0.46, 0.3, minf(0.9, d - 0.06)),
								bs * Basis(Vector3.UP, rng.randf_range(-0.05, 0.05)))
				else:
					_gearmotor_spare(_p(at, bs, Vector3(-0.22, 0.14, 0)), yaw)
					_gearmotor_spare(_p(at, bs, Vector3(0.24, 0.14, 0)), yaw + PI)
		"stock":
			var x := -w * 0.5
			while x < w * 0.5 - 0.35:
				var r := rng.randf()
				if r < 0.4:
					# stretch wrap rolls standing
					for q in 3:
						h._rod(m.wrap, _p(c, bs, Vector3(x + 0.08 + q * 0.12, 0, 0)), _p(c, bs, Vector3(x + 0.08 + q * 0.12, 0.5, 0)), 0.055)
					x += 0.42
				elif r < 0.75:
					var k := rng.randi_range(1, 3)
					for q in k:
						h._box(m.carton, _p(c, bs, Vector3(x + 0.22, 0.13 + q * 0.26, 0)), Vector3(0.42, 0.25, minf(0.6, d - 0.05)),
							bs * Basis(Vector3.UP, rng.randf_range(-0.06, 0.06)))
					x += 0.5
				else:
					for q in rng.randi_range(3, 6):
						h._box(m.tub, _p(c, bs, Vector3(x + 0.3, 0.11 + q * 0.09, 0)), Vector3(0.55, 0.2, 0.4), bs)
					x += 0.62


## A spare gearmotor: the blue motor with its fins and fan cowl, the grey gearbox, a skid under it.
func _gearmotor_spare(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	h._box(m.wood, _p(at, bs, Vector3(0, 0.03, 0)), Vector3(0.44, 0.06, 0.3), bs)
	h._box(m.cabinet, _p(at, bs, Vector3(0.1, 0.17, 0)), Vector3(0.18, 0.22, 0.22), bs)
	h._rod(m.motor_blue, _p(at, bs, Vector3(-0.02, 0.17, 0)), _p(at, bs, Vector3(-0.22, 0.17, 0)), 0.085)
	h._rod(m.steel_dark, _p(at, bs, Vector3(-0.22, 0.17, 0)), _p(at, bs, Vector3(-0.26, 0.17, 0)), 0.075)
	for q in 4:
		h._box(m.motor_blue, _p(at, bs, Vector3(-0.12, 0.17 + 0.09 * cos(q * PI / 2), 0.09 * sin(q * PI / 2))), Vector3(0.16, 0.012, 0.012), bs)
	h._box(m.label, _p(at, bs, Vector3(0.1, 0.2, 0.113)), Vector3(0.1, 0.06, 0.004), bs)


# --------------------------------------------------------------------------------------------
# floor paint: the green pedestrian walkways — the lift to the control room's east door, its north door onto the strip,
# and along the strip from the lobby's opening west to the storage room's door
func _walkways() -> void:
	var r := CONTROL
	var sz := BagStore.DOOR_Z                    # (the strip's line: the storage room's door)
	# [centre, size] of each strip; the white edge lines run along its long sides
	var strips := [
		[Vector3((r.end.x - 1.3) * 0.5, 0, -1.35), Vector2(-1.3 - r.end.x, 1.1)],
		[Vector3((X0 + 1.5) * 0.5, 0, sz), Vector2(1.5 - X0, 1.1)],
		[Vector3(NORTH_DOOR_X, 0, (r.position.y + sz + 0.55) * 0.5), Vector2(1.1, r.position.y - sz - 0.55)]]
	for s: Array in strips:
		var c: Vector3 = s[0]
		var size: Vector2 = s[1]
		h._box(m.paint_green, c + Vector3(0, 0.002, 0), Vector3(size.x, 0.004, size.y))
		var along_x := size.x > size.y
		for e in [-1.0, 1.0]:
			if along_x:
				h._box(m.paint_white, c + Vector3(0, 0.0025, e * 0.52), Vector3(size.x, 0.004, 0.06))
			else:
				h._box(m.paint_white, c + Vector3(e * 0.52, 0.0025, 0), Vector3(0.06, 0.004, size.y))
	# walking figures every few metres (a white block for a sign stencil)
	h._box(m.paint_white, Vector3((r.end.x - 1.3) * 0.5, 0.0025, -1.35), Vector3(0.5, 0.004, 0.32))
	for xx in [-2.5, -11.0]:
		h._box(m.paint_white, Vector3(xx, 0.0025, sz), Vector3(0.5, 0.004, 0.32))


# --------------------------------------------------------------------------------------------
# rooms: walls of panel / glazing (dado, glass, header, mullions), doors, a roof
## A room on `rect` (x, z) standing on `y0`, `ht` high; `kinds` per side ("n" z min, "s" z max, "w" x min, "e" x max):
## "glass", "solid" or absent (a wall already there). `doors`: [side, at (along that side)] each; with `live` each is
## a steel door that opens (returned in that order), else a fixed leaf.
func _room(r: Rect2, y0: float, ht: float, kinds: Dictionary, doors: Array, door_w := 1.0, live := false) -> Array:
	var out: Array = []
	var t := 0.12
	for side: String in ["n", "s", "w", "e"]:
		if not kinds.has(side):
			continue
		var kind: String = kinds[side]
		var along_x := side == "n" or side == "s"
		var a0 := r.position.x if along_x else r.position.y
		var a1 := r.end.x if along_x else r.end.y
		var fixed: float
		if along_x:
			fixed = r.position.y + t * 0.5 if side == "n" else r.end.y - t * 0.5
		else:
			fixed = r.position.x + t * 0.5 if side == "w" else r.end.x - t * 0.5
		var ats: Array[float] = []
		for d: Array in doors:
			if d[0] == side:
				ats.append(float(d[1]))
		ats.sort()
		var segs := []
		var from := a0
		for at in ats:
			segs.append([from, at - door_w * 0.5 - 0.06])
			from = at + door_w * 0.5 + 0.06
		segs.append([from, a1])
		for sg: Array in segs:
			if float(sg[1]) - float(sg[0]) > 0.05:
				_wall_run(along_x, fixed, sg[0], sg[1], y0, ht, kind, t)
	for d: Array in doors:
		var side: String = d[0]
		var along_x := side == "n" or side == "s"
		var fixed: float
		if along_x:
			fixed = r.position.y + t * 0.5 if side == "n" else r.end.y - t * 0.5
		else:
			fixed = r.position.x + t * 0.5 if side == "w" else r.end.x - t * 0.5
		if live:
			out.append(_live_door(along_x, fixed, d[1], door_w, y0, ht, t, side))
		else:
			_door(along_x, fixed, d[1], door_w, y0, ht, t, side)
	# the roof: a steel deck with an edge trim
	var c := r.get_center()
	h._box(m.steel_dark, Vector3(c.x, y0 + ht + 0.06, c.y), Vector3(r.size.x + 0.06, 0.12, r.size.y + 0.06))
	h._box(m.panel, Vector3(c.x, y0 + ht + 0.005, c.y), Vector3(r.size.x - 0.02, 0.01, r.size.y - 0.02))
	return out


func _wall_run(along_x: bool, fixed: float, a0: float, a1: float, y0: float, ht: float, kind: String, t: float) -> void:
	var ln := a1 - a0
	var mid := (a0 + a1) * 0.5
	var at := func(along: float, y: float) -> Vector3:
		return Vector3(along, y, fixed) if along_x else Vector3(fixed, y, along)
	var sz := func(along: float, y: float, across: float) -> Vector3:
		return Vector3(along, y, across) if along_x else Vector3(across, y, along)
	if kind == "solid":
		h._solid(m.room_wall, at.call(mid, y0 + ht * 0.5), sz.call(ln, ht, t))
		return
	var dado := 0.95
	var head := 0.3
	h._solid(m.room_wall, at.call(mid, y0 + dado * 0.5), sz.call(ln, dado, t))
	h._box(m.steel_dark, at.call(mid, y0 + dado + 0.02), sz.call(ln, 0.04, t + 0.04))
	h._solid(m.room_wall, at.call(mid, y0 + ht - head * 0.5), sz.call(ln, head, t))
	var gh := ht - head - dado
	h._box(m.glass, at.call(mid, y0 + dado + gh * 0.5), sz.call(ln, gh, 0.012))
	Geo.blocker(h, at.call(mid, y0 + dado + gh * 0.5), sz.call(ln, gh, 0.06)).set_meta("see_through", true)      # (Ntt.is_seen)
	var n := maxi(1, ceili(ln / 1.3))
	for i in n + 1:
		var a := a0 + ln * float(i) / n
		h._box(m.steel_dark, at.call(a, y0 + dado + gh * 0.5), sz.call(0.05, gh, 0.09))
	h._box(m.steel_dark, at.call(mid, y0 + ht - head - 0.02), sz.call(ln, 0.04, 0.09))


## A steel door that opens (OfficeKit.steel_door, as the storage room's): the room's wall closed round its opening
## (a panel each side, a header over it), its dressed face outside, the leaf swinging into the room; [E] opens and shuts
## it (ArchiveRoom.set_open). (user, 2026-12-12: "관제실 문 안열리던데" — the control room's was a fixed leaf.)
func _live_door(along_x: bool, fixed: float, at_a: float, w: float, y0: float, ht: float, t: float, side: String) -> Dictionary:
	var at := func(along: float, y: float) -> Vector3:
		return Vector3(along, y, fixed) if along_x else Vector3(fixed, y, along)
	var sz := func(along: float, y: float, across: float) -> Vector3:
		return Vector3(along, y, across) if along_x else Vector3(across, y, along)
	var half := 0.475                    # steel_door's opening (0.95) with its frame
	var gap := w * 0.5 + 0.06            # where _room's runs stop
	var dh := 2.13
	for s in [-1.0, 1.0]:
		h._solid(m.room_wall, at.call(at_a + s * (half + gap) * 0.5, y0 + dh * 0.5), sz.call(gap - half, dh, t))
	h._solid(m.room_wall, at.call(at_a, y0 + dh + (ht - dh) * 0.5), sz.call(gap * 2.0, ht - dh, t))
	# its local +x is the outside: e 0, s -90°, w 180°, n 90°
	var rot: float = {"e": 0.0, "s": -PI / 2, "w": PI, "n": PI / 2}[side]
	var door := OfficeKit.steel_door(h, at.call(at_a, y0), rot, t, 1.0)
	door["open"] = false
	(door.use as Interactable).callback = func(): ArchiveRoom.set_open(door, not door.open)
	return door


## A closed steel door in a wall run: frame, a leaf with a vision panel, a lever handle, a kick plate.
func _door(along_x: bool, fixed: float, at_a: float, w: float, y0: float, ht: float, t: float, side: String) -> void:
	var dh := 2.12
	var at := func(along: float, y: float, off := 0.0) -> Vector3:
		return Vector3(along, y, fixed + off) if along_x else Vector3(fixed + off, y, along)
	var sz := func(along: float, y: float, across: float) -> Vector3:
		return Vector3(along, y, across) if along_x else Vector3(across, y, along)
	var out := 1.0 if side == "s" or side == "e" else -1.0            # the door's outside face
	for s in [-1.0, 1.0]:
		h._box(m.steel_dark, at.call(at_a + s * (w * 0.5 + 0.03), y0 + dh * 0.5), sz.call(0.06, dh, t + 0.03))
	h._box(m.steel_dark, at.call(at_a, y0 + dh + 0.03), sz.call(w + 0.12, 0.06, t + 0.03))
	h._solid(m.room_wall, at.call(at_a, y0 + ht - (ht - dh - 0.06) * 0.5), sz.call(w + 0.12, ht - dh - 0.06, t))
	h._solid(m.cabinet, at.call(at_a, y0 + dh * 0.5), sz.call(w, dh, 0.05))
	h._box(m.glass, at.call(at_a, y0 + 1.5, 0.0), sz.call(0.3, 0.55, 0.056))
	h._box(m.steel_dark, at.call(at_a, y0 + 1.5, 0.0), sz.call(0.36, 0.61, 0.054))
	for o in [-1.0, 1.0]:
		h._box(m.galv, at.call(at_a + w * 0.36, y0 + 1.02, o * 0.04), sz.call(0.12, 0.025, 0.02))
		h._box(m.galv, at.call(at_a, y0 + 0.14, o * 0.027), sz.call(w - 0.06, 0.2, 0.004))
	h._box(m.label, at.call(at_a, y0 + 1.95, out * 0.028), sz.call(0.22, 0.08, 0.004))


# --------------------------------------------------------------------------------------------
# A. the control room by the lift, between the lobby and the strip, against the storage room
func _control_room() -> void:
	var r := CONTROL
	var doors := _room(r, 0.0, 3.0, {"n": "glass", "e": "glass"}, [["e", -1.55], ["n", NORTH_DOOR_X]], 1.0, true)
	# (the hall's west wall behind the video wall, in the same)
	h._solid(m.room_wall, Vector3(X0 + 0.015, 1.5, (r.position.y + 0.12) * 0.5), Vector3(0.03, 3.0, -r.position.y - 0.12))
	control_door = doors[0]
	control_door_n = doors[1]
	# its name over the east door (on the glazing's header, under the lobby's low ceiling) and over the north door
	_plate("BHS CONTROL · 수하물 관제실", Vector3(r.end.x + 0.004, 2.84, -3.6), PI / 2, 0.0019, m.plate_dark,
		Color(0.92, 0.93, 0.9), "sign", false, 0.02)
	_plate("BHS CONTROL · 수하물 관제실", Vector3(NORTH_DOOR_X - 2.4, 3.38, r.position.y - 0.004), PI, 0.0033, m.plate_dark,
		Color(0.92, 0.93, 0.9), "sign", false, 0.02)
	# the video wall on the west wall: camera feeds round the mimic panel
	var vw := Node3D.new()
	h.add_child(vw)
	vw.position = Vector3(r.position.x + 0.1, 0, -5.4)
	vw.rotation.y = PI / 2
	video_wall = vw
	Geo.box(vw, Vector3(0, 1.855, -0.03), Vector3(6.15, 1.9, 0.06), m.black, false)
	var modes := ["crt", "crt", "snow", "crt", "crt", "crt"]
	var k := 0
	for row in 2:
		for col in 4:
			if row == 1 and (col == 1 or col == 2):
				continue
			OfficeKit.crt_glass(vw, Vector3(-2.25 + col * 1.5, 1.41 + row * 0.88, 0.006), Vector2(1.42, 0.78), modes[k], 40.0 + k * 3.7)
			k += 1
	_mimic(vw)
	var glow := Geo.omni(h, Vector3(r.position.x + 1.05, 1.9, -5.4), Color(0.45, 0.62, 1.0), 0.6, 4.5)
	glow.light_specular = 0.0
	# console rows facing the wall (operators on their east side)
	OfficeKit.console(h, Vector3(-12.15, 0, -5.4), PI / 2, 5.2, ["crt", "panel", "crt", "crt", "deck", "crt", "panel", "crt"], 61, true)
	Geo.blocker(h, Vector3(-11.76, 0.68, -5.4), Vector3(0.78, 1.36, 5.2))
	OfficeKit.console(h, Vector3(-9.3, 0, -5.4), PI / 2, 3.9, ["panel", "crt", "crt", "crt", "panel", "crt"], 62, true)
	Geo.blocker(h, Vector3(-8.91, 0.68, -5.4), Vector3(0.78, 1.36, 3.9))
	for z in [-7.4, -6.1, -4.7, -3.4]:
		_chair(Vector3(-10.75, 0, z), -PI / 2 + rng.randf_range(-0.3, 0.3))
	for z in [-6.6, -5.2, -3.9]:
		_chair(Vector3(-7.9, 0, z), -PI / 2 + rng.randf_range(-0.3, 0.3))
	# the supervisor's desk under the north glazing, a filing cabinet, lockers and a cooler on the south wall
	OfficeKit.desk(h, Vector3(-6.2, 0, r.position.y + 0.12 + 0.395), 0.0, Vector3(1.5, OfficeKit.DESK_H, 0.75), 1.0, false, "steel")
	OfficeKit.dress(h, Vector3(-6.2, 0, r.position.y + 0.12 + 0.395), 0.0, Vector2(1.5, 0.75),
		[["pc", -0.4, 0.04], ["phone", 0.82, -0.4, -0.2]], 71)
	_printer(PRINTER)
	_chair(Vector3(-6.2, 0, r.position.y + 1.6), PI + 0.15)
	OfficeKit.filing_cabinet(h, Vector3(-4.75, 0, r.position.y + 0.42), 0.0, 4, Color.TRANSPARENT, false)
	OfficeKit.lockers(h, Vector3(-12.4, 0, -0.32), PI, 5, ["관제1", "관제2", "-", "관제4", "-"])
	OfficeKit.water_cooler(h, Vector3(-10.0, 0, -0.32), PI)
	# a low cabinet by the lockers' end, the desk's trays and binders on it (the printer stood here till 2026-12-15)
	h._solid(m.cabinet, Vector3(-8.6, 0.38, -0.42), Vector3(0.9, 0.76, 0.6))
	OfficeKit.trays(h, Vector3(-8.38, 0.76, -0.42), PI + 0.06, 3)
	OfficeKit.binders(h, Vector3(-8.68, 0.76, -0.36), PI, 5, 3)
	_line_power_panel(Vector3(-6.3, 0, r.end.y))
	# its own lights (battens on the ceiling)
	for x in [-11.4, -7.6]:
		h._box(m.fit_body, Vector3(x, 2.95, -5.4), Vector3(0.22, 0.06, 2.4))
		h._box(m.tube, Vector3(x, 2.915, -5.4), Vector3(0.14, 0.012, 2.3))
		var l := Geo.omni(h, Vector3(x, 2.6, -5.4), Color(0.95, 0.97, 1.0), 1.25, 6.5)
		l.light_specular = 0.25
		l.light_volumetric_fog_energy = 0.0
	var hum := Snd.make_loop("machine_hum_loop", h, -32.0, 2.0, 10.0)
	hum.position = Vector3(-11.0, 1.0, -5.4)
	BaggageHall._start(hum)


## A late-80s dot-matrix printer at `at` (its middle on a desk's top), facing +Z: the PC's yellowed beige, a smoked lid,
## a strip of buttons and a lamp, the platen's knob, fanfold paper standing in at the back, the slot and its little tray.
func _printer(at: Vector3) -> void:
	var p := Node3D.new()
	p.name = "Printer"
	h.add_child(p)
	p.position = at
	var beige: Material = Mats.get_mat("plastic_aged")
	var hz := PRINTER_SLOT.y
	Geo.box(p, Vector3(0, 0.02, 0), Vector3(0.42, 0.04, hz * 2.0 - 0.02), m.black, false)
	Geo.box(p, Vector3(0, 0.125, 0), Vector3(0.45, 0.13, hz * 2.0), beige, false)
	Geo.box(p, Vector3(0, 0.2, -0.03), Vector3(0.38, 0.03, 0.22), m.black, false)                      # the smoked lid
	Geo.box(p, Vector3(0, 0.216, 0.072), Vector3(0.38, 0.004, 0.006), beige, false)
	Geo.box(p, Vector3(0.12, 0.1915, 0.125), Vector3(0.16, 0.004, 0.05), m.black, false)                # the buttons
	for i in 3:
		Geo.box(p, Vector3(0.075 + i * 0.04, 0.195, 0.125), Vector3(0.028, 0.006, 0.02), m.plate_white, false)
	OfficeKit.led(p, Vector3(-0.17, 0.15, hz + 0.002), Color(0.3, 1.0, 0.45), 0.7)
	var knob := Geo.cyl(p, Vector3(0.24, 0.15, -0.05), 0.026, 0.03, m.black, false)
	knob.rotation.z = PI / 2
	Geo.box(p, Vector3(0, PRINTER_SLOT.x, hz + 0.001), Vector3(0.26, 0.012, 0.004), m.black, false)     # the slot
	Geo.box(p, Vector3(0, PRINTER_SLOT.x - 0.012, hz + 0.1), Vector3(0.25, 0.005, 0.2), m.black, false) # the tray
	var fan := Geo.box(p, Vector3(0, 0.27, -0.145), Vector3(0.24, 0.16, 0.002), m.paper, false)         # the fanfold going in
	fan.rotation.x = -0.14
	Geo.blocker(h, at + Vector3(0, 0.1, 0), Vector3(0.45, 0.2, hz * 2.0))


## The lines' power panel on the control room's south wall (`wall`: the wall's face, the panel faces -Z into the
## room): a grey steel box headed BHS 라인 전원 · LINE POWER, a rotary switch for each line with its plate and a pilot
## lamp (green on, red off). [E] on a switch turns that line's power on or off (BhsLine.set_powered); a story may
## take a switch over (line_switches[i].callback).
var line_switches: Array[Interactable] = []
var video_wall: Node3D                 # the control room's wall of camera feeds (x along it, +Z out into the room)
var control_door: Dictionary            # the control room's east door, off the lobby (OfficeKit.steel_door: root, leaf, block, use, open)
var control_door_n: Dictionary          # its north door, onto the strip
## The control room's printer, on the supervisor's desk right beside the PC (2026-12-15, user: "프린터는 컴퓨터 옆에
## 놔줘"): its middle at the desk's top; its paper comes out of the front, toward the sitter (+Z).
const PRINTER := Vector3(-5.98, 0.76, -10.23)
const PRINTER_SLOT := Vector2(0.052, 0.17)    # the paper's way out: over the desk, from the printer's middle to its front
const SUPER_PC := Vector3(-6.6, 0.76, -10.05) # the supervisor's PC (on the desk under the north glazing)


func _line_power_panel(wall: Vector3) -> void:
	var p := Node3D.new()
	p.name = "LinePower"
	h.add_child(p)
	p.position = wall + Vector3(0, 0, -0.012)
	p.rotation.y = PI
	var c := Vector3(0, 1.42, 0.1)
	Geo.box(p, c, Vector3(0.92, 0.72, 0.2), m.panel)
	Geo.box(p, c + Vector3(0, 0, 0.101), Vector3(0.86, 0.66, 0.004), m.steel_dark, false)
	Geo.box(p, Vector3(0, 1.69, 0.2045), Vector3(0.7, 0.11, 0.03), m.plate_white, false)
	var title := Geo.label(p, "BHS 라인 전원 · LINE POWER", Vector3(0, 1.69, 0.2205), 0.0, 64, Color(0.08, 0.08, 0.08), 0.0016, false, "print")
	Geo.fit(title, 0.6, 0.075)
	for i in h.lines.size():
		var ln: BhsLine = h.lines[i]
		var x := -0.33 + i * 0.22
		Geo.box(p, Vector3(x, 1.27, 0.2045), Vector3(0.16, 0.06, 0.03), m.plate_white, false)
		var lbl := Geo.label(p, "LINE %d" % (i + 1), Vector3(x, 1.27, 0.2205), 0.0, 64, Color(0.08, 0.08, 0.08), 0.0013, false, "print")
		Geo.fit(lbl, 0.13, 0.04)
		# the rotary switch: a black boss and its bar handle (turned to ON / OFF)
		var boss := Geo.cyl(p, Vector3(x, 1.44, 0.21), 0.045, 0.022, m.black)
		boss.rotation.x = PI / 2
		var knob := Node3D.new()
		p.add_child(knob)
		knob.position = Vector3(x, 1.44, 0.226)
		Geo.box(knob, Vector3(0, 0, 0), Vector3(0.022, 0.1, 0.022), m.black, false)
		Geo.box(knob, Vector3(0, 0.035, 0.012), Vector3(0.008, 0.024, 0.004), m.plate_white, false)
		var lamp := Mats.emissive(Color(0.15, 1.0, 0.35), 0.0, Color(0.03, 0.1, 0.04))
		var lamp_r := Mats.emissive(Color(1.0, 0.08, 0.05), 0.0, Color(0.1, 0.02, 0.02))
		var lg := Geo.cyl(p, Vector3(x - 0.05, 1.56, 0.208), 0.016, 0.016, lamp)
		lg.rotation.x = PI / 2
		var lr := Geo.cyl(p, Vector3(x + 0.05, 1.56, 0.208), 0.016, 0.016, lamp_r)
		lr.rotation.x = PI / 2
		var show := func() -> void:
			knob.rotation.z = 0.0 if ln.powered else PI / 2
			lamp.emission_energy_multiplier = 4.0 if ln.powered else 0.0
			lamp_r.emission_energy_multiplier = 0.0 if ln.powered else 3.5
		show.call()
		ln.power_changed.connect(func(_on: bool) -> void: show.call())
		var use := Interactable.create(p, Vector3(x, 1.44, 0.23), Vector3(0.14, 0.16, 0.06), "", func() -> void:
			ln.set_powered(not ln.powered)
			Snd.play_at("switch_heavy", knob.global_position, -8.0, 1.15, 3.0))
		use.press_sound = ""
		use.name = "LinePower%d" % (i + 1)
		var prompt := func() -> void:
			use.prompt = (tr("%d번 라인 전원 끄기") if ln.powered else tr("%d번 라인 전원 켜기")) % (i + 1)
		prompt.call()
		ln.power_changed.connect(func(_on: bool) -> void: prompt.call())
		line_switches.append(use)


func _chair(at: Vector3, rot: float) -> void:
	if TripoProps.exists("security", "SEC_OfficeChair"):
		TripoProps.spawn(h, "security", "SEC_OfficeChair", at, rot + PI, true)     # (the Tripo chair's seat faces -Z at rot 0)
	else:
		OfficeKit.steel_chair(h, at, rot, Color(0.12, 0.13, 0.15))


## The mimic panel in the video wall's top row (in `vw`'s frame, its face +Z): the hall's outline, its rooms, the four
## lines as strips — amber while stopped, green while running.
func _mimic(vw: Node3D) -> void:
	Geo.box(vw, Vector3(0, MIMIC_Y, 0.005), Vector3(2.95, 0.8, 0.008), m.mimic_bg, false)
	var outline: Array[Rect2] = [Rect2(X0, Z0, X1 - X0, Z1 - Z0), BaggageHall.LOBBY, BaggageHall.MCC_ROOM, CONTROL]
	for rr: Rect2 in outline:
		var a := _uv(Vector3(rr.position.x, 0, rr.position.y))
		var b := _uv(Vector3(rr.end.x, 0, rr.end.y))
		var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y))
		var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
		var th := 0.006 if rr.size.x > 30.0 else 0.004
		for e in [lo.y, hi.y]:
			Geo.box(vw, Vector3((lo.x + hi.x) * 0.5, e, 0.0105), Vector3(hi.x - lo.x, th, 0.002), m.mimic_line, false)
		for e in [lo.x, hi.x]:
			Geo.box(vw, Vector3(e, (lo.y + hi.y) * 0.5, 0.0105), Vector3(th, hi.y - lo.y, 0.002), m.mimic_line, false)
	var paths := BaggageHall.line_paths()
	var keys := ["l1", "l2", "l3", "l4"]
	var on: Material = m.strip_on
	var off: Material = m.strip_off
	for i in keys.size():
		var pts := PackedVector2Array()
		var path: Array = paths[keys[i]]
		for j in path.size():
			if j % 3 == 0 or j == path.size() - 1:
				pts.append(_uv((path[j] as Dictionary).p))
		var mi := _ribbon(vw, pts, 0.011, 0.012 + i * 0.0015)
		var ln: BhsLine = h.lines[i]
		var dead: Material = m.strip_dead
		var show := func() -> void:
			mi.material_override = (on if ln.running else off) if ln.powered else dead
		show.call()
		ln.toggled.connect(func(_run: bool) -> void: show.call())
		ln.power_changed.connect(func(_p: bool) -> void: show.call())
		# the line's scan station: a dot where its bags are scanned
		var st: Vector3 = h.scan_points[i].pos
		var d := _uv(st)
		Geo.box(vw, Vector3(d.x, d.y, 0.0125), Vector3(0.022, 0.022, 0.003), m.lamp_white, false)


## Hall plan point to the mimic: north to the right (looking west at the wall), east down.
func _uv(p: Vector3) -> Vector2:
	var hx := clampf(p.x, X0, X1)
	var hz := clampf(p.z, Z0, Z1)
	return Vector2(-(hz - (Z0 + Z1) * 0.5) * KU, MIMIC_Y - (hx - (X0 + X1) * 0.5) * KV)


## A flat strip along `pts` (in the panel's plane at depth `z`), `w` wide: one mesh, its material swapped by the caller.
func _ribbon(parent: Node3D, pts: PackedVector2Array, w: float, z: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var d := b - a
		if d.length() < 0.0005:
			continue
		var dn := d.normalized()
		var nr := Vector2(-dn.y, dn.x) * w * 0.5
		a -= dn * w * 0.4
		b += dn * w * 0.4
		var v := [Vector3(a.x - nr.x, a.y - nr.y, z), Vector3(b.x - nr.x, b.y - nr.y, z), Vector3(b.x + nr.x, b.y + nr.y, z),
			Vector3(a.x + nr.x, a.y + nr.y, z)]
		for q in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3(0, 0, 1))
			st.add_vertex(v[q])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


# --------------------------------------------------------------------------------------------
# C. problem bags in the north-west, behind the west lines: shelving of tagged cases, roll cages, the tag desk, a scale
func _problem_bags() -> void:
	_bay(Vector3(-7.95, 0, -25.4), 10.4, 6.4, m.paint_white, 0.1)
	_rack(Vector3(-9.2, 0, -27.9), 6.0, 0.0, 0.62, [0.1, 0.72, 1.34, 1.96], 2.5, "bags", m.steel, m.galv, 2.0)
	for i in 5:
		h._roll_cage(Vector3(-11.6 + i * 1.08, 0, -24.2 + rng.randf_range(-0.12, 0.12)), rng.randf_range(-0.12, 0.12))
	# the tag desk: a steel table with a terminal, a label printer, tag rolls and a bag waiting
	var dk := Vector3(-5.4, 0, -23.9)
	h._solid(m.stainless, dk + Vector3(0, 0.88, 0), Vector3(1.8, 0.05, 0.8))
	for c in [Vector2(-0.86, -0.36), Vector2(0.86, -0.36), Vector2(-0.86, 0.36), Vector2(0.86, 0.36)]:
		h._bar(m.steel, dk + Vector3(c.x, 0, c.y), dk + Vector3(c.x, 0.86, c.y), 0.045, 0.045)
	h._box(m.steel, dk + Vector3(0, 0.2, 0), Vector3(1.7, 0.03, 0.7))
	Geo.blocker(h, dk + Vector3(0, 0.45, 0), Vector3(1.8, 0.9, 0.8))
	var tm := dk + Vector3(0.55, 0.905, -0.25)
	h._rod(m.steel, tm, tm + Vector3(0, 0.25, 0), 0.02)
	h._box(m.black, tm + Vector3(0, 0.42, 0), Vector3(0.44, 0.3, 0.05))
	h._box(m.screen, tm + Vector3(0, 0.42, 0.027), Vector3(0.39, 0.25, 0.004))
	h._box(m.black, dk + Vector3(0.55, 0.92, 0.12), Vector3(0.44, 0.025, 0.16))
	h._box(m.plate_white, dk + Vector3(-0.15, 0.99, -0.2), Vector3(0.24, 0.17, 0.3))
	h._box(m.black, dk + Vector3(-0.15, 1.04, -0.045), Vector3(0.12, 0.01, 0.01))
	for q in 3:
		h._rod(m.tag, dk + Vector3(-0.55 + q * 0.1, 0.905, 0.2), dk + Vector3(-0.55 + q * 0.1, 0.965, 0.2), 0.04)
	h._case(Transform3D(Basis(Vector3.UP, 0.2), dk + Vector3(-0.45, 0.905, -0.1)), Vector3(0.42, 0.24, 0.62), m.case_blue, true)
	h._box(m.paper, dk + Vector3(0.1, 0.907, 0.22), Vector3(0.21, 0.004, 0.297), Basis(Vector3.UP, 0.3))
	# the scale beside it: a low platform and a post with its readout
	var sc := Vector3(-7.0, 0, -23.9)          # (west of the desk: BhsGantry.S1 comes down east of it)
	h._box(m.steel_dark, sc + Vector3(0, 0.04, 0), Vector3(0.62, 0.08, 0.8))
	h._box(m.galv, sc + Vector3(0, 0.085, 0), Vector3(0.58, 0.01, 0.76))
	h._bar(m.steel, sc + Vector3(0.24, 0.08, -0.36), sc + Vector3(0.24, 1.15, -0.36), 0.05, 0.05)
	h._box(m.black, sc + Vector3(0.24, 1.22, -0.33), Vector3(0.24, 0.14, 0.08))
	h._box(m.orange, sc + Vector3(0.24, 1.22, -0.288), Vector3(0.18, 0.05, 0.004))
	Geo.blocker(h, sc + Vector3(0, 0.05, 0), Vector3(0.62, 0.1, 0.8))
	# empty tubs coming back, stacked against the west wall
	for p in [Vector3(-13.4, 0, -30.2), Vector3(-13.4, 0, -30.82), Vector3(-12.78, 0, -30.5)]:
		for k in 9:
			h._box(m.tub, p + Vector3(0, 0.11 + k * 0.085, 0), Vector3(0.55, 0.2, 0.4))
		Geo.blocker(h, p + Vector3(0, 0.45, 0), Vector3(0.58, 0.9, 0.42))


# --------------------------------------------------------------------------------------------
# H. the scan zone: a painted bay round each line's scan station (the stations are BaggageHall._scan_station).
# (No signs hung from the slab anywhere in B1: the user had them taken down, 2026-12-15.)
func _scan_zone() -> void:
	for n in h.scan_points.size():
		var sp: Dictionary = h.scan_points[n]
		var pos: Vector3 = sp.pos
		var rs := BaggageHall.run_start(n)
		var dir: float = rs.dir
		_bay(Vector3(pos.x - dir * 0.45, 0, pos.z), 3.0, 1.5, m.paint_white, 0.08)


# --------------------------------------------------------------------------------------------
# I. the MCC room (동력반실) east of the lobby: its door off the lobby, the motor control lineup on its east wall (LINE 2's
# section is the story's: BaggageStory puts its breaker box on it), spare parts, belt rolls, a scissor lift, its lights
func _mcc_room() -> void:
	var r := BaggageHall.MCC_ROOM
	var ht := BaggageHall.MCC_H
	mcc_door = _room(r, 0.0, ht, {"n": "solid", "w": "solid"}, [["w", BaggageHall.MCC_DOOR_Z]], 1.0, true)[0]
	h._solid(m.room_wall, Vector3(X1 - 0.015, ht * 0.5, (r.position.y + 0.12) * 0.5), Vector3(0.03, ht, -r.position.y - 0.12))
	_plate("동력반실 · MCC ROOM", Vector3(r.position.x - 0.004, 2.5, BaggageHall.MCC_DOOR_Z + 1.35), -PI / 2, 0.0022,
		m.plate_dark, Color(0.92, 0.92, 0.88), "sign")
	# the motor control centre: ten sections against the east wall, facing into the room
	var x := X1 - 0.05
	var dpt := 0.6
	var cht := 2.2
	var z0 := -1.3
	for i in 10:
		var zc := z0 - 0.4 - i * 0.8
		var c := Vector3(x - dpt * 0.5, 0.1 + cht * 0.5, zc)
		h._solid(m.cabinet, c, Vector3(dpt, cht, 0.78))
		var f := x - dpt - 0.002
		h._box(m.steel_dark, Vector3(x - dpt * 0.5, 0.05, zc), Vector3(dpt + 0.02, 0.1, 0.8))
		h._box(m.steel_dark, Vector3(f, 0.1 + cht * 0.5, zc + 0.39), Vector3(0.006, cht, 0.008))
		h._box(m.steel_dark, Vector3(f, 0.1 + cht * 0.5, zc), Vector3(0.006, cht - 0.1, 0.006))
		for dy in [0.62, 1.22, 1.82]:
			h._box(m.steel_dark, Vector3(f, dy, zc), Vector3(0.006, 0.006, 0.74))
		for dy in [0.92, 1.52]:
			h._box(m.black, Vector3(f - 0.012, dy, zc + 0.3), Vector3(0.02, 0.12, 0.03))
		var lamps: Array = [m.green, m.red_lamp, m.lamp_white]
		for q in 3:
			var lit := (i + q) % 3 != 1
			h._box(lamps[q] if lit else m.steel_dark, Vector3(f - 0.006, 1.7, zc - 0.2 + q * 0.1), Vector3(0.012, 0.035, 0.035))
		h._box(m.plate_white, Vector3(f - 0.004, 1.35, zc - 0.12), Vector3(0.01, 0.12, 0.12))
		h._box(m.black, Vector3(f - 0.009, 1.35, zc - 0.12), Vector3(0.002, 0.004, 0.08))
		if i % 3 == 0:
			h._box(m.sticker, Vector3(f, 1.05, zc - 0.2), Vector3(0.004, 0.12, 0.12))
		for q in 5:
			h._box(m.steel_dark, Vector3(f - 0.002, 0.3 + q * 0.035, zc), Vector3(0.004, 0.012, 0.4))
	_plate("수하물 동력반", Vector3(x - dpt - 0.024, 2.52, z0 - 4.0), -PI / 2, 0.0024, m.plate_dark,
		Color(0.92, 0.92, 0.88), "sign")
	# the cable tray over the lineup with drops into it, the hatched floor in front of it
	h._box(m.galv, Vector3(x - 0.3, 2.62, z0 - 4.0), Vector3(0.42, 0.06, 8.0))
	for i in 5:
		h._rod(m.black, Vector3(x - 0.3, 2.6, z0 - 0.8 - i * 1.6), Vector3(x - 0.3, 2.3, z0 - 0.8 - i * 1.6), 0.03)
	h._box(m.hatch, Vector3(x - dpt - 0.55, 0.0015, z0 - 4.0), Vector3(1.0, 0.004, 8.0))
	# spare parts on a rack along its north wall, belt rolls and a scissor lift by its south wall
	_rack(Vector3(13.4, 0, r.position.y + 0.65), 5.6, 0.0, 1.0, [0.12, 1.25], 2.45, "pallets")
	_belt_rolls(Vector3(13.8, 0, -1.45), PI / 2)
	_scissor(Vector3(11.0, 0, -3.2), 0.05)
	# its lights: battens on its ceiling, a hum
	for z in [-3.0, -7.8]:
		h._box(m.fit_body, Vector3(13.5, ht - 0.05, z), Vector3(0.22, 0.06, 2.4))
		h._box(m.tube, Vector3(13.5, ht - 0.085, z), Vector3(0.14, 0.012, 2.3))
		var l := Geo.omni(h, Vector3(13.5, ht - 0.4, z), Color(0.95, 0.97, 1.0), 1.1, 6.5)
		l.light_specular = 0.25
		l.light_volumetric_fog_energy = 0.0
	var hum := Snd.make_loop("machine_hum_loop", h, -30.0, 2.0, 9.0)
	hum.position = Vector3(16.8, 1.2, -5.3)
	BaggageHall._start(hum)


var mcc_door: Dictionary                # the MCC room's door, off the lobby (OfficeKit.steel_door)


# --------------------------------------------------------------------------------------------
# L. the north-east, behind the east lines: the handlers' corner on the east wall (lockers, a bench, a cooler, a
# vending machine, a table), spare-part racking along the far wall, a forklift, two cages of bags waiting
func _north_east() -> void:
	OfficeKit.lockers(h, Vector3(X1 - 0.32, 0, -21.4), -PI / 2, 5, ["김", "-", "이", "박", "-"])
	var bn := Vector3(X1 - 1.35, 0, -21.4)
	h._box(m.real_bench if m.has("real_bench") else m.steel, bn + Vector3(0, 0.44, 0), Vector3(0.36, 0.04, 2.0))
	for e in [-1.0, 1.0]:
		h._bar(m.steel_dark, bn + Vector3(0, 0, e * 0.85), bn + Vector3(0, 0.42, e * 0.85), 0.3, 0.05)
	Geo.blocker(h, bn + Vector3(0, 0.23, 0), Vector3(0.36, 0.46, 2.0))
	OfficeKit.water_cooler(h, Vector3(X1 - 0.32, 0, -23.25), -PI / 2)
	# a vending machine: lit front with rows behind glass, a coin panel, a tray (its back to the east wall)
	var vm := Node3D.new()
	h.add_child(vm)
	vm.position = Vector3(X1 - 0.45, 0, -26.2)
	vm.rotation.y = -PI / 2
	Geo.box(vm, Vector3(0, 0.92, 0), Vector3(0.95, 1.84, 0.8), m.panel)
	Geo.box(vm, Vector3(-0.12, 1.1, 0.402), Vector3(0.6, 1.2, 0.004), m.vend, false)
	for row in 5:
		for col in 5:
			Geo.box(vm, Vector3(-0.38 + col * 0.13, 0.6 + row * 0.24, 0.39), Vector3(0.08, 0.14, 0.04), _bag_mat(), false)
	Geo.box(vm, Vector3(-0.12, 1.1, 0.41), Vector3(0.62, 1.22, 0.008), m.glass, false)
	Geo.box(vm, Vector3(0.33, 1.2, 0.405), Vector3(0.18, 0.5, 0.01), m.black, false)
	Geo.box(vm, Vector3(-0.12, 0.25, 0.405), Vector3(0.6, 0.18, 0.01), m.black, false)
	var vl := Geo.omni(h, Vector3(X1 - 1.0, 1.1, -26.3), Color(0.85, 0.9, 1.0), 0.35, 2.8)
	vl.light_specular = 0.0
	# a table and two chairs
	var tb := Vector3(14.8, 0, -24.6)         # (clear of the crossover BhsGantry.X2 coming down north)
	h._box(m.plate_white, tb + Vector3(0, 0.74, 0), Vector3(0.9, 0.03, 0.75))
	for c in [Vector2(-0.4, -0.32), Vector2(0.4, -0.32), Vector2(-0.4, 0.32), Vector2(0.4, 0.32)]:
		h._bar(m.steel, tb + Vector3(c.x, 0, c.y), tb + Vector3(c.x, 0.72, c.y), 0.03, 0.03)
	Geo.blocker(h, tb + Vector3(0, 0.37, 0), Vector3(0.9, 0.74, 0.75))
	OfficeKit.mug(h, tb + Vector3(0.2, 0.755, 0.1), Color(0.8, 0.76, 0.68))
	h._box(m.paper, tb + Vector3(-0.15, 0.757, -0.05), Vector3(0.21, 0.004, 0.297), Basis(Vector3.UP, 0.5))
	OfficeKit.steel_chair(h, tb + Vector3(0.75, 0, 0.1), -PI / 2 - 0.2, Color(0.2, 0.22, 0.26))
	OfficeKit.steel_chair(h, tb + Vector3(-0.1, 0, -0.8), 0.3, Color(0.2, 0.22, 0.26))
	_plate("STAFF · 작업자 휴게", Vector3(X1 - 0.024, 2.3, -21.4), -PI / 2, 0.0024, m.plate_dark, Color(0.92, 0.92, 0.88), "sign")
	# spare parts along the far wall, a forklift parked in front of them, cages of bags waiting
	_rack(Vector3(14.6, 0, Z0 + 0.6), 5.6, 0.0, 1.0, [0.12, 1.25], 2.45, "pallets")
	_plate("SPARE PARTS · 예비 부품", Vector3(14.6, 2.55, Z0 + 1.1 + 0.024), 0.0, 0.0022, m.plate_dark, Color(0.92, 0.92, 0.88), "sign")
	_forklift(Vector3(14.9, 0, -27.8), -PI / 2 + 0.08)
	for i in 2:
		h._roll_cage(Vector3(15.6 + i * 0.95, 0, -29.7), rng.randf_range(-0.1, 0.1))


func _belt_rolls(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	for s in [-1.0, 1.0]:
		var c := _p(at, bs, Vector3(0, 0.56, s * 0.58))
		h._rod(m.rubber, c - bs * Vector3(0.62, 0, 0), c + bs * Vector3(0.62, 0, 0), 0.5)
		h._rod(m.galv, c - bs * Vector3(0.66, 0, 0), c + bs * Vector3(0.66, 0, 0), 0.07)
		h._box(m.label, c + bs * Vector3(0, 0.3, 0.42), Vector3(0.2, 0.12, 0.004), bs * Basis(Vector3.RIGHT, -0.62))
	for e in [-1.0, 1.0]:
		var f := _p(at, bs, Vector3(e * 0.75, 0, 0))
		h._bar(m.yellow, f + bs * Vector3(0, 0, -1.1), f + bs * Vector3(0, 0, 1.1), 0.08, 0.08)
		for s in [-1.0, 1.0]:
			h._bar(m.yellow, f + bs * Vector3(0, 0.04, s * 1.05), f + bs * Vector3(0, 0.56, s * 0.58), 0.06, 0.06)
			h._bar(m.yellow, f + bs * Vector3(0, 0.04, 0), f + bs * Vector3(0, 0.56, s * 0.58), 0.06, 0.06)
	Geo.blocker(h, at + Vector3(0, 0.55, 0), Vector3(1.6, 1.1, 2.3), yaw)


func _forklift(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	h._box(m.fork, _p(at, bs, Vector3(0, 0.55, -0.15)), Vector3(1.05, 0.7, 1.5), bs)
	h._box(m.steel_dark, _p(at, bs, Vector3(0, 0.62, -1.0)), Vector3(1.05, 0.85, 0.45), bs)
	h._box(m.black, _p(at, bs, Vector3(0, 1.0, -0.35)), Vector3(0.5, 0.12, 0.45), bs)
	h._box(m.black, _p(at, bs, Vector3(0, 1.28, -0.58)), Vector3(0.5, 0.5, 0.08), bs)
	h._bar(m.black, _p(at, bs, Vector3(0, 1.0, 0.3)), _p(at, bs, Vector3(0, 1.35, 0.05)), 0.05, 0.05)
	h._rod(m.black, _p(at, bs, Vector3(0, 1.36, 0.04)), _p(at, bs, Vector3(0, 1.39, 0.0)), 0.15)
	for c in [Vector2(-0.48, -0.85), Vector2(0.48, -0.85), Vector2(-0.48, 0.45), Vector2(0.48, 0.45)]:
		h._bar(m.black, _p(at, bs, Vector3(c.x, 0.85, c.y)), _p(at, bs, Vector3(c.x, 2.1, c.y * 0.9)), 0.05, 0.05)
	h._box(m.black, _p(at, bs, Vector3(0, 2.12, -0.2)), Vector3(1.05, 0.05, 1.45), bs)
	for i in 5:
		h._box(m.black, _p(at, bs, Vector3(0, 2.15, -0.75 + i * 0.28)), Vector3(1.0, 0.03, 0.05), bs)
	for s in [-1.0, 1.0]:
		h._bar(m.steel_dark, _p(at, bs, Vector3(s * 0.36, 0.1, 0.75)), _p(at, bs, Vector3(s * 0.36, 2.25, 0.8)), 0.09, 0.07)
		h._box(m.steel_dark, _p(at, bs, Vector3(s * 0.3, 0.06, 1.42)), Vector3(0.12, 0.05, 1.1), bs)
		h._box(m.steel_dark, _p(at, bs, Vector3(s * 0.3, 0.35, 0.89)), Vector3(0.12, 0.6, 0.05), bs)
	for y in [0.4, 1.3, 2.2]:
		h._box(m.steel_dark, _p(at, bs, Vector3(0, y, 0.78)), Vector3(0.8, 0.06, 0.06), bs)
	h._box(m.steel_dark, _p(at, bs, Vector3(0, 0.4, 0.86)), Vector3(0.9, 0.5, 0.04), bs)
	for c in [Vector2(-0.48, 0.45), Vector2(0.48, 0.45)]:
		var wc := _p(at, bs, Vector3(c.x, 0.3, c.y))
		var ax := bs * Vector3(0.13, 0, 0)
		h._rod(m.rubber, wc - ax, wc + ax, 0.3)
	for c in [Vector2(-0.45, -0.85), Vector2(0.45, -0.85)]:
		var wc := _p(at, bs, Vector3(c.x, 0.24, c.y))
		var ax := bs * Vector3(0.1, 0, 0)
		h._rod(m.rubber, wc - ax, wc + ax, 0.24)
	h._rod(m.orange, _p(at, bs, Vector3(0.4, 2.15, -0.85)), _p(at, bs, Vector3(0.4, 2.26, -0.85)), 0.05)
	Geo.blocker(h, _p(at, bs, Vector3(0, 1.1, 0.2)), Vector3(1.1, 2.2, 3.1), yaw)


func _scissor(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	h._box(m.yellow, _p(at, bs, Vector3(0, 0.3, 0)), Vector3(1.15, 0.34, 2.3), bs)
	h._box(m.steel_dark, _p(at, bs, Vector3(0, 0.12, 0)), Vector3(1.0, 0.1, 2.0), bs)
	for c in [Vector2(-0.45, -0.8), Vector2(0.45, -0.8), Vector2(-0.45, 0.8), Vector2(0.45, 0.8)]:
		var wc := _p(at, bs, Vector3(c.x, 0.16, c.y))
		var ax := bs * Vector3(0.09, 0, 0)
		h._rod(m.black, wc - ax, wc + ax, 0.16)
	for s in [-1.0, 1.0]:
		for k in 3:
			var y := 0.5 + k * 0.17
			h._bar(m.steel_dark, _p(at, bs, Vector3(s * 0.5, y, -0.95)), _p(at, bs, Vector3(s * 0.5, y + 0.15, 0.95)), 0.05, 0.05)
			h._bar(m.steel_dark, _p(at, bs, Vector3(s * 0.5, y + 0.15, -0.95)), _p(at, bs, Vector3(s * 0.5, y, 0.95)), 0.05, 0.05)
	var py := 1.05
	h._box(m.yellow, _p(at, bs, Vector3(0, py, 0)), Vector3(1.15, 0.08, 2.3), bs)
	for e in [-1.0, 1.0]:
		for q in [-0.53, 0.53]:
			h._bar(m.yellow, _p(at, bs, Vector3(q, py, e * 1.1)), _p(at, bs, Vector3(q, py + 1.05, e * 1.1)), 0.04, 0.04)
		h._bar(m.yellow, _p(at, bs, Vector3(-0.53, py + 1.05, e * 1.1)), _p(at, bs, Vector3(0.53, py + 1.05, e * 1.1)), 0.04, 0.04)
	for q in [-0.53, 0.53]:
		h._bar(m.yellow, _p(at, bs, Vector3(q, py + 1.05, -1.1)), _p(at, bs, Vector3(q, py + 1.05, 1.1)), 0.04, 0.04)
		h._bar(m.yellow, _p(at, bs, Vector3(q, py + 0.55, -1.1)), _p(at, bs, Vector3(q, py + 0.55, 1.1)), 0.035, 0.035)
	h._box(m.black, _p(at, bs, Vector3(0.3, py + 0.9, 1.06)), Vector3(0.3, 0.2, 0.08), bs)
	Geo.blocker(h, at + Vector3(0, 1.0, 0), Vector3(1.2, 2.0, 2.35), yaw)


# --------------------------------------------------------------------------------------------
# M. extinguishers on the columns (picked by their grid name, A–D across, 1–2 down the hall; no grid plates — user,
# 2026-12-12: "사물함이나 칸이나 번호마다 영어랑 숫자로 분리해놓은 표지판 다 지워줘")
func _column_ids() -> void:
	var ext := ["A2", "B2", "C2", "D2"]
	for c: Vector2 in BaggageHall.COLUMNS:
		var id := "%s%d" % [_nearest({-13.575: "A", -2.25: "B", 11.6: "C", 17.575: "D"}, c.x), _nearest({-9.3: 1, -24.5: 2}, c.y)]
		# the extinguisher on the column's south face (the BHS column's carries its stencil there: use its north face)
		var face := 1.0 if not (absf(c.x + 2.25) < 0.1 and absf(c.y + 9.3) < 0.1) else -1.0
		var fz := c.y + face * (BaggageHall.COL * 0.5 + 0.004 + 0.003)
		var yaw := 0.0 if face > 0.0 else PI
		if ext.has(id):
			var ox := 0.25 if c.x < X1 - 1.0 else -0.25          # (off the wall's side of a column against the east wall)
			var ex := Vector3(c.x + ox, 0, fz - face * 0.003 + face * 0.11)
			h._box(m.steel_dark, Vector3(ex.x, 0.95, fz - face * 0.003 + face * 0.01), Vector3(0.16, 0.08, 0.02))
			h._rod(m.ext_red, ex + Vector3(0, 0.45, 0), ex + Vector3(0, 0.98, 0), 0.08)
			h._rod(m.black, ex + Vector3(0, 0.98, 0), ex + Vector3(0, 1.06, 0), 0.03)
			h._bar(m.black, ex + Vector3(0.0, 1.06, 0), ex + Vector3(0.07, 1.0, 0.0), 0.02, 0.02)
			h._bar(m.black, ex + Vector3(0.07, 1.0, 0), ex + Vector3(0.09, 0.55, 0.0), 0.015, 0.015)
			_plate("소화기", Vector3(c.x + ox, 1.55, fz), yaw, 0.0024, m.plate_red, Color(0.96, 0.94, 0.9), "print", false, 0.03)


## The value under the key nearest `v` (the column table's floats are float32 in COLUMNS).
static func _nearest(table: Dictionary, v: float) -> Variant:
	var best: Variant = null
	var d := INF
	for k: float in table:
		if absf(k - v) < d:
			d = absf(k - v)
			best = table[k]
	return best
