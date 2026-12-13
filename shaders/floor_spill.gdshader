shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
// A spill on the grating (the power room — user's plant room photo): a ragged patch of white powder, thicker toward
// its middle, round a rust-brown stain. Mesh-local x/z of a flat quad, its size `extent` (half sizes); transparent.

uniform vec2 extent = vec2(0.9, 0.6);
uniform vec3 powder : source_color = vec3(0.8, 0.8, 0.77);
uniform vec3 rust : source_color = vec3(0.32, 0.16, 0.07);
uniform float seed = 0.0;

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

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 5; k++) {
		v += a * vnoise(p);
		p *= 2.1;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 q = lp.xz / extent;                       // -1..1 across the patch
	vec2 o = vec2(seed * 7.3, seed * 3.1);
	float r = length(q * vec2(1.0, 1.1));
	float n = fbm(lp.xz * 3.0 + o);
	float body = 1.0 - smoothstep(0.35, 0.95, r + (n - 0.5) * 0.7);
	float specks = step(0.72, vnoise(lp.xz * 38.0 + o)) * (1.0 - smoothstep(0.6, 1.1, r));
	float a = clamp(body * (0.55 + 0.45 * fbm(lp.xz * 9.0 + o)) + specks * 0.6, 0.0, 1.0);
	vec2 rc = (q - vec2(0.12, 0.05)) * vec2(1.3, 1.8);
	float st = 1.0 - smoothstep(0.15, 0.5, length(rc) + (fbm(lp.xz * 5.0 + o + 9.0) - 0.5) * 0.5);
	ALBEDO = mix(powder, rust, st);
	ALPHA = max(a * 0.92, st * 0.85);
	ROUGHNESS = 0.95;
	METALLIC = 0.0;
}
