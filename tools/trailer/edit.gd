extends SceneTree
## Cuts the two teasers from the shots scripts/debug/trailer.gd filmed (windowed, silent):
## `godot --path . --audio-driver Dummy --disable-vsync --resolution 480x270 --script res://tools/trailer/edit.gd -- a|b
## [--range f0,f1] [--stills f,f,f]` → trailers/_work/cut_<a|b>/00000.jpg … at 30 fps (stills: still_<a|b>_<f>.jpg).
## The sound is tools/trailer/sound.py, the film file tools/trailer/encode.py.

const WORK := "res://trailers/_work/"
const FPS := 30.0
const W := 1920.0
const H := 1080.0

class Painter:
	extends Control
	var paint := Callable()

	func _draw() -> void:
		if paint.is_valid():
			paint.call(self)

var clip_rect: TextureRect
var under: Painter              # drawn with the picture, through the look
var over: Painter               # drawn clean, over the look
var mat: ShaderMaterial
var out_vp: SubViewport
var film: Array[Dictionary] = []
var _tex := ImageTexture.new()
var _fonts := {}
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var which := args[0]
	_build()
	if which == "a":
		_cut_a()
	else:
		_cut_b()
	var last: Dictionary = film[-1]
	var total: int = int(last.at) + int(last.n)
	print("[edit] %s: %d frames = %.2f s" % [which, total, total / FPS])
	var frames: Array[int] = []
	var stills := args.has("--stills")
	if stills:
		for s in args[args.find("--stills") + 1].split(","):
			frames.append(int(s))
	else:
		var r := [0, total]
		if args.has("--range"):
			var p := args[args.find("--range") + 1].split(",")
			r = [int(p[0]), mini(int(p[1]), total)]
		for f in range(int(r[0]), int(r[1])):
			frames.append(f)
	var dir := ProjectSettings.globalize_path(WORK + "cut_" + which)
	DirAccess.make_dir_recursive_absolute(dir)
	var tasks: Array[int] = []
	await process_frame
	await process_frame
	for f in frames:
		_show(f)
		await RenderingServer.frame_post_draw
		var img := out_vp.get_texture().get_image()
		var file := "%s/%05d.jpg" % [dir, f] if not stills else ProjectSettings.globalize_path("%sstill_%s_%05d.jpg" % [WORK, which, f])
		tasks.append(WorkerThreadPool.add_task(func() -> void:
			img.convert(Image.FORMAT_RGB8)
			img.save_jpg(file, 0.95)))
	for id in tasks:
		WorkerThreadPool.wait_for_task_completion(id)
	print("[edit] done %d" % frames.size())
	quit()


func _build() -> void:
	out_vp = SubViewport.new()
	out_vp.size = Vector2i(int(W), int(H))
	out_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(out_vp)
	var comp := SubViewport.new()            # (inside the other: drawn first)
	comp.size = out_vp.size
	comp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	comp.msaa_2d = Viewport.MSAA_4X
	out_vp.add_child(comp)
	out_vp.msaa_2d = Viewport.MSAA_4X
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = Vector2(W, H)
	comp.add_child(black)
	clip_rect = TextureRect.new()
	clip_rect.size = Vector2(W, H)
	clip_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	clip_rect.texture = _tex
	comp.add_child(clip_rect)
	under = Painter.new()
	under.size = Vector2(W, H)
	comp.add_child(under)
	mat = ShaderMaterial.new()
	mat.shader = load("res://tools/trailer/look.gdshader")
	mat.set_shader_parameter("src", comp.get_texture())
	var look := ColorRect.new()
	look.size = Vector2(W, H)
	look.material = mat
	out_vp.add_child(look)
	over = Painter.new()
	over.size = Vector2(W, H)
	out_vp.add_child(over)


