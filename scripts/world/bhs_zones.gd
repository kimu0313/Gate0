class_name BhsZones
extends RefCounted
## The B1 baggage hall's working areas round its four lines (user: "공간 너무 뜬금없고 허접하고 비어있는곳도 많아"):
## every part of the floor has a job, laid out the way a real make-up hall is, and nothing stands about at random.
##   - 수하물 관제실 (BHS control room): a glazed room in the south-west corner by the lift (the storage room, BagStore,
##     is behind the west wall north of it), two console rows facing a
##     video wall of camera feeds with the four lines' mimic panel in its middle (a line's strip turns green while it
##     runs: BhsLine.toggled), the supervisor's desk, lockers, a water cooler. A green walkway leads to it from the lift
##     and on round it to the storage room's door.
##   - 미분류 수하물 (problem bags): shelves of tagged cases, roll cages, a tag desk and a scale.
##   - (the early bag store and the MU-3 make-up bays were removed with the west strip they stood in, 2026-12-12)
##   - 정비실 (workshop): a chain-link cage with benches and a pegboard, tool chests, a drill press, spare-part shelves,
##     belt rolls, a gantry hoist over a gearmotor, a welding cart, oil drums.
##   - (the tug charging and ULD staging went with the north strip, 2026-12-12)
##   - 수동 코딩 / 대형 수하물: an operator platform at LINE 4 with its terminal, odd-sized items in a bay beside it.
##   - Under the decks: the MCC lineup on the east wall, spare-part racking, a forklift, belt rolls, a scissor lift, the
##     empty carts stored in a row, a low rack of consumables, lights under the slabs.
##   - On the decks: the 정밀 검색실 (level-3 screening) booth, a staff corner by the lockers.
##   - Column grid stencils (A1…D5) and extinguishers on the columns.
## Built from BaggageHall._build before its batches are flushed (it draws through the hall's batched helpers); the hall
## keeps this object (BaggageHall.zones) so the mimic panel's signal handlers stay alive.

const Y := BaggageHall.DECK_Y
const HT := BaggageHall.HT
const X0 := BaggageHall.X0
const X1 := BaggageHall.X1
const Z0 := BaggageHall.Z0
const Z1 := BaggageHall.Z1
const CONTROL := Rect2(X0 + 0.05, -10.6, -4.2 - X0 - 0.05, 10.55)   # the control room (x -13.95..-4.2, z -10.6..-0.05),
                                                         # in the south-west corner (2026-12-12: 12 m east with the west wall,
                                                         # where the chain-link cage stood)
const SCREENING := Rect2(14.4, Z0, 11.2, -31.4 - Z0)      # the level-3 booth on the far deck (x 14.4..25.6, z Z0..-31.4: backs onto the far wall)
const WORKSHOP := Rect2(-12.6, Z0, 9.3, -37.6 - Z0)       # the workshop cage (x -12.6..-3.3, z Z0..-37.6: backs onto the far wall)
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
	_workshop()
	_encoding()
	_under_far_deck()
	_under_near_deck()
	_screening_room()
	_staff_corner()
	_roll_cage_park()
	_review_desks()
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


## A two-sided zone sign hung from the slab on two rods (backlit lettering, a yellow edge under it).
func _hang(text: String, at: Vector3, yaw: float, px := 0.0036) -> void:
	var sz := _plate(text, at, yaw, px, m.plate_dark, Color(0.92, 0.92, 0.88), "sign", true, 0.05)
	var bs := Basis(Vector3.UP, yaw)
	for s in [-1.0, 1.0]:
		var p := _p(at, bs, Vector3(s * (sz.x * 0.5 - 0.12), sz.y * 0.5, -0.025))
		h._rod(m.steel, p, Vector3(p.x, HT, p.z), 0.007)
	h._box(m.yellow, _p(at, bs, Vector3(0, -sz.y * 0.5 - 0.02, -0.025)), Vector3(sz.x, 0.04, 0.052), bs)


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
# floor paint: the green pedestrian walkway from the lift to the control room's door, and on north along its east glass
# and west along its north glass to the storage room's door
func _walkways() -> void:
	var r := CONTROL
	var ex := r.end.x + 0.65                     # the branch north, beside the control room's east glass
	var sz := BagStore.DOOR_Z                    # the branch west, to the storage room's door
	# [centre, size] of each strip; the white edge lines run along its long sides
	var strips := [
		[Vector3((r.end.x - 1.3) * 0.5, 0, -1.35), Vector2(-1.3 - r.end.x, 1.1)],
		[Vector3(ex, 0, (-1.9 + sz + 0.55) * 0.5), Vector2(1.1, -1.9 - sz - 0.55)],
		[Vector3((X0 + ex + 0.55) * 0.5, 0, sz), Vector2(ex + 0.55 - X0, 1.1)]]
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
	for zz in [-4.5, -8.5]:
		h._box(m.paint_white, Vector3(ex, 0.0025, zz), Vector3(0.32, 0.004, 0.5))
	for xx in [-6.5, -11.0]:
		h._box(m.paint_white, Vector3(xx, 0.0025, sz), Vector3(0.5, 0.004, 0.32))


# --------------------------------------------------------------------------------------------
# rooms: walls of panel / glazing (dado, glass, header, mullions), a door, a roof
## A room on `rect` (x, z) standing on `y0`, `ht` high; `kinds` per side ("n" z min, "s" z max, "w" x min, "e" x max):
## "glass", "solid" or absent (a wall already there). The door is on `door_side` at `door_at` (along that side).
func _room(r: Rect2, y0: float, ht: float, kinds: Dictionary, door_side: String, door_at: float, door_w := 1.0, live := false) -> Dictionary:
	var door := {}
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
		var segs := [[a0, a1]]
		if side == door_side:
			segs = [[a0, door_at - door_w * 0.5 - 0.06], [door_at + door_w * 0.5 + 0.06, a1]]
		for sg: Array in segs:
			if float(sg[1]) - float(sg[0]) > 0.05:
				_wall_run(along_x, fixed, sg[0], sg[1], y0, ht, kind, t)
		if side == door_side:
			if live:
				door = _live_door(along_x, fixed, door_at, door_w, y0, ht, t, side)
			else:
				_door(along_x, fixed, door_at, door_w, y0, ht, t, side)
	# the roof: a steel deck with an edge trim
	var c := r.get_center()
	h._box(m.steel_dark, Vector3(c.x, y0 + ht + 0.06, c.y), Vector3(r.size.x + 0.06, 0.12, r.size.y + 0.06))
	h._box(m.panel, Vector3(c.x, y0 + ht + 0.005, c.y), Vector3(r.size.x - 0.02, 0.01, r.size.y - 0.02))
	return door


