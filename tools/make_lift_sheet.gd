extends SceneTree
## The lift's steel from the user's photo of a pair of brushed stainless lift doors (2026-12-13: "엘베 텍스처 이걸로 해줘
## 좋다"): the two leaves cut out below the header, the dark line between them left out, laid side by side (cross-faded
## over BLEND px where they meet) and the strip's end cross-faded into its start, so it wraps across without a seam and
## each mark on the doors shows once a repeat. Only across: the light lies brighter at the top and darker toward the
## floor and stays so — the lift's shader lays one copy up each wall from the floor (Lift.PHOTO_STEEL).
##   godot --headless --path . --script res://tools/make_lift_sheet.gd -- <photo> <out.png>
##   godot --headless --path . --import      (then set the .import to VRAM compression + mipmaps)

const BLEND := 48
const GAP := 16          # px left out either side of the leaves' meeting line
const LIP := 34          # px left out under the header band


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var f := Image.load_from_file(args[0])
	f.convert(Image.FORMAT_RGB8)
	var w := f.get_width()
	var h := f.get_height()
	# the leaves' meeting line: the darkest column near the middle
	var seam := w / 2
	var best := INF
	for x in range(int(w * 0.4), int(w * 0.6)):
		var s := 0.0
		for y in range(int(h * 0.2), int(h * 0.9), 8):
			s += f.get_pixel(x, y).get_luminance()
		if s < best:
			best = s
			seam = x
	# the header: the darker band across the top (rows until the first bright one)
	var top := 0
	for y in range(0, int(h * 0.15)):
		var s := 0.0
		for x in range(0, w, 8):
			s += f.get_pixel(x, y).get_luminance()
		top = y
		if s / (w / 8.0) > 0.55:
			break
	top += LIP
	var th := h - top
	var left := f.get_region(Rect2i(0, top, seam - GAP, th))
	var right := f.get_region(Rect2i(seam + GAP, top, w - seam - GAP, th))
	var lw := left.get_width()
	var rw := right.get_width()
	var sw := lw + rw - BLEND                          # the strip: left, then right, cross-faded where they meet
	var strip := Image.create(sw, th, false, Image.FORMAT_RGB8)
	for x in sw:
		for y in th:
			var c: Color
			if x < lw - BLEND:
				c = left.get_pixel(x, y)
			elif x < lw:
				var k := (x - (lw - BLEND) + 0.5) / BLEND
				c = left.get_pixel(x, y).lerp(right.get_pixel(x - (lw - BLEND), y), k)
			else:
				c = right.get_pixel(x - (lw - BLEND), y)
			strip.set_pixel(x, y, c)
	var tw := sw - BLEND                               # its end cross-faded into its start: it wraps
	var out := Image.create(tw, th, false, Image.FORMAT_RGB8)
	for x in tw:
		for y in th:
			var c := strip.get_pixel(x, y)
			if x < BLEND:
				c = strip.get_pixel(tw + x, y).lerp(c, (x + 0.5) / BLEND)
			out.set_pixel(x, y, c)
	out.save_png(args[1])
	var mean := 0.0
	var n := 0
	for y in range(0, th, 4):
		for x in range(0, tw, 4):
			mean += out.get_pixel(x, y).get_luminance()
			n += 1
	print("seam x %d, header to y %d -> %dx%d, mean %.3f" % [seam, top, tw, th, mean / n])
	quit()
