shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// A live CCTV feed (a SubViewport's render) on a monitor: grey-green monochrome, soft, scanlines, grain, a slow
// rolling bar, a faint vignette — like the hall's other camera screens (cctv_feed.gdshader), but showing what a real
// camera in the world sees. BaggageStory: the camera on the storage room's door.

uniform sampler2D feed : source_color, filter_linear;
uniform float energy = 0.95;
uniform vec3 tint = vec3(0.78, 0.95, 0.82);
uniform float grain = 0.08;
uniform float live = 1.0;        // 0: no signal (snow)

float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	// a little horizontal wobble now and then
	uv.x += (h(vec2(floor(uv.y * 120.0), floor(t * 8.0))) - 0.5) * 0.003;
	vec3 c = texture(feed, uv).rgb;
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	l = clamp(sqrt(l) * 1.2, 0.0, 1.0);    // a night camera's gain: the dark lifts to grey
	float scan = 0.86 + 0.14 * sin(uv.y * 520.0);
	float roll = 1.0 + 0.1 * smoothstep(0.0, 0.08, fract(uv.y * 0.5 - t * 0.07)) * (1.0 - smoothstep(0.08, 0.16, fract(uv.y * 0.5 - t * 0.07)));
	float n = (h(floor(uv * vec2(320.0, 240.0)) + floor(t * 24.0)) - 0.5) * grain;
	vec2 q = uv - 0.5;
	float vig = 1.0 - dot(q, q) * 1.1;
	float snow = h(floor(uv * vec2(160.0, 120.0)) + floor(t * 30.0));
	float v = mix(snow * 0.6, l * scan * roll * vig + n, live);
	// (unshaded: the colour is the albedo itself, as in cctv_feed.gdshader — an unshaded EMISSION would not show)
	ALBEDO = tint * clamp(v, 0.0, 1.2) * energy;
}
