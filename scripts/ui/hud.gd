class_name Hud
extends CanvasLayer
## SIGN-language HUD: objective sign (top right) with its marker, toasts, subtitles, reticle, interaction prompt,
## warning banner, key hints, the clock / place row and what you are carrying (bottom right).

var has_target := false
var player: Player

# current-order sign (top left)
var _obj_root: VBoxContainer
var _obj_head: HBoxContainer
var _obj_tile: PanelContainer
var _obj_icon: UiIcon
var _obj_body: PanelContainer
var _obj_caption: FlapLabel
var _objective: FlapLabel
var _clock: FlapLabel
var _phase_chip: Label
var _phase_box: PanelContainer
var _obj_text := ""
var _boarding := false           # BOARDING-style signage (navy); off for now
var chip_text := ""              # chip beside the clock
var _quest_box: HBoxContainer    # top right: the current order (퀘스트)
var _obj_fade: Tween             # the panel's fade-out when an order is done; the next order cancels it
var _obj_dist: Label             # DAY 1: distance to the green diamond, beside the caption
var _marker: Control             # DAY 1 (tutorial): green diamond over where the current order is
var marker_pos: Variant = null   # world point the diamond points at (null = none); ShiftDirector.marker_target()
var _marker_t := 0.0
# toasts (top right)
var _notes_root: Control
var _notes: Array = []          # [{node, life, max, accent}]
# subtitles
var _sub_root: VBoxContainer
var _sub_chip_slot: HBoxContainer
var _sub_text: Label
var _sub_band: PanelContainer
var _sub_grad: Gradient
var _sub_time := 0.0
var _sub_fade: Tween            # fade-out of the last line; a new line cancels it

# what you say back on the radio: a short list of replies (choice_show), a triangle in front of the one you are on
signal choice_made(index: int)
var _choice_root: VBoxContainer
var _choice_rows: Array = []       # [{panel, mark, text}]
var _choice_sel := 0               # the reply the triangle stands at
var _choice_at := 0                # when they came up (ms): [E] answers only a moment later (choice_ready)
var _choice_options: Array = []
var _choice_live := false          # open and waiting for a key
var _key_caps: Array = []      # [[keycap PanelContainer, action]] relabelled when keys are rebound
# reticle, prompt, observation
var _reticle: Control
var _viewfinder: Viewfinder      # the camera out (right click): set_camera_view
var _shot_flash: ColorRect      # the white flash of a shot (camera_shot)
var _target_k := 0.0
var _progress := -1.0
var _burst := 0.0
var _observe_label: Label
var _prompt_row: HBoxContainer
var _prompt_box: PanelContainer
var _prompt_text: Label
var _prompt_tw: Tween
# warning, hints
var _warn: Control
var _warn_text := ""
var _warn_t := 0.0
var _warn_age := 0.0
var _keys: PanelContainer
var _keys_t := 0.0
var _keys_tile: PanelContainer
var _keys_icon: UiIcon
var _keys_caption: Label
var _clock_override := ""        # "--:--" where time has stopped
var _items: HBoxContainer        # what you carry (bottom right)
var _flash_hint: Control         # the [F] 손전등 key hint (hidden while you have no flashlight: set_flashlight_hint)

## Names and icons of the things you can carry (Game.inventory).
const ITEMS := {"key_gate": ["열쇠", "key"], "keycard": ["키 카드", "card"], "radio": ["무전기", "radio"], "flashlight": ["플래시 라이트", "lamp"], "guide": ["지침서", "records"], "boarding_pass": ["탑승권", "card"],
	"id_card": ["신원 카드", "card"], "bag_tag": ["수하물표", "card"], "camera": ["카메라", "camera"],
	"odd_tag": ["미등록 수하물 태그", "card"], "move_log": ["실종 사고 기록", "records"], "old_camera": ["이전 근무자의 카메라", "camera"],
	"scanner": ["바코드 스캐너", "scanner"], "tag_bundle": ["엉킨 태그 묶음", "records"], "mop": ["대걸레", "mop"], "file": ["지침서 파일", "records"], "hammer": ["비상 망치", "hammer"]}
## Carried inside another (no tile of their own while you have that one): the guidelines go in the file.
const INSIDE := {"guide": "file"}
## The quiet HUD (2026-12-11, B · 정적): bone-white text straight over the scene, no panels, a soft dark shadow under
## every line so it reads on light walls.
const HUD_INK := Color("f2efe8")
## The key that uses a carried thing, shown on its tile.
const ITEM_KEYS := {"file": "tablet", "guide": "tablet", "flashlight": "flashlight", "camera": "camera"}


func _ready() -> void:
	layer = 5
	var root := Control.new()
	UiKit.full_rect(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_objective(root)
	_build_notes(root)
	_build_subtitles(root)
	_build_choice(root)
	_build_reticle(root)
	_build_stamina(root)
	_build_warning(root)
	_build_controls(root)
	_build_items(root)
	_build_marker(root)   # last: the diamond pinned to a screen edge stays above the notes
	_viewfinder = Viewfinder.new()
	_viewfinder.visible = false
	root.add_child(_viewfinder)
	root.move_child(_viewfinder, 0)    # under the rest of the HUD: the static runs over the scene, subtitles stay readable
	_shot_flash = ColorRect.new()
	_shot_flash.color = Color(1, 1, 1, 0)
	_shot_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.full_rect(_shot_flash)
	root.add_child(_shot_flash)
	_keys_t = 40.0
	Events.subtitle.connect(show_subtitle)
	Events.notify.connect(add_note)
	Events.inventory_changed.connect(refresh_items)


func _build_items(root: Control) -> void:
	_items = HBoxContainer.new()
	_items.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_items.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_items.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_items.offset_right = -60
	_items.offset_bottom = -40
	_items.alignment = BoxContainer.ALIGNMENT_END
	_items.add_theme_constant_override("separation", 34)
	_items.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_items)
	refresh_items()


## One quiet entry per carried item (an outline icon, its name, the key that uses it in small letters; no tile since
## 2026-12-11); a new one fades in.
func refresh_items() -> void:
	var had := _items.get_child_count()
	for c in _items.get_children():
		c.queue_free()
	var i := 0
	for id in Game.inventory:
		if INSIDE.has(id) and Game.has_item(INSIDE[id]):
			continue
		var it: Array = ITEMS.get(id, [id, "dot"])
		var tile := PanelContainer.new()
		tile.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(h)
		var ic := UiIcon.make(it[1], 24, Color(HUD_INK, 0.78))
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
		var name_l := UiKit.label(it[0], 20, Color(HUD_INK, 0.78), "sans", 400)
		_soft_shadow(name_l)
		name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(name_l)
		# the key that uses it, on its tile (user: "지침서를 얻으면 tab을 눌러 열 수 있고, 플래시를 얻으면 f를 눌러 킬 수
		# 있어. 이것도 ui로 안내해줘")
		if ITEM_KEYS.has(id):
			var cap := UiKit.label(Game.key_label(ITEM_KEYS[id]), UiKit.MIN_TEXT, Color(HUD_INK, 0.6), "sans", 500)
			_soft_shadow(cap)
			cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(cap)
		_items.add_child(tile)
		if i >= had:
			tile.modulate = Color(1, 1, 1, 0)
			tile.create_tween().tween_property(tile, "modulate", Color.WHITE, 0.8)
		i += 1


