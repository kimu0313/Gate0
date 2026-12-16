class_name JanitorCloset
extends Node3D
## The cleaning-supplies closet (청소도구함실) behind the door on V's west wall, the first door past the lift — made after
## the user's photo of a real one (2026-12-03: "청소도구실 내부 이거랑 똑같이해줘 텍스처도"), laid out as they took it
## from the doorway looking in (west): beige-grey porcelain floor tiles with a tiled skirting, cream painted walls, a grey
## pipe along the back wall under a high window behind a wire grille. The back wall, left to right: a tall steel cabinet in
## speckled grey enamel (a torn sticker, a white tray and a black case on top); a black open hutch on a white base
## cabinet (jugs, a paper roll, a tub with gloves; a carton with a blue bag on top, a towel on its bracket); an old plank
## stood in the corner. The right wall: tall black shelving (binders, cartons, a tyre, a tub, clear bags, a blue bin at
## its foot), two long weathered planks and an old wooden frame leaning on it, a child's green kick scooter dropped in
## front. In the middle the cleaning trolley: a grey plastic chassis on casters, two trays on a tube frame, a black sack
## on its hoop, spray bottles, wipes, bags, a bucket, a football and rags, four mop and broom handles stood in it leaning
## back; a blue mop bucket with its wringer behind it. Then (user, 2026-12-03: "청소도구실 크기 늘려줘 물 트는 곳도 있었으면
## 좋겠어" with a photo of a stainless utility room) the room is 1.5 m wider on the right, and in that bay on the back wall
## stands a stainless utility sink on legs — two bowls, a gooseneck tap with a lever ([E] 물 틀기 / 물 잠그기: water runs
## into the big bowl, with its sound), an undershelf with a bucket and baskets of bottles, a stainless splashback, a wire
## rack, two stainless shelves above with folded towels and spray bottles; a floor drain in front of it.
##
## Built by ServiceHall in its own space west of V (nothing else stands there): its door (the corridor's steel door,
## hinged on the left as in the photo — ServiceHall turns it round) opens into the room ([E] 문 열기 / 문 닫기,
## ArchiveRoom.set_open) and stays as left; everything inside is on Geo.VIS_SEALED with its own light. The door's swing and
## a metre in front of the trolley are kept clear: that is where you stand.

const ROOM := Rect2(-40.75, -14.1, 2.55, 3.85)   # x, z: west of V's west wall (its back face at ROOM.end.x); 1.5 m wider
                                                 # to the right than the photo's (the sink's bay)
const GREW := Vector3(0.0, 0.0, -1.5)            # how far the right wall moved out: what stands against it moved with it
const SINK_Z := -12.6                            # the stainless sink's middle on the back wall, in the bay the room grew by
const SINK_H := 0.9
## The room is laid out for 3 m corridors (V's west wall's back face at ROOM.end.x = -38.2 then); that wall moves with
## ServiceHall.WIDTH, and the whole room with it by SHIFT (its node's x).
const SHIFT := 0.8 - ServiceHall.GROW
const HT := 2.7
const DOOR_Z := -11.5
const LAMP := Color(1.0, 0.92, 0.8)
const WIN := Rect2(-11.6, 1.98, 1.05, 0.55)       # the back wall's window: z from, y from, width (z), height
const TROLLEY := Vector3(-39.38, 0.0, -11.16)      # its middle on the floor: long along z, 0.5 deep along x (its front just past the door's swing)
const HUTCH_Z := Vector2(-11.84, -10.99)          # the black hutch's sides (z); the white cabinet under its right part
const SHELF_LEVELS := [0.06, 0.85, 1.3, 1.75, 2.225]
const SHELF_X := [-40.68, -40.0, -39.32, -38.64]  # the right-wall shelving's side panels

var door: Dictionary
var water_on := false
var _m := {}
var _tap_use: Interactable
var _lever: Node3D
var _water: Array[Node3D] = []
var _water_snd: AudioStreamPlayer3D


static func build(hall: ServiceHall) -> JanitorCloset:
	var r := JanitorCloset.new()
	r.name = "JanitorCloset"
	hall.add_child(r)
	r.position.x = SHIFT
	r._mats()
	r._shell()
	r._window()
	r._cabinet()
	r._hutch()
	r._shelving()
	r._boards()
	r._trolley()
	r._mop_bucket()
	r._sink()
	r._lights()
	Geo.seal(r)
	r._door(hall)
	return r


static func contains_local(l: Vector3) -> bool:
	return ROOM.grow(0.05).has_point(Vector2(l.x - SHIFT, l.z)) and l.y > -1.0 and l.y < HT + 1.0


func _mats() -> void:
	_m.floor = Mats.shader_mat("res://shaders/ceramic_tile.gdshader", {
		"offset": Vector2(fposmod(ROOM.size.x * 0.5, 0.4), fposmod(ROOM.size.y * 0.5, 0.4)), "room": ROOM.size,
		"color": Color(0.5, 0.46, 0.39)})
	_m.paint = Mats.shader_mat("res://shaders/concrete.gdshader", {"color": Color(0.87, 0.83, 0.74), "dark": Color(0.81, 0.77, 0.68),
		"joint": 0.0, "tie": 0.0, "roughness": 0.82, "use_detail": true, "detail_strength": 0.22,
		"detail_tex": load("res://assets/textures/level/wall_office_plaster.png"), "detail_size": Vector2(2.4, 4.0)})
	_m.ceil = Mats.std(Color(0.82, 0.8, 0.74), 0.9)
	_m.speckle = Mats.shader_mat("res://shaders/speckle.gdshader", {"ground": Color(0.42, 0.43, 0.4), "density": 0.24, "scale": 125.0})
	_m.wood = Mats.shader_mat("res://shaders/old_wood.gdshader", {})
	_m.ply = Mats.shader_mat("res://shaders/old_wood.gdshader", {"wood": Color(0.3, 0.22, 0.15), "weather": Color(0.36, 0.31, 0.25)})
	_m.sack = Mats.shader_mat("res://shaders/plastic_bag.gdshader", {"color": Color(0.11, 0.11, 0.12), "roughness": 0.26, "wrinkle": 2.2, "scale": 7.0})
	_m.blue_bag = Mats.shader_mat("res://shaders/plastic_bag.gdshader", {"color": Color(0.12, 0.3, 0.7), "roughness": 0.4, "scale": 16.0, "hang": 1.0})
	_m.ball = Mats.shader_mat("res://shaders/ball.gdshader", {})
	_m.black = Mats.std(Color(0.035, 0.035, 0.04), 0.4)
	_m.white_cab = Mats.std(Color(0.84, 0.84, 0.82), 0.42)
	_m.chassis = Mats.std(Color(0.56, 0.56, 0.54), 0.62)
	_m.chassis_dark = Mats.std(Color(0.4, 0.4, 0.39), 0.6)
	_m.tube = Mats.std(Color(0.62, 0.63, 0.62), 0.42, 0.45)
	_m.rubber = Mats.std(Color(0.07, 0.07, 0.075), 0.7)
	_m.white = Mats.std(Color(0.9, 0.9, 0.88), 0.55)
	_m.cloth = Mats.std(Color(0.88, 0.87, 0.83), 0.95)
	_m.red = Mats.std(Color(0.75, 0.1, 0.08), 0.4)
	_m.yellow = Mats.std(Color(0.92, 0.74, 0.08), 0.42)
	_m.blue = Mats.std(Color(0.07, 0.19, 0.55), 0.38)
	_m.navy = Mats.std(Color(0.05, 0.09, 0.3), 0.45)
	_m.green = Mats.std(Color(0.5, 0.82, 0.08), 0.4)
	_m.pipe = Mats.std(Color(0.6, 0.6, 0.58), 0.5, 0.2)
	_m.steel = Mats.std(Color(0.6, 0.61, 0.6), 0.35, 0.7)
	_m.card = Mats.std(Color(0.55, 0.42, 0.28), 0.9)
	_m.card_white = Mats.std(Color(0.82, 0.8, 0.74), 0.85)
	_m.tan = Mats.std(Color(0.78, 0.62, 0.38), 0.85)
	_m.dark = Mats.std(Color(0.05, 0.05, 0.055), 0.6)
	_m.clear = Mats.std(Color(0.9, 0.93, 0.92, 0.28), 0.12)
	_m.clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_m.clear.cull_mode = BaseMaterial3D.CULL_DISABLED
	_m.clear_white = Mats.std(Color(0.92, 0.92, 0.9, 0.6), 0.25)
	_m.clear_white.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


# --------------------------------------------------------------------------------------------
## Floor, walls, ceiling, the corridor's wall lined on this side round the door; a tiled skirting; the pipe.
func _shell() -> void:
	var x0 := ROOM.position.x
	var x1 := ROOM.end.x
	var z0 := ROOM.position.y
	var z1 := ROOM.end.y
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	Geo.box(self, Vector3(cx, -0.046, cz), Vector3(x1 - x0, 0.1, z1 - z0), _m.floor)
	Geo.box(self, Vector3((x0 - 0.2 + x1 + 0.1) * 0.5, HT + 0.05, cz), Vector3(x1 - x0 + 0.3, 0.1, z1 - z0 + 0.4), _m.ceil, false)
	var wh := HT + 0.1
	for z: float in [z0 - 0.1, z1 + 0.1]:
		Geo.box(self, Vector3(cx, wh * 0.5 - 0.05, z), Vector3(x1 - x0, wh, 0.2), _m.paint)
	# the back wall round its window
	var bx := x0 - 0.1
	var za := z0 - 0.2
	var zb := z1 + 0.2
	var wy0 := WIN.position.y
	var wy1 := WIN.end.y
	var wz0 := WIN.position.x
	var wz1 := WIN.end.x
	Geo.box(self, Vector3(bx, (wy0 - 0.05) * 0.5, cz), Vector3(0.2, wy0 + 0.05, zb - za), _m.paint)
	Geo.box(self, Vector3(bx, (wy1 + HT + 0.05) * 0.5, cz), Vector3(0.2, HT + 0.05 - wy1, zb - za), _m.paint)
	Geo.box(self, Vector3(bx, (wy0 + wy1) * 0.5, (za + wz0) * 0.5), Vector3(0.2, wy1 - wy0, wz0 - za), _m.paint)
	Geo.box(self, Vector3(bx, (wy0 + wy1) * 0.5, (wz1 + zb) * 0.5), Vector3(0.2, wy1 - wy0, zb - wz1), _m.paint)
	# the corridor's wall lined on this side, round the door with room for its leaf
	var dl := DOOR_Z - 0.56
	var dr := DOOR_Z + 0.56
	var lx := x1 - 0.02
	for seg: Array in [[z0, dl], [dr, z1]]:
		var a: float = seg[0]
		var b: float = seg[1]
		Geo.box(self, Vector3(lx, HT * 0.5, (a + b) * 0.5), Vector3(0.04, HT, b - a), _m.paint)
	Geo.box(self, Vector3(lx, (2.2 + HT) * 0.5, DOOR_Z), Vector3(0.04, HT - 2.2, dr - dl), _m.paint)
	var casing := Mats.std(Color(0.55, 0.56, 0.56), 0.4, 0.6)
	for z: float in [dl + 0.02, dr - 0.02]:
		Geo.box(self, Vector3(x1 - 0.045, 1.1, z), Vector3(0.012, 2.2, 0.04), casing, false)
	Geo.box(self, Vector3(x1 - 0.045, 2.2, DOOR_Z), Vector3(0.012, 0.04, dr - dl), casing, false)
	# a skirting of the floor's tile, 7 cm, its back a little into the walls
	var sk := 0.07
	var st := 0.012
	Geo.box(self, Vector3(x0 + 0.004, sk * 0.5, cz), Vector3(st, sk, z1 - z0 - 0.022), _m.floor, false)
	var sxa := x0 + 0.011
	var sxb := x1 - 0.04
	for z: float in [z0 + 0.004, z1 - 0.004]:
		Geo.box(self, Vector3((sxa + sxb) * 0.5, sk * 0.5, z), Vector3(sxb - sxa, sk, st), _m.floor, false)
	for seg: Array in [[z0 + 0.011, dl], [dr, z1 - 0.011]]:
		var a: float = seg[0]
		var b: float = seg[1]
		Geo.box(self, Vector3(x1 - 0.044, sk * 0.5, (a + b) * 0.5), Vector3(st, sk, b - a), _m.floor, false)
	# the grey pipe along the back wall, across the window's foot, on three clamps
	var py := 2.06
	var px := x0 + 0.055
	PowerRoom._tube_in(self, Vector3(px, py, z0), Vector3(px, py, z1), 0.026, _m.pipe)
	for z: float in [-13.75, -12.25, -11.0, -10.45]:
		Geo.box(self, Vector3(x0 + 0.025, py, z), Vector3(0.05, 0.02, 0.03), _m.pipe, false)
		Geo.box(self, Vector3(px, py, z), Vector3(0.064, 0.064, 0.022), _m.pipe, false)


