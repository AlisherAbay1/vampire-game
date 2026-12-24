// Сгусток тьмы: чёрная середина съедает свет, по краю бежит рваная корона.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

#include "near_fade.gdshaderinc"
#include "res://shaders/noise3.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.5, 0.1, 0.9);
uniform vec3 accent : source_color = vec3(1.0, 0.2, 0.5);
uniform float energy = 3.0;
uniform float fade = 1.0;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 p = normalize(local) * 3.5;
	float storm = noise(p + vec3(TIME * 2.2, TIME, -TIME * 1.5));
	storm = storm * 0.65 + noise(p * 2.6 - TIME * 2.5) * 0.35;
	float corona = smoothstep(0.62, 0.22, facing + (storm - 0.5) * 0.35);
	float vein = pow(1.0 - abs(storm * 2.0 - 1.0), 12.0);
	vec3 light = mix(tint, accent, smoothstep(0.35, 0.7, storm)) * energy;
	ALBEDO = mix(vec3(0.004, 0.0, 0.008), light, clamp(corona + vein * 0.6, 0.0, 1.0));
	ALPHA = smoothstep(0.02, 0.3, facing + (storm - 0.4) * 0.3) * fade * near_fade(VERTEX);
}
