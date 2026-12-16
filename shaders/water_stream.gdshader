shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;
// A thin stream of running tap water (the cleaning closet's sink): clear, its edges brighter than its middle (the
// fresnel of a round stream), with bright streaks and ripples running down it. Mesh-local (a cylinder, y down it).

uniform vec3 tint : source_color = vec3(0.78, 0.84, 0.86);
uniform float speed = 2.4;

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
	float ang = atan(lp.x, lp.z);
	float v = lp.y * 9.0 + TIME * speed * 9.0;
	float s = vnoise(vec2(ang * 2.0, v)) * 0.6 + vnoise(vec2(ang * 5.0, v * 2.7)) * 0.4;
	float fr = 1.0 - abs(dot(NORMAL, VIEW));
	ALBEDO = tint;
	ALPHA = clamp(0.22 + 0.55 * fr + 0.35 * smoothstep(0.55, 0.85, s), 0.0, 0.95);
	ROUGHNESS = 0.04;
	SPECULAR = 0.9;
	EMISSION = tint * smoothstep(0.7, 0.95, s) * 0.08;
}
