shader_type spatial;
// The 2F's carpet after the user's gate-lounge photo: dark charcoal with long irregular grey streaks running across the
// hall (along x), a fine tufted grain, matte. World space in the hall's own frame (`origin`).

uniform vec3 base : source_color = vec3(0.12, 0.122, 0.128);
uniform vec3 streak : source_color = vec3(0.2, 0.202, 0.208);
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
	vec2 fw = fwidth(p);
	float detail = clamp(1.0 - max(fw.x, fw.y) * 40.0, 0.0, 1.0);
	// streaks: noise squeezed along x, thresholded into broken lines
	float s = noise(vec2(p.x * 2.5, p.y * 10.0)) * 0.6 + noise(vec2(p.x * 6.0, p.y * 24.0)) * 0.4;
	float st = smoothstep(0.6, 0.78, s) * (0.4 + 0.6 * noise(p * vec2(0.5, 2.0) + 9.0));
	vec3 col = mix(base, streak, st * 0.4 * detail);
	col *= 0.9 + 0.2 * noise(p * 0.5 + 3.0);
	float tuft = hash(floor(p * 220.0));
	col *= mix(1.0, 0.85 + 0.3 * tuft, detail);
	ALBEDO = col;
	ROUGHNESS = 0.96;
	SPECULAR = 0.2;
}
