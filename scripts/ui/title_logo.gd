class_name TitleLogo
extends Control
## "G A T E   0" in a thin serif, spaced wide, in bone white; the 0 has a faint red glow that breathes, and a short
## hairline sits under the word (the quiet B · 정적 look the user picked on 2026-12-11; it replaced the blue
## wayfinding-sign logo with its lightbox tile and arrow).

const WORD := "GATE 0"
const TRACK := 0.46          # letter spacing, in ems (as the mock-up: letter-spacing .46em)
const LINE_GAP := 24.0       # text box bottom (below the descent) to the hairline
const LINE_W := 108.0
const INK := Color(0.933, 0.918, 0.886, 0.9)
const ZERO := Color("efe9df")
const GLOW := Color(0.67, 0.12, 0.09)

var font_size := 96
var _t := 0.0
var _font: Font


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = UiKit.font("serif", 400)


func _ready() -> void:
	custom_minimum_size = _layout().size


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _layout() -> Dictionary:
	var fs := font_size
	var tr := fs * TRACK
	var w := 0.0
	for ch in WORD:
		w += _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + tr
	w -= tr                                   # no spacing after the last letter
	var h := _font.get_ascent(fs) + _font.get_descent(fs)
	return {"size": Vector2(w, h + LINE_GAP + 1.0), "w": w, "h": h, "tr": tr}


func _draw() -> void:
	var L := _layout()
	var fs := font_size
	var tr: float = L.tr
	var base := _font.get_ascent(fs)
	var x := 0.0
	var breath: float = 0.85 if Game.settings.reduce_motion else 0.75 + 0.25 * sin(_t * 1.1)
	for ch in WORD:
		var cw := _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if ch == "0":
			# a soft red halo behind the 0 only (a radial gradient), and a tight faint rim on the glyph
			var c := Vector2(x + cw * 0.5, base - _font.get_ascent(fs) * 0.36)
			var r := fs * 0.95
			draw_texture_rect(_halo(), Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(1, 1, 1, breath))
			_font.draw_string_outline(get_canvas_item(), Vector2(x, base), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5,
					Color(GLOW, 0.28 * breath))
			draw_string(_font, Vector2(x, base), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ZERO)
		elif ch != " ":
			draw_string(_font, Vector2(x, base), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
		x += cw + tr
	# the hairline under the word, centred on it
	var w: float = L.w
	var y: float = L.h + LINE_GAP
	draw_line(Vector2((w - LINE_W) * 0.5, y), Vector2((w + LINE_W) * 0.5, y), Color(INK, 0.32), 1.0)


static var _halo_tex: GradientTexture2D


static func _halo() -> GradientTexture2D:
	if _halo_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
		g.colors = PackedColorArray([Color(GLOW, 0.34), Color(GLOW, 0.2), Color(GLOW, 0.06), Color(GLOW, 0.0)])
		_halo_tex = GradientTexture2D.new()
		_halo_tex.gradient = g
		_halo_tex.fill = GradientTexture2D.FILL_RADIAL
		_halo_tex.fill_from = Vector2(0.5, 0.5)
		_halo_tex.fill_to = Vector2(1.0, 0.5)
		_halo_tex.width = 128
		_halo_tex.height = 128
	return _halo_tex
