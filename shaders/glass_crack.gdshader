shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;
// A pane struck once: a spider web of cracks from the point it was hit (the lift's escape box, Lift.escape_crack) —
// rays running out from it, broken rings between them, the glass crushed white where the point went in. Drawn in the
// pane's own metres (UV x size) so the lines keep their width.

uniform vec2 size = vec2(0.28, 0.3);      // the pane, metres
uniform vec2 impact = vec2(0.46, 0.56);   // where it was hit (UV)
uniform float seed = 3.0;
uniform float reach = 0.22;               // how far the longest ray runs (m)

float hash(float n) {
	return fract(sin(n * 127.1 + seed * 311.7) * 43758.5453);
}

float vnoise(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

void fragment() {
	vec2 p = (UV - impact) * size;
	float r = length(p);
	float a = atan(p.y, p.x);
	float w = max(0.0007, fwidth(r) * 0.9);
	float m = 0.0;
	// the rays: each kinked along its length, each its own length
	for (int i = 0; i < 11; i++) {
		float fi = float(i);
		float ang = TAU * fi / 11.0 + (hash(fi) - 0.5) * 0.45;
		float kink = (vnoise(r * 55.0 + fi * 7.3) - 0.5) * 0.22 + (vnoise(r * 160.0 + fi * 3.1) - 0.5) * 0.06;
		float da = a - ang - kink;
		float dist = abs(sin(da)) * r;
		float len = reach * (0.35 + 0.65 * hash(fi + 20.0));
		float on = step(0.0, cos(da)) * (1.0 - smoothstep(len * 0.85, len, r));
		float wi = w * (1.0 + 1.2 * (1.0 - smoothstep(0.0, 0.05, r)));
		m = max(m, (1.0 - smoothstep(wi, wi * 2.2, dist)) * on);
	}
	// the rings between them, broken: a sector of each only now and then
	for (int j = 0; j < 4; j++) {
		float fj = float(j);
		float rj = 0.014 + fj * 0.022 + hash(fj + 40.0) * 0.012;
		rj += (vnoise(a * 3.0 + fj * 5.0) - 0.5) * 0.008;
		float sector = floor((a + PI) / TAU * 11.0);
		float on = step(0.42, hash(sector * 3.1 + fj * 17.0));
		m = max(m, (1.0 - smoothstep(w, w * 2.2, abs(r - rj))) * on);
	}
	// crushed white where the point went in, frosted a little round it
	m = max(m, 1.0 - smoothstep(0.004, 0.011, r));
	m = max(m, (1.0 - smoothstep(0.0, 0.03, r)) * 0.22);
	ALBEDO = vec3(0.9, 0.93, 0.93);
	ALPHA = clamp(m, 0.0, 1.0) * 0.88;
	ROUGHNESS = 0.25;
	SPECULAR = 0.7;
}
