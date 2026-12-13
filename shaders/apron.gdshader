shader_type spatial;
// The apron outside the arrivals hall at night: concrete stand slabs near the building (joints every `slab`), dark
// asphalt beyond `asphalt_z`, oil and tyre stains, a damp sheen in patches that catches the floodlights. World space in
// the hall's own frame (`origin`).

uniform vec3 concrete : source_color = vec3(0.28, 0.285, 0.28);
uniform vec3 asphalt : source_color = vec3(0.07, 0.072, 0.075);
uniform float slab = 5.0;
uniform float asphalt_z = 110.0;
uniform vec3 origin = vec3(0.0);

varying vec3 wpos;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origin;
}

void fragment() {
	vec2 p = wpos.xz;
	vec2 fw = fwidth(p);
	float n1 = noise(p * 0.08);
	float n2 = noise(p * 0.6 + 11.0);
	float a = smoothstep(asphalt_z - 2.0, asphalt_z + 2.0, p.y + (n1 - 0.5) * 3.0);
	vec2 cell = floor(p / slab);
	vec3 con = concrete * (0.85 + 0.25 * hash(cell)) * (0.85 + 0.3 * n2);
	vec2 f = fract(p / slab);
	vec2 e = min(f, 1.0 - f) * slab;
	vec2 j = 1.0 - smoothstep(vec2(0.012) - fw, vec2(0.012) + fw, e);
	float jn = max(j.x, j.y) * clamp(1.4 - max(fw.x, fw.y) / slab * 8.0, 0.0, 1.0);
	con = mix(con, concrete * 0.35, jn);
	vec3 asp = asphalt * (0.8 + 0.4 * n2);
	vec3 col = mix(con, asp, a);
	// stains: dark oil patches, tyre tracks along the stands' lead-in direction
	float oil = smoothstep(0.62, 0.8, noise(p * 0.25 + 5.0));
	col *= 1.0 - 0.45 * oil;
	float wet = smoothstep(0.5, 0.75, noise(p * 0.05 + 21.0));
	ALBEDO = col;
	ROUGHNESS = mix(0.82, 0.18, wet) - 0.1 * oil;
	SPECULAR = 0.5;
}
