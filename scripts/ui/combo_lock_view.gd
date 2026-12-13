class_name ComboLockView
extends Control
## The stairs' gate's combination padlock, close up (user, 2026-12-13, with a photo of a chrome four-wheel combination
## lock: "철창 열쇠 망치로 부수는게 아니라 이런 좌물쇠로 되어있어서 플레이어가 4자릿수를 맞춰야 열리는걸로 바꿔줘"): drawn in
## code after the photo — a polished chrome body with a knurled grid panel on its left, a chrome column on its right
## with four number wheels round it (turning about the upright, their digits running across them: the one at the front
## is the setting), the shackle over it. GameUI opens it (open_combo) on a dark backdrop.
##
## Controls: W/S (↑/↓) pick a wheel, A/D (←/→) or the mouse wheel turn it, a click on a wheel turns it that way, [E] /
## Enter / a click on the shackle pulls the shackle: with the right numbers it springs open (`opened`), else it only
## clacks against the lock (`tried`). ESC (GameUI) leaves it as it is.

signal tried(code: String)          # the shackle pulled on the wrong numbers
signal opened(code: String)         # the right numbers: the shackle springs up

const SIZE := Vector2(600, 860)     # design space (GameUI scales it)
const WHEELS := 4
const BODY := Rect2(86, 318, 404, 500)
const PANEL := Rect2(116, 352, 206, 432)
const COL := Rect2(336, 318, 112, 500)          # the column the wheels turn round
const WHEEL_X := Vector2(316, 512)              # a wheel's left and right edges (they stand out past the body)
const WHEEL_Y0 := 420.0                         # the first wheel's middle; then WHEEL_STEP down
const WHEEL_STEP := 86.0
const WHEEL_H := 62.0
const SHACKLE_L := 180.0                        # the shackle's legs (x) and the top of its bend
const SHACKLE_R := 392.0
const SHACKLE_TOP := 96.0
const SHACKLE_W := 50.0
const STEP_DEG := 36.0
const SPIN := 14.0                               # how fast a wheel catches up with its setting (1 / s)

var code := "0000"
var digits: Array[int] = [0, 0, 0, 0]
var sel := 0
var is_open := false
var _pos: Array[float] = [0.0, 0.0, 0.0, 0.0]   # each wheel as drawn (catches up with digits)
var _lift := 0.0                                 # the shackle out of the body (0 shut .. 1 sprung)
var _jolt := 0.0                                 # a pull that does not open it
var _font: Font
var _caret_t := 0.0


func _ready() -> void:
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = UiKit.font("mono", 700)


## Sets it up: the right numbers and where its wheels stand.
func setup(right_code: String, start: Array) -> void:
	code = right_code
	for i in WHEELS:
		digits[i] = int(start[i]) % 10
		_pos[i] = float(digits[i])
	sel = 0
	is_open = false
	_lift = 0.0
	_jolt = 0.0
	queue_redraw()


func setting() -> String:
	var s := ""
	for v in digits:
		s += str(v)
	return s


func select(dir: int) -> void:
	if is_open:
		return
	sel = posmod(sel + dir, WHEELS)
	Snd.play("ui_click", -18.0, 1.2, "UI")
	queue_redraw()


## Turns the picked wheel one number on (`dir` +1) or back.
func roll(dir: int, wheel := -1) -> void:
	if is_open:
		return
	var i := sel if wheel < 0 else wheel
	digits[i] = posmod(digits[i] + dir, 10)
	# (the drawn wheel takes the short way round to its new number)
	var d := float(digits[i]) - _pos[i]
	while d > 5.0:
		d -= 10.0
	while d < -5.0:
		d += 10.0
	_pos[i] = float(digits[i]) - d
	Snd.play("ui_click", -13.0, randf_range(1.75, 1.95), "UI")
	queue_redraw()