func _wall_run(along_x: bool, fixed: float, a0: float, a1: float, y0: float, ht: float, kind: String, t: float) -> void:
	var ln := a1 - a0
	var mid := (a0 + a1) * 0.5
	var at := func(along: float, y: float) -> Vector3:
		return Vector3(along, y, fixed) if along_x else Vector3(fixed, y, along)
	var sz := func(along: float, y: float, across: float) -> Vector3:
		return Vector3(along, y, across) if along_x else Vector3(across, y, along)
	if kind == "solid":
		h._solid(m.panel, at.call(mid, y0 + ht * 0.5), sz.call(ln, ht, t))
		h._box(m.steel_dark, at.call(mid, y0 + 0.05), sz.call(ln, 0.1, t + 0.02))
		return
	var dado := 0.95
	var head := 0.3
	h._solid(m.panel, at.call(mid, y0 + dado * 0.5), sz.call(ln, dado, t))
	h._box(m.steel_dark, at.call(mid, y0 + 0.05), sz.call(ln, 0.1, t + 0.02))
	h._box(m.steel_dark, at.call(mid, y0 + dado + 0.02), sz.call(ln, 0.04, t + 0.04))
	h._solid(m.panel, at.call(mid, y0 + ht - head * 0.5), sz.call(ln, head, t))
	var gh := ht - head - dado
	h._box(m.glass, at.call(mid, y0 + dado + gh * 0.5), sz.call(ln, gh, 0.012))
	Geo.blocker(h, at.call(mid, y0 + dado + gh * 0.5), sz.call(ln, gh, 0.06))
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
		h._solid(m.panel, at.call(at_a + s * (half + gap) * 0.5, y0 + dh * 0.5), sz.call(gap - half, dh, t))
	h._solid(m.panel, at.call(at_a, y0 + dh + (ht - dh) * 0.5), sz.call(gap * 2.0, ht - dh, t))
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
	h._solid(m.panel, at.call(at_a, y0 + ht - (ht - dh - 0.06) * 0.5), sz.call(w + 0.12, ht - dh - 0.06, t))
	h._solid(m.cabinet, at.call(at_a, y0 + dh * 0.5), sz.call(w, dh, 0.05))
	h._box(m.glass, at.call(at_a, y0 + 1.5, 0.0), sz.call(0.3, 0.55, 0.056))
	h._box(m.steel_dark, at.call(at_a, y0 + 1.5, 0.0), sz.call(0.36, 0.61, 0.054))
	for o in [-1.0, 1.0]:
		h._box(m.galv, at.call(at_a + w * 0.36, y0 + 1.02, o * 0.04), sz.call(0.12, 0.025, 0.02))
		h._box(m.galv, at.call(at_a, y0 + 0.14, o * 0.027), sz.call(w - 0.06, 0.2, 0.004))
	h._box(m.label, at.call(at_a, y0 + 1.95, out * 0.028), sz.call(0.22, 0.08, 0.004))


# --------------------------------------------------------------------------------------------
# A. the control room by the lift, against the storage room
func _control_room() -> void:
	var r := CONTROL
	control_door = _room(r, 0.0, 3.0, {"n": "glass", "e": "glass"}, "e", -1.55, 1.0, true)
	_plate("BHS CONTROL · 수하물 관제실", Vector3(r.end.x + 0.004, 3.38, -5.3), PI / 2, 0.0033, m.plate_dark,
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
		[["pc", -0.4, 0.04], ["phone", 0.45, 0.3, -0.3], ["trays", 0.62, -0.45], ["binders", 0.1, -0.7, 0.0]], 71)
	_chair(Vector3(-6.2, 0, r.position.y + 1.6), PI + 0.15)
	OfficeKit.filing_cabinet(h, Vector3(-4.75, 0, r.position.y + 0.42), 0.0, 4, Color.TRANSPARENT, false)
	OfficeKit.lockers(h, Vector3(-12.4, 0, -0.32), PI, 5, ["관제1", "관제2", "-", "관제4", "-"])
	OfficeKit.water_cooler(h, Vector3(-10.0, 0, -0.32), PI)
	# a printer on a low cabinet by the lockers' end
	h._solid(m.cabinet, Vector3(-8.6, 0.38, -0.42), Vector3(0.9, 0.76, 0.6))
	h._box(m.plate_white, Vector3(-8.6, 0.92, -0.45), Vector3(0.5, 0.3, 0.42))
	h._box(m.black, Vector3(-8.6, 1.075, -0.45), Vector3(0.36, 0.012, 0.3))
	h._box(m.paper, Vector3(-8.6, 0.79, -0.15), Vector3(0.21, 0.04, 0.3))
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


## The lines' power panel on the control room's south wall (`wall`: the wall's face, the panel faces -Z into the
## room): a grey steel box headed BHS 라인 전원 · LINE POWER, a rotary switch for each line with its plate and a pilot
## lamp (green on, red off). [E] on a switch turns that line's power on or off (BhsLine.set_powered); a story may
## take a switch over (line_switches[i].callback).
var line_switches: Array[Interactable] = []
var video_wall: Node3D                 # the control room's wall of camera feeds (x along it, +Z out into the room)
var control_door: Dictionary            # the control room's door (OfficeKit.steel_door: root, leaf, block, use, open)
const PRINTER := Vector3(-8.6, 0.92, -0.45)   # the control room's printer (its middle; it faces -Z)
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


## The mimic panel in the video wall's top row (in `vw`'s frame, its face +Z): the hall's outline, the decks, the four
## lines as strips — amber while stopped, green while running.
func _mimic(vw: Node3D) -> void:
	Geo.box(vw, Vector3(0, MIMIC_Y, 0.005), Vector3(2.95, 0.8, 0.008), m.mimic_bg, false)
	var outline: Array[Rect2] = [Rect2(X0, Z0, X1 - X0, Z1 - Z0), BaggageHall.NEAR_DECK, BaggageHall.FAR_DECK, BaggageHall.BACK_WALK]
	for rr: Rect2 in outline:
		var a := _uv(Vector3(rr.position.x, 0, rr.position.y))
		var b := _uv(Vector3(rr.end.x, 0, rr.end.y))
		var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y))
		var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
		var th := 0.006 if rr.size.x > 50.0 else 0.004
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
# C. problem bags: shelving of tagged cases, roll cages, the tag desk and a scale
func _problem_bags() -> void:
	_bay(Vector3(-7.95, 0, -22.05), 9.4, 6.5, m.paint_white, 0.1)
	_rack(Vector3(-9.2, 0, -24.6), 6.0, 0.0, 0.62, [0.1, 0.72, 1.34, 1.96], 2.5, "bags", m.steel, m.galv, 2.0)
	for i in 5:
		h._roll_cage(Vector3(-11.6 + i * 1.08, 0, -21.6 + rng.randf_range(-0.12, 0.12)), rng.randf_range(-0.12, 0.12))
	# the tag desk: a steel table with a terminal, a label printer, tag rolls and a bag waiting
	var dk := Vector3(-5.2, 0, -21.6)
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
	var sc := Vector3(-3.85, 0, -21.6)
	h._box(m.steel_dark, sc + Vector3(0, 0.04, 0), Vector3(0.62, 0.08, 0.8))
	h._box(m.galv, sc + Vector3(0, 0.085, 0), Vector3(0.58, 0.01, 0.76))
	h._bar(m.steel, sc + Vector3(0.24, 0.08, -0.36), sc + Vector3(0.24, 1.15, -0.36), 0.05, 0.05)
	h._box(m.black, sc + Vector3(0.24, 1.22, -0.33), Vector3(0.24, 0.14, 0.08))
	h._box(m.orange, sc + Vector3(0.24, 1.22, -0.288), Vector3(0.18, 0.05, 0.004))
	Geo.blocker(h, sc + Vector3(0, 0.05, 0), Vector3(0.62, 0.1, 0.8))
	_hang("PROBLEM BAG · 미분류 수하물", Vector3(-8.0, 3.3, -19.4), 0.0)


