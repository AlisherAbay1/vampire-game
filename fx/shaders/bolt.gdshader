// Молния: белая жила и цветное зарево вокруг неё. UV.y поперёк, UV.x вдоль.
// Сетка готовая и плоская как нить: шириной и поворотом к глазам занимается шейдер.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;

#include "near_fade.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.5, 0.7, 1.0);
uniform float energy = 2.5;
uniform float fade = 1.0;
uniform float width = 0.35;

void vertex() {
	// Нить вытянута до нужной длины, поэтому направление поворачивается без растяжения.
	mat3 turn = mat3(
		normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 side = normalize(cross(turn * NORMAL, at - CAMERA_POSITION_WORLD));
	// В UV2.x лежит доля ширины: к концу и на ответвлениях нить тоньше.
	at += side * (UV.y * 2.0 - 1.0) * width * UV2.x;
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float away = abs(UV.y * 2.0 - 1.0);
	float vein = smoothstep(0.2, 0.05, away);
	float halo = exp(-away * away * 9.0) * smoothstep(1.0, 0.6, away);
	float flicker = 0.8 + 0.2 * sin(TIME * 90.0 + UV.x * 25.0);
	ALBEDO = mix(tint, vec3(1.0), vein) * energy * flicker;
	ALPHA = clamp(vein + halo * 0.45, 0.0, 1.0) * fade * near_fade(VERTEX);
}