## Pulls the shackle: open on the right numbers.
func pull() -> void:
	if is_open:
		return
	if setting() == code:
		is_open = true
		Snd.play("padlock_open", -2.0, 1.0, "UI")
		var tw := create_tween()
		tw.tween_property(self, "_lift", 1.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		opened.emit(code)
	else:
		Snd.play("lock_click", -8.0, 1.35, "UI")
		Snd.play("padlock_hit_1", -20.0, 1.6, "UI")
		var tw := create_tween()
		tw.tween_property(self, "_jolt", 1.0, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "_jolt", 0.0, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tried.emit(setting())


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_caret_t += delta
	for i in WHEELS:
		var target := float(digits[i])
		if absf(_pos[i] - target) > 0.001:
			_pos[i] = lerpf(_pos[i], target, 1.0 - exp(-SPIN * delta))
			if absf(_pos[i] - target) < 0.002:
				_pos[i] = target
	queue_redraw()                                   # (the picked wheel's outline breathes)


func _gui_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	if mb == null or not mb.pressed:
		return
	if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
		roll(1)
		accept_event()
	elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		roll(-1)
		accept_event()
	elif mb.button_index == MOUSE_BUTTON_LEFT:
		var p := mb.position
		for i in WHEELS:
			var y := WHEEL_Y0 + i * WHEEL_STEP
			if p.x > WHEEL_X.x and p.x < WHEEL_X.y and absf(p.y - y) < WHEEL_H * 0.5 + 6.0:
				sel = i
				roll(1 if p.x > (WHEEL_X.x + WHEEL_X.y) * 0.5 else -1)
				accept_event()
				return
		if p.y < BODY.position.y and p.x > SHACKLE_L - 60.0 and p.x < SHACKLE_R + 60.0:
			pull()
		accept_event()


# --------------------------------------------------------------------------------------------
# drawing
# --------------------------------------------------------------------------------------------
## Polished chrome across a cylinder (t 0..1 from one side to the other): dark edges, a hard bright streak, a soft
## second one — the photo's reflections.
static func chrome(t: float, shade := 1.0) -> Color:
	var stops := [[0.0, 0.16], [0.07, 0.42], [0.17, 0.86], [0.24, 0.98], [0.31, 0.7], [0.45, 0.36], [0.58, 0.22],
		[0.7, 0.5], [0.8, 0.9], [0.86, 0.97], [0.93, 0.58], [1.0, 0.2]]
	var v := 0.0
	for k in stops.size() - 1:
		var a: Array = stops[k]
		var b: Array = stops[k + 1]
		if t <= b[0]:
			v = lerpf(a[1], b[1], smoothstep(0.0, 1.0, (t - a[0]) / (b[0] - a[0])))
			break
	v *= shade
	return Color(v * 0.97, v * 0.985, v, 1.0)


## A band filled in strips across x (x0..x1), each strip's colour from `col(t)` (t across the band), its top and
## bottom from `top(x)` / `bot(x)` (rounded corners).
func _strips(x0: float, x1: float, top: Callable, bot: Callable, col: Callable, step := 3.0) -> void:
	var x := x0
	while x < x1:
		var xb := minf(x + step, x1)
		var ta := (x - x0) / (x1 - x0)
		var tb := (xb - x0) / (x1 - x0)
		var ca: Color = col.call(ta)
		var cb: Color = col.call(tb)
		var pts := PackedVector2Array([Vector2(x, top.call(x)), Vector2(xb, top.call(xb)), Vector2(xb, bot.call(xb)), Vector2(x, bot.call(x))])
		draw_polygon(pts, PackedColorArray([ca, cb, cb, ca]))
		x = xb


## A rounded rect's top / bottom at x.
static func _rr_y(r: Rect2, rad: float, x: float, top: bool) -> float:
	var dx := 0.0
	if x < r.position.x + rad:
		dx = r.position.x + rad - x
	elif x > r.end.x - rad:
		dx = x - (r.end.x - rad)
	var dy := rad - sqrt(maxf(0.0, rad * rad - dx * dx))
	return r.position.y + dy if top else r.end.y - dy


func _draw() -> void:
	var lift := _lift * 62.0 + _jolt * 9.0
	_draw_shackle(lift)
	_draw_body()
	_draw_panel()
	_draw_column()
	for i in WHEELS:
		_draw_wheel(i)
	_draw_marks()


func _draw_shackle(lift: float) -> void:
	var r := (SHACKLE_R - SHACKLE_L) * 0.5
	var cx := (SHACKLE_L + SHACKLE_R) * 0.5
	var cy := SHACKLE_TOP + r - lift
	var foot := BODY.position.y + 30.0 - lift
	# the centre line: down the left leg's top, round the bend, down the right leg (its long leg stays in the body)
	var line := PackedVector2Array()
	var nrm := PackedVector2Array()
	var y := foot
	while y > cy:
		line.append(Vector2(SHACKLE_L, y))
		nrm.append(Vector2(-1, 0))
		y -= 6.0
	for k in 41:
		var a := PI + PI * k / 40.0
		line.append(Vector2(cx + cos(a) * r, cy + sin(a) * r))
		nrm.append(Vector2(cos(a), sin(a)))
	y = cy
	var foot_r := BODY.position.y + 30.0
	while y < foot_r + 1.0:
		line.append(Vector2(SHACKLE_R, y))
		nrm.append(Vector2(1, 0))
		y += 6.0
	# drawn as strands across its width, each its shade of chrome (a polished round bar)
	var n := 16
	for s in n:
		var f := (s + 0.5) / n
		var off := (f - 0.5) * SHACKLE_W
		var pts := PackedVector2Array()
		for k in line.size():
			pts.append(line[k] + nrm[k] * off)
		draw_polyline(pts, chrome(1.0 - f, 1.04), SHACKLE_W / n + 1.4, true)
	# the notch on the free leg (it catches in the body)
	if lift > 1.0:
		draw_rect(Rect2(SHACKLE_L - SHACKLE_W * 0.5 + 6, foot - 22, SHACKLE_W - 12, 9), Color(0.1, 0.1, 0.11, 0.9))


func _draw_body() -> void:
	var b := BODY
	var rad := 22.0
	# a soft shadow under it
	for k in 8:
		var g := 4.0 + k * 3.0
		draw_rect(Rect2(b.position + Vector2(-g + 10, -g + 18), b.size + Vector2(g * 2, g * 2)), Color(0, 0, 0, 0.035))
	# the polished slab: chrome across it, darker toward its foot
	_strips(b.position.x, b.end.x, func(x): return _rr_y(b, rad, x, true), func(x): return _rr_y(b, rad, x, false),
		func(t): return chrome(0.08 + t * 0.62, 0.9))
	# its top face (lighter) and the dark line under it
	draw_rect(Rect2(b.position.x + 14, b.position.y + 2, b.size.x - 28, 10), Color(0.92, 0.93, 0.95, 0.55))
	draw_line(Vector2(b.position.x + 10, b.position.y + 16), Vector2(b.end.x - 10, b.position.y + 16), Color(0.1, 0.1, 0.12, 0.6), 2.0)
	# a vertical reflection band down the slab, and the foot going dark
	var grad := PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.0)])
	for k in 2:
		var x0 := b.position.x + 30.0 + k * 6.0
		draw_polygon(PackedVector2Array([Vector2(x0, b.position.y + 20), Vector2(x0 + 14, b.position.y + 20),
			Vector2(x0 + 14, b.end.y - 20), Vector2(x0, b.end.y - 20)]),
			PackedColorArray([grad[0], grad[1], grad[1], grad[0]]))
	draw_polygon(PackedVector2Array([Vector2(b.position.x, b.end.y - 120), Vector2(b.end.x, b.end.y - 120), Vector2(b.end.x, b.end.y), Vector2(b.position.x, b.end.y)]),
		PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.35), Color(0, 0, 0, 0.35)]))
	# the rim: a bright edge on the left, a dark one on the right
	draw_line(Vector2(b.position.x + 1, b.position.y + rad), Vector2(b.position.x + 1, b.end.y - rad), Color(0.95, 0.96, 0.98, 0.8), 2.0)
	draw_line(Vector2(b.end.x - 1, b.position.y + rad), Vector2(b.end.x - 1, b.end.y - rad), Color(0.08, 0.08, 0.09, 0.8), 2.0)