# --------------------------------------------------------------------------------------------
# E. the workshop cage
func _workshop() -> void:
	var r := WORKSHOP
	var x0 := r.position.x
	var x1 := r.end.x
	var zn := r.position.y
	var zs := r.end.y
	var fh := 2.6
	h._fence(Vector3(x0, 0, zs), Vector3(-6.4, 0, zs), fh)
	h._fence(Vector3(-5.2, 0, zs), Vector3(x1, 0, zs), fh)
	h._fence(Vector3(x1, 0, zs), Vector3(x1, 0, zn), fh)
	# (no fence along the north: the cage backs onto the far wall)
	h._fence(Vector3(x0, 0, zn), Vector3(x0, 0, zs), fh)
	# the gate, standing open into the cage
	var hinge := Vector3(-6.4, 0, zs)
	h._fence(hinge, hinge + Vector3(cos(deg_to_rad(-72.0)), 0, sin(deg_to_rad(-72.0))) * 1.15, 2.2)
	_plate("BHS WORKSHOP · 정비실", Vector3(-9.4, 1.9, zs + 0.03), 0.0, 0.0028, m.plate_white, Color(0.08, 0.08, 0.08))
	_plate("관계자 외 출입금지", Vector3(-4.25, 1.9, zs + 0.03), 0.0, 0.0022, m.plate_red, Color(0.95, 0.93, 0.88))
	# benches along the far wall, a pegboard of tools over them
	for bx in [-10.6, -8.2]:
		_bench(Vector3(bx, 0, zn + 0.5))
	h._box(m.peg, Vector3(-9.4, 1.75, zn + 0.08), Vector3(4.6, 1.1, 0.02))
	h._box(m.steel_dark, Vector3(-9.4, 2.32, zn + 0.08), Vector3(4.66, 0.04, 0.04))
	for i in 34:
		var tx := -11.55 + rng.randf() * 4.3
		var ty := 1.3 + rng.randf() * 0.9
		var tl := rng.randf_range(0.12, 0.32)
		h._box(m.steel_dark if rng.randf() < 0.7 else m.chest_red, Vector3(tx, ty, zn + 0.1),
			Vector3(rng.randf_range(0.02, 0.05), tl, 0.018), Basis(Vector3.FORWARD, rng.randf_range(-0.3, 0.3)))
	# a lamp hung over the benches
	var lamp := Vector3(-9.4, 2.75, zn + 0.6)
	h._box(m.fit_body, lamp, Vector3(1.3, 0.06, 0.18))
	h._box(m.tube, lamp + Vector3(0, -0.035, 0), Vector3(1.2, 0.01, 0.1))
	for s in [-1.0, 1.0]:
		h._rod(m.steel, lamp + Vector3(s * 0.55, 0.03, 0), Vector3(lamp.x + s * 0.55, HT, lamp.z), 0.005)
	var sl := Geo.spot(h, lamp + Vector3(0, -0.06, 0), h.to_global(Vector3(lamp.x, 0, lamp.z + 0.3)), Color(1.0, 0.96, 0.88), 3.2, 6.0, 70.0)
	sl.light_volumetric_fog_energy = 0.4
	# tool chests and a drill press at the north-east corner
	for i in 2:
		_tool_chest(Vector3(-6.2 + i * 1.0, 0, zn + 0.34), i == 0)
	_drill_press(Vector3(-4.0, 0, zn + 0.45))
	# spare-part shelving along the west fence
	_rack(Vector3(x0 + 0.45, 0, -41.8), 6.6, PI / 2, 0.6, [0.1, 0.7, 1.3, 1.9], 2.35, "parts", m.steel, m.galv, 2.2)
	# belt rolls on a cradle, a gantry hoist over a gearmotor on a pallet, a welding cart, oil drums, a parts trolley
	_belt_rolls(Vector3(-9.4, 0, -41.0), 0.0)
	_gantry(Vector3(-6.4, 0, -41.4))
	_welding_cart(Vector3(-4.2, 0, -39.0))
	for dz in [0.0, 0.66]:
		var d := Vector3(-3.85, 0, -42.9 - dz)
		h._rod(m.drum_blue, d, d + Vector3(0, 0.88, 0), 0.29)
		for y in [0.29, 0.59]:
			h._rod(m.steel_dark, d + Vector3(0, y, 0), d + Vector3(0, y + 0.02, 0), 0.295)
		Geo.blocker(h, d + Vector3(0, 0.44, 0), Vector3(0.6, 0.88, 0.6))
	h._box(m.yellow, Vector3(-3.85, 0.05, -43.23), Vector3(0.72, 0.1, 1.4))
	_trolley(Vector3(-8.6, 0, -38.6), 0.1)


