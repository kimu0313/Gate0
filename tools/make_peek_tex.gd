extends SceneTree
## Makes the records room's peeking figure (the user's picture: a bald brown head with dark eye holes and two hands,
## cut off down a straight vertical edge on its right as if it peeks out from behind something; on white) into a
## cut-out with alpha:
##   godot --headless --path . --script res://tools/make_peek_tex.gd -- <image.png>
##   godot --headless --path . --import
## The white round it (flood-filled in from the border) goes transparent, its edge softened; the hidden pixels take
## the skin's brown so no white fringe shows when it is mipmapped. Cropped to what is drawn (plus a margin). Writes
## assets/textures/level/peek_face.png and prints the crop's size and where the straight edge runs in it (u, 0..1),
## for ArchiveRoom.PEEK_EDGE_U.

const OUT := "res://assets/textures/level/peek_face.png"
const SKIN := Color(0.42, 0.3, 0.2)
const MARGIN := 12


func _init() -> void:
	var src := Image.load_from_file(OS.get_cmdline_user_args()[0])
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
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
		var c := src.get_pixel(i % w, i / w)
		var lo := minf(c.r, minf(c.g, c.b))
		var hi := maxf(c.r, maxf(c.g, c.b))
		if c.a > 0.05 and (lo < 0.84 or hi - lo > 0.1):
			continue
		bg[i] = 1
		var x := i % w
		var y := i / w
		if x > 0: stack.append(i - 1)
		if x < w - 1: stack.append(i + 1)
		if y > 0: stack.append(i - w)
		if y < h - 1: stack.append(i + w)
	# what is drawn
	var x0 := w
	var x1 := 0
	var y0 := h
	var y1 := 0
	for y in h:
		for x in w:
			if bg[y * w + x] == 0:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
				y0 = mini(y0, y)
				y1 = maxi(y1, y)
	x0 = maxi(x0 - MARGIN, 0)
	y0 = maxi(y0 - MARGIN, 0)
	x1 = mini(x1 + MARGIN, w - 1)
	y1 = mini(y1 + MARGIN, h - 1)
	var cw := x1 - x0 + 1
	var ch := y1 - y0 + 1
	var out := Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	for y in ch:
		for x in cw:
			var sx := x0 + x
			var sy := y0 + y
			var i := sy * w + sx
			var c := src.get_pixel(sx, sy)
			if bg[i] == 1:
				out.set_pixel(x, y, Color(SKIN, 0.0))
				continue
			var edge := (sx > 0 and bg[i - 1] == 1) or (sx < w - 1 and bg[i + 1] == 1) or (sy > 0 and bg[i - w] == 1) or (sy < h - 1 and bg[i + w] == 1)
			var a := c.a
			if edge:
				a = minf(a, clampf((1.0 - c.get_luminance()) / 0.3, 0.3, 1.0))
			out.set_pixel(x, y, Color(c.r, c.g, c.b, a))
	out.save_png(OUT)
	# the straight edge: the head's right side, in the rows under the upper hand and over the chin (the middle of
	# what is drawn), as the median of each row's last drawn pixel
	var lasts: Array[int] = []
	for y in range(y0 + int(ch * 0.38), y0 + int(ch * 0.58)):
		var last := -1
		for x in range(x0, x1 + 1):
			if bg[y * w + x] == 0:
				last = x
		if last >= 0:
			lasts.append(last)
	lasts.sort()
	var edge_x: int = lasts[lasts.size() / 2] if not lasts.is_empty() else x1
	print("crop %d x %d (from x %d y %d); edge at u %.4f (x %d); drawn y %.4f..%.4f" % [cw, ch, x0, y0,
		float(edge_x - x0 + 1) / cw, edge_x, float(MARGIN) / ch, 1.0 - float(MARGIN) / ch])
	quit()
