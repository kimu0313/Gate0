shader_type fog;
// Smoke drifting through a space (B1, 2026-12-11): two octaves of a seamless 3D noise scrolled along `drift`, thicker
// near the floor and thinning out above `top`. World space, so it reads the same however the volume is placed.

uniform sampler3D noise : repeat_enable;
uniform float density = 0.05;
uniform vec3 albedo : source_color = vec3(0.6);
uniform vec3 emission : source_color = vec3(0.0);
uniform float scale = 0.07;                         // noise repeats per metre
uniform vec3 drift = vec3(0.1, 0.03, -0.16);        // m/s
uniform float floor_y = 0.0;
uniform float top = 4.0;                            // above floor_y + top it is a third as thick
uniform float cover = 0.45;                         // how much of the air holds smoke (0..1)

void fog() {
	vec3 p = WORLD_POSITION;
	float a = texture(noise, (p - drift * TIME) * scale).r;
	float b = texture(noise, (p * 2.6 + drift * TIME * 1.8 + vec3(17.0, 3.0, 41.0)) * scale).r;
	float n = a * 0.7 + b * 0.3;
	float d = smoothstep(1.0 - cover - 0.15, 1.0 - cover + 0.3, n);
	float h = 1.0 - smoothstep(floor_y, floor_y + top, p.y);
	DENSITY = density * d * (0.33 + 0.67 * h);
	ALBEDO = albedo;
	EMISSION = emission;
}