# =========================================================================================
# build
# =========================================================================================
func _build_objective(root: Control) -> void:
	_obj_root = VBoxContainer.new()
	_obj_root.position = Vector2(64, 50)
	_obj_root.add_theme_constant_override("separation", 0)
	_obj_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_obj_root)
	# the current order hangs in the top right corner, the notes stack up under it
	_quest_box = HBoxContainer.new()
	_quest_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_quest_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_quest_box.offset_right = -44
	_quest_box.offset_top = 44
	_quest_box.alignment = BoxContainer.ALIGNMENT_END
	_quest_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_quest_box)
	_obj_head = HBoxContainer.new()
	_obj_head.add_theme_constant_override("separation", 0)
	_obj_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_box.add_child(_obj_head)
	_obj_tile = PanelContainer.new()
	_obj_tile.custom_minimum_size = Vector2(72, 0)
	_obj_tile.add_theme_stylebox_override("panel", UiKit.box(UiKit.SIGNAL, Color(0, 0, 0, 0), 0, 0, 0))
	_obj_head.add_child(_obj_tile)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_obj_tile.add_child(cc)
	_obj_icon = UiIcon.make("order", 34, UiKit.SIGNAL_INK)
	cc.add_child(_obj_icon)
	_obj_body = PanelContainer.new()
	_obj_body.add_theme_stylebox_override("panel", UiKit.boxm(UiKit.SHADE, Vector4(18, 11, 22, 13)))
	_obj_head.add_child(_obj_body)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 2)
	bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_obj_body.add_child(bv)
	var cap_row := HBoxContainer.new()
	cap_row.add_theme_constant_override("separation", 10)
	cap_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bv.add_child(cap_row)
	_obj_caption = FlapLabel.make("OBJECTIVE · 현재 목표", UiKit.MIN_TEXT, UiKit.SIGNAL_TEXT, "display", 700)
	_obj_caption.tick_sound = false
	_obj_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap_row.add_child(_obj_caption)
	_obj_dist = UiKit.label("", UiKit.MIN_TEXT, MARKER_GREEN, "display", 700)
	_obj_dist.visible = false
	cap_row.add_child(_obj_dist)
	_objective = FlapLabel.make("", 27, UiKit.TEXT, "sans", 700)
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.custom_minimum_size = Vector2(430, 0)
	bv.add_child(_objective)
	_obj_head.visible = false
	# meta row: clock · phase · zone
	var meta := PanelContainer.new()
	meta.add_theme_stylebox_override("panel", UiKit.boxm(Color(0.035, 0.043, 0.055, 0.62), Vector4(14, 6, 16, 7)))
	meta.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	meta.visible = false                     # no clock on screen (user, 2026-11-05: "왼쪽위에 시간ui지워")
	_obj_root.add_child(meta)
	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 12)
	mh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meta.add_child(mh)
	_clock = FlapLabel.make(Game.clock_text(), 20, UiKit.TEXT, "display", 700)
	_clock.tick_sound = false
	_clock.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mh.add_child(_clock)
	_phase_box = PanelContainer.new()
	_phase_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mh.add_child(_phase_box)
	_phase_chip = UiKit.label("", UiKit.MIN_TEXT, UiKit.INK_0, "display", 700)
	_phase_box.add_child(_phase_chip)
	_refresh_phase_chip()
	_build_tasks()


## The to-do list, top left (user: "왼쪽 상단에 지금 해야 할 목록이 ui로 뜨는데 … 체크 표시 되면서 사라지게"; then
## "to do 오늘할일 지워. 그냥 할 일만 써놔"): just the lines, no heading, a box beside each. task_show(text) adds a line,
## task_done(text) ticks that one, dims it, and a moment later it goes; the panel goes with the last line.
var _task_box: PanelContainer
var _task_list: VBoxContainer
var _tasks: Array[Dictionary] = []     # {key, row, tick, icon, text, done}
var _task_tw: Tween


func _build_tasks() -> void:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_obj_root.add_child(gap)
	_task_box = PanelContainer.new()
	_task_box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())     # no panel: lines over the scene
	_task_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_task_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_obj_root.add_child(_task_box)
	_task_list = VBoxContainer.new()
	_task_list.add_theme_constant_override("separation", 12)
	_task_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_task_box.add_child(_task_list)
	_task_box.visible = false


## Adds `text` to the to-do list (the list fades in if it was empty). A short dash in front of each line; a part in
## [b] … [/b] shows brighter and a little heavier (the quiet look of 2026-12-11 — it was yellow before).
func task_show(text: String) -> void:
	if _task_find(text) >= 0:
		return
	for t2 in _tasks.duplicate():           # ticked lines still on their way out go now
		if t2.done:
			_tasks.erase(t2)
			(t2.row as Node).queue_free()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_task_list.add_child(row)
	var dash := ColorRect.new()
	dash.color = Color(HUD_INK, 0.7)
	dash.custom_minimum_size = Vector2(21, 1.5)
	dash.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(dash)
	var label := UiKit.rich(text, 24, Color(HUD_INK, 0.88), "sans")
	label.add_theme_font_override("bold_font", UiKit.font("sans", 600))
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = label.text.replace("[b]", "[b][color=#fbf9f4]").replace("[/b]", "[/color][/b]")
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_soft_shadow(label)
	row.add_child(label)
	_tasks.append({"key": text, "row": row, "tick": dash, "icon": null, "text": label, "done": false})
	if not _task_box.visible or (_task_tw and _task_tw.is_valid()):
		if _task_tw and _task_tw.is_valid():
			_task_tw.kill()
		if not _task_box.visible:
			_task_box.modulate.a = 0.0
		_task_box.visible = true
		_task_tw = _task_box.create_tween()
		_task_tw.tween_property(_task_box, "modulate:a", 1.0, 0.8)
	else:
		row.modulate.a = 0.0
		row.create_tween().tween_property(row, "modulate:a", 1.0, 0.8)


## `text` is done: the line is struck through and dims, and a moment later it goes (with the list, if it was the
## last one).
func task_done(text: String) -> void:
	var i := _task_find(text)
	if i < 0 or _tasks[i].done:
		return
	var task: Dictionary = _tasks[i]
	task.done = true
	var label: RichTextLabel = task.text
	label.text = "[s]%s[/s]" % label.text
	(task.tick as ColorRect).color = Color(HUD_INK, 0.45)
	label.create_tween().tween_property(label, "modulate", Color(1, 1, 1, 0.62), 0.4)
	Snd.play("ui_notify", -12.0, 1.1)
	var row: HBoxContainer = task.row
	var tw := row.create_tween()
	tw.tween_interval(1.75)
	tw.tween_callback(func(): _task_drop(task))