# --------------------------------------------------------------------------------------------
## The window high in the back wall: a dark steel frame and a mullion round frosted glass (night outside: only a faint
## cold glow, it lights nothing), and on the room side a welded wire grille in a flat steel frame.
func _window() -> void:
	var x0 := ROOM.position.x
	var wz := (WIN.position.x + WIN.end.x) * 0.5
	var wy := (WIN.position.y + WIN.end.y) * 0.5
	var w := WIN.size.x
	var h := WIN.size.y
	var frame := Mats.std(Color(0.2, 0.19, 0.17), 0.5, 0.3)
	var glass := Mats.std(Color(0.52, 0.57, 0.62), 0.22)
	glass.emission_enabled = true
	glass.emission = Color(0.3, 0.36, 0.44)
	glass.emission_energy_multiplier = 0.35
	Geo.box(self, Vector3(x0 - 0.13, wy, wz), Vector3(0.01, h - 0.002, w - 0.002), glass, false)
	for s: float in [-1.0, 1.0]:
		Geo.box(self, Vector3(x0 - 0.115, wy + s * (h * 0.5 - 0.021), wz), Vector3(0.05, 0.04, w - 0.002), frame, false)
		Geo.box(self, Vector3(x0 - 0.115, wy, wz + s * (w * 0.5 - 0.02)), Vector3(0.05, h - 0.082, 0.04), frame, false)
	Geo.box(self, Vector3(x0 - 0.115, wy, wz), Vector3(0.045, h - 0.082, 0.035), frame, false)
	# the grille: a quad of wire mesh in the reveal near the room face, a flat bar frame round it
	var mesh_m := Mats.shader_mat("res://shaders/wire_mesh.gdshader", {"color": Color(0.58, 0.58, 0.55), "pitch": 0.055, "wire": 0.0035})
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(w - 0.03, h - 0.03)
	q.mesh = qm
	q.material_override = mesh_m
	add_child(q)
	q.position = Vector3(x0 - 0.03, wy, wz)
	q.rotation.y = PI / 2
	var bar := Mats.std(Color(0.48, 0.48, 0.46), 0.45, 0.5)
	for s: float in [-1.0, 1.0]:
		Geo.box(self, Vector3(x0 - 0.03, wy + s * (h * 0.5 - 0.0075), wz), Vector3(0.008, 0.015, w - 0.001), bar, false)
		Geo.box(self, Vector3(x0 - 0.03, wy, wz + s * (w * 0.5 - 0.0075)), Vector3(0.008, h - 0.031, 0.015), bar, false)
	# a sill tile under it
	Geo.box(self, Vector3(x0 - 0.06, WIN.position.y + 0.005, wz), Vector3(0.12, 0.012, w), _m.floor, false)


# --------------------------------------------------------------------------------------------
## The tall steel cabinet at the back left in speckled grey enamel: a single door in a dark reveal, a cylinder lock, a
## torn white sticker; a white tray and a black case on its top.
func _cabinet() -> void:
	var c := Node3D.new()
	add_child(c)
	var d := 0.5
	var w := 0.7
	var h := 1.95
	c.position = Vector3(ROOM.position.x + d * 0.5 + 0.004, 0.0, ROOM.end.y - w * 0.5 - 0.03)
	Geo.box(c, Vector3(-0.01, 0.03, 0), Vector3(d - 0.03, 0.06, w - 0.03), _m.black, false)
	Geo.box(c, Vector3(0, 0.06 + (h - 0.06) * 0.5, 0), Vector3(d, h - 0.06, w), _m.speckle, false)
	var fx := d * 0.5
	var dh := h - 0.06 - 0.07
	var dw := w - 0.05
	var dy := 0.06 + 0.035 + dh * 0.5
	Geo.box(c, Vector3(fx + 0.003, dy, 0), Vector3(0.006, dh, dw), _m.speckle, false)
	for s: float in [-1.0, 1.0]:
		Geo.box(c, Vector3(fx + 0.0015, dy + s * (dh * 0.5 + 0.004), 0), Vector3(0.003, 0.006, dw + 0.014), _m.dark, false)
		Geo.box(c, Vector3(fx + 0.0015, dy, s * (dw * 0.5 + 0.004)), Vector3(0.003, dh + 0.002, 0.006), _m.dark, false)
	var lock := Geo.cyl(c, Vector3(fx + 0.012, 1.12, -dw * 0.5 + 0.045), 0.011, 0.014, _m.steel)
	lock.rotation.z = PI / 2
	Geo.box(c, Vector3(fx + 0.0195, 1.12, -dw * 0.5 + 0.045), Vector3(0.002, 0.012, 0.003), _m.dark, false)
	# the sticker, half torn off
	Geo.box(c, Vector3(fx + 0.0068, 1.71, 0.1), Vector3(0.0015, 0.05, 0.06), Mats.std(Color(0.86, 0.85, 0.8), 0.8), false)
	Geo.box(c, Vector3(fx + 0.0072, 1.70, 0.085), Vector3(0.0015, 0.03, 0.022), Mats.std(Color(0.6, 0.58, 0.54), 0.8), false)
	# on top: a white tray hanging over its front a little, a black case, a coil of white cable
	Geo.box(c, Vector3(0.02, h + 0.012, 0.02), Vector3(0.46, 0.024, 0.64), _m.white, false, 0.03)
	Geo.box(c, Vector3(0.03, h + 0.069, 0.12), Vector3(0.3, 0.09, 0.22), Mats.std(Color(0.08, 0.08, 0.085), 0.5), false, -0.08)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.075
	tm.outer_radius = 0.085
	tm.rings = 20
	tm.ring_segments = 5
	ring.mesh = tm
	ring.material_override = _m.white
	c.add_child(ring)
	ring.position = Vector3(0.05, h + 0.03, -0.18)
	ring.rotation.x = 0.12
	Geo.blocker(c, Vector3(0, h * 0.5, 0), Vector3(d, h, w))


