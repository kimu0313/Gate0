shader_type spatial;
// Old notices, cuttings, tickets and handwritten slips pinned up or hanging from bulldog clips (the 4F records room's
// desk corner — the user's photo of an old office wall, 2026-12-11). One unit box per sheet in a MultiMesh: COLOR =
// the paper (sRGB), INSTANCE_CUSTOM.x = the layout (0 typed notice, 1 poster with a picture, 2 handwritten slip,
// 3 ticket / form), .y = its seed. The print is on the box's +Z face; every face ages at its edges.

render_mode cull_disabled;

varying vec3 lpos;
varying vec3 lnrm;
varying vec2 scl;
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
	for (int k = 0; k < 4; k++) {
		v += a * noise(p);
		p = p * 2.03 + vec2(17.1, 5.3);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	lpos = VERTEX;
	lnrm = NORMAL;
	scl = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	base = pow(COLOR.rgb, vec3(2.2));
	cd = INSTANCE_CUSTOM.xy;
}

// A row of typed words along y = `row` (metres from the top), `x0`..`x1` across: dark where a word is.
float words(vec2 m, float row, float x0, float x1, float hgt, float s) {
	if (abs(m.y - row) > hgt * 0.5 || m.x < x0 || m.x > x1) {
		return 0.0;
	}
	float cell = floor(m.x / 0.006);
	float gap = step(0.82, hash(vec2(floor(m.x / 0.022 + s * 13.0), row * 91.0 + s)));      // spaces between words
	float glyph = step(0.35, hash(vec2(cell, floor(m.y / (hgt * 0.34)) + row * 57.0 + s)));
	return (1.0 - gap) * mix(0.55, 1.0, glyph);
}

void fragment() {
	vec2 uv = lpos.xy + 0.5;                    // 0..1 over the sheet, y up
	vec2 m = vec2(uv.x * scl.x, (1.0 - uv.y) * scl.y);   // metres from the top-left corner
	float kind = floor(cd.x + 0.5);
	float s = cd.y * 97.0;
	vec3 paper = base * (0.9 + 0.16 * fbm(m * 40.0 + s));
	// age: browner toward the edges, foxing spots, a fold now and then
	float edge = min(min(m.x, scl.x - m.x), min(m.y, scl.y - m.y));
	paper *= mix(vec3(0.72, 0.6, 0.42), vec3(1.0), smoothstep(0.0, 0.02, edge + (fbm(m * 30.0 + s) - 0.5) * 0.012));
	paper *= 1.0 - 0.25 * smoothstep(0.7, 0.85, fbm(m * 22.0 + s * 3.0));
	if (hash(vec2(s, 2.0)) < 0.4) {
		paper *= 1.0 - 0.1 * smoothstep(0.004, 0.0, abs(m.y - scl.y * 0.5));
	}
	float ink = 0.0;
	vec3 ink_col = vec3(0.06, 0.055, 0.05);
	if (lnrm.z > 0.5) {
		float margin = max(0.012, scl.x * 0.08);
		float x0 = margin;
		float x1 = scl.x - margin;
		if (kind < 0.5) {
			// a typed notice: a bold heading, a rule, rows of text, a stamp or a signature low down
			ink = max(ink, words(m, margin + 0.012, x0 + scl.x * 0.12, x1 - scl.x * 0.12, 0.016, s) );
			ink = max(ink, step(abs(m.y - margin - 0.03), 0.0012) * step(x0, m.x) * step(m.x, x1) * 0.8);
			for (int r = 0; r < 14; r++) {
				float row = margin + 0.046 + float(r) * 0.0125;
				if (row > scl.y - margin - 0.02) {
					break;
				}
				float end = x1 - (hash(vec2(float(r), s)) < 0.25 ? hash(vec2(s, float(r))) * scl.x * 0.5 : 0.0);
				ink = max(ink, words(m, row, x0, end, 0.0055, s) * 0.85);
			}
		} else if (kind < 1.5) {
			// a poster or cutting: a title, a halftone picture, a line or two under it
			ink = max(ink, words(m, margin + 0.014, x0, x1, 0.022, s));
			vec2 pa = vec2(x0, margin + 0.035);
			vec2 pb = vec2(x1, scl.y * 0.72);
			if (m.x > pa.x && m.x < pb.x && m.y > pa.y && m.y < pb.y) {
				float pic = fbm((m - pa) * 18.0 + s) * 0.7 + 0.3 * fbm((m - pa) * 60.0 + s);
				float dots = step(0.5, fract(m.x / 0.0025) ) * step(0.5, fract(m.y / 0.0025));
				ink = max(ink, mix(pic, pic * (0.8 + 0.4 * dots), 0.5) * 0.9);
			}
			for (int r = 0; r < 4; r++) {
				float row = scl.y * 0.72 + 0.016 + float(r) * 0.013;
				ink = max(ink, words(m, row, x0, x1 - float(r % 2) * scl.x * 0.2, 0.006, s) * 0.8);
			}
		} else if (kind < 2.5) {
			// a handwritten slip: wavy lines of ballpoint
			ink_col = vec3(0.08, 0.1, 0.28);
			for (int r = 0; r < 10; r++) {
				float row = margin + 0.01 + float(r) * 0.016;
				if (row > scl.y - margin) {
					break;
				}
				float y = row + sin(m.x * 160.0 + s + float(r)) * 0.0012 + sin(m.x * 37.0 + float(r) * 2.0) * 0.002;
				float stroke = smoothstep(0.0011, 0.0, abs(m.y - y)) * step(0.3, noise(vec2(m.x * 90.0, float(r) + s)));
				float end = x1 - hash(vec2(float(r), s + 4.0)) * scl.x * 0.4;
				ink = max(ink, stroke * step(x0, m.x) * step(m.x, end));
			}
		} else {
			// a ticket or form: a printed border, boxes, a number, a few lines
			float b = min(min(m.x - margin * 0.5, scl.x - margin * 0.5 - m.x), min(m.y - margin * 0.5, scl.y - margin * 0.5 - m.y));
			ink = max(ink, smoothstep(0.0012, 0.0, abs(b)) * 0.9);
			ink = max(ink, words(m, margin + 0.012, x0, x0 + scl.x * 0.5, 0.012, s));
			for (int r = 0; r < 6; r++) {
				float row = margin + 0.035 + float(r) * 0.016;
				if (row > scl.y - margin) {
					break;
				}
				ink = max(ink, step(abs(m.y - row - 0.005), 0.0005) * step(x0 + scl.x * 0.3, m.x) * step(m.x, x1) * 0.7);
				ink = max(ink, words(m, row, x0, x0 + scl.x * 0.25, 0.005, s) * 0.8);
			}
			ink_col = mix(ink_col, vec3(0.45, 0.08, 0.06), step(0.5, hash(vec2(s, 9.0))));
		}
	}
	ink *= 0.75 + 0.25 * noise(m * 300.0);
	ALBEDO = mix(paper, ink_col, clamp(ink, 0.0, 1.0) * 0.92);
	ROUGHNESS = 0.9;
	SPECULAR = 0.25;
	BACKLIGHT = paper * 0.25;
}
