shader_type spatial;
// The B1 baggage hall's floor (수하물 분류장 — the user's BHS picture): power-floated concrete worn grey and dark,
// stained, saw cuts every `joint` metres, and wet where water has pooled: those patches near black and glossy, so
// the fluorescent fittings and the yellow posts shine in them. Hall-local xz (world less `origin`): the hall is built
// far from the world's origin.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 origin = vec3(0.0);
uniform vec3 tint : source_color = vec3(0.36, 0.37, 0.37);
uniform float tex_size = 2.4;
uniform float joint = 6.0;
uniform float wet = 0.5;          // how much of the floor stands wet (0 .. 1)
uniform float wet_scale = 0.13;   // the puddles' size: noise cells per metre
uniform float shine = 1.0;        // 0: matte, no reflection of the lights at all (B1, 2026-12-11: "바닥에 빛반사 없애줘")

varying vec3 wpos;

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
	for (int k = 0; k < 5; k++) {
		v += a * noise(p);
		p = p * 2.03 + vec2(17.1, 5.3);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz - origin.xz;
	// the user's concrete picture twice, the second turned and larger, so it does not repeat
	vec3 t1 = texture(albedo_tex, p / tex_size).rgb;
	vec3 t2 = texture(albedo_tex, mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p / (tex_size * 2.7) + 0.37).rgb;
	float l = dot(mix(t1, t2, 0.45), vec3(0.333));
	vec3 col = tint * (0.5 + 0.95 * l);
	float big = fbm(p * 0.07);
	float mid = fbm(p * 0.33 + 3.1);
	col *= 0.7 + 0.5 * big;                                       // broad stains, lighter and darker
	col *= 1.0 - 0.32 * smoothstep(0.6, 0.82, fbm(p * 0.85 + 11.0));    // oil and dirt spots
	col *= 1.0 - 0.18 * smoothstep(0.55, 0.9, noise(vec2(p.x * 0.9, p.y * 0.06) + 4.0));   // wheel tracks along the hall
	// saw cuts
	vec2 jf = abs(fract(p / joint + 0.5) - 0.5) * joint;
	float jd = min(jf.x, jf.y);
	float fw = fwidth(jd);
	col *= mix(0.42, 1.0, smoothstep(0.004, 0.012 + fw, jd));
	// water standing in the low places: dark, smooth
	float w = smoothstep(0.62 - wet * 0.22, 0.68 - wet * 0.22, fbm(p * wet_scale + 7.7) * 0.72 + mid * 0.28);
	float damp = smoothstep(0.5 - wet * 0.22, 0.66 - wet * 0.22, fbm(p * wet_scale + 7.7) * 0.72 + mid * 0.28);
	col *= mix(1.0, 0.62, damp);
	col *= mix(1.0, 0.7, w);
	ALBEDO = col;
	ROUGHNESS = mix(1.0, mix(mix(0.74 - 0.16 * l, 0.5, damp), 0.2, w), shine);
	SPECULAR = mix(0.4, 0.5, w) * shine;
}
