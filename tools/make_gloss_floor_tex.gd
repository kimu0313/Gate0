extends SceneTree
## The relief of a glossy painted floor out of a photo of one (B1's floor, 2026-12-15, the user's picture):
##   godot --headless --path . --script res://tools/make_gloss_floor_tex.gd -- <photo> [preview.png]
##   godot --headless --path . --import          (then set the .import to VRAM compression + mipmaps, high quality)
## The photo's own light (a broad sheen) is divided out, what is left — the paint's wrinkles, pits and specks — is made
## to tile and written to assets/textures/level/floor_gloss_relief.png: R, G = the surface's normal (x, y in the
## picture's plane, 0.5 = flat), B = its small light and dark marks (0.5 = plain). The strip with the long scratch at the
## photo's top is left out (it would run across the hall every metre and a half). Drawn by shaders/gloss_floor.gdshader.

const OUT := "res://assets/textures/level/floor_gloss_relief.png"
const TOP := 0.17            # of the photo's height, left out at the top
const SIZE := Vector2i(1024, 704)
const BROAD := 26            # px (of SIZE): the light divided out is the picture blurred this wide
const SLOPE := 9.0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var f := Image.load_from_file(args[0])
	f.convert(Image.FORMAT_RGB8)
	print("photo %d x %d" % [f.get_width(), f.get_height()])
	var y0 := int(f.get_height() * TOP)
	f = f.get_region(Rect2i(2, y0, f.get_width() - 4, f.get_height() - y0 - 2))
	f.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_CUBIC)
	var w := SIZE.x
	var h := SIZE.y
	var l := PackedFloat32Array()
	l.resize(w * h)
	for y in h:
		for x in w:
			l[y * w + x] = f.get_pixel(x, y).srgb_to_linear().get_luminance() + 0.004
	var broad := _blur(_blur(l, w, h, BROAD, false), w, h, BROAD, false)
	for i in l.size():
		l[i] = clampf(log(l[i] / broad[i]), -1.2, 1.2)
	# the spread of the marks evened out (the photo's bright side shows its wrinkles more than its dark one)
	var sq := PackedFloat32Array()
	sq.resize(w * h)
	for i in l.size():
		sq[i] = l[i] * l[i]
	sq = _blur(sq, w, h, 90, false)
	for i in l.size():
		l[i] = l[i] / (sqrt(sq[i]) + 0.05)
	l = _seamless(l, w, h)
	var hgt := _blur(l, w, h, 1, true)
	var out := Image.create(w, h, false, Image.FORMAT_RGB8)
	for y in h:
		for x in w:
			var dx := hgt[y * w + (x + 1) % w] - hgt[y * w + (x + w - 1) % w]
			var dy := hgt[((y + 1) % h) * w + x] - hgt[((y + h - 1) % h) * w + x]
			var n := Vector3(-dx * SLOPE * 0.1, -dy * SLOPE * 0.1, 1.0).normalized()
			out.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, clampf(0.5 + l[y * w + x] * 0.14, 0.0, 1.0)))
	print("saved: ", error_string(out.save_png(ProjectSettings.globalize_path(OUT))))
	if args.size() > 1:
		out.save_png(args[1])
	quit()


## A box blur `r` px either way (twice = near enough a Gaussian), round the edges or held at them.
func _blur(a: PackedFloat32Array, w: int, h: int, r: int, wrap: bool) -> PackedFloat32Array:
	var t := PackedFloat32Array()
	t.resize(a.size())
	var o := PackedFloat32Array()
	o.resize(a.size())
	var n := float(2 * r + 1)
	for y in h:
		var s := 0.0
		for k in range(-r, r + 1):
			s += a[y * w + (posmod(k, w) if wrap else clampi(k, 0, w - 1))]
		for x in w:
			t[y * w + x] = s / n
			s += a[y * w + (posmod(x + r + 1, w) if wrap else mini(x + r + 1, w - 1))] - a[y * w + (posmod(x - r, w) if wrap else maxi(x - r, 0))]
	for x in w:
		var s := 0.0
		for k in range(-r, r + 1):
			s += t[(posmod(k, h) if wrap else clampi(k, 0, h - 1)) * w + x]
		for y in h:
			o[y * w + x] = s / n
			s += t[(posmod(y + r + 1, h) if wrap else mini(y + r + 1, h - 1)) * w + x] - t[(posmod(y - r, h) if wrap else maxi(y - r, 0)) * w + x]
	return o


## The picture as it is but near its border, where copies shifted half its size take over (they have no seam there); the
## contrast the blend takes away put back.
func _seamless(a: PackedFloat32Array, w: int, h: int) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	o.resize(a.size())
	for y in h:
		var by := smoothstep(0.02, 0.2, minf(y + 0.5, h - y - 0.5) / h)
		var cy := 1.0 - by
		for x in w:
			var bx := smoothstep(0.02, 0.16, minf(x + 0.5, w - x - 0.5) / w)
			var cx := 1.0 - bx
			var x2 := (x + w / 2) % w
			var y2 := (y + h / 2) % h
			var ws := [bx * by, cx * by, bx * cy, cx * cy]
			var vs := [a[y * w + x], a[y * w + x2], a[y2 * w + x], a[y2 * w + x2]]
			var s := 0.0
			var q := 0.0
			for k in 4:
				s += vs[k] * ws[k]
				q += ws[k] * ws[k]
			o[y * w + x] = s / sqrt(q)
	return o