## The visible lines' text (U+2060 joiners taken out) and whether each is ticked — for the story test.
func task_lines() -> Array[String]:
	var out: Array[String] = []
	for task in _tasks:
		out.append(("[x] " if task.done else "[ ] ") + (task.text as RichTextLabel).get_parsed_text().replace(String.chr(0x2060), ""))
	return out


func _task_find(text: String) -> int:
	for i in _tasks.size():
		if _tasks[i].key == text:
			return i
	return -1


func _task_drop(task: Dictionary) -> void:
	var row: HBoxContainer = task.row
	if not is_instance_valid(row):
		return
	var others := _tasks.filter(func(t2: Dictionary): return t2 != task and not t2.done)
	if others.is_empty():
		# the last open line: the whole panel fades out, then every line goes
		if _task_tw and _task_tw.is_valid():
			_task_tw.kill()
		_task_tw = _task_box.create_tween()
		_task_tw.tween_property(_task_box, "modulate:a", 0.0, 0.8)
		_task_tw.tween_callback(func():
			for t2 in _tasks.duplicate():
				if t2.done:
					_tasks.erase(t2)
					(t2.row as Node).queue_free()
			_task_box.visible = _tasks.size() > 0
			_task_box.modulate.a = 1.0)
	else:
		var tw := row.create_tween()
		tw.tween_property(row, "modulate:a", 0.0, 0.6)
		tw.tween_callback(func():
			_tasks.erase(task)
			row.queue_free())


## DAY 1 is the tutorial: the current order's place gets a green diamond, on screen or pinned to the screen edge
## in its direction, with the distance under it.
const MARKER_GREEN := Color(0.3, 0.92, 0.45)


func _build_marker(root: Control) -> void:
	_marker = Control.new()
	UiKit.full_rect(_marker)
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marker.draw.connect(_draw_marker)
	root.add_child(_marker)


func set_marker(pos: Variant) -> void:
	marker_pos = pos


func _draw_marker() -> void:
	if marker_pos == null or player == null or player.camera == null:
		return
	var cam := player.camera
	var wp: Vector3 = marker_pos
	var vs := _marker.size
	var dist := cam.global_position.distance_to(wp)
	var a := clampf((dist - 1.6) / 1.4, 0.0, 1.0)      # fades out once you are there
	if a <= 0.0:
		return
	var edge := 64.0
	var inner := Rect2(Vector2(edge, edge), vs - Vector2(edge, edge) * 2.0)
	var behind := cam.is_position_behind(wp)
	var sp := cam.unproject_position(wp)
	var off := behind or not inner.has_point(sp)
	var out_dir := Vector2.ZERO
	if off:
		# pinned to the screen edge, in the target's direction
		var c := vs * 0.5
		var d := (sp - c) if not behind else (c - sp)
		if d.length() < 1.0:
			d = Vector2(0, 1)
		var k := minf(absf(inner.size.x * 0.5 / d.x) if absf(d.x) > 0.001 else INF, absf(inner.size.y * 0.5 / d.y) if absf(d.y) > 0.001 else INF)
		sp = c + d * k
		out_dir = d.normalized()
	else:
		sp.y += sin(_marker_t * 3.2) * 4.0
	var r := 13.0
	var pts := PackedVector2Array([sp + Vector2(0, -r), sp + Vector2(r, 0), sp + Vector2(0, r), sp + Vector2(-r, 0)])
	var glow := PackedVector2Array([sp + Vector2(0, -r - 6), sp + Vector2(r + 6, 0), sp + Vector2(0, r + 6), sp + Vector2(-r - 6, 0)])
	_marker.draw_colored_polygon(glow, Color(MARKER_GREEN, 0.18 * a))
	_marker.draw_colored_polygon(pts, Color(MARKER_GREEN, 0.92 * a))
	pts.append(pts[0])
	_marker.draw_polyline(pts, Color(0.02, 0.12, 0.05, 0.9 * a), 2.0, true)
	var ri := r * 0.42
	_marker.draw_colored_polygon(PackedVector2Array([sp + Vector2(0, -ri), sp + Vector2(ri, 0), sp + Vector2(0, ri), sp + Vector2(-ri, 0)]), Color(0.9, 1.0, 0.92, 0.85 * a))
	if off:
		var tip := sp + out_dir * (r + 14.0)
		var side := Vector2(-out_dir.y, out_dir.x) * 7.0
		_marker.draw_colored_polygon(PackedVector2Array([tip, sp + out_dir * (r + 5.0) + side, sp + out_dir * (r + 5.0) - side]), Color(MARKER_GREEN, 0.92 * a))
	var font := UiKit.font("display", 700)
	var txt := "%d m" % roundi(dist)
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var tp := sp + Vector2(-tw * 0.5, r + 24.0)
	if off and out_dir.y > 0.5:
		tp.y = sp.y - r - 12.0          # pinned to the bottom edge: the distance goes above
	_marker.draw_string_outline(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 5, Color(0, 0, 0, 0.7 * a))
	_marker.draw_string(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.92, 1.0, 0.94, a))


func _refresh_phase_chip() -> void:
	_phase_chip.text = chip_text
	_phase_box.visible = chip_text != ""
	var bg := UiKit.NAVY_TEXT if _boarding else UiKit.TEXT
	_phase_chip.add_theme_color_override("font_color", UiKit.NAVY if _boarding else UiKit.INK_0)
	_phase_box.add_theme_stylebox_override("panel", UiKit.boxm(bg, Vector4(8, 1, 8, 2)))


## Signage accent: signal blue, or boarding-pass cream once the terminal takes over (75%+).
func _accent() -> Color:
	return UiKit.NAVY_TEXT if _boarding else UiKit.SIGNAL


## The accent for text and thin marks on the dark HUD (the deep blue fill is too dark to read there).
func _accent_text() -> Color:
	return UiKit.NAVY_TEXT if _boarding else UiKit.SIGNAL_TEXT


func _build_notes(root: Control) -> void:
	_notes_root = Control.new()
	_notes_root.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_notes_root.offset_left = -666
	_notes_root.offset_right = -66
	_notes_root.offset_top = 56
	_notes_root.offset_bottom = 700
	_notes_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notes_root.clip_contents = false
	root.add_child(_notes_root)


