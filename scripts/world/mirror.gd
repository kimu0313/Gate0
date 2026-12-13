class_name Mirror
extends Node
## A real mirror (the lift car's left wall — the user's photo of a dim green lift, its big mirror showing the car back
## to you). A SubViewport camera stands where your eye's reflection in the glass would be and looks the reflected way;
## its basis is the reflected one with its x axis turned back (a camera cannot have a mirrored basis), so its picture
## is the true reflection flipped left to right, and the glass shows it at its own screen pixels flipped back. Only the
## render layers in `cull_mask` show in it (the car's), and what stands at or behind the glass (the wall it hangs on,
## its frame: VIS_BEHIND; the glass itself is on Geo.VIS_PORTAL_HIDDEN) never does. The glass carries a little tint, smudges and dark desilvered specks at
## its edges. Renders only while active (set_active); while not, the glass is a dull dark grey.

const VIS_BEHIND := 1 << 18         # the wall the mirror hangs on and its frame: never in its own view

const SHADER := """
shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
uniform sampler2D view : source_color, filter_linear;
uniform bool live = false;
uniform vec3 tint : source_color = vec3(0.8, 0.86, 0.84);
uniform vec2 size = vec2(1.0, 1.0);
varying vec3 lp;

float hash3(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}
float vnoise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}
float fbm(vec3 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int k = 0; k < 5; k++) {
		v += vnoise(p) * amp;
		p = p * 2.03 + vec3(1.7, 9.2, 3.1);
		amp *= 0.5;
	}
	return v;
}
void vertex() {
	lp = VERTEX;
}
void fragment() {
	vec3 c = live ? texture(view, vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y)).rgb : vec3(0.05, 0.055, 0.055);
	vec2 q = lp.xy;
	// wiped smears (a grey haze over the picture) and a few streaks
	float sm = smoothstep(0.5, 0.78, fbm(vec3(q * 3.2, 1.0)));
	float streak = smoothstep(0.62, 0.8, fbm(vec3(q.x * 1.4, q.y * 9.0, 4.0))) * 0.6;
	float haze = clamp(sm * 0.5 + streak * 0.35, 0.0, 1.0);
	// the silvering going dark at the edges: blotches and specks creeping in from the frame
	vec2 e = (size * 0.5 - abs(q)) ;
	float in_edge = 1.0 - smoothstep(0.0, 0.09, min(e.x, e.y));
	float blot = smoothstep(0.55, 0.7, fbm(vec3(q * 7.0, 8.0))) * in_edge;
	float speck = step(0.985, hash3(vec3(floor(q * 260.0), 2.0))) * (0.3 + in_edge);
	vec3 col = c * tint;
	col = mix(col, vec3(0.14, 0.16, 0.155) + col * 0.6, haze * 0.45);
	col *= 1.0 - clamp(blot * 0.85 + speck * 0.7, 0.0, 0.95);
	ALBEDO = col;
}
"""

var glass: MeshInstance3D
var res_scale := 0.6
var _vp: SubViewport
var _cam: Camera3D
var _mat: ShaderMaterial


## A mirror `size` (w, h) at `xf` in `parent` (its glass in the local XY plane, facing +Z, centred on the origin).
static func create(parent: Node3D, xf: Transform3D, size: Vector2, cull_mask: int) -> Mirror:
	var m := Mirror.new()
	m.name = "Mirror"
	parent.add_child(m)
	var q := QuadMesh.new()
	q.size = size
	m.glass = MeshInstance3D.new()
	m.glass.name = "MirrorGlass"
	m.glass.mesh = q
	m.glass.transform = xf
	m.glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m.glass)
	m._build(size, cull_mask)
	m.set_process(false)
	return m


func _build(size: Vector2, cull_mask: int) -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(64, 64)
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	_cam = Camera3D.new()
	_vp.add_child(_cam)
	_cam.current = true
	_cam.cull_mask = cull_mask & ~VIS_BEHIND & ~Geo.VIS_PORTAL_HIDDEN
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("view", _vp.get_texture())
	_mat.set_shader_parameter("size", size)
	glass.material_override = _mat
	glass.layers = Geo.VIS_PORTAL_HIDDEN
	process_priority = 100                    # after the player has placed its view this frame


func set_active(on: bool) -> void:
	if on == is_processing():
		return
	if on and _cam.environment == null:
		for we: WorldEnvironment in get_tree().root.find_children("*", "WorldEnvironment", true, false):
			# the eye looking at the glass grades the frame once more: no exposure, tonemapping, glow or grading
			# here, and no volumetric fog (its froxels would be worked out from behind the wall)
			var e := we.environment.duplicate() as Environment
			e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			e.tonemap_exposure = 1.0
			e.adjustment_enabled = false
			e.glow_enabled = false
			e.volumetric_fog_enabled = false
			_cam.environment = e
			break
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	_mat.set_shader_parameter("live", on)
	set_process(on)
	if on:
		_place()


func _process(_delta: float) -> void:
	_place()


func _place() -> void:
	var eye := get_viewport().get_camera_3d()
	if eye == null or eye == _cam:
		return
	var size := Vector2i(get_viewport().get_visible_rect().size * res_scale)
	if _vp.size != size:
		_vp.size = size
	var n := glass.global_basis.z.normalized()
	var p0 := glass.global_position
	var refl := func(v: Vector3) -> Vector3: return v - 2.0 * v.dot(n) * n
	var c := eye.global_position
	var b := eye.global_basis
	var x: Vector3 = -refl.call(b.x)
	var y: Vector3 = refl.call(b.y)
	var z: Vector3 = refl.call(b.z)
	_cam.global_transform = Transform3D(Basis(x, y, z), c - 2.0 * (c - p0).dot(n) * n)
	_cam.fov = eye.fov
	_cam.keep_aspect = eye.keep_aspect
	_cam.near = eye.near
	_cam.far = 30.0
