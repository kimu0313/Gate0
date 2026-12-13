shader_type spatial;
// Dark lay-in ceiling tiles in a T-bar grid (the power room — user's plant room photo): square tiles `tile` across,
// each a slightly different dark grey with a fine speckle and water stains, the grid's bars a lighter grey.
// Mesh-local x/z (the ceiling box's own space).

uniform vec3 tile_color : source_color = vec3(0.16, 0.17, 0.17);
uniform vec3 bar_color : source_color = vec3(0.36, 0.37, 0.36);
uniform vec3 stain : source_color = vec3(0.1, 0.095, 0.08);
uniform float tile = 0.6;
uniform float bar = 0.022;
uniform float roughness = 0.9;

varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = lp.xz;
	vec2 cell = floor(p / tile);
	vec2 d = abs(fract(p / tile + 0.5) - 0.5) * tile;
	float fw = max(fwidth(p.x), fwidth(p.y));
	float grid = 1.0 - smoothstep(bar * 0.5 - fw, bar * 0.5 + fw, min(d.x, d.y));
	float edge = 1.0 - smoothstep(bar * 0.5, bar * 0.5 + 0.03, min(d.x, d.y));      // a darker lip by each bar
	vec3 t = tile_color * (0.85 + 0.3 * hash(cell + 3.7));
	t *= 0.9 + 0.2 * vnoise(p * 60.0);                                               // the mineral speckle
	float s = smoothstep(0.62, 0.9, vnoise(p * 1.3 + cell * 0.37) * 0.6 + vnoise(p * 4.0) * 0.4);
	t = mix(t, stain, s * 0.6);
	t *= 1.0 - edge * 0.25;
	ALBEDO = mix(t, bar_color, grid);
	METALLIC = grid * 0.3;
	ROUGHNESS = mix(roughness, 0.5, grid);
}