# --------------------------------------------------------------------------------------------
## The black open hutch beside it on a white base cabinet: jugs on its lowest board, a paper roll and a white tub with
## gloves on the next, a carton with a blue bag on its top, a towel and a white bracket on the wall over it; left of the white
## cabinet the hutch's side runs down to the floor round a narrow dark bay.
func _hutch() -> void:
	var x0 := ROOM.position.x
	var d := 0.4
	var zr := HUTCH_Z.x
	var zl := HUTCH_Z.y
	var zc := (zr + zl) * 0.5
	var wz := zl - zr
	var xc := x0 + d * 0.5
	var t := 0.018
	var base_top := 0.9
	var top := 1.66
	# the white base cabinet under the hutch's right part, 2 cm proud of it
	var wzl := -11.19
	var wcz := (zr + wzl) * 0.5
	var wcw := wzl - zr
	var cd := d + 0.02
	Geo.box(self, Vector3(x0 + cd * 0.5 - 0.004, 0.035, wcz), Vector3(cd - 0.06, 0.07, wcw - 0.02), _m.dark, false)
	Geo.box(self, Vector3(x0 + cd * 0.5, 0.07 + (base_top - 0.07) * 0.5, wcz), Vector3(cd, base_top - 0.07, wcw), _m.white_cab, false)
	var fx := x0 + cd
	for s: float in [-1.0, 1.0]:
		Geo.box(self, Vector3(fx + 0.0015, 0.07 + (base_top - 0.07) * 0.5, wcz + s * (wcw * 0.5 - 0.012)), Vector3(0.003, base_top - 0.11, 0.004), Mats.std(Color(0.55, 0.55, 0.53), 0.5), false)
	Geo.box(self, Vector3(fx + 0.0015, base_top - 0.022, wcz), Vector3(0.003, 0.004, wcw - 0.02), Mats.std(Color(0.55, 0.55, 0.53), 0.5), false)
	Geo.box(self, Vector3(fx + 0.012, base_top - 0.07, wcz + wcw * 0.5 - 0.13), Vector3(0.02, 0.014, 0.12), _m.black, false)    # its bar handle
	# the hutch: sides (the left one to the floor), boards, a back
	Geo.box(self, Vector3(xc, top * 0.5, zl - t * 0.5), Vector3(d, top, t), _m.black, false)
	Geo.box(self, Vector3(xc, (base_top + 0.002 + top) * 0.5, zr + t * 0.5), Vector3(d, top - base_top - 0.002, t), _m.black, false)
	Geo.box(self, Vector3(x0 + 0.004, (top + 0.002) * 0.5, zc), Vector3(0.006, top - 0.002, wz - 2.0 * t), _m.black, false)
	for y: float in [base_top + 0.012, 1.29]:
		Geo.box(self, Vector3(xc, y, zc), Vector3(d - 0.008, 0.02, wz - 2.0 * t), _m.black, false)
	Geo.box(self, Vector3(xc, top - 0.0125, zc), Vector3(d, 0.025, wz - 2.0 * t), _m.black, false)
	Geo.box(self, Vector3(x0 + d + 0.001, top - 0.0125, zc), Vector3(0.002, 0.025, wz - 2.0 * t), Mats.std(Color(0.6, 0.6, 0.58), 0.4), false)   # its pale edge band
	# the narrow bay left of the white cabinet: a board low down, a grey jug and a bottle, a tub on the floor
	var bay := (zl - t + wzl) * 0.5
	Geo.box(self, Vector3(xc, 0.45, bay), Vector3(d - 0.008, 0.02, zl - t - wzl), _m.black, false)
	Geo.box(self, Vector3(xc, 0.03, bay), Vector3(d - 0.008, 0.06, zl - t - wzl), _m.black, false)
	_jug(self, Vector3(x0 + 0.2, 0.46, bay), Mats.std(Color(0.42, 0.43, 0.44), 0.5), _m.dark, 0.11)
	_bucket(self, Vector3(x0 + 0.19, 0.06, bay), 0.075, 0.2, Mats.std(Color(0.3, 0.3, 0.3), 0.55))
	# the lowest board: two small yellow bottles at the back left, a 5 l yellow jug, a clear jug half full of blue
	var y0 := base_top + 0.022
	for k in 2:
		_bottle(Vector3(x0 + 0.22, y0, zl - 0.07 - k * 0.075), _m.yellow, Mats.std(Color(0.95, 0.85, 0.2), 0.4))
	_jug(self, Vector3(x0 + 0.21, y0, -11.47), _m.yellow, _m.yellow, 0.15)
	_jug(self, Vector3(x0 + 0.21, y0, -11.69), _m.clear_white, Mats.std(Color(0.1, 0.3, 0.8), 0.4), 0.14)
	Geo.box(self, Vector3(x0 + 0.21, y0 + 0.077, -11.69), Vector3(0.112, 0.15, 0.168), Mats.std(Color(0.14, 0.24, 0.42), 0.15), false)   # the liquid in it
	# the next: a centre-feed paper roll, a white tub banded green with a grey cloth and white gloves over it
	var y1 := 1.30
	Geo.cyl(self, Vector3(x0 + 0.2, y1 + 0.11, -11.16), 0.1, 0.22, _m.white, false, 20)
	Geo.cyl(self, Vector3(x0 + 0.2, y1 + 0.221, -11.16), 0.025, 0.003, _m.dark, false, 12)
	var tub := Vector3(x0 + 0.2, y1, -11.47)
	Geo.cyl(self, tub + Vector3(0, 0.09, 0), 0.11, 0.18, _m.white, false, 20)
	for gy: float in [0.035, 0.1]:
		Geo.cyl(self, tub + Vector3(0, gy, 0), 0.1108, 0.028, Mats.std(Color(0.2, 0.55, 0.2), 0.5), false, 20)
	Geo.box(self, tub + Vector3(0.105, 0.1, 0.02), Vector3(0.006, 0.16, 0.025), Mats.std(Color(0.15, 0.5, 0.75), 0.5), false)
	Geo.cyl(self, tub + Vector3(0, 0.19, 0), 0.115, 0.02, _m.white, false, 20)
	_lump(self, tub + Vector3(-0.02, 0.2, 0.0), Vector3(0.22, 0.05, 0.2), Mats.std(Color(0.42, 0.42, 0.4), 0.95), 2.0)
	_lump(self, Vector3(x0 + 0.26, y1, -11.66), Vector3(0.13, 0.06, 0.1), _m.white, 5.0)
	_lump(self, Vector3(x0 + 0.3, y1 + 0.03, -11.72), Vector3(0.1, 0.05, 0.08), _m.white, 7.0)
	# its top: a carton with a printed oval, a crumpled blue bag on it, white strings hanging; a towel
	var cz := -11.3
	OfficeKit.carton(self, Vector3(x0 + 0.19, top, cz), Vector3(0.36, 0.3, 0.48))
	var lx := x0 + 0.37
	var oval := Geo.cyl(self, Vector3(lx + 0.0015, top + 0.15, cz + 0.08), 0.05, 0.002, _m.white, false, 24)
	oval.rotation.z = PI / 2
	oval.scale = Vector3(1, 1, 1.45)
	var oval2 := Geo.cyl(self, Vector3(lx + 0.003, top + 0.15, cz + 0.08), 0.044, 0.002, _m.navy, false, 24)
	oval2.rotation.z = PI / 2
	oval2.scale = Vector3(1, 1, 1.45)
	_lump(self, Vector3(x0 + 0.23, top + 0.3, cz), Vector3(0.3, 0.14, 0.5), _m.blue_bag, 3.0)
	for k in 3:
		var sx := lx + 0.004 + k * 0.004
		PowerRoom._tube_in(self, Vector3(sx, top + 0.33, cz - 0.12 - k * 0.04), Vector3(sx + 0.01, top + 0.02 + k * 0.05, cz - 0.15 - k * 0.05), 0.002, _m.white)
	Geo.box(self, Vector3(x0 + 0.27, top + 0.012, -11.7), Vector3(0.28, 0.024, 0.22), _m.cloth, false)
	Geo.box(self, Vector3(x0 + d + 0.014, top - 0.035, -11.7), Vector3(0.008, 0.094, 0.22), _m.cloth, false)
	# the white bracket on the wall over it
	var by := top + 0.2
	PowerRoom._tube_in(self, Vector3(x0, by, -11.62), Vector3(x0 + 0.22, by, -11.62), 0.008, _m.white)
	PowerRoom._tube_in(self, Vector3(x0 + 0.22, by, -11.62), Vector3(x0 + 0.29, by - 0.05, -11.76), 0.008, _m.white)
	Geo.blocker(self, Vector3(x0 + cd * 0.5, top * 0.5, zc), Vector3(cd, top, wz))


