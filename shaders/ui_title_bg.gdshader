shader_type canvas_item;
// Title backdrop (Menu): the pre-rendered still of the 4F corridor in the office's red light, graded down and
// desaturated, pushed in slowly, with a heavy vignette and moving film grain — the quiet B · 정적 title (2026-12-11).

uniform float brightness = 0.62;
uniform float saturation = 0.6;
uniform float zoom = 1.0;              // > 1 pushes in toward `focus`
uniform vec2 focus = vec2(0.5, 0.52);
uniform float flicker = 1.0;           // the light stuttering now and then (Menu drives it)
uniform float grain = 0.07;
uniform float grain_speed = 24.0;      // new grain this many times a second (0: still)

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = (UV - focus) / zoom + focus;
	vec3 c = texture(TEXTURE, uv).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation) * brightness * flicker;
	// vignette: clear round the middle, to black at the corners (an ellipse, like the mock-up's)
	float r = length((UV - vec2(0.5, 0.48)) * 2.0) / 1.41421;
	float a = r < 0.26 ? 0.12 : (r < 0.72 ? mix(0.12, 0.8, (r - 0.26) / 0.46) : mix(0.8, 1.0, (r - 0.72) / 0.28));
	c *= 1.0 - a;
	// film grain, screen-blended so it lifts the blacks a touch
	float frame = grain_speed > 0.0 ? floor(TIME * grain_speed) : 0.0;
	float n = hash(FRAGCOORD.xy + vec2(frame * 37.0, frame * 91.0));
	c = 1.0 - (1.0 - c) * (1.0 - n * grain);
	COLOR = vec4(c, 1.0);
}
