shader_type spatial;
// A rolled-down steel shop shutter: horizontal slats (a light crown, a dark fold between them), faint vertical grime
// runs and a few dents. The slats run along the mesh's local x; local y counts them (`slat` m each).

uniform vec3 color : source_color = vec3(0.56, 0.58, 0.57);
uniform float slat = 0.085;
uniform float grime = 0.6;
uniform float seed = 0.0;

varying vec3 lpos;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	lpos = VERTEX;
}

void fragment() {
	float v = lpos.y / slat;
	float f = fract(v);
	// the slat's profile: a crown in the middle, a fold at the joint
	float prof = sin(f * 3.14159);
	float fold = 1.0 - smoothstep(0.0, 0.12, f) * smoothstep(0.0, 0.12, 1.0 - f);
	vec3 col = color * (0.78 + 0.28 * prof);
	col *= 1.0 - fold * 0.55;
	float runs = noise(vec2(lpos.x * 3.0 + seed, lpos.y * 0.35));
	col *= 1.0 - grime * 0.35 * smoothstep(0.45, 0.95, runs);
	col *= 1.0 - grime * 0.25 * smoothstep(1.2, 0.0, lpos.y);
	ALBEDO = col;
	METALLIC = 0.35;
	ROUGHNESS = 0.5 + 0.3 * runs;
	// bend the normal across each slat
	float dn = cos(f * 3.14159) * 0.55 - fold * 0.4 * sign(f - 0.5);
	NORMAL_MAP = vec3(0.5, 0.5 + dn * 0.25, 1.0);
}