# --------------------------------------------------------------------------------------------
## The tall black shelving down the right wall, three bays: cartons and boxes up top, a tyre on its edge, black ring
## binders with white labels under a clear bag hanging off the shelf above, an open carton with a steel tub, a clear
## box, white cartons, and a blue bin standing at its foot; a tan card taped on its near end.
func _shelving() -> void:
	var zb := ROOM.position.y + 0.003
	var d := 0.46
	var zf := zb + d
	var zc := zb + d * 0.5
	var top := 2.25
	for x: float in SHELF_X:
		Geo.box(self, Vector3(x, top * 0.5, zc), Vector3(0.018, top, d), _m.black, false)
	var bays: Array[Vector2] = []
	for i in 3:
		bays.append(Vector2(SHELF_X[i] + 0.009, SHELF_X[i + 1] - 0.009))
	for b: Vector2 in bays:
		for y: float in SHELF_LEVELS:
			Geo.box(self, Vector3((b.x + b.y) * 0.5, y + (0.0125 if y > 2.0 else 0.0), zc), Vector3(b.y - b.x, 0.022 if y < 2.0 else 0.025, d - 0.004), _m.black, false)
		Geo.box(self, Vector3((b.x + b.y) * 0.5, 0.025, zf - 0.012), Vector3(b.y - b.x, 0.05, 0.02), _m.black, false)    # the toe board
	Geo.box(self, Vector3((SHELF_X[0] + SHELF_X[3]) * 0.5, top * 0.5, zb + 0.007), Vector3(SHELF_X[3] - SHELF_X[0] - 0.018, top, 0.006), _m.black, false)
	var lv := func(i: int) -> float: return float(SHELF_LEVELS[i]) + (0.025 if i == 4 else 0.011)
	var a := (bays[0].x + bays[0].y) * 0.5
	var b2 := (bays[1].x + bays[1].y) * 0.5
	var c := (bays[2].x + bays[2].y) * 0.5
	# bay A (by the back wall)
	OfficeKit.carton(self, Vector3(a + 0.05, lv.call(4), zc), Vector3(0.42, 0.26, 0.36))
	Geo.box(self, Vector3(a - 0.15, lv.call(3) + 0.12, zc + 0.03), Vector3(0.28, 0.24, 0.32), _m.tan, false, 0.04)
	Geo.box(self, Vector3(a + 0.17, lv.call(3) + 0.15, zc), Vector3(0.26, 0.3, 0.38), _m.card_white, false)
	var tyre := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.07
	tm.outer_radius = 0.15
	tm.rings = 28
	tm.ring_segments = 12
	tyre.mesh = tm
	tyre.material_override = Mats.std(Color(0.06, 0.06, 0.065), 0.75)
	add_child(tyre)
	tyre.position = Vector3(a - 0.13, lv.call(2) + 0.04, zf - 0.13)
	tyre.scale = Vector3(1, 0.7, 1)
	for k in 3:
		Geo.box(self, Vector3(a + 0.18, lv.call(2) + 0.02 + k * 0.042, zc), Vector3(0.26, 0.04, 0.28), [_m.black, _m.dark, _m.black][k], false, 0.05 * k)
	Geo.box(self, Vector3(a + 0.18, lv.call(2) + 0.021, zc + 0.141), Vector3(0.1, 0.02, 0.002), _m.white, false)
	Geo.box(self, Vector3(a - 0.12, lv.call(1) + 0.125, zc), Vector3(0.32, 0.25, 0.36), Mats.std(Color(0.14, 0.14, 0.15), 0.6), false)
	Geo.cyl(self, Vector3(a + 0.17, lv.call(1) + 0.09, zc), 0.12, 0.18, _m.white_cab, false, 20)
	OfficeKit.carton(self, Vector3(a - 0.1, lv.call(0), zc), Vector3(0.36, 0.28, 0.4))
	Geo.box(self, Vector3(a - 0.1, lv.call(0) + 0.28 + 0.11, zc + 0.01), Vector3(0.32, 0.22, 0.36), _m.card_white, false, 0.06)
	Geo.box(self, Vector3(a + 0.21, lv.call(0) + 0.16, zc), Vector3(0.24, 0.32, 0.36), _m.card_white, false)
	# bay B: a clear bag over the top hanging down the front, cartons, the binders, an open carton with a tub, the bin
	_lump(self, Vector3(b2, lv.call(4), zc), Vector3(0.5, 0.2, 0.4), _m.clear_white, 11.0)
	var sheet := _lump(self, Vector3(b2 + 0.1, 1.6, zf - 0.02), Vector3(0.34, 0.66, 0.1), _m.clear_white, 41.0)
	sheet.rotation = Vector3(-0.12, 0.0, 0.06)
	OfficeKit.carton(self, Vector3(b2 - 0.12, lv.call(3), zc), Vector3(0.35, 0.28, 0.38))
	Geo.box(self, Vector3(b2 + 0.19, lv.call(3) + 0.13, zc), Vector3(0.24, 0.26, 0.36), _m.card_white, false)
	var binder_m := Mats.std(Color(0.06, 0.06, 0.066), 0.5)
	var label_m := Mats.std(Color(0.9, 0.9, 0.86), 0.7)
	for k in 8:
		var bx := bays[1].x + 0.06 + k * 0.058
		var lean := 0.0 if k < 6 else 0.07 * (k - 5)
		var bnd := Geo.box(self, Vector3(bx + lean * 0.15, lv.call(2) + 0.155, zc + 0.05), Vector3(0.05, 0.31, 0.28), binder_m, false)
		bnd.rotation.z = -lean
		Geo.box(bnd, Vector3(0, 0.055, 0.1405), Vector3(0.036, 0.13, 0.002), label_m, false)
		for r in 3:
			Geo.box(bnd, Vector3(0, 0.06 + 0.03 - r * 0.03, 0.1415), Vector3(0.022, 0.003, 0.001), _m.dark, false)
		var hole := Geo.cyl(bnd, Vector3(0, -0.09, 0.1408), 0.011, 0.002, _m.dark, false, 12)
		hole.rotation.x = PI / 2
	var oc := Vector3(b2 - 0.08, lv.call(1), zc)
	Geo.box(self, oc + Vector3(0, 0.15, 0), Vector3(0.36, 0.3, 0.38), _m.card_white, false)
	Geo.box(self, oc + Vector3(0, 0.301, 0), Vector3(0.32, 0.002, 0.34), Mats.std(Color(0.3, 0.27, 0.22), 0.9), false)
	Geo.cyl(self, oc + Vector3(0.02, 0.34, 0), 0.13, 0.16, _m.steel, false, 24)
	Geo.cyl(self, oc + Vector3(0.02, 0.421, 0), 0.12, 0.002, _m.dark, false, 24)
	var hose := MeshInstance3D.new()
	var hm := TorusMesh.new()
	hm.inner_radius = 0.12
	hm.outer_radius = 0.135
	hm.rings = 24
	hm.ring_segments = 6
	hose.mesh = hm
	hose.material_override = _m.white
	add_child(hose)
	hose.position = oc + Vector3(0.02, 0.33, 0.06)
	hose.rotation = Vector3(0.5, 0.0, 0.2)
	Geo.box(self, Vector3(b2 + 0.03, lv.call(0) + 0.35, zc - 0.02), Vector3(0.32, 0.7, 0.36), _m.navy, false)
	Geo.box(self, Vector3(b2 + 0.03, lv.call(0) + 0.69, zc - 0.02), Vector3(0.335, 0.03, 0.375), _m.navy, false)
	for s: float in [-1.0, 1.0]:
		Geo.box(self, Vector3(b2 + 0.03 + s * 0.1615, lv.call(0) + 0.6, zc - 0.02), Vector3(0.002, 0.04, 0.12), _m.dark, false)
	# bay C (by the door): white boxes, flat cartons, a clear box, cartons; the card on its end
	Geo.box(self, Vector3(c, lv.call(4) + 0.13, zc), Vector3(0.5, 0.26, 0.38), _m.card_white, false, 0.03)
	for k in 3:
		Geo.box(self, Vector3(c, lv.call(3) + 0.035 + k * 0.07, zc), Vector3(0.52 - k * 0.04, 0.07, 0.38), _m.card, false, 0.04 * k)
	OfficeKit.carton(self, Vector3(c - 0.12, lv.call(2), zc), Vector3(0.3, 0.28, 0.38))
	Geo.box(self, Vector3(c + 0.18, lv.call(2) + 0.1, zc), Vector3(0.24, 0.2, 0.36), _m.card_white, false)
	Geo.box(self, Vector3(c, lv.call(1) + 0.14, zc), Vector3(0.42, 0.28, 0.38), _m.clear_white, false)
	Geo.box(self, Vector3(c, lv.call(1) + 0.29, zc), Vector3(0.44, 0.02, 0.4), _m.clear_white, false)
	OfficeKit.carton(self, Vector3(c - 0.1, lv.call(0), zc), Vector3(0.4, 0.34, 0.4))
	OfficeKit.carton(self, Vector3(c + 0.215, lv.call(0), zc + 0.02), Vector3(0.22, 0.24, 0.32))
	Geo.box(self, Vector3(SHELF_X[3] + 0.0105, 1.6, zc + 0.06), Vector3(0.002, 0.26, 0.2), _m.tan, false)
	# paper labels on the white boxes' fronts, a bin bag and a bundle of papers stuffed in, a coil of rope
	_tag(Vector3(a + 0.17, lv.call(3) + 0.17, zc + 0.19), 0.11, 0.08)
	_tag(Vector3(a + 0.21, lv.call(0) + 0.2, zc + 0.18), 0.1, 0.07)
	_tag(Vector3(c + 0.18, lv.call(2) + 0.11, zc + 0.18), 0.09, 0.07)
	_tag(Vector3(b2 + 0.19, lv.call(3) + 0.15, zc + 0.18), 0.1, 0.075)
	_lump(self, Vector3(a - 0.12, lv.call(1) + 0.25, zc + 0.02), Vector3(0.26, 0.1, 0.24), _m.sack, 43.0)
	for k in 4:
		Geo.box(self, Vector3(c + 0.02, lv.call(2) + 0.285 + k * 0.012, zc + 0.03), Vector3(0.3, 0.01, 0.24), [_m.white, _m.card_white, _m.tan, _m.white][k], false, 0.06 * k - 0.08)
	var rope := MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.06
	rm.outer_radius = 0.11
	rm.rings = 24
	rm.ring_segments = 10
	rope.mesh = rm
	rope.material_override = Mats.std(Color(0.62, 0.55, 0.38), 0.95)
	add_child(rope)
	rope.position = Vector3(b2 + 0.2, lv.call(1) + 0.035, zc + 0.08)
	rope.scale = Vector3(1, 0.8, 1)
	Geo.blocker(self, Vector3((SHELF_X[0] + SHELF_X[3]) * 0.5, top * 0.5, zc), Vector3(SHELF_X[3] - SHELF_X[0] + 0.02, top, d))


# --------------------------------------------------------------------------------------------
## The old wood: a plank stood in the back corner, two long ones leaning on the shelving's top, an old frame leaning on
## it lower down, and the green kick scooter dropped between the frame's foot and the blue bin.
func _boards() -> void:
	var x0 := ROOM.position.x
	_board(self, Vector3(x0 + 0.12, 0.0, -11.96) + GREW, Vector3(x0 + 0.035, 2.45, -11.955) + GREW, 0.11, 0.035, Vector3(1, 0, 0), _m.wood, 1.0)
	_plank(Vector3(-39.98, 0.0, -11.83) + GREW, Vector3(-40.42, 2.26, -12.15) + GREW, 2.42, 0.075, 0.045, 2.0)
	_plank(Vector3(-39.87, 0.0, -11.9) + GREW, Vector3(-40.28, 2.26, -12.15) + GREW, 2.4, 0.08, 0.04, 3.0)
	# the frame: two stiles and three rails, a dark panel in its foot, leaning back on the shelving
	var f := Node3D.new()
	add_child(f)
	var up := Vector3(0.0, 1.28, -0.15).normalized()
	var ax := Vector3(1, 0, 0.12).normalized()
	up = (up - ax * ax.dot(up)).normalized()
	var nz := ax.cross(up).normalized()
	f.transform = Transform3D(Basis(ax, up, nz), Vector3(-39.74, 0.0, -11.97) + GREW)
	var fw := 0.44
	var fh := 1.29
	for s: float in [-1.0, 1.0]:
		_stick(f, Vector3(s * (fw * 0.5 - 0.0225), fh * 0.5, 0), fh, 0.045, 0.03, false, 4.0 + s)
	for r: Array in [[fh - 0.035, 0.07], [0.62, 0.06], [0.04, 0.08]]:
		_stick(f, Vector3(0, r[0], 0), fw - 0.09, r[1], 0.028, true, 7.0 + float(r[0]))
	var panel := _stick(f, Vector3(0, 0.33, -0.004), 0.54, fw - 0.1, 0.008, false, 9.0)
	panel.material_override = _m.ply
	# the scooter: deck, wheels, its stem leaning on the bin with the bar and green grips
	var fr := Vector3(-39.76, 0.105, -12.11) + GREW
	var rr := Vector3(-39.3, 0.045, -12.04) + GREW
	var dk := Node3D.new()
	add_child(dk)
	var along := (fr - rr).normalized()
	var side := Vector3.UP.cross(along).normalized()
	var dup := along.cross(side).normalized()
	dk.transform = Transform3D(Basis(side, dup, along), (fr + rr) * 0.5)
	var dl := fr.distance_to(rr)
	Geo.box(dk, Vector3.ZERO, Vector3(0.12, 0.024, dl), _m.green, false)
	Geo.box(dk, Vector3(0, 0.0125, -0.02), Vector3(0.09, 0.002, dl - 0.12), Mats.std(Color(0.12, 0.13, 0.12), 0.9), false)
	Geo.box(dk, Vector3(0, 0.03, -dl * 0.5 - 0.02), Vector3(0.06, 0.012, 0.09), _m.dark, false)    # the rear brake
	for e: Array in [[dl * 0.5 + 0.03, 0.055], [-dl * 0.5 - 0.01, 0.045]]:
		var wh := Geo.cyl(dk, Vector3(0, -0.02, e[0]), e[1], 0.03, _m.rubber, false, 16)
		wh.rotation.z = PI / 2
	var stem_top := Vector3(-39.8, 0.9, -12.12) + GREW
	PowerRoom._tube_in(self, fr + Vector3(0, 0.02, 0), stem_top, 0.014, Mats.std(Color(0.2, 0.25, 0.2), 0.4, 0.4))
	PowerRoom._tube_in(self, stem_top + Vector3(-0.17, 0, 0), stem_top + Vector3(0.17, 0, 0), 0.012, _m.green)
	for s: float in [-1.0, 1.0]:
		PowerRoom._tube_in(self, stem_top + Vector3(s * 0.17, 0, 0), stem_top + Vector3(s * 0.25, 0, 0.004), 0.017, _m.green)
	Geo.blocker(self, Vector3(-39.98, 1.0, -11.99) + GREW, Vector3(1.22, 2.0, 0.3))