func _bench(at: Vector3) -> void:
	var w := 2.1
	var dz := 0.8
	var top := 0.9
	h._box(m.steel_dark, at + Vector3(0, top - 0.025, 0), Vector3(w, 0.05, dz))
	h._real(m.wood, at + Vector3(0, top + 0.012, 0), Vector3(w - 0.04, 0.024, dz - 0.04))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var p := at + Vector3(c.x * (w * 0.5 - 0.04), 0, c.y * (dz * 0.5 - 0.04))
		h._bar(m.cabinet, p, p + Vector3(0, top - 0.05, 0), 0.06, 0.06)
	h._box(m.cabinet, at + Vector3(0, 0.15, 0), Vector3(w - 0.08, 0.03, dz - 0.08))
	h._box(m.cabinet, at + Vector3(w * 0.5 - 0.3, 0.5, 0.02), Vector3(0.52, 0.66, dz - 0.1))
	for i in 3:
		h._box(m.steel_dark, at + Vector3(w * 0.5 - 0.3, 0.3 + i * 0.2, dz * 0.5 - 0.03), Vector3(0.14, 0.018, 0.02))
	Geo.blocker(h, at + Vector3(0, top * 0.5, 0), Vector3(w, top, dz))
	# a vice at the left end, a grinder or a gearbox in bits, tools, a rag
	var y := top + 0.024
	h._box(m.motor_blue, at + Vector3(-w * 0.5 + 0.25, y + 0.07, dz * 0.5 - 0.15), Vector3(0.16, 0.14, 0.22))
	h._box(m.steel_dark, at + Vector3(-w * 0.5 + 0.25, y + 0.15, dz * 0.5 - 0.06), Vector3(0.2, 0.05, 0.03))
	if rng.randf() < 0.5:
		h._rod(m.cabinet, at + Vector3(0.2, y + 0.12, -0.1), at + Vector3(0.45, y + 0.12, -0.1), 0.09)
		h._rod(m.steel_dark, at + Vector3(0.08, y + 0.12, -0.1), at + Vector3(0.2, y + 0.12, -0.1), 0.11)
		h._rod(m.steel_dark, at + Vector3(0.45, y + 0.12, -0.1), at + Vector3(0.57, y + 0.12, -0.1), 0.11)
		h._box(m.cabinet, at + Vector3(0.32, y + 0.02, -0.1), Vector3(0.2, 0.04, 0.16))
	else:
		_gearmotor_spare(at + Vector3(0.3, y, -0.05), 0.4)
		for q in 5:
			h._rod(m.galv, at + Vector3(-0.3 + q * 0.05, y + 0.015, 0.2), at + Vector3(-0.3 + q * 0.05, y + 0.015, 0.28), 0.012)
	for q in 4:
		h._box(m.steel_dark, at + Vector3(rng.randf_range(-0.5, 0.6), y + 0.008, rng.randf_range(0.05, 0.3)), Vector3(0.2, 0.014, 0.03),
			Basis(Vector3.UP, rng.randf() * PI))
	h._box(m.cloth_c, at + Vector3(0.75, y + 0.01, 0.2), Vector3(0.3, 0.02, 0.22), Basis(Vector3.UP, 0.4))


func _tool_chest(at: Vector3, top_box: bool) -> void:
	var w := 0.9
	var dz := 0.5
	var ht := 1.0
	h._solid(m.chest_red, at + Vector3(0, 0.12 + ht * 0.5, 0), Vector3(w, ht, dz))
	for i in 7:
		var y := 0.2 + i * 0.13
		h._box(m.steel_dark, at + Vector3(0, y + 0.12, dz * 0.5 + 0.002), Vector3(w - 0.06, 0.008, 0.004))
		h._box(m.galv, at + Vector3(0, y + 0.06 + 0.12, dz * 0.5 + 0.012), Vector3(w - 0.2, 0.015, 0.02))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		h._rod(m.black, at + Vector3(c.x * (w * 0.5 - 0.06), 0.06, c.y * (dz * 0.5 - 0.06)), at + Vector3(c.x * (w * 0.5 - 0.06), 0.0, c.y * (dz * 0.5 - 0.06)), 0.05)
	if top_box:
		h._box(m.chest_red, at + Vector3(0, 0.12 + ht + 0.2, -0.02), Vector3(w - 0.04, 0.4, dz - 0.06))
		h._box(m.steel_dark, at + Vector3(0, 0.12 + ht + 0.3, dz * 0.5 - 0.048), Vector3(w - 0.1, 0.008, 0.004))


func _drill_press(at: Vector3) -> void:
	h._box(m.motor_blue, at + Vector3(0, 0.04, 0), Vector3(0.45, 0.08, 0.6))
	h._rod(m.galv, at + Vector3(0, 0.08, -0.18), at + Vector3(0, 1.75, -0.18), 0.045)
	h._box(m.motor_blue, at + Vector3(0, 0.82, 0.0), Vector3(0.36, 0.05, 0.36))
	h._box(m.motor_blue, at + Vector3(0, 1.55, -0.05), Vector3(0.3, 0.32, 0.46))
	h._rod(m.motor_blue, at + Vector3(0, 1.72, -0.3), at + Vector3(0, 1.72, -0.45), 0.11)
	h._rod(m.galv, at + Vector3(0, 1.38, 0.08), at + Vector3(0, 1.22, 0.08), 0.02)
	for q in 3:
		var a := q * TAU / 3.0
		h._rod(m.galv, at + Vector3(0.16, 1.5, 0.0), at + Vector3(0.16, 1.5 + 0.2 * cos(a), 0.2 * sin(a)), 0.008)
	Geo.blocker(h, at + Vector3(0, 0.9, -0.05), Vector3(0.45, 1.8, 0.6))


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


func _gantry(at: Vector3) -> void:
	var span := 2.8
	var ht := 3.0
	for e in [-1.0, 1.0]:
		var f := at + Vector3(e * span * 0.5, 0, 0)
		h._bar(m.yellow, f + Vector3(0, 0.06, -0.8), f + Vector3(0, 0.06, 0.8), 0.1, 0.1)
		for s in [-1.0, 1.0]:
			h._bar(m.yellow, f + Vector3(0, 0.08, s * 0.75), f + Vector3(0, ht, 0), 0.09, 0.09)
			h._rod(m.black, f + Vector3(0, 0.07, s * 0.75), f + Vector3(0, 0.0, s * 0.75), 0.05)
		Geo.blocker(h, f + Vector3(0, ht * 0.5, 0), Vector3(0.15, ht, 1.6))
	h._bar(m.yellow, at + Vector3(-span * 0.5 - 0.1, ht + 0.1, 0), at + Vector3(span * 0.5 + 0.1, ht + 0.1, 0), 0.12, 0.2)
	var tr := at + Vector3(0.2, ht - 0.05, 0)
	h._box(m.steel_dark, tr, Vector3(0.3, 0.12, 0.25))
	h._box(m.chest_red, tr + Vector3(0, -0.28, 0), Vector3(0.24, 0.36, 0.2))
	h._rod(m.galv, tr + Vector3(0, -0.46, 0), at + Vector3(0.2, 0.75, 0), 0.012)
	h._box(m.yellow, at + Vector3(0.2, 0.72, 0), Vector3(0.08, 0.1, 0.04))
	h._real(m.wood, at + Vector3(0.1, 0.07, 0), Vector3(1.2, 0.14, 1.0))
	_gearmotor_spare(at + Vector3(0.1, 0.14, 0), 0.0)
	h._box(m.motor_blue, at + Vector3(0.1, 0.55, 0), Vector3(0.6, 0.12, 0.3))
	Geo.blocker(h, at + Vector3(0.1, 0.35, 0), Vector3(1.2, 0.7, 1.0))