func _build_subtitles(root: Control) -> void:
	_sub_root = VBoxContainer.new()
	_sub_root.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_sub_root.offset_left = -620
	_sub_root.offset_right = 620
	_sub_root.offset_top = -310
	_sub_root.offset_bottom = -156
	_sub_root.alignment = BoxContainer.ALIGNMENT_END
	_sub_root.add_theme_constant_override("separation", 6)
	_sub_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_sub_root)
	_sub_chip_slot = HBoxContainer.new()
	_sub_chip_slot.alignment = BoxContainer.ALIGNMENT_CENTER
	_sub_chip_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_root.add_child(_sub_chip_slot)
	_sub_band = PanelContainer.new()
	var band := StyleBoxTexture.new()
	_sub_grad = Gradient.new()
	_sub_grad.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	_set_sub_bg(0.62)
	var gt := GradientTexture2D.new()
	gt.gradient = _sub_grad
	gt.width = 256
	gt.height = 4
	band.texture = gt
	band.content_margin_left = 60
	band.content_margin_right = 60
	band.content_margin_top = 12
	band.content_margin_bottom = 14
	_sub_band.add_theme_stylebox_override("panel", band)
	_sub_band.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sub_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_root.add_child(_sub_band)
	_sub_text = UiKit.label("", 30, Color("f4f1ea"))
	_sub_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_text.custom_minimum_size = Vector2(1080, 0)
	_soft_shadow(_sub_text)
	_sub_text.add_theme_constant_override("line_spacing", 4)
	_sub_band.add_child(_sub_text)
	_sub_root.visible = false


func _set_sub_bg(a: float) -> void:
	a *= 0.55        # the quiet look: a soft wash behind the line rather than a band (Settings › 자막 배경 still scales it)
	_sub_grad.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, a), Color(0, 0, 0, a), Color(0, 0, 0, 0)])


# =========================================================================================
# the running bar
# =========================================================================================
const STAM_SIZE := Vector2(320, 7)
var _stam: Control
var _stam_k := 1.0                 # what it shows (0 .. 1)
var _stam_full_t := 9.0            # seconds since it was full again


## How much running is left (Player.stamina; user, 2026-12-15: "달리기 스테미나 있었으면 좋겠어"): a thin line low in the
## middle that shrinks to its centre as you run. Only there while it is not full; red when little is left, and red and
## breathing while you are winded (run right out: Player.winded).
func _build_stamina(root: Control) -> void:
	_stam = Control.new()
	_stam.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_stam.offset_left = -STAM_SIZE.x * 0.5
	_stam.offset_right = STAM_SIZE.x * 0.5
	_stam.offset_top = -92.0
	_stam.offset_bottom = -92.0 + STAM_SIZE.y
	_stam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stam.modulate.a = 0.0
	_stam.draw.connect(_draw_stamina)
	root.add_child(_stam)


func _draw_stamina() -> void:
	var w := STAM_SIZE.x
	var h := STAM_SIZE.y
	_stam.draw_rect(Rect2(-2, -2, w + 4, h + 4), Color(0, 0, 0, 0.5))
	_stam.draw_rect(Rect2(0, 0, w, h), Color(HUD_INK, 0.2))
	var winded := player != null and player.winded
	var ink := Color(HUD_INK, 0.9).lerp(Color(UiKit.ALERT, 0.95), smoothstep(0.34, 0.16, _stam_k))
	if winded:
		ink = Color(UiKit.ALERT, 0.6 + 0.35 * sin(Time.get_ticks_msec() * 0.009))
	var fw := w * _stam_k
	if fw > 0.5:
		_stam.draw_rect(Rect2((w - fw) * 0.5, 0, fw, h), ink)


func _update_stamina(delta: float) -> void:
	if player == null:
		return
	var k := clampf(player.stamina / Player.STAMINA_MAX, 0.0, 1.0)
	_stam_k = k
	_stam_full_t = 0.0 if k < 0.995 else _stam_full_t + delta
	var want := 1.0 if _stam_full_t < 0.6 and player.controls_enabled and not player.cutscene else 0.0
	_stam.modulate.a = move_toward(_stam.modulate.a, want, delta * (6.0 if want > 0.5 else 2.0))
	if _stam.modulate.a > 0.0:
		_stam.queue_redraw()


func _build_reticle(root: Control) -> void:
	_reticle = Control.new()
	_reticle.set_anchors_preset(Control.PRESET_CENTER)
	_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reticle.draw.connect(_draw_reticle)
	root.add_child(_reticle)
	_observe_label = UiKit.caption("", UiKit.SIGNAL_TEXT, 16)
	_observe_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_observe_label.set_anchors_preset(Control.PRESET_CENTER)
	_observe_label.offset_left = -300
	_observe_label.offset_right = 300
	_observe_label.offset_top = 40
	_observe_label.offset_bottom = 62
	_observe_label.add_theme_constant_override("outline_size", 5)
	_observe_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_observe_label.modulate.a = 0.0
	root.add_child(_observe_label)
	_prompt_row = HBoxContainer.new()
	_prompt_row.set_anchors_preset(Control.PRESET_CENTER)
	_prompt_row.offset_left = -500
	_prompt_row.offset_right = 500
	_prompt_row.offset_top = 72
	_prompt_row.offset_bottom = 118
	_prompt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_prompt_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_prompt_row)
	_prompt_box = PanelContainer.new()
	_prompt_box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())     # no plate: the key ring and the words
	_prompt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_row.add_child(_prompt_box)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 12)
	ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_box.add_child(ph)
	var use_cap := UiKit.keycap("E", 21)
	use_cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_key_caps.append([use_cap, "interact"])
	ph.add_child(use_cap)
	_prompt_text = UiKit.label("", 25, Color(HUD_INK, 0.94), "sans", 400)
	_soft_shadow(_prompt_text)
	_prompt_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ph.add_child(_prompt_text)
	_prompt_row.modulate.a = 0.0


## Control guide (bottom left): a sign panel with a keyboard tile, a WASD cluster and grouped keys.
func _build_controls(root: Control) -> void:
	_keys = PanelContainer.new()
	_keys.add_theme_stylebox_override("panel", StyleBoxEmpty.new())        # no plate (2026-12-11)
	_keys.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_keys.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_keys.offset_left = 44
	_keys.offset_top = -40
	_keys.offset_bottom = -40
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_keys)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 0)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys.add_child(h)
	_keys_tile = PanelContainer.new()
	_keys_tile.custom_minimum_size = Vector2(58, 0)
	_keys_tile.add_theme_stylebox_override("panel", UiKit.box(UiKit.SIGNAL, Color(0, 0, 0, 0), 0, 0, 0))
	_keys_tile.visible = false
	h.add_child(_keys_tile)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys_tile.add_child(cc)
	_keys_icon = UiIcon.make("keyboard", 32, UiKit.SIGNAL_INK)
	cc.add_child(_keys_icon)
	var body := MarginContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in [["margin_left", 18], ["margin_top", 10], ["margin_right", 22], ["margin_bottom", 12]]:
		body.add_theme_constant_override(side[0], side[1])
	h.add_child(body)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(v)
	_keys_caption = UiKit.caption("CONTROLS · 조작 안내", UiKit.TEXT_MUTE)
	v.add_child(_keys_caption)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(row)
	# movement cluster
	var mv := HBoxContainer.new()
	mv.add_theme_constant_override("separation", 10)
	row.add_child(mv)
	var cluster := VBoxContainer.new()
	cluster.add_theme_constant_override("separation", 3)
	mv.add_child(cluster)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	cluster.add_child(top)
	var w_cap := UiKit.keycap("W", 15, false)
	_key_caps.append([w_cap, "move_forward"])
	top.add_child(w_cap)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 3)
	cluster.add_child(bottom)
	for k in [["A", "move_left"], ["S", "move_back"], ["D", "move_right"]]:
		var kc := UiKit.keycap(k[0], 15, false)
		_key_caps.append([kc, k[1]])
		bottom.add_child(kc)
	mv.add_child(_guide_label("이동", "MOVE"))
	for group in [[["sprint", "달리기", "SPRINT"]], [["interact", "상호작용", "USE"], ["flashlight", "손전등", "LIGHT"]],
			[["tablet", "태블릿", "TABLET"], ["pause", "메뉴", "MENU"]]]:
		var sep := ColorRect.new()
		sep.color = Color(1, 1, 1, 0.12)
		sep.custom_minimum_size = Vector2(1, 46)
		sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(sep)
		for it in group:
			var item := HBoxContainer.new()
			item.add_theme_constant_override("separation", 8)
			if it[0] == "flashlight":
				_flash_hint = item
			var cap := UiKit.keycap(Game.key_label(it[0]), UiKit.MIN_TEXT, false)
			cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_key_caps.append([cap, it[0]])
			item.add_child(cap)
			item.add_child(_guide_label(it[1], it[2]))
			row.add_child(item)


