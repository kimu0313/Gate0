shader_type spatial;
// A conveyor roller (BaggageHall's roller lines): drawn on the unit cylinder (axis y, radius 0.5) scaled per instance
// in a MultiMesh. Galvanised steel worn bright where the bags ride, grey grime toward its ends, and a few dark streaks
// along it that go round as the line runs (`travel` metres turned through a roller of `radius`), so you see it turn.

uniform vec3 color : source_color = vec3(0.6, 0.62, 0.62);
uniform vec3 grime : source_color = vec3(0.17, 0.17, 0.16);
uniform float radius = 0.042;
uniform float travel = 0.0;     // how far the line has run (m)
uniform float roughness = 0.38;
uniform float metallic = 0.7;

varying vec3 lpos;
varying float seed;

float hash(float n) {
	return fract(n * 0.1031 * 43.7585 + fract(n * 0.0137) * 17.31);
}

void vertex() {
	lpos = VERTEX;
	seed = hash(float(INSTANCE_ID) + 3.7);
}

void fragment() {
	float ang = atan(lpos.z, lpos.x) / 6.2831853;                 // round the roller
	float turn = travel / (6.2831853 * radius);
	float a = fract(ang + turn + seed);
	float along = lpos.y + 0.5;                                    // 0..1 from one end to the other
	// two dark streaks and a fainter one, a little ragged along the roller
	float rag = sin(along * 37.0 + seed * 20.0) * 0.012;
	float s1 = 1.0 - smoothstep(0.012, 0.035, abs(a - 0.2 + rag));
	float s2 = 1.0 - smoothstep(0.008, 0.028, abs(a - 0.63 - rag));
	float s3 = (1.0 - smoothstep(0.02, 0.07, abs(a - 0.86))) * 0.45;
	float streak = clamp(s1 + s2 + s3, 0.0, 1.0);
	// worn bright across the middle (where the bags ride), grimy toward the ends, some rollers dirtier than others
	float ends = smoothstep(0.32, 0.5, abs(along - 0.5));
	float dirt = clamp(ends * 0.8 + seed * 0.35 + streak * 0.75, 0.0, 1.0);
	vec3 c = mix(color, grime, dirt);
	ALBEDO = c;
	METALLIC = metallic * (1.0 - dirt * 0.6);
	ROUGHNESS = mix(roughness, 0.8, dirt);
}
