shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;
// Welded wire mesh of a storage cage (the records room — user's archive photo: "색감이랑 텍스처도 이런 느낌"): wires
// `wire` thick every `pitch` both ways across a quad's local x/y, transparent between. The wires fade to their average
// cover as they shrink below a pixel, so from afar the mesh is a faint grey veil, as a real one is, with no shimmer.

uniform vec3 color : source_color = vec3(0.68, 0.7, 0.7);
uniform float pitch = 0.05;
uniform float wire = 0.0032;
uniform float metallic = 0.55;
uniform float roughness = 0.42;

varying vec2 lp;

void vertex() {
	lp = VERTEX.xy;
}

float wires(float x) {
	float fw = fwidth(x);
	float d = abs(fract(x / pitch + 0.5) - 0.5) * pitch;
	float c = 1.0 - smoothstep(wire * 0.5 - fw * 0.5, wire * 0.5 + fw * 0.5, d);
	return mix(c, wire / pitch, clamp(fw / pitch * 1.5 - 0.25, 0.0, 1.0));
}

void fragment() {
	float a = wires(lp.x);
	float b = wires(lp.y);
	float cover = 1.0 - (1.0 - a) * (1.0 - b);
	ALBEDO = color;
	METALLIC = metallic;
	ROUGHNESS = roughness;
	ALPHA = cover;
}