## Frame `f` of the film: the piece it falls in, its picture, its drawings and its look.
func _show(f: int) -> void:
	var p: Dictionary = film[0]
	for q in film:
		if f >= int(q.at):
			p = q
	var i: int = f - int(p.at)
	var k := float(i) / maxf(float(p.n) - 1.0, 1.0)
	_rng.seed = 1987 + f
	var clip: String = p.get("clip", "")
	clip_rect.visible = clip != ""
	if clip != "":
		var c: int = int(p.get("from", 0)) + int(float(i) * float(p.get("rate", 1.0)))
		if p.has("hold"):
			c = mini(c, int(p.hold))
		var img := Image.load_from_file(ProjectSettings.globalize_path("%s%s/%05d.jpg" % [WORK, clip, c]))
		if img == null:
			push_error("no picture %s %d" % [clip, c])
		else:
			_tex.set_image(img)
	clip_rect.modulate = Color.WHITE * float(p.get("dim", 1.0))
	under.paint = (p.under as Callable).bind(i / FPS, k) if p.has("under") else Callable()
	over.paint = (p.over as Callable).bind(i / FPS, k) if p.has("over") else Callable()
	under.queue_redraw()
	over.queue_redraw()
	var look := {"t": f / FPS, "vhs": 0.0, "brk": 0.0, "pixel": 0.0, "dither": 0.0, "crt": 0.0, "grain": 0.05, "vignette": 0.3,
		"sat": 1.0, "noise_full": 0.0, "tint": Color.WHITE, "lift": 0.0, "gain": 1.0}
	look.merge(p.get("look", {}), true)
	if p.has("live"):
		look.merge((p.live as Callable).call(i / FPS, k), true)
	for key: String in look:
		mat.set_shader_parameter(key, look[key])


func _add(n: int, what: Dictionary) -> void:
	what.n = n
	what.at = int(film[-1].at) + int(film[-1].n) if not film.is_empty() else 0
	film.append(what)


# --------------------------------------------------------------------------------------------
# lettering
func _font(face: String, weight := 400) -> Font:
	var key := "%s%d" % [face, weight]
	if not _fonts.has(key):
		var base: Font = load("res://assets/fonts/" + face)
		if face.contains("Variable"):
			var v := FontVariation.new()
			v.base_font = base
			v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
			_fonts[key] = v
		else:
			_fonts[key] = base
	return _fonts[key]


