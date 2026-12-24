// Молния: белая жила и цветное зарево вокруг неё. UV.y поперёк, UV.x вдоль.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "near_fade.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.5, 0.7, 1.0);
uniform float energy = 2.5;
uniform float fade = 1.0;

void fragment() {
	float away = abs(UV.y * 2.0 - 1.0);
	float vein = smoothstep(0.2, 0.05, away);
	float halo = exp(-away * away * 9.0) * smoothstep(1.0, 0.6, away);
	float flicker = 0.8 + 0.2 * sin(TIME * 90.0 + UV.x * 25.0);
	ALBEDO = mix(tint, vec3(1.0), vein) * energy * flicker;
	ALPHA = clamp(vein + halo * 0.45, 0.0, 1.0) * fade * near_fade(VERTEX);
}
