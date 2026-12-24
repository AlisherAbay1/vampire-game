shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, cull_back;

// Чужая природа на теле, оружии или руках: иней, трещины огня, разряды, камень, тьма.
// Рисуется поверх кожи по координатам модели в покое, поэтому не плывёт при движении.

#include "res://shaders/noise3.gdshaderinc"

const int CRACKS = 0;
const int FROST = 1;
const int ARCS = 2;
const int ROCK = 3;
const int GLOOM = 4;
const int FLOW = 5;
const int STEEL = 6;

uniform int pattern = 0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 accent : source_color = vec4(1.0);
// Мелкие вещи у самых глаз требуют более мелкого рисунка.
uniform float detail = 1.0;
uniform float share = 1.0;

float ridge(vec3 p) {
	return 1.0 - abs(noise(p) * 2.0 - 1.0);
}

void fragment() {
	vec3 p = vec3(UV, UV2.x) * detail;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float large = noise(p * 5.0) * 0.6 + noise(p * 13.0) * 0.4;
	vec3 base = tint.rgb;
	vec3 light = vec3(0.0);
	float cover = 0.8;
	float rough = 0.6;
	float metal = 0.0;
	if (pattern == CRACKS) {
		float vein = pow(ridge(p * 7.0 + large * 1.4), 7.0);
		float beat = 0.75 + 0.25 * sin(TIME * 3.0 + large * 9.0);
		base = tint.rgb * 0.1;
		light = mix(tint.rgb, accent.rgb, vein) * vein * 2.4 * beat + tint.rgb * rim * 0.7;
		cover = max(0.72, vein);
	} else if (pattern == FROST) {
		float grain = noise(p * 42.0);
		float plate = pow(ridge(p * 9.0), 5.0);
		base = mix(tint.rgb * 0.75, vec3(0.93, 0.98, 1.0), plate * 0.7 + grain * 0.25);
		light = tint.rgb * (0.1 + rim * 0.85);
		cover = 0.72 + large * 0.3;
		rough = 0.12;
	} else if (pattern == ARCS) {
		vec3 run = vec3(0.0, floor(TIME * 14.0) * 1.7, 0.0);
		float arc = pow(ridge(p * 8.0 + run), 16.0);
		base = tint.rgb * 0.22;
		light = mix(tint.rgb, vec3(1.0), 0.5) * arc * 2.6 + tint.rgb * rim;
		cover = clamp(0.5 + arc, 0.0, 1.0);
	} else if (pattern == ROCK) {
		float crack = pow(ridge(p * 8.0), 10.0);
		float chip = noise(p * 30.0);
		base = tint.rgb * (0.35 + 0.5 * large + 0.25 * chip) * (1.0 - crack * 0.85);
		light = accent.rgb * crack * 0.25;
		cover = 0.92;
		rough = 0.95;
	} else if (pattern == GLOOM) {
		float smoke = noise(p * 6.0 + vec3(0.0, -TIME * 0.9, 0.0));
		base = tint.rgb * 0.06;
		light = tint.rgb * (rim * 1.5 + pow(smoke, 4.0) * 1.2) + accent.rgb * pow(rim, 4.0) * 0.6;
		cover = 0.85;
	} else if (pattern == FLOW) {
		float wave = ridge(p * vec3(6.0, 3.0, 6.0) + vec3(0.0, TIME * 0.8, large));
		base = mix(tint.rgb * 0.35, tint.rgb, wave);
		light = mix(tint.rgb, accent.rgb, pow(wave, 5.0)) * (rim * 0.8 + pow(wave, 9.0) * 0.9);
		cover = 0.7;
		rough = 0.18;
	} else {
		float scratch = pow(ridge(p * vec3(24.0, 120.0, 80.0)), 10.0);
		base = mix(vec3(0.5, 0.52, 0.56), tint.rgb, 0.25) * (0.7 + large * 0.5);
		light = tint.rgb * rim * 0.6 + vec3(scratch * 0.25);
		cover = 0.92;
		rough = 0.22;
		metal = 0.85;
	}
	ALBEDO = base;
	EMISSION = light;
	ALPHA = cover * share;
	ROUGHNESS = rough;
	METALLIC = metal;
}
