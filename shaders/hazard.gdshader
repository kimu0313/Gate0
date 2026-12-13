shader_type spatial;
// Yellow-and-black hazard stripes (the B1 baggage hall's column guards, barrier posts and cabinet plinths): diagonal
// bands round the part in world space (less `origin`), the paint chipped through to grey steel at the corners and
// low down, scuffed and dirty.

uniform vec3 yellow : source_color = vec3(0.8, 0.6, 0.04);
uniform vec3 black : source_color = vec3(0.03, 0.03, 0.028);
uniform vec3 chip : source_color = vec3(0.42, 0.42, 0.4);
uniform vec3 origin = vec3(0.0);
uniform float pitch = 0.32;
uniform float wear = 0.5;

varying vec3 wpos;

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

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 p = wpos - origin;
	float s = fract((p.y + (p.x + p.z) * 0.7) / pitch);
	float fw = fwidth((p.y + (p.x + p.z) * 0.7) / pitch);
	float band = smoothstep(0.5 - fw, 0.5 + fw, s);
	vec3 col = mix(yellow, black, band);
	float n = vnoise(p * 9.0) * 0.6 + vnoise(p * 37.0) * 0.4;
	float chipped = smoothstep(0.72 - wear * 0.2, 0.78 - wear * 0.2, n);
	col = mix(col, chip, chipped);
	col = mix(col, vec3(0.12, 0.11, 0.1), smoothstep(0.45, 0.9, vnoise(p * 2.3 + 4.0)) * 0.45);
	ALBEDO = col;
	METALLIC = chipped * 0.6;
	ROUGHNESS = mix(0.55, 0.4, chipped);
}
