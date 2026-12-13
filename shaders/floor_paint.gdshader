shader_type spatial;
// Yellow floor paint in the B1 baggage hall (the walkway's lines, keep-out hatching): worn through in patches to the
// concrete (those pixels are dropped, so the floor shows), scuffed and dirty. `hatch`: diagonal yellow and black
// stripes `pitch` apart. Hall-local xz (world less `origin`).

uniform vec3 color : source_color = vec3(0.78, 0.6, 0.05);
uniform vec3 dirt : source_color = vec3(0.2, 0.19, 0.16);
uniform vec3 origin = vec3(0.0);
uniform float wear = 0.4;
uniform bool hatch = false;
uniform float pitch = 0.45;
uniform float shine = 1.0;        // 0: matte, no reflection of the lights at all (B1, 2026-12-11)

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
		p = p * 2.03 + vec2(17.1, 5.3);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz - origin.xz;
	float n = fbm(p * 2.2) * 0.65 + noise(p * 31.0) * 0.35;
	if (n < wear * 0.62) {
		discard;
	}
	vec3 col = color * (0.72 + 0.34 * noise(p * 7.0));
	if (hatch) {
		float s = fract((p.x + p.y) / pitch);
		if (s > 0.5) {
			col = vec3(0.025, 0.024, 0.022);
		}
	}
	col = mix(col, dirt, smoothstep(0.35, 0.85, fbm(p * 1.1 + 5.0)) * 0.55);
	col *= 1.0 - 0.25 * smoothstep(0.55, 0.9, noise(vec2(p.x * 0.9, p.y * 0.06) + 4.0));
	ALBEDO = col;
	ROUGHNESS = mix(1.0, 0.6 - 0.2 * smoothstep(0.5, 0.8, fbm(p * 0.13 + 7.7)), shine);
	SPECULAR = 0.45 * shine;
}
