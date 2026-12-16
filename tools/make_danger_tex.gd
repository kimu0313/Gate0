extends SceneTree
## Makes B1's DANGER / CAUTION notice (the user's picture: a cracked yellow machine decal with a black rounded border,
## on a white painted wall) into a cut-out with alpha:
##   godot --headless --path . --script res://tools/make_danger_tex.gd -- <image.png> [preview.png]
##   godot --headless --path . --import
## Everything outside the black border goes: the wall is flooded in from the picture's edge up to the border, whose box
## (rounded corners, RADIUS) becomes the outline; the edge is softened and the hidden pixels take the border's black, so no white
## fringe shows when it is mipmapped. Cropped to the border. Writes assets/textures/level/poster_danger.png and prints
## its size (BaggageHall.POSTER_SIZE keeps the proportions).

const OUT := "res://assets/textures/level/poster_danger.png"
const DARK := 0.24              # the border is darker than this
const INK := Color(0.07, 0.07, 0.07)
const RADIUS := 17.0            # its corners (px)


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var src := Image.load_from_file(args[0])
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	# flood in from the picture's edge through everything that is not the border: what it reaches is the wall
	var bg := PackedByteArray()
	bg.resize(w * h)
	var stack: Array[int] = []
	for x in w:
		stack.append(x)
		stack.append((h - 1) * w + x)
	for y in h:
		stack.append(y * w)
		stack.append(y * w + w - 1)
	while not stack.is_empty():
		var i: int = stack.pop_back()
		if bg[i] == 1:
			continue
		var x := i % w
		var y := i / w
		if src.get_pixel(x, y).get_luminance() < DARK:
			continue
		bg[i] = 1
		if x > 0: stack.append(i - 1)
		if x < w - 1: stack.append(i + 1)
		if y > 0: stack.append(i - w)
		if y < h - 1: stack.append(i + w)
	# the sheet's box: rows / columns mostly not wall
	var x0 := w
	var x1 := 0
	var y0 := h
	var y1 := 0
	for y in h:
		var n := 0
		for x in w:
			n += 1 - bg[y * w + x]
		if n > w * 0.5:
			y0 = mini(y0, y)
			y1 = maxi(y1, y)
	for x in w:
		var n := 0
		for y in h:
			n += 1 - bg[y * w + x]
		if n > h * 0.5:
			x0 = mini(x0, x)
			x1 = maxi(x1, x)
	var inside := 0
	for y in range(y0 + 30, y1 - 30):
		for x in range(x0 + 30, x1 - 30):
			inside += bg[y * w + x]
	print("border x %d..%d y %d..%d of %d x %d; wall pixels leaked inside: %d" % [x0, x1, y0, y1, w, h, inside])
	var cw := x1 - x0 + 1
	var ch := y1 - y0 + 1
	var out := Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	for y in ch:
		for x in cw:
			# the sheet's outline: a rounded rectangle (scratches reach its edge, so the flood alone leaves nicks in it)
			var q := Vector2(absf(x + 0.5 - cw * 0.5), absf(y + 0.5 - ch * 0.5)) - Vector2(cw, ch) * 0.5 + Vector2.ONE * (RADIUS + 1.0)
			var d := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - RADIUS
			var a := clampf(0.5 - d, 0.0, 1.0)
			var c := src.get_pixel(x + x0, y + y0)
			if bg[(y + y0) * w + x + x0] == 1:
				c = INK
			elif a < 1.0:
				c = c.lerp(INK, 0.6)
			out.set_pixel(x, y, Color(c.r, c.g, c.b, a))
	out.save_png(OUT)
	print("wrote %s %d x %d (w/h %.4f)" % [OUT, cw, ch, float(cw) / ch])
	if args.size() > 1:
		var pv := Image.create(cw + 40, ch + 40, false, Image.FORMAT_RGBA8)
		pv.fill(Color(0.1, 0.75, 0.3))
		pv.blend_rect(out, Rect2i(0, 0, cw, ch), Vector2i(20, 20))
		pv.save_png(args[1])
	quit()
