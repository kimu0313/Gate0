shader_type canvas_item;
// The camera's screen while you hold it up (Viewfinder): what is behind it with a fine film grain over it, nothing
// else. User, 2026-12-11: "카메라 들 때 화면 너무 지직 거려 그냥 그레인효과만 줘 과하게 하지말고" — the scanlines,
// jittering rows, colour fringing, rolling bar, specks and bursts of static that were here before are gone.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float grain = 0.045;      // how strong the grain is (0..1 of full white)

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float frame = floor(TIME * 24.0);
	// monochrome, new each frame, a little stronger in the darks (as film grain reads)
	float n = (hash(FRAGCOORD.xy + vec2(frame * 13.1, frame * 7.7)) + hash(FRAGCOORD.xy * 1.31 - vec2(frame * 5.3, frame * 11.9))) * 0.5 - 0.5;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c += n * grain * (1.4 - 0.8 * clamp(l, 0.0, 1.0));
	COLOR = vec4(c, 1.0);
}
