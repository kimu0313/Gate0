shader_type spatial;
// A worn football (on the cleaning closet's trolley — user's photo): white leather, a dark pentagon round each of the
// twelve icosahedron points, red swirls printed over the white, scuffed grey with dirt. From the sphere's own normal.

uniform vec3 white : source_color = vec3(0.82, 0.8, 0.75);
uniform vec3 patch_color : source_color = vec3(0.07, 0.07, 0.08);
uniform vec3 print_color : source_color = vec3(0.6, 0.08, 0.07);

varying vec3 obj_n;

void vertex() {
	obj_n = NORMAL;
}

float hash3(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}

void fragment() {
	vec3 n = normalize(obj_n);
	const float t = 1.618034;
	vec3 v[6] = vec3[](vec3(0.0, 1.0, t), vec3(0.0, 1.0, -t), vec3(1.0, t, 0.0), vec3(1.0, -t, 0.0), vec3(t, 0.0, 1.0), vec3(t, 0.0, -1.0));
	float m = 0.0;
	for (int i = 0; i < 6; i++) {
		m = max(m, abs(dot(n, normalize(v[i]))));
	}
	float fw = fwidth(m);
	float pent = smoothstep(0.935 - fw, 0.935 + fw, m);
	float seam = 1.0 - smoothstep(0.0, 0.006 + fw, abs(m - 0.86));
	vec3 c = white;
	float sw = vnoise3(n * 3.5 + 2.0);
	c = mix(c, print_color, clamp(smoothstep(0.5, 0.55, sw) * 0.9 + smoothstep(0.72, 0.76, vnoise3(n * 7.0 + 4.0)) * 0.7, 0.0, 1.0));
	c = mix(c, patch_color, pent);
	c *= 1.0 - seam * 0.35;
	c *= 0.68 + 0.32 * vnoise3(n * 14.0);
	c = mix(c, vec3(0.3, 0.27, 0.22), smoothstep(0.6, 0.85, vnoise3(n * 6.0 + 9.0)) * 0.45);
	ALBEDO = c;
	ROUGHNESS = 0.62;
}
