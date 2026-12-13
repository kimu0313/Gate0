class_name Viewfinder
extends Control
## The camera's viewfinder over the screen while you hold the camera up (Player.camera_mode, the right mouse button — user:
## "카메라 꺼내기는 마우스 우클릭"): what is behind it with a fine grain over it (shaders/camera_static.gdshader — only grain,
## user 2026-12-11: "그냥 그레인효과만 줘 과하게 하지말고"; the static and its bursts are gone), and over that a soft dark
## edge, corner brackets, a focus box and a cross in the middle, a battery and the shot count at the top, the keys at the
## bottom. Hud shows it and flashes white on a shot; photos are taken without it (Hud.camera_shot hides the HUD), so they
## come out clean.

var shots := 0:
	set(v):
		shots = v
		if _osd:
			_osd.queue_redraw()
var _static: ColorRect
var _mat: ShaderMaterial
var _osd: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.full_rect(self)
	_static = ColorRect.new()
	UiKit.full_rect(_static)
	_static.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/camera_static.gdshader")
	_static.material = _mat
	add_child(_static)
	_osd = Control.new()
	UiKit.full_rect(_osd)
	_osd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_osd.draw.connect(_draw_osd)
	add_child(_osd)
	visibility_changed.connect(func():
		if visible:
			_osd.queue_redraw())


func _draw_osd() -> void:
	var s := size
	var ink := Color(0.93, 0.94, 0.92, 0.9)
	# a soft dark edge round the frame
	var edge := Color(0, 0, 0, 0.35)
	var b := minf(s.x, s.y) * 0.06
	_osd.draw_rect(Rect2(0, 0, s.x, b), edge)
	_osd.draw_rect(Rect2(0, s.y - b, s.x, b), edge)
	_osd.draw_rect(Rect2(0, b, b, s.y - 2.0 * b), edge)
	_osd.draw_rect(Rect2(s.x - b, b, b, s.y - 2.0 * b), edge)
	# corner brackets
	var inset := Vector2(s.x * 0.1, s.y * 0.12)
	var arm := minf(s.x, s.y) * 0.06
	var w := 3.0
	for c: Vector2 in [inset, Vector2(s.x - inset.x, inset.y), Vector2(inset.x, s.y - inset.y), s - inset]:
		var dx := arm if c.x < s.x * 0.5 else -arm
		var dy := arm if c.y < s.y * 0.5 else -arm
		_osd.draw_line(c, c + Vector2(dx, 0), ink, w)
		_osd.draw_line(c, c + Vector2(0, dy), ink, w)
	# the focus box and the cross in the middle
	var mid := s * 0.5
	var fb := Vector2(s.y * 0.11, s.y * 0.08)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := mid + Vector2(sx * fb.x, sy * fb.y)
			_osd.draw_line(p, p - Vector2(sx * fb.x * 0.35, 0), ink, 2.0)
			_osd.draw_line(p, p - Vector2(0, sy * fb.y * 0.45), ink, 2.0)
	_osd.draw_line(mid - Vector2(10, 0), mid + Vector2(10, 0), ink, 1.5)
	_osd.draw_line(mid - Vector2(0, 10), mid + Vector2(0, 10), ink, 1.5)
	# the battery and the shot count at the top
	var f := UiKit.font("mono", 500)
	var fs := 22
	var top := inset.y - 18.0
	var bat := Rect2(inset.x, top - 18.0, 40.0, 18.0)
	_osd.draw_rect(bat, ink, false, 2.0)
	_osd.draw_rect(Rect2(bat.end.x, top - 13.0, 4.0, 8.0), ink)
	_osd.draw_rect(Rect2(bat.position + Vector2(4, 4), Vector2(18, 10)), ink)
	var count := "%03d" % shots
	var cw := f.get_string_size(count, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_osd.draw_string(f, Vector2(s.x - inset.x - cw, top), count, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
	# the keys at the bottom
	var keys := "[%s] %s     [%s] %s" % [UiKit.t("좌클릭"), UiKit.t("촬영"), Game.key_label("camera"), UiKit.t("카메라 내리기")]
	var kf := UiKit.font("sans", 600)
	var kw := kf.get_string_size(keys, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	_osd.draw_string(kf, Vector2((s.x - kw) * 0.5, s.y - inset.y + 40.0), keys, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ink)
