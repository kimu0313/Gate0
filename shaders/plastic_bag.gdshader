shader_type spatial;
render_mode cull_disabled;
// Thin plastic sacking (the cleaning closet's bin bag on the trolley, the crumpled bags on the shelves — user's photo):
// its colour, glossy, with crumpled creases from 3D noise in mesh-local space bent into the normal (stretched up and
// down by `hang` where it hangs).

uniform vec3 color : source_color = vec3(0.025, 0.025, 0.03);
uniform float wrinkle = 1.0;
uniform float scale = 9.0;
uniform float hang = 2.6;
uniform float roughness = 0.3;

varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

float hash3(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}

float creases(vec3 q) {
	// ridged noise: sharp folds
	float n = 1.0 - abs(vnoise3(q) * 2.0 - 1.0);
	float m = 1.0 - abs(vnoise3(q * 2.3 + 7.0) * 2.0 - 1.0);
	return n * 0.65 + m * 0.35;
}

void fragment() {
	vec3 q = lp * scale * vec3(1.0, 1.0 / hang, 1.0);
	float e = 0.03;
	float n0 = creases(q);
	vec3 grad = vec3(creases(q + vec3(e, 0, 0)) - n0, creases(q + vec3(0, e, 0)) - n0, creases(q + vec3(0, 0, e)) - n0) / e;
	vec3 gv = (VIEW_MATRIX * MODEL_MATRIX * vec4(grad * vec3(1.0, 1.0 / hang, 1.0), 0.0)).xyz;
	NORMAL = normalize(NORMAL - (gv - dot(gv, NORMAL) * NORMAL) * wrinkle * 0.09);
	ALBEDO = color * (0.8 + 0.4 * n0);
	ROUGHNESS = roughness + (1.0 - n0) * 0.15;
	SPECULAR = 0.6;
}
