shader_type spatial;
// The lift car's suspended ceiling (the user's photo of a dim green lift): square mineral-fibre tiles in a grid, pale
// and a little worn — a fine fissured speckle, faint yellow-brown water stains, darker toward each tile's edges where
// dust settles along the grid. Car space (car_inv, x and z); `tile` and `grid_origin` lay the grid out.

uniform vec3 base_color : source_color = vec3(0.66, 0.69, 0.66);
uniform vec3 stain_color : source_color = vec3(0.5, 0.47, 0.38);
uniform vec2 tile = vec2(0.66, 0.63);
uniform vec2 grid_origin = vec2(-1.0, -1.98);
uniform float seed = 0.0;
uniform mat4 car_inv = mat4(1.0);

varying vec3 cp;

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

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	vec3 q = vec3(p, seed);
	for (int k = 0; k < 5; k++) {
		v += vnoise(q) * amp;
		q = q * 2.03 + vec3(1.7, 9.2, 3.1);
		amp *= 0.5;
	}
	return v;
}

void vertex() {
	cp = (car_inv * (MODEL_MATRIX * vec4(VERTEX, 1.0))).xyz;
}

void fragment() {
	vec2 g = (cp.xz - grid_origin) / tile;
	vec2 cell = floor(g);
	vec2 f = fract(g);
	float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	float dust = 1.0 - smoothstep(0.0, 0.16, edge);
	// fissured mineral fibre: fine pits and worm-like fissures
	float pits = vnoise(vec3(cp.xz * 260.0, seed));
	float fiss = 1.0 - smoothstep(0.0, 0.08, abs(vnoise(vec3(cp.xz * 38.0, 2.0 + seed)) - 0.5));
	float fade = clamp(fwidth(cp.x) * 140.0, 0.0, 1.0);
	float tex = mix(pits * 0.6 + fiss * 0.4, 0.5, fade);
	// stains: a few faint water rings, not on every tile
	float st = fbm(cp.xz * 3.0 + cell * 1.7);
	float stain = smoothstep(0.6, 0.72, st) * step(0.55, hash3(vec3(cell, 4.0 + seed)));
	float ring = smoothstep(0.68, 0.72, st) * (1.0 - smoothstep(0.72, 0.76, st)) * step(0.55, hash3(vec3(cell, 4.0 + seed)));
	vec3 col = base_color * (0.9 + (tex - 0.5) * 0.16) * (0.96 + hash3(vec3(cell, 9.0 + seed)) * 0.06);
	col = mix(col, stain_color, stain * 0.35 + ring * 0.3);
	col *= 1.0 - dust * 0.22;
	ALBEDO = col;
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