func _welding_cart(at: Vector3) -> void:
	h._box(m.steel_dark, at + Vector3(0, 0.3, 0), Vector3(0.6, 0.04, 0.9))
	h._box(m.steel_dark, at + Vector3(0, 0.75, 0.05), Vector3(0.56, 0.03, 0.6))
	for c in [Vector2(-0.28, -0.42), Vector2(0.28, -0.42), Vector2(-0.28, 0.42), Vector2(0.28, 0.42)]:
		h._bar(m.steel_dark, at + Vector3(c.x, 0.1, c.y), at + Vector3(c.x, 0.78, c.y), 0.03, 0.03)
	for c in [Vector2(-0.25, 0.4), Vector2(0.25, 0.4)]:
		h._rod(m.black, at + Vector3(c.x - 0.03, 0.1, c.y), at + Vector3(c.x + 0.03, 0.1, c.y), 0.1)
	h._box(m.motor_blue, at + Vector3(0, 1.0, 0.1), Vector3(0.48, 0.42, 0.52))
	h._box(m.black, at + Vector3(0, 1.05, 0.365), Vector3(0.3, 0.16, 0.01))
	h._box(m.orange, at + Vector3(-0.08, 1.1, 0.371), Vector3(0.08, 0.03, 0.003))
	for s in [-1.0, 1.0]:
		var b := at + Vector3(s * 0.15, 0.32, -0.3)
		h._rod(m.gas_green if s < 0 else m.gas_grey, b, b + Vector3(0, 1.1, 0), 0.11)
		h._rod(m.galv, b + Vector3(0, 1.1, 0), b + Vector3(0, 1.22, 0), 0.04)
	h._bar(m.steel_dark, at + Vector3(-0.28, 1.0, -0.45), at + Vector3(0.28, 1.0, -0.45), 0.03, 0.03)
	h._rod(m.black, at + Vector3(0.36, 0.8, 0.1), at + Vector3(0.36, 0.86, 0.1), 0.16)
	Geo.blocker(h, at + Vector3(0, 0.75, 0), Vector3(0.65, 1.5, 0.95))


func _trolley(at: Vector3, yaw: float) -> void:
	var bs := Basis(Vector3.UP, yaw)
	for y in [0.25, 0.82]:
		h._box(m.steel, at + Vector3(0, y, 0), Vector3(1.0, 0.03, 0.6), bs)
		h._box(m.steel, _p(at, bs, Vector3(0, y + 0.04, 0.29)), Vector3(1.0, 0.06, 0.02), bs)
		h._box(m.steel, _p(at, bs, Vector3(0, y + 0.04, -0.29)), Vector3(1.0, 0.06, 0.02), bs)
	for c in [Vector2(-0.48, -0.28), Vector2(0.48, -0.28), Vector2(-0.48, 0.28), Vector2(0.48, 0.28)]:
		h._bar(m.steel, _p(at, bs, Vector3(c.x, 0.1, c.y)), _p(at, bs, Vector3(c.x, 0.85, c.y)), 0.025, 0.025)
		h._rod(m.black, _p(at, bs, Vector3(c.x, 0.0, c.y)), _p(at, bs, Vector3(c.x, 0.1, c.y)), 0.05)
	h._bar(m.steel, _p(at, bs, Vector3(-0.5, 0.85, -0.25)), _p(at, bs, Vector3(-0.5, 0.85, 0.25)), 0.03, 0.03)
	_gearmotor_spare(_p(at, bs, Vector3(0.15, 0.85, 0)), yaw)
	for q in 3:
		h._box(m.carton, _p(at, bs, Vector3(-0.25 + q * 0.27, 0.38, 0)), Vector3(0.24, 0.22, 0.4), bs)
	Geo.blocker(h, at + Vector3(0, 0.5, 0), Vector3(1.05, 1.0, 0.65), yaw)


# --------------------------------------------------------------------------------------------
# H. the scan zone (2026-12-12): the east and west scan bays where the lines turn out of the north end (the stations
# themselves are BaggageHall._scan_station), their plates and painted bays; the oversize corner against the far wall
# north of LINE 2's bay (the old manual-encoding platform went: the scan stations replaced it)
func _encoding() -> void:
	var e0: Dictionary = BaggageHall.run_start(0)
	var e1: Dictionary = BaggageHall.run_start(1)
	var w0: Dictionary = BaggageHall.run_start(2)
	var w1: Dictionary = BaggageHall.run_start(3)
	var ez := (float(e0.z) + float(e1.z)) * 0.5
	var wz := (float(w0.z) + float(w1.z)) * 0.5
	_hang("BAG SCAN · 수하물 스캔", Vector3(11.6, 3.05, ez), -PI / 2)
	_hang("BAG SCAN · 수하물 스캔", Vector3(-5.6, 3.05, wz), PI / 2)
	# the walkways beside the scan runs, painted (each station's side)
	_bay(Vector3(11.8, 0, float(e0.z) + 1.75), 3.0, 1.9, m.paint_white, 0.08)
	_bay(Vector3(11.8, 0, float(e1.z) - 1.55), 3.0, 1.6, m.paint_white, 0.08)
	_bay(Vector3(-4.4, 0, float(w1.z) + 1.55), 4.2, 1.7, m.paint_white, 0.08)
	_bay(Vector3(-4.4, 0, float(w0.z) - 1.55), 4.2, 1.6, m.paint_white, 0.08)
	# the oversize corner: golf bags, ski bags on a dolly, a bike box, wrapped boxes
	var oz := -44.05
	_bay(Vector3(10.6, 0, oz), 4.6, 2.5, m.paint_white, 0.1)
	for i in 3:
		var g := Vector3(8.75 + i * 0.36, 0, -44.9 + (i % 2) * 0.1)
		var gm: Material = [m.case_navy, m.case_dark, m.case_red2][i]
		h._rod(gm, g, g + Vector3(0, 1.18, 0), 0.14)
		h._rod(m.black, g + Vector3(0, 1.18, 0), g + Vector3(0, 1.3, 0), 0.145)
		h._bar(m.black, g + Vector3(0.14, 0.3, 0), g + Vector3(0.14, 1.0, 0), 0.03, 0.06)
	Geo.blocker(h, Vector3(9.1, 0.65, -44.85), Vector3(1.2, 1.3, 0.4))
	var dz := Vector3(10.9, 0, -44.0)
	h._box(m.steel, dz + Vector3(0, 0.2, 0), Vector3(2.0, 0.05, 0.7))
	for c in [Vector2(-0.9, -0.3), Vector2(0.9, -0.3), Vector2(-0.9, 0.3), Vector2(0.9, 0.3)]:
		h._rod(m.black, dz + Vector3(c.x - 0.03, 0.08, c.y), dz + Vector3(c.x + 0.03, 0.08, c.y), 0.08)
	for i in 2:
		var sk := dz + Vector3(0, 0.36 + i * 0.25, -0.15 + i * 0.3)
		h._box(m.case_dark if i == 0 else m.case_blue, sk, Vector3(1.9, 0.22, 0.3), Basis(Vector3.UP, 0.04 * i))
		h._box(m.black, sk + Vector3(0, 0, 0.152), Vector3(1.8, 0.012, 0.004))
	Geo.blocker(h, dz + Vector3(0, 0.4, 0), Vector3(2.0, 0.8, 0.75))
	h._box(m.carton, Vector3(12.55, 0.38, -44.3), Vector3(0.22, 0.76, 1.15))
	h._box(m.label, Vector3(12.663, 0.5, -44.3), Vector3(0.004, 0.2, 0.3))
	Geo.blocker(h, Vector3(12.55, 0.38, -44.3), Vector3(0.24, 0.76, 1.15))
	for i in 2:
		var w := Vector3(8.9 + (i % 2) * 0.05, 0.25 + i * 0.5, -43.55)
		h._box(m.wrap, w, Vector3(0.7, 0.48, 0.6), Basis(Vector3.UP, 0.05 * i))
	Geo.blocker(h, Vector3(8.9, 0.5, -43.55), Vector3(0.75, 1.0, 0.65))
	_hang("OOG · 대형 수하물", Vector3(10.6, 3.0, -43.3), 0.0)
	# empty tubs coming back, stacked beside the aisle
	for p in [Vector3(-0.95, 0, -24.3), Vector3(-0.95, 0, -24.92), Vector3(-1.57, 0, -24.6)]:      # (west of the west pair's descent)
		for k in 9:
			h._box(m.tub, p + Vector3(0, 0.11 + k * 0.085, 0), Vector3(0.55, 0.2, 0.4))
		Geo.blocker(h, p + Vector3(0, 0.45, 0), Vector3(0.58, 0.9, 0.42))