## Korean action name (read in play, 18px) over a quiet English sign sub-label.
func _guide_label(kr: String, en: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", -3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UiKit.label(kr, 18, UiKit.TEXT, "sans", 500))
	if not UiKit.same(kr, en):     # in English the sub-label would repeat the action name
		v.add_child(UiKit.label(en, 14, UiKit.TEXT_MUTE, "display", 700))
	return v


func _build_warning(root: Control) -> void:
	_warn = Control.new()
	_warn.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	_warn.anchor_top = 0.5
	_warn.anchor_bottom = 0.5
	_warn.offset_top = -250
	_warn.offset_bottom = -158
	_warn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_warn.draw.connect(_draw_warning)
	root.add_child(_warn)


# =========================================================================================
# per frame
# =========================================================================================
func _process(delta: float) -> void:
	# safety net: no target, no fade running, yet the prompt still shows -> fade it out
	if not has_target and _prompt_row.modulate.a > 0.0 and not (_prompt_tw and _prompt_tw.is_running()):
		_prompt_row.modulate.a = move_toward(_prompt_row.modulate.a, 0.0, delta * 8.0)
	# subtitles
	if _sub_time > 0.0:
		_sub_time -= delta
		if _sub_time <= 0.0:
			_sub_fade = create_tween()
			_sub_fade.tween_property(_sub_root, "modulate:a", 0.0, 0.3)
			_sub_fade.tween_callback(func(): _sub_root.visible = false)
	# warning
	if _warn_t > 0.0:
		_warn_t -= delta
		_warn_age += delta
	_warn.queue_redraw()
	# key hints
	if _keys_t > 0.0:
		_keys_t -= delta
		_keys.modulate.a = move_toward(_keys.modulate.a, clampf(_keys_t / 3.0, 0.0, 1.0), delta * 4.0)
		_keys.visible = _keys_t > 0.0
	# meta row
	if _clock_override != "":
		_clock.flap_to(_clock_override, false)
	else:
		_clock.flap_to(Game.clock_text())
	# reticle
	_target_k = move_toward(_target_k, 1.0 if has_target else 0.0, delta * 7.0)
	_burst = move_toward(_burst, 0.0, delta * 1.8)
	_reticle.queue_redraw()
	_update_notes(delta)
	_update_stamina(delta)
	# DAY 1 diamond and its distance in the order panel; the notes stack starts under the order panel
	_marker_t += delta
	_marker.queue_redraw()
	var showing := marker_pos != null and _obj_head.visible and player != null and player.camera != null
	_obj_dist.visible = showing
	if showing:
		_obj_dist.text = "◆ %d m" % roundi(player.camera.global_position.distance_to(marker_pos))
	var top := 56.0 + (_obj_head.size.y + 14.0 if _obj_head.visible and _obj_head.modulate.a > 0.1 else 0.0)
	_notes_root.offset_top = lerpf(_notes_root.offset_top, top, 1.0 - exp(-delta * 10.0))
	_notes_root.offset_bottom = _notes_root.offset_top + 656.0


# =========================================================================================
# objective
# =========================================================================================
func set_objective(text: String) -> void:
	text = UiKit.t(text)
	_obj_text = text
	if text == "":
		if _obj_head.visible:
			if _obj_fade:
				_obj_fade.kill()
			_obj_fade = create_tween()
			_obj_fade.tween_property(_obj_head, "modulate:a", 0.0, 0.18)
			_obj_fade.tween_callback(func():
				if _obj_text == "":
					_obj_head.visible = false)
		return
	# the next order usually follows straight on: stop the last one's fade-out, or it would hide this one
	if _obj_fade:
		_obj_fade.kill()
		_obj_fade = null
	var was_hidden := not _obj_head.visible or _obj_head.modulate.a < 0.5
	_obj_head.visible = true
	_obj_head.modulate.a = 1.0
	_objective.flap_to(_shown(text), not was_hidden, 0.0)
	if was_hidden:
		_objective.flap_to(_shown(text), false)
		_obj_head.pivot_offset = Vector2(0, 0)
		_obj_head.scale = Vector2(0.0, 1.0)
		var tw := create_tween()
		tw.tween_property(_obj_head, "scale:x", 1.0, 0.32).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		var txt := _shown(text)
		_objective.text = ""
		tw.tween_callback(func(): _objective.flap_to(txt))
	# the icon tile flashes like a sign switching on
	_obj_tile.modulate = Color(2.2, 2.2, 2.2)
	create_tween().tween_property(_obj_tile, "modulate", Color.WHITE, 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)


func _shown(text: String) -> String:
	return text


## The clock as the meta row shows it ("--:--" once the story has taken the time away).
func clock_shown() -> String:
	return _clock_override if _clock_override != "" else Game.clock_text()


func set_clock_override(text: String) -> void:
	_clock_override = text


## The small chip beside the clock ("" hides it).
func set_chip(text: String) -> void:
	chip_text = text
	_refresh_phase_chip()


func _sync_boarding() -> void:
	pass


# =========================================================================================
# prompt, observation, hints, warning
# =========================================================================================
func set_prompt(text: String) -> void:
	var had := has_target
	has_target = text != ""
	if has_target:
		_prompt_text.text = UiKit.keep_all(UiKit.t(text))
	if has_target == had:
		return
	# one fade at a time: a show still running when the hide starts (it is the longer of the two) used to finish
	# last and leave the prompt on screen with nothing targeted (seen after alt-tab)
	if _prompt_tw and _prompt_tw.is_valid():
		_prompt_tw.kill()
	var tw := _prompt_row.create_tween().set_parallel(true)
	_prompt_tw = tw
	if has_target:
		_prompt_row.offset_top = 82
		_prompt_row.offset_bottom = 128
		tw.tween_property(_prompt_row, "modulate:a", 1.0, 0.16)
		tw.tween_property(_prompt_row, "offset_top", 72.0, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(_prompt_row, "offset_bottom", 118.0, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(_prompt_row, "modulate:a", 0.0, 0.12)


func set_inspect_progress(v: float) -> void:
	if v < 0.0 and _progress >= 0.97:
		_burst = 1.0
	_progress = v
	if v >= 0.0:
		_observe_label.text = UiKit.t("OBSERVING · 관찰 중 %d%%") % int(clampf(v, 0.0, 1.0) * 100.0)
		_observe_label.modulate.a = 1.0
	elif _burst > 0.9:
		_observe_label.text = UiKit.t("OBSERVED · 관찰 완료")
		_observe_label.add_theme_color_override("font_color", UiKit.CLEAR)
		var tw := _observe_label.create_tween()
		tw.tween_interval(0.7)
		tw.tween_property(_observe_label, "modulate:a", 0.0, 0.3)
		tw.tween_callback(func(): _observe_label.add_theme_color_override("font_color", _accent_text()))
	elif _observe_label.modulate.a > 0.0 and _burst <= 0.0:
		_observe_label.modulate.a = 0.0


## Key caps follow the current bindings (Settings › 조작 › 키 설정).
func refresh_keys() -> void:
	for kc in _key_caps:
		var l := (kc[0] as Control).get_child(0) as Label
		l.text = Game.key_label(kc[1])


## Hides the controls guide (bottom left) now (Shift1: no key guide on screen at the start — user: "맨 처음에 왼쪽아래
## ui로 키보드 뭐 눌러야 하는지 알려주는거 없애줘").
func hide_key_hints() -> void:
	_keys_t = 0.0
	_keys.visible = false
	_keys.modulate.a = 0.0


## The camera out (the right mouse button, Player.camera_mode): the viewfinder over the screen; put away, gone.
func set_camera_view(on: bool) -> void:
	_viewfinder.visible = on
	_viewfinder.shots = Game.photos.size()
	_viewfinder.queue_redraw()
	_reticle_root_visible(not on)


## A shot: the frame is taken without the HUD on it (Game.photos keeps it, a 640 px copy), then a white flash.
func camera_shot() -> void:
	var cap := DisplayServer.get_name() != "headless"
	if cap:
		visible = false
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		visible = true
		if img and not img.is_empty():
			img.resize(640, int(640.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_BILINEAR)
			Game.photos.append(img)
	else:
		Game.photos.append(Image.create(4, 3, false, Image.FORMAT_RGB8))
	_viewfinder.shots = Game.photos.size()
	_viewfinder.queue_redraw()
	_shot_flash.color.a = 0.85
	_shot_flash.create_tween().tween_property(_shot_flash, "color:a", 0.0, 0.35)


func _reticle_root_visible(on: bool) -> void:
	if _reticle:
		_reticle.visible = on


## Shows or hides the [F] 손전등 key hint (Shift1 hides it until you have found a flashlight).
func set_flashlight_hint(on: bool) -> void:
	if _flash_hint:
		_flash_hint.visible = on


func show_key_hints(seconds := 30.0) -> void:
	refresh_keys()
	var hidden := not _keys.visible or _keys.modulate.a < 0.1
	_keys_t = seconds
	_keys.visible = true
	if hidden:
		_keys.offset_bottom = -20.0
		_keys.offset_top = -20.0
		_keys.modulate.a = 0.0
		var tw := _keys.create_tween().set_parallel(true)
		tw.tween_property(_keys, "offset_bottom", -40.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(_keys, "offset_top", -40.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func flash_warning(text: String, seconds := 0.6) -> void:
	if _warn_t <= 0.0 or text != _warn_text:
		Snd.play("ui_alert", -14.0, 0.8)
		if _warn_t <= 0.0:
			_warn_age = 0.0
	_warn_text = UiKit.t(text)
	_warn_t = maxf(_warn_t, seconds)


## Rule warning: the words in pale red over the scene between two red hairlines that pulse, a small spaced caption
## above (no plate or hazard tile since the 2026-12-11 restyle). Only the lines pulse; the text stays steady.
func _draw_warning() -> void:
	if _warn_t <= 0.0 or _warn_text == "":
		return
	var w := _warn.size.x
	var h := _warn.size.y
	var a := clampf(_warn_t * 4.0, 0.0, 1.0) * ease(clampf(_warn_age / 0.25, 0.0, 1.0), 0.4)
	var t := Time.get_ticks_msec() / 1000.0
	var pulse := 1.0 if Game.settings.reduce_motion else 0.55 + 0.45 * absf(sin(t * 5.0))
	var f := UiKit.font("sans", 500)
	var fs := 32
	var tw := f.get_string_size(_warn_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var cx := w * 0.5
	var lw := maxf(tw + 120.0, 360.0)
	var red := Color("c8463a")
	# a soft dark wash behind, so it reads on anything
	for i in range(6, 0, -1):
		var r := Rect2(cx - lw * 0.5 - i * 14.0, 4.0 - i * 3.0, lw + i * 28.0, h - 8.0 + i * 6.0)
		_warn.draw_rect(r, Color(0, 0, 0, 0.05 * a))
	_warn.draw_line(Vector2(cx - lw * 0.5, 6.0), Vector2(cx + lw * 0.5, 6.0), Color(red, 0.75 * a * pulse), 1.5)
	_warn.draw_line(Vector2(cx - lw * 0.5, h - 6.0), Vector2(cx + lw * 0.5, h - 6.0), Color(red, 0.75 * a * pulse), 1.5)
	var cap := UiKit.t("WARNING · 수칙 경고")
	var fc := UiKit.font("sans", 500)
	var cw := fc.get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.MIN_TEXT).x
	_warn.draw_string(fc, Vector2(cx - cw * 0.5, 30.0), cap, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.MIN_TEXT, Color(red.lightened(0.2), a))
	var base := h * 0.5 + 12.0 + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5 - 4.0
	_warn.draw_string(f, Vector2(cx - tw * 0.5, base + 2.0), _warn_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.7 * a))
	_warn.draw_string(f, Vector2(cx - tw * 0.5, base), _warn_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(Color("f1d3cc"), a))


func _draw_reticle() -> void:
	if player and (player.eyes > 0.5 or not player.controls_enabled):
		return
	var k := _target_k
	var r := _reticle
	# a small soft dot; over something usable a thin ring opens round it (no corner brackets since 2026-12-11)
	if Game.settings.crosshair or k > 0.01:
		var a := (0.62 if Game.settings.crosshair else 0.0) + 0.3 * k
		r.draw_circle(Vector2.ZERO, 3.6, Color(0, 0, 0, 0.28 * a))
		r.draw_circle(Vector2.ZERO, 2.4 + k * 0.4, Color(HUD_INK, a))
	if k > 0.01:
		var rad := 9.0 + (1.0 - k) * 6.0
		r.draw_arc(Vector2.ZERO, rad, 0.0, TAU, 48, Color(0, 0, 0, 0.3 * k), 3.0, true)
		r.draw_arc(Vector2.ZERO, rad, 0.0, TAU, 48, Color(HUD_INK, 0.6 * k), 1.2, true)
	if _progress >= 0.0:
		r.draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 64, Color(1, 1, 1, 0.16), 4.0, true)
		var p := clampf(_progress, 0.0, 1.0)
		if p > 0.0:
			r.draw_arc(Vector2.ZERO, 30.0, -PI * 0.5, -PI * 0.5 + TAU * p, 64, _accent_text(), 4.0, true)
	if _burst > 0.0:
		var b := _burst
		r.draw_arc(Vector2.ZERO, 30.0 + (1.0 - b) * 46.0, 0.0, TAU, 64, Color(UiKit.CLEAR, b), 3.0 + b * 2.0, true)
		r.draw_polyline(PackedVector2Array([Vector2(-8, 0), Vector2(-2, 6), Vector2(9, -7)]), Color(UiKit.CLEAR, b), 3.0, true)


# =========================================================================================
# radio replies
# =========================================================================================
## Where the replies come up: over the subtitles, bottom centre, a line per reply with its number (`caption` is no longer
## shown).
func _build_choice(root: Control) -> void:
	_choice_root = VBoxContainer.new()
	_choice_root.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_choice_root.offset_left = -440
	_choice_root.offset_right = 440
	_choice_root.offset_top = -560
	_choice_root.offset_bottom = -322
	_choice_root.alignment = BoxContainer.ALIGNMENT_END
	_choice_root.add_theme_constant_override("separation", 8)
	_choice_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_root.visible = false
	root.add_child(_choice_root)


## The triangle in front of a reply: filled on the one you are on, a thin outline on the others.
class ChoiceMark extends Control:
	var on := false:
		set(v):
			on = v
			queue_redraw()

	func _init() -> void:
		custom_minimum_size = Vector2(16, 20)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var p := PackedVector2Array([Vector2(1, 1), Vector2(15, 10), Vector2(1, 19)])
		if on:
			draw_colored_polygon(p, Color("fbf9f4"))
		else:
			p.append(p[0])
			draw_polyline(p, Color(HUD_INK, 0.42), 1.5, true)


## Shows `options` (what you can say back) and waits: rows all of one size, a triangle in front of each, filled on the
## one you are on (user, 2026-12-15: "앞에 삼각형 토글로 해줘 그리고 선택지의 크기는 둘다 같게"; numbers before). ↑ / ↓ or
## the wheel moves it (choice_move), [E] or a click answers; the number keys still pick one at once (GameUI._input);
## then choice_made(index) fires. The rest of the controls stay yours while it is up.
func choice_show(options: Array, _caption := "무전 응답") -> void:
	for c in _choice_root.get_children():
		c.queue_free()
	_choice_rows.clear()
	_choice_options = options.duplicate()
	var list := VBoxContainer.new()                     # (its rows fill it: every one as wide as the longest)
	list.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_theme_constant_override("separation", 8)
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_root.add_child(list)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_root.add_child(gap)
	for i in options.size():
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(460, 54)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(row)
		var mark := ChoiceMark.new()
		row.add_child(mark)
		var text := UiKit.label(UiKit.keep_all(UiKit.t(str(options[i]))), 27, Color("dcd7ce"), "sans", 400)
		text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_soft_shadow(text)
		row.add_child(text)
		list.add_child(panel)
		_choice_rows.append({"panel": panel, "mark": mark, "text": text})
		panel.modulate.a = 0.0
		var tw := panel.create_tween()
		tw.tween_interval(0.12 * i)
		tw.tween_property(panel, "modulate:a", 1.0, 0.4)
	var keys := UiKit.key_hints([["↑↓", "고르기"], [Game.key_label("interact"), "대답하기"]], UiKit.MIN_TEXT, Color(HUD_INK, 0.62), false)
	keys.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_choice_root.add_child(keys)
	_choice_sel = 0
	_choice_at = Time.get_ticks_msec()
	_choice_look()
	_choice_root.visible = true
	_choice_root.modulate.a = 1.0
	_choice_live = true
	Snd.play("ui_click", -14.0, 1.3, "SFX")


## The rows as the triangle stands: the same size all, only the triangle, the ink and the band behind tell them apart.
func _choice_look() -> void:
	for k in _choice_rows.size():
		var r: Dictionary = _choice_rows[k]
		var on := k == _choice_sel
		(r.mark as ChoiceMark).on = on
		(r.text as Label).add_theme_color_override("font_color", Color("fbf9f4") if on else Color(HUD_INK, 0.56))
		var band := UiKit.boxm(Color(0, 0, 0, 0.5 if on else 0.24), Vector4(22, 8, 30, 8))
		band.set_corner_radius_all(3)
		(r.panel as PanelContainer).add_theme_stylebox_override("panel", band)


## Moves the triangle `dir` replies on (round from the last to the first).
func choice_move(dir: int) -> void:
	if not _choice_live or _choice_rows.size() < 2:
		return
	_choice_sel = posmod(_choice_sel + dir, _choice_rows.size())
	_choice_look()
	Snd.play("ui_click", -18.0, 1.5, "SFX")


## The reply the triangle stands at.
func choice_selected() -> int:
	return _choice_sel


## Whether [E] / a click may answer yet: not in the first moment, when it was meant for something else.
func choice_ready() -> bool:
	return _choice_live and Time.get_ticks_msec() - _choice_at > 400


func choice_open() -> bool:
	return _choice_live


## The replies on offer (untranslated), for tests.
func choice_options() -> Array:
	return _choice_options.duplicate() if _choice_live else []


## Picks reply `i` (0-based): its line goes bright, the others dim, they go, choice_made(i).
func choice_pick(i: int) -> void:
	if not _choice_live or i < 0 or i >= _choice_rows.size():
		return
	_choice_live = false
	Snd.play("ui_click", -10.0, 1.0, "SFX")
	_choice_sel = i
	_choice_look()
	for k in _choice_rows.size():
		var r: Dictionary = _choice_rows[k]
		if k != i:
			(r.panel as Control).create_tween().tween_property(r.panel, "modulate:a", 0.3, 0.15)
	var tw := _choice_root.create_tween()
	tw.tween_interval(0.55)
	tw.tween_property(_choice_root, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void: _choice_root.visible = false)
	choice_made.emit(i)


## Takes the replies away without an answer (the story moved on).
func choice_hide() -> void:
	_choice_live = false
	_choice_options.clear()
	_choice_root.visible = false


# =========================================================================================
# subtitles
# =========================================================================================
## Fades the current subtitle out now (a conversation the player has stepped to its end).
func hide_subtitle() -> void:
	if _sub_time > 0.0:
		_sub_time = 0.001


func show_subtitle(speaker: String, text: String, duration: float) -> void:
	# whole line first (scripted "speaker|text" keys), else speaker and text separately (radio())
	var full := UiKit.t(text)
	var who := ""
	var body := full
	if "|" in full:
		var parts := full.split("|", true, 1)
		who = UiKit.t(parts[0])
		body = UiKit.t(parts[1])
	if not Game.settings.subtitles:
		return
	# bilingual PA (Korean then English audio) reads the same once translated: keep the line up
	if _sub_root.visible and _sub_time > 0.0 and _sub_text.text == UiKit.keep_all(body):
		_sub_time = maxf(_sub_time, duration)
		return
	for c in _sub_chip_slot.get_children():
		c.queue_free()
	_sub_text.add_theme_font_size_override("font_size", [24, 30, 36][clampi(int(Game.settings.subtitle_size), 0, 2)])
	_set_sub_bg(float(Game.settings.subtitle_bg))
	# who is talking: a small spaced line over the text (no coloured chip or icon since the 2026-12-11 restyle)
	var who_text := ""
	match speaker:
		"radio":
			who_text = "RADIO · %s" % who
		"pa":
			who_text = UiKit.corrupt(UiKit.t("PA · 안내방송")) if _boarding else UiKit.t("PA · 안내방송")
		"self":
			who_text = ""                                  # your own thought: no name over it
		"npc":
			who_text = who                                 # someone standing right there, not a radio voice
		"sound":
			who_text = UiKit.t("소리")                     # a caption for a sound, not someone talking
		_:
			who_text = who if who != "" else "SYSTEM"
	var chip: Control = null
	if who_text != "":
		var sl := UiKit.label(who_text, 19, Color("b1aca3"), "sans", 400)
		var spaced := FontVariation.new()
		spaced.base_font = UiKit.font("sans", 400)
		spaced.spacing_glyph = 3
		sl.add_theme_font_override("font", spaced)
		_soft_shadow(sl)
		chip = sl
	_sub_chip_slot.visible = chip != null                # (an empty slot would still leave its gap over the line)
	if chip:
		_sub_chip_slot.add_child(chip)
	_sub_text.add_theme_color_override("font_color", Color("d9d4cb") if speaker == "self" else (UiKit.TEXT_DIM if speaker == "sound" else Color("f4f1ea")))
	_sub_text.text = UiKit.keep_all(body)
	# a line that follows straight on (the colleague talks without radio clicks in between) must not be
	# hidden by the previous line's fade-out finishing after it appeared
	if _sub_fade and _sub_fade.is_valid():
		_sub_fade.kill()
	var was := _sub_root.visible and _sub_root.modulate.a > 0.5
	_sub_root.visible = true
	_sub_root.modulate.a = 1.0
	_sub_time = duration
	UiFx.typewrite(_sub_text, clampf(body.length() * 0.022, 0.2, 0.9))
	if not was and chip:
		chip.modulate.a = 0.0
		UiFx.fade(chip, 1.0, 0.18)


# =========================================================================================
# toasts
# =========================================================================================
const NOTE_KINDS := {
	"task": ["ORDER · 지시", "order"],
	"alert": ["URGENT · 긴급", "warn"],
	"good": ["CONFIRMED · 확인", "check"],
	"bad": ["WARNING · 경고", "warn"],
	"info": ["SYSTEM · 안내", "info"],
}


func add_note(text: String, kind: String) -> void:
	text = UiKit.t(text)
	if kind == "task":
		# the order sign already announces a new order; a toast repeating it is noise
		await get_tree().process_frame
		if _obj_text != "" and text.contains(_obj_text):
			return
	# just the line, right-aligned in the top right, a hairline fading in under it (the quiet look of 2026-12-11: no
	# tile, icon or caption); danger and urgent notes in a muted red / amber, the rest bone white
	var ink := Color(HUD_INK, 0.92)
	match kind:
		"alert":
			ink = Color("e0a06a")
		"bad":
			ink = Color("e48a7e")
	var accent := ink
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 9)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size = Vector2(600, 0)
	panel.custom_minimum_size = Vector2(600, 0)
	var l := UiKit.rich(UiKit.key_bbcode(text), 24, ink)
	l.custom_minimum_size = Vector2(600, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_soft_shadow(l)
	panel.add_child(l)
	var line := TextureRect.new()
	line.texture = _note_line()
	line.custom_minimum_size = Vector2(180, 1.5)
	line.stretch_mode = TextureRect.STRETCH_SCALE
	line.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	line.size_flags_horizontal = Control.SIZE_SHRINK_END
	line.modulate = Color(accent, 0.55)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(line)
	# (no countdown bar under it — user, 2026-12-10: "타이머 바 없애줘. 그냥 뜨고 시간되면 알아서 사라지는걸로"): it shows,
	# and goes by itself once its time is up (_update_notes)
	var rec := {"node": panel, "life": 5.0 if kind != "alert" else 7.0, "max": 5.0 if kind != "alert" else 7.0, "accent": accent}
	_notes_root.add_child(panel)
	_notes.insert(0, rec)
	panel.position = Vector2(24, 0)
	panel.modulate.a = 0.0
	var tw := panel.create_tween().set_parallel(true)
	tw.tween_property(panel, "position:x", 0.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.6)
	while _notes.size() > 3:
		_dismiss(_notes[_notes.size() - 1])


static var _note_line_tex: GradientTexture2D


## The hairline under a note: clear at its left end, toward the screen edge it shows.
static func _note_line() -> GradientTexture2D:
	if _note_line_tex == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1)])
		_note_line_tex = GradientTexture2D.new()
		_note_line_tex.gradient = g
		_note_line_tex.width = 128
		_note_line_tex.height = 1
	return _note_line_tex


func _dismiss(rec: Dictionary) -> void:
	_notes.erase(rec)
	var panel: Control = rec.node
	if not is_instance_valid(panel):
		return
	var tw := panel.create_tween().set_parallel(true)
	tw.tween_property(panel, "modulate:a", 0.0, 0.7)
	tw.chain().tween_callback(panel.queue_free)


func _update_notes(delta: float) -> void:
	var y := 0.0
	for rec in _notes.duplicate():
		var panel: Control = rec.node
		if not is_instance_valid(panel):
			_notes.erase(rec)
			continue
		rec.life -= delta
		if rec.life <= 0.0:
			_dismiss(rec)
			continue
		panel.position.y = lerpf(panel.position.y, y, 1.0 - exp(-delta * 14.0))
		y += panel.size.y + 18.0


func set_visible_all(v: bool) -> void:
	visible = v


## A soft dark shadow under HUD text (Label or RichTextLabel) so it reads over anything.
static func _soft_shadow(c: Control) -> void:
	c.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.82))
	c.add_theme_constant_override("shadow_offset_x", 0)
	c.add_theme_constant_override("shadow_offset_y", 1)
	c.add_theme_constant_override("shadow_outline_size", 7)
