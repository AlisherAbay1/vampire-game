// Сгусток энергии: яркая кромка, внутри бегут всполохи.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

#include "near_fade.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform float energy = 3.0;
uniform float fade = 1.0;
// 0 только кромка, 1 плотный шар.
uniform float core = 0.3;

varying vec3 local;

#include "res://shaders/noise3.gdshaderinc"

void vertex() {
	local = VERTEX;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, 2.5);
	vec3 p = normalize(local) * 4.0;
	float swirl = noise(p + vec3(TIME * 2.0, TIME * 1.3, -TIME));
	swirl = smoothstep(0.45, 0.8, swirl + noise(p * 2.3 - vec3(TIME * 3.0)) * 0.35);
	float power = rim + swirl * 0.55 + core * facing;
	ALBEDO = mix(tint.rgb, vec3(1.0), clamp(core * facing * facing, 0.0, 0.8)) * (0.6 + energy * power * 0.5);
	ALPHA = clamp(power, 0.0, 1.0) * fade * tint.a * near_fade(VERTEX);
}
