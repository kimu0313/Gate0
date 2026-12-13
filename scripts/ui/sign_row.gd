class_name SignRow
extends Button
## Menu row in the quiet style (2026-12-11): a serif word, dim until chosen; the chosen one goes bone white with a short
## hairline at either side. No fill, no index numbers (index_text is kept for callers but not drawn), no arrow.

var label_text := ""
var index_text := ""
var meta_text := ""
var accent := UiKit.SIGNAL
var font_size := 30
var centered := true      # the word in the middle of the row (false: from the left, the hairline after it)
const DIM := Color("8e8a83")
var group: Array = []      # rows of one menu (see link): one stays highlighted, arrow keys / d-pad move it
var lit := false
var _fill := 0.0
var _tw: Tween


static func make(idx: String, txt: String, cb: Callable, meta := "", accent_color := UiKit.SIGNAL, w := 520.0, h := 62.0) -> SignRow:
	var r := SignRow.new()
	r.index_text = idx
	r.label_text = UiKit.t(txt)
	r.meta_text = UiKit.t(meta)
	r.accent = accent_color
	r.custom_minimum_size = Vector2(w, h)
	if cb.is_valid():
		r.pressed.connect(cb)
	return r


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	flat = true
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(st, StyleBoxEmpty.new())
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(func():
		# in a linked menu the last row stays selected, like a console menu
		if group.is_empty():
			_on_hover(false))
	pressed.connect(func():
		Snd.play("ui_tap", -8.0)
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2(0.985, 0.94), 0.05)
		tw.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	resized.connect(func(): pivot_offset = size * 0.5)


func _on_hover(on: bool) -> void:
	if disabled or on == lit:
		return
	if on:
		Snd.play("ui_click", -16.0, 1.1)
		for r in group:
			if r != self and r.lit:
				r._on_hover(false)
	lit = on
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_method(_set_fill, _fill, 1.0 if on else 0.0, 0.2 if on else 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Makes `rows` one menu: a single highlighted row that the mouse or the keyboard / d-pad moves.
static func link(rows: Array) -> void:
	for r in rows:
		r.group = rows


## Highlights the first enabled row without the hover click (menu opened).
static func select_first(rows: Array) -> void:
	for r: SignRow in rows:
		if not r.disabled:
			r._on_hover(true)
			return


## ui_up / ui_down move the highlight, ui_accept presses it. Returns true if the event was used.
static func navigate(rows: Array, event: InputEvent) -> bool:
	var live: Array = rows.filter(func(r: SignRow): return r.is_visible_in_tree() and not r.disabled)
	if live.is_empty():
		return false
	var cur := -1
	for i in live.size():
		if live[i].lit:
			cur = i
	if event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
		var step := 1 if event.is_action_pressed("ui_down") else -1
		(live[0 if cur < 0 else wrapi(cur + step, 0, live.size())] as SignRow)._on_hover(true)
		return true
	if event.is_action_pressed("ui_accept") and cur >= 0:
		(live[cur] as SignRow).pressed.emit()
		return true
	return false


func _set_fill(v: float) -> void:
	_fill = v
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var f := UiKit.font("serif", 400)
	var fs := font_size
	# dim until chosen; the chosen row goes bone white (종료 and the like warm toward red), with a short hairline at
	# either side of its word
	var lit_col := Color("f2efe8")
	if accent == UiKit.ALERT:
		lit_col = Color("e6b3aa")
	var col := DIM.lerp(lit_col, _fill)
	if disabled:
		col = Color("4a4743")
	var tw := f.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var asc := f.get_ascent(fs) - f.get_descent(fs)
	var base := h * 0.5
	var x := (w - tw) * 0.5 if centered else 2.0
	draw_string(f, Vector2(x, base + asc * 0.5), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	if _fill > 0.01:
		var lw := 34.0 * _fill
		var gap := 22.0
		var lc := Color(lit_col, 0.7 * _fill)
		var y := base + 1.0
		if centered:
			draw_line(Vector2(x - gap - lw, y), Vector2(x - gap, y), lc, 1.0)
		draw_line(Vector2(x + tw + gap, y), Vector2(x + tw + gap + lw, y), lc, 1.0)
	if meta_text != "":
		var mf := UiKit.font("sans", 400)
		var ma := mf.get_ascent(16) - mf.get_descent(16)
		var mw := mf.get_string_size(meta_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_string(mf, Vector2(w - 28.0 - mw, base + ma * 0.5), meta_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(col, 0.8))
