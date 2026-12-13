shader_type spatial;
// The lift car's stainless steel (user, a photo of a dim green lift: "벽, 바닥, 천장 텍스처까지 모두 다, 아주 디테일하게"):
// brushed grain along `brush_axis` (car space: 0 x, 1 y, 2 z) — fine streaks of different lengths and brightness —
// cloudy smudges and hand marks where people touch, dark grime gathering toward the floor, and fine random scratches
// catching the light. Metallic; the car's own reflection probe gives it something to reflect (Lift). Patterns run in
// the car's own space (`car_inv`), so they hold still on every box and stay clean far from the world's origin.
// Lift._plate sets it up as the user's brushed sheet (2026-12-10): `brush_axis` 3 runs the hairlines sideways on every
// face, `streaks` adds longer brighter ones, `bands` the broad soft light and dark stripes across them; `local_space`
// keeps the pattern on a part that moves (door leaves, the stairs' gate leaf). The closet sink keeps the old look.
// Then (2026-12-13) the user's photo of a pair of brushed stainless lift doors ("엘베 텍스처 이걸로 해줘 좋다", after a
// scratched sheet the same day): `photo` 1 takes the colour from `photo_tex` (assets/textures/level/lift_steel_brushed.png,
// tools/make_lift_sheet.gd) laid on every face — `photo_size` m a repeat across, and up the wall once from the floor
// (its top at photo_size.y: the light lies brighter at the top as in the photo) —, its mean brightness (`photo_mean`)
// brought to base_color; the hairlines, streaks and bands are left out then.

uniform vec3 base_color : source_color = vec3(0.6, 0.62, 0.62);
uniform float metallic_v = 0.82;
uniform float roughness_v = 0.3;
uniform int brush_axis = 1;          // 0 x, 1 y, 2 z; 3 = across every face horizontally (hairlines running sideways)
uniform float brush = 1.0;          // the grain's strength
uniform float smudge = 0.6;         // cloudy wiped patches and hand marks
uniform float grime = 0.5;          // dark grime toward the floor
uniform float scratch = 0.5;
uniform float seed = 0.0;
uniform float hair = 0.32;          // how much the grain changes the colour
uniform float streaks = 0.0;        // sparse brighter hairlines running long along the grain
uniform float bands = 0.0;          // broad soft light and dark bands across the grain, like the light on a brushed sheet
uniform float band_size = 0.55;     // (their width, m)
uniform mat4 car_inv = mat4(1.0);
uniform bool local_space = false;   // a part that moves (a sliding door, a swinging gate): the pattern rides on it — in the
uniform vec3 local_offset = vec3(0.0); //   mesh's own space, + local_offset (so .y is still about the height off the floor)
uniform sampler2D photo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float photo = 0.0;
uniform vec2 photo_size = vec2(1.43, 2.7);   // (user: "너무 자잘한 느낌 … 텍스처 자체를 좀 크게": one copy a wall high)
uniform float photo_mean = 0.467;

varying vec3 cp;
varying vec3 cn;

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
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	cp = (local_space ? VERTEX + local_offset : (car_inv * w).xyz) + vec3(seed * 7.31, seed * 3.17, seed * 5.53);
	cn = local_space ? normalize(NORMAL) : normalize(mat3(car_inv) * (mat3(MODEL_MATRIX) * NORMAL));
}

