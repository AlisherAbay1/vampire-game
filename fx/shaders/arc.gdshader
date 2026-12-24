// Росчерк в воздухе. UV.x вдоль взмаха, UV.y поперёк, у единицы острая кромка.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "near_fade.gdshaderinc"
#include "res://shaders/noise2.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0, 0.2, 0.2);
uniform float energy = 2.0;
uniform float head = 1.0;
uniform float fade = 1.0;

void fragment() {
	float behind = head - UV.x;
	float drawn = smoothstep(0.0, 0.05, behind) * exp(-max(behind, 0.0) * 1.4);
	float ends = smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.75, UV.x);
	float streak = noise(vec2(UV.x * 4.0 - head * 2.0, UV.y * 18.0));
	float edge = smoothstep(0.78, 0.94, UV.y) * smoothstep(1.0, 0.96, UV.y);
	float veil = pow(UV.y, 2.5) * smoothstep(1.0, 0.95, UV.y) * (0.2 + streak * 0.6);
	ALBEDO = mix(tint, vec3(1.0), edge * 0.8) * energy;
	ALPHA = clamp(edge + veil, 0.0, 1.0) * drawn * ends * fade * near_fade(VERTEX);
}
