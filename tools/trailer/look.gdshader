shader_type canvas_item;
// The tape / old-console looks of the trailers (tools/trailer/edit.gd), over the cut picture `src` (1920 x 1080).
uniform sampler2D src : source_color, filter_linear, repeat_disable;
uniform float t = 0.0;              // s, for the noise
uniform float vhs = 0.0;            // colour bleeding, line jitter, soft picture
uniform float brk = 0.0;            // the tape failing: tearing, rolling, colour gone
uniform float pixel = 0.0;          // height of the low-resolution picture in lines (0 = off)
uniform float dither = 0.0;         // 15-bit colour with an ordered dither
uniform float crt = 0.0;            // 4:3 tube: black sides, curve, scanlines
uniform float grain = 0.05;
uniform float vignette = 0.3;
uniform float sat = 1.0;
uniform float noise_full = 0.0;     // 1 = only snow
uniform vec3 tint : source_color = vec3(1.0);
uniform float lift = 0.0;           // washed-out blacks
uniform float gain = 1.0;

float h(vec2 p) {
	uvec2 q = uvec2(ivec2(floor(p * 64.0))) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}
float bayer(ivec2 p) {
	int x = p.x & 3; int y = p.y & 3;
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[y * 4 + x]) + 0.5) / 16.0 - 0.5;
}
vec3 yiq(vec3 c) { return vec3(dot(c, vec3(0.299, 0.587, 0.114)), dot(c, vec3(0.596, -0.274, -0.322)), dot(c, vec3(0.211, -0.523, 0.312))); }
vec3 rgb(vec3 c) { return vec3(c.x + 0.956 * c.y + 0.621 * c.z, c.x - 0.272 * c.y - 0.647 * c.z, c.x - 1.106 * c.y + 1.703 * c.z); }

vec3 take(vec2 uv) {
	if (pixel > 0.0) {
		vec2 g = vec2(floor(pixel * 16.0 / 9.0), pixel);
		uv = (floor(uv * g) + 0.5) / g;
	}
	return texture(src, clamp(uv, 0.0, 1.0)).rgb;
}

void fragment() {
	vec2 uv = UV;
	float side = 1.0;
	if (crt > 0.0) {
		vec2 c = (uv - 0.5) * vec2(16.0 / 12.0, 1.0) * 2.0;       // the 4:3 picture, -1..1
		c *= 1.0 + crt * vec2(c.y * c.y * 0.035, c.x * c.x * 0.05);
		c *= 1.03;
		vec2 e = smoothstep(vec2(1.0), vec2(0.975), abs(c));
		side = e.x * e.y;
		uv = vec2(c.x * 0.375 + 0.5, c.y * 0.5 + 0.5);            // the middle 4:3 of the frame
	}
	vec2 scr = uv;
	float line = floor(uv.y * 480.0);
	float fr = floor(t * 30.0);
	// the tape's lines never quite line up
	uv.x += vhs * (h(vec2(line, fr)) - 0.5) * 0.0016;
	uv.x += vhs * sin(uv.y * 9.0 + t * 2.3) * 0.0006;
	// head-switching noise at the bottom edge
	float foot = smoothstep(0.965, 0.985, uv.y) * vhs;
	uv.x += foot * (0.03 + 0.05 * h(vec2(line, fr + 3.0)));
	// the tape failing
	if (brk > 0.0) {
		float roll = fract(t * 0.63 + 0.2 * sin(t * 5.0)) * brk * brk * 0.6;
		uv.y = fract(uv.y + (brk > 0.55 ? roll : 0.0));
		float band = h(vec2(floor(uv.y * mix(5.0, 22.0, h(vec2(fr, 2.0)))), fr));
		uv.x += brk * step(1.0 - 0.45 * brk, band) * (h(vec2(band * 91.0, fr)) - 0.5) * 0.34;
		uv.x += brk * 0.02 * sin(uv.y * 26.0 + t * 31.0);
	}
	vec3 c = take(uv);
	if (vhs > 0.0) {
		float o = vhs * (0.0022 + 0.012 * brk);
		vec3 y0 = yiq(c);
		vec3 a = yiq(take(uv - vec2(o * 1.5, 0.0))) * 0.4 + yiq(take(uv - vec2(o * 3.0, 0.001))) * 0.35 + yiq(take(uv + vec2(o, 0.0))) * 0.25;
		float ring = y0.x - yiq(take(uv - vec2(0.0016, 0.0))).x;  // the sharpener's ringing
		c = rgb(vec3(mix(y0.x, a.x, 0.32 * vhs) + ring * 0.35 * vhs, a.y, a.z));
	}
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, sat * (1.0 - 0.75 * brk));
	c = c * tint * gain + lift;
	// drop-outs and snow
	float n = h(vec2(floor(scr.x * 640.0) + fr * 7.0, line + fr * 13.0));
	c += (n - 0.5) * (grain + 0.16 * brk);
	float drop = step(0.9989 - 0.018 * brk, h(vec2(line, fr * 1.7))) * step(h(vec2(floor(scr.x * 14.0 + 9.0 * h(vec2(line, 5.0))), line + fr)), 0.3);
	c += drop * 0.55 * max(vhs, brk);
	float bar = exp(-pow((fract(scr.y * 0.8 + t * 0.17) - 0.5) * 9.0, 2.0));
	c += bar * 0.025 * vhs + bar * brk * 0.35 * n;
	c = mix(c, vec3(n), foot * 0.5);
	c = mix(c, vec3(pow(n, 1.6)) * 0.9, noise_full);
	if (dither > 0.0) {
		vec2 g = vec2(floor(max(pixel, 270.0) * 16.0 / 9.0), max(pixel, 270.0));
		float b = bayer(ivec2(floor(scr * g)));
		c = floor(c * 31.0 + 0.5 + b * dither) / 31.0;
	}
	if (crt > 0.0)
		c *= mix(1.0, 0.86 + 0.14 * sin(scr.y * 480.0 * 6.2831853), crt * 0.7) * 1.05;
	vec2 q = (UV - 0.5) * (crt > 0.0 ? vec2(1.35, 1.0) : vec2(1.0));
	c *= 1.0 - vignette * smoothstep(0.25, 0.85, length(q) * 1.25);
	COLOR = vec4(clamp(c, 0.0, 1.0) * side, 1.0);
}