void fragment() {
	vec3 n = normalize(cn);
	vec3 d = brush_axis == 0 ? vec3(1, 0, 0) : (brush_axis == 1 ? vec3(0, 1, 0) : vec3(0, 0, 1));
	if (brush_axis == 3) {
		vec3 h = cross(vec3(0.0, 1.0, 0.0), n);
		d = length(h) > 0.2 ? normalize(h) : vec3(1.0, 0.0, 0.0);
	}
	vec3 t = cross(n, d);
	if (length(t) < 0.2) {
		t = cross(n, vec3(0.0, 0.0, 1.0));       // a face the grain runs into: brush it the other way
	}
	t = normalize(t);
	float across = dot(cp, t);
	float along = dot(cp, d);
	// the grain: fine streaks of varying length and brightness, fading out with distance (no shimmer)
	float fw = fwidth(across) * 900.0;
	float g1 = vnoise(vec3(across * 900.0, along * 2.5, 0.0));
	float g2 = vnoise(vec3(across * 260.0, along * 0.8, 3.0));
	float g3 = vnoise(vec3(across * 60.0, along * 0.3, 7.0));
	float grain = mix(g1, 0.5, clamp(fw * 0.6, 0.0, 1.0)) * 0.45 + g2 * 0.35 + g3 * 0.2;
	grain = (grain - 0.5) * brush;
	// long brighter hairlines here and there (the sheet photo), fading with distance like the fine grain
	float st = smoothstep(0.72, 0.93, vnoise(vec3(across * 520.0, along * 0.7, 11.0 + seed)));
	st *= smoothstep(0.25, 0.75, vnoise(vec3(across * 40.0, along * 1.3, 17.0 + seed)));
	st *= (1.0 - clamp(fw * 0.35, 0.0, 1.0)) * streaks;
	// broad soft bands across the grain: the light lying in stripes on a brushed sheet
	float bd = vnoise(vec3(along / band_size, 0.5, 23.0 + seed)) * 0.65 + vnoise(vec3(along / (band_size * 0.37), 0.5, 29.0 + seed)) * 0.35;
	bd = (smoothstep(0.2, 0.8, bd) - 0.5) * bands;
	// smudges: wiped clouds, and hand marks between hip and shoulder height
	float cloud = fbm(cp * 2.3 + vec3(seed));
	float hands = smoothstep(0.7, 1.05, cp.y) * (1.0 - smoothstep(1.6, 1.9, cp.y));
	float prints = smoothstep(0.58, 0.82, fbm(cp * 9.0 + vec3(4.0, 1.0, seed))) * hands;
	float sm = clamp((smoothstep(0.42, 0.75, cloud) * 0.7 + prints * 0.8) * smudge, 0.0, 1.0);
	// grime: darker toward the floor and in the corners
	float foot = 1.0 - smoothstep(0.0, 0.55, cp.y);
	float gr = clamp(foot * (0.5 + fbm(cp * 6.0 + vec3(2.0)) * 0.8) * grime, 0.0, 1.0);
	// scratches: thin bright dashes at a few angles
	float sc = 0.0;
	for (int k = 0; k < 3; k++) {
		float a = 0.6 + float(k) * 1.37 + seed;
		vec2 q = vec2(dot(cp, t) * cos(a) + along * sin(a), -dot(cp, t) * sin(a) + along * cos(a));
		vec2 cell = floor(q * vec2(9.0, 70.0));
		float on = step(0.975, hash3(vec3(cell, float(k) + seed)));
		float line = 1.0 - smoothstep(0.0, 0.12 + fwidth(q.y * 70.0), abs(fract(q.y * 70.0) - 0.5));
		float len = smoothstep(0.0, 0.25, fract(q.x * 9.0)) * (1.0 - smoothstep(0.4, 0.75, fract(q.x * 9.0)));
		sc = max(sc, on * line * len);
	}
	sc *= scratch * (1.0 - clamp(fwidth(along) * 60.0, 0.0, 1.0));
	vec3 col = base_color * (1.0 + grain * hair + bd * 0.9) + vec3(st * 0.16);
	float plum = 0.5;
	if (photo > 0.0) {
		vec3 hz = cross(vec3(0.0, 1.0, 0.0), n);     // across a standing face, whichever way its grain runs
		vec2 puv = abs(n.y) > 0.7 ? vec2(cp.x, cp.z) : vec2(dot(cp, normalize(hz)), -cp.y);   // (the picture's top up)
		vec3 pc = texture(photo_tex, puv / photo_size).rgb;
		plum = dot(pc, vec3(0.299, 0.587, 0.114));
		col = mix(col, base_color * pc / photo_mean, photo);
	}
	col = mix(col, col * vec3(0.78, 0.8, 0.79), sm * 0.6);
	col = mix(col, vec3(0.05, 0.055, 0.05), gr * 0.75);
	col = mix(col, vec3(0.8, 0.82, 0.81), sc * 0.22);
	ALBEDO = col;
	METALLIC = metallic_v * (1.0 - gr * 0.5);
	ROUGHNESS = clamp(roughness_v + grain * 0.12 * (1.0 - photo) + (0.5 - plum) * 0.35 * photo + sm * 0.22 + gr * 0.3 - sc * 0.15, 0.04, 1.0);
	SPECULAR = 0.5;
}