# --------------------------------------------------------------------------------------------
# I. under the far deck: the MCC lineup, spare-part racking, a forklift, belt rolls, a scissor lift, lights
func _under_far_deck() -> void:
	# the motor control centre: ten sections against the east wall, facing the hall
	var x := X1 - 0.05
	var dpt := 0.6
	var ht := 2.2
	var z0 := -27.3
	for i in 10:
		var zc := z0 - 0.4 - i * 0.8
		var c := Vector3(x - dpt * 0.5, 0.1 + ht * 0.5, zc)
		h._solid(m.cabinet, c, Vector3(dpt, ht, 0.78))
		var f := x - dpt - 0.002
		h._box(m.steel_dark, Vector3(x - dpt * 0.5, 0.05, zc), Vector3(dpt + 0.02, 0.1, 0.8))
		h._box(m.steel_dark, Vector3(f, 0.1 + ht * 0.5, zc + 0.39), Vector3(0.006, ht, 0.008))
		h._box(m.steel_dark, Vector3(f, 0.1 + ht * 0.5, zc), Vector3(0.006, ht - 0.1, 0.006))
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
	# the cable tray over the lineup with drops into it
	h._box(m.galv, Vector3(x - 0.3, 2.62, z0 - 4.0), Vector3(0.42, 0.06, 8.0))
	for i in 5:
		h._rod(m.black, Vector3(x - 0.3, 2.6, z0 - 0.8 - i * 1.6), Vector3(x - 0.3, 2.3, z0 - 0.8 - i * 1.6), 0.03)
	h._box(m.hatch, Vector3(x - dpt - 0.55, 0.0015, z0 - 4.0), Vector3(1.0, 0.004, 8.0))
	# spare-part racking between the deck's legs, a forklift, belt rolls, a scissor lift
	_rack(Vector3(16.7, 0, -33.75), 5.6, 0.0, 1.0, [0.12, 1.25], 2.45, "pallets")
	_rack(Vector3(16.7, 0, -44.7), 5.6, 0.0, 1.0, [0.12, 1.25], 2.45, "pallets")
	_plate("SPARE PARTS · 예비 부품", Vector3(16.7, 2.55, -33.25 + 0.024), 0.0, 0.0022, m.plate_dark, Color(0.92, 0.92, 0.88), "sign")
	_forklift(Vector3(15.9, 0, -27.1), -PI / 2 + 0.08)
	_belt_rolls(Vector3(15.1, 0, -20.6), PI / 2)
	_scissor(Vector3(22.6, 0, -15.4), 0.05)
	for p in [Vector3(15.1, 2.82, -21.0), Vector3(22.7, 2.82, -22.0), Vector3(22.7, 2.82, -31.3), Vector3(16.7, 2.82, -36.95),
			Vector3(22.7, 2.82, -40.2)]:
		_deck_light(p, 1.2)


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
# J. under the near deck: the empty carts stored in a row, a low rack of consumables, two lights
func _under_near_deck() -> void:
	var xs := [12.4, 14.2, 16.0, 17.8, 20.5, 22.3, 24.8]      # (clear of the way along LINE 4 to the stair)
	_bay(Vector3(18.6, 0, -6.15), 14.0, 2.75, m.paint_white, 0.08)
	for x: float in xs:
		h._cart(Vector3(x, 0, -6.15), rng.randf_range(-0.03, 0.03), false)
		if rng.randf() < 0.3:
			h._box(m.tub, Vector3(x, 0.59, -6.15 + rng.randf_range(-0.5, 0.5)), Vector3(0.55, 0.2, 0.4))
	_rack(Vector3(18.75, 0, -11.6), 13.6, 0.0, 0.9, [0.1, 1.2], 2.3, "stock")
	_plate("CART STORE · 카트 보관", Vector3(18.6, 2.5, -4.33), 0.0, 0.0022, m.plate_dark, Color(0.92, 0.92, 0.88), "sign", true, 0.02)
	h._rod(m.steel, Vector3(17.65, 2.62, -4.34), Vector3(17.65, 2.86, -4.34), 0.006)
	h._rod(m.steel, Vector3(19.55, 2.62, -4.34), Vector3(19.55, 2.86, -4.34), 0.006)
	for p in [Vector3(11.7, 2.82, -9.2), Vector3(21.2, 2.82, -9.2)]:
		_deck_light(p, 1.2, 1.8)