func _draw_panel() -> void:
	var p := PANEL
	# a raised bright frame round the knurled panel
	draw_rect(p.grow(10), Color(0.78, 0.79, 0.82))
	draw_rect(Rect2(p.position - Vector2(10, 10), Vector2(p.size.x + 20, 4)), Color(0.98, 0.98, 1.0))
	draw_rect(Rect2(p.position - Vector2(10, 10), Vector2(4, p.size.y + 20)), Color(0.95, 0.95, 0.97))
	draw_rect(Rect2(Vector2(p.position.x - 10, p.end.y + 6), Vector2(p.size.x + 20, 4)), Color(0.3, 0.3, 0.33))
	draw_rect(Rect2(Vector2(p.end.x + 6, p.position.y - 10), Vector2(4, p.size.y + 20)), Color(0.35, 0.35, 0.38))
	draw_rect(p.grow(2), Color(0.18, 0.18, 0.2))
	# the grid of little raised squares (each lit from the top left)
	var cell := 14.4
	var nx := int(p.size.x / cell)
	var ny := int(p.size.y / cell)
	var ox := p.position.x + (p.size.x - nx * cell) * 0.5
	var oy := p.position.y + (p.size.y - ny * cell) * 0.5
	draw_rect(p, Color(0.2, 0.2, 0.22))
	for j in ny:
		for i in nx:
			var c := Rect2(ox + i * cell + 1.4, oy + j * cell + 1.4, cell - 2.8, cell - 2.8)
			var sweep := 0.5 + 0.5 * sin((i * 0.35 - j * 0.12) + 1.2)          # the panel's own soft reflection
			var base := lerpf(0.5, 0.86, sweep)
			draw_rect(c, Color(base, base * 1.005, base * 1.02))
			draw_rect(Rect2(c.position, Vector2(c.size.x, 2.2)), Color(1, 1, 1, 0.75))
			draw_rect(Rect2(c.position, Vector2(2.2, c.size.y)), Color(1, 1, 1, 0.55))
			draw_rect(Rect2(Vector2(c.position.x, c.end.y - 2.2), Vector2(c.size.x, 2.2)), Color(0.12, 0.12, 0.14, 0.75))
			draw_rect(Rect2(Vector2(c.end.x - 2.2, c.position.y), Vector2(2.2, c.size.y)), Color(0.12, 0.12, 0.14, 0.6))


