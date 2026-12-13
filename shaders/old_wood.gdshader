shader_type spatial;
// Weathered sawn boards (the cleaning closet's leaning planks and the old frame — user's photo): brown wood gone grey in
// patches, grain running along mesh-local y, dark streaks and checks, the odd knot, grime toward the foot. Mesh-local;
// `seed` (per instance) gives every board its own grain. `along_x`: the grain runs along local x instead (drawer fronts).

uniform vec3 wood : source_color = vec3(0.46, 0.35, 0.23);
uniform vec3 weather : source_color = vec3(0.52, 0.48, 0.41);
uniform vec3 dark : source_color = vec3(0.16, 0.11, 0.07);
uniform float roughness = 0.84;
uniform bool along_x = false;
instance uniform float seed = 0.0;

varying vec3 lp;
varying vec3 ln;

void vertex() {
	lp = along_x ? VERTEX.yxz : VERTEX;
	ln = along_x ? NORMAL.yxz : NORMAL;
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
	// across the board on whichever face this is, along it up local y
	float across = abs(ln.x) > 0.5 ? lp.z : lp.x;
	if (abs(ln.y) > 0.5) {
		across = lp.x + lp.z * 0.7;
	}
	float along = lp.y;
	float s = seed * 17.31;
	float warp = vnoise(vec2(across * 4.0 + s, along * 0.9)) * 0.05;
	vec2 g = vec2((across + warp) * 60.0 + s, along * 1.1 + s * 0.3);
	float grain = vnoise(g) * 0.5 + vnoise(g * vec2(3.0, 2.2)) * 0.32 + vnoise(g * vec2(9.0, 5.0)) * 0.18;
	vec3 c = mix(wood, weather, smoothstep(0.35, 0.8, vnoise(vec2(across * 7.0, along * 0.7) + s)));
	c *= 0.72 + 0.5 * grain;
	float streak = smoothstep(0.7, 0.92, vnoise(vec2((across + warp) * 150.0 + s * 3.0, along * 2.6)));
	c = mix(c, dark, streak * 0.65);
	float check = smoothstep(0.95, 0.99, vnoise(vec2(across * 320.0 + s, along * 0.5 + s)));
	c = mix(c, dark * 0.6, check * 0.9);
	// a knot here and there: dark rings round a darker heart
	vec2 kp = vec2(across * 10.0, along * 2.2) + s;
	float kn = vnoise(kp);
	float knot = smoothstep(0.84, 0.92, kn);
	c = mix(c, dark, knot * (0.6 + 0.4 * sin(kn * 90.0)));
	// grime and damp toward the foot
	c *= mix(0.72, 1.0, smoothstep(-0.9, -0.4, along) * 0.6 + 0.4 * vnoise(vec2(across * 20.0, along * 6.0)));
	ALBEDO = c;
	ROUGHNESS = roughness + streak * 0.08;
	SPECULAR = 0.35;
}
