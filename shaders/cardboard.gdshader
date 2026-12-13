shader_type spatial;
// Cardboard (the 4F records room's cartons — the user's storage-room photo, 2026-12-11): the instance colour (sRGB),
// mottled and scuffed, darker toward the box's edges, a water stain at the foot now and then. MultiMesh of unit boxes;
// INSTANCE_CUSTOM.x = kind — 0 a shipping carton (brown tape over its top front to back and down the faces it
// crosses, a shipping label on its front now and then), 1 a lidded archive box (the lid's lip, a hand hole and a
// written card on its front), 2 plain board (an open carton's walls and flaps); .y = its own seed. Its front is the
// box's local +X. World space less `origin` (the room is built far from the world's origin).

uniform vec3 origin = vec3(0.0);

varying vec3 wpos;
varying vec3 lpos;
varying vec3 lnrm;
varying vec3 scl;
varying vec3 base;
varying vec2 cd;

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
	for (int k = 0; k < 3; k++) {
		v += a * noise(p);
		p = p * 2.07 + vec2(13.7, 4.1);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origin;
	lpos = VERTEX;
	lnrm = NORMAL;
	scl = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	base = COLOR.rgb;
	cd = INSTANCE_CUSTOM.xy;
}

// a card or label `size` across centred on `c` (face metres), with rows of writing: 1 inside, 0 outside; `ink` = 1
// where a line is
float card(vec2 f, vec2 c, vec2 size, float s, float hand, out float ink) {
	vec2 q = f - c;
	ink = 0.0;
	if (abs(q.x) > size.x * 0.5 || abs(q.y) > size.y * 0.5) {
		return 0.0;
	}
	float rows = 3.0;
	float rh = size.y / (rows + 1.0);
	for (int ri = 1; ri <= 3; ri++) {
		float r = float(ri);
		float y = size.y * 0.5 - r * rh;
		float len = size.x * (0.45 + 0.4 * hash(vec2(s * 31.0, r)));
		float wav = hand * 0.0025 * sin(q.x * 95.0 + s * 9.0 + r * 2.0);
		if (abs(q.y - y - wav) < (hand > 0.5 ? 0.0024 : 0.0018) && q.x + size.x * 0.5 > 0.012 && q.x + size.x * 0.5 < len) {
			ink = 1.0;
		}
	}
	return 1.0;
}

void fragment() {
	vec3 c = pow(base, vec3(2.2));
	vec3 an = abs(lnrm);
	bool top = lnrm.y > 0.5;
	bool front = lnrm.x > 0.5;
	vec3 d = (0.5 - abs(lpos)) * scl;
	float edge = an.x > 0.5 ? min(d.y, d.z) : (an.y > 0.5 ? min(d.x, d.z) : min(d.x, d.y));
	vec2 f = an.x > 0.5 ? vec2(lpos.z * scl.z, lpos.y * scl.y) : (an.y > 0.5 ? vec2(lpos.z * scl.z, lpos.x * scl.x) : vec2(lpos.x * scl.x, lpos.y * scl.y));
	vec2 uvw = an.y > 0.5 ? wpos.xz : vec2(an.x > 0.5 ? wpos.z : wpos.x, wpos.y);
	float s = cd.y * 53.1;
	c *= 0.84 + 0.3 * fbm(uvw * 3.5 + s);
	c *= 1.0 - 0.16 * smoothstep(0.62, 0.85, noise(uvw * 11.0 + s));            // scuffs and dirt
	c *= mix(0.7, 1.0, smoothstep(0.0, 0.035, edge));                           // darker toward its edges
	c = mix(c, c * 1.2, (1.0 - smoothstep(0.0, 0.004, edge)) * 0.6);           // the folds themselves rubbed pale
	float rough = 0.92;
	float kind = cd.x;
	float top_d = (0.5 - lpos.y) * scl.y;                                       // down from its top
	float h = scl.y;
	if (an.y < 0.5) {
		float foot = (lpos.y + 0.5) * scl.y;
		float stain = (1.0 - smoothstep(0.02, 0.09 + 0.07 * noise(uvw * 5.0 + s), foot)) * step(0.55, fract(cd.y * 7.31));
		c *= 1.0 - 0.34 * stain;
	}
	if (kind < 0.5) {
		// packing tape over the top, front to back, and down the front and back faces
		float tw = abs(lpos.z) * scl.z;
		bool tape = (top && tw < 0.025) || (an.x > 0.5 && tw < 0.025 && top_d < 0.075);
		if (tape) {
			c = c * 1.1 + vec3(0.012, 0.007, 0.0);
			rough = 0.36;
			c *= mix(0.86, 1.0, smoothstep(0.0, 0.002, 0.025 - tw));
		}
		// a shipping label on the front, now and then (below the tape)
		if (front && fract(cd.y * 3.7) < 0.5 && h > 0.2) {
			float ink;
			float side = fract(cd.y * 11.3) < 0.5 ? -1.0 : 1.0;
			vec2 lc = vec2(side * min(0.09, scl.z * 0.5 - 0.075), h * 0.5 - 0.15);
			if (card(f, lc, vec2(0.11, 0.075), s, 0.0, ink) > 0.5) {
				c = vec3(0.6, 0.6, 0.57) * (0.92 + 0.12 * noise(uvw * 40.0));
				c = mix(c, vec3(0.03), ink * 0.9);
				// a barcode along its foot
				vec2 q = f - lc;
				if (q.y < -0.026 && abs(q.x) < 0.045 && hash(vec2(floor(q.x * 400.0), s)) > 0.45) {
					c = vec3(0.02);
				}
				rough = 0.7;
			}
		}
	} else if (kind < 1.5) {
		// the lid: its lip a shade paler, a dark line under it
		if (an.y < 0.5) {
			if (top_d < 0.052) {
				c *= 1.07;
			}
			c *= mix(0.55, 1.0, smoothstep(0.0, 0.0025, abs(top_d - 0.054)));
		}
		if (front) {
			// the hand hole
			vec2 q = (f - vec2(0.0, h * 0.5 - 0.1)) / vec2(0.045, 0.016);
			if (dot(q, q) < 1.0) {
				c = vec3(0.015);
			} else if (h > 0.2) {
				float ink;
				if (card(f, vec2(0.0, h * 0.5 - 0.175), vec2(0.13, 0.07), s, 1.0, ink) > 0.5) {
					c = vec3(0.66, 0.64, 0.58) * (0.9 + 0.14 * noise(uvw * 30.0 + s));
					c = mix(c, vec3(0.04, 0.05, 0.12), ink * 0.85);
					rough = 0.8;
				}
			}
		}
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
}
