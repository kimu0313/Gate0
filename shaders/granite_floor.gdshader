shader_type spatial;
// The arrivals hall's floor after the user's night-airport photo: large polished speckled granite tiles (a grey ground
// with dark and pale grains, a slow cloud of tone between tiles), tight joints, a high polish that shows the lights.
// `accent` > 0 lays a darker tile now and then. World space in the hall's own frame (`origin` = its ORIGIN, so the
// hash does not block up at far coordinates).

uniform vec3 base : source_color = vec3(0.47, 0.475, 0.47);
uniform vec3 dark_grain : source_color = vec3(0.12, 0.12, 0.125);
uniform vec3 pale_grain : source_color = vec3(0.78, 0.78, 0.76);
uniform vec3 joint_color : source_color = vec3(0.2, 0.2, 0.2);
uniform float tile = 1.2;
uniform float tone = 1.0;            // the ground's brightness (0.6: a darker granite)
uniform float accent = 0.08;         // share of darker tiles
uniform float roughness_base = 0.07;
uniform vec3 origin = vec3(0.0);

varying vec3 wpos;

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
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origin;
}

void fragment() {
	vec2 p = wpos.xz;
	vec2 cell = floor(p / tile);
	float th = hash(cell + 17.0);
	vec3 col = base * tone * (0.92 + 0.16 * th);
	col *= 0.9 + 0.2 * noise(p * 0.7 + cell * 3.1);
	if (th < accent) {
		col *= 0.45;
	}
	// grains: fine dark and pale specks, faded where they would alias
	vec2 fw = fwidth(p);
	float detail = clamp(1.0 - max(fw.x, fw.y) * 60.0, 0.0, 1.0);
	float g1 = hash(floor(p * 140.0));
	float g2 = hash(floor(p * 90.0) + 5.3);
	float gd = step(0.82, g1) * (0.6 + 0.4 * noise(p * 9.0));
	float gp = step(0.9, g2);
	col = mix(col, dark_grain * (th < accent ? 0.6 : 1.0), gd * 0.75 * detail);
	col = mix(col, pale_grain * tone, gp * 0.5 * detail);
	col = mix(col, base * tone * 0.92, (1.0 - detail) * 0.3);
	// joints
	vec2 f = fract(p / tile);
	vec2 e = min(f, 1.0 - f) * tile;
	float w = 0.0025;
	vec2 j = 1.0 - smoothstep(vec2(w) - fw, vec2(w) + fw, e);
	float jn = max(j.x, j.y) * clamp(1.4 - max(fw.x, fw.y) / tile * 8.0, 0.0, 1.0);
	col = mix(col, joint_color * tone, jn * 0.8);
	ALBEDO = col;
	float scuff = noise(p * 1.7 + 40.0);
	ROUGHNESS = clamp(roughness_base + 0.06 * scuff + 0.25 * jn, 0.02, 1.0);
	METALLIC = 0.0;
	SPECULAR = 0.55;
}
