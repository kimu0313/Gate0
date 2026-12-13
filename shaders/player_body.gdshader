shader_type spatial;
// The player's own body (PlayerBody): its Tripo maps (albedo, normal, roughness, metallic — as ManagerModel's material),
// and its head left out for your own eye only — a camera at the eye (or the flashlight's shadow, which starts there)
// does not draw what lies above a cut under the shoulders (head, cap, collar, shoulder tops), so you never see into
// your own head or the backs of your shoulders, while the lift's mirror (its camera a reflection, far off) and the shadows of other lights still have it.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D roughness_tex : hint_roughness_r, filter_linear_mipmap, repeat_disable;
uniform sampler2D metallic_tex : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform float normal_depth = 0.8;
uniform float specular_v = 0.4;
uniform vec3 eye = vec3(0.0, -100000.0, 0.0);      // the player's eye (world)
uniform vec3 neck_at = vec3(0.0, -100000.0, 0.0);  // the base of the neck (world)
uniform vec3 body_up = vec3(0.0, 1.0, 0.0);        // the body's up (world)
uniform float head_r = 0.45;                        // how far round the neck the cut reaches
uniform float near_eye = 0.4;                       // a camera this near the eye is your own (or the flashlight)

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// (User, 2026-12-13: "플레이어 시선을 아래로 내렸을때 본인 모습이 보이는데, 그거 안보이게 해줘 1인칭이잖아": your own eye now
// draws none of it — `own_eye_all` (and no hands or arms either: the user had them taken out again). The mirror and
// other lights' shadows still have the whole body.)
uniform bool own_eye_all = true;

void fragment() {
	if (distance(CAMERA_POSITION_WORLD, eye) < near_eye && (own_eye_all || (dot(wpos - neck_at, body_up) > 0.0 && distance(wpos, neck_at) < head_r))) {
		discard;
	}
	ALBEDO = texture(albedo_tex, UV).rgb;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_depth;
	ROUGHNESS = texture(roughness_tex, UV).r;
	METALLIC = texture(metallic_tex, UV).r;
	SPECULAR = specular_v;
}
