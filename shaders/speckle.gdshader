shader_type spatial;
// Speckled grey enamel of the cleaning closet's tall steel cabinet (user's photo): a dark grey ground strewn with
// irregular white flecks of every size (a few long, most small), fainter mid-grey ones between, a faint mottle; the
// flecks fade to their average cover once they are smaller than a pixel. Mesh-local, each face in its own plane.

uniform vec3 ground : source_color = vec3(0.3, 0.31, 0.29);
uniform vec3 fleck : source_color = vec3(0.8, 0.8, 0.76);
uniform float density = 0.17;
uniform float scale = 95.0;        // cells a metre
uniform float roughness = 0.5;

varying vec3 lp;
varying vec3 ln;

void vertex() {
	lp = VERTEX;
	ln = NORMAL;
}

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// one jittered, turned, stretched fleck in each lit cell round p (in cells)
float flecks(vec2 q, float dens) {
	vec2 c = floor(q);
	vec2 f = fract(q);
	float m = 0.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 id = c + o;
			float on = step(1.0 - dens, hash(id));
			vec2 dv = f - (o + vec2(hash(id + 1.3), hash(id + 2.7)));
			float a = hash(id + 5.5) * 6.2832;
			dv = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * dv;
			dv.x *= 0.45 + hash(id + 6.6) * 0.9;
			float r = mix(0.1, 0.5, pow(hash(id + 4.1), 2.5));
			float jag = 0.75 + 0.5 * vnoise(q * 3.0 + id);
			m = max(m, on * (1.0 - smoothstep(r * jag - 0.06, r * jag + 0.06, length(dv))));
		}
	}
	return m;
}

void fragment() {
	vec2 p = abs(ln.y) > 0.5 ? lp.xz : (abs(ln.x) > 0.5 ? lp.zy : lp.xy);
	vec2 q = p * scale;
	float fade = clamp(max(fwidth(q.x), fwidth(q.y)) * 1.4 - 0.35, 0.0, 1.0);
	float fl = mix(flecks(q, density), density * 0.32, fade);
	float mid = mix(flecks(q * 1.8 + 13.1, density * 0.8), density * 0.25, fade);
	vec3 c = ground * (0.9 + 0.18 * vnoise(p * 5.0) + 0.06 * vnoise(p * 40.0));
	c = mix(c, ground * 1.55, mid * 0.55);
	c = mix(c, fleck, fl);
	ALBEDO = c;
	ROUGHNESS = roughness - fl * 0.12;
	METALLIC = 0.12;
	SPECULAR = 0.45;
}
