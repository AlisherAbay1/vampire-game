// Стена огня: рваные языки тянутся вверх по кольцу, понизу горит яркая кромка.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "near_fade.gdshaderinc"
#include "res://shaders/noise3.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0, 0.3, 0.1);
uniform vec3 accent : source_color = vec3(1.0, 0.8, 0.4);
uniform float energy = 1.4;
uniform float fade = 1.0;
// Радиус кольца в метрах: от него зависит, сколько языков помещается по кругу.
uniform float radius = 10.0;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float height = local.y + 0.5;
	vec2 around = local.xz * radius;
	float slow = noise(vec3(around.x * 0.8, height * 1.6 - TIME * 1.5, around.y * 0.8));
	float fast = noise(vec3(around.x * 2.1, height * 4.0 - TIME * 3.4, around.y * 2.1) + 11.0);
	float flame = slow * 0.65 + fast * 0.35;
	float body = smoothstep(height * 0.85, height * 0.85 + 0.3, flame);
	float ember = smoothstep(0.1, 0.0, height);
	ALBEDO = mix(tint, accent, clamp(flame * 1.3 - height * 0.8 + ember, 0.0, 1.0)) * energy;
	ALPHA = clamp(body * 0.85 + ember, 0.0, 1.0) * fade * near_fade(VERTEX);
}
