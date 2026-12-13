shader_type spatial;
// A conveyor belt's black rubber (the B1 baggage hall): UV.x runs along the belt in metres, UV.y across it. Faint
// joins across every `pitch`, fine ribs along it, scuffed grey where bags have dragged, dust settled at the edges;
// a soft sheen under the fittings. `travel` moves the whole pattern along (a running belt).

uniform vec3 color : source_color = vec3(0.028, 0.028, 0.03);
uniform vec3 dust : source_color = vec3(0.16, 0.155, 0.145);
uniform float pitch = 0.42;
uniform float roughness = 0.7;
uniform float half_w = 0.5;    // the belt's half width (UV.y runs -half_w .. half_w)
uniform float travel = 0.0;    // how far the belt has run (m): its pattern slides along with it (BhsLine)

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

void fragment() {
	float u = UV.x - travel;
	float v = UV.y / half_w * 0.5;    // -0.5 .. 0.5 across whatever the width
	vec3 col = color;
	float fw = fwidth(u / pitch);
	float j = abs(fract(u / pitch) - 0.5) * 2.0;
	col *= mix(1.0, 0.45, smoothstep(0.93 - fw, 0.97 + fw, j));
	float rib = abs(fract(UV.y * 28.0) - 0.5) * 2.0;
	col *= 1.0 + 0.12 * (rib - 0.5) * (1.0 - smoothstep(0.0, 0.5, fwidth(UV.y * 28.0)));
	float scuff = smoothstep(0.55, 0.85, noise(vec2(u * 0.7, v * 6.0))) * smoothstep(0.45, 0.2, abs(v));
	col = mix(col, vec3(0.09, 0.09, 0.095), scuff * 0.6);
	float edge = smoothstep(0.4, 0.5, abs(v));
	col = mix(col, dust, edge * 0.45 * noise(vec2(u * 2.0, UV.y * 9.0)) + 0.06 * noise(vec2(u * 0.4, UV.y * 3.0)));
	ALBEDO = col;
	ROUGHNESS = roughness + 0.25 * edge - 0.1 * scuff;
	SPECULAR = 0.3;
}