# --------------------------------------------------------------------------------------------
# K. on the far deck: the level-3 screening booth
func _screening_room() -> void:
	var r := SCREENING
	_room(r, Y, 2.6, {"s": "glass", "w": "glass", "e": "solid"}, "s", 15.4, 1.0)     # (its north is the far wall)
	_plate("LEVEL 3 · 정밀 검색실", Vector3(19.5, Y + 2.95, r.end.y + 0.004), 0.0, 0.003, m.plate_dark, Color(0.92, 0.93, 0.9), "sign")
	# inspection tables with opened cases, a trace detector on a cart, a workstation, shelves of seized-item bins
	for z in [-35.3, -39.3]:
		_inspection_table(Vector3(17.2, Y, z))
	var etd := Vector3(19.8, Y, -33.0)
	h._box(m.steel, etd + Vector3(0, 0.45, 0), Vector3(0.7, 0.04, 0.5))
	for c in [Vector2(-0.32, -0.22), Vector2(0.32, -0.22), Vector2(-0.32, 0.22), Vector2(0.32, 0.22)]:
		h._bar(m.steel, etd + Vector3(c.x, 0.05, c.y), etd + Vector3(c.x, 0.9, c.y), 0.025, 0.025)
	h._box(m.steel, etd + Vector3(0, 0.88, 0), Vector3(0.7, 0.03, 0.5))
	h._box(m.plate_white, etd + Vector3(0, 1.1, -0.04), Vector3(0.46, 0.4, 0.4))
	h._box(m.screen, etd + Vector3(0, 1.18, 0.162), Vector3(0.24, 0.15, 0.004))
	h._box(m.black, etd + Vector3(0, 0.98, 0.17), Vector3(0.1, 0.03, 0.02))
	Geo.blocker(h, etd + Vector3(0, 0.65, 0), Vector3(0.72, 1.3, 0.52))
	OfficeKit.desk(h, Vector3(24.6, Y, -42.2), PI / 2, Vector3(1.5, OfficeKit.DESK_H, 0.75), 1.0, false, "steel")
	OfficeKit.dress(h, Vector3(24.6, Y, -42.2), PI / 2, Vector2(1.5, 0.75), [["pc", -0.3, 0.04], ["phone", 0.5, 0.3, -0.3], ["trays", 0.62, -0.5]], 81)
	_chair(Vector3(23.6, Y, -42.2), -PI / 2 + 0.2)
	_rack(Vector3(19.0, Y, Z0 + 0.35), 4.0, 0.0, 0.5, [0.1, 0.6, 1.1, 1.6], 2.0, "bins", m.steel, m.galv, 2.0)
	for x in [17.2, 21.9]:
		for z in [-35.6, -41.8]:
			h._box(m.fit_body, Vector3(x, Y + 2.55, z), Vector3(0.22, 0.06, 2.4))
			h._box(m.tube, Vector3(x, Y + 2.515, z), Vector3(0.14, 0.012, 2.3))
			var l := Geo.omni(h, Vector3(x, Y + 2.2, z), Color(0.95, 0.97, 1.0), 1.1, 6.0)
			l.light_specular = 0.25
			l.light_volumetric_fog_energy = 0.0
	# outside: two reject cages by the door, tubs stacked against the east wall
	h._roll_cage(Vector3(17.4, Y, -29.9), 0.05)
	h._roll_cage(Vector3(18.4, Y, -29.9), -0.08)
	for p in [Vector3(24.9, Y, -28.4), Vector3(24.9, Y, -29.05)]:
		for k in 8:
			h._box(m.tub, p + Vector3(0, 0.11 + k * 0.085, 0), Vector3(0.55, 0.2, 0.4))
		Geo.blocker(h, p + Vector3(0, 0.4, 0), Vector3(0.58, 0.8, 0.42))


func _inspection_table(at: Vector3) -> void:
	var w := 2.0
	var dz := 0.85
	var top := 0.88
	h._box(m.stainless, at + Vector3(0, top, 0), Vector3(w, 0.04, dz))
	h._box(m.stainless, at + Vector3(0, 0.2, 0), Vector3(w - 0.1, 0.03, dz - 0.1))
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var p := at + Vector3(c.x * (w * 0.5 - 0.05), 0, c.y * (dz * 0.5 - 0.05))
		h._bar(m.stainless, p, p + Vector3(0, top - 0.02, 0), 0.04, 0.04)
	Geo.blocker(h, at + Vector3(0, top * 0.5, 0), Vector3(w, top, dz))
	# an opened case: its shell, the lid standing up behind, folded clothes in it
	var cs := at + Vector3(-0.35, top + 0.02, 0.05)
	var s := Vector3(0.5, 0.18, 0.72)
	var mat := _bag_mat()
	h._box(mat, cs + Vector3(0, s.y * 0.5, 0), s)
	h._box(m.black, cs + Vector3(0, s.y - 0.005, 0), Vector3(s.x - 0.04, 0.01, s.z - 0.04))
	h._box(mat, cs + Vector3(0, s.y + s.z * 0.5 * 0.94, -s.z * 0.5 - 0.06), Vector3(s.x, s.z, 0.1), Basis(Vector3.RIGHT, -0.35))
	for q in 4:
		var cm: Material = [m.cloth_a, m.cloth_b, m.cloth_c, m.paper][q % 4]
		h._box(cm, cs + Vector3(-0.1 + (q % 2) * 0.2, s.y - 0.01 + (q / 2) * 0.03, -0.12 + (q % 3) * 0.12), Vector3(0.2, 0.03, 0.18),
			Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)))
	h._box(m.tub, at + Vector3(0.55, top + 0.12, 0.05), Vector3(0.55, 0.2, 0.4))
	h._box(m.cloth_b, at + Vector3(0.55, top + 0.2, 0.05), Vector3(0.3, 0.06, 0.25), Basis(Vector3.UP, 0.4))
	h._box(m.paper, at + Vector3(0.1, top + 0.024, 0.32), Vector3(0.21, 0.004, 0.297), Basis(Vector3.UP, -0.2))


# --------------------------------------------------------------------------------------------
# L. on the near deck: the handlers' corner by the south wall (lockers, a bench, a cooler, a vending machine, a table)
func _staff_corner() -> void:
	OfficeKit.lockers(h, Vector3(16.6, Y, -0.32), PI, 8, ["김", "-", "이", "박", "-", "최", "정", "-"])
	var bn := Vector3(16.6, Y, -1.35)
	h._box(m.real_bench if m.has("real_bench") else m.steel, bn + Vector3(0, 0.44, 0), Vector3(2.4, 0.04, 0.36))
	for e in [-1.0, 1.0]:
		h._bar(m.steel_dark, bn + Vector3(e * 1.05, 0, 0), bn + Vector3(e * 1.05, 0.42, 0), 0.05, 0.3)
	Geo.blocker(h, bn + Vector3(0, 0.23, 0), Vector3(2.4, 0.46, 0.36))
	OfficeKit.water_cooler(h, Vector3(19.25, Y, -0.32), PI)
	# a vending machine: lit front with rows behind glass, a coin panel, a tray
	var vm := Vector3(20.5, Y, -0.45)
	h._solid(m.panel, vm + Vector3(0, 0.92, 0), Vector3(0.95, 1.84, 0.8))
	h._box(m.vend, vm + Vector3(-0.12, 1.1, -0.402), Vector3(0.6, 1.2, 0.004))
	for row in 5:
		for col in 5:
			h._box(_bag_mat(), vm + Vector3(-0.38 + col * 0.13, 0.6 + row * 0.24, -0.39), Vector3(0.08, 0.14, 0.04))
	h._box(m.glass, vm + Vector3(-0.12, 1.1, -0.41), Vector3(0.62, 1.22, 0.008))
	h._box(m.black, vm + Vector3(0.33, 1.2, -0.405), Vector3(0.18, 0.5, 0.01))
	h._box(m.black, vm + Vector3(-0.12, 0.25, -0.405), Vector3(0.6, 0.18, 0.01))
	var vl := Geo.omni(h, vm + Vector3(-0.1, 1.1, -0.9), Color(0.85, 0.9, 1.0), 0.35, 2.8)
	vl.light_specular = 0.0
	# a table and two chairs
	var tb := Vector3(23.7, Y, -2.5)
	h._box(m.plate_white, tb + Vector3(0, 0.74, 0), Vector3(0.9, 0.03, 0.75))
	for c in [Vector2(-0.4, -0.32), Vector2(0.4, -0.32), Vector2(-0.4, 0.32), Vector2(0.4, 0.32)]:
		h._bar(m.steel, tb + Vector3(c.x, 0, c.y), tb + Vector3(c.x, 0.72, c.y), 0.03, 0.03)
	Geo.blocker(h, tb + Vector3(0, 0.37, 0), Vector3(0.9, 0.74, 0.75))
	OfficeKit.mug(h, tb + Vector3(0.2, 0.755, 0.1), Color(0.8, 0.76, 0.68))
	h._box(m.paper, tb + Vector3(-0.15, 0.757, -0.05), Vector3(0.21, 0.004, 0.297), Basis(Vector3.UP, 0.5))
	OfficeKit.steel_chair(h, tb + Vector3(0, 0, 0.75), PI + 0.2, Color(0.2, 0.22, 0.26))
	OfficeKit.steel_chair(h, tb + Vector3(-0.85, 0, -0.1), PI / 2 - 0.3, Color(0.2, 0.22, 0.26))
	_plate("STAFF · 작업자 휴게", Vector3(16.6, Y + 2.3, Z1 - 0.024), PI, 0.0024, m.plate_dark, Color(0.92, 0.92, 0.88), "sign")
	# tubs stacked by the problem-bag desk, two cages of bags waiting on the deck
	for p in [Vector3(12.4, Y, -11.95), Vector3(13.05, Y, -11.95)]:      # (clear of the stair's top)
		for k in 7:
			h._box(m.tub, p + Vector3(0, 0.11 + k * 0.085, 0), Vector3(0.55, 0.2, 0.4))
		Geo.blocker(h, p + Vector3(0, 0.35, 0), Vector3(0.58, 0.7, 0.42))
	for i in 2:
		h._roll_cage(Vector3(22.9 + i * 0.95, Y, -6.0), rng.randf_range(-0.1, 0.1))