func _draw_column() -> void:
	var c := COL
	_strips(c.position.x, c.end.x, func(_x): return c.position.y + 4.0, func(_x): return c.end.y - 18.0,
		func(t): return chrome(t, 1.0))
	# its rounded foot
	_strips(c.position.x + 4, c.end.x - 4, func(_x): return c.end.y - 18.0,
		func(x): return c.end.y - 18.0 + 14.0 * sqrt(maxf(0.0, 1.0 - pow((x - c.get_center().x) / (c.size.x * 0.5 - 4.0), 2.0))),
		func(t): return chrome(t, 0.8))


func _draw_wheel(i: int) -> void:
	var y := WHEEL_Y0 + i * WHEEL_STEP
	var x0 := WHEEL_X.x
	var x1 := WHEEL_X.y
	var cx := (x0 + x1) * 0.5
	var rad := (x1 - x0) * 0.5
	var top := y - WHEEL_H * 0.5
	var bot := y + WHEEL_H * 0.5
	var picked := i == sel and not is_open
	# its rims (a lip above and below, chrome), then the band between them
	_strips(x0 + 6, x1 - 6, func(_x): return top - 6.0, func(_x): return top + 3.0, func(t): return chrome(t, 0.75))
	_strips(x0 + 6, x1 - 6, func(_x): return bot - 3.0, func(_x): return bot + 6.0, func(t): return chrome(t, 0.6))
	_strips(x0, x1, func(_x): return top + 3.0, func(_x): return bot - 3.0, func(t): return chrome(t, 1.06 if picked else 1.0))
	# the numbers round it (the one at the front is the setting) and the ribs between them
	var pos := _pos[i]
	var fs := 40
	for k in range(-3, 14):
		var a := deg_to_rad((k - pos) * STEP_DEG)
		var ca := cos(a)
		if ca <= 0.08:
			continue
		var x := cx + sin(a) * rad * 0.94
		var digit := str(posmod(k, 10))
		var w := _font.get_string_size(digit, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_set_transform(Vector2(x, y + fs * 0.36), 0.0, Vector2(ca, 1.0))
		var ink := Color(0.08, 0.08, 0.09, clampf(ca * 1.4, 0.0, 1.0))
		draw_string(_font, Vector2(-w * 0.5 + 1.2, 1.2), digit, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.35 * ca))
		draw_string(_font, Vector2(-w * 0.5, 0), digit, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var ar := deg_to_rad((k + 0.5 - pos) * STEP_DEG)
		if cos(ar) > 0.05:
			var rx := cx + sin(ar) * rad * 0.97
			draw_line(Vector2(rx, top + 6), Vector2(rx, bot - 6), Color(0.1, 0.1, 0.11, 0.55 * cos(ar)), 2.0)
			draw_line(Vector2(rx + 1.6, top + 6), Vector2(rx + 1.6, bot - 6), Color(1, 1, 1, 0.3 * cos(ar)), 1.2)
	# the band's curve: dark at its ends
	for side: float in [-1.0, 1.0]:
		var xe := x0 if side < 0.0 else x1
		var xi := xe - side * 34.0
		draw_polygon(PackedVector2Array([Vector2(xe, top + 3), Vector2(xi, top + 3), Vector2(xi, bot - 3), Vector2(xe, bot - 3)]),
			PackedColorArray([Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.55)]))
	# the picked one: a thin bone outline and a caret beside it
	if picked:
		var a := 0.55 + 0.25 * sin(_caret_t * 4.0)
		draw_rect(Rect2(x0 - 5, top - 9, x1 - x0 + 10, bot - top + 18), Color(UiKit.TEXT, a), false, 2.0)
		var tx := x1 + 22.0
		draw_colored_polygon(PackedVector2Array([Vector2(tx, y), Vector2(tx + 16, y - 10), Vector2(tx + 16, y + 10)]), Color(UiKit.TEXT, a))


## Fine engraved marks on the column above the top wheel and under the bottom one: where the numbers are read.
func _draw_marks() -> void:
	var cx := (WHEEL_X.x + WHEEL_X.y) * 0.5
	var y0 := WHEEL_Y0 - WHEEL_H * 0.5 - 22.0
	var y1 := WHEEL_Y0 + (WHEELS - 1) * WHEEL_STEP + WHEEL_H * 0.5 + 14.0
	for y: float in [y0, y1]:
		draw_line(Vector2(cx, y), Vector2(cx, y + 8), Color(0.1, 0.1, 0.11, 0.8), 2.0)
		draw_line(Vector2(cx + 1.5, y), Vector2(cx + 1.5, y + 8), Color(1, 1, 1, 0.4), 1.0)
