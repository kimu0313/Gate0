shader_type spatial;
// Steel bar grating over a dark void (the power room's floor — user, a photo of a plant room: "전력실 이렇게 만들어줘.
// 똑같이. 세부적인 부분이랑 텍스처까지"): bearing bars along the mesh's local z every `pitch_a`, cross rods every
// `pitch_b`, a heavier flat frame round every `panel` square, black between the bars. Drawn opaque — the bars fade to
// their average cover as they shrink below a pixel, so there is no shimmer — with worn bright edges on the bars, grime
// and a slightly different tone per panel. Mesh-local x/z (the floor box's own space).

uniform vec3 steel : source_color = vec3(0.3, 0.315, 0.315);
uniform vec3 worn : source_color = vec3(0.55, 0.57, 0.56);
uniform vec3 grime : source_color = vec3(0.09, 0.085, 0.075);
uniform vec3 gap : source_color = vec3(0.012, 0.013, 0.014);
uniform float pitch_a = 0.034;
uniform float bar_a = 0.0055;
uniform float pitch_b = 0.1;
uniform float bar_b = 0.007;
uniform float panel = 1.2;
uniform float frame = 0.04;
uniform float metallic = 0.55;
uniform float roughness = 0.48;

varying vec3 lp;

void vertex() {
	lp = VERTEX;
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

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) {
		v += a * vnoise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

// cover (0..1) of bars `w` wide every `pitch` along `x`, filtered by its pixel footprint
float bars(float x, float pitch, float w) {
	float fw = fwidth(x);
	float d = abs(fract(x / pitch + 0.5) - 0.5) * pitch;
	float c = 1.0 - smoothstep(w * 0.5 - fw * 0.5, w * 0.5 + fw * 0.5, d);
	float avg = w / pitch;
	return mix(c, avg, clamp(fw / pitch * 1.5 - 0.25, 0.0, 1.0));
}

void fragment() {
	vec2 p = lp.xz;
	float a = bars(p.x, pitch_a, bar_a);
	float b = bars(p.y, pitch_b, bar_b);
	vec2 pd = abs(fract(p / panel + 0.5) - 0.5) * panel;
	float fw = max(fwidth(p.x), fwidth(p.y));
	float fr = 1.0 - smoothstep(frame * 0.5 - fw, frame * 0.5 + fw, min(pd.x, pd.y));
	float cover = max(max(a, b), fr);
	vec2 cell = floor(p / panel + 0.5);
	float tone = 0.85 + 0.3 * hash(cell + 7.1);
	float n = fbm(p * 1.6);
	float dirt = smoothstep(0.42, 0.78, fbm(p * 0.7 + 3.0));
	vec3 metal = steel * tone;
	// the bars' tops worn bright where feet go (more toward each panel's middle), grime into the corners
	float wear = smoothstep(0.55, 0.85, n) * (1.0 - fr * 0.6);
	metal = mix(metal, worn, wear * 0.55);
	metal = mix(metal, grime, dirt * 0.7);
	ALBEDO = mix(gap, metal, cover);
	METALLIC = metallic * cover;
	ROUGHNESS = mix(1.0, mix(roughness, 0.8, dirt), cover);
	SPECULAR = 0.5 * cover;
}