# --------------------------------------------------------------------------------------------
# M. extinguishers on a few columns (picked by their grid name, A–D across, 1–5 down the hall; no grid plates — user,
# 2026-12-12: "사물함이나 칸이나 번호마다 영어랑 숫자로 분리해놓은 표지판 다 지워줘")
func _column_ids() -> void:
	var ext := ["B2", "A4", "C4", "D3", "B5", "A2"]
	for c: Vector2 in BaggageHall.COLUMNS:
		var id := "%s%d" % [_nearest({-13.5: "A", -2.25: "B", 10.7: "C", 21.5: "D"}, c.x), _nearest({-9.3: 1, -18.3: 2, -27.3: 3, -36.3: 4, -45.3: 5}, c.y)]
		# the extinguisher on the column's south face (the BHS column's carries its stencil there: use its north face)
		var face := 1.0 if not (absf(c.x + 2.25) < 0.1 and absf(c.y + 9.3) < 0.1) else -1.0
		var fz := c.y + face * (BaggageHall.COL * 0.5 + 0.004 + 0.003)
		var yaw := 0.0 if face > 0.0 else PI
		if ext.has(id):
			var ex := Vector3(c.x + 0.25, 0, fz - face * 0.003 + face * 0.11)
			h._box(m.steel_dark, Vector3(ex.x, 0.95, fz - face * 0.003 + face * 0.01), Vector3(0.16, 0.08, 0.02))
			h._rod(m.ext_red, ex + Vector3(0, 0.45, 0), ex + Vector3(0, 0.98, 0), 0.08)
			h._rod(m.black, ex + Vector3(0, 0.98, 0), ex + Vector3(0, 1.06, 0), 0.03)
			h._bar(m.black, ex + Vector3(0.0, 1.06, 0), ex + Vector3(0.07, 1.0, 0.0), 0.02, 0.02)
			h._bar(m.black, ex + Vector3(0.07, 1.0, 0), ex + Vector3(0.09, 0.55, 0.0), 0.015, 0.015)
			_plate("소화기", Vector3(c.x + 0.25, 1.55, fz), yaw, 0.0024, m.plate_red, Color(0.96, 0.94, 0.9), "print", false, 0.03)


# --------------------------------------------------------------------------------------------
# N. the roll-cage park between the problem bags and the workshop: rows of cages, some still holding bags
func _roll_cage_park() -> void:
	_bay(Vector3(-9.45, 0, -35.95), 5.6, 2.8, m.paint_white, 0.1)
	for row in 2:
		var z := -35.25 - row * 1.25
		for i in 5:
			var x := -11.6 + i * 1.08 + rng.randf_range(-0.05, 0.05)
			if row == 1 and i == 4:
				continue
			h._roll_cage(Vector3(x, 0, z), rng.randf_range(-0.06, 0.06))
	_hang("ROLL CAGE · 롤케이지", Vector3(-9.4, 3.2, -34.4), 0.0)


# --------------------------------------------------------------------------------------------
# O. on the far deck: the level-2 image review desks (operators look at the screening machine's images)
func _review_desks() -> void:
	for i in 4:
		var at := Vector3(14.9 + i * 1.5, Y, -28.2)
		OfficeKit.desk(h, at, 0.0, Vector3(1.5, OfficeKit.DESK_H, 0.75), 1.0, false, "steel")
		OfficeKit.dress(h, at, 0.0, Vector2(1.5, 0.75), [["pc", -0.3, 0.04], ["pc", 0.32, 0.04]] if i % 2 == 0
			else [["pc", 0.0, 0.04], ["phone", 0.52, 0.28, -0.3], ["binders", -0.55, -0.5, 0.0]], 90 + i)
		_chair(Vector3(at.x, Y, -27.05), PI + rng.randf_range(-0.25, 0.25))
	_hang("LEVEL 2 · 영상 판독", Vector3(15.6, Y + 2.25, -27.4), 0.0, 0.0032)
	# spare tubs and two empty cages at the near end of the far deck (the tubs east, clear of the way down to the line desk)
	for p in [Vector3(21.4, Y, -13.6), Vector3(22.05, Y, -13.6), Vector3(21.7, Y, -14.25)]:
		for k in 8:
			h._box(m.tub, p + Vector3(0, 0.11 + k * 0.085, 0), Vector3(0.55, 0.2, 0.4))
		Geo.blocker(h, p + Vector3(0, 0.4, 0), Vector3(0.58, 0.8, 0.42))
	h._roll_cage(Vector3(23.6, Y, -14.0), 0.08)
	h._roll_cage(Vector3(24.6, Y, -14.1), -0.05)


## The value under the key nearest `v` (the column table's floats are float32 in COLUMNS).
static func _nearest(table: Dictionary, v: float) -> Variant:
	var best: Variant = null
	var d := INF
	for k: float in table:
		if absf(k - v) < d:
			d = absf(k - v)
			best = table[k]
	return best
