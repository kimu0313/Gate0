shader_type spatial;
// Glazed porcelain floor tiles of the cleaning closet (user's photo): square tiles `tile` across in thin grout, each a
// slightly different beige grey with a fine granite speckle and a cloudy body, shoe scuffs, darker blotches and grime
// gathering toward the walls. Mesh-local (the floor box's own space, centred in the room), `offset` = where a grout line
// falls; vertical faces (the skirting) take the tile along the face.

uniform vec3 color : source_color = vec3(0.56, 0.52, 0.44);
uniform vec3 grout_color : source_color = vec3(0.38, 0.35, 0.29);
uniform vec3 grime : source_color = vec3(0.27, 0.23, 0.17);
uniform float tile = 0.4;
uniform float grout = 0.004;
uniform vec2 offset = vec2(0.0);
uniform vec2 room = vec2(2.5, 2.4);       // the floor's size: grime toward its edges
uniform float roughness = 0.38;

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

void fragment() {
	bool horiz = abs(ln.y) > 0.5;
	vec2 p = horiz ? lp.xz : (abs(ln.x) > 0.5 ? lp.zy : lp.xy);
	vec2 q = p - offset;
	vec2 cell = floor(q / tile);
	vec2 d = abs(fract(q / tile + 0.5) - 0.5) * tile;
	float fw = max(fwidth(q.x), fwidth(q.y));
	float g = 1.0 - smoothstep(grout * 0.5 - fw, grout * 0.5 + fw, min(d.x, d.y));
	float h = hash(cell + 7.1);
	vec3 c = color * (0.94 + 0.11 * h);
	c *= mix(vec3(1.0), vec3(1.03, 1.0, 0.95), hash(cell + 2.3));
	// the granite speckle: dark and pale grains, fading to their average once they are smaller than a pixel
	float fine = clamp(1.6 - fw * 260.0, 0.0, 1.0);
	float s1 = smoothstep(0.74, 0.9, vnoise(p * 170.0 + cell * 5.3));
	float s2 = smoothstep(0.72, 0.9, vnoise(p * 120.0 + 31.0));
	c *= 1.0 + (s1 * 0.2 - s2 * 0.3) * fine;
	// a cloudy body, streaky shoe scuffs, darker blotches
	float cl = vnoise(p * 3.2 + cell * 1.7) * 0.6 + vnoise(p * 11.0) * 0.4;
	c *= 0.93 + 0.13 * cl;
	float scuff = smoothstep(0.66, 0.86, vnoise(vec2(p.x * 26.0, p.y * 3.5) + cell * 3.1));
	float blot = smoothstep(0.58, 0.82, vnoise(p * 1.4 + 4.0) * 0.7 + vnoise(p * 6.0) * 0.3);
	// grime toward the walls
	float edge = 1.0;
	if (horiz) {
		vec2 e = room * 0.5 - abs(lp.xz);
		edge = min(e.x, e.y);
	}
	float gr = (1.0 - smoothstep(0.0, 0.32, edge)) * (0.55 + 0.45 * vnoise(p * 7.0));
	if (!horiz) {
		gr = 0.35 + 0.3 * vnoise(p * 9.0);
	}
	c = mix(c, grime, clamp(gr * 0.5 + blot * 0.22 + scuff * 0.14, 0.0, 0.75));
	ALBEDO = mix(c, grout_color * (0.85 + 0.2 * vnoise(p * 30.0)), g);
	ROUGHNESS = clamp(mix(roughness + 0.22 * cl + gr * 0.35 + blot * 0.15, 0.92, g), 0.05, 1.0);
	SPECULAR = 0.5;
}