# --------------------------------------------------------------------------------------------
## The cleaning trolley in the middle of the room (its long side to you): a grey moulded chassis on four casters — a
## tub on the right, a lower platform sloping off to the left under the sack —, posts carrying two trays and a handle
## on the right, the sack's hoop on the left with the black sack hung on it; its load; the handles stood in it.
func _trolley() -> void:
	var t := Node3D.new()
	add_child(t)
	t.position = TROLLEY
	# the tub (z -0.54 .. 0.06)
	Geo.box(t, Vector3(0, 0.13, -0.24), Vector3(0.5, 0.03, 0.6), _m.chassis, false)
	for s: float in [-1.0, 1.0]:
		Geo.box(t, Vector3(s * 0.235, 0.2, -0.24), Vector3(0.03, 0.17, 0.6), _m.chassis, false)
		Geo.box(t, Vector3(s * 0.2525, 0.215, -0.24), Vector3(0.005, 0.03, 0.56), _m.chassis_dark, false)     # a moulded rib
	Geo.box(t, Vector3(0, 0.2, -0.525), Vector3(0.44, 0.17, 0.03), _m.chassis, false)
	Geo.box(t, Vector3(0, 0.2, 0.045), Vector3(0.44, 0.17, 0.03), _m.chassis, false)
	Geo.box(t, Vector3(0.2535, 0.17, -0.28), Vector3(0.004, 0.045, 0.2), _m.chassis_dark, false)            # the maker's plate (no name)
	# the sack's platform (z 0.06 .. 0.54): lower, its sides sloping down to its end
	Geo.box(t, Vector3(0, 0.1, 0.3), Vector3(0.48, 0.03, 0.48), _m.chassis, false)
	for s: float in [-1.0, 1.0]:
		var sd := Geo.box(t, Vector3(s * 0.235, 0.17, 0.3), Vector3(0.03, 0.12, 0.5), _m.chassis, false)
		sd.rotation.x = 0.25
	Geo.box(t, Vector3(0, 0.13, 0.535), Vector3(0.44, 0.06, 0.03), _m.chassis, false)
	# casters
	for cpos: Vector2 in [Vector2(-0.19, -0.48), Vector2(0.19, -0.48), Vector2(-0.19, 0.48), Vector2(0.19, 0.48)]:
		Geo.box(t, Vector3(cpos.x, 0.085, cpos.y), Vector3(0.045, 0.04, 0.05), _m.chassis_dark, false)
		var wh := Geo.cyl(t, Vector3(cpos.x, 0.05, cpos.y + 0.01), 0.05, 0.03, _m.rubber, false, 18)
		wh.rotation.z = PI / 2
		var hub := Geo.cyl(t, Vector3(cpos.x, 0.05, cpos.y + 0.01), 0.022, 0.034, _m.chassis_dark, false, 12)
		hub.rotation.z = PI / 2
	# the frame: posts, trays, the handle, the sack's hoop
	var px := 0.205
	for s: float in [-1.0, 1.0]:
		PowerRoom._tube_in(t, Vector3(s * px, 0.27, 0.05), Vector3(s * px, 0.965, 0.05), 0.013, _m.tube)
		PowerRoom._tube_in(t, Vector3(s * px, 0.27, -0.46), Vector3(s * px, 1.0, -0.46), 0.013, _m.tube)
		PowerRoom._tube_in(t, Vector3(s * px, 1.0, -0.46), Vector3(s * px, 1.03, -0.52), 0.013, _m.tube)
		PowerRoom._tube_in(t, Vector3(s * px, 0.965, 0.05), Vector3(s * px, 0.965, 0.53), 0.012, _m.tube)
	PowerRoom._tube_in(t, Vector3(-px, 1.03, -0.52), Vector3(px, 1.03, -0.52), 0.014, _m.tube)
	PowerRoom._tube_in(t, Vector3(-px, 0.965, 0.53), Vector3(px, 0.965, 0.53), 0.012, _m.tube)
	PowerRoom._tube_in(t, Vector3(0.235, 0.6, -0.46), Vector3(0.235, 0.6, -0.56), 0.009, _m.tube)              # the tool clips
	PowerRoom._tube_in(t, Vector3(0.235, 0.6, -0.56), Vector3(0.235, 0.68, -0.56), 0.009, _m.tube)
	for ty: float in [0.87, 0.535]:
		Geo.box(t, Vector3(0, ty, -0.2), Vector3(0.38, 0.02, 0.5), _m.chassis, false)
		for s: float in [-1.0, 1.0]:
			Geo.box(t, Vector3(s * 0.18, ty + 0.035, -0.2), Vector3(0.02, 0.07, 0.5), _m.chassis, false)
			Geo.box(t, Vector3(0, ty + 0.035, -0.2 + s * 0.24), Vector3(0.34, 0.07, 0.02), _m.chassis, false)
	# the sack, its top turned down over the hoop
	_sack(t, Vector3(0, 0, 0.29), 0.195, 0.232, 0.958, 0.12, 1.0, 0.0, _m.sack)
	_sack(t, Vector3(0, 0, 0.29), 0.218, 0.252, 0.978, 0.86, 0.4, 0.4, _m.sack, false)
	# the top tray: a white caddy, spray bottles with red triggers, black gloves
	var y2 := 0.88
	Geo.box(t, Vector3(-0.07, y2 + 0.06, -0.03), Vector3(0.15, 0.12, 0.13), _m.white, false)
	Geo.box(t, Vector3(-0.07, y2 + 0.1205, -0.03), Vector3(0.13, 0.001, 0.11), _m.dark, false)
	_spray(t, Vector3(-0.08, y2 + 0.05, -0.01), _m.white, 0.4)
	_spray(t, Vector3(0.06, y2, -0.04), _m.white, -0.3)
	_spray(t, Vector3(0.05, y2, -0.13), Mats.std(Color(0.88, 0.85, 0.66), 0.35), 0.2)
	_spray(t, Vector3(0.08, y2, -0.22), _m.white, -0.6)
	_lump(t, Vector3(-0.06, y2, -0.3), Vector3(0.2, 0.06, 0.15), Mats.std(Color(0.05, 0.05, 0.055), 0.5), 13.0)
	# the middle tray: a box of wipes, a clear bag with a roll of sacks in it, a black bag, leaflets
	var y1 := 0.545
	Geo.box(t, Vector3(0.07, y1 + 0.04, -0.12), Vector3(0.13, 0.08, 0.22), _m.white, false)
	Geo.box(t, Vector3(0.07, y1 + 0.0805, -0.12), Vector3(0.1, 0.001, 0.2), Mats.std(Color(0.2, 0.35, 0.75), 0.5), false)
	Geo.box(t, Vector3(0.1355, y1 + 0.04, -0.15), Vector3(0.001, 0.04, 0.08), Mats.std(Color(0.2, 0.35, 0.75), 0.5), false)
	Geo.cyl(t, Vector3(-0.03, y1 + 0.07, -0.04), 0.055, 0.14, Mats.std(Color(0.8, 0.8, 0.78), 0.4), false, 16).rotation.x = PI / 2
	_lump(t, Vector3(-0.03, y1, -0.04), Vector3(0.22, 0.2, 0.18), _m.clear_white, 17.0)
	_lump(t, Vector3(-0.07, y1, -0.32), Vector3(0.18, 0.12, 0.15), Mats.std(Color(0.05, 0.05, 0.055), 0.45), 19.0)
	for k in 3:
		Geo.box(t, Vector3(0.08, y1 + 0.006 + k * 0.006, -0.31 - k * 0.01), Vector3(0.12, 0.004, 0.18), [_m.white, _m.red, _m.white][k], false, 0.2 + k * 0.1)
	# the tub: a grey bucket, a football, rags, a blue cloth, a string mop head
	var y0 := 0.145
	var bk := Node3D.new()
	t.add_child(bk)
	bk.position = Vector3(-0.03, y0, -0.1)
	bk.rotation.z = 0.06
	_bucket(bk, Vector3.ZERO, 0.12, 0.2, Mats.std(Color(0.6, 0.58, 0.53), 0.55))
	Geo.sphere(t, Vector3(0.06, y0 + 0.11, -0.31), 0.11, _m.ball).rotation = Vector3(0.7, 0.4, 1.1)
	_lump(t, Vector3(0.16, y0, -0.06), Vector3(0.13, 0.09, 0.12), _m.cloth, 23.0)
	var rag := Geo.box(t, Vector3(0.255, 0.22, -0.07), Vector3(0.008, 0.12, 0.1), _m.cloth, false)
	rag.rotation.x = 0.15
	_lump(t, Vector3(-0.12, y0, -0.44), Vector3(0.14, 0.05, 0.1), Mats.std(Color(0.15, 0.35, 0.75), 0.9), 29.0)
	_lump(t, Vector3(0.13, y0, -0.45), Vector3(0.16, 0.07, 0.14), Mats.std(Color(0.85, 0.84, 0.8), 1.0), 31.0)
	Geo.blocker(t, Vector3(0, 0.55, 0), Vector3(0.52, 1.1, 1.1))
	# the handles stood in it, leaning back (room space): a red mop handle on a grey shaft, a white broom handle with a
	# green tip in the sack, a yellow-gripped one and a blue one in the top tray
	_handle(TROLLEY + Vector3(-0.18, 0.15, -0.02), Vector3(-40.37, 1.86, -11.26), 0.012, _m.steel, _m.red, 0.32, _m.dark)
	_handle(TROLLEY + Vector3(0.12, 0.3, 0.2), TROLLEY + Vector3(-0.35, 1.5, 0.46), 0.012, _m.white, _m.white, 0.0, _m.green)
	_handle(TROLLEY + Vector3(0.02, 0.885, -0.2), Vector3(-40.33, 1.82, -11.17), 0.012, _m.steel, _m.yellow, 0.78, _m.yellow)
	_handle(TROLLEY + Vector3(0.0, 0.885, -0.28), Vector3(-40.33, 1.69, -11.6), 0.012, _m.dark, _m.blue, 0.42, _m.steel)


## A handle from `a` (its foot) to `b`: `lower` up to `split` of its length, `upper` from there, a short `cap` at the top.
func _handle(a: Vector3, b: Vector3, r: float, lower: Material, upper: Material, split: float, cap: Material) -> void:
	var m := a.lerp(b, split)
	if split > 0.0:
		PowerRoom._tube_in(self, a, m, r, lower)
	var top := b - (b - a).normalized() * 0.07
	PowerRoom._tube_in(self, m, top, r, upper)
	PowerRoom._tube_in(self, top, b, r * 1.25, cap)


