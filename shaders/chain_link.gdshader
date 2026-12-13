shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;
// Chain-link fencing (the B1 baggage hall's cage, after the user's BHS picture): galvanised wire woven in diamonds
// `pitch` across a quad's local x/y, transparent between, rusty and dirty in patches. Like wire_mesh.gdshader the
// wires fade to their average cover as they shrink under a pixel, so from afar the fence is a faint grey veil with no
// shimmer.

uniform vec3 color : source_color = vec3(0.5, 0.52, 0.52);
uniform vec3 rust : source_color = vec3(0.3, 0.2, 0.12);
uniform float pitch = 0.06;
uniform float wire = 0.0042;
uniform float metallic = 0.5;
uniform float roughness = 0.45;

varying vec2 lp;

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

void vertex() {
	lp = VERTEX.xy;
}

float wires(float x) {
	float fw = fwidth(x);
	float d = abs(fract(x / pitch + 0.5) - 0.5) * pitch;
	float c = 1.0 - smoothstep(wire * 0.5 - fw * 0.5, wire * 0.5 + fw * 0.5, d);
	return mix(c, wire / pitch * 1.6, clamp(fw / pitch * 1.5 - 0.25, 0.0, 1.0));
}

void fragment() {
	// the diamonds: two families of wires at 45 degrees, each kinked a little where they cross
	vec2 q = vec2(lp.x + lp.y, lp.x - lp.y) * 0.7071;
	float kink = sin(q.y / pitch * 6.2832) * pitch * 0.06;
	float a = wires(q.x + kink);
	float b = wires(q.y - sin(q.x / pitch * 6.2832) * pitch * 0.06);
	float cover = 1.0 - (1.0 - a) * (1.0 - b);
	float n = noise(lp * 1.7) * 0.6 + noise(lp * 6.0) * 0.4;
	ALBEDO = mix(color, rust, smoothstep(0.55, 0.85, n) * 0.7) * (0.8 + 0.3 * noise(lp * 23.0));
	METALLIC = metallic;
	ROUGHNESS = roughness;
	ALPHA = cover;
}
