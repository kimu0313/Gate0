class_name Equipment
## Printed plates and stickers for equipment (the lift's escape box, the power room's switchgear): Equipment._plate.
## (The punch clock, the fax machine, the main power isolator and the distribution boards it once built went with the
## rooms they stood in, 2026-12-01.)

static var _mats := {}


static func _m(key: String) -> Material:
	if not _mats.has(key):
		var m: Material
		match key:
			"shell":         # off-white moulded ABS
				m = Mats.std(Color(0.86, 0.85, 0.81), 0.42)
			"shell_dark":
				m = Mats.std(Color(0.3, 0.31, 0.33), 0.5)
			"trim":
				m = Mats.std(Color(0.14, 0.15, 0.16), 0.45, 0.1)
			"lcd":
				m = Mats.emissive(Color(0.32, 0.42, 0.34), 0.35, Color(0.62, 0.7, 0.6))
			"powder":        # grey powder-coated steel
				m = Mats.std(Color(0.6, 0.62, 0.63), 0.55, 0.35)
			"powder_in":     # the board's inside: a shade darker, galvanised back
				m = Mats.std(Color(0.5, 0.52, 0.53), 0.6, 0.4)
			"deadfront":
				m = Mats.std(Color(0.7, 0.71, 0.72), 0.5, 0.3)
			"din":
				m = Mats.std(Color(0.08, 0.085, 0.09), 0.6)
			"plate_white":
				m = Mats.std(Color(0.94, 0.94, 0.92), 0.4)
			"sticker_yellow":
				m = Mats.std(Color(0.98, 0.8, 0.08), 0.5)
			"sticker_red":
				m = Mats.std(Color(0.78, 0.08, 0.07), 0.5)
			"isolator":      # heavy enclosure, blue-grey
				m = Mats.std(Color(0.34, 0.38, 0.42), 0.5, 0.45)
			"grip_red":
				m = Mats.std(Color(0.72, 0.06, 0.05), 0.45)
			"lock_red":
				m = Mats.std(Color(0.8, 0.12, 0.08), 0.35, 0.2)
			"rack":
				m = Mats.std(Color(0.68, 0.7, 0.71), 0.45, 0.5)
			"fax_body":
				m = Mats.std(Color(0.82, 0.82, 0.8), 0.45)
			"fax_top":
				m = Mats.std(Color(0.66, 0.67, 0.68), 0.45)
			_:
				m = Mats.get_mat(key)
		_mats[key] = m
	return _mats[key]


## Printed text on a plate `size` (w, h) centred at `pos`, kept inside it with Geo.label_margin.
static func _print(parent: Node3D, text: String, pos: Vector3, size: Vector2, color: Color, px := 0.0024, font := 28) -> Label3D:
	var l := Geo.label(parent, text, pos, 0.0, font, color, px, false, "print")
	var pad := Geo.label_margin(size.x, size.y)
	Geo.fit(l, size.x - 2.0 * pad - 0.004, size.y - 2.0 * pad)
	l.set_meta("no_fit", true)
	return l


## Plate with printed text: a box 3 cm deep (most of it inside what it is stuck to) so the label audit finds it.
static func _plate(parent: Node3D, text: String, centre: Vector3, size: Vector2, plate: String, ink: Color, font := 28) -> void:
	Geo.box(parent, centre + Vector3(0, 0, -0.013), Vector3(size.x, size.y, 0.03), _m(plate), false)
	_print(parent, text, centre + Vector3(0, 0, 0.0035), size, ink, 0.0024, font)