# --------------------------------------------------------------------------------------------
## The blue mop bucket on the floor behind the trolley, its wringer basket on one side, the press lever up.
func _mop_bucket() -> void:
	var p := Vector3(-40.08, 0.0, -11.62)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.17
	cm.bottom_radius = 0.14
	cm.height = 0.3
	cm.radial_segments = 24
	mi.mesh = cm
	mi.material_override = _m.blue
	add_child(mi)
	mi.position = p + Vector3(0, 0.15, 0)
	Geo.cyl(self, p + Vector3(0, 0.3, 0), 0.175, 0.02, _m.blue, false, 24)
	Geo.cyl(self, p + Vector3(0, 0.29, 0), 0.15, 0.003, Mats.std(Color(0.2, 0.22, 0.2), 0.08, 0.2), false, 20)
	var wr := MeshInstance3D.new()
	var wm := CylinderMesh.new()
	wm.top_radius = 0.11
	wm.bottom_radius = 0.075
	wm.height = 0.14
	wm.radial_segments = 20
	wr.mesh = wm
	wr.material_override = _m.blue
	add_child(wr)
	wr.position = p + Vector3(0.04, 0.37, 0.05)
	Geo.cyl(self, p + Vector3(0.04, 0.441, 0.05), 0.1, 0.003, Mats.std(Color(0.03, 0.08, 0.25), 0.4), false, 20)
	PowerRoom._tube_in(self, p + Vector3(0.12, 0.42, 0.1), p + Vector3(0.1, 0.62, 0.16), 0.012, _m.blue)
	PowerRoom._tube_in(self, p + Vector3(0.1, 0.62, 0.16), p + Vector3(0.0, 0.66, 0.17), 0.014, _m.blue)
	Geo.blocker(self, p + Vector3(0, 0.22, 0), Vector3(0.34, 0.44, 0.34))


# --------------------------------------------------------------------------------------------
## Two bare battens across the ceiling (their tubes lit) in a warm white, one over the photo's half and one over the
## sink's, their lights and a dim fill from the door's side; a small room's sound. (No reflection probe: one captured
## the sealed room black and blotched everything; the sink's steel is a less metallic brushed finish instead.)
func _lights() -> void:
	var cx := ROOM.get_center().x
	var cz := ROOM.get_center().y
	var tube := Mats.emissive(LAMP, 1.6, Color(0.9, 0.88, 0.82))
	for z: float in [-11.3, SINK_Z - 0.2]:
		OfficeKit.batten(self, Vector3(cx, HT, z), true, tube)
		var a := Geo.area_light(self, Vector3(cx, HT - 0.1, z), Vector2(1.14, 0.08), LAMP, 1.0, 5.0, true)   # (1.35 until the user: "내부 조명도 조금 어둡게")
		a.light_volumetric_fog_energy = 0.0
	var f := Geo.omni(self, Vector3(ROOM.end.x - 0.45, 1.6, cz), LAMP, 0.5, 4.2)      # from the door's side, so the fronts read
	f.light_specular = 0.0
	f.light_volumetric_fog_energy = 0.0
	Lift._reverb(self, Vector3(cx, HT * 0.5, cz), Vector3(ROOM.size.x, HT, ROOM.size.y), "RevTight", 0.3)


# --------------------------------------------------------------------------------------------
## The stainless utility sink in the bay the room grew by (after the user's photo): a deck with a big bowl and a small
## one, a deep apron with a rolled front edge, a splashback, square legs on feet, an undershelf with a lidded bucket, two
## grey baskets and a basket of bottles; the waste pipes and the supply under it; a gooseneck tap over the big bowl with
## its lever ([E]: _tap), soap and a sponge; a stainless sheet up the wall, a wire rack, two stainless shelves on brackets
## with folded towels, spray bottles, a jug and a box; a round floor drain in front. Brushed steel in the room's space
## (_sink_steel).
func _sink() -> void:
	var inv := (global_transform if is_inside_tree() else transform).affine_inverse()
	var top_m := _sink_steel(inv, 2, 11.3, 1.0, 0.3, 0.2)
	var side_m := _sink_steel(inv, 1, 12.7, 0.94, 0.34, 0.45)
	var shelf_m := _sink_steel(inv, 2, 13.1, 0.96, 0.32, 0.2)
	var bowl_m := _sink_steel(inv, 0, 14.9, 0.86, 0.26, 0.3)
	var chrome := Mats.std(Color(0.86, 0.87, 0.88), 0.18, 0.45)
	var k := Node3D.new()
	add_child(k)
	k.position = Vector3(ROOM.position.x, 0.0, SINK_Z)
	var h := SINK_H
	var hw := 0.6
	var d := 0.6
	var bd := 0.24
	var bx0 := 0.12
	var bx1 := 0.52
	var t := 0.03
	# the deck round its two bowls (z -0.53..0.12 and 0.18..0.53)
	Geo.box(k, Vector3(bx0 * 0.5, h - t * 0.5, 0), Vector3(bx0, t, hw * 2.0), top_m, false)
	Geo.box(k, Vector3((bx1 + d) * 0.5, h - t * 0.5, 0), Vector3(d - bx1, t, hw * 2.0), top_m, false)
	for zz: Vector2 in [Vector2(-hw, -0.53), Vector2(0.12, 0.18), Vector2(0.53, hw)]:
		Geo.box(k, Vector3((bx0 + bx1) * 0.5, h - t * 0.5, (zz.x + zz.y) * 0.5), Vector3(bx1 - bx0, t, zz.y - zz.x), top_m, false)
	Geo.box(k, Vector3(d + 0.004, h - 0.13, 0), Vector3(0.016, 0.26, hw * 2.0 + 0.016), side_m, false)        # the apron
	for s: float in [-1.0, 1.0]:
		Geo.box(k, Vector3(d * 0.5, h - 0.13, s * (hw + 0.004)), Vector3(d, 0.26, 0.008), side_m, false)
	var lip := Geo.cyl(k, Vector3(d + 0.006, h - 0.006, 0), 0.013, hw * 2.0 + 0.02, top_m, false, 12)        # its rolled edge
	lip.rotation.x = PI / 2
	Geo.box(k, Vector3(0.012, h + 0.07, 0), Vector3(0.024, 0.14, hw * 2.0), side_m, false)                   # the splashback
	Geo.box(k, Vector3(0.012, h + 0.142, 0), Vector3(0.03, 0.006, hw * 2.0 + 0.004), top_m, false)
	for b: Vector2 in [Vector2(-0.53, 0.12), Vector2(0.18, 0.53)]:
		var bz := (b.x + b.y) * 0.5
		var bw := b.y - b.x
		var bc := (bx0 + bx1) * 0.5
		Geo.box(k, Vector3(bc, h - bd, bz), Vector3(bx1 - bx0, 0.01, bw), bowl_m, false)
		for s: float in [-1.0, 1.0]:
			Geo.box(k, Vector3(bc + s * ((bx1 - bx0) * 0.5 - 0.004), h - (bd + t) * 0.5, bz), Vector3(0.008, bd - t, bw), bowl_m, false)
			Geo.box(k, Vector3(bc, h - (bd + t) * 0.5, bz + s * (bw * 0.5 - 0.004)), Vector3(bx1 - bx0 - 0.016, bd - t, 0.008), bowl_m, false)
		Geo.cyl(k, Vector3(bc, h - bd + 0.0055, bz), 0.035, 0.002, chrome, false, 20)
		Geo.cyl(k, Vector3(bc, h - bd + 0.0068, bz), 0.024, 0.002, _m.dark, false, 16)
	# legs on feet, the undershelf with its lip
	for lx: float in [0.05, d - 0.05]:
		for lz: float in [-hw + 0.05, hw - 0.05]:
			Geo.box(k, Vector3(lx, 0.025 + (h - 0.285) * 0.5, lz), Vector3(0.038, h - 0.285, 0.038), side_m, false)
			Geo.cyl(k, Vector3(lx, 0.0125, lz), 0.022, 0.025, chrome, false, 12)
	Geo.box(k, Vector3(d * 0.5, 0.17, 0), Vector3(d - 0.03, 0.02, hw * 2.0 - 0.04), shelf_m, false)
	Geo.box(k, Vector3(0.025, 0.2, 0), Vector3(0.01, 0.04, hw * 2.0 - 0.04), shelf_m, false)
	# under it: a white lidded bucket, two grey baskets stacked, a white basket of bottles
	Geo.cyl(k, Vector3(0.3, 0.18 + 0.135, -0.38), 0.115, 0.27, _m.white, false, 20)
	Geo.cyl(k, Vector3(0.3, 0.18 + 0.28, -0.38), 0.12, 0.02, _m.white, false, 20)
	var grey := Mats.std(Color(0.36, 0.37, 0.38), 0.6)
	_basket(k, Vector3(0.3, 0.18, -0.02), Vector3(0.36, 0.12, 0.3), grey)
	_basket(k, Vector3(0.31, 0.3, -0.03), Vector3(0.34, 0.11, 0.28), grey)
	_basket(k, Vector3(0.3, 0.18, 0.34), Vector3(0.34, 0.1, 0.36), _m.white)
	var caps := [Color(0.2, 0.45, 0.85), Color(0.95, 0.8, 0.15), Color(0.9, 0.9, 0.88), Color(0.85, 0.35, 0.6), Color(0.2, 0.65, 0.35)]
	for i in 5:
		var bp := Vector3(0.24 + (i % 2) * 0.11, 0.19, 0.22 + i * 0.055)
		Geo.cyl(k, bp + Vector3(0, 0.08, 0), 0.028, 0.16, Mats.std(Color(0.9, 0.9, 0.87, 0.85), 0.3), false, 12)
		Geo.cyl(k, bp + Vector3(0, 0.175, 0), 0.015, 0.03, Mats.std(caps[i], 0.4), false, 10)
	# the waste pipes and the supply
	var pvc := Mats.std(Color(0.56, 0.57, 0.56), 0.5)
	for bz: float in [-0.205, 0.355]:
		PowerRoom._tube_in(k, Vector3(0.32, h - bd, bz), Vector3(0.32, 0.55, bz), 0.02, pvc)
		PowerRoom._tube_in(k, Vector3(0.32, 0.55, bz), Vector3(0.22, 0.5, bz), 0.022, pvc)
		PowerRoom._tube_in(k, Vector3(0.22, 0.5, bz), Vector3(0.0, 0.52, bz), 0.02, pvc)
	for s: float in [-1.0, 1.0]:
		var sz := -0.205 + s * 0.05
		PowerRoom._tube_in(k, Vector3(0.0, 0.6, sz), Vector3(0.07, 0.6, sz), 0.008, chrome)
		Geo.box(k, Vector3(0.07, 0.6, sz), Vector3(0.03, 0.03, 0.03), chrome, false)
		PowerRoom._tube_in(k, Vector3(0.07, 0.6, sz), Vector3(0.06, h - t, -0.205), 0.005, chrome)
	# the tap: a gooseneck on the deck's back over the big bowl, a single lever on its column
	var fz := -0.205
	Geo.cyl(k, Vector3(0.06, h + 0.025, fz), 0.028, 0.05, chrome, false, 16)
	var neck: Array[Vector3] = [Vector3(0.06, h + 0.05, fz), Vector3(0.06, h + 0.33, fz), Vector3(0.075, h + 0.385, fz),
		Vector3(0.12, h + 0.42, fz), Vector3(0.185, h + 0.415, fz), Vector3(0.228, h + 0.375, fz), Vector3(0.245, h + 0.315, fz),
		Vector3(0.245, h + 0.275, fz)]
	for i in neck.size() - 1:
		PowerRoom._tube_in(k, neck[i], neck[i + 1], 0.013, chrome)
		Geo.sphere(k, neck[i + 1], 0.013, chrome)
	Geo.cyl(k, Vector3(0.245, h + 0.262, fz), 0.016, 0.028, chrome, false, 14)
	_lever = Node3D.new()
	k.add_child(_lever)
	_lever.position = Vector3(0.06, h + 0.12, fz)
	Geo.cyl(_lever, Vector3(0.0, 0.0, 0.0), 0.02, 0.04, chrome, false, 14)
	Geo.box(_lever, Vector3(0.055, 0.004, 0.0), Vector3(0.1, 0.012, 0.018), chrome, false)
	# the water (shown while it runs): the stream from the aerator, a splash where it lands, a film over the bowl's floor
	var stream_m := Mats.shader_mat("res://shaders/water_stream.gdshader", {})
	var top_y := h + 0.248
	var bot_y := h - bd + 0.006
	var st := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.0055
	sm.bottom_radius = 0.0085
	sm.height = top_y - bot_y
	sm.radial_segments = 12
	sm.rings = 6
	st.mesh = sm
	st.material_override = stream_m
	k.add_child(st)
	st.position = Vector3(0.245, (top_y + bot_y) * 0.5, fz)
	var splash := MeshInstance3D.new()
	var spm := CylinderMesh.new()
	spm.top_radius = 0.028
	spm.bottom_radius = 0.05
	spm.height = 0.012
	spm.radial_segments = 16
	splash.mesh = spm
	splash.material_override = stream_m
	k.add_child(splash)
	splash.position = Vector3(0.245, bot_y + 0.006, fz)
	var film_m := Mats.std(Color(0.62, 0.68, 0.7, 0.32), 0.03)
	film_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var film := Geo.box(k, Vector3((bx0 + bx1) * 0.5, h - bd + 0.0075, fz), Vector3(bx1 - bx0 - 0.02, 0.002, 0.63), film_m, false)
	_water = [st, splash, film]
	for n: Node3D in _water:
		n.visible = false
	_water_snd = Snd.make_loop("tap_water_loop", k, -12.0, 2.0, 12.0)
	_water_snd.position = Vector3(0.3, h - 0.1, fz)
	_tap_use = Interactable.create(k, Vector3(0.14, h + 0.21, fz), Vector3(0.28, 0.42, 0.16), "물 틀기", _tap)
	_tap_use.press_sound = ""
	# soap and a sponge on the deck by the small bowl
	Geo.cyl(k, Vector3(0.06, h + 0.075, 0.38), 0.03, 0.15, Mats.std(Color(0.06, 0.06, 0.065), 0.35), false, 14)
	Geo.cyl(k, Vector3(0.06, h + 0.165, 0.38), 0.009, 0.03, _m.dark, false, 8)
	Geo.box(k, Vector3(0.075, h + 0.185, 0.38), Vector3(0.035, 0.012, 0.014), _m.dark, false)
	Geo.box(k, Vector3(0.065, h + 0.012, 0.5), Vector3(0.09, 0.022, 0.06), Mats.std(Color(0.95, 0.8, 0.15), 0.9), false, 0.2)
	Geo.box(k, Vector3(0.065, h + 0.03, 0.5), Vector3(0.09, 0.012, 0.06), Mats.std(Color(0.15, 0.5, 0.25), 0.95), false, 0.2)
	# up the wall: the stainless sheet, a wire rack over the small bowl, two shelves on brackets with their load
	Geo.box(k, Vector3(0.004, (h + 0.145 + 1.39) * 0.5, 0), Vector3(0.006, 1.39 - h - 0.145, hw * 2.0), side_m, false)
	var rack_y := h + 0.28
	Geo.box(k, Vector3(0.065, rack_y, 0.32), Vector3(0.11, 0.004, 0.24), chrome, false)
	for kk in 7:
		Geo.box(k, Vector3(0.118, rack_y + 0.03, 0.21 + kk * 0.0367), Vector3(0.004, 0.06, 0.004), chrome, false)
	Geo.box(k, Vector3(0.118, rack_y + 0.06, 0.32), Vector3(0.004, 0.004, 0.24), chrome, false)
	Geo.box(k, Vector3(0.065, rack_y + 0.055, 0.27), Vector3(0.06, 0.1, 0.04), Mats.std(Color(0.85, 0.85, 0.82), 0.5), false)
	for sy: float in [1.42, 1.78]:
		Geo.box(k, Vector3(0.155, sy, 0), Vector3(0.3, 0.02, 1.1), shelf_m, false)
		Geo.box(k, Vector3(0.3, sy + 0.015, 0), Vector3(0.012, 0.05, 1.1), shelf_m, false)
		for bz: float in [-0.47, 0.47]:
			Geo.box(k, Vector3(0.012, sy - 0.11, bz), Vector3(0.012, 0.2, 0.03), shelf_m, false)
			PowerRoom._tube_in(k, Vector3(0.015, sy - 0.2, bz), Vector3(0.27, sy - 0.012, bz), 0.008, shelf_m)
	var towels := [Color(0.24, 0.25, 0.27), Color(0.27, 0.36, 0.55), Color(0.4, 0.55, 0.42), Color(0.72, 0.62, 0.46)]
	for ti in 4:
		for j in 3:
			Geo.box(k, Vector3(0.16 + (j % 2) * 0.006, 1.43 + 0.019 + j * 0.036, -0.42 + ti * 0.23), Vector3(0.2, 0.034, 0.17), Mats.std(towels[ti] * (0.95 + 0.05 * j), 1.0), false, 0.02 * (j - 1))
	_basket(k, Vector3(0.155, 1.43, 0.47), Vector3(0.24, 0.09, 0.12), _m.white)
	var liquids := [Color(0.35, 0.7, 0.85, 0.8), Color(0.45, 0.8, 0.45, 0.8), Color(0.35, 0.7, 0.85, 0.8), Color(0.7, 0.85, 0.95, 0.8)]
	for i in 4:
		var lm := Mats.std(liquids[i], 0.25)
		lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_spray(k, Vector3(0.15, 1.79, -0.46 + i * 0.1), lm, -0.2 + i * 0.12, _m.white)
	_jug(k, Vector3(0.175, 1.79, 0.06), _m.white, Mats.std(Color(0.2, 0.4, 0.8), 0.4), 0.1)
	_basket(k, Vector3(0.155, 1.79, 0.34), Vector3(0.22, 0.11, 0.26), _m.white)
	Geo.blocker(k, Vector3(d * 0.5, h * 0.5, 0), Vector3(d + 0.02, h, hw * 2.0))
	# the floor drain in front of it
	var dr := Vector3(ROOM.position.x + 1.05, 0.0, SINK_Z)
	Geo.cyl(self, dr + Vector3(0, 0.0055, 0), 0.075, 0.003, chrome, false, 24)
	for kk in 5:
		Geo.box(self, dr + Vector3(-0.04 + kk * 0.02, 0.0072, 0), Vector3(0.008, 0.001, 0.1 - absf(kk - 2) * 0.02), _m.dark, false)


