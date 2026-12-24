// Частица-картинка из листа 4x4: огонь или дым. Кадр идёт вместе с жизнью частицы.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

#include "near_fade.gdshaderinc"
#include "ramp.gdshaderinc"

uniform sampler2D sheet : filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0, 0.35, 0.05);
uniform vec3 accent : source_color = vec3(1.0, 0.85, 0.3);
uniform float energy = 2.0;
uniform float density = 1.0;
uniform float white = 1.0;
// 0 огонь, 1 дым: дым не светится, у него есть светлая и тёмная сторона.
uniform float smoke = 0.0;

varying float frame;

vec2 tile(float index) {
	return (vec2(mod(index, 4.0), floor(index / 4.0))) * 0.25;
}

void vertex() {
	float turn = INSTANCE_CUSTOM.x;
	mat4 facing = mat4(
		normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]),
		normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	facing = facing * mat4(
		vec4(cos(turn), -sin(turn), 0.0, 0.0), vec4(sin(turn), cos(turn), 0.0, 0.0),
		vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	facing = facing * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * facing;
	frame = clamp(INSTANCE_CUSTOM.y, 0.0, 0.999) * 15.0;
}

void fragment() {
	vec2 inside = clamp(UV, 0.01, 0.99) * 0.25;
	vec2 now = texture(sheet, tile(floor(frame)) + inside).rg;
	vec2 next = texture(sheet, tile(floor(frame) + 1.0) + inside).rg;
	vec2 cell = mix(now, next, fract(frame));
	vec3 fire = heat_ramp(cell.r, tint, accent, white) * energy;
	vec3 cloud = mix(tint * 0.3, accent, cell.r) * energy;
	ALBEDO = mix(fire, cloud, smoke);
	ALPHA = cell.g * density * COLOR.a * near_fade(VERTEX);
}
