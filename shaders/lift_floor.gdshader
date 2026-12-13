shader_type spatial;
// The lift car's floor (the user's photo of a dim green lift): dark polished stone, wet — near-black with faint grey
// veins winding through it, and a large pale sheet across it with a soft, wavy edge (pale stone and standing water,
// as in the photo), glossy everywhere, the wet sheen broken into patches and drying toward the walls. Runs in the
// car's own space (car_inv: x across, z from the door back).

uniform vec3 dark_color : source_color = vec3(0.045, 0.05, 0.048);
uniform vec3 pale_color : source_color = vec3(0.5, 0.55, 0.53);
uniform vec3 vein_color : source_color = vec3(0.42, 0.46, 0.44);
uniform float scale = 1.6;
uniform float seed = 0.0;
uniform float wet = 0.85;
uniform mat4 car_inv = mat4(1.0);
uniform vec2 half_size = vec2(1.0, 0.95);   // the floor's half extent (x, z) and its middle's z
uniform float mid_z = -1.03;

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
	for (int k = 0; k < 6; k++) {
		v += vnoise(q) * amp;
		q = q * 2.02 + vec3(1.7, 9.2, 3.1);
		amp *= 0.5;
	}
	return v;
}

void vertex() {
	cp = (car_inv * (MODEL_MATRIX * vec4(VERTEX, 1.0))).xyz;
}

void fragment() {
	vec2 p = cp.xz * scale;
	// marble: veins where a domain-warped field crosses its levels
	vec2 w = vec2(fbm(p * 0.8), fbm(p * 0.8 + vec2(5.2, 1.3)));
	float f = fbm(p * 1.3 + w * 2.4);
	float vein = 1.0 - smoothstep(0.0, 0.035 + fwidth(f) * 1.5, abs(fract(f * 4.0) - 0.5));
	float fine = 1.0 - smoothstep(0.0, 0.02 + fwidth(f) * 2.0, abs(fract(f * 11.0 + w.x) - 0.5));
	// the pale sheet: a big soft-edged shape with a wavy rim, toward the back of the car
	float shape = fbm(p * 0.45 + vec2(3.0, 8.0)) + smoothstep(-0.4, -1.9, cp.z) * 0.26 - abs(cp.x) * 0.05;
	float rim = fbm(p * 3.5 + w * 1.5) * 0.08;
	float pale = smoothstep(0.66, 0.7, shape + rim);
	vec3 col = mix(dark_color, vein_color, vein * 0.42 + fine * 0.16) * (0.85 + fbm(p * 5.0 + w * 3.0) * 0.4);
	vec3 sheet = mix(pale_color, pale_color * 0.62, fbm(p * 2.2 + w) * 0.8 + vein * 0.3);
	col = mix(col, sheet, pale);
	// a darker wet edge where the sheet meets the dark stone
	float edge = smoothstep(0.61, 0.67, shape + rim) * (1.0 - pale);
	col *= 1.0 - edge * 0.5;
	// wet: patches of standing water (mirror-glossy), the rest polished; drier at the walls
	float wall = max(smoothstep(half_size.x - 0.25, half_size.x, abs(cp.x)), smoothstep(half_size.y - 0.25, half_size.y, abs(cp.z - mid_z)));
	float puddle = smoothstep(0.45, 0.6, fbm(p * 1.1 + vec2(9.0, 2.0))) * wet * (1.0 - wall);
	col *= 1.0 - puddle * 0.25;
	ALBEDO = col;
	ROUGHNESS = mix(mix(0.16, 0.24, pale), 0.03, puddle);
	METALLIC = 0.0;
	SPECULAR = mix(0.5, 0.7, puddle);
}