## The sink's brushed stainless: Lift._steel (grain along `axis`, smudges, scratches, grime at the foot) but lighter and
## far less metallic — the sealed room has no reflection probe, and fully metallic steel with nothing to reflect reads
## as dark grey.
static func _sink_steel(inv: Transform3D, axis: int, seed_v: float, shade: float, rough: float, grime_v: float) -> ShaderMaterial:
	var m := Lift._steel(inv, axis, seed_v, shade, rough, grime_v)
	m.set_shader_parameter("metallic_v", 0.3)
	m.set_shader_parameter("base_color", Color(0.7, 0.72, 0.72) * shade)
	return m


## An open plastic basket at `p` (its foot): a floor and four walls with slots.
func _basket(parent: Node3D, p: Vector3, size: Vector3, m: Material) -> void:
	var tw := 0.006
	Geo.box(parent, p + Vector3(0, 0.004, 0), Vector3(size.x, 0.008, size.z), m, false)
	for s: float in [-1.0, 1.0]:
		Geo.box(parent, p + Vector3(s * (size.x - tw) * 0.5, size.y * 0.5, 0), Vector3(tw, size.y, size.z), m, false)
		Geo.box(parent, p + Vector3(0, size.y * 0.5, s * (size.z - tw) * 0.5), Vector3(size.x - 2.0 * tw, size.y, tw), m, false)
	var slot := Mats.std(Color(0.05, 0.05, 0.05), 0.8)
	for i in 4:
		var sz := -size.z * 0.3 + i * size.z * 0.2
		Geo.box(parent, p + Vector3(size.x * 0.5 + 0.0005, size.y * 0.55, sz), Vector3(0.001, size.y * 0.45, size.z * 0.1), slot, false)


## [E] on the tap: its lever up and the water running into the big bowl (its sound with it), or off again.
func _tap() -> void:
	water_on = not water_on
	_tap_use.prompt = "물 잠그기" if water_on else "물 틀기"
	var tw := _lever.create_tween()
	tw.tween_property(_lever, "rotation:z", 0.55 if water_on else 0.0, 0.25).set_trans(Tween.TRANS_SINE)
	Snd.play_at("tap_on" if water_on else "tap_off", _lever.global_position, -8.0, 1.0, 2.0, 12.0)
	if water_on:
		await get_tree().create_timer(0.15).timeout
		if not water_on:
			return
		for n: Node3D in _water:
			n.visible = true
		_water_snd.play()
	else:
		for n: Node3D in _water:
			n.visible = false
		_water_snd.stop()


