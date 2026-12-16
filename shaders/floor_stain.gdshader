// A stain spilled on a floor (a flat quad, its middle at UV 0.5): an uneven pool with a paler dried rim, a smear dragged
// off it and drips round it, all from noise and `seed`. `fade` 1 -> 0 wipes it away, thin parts first. Made to read on
// the dark floor paint of B1 (gloss_floor.gdshader), where plain black-red was lost.
shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled;

uniform vec3 body : source_color = vec3(0.215, 0.052, 0.04);
uniform vec3 rim : source_color = vec3(0.37, 0.19, 0.13);
uniform float seed = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 1.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030) + seed * 0.137);
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.5 + noise(p * 2.1 + 7.3) * 0.28 + noise(p * 4.3 + 19.1) * 0.15 + noise(p * 9.0 + 3.7) * 0.07;
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float n = fbm(p * 3.2 + 40.0);
	// the pool, and a smear dragged off it along a slow curve
	float pool = 0.44 + (n - 0.5) * 0.62 - length(p * vec2(1.0, 1.25));
	vec2 q = p - vec2(0.16, 0.0);
	float along = clamp(q.x / 0.72, 0.0, 1.0);
	float streak = fbm(vec2(p.x * 1.6 + 11.0, p.y * 15.0));
	float smear = (0.17 * (1.0 - along * 0.55) - abs(q.y + 0.16 * along * along)) * 1.6 + (streak - 0.62 - along * 0.16) * 0.5;
	smear = q.x > 0.0 ? smear : -1.0;
	// drips round it, one to a cell
	vec2 c = p * 5.0 + 20.0;
	vec2 ci = floor(c);
	float r = hash(ci + 5.0);
	vec2 cf = fract(c) - 0.5 - (vec2(hash(ci + 1.7), hash(ci + 9.2)) - 0.5) * 0.5;
	float drip = (r > 0.62 ? 0.06 + 0.16 * hash(ci + 3.1) : -1.0) - length(cf) - smoothstep(0.6, 0.95, length(p)) * 0.3;
	float d = max(max(pool, smear), drip * 0.2);
	float a = smoothstep(0.0, 0.02, d);
	float inner = smoothstep(0.015, 0.1, d + (n - 0.5) * 0.05);
	float mottle = fbm(p * 11.0 + 3.0);
	ALBEDO = mix(rim, body, inner) * (0.72 + 0.56 * mottle);
	ROUGHNESS = mix(0.75, 0.34, inner * smoothstep(0.35, 0.65, n));
	SPECULAR = 0.4;
	ALPHA = a * mix(0.82, 0.96, inner) * smoothstep(0.0, 0.25, fade - (1.0 - fade) * (0.6 - mottle)) * smoothstep(0.0, 0.1, fade);
}