## Centred on `at`, letters `track` apart.
func _text(c: CanvasItem, s: String, at: Vector2, size: int, color: Color, font: Font, track := 0.0, left := false) -> void:
	var w := 0.0
	for ch in s:
		w += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + track
	w -= track
	var x := at.x if left else at.x - w * 0.5
	var y := at.y + (font.get_ascent(size) - font.get_descent(size)) * 0.5
	for ch in s:
		c.draw_string(font, Vector2(x, y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
		x += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + track


func _box(c: CanvasItem, r: Rect2, color: Color, radius: float, border := 0.0, border_color := Color.BLACK) -> void:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(int(radius))
	b.corner_detail = 16
	if border > 0.0:
		b.set_border_width_all(int(border))
		b.border_color = border_color
	c.draw_style_box(b, r)


func _oval(c: CanvasItem, at: Vector2, r: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 48:
		pts.append(at + Vector2(cos(TAU * i / 48.0) * r.x, sin(TAU * i / 48.0) * r.y))
	c.draw_colored_polygon(pts, color)


func _stroke(c: CanvasItem, pts: PackedVector2Array, color: Color, width: float) -> void:
	c.draw_polyline(pts, color, width, true)
	c.draw_circle(pts[0], width * 0.5, color, true, -1.0, true)
	c.draw_circle(pts[-1], width * 0.5, color, true, -1.0, true)


static func _pop(x: float) -> float:          # 0 -> 1 with a spring past it
	if x <= 0.0:
		return 0.0
	return 1.0 - exp(-7.0 * x) * cos(13.0 * x)


# --------------------------------------------------------------------------------------------
# the airport's suitcase mascot of 1987 (made up for the teaser). `b` 0 = the friendly one … 1 = not.
func _mascot(c: Painter, at: Vector2, s: float, t: float, b := 0.0, wave := 1.0) -> void:
	var ink := Color(0.13, 0.08, 0.1)
	var body := Color(0.96, 0.38, 0.2)
	var bob := sin(t * 9.0) * 10.0 * (1.0 - b)
	c.draw_set_transform(at + Vector2(0, bob * s), sin(t * 4.5) * 0.05 * (1.0 - b) + 0.09 * b * sin(t * 17.0) * 0.3, Vector2(s, s * (1.0 - 0.02 * sin(t * 9.0) * (1.0 - b))))
	# legs and shoes
	for side: float in [-1.0, 1.0]:
		_stroke(c, PackedVector2Array([Vector2(70 * side, 170), Vector2(76 * side, 262)]), ink, 26)
		_oval(c, Vector2(92 * side, 276), Vector2(56, 27), ink)
		_oval(c, Vector2(92 * side, 270), Vector2(48, 20), Color(0.98, 0.95, 0.88))
	# the arm that hangs, the arm that waves
	var a := sin(t * 12.0 * (1.0 - 0.7 * b)) * 0.35 * wave
	var hand := Vector2(-252, -30) + Vector2(-120 * sin(0.35 + a) * 0.4, -170 * cos(a))
	_stroke(c, PackedVector2Array([Vector2(-150, 10), Vector2(-232, 0), hand]), ink, 24)
	_oval(c, hand, Vector2(50, 50), ink)
	_oval(c, hand, Vector2(43, 43), Color(1.0, 0.98, 0.93))
	for i in 3:
		var d := Vector2.from_angle(-PI * 0.5 + (i - 1) * 0.5 + a * 0.6)
		_stroke(c, PackedVector2Array([hand + d * 30.0, hand + d * (64.0 + 50.0 * b)]), ink, 32)
		_stroke(c, PackedVector2Array([hand + d * 28.0, hand + d * (63.0 + 50.0 * b)]), Color(1.0, 0.98, 0.93), 20)
	_stroke(c, PackedVector2Array([Vector2(150, 20), Vector2(226, 70), Vector2(200, 134)]), ink, 24)
	_oval(c, Vector2(200, 142), Vector2(44, 44), ink)
	_oval(c, Vector2(200, 142), Vector2(37, 37), Color(1.0, 0.98, 0.93))
	# the case
	_box(c, Rect2(-62, -246, 124, 80), Color(0, 0, 0, 0), 26, 20, ink)
	_box(c, Rect2(-176, -196, 352, 384), ink, 60)
	_box(c, Rect2(-164, -184, 328, 360), body, 50)
	for x: float in [-128.0, 88.0]:
		_box(c, Rect2(x, -184, 40, 360), Color(1.0, 0.77, 0.25), 0)
		_box(c, Rect2(x - 5, 96, 50, 34), Color(0.93, 0.91, 0.85), 8, 6, ink)
	_box(c, Rect2(-164, -184, 328, 360), Color(0, 0, 0, 0), 50, 5, body.darkened(0.25))
	# the face
	var white := Color(1.0, 0.99, 0.95).lerp(Color(0.02, 0.0, 0.0), smoothstep(0.25, 0.5, b))
	for side: float in [-1.0, 1.0]:
		var e := Vector2(58 * side, -62)
		var r := Vector2(44, 58) * (1.0 + 0.18 * b)
		_oval(c, e, r + Vector2(7, 7), ink)
		_oval(c, e, r, white)
		if b < 0.35:
			_oval(c, e + Vector2(6, 8), Vector2(22, 32), ink)
			_oval(c, e + Vector2(14, -6), Vector2(9, 12), Color.WHITE)
		else:
			_oval(c, e + Vector2(0, 6), Vector2(6, 6), Color(1.0, 0.95, 0.85))
		_oval(c, Vector2(112 * side, 8), Vector2(24, 15), Color(1.0, 0.62, 0.55, 0.9 * (1.0 - b)))
	var wide := lerpf(84.0, 146.0, b)
	var deep := lerpf(62.0, 92.0, b)
	var m := PackedVector2Array()
	for i in 25:
		var x := lerpf(-1.0, 1.0, i / 24.0)
		m.append(Vector2(x * wide, 14 - 30.0 * b * x * x + 10.0 * (1.0 - x * x)))
	for i in 25:
		var x := lerpf(1.0, -1.0, i / 24.0)
		m.append(Vector2(x * wide, 14 - 30.0 * b * x * x + 10.0 * (1.0 - x * x) + deep * sqrt(maxf(1.0 - x * x, 0.0)) + 0.5))
	c.draw_colored_polygon(m, ink)
	if b < 0.35:
		_oval(c, Vector2(0, 66), Vector2(38, 17), Color(0.95, 0.35, 0.35))
	else:
		for i in 9:                            # (far too many teeth)
			var x := lerpf(-0.86, 0.86, i / 8.0)
			var y0 := 14 - 30.0 * b * x * x + 10.0 * (1.0 - x * x)
			var ln := deep * sqrt(1.0 - x * x)
			var w := wide * 0.092
			c.draw_colored_polygon(PackedVector2Array([Vector2(x * wide - w, y0 + 2), Vector2(x * wide + w, y0 + 2), Vector2(x * wide + w * 0.5, y0 + ln * 0.46), Vector2(x * wide - w * 0.5, y0 + ln * 0.46)]), Color(0.93, 0.89, 0.76))
			c.draw_colored_polygon(PackedVector2Array([Vector2(x * wide - w * 0.6, y0 + ln * 0.96), Vector2(x * wide + w * 0.6, y0 + ln * 0.96), Vector2(x * wide + w, y0 + ln * 0.55), Vector2(x * wide - w, y0 + ln * 0.55)]), Color(0.88, 0.83, 0.68))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _stripes(c: CanvasItem, k: float) -> void:
	var cols := [Color(0.93, 0.3, 0.2), Color(0.98, 0.56, 0.18), Color(1.0, 0.8, 0.27), Color(0.16, 0.63, 0.6)]
	for i in 4:
		var y := 700.0 + i * 46.0
		var pts := PackedVector2Array()
		for j in 61:
			var x := lerpf(180.0, 180.0 + 1560.0 * clampf(k * 1.25 - i * 0.05, 0.0, 1.0), j / 60.0)
			pts.append(Vector2(x, y - 560.0 * pow(clampf((x - 760.0) / 980.0, 0.0, 1.0), 2.1)))
		c.draw_polyline(pts, cols[i], 47.0, true)


func _plane(c: CanvasItem, at: Vector2, rot: float, s: float, color: Color) -> void:
	c.draw_set_transform(at, rot, Vector2(s, s))
	c.draw_colored_polygon(PackedVector2Array([Vector2(112, 0), Vector2(96, -13), Vector2(28, -16), Vector2(-38, -104), Vector2(-64, -104), Vector2(-30, -16), Vector2(-78, -12), Vector2(-104, -46), Vector2(-122, -46), Vector2(-108, 0),
		Vector2(-122, 46), Vector2(-104, 46), Vector2(-78, 12), Vector2(-30, 16), Vector2(-64, 104), Vector2(-38, 104), Vector2(28, 16), Vector2(96, 13)]), color)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _ribbon(c: Painter, s: String, t: float) -> void:
	var x := lerpf(-1500.0, 0.0, 1.0 - pow(1.0 - clampf(t / 0.35, 0.0, 1.0), 3.0))
	c.draw_rect(Rect2(240 + x, 838, 1440, 128), Color(0.08, 0.24, 0.52))
	c.draw_rect(Rect2(240 + x, 822, 1440, 16), Color(1.0, 0.8, 0.27))
	c.draw_rect(Rect2(240 + x, 806, 1440, 16), Color(0.93, 0.3, 0.2))
	_text(c, s, Vector2(1060 + x, 902), 76, Color(1, 1, 1), _font("NotoSansKR-Variable.ttf", 900), 4.0)


# --------------------------------------------------------------------------------------------
## 1 · the promotional film of 1987, and what became of it.
func _cut_a() -> void:
	var heavy := _font("NotoSansKR-Variable.ttf", 900)
	var mono := _font("IBMPlexMono-Bold.ttf")
	var tape := {"vhs": 1.0, "crt": 1.0, "grain": 0.045, "sat": 1.12, "vignette": 0.35, "lift": 0.02, "pixel": 540.0}
	_add(54, {"look": tape, "under": func(c: Painter, t: float, _k: float) -> void:
		c.draw_rect(Rect2(0, 0, W, H), Color(0.99, 0.93, 0.8))
		_stripes(c, t / 0.7)
		var fly := clampf(t / 0.95, 0.0, 1.0)
		var px := lerpf(300.0, 1530.0, 1.0 - pow(1.0 - fly, 2.0))
		_plane(c, Vector2(px, 640.0 - 560.0 * pow(clampf((px - 760.0) / 980.0, 0.0, 1.0), 2.1)), -0.75 * clampf((px - 800.0) / 700.0, 0.0, 1.0), 1.25, Color(0.08, 0.24, 0.52))
		var p := _pop((t - 0.3) * 1.2)
		if p > 0.0:
			c.draw_set_transform(Vector2(1090, 300), 0.0, Vector2(p, p))
			_text(c, "A국제공항", Vector2(6, 8), 172, Color(0.93, 0.3, 0.2), heavy, -4.0)
			_text(c, "A국제공항", Vector2.ZERO, 172, Color(0.08, 0.24, 0.52), heavy, -4.0)
			_text(c, "1987", Vector2(0, 148), 84, Color(0.16, 0.63, 0.6), heavy, 18.0)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var m := _pop((t - 0.55) * 1.3)
		if m > 0.0:
			_mascot(c, Vector2(560, lerpf(1300.0, 640.0, m)), 1.02, t)})
	_add(54, {"clip": "ad_hall", "look": tape, "under": func(c: Painter, t: float, _k: float) -> void:
		_ribbon(c, "꿈이 이륙하는 곳", t)
		_mascot(c, Vector2(430, 760), 0.62, t)})
	_add(81, {"clip": "ad_belt", "look": tape, "under": func(c: Painter, t: float, _k: float) -> void:
		_ribbon(c, "소중한 짐은, 끝까지!", t)
		_mascot(c, Vector2(430, 760), 0.62, t)})
	_add(57, {"clip": "ad_belt", "from": 81, "rate": 0.2, "look": tape, "live": func(t: float, k: float) -> Dictionary:
		return {"brk": clampf(0.18 + 0.9 * k + 0.25 * sin(t * 23.0) * k, 0.0, 1.0), "sat": 1.12 - 0.5 * k, "tint": Color(1.0, 1.0 - 0.35 * k, 1.0 - 0.42 * k), "gain": 1.0 - 0.25 * k},
		"under": func(c: Painter, t: float, k: float) -> void:
		var z := pow(k, 1.7)
		c.draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.0, 0.02, 0.85 * clampf(k * 1.4, 0.0, 1.0)))
		if k < 0.3:
			_ribbon(c, "소중한 짐은, 끝까지!", 9.0)
		var step := floorf(t * 9.0) / 9.0            # (he moves in jerks now)
		_mascot(c, Vector2(lerpf(430.0, 960.0, z), lerpf(760.0, 660.0, z)), lerpf(0.62, 2.35, z), step, clampf((k - 0.12) * 1.5, 0.0, 1.0))})
	_add(6, {"look": {"grain": 0.0}})
	_add(54, {"look": {"grain": 0.03}, "over": func(c: Painter, t: float, _k: float) -> void:
		var a := clampf(t / 0.05, 0.0, 1.0) * (0.75 if _rng.randf() < 0.12 else 1.0)
		_text(c, "1987년 11월 3일", Vector2(960, 484), 84, Color(0.95, 0.92, 0.86, a), heavy, 3.0)
		if t > 0.73:
			_text(c, "승객 41명이 사라졌다.", Vector2(960, 608), 84, Color(0.9, 0.16, 0.1, a), heavy, 3.0)})
	var grade := {"grain": 0.045, "sat": 1.15, "vignette": 0.45, "tint": Color(0.96, 1.0, 1.02), "gain": 1.22}
	_add(72, {"clip": "a_lights", "look": grade})
	_add(30, {"clip": "a_belt", "look": grade})
	_add(42, {"clip": "a_cctv", "look": {"pixel": 405.0, "vhs": 0.8, "sat": 0.12, "grain": 0.08, "tint": Color(0.86, 1.0, 0.92), "gain": 1.5, "vignette": 0.6}, "under": func(c: Painter, t: float, _k: float) -> void:
		_text(c, "CAM 07", Vector2(110, 96), 54, Color(0.9, 0.95, 0.9), mono, 2.0, true)
		_text(c, "02:17:%02d" % (3 + int(t)), Vector2(1480, 96), 54, Color(0.9, 0.95, 0.9), mono, 2.0, true)})
	_add(120, {"clip": "a_blink", "look": grade.merged({"gain": 1.35}, true)})
	_add(30, {"look": {"grain": 0.03}, "over": func(c: Painter, t: float, _k: float) -> void:
		var a := clampf(t / 0.05, 0.0, 1.0) * (0.7 if _rng.randf() < 0.15 else 1.0)
		_text(c, "눈을 떼지 마.", Vector2(960, 540), 104, Color(0.95, 0.92, 0.86, a), heavy, 6.0)})
	var hard := {"grain": 0.05, "sat": 1.2, "vignette": 0.5, "gain": 1.25}
	for p: Array in [["a_lift", 0, 12], ["a_glass", 2, 12], ["a_stairs", 6, 12], ["a_bridge", 4, 12], ["a_run", 26, 24], ["a_door", 2, 12], ["a_lift", 22, 6], ["a_glass", 13, 6], ["a_zface", 0, 24]]:
		var look: Dictionary = hard.duplicate()
		if p[0] in ["a_run", "a_zface"]:
			look.gain = 1.0
		_add(int(p[2]), {"clip": p[0], "from": p[1], "look": look, "live": func(t: float, _k: float) -> Dictionary:
			return {"lift": 0.16 * clampf(1.0 - t / 0.07, 0.0, 1.0)}})
	_add(9, {"look": {"grain": 0.0}})
	_add(45, {"look": tape.merged({"sat": 0.55, "gain": 0.72, "grain": 0.1, "tint": Color(1.0, 0.86, 0.8)}, true), "live": func(t: float, k: float) -> Dictionary:
		return {"brk": 0.22 + 0.5 * pow(k, 4.0) + (0.4 if fmod(t, 0.61) < 0.07 else 0.0)},
		"under": func(c: Painter, t: float, k: float) -> void:
		c.draw_rect(Rect2(0, 0, W, H), Color(0.2, 0.13, 0.16))
		for i in 9:
			_oval(c, Vector2(960, 480), Vector2(760, 620) * (1.0 - i * 0.095), Color(0.95, 0.6, 0.4, 0.07))
		_mascot(c, Vector2(960, 470 + 26.0 * k), 1.38 + 0.12 * k, floorf(t * 8.0) / 8.0, 0.92)
		_text(c, "다음에 또 만나요!", Vector2(960, 1000), 60, Color(1.0, 0.8, 0.27), heavy, 4.0)})
	_add(18, {"clip": "a_lunge", "from": 1, "look": {"grain": 0.08, "gain": 1.5, "vignette": 0.4}, "live": func(t: float, _k: float) -> Dictionary:
		return {"brk": 0.55 if t > 0.42 else 0.0, "tint": Color(1.0, 0.8, 0.74)}})
	_add(6, {"look": {"grain": 0.0}})
	_add(72, {"look": {"grain": 0.03}, "over": func(c: Painter, t: float, _k: float) -> void:
		var a := clampf(t / 0.06, 0.0, 1.0)
		if t < 0.5 and _rng.randf() < 0.3:
			a *= 0.25
		var jump := Vector2(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * 14.0 * clampf(1.0 - t / 0.35, 0.0, 1.0)
		var at := Vector2(960, 480) + jump
		var cols := [Color(0.93, 0.3, 0.2), Color(0.98, 0.56, 0.18), Color(1.0, 0.8, 0.27), Color(0.16, 0.63, 0.6)]
		for i in 4:
			c.draw_rect(Rect2(at.x - 520, at.y + 142 + i * 11, 1040, 11), Color(cols[i].darkened(0.25), a * 0.9))
		_text(c, "GATE 0", at + Vector2(7, 9), 268, Color(0.62, 0.07, 0.04, a), heavy, 6.0)
		_text(c, "GATE 0", at, 268, Color(0.97, 0.93, 0.84, a), heavy, 6.0)
		if t > 0.8:
			_text(c, "소중한 짐은, 끝까지 책임집니다.", Vector2(960, 752), 44, Color(0.85, 0.8, 0.72, clampf((t - 0.8) / 0.4, 0.0, 1.0)), _font("NotoSansKR-Variable.ttf", 500), 5.0)})


# --------------------------------------------------------------------------------------------
## 2 · a first night shift, on tape.
func _cut_b() -> void:
	var serif := _font("NanumMyeongjo-Regular.ttf")
	var mono := _font("IBMPlexMono-Bold.ttf")
	var card := {"vhs": 0.9, "grain": 0.04, "lift": 0.012, "vignette": 0.2}
	var ps := {"vhs": 0.75, "pixel": 270.0, "dither": 1.0, "grain": 0.035, "sat": 0.82, "vignette": 0.45, "lift": 0.012, "gain": 1.12}
	var say := func(c: Painter, t: float, k: float, s: String) -> void:
		var a := clampf((t - 0.15) / 0.45, 0.0, 1.0) * clampf((1.0 - k) / 0.12, 0.0, 1.0)
		_text(c, s, Vector2(960, 540), 66, Color(0.92, 0.87, 0.83, a), serif, 9.0)
	var fade := func(t: float, k: float) -> Dictionary:
		return {"gain": 1.12 * clampf(t / 0.25, 0.0, 1.0) * clampf((1.0 - k) * 9.0, 0.0, 1.0)}
	_add(60, {"look": card, "under": func(c: Painter, t: float, k: float) -> void: say.call(c, t, k, "야간 근무 첫날.")})
	_add(78, {"clip": "b_corr", "look": ps, "live": fade})
	_add(42, {"clip": "b_boss", "look": ps})
	_add(39, {"clip": "b_tap", "look": ps})
	_add(45, {"clip": "b_bed", "look": ps})
	_add(54, {"look": card, "under": func(c: Painter, t: float, k: float) -> void: say.call(c, t, k, "깨어 있는 사람은, 저 하나입니다.")})
	_add(84, {"clip": "b_peek", "look": ps.merged({"gain": 1.3}, true)})
	var cam := {"vhs": 1.0, "pixel": 360.0, "sat": 0.1, "grain": 0.075, "tint": Color(0.88, 1.0, 0.94), "gain": 1.12, "vignette": 0.6}
	var stamp := func(c: Painter, t: float, clock: String, sec: int) -> void:
		_text(c, "CAM 03", Vector2(110, 960), 54, Color(0.92, 0.95, 0.92), mono, 2.0, true)
		_text(c, "%s:%02d" % [clock, sec + int(t)], Vector2(1480, 960), 54, Color(0.92, 0.95, 0.92), mono, 2.0, true)
	var cut := func(t: float, _k: float) -> Dictionary:
		return {"brk": 0.85 * clampf(1.0 - t / 0.13, 0.0, 1.0), "noise_full": 0.75 if t < 0.05 else 0.0}
	_add(36, {"clip": "b_cctv1", "look": cam, "live": cut, "under": func(c: Painter, t: float, _k: float) -> void: stamp.call(c, t, "02:14", 31)})
	_add(36, {"clip": "b_cctv2", "look": cam, "live": cut, "under": func(c: Painter, t: float, _k: float) -> void: stamp.call(c, t, "02:15", 31)})
	_add(36, {"clip": "b_cctv3", "look": cam, "live": cut, "under": func(c: Painter, t: float, _k: float) -> void: stamp.call(c, t, "02:16", 31)})
	_add(62, {"clip": "b_cctv4", "look": cam, "live": func(t: float, k: float) -> Dictionary:
		var d: Dictionary = cut.call(t, k)
		if t > 1.58:
			d.brk = 0.25 + 0.35 * _rng.randf()
		return d, "under": func(c: Painter, t: float, _k: float) -> void: stamp.call(c, t, "02:17", 0)})
	_add(22, {"look": {"grain": 0.03}})
	_add(124, {"clip": "b_turn", "look": ps.merged({"gain": 1.35}, true), "live": func(t: float, _k: float) -> Dictionary:
		return {"brk": 0.22 * _rng.randf() if t > 3.62 else 0.0}})
	_add(10, {"look": {"noise_full": 1.0, "grain": 0.2}})
	_add(20, {"look": {"grain": 0.0}})
	_add(104, {"look": card.merged({"vhs": 0.7}, true), "under": func(c: Painter, t: float, k: float) -> void:
		var a := clampf(t / 0.9, 0.0, 1.0) * clampf((1.0 - k) / 0.1, 0.0, 1.0)
		if _rng.randf() < 0.05:
			a *= 0.6
		_text(c, "GATE 0", Vector2(960, 500), 150, Color(0.9, 0.88, 0.83, a), serif, 62.0)
		_text(c, "0번 게이트로, 오시기 바랍니다.", Vector2(960, 650), 38, Color(0.95, 0.2, 0.15, a * clampf((t - 1.0) / 0.7, 0.0, 1.0)), serif, 8.0)})