# --------------------------------------------------------------------------------------------
## Its door (the corridor's steel door A02 on V's west wall, turned round by ServiceHall so it hangs on the left as in
## the photo): opens into the closet and stays as you leave it.
func _door(hall: ServiceHall) -> void:
	door = hall.doors_by["청소도구함실"]
	hall.side_doors.erase(door)
	for v: VisualInstance3D in (door.root as Node).find_children("*", "VisualInstance3D", true, false):
		v.layers |= Geo.VIS_SEALED
	door["open"] = false
	var use := door.use as Interactable
	use.prompt = "문 열기"
	use.callback = func(): ArchiveRoom.set_open(door, not door.open)
	# its name over the door on the corridor side, a plate like the records room's (user, 2026-12-11: "청소도구함실로 문앞에
	# 표시해줘"); door.root stands in the middle of V's west wall (hall space), the corridor on its +X side
	var wall: Vector3 = (door.root as Node3D).position
	var tag := Node3D.new()
	hall.add_child(tag)
	tag.position = Vector3(wall.x + ServiceHall.T * 0.5, 2.44, wall.z)   # on the wall's corridor face
	tag.rotation.y = PI / 2                       # its face (+Z) out into V (+X)
	var plate := Geo.box(tag, Vector3(0, 0, 0.008), Vector3(0.86, 0.17, 0.016), Mats.std(Color(0.13, 0.14, 0.15), 0.4, 0.3), false)
	Geo.box(tag, Vector3(0, 0, 0.002), Vector3(0.88, 0.19, 0.004), Mats.std(Color(0.55, 0.57, 0.57), 0.35, 0.6), false)
	Geo.fit(Geo.label(plate, "청소도구함실", Vector3(0, 0, 0.0085), 0.0, 96, Color(0.93, 0.93, 0.9), 0.0016, false, "sign"), 0.72, 0.12)


# --------------------------------------------------------------------------------------------
# small builders

## A board from `a` to `b` (its length on local y, so the wood's grain runs along it), `w` wide, `t` thick, its broad face
## turned toward `face`; `s` its grain's seed.
func _board(parent: Node3D, a: Vector3, b: Vector3, w: float, t: float, face: Vector3, mat: Material, s: float) -> MeshInstance3D:
	var y := (b - a).normalized()
	var z := (face - y * face.dot(y)).normalized()
	var x := y.cross(z)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, a.distance_to(b), t)
	mi.mesh = bm
	mi.material_override = mat
	parent.add_child(mi)
	mi.transform = Transform3D(Basis(x, y, z), (a + b) * 0.5)
	mi.set_instance_shader_parameter("seed", s)
	return mi


## A long plank stood on the floor at `foot`, leaning on `rest` (where it touches), `length` long, `w` x `t`, its broad
## face turned half toward the room's left and half toward the door, so it reads as a narrow stick seen from the door.
func _plank(foot: Vector3, rest: Vector3, length: float, w: float, t: float, s: float) -> void:
	var top := foot + (rest - foot).normalized() * length
	_board(self, foot, top, w, t, Vector3(1, 0, 1), _m.wood, s)


## A stick of the old frame at `p` in its parent's plane: `length` long, up (or across, `across`), `w` x `t`.
func _stick(parent: Node3D, p: Vector3, length: float, w: float, t: float, across: bool, s: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, length, t)
	mi.mesh = bm
	mi.material_override = _m.wood
	parent.add_child(mi)
	mi.position = p
	if across:
		mi.rotation.z = PI / 2
	mi.set_instance_shader_parameter("seed", s)
	return mi


## A paper label `w` x `h` stuck on a box's front at `p` (that face's plane, facing +Z), a few written lines on it.
func _tag(p: Vector3, w: float, h: float) -> void:
	var lab := Geo.box(self, p + Vector3(0, 0, 0.0008), Vector3(w, h, 0.0012), Mats.std(Color(0.93, 0.92, 0.87), 0.8), false)
	var ink := Mats.std(Color(0.12, 0.12, 0.16), 0.7)
	for k in 3:
		Geo.box(lab, Vector3(-w * 0.08 * k, h * 0.25 - k * h * 0.25, 0.0008), Vector3(w * (0.7 - 0.15 * k), h * 0.07, 0.0004), ink, false)


## A trigger spray bottle standing at `p`: body, shoulder, neck, a red trigger head turned `turn`.
func _spray(parent: Node3D, p: Vector3, body: Material, turn: float, head_m: Material = null) -> void:
	var hm: Material = head_m if head_m else _m.red
	Geo.cyl(parent, p + Vector3(0, 0.075, 0), 0.031, 0.15, body, false, 16)
	Geo.cyl(parent, p + Vector3(0, 0.158, 0), 0.021, 0.016, body, false, 12)
	Geo.cyl(parent, p + Vector3(0, 0.176, 0), 0.012, 0.02, _m.white, false, 10)
	var head := Node3D.new()
	parent.add_child(head)
	head.position = p + Vector3(0, 0.198, 0)
	head.rotation.y = turn
	Geo.box(head, Vector3(0.008, 0.0, 0), Vector3(0.055, 0.03, 0.026), hm, false)
	Geo.box(head, Vector3(0.03, -0.008, 0), Vector3(0.017, 0.017, 0.019), hm, false)
	Geo.box(head, Vector3(0.01, -0.03, 0), Vector3(0.01, 0.034, 0.012), hm, false)


## A small round bottle with a cap (the yellow ones).
func _bottle(p: Vector3, body: Material, cap: Material) -> void:
	Geo.cyl(self, p + Vector3(0, 0.08, 0), 0.034, 0.16, body, false, 14)
	Geo.cyl(self, p + Vector3(0, 0.175, 0), 0.018, 0.03, body, false, 10)
	Geo.cyl(self, p + Vector3(0, 0.2, 0), 0.016, 0.02, cap, false, 10)


## A jug standing at `p`: a box body `w` wide with a raised shoulder, a handle, a cap.
func _jug(parent: Node3D, p: Vector3, body: Material, cap: Material, w: float) -> void:
	var h := w * 1.85
	Geo.box(parent, p + Vector3(0, h * 0.5, 0), Vector3(w * 0.9, h, w * 1.3), body, false)
	Geo.box(parent, p + Vector3(0, h + 0.02, -w * 0.15), Vector3(w * 0.7, 0.04, w * 0.85), body, false)
	Geo.box(parent, p + Vector3(0, h + 0.035, w * 0.42), Vector3(w * 0.22, 0.07, w * 0.35), body, false)
	Geo.cyl(parent, p + Vector3(0, h + 0.055, -w * 0.32), w * 0.17, 0.03, cap, false, 12)


func _bucket(parent: Node3D, p: Vector3, r: float, h: float, m: Material) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r * 0.82
	cm.height = h
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = m
	parent.add_child(mi)
	mi.position = p + Vector3(0, h * 0.5, 0)
	Geo.cyl(parent, p + Vector3(0, h - 0.004, 0), r * 0.96, 0.004, Mats.std(Color(0.1, 0.1, 0.1), 0.6), false, 20)
	var handle := Geo.box(parent, p + Vector3(0, h + 0.06, 0), Vector3(r * 2.0, 0.006, 0.006), _m.steel, false)
	handle.rotation.x = 0.35


## A crumpled soft lump (a bag, gloves, a cloth) `size` across sitting at `pos` (its foot): a sphere pushed in and out
## by a few waves (`s` picks them), its underside flattened.
func _lump(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, s: float) -> MeshInstance3D:
	var rings := 9
	var segs := 16
	var grid := []
	for i in rings + 1:
		var phi := PI * i / rings
		var row := []
		for j in segs:
			var th := TAU * j / segs
			var k := 1.0 + 0.16 * sin(th * 3.0 + s) * sin(phi * 2.0 + s * 1.7) + 0.09 * sin(th * 7.0 + phi * 5.0 + s * 2.3) \
					+ 0.05 * sin(th * 13.0 - phi * 9.0 + s)
			var v := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th)) * k * 0.5
			if v.y < -0.2:
				v.y = -0.2 + (v.y + 0.2) * 0.15
			row.append(v)
		grid.append(row)
	var lo := 0.5
	for row: Array in grid:
		for v: Vector3 in row:
			lo = minf(lo, v.y)
	var hi := -lo
	for row: Array in grid:
		for v: Vector3 in row:
			hi = maxf(hi, v.y)
	var sc := Vector3(size.x, size.y / maxf(hi - lo, 0.01), size.z)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centre := Vector3(0, (0.0 - lo) * sc.y, 0)
	for i in rings:
		for j in segs:
			var j1 := (j + 1) % segs
			var q := [grid[i][j], grid[i + 1][j], grid[i][j1], grid[i + 1][j1]]
			for n in 4:
				q[n] = Vector3(q[n].x * sc.x, (q[n].y - lo) * sc.y, q[n].z * sc.z)
			_tri(st, q[0], q[1], q[2], centre)
			_tri(st, q[2], q[1], q[3], centre)
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = pos
	return mi


## The black sack on the trolley's hoop: a tube of plastic from the hoop's rim (`hx` x `hz` half-sizes round `c`, at
## `top`) down to `bottom`, sagging out by `sag` as it goes and creased (`phase` shifts the creases); closed at its foot
## unless not `closed` (the turned-down top is the same tube, short and a little wider).
func _sack(parent: Node3D, c: Vector3, hx: float, hz: float, top: float, bottom: float, sag: float, phase: float, mat: Material, closed := true) -> void:
	var rings := 12
	var segs := 32
	var grid := []
	for i in rings + 1:
		var t := float(i) / rings
		var y := lerpf(top, bottom, t)
		var s := 1.0 + sag * (0.16 * sin(t * PI * 0.85) + 0.1 * t)
		var row := []
		for j in segs:
			var a := TAU * j / segs
			var ca := cos(a)
			var sa := sin(a)
			var px := signf(ca) * pow(absf(ca), 0.5) * hx
			var pz := signf(sa) * pow(absf(sa), 0.5) * hz
			var dir := Vector2(px, pz).normalized()
			var cr := sag * (0.04 * sin(a * 5.0 + t * 2.3 + phase) * (0.25 + t) + 0.022 * sin(a * 11.0 - t * 6.0 + phase * 2.0) * t + 0.014 * sin(a * 19.0 + t * 13.0 + phase * 3.0) + 0.07 * t * t * maxf(0.0, ca)) + 0.006 * sin(a * 23.0 + t * 11.0 + phase * 3.0)
			row.append(c + Vector3(px * s + dir.x * cr, y, pz * s + dir.y * cr))
		grid.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings:
		var yc := lerpf(top, bottom, (i + 0.5) / rings)
		for j in segs:
			var j1 := (j + 1) % segs
			var axis := Vector3(c.x, yc, c.z)
			_tri(st, grid[i][j], grid[i + 1][j], grid[i][j1], axis)
			_tri(st, grid[i][j1], grid[i + 1][j], grid[i + 1][j1], axis)
	if closed:
		var foot := Vector3(c.x, bottom - 0.005, c.z)
		for j in segs:
			_tri(st, grid[rings][j], grid[rings][(j + 1) % segs], foot, Vector3(c.x, bottom + 0.3, c.z))
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)


## One triangle wound to face away from `inside` (Godot's front faces are clockwise seen from outside).
func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, inside: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.dot((a + b + c) / 3.0 - inside) > 0.0:
		var tmp := b
		b = c
		c = tmp
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
