shader_type spatial;
// B1's floor (2026-12-15, the user's picture: "바닥 이걸로 해줘"): thick dark grey paint with a wrinkled, pitted skin that
// takes the light in broad soft sheens. The relief and the small marks come from the photo (floor_gloss_relief.png,
// tools/make_gloss_floor_tex.gd: R, G normal, B marks); the light on it is the hall's own. Hall-local xz (world less
// `origin`); two turns of the picture taken in patches, so it does not repeat.

uniform sampler2D relief_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 origin = vec3(0.0);
uniform vec3 tint : source_color = vec3(0.165, 0.17, 0.178);
uniform vec2 tex_size = vec2(1.6, 1.1);
uniform float relief = 1.0;
uniform float gloss = 1.0;        // 1: the photo's sheen; 0: matte (the earlier floors' `shine` 0)
uniform float joint = 6.0;        // the slab's joints under the paint (m apart); 0 = none

varying vec3 wpos;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) {
		v += a * noise(p);
		p = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 2.03 + vec2(17.1, 5.3);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz - origin.xz;
	vec3 a = texture(relief_tex, p / tex_size).rgb;
	const vec2 r = vec2(0.6, 0.8);                      // the second turn: its cosine, its sine
	vec2 pr = vec2(r.x * p.x + r.y * p.y, -r.y * p.x + r.x * p.y);
	vec3 b = texture(relief_tex, pr / (tex_size * 1.23) + 0.37).rgb;
	vec2 na = a.rg * 2.0 - 1.0;
	vec2 nb = b.rg * 2.0 - 1.0;
	nb = vec2(r.x * nb.x - r.y * nb.y, r.y * nb.x + r.x * nb.y);
	float pick = smoothstep(0.42, 0.58, fbm(p * 0.9 + 40.0) * 1.06);
	vec2 n = mix(na, nb, pick);
	float mark = mix(a.b, b.b, pick) * 2.0 - 1.0;
	float big = fbm(p * 0.16 + 60.0);
	float mid = fbm(p * 0.7 + 90.0);
	// smoother where more paint ran together, wrinkled elsewhere (as across the photo)
	float k = relief * mix(0.45, 1.15, smoothstep(0.3, 0.65, mid));
	vec3 wn = normalize(vec3(n.x * k, 1.0, n.y * k));
	vec3 col = tint * (0.72 + 0.56 * big);
	col *= 1.0 + 0.4 * mark;
	col = mix(col, vec3(0.2), smoothstep(0.7, 0.98, mark) * 0.5);      // the pale specks
	float line = 0.0;
	float rough = mix(0.44, 0.29, smoothstep(0.35, 0.7, big)) - 0.06 * mark + 0.08 * smoothstep(0.5, 0.75, fbm(p * 2.1 + 20.0));
	if (joint > 0.0) {
		vec2 jf = abs(fract(p / joint + 0.5) - 0.5) * joint;
		float jd = min(jf.x, jf.y);
		line = 1.0 - smoothstep(0.003, 0.01 + fwidth(jd), jd);
		col *= 1.0 - 0.5 * line;
		rough = mix(rough, 0.8, line);
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = col;
	ROUGHNESS = mix(1.0, rough, gloss);
	SPECULAR = 0.5 * gloss * (1.0 - line);
}
