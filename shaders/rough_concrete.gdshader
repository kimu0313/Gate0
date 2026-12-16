// Rough cast concrete in world space (the arrivals hall's square columns): pitted, exposed-aggregate faces with real
// relief, big soft stains, runs of damp, darker toward the foot (grime up to `foot` m over base_height).
shader_type spatial;

uniform vec3 color : source_color = vec3(0.56, 0.55, 0.52);
uniform vec3 dark : source_color = vec3(0.34, 0.34, 0.325);
uniform float base_height = 0.0;
uniform float foot = 1.1;
uniform float relief = 1.0;

varying vec3 wpos;
varying vec3 wnrm;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.52 + noise(p * 2.07 + 11.3) * 0.27 + noise(p * 4.1 + 3.1) * 0.14 + noise(p * 8.3 + 27.0) * 0.07;
}

// pits: ragged holes of odd sizes, some cells empty; 0 = deep in one
float pits(vec2 p) {
	p += (vec2(noise(p * 2.3 + 1.7), noise(p * 2.3 + 8.9)) - 0.5) * 0.75 + (vec2(noise(p * 6.1), noise(p * 6.1 + 4.4)) - 0.5) * 0.3;
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d = 1.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = vec2(float(x), float(y));
			float r = hash(i + c + 4.7);
			if (r > 0.42) {
				vec2 o = c + vec2(hash(i + c), hash(i + c + 9.1)) - f;
				d = min(d, smoothstep(0.1, 1.25, length(o * vec2(1.0, 0.7 + hash(i + c + 2.2))) / (0.1 + 0.34 * (r - 0.42))));
			}
		}
	}
	return d;
}

float height(vec2 uv) {
	return pits(uv * 24.0) * 0.6 + pits(uv * 57.0 + 5.0) * 0.34 + fbm(uv * 23.0) * 0.5 + fbm(uv * 3.0) * 0.5;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 a = abs(wnrm);
	vec3 u = vec3(1.0, 0.0, 0.0);
	vec3 v = vec3(0.0, 1.0, 0.0);
	if (a.y > 0.6) {
		v = vec3(0.0, 0.0, 1.0);
	} else if (a.x > a.z) {
		u = vec3(0.0, 0.0, 1.0);
	}
	vec2 uv = vec2(dot(wpos, u), dot(wpos - vec3(0.0, base_height, 0.0), v)) + floor(a.x + 0.5) * 7.7;
	float h = height(uv);
	// the relief, fading out where a pixel covers more than a pit
	float px = max(length(dFdx(uv)), length(dFdy(uv)));
	float k = relief * (1.0 - smoothstep(0.004, 0.022, px));
	const float STEP = 0.004;
	float hx = height(uv + vec2(STEP, 0.0)) - h;
	float hy = height(uv + vec2(0.0, STEP)) - h;
	vec3 n = normalize(wnrm - (u * hx + v * hy) * 1.5 * k);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float stain = smoothstep(0.3, 0.72, fbm(uv * 0.9 + 3.0));
	vec3 col = mix(dark, color, stain);
	col *= mix(0.74, 1.0, mix(0.8, pits(uv * 24.0), 1.0 - smoothstep(0.006, 0.03, px)));
	col *= 0.84 + 0.32 * fbm(uv * 9.0);
	float y = wpos.y - base_height;
	if (a.y < 0.6) {
		col *= 1.0 - 0.3 * smoothstep(0.55, 0.85, noise(vec2(uv.x * 4.0, uv.y * 0.25 + 9.0)));           // damp running down
		col *= mix(0.5, 1.0, smoothstep(0.0, foot, y + (noise(uv * 3.0) - 0.5) * 0.5));                   // grime at the foot
	}
	ALBEDO = col;
	ROUGHNESS = 0.88;
	SPECULAR = 0.28;
}
